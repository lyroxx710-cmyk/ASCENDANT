<#
    obfuscate.ps1 -- string-literal encryption for the PRISM loader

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
      .\tools\obfuscate.ps1 -In src\PRISM.lua -Out releases\v5.17.1\PRISM.lua
      .\tools\obfuscate.ps1 -In src\PRISM.lua -Out out.lua -KeepComments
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
$prelude = @"
-- built $stamp | key $Key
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

# Whole-file wrap: the result of the two stages above is XORed byte by byte and
# written as decimal escapes, so no identifier, keyword or string survives in
# the file. A tiny loader decodes it and hands it to loadstring.
if ($Wrap) {
    $inner = [IO.File]::ReadAllBytes($Out)
    $wrapKey = Get-Random -Minimum 1 -Maximum 256
    $sb = New-Object System.Text.StringBuilder
    foreach ($b in $inner) {
        [void]$sb.Append('\' + (($b -bxor $wrapKey)).ToString('000'))
    }
    $loader = @"
-- wrapped $stamp | key $wrapKey
local K=$wrapKey
local B="$($sb.ToString())"
local t={}
for i=1,#B do t[i]=string.char(bit32.bxor(string.byte(B,i),K)) end
local f,err=loadstring(table.concat(t))
if not f then error("decode failed: "..tostring(err),0) end
f()
"@
    [IO.File]::WriteAllText($Out, $loader, (New-Object Text.UTF8Encoding $false))
    Write-Host ("  wrapped   {0:N0} bytes -> {1:N0} bytes (key {2})" -f $inner.Length, (Get-Item -LiteralPath $Out).Length, $wrapKey)
}

if ($check -eq 'COMPILE FAILED') { exit 1 }
