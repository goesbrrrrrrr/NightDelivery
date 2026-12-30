-- Isolated client. Drive the real render callback at a repeatable frame
-- interval, including the camera, lamps, both post-capture paths and UI.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function test()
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
 local vertices={}
 local function points(p)
  if vertices[p] then return vertices[p] end
  local list={}
  if p:IsA("MeshPart") then
   local mesh=p.MeshContent.Object
   assert(mesh and mesh:IsA("EditableMesh"),"missing local geometry")
   for _,id in mesh:GetVertices() do table.insert(list,mesh:GetPosition(id)) end
  else
   for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
    if not (p.Shape==Enum.PartType.Wedge and y>0 and z<0) then
     table.insert(list,V(x,y,z)*p.Size*.5)
    end
   end end end
  end
  vertices[p]=list
  return list
 end
 local glass=car["Rear glass"]
 local boot=car.Boot
 local rig=town.Visitor
 local hands={}
 for _,s in {-1,1} do
  for _,joint in {"Wrist","Claw","Index","Hook","Ring","Little"} do
   local limb=rig[joint..s]
   for _,o in limb:GetChildren() do
    if o:IsA("BasePart") and o.Transparency<.999 then
     table.insert(hands,{limb,o,points(o),limb:GetPivot():ToObjectSpace(o.CFrame),s})
    end
   end
  end
 end
 local count=0
 local contact={[-1]=100,[1]=100}
 local nearest=math.huge
 local function measure()
  local win=glass.CFrame
  for _,e in hands do
   local limb,part,list,initial,side=table.unpack(e)
   local cf=limb:GetPivot()*initial
   local where=win:ToObjectSpace(cf)
   local bumper=boot.CFrame:ToObjectSpace(cf)
   for _,point in list do
    local v=where*point
    local d=v.Z-glass.Size.Z*.5
    if math.abs(v.X)<=glass.Size.X*.5 and math.abs(v.Y)<glass.Size.Y*.5 then
     contact[side]=math.min(contact[side],d)
     if d<-.005 then error(("pane crossed %s at %.5f, %.3f"):format(limb.Name,d,now)) end
    end
    local w=bumper*point
    if math.abs(w.X)<=boot.Size.X*.5 and math.abs(w.Z)<=boot.Size.Z*.5 then
     nearest=math.min(nearest,w.Y-boot.Size.Y*.5)
     if w.Y<boot.Size.Y*.5-.005 then error(("trunk crossed %s at %.5f"):format(limb.Name,w.Y)) end
    end
   end
  end
  count+=1
 end
 local base=sound.play
 local hit
 sound.play=function(key,...)
  if key=="rake" and driving then hit=(hit or 0)+1 end
  return base(key,...)
 end
 local function park(i,seed,angle)
  load(i,seed)
  pos=auto+V(-5.65,0,0) carry=true press("E")
  while ignition do frame(1) end
  auto=roads.blocks[q[1]].stop heading=angle placeCar() frame(4)
  assert(driving and behind and motion.mask,"no visitor")
  hit=0 held.Q=true
 end
 for i,hz in {20,30,60,90} do
  dt=1/hz
  for _,motionOn in {false,true} do
   H.motion=motionOn
   local angle=.04*(i-2)
   park(9,0,angle)
   contact[-1],contact[1]=100,100
   local checked=0
   for _=1,math.ceil(hz*1.72) do
    frame()
    if not motion.mask then break end
    measure()
    if rearView>.97 then
     local seen=Cam.CFrame:PointToObjectSpace(motion.mask)
     assert(seen.Z< -1 and math.abs(seen.Y)<1.17,"off axis")
     assert(not H.cross.Visible and not H.box.Visible,"view blocked")
     checked+=1
    end
   end
   pass(("%d Hz, motion %s, nearest left/right %.4f, %.4f. %d impact(s)."):format(hz,tostring(motionOn),contact[1],contact[-1],hit))
   assert(checked>=4 and hit==1 and not motion.mask and contact[1]<.058 and contact[-1]<.058)
   local residue=glass:FindFirstChild("Condensation")
   assert(residue and #residue:GetChildren()>=10,"missing claw marks")
   local trace=residue:GetChildren()[1]
   local alpha=trace.BackgroundTransparency
   press("P") frame(8)
   assert(modal and trace.BackgroundTransparency==alpha,"trace advanced on pause")
   press("P") held.W=true frame(3)
   assert(residue.Parent==glass and alpha<1,"mark detached")
   if i==1 then
    frame(math.ceil(hz*3.5))
    assert(not residue.Parent,"trace did not wash away")
   else
    press("P") press("N") press("E") frame(2)
    assert(modal=="intro" and not residue.Parent,"trace survived menu")
   end
   assert(not workspace.Terrain.NightReflection.PointLight.Enabled and not workspace.Terrain.WetEdge.Rim.Enabled)
  end
 end
 dt=1/30 H.motion=true
 for _,key in {"W","S"} do
  park(9,0,0)
  held[key]=true frame(31)
  assert(not motion.mask and hit==0 and not glass:FindFirstChild("Condensation"),"departing vehicle")
 end
 sound.play=base
 pass(("%d frames, %d active parts. Minimum clearance above trunk %.4f. Both departure directions clear."):format(count,#hands,nearest))
 pass("Claw traces follow the pane, freeze on pause, wash away and clear on exit.")
 pass("COMPLETE")
end
task.wait(1)
local ok,e=pcall(test)
if not ok then pass("FAILED "..tostring(e)) end
