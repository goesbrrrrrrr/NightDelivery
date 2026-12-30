-- Traverse all four streets without depending on the graphics quality
-- or on whether Studio is currently rendering the viewport.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local lighting=game:GetService("Lighting")
local function pass(x) report.Value..=x.."\n" end
local function run()
 Run:UnbindFromRenderStep("NightDelivery")
 localOnly=true
 -- The title uses softer bloom. It must not leak into driving or the foyer.
 local bloom=lighting:FindFirstChildOfClass("BloomEffect")
 district.prepare(1,1,1)
 local glow={bloom.Intensity,bloom.Threshold,bloom.Size,lighting.ExposureCompensation}
 district.prepare(nil,1)
 assert(bloom.Threshold>glow[2] and lighting.ExposureCompensation<glow[4],"excess title glare")
 district.prepare(1,1,1)
 assert(bloom.Intensity==glow[1] and bloom.Threshold==glow[2] and bloom.Size==glow[3] and lighting.ExposureCompensation==glow[4],"title settings leaked")
 pass("Title and street lighting reset OK")
 local swatches={}
 local function air(frame,t,inside,anim,lamps,torch)
  district.air(t,frame,inside,anim,frame,lamps,torch)
  return lighting.FogEnd
 end
 local function guard()
  local list={}
  for _,o in workspace.Terrain:GetChildren() do
   if o.Name=="Street fog" then
    local f=o["Low mist"]
    assert(f.LockedToPart and f.TimeScale==0 and f.Rate==0 and not f.Enabled)
    list[o]={o.WorldPosition,f.Brightness,f.Transparency.Keypoints[1].Value}
   end
  end
  return list
 end
 local function compare(list)
  for o,row in list do
   local f=o["Low mist"]
   assert((row[1]-o.WorldPosition).Magnitude<.0002 and row[2]==f.Brightness and row[3]==f.Transparency.Keypoints[1].Value,"fog drift")
  end
 end
 local stops={V(0,5.1,10),V(0,5.1,-380),V(-156,5.1,-380),V(-156,5.1,-146),V(0,5.1,-146)}
 local low,high=1e5,0
 local frames=0
 for n=1,7 do
  local index=(n-1)*3+1
  district.prepare(index,n,1)
  local time=0
  local first,last
  for i=2,#stops do
   local a,b=stops[i-1],stops[i]
   local d=(b-a).Magnitude
   local span=math.ceil(d*30/41)
   for step=0,span do
    local pos=a:Lerp(b,step/span)
    local frame=CFrame.lookAt(pos,pos+b-a)
    local dist=air(frame,time,false,true,45,false)
    if last then assert(math.abs(last-dist)<1.9,"pop at "..tostring(pos)) end
    first=first or dist last=dist
    assert(lighting.FogStart>=6 and dist>=85 and dist<=164)
    low=math.min(low,dist) high=math.max(high,dist)
    frames+=1 time+=1/30
    if frames%110==0 then Run.Heartbeat:Wait() end
   end
  end
  swatches[n]=first
  pass(("Night %d. Depot %d studs, bridge %d studs"):format(n,math.round(first),math.round(last)))
 end
 assert(swatches[1]>swatches[3] and swatches[4]>swatches[6] and swatches[7]>swatches[6])
 district.prepare(1,1,1)
 local cam=C(0,4.27,0)
 air(cam,5,false,true,false,false)
 local pause=guard()
 air(cam,5,false,true,false,false) compare(pause)
 air(cam,5,false,true,45,false)
 local lit,shifted,count=0,0,0
 for o,row in pause do
  if o["Low mist"].Brightness>row[2]+.01 then lit+=1 end
  count+=1
 end
 assert(lit>=1 and count<165,"headlamp scattering")
 air(cam,6,false,true,false,true)
 local torch=0
 for o,row in pause do
  if (o.WorldPosition-row[1]).Magnitude>.015 then shifted+=1 end
  if o["Low mist"].Brightness>row[2]+.01 then torch+=1 end
 end
 assert(shifted>4 and torch>0)
 air(cam,8,false,false,false,false)
 local steady=guard()
 air(cam,77,false,false,false,false) compare(steady)
 assert(air(cam,100,true,true,false,false)==239 and lighting.FogStart==8)
 local indoor=guard()
 air(cam,110,true,true,false,false) compare(indoor)
 assert(air(cam,101,false,true,false,false)<164)
 district.prepare(19,7,1)
 local before=air(cam,20,false,true,false,false)
 district.arrive(20,V(0,0,-80))
 assert(air(cam,20,false,true,false,false)<before)
 pass(("%d frames, visibility %.1f to %.1f studs. %d persistent emitters. Moving %d, headlights %d, flashlight %d. Pause, reduced motion, indoor reset, night 7 OK"):format(frames,low,high,count,shifted,lit,torch))
end
task.wait(1)
local ok,e=pcall(run)
pass(ok and "COMPLETE" or "FAILED "..tostring(e))
