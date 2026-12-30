-- Camera-independent integration with both sides of the escape line.
local Hunt=require(game.ReplicatedStorage.Hunt:Clone())
local n,margin,peak=0,math.huge,0
local function run(order,seed,origin,hz,speed,reaction,flare,expected)
 local z=origin
 local h=Hunt.new(order,seed,z,7,0)
 local dt=math.min(.06,1/hz)
 local result,stun
 for i=1,math.ceil(10/dt) do
  if h.free then
   if h.age>=h.ready+reaction then z-=h.sign*dt*speed end
   if flare and not h.flashAt and h.age>=h.ready+.24 then
    assert(not Hunt.flash(h,9.999))
    assert(Hunt.flash(h,10) and not Hunt.flash(h,100))
   end
  end
  result=Hunt.step(h,dt,z,4.7)
  if h.stun>.45 then stun=true end
  peak=math.max(peak,h.speed)
  if result then break end
 end
 assert(result==expected,("order %d variant %d, Z %.2f, %d Hz, %.1f/s delay %.2f pulse %s: %s vs %s gap %.3f"):format(order,seed,origin,hz,speed,reaction,tostring(flare),tostring(result),expected,h.gap))
 if expected=="escaped" then
  assert(not h.grab)
  margin=math.min(margin,h.gap-4.64)
 else
  assert(h.grab and h.age-h.grab>=Hunt.gripTime and h.grip==1)
  assert(not Hunt.flash(h,100))
 end
 if flare then assert(stun,"missing recoil") end
 assert(Hunt.step(h,dt,z,0)==expected)
 n+=1
end
for seed=0,5 do
 local ambush,boot=0,0
 for i=1,21 do
  local plan=Hunt.plan(i,seed)
  if plan.ambush then ambush+=1 assert(i==12 or i==13) end
  if plan.boot then boot+=1 end
  if plan.threshold then assert(i==17 and plan.threshold< -19 and plan.threshold> -30) end
 end
 assert(ambush==1 and boot==1)
 for _,hz in {15,20,30,45,60,90,120,144} do
  for _,row in {{7,30.01},{7,35},{17,Hunt.plan(17,seed).threshold-1},{12+seed%2,-36},{12+seed%2,-17}} do
   local i,z=table.unpack(row)
   run(i,seed,z,hz,19,.175,false,"escaped")
   run(i,seed,z,hz,22.8,.24,false,"escaped")
   run(i,seed,z,hz,19,.49,true,"escaped")
   run(i,seed,z,hz,0,0,false,"taken")
   run(i,seed,z,hz,11,0,false,"taken")
   run(i,seed,z,hz,0,0,true,"taken")
  end
 end
end
assert(peak>27 and margin>0)
return ("Hunt OK %d outcomes, 6 variants, 15-144 Hz. Peak %.2f, closest escape %.3f studs"):format(n,peak,margin)
