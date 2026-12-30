-- Turn toward the handset or the floor selector and look away again,
-- including the half-turn when backing into a lift. Gravity stays vertical.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(x) report.Value..=x.."\n" end
local function run()
 Run:UnbindFromRenderStep("NightDelivery")
 local L=passage
 local B=L.scene
 localOnly=true
 L.prepare(3,7,0)
 local count,checks,errors=0,0,0
 for _,hz in {18,30,60,120} do
  local dt=1/hz
  local peak,roll,jump=0,0,0
  local tag=""
  local function check(previous,label)
   local frame=Cam.CFrame
   local r=math.deg(math.abs(select(2,previous:ToObjectSpace(frame):ToAxisAngle())))
   if r>peak then peak=r tag=label end
   roll=math.max(roll,math.deg(math.asin(math.min(1,math.abs(frame.RightVector.Y)))))
   jump=math.max(jump,(previous.Position-frame.Position).Magnitude)
   checks+=1
   if checks%490==0 then Run.Heartbeat:Wait() end
  end
  for _,cab in {false,true} do
   local base=cab and B.ground.frame or L.site.door
   local panel=cab and B.cab.pad or B.gate.pad
   if cab then B.cab.model:PivotTo(base) end
   for _,tilt in {-1.23,0,1.26} do
    for _,angle in {-180,-179.99,-170,-92,-5,0,5,92,170,179.99,180} do
     for _,kind in cab and {"leave","travel","early"} or {"leave","early"} do
      L.cab=cab L.lobby=false L.stage=cab and "ready" or "idle"
      L.align=nil L.frame=B.ground.frame L.floor=0 L.dock=B.ground L.open=1
      local v=cab and V(-2.1,0,-1.23) or V(-2.19,0,8.7)
      local y,x=math.rad(angle),tilt
      local function original()
       return base*C(v+V(0,5.1,0))*A(0,y,0)*A(x,0,0)
      end
      Cam.CFrame=original()
      local label=("%s %d tilt %.2f %s"):format(cab and "cab" or "gate",angle,tilt,kind)
      if cab then L.key("E",nil,v) else L.dial() end
      assert(L.focus and panel.lamp.Enabled)
      for _=1,math.ceil((kind=="early" and .119 or .63)*hz) do
       local old=Cam.CFrame
       Cam.CFrame=original()
       L.view(Cam,dt,true)
       check(old,"approach "..label)
      end
      if kind~="early" then
       local k=panel.keys["7"].p
       local _,visible=Cam:WorldToViewportPoint(k.Position)
       assert(visible and Cam.CFrame.LookVector:Dot(panel.model:GetPivot().LookVector)>.9999,"pose "..label)
      end
      if cab and kind~="leave" then L.key("Seven","7",v) else L.key("M",nil,v) end
      assert(not L.focus and not panel.lamp.Enabled)
      for _=1,math.ceil(.73*hz) do
       local old=Cam.CFrame
       v,y,x=L.center(v,y,x,dt,true)
       Cam.CFrame=original()
       L.view(Cam,dt,true)
       check(old,"leave "..label)
       if not L.from and not L.align then break end
      end
      assert(not L.from and Cam.CFrame:FuzzyEq(original(),.0001),"reset "..label)
      count+=1
     end
    end
   end
  end
  pass(("%d Hz. Max %.2f deg/frame, roll %.3f, travel %.3f. %s"):format(hz,peak,roll,jump,tag))
  if roll>1 or peak*hz>920 then errors+=1 end
 end
 L.reset()
 pass(("%d turns, %d camera comparisons, %d rates over limit"):format(count,checks,errors))
 assert(errors==0,"panel camera")
end
task.wait(1)
local ok,e=pcall(run)
pass(ok and "COMPLETE" or "FAILED "..tostring(e))
