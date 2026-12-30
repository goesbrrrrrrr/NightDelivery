-- Test the route printer, kerbs, live steering and parking assist at all junctions.
local storage=game:GetService("ReplicatedStorage")
local roads=require(storage.Roads)
local cockpit=require(storage.Cockpit:Clone())
local story=require(storage.Story:Clone())
local V=Vector3.new
local ends={V(0,0,9)}
for _,n in roads.ids do
 local site=roads.blocks[n]
 assert((site.door*V(0,0,3)-story.house(n)).Magnitude<.01)
 assert(roads.onFoot(site.address))
 table.insert(ends,site.stop)
end
for i,q in story.orders do
 assert(q[2]<=roads.blocks[q[1]].floors*4)
 assert(#story.call(i).code<=4)
end
local pairs,probes,turns=0,0,0
for _,a in ends do
 for _,b in ends do
  local p=a
  for _,q in roads.route(a,b) do
   local delta=q-p
   assert(math.min(math.abs(delta.X),math.abs(delta.Z))<.01,"diagonal through yard")
   for k=0,math.ceil(delta.Magnitude) do
    local offset=p+delta*k/math.max(1,math.ceil(delta.Magnitude))
    assert(roads.clear(offset,7.7,7.7) and roads.onFoot(offset),"route off asphalt "..tostring(offset))
    probes+=1
   end
   p=q
  end
  assert((p-b).Magnitude<.1)
  pairs+=1
 end
end
local corners=0
for _,position in {V(-156,0,-380),V(0,0,-380),V(-156,0,-146),V(0,0,-146)} do
 for _,side in {-1,1} do
  local from=side==1 and V(position.X==0 and -1 or 1,0,0) or V(0,0,position.Z==roads.south and -1 or 1)
  local to=side==-1 and V(position.X==0 and -1 or 1,0,0) or V(0,0,position.Z==roads.south and -1 or 1)
  for _,rate in {15,20,30,60,120} do
   local p=position+from*20
   local yaw=math.atan2(from.X,from.Z)
   local wheel,toSpeed=0,12
   local direction=(-from):Cross(to).Y
   for k=1,5*rate do
    local left=(p-position):Dot(from)
    local current=Vector3.new(-math.sin(yaw),0,-math.cos(yaw))
    local error=math.atan2(current:Cross(to).Y,current:Dot(to))
    local control=left<=13 and math.abs(error)>.15 and math.sign(error) or 0
    local travelled,impact
    p,yaw,wheel,toSpeed,travelled,impact=cockpit.advance(p,yaw,wheel,toSpeed,1/rate,-control,toSpeed<12 and 1 or 0,false,12)
    assert(impact==0 and roads.clear(p,0,0),"kerb "..tostring(p))
    if (p-position):Dot(to)>24 then break end
   end
   assert((p-position):Dot(to)>24 and math.abs((p-position):Dot(from))<9)
   corners+=1
  end
 end
end
for _,item in {{-156,-218,0},{-156,-308,0},{-99,-380,1},{-72,-146,1}} do
 for _,heading in {0,math.pi} do
  for lateral=-12,12,3 do
   local angle=heading+item[3]*math.pi/2
   local p=V(item[1],0,item[2])+CFrame.Angles(0,angle,0).RightVector*lateral
   local plan=assert(cockpit.turnaround(p,angle,0))
   for tick=0,337 do
    local q,rotation,_,_,done=cockpit.follow(plan,tick/60)
    assert(q and roads.clear(q,0,0))
    if done then
     assert(math.cos(rotation-angle)<-.99999)
     turns+=1 break
    end
   end
  end
 end
end
assert(turns==72 and corners==40)
return ("OK %d road pairs, %d footprint samples, %d turns at 15–120 Hz, %d reversals on the extension"):format(pairs,probes,corners,turns)
