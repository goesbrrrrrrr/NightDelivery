-- Show the road encounter from both directions without teleporting the
-- vehicle during the shot. Use the actual beam, blade poses and camera.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function check()
 Run:UnbindFromRenderStep("NightDelivery")
 localOnly=true
 local dt=1/30
 local frames=0
 local wipes,heard=0,0
 local original,crossed=sound.play,cockpit.crossed
 sound.play=function(id,...)
  if id=="joint" then heard+=1 end
  return original(id,...)
 end
 cockpit.crossed=function(...)
  local swept=crossed(...)
  if swept then wipes+=1 end
  return swept
 end
 local function tick(n)
  for _=1,n or 1 do
   render(dt)
   frames+=1
   if frames%13==0 then Run.Heartbeat:Wait() end
  end
 end
 local function new(i,sign,d,drive)
  local cp=S.fresh(i==15 and 0 or 3)
  cp.log=string.rep("D",i-1) cp.cash=300*(i-1)
  assert(save("restore",S.code(cp))) resume()
  H.phone.Visible=false hold=0
  table.clear(held) tick()
  assert(event==3 and not seen and not plan.boot)
  auto=roads.blocks[q[1]].stop+V(0,0,d*sign)
  heading=sign==1 and 0 or pi
  placeCar()
  carry=true pos=auto+V(-5.65,0,0)
  if drive then use() hold=0 end
  head=false
  wipes=0 heard=0
 end
 local function finish()
  assert(not motion.mask and not workspace.Terrain.NightReflection.PointLight.Enabled and not workspace.Terrain.WetEdge.Rim.Enabled)
  assert(not modal and not chase and not dread.shock and p.cash==300*(index-1))
 end
 local total,closest,peak=0,math.huge,0
 for _,hz in {18,30,60,90} do
  dt=1/hz
  for _,i in {15,18} do
   for _,sign in {1,-1} do
    for _,mode in {true,false} do
     H.motion=mode
     new(i,sign,22,true)
     tick(math.ceil(1.63*hz))
     assert(driving and motion.mask and heard==0 and not head,"early turn")
     local from=town.Visitor.Hood:GetPivot()
     local start=auto
     press("H") tick(math.ceil(.29*hz))
     assert(motion.mask and heard==1 and head and not H.toast.Visible,"no response to light")
     local nowFacing=town.Visitor.Hood:GetPivot()
     local _,angle=from:ToObjectSpace(nowFacing):ToAxisAngle()
     local _,on=Cam:WorldToViewportPoint(motion.mask)
     assert(on and math.abs(angle)>.52,"face did not turn into view")
     local before=car.Wiper1:GetPivot()
     press("P") tick(3)
     assert(modal=="pause" and before:FuzzyEq(car.Wiper1:GetPivot()) and motion.mask,"pause")
     press("P")
     local shown=math.ceil(.29*hz)
     while motion.mask and shown<hz*1.5 do tick() shown+=1 end
     assert(wipes==1,("missed wipe %d %d %d %s %.3f"):format(hz,i,sign,tostring(mode),shown*dt))
     assert(heard==1 and auto==start and head and speed==0)
     finish()
     total+=1
     closest=math.min(closest,shown*dt) peak=math.max(peak,shown*dt)
    end
   end
  end
 end
 pass(("%d blade crossings at 18, 30, 60 and 90 Hz, both directions, both verges, both camera settings. On screen after H %.2f-%.2f s."):format(total,closest,peak))
 local fast=0
 closest=math.huge
 H.motion=true
 for _,hz in {18,30,60,90} do
  dt=1/hz
  for _,i in {15,18} do
   for _,sign in {-1,1} do
    new(i,sign,35,true)
    while ignition do tick() end
    head=true speed=41 held.W=true
    local money=p.cash
    for n=1,math.ceil(hz*1.31) do
     tick()
     if motion.mask then
      closest=math.min(closest,(auto-motion.mask).Magnitude)
      assert(math.abs(speed-41)<.02 and not turn and not modal and p.cash==money)
     end
    end
    assert(heard==1 and driving and speed>40.9 and not panic)
    table.clear(held)
    finish() fast+=1
   end
  end
 end
 pass(("%d drive-bys at top speed. Closest visible face to vehicle centre %.2f. No control changes."):format(fast,closest))
 dt=1/30
 new(15,1,22,true)
 head=true H.phone.Visible=true
 tick(345) assert(heard==0 and motion.mask,"consumed while reading")
 H.phone.Visible=false tick(9) assert(heard==1 and motion.mask)
 held.Q=true tick(39) table.clear(held) finish()
 new(15,1,22,false)
 pos=V(6,0,goal.Z+22) yaw=.28
 tick(16)
 assert(not driving and motion.mask and heard==0)
 press("F") tick(8) assert(flash and heard==1 and motion.mask)
 tick(21) finish()
 new(18,-1,22,true)
 tick(6) assert(motion.mask)
 press("P") press("N") press("E") tick(3)
 assert(modal=="intro" and not motion.mask and not workspace.Terrain.NightReflection.PointLight.Enabled)
 sound.play=original cockpit.crossed=crossed
 pass("SMS, rear glance, pedestrian flashlight and menu cleanup OK.")
 pass("COMPLETE")
end
task.wait(1.1)
local ok,e=pcall(check)
if not ok then pass("FAILED "..tostring(e)) end
