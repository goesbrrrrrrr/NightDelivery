-- In a copy of the game only. Reproduce a live animation frame at 30 Hz
-- and hold it for Studio's screenshot tool. No replacement lighting or poses.
local control=Instance.new("StringValue") control.Name="Preview" control.Parent=workspace
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
Run:UnbindFromRenderStep("NightDelivery")
local function frames(count)
 for i=1,count do
  render(1/30)
  if i%12==0 then Run.Heartbeat:Wait() end
 end
end
local function pose(command)
 local key,sec,variant=command:match("^(%S+)%s*([%d%.]*)%s*(%d*)")
 local order=({road=15,verge=15,trap=7,glass=4,boot=9,pass=16,returning=12,shock=10,echo=19,shade=2,vacant=2,night=3,torch=3,street=14,lift=5,parcel=14,paper=20,black=11})[key] or 17
 local seed=tonumber(variant) or 0
 local data=S.fresh(seed) data.log=string.rep("D",order-1) data.cash=(order-1)*300
 localOnly=true
 assert(save("restore",S.code(data))) resume()
 table.clear(held) H.phone.Visible=false hold=0 now=40
 H.motion=key~="still"
 if key=="road" or key=="verge" then
  frames(1)
  auto=V(-2.2,0,goal.Z+14) heading=0 placeCar() pos=auto+V(-5.65,0,0)
  carry=true use() head=false
  frames(53)
  if key=="road" then press("H") end
 elseif key=="street" then
  auto=V(0,0,goal.Z) placeCar() pos=V(6,0,goal.Z+1) yaw=-pi*.5 carry=true
 elseif key=="boot" then
  auto=V(0,0,goal.Z) heading=0 placeCar() pos=auto+V(-5.65,0,0)
  carry=true use() head=true
  frames(31) held.Q=true
 elseif key=="glass" then
  local cf=town.Block12:GetPivot()
  pos=cf:PointToWorldSpace(V(-7,0,24))
  local d=watch.root:PointToWorldSpace(V(0,8.52,1.14))-pos-V(0,5.1,0)
  yaw=math.atan2(-d.X,-d.Z) pitch=math.asin(d.Unit.Y)
 else
  carry=true enter() hold=0
  if key=="trap" then pos=V(0,0,32) use()
  elseif key=="pass" then pos=V(0,0,-13)
  elseif key=="shade" or key=="vacant" then
   pos=V(-1.6,0,-9) yaw=.015
   if key=="vacant" then
    frames(8)
    local direction=motion.mask-Cam.CFrame.Position
    yaw=math.atan2(-direction.X,-direction.Z) pitch=math.asin(direction.Unit.Y)
    frames(7) assert(not motion.mask)
    yaw=.015 pitch=0
   end
  elseif key=="echo" then pos=V(-2.2,0,-9) yaw=-.16
  elseif key=="shock" then pos=V(-.45,0,plan.strikeAt-.1)
  elseif key=="lift" or key=="parcel" or key=="paper" then
   assert(plan.shock==key,"no "..key.." for seed "..seed)
   local slot=(q[2]-1)%4+1
   pos=V(slot%2==1 and -4 or 4,0,slot>2 and -35 or -13)
   use() assert(returning)
   frames(17)
   pos=V(-.25,0,-6) yaw=pi
  elseif key=="black" then pos=V(0,0,-23)
  elseif key=="night" or key=="torch" then pos=V(0,0,-16) yaw=.24 flash=key=="torch"
  elseif key=="returning" then pos=V(-4,0,-35) use()
  else
   pos=V(.65,0,plan.threshold-.3)
   if key=="lit" then flash=true end
  end
  if key=="run" or key=="evade" then held.W=true held.LeftShift=true held.Q=true end
  if key=="brace" or key=="flash" then held.Q=true end
  if key=="flash" then frames(13) press("F") end
  if key=="evade" then frames(13) press("F") end
 end
 frames(math.floor((tonumber(sec) or .76)*30+.5))
 Run.Heartbeat:Wait()
 local data=chase and (" %.2f sec gap %.2f grip %.2f peek %.2f"):format(chase.age,chase.gap,chase.grip,chase.glance) or ""
 if dread.shock then data..=(" shock %s @ %.3f"):format(dread.shock.kind,now-dread.shock.t-dread.shock.delay) end
 if motion.double then data..=" turn "..tostring(motion.double.look) end
 local eye=Cam.CFrame
 local mask=motion.mask and eye:PointToObjectSpace(motion.mask) or V()
 return ("READY %s%s | %.2f %.2f %.2f"):format(command,data,mask.X,mask.Y,mask.Z)
end
control.Changed:Connect(function(value)
 report.Value="RENDERING"
 local ok,r=pcall(pose,value)
 report.Value=ok and r or "FAILED "..tostring(r)
end)
task.wait(1)
control.Value="surge .74"
