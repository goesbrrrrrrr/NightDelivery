-- Shared Studio journey driver. Observe the live game, send virtual inputs,
-- and let the production client handle every transition and collision.
local function awaitState(label,seconds,done)
 local deadline=now+seconds
 local limit=os.clock()+seconds*4+8
 while not done() do
  if now>=deadline or os.clock()>limit then
   error(("#%02d timeout %s at %s yaw %.2f, %s %.2fs floor %s, %s, %s"):format(index,label,tostring(pos),yaw,passage.stage,passage.age,tostring(passage.floor),tostring(modal),H.prompt.Text))
  end
  tickFrame()
 end
 clearKeys()
end
local function useAs(id)
 local what,action=interaction()
 assert(id==action,("At #%02d expected %s, got %s %s at %s"):format(index,id,tostring(action),tostring(what),tostring(pos)))
 hit("E")
end
local function road(target)
 assert(driving,"no driver")
 clearKeys()
 awaitState("ignition",4,function() return not ignition end)
 -- Opposite doors can share a stop. A lateral snap onto the lane centre
 -- is a map hint, not a request to turn across the road.
 if (auto-target).Magnitude<2.8 and math.abs(speed)<.05 then return end
 local legs={}
 for _,waypoint in roads.route(auto,target) do
  local last=legs[#legs]
  local leg=waypoint-(last and last.stop or auto)
  if leg.Magnitude>2.8 then
   local angle
   if math.abs(leg.X)>math.abs(leg.Z) then angle=-math.sign(leg.X)*pi/2
   else angle=leg.Z<0 and 0 or pi end
   if last and last.angle==angle then last.stop=waypoint
   else table.insert(legs,{stop=waypoint,angle=angle}) end
  end
 end
 local deadline=now+60
 local impactAtStart=lastImpact
 local response=.06
 local function step(gas,wheel,brake,reverse)
  if now>=deadline or modal then
   error(("Timeout #%02d at %s heading %.2f, goal %s"):format(index,tostring(auto),heading,tostring(target)))
  end
  clearKeys()
  if gas~=0 then held[gas>0 and "W" or "S"]=true end
  if wheel~=0 then held[wheel>0 and "A" or "D"]=true end
  held.Space=brake
  held.Q=reverse
  local before=now
  tickFrame()
  response=math.max(now-before,.971*response)
  if lastImpact~=impactAtStart then
   error(("Collision #%02d at %s toward %s"):format(index,tostring(auto),tostring(target)))
  end
 end
 local function difference(a,b) return math.atan2(math.sin(a-b),math.cos(a-b)) end
 local course=legs[1].angle
 if math.cos(course-heading)<0 then
  -- Same three-point manoeuvre on the transverse streets as on Mira.
  local side=(auto-legs[1].stop):Dot(A(0,heading,0).RightVector)>=0 and 1 or -1
  local radius=6.2/math.tan(.65)
  for leg=1,3 do
   local gear=leg==2 and -1 or 1
   local wheel=gear*side
   local turnGoal=course-side*(3-leg)*pi/3
   while math.abs(steer-wheel*.65)>.01 do step(0,wheel,true,gear<0) end
   while true do
    local left=side*difference(turnGoal,heading)*radius
    local v=math.abs(speed)
    if left<=.08 and v<.001 then break end
    local limit=math.clamp(4*left,1.8,10)
    step(v<limit and left>.08 and gear or 0,wheel,left<v*v/128+v*.087+.04,gear<0)
   end
  end
  while math.abs(steer)>.001 do step(0,0,true) end
  assert(math.abs(difference(course,heading))<.07,"turn incomplete")
  record(("Turn #%02d at %.1f, %.1f, forward / reverse / forward, error %.2f deg"):format(index,auto.X,auto.Z,math.deg(difference(course,heading))))
 end
 local decel=S.owns(p,"brakes") and 96 or 64
 for i,leg in legs do
  local last=i==#legs
  local axis=A(0,leg.angle,0)
  local aligned=false
  while not modal do
   local delta=auto-leg.stop
   local distance=-delta:Dot(axis.LookVector)
   local offset=delta:Dot(axis.RightVector)
   if last then
    if distance<1.6 and math.abs(speed)<.001 then
     assert(math.abs(distance)<2 and math.abs(offset)<1.1 and math.abs(difference(leg.angle,heading))<.18,
      ("Missed stop #%02d at %s heading %.2f, goal %s"):format(index,tostring(auto),heading,tostring(target)))
     break
    end
   elseif distance<11.15 then break end -- leave room for steering travel and the turning circle
   if math.abs(difference(leg.angle,heading))<.15 then aligned=true end
   local aim=leg.angle+(aligned and math.clamp(offset/14,-.35,.35) or 0)
   -- Allow for the slowest steering rate in Cockpit.advance (3.2 rad/s).
   -- Release to neutral before pressing the opposite key on a long frame.
   local err=difference(aim,heading)-speed/6.2*steer*math.abs(steer)/(2*3.2)
   local wheel=math.sign(err)
   if math.abs(err)<.004+speed*math.max(.00048,.205*response^2) or steer*err<0 then wheel=0 end
   local stopping=speed*speed/(2*decel)+speed*.125
   local brake=distance<stopping+(last and 25 or 13) and speed>(last and 15 or 13)
   if last and distance<stopping+.18 then brake=true end
   local coast=(distance<(last and 28 or 21) or not aligned) and speed>11.8
   step((brake or coast) and 0 or 1,wheel,brake)
  end
 end
 clearKeys()
 if #legs>1 then record(("Route #%02d to %.0f, %.0f via %d junctions"):format(index,target.X,target.Z,#legs-1)) end
end

local function walkToward(v)
 local localDelta=A(0,yaw,0):VectorToObjectSpace(v-pos)
 clearKeys()
 if math.abs(localDelta.X)>.59 then held[localDelta.X>0 and "D" or "A"]=true end
 if math.abs(localDelta.Z)>.59 then held[localDelta.Z>0 and "S" or "W"]=true end
 held.LeftShift=localDelta.Magnitude>2
end
local function onFoot(x,z)
 local v=V(x,0,z)
 awaitState("walk to "..tostring(v),10,function()
  if math.abs(pos.X-x)<=.92 and math.abs(pos.Z-z)<=.92 then return true end
  walkToward(v)
 end)
end
local function carSide(t)
 return car:GetPivot():PointToObjectSpace(t).X<0 and -6 or 6
end
local function aroundCar(x,z)
 local t=car:GetPivot()*V(x,0,z)
 onFoot(t.X,t.Z)
end
local function fromCar(t)
 useAs("leave")
 local side=carSide(t)
 if carSide(pos)~=side then
  aroundCar(-side,10.5)
  aroundCar(side,10.5)
 end
 aroundCar(side,0)
 onFoot(t.X,t.Z)
end
local function startDrive()
 if index%3~=1 then
  local side=carSide(pos)
  aroundCar(side,0)
  if not S.owns(p,"bag") then aroundCar(side,9.9) aroundCar(0,9.9) end
 end
 if not S.owns(p,"bag") then useAs("take") end
 useAs("drive")
 assert(driving and carry)
 if not head then hit("H") end
end
local byDigit={}
for k,v in digits do byDigit[v]=k end
local function stage(name)
 awaitState(name,12,function() return passage.stage==name end)
end
local function liftTo(floor)
 useAs("summon")
 assert(passage.stage=="waiting" and not passage.cab)
 stage("ready")
 assert(passage.open==1 and not passage.cab)
 local destination=floor==0 and V(11,0,2) or passage.site.door*V(0,0,-23)
 awaitState("board lift",4,function()
  if passage.cab then return true end
  walkToward(destination)
 end)
 assert(not inside and not passage.lobby)
 hit("E") assert(passage.focus=="cab")
 waitGame(.33)
 hit(byDigit[tostring(floor)])
 assert(passage.stage=="closing" and passage.cab)
 stage("riding")
 assert(passage.open==0 and not inside)
 stage("ready")
 assert(passage.cab and passage.floor==floor and passage.open==1)
 held.W=true
 awaitState("exit lift",6,function() return not passage.cab and not passage.lobby end)
end
local function enterHouse(ten)
 local site=roads.blocks[q[1]]
 road(site.stop)
 fromCar(site.door*V(0,0,8))
 useAs("call")
 assert(passage.stage=="dial" and passage.focus=="gate")
 waitGame(.32)
 if index==5 or index==16 then
  hit("One") hit("E")
  stage("breath") stage("dial")
  assert(not passage.unlocked and passage.attempts==1 and passage.value=="")
  record("Intercom "..index.." OK")
 end
 for digit in S.call(index).code:gmatch(".") do hit(byDigit[digit]) end
 hit("E")
 assert(passage.stage=="ring" and not passage.unlocked)
 stage("street")
 assert(passage.unlocked and not inside)
 local lobby=site.door*V(0,0,-13)
 onFoot(lobby.X,lobby.Z)
 assert(passage.lobby and not passage.cab)
 liftTo(level)
 assert(inside and carry and not returning)
 assert(passage.dock==(ten and passage.scene.ten or passage.scene.landing),"wrong landing")
 onFoot(0,ten and 32 or 2)
end
local function leaveHouse(i)
 onFoot(0,2)
 awaitState("return to lift",5,function() return hold<=0 and passage.stage=="idle" and not dread.shock end)
 assert(inside and returning and not carry)
 liftTo(0)
 assert(not inside and not passage.active() and index==(i%3==0 and i or i+1),"return from house "..i)
 aroundCar(carSide(pos),0)
end
