-- Compare an ordinary chase with a second pass in which the rig is
-- fully posed even behind the player. Verify rendered geometry, not timers.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function check()
 Run:UnbindFromRenderStep("NightDelivery")
 close()
 localOnly=true
 -- JOINT CLOUD
 local low=town.Visitor:GetAttribute("Detail")=="Parts"
 local ticks,visible,reused,turns,samples,closest=0,0,0,0,0,math.huge
 local complete,culled={},{}
 local function compare(order,trial)
  local z0=order==7 and 32.2 or order==17 and Hunt.plan(17,trial).threshold-.04 or -35
  local dt=1/({18,30,60})[trial]
  local reference={}
  local animation=trial~=2
  local outcomes={}
  for k=1,2 do
   dread.clear()
   local x=trial==3 and 3.64 or -1.7
   local z=z0
   local yaw=order==7 and 0 or math.pi
   local cam={CFrame=C(x,205.1+floorY(z),z)*A(0,yaw,0)}
   local h=Hunt.new(order,trial,z,0,yaw)
   local hidden=false
   if trial==3 then Hunt.flash(h,80) end
   for i=1,math.ceil(10/dt) do
    if h.free and trial~=1 then z-=h.sign*19*dt end
    if Hunt.step(h,dt,z,x) then break end
    local glance=h.free and (h.age-h.ready)%.59>.36
    local base=C(h.x,200+floorY(h.z),h.z)*A(0,h.sign==1 and math.pi or 0,0)
    cam.CFrame=C(x,205.1+floorY(z),z)*A(0,yaw,0)
    dread.follow(h,cam,base,dt,glance,animation)
    local view=h.lastView
    if k==1 then h.lastView=nil end
    local stamp=os.clock()
    motion.update(dt,i*dt,false,h,false,cam.CFrame,0,animation)
    local elapsed=1000*(os.clock()-stamp)
    h.lastView=view
    if h.grab then dread.capture(h,cam,animation) end
    if k==1 then
     local sample={face=motion.mask,eyes=motion.eyes,view=cam.CFrame,cost=elapsed}
     for j,joint in sets do sample[j]=joint.model:GetPivot() end
     reference[i]=sample
    else
     local sample=reference[i]
     assert(sample and (sample.face-motion.mask).Magnitude<.0002,"face drift")
     assert(sample.eyes:FuzzyEq(motion.eyes,.0002) and sample.view:FuzzyEq(cam.CFrame,.0002),"gaze or camera delay")
     local parked=town.Visitor.Spine:GetPivot().Y< -60
     if parked then
      reused+=1
      table.insert(complete,sample.cost) table.insert(culled,elapsed)
      assert(low and h.free and not h.grab and not glance and h.glance==0,"hidden in plain sight")
      for j,joint in sets do
       local cf=cam.CFrame:ToObjectSpace(sample[j])
       for _,v in joint.verts do
        closest=math.min(closest,(cf*v).Z)
       end
       samples+=#joint.verts
      end
     else
      if hidden then turns+=1 end
      for j,joint in sets do
       assert(joint.model:GetPivot():FuzzyEq(sample[j],.0004),"stale joint "..joint.name)
      end
      visible+=1
     end
     hidden=parked
    end
    ticks+=1
    if ticks%6==0 then Run.Heartbeat:Wait() end
   end
   assert(h.result,"missing chase outcome")
   outcomes[k]=h.result
  end
  assert(outcomes[1]==outcomes[2] and outcomes[1]==(trial==1 and "taken" or "escaped"),"outcome changed")
 end
 for _,stage in {7,12,17} do
  for trial=1,3 do compare(stage,trial) end
  pass(("Order %d, %d ticks. Catch, sprint and flash, full and reduced motion OK"):format(stage,ticks))
 end
 dread.clear()
 assert(closest>.3 and (not low or reused>20 and turns>3))
 if low then
  table.sort(complete) table.sort(culled)
  local median=math.ceil(reused/2)
  pass(("Same off-camera frames. Median motion.update %.3f ms always posed, %.3f ms culled"):format(complete[median],culled[median]))
 else
  closest=0
 end
 pass(("%d visible poses, %d frames behind player, %d resumptions. %d vertices. Nearest depth behind eye %.4f"):format(visible,reused,turns,samples,closest))
end
task.wait(1)
local play=sound.play
sound.play=function() end
local ok,e=pcall(check)
sound.play=play
pass(ok and "COMPLETE" or "FAILED "..tostring(e))
