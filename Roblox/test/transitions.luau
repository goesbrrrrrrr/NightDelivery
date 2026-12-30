-- Isolate transitions from steady frame medians. Summary includes the longest
-- Heartbeat, synchronous time, and the most expensive render and pose calls.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(row) report.Value..=row.."\n" end
local peak,rig=0,0
local pose=motion.update
motion.update=function(...)
 local t=os.clock() pose(...) rig=math.max(rig,(os.clock()-t)*1000)
end
local tickScene=render
render=function(...)
 local t=os.clock() tickScene(...) peak=math.max(peak,(os.clock()-t)*1000)
end
-- BIND RENDER
local function probe(name,action,n)
 peak=0 rig=0
 local t=os.clock()
 action()
 local sync=(os.clock()-t)*1000
 local frame=0
 for i=1,n or 6 do frame=math.max(frame,Run.Heartbeat:Wait()*1000) end
 pass(("%-18s  %7.2f   %7.2f   %7.2f   %7.2f"):format(name,frame,sync,peak,rig))
end
local function run()
 if modal=="offline" then press("E") end
 pass("Milliseconds, max     frame      sync    render      pose")
 probe("Menu",function() end,20)
 probe("Intro phone",function() press("E") end)
 assert(scenes.running)
 probe("Courier on",function() scenes.t=3.12 end)
 probe("Courier off",function() press("Space") end)
 for i=1,3 do
  probe("Parcel on",function() carry=true end)
  probe("Parcel off",function() carry=false motion.remove() end)
  probe("Visitor on",function() motion.stalk(C(2,0,-12)) end)
  probe("Visitor off",function() motion.stalk(nil) end)
  probe("Menu on",function() menu() end)
  probe("Menu off",function() resume() end)
 end
 for _,scene in {4,7,10,13,16,19,"D","R","B","bus"} do
  probe("Scene on "..scene,function() scenes.start(scene,close) end)
  probe("Scene off "..scene,function() scenes.finish() end)
 end
 pass("COMPLETE")
end
task.wait(1.5)
local ok,e=pcall(run)
if not ok then pass("FAILED "..tostring(e)) end
