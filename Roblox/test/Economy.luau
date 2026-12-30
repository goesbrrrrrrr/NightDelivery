local S=require(game.ReplicatedStorage.Story:Clone())
local cockpit=require(game.ReplicatedStorage.Cockpit:Clone())
local cases=0
local function check(p)
 assert(S.valid(p))
 local code=S.code(p)
 local q=assert(S.decode(code),"unreadable "..code)
 assert(#code==22 and code==S.code(q))
 for _,k in {"log","shop","mask","fuel","battery","cash","seed","upgrade"} do
  assert(p[k]==q[k],k.." mismatch")
 end
 assert((p.gear or 0)==(q.gear or 0))
 cases+=1
 return q
end
local function buy(p,item)
 local q=S.apply(p,#p.log+1,item.id,nil,100,100)
 if S.owns(p,item.id) or p.cash<item.price then
  assert(not q,"bought twice or not enough money")
  return p
 end
 assert(q and q.cash==p.cash-item.price and S.owns(q,item.id))
 assert(not S.apply(q,#q.log+1,item.id,nil,100,100))
 return check(q)
end
for seed=0,5 do
 for subset=0,127 do
  local p=S.fresh(seed)
  p.shop=true p.log=string.rep("D",18) p.mask=subset%8
  p.fuel=math.floor(subset*100/127) p.battery=100-p.fuel p.cash=5400
  for i,item in S.goods do
   if bit32.btest(subset,2^(i-1)) then p=buy(p,item) end
  end
  local c=S.owns(p,"coffee")
  local week=check(assert(S.apply(p,19,"next",nil,p.fuel,p.battery)))
  for i=19,21 do
   local action=if i==21 and week.mask==7 then "B" elseif seed%2==1 then "R" else "D"
   assert(not S.apply(week,i,"bag",nil,100,100))
   week=check(assert(S.apply(week,i,action,S.orders[i][2],48,19)))
   assert(S.owns(week,"coffee")== (i<21 and c))
  end
  assert(not S.apply(week,22,"brakes",nil,100,100))
  local after=buy(week,S.goods[7])
  local reset=check(assert(S.apply(after,22,"reset",nil,0,0)))
  assert(not reset.gear and not reset.upgrade and reset.cash==0)
 end
 task.wait()
end
local p=S.fresh(0) p.log=string.rep("R",3) p.shop=true p.battery=1
for _,item in S.goods do assert(buy(p,item)==p) end
p.gear=1 assert(not S.valid(p))
p.gear=32 assert(not S.valid(p))
local function brake(upgrade)
 local p=Vector3.new(0,0,-200)
 local v=41
 for i=1,60 do p,_,_,v=cockpit.advance(p,0,0,v,1/60,0,0,true,41,upgrade) end
 return -p.Z-200
end
local normal,upgraded=brake(false),brake(true)
assert(math.abs(upgraded/normal-2/3)<.001)
return ("OK: %d checkpoints; 128 baskets x 6 seeds; braking %.2f -> %.2f studs"):format(cases,normal,upgraded)
