-- built 2026-12-09 16:45
local K=49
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