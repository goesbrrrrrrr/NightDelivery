-- Isolated steering matrix. Exercise the exact route controller from the
-- full-week test against Cockpit.advance, without moving the client car.
local report=Instance.new("StringValue")
report.Name="Journey"
report.Parent=workspace
local function pass(msg) report.Value..=msg.."\n" end
local function matrix()
 Run:UnbindFromRenderStep("NightDelivery")
 -- Everything in this scope shadows the live client's state.
 local auto,heading,steer,speed,now
 local p,index,modal,ignition
 local driving=true
 local held={}
 local lastImpact=-10
 local function clearKeys() table.clear(held) end
 local function record() end
 local frames,runs,reversals,passed=0,0,0,0
 local maxError=0
 local nextYield=os.clock()+.05
 local sequence,step,route,waypoint,gears,upgraded
 local function tickFrame()
  local dt=sequence[step%#sequence+1]
  step+=1
  now+=dt
  frames+=1
  local x=held.D and 1 or held.A and -1 or 0
  local z=held.W and 1 or held.S and -1 or 0
  if z~=0 and not held.Space then
   local gear=z>0 and "F" or "R"
   if gears:sub(-1)~=gear then
    assert(math.abs(speed)<.001,"changed direction while moving")
    gears..=gear
   end
   assert(z>0 or held.Q,"reversed without rear view")
  end
  local travel,impact
  auto,heading,steer,speed,travel,impact=cockpit.advance(auto,heading,steer,speed,dt,x,z,held.Space,41,upgraded)
  if impact>0 or not roads.clear(auto,0,0) then error("kerb at "..tostring(auto)) end
  if waypoint<=#route and (auto-route[waypoint]).Magnitude<15 then
   waypoint+=1
   passed+=1
  end
  if frames%256==0 and os.clock()>=nextYield then
   Run.Heartbeat:Wait()
   nextYield=os.clock()+.05
  end
 end
-- DRIVER
 local stops={{id=0,stop=V()}}
 for _,id in roads.ids do table.insert(stops,roads.blocks[id]) end
 local brakes
 for _,item in S.goods do if item.id=="brakes" then brakes=item.flag end end
 assert(brakes)
 local function trip(a,b,angle)
  index=b.id
  auto=a.stop heading=angle steer=0 speed=0 now=0
  route=roads.route(auto,b.stop)
  waypoint=1 step=0 gears=""
  local reverse=#route>0 and (route[1]-auto):Dot(A(0,heading,0).LookVector)<0
  road(b.stop)
  local miss=(auto-b.stop).Magnitude
  maxError=math.max(maxError,miss)
  assert(miss<2.3 and math.abs(speed)<.001 and not next(held),"not parked")
  assert(waypoint==#route+1,"skipped a waypoint")
  assert(gears==(#route==0 and "" or reverse and "FRF" or "F"),"unexpected gears "..gears)
  if reverse then reversals+=1 end
  runs+=1
 end
 local timings={
  {"15 Hz",{1/15}},{"20 Hz",{1/20}},{"30 Hz",{1/30}},
  {"60 Hz",{1/60}},{"120 Hz",{1/120}},{"120 ms fixed",{.12}},
  {"Variable 16.7–120 ms",{1/60,1/30,1/24,1/60,1/20,1/15,1/60,1/30,.12,1/60}},
 }
 for _,timing in timings do
  sequence=timing[2]
  for _,better in {false,true} do
   upgraded=better
   p={gear=better and brakes or 0}
   for _,a in stops do
    local horizontal=roads.axis(a.stop)
    for _,b in stops do
     for _,angle in {0,pi} do
      local yaw=angle+(horizontal and pi/2 or 0)
      local ok,err=pcall(trip,a,b,yaw)
      if not ok then
       error(("From %d to %d, yaw %.2f, upgraded %s, %s, step %d: %s"):format(a.id,b.id,yaw,tostring(better),timing[1],step,tostring(err)))
      end
     end
    end
   end
  end
  pass(("%s: %d pairs in both directions of travel, both brake sets OK"):format(timing[1],(#stops)^2))
 end
 assert(runs==(#stops)^2*4*#timings and reversals>0)
 pass(("%d routes, %d reversals, %d waypoints, %d steering frames, worst stop error %.3f studs"):format(runs,reversals,passed,frames,maxError))
end
task.wait(1)
local ok,e=pcall(matrix)
pass(ok and "COMPLETE" or "FAILED "..tostring(e))
