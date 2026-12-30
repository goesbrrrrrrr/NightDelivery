-- Isolated client. Drive the real render callback at a repeatable frame
-- interval, including the camera, lamps, both post-capture paths and UI.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function run()
 Run:UnbindFromRenderStep("NightDelivery")
 localOnly=true
 local dt=1/30
 local frames=0
 local function frame(n)
  for i=1,n or 1 do
   render(dt)
   frames+=1
   if frames%13==0 then Run.Heartbeat:Wait() end
  end
 end
 local function load(index,seed,bag)
  local cp=S.fresh(seed)
  cp.log=string.rep("D",index-1)
  cp.cash=300*(index-1)
  if bag then cp.gear=2 cp.cash-=1100 end
  assert(save("restore",S.code(cp)))
  resume() H.phone.Visible=false hold=0
  table.clear(held) frame(2)
 end
 local function arrive(i,seed,bag)
  load(i,seed,bag)
  auto=passage.site.stop placeCar()
  carry=true enter() hold=0
  if i==17 then pos=V(1.7,0,plan.threshold-.01)
  elseif i==7 then pos=V(0,0,32.2) press("E")
  else pos=V(-4,0,-35) press("E") end
  frame()
 end
 local function waitFor(test,seconds)
  local due=now+seconds
  repeat frame() until test() or now>=due
  assert(test(),"timeout at #"..index)
 end
 local function escaped() return not chase end
 for seed=0,5 do
  for _,i in {7,17,12+seed%2} do
   H.motion=seed%2==0
   arrive(i,seed)
   local paid=p.cash
   waitFor(function() return chase~=nil end,1)
   assert(not modal and not H.hud.Visible and not H.phone.Visible)
   battery=0 press("F") assert(not flash and not chase.flashAt)
   press("J") press("R") press("M") press("G") press("E")
   assert(not modal and not H.phone.Visible and not H.map.Visible)
   local snapshot=Cam.CFrame
   local age=chase.age
   press("P") frame(8)
   assert(modal=="pause" and chase.age==age and Cam.CFrame==snapshot)
   press("P")
   held.LeftShift=true held.W=true held.Q=true
   waitFor(function() return chase and chase.glance>.98 end,3)
   assert(Cam.CFrame.LookVector.Z*chase.sign>.72,"look back")
   local from=pos.Z
   frame(7)
   assert((from-pos.Z)*chase.sign>3.9,"Q changed movement")
   held.Q=nil
   waitFor(escaped,4)
   table.clear(held)
   assert(inside and panic and scared and pos.Z==2 and H.hud.Visible)
   assert(p.cash==paid and battery==0)
   assert(town.Visitor.Hood:GetPivot().Y< -60)
   assert(not workspace.Terrain.NightReflection.PointLight.Enabled)
  end
 end
 pass("18 escapes. Q during sprint, zero charge, pause, controls, full and reduced motion")
 H.motion=true
 arrive(17,4)
 battery=10
 press("F") press("F")
 assert(chase.flashAt and battery==0 and not flash)
 held.Q=true
 waitFor(function() return chase.stun>.9 end,3)
 local here=chase.z
 frame(6) assert(math.abs(chase.z-here)<.05)
 local cost=battery
 press("F") assert(battery==cost)
 held.LeftShift=true held.W=true
 waitFor(escaped,4)
 assert(inside and carry and battery==0)
 pass("One pre-armed flash, exact cost, visible recoil and recovery")
 local stops=0
 for _,hz in {18,30,60,90} do
  dt=1/hz
  for _,i in {7,17,12,13} do
   arrive(i,i%2)
   waitFor(function() return chase~=nil end,1)
   press("F") held.LeftShift=true held.Q=true held.S=true
   waitFor(function() return chase.free and chase.stun>.9 end,3)
   local where=chase.z
   while chase.age<chase.ready+.5 do
    frame()
    assert(not chase.grab,"grabbed during flash")
    assert(chase.sign*(chase.z-pos.Z)>4.63,"player passed through the Visitor")
    assert(math.abs(chase.z-where)<.025,"pushed visitor")
   end
   assert(chase.gap<4.66 and chase.stun>.6,"missed contact")
   local stopped=pos.Z
   held.S=nil held.W=true
   frame(2)
   assert((stopped-pos.Z)*chase.sign>.3,"stuck after contact")
   stops+=1
  end
 end
 dt=1/30
 pass(("%d blocked reverse sprints during a flash. No camera or body crossing. Escape controls restored."):format(stops))
 -- After a capture the box must pass through the same gate and real lift
 -- as on the original delivery. A second trip must not replay floor ten.
 local byDigit={}
 for key,value in digits do byDigit[value]=key end
 local function retry()
  local function stage(name)
   waitFor(function() return passage.stage==name end,12)
  end
  pos=passage.site.door*V(0,0,8) yaw=passage.site.angle pitch=0
  frame(20) press("E") frame(16)
  assert(passage.focus=="gate" and not inside)
  for digit in S.call(index).code:gmatch(".") do press(byDigit[digit]) frame(2) end
  press("E") stage("street")
  assert(passage.unlocked and not inside)
  held.W=true
  waitFor(function() return passage.lobby and select(2,interaction())=="summon" end,4)
  held.W=nil press("E") stage("ready")
  held.W=true
  waitFor(function() return passage.cab end,1.8)
  held.W=nil press(byDigit[tostring(level)]) stage("riding") stage("ready")
  assert(passage.dock==passage.scene.landing and passage.floor==level)
  held.W=true
  waitFor(function() return inside end,2)
  held.W=nil
 end
 local closest=20
 for _,i in {7,17,12,13} do
  for _,bag in {false,true} do
   H.motion=not bag
   arrive(i,i%2,bag)
   local paid,log=p.cash,p.log
   waitFor(function() return chase and chase.grab end,4)
   press("F") assert(battery==100 and not chase.flashAt)
   frame(12)
   local heldAt=Cam.CFrame
   press("P") frame(8) assert(Cam.CFrame==heldAt and chase.grab)
   press("P") frame()
   for _=1,20 do
    frame()
    local d=Cam.CFrame:PointToObjectSpace(motion.mask)
    closest=math.min(closest,-d.Z)
    assert(-d.Z>.62 and math.abs(d.X)<.7 and math.abs(d.Y)<1,"camera cut inside mask")
   end
   waitFor(escaped,2)
   assert(panic and not carry and not flash and battery==80 and H.hud.Visible)
   assert(paid==p.cash and p.log==log)
   if i==12 or i==13 then
    assert(returning and inside and pos.Z== -39,"paid delivery")
    pos=V(-4,0,-35) frame(25) press("E")
    assert(paid==p.cash and p.log==log and not chase)
   else
    assert(not inside and not returning and near(auto,12))
    frame(26) press("E")
    assert(carry and driving==bag,"cannot retrieve box")
    if driving then press("E") end
    retry()
    assert(inside and carry and pos.Z<6,"cannot retry")
    pos=V(4,0,-35) frame(5) press("E")
    assert(not chase and p.cash==paid+300 and p.log==log.."D","retry payment")
   end
  end
 end
 pass(("8 captures. Grip camera clearance %.2f, pause, 4 real intercom and lift retries with/without organizer, no duplicate payment"):format(closest))
 H.motion=true
 for seed=0,5 do
  for _,i in {9,14,15} do
   if Hunt.plan(i,seed).boot then
    load(i,seed)
    auto=V(0,0,goal.Z) placeCar() pos=auto+V(-5.65,0,0)
    carry=true press("E") frame(7)
    assert(driving and behind and motion.mask)
    local spot=town.Visitor.Spine:GetPivot().Position
    held.Q=true frame(15)
    assert(motion.mask and Cam.CFrame.LookVector:Dot((motion.mask-Cam.CFrame.Position).Unit)>.8,"rear glass")
    held.W=true
    while ignition do frame(1) end
    frame(37)
    assert(not motion.mask and (auto-spot).Magnitude>14.1,"followed the car")
   end
  end
 end
 pass("6 rear-window encounters in the parked car, departure and cleanup")
 load(16,0) carry=true enter() hold=0 pos=V(0,0,-12)
 frame(4) assert(motion.mask,"no corridor figure")
 frame(95) assert(not motion.mask)
 pass("Crossing figure left the corridor")
 pass("COMPLETE")
end
task.wait(1)
local ok,e=pcall(run)
if not ok then pass("FAILED "..tostring(e)) end
