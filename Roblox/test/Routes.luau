local S=require(game.ReplicatedStorage.Story:Clone())
for _,code in {"0300000070100015072168","0600000631100065115260","2010485757085065535211"} do
 assert(S.code(assert(S.decode(code)))==code)
end
for _,bad in {-1,101,.01,0/0,math.huge,false,"0",{}} do
 local p=S.fresh()
 assert(not S.apply(p,1,"D",2,bad,10))
 assert(not S.apply(p,1,"R",nil,50,bad))
 assert(not S.apply(p,1,"clue",3,50,100))
end
local impossible=S.fresh()
impossible.mask=7
assert(not S.valid(impossible))
assert(not S.decode(S.code(impossible)))
local result={}
local function apply(p,a,arg)
 local i=#p.log+1
 local n=assert(S.apply(p,i,a,arg,85,65),a.." "..i)
 assert(S.valid(n))
 local code=S.code(n)
 assert(S.code(S.decode(code))==code)
 assert(not S.decode(code:sub(1,20).."99"))
 return n
end
for seed=0,5 do
 local p=S.fresh(seed)
 for i=1,20 do
  local first=S.message(p,i)
  assert(type(first)=="string" and #first>10)
  if i==6 or i==12 or i==14 or i==15 then assert(first~=S.orders[i][3]) end
  assert(S.shift(p)==math.ceil(i/3))
  if i==4 or i==10 or i==13 then
   local id=i==4 and 1 or i==10 and 2 or 3
   p=apply(p,"clue",id)
   assert(not S.apply(p,i,"clue",id,85,65))
  end
  if i==7 then
   result.seven=S.code(p)
   local r=apply(p,"R")
   assert(r.log:sub(-1)=="R" and r.cash==p.cash)
   assert(not S.apply(r,7,"D",36,85,65))
  end
  assert(not S.apply(p,i,"D",0,85,65))
  local money=p.cash
  p=apply(p,"D",S.orders[i][2])
  assert(p.cash==money+300)
  assert(not S.apply(p,i,"D",S.orders[i][2],85,65))
  if i%3==0 then
   assert(p.shop)
   if i==3 then
    p=apply(p,"light") p=apply(p,"cell")
    assert(p.upgrade and p.cash==200 and p.battery==100)
    assert(not S.apply(p,i+1,"light"))
   end
   p=apply(p,"next")
  end
 end
 result.last=S.code(p)
 assert(p.mask==7)
 for _,choice in {"D","R","B"} do
  local q=apply(p,choice,36)
  assert(q.log:sub(-1)==choice and S.endings[choice])
  assert(#apply(q,"reset").log==0)
 end
 p.mask=3
 assert(not S.apply(p,21,"B",36,85,65))
 assert(apply(p,"D",36) and apply(p,"R"))
end
-- No purchase, no fuel and no charge must still allow all three decisions.
-- Even a courier with no prior paid deliveries can bring back the evidence.
local free=0
for _,decision in {"D","R"} do
 local p=S.fresh(0)
 p.fuel=0 p.battery=0
 for i=1,20 do
  local clue=({[4]=1,[10]=2,[13]=3})[i]
  if clue then p=apply(p,"clue",clue) end
  p=apply(p,decision,S.orders[i][2])
  if p.shop then p=apply(p,"next") end
 end
 assert(p.mask==7 and p.battery==0 and not p.upgrade and not p.gear)
 p.fuel=0
 for _,choice in {"D","R","B"} do
  local q=apply(p,choice,36)
  assert(q.fuel==0 and q.battery==0)
  local expected=(decision=="D" and 6000 or 0)+(choice=="D" and 300 or 0)
  assert(q.cash==expected and S.revenue(q)==q.cash)
  assert(S.endings[q.log:sub(-1)] and S.code(S.decode(S.code(q)))==S.code(q))
  assert(not S.apply(q,22,"D",36,0,0))
  assert(not S.apply(q,22,"R",nil,0,0))
  if expected<2700 then assert(not S.apply(q,22,"ticket",nil,0,0)) end
  free+=1
 end
end
result.freeEndings=free
result.success=true
return result
