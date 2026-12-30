-- Isolated meters for source effects. This harness has no output device.
local run=game:GetService("RunService")
assert(run:IsStudio() and run:IsClient())
local bank=game.SoundService:WaitForChild("NightDelivery",10)
local bus=Instance.new("Folder")
bus.Name="LevelCheck" bus.Parent=game.SoundService
local data={}
local function measure()
 for _,p in bank:GetChildren() do
  if p:IsA("AudioPlayer") then
   local copy=p:Clone()
   copy:ClearAllChildren()
   copy:Stop() copy.Looping=false copy.Volume=1 copy.PlaybackSpeed=1 copy.TimePosition=0 copy.Parent=bus
   local meter=Instance.new("AudioAnalyzer")
   meter.SpectrumEnabled=false meter.Parent=bus
   local wire=Instance.new("Wire")
   wire.SourceInstance=copy wire.TargetInstance=meter wire.Parent=bus
   data[p.Name]={copy,meter,peak=0,rms=0,power=0,samples=0}
  end
 end
 local untilAt=os.clock()+4
 repeat
  task.wait(.1)
  local ready=true
  for _,row in data do if not row[1].IsReady then ready=false end end
  if ready then break end
 until os.clock()>untilAt
 for _,row in data do row[1]:Play() end
 local stop=os.clock()+6
 repeat
  run.Heartbeat:Wait()
  for _,row in data do
   local meter=row[2]
   row.peak=math.max(row.peak,meter.PeakLevel)
   row.rms=math.max(row.rms,meter.RmsLevel)
   if row[1].IsPlaying then
    row.power+=meter.RmsLevel^2
    row.samples+=1
   end
  end
 until os.clock()>stop
end
local ok,e=pcall(measure)
bus:Destroy()
assert(ok,e)
local rows={}
for name,row in data do
 table.insert(rows,("%-9s   %.3f       %.3f       %.3f      %d"):format(name,row.peak,row.rms,math.sqrt(row.power/math.max(1,row.samples)),row.samples))
end
table.sort(rows)
return "Source      peak        maxRMS      RMS        frames\n"..table.concat(rows,"\n")
