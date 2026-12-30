-- Targeted client fixtures for shadows, the courier double and false attacks.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function check()
 Run:UnbindFromRenderStep("NightDelivery")
 localOnly=true
 local dt=1/30
 local frames=0
 local function tick(count)
  for i=1,count or 1 do
   render(dt)
   frames+=1
   if frames%13==0 then Run.Heartbeat:Wait() end
  end
 end
 local function arrive(i,seed)
  local cp=S.fresh(seed)
  cp.log=string.rep("D",i-1) cp.cash=300*(i-1)
  assert(save("restore",S.code(cp))) resume()
  H.phone.Visible=false hold=0
  table.clear(held) tick()
  carry=true enter() hold=0
 end
 local cases,appearances,peak,nearest=0,0,0,math.huge
 for seed=0,5 do
  local strikes=0
  for i=1,21 do
   local beat=Hunt.plan(i,seed)
   if beat.shock then
    assert(not beat.boot and not beat.shadow and not beat.ambush)
    strikes+=1
    H.motion=seed%2==0
    arrive(i,seed)
    if beat.shock=="stairs" then
     yaw=0 pos=V(-.34,0,beat.strikeAt-.38)
    else
     local slot=(q[2]-1)%4+1
     pos=V(slot%2==1 and -4 or 4,0,slot>2 and -35 or -13)
     press("E") assert(returning)
     tick(15)
     yaw=pi pos=V(.25,0,-6)
    end
    local money,log,parcel=p.cash,p.log,carry
    local before=pos
    tick()
    assert(dread.shock and dread.shock.kind==beat.shock and not chase,"no strike "..i)
    local view=Cam.CFrame
    local appeared=false
    held.W=true held.LeftShift=true
    for j=1,38 do
     if not dread.shock then break end
     if j==8 then
      local old=Cam.CFrame
      press("P") tick(5)
      assert(modal=="pause" and Cam.CFrame==old)
      press("P") press("J") press("R") press("E") press("M")
      assert(not modal and not H.phone.Visible)
     end
     tick()
     if dread.shock and motion.mask then
      appeared=true
      local at=Cam.CFrame:PointToObjectSpace(motion.mask)
      if H.motion then nearest=math.min(nearest,-at.Z) end
      assert(-at.Z>.54,"lens passed the mask")
      assert(town.Visitor.Gaze:GetPivot().Y>=200,"eyes not rigged")
      if not H.motion then assert(Cam.CFrame:FuzzyEq(view),"unexpected reduced-motion cut") end
      peak=math.max(peak,math.abs(at.X))
     end
    end
    table.clear(held)
    assert(appeared and not dread.shock and not motion.mask and not plan.shock,"stuck beat")
    assert(pos==before and H.hud.Visible and p.log==log and p.cash==money and carry==parcel)
    tick(6) assert(not dread.shock,"repeated")
    cases+=1
   elseif beat.shadow then
    arrive(i,seed)
    yaw=pi tick(8) assert(motion.mask,"missing silhouette")
    local d=motion.mask-Cam.CFrame.Position
    yaw=math.atan2(-d.X,-d.Z) pitch=math.asin(d.Unit.Y)
    H.phone.Visible=true tick(9)
    assert(motion.mask,"noticed through SMS")
    H.phone.Visible=false
    if seed%2==1 then press("F") end
    tick(7)
    assert(not motion.mask,"silhouette stayed in view")
    assert(not workspace.Terrain.NightReflection.PointLight.Enabled)
    yaw=pi tick(6) assert(not motion.mask,"reappeared after glance")
    appearances+=1
   end
  end
  assert(strikes==4)
 end
 pass(("%d scares, 6 variants, both camera settings; closest mask %.2f, max offset %.2f. No payment, input or pause regressions."):format(cases,nearest,peak))
 pass(("%d shadows. Peripheral vision, phone, gaze, beam and cleanup OK."):format(appearances))
 H.motion=true
 arrive(2,0)
 pos=V(-.58,0,-13) yaw=pi
 press("M") assert(H.phone.Visible)
 tick(282)
 assert(motion.mask,"missed shadow while reading")
 press("M") assert(not H.phone.Visible)
 local toFace=motion.mask-Cam.CFrame.Position
 yaw=math.atan2(-toFace.X,-toFace.Z) pitch=math.asin(toFace.Unit.Y)
 tick(5)
 assert(not motion.mask,"close gaze at eyes did not register")
 arrive(2,0) yaw=pi tick(268)
 assert(not motion.mask,"unobserved shadow did not time out")
 pass("9.4 s SMS protected the silhouette, gaze near the eyes and normal timeout OK.")
 for _,hz in {18,20,24,30,45,60,90,120,144} do
  dt=1/hz
  arrive(2,0)
  pos=V(-1.7,0,-9)
  tick(2)
  assert(motion.mask,"no silhouette before sweep")
  held.Right=true tick(math.ceil(.42*hz))
  assert(not motion.mask,"missed arrow sweep at "..hz)
 end
 dt=1/30
 pass("Gaze sweeps by arrow key at 18, 20, 24, 30, 45, 60, 90, 120 and 144 Hz.")
 arrive(19,3) tick(22)
 assert(motion.double and motion.double.look>0,"double did not turn")
 local courier=town.Courier
 local case=courier.Case:GetPivot()
 local at=courier.Hood:GetPivot().ZVector
 tick(17)
 assert(motion.double.look>.98 and courier.Hood:GetPivot().ZVector:Dot(at)<.85,"no turn")
 assert((courier.Case:GetPivot().Position-case.Position).Magnitude<.3,"case turned with head")
 yaw=pi tick(5)
 assert(not motion.double and courier.Hood:GetPivot().Y< -60)
 pass("Double turned without moving the parcel; looked away, courier hidden.")
 arrive(10,0) pos=V(0,0,-24) tick(8) assert(dread.shock)
 press("P") press("N") press("E") tick(2)
 assert(modal=="intro" and not dread.shock and not motion.mask)
 assert(not workspace.Terrain.NightReflection.PointLight.Enabled)
 pass("Menu clears the scare and the light.")
 pass("COMPLETE")
end
task.wait(1)
local ok,e=pcall(check)
if not ok then pass("FAILED "..tostring(e)) end
