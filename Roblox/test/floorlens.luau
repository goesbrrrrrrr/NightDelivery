-- Reach, jambs and sight lines in the new wrong-floor encounter. Use
-- the live part corners or EditableMesh vertices in each joint's frame.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(x) report.Value..=x.."\n" end
local function inspect()
 Run:UnbindFromRenderStep("NightDelivery")
 close()
 localOnly=true
 -- JOINT CLOUD
 local B=passage.scene
 local actor=require(RS.BlackFloor)
 local floor=B.dark
 local basis=floor.frame
 local near=math.abs(Cam.NearPlaneZ)
 local height=near*math.tan(math.rad(41))
 local width=height*(21/9)
 local radius=V(width,height,near).Magnitude
 for _,joint in sets do
  local r=0
  for _,point in joint.verts do r=math.max(r,point.Magnitude) end
  joint.radius=r
 end
 local worst,where,errors={},{},{}
 local total,starts,measured,t=0,0,0,0
 local function mark(kind,gap,joint,tag,b)
  if not worst[kind] or gap<worst[kind] then
   worst[kind]=gap
   where[kind]=tag.." "..joint.." "..(b and tostring(b) or "")
  end
  if gap<-.001 then
   errors[kind]=(errors[kind] or 0)+1
   if errors[kind]<=3 then pass(tag.." "..joint.." "..kind.." "..string.format("%.3f",gap)) end
  end
 end
 local function sample(tag)
  local lens=Cam.CFrame
  local eye=basis:PointToObjectSpace(lens.Position)
  if eye.Z> -1.32 and eye.Z<.55 then mark("Camera",2.68-radius-math.abs(eye.X),"eye",tag,eye) end
  for _,joint in sets do
   local world=joint.model:GetPivot()
   local inHall=basis:ToObjectSpace(world)
   local r=joint.radius
   local cf=lens:ToObjectSpace(world)
   local testLens=cf.Position.Magnitude-r-radius<.5
   local jamb=inHall.Z-r<.42 and inHall.Z+r> -1.24
   local enclosed=inHall.Z-r<0
   local foot=inHall.Y-r<.4
   if not (testLens or jamb or foot or enclosed and inHall.Y+r>9) then continue end
   local lo,hi=V(200,200,200),V(-200,-200,-200)
   local lintel,side,floor,ceiling=999,999,999,999
   local lintelPt,sidePt,floorPt,ceilingPt
   for _,point in joint.verts do
    local v=inHall*point
    if jamb and v.Z> -1.24 and v.Z<.42 then
     local space=(v.Z<-.47 and 2.69 or 2.78)-math.abs(v.X)
     if space<side then side=space sidePt=v end
     local gap=(v.Z<-.47 and 8.78 or 9.02)-v.Y
     if gap<lintel then lintel=gap lintelPt=v end
    end
    if v.Z<-.05 and v.Z> -10 and 9.36-v.Y<ceiling then ceiling=9.36-v.Y ceilingPt=v end
    if foot then
     local level=v.Z< -1.44 and .046 or v.Z<.675 and .164 or 0
     if v.Y-level<floor then floor=v.Y-level floorPt=v end
    end
    if testLens then
     local p=cf*point
     lo=lo:Min(p) hi=hi:Max(p)
    end
   end
   measured+=#joint.verts
   if lintelPt then mark("Lintel",lintel,joint.name,tag,lintelPt) end
   if sidePt then mark("Jamb",side,joint.name,tag,sidePt) end
   if floorPt then mark("Floor",floor,joint.name,tag,floorPt) end
   if ceilingPt then mark("Ceiling",ceiling,joint.name,tag,ceilingPt) end
   if testLens then mark("Lens",math.max(lo.X-width,-hi.X-width,lo.Y-height,-hi.Y-height,lo.Z,-hi.Z-near),joint.name,tag,lo) end
  end
  total+=1
  if total%9==0 then Run.Heartbeat:Wait() end
 end
 B.cab.model:PivotTo(basis) B.slide(B.cab.shutter,1) B.slide(floor.shutter,1)
 for case,spot in {V(0,0,-7.42),V(-3.36,0,-8.73),V(3.36,0,-8.73),V(-2.16,0,-.8),V(2.16,0,-1.23),
   V(-5.17,0,1.58),V(5.17,0,2.7),V(0,0,13),V(4.6,0,32.5)} do
  for _,hard in {true,false} do
   local hz=({30,20,60,30,30,45,20,24,60})[case]
   local dt=1/hz
   local age=0
   starts+=1
   actor.start(floor,4,case%6)
   local rushing=false
   while true do
    age+=dt t+=dt
    local state=actor.step(dt,age,spot,hard)
    if state=="lost" then break end
    if state=="attack" then rushing=true end
    assert(age<12)
    Cam.CFrame=basis*C(spot+V(0,5.1,0))*A(0,case%3==0 and 0 or pi,0)
    motion.update(dt,t,false,nil,false,Cam.CFrame,0,hard)
    actor.late(Cam,hard,rushing)
    assert(motion.mask,"missing actor")
    if rushing or math.floor(age/dt+.5)%10==0 then
     sample(("case %d motion %s age %.3f"):format(case,tostring(hard),age))
    end
   end
   assert(not motion.mask and floor.eyes[-1].Transparency==1)
  end
  pass(("Rider position %d measured"):format(case))
 end
 for k,v in worst do
  pass(("%s %.5f, %d intersections. %s"):format(k,v,errors[k] or 0,where[k]))
 end
 pass(("%d encounters, %d poses, %d vertices evaluated"):format(starts,total,measured))
 assert(not next(errors),"clipping")
end
task.wait(1)
local ok,e=pcall(inspect)
pass(ok and "COMPLETE" or "FAILED "..tostring(e))
