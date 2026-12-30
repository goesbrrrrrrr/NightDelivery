-- Isolated client. Turn away from the visitor just before each shot.
-- LookVector alone would miss a roll at the antipode. Measure the whole basis.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function run()
 Run:UnbindFromRenderStep("NightDelivery")
 close()
 local dt=1/60
 local cam={}
 local n=0
 local total,fail=0,0
 local function frame()
  n+=1
  if n%365==0 then Run.Heartbeat:Wait() end
 end
 local worst,count,detail,errors=0,0,"",0
 local function delta(before,after,limit,context)
  local _,r=before:ToObjectSpace(after):ToAxisAngle()
  local angle=math.deg(math.abs(r))
  assert(angle==angle,"invalid camera transform")
  if angle>worst then worst=angle detail=context end
  if angle>limit then errors+=1 end
  total+=1
 end
 local function verdict(label)
  pass(("%s: %d takes, max %.2f deg/frame at 60 Hz. Over limit %d. %s"):format(label,count,worst,errors,detail))
  fail+=errors
  worst,count,detail,errors=0,0,"",0
 end
 for _,kind in {"lift","stairs","parcel","paper"} do
  for _,side in {-1,1} do
   local centre=kind=="stairs" and pi or 0
   for _,x in {0,2.88,4.14} do
    for _,tilt in {-1.23,0,1.26} do
     for deg=-24,24,2 do
      local view=C(x*side,205.1,-9)*A(0,centre+side*math.rad(deg),0)*A(tilt,0,0)
      local info=("%s x=%.2f side=%d pitch=%.2f offset=%d"):format(kind,x,side,tilt,deg)
      cam.CFrame=view
      dread.surprise(kind,0,view,side,true)
      dread.shock.slam=true dread.shock.sound=true
      local delay=dread.shock.delay
      for i=0,40 do
       local old=cam.CFrame
       cam.CFrame=view
       dread.strike(delay+i*dt,cam)
       delta(old,cam.CFrame,30,info)
       frame()
      end
      assert(not dread.shock and view:FuzzyEq(cam.CFrame))
      count+=1
     end
    end
   end
  end
 end
 verdict("False attacks")
 local function stage(index,x,yaw)
  local z=index==7 and 32.2 or -27
  local h=Hunt.new(index,0,z,0,yaw)
  local eye=C(x,205.1+floorY(z),z)
  cam.CFrame=eye*A(0,yaw,0)
  return h,z,eye
 end
 local function follow(h,x,z,eye,peek)
  Hunt.step(h,dt,z,x)
  local root=C(h.x,200+floorY(h.z),h.z)*A(0,h.sign==1 and pi or 0,0)
  cam.CFrame=eye
  dread.follow(h,cam,root,dt,peek,true)
 end
 for _,index in {7,12,17} do
  for _,x in {-4.12,-1,0,1,4.12} do
   for _,tilt in {-1.23,0,1.26} do
    for deg=-24,24,2 do
     local yaw=(index==7 and 0 or pi)+math.rad(deg)
     local h,z,eye=stage(index,x,yaw)
     h.startTilt=tilt cam.CFrame*=A(tilt,0,0)
     local info=("#%d x=%.2f offset=%d"):format(index,x,deg)
     h.call=true h.crack=true h.claw=true
     repeat
      local old=cam.CFrame
      follow(h,x,z,eye,false)
      delta(old,cam.CFrame,25,info)
      frame()
     until h.free
     count+=1
    end
   end
  end
 end
 verdict("Chase reveal")
 for _,index in {7,12,17} do
  for _,x in {-4.12,0,4.12} do
   local h,z,eye=stage(index,x,0)
   repeat follow(h,x,z,eye,false) until h.grab
   local views={}
   for deg=-24,24,2 do
    local a=table.clone(h)
    a.caughtView=h.caughtView*A(0,math.rad(deg),0)
    views[deg]={h=a,last=a.caughtView}
    count+=1
   end
   for i=0,24 do
    if i>0 then follow(h,x,z,eye,false) end
    motion.update(dt,h.age,false,h,false,eye,0,true)
    for deg,item in views do
     local a=item.h
     a.root=h.root a.grip=h.grip a.age=h.age a.bite=h.bite
     dread.capture(a,cam,true)
     delta(item.last,cam.CFrame,27,("#%d x=%.2f offset=%d"):format(index,x,deg))
     item.last=cam.CFrame
    end
    if i%10==0 then Run.Heartbeat:Wait() end
   end
   dread.clear()
  end
 end
 verdict("Capture")
 pass(("%d frame pairs"):format(total))
 assert(fail==0,"camera step over limit "..fail.." times")
 pass("COMPLETE")
end
task.wait(1.3)
local play=sound.play
sound.play=function() end
local ok,e=pcall(run)
sound.play=play
if not ok then pass("FAILED "..tostring(e)) end
