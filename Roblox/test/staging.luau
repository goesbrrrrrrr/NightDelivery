-- Run after the current place has loaded in an isolated Studio client.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function check()
 Run:UnbindFromRenderStep("NightDelivery")
 localOnly=true
 local dt=1/30
 local frames=0
 local function tick(n)
  for _=1,n or 1 do
   render(dt)
   frames+=1
   if frames%13==0 then Run.Heartbeat:Wait() end
  end
 end
 local rig=town.Visitor
 assert(rig:GetAttribute("Detail")=="Mesh" and rig:GetAttribute("Triangles")==58746,"full mesh expected for this test")
 local count,eyes=0,0
 local offsets={}
 for _,bone in rig:GetChildren() do
  local surface=bone:FindFirstChild("Sculpt")
  assert(surface and surface:IsA("MeshPart") and surface.Massless and not surface.Anchored)
  assert(not surface.CanTouch and not surface.CanCollide and not surface.CanQuery)
  assert(surface.AssemblyRootPart==bone.PrimaryPart and surface.Size.Magnitude>.01,bone.Name)
  offsets[bone]=bone:GetPivot():ToObjectSpace(surface.CFrame)
  for _,o in bone:GetChildren() do
   if o.Name=="Pin light" then eyes+=1 end
  end
  count+=1
 end
 assert(count==27 and eyes==2,"rig "..count.." "..eyes)
 pass(("High detail: %d coupled meshes, %d eye glints, %d triangles"):format(count,eyes,rig:GetAttribute("Triangles")))
 local uniform={}
 local triangles=0
 local courier=town.Courier
 assert(courier:GetAttribute("Detail")=="Mesh" and courier:GetAttribute("Triangles")==1015,"uniform expected")
 local cloth,panels,boxFaces=0,0,0
 for _,bone in courier:GetChildren() do
  for _,o in bone:GetChildren() do
   if o:IsA("BasePart") and o~=bone.PrimaryPart then
    panels+=1
    if o:IsA("MeshPart") then
     assert(o.Name=="Uniform" and o.Massless and not o.Anchored and not o.CanCollide and not o.CanTouch and not o.CanQuery)
     assert(o.AssemblyRootPart==bone.PrimaryPart and o.Size.Magnitude>.01,bone.Name)
     uniform[bone]=bone:GetPivot():ToObjectSpace(o.CFrame)
     triangles+=#o.MeshContent.Object:GetFaces()
     cloth+=1
    elseif o.Shape==Enum.PartType.Wedge then
     assert(bone.Name=="Case","leftover panel "..bone.Name)
     boxFaces+=1
    end
   end
  end
 end
 assert(cloth==13 and triangles==1015 and panels==287 and boxFaces==4)
 pass(("Courier: %d surfaces, %d triangles, %d visible parts including the package"):format(cloth,triangles,panels))
 local function connections()
  Run.Heartbeat:Wait()
  for bone,base in uniform do
   local where=bone:GetPivot():ToObjectSpace(bone.Uniform.CFrame)
   assert(where:FuzzyEq(base,.0006),"detached fabric "..bone.Name)
  end
  for bone,base in offsets do
   local where=bone:GetPivot():ToObjectSpace(bone.Sculpt.CFrame)
   assert(where:FuzzyEq(base,.0006),"detached "..bone.Name)
  end
 end
 local dispatch=town.Dispatch.Handset.CFrame
 local stock=town.Office.Glass.Color
 local watchRoom=town.Block12.WatchRoom
 local total=0
 for _,mode in {true,false} do
  H.motion=mode
  for _,i in {1,4,7,10,13,16,19} do
   for _,skip in {false,true} do
    local cp=S.fresh(0) cp.log=string.rep("D",i-1) cp.cash=300*(i-1)
    cp.shop=i>1
    assert(save("restore",S.code(cp)),"save")
    if i>1 then resume() assert(modal=="shop") else menu() end
    press("E")
    assert(scenes.running and index==i and not H.phone.Visible,"missing prologue "..i)
    local time=scenes.current[1]
    local first=math.floor((time-.64)*30)
    if i==4 then first=94 elseif i==10 then first=126 end
    tick(first)
    assert(scenes.running and town:FindFirstChild("Take"),"missing stage")
    if i==4 or i==10 then
     assert(motion.mask,"no visitor "..i)
     local pos,visible=Cam:WorldToViewportPoint(motion.mask)
     assert(visible and pos.Y>Cam.ViewportSize.Y*.11 and pos.Y<Cam.ViewportSize.Y*.84,"face off screen "..i.." "..tostring(pos))
     connections()
    elseif i==19 then
     assert(scenes.double and town.Courier.Hood:GetPivot().Y>3 and scenes.clock.Text=="04:44")
    end
    press("P")
    local t,cf=scenes.t,Cam.CFrame
    tick(6)
    assert(scenes.paused and scenes.t==t and Cam.CFrame:FuzzyEq(cf),"camera changed while paused")
    if skip then press("Space") else press("P") tick(math.ceil((time-t)*30)+1) end
    tick(2)
    assert(not scenes.running and not scenes.paused and not town:FindFirstChild("Take"))
    assert(not scenes.double and not motion.mask and not scenes.reading and rig.Hood:GetPivot().Y< -60)
    assert(town.Dispatch.Handset.CFrame:FuzzyEq(dispatch) and town.Office.Glass.Color==stock)
    assert(H.phone.Visible and H.sms.Text==S.message(p,i) and H.hud.Visible)
    assert((watch~=nil)==(i==4) and watchRoom.Bulb.Lamp.Enabled==(i==4),"window state after prologue")
    assert(p.cash==cp.cash and index==i,"progress")
    if i==10 then
     local book=town:FindFirstChild("LostBook")
     assert(book,"missing passenger seat book")
     local localPose=car:GetPivot():ToObjectSpace(book:GetPivot())
     press("E") press("E") assert(driving)
     held.W=true while ignition do tick(1) end tick(46) table.clear(held)
     assert(speed>3,"car did not move")
     assert(car:GetPivot():ToObjectSpace(book:GetPivot()):FuzzyEq(localPose,.0005),"notebook slid")
     press("B") assert(not modal and not S.has(p,2))
     held.Space=true tick(36) table.clear(held)
     assert(math.abs(speed)<2)
     press("B") assert(modal=="note" and S.has(p,2) and not book.Parent)
     press("E")
    elseif town:FindFirstChild("LostBook") then error("book left behind") end
    hideVisitor()
    total+=1
   end
  end
  pass(("%d takes: normal end, pause, skip, seat prop, driver clue, SMS and light restoration. Motion=%s"):format(total,tostring(mode)))
 end
 pass("COMPLETE")
end
task.wait(1)
local ok,e=pcall(check)
if not ok then pass("FAILED "..tostring(e)) end
