-- Client-side sample of the actual rendering path. All times are milliseconds.
-- The timed functions have no return values. Drive includes the PivotTo timings.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local stats=game:GetService("Stats")
local samples
local function wrap(key,f)
 return function(...)
  local start=os.clock()
  f(...)
  if samples then table.insert(samples[key],(os.clock()-start)*1000) end
 end
end
district.air=wrap("fog",district.air)
placeCar=wrap("pivot",placeCar)
drive=wrap("drive",drive)
events=wrap("events",events)
display=wrap("HUD",display)
motion.update=wrap("rig",motion.update)
sound.mix=wrap("audio",sound.mix)
cockpit.update=wrap("wheels",cockpit.update)
render=wrap("total",render)
-- BIND RENDER
local function waitFrames(n)
 for _=1,n do Run.Heartbeat:Wait() end
end
local keysToCheck={"frame","total","rig","drive","pivot","wheels","events","HUD","audio","fog"}
local function pass(line) report.Value..=line.."\n" end
local function sample(label,untilHidden)
 waitFrames(untilHidden and 2 or 16)
 samples={}
 for _,k in keysToCheck do samples[k]={} end
 local start=os.clock()
 for _=1,untilHidden and 1200 or 108 do
  table.insert(samples.frame,Run.Heartbeat:Wait()*1000)
  if untilHidden and not chase then break end
 end
 if untilHidden then assert(not chase and panic,"pursuit did not finish") end
 local elapsed=os.clock()-start
 local data=samples samples=nil
 local out={label,("%.1ffps"):format(#data.frame/elapsed),"frames="..#data.frame}
 for _,k in keysToCheck do
  local list=data[k]
  if #list>0 then
   table.sort(list)
   table.insert(out,("%s=%.3f/%.3f"):format(k,list[math.ceil(#list*.5)],list[math.ceil(#list*.95)]))
  end
 end
 local ok,draws,tris=pcall(function() return stats.SceneDrawcallCount,stats.SceneTriangleCount end)
 if ok then table.insert(out,("scene=%d/%d"):format(draws,tris)) end
 pass(table.concat(out," "))
end
local function run()
 if modal=="offline" then press("E") end
 assert(modal=="intro")
 pass("Median/p95 (ms). Total = own render callback. Frame includes Studio and display waits.")
 sample("Menu")
 H.motion=false sample("StillMenu") H.motion=true
 resume() H.phone.Visible=false hold=0
 sample("Street")
 press("E") sample("Parcel")
 press("E") press("H")
 while ignition do Run.Heartbeat:Wait() end
 sample("Idling")
 held.W=true sample("Driving") table.clear(held)
 local cp=S.fresh(0) cp.log="DDD" cp.cash=900
 assert(save("restore",S.code(cp))) resume()
 H.phone.Visible=false hold=0 pos=V(0,0,-86)
 yaw=0 sample("WindowOffAxis")
 yaw=-1.38 H.phone.Visible=true sample("WindowInView")
 carry=true enter() pos=V(-2,0,-10) hold=0
 sample("Corridor")
 local function advance(check,timeout)
  local deadline=os.clock()+timeout
  repeat
   Run.Heartbeat:Wait()
   assert(os.clock()<deadline,"passage timeout "..passage.stage)
  until check()
  table.clear(held)
 end
 cp=S.fresh(0) cp.log="DD" cp.cash=600
 assert(save("restore",S.code(cp))) resume()
 local site=passage.site
 H.phone.Visible=false hold=0 carry=true
 auto=site.stop placeCar()
 pos=site.door*V(0,0,9) yaw=site.angle
 sample("Boiler")
 press("E") press("Two") press("Seven")
 assert(passage.focus=="gate")
 sample("Handset")
 press("E")
 advance(function() return passage.stage=="street" end,11)
 held.W=true
 advance(function() return passage.lobby and site.door:PointToObjectSpace(pos).Z< -12.64 end,7)
 press("E")
 advance(function() return passage.stage=="ready" end,12)
 held.W=true
 advance(function() return passage.cab and pos.Z< -3 end,5)
 press("E")
 sample("Lift")
 press("Four")
 advance(function() return passage.stage=="risk" end,16)
 sample("WrongFloor")
 assert(passage.stage=="risk" and motion.mask)
 press("E")
 advance(function() return passage.stage=="sealed" end,5)
 -- Include the live mask, held rear view and the return to player control.
 -- Stop when the actual pursuit ends, independently of display refresh rate.
 for _,label in {"Escape","Chase","Caught"} do
  local escape=label~="Caught"
  cp=S.fresh(0) cp.log=string.rep("D",16) cp.cash=4800
  assert(save("restore",S.code(cp))) resume()
  H.phone.Visible=false hold=0
  auto=V(0,0,goal.Z) placeCar()
  carry=true enter() hold=0 pos=V(1.7,0,plan.threshold-.01)
  -- The restore RPC may finish between the render callback and Heartbeat.
  -- Wait for the first real simulation tick before inspecting the chase.
  for _=1,30 do
   Run.Heartbeat:Wait()
   if chase then break end
  end
  assert(chase and not chase.grab,("pursuit missing: #%s z %.3f, inside %s, modal %s, hold %.2f"):format(index,pos.Z,tostring(inside),tostring(modal),hold))
  if escape then held.W=true held.LeftShift=true held.Q=label=="Chase" end
  sample(label,true)
  table.clear(held)
  assert(escape==inside and (escape or not carry),"unexpected pursuit result")
 end
 pass("COMPLETE")
end
task.wait(1.3)
local ok,e=pcall(run)
if not ok then pass("FAILED "..tostring(e)) end
