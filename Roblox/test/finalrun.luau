-- Studio-only route player. Appended to a temporary copy of Client in Edit before starting Play.
-- Drives virtual keyboard axes and press events. Never writes world position, balance or order state.
local kitRun=false
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local log={} local steps=0
local frames={} local slow=0 local worst=0 local total=0 local animation=0
local longest=""
local function record(msg)
 table.insert(log,msg)
 report.Value=table.concat(log,"\n")
end
local samples={car=0,run=0,walk=0,phone=0,parcel=0}
-- REALTIME METRICS
local function tickFrame()
 Run.Heartbeat:Wait()
 steps+=1
end
local function waitGame(s)
 local untilAt=now+s
 repeat tickFrame() until now>=untilAt
end
local function clearKeys() table.clear(held) end
local function hit(k)
 clearKeys()
 press(k)
 tickFrame()
 if scenes.running then
  local deadline=os.clock()+28
  while scenes.running and os.clock()<deadline do tickFrame() end
  assert(not scenes.running and not town:FindFirstChild("Take"),"stuck cutscene")
  tickFrame()
 end
end
-- DRIVER
local previous
local shaftTransfers,unsealed=0,0
local peakSweep=0 local peakView=0 local peakRoll=0 local maxStep=0
local peakStrike=0 local peakFree=0 local peakHunt=0 local peakTag=""
local function sample(dt)
 local look=Cam.CFrame.LookVector
 local wiper=car:GetPivot():ToObjectSpace(car.Wiper1:GetPivot()).RightVector
 local ready=not scenes.running and not modal and not busy and hold==0
 if driving and not modal then samples.car+=1 end
 if chase then samples.run+=1 end
 if ready and not driving then samples.walk+=1 end
 if H.phone.Visible then samples.phone+=1 end
 if ready and carry and not driving then samples.parcel+=1 end
 local cage=passage.cab and passage.frame
 if previous and previous.cage and cage and (previous.cage.Position-cage.Position).Magnitude>8 then
  -- A closed lift changes shafts. The rider's local view must be continuous.
  local lastEye=previous.cage:ToObjectSpace(previous.eye)
  local eye=cage:ToObjectSpace(Cam.CFrame)
  if previous.open~=0 or passage.open~=0 or (lastEye.Position-eye.Position).Magnitude>.25
    or eye.LookVector:Dot(lastEye.LookVector)<.999 then unsealed+=1 end
  shaftTransfers+=1
 elseif previous and ready and previous.ready and previous.car==driving and previous.inside==inside and previous.panic==panic then
  local deg=math.deg(math.acos(math.clamp(look:Dot(previous.look),-1,1)))
  local sweep=math.deg(math.acos(math.clamp(wiper:Dot(previous.wiper),-1,1)))
  peakSweep=math.max(peakSweep,sweep)
  local scripted=dread.shock or previous.shock
  if chase or previous.chase then peakHunt=math.max(peakHunt,deg)
  elseif scripted then peakStrike=math.max(peakStrike,deg)
  else peakFree=math.max(peakFree,deg) end
  if deg>peakView then
   peakView=deg
   local kind=scripted and scripted.kind or (previous.chase or chase) and "chase" or "free"
   peakTag=("#%02d %.2fs %s, dt %.2fms"):format(index or 0,now,kind,dt*1000)
  end
  if not chase and not previous.chase then peakRoll=math.max(peakRoll,deg) end
  maxStep=math.max(maxStep,(Cam.CFrame.Position-previous.pos).Magnitude)
 end
 previous={cage=cage,open=passage.open,eye=Cam.CFrame,look=look,ready=ready,wiper=wiper,car=driving,inside=inside,chase=chase~=nil,shock=dread.shock,panic=panic,pos=Cam.CFrame.Position}
end
local function verdict()
 if samples.finishIntervals then samples.finishIntervals() end
 record(("Closed lift transfers %d, discontinuous rider views or open doors %d"):format(shaftTransfers,unsealed))
 record(('Camera %.2f deg/frame, %.2f outside chase; wiper %.2f; displacement %.2f studs'):format(peakView,peakRoll,peakSweep,maxStep))
 record(("Camera by state: free %.2f, chase %.2f, scare %.2f deg/frame. Peak %s"):format(peakFree,peakHunt,peakStrike,peakTag))
 record(('Frames in car %d, walking %d, chase %d, SMS %d, carrying %d'):format(samples.car,samples.walk,samples.run,samples.phone,samples.parcel))
 table.sort(frames)
 record(("Render %d frames / %.1f s; %.1f FPS; p95 %.2f ms; >50ms %d; max %.1f ms; UI truncation %d"):format(#frames,total,#frames/total,1000*(frames[math.ceil(#frames*.95)] or 0),slow,1000*worst,animation))
 record("Longest interval: "..longest)
end
local function week()
 if modal=="offline" then hit("E") end
 hit("E")
 waitGame(1.2)
 for i=1,21 do
  assert(index==i and not modal and not returning,"wrong order "..i)
  if H.phone.Visible then waitGame(.53) hit("M") end
  if i==3 or i==8 or i==10 or i==16 or i==18 then
   -- Keep genuine, player-visible checkpoints for replaying the new routes.
   -- The route driver continues from the street; it never restores these.
   hit("J")
   assert(modal=="journal" and H.copy.Visible,"missing journal at "..i)
   local code=H.copy.Text
   local saved=S.decode(code)
   assert(saved and saved.log==p.log and not saved.shop and #saved.log==i-1
    and saved.cash==p.cash and S.code(p)==code,"stale journal at "..i)
   record(("Journal %02d. House %d. Night %d. %s"):format(i,q[1],shift,code))
   hit("J")
   assert(not modal and not chase and not driving and not inside,"journal resume "..i)
  end
  startDrive()
  if i==10 then hit("B") assert(modal=="note") hit("E") end
  if kitRun and S.radio[i] then
   hit("C") assert(modal=="radio")
   local station=S.radio[i].station
   for j=1,math.abs(station-frequency) do hit(station<frequency and "A" or "D") end
   assert(tuned and frequency==station)
   record(("Radio %02d at %.1f"):format(i,100+station/10))
   hit("C")
  end
  if i==13 then
   road(V(0,0,-275))
   fromCar(V(37,0,-275)) useAs("manifest") assert(modal=="note") hit("E")
   aroundCar(carSide(pos),0) useAs("drive")
  end
  enterHouse(i==7)
  if i==4 then onFoot(-2,-6) useAs("invoice") assert(modal=="note") hit("E") end
  if i==7 then onFoot(0,2) record("07 stairs OK") end
  if i==17 then
   awaitState("mandatory pursuit",5,function()
    if chase then return true end
    walkToward(V(0,0,-35))
   end)
   held.W=true held.LeftShift=true
   local timeout=now+9
   while chase and now<timeout do tickFrame() end
   clearKeys()
   assert(not chase and panic and inside and carry,"pursuit")
   record("17 "..H.notice.Text)
  end
  if not flash then hit("F") end
  local slot=(q[2]-1)%4+1
  local endZ=slot>2 and -35 or -13
  onFoot(0,endZ)
  onFoot(slot%2==1 and -4.1 or 4.1,endZ)
  local pre=p.cash
  useAs("deliver")
  if i==21 then assert(modal=="confirm") hit("E") end
  assert(p.log==string.rep("D",i) and p.cash==pre+300,"payment "..i)
  record(("%02d • %d / %d • %d RUB • clues %d • V%d • %.1fs"):format(i,q[1],q[2],p.cash,p.mask,event,now))
  if i==21 then break end
  if plan.ambush then
   waitGame(1)
   assert(chase and returning,"missing return pursuit")
   held.W=true held.LeftShift=true
   local timeout=now+9
   while chase and now<timeout do tickFrame() end
   clearKeys()
   assert(not chase and panic and pos.Z==2 and returning and p.cash==pre+300)
   record(("Return pursuit #%d, payment intact"):format(i))
  end
  if i==20 and kitRun then
   waitGame(1.25) useAs("slip") assert(modal=="note")
   hit("E") record("Next waybill read")
  end
  if i==11 then
   assert(not district.power,"no blackout")
   onFoot(0,-41) onFoot(-4.2,-41)
   useAs("breaker") assert(district.power)
   record("Power restored")
  end
  if not plan.ambush then onFoot(0,endZ) end
  leaveHouse(i)
  if i%3==0 then
   useAs("drive") road(V())
   assert(modal=="shop")
   if kitRun then
    local purchases={
     [3]={"Six","coffee",700},[6]={"Four","bag",500},[9]={"Five","finder",100},
     [12]={"Three","brakes",200},[15]={"Six","coffee",900},
    }
    local row=purchases[i]
    if row then
     hit(row[1]) assert(modal=="product") hit("E")
     assert(modal=="shop" and p.cash==row[3] and S.owns(p,row[2]),row[2])
     record(("Purchase %s, cash %d"):format(row[2],p.cash))
    end
   elseif i==3 then hit("Two") hit("E") hit("One") hit("E") assert(p.cash==200 and p.upgrade and p.battery==100) end
   hit("E") waitGame(.94)
  end
 end
 assert(modal=="end" and p.mask==7)
 assert(shaftTransfers==82 and unsealed==0,"expected 21 ascents and 20 descents with continuous rider views")
 if kitRun then
  assert(p.cash==2700 and not S.owns(p,"ticket"))
  hit("T") assert(modal=="product") hit("E")
  assert(p.cash==0 and H.ticket and modal=="end" and S.owns(p,"ticket"))
  record("Last salary paid for extra departure. Remaining 0 RUB.")
 end
 record("COMPLETE  "..p.log.."  "..H.title.Text)
end
task.spawn(function()
 task.wait(2)
 local conn=Run.Heartbeat:Connect(function(dt)
  if dt>worst then
   worst=dt
   local context=if scenes.running then "film" elseif modal then modal elseif chase then "chase" elseif inside then "hall" elseif driving then "driving" else "street"
   longest=("#%02d %.2fs %s, busy=%s, carry=%s, visitor=%s"):format(index or 0,now,context,tostring(busy),tostring(carry),tostring(town.Visitor.Hood:GetPivot().Y>0))
  end
  sample(dt) table.insert(frames,dt) total+=dt if dt>.05 then slow+=1 end
  if not H.sms.TextFits or not H.goal.TextFits then animation+=1 end
  report:SetAttribute("Step",steps)
  report:SetAttribute("Order",index or 0)
 end)
 local ok,err=pcall(week)
 clearKeys() conn:Disconnect()
 if not ok then record("FAILED "..tostring(err)) end
 verdict()
end)
