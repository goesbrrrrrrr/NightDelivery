-- Automated rehearsal in an isolated Studio client with the normal game clock.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function run()
 Run:UnbindFromRenderStep("PreviewLens")
 Run:UnbindFromRenderStep("NightDelivery")
 local count=0
 local dt=1/30
 local function frame(n)
  for _=1,n or 1 do
   rehearsal.aim(dt)
   render(dt)
   count+=1
   if count%10==0 then Run.Heartbeat:Wait() end
  end
 end
 local function pass(s) report.Value..=s.."\n" end
 local function home()
  assert(modal=="rehearsal" and rehearsal.view.Visible and motion.mask)
  assert(not chase and not dread.shock and not motion.double and not H.hud.Visible and not scenes.running)
  assert(not workspace.Terrain.NightReflection.PointLight.Enabled and not workspace.Terrain.WetEdge.Rim.Enabled)
  assert(workspace.Terrain.TestKey.PointLight.Enabled)
  assert(not car["Rear glass"]:FindFirstChild("Condensation"))
 end
 local function waitFor(test,seconds)
  for _=1,math.ceil(seconds/dt) do frame() if test() then return end end
  error(("Waiting at %d, position %.2f %.2f, mode %s"):format(index,pos.X,pos.Z,tostring(modal)))
 end
 local function dropped() return dread.shock end
 frame(6) home()
 for _,l in rehearsal.view:GetDescendants() do
  if l:IsA("TextLabel") or l:IsA("TextButton") then assert(l.TextFits,"clipped "..l.Text) end
 end
 local old=H.volume
 press("V") assert(H.volume~=old)
 press("M") assert(not H.motion)
 press("M") assert(H.motion)
 for i,row in rehearsal.list do
  if i==1 then press("One") elseif i==10 then press("Zero")
  else press("Down") press("E") end
  assert(index==row[2] and modal==nil and not rehearsal.view.Visible,"choice "..i)
  assert(not workspace.Terrain.TestKey.PointLight.Enabled and localOnly)
  assert(not workspace.Terrain.TestFloor.PointLight.Enabled)
  assert(math.abs(hall.Tube2.Lamp.Brightness-.41)<.001,"preview lighting retained")
  frame(3)
  if i==1 then
   assert(driving and behind)
   held.Q=true frame(22) assert(motion.mask)
   frame(24) assert(not motion.mask and car["Rear glass"]:FindFirstChild("Condensation"))
  elseif i==2 or i==7 or i==8 then
   if i==7 or i==8 then press("E") end
   held.W=true held.LeftShift=true
   waitFor(function() return chase end,2)
   press("F") assert(chase.flashAt)
   waitFor(function() return not chase end,6)
   assert(panic and inside and pos.Z==2 and battery==90,"missed escape "..i)
  elseif i==3 then
   held.W=true
   waitFor(function() return not district.power end,2)
   assert(motion.mask)
  elseif i==4 then
   assert(motion.mask)
   held.Right=true
   waitFor(function() return not motion.mask end,1)
  elseif i==5 then
   assert(watch and not watch.noticed)
   held.Up=true frame(5) held.Up=nil
   waitFor(function() return not watch end,2)
  elseif i==14 then
   assert(not inside and not driving and carry and q[1]==18 and q[2]==27)
   press("E") frame(9)
   press("Five") press("Backspace") frame(2)
   assert(passage.focus=="gate" and passage.value=="")
   press("Two") press("Seven") press("E")
   waitFor(function() return passage.stage=="street" end,5)
   held.W=true
   waitFor(function() return passage.lobby and passage.site.door:PointToObjectSpace(pos).Z< -13 end,3)
   held.W=nil press("E")
   waitFor(function() return passage.stage=="ready" end,6)
   held.W=true
   waitFor(function() return passage.cab and pos.Z< -3 end,2)
   held.W=nil press("Four")
   waitFor(function() return passage.stage=="risk" end,8)
   waitFor(function() return modal=="lost" end,12)
   assert(not motion.mask and H.body.Text==passage.loss(pos,true,true))
   assert(H.body.Text:find("Повтори доставку") and H.body.TextFits)
   press("E") frame(3)
   assert(not modal and not passage.cab and not inside and select(2,interaction())=="call")
  elseif i==13 then
   assert(driving and not head and motion.mask and event==3)
   waitFor(function() return not ignition end,3.5)
   assert(H.goal.Text=="Выйди с коробкой у дома 15" and H.goal.TextFits,"stale parking prompt")
   frame(66) assert(motion.mask,"turned before the headlights")
   press("H") frame(9)
   assert(head and not H.toast.Visible and motion.mask and workspace.Terrain.NightReflection.PointLight.Brightness>1)
   waitFor(function() return not motion.mask end,1)
   assert(speed==0 and head and not chase and not dread.shock)
  elseif i==10 then
   assert(motion.double)
   held.Right=true frame(9) held.Right=nil
   waitFor(function() return motion.double and motion.double.look>.92 end,2)
  else
   held.W=true
   waitFor(dropped,2)
   frame(10) assert(motion.mask,"no attack "..i)
  end
  table.clear(held) press("R") frame(4)
  assert(index==row[2] and not modal and not chase and not dread.shock,"restart "..i)
  press("P") frame(2) assert(modal=="pause")
  press("Backspace") frame(3) home()
  pass(("%02d %s OK"):format(i,row[1]))
 end
 pass(("COMPLETE %d playable scenes, %d frames. Restart, pause, case selection and cleanup OK."):format(#rehearsal.list,count))
end
task.wait(.8)
local ok,e=pcall(run)
if not ok then report.Value..="FAILED "..tostring(e) end
