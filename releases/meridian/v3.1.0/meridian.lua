-- built 2026-12-09 18:15
local K=115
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