-- Export the real 30 Hz local joint transforms to the Blender rig and viewer.
-- Studio-only copy. Each clip is an array of flattened joint rows. Units:
-- studs and YXZ Euler angles, multiplied by 10000. No network or uploads.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function sample()
 Run:UnbindFromRenderStep("NightDelivery")
 close()
 local http=game:GetService("HttpService")
 local dt=1/30
 local root
 local original=motion.stalk
 motion.stalk=function(cf,watch,actor)
  root=cf
  original(cf,watch,actor)
 end
 local joints={}
 for _,bone in town.Visitor:GetChildren() do table.insert(joints,bone.Name) end
 table.sort(joints) assert(#joints==27)
 local data={fps=30,joints=joints,clips={}}
 local frames=0
 local zero=C(0,200,-28)
 local time=0
 local function step(h)
  assert(root)
  time+=dt
  motion.update(dt,time,false,h,false,C(),0,true)
  frames+=1
  if frames%13==0 then Run.Heartbeat:Wait() end
 end
 local function start(cf)
  dread.clear()
  motion.stalk(cf)
  for _=1,18 do step() end
 end
 local function capture(id,n,pose)
  local clip={id=id,keys={}}
  for i=1,n do
   local h=pose((i-1)*dt,i)
   step(h)
   local row={}
   for _,name in joints do
    local pivot=root:ToObjectSpace(town.Visitor[name]:GetPivot())
    local rx,ry,rz=pivot:ToOrientation()
    for _,v in {pivot.X,pivot.Y,pivot.Z,rx,ry,rz} do table.insert(row,math.round(v*10000)) end
   end
   table.insert(clip.keys,row)
  end
  table.insert(data.clips,clip)
  report.Value=id.." "..n
 end
 -- BEGIN CLIPS
 start(zero)
 capture("watch",132,function() end)
 local w={inView=true,reaction=0,variant=2,pitch=.21,yaw=-.48}
 capture("window",75,function(t)
  w.reaction=Hunt.ease((t-.73)/.30)-Hunt.ease((t-1.6)/.73)
  w.yaw=-.48+.85*Hunt.ease((t-.57)/.54)
  w.pitch=.21+.44*w.reaction
  motion.stalk(zero,w)
 end)
 start(zero)
 local z=-26
 local h=Hunt.new(17,0,z,0,0)
 local function chaseStep()
  Hunt.step(h,dt,z,0)
  assert(h.result~="escaped")
  motion.stalk(C(h.x,200,h.z))
  return h
 end
 capture("lunge",50,chaseStep)
 local function sprint()
  if h.free then z+=dt*19 end
  return chaseStep()
 end
 capture("run",43,sprint)
 assert(Hunt.flash(h,80))
 capture("flash",35,chaseStep)
 capture("grab",44,chaseStep)
 start(zero)
 local cf=C(0,0,11.38)*A(0,pi,0)
 dread.start("behind",cf,0)
 capture("glass",59,function(t)
  local eye=if t<1.09 then C(0,4.71,0) else C(0,4.71,0)*A(0,pi,0)
  dread.update(t,dt,eye,true,V(),true,false,false)
 end)
 for _,kind in {"lift","stairs","parcel","paper"} do
  local s=kind=="stairs" and -1 or 1
  start(zero)
  dread.surprise(kind,0,C(0,205,-14)*A(0,s==1 and pi or 0,0),s,true)
  local delay=dread.shock.delay
  capture(kind,20,function(t) dread.strike(t+delay+.001,Cam) end)
 end
 -- END CLIPS
 motion.stalk=original dread.clear()
 local text=http:JSONEncode(data)
 for i=1,#text,8000 do
  local block=Instance.new("StringValue") block.Name="Chunk"..math.ceil(i/8000)
  block.Value=text:sub(i,i+7999) block.Parent=report
 end
 report.Value=("COMPLETE %d clips, %d joints, %d bytes, %d chunks"):format(#data.clips,#joints,#text,#report:GetChildren())
end
task.wait(1)
local ok,e=pcall(sample)
if not ok then report.Value="FAILED "..tostring(e) end
