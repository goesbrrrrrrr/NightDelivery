-- The camera is the only listener in this avatar-free single-player game.
-- Use a separate interaction group so the master fader also mutes positional cues.
local output=Instance.new("AudioDeviceOutput")
output.Name="NightDelivery" output.Parent=game.SoundService
local function wire(source,target)
 local w=Instance.new("Wire")
 w.SourceInstance=source w.TargetInstance=target w.Parent=source
end
local master=Instance.new("AudioFader")
master.Name="Mix" master.Volume=.8 master.Parent=output
wire(master,output)
local listener=Instance.new("AudioListener")
listener.AudioInteractionGroup="Seversk" listener.Parent=workspace.CurrentCamera
wire(listener,master)
local bank,positions,levels,rates={},{},{},{}
local pending,suspended={},{}
local paused=false
local function add(name,id,volume,loop,speed,spatial,handset)
 local p=Instance.new("AudioPlayer")
 p.Name=name p.Asset=type(id)=="number" and "rbxassetid://"..id or id
 p.Volume=volume p.Looping=loop or false p.PlaybackSpeed=speed or 1
 p.Parent=output
 bank[name]=p levels[name]=volume rates[name]=p.PlaybackSpeed
 local source=p
 if handset then
  local eq=Instance.new("AudioEqualizer")
  eq.MidRange=NumberRange.new(290,3440)
  eq.LowGain=-17 eq.MidGain=2 eq.HighGain=-15 eq.Name="Линия" eq.Parent=p
  local clip=Instance.new("AudioDistortion")
  clip.Level=.125 clip.Name="Мембрана" clip.Parent=p
  wire(p,eq) wire(eq,clip) source=clip
 end
 if spatial then
  local at=Instance.new("Attachment")
  at.Name="ND_"..name at.Parent=workspace.Terrain
  local emitter=Instance.new("AudioEmitter")
  emitter.AudioInteractionGroup="Seversk"
  emitter.DistanceAttenuationMode=Enum.DistanceAttenuationMode.Custom
  emitter:SetDistanceAttenuation({[0]=1,[8]=1,[28]=.72,[65]=.33,[105]=0})
  emitter.Parent=at
  positions[name]=at
  wire(source,emitter)
 else
  wire(source,master)
 end
 if loop then p:Play() end
end
add("rain",9120020741,1.04,true)
add("wind",9113203961,.3,true,.72)
add("motor",83837581406857,0,true)
add("pulse",6202853067,0,true)
add("sms",9113743074,1.56)
add("door",9113205239,.76)
add("knock",9120918417,.39,false,1,true)
add("gust",9120698415,.17,false,.65)
add("lift",18192219147,.166)
add("step","rbxasset://sounds/action_footsteps_plastic.mp3",0,true)
add("echo","rbxasset://sounds/action_footsteps_plastic.mp3",0,true,.66,true)
add("relay",9116284750,1.1)
add("paper",9113578540,.79)
add("hum",4227579935,0,true,.83)
add("wipers",9112906346,0,true,.9)
add("breath",9120494464,0,true,.65)
add("shaft",108359144867828,.13,false,.9)
add("groan",9125667610,.116,false,.75,true)
add("hinge",9116604303,.57,false,.8,true)
add("static",8028069841,0,true,.83)
add("ring",9114567026,.31,false,.94,true)
add("switch",9119727134,.23,false,.94,true)
add("tap",9114433041,.62,false,.91,true)
add("signal",9125935526,.66)
add("drip",9120543132,.96,false,.85,true)
add("start",117148431341402,.055)
add("buzzer",9113085623,.182,false,.8)
-- Separate emitters let a crack remain in the doorway while the next
-- footfall and the breath approach from the corridor.
add("joint",9113542363,.21,false,.78,true)
add("inhale",9113984054,.89,false,.94,true)
add("snarl",9125475729,.83,false,.78,true)
add("rake",9116673944,.067,false,.77,true)
add("fabric",9113827650,.165,false,.74)
add("hiss",9113991846,.135,false,.82,true)
-- The receiver isolates speech frequencies. A different set of emitters
-- advances along the dark passage, independently from the player's footsteps.
add("receiver",9120494464,1.93,false,.94,true,true)
add("line",8028069841,.032,false,.86,true,true)
add("whisper",9113984054,1.06,false,1.18,true,true)
add("landing",9116673944,.081,false,.76,true)
add("bell",18192219147,.163,false,.91,true)
add("cable",9125667610,.122,false,.84,true)
add("tram",4227579935,.24,false,.59)
add("throat",9113984054,1.06,false,.73,true)
add("tread","rbxasset://sounds/action_footsteps_plastic.mp3",.96,false,.63,true)
add("heel",9120918417,.18,false,.53,true)
add("lung",9120494464,0,true,.51,true)
local approach=0
local function distance(where,amount)
 approach=amount or 0
 if where then
  positions.lung.WorldPosition=where
  positions.throat.WorldPosition=where
 end
end
local function start(name)
 local p=bank[name]
 p.TimePosition=0 p:Play()
 pending[name]=nil
end
local function play(name,where,pitch,gain)
 suspended[name]=nil
 local p=bank[name]
 local emitter=positions[name]
 if emitter then emitter.WorldPosition=where or workspace.CurrentCamera.CFrame.Position end
 p.PlaybackSpeed=rates[name]*(pitch or 1)
 p.Volume=levels[name]*(gain or 1)
 -- A sound that finishes loading late can still be heard in this beat,
 -- but must never trigger in the next scene.
 if p.IsReady then start(name) else pending[name]=os.clock()+.55 end
end
local function stop(name)
 pending[name]=nil suspended[name]=nil bank[name]:Stop()
end
-- At the original playback rate the starter catches at 1.8 s. Wait for
-- a stable firing note and also for the simulation clock. A late/broken
-- stream must neither free the car early nor leave it immobilised forever.
local function running(age)
 if age<2.04 then return false end
 local p=bank.start
 if pending.start or p.IsPlaying and p.TimePosition<1.96 then
  if age<2.92 then return false end
  stop("start")
 end
 return true
end
local function clear()
 approach=0
 for name,p in bank do
  if not p.Looping and name~="relay" then stop(name) end
 end
end
local function freeze(on)
 if paused==on then return end
 paused=on
 -- Stop preserves the playhead. Keep ambient loops low and menu controls live.
 if on then
  for name,p in bank do
   if not p.Looping and name~="relay" and name~="paper" and p.IsPlaying then
    p:Stop() suspended[name]=true
   end
  end
 else
  for name in suspended do bank[name]:Play() end
  table.clear(suspended)
 end
end
local function mix(dt,s)
 freeze(s.paused)
 for name,expires in pending do
  if os.clock()>expires then pending[name]=nil
  elseif bank[name].IsReady and not paused then start(name) end
 end
 local alpha=1-math.exp(-dt*7)
 local function vol(p,v)
  if math.abs(p.Volume-v)<.0002 then
   if p.Volume~=v then p.Volume=v end
  else p.Volume+=(v-p.Volume)*alpha end
 end
 local car,inside,chase,panic=s.car,s.inside,s.chase,s.panic
 local foot=s.foot
 master.Volume=s.volume*(s.paused and .26 or s.menu and .65 or 1)
 local quiet=s.wrong or s.shock or chase and (chase.grab or chase.age<chase.snap+.19)
 vol(bank.hum,inside and (quiet and .002 or s.power and .055 or .006) or 0)
 vol(bank.wipers,car and .052 or 0)
 vol(bank.static,s.tuning or ((s.noise or chase and not quiet) and .046 or 0))
 vol(bank.breath,quiet and .23 or chase and 1.65 or panic and .92 or 0)
 vol(bank.lung,s.paused and 0 or approach*2.94)
 bank.lung.PlaybackSpeed=.53+.19*approach
 vol(bank.motor,car and not s.starting and (bank.start.IsPlaying and .082 or .156) or 0)
 bank.motor.PlaybackSpeed=.84+math.abs(s.speed)/32
 vol(bank.rain,(quiet and .02 or inside and .16 or car and .58 or 1.04)*s.rain)
 vol(bank.wind,quiet and .01 or inside and .14 or car and (.13+.004*s.speed) or .29*s.rain)
 vol(bank.step,foot>0 and (inside and .82 or .72) or 0)
 bank.step.PlaybackSpeed=(foot>21 and 1.58 or foot>14 and 1.43 or 1)*(inside and 1 or .9)
 if chase then
  positions.echo.WorldPosition=s.foe
  for _,id in {"inhale","snarl","hiss"} do
   if bank[id].IsPlaying then positions[id].WorldPosition=s.foe+Vector3.new(0,6,0) end
  end
 elseif panic then
  positions.echo.WorldPosition=workspace.CurrentCamera.CFrame:PointToWorldSpace(Vector3.new(4*math.sin(s.time),-4,9))
 end
 local steps=chase and chase.free and math.clamp(chase.speed/14,0,1) or 0
 vol(bank.echo,chase and 1.09*steps or panic and math.sin(s.time*1.6)>.1 and .88 or 0)
 bank.echo.PlaybackSpeed=chase and .96+chase.surge*.51 or .69
 vol(bank.pulse,quiet and .014 or chase and .108+.034*chase.reach or panic and .061 or 0)
 bank.pulse.PlaybackSpeed=chase and 1.04+.23*chase.reach or 1
end
return {play=play,stop=stop,clear=clear,mix=mix,running=running,distance=distance}
