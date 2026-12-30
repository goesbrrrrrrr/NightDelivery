-- Conservative test of the box between the eye and clipping rectangle.
-- The whole AABB of each posed joint has to clear it. Use the actual near
-- plane and the largest FOV from a chase, even for the short attack shots.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function check()
 Run:UnbindFromRenderStep("NightDelivery")
 close()
 -- JOINT CLOUD
 local near=math.abs(Cam.NearPlaneZ)
 local height=near*math.tan(math.rad(41))
 local width=height*(21/9)
 local radius=V(width,height,near).Magnitude
 for _,joint in sets do
  local r=0
  for _,point in joint.verts do r=math.max(r,point.Magnitude) end
  joint.radius=r
 end
 local cam={}
 local bad,all,total,minGap,label,closest=0,0,0,10,"",50
 local t=0
 local function sample(dt,h,hard,tag)
  t+=dt
  motion.update(dt,t,false,h,false,cam.CFrame,0,hard)
  if h and h.grab then dread.capture(h,cam,hard) end
  local lens=cam.CFrame
  for _,joint in sets do
   local cf=lens:ToObjectSpace(joint.model:GetPivot())
   if cf.Position.Magnitude-joint.radius-radius>.44 then continue end
   local lo,hi=V(200,200,200),V(-200,-200,-200)
   for _,p in joint.verts do
    local v=cf*p
    lo=lo:Min(v) hi=hi:Max(v)
   end
   local gap=math.max(lo.X-width,-hi.X-width,lo.Y-height,-hi.Y-height,lo.Z,-hi.Z-near)
   if gap<minGap then
    minGap=gap
    label=("%s %s %.4f, %.4f, %.4f to %.4f, %.4f, %.4f"):format(tag,joint.name,lo.X,lo.Y,lo.Z,hi.X,hi.Y,hi.Z)
   end
   if gap<0 then bad+=1 end
  end
  if motion.mask then closest=math.min(closest,(motion.mask-lens.Position).Magnitude) end
  total+=1
  if total%13==0 then Run.Heartbeat:Wait() end
 end
 local function stats(kind)
  pass(("%s: %d poses, %d overlapping bounds. Nearest mask %.3f. Tightest bounds %.4f %s"):format(kind,total,bad,closest,minGap,label))
  all+=bad
  total,bad,minGap,label,closest=0,0,10,"",50
 end
 pass(("Near plane %.4f, FOV 82, 21:9"):format(near))
 for _,kind in {"lift","stairs","parcel","paper"} do
  local yaw=kind=="stairs" and pi or 0
  for _,side in {-1,1} do
   for trial,x in {0,2.4,-4.12,4.12} do
    local hz=({30,20,45,60})[trial]
    local dt=1/hz
    local hard=trial~=2
    local pitch=({.04,-.48,.91,-1.23})[trial]
    local view=C(x*side,205.1,-9)*A(0,yaw+(trial<=2 and pi or 0)+.25*side,0)*A(pitch,0,0)
    cam.CFrame=view
    dread.surprise(kind,0,view,side,hard)
    local delay=dread.shock.delay
    for i=0,math.ceil(.66*hz)-1 do
     local age=delay+i*dt
     dread.strike(age,cam)
     sample(dt,nil,hard,("%s side %d case %d %.3f"):format(kind,side,trial,age))
    end
    dread.clear()
   end
  end
 end
 stats("32 attacks")
 local starts=0
 local function capture(index,seed,x,z,hz,hard,flash,peek)
  local dt=1/hz
  local yaw=index==7 and 0 or pi
  local h=Hunt.new(index,seed,z,t,yaw)
  local eye=C(x,205.1+floorY(z),z)*A(0,yaw,0)
  if flash then Hunt.flash(h,80) end
  starts+=1
  while not Hunt.step(h,dt,z,x) do
   cam.CFrame=eye
   local root=C(h.x,200+floorY(h.z),h.z)*A(0,h.sign==1 and pi or 0,0)
   dread.follow(h,cam,root,dt,peek,hard)
   sample(dt,h,hard,("#%d seed %d x %.2f t %.3f"):format(index,seed,x,h.age))
   assert(h.age<7,"capture missing")
  end
  assert(h.result=="taken")
  dread.clear()
 end
 for _,stage in {7,12,17} do
  for seed=0,5 do
   local hz=({30,60,30,18,45,20})[seed+1]
   local i=stage==12 and 12+seed%2 or stage
   local z=stage==7 and (30.1+.92*seed) or stage==17 and Hunt.plan(i,seed).threshold-.04 or -35+2.7*seed
   capture(i,seed,0,z,hz,seed%3~=2,seed==4,false)
   capture(i,seed,seed%2==0 and 1.7 or -1.7,z,hz,true,false,true)
   capture(i,seed,4.12,z,30,true,seed==3,seed%2==0)
   capture(i,seed,-4.12,z,30,true,seed==1,seed%2==1)
  end
  pass("Stage "..stage.." OK, "..starts.." captures")
 end
 stats(starts.." chases and grabs")
 assert(all==0,"check eye clearance")
 pass("COMPLETE")
end
task.wait(1)
local play=sound.play
sound.play=function() end
local ok,e=pcall(check)
sound.play=play
if not ok then pass("FAILED "..tostring(e)) end
