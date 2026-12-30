-- Follow the opening and stair flight with the actual posed vertices. No
-- proxy capsules. Reserve a margin for the nosing on each of the 20 steps.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function test()
 Run:UnbindFromRenderStep("NightDelivery")
 close()
 localOnly=true
 -- JOINT CLOUD
 local worst,location,violations={},{},{}
 local total,starts,measured,near,escapes=0,0,0,0,0
 local function check(label,gap,name,v,tag)
  if not worst[label] or gap<worst[label] then
   worst[label]=gap
   location[label]=tag.." "..name..(" at %.3f %.3f %.3f"):format(v.X,v.Y-200,v.Z)
  end
  if gap<-.00055 then violations[label]=(violations[label] or 0)+1 end
 end
 local function measure(h,tag)
  local doorway=h.z>32
  local stairs=h.z<35
  local feet=math.huge
  for _,set in sets do
   local cf=set.model:GetPivot()
   if doorway or stairs and cf.Y<206+floorY(h.z) then
    local wall,foot,lintel,back=math.huge,math.huge,math.huge,math.huge
    local edge,bottom,top,far
    for _,vertex in set.verts do
     local point=cf*vertex
     local z,y=point.Z,point.Y-200
     if doorway and z>36.315 then
      local x=math.abs(point.X)
      local side
      if z<=36.785 then side=2.865-x
      elseif z<=37.25 then side=3-x
      else side=2.99-x end
      if side<wall then wall=side edge=point end
      if z>=36.75 and z<=37.25 and 20.89-y<lintel then lintel=20.89-y top=point end
      if 44.9-z<back then back=44.9-z far=point end
     end
     if stairs and z<=36.99 then
      local i=math.floor((z-7)/.98)
      local level=if i<1 then 0 elseif i>20 then 11.98 else .6*i+(z<=7+.98*i+.08 and .02 or 0)
      if y-level<foot then foot=y-level bottom=point end
     end
    end
    if edge then check("Jamb",wall,set.name,edge,tag) end
    if bottom then
     local boot=string.sub(set.name,1,4)=="Boot"
     if boot then feet=math.min(feet,foot) end
     check(boot and "Foot" or "Flight",foot,set.name,bottom,tag)
    end
    if top then check("Lintel",lintel,set.name,top,tag) end
    if far then check("Back",back,set.name,far,tag) end
   end
  end
  if h.z>7.98 and h.z<27.6 then
   measured+=1
   if feet<.04 then near+=1 end
  end
 end
 local time=0
 local low=rig:GetAttribute("Detail")=="Parts"
 for seed=0,5 do
  for trial,speed in {0,19,19,0} do
   local hz=({20,30,45,60})[(seed+trial)%4+1]
   local dt=1/hz
   local z=30.02+seed*.995
   local x=(seed%2==0 and 1 or -1)*4.12
   local h=Hunt.new(7,seed,z,0,0)
   if trial==4 then Hunt.flash(h,80) end
   starts+=1
   dread.clear()
   for i=1,10*hz do
    if h.free then
     z-=math.min(speed*dt,math.max(0,z-(trial==3 and 6.5 or 0)))
     if trial==3 and not h.flashAt and h.age>h.ready+.81 then Hunt.flash(h,80) end
    end
    if Hunt.step(h,dt,z,x) then break end
    local root=C(h.x,200+floorY(h.z),h.z)*A(0,pi,0)
    motion.stalk(root)
    time+=dt
    motion.update(dt,time,false,h,false,C(),0,true)
    total+=1
    measure(h,("seed=%d case=%d hz=%d t=%.3f"):format(seed,trial,hz,h.age))
    if total%(low and 4 or 13)==0 then Run.Heartbeat:Wait() end
   end
   assert(h.result,"timeout")
   if h.result=="escaped" then escapes+=1 end
  end
  pass(("Week %d OK, %d poses"):format(seed,total))
 end
 dread.clear()
 for _,label in {"Foot","Flight","Jamb","Lintel","Back"} do
  pass(("%s %.5f, %d violations. %s"):format(label,worst[label],violations[label] or 0,location[label]))
 end
 pass(("%d pursuits, %d escapes, %d poses. Contact within .04 on %d/%d stair poses."):format(starts,escapes,total,near,measured))
 assert(not next(violations) and near>measured*.54,"check clearance")
 pass("COMPLETE")
end
task.wait(1)
local ok,e=pcall(test)
if not ok then pass("FAILED "..tostring(e)) end
