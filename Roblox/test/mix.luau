-- Route the game mix to a silent meter instead of the device.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local output=game.SoundService.NightDelivery
local meter=Instance.new("AudioAnalyzer") meter.Name="TestMeter" meter.SpectrumEnabled=false meter.Parent=output
local cable=output.Mix.Wire
cable.TargetInstance=meter
local function pass(s) report.Value..=s.."\n" end
local samples=0
local function sample(name,length,done,voices)
 -- Meter the individual signals too. Wind and rain alone give a valid
 -- master level even if a call, footstep or entire handset goes silent.
 local taps={}
 for _,id in voices or {} do
  local player=output[id]
  local source=player:FindFirstChild("Мембрана") or player
  assert(source.Wire.Connected,id.." disconnected")
  local probe=Instance.new("AudioAnalyzer")
  probe.SpectrumEnabled=false probe.Parent=meter
  local wire=Instance.new("Wire")
  wire.SourceInstance=source wire.TargetInstance=probe wire.Parent=probe
  table.insert(taps,{name=id,probe=probe,peak=0})
 end
 local untilAt=os.clock()+length
 local peak,power,n=0,0,0
 repeat
  Run.Heartbeat:Wait()
  peak=math.max(peak,meter.PeakLevel)
  power+=meter.RmsLevel^2 n+=1
  for _,tap in taps do tap.peak=math.max(tap.peak,tap.probe.PeakLevel) end
 until done and done() or os.clock()>=untilAt
 local rms=math.sqrt(power/n)
 local levels={}
 for _,tap in taps do
  tap.probe:Destroy()
  table.insert(levels,("%s %.5f"):format(tap.name,tap.peak))
 end
 samples+=1
 pass(("%s peak %.3f RMS %.4f frames %d"):format(name,peak,rms,n)..(#levels>0 and " | "..table.concat(levels,"  ") or ""))
 assert(not done or done(),"timeout in "..name.." at "..passage.stage)
 assert(peak>0 and peak<.95,"silent or excessive level in "..name)
 for _,tap in taps do assert(tap.peak>0,"silent "..tap.name.." in "..name) end
 return rms
end
local function jump(i)
 local data=S.fresh(0) data.log=string.rep("D",i-1) data.cash=(i-1)*300
 assert(save("restore",S.code(data)))
 resume() H.phone.Visible=false hold=0
end
local function at(stage,age)
 return function() return passage.stage==stage and passage.age>=(age or 0) end
end
local function waitFor(done)
 local deadline=os.clock()+15
 while not done() and os.clock()<deadline do Run.Heartbeat:Wait() end
 table.clear(held)
 assert(done(),"timeout at "..passage.stage.." near "..tostring(pos))
end
local function stopped(names)
 for _,id in names do assert(not output[id].IsPlaying,id.." still playing at "..passage.stage) end
end
local function quietFloor()
 stopped({"tread","heel","throat","hiss","snarl","rake","inhale","joint"})
 -- The lung is a continuous loop. It fades out instead of stopping.
 assert(output.lung.Volume<.002,"breathing leaked into "..passage.stage)
end
local function visit()
 jump(1)
 local site=passage.site
 carry=true pos=site.door*V(0,0,8) yaw=site.angle pitch=0
 press("E") press("Nine") press("E")
 assert(at("ring")())
 sample("Intercom call",6,at("breath"),{"buzzer"})
 assert(not passage.unlocked and passage.attempts==1)
 for _,id in {"receiver","line","whisper"} do
  local player=output[id]
  assert(player.Wire.Connected and player["Линия"].Wire.Connected and player["Мембрана"].Wire.Connected,id.." handset")
 end
 sample("Wrong flat",9,at("dial"),{"receiver","line","whisper"})
 stopped({"buzzer","receiver","line","whisper"})
 press("Two") press("E")
 sample("Unlock",9,at("street"),{"hinge"})
 assert(passage.unlocked)
 held.W=true
 waitFor(function() return passage.lobby and site.door:PointToObjectSpace(pos).Z< -13 end)
 press("E")
 sample("Lift arrival",12,at("ready"),{"cable","bell","landing"})
 held.W=true
 waitFor(function() return passage.cab and pos.Z< -3 end)
 press("Four")
 sample("Lift in motion",15,at("risk"),{"tram","shaft","bell"})
 stopped({"tram","shaft"})
 local far=(workspace.Terrain.ND_lung.WorldPosition-Cam.CFrame.Position).Magnitude
 local low=output.lung.Volume
 sample("Approaching",12,at("risk",4.8),{"lung","throat","tread","heel"})
 local near=(workspace.Terrain.ND_lung.WorldPosition-Cam.CFrame.Position).Magnitude
 assert(far-near>12 and output.lung.Volume>low+.25,"breath did not approach")
 pass(("Breath %.1f to %.1f studs. Gain %.3f to %.3f"):format(far,near,low,output.lung.Volume))
 press("E")
 sample("Slam and retreat",6,at("sealed",1.3),{"landing","knock"})
 quietFloor()
 press("Five") waitFor(at("risk"))
 sample("Slow steps",19,at("attack"),{"tread","heel","throat","lung"})
 sample("Lift attack",5,at("dead"),{"hiss","snarl","rake"})
 assert(modal=="lost")
 sample("Lost shift",1.5)
 quietFloor()
 press("E") assert(not modal and not passage.cab)
 quietFloor()
 pass("Hang-up, slam, loss and restart clean")
end
local function measure()
 if modal=="offline" then press("E") end
 local deadline=os.clock()+8
 repeat
  task.wait(.1)
  local loaded=true
  for _,o in output:GetChildren() do if o:IsA("AudioPlayer") and not o.IsReady then loaded=false break end end
  if loaded then break end
 until os.clock()>deadline
 assert(cable.Connected and cable.TargetInstance==meter)
 monitorGain=1
 press("E")
 sample("Phone",.92)
 press("P") task.wait(.18)
 local t=output.ring.TimePosition
 task.wait(.66)
 assert(not output.ring.IsPlaying and math.abs(output.ring.TimePosition-t)<.04,"ring continued on pause")
 press("P") task.wait(.18)
 assert(output.ring.IsPlaying and output.ring.TimePosition>t+.03,"ring didn't resume")
 press("Space") task.wait(.88)
 sample("Depot",1.7)
 press("E") press("E")
 sample("Ignition",3)
 held.W=true sample("Driving",3.1)
 table.clear(held)
 jump(9) press("E") press("E") press("C") sample("Radio noise",1.15)
 press("A") press("A") press("A") assert(tuned)
 sample("Station",1.65) press("C")
 jump(11) carry=true enter() sample("Lift",1.5)
 pos=V(0,0,-6) held.W=true
 sample("Walk / blackout",2.3) table.clear(held)
 jump(10) carry=true enter() hold=0 pos=V(0,0,-24)
 sample("False attack",1.56)
 jump(17) carry=true enter() hold=0 pos=V(0,0,-29)
 sample("Pursuit",2.12)
 sample("Contact",1.64)
 visit()
 monitorGain=0 task.wait(.3) assert(output.Mix.Volume==0 and meter.PeakLevel==0)
 pass(("%d mix samples. Pause, restart and mute OK"):format(samples))
 pass("COMPLETE")
end
task.wait(1)
local ok,e=pcall(measure)
table.clear(held)
monitorGain=0
if not ok then pass("FAILED "..tostring(e)) end
