-- Studio-only route player. Appended to a temporary copy of Client in Edit before starting Play.
-- Drives virtual keyboard axes and press events. Never writes world position, balance or order state.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local log={} local steps=0
local frames={} local slow=0 local worst=0 local total=0 local animation=0
local function record(msg)
 table.insert(log,msg)
 report.Value=table.concat(log,"\n")
end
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
 local road=town["Last checkpoint"]
 local block,boom,sign=town.Block17,road.Boom.CFrame,road.Stop.Print.Ink.Text
 local origin,window=car:GetPivot(),town.Office.Glass.Color
 local light=game.Lighting
 local ambient,fog,exposure=light.Ambient,light.FogColor,light.ExposureCompensation
 press(k)
 tickFrame()
 if scenes.running and #p.log==21 then
  local choice=p.log:sub(-1)
  local deadline=os.clock()+18
  local seen=false
  repeat
   if scenes.t>4.5 then
    if choice=="R" then
     seen=block.Parent==nil and road.Stop.Print.Ink.Text=="ПРОЕЗЖАЙТЕ" and car:GetPivot().Z< -405
    elseif choice=="B" then
     seen=scenes.clock and scenes.clock.Text=="04:46" and light.ExposureCompensation>exposure
    end
   end
   tickFrame()
  until not scenes.running or os.clock()>deadline
  assert(seen and not scenes.running and not town:FindFirstChild("Take"),"missing last shot "..choice)
  assert(block.Parent==town and road.Boom.CFrame:FuzzyEq(boom) and road.Stop.Print.Ink.Text==sign)
  assert((origin.Position-car:GetPivot().Position).Magnitude<.001 and town.Office.Glass.Color==window)
  assert(light.Ambient==ambient and light.FogColor==fog and light.ExposureCompensation==exposure)
  record("Full ending "..choice.." and restoration OK")
 elseif scenes.running then
  press("Space") tickFrame()
  assert(not scenes.running and not town:FindFirstChild("Take"),"failed to skip")
 end
end
-- DRIVER
local function verdict()
 table.sort(frames)
 record(("Render %d frames / %.1f s; %.1f FPS; p95 %.2f ms; >50ms %d; max %.1f ms; UI truncation %d"):format(#frames,total,#frames/total,1000*(frames[math.ceil(#frames*.95)] or 0),slow,1000*worst,animation))
end
local function week()
 local function check(screen) assert(modal==screen,tostring(modal).." expected "..screen) assert(H.body.TextFits,"clipping "..screen) end
 local function checkpoint(code)
  hit("L") check("code")
  H.entry.Text=code
  hit("E") assert(not modal) waitGame(.78)
 end
 local function reset()
  hit("N") check("restart") hit("E") waitGame(1)
  hit("P") check("pause") hit("N") check("quit") hit("E") check("intro")
 end
 if modal=="offline" then hit("E") end
 hit("O") check("options") hit("Three") hit("Three") hit("O")
 hit("U") check("help") hit("U") check("intro")
 hit("L") H.entry.Text="000" hit("E") check("code") assert(H.keys.Text~="") hit("L")
 record("Menus and bad code OK")
 checkpoint("2010485757085065535211")
 hit("J") check("journal")
 for _,k in {"One","Two","Three"} do hit(k) check("archive") hit("E") check("journal") end
 hit("J") hit("R") check("refuse") hit("M") assert(not modal)
 hit("R") hit("E") check("end") assert(p.log:sub(-1)=="R")
 record("21: "..H.title.Text.." balance "..p.cash)
 reset()
 checkpoint("2010485757085065535211")
 useAs("take") onFoot(-5,21) onFoot(0,25)
 useAs("back") check("end") assert(p.log:sub(-1)=="B")
 record("21: "..H.title.Text.." balance "..p.cash)
 reset()
 local function atTrap()
  checkpoint("0600000631100065115260")
  hit("M") startDrive() enterHouse(true)
  useAs("trap") assert(chase)
 end
 atTrap()
 held.W=true held.LeftShift=true
 local untilAt=now+10
 while chase and now<untilAt do tickFrame() end
 clearKeys()
 assert(panic and not chase and inside and carry and pos.Z==2,"escape")
 record("07: "..H.notice.Text)
 hit("R") hit("E") assert(p.cash==1100 and p.log:sub(-1)=="R") waitGame(1)
 leaveHouse(7) assert(index==8)
 useAs("drive")
 waitGame(20.3)
 assert(not panic,"still anxious")
 record("07: refusal and 20s recovery OK")
 hit("P") check("pause") hit("N") check("quit") hit("E") check("intro")
 atTrap()
 local original=S.code(p)
 awaitState("caught on floor ten",10,function() return not chase and hold==0 end)
 assert(index==7 and scared and not inside and not carry and panic and not passage.active())
 assert(S.code(p)==original and select(2,interaction())=="take","retry missing at trunk")
 useAs("take") useAs("drive") enterHouse(false)
 assert(inside and level==9 and index==7 and p.cash==1100)
 record("07: caught upstairs, box recovered at trunk, correct landing on retry OK")
 record("COMPLETE")
end
task.spawn(function()
 task.wait(2)
 local conn=Run.Heartbeat:Connect(function(dt)
  table.insert(frames,dt) total+=dt worst=math.max(worst,dt) if dt>.05 then slow+=1 end
  if not H.sms.TextFits or not H.goal.TextFits then animation+=1 end
  report:SetAttribute("Step",steps)
  report:SetAttribute("Order",index or 0)
 end)
 local ok,err=pcall(week)
 clearKeys() conn:Disconnect()
 if not ok then record("FAILED "..tostring(err)) end
 verdict()
end)
