-- Isolated client only. Use build_test.py sightings for the two reported views.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function line(s) report.Value..=s.."\n" end
local function verify()
 Run:UnbindFromRenderStep("NightDelivery")
 -- Independent of the dispatcher's first read and a randomized save seed.
 -- The three consecutive blocks now exercise all three window variants.
 localOnly=true
 assert(save("restore",S.code(S.fresh(0))))
 close()
 hold=0
 local root=car:GetPivot()
 local function visible() return town.Visitor.Hood:GetPivot().Y>0 end
 local vertices={}
 -- A rotated bounding box includes empty space outside the curled fingers.
 -- Use the actual fixed mesh for contact, and the solid corners for parts.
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
 local high=car.Cabin.Position.Y+car.Cabin.Size.Y/2
 local cast=RaycastParams.new()
 cast.FilterType=Enum.RaycastFilterType.Include
 cast.FilterDescendantsInstances={car}
 local free,low=0,math.huge
 for _,angle in {-.65,0,.65} do
  cockpit.update(car,1/60,0,angle,true,false,now)
  local eye=root:PointToWorldSpace(V(-1.43,4.27,.55))
  for _,o in car.Steering:GetChildren() do
   if o.Name=="Grip" then
    local hit=workspace:Raycast(eye,o.Position-eye,cast)
    assert(hit and hit.Instance:IsDescendantOf(car.Steering),"Rim blocked by "..(hit and hit.Instance.Name or "nil"))
    low=math.min(low,o.Position.Y)
    free+=1
   end
  end
 end
 assert(free==90 and low>high+.3)
 line(("Rim %d/90, minimum centre above carpet %.3f"):format(free,low-high))
 for i,id in {12,13,16} do
  index=i+3 level=math.ceil(S.orders[index][2]/4)
  local block=town["Block"..id]
  local cf=block:GetPivot()
  local room=block.WatchRoom
  local target=room:GetPivot():PointToWorldSpace(V(0,8.52,1.14))
  local here=cf:PointToWorldSpace(V(-7,5.1,24))
  local off=cf:PointToWorldSpace(V(19,5.1,7))
  local dt=1/30
  local depth,foot,tip=100,100,100
  local function frames(n,cam)
   for i=1,n do
    Cam.CFrame=cam
    now+=dt
    if watch then updateWatch(dt) end
    motion.update(dt,now,false,nil,false,cam,0,true)
    if i%6==0 then Run.Heartbeat:Wait() end
    local model=visible() and town.Visitor
    if model and i%3==1 then
     for _,name in {"Hood","Gaze","Nape","Jaw","Claw1","Claw-1","Hook1","Hook-1","Index1","Index-1","Ring1","Ring-1","Little1","Little-1","Lid1","Lid-1","Wrist1","Wrist-1","Boot1","Boot-1"} do
      for _,p in model[name]:GetChildren() do
       if p.Name~="Joint" then
        local m=cf:ToObjectSpace(p.CFrame)
        for _,vertex in points(p) do
         local pt=m*vertex
         depth=math.min(depth,-pt.Z)
         if name:sub(1,4)=="Boot" then
          foot=math.min(foot,pt.Y-10.43)
         else tip=math.min(tip,pt.Y-10.43) end
        end
       end
      end
     end
    end
   end
  end
  beginWatch(block)
  frames(15,CFrame.lookAt(here,here+cf.ZVector))
  assert(watch and not watch.noticed and visible(),"away")
  frames(20,CFrame.lookAt(off,target))
  assert(watch and not watch.noticed,"through a wall")
  H.phone.Visible=true
  frames(18,CFrame.lookAt(here,target))
  assert(watch and not watch.noticed,"through SMS")
  H.phone.Visible=false
  frames(6,CFrame.lookAt(here,target))
  assert(watch and not watch.noticed,"short glance")
  frames(15,CFrame.lookAt(here,target))
  assert(watch and watch.noticed and watch.reaction>.5,"gaze "..id)
  frames(29,CFrame.lookAt(here,target))
  assert(not watch and not room.Bulb.Lamp.Enabled and not visible(),"release")
  for _,o in town.Visitor:GetDescendants() do
   if o:IsA("BasePart") then assert(o.Position.Y< -60,"visible parked limb") end
  end
  line(("Block %d gaze OK, facade gap %.3f, sole %.4f, claw %.4f"):format(id,depth,foot,tip))
  assert(depth>.335 and math.abs(foot)<.003 and tip>-.003,"room clearance")
  plan={shown=true} -- Window-only fixture skips startOrder and its hallway events.
  beginWatch(block)
  frames(2,CFrame.lookAt(here,target))
  enter()
  assert(not watch and not room.Bulb.Lamp.Enabled and not visible(),"stairs cleanup")
  inside=false hold=0
 end
 line("COMPLETE")
end
task.wait(1)
local ok,e=pcall(verify)
if not ok then line("FAILED "..tostring(e)) end
