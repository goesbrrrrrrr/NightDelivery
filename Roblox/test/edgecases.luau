-- Isolated fault and boundary fixtures. Unlike finalrun, these set local poses.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function frame(n) for _=1,n or 1 do Run.Heartbeat:Wait() end end
local function waitGame(s)
 local untilAt=now+s local deadline=os.clock()+s*3+4
 repeat frame() until now>=untilAt or os.clock()>deadline
 assert(now>=untilAt,"simulation stalled")
end
local function hit(k) press(k) frame(2) end
local function jump(i)
 local data=S.fresh(0) data.log=string.rep("D",i-1)
 data.cash=(i-1)*300
 assert(save("restore",S.code(data)))
 resume() H.phone.Visible=false hold=0 frame(2)
 assert(index==i)
end
local function run()
 pass("Initial state "..tostring(modal))
 if modal=="offline" then hit("E") end
 assert(modal=="intro","startup "..tostring(modal))
 assert(not passage.scene.ground.lobby:IsDescendantOf(workspace),"lobby in the title shot")
 local send=request
 local reads=0
 request=function(action,arg,timeout)
  assert(action=="load","replayed an action instead of checking progress")
  reads+=1
  if reads==1 then task.wait(timeout+.05) return nil end
  assert(timeout>=1.9)
  return send(action,arg,timeout)
 end
 loadGame()
 request=send
 assert(reads==2 and modal=="intro" and not busy and #p.log==0 and p.cash==0)
 pass("Cold start retries the expired read once, without replaying transactions")
 hit("E")
 assert(scenes.running,"intro didn't start: "..tostring(modal).." / "..tostring(index))
 hit("P") local t=scenes.t frame(8) assert(scenes.t==t)
 hit("Space") assert(not scenes.running and not town:FindFirstChild("Take"))
 assert(index==1 and H.phone.Visible)
 hit("G") assert(H.map.Visible and not H.phone.Visible)
 hit("M") assert(not H.map.Visible and H.phone.Visible)
 hit("E") hit("E") assert(driving and carry and not H.phone.Visible)
 hit("T") assert(not turn and ignition) waitGame(3) hit("T") assert(turn)
 waitGame(1)
 hit("P") local v,h=auto,heading frame(8) assert(auto==v and heading==h)
 hit("P") hit("Space") assert(not turn and speed==0)
 pass("Pause, film skip, map, SMS, interrupted turnaround")
 jump(1) hit("E") hit("E") waitGame(3) hit("T") waitGame(5.6)
 assert(not turn and math.cos(heading)<-.999 and speed==0)
 fuel=0 held.W=true waitGame(1.1) table.clear(held) assert(speed<=15)
 hit("P") hit("N") hit("E") assert(modal=="intro")
 pass("Automatic manoeuvre and fuel reserve")
 local partial=S.fresh(0) partial.log="DR" partial.cash=300 partial.battery=26 partial.fuel=39
 assert(save("restore",S.code(partial)))
 -- A fresh client initially shows two full gauges. Reload the server's meters.
 fuel=100 battery=100 lost=true loadGame()
 assert(not lost and not modal and index==3 and battery==26 and fuel==39)
 pass("Server reload preserves both gauges")
 jump(1) carry=true enter() waitGame(.68) hit("G")
 assert(inside and H.notice.Text:find("от лифта"))
 pos=V(4,0,-13) hit("E") hit("G")
 assert(returning and H.goal.Text:find("лифту") and H.notice.Text:find("нажми 0"))
 pos=V(4,0,2) hit("E") assert(inside and passage.stage=="waiting")
 hit("E") assert(inside and passage.stage=="waiting","called lift twice")
 pass("First residential floor, call directions, no instant exit")
 local kit=S.fresh(0) kit.log="DDDDDD" kit.gear=2 kit.cash=700
 assert(save("restore",S.code(kit))) resume() hold=0
 hit("E") assert(driving and carry and index==7)
 hit("R") hit("E")
 assert(driving and carry and index==8 and p.cash==700,"organizer lost after refusal")
 hit("E") assert(not driving and carry)
 pass("Organiser loads next parcel on refusal from driver's seat")
 jump(1) yaw=0 held.LeftShift=true
 for _,s in {-1,1} do
  pos=V(38,0,-275+s*18)
  for i=1,24 do walk(.06,0,s) end
  assert(math.abs(pos.Z+275)>13,"archive side bypass")
 end
 pos=V(26,0,-275)
 for i=1,12 do walk(.06,1,0) end
 assert(pos.X<30,"closed gate")
 jump(13) yaw=0 pos=V(26,0,-275)
 for i=1,10 do walk(.06,1,0) end
 table.clear(held)
 assert(pos.X>35 and select(2,interaction())=="manifest","archive inaccessible")
 pass("Both archive sides and locked gate stop a sprint, open gate reaches manifest")
 jump(7) carry=true enter() waitGame(.65)
 local old=pos
 hit("R") hit("E")
 assert(inside and returning and pos==old,"snapped off the stairs")
 held.S=true held.LeftShift=true waitGame(1.35) table.clear(held)
 assert(pos.Z<7 and select(2,interaction())=="summon")
 hit("E") assert(index==7 and inside and passage.stage=="waiting")
 pass("Refusal at false landing keeps feet on stairs")
 jump(7) carry=true enter() waitGame(.65)
 pos=V(0,0,33) hit("E") assert(chase)
 hit("M") hit("G") hit("R")
 assert(not modal and not H.map.Visible and not H.phone.Visible)
 hit("P") local z=chase.z frame(10) assert(chase.z==z)
 local charge=battery
 hit("P") waitGame(4.5) assert(not chase and panic and scared)
 assert(not inside and not carry and near(auto,12) and battery==charge-20)
 assert(select(2,interaction())=="take")
 pass("Capture, pause during chase and UI suppression")
 for _,order in {9,12,15,18,20} do
  jump(order) hit("E") hit("E") hit("C")
  assert(modal=="radio")
  local target=S.radio[index].station
  for i=1,math.abs(target-10) do hit(target<10 and "A" or "D") end
  assert(tuned and frequency==target and H.body.TextFits and H.title.TextFits,"tuning "..order)
  hit("C") assert(not modal and driving and not radioNoise)
 end
 pass("All five optional broadcasts")
 jump(11) carry=true enter() waitGame(.6)
 battery=0 hit("F") assert(not flash)
 pos=V(0,0,-22) frame(3)
 assert(not district.power)
 hit("G") assert(H.notice.Text:find("щитка"),"exit hint directed to disabled lift")
 pos=V(3,0,2) hit("E") assert(inside)
 pos=district.switchPosition hit("E") assert(district.power)
 pos=V(3,0,2) hit("E") assert(inside and index==11 and carry and passage.stage=="waiting")
 pass("Blackout with empty battery, lift interlock and switch")
 jump(16) carry=true pos=goal frame(3)
 hit("E") assert(passage.stage=="dial")
 hit("Four") hit("Backspace") hit("M") assert(not modal and not passage.unlocked and not passage.focus)
 hit("E") hit("Zero") hit("Four") hit("Four") hit("Four") hit("E")
 assert(passage.stage=="ring" and not passage.unlocked)
 waitGame(3.55) assert(not inside and passage.unlocked)
 hit("E") assert(not inside and not passage.focus,"skipped vestibule")
 pass("Intercom cancel, leading zero, entry debounce")
 jump(19) pos=goal frame(3) assert(district.heavy and game.Lighting.FogEnd==91,"last shift fog")
 hit("P") hit("N") hit("E")
 assert(not district.heavy and game.Lighting.FogEnd>136 and game.Lighting.FogEnd<160 and town.Visitor.Hood:GetPivot().Y< -60,"title fog")
 for _,o in town:GetChildren() do if o.Name=="Sodium" then assert(o.Bulb.Lamp.Enabled and o.Bulb.Mist.Enabled) end end
 pass("Menu restores fog, streetlights and visitor")
 jump(20) carry=true enter() waitGame(.55)
 pos=V(4,0,-13) hit("E") assert(returning)
 waitGame(1.34)
 assert(district.offered and hall:FindFirstChild("Waybill"))
 hit("E") assert(modal=="note" and H.title.Text==S.slip[1])
 hit("E") assert(not district.offered and not hall:FindFirstChild("Waybill") and p.mask==0)
 pos=V(3,0,2) hit("E") assert(index==20 and passage.stage=="waiting")
 pass("Optional paper under door 22 does not change the clue count")
 jump(21)
 H.motion=false
 local original=town["Last checkpoint"].Boom.CFrame
 local prior=town.Fence.Gate.CFrame
 local cf=car:GetPivot()
 local block=town.Block17
 for _,kind in {1,4,7,10,13,16,19,"B","R","D","bus"} do
  local called=0
  scenes.start(kind,function() called+=1 close() end)
  local phonePose=town.Dispatch.Handset.CFrame
  local tint=town.Block12.WatchRoom.Wallpaper.Color
  scenes.t=1.2 frame(2)
  if kind==4 or kind==10 or kind==19 then
   scenes.t=3.56 frame(2)
   hit("P") local age=scenes.t frame(3)
   assert(scenes.t==age and scenes.paused)
  end
  hit("Space")
  assert((town.Dispatch.Handset.Position-phonePose.Position).Magnitude<.001)
  assert(not town:FindFirstChild("LostBook") and not scenes.double)
  assert(town.Block12.WatchRoom.Wallpaper.Color==tint)
  assert(town.Visitor.Hood:GetPivot().Y< -60)
  assert(called==1 and not town:FindFirstChild("Take"))
  assert(town.Block17==block,"lost background")
  assert((town["Last checkpoint"].Boom.Position-original.Position).Magnitude<.001)
  assert((town.Fence.Gate.Position-prior.Position).Magnitude<.001 and (car:GetPivot().Position-cf.Position).Magnitude<.001)
 end
 H.motion=true
 pass("Clean cutscene exits in reduced-motion mode")
 local volume=H.volume
 H.volume=0 frame(3)
 local output=game.SoundService.NightDelivery
 assert(output.Mix.Volume==0)
 local count,ready=0,0
 for _,o in output:GetChildren() do
  if o:IsA("AudioPlayer") then
   count+=1
   if o.IsReady then ready+=1 end
   assert(o.Wire.Connected,"disconnected "..o.Name)
  end
 end
 assert(output.Mix.Wire.Connected)
 pass(("Audio graph %d/%d ready and master mute"):format(ready,count))
 H.volume=volume
 local oldRemote=remote
 remote=nil
 hit("R") hit("E") assert(modal=="offline" and #p.log==20)
 hit("L") assert(localOnly and index==21 and not modal)
 hit("R") hit("E") assert(scenes.running)
 hit("Space") assert(p.log:sub(-1)=="R" and modal=="end")
 remote=oldRemote
 pass("Offline failover after lost dispatcher")
 pass("COMPLETE")
end
task.wait(1)
local ok,e=pcall(run)
if not ok then pass("FAILED "..tostring(e)) end
