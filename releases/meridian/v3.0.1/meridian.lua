-- built 2026-12-09 16:48
local K=111
local B=[==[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]==]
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