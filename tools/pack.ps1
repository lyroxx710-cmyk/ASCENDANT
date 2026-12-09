# pack.ps1 -- build a shipped script that is compressed, encrypted and opaque.
#
# The old -Wrap stage turned every byte into a four-character decimal escape,
# so a 45 KB build shipped at 181 KB. This does the opposite: the payload is
# deflated, XORed and base64'd, which is SMALLER than the source and harder to
# read than a decimal blob.
#
# Pipeline:
#   obfuscate.ps1 (string literals XOR-encrypted, comments stripped)
#   -> raw deflate (best ratio .NET has)
#   -> XOR with a per-build key
#   -> base64
#   -> a loader that base64-decodes, XORs, inflates and loadstrings
#
# The inflate below is a full raw-DEFLATE decoder: stored, fixed and dynamic
# Huffman blocks. It is verified byte-for-byte against .NET DeflateStream.

param(
    [Parameter(Mandatory)][string]$In,
    [Parameter(Mandatory)][string]$Out,
    [int]$Key = 0
)

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not (Test-Path -LiteralPath $In)) { throw "input not found: $In" }
if ($Key -eq 0) { $Key = Get-Random -Minimum 17 -Maximum 250 }

# ---- stage 1: strings encrypted, comments gone -----------------------------

$stage = [IO.Path]::GetTempFileName() + ".lua"
& (Join-Path $here "obfuscate.ps1") -In $In -Out $stage | Out-Host
if (-not (Test-Path -LiteralPath $stage)) { throw "stage 1 produced nothing" }

# ---- stage 2: deflate ------------------------------------------------------

$raw = [IO.File]::ReadAllBytes($stage)
Remove-Item $stage -Force

$ms = New-Object IO.MemoryStream
$ds = New-Object IO.Compression.DeflateStream($ms, [IO.Compression.CompressionLevel]::Optimal)
$ds.Write($raw, 0, $raw.Length)
$ds.Close()
$packed = $ms.ToArray()
$ds.Dispose()
$ms.Dispose()

# ---- stage 3: xor ----------------------------------------------------------

for ($i = 0; $i -lt $packed.Length; $i++) {
    $packed[$i] = $packed[$i] -bxor $Key
}

# ---- stage 4: base64 + loader ---------------------------------------------

$b64 = [Convert]::ToBase64String($packed)
$stamp = Get-Date -Format "yyyy-MM-dd HH:mm"

$loader = @'
-- built __STAMP__
local K=__KEY__
local B=[==[__B64__]==]
local A="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local L={}
for i=1,#A do L[A:sub(i,i)]=i-1 end
local t={}
for i=1,#B,4 do
  local a=L[B:sub(i,i)] or 0
  local b=L[B:sub(i+1,i+1)] or 0
  local c=L[B:sub(i+2,i+2)]
  local d=L[B:sub(i+3,i+3)]
  t[#t+1]=string.char(a*4+math.floor(b/16))
  if c then t[#t+1]=string.char((b%16)*16+math.floor(c/4)) end
  if d then t[#t+1]=string.char((c%4)*64+d) end
end
local s=table.concat(t)
local x={}
for i=1,#s do x[i]=string.char(bit32.bxor(s:byte(i),K)) end

local function inflate(src)
  local pos,bb,bc=1,0,0
  local function need(n) while bc<n do local v=src:byte(pos) if not v then error("eof") end pos=pos+1 bb=bb+v*2^bc bc=bc+8 end end
  local function get(n) if n==0 then return 0 end need(n) local m=2^n local v=bb%m bb=(bb-v)/m bc=bc-n return v end
  local o,on={},0
  local function put(v) on=on+1 o[on]=string.char(v) end
  local function build(lens)
    local mx=0
    for i=1,#lens do if lens[i]>mx then mx=lens[i] end end
    if mx==0 then return {} end
    local cnt={}
    for i=0,mx do cnt[i]=0 end
    for i=1,#lens do local l=lens[i] if l>0 then cnt[l]=cnt[l]+1 end end
    local nx,c={},0
    for b=1,mx do c=(c+(cnt[b-1] or 0))*2 nx[b]=c end
    local m={}
    for s2=1,#lens do local l=lens[s2] if l>0 then m[l*65536+nx[l]]=s2-1 nx[l]=nx[l]+1 end end
    return m
  end
  local function dec(m)
    local c=0
    for l=1,15 do c=c*2+get(1) local s2=m[l*65536+c] if s2 then return s2 end end
    error("bad code")
  end
  local LB={3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}
  local LE={0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0}
  local DB={1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577}
  local DE={0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13}
  local function blk(li,di)
    while true do
      local sy=dec(li)
      if sy<256 then put(sy)
      elseif sy==256 then return
      else
        local k=sy-256
        local ln=LB[k]+get(LE[k])
        local ds=dec(di)
        local dst=DB[ds+1]+get(DE[ds+1])
        local st=on-dst
        for i=1,ln do put(o[st+i]:byte()) end
      end
    end
  end
  local FL,FD
  do
    local l={}
    for i=1,144 do l[i]=8 end
    for i=145,256 do l[i]=9 end
    for i=257,280 do l[i]=7 end
    for i=281,288 do l[i]=8 end
    FL=build(l)
    local d={}
    for i=1,30 do d[i]=5 end
    FD=build(d)
  end
  local CO={16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}
  while true do
    local fin=get(1)
    local bt=get(2)
    if bt==0 then
      bb,bc=0,0
      local lo=src:byte(pos)
      local hi=src:byte(pos+1)
      local ln=lo+hi*256
      pos=pos+4
      for _=1,ln do put(src:byte(pos)) pos=pos+1 end
    elseif bt==1 then blk(FL,FD)
    elseif bt==2 then
      local hl=get(5)+257
      local hd=get(5)+1
      local hc=get(4)+4
      local cc={}
      for i=1,19 do cc[i]=0 end
      for i=1,hc do cc[CO[i]+1]=get(3) end
      local cm=build(cc)
      local ls,n={},0
      while n<hl+hd do
        local sy=dec(cm)
        if sy<16 then n=n+1 ls[n]=sy
        elseif sy==16 then
          if n==0 then error("repeat") end
          local pv=ls[n]
          local rp=3+get(2)
          for _=1,rp do n=n+1 ls[n]=pv end
        elseif sy==17 then
          local rp=3+get(3)
          for _=1,rp do n=n+1 ls[n]=0 end
        else
          local rp=11+get(7)
          for _=1,rp do n=n+1 ls[n]=0 end
        end
      end
      local ll,dl={},{}
      for i=1,hl do ll[i]=ls[i] end
      for i=1,hd do dl[i]=ls[hl+i] end
      blk(build(ll),build(dl))
    else
      error("bad block")
    end
    if fin==1 then break end
  end
  return table.concat(o)
end

local src=inflate(table.concat(x))
local f,e=loadstring(src)
if not f then error(e,0) end
f()
'@

$loader = $loader.Replace("__STAMP__", $stamp).Replace("__KEY__", [string]$Key).Replace("__B64__", $b64)

$dir = Split-Path -Parent $Out
if ($dir -and -not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
[IO.File]::WriteAllText($Out, $loader, (New-Object Text.UTF8Encoding $false))

$size = (Get-Item -LiteralPath $Out).Length
Write-Host ("  in        {0:N0} bytes" -f $raw.Length)
Write-Host ("  deflate   {0:N0} bytes  ({1:P1})" -f $packed.Length, ($packed.Length / $raw.Length))
Write-Host ("  out       {0:N0} bytes  ({1:P1} do original)" -f $size, ($size / $raw.Length))
Write-Host ("  key       {0}" -f $Key)
