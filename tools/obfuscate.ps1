<#
    obfuscate.ps1 -- string-literal encryption for the ETHERIUM loaders

    What it does:
      * every short string literal of 4+ characters with no backslash is
        replaced by a call to __z(), which XORs it back at load time
      * comments are stripped

    What it deliberately does not do:
      * strings containing a backslash are left alone. Re-encoding Lua escapes
        is where a build silently changes meaning.
      * long strings ([[ ]]) are left alone
      * identifiers are not renamed. That needs an AST, and a broken build is
        harder to diagnose than a visible function name.

    Usage:
      .\tools\obfuscate.ps1 -In src\ETHERIUM.lua -Out releases\v4.1.0\ETHERIUM.lua -Wrap
      .\tools\obfuscate.ps1 -In src\ETHERIUM-EB.lua -Out out.lua -KeepComments
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$In,
    [Parameter(Mandatory)][string]$Out,
    [int]$Key = 0,
    [switch]$KeepComments,
    [switch]$Wrap
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path -LiteralPath $In)) { throw "input not found: $In" }
if ($Key -eq 0) { $Key = Get-Random -Minimum 17 -Maximum 250 }

function Get-LongLevel {
    param([string]$s, [int]$i)
    if ($i -ge $s.Length -or $s[$i] -ne '[') { return -1 }
    $j = $i + 1
    $eq = 0
    while ($j -lt $s.Length -and $s[$j] -eq '=') { $eq++; $j++ }
    if ($j -lt $s.Length -and $s[$j] -eq '[') { return $eq }
    return -1
}

function Encode-Str {
    param([string]$s, [int]$key)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('__z("')
    foreach ($b in [Text.Encoding]::UTF8.GetBytes($s)) {
        [void]$sb.Append('\' + (($b -bxor $key)).ToString('000'))
    }
    [void]$sb.Append('")')
    return $sb.ToString()
}

function Convert-LuaSource {
    param([string]$src, [int]$key, [bool]$keepComments)

    $sb = New-Object System.Text.StringBuilder
    $i = 0
    $n = $src.Length
    $encrypted = 0
    $stripped = 0

    while ($i -lt $n) {
        $c = $src[$i]

        # comment: line or long
        if ($c -eq '-' -and $i + 1 -lt $n -and $src[$i + 1] -eq '-') {
            $lvl = Get-LongLevel $src ($i + 2)
            if ($lvl -ge 0) {
                $close = ']' + ('=' * $lvl) + ']'
                $end = $src.IndexOf($close, $i + 3)
                if ($end -ge 0) {
                    if ($keepComments) { [void]$sb.Append($src.Substring($i, $end + $close.Length - $i)) }
                    else { $stripped++ }
                    $i = $end + $close.Length
                    continue
                }
            }
            $nl = $src.IndexOf("`n", $i)
            if ($keepComments) {
                if ($nl -lt 0) { [void]$sb.Append($src.Substring($i)); $i = $n }
                else { [void]$sb.Append($src.Substring($i, $nl - $i)); $i = $nl }
            } else {
                $stripped++
                $i = if ($nl -lt 0) { $n } else { $nl }
            }
            continue
        }

        # long string, untouched
        if ($c -eq '[') {
            $lvl = Get-LongLevel $src $i
            if ($lvl -ge 0) {
                $close = ']' + ('=' * $lvl) + ']'
                $end = $src.IndexOf($close, $i + 1)
                if ($end -ge 0) {
                    $len = $end + $close.Length - $i
                    [void]$sb.Append($src.Substring($i, $len))
                    $i += $len
                    continue
                }
            }
        }

        # short string
        if ($c -eq '"' -or $c -eq "'") {
            $q = $c
            $j = $i + 1
            $hasEscape = $false
            while ($j -lt $n) {
                $d = $src[$j]
                if ($d -eq '\') { $hasEscape = $true; $j += 2; continue }
                if ($d -eq $q) { break }
                $j++
            }
            if ($j -ge $n) { [void]$sb.Append($src.Substring($i)); break }

            $content = $src.Substring($i + 1, $j - $i - 1)

            if (-not $hasEscape -and $content.Length -ge 4) {
                [void]$sb.Append((Encode-Str $content $key))
                $encrypted++
            } else {
                [void]$sb.Append($src.Substring($i, $j - $i + 1))
            }
            $i = $j + 1
            continue
        }

        [void]$sb.Append($c)
        $i++
    }

    return [pscustomobject]@{
        Text      = $sb.ToString()
        Encrypted = $encrypted
        Comments  = $stripped
    }
}

$raw = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $In), [Text.Encoding]::UTF8)
$raw = $raw.TrimStart([char]0xFEFF)

$result = Convert-LuaSource -src $raw -key $Key -keepComments ([bool]$KeepComments)

$stamp = Get-Date -Format 'yyyy-MM-dd HH:mm'
# No build stamp in the output. A line reading "key 160" next to the payload is
# the one hint a reader needs to undo the string encryption with two lines of
# Lua, and it costs nothing to leave out.
$prelude = @"
__Q=$Key
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end
"@

$outText = $prelude + "`n" + $result.Text

$outDir = Split-Path -Parent $Out
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Path $outDir -Force | Out-Null
}
[IO.File]::WriteAllText($Out, $outText, (New-Object Text.UTF8Encoding $false))

# Optional compile check when a Lua binary is on PATH.
$lua = Get-Command luau, lua, luajit -ErrorAction SilentlyContinue | Select-Object -First 1
$check = 'not checked'
if ($lua) {
    try {
        $psi = New-Object Diagnostics.ProcessStartInfo
        $psi.FileName = $lua.Source
        $psi.Arguments = '-e "local f=io.read(''*a''); assert(loadstring or load)(f)"'
        $psi.RedirectStandardInput = $true
        $psi.UseShellExecute = $false
        $p = [Diagnostics.Process]::Start($psi)
        $p.StandardInput.Write($outText)
        $p.StandardInput.Close()
        [void]$p.WaitForExit(20000)
        $check = if ($p.ExitCode -eq 0) { 'compiles' } else { 'COMPILE FAILED' }
    } catch { $check = 'check failed to run' }
}

Write-Host ''
Write-Host ("  in        {0}" -f $In)
Write-Host ("  out       {0}  ({1:N0} bytes)" -f $Out, (Get-Item -LiteralPath $Out).Length)
Write-Host ("  key       {0}" -f $Key)
Write-Host ("  strings   {0} encrypted" -f $result.Encrypted)
Write-Host ("  comments  {0} stripped" -f $result.Comments)
Write-Host ("  syntax    {0}" -f $check)
Write-Host ''

# Whole-file wrap. The two stages above already flattened every string literal
# and stripped every comment; this stage removes the remaining surface entirely:
# no identifier, keyword or punctuation survives because the shipped file is not
# Lua source, it is a byte blob.
#
# Layout: the payload is cut into fixed-size chunks. Each chunk gets its own key
# and is encoded as c[j] = p[n+1-j] XOR ((k + j*7) mod 256) written as three-digit
# decimal escapes. Both the per-chunk reversal and the position term mean a
# recovered key cannot decode a single byte on its own -- the decoder needs the
# chunk index and the offset, which live in the loop, not in the data. The key
# table is stored in reverse chunk order so K[n+1-i] is a different number from
# the key that reads as "the key for chunk i".
if ($Wrap) {
    $inner = [IO.File]::ReadAllBytes($Out)
    $chunkSize = 8192
    $n = [int][math]::Ceiling($inner.Length / $chunkSize)

    $keys = New-Object System.Collections.Generic.List[int]
    $chunks = New-Object System.Collections.Generic.List[string]

    for ($c = 0; $c -lt $n; $c++) {
        $off = $c * $chunkSize
        $len = [math]::Min($chunkSize, $inner.Length - $off)
        $k = Get-Random -Minimum 1 -Maximum 256
        $keys.Add($k)

        $sb = New-Object System.Text.StringBuilder ($len * 4)
        for ($j = 0; $j -lt $len; $j++) {
            $src = $off + $len - 1 - $j              # reversed within the chunk
            $ks  = ($k + ($j + 1) * 7) % 256         # position keystream
            $v   = [int]$inner[$src] -bxor $ks
            [void]$sb.Append('\').Append($v.ToString('000'))
        }
        $chunks.Add($sb.ToString())
    }

    # Tamper check. Cheap enough to be free at load, strong enough that any byte
    # edited in the decoded payload -- a patched URL, a swapped engine hash --
    # refuses to run instead of running as somebody else's build.
    [int64]$acc = 0
    for ($i = 0; $i -lt $inner.Length; $i++) {
        $acc = ($acc + ([int]$inner[$i] + 1) * (($i % 251) + 1)) % 2147483647
    }

    # reverse the key list on the way out
    $keysOut = New-Object System.Collections.Generic.List[int]
    for ($i = $keys.Count - 1; $i -ge 0; $i--) { $keysOut.Add($keys[$i]) }

    $keyLiteral = ($keysOut -join ',')
    $chunkLines = New-Object System.Text.StringBuilder
    [void]$chunkLines.Append("local C={`n")
    for ($i = 0; $i -lt $chunks.Count; $i++) {
        if ($i -gt 0) { [void]$chunkLines.Append(",`n") }
        [void]$chunkLines.Append('"').Append($chunks[$i]).Append('"')
    }
    [void]$chunkLines.Append("`n}")

    $len = $inner.Length
    $loader = @"
local K={$keyLiteral}
$($chunkLines.ToString())
local n=#C
local o={}
local b=bit32.bxor
for i=1,n do
  local c=C[i]
  local k=K[n+1-i]
  local m=#c
  local t={}
  for j=1,m do
    t[j]=string.char(b(string.byte(c,j),(k+j*7)%256))
  end
  for a=1,math.floor(m/2) do
    t[a],t[m+1-a]=t[m+1-a],t[a]
  end
  o[i]=table.concat(t)
end
local d=table.concat(o)
local s=0
for i=1,#d,1 do
  s=(s+(string.byte(d,i)+1)*((i-1)%251+1))%2147483647
end
if s~=$acc or #d~=$len then
  error("build integrity check failed",0)
end
local f,e=loadstring(d)
if not f then
  error(e,0)
end
f()
"@

    [IO.File]::WriteAllText($Out, $loader, (New-Object Text.UTF8Encoding $false))
    Write-Host ("  wrapped   {0:N0} bytes -> {1:N0} bytes | {2} chunks" -f $inner.Length, (Get-Item -LiteralPath $Out).Length, $n)
}
if ($check -eq 'COMPILE FAILED') { exit 1 }
