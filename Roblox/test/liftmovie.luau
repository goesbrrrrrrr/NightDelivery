-- Ordinary live frames and controls, with a visual start mark for the
-- Studio recorder. Only the initial order and starting point are staged.
local preview=Instance.new("StringValue") preview.Name="Preview" preview.Parent=workspace
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function run()
 local function untilState(fn,seconds)
  local timeout=os.clock()+seconds*3+4
  repeat Run.Heartbeat:Wait() assert(os.clock()<timeout,"timeout "..passage.stage.." "..tostring(pos)) until fn()
 end
 local function tickFrame() Run.Heartbeat:Wait() end
 local function clearKeys() table.clear(held) end
 local function hit(k) clearKeys() press(k) tickFrame() end
 local function record(line) preview:SetAttribute("Route",line) end
 -- DRIVER
 local function waitFor(seconds)
  local e=now+seconds
  untilState(function() return now>=e end,seconds)
 end
 local function walk(fn)
  held.W=true
  untilState(fn,7)
  held.W=nil
 end
 local function mark(n)
  monitorGain=0
  report.Value="READY "..n
  repeat preview.Changed:Wait() until preview.Value=="go "..n
  monitorGain=H.volume
  report.Value="TAKE "..n
  waitFor(.27)
 end
 localOnly=true
 local cp=S.fresh(0) cp.log="DD" cp.cash=600
 assert(save("restore",S.code(cp))) resume()
 local site=passage.site
 auto=V(0,0,-84) heading=0 placeCar()
 pos=auto+V(-5.65,0,0) yaw=0 pitch=0 hold=0
 carry=true H.phone.Visible=false
 waitFor(.8)
 mark(0)
 useAs("drive")
 waitFor(.9) hit("H")
 road(site.stop)
 waitFor(.31) useAs("leave")
 waitFor(.32)
 held.Left=true
 untilState(function() return math.atan2(math.sin(site.angle-yaw),math.cos(site.angle-yaw))<.037 end,2)
 clearKeys()
 waitFor(.48)
 local door=site.door*V(0,0,9.3)
 onFoot(door.X,door.Z)
 waitFor(.36)
 assert(select(2,interaction())=="call")
 mark(1)
 press("E") waitFor(.61)
 press("Nine") waitFor(.43) press("E")
 stage("breath") stage("dial") waitFor(.51)
 press("Two") waitFor(.28) press("Seven") waitFor(.43) press("E")
 stage("street") waitFor(.25)
 walk(function() return passage.lobby and site.door:PointToObjectSpace(pos).Z< -12.64 end)
 waitFor(.27) press("E") stage("ready")
 waitFor(.19)
 walk(function() return passage.cab and pos.Z< -5 end)
 waitFor(.19) press("E") waitFor(.73)
 assert(passage.focus=="cab")
 mark(2)
 press("Four") stage("riding") stage("risk")
 stage("attack")
 untilState(function() return modal=="lost" end,4)
 task.wait(1.13)
 assert(p.cash==600 and p.log=="DD")
 report.Value="COMPLETE"
end
task.wait(1)
local ok,e=pcall(run)
monitorGain=0
table.clear(held)
if not ok then report.Value="FAILED "..tostring(e) end
