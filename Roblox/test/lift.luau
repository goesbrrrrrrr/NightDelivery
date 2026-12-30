-- The player can leave each stage. From the doorstep onwards use only
-- virtual WASD, existing actions and projected coordinates of physical keys.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(msg) report.Value..=msg.."\n" end
local L=passage
local B=L.scene
local byDigit={}
for k,v in digits do byDigit[v]=k end
local steps=0
local oldPlay=sound.play
local heard={}
local function check()
 Run:UnbindFromRenderStep("NightDelivery")
 localOnly=true
 local dt=1/30
 local function tick(n)
  for i=1,n or 1 do
   steps+=1
   render(dt)
   if steps%25==0 then Run.Heartbeat:Wait() end
  end
 end
 local function hit(key)
  table.clear(held) press(key) tick()
 end
 local function waitFor(fn,seconds,name)
  for i=1,math.ceil(seconds/dt) do
   if fn() then table.clear(held) return end
   tick()
  end
  error(("Order #%d: %s stage %s %.2f sec floor %s pos %s yaw %.1f modal %s prompt %s"):format(index,name or "timeout",L.stage,L.age,L.floor,tostring(pos),math.deg(yaw),tostring(modal),H.prompt.Text))
 end
 local function untilStage(st,t)
  waitFor(function() return L.stage==st end,t or 12,st)
 end
 local function walkUntil(key,fn,t)
  table.clear(held) held[key]=true waitFor(fn,t or 4,"walk "..key)
 end
 local function moveTo(v)
  waitFor(function()
   table.clear(held)
   if (v-pos).Magnitude<.81 then return true end
   local d=A(0,yaw,0):VectorToObjectSpace(v-pos)
   if math.abs(d.X)>.47 then held[d.X>0 and "D" or "A"]=true end
   if math.abs(d.Z)>.47 then held[d.Z>0 and "S" or "W"]=true end
  end,6.6,"step to "..tostring(v))
 end
 local function seedAtDoor(i)
  table.clear(held)
  local cp=S.fresh(i%6) cp.log=string.rep("D",i-1) cp.cash=300*(i-1)
  if i==11 then cp.battery=0 end
  assert(save("restore",S.code(cp))) resume()
  hold=0 carry=true H.phone.Visible=false
  pos=L.site.door*V(0,0,9) yaw=L.site.angle pitch=0
  tick()
  assert(B.ground.lobby:IsDescendantOf(town) and B.ground.lobby:GetPivot():FuzzyEq(B.gate.root,.0002) and (B.gate.root.Position-L.site.door.Position).Magnitude<.55,"wrong lobby position")
  assert(near(goal,8) and select(2,interaction())=="call","doorstep "..i)
  assert(not L.cab and not L.lobby and not inside and not L.unlocked)
 end
 local function click(id)
  local pad=L.focus=="gate" and B.gate.pad or B.cab.pad
  local p=pad.keys[id].p
  -- The input event uses screen coordinates, even with IgnoreGuiInset on
  -- the game's HUD. A viewport sample would mask a full-row offset here.
  local screen,on=Cam:WorldToScreenPoint(p.Position)
  assert(on,"key outside frame "..id)
  local got=L.click(Cam,Vector2.new(screen.X,screen.Y),pos)
  assert(got==id,"bad pointer targeting "..id.." got "..tostring(got))
  tick()
 end
 local function pause()
  local s=L.stage
  local t=L.age
  local e=B.cab.model:GetPivot()
  local f=Cam.CFrame
  local v=motion.mask
  hit("P") tick(4)
  assert(modal=="pause" and L.stage==s and L.age==t and B.cab.model:GetPivot():FuzzyEq(e) and Cam.CFrame:FuzzyEq(f),"pause "..s)
  assert(v==motion.mask,"moving face on pause")
  hit("P")
 end
 -- Continue into the cage while sliding along either jamb at a diagonal.
 -- Exercise the same movement solver without synthesizing a second trip.
 local function rails(upper)
  local inLobby=L.lobby
  for _,side in {-1,1} do
   local p0=upper and V(5.72,0,2+side*2.12) or L.site.door*V(side*2.15,0,B.back+1)
   local d=upper and V(.32,0,.32*side) or L.site.door:VectorToWorldSpace(V(.32*side,0,-.32))
   for n=1,10 do
    local nextPos,_,event=L.step(p0,p0+d,0,upper,true)
    assert(nextPos,"lost doorway")
    if event=="board" then
     assert(L.cab and math.abs(nextPos.X)<2.16 and nextPos.Z> -1.3 and nextPos.Z<0,"bad jamb transfer")
     break
    end
    p0=nextPos
   end
   assert(L.cab,"escaped through jamb")
   L.lobby=inLobby L.cab=false
  end
 end
 local function board(withPointer)
  assert(L.stage=="street" and not inside and L.unlocked)
  walkUntil("W",function() return L.lobby and L.site.door:PointToObjectSpace(pos).Z< -13 end)
  assert(not L.cab and select(2,interaction())=="summon")
  hit("E")
  assert(L.stage=="waiting")
  local before=L.wait
  if withPointer then pause() end
  held.W=true tick(9) table.clear(held)
  assert(not L.cab and L.age<before,"boarded before arrival")
  untilStage("ready",6.5)
  assert(L.open==1 and not L.cab and not inside)
  if withPointer then rails(false) end
  walkUntil("W",function() return L.cab and pos.Z< -3 end)
  assert(not inside and not L.lobby)
  hit("E") tick(math.ceil(.36/dt))
  assert(L.focus=="cab")
 end
 local function rideTo(n,clickKey)
  if clickKey then click(tostring(n)) else hit(byDigit[tostring(n)]) end
  assert(L.stage=="closing" and L.cab)
  untilStage("riding",1.3)
  assert(L.open==0 and not inside)
 end
 local function goIn(i,clickKey)
  seedAtDoor(i)
  hit("E") assert(L.stage=="dial")
  tick(math.ceil(.36/dt))
  if clickKey then
   click("0") click("erase")
   assert(L.value=="")
  end
  for c in L.entry.code:gmatch(".") do
   if clickKey then click(c) else hit(byDigit[c]) end
  end
  if clickKey then click("call") else hit("E") end
  assert(L.stage=="ring" and not L.unlocked and not inside)
  if clickKey then pause() end
  untilStage("street",4.4)
  board(clickKey)
 end
 sound.play=function(id,...)
  heard[id]=(heard[id] or 0)+1
  oldPlay(id,...)
 end
 assert(not B.ground.lobby:IsDescendantOf(workspace),"unstaged lobby in the depot")
 seedAtDoor(1)
 held.W=true tick(42) table.clear(held)
 assert(not inside and not L.lobby and not L.unlocked,"passed locked door")
 hit("E") hit("E") assert(L.stage=="dial" and L.attempts==0)
 tick(15)
 for i=0,9 do
  local id=tostring(i)
  click(id) assert(L.value==id)
  click("erase") assert(L.value=="")
 end
 pass(("Projected handset keys 0-9 and erase OK. Top bar %d px"):format(game:GetService("GuiService"):GetGuiInset().Y))
 hit("Three") hit("E")
 hit("E") hit("R") hit("J") assert(not modal)
 untilStage("breath",3)
 assert(not L.unlocked and L.attempts==1 and B.gate.pad.read.Text=="СВЯЗЬ")
 assert(B.gate.pad.lamp.Enabled and not H.nav.Visible and not H.goal.Parent.Visible,"intercom focus")
 pause() tick(26)
 assert(heard.receiver and heard.line and heard.whisper)
 untilStage("dial",4)
 assert(L.value=="" and not L.unlocked)
 hit("Two") hit("E") hit("M") assert(not L.unlocked and L.stage=="idle")
 pass("Locked leaf, no empty call, unanswered breath, redial, hang-up, no charge OK")
 for _,n in roads.ids do
  if n==11 then continue end
  pos=roads.blocks[n].door*V(0,0,9) yaw=roads.blocks[n].angle
  tick(2)
  hit("E") assert(L.stage=="dial" and L.foreign==n and B.gate==B.lobbies[n])
  hit("Two") hit("E") untilStage("breath",3)
  assert(not L.unlocked and L.site.id==11 and not L.correct)
  hit("M") assert(not L.focus and not L.foreign and B.gate==B.lobbies[11])
  assert(not B.lobbies[n].pad.lamp.Enabled and not B.gate.pad.lamp.Enabled,"abandoned handset")
 end
 pass("Eight neighbouring entrances. Correct flat number at wrong building never unlocks the assigned door")
 local floors={}
 for _,i in {1,2,3,4,5,6,8,10,15,16} do
  goIn(i,true)
  if i==8 then
   hit("Nine")
   assert(L.focus=="cab" and B.cab.pad.lamp.Enabled and L.stage=="ready" and L.site.floors==5)
  end
  rideTo(level,true)
  pause()
  local start=B.cab.model:GetPivot().Y
  tick(27)
  assert(B.cab.model:GetPivot().Y>start+1 and not inside,"no physical lift travel")
  assert(not B.cab.pad.lamp.Enabled and H.goal.Parent.Visible,"riding with panel still active")
  untilStage("ready")
  assert(L.cab and not inside and L.dock==B.landing and L.floor==level)
  walkUntil("W",function() return inside end)
  assert(not L.cab and near(V(5.5,0,2),1.1))
  moveTo(V(0,0,2))
  untilStage("idle",3)
  assert(carry and select(2,interaction())=="summon")
  hit("E") untilStage("ready")
  rails(true)
  walkUntil("S",function() return L.cab and pos.Z< -3 end)
  rideTo(0,false)
  untilStage("ready")
  assert(L.dock==B.ground and L.floor==0)
  walkUntil("W",function() return not L.cab and not L.lobby end)
  assert(not inside and near(goal,3) and carry and not returning)
  assert(p.cash==300*(i-1) and #p.log==i-1)
  floors[roads.blocks[q[1]].id]=true
  pass(("House %d apt %d. Physical keys, door, call, board, up, walk out, call down, yard OK"):format(q[1],q[2]))
 end
 local distinct=0
 for _ in floors do distinct+=1 end
 assert(distinct==9)
 pass("40 diagonal jamb crossings at both lift thresholds OK")
 -- #11. Race the lift call to the blackout, then restore power by hand.
 goIn(11,false) rideTo(level,false) untilStage("ready")
 walkUntil("W",function() return inside end)
 moveTo(V(0,0,2)) untilStage("idle",3)
 hit("E") assert(L.stage=="waiting")
 held.LeftShift=true held.D=true -- landing faces west; D is north
 waitFor(function() return not district.power end,2.4,"breaker trip")
 tick(6)
 assert(L.stage=="idle" and L.open==0 and not L.waiting and not L.dock and B.landing.indicator.Text=="НЕТ СЕТИ")
 hit("F") assert(battery==0 and not flash)
 moveTo(V(4,0,-35))
 assert(select(2,interaction())=="deliver")
 hit("E") assert(returning and not carry and not district.power and p.cash==3300)
 hit("G") assert(H.notice.Text:find("щитка"),"exit hint")
 moveTo(district.switchPosition)
 hit("E") assert(district.power)
 moveTo(V(0,0,2)) hit("E") untilStage("ready",8)
 assert(L.dock==B.landing and L.open==1)
 local oldDoor=goal
 walkUntil("S",function() return L.cab and pos.Z< -3 end)
 rideTo(0,false) untilStage("ready")
 walkUntil("W",function() return not L.cab and not L.lobby end)
 assert(index==12 and not inside and near(oldDoor,3) and not returning and battery==0)
 assert(#p.log==11 and p.cash==3300 and p.battery==0 and not flash)
 pass("Order 11. Zero charge, cancelled call, dark handoff, exit hint, fuse, lift, yard and order 12 OK")

 -- Losing on the way down must respect an already confirmed delivery.
 -- Step out on a normal return and stay aboard at the end of the shift.
 for _,i in {1,3} do
  goIn(i,false) rideTo(level,false) untilStage("ready")
  walkUntil("W",function() return inside end)
  moveTo(V(0,0,2)) untilStage("idle",3)
  moveTo(i==1 and V(4,0,-13) or V(-4,0,-35))
  assert(select(2,interaction())=="deliver")
  hit("E")
  assert(returning and not carry and p.cash==300*i and #p.log==i)
  local paid=S.code(p)
  moveTo(V(0,0,2)) hit("E") untilStage("ready",8)
  walkUntil("S",function() return L.cab and pos.Z< -3 end)
  rideTo(4,false) untilStage("risk")
  if i==1 then walkUntil("W",function() return pos.Z>3 end) end
  untilStage("dead",13)
  assert(modal=="lost" and S.code(p)==paid and not motion.mask)
  local line=H.body.Text
  assert(H.body.TextFits and not line:find("Повтори доставку"))
  assert(line:find(i==1 and "догнал тебя на этаже" or "вошёл в лифт"))
  assert(line:find(i==1 and "следующая посылка" or "у кассы"))
  hit("E")
  assert(not inside and not L.cab and p.cash==300*i and S.code(p)==paid)
  if i==1 then assert(not modal and index==2 and not returning)
  else assert(modal=="shop" and p.shop) end
  pass(("Lost after paid #%d. %s, %d RUB, message %s"):format(i,i==1 and "next order" or "cash desk",p.cash,line:gsub("\n+"," / ")))
 end
 -- #7. The phantom tenth landing must not reappear after a capture.
 goIn(7,false) rideTo(level,false) untilStage("ready")
 assert(L.dock==B.ten)
 walkUntil("W",function() return inside end)
 assert(pos.Z>30 and select(2,interaction())~="trap","trap on the lift threshold")
 moveTo(V(0,0,32)) hit("E") assert(chase)
 waitFor(function() return not chase end,10,"caught")
 assert(not inside and not carry and L.tenth and battery==80)
 pos=L.site.door*V(0,0,9) yaw=L.site.angle pitch=0 carry=true hold=0
 hit("E")
 for c in L.entry.code:gmatch(".") do hit(byDigit[c]) end
 hit("E") untilStage("street",5) board(false) rideTo(level,false) untilStage("ready")
 assert(L.dock==B.landing,"tenth floor repeated")
 walkUntil("W",function() return inside end)
 assert(math.abs(pos.Z-2)<1)
 pass("Order 7. Trap clear of threshold, capture, second ride to ninth floor OK")
 local cases=0
 for _,fr in {18,30,60} do
  dt=1/fr
  for _,motionOn in {true,false} do
   H.motion=motionOn
   goIn(2,false)
   local code=S.code(p)
   rideTo(7,false)
   untilStage("risk")
   assert(motion.mask and B.dark.eyes[1].Transparency<.1 and L.open==1)
   local far=(motion.mask-Cam.CFrame.Position).Magnitude
   pause()
   tick(5*fr)
   assert(heard.heel and heard.tread and heard.throat and far-(motion.mask-Cam.CFrame.Position).Magnitude>14)
   assert(L.stage=="risk" and p.cash==300)
   hit("E") untilStage("sealed",1.3)
   assert(not motion.mask and B.dark.eyes[-1].Transparency==1 and L.open==0 and not L.dead)
   rideTo(8,false) untilStage("risk")
   walkUntil("W",function() return pos.Z>3 end)
   hit("Zero") hit("E")
   assert(L.stage=="risk" and not modal,"remote escape")
   walkUntil("S",function() return pos.Z< -2.57 end)
   hit("Zero") untilStage("ready")
   assert(L.floor==0 and not motion.mask)
   rideTo(6,false) untilStage("risk")
   hit("F") hit("J") hit("R") hit("M")
   assert(not modal and not H.phone.Visible)
   fuel-=10 battery-=20
   untilStage("attack",11)
   assert(motion.mask)
   tick(math.ceil(.54*fr))
   pause()
   hit("E") hit("Zero")
   untilStage("dead",3)
   assert(modal=="lost" and S.code(p)==code and not motion.mask and #p.log==1 and p.cash==300)
   assert(H.body.Text:find("Повтори доставку") and H.body.Text:find("вошёл в лифт"))
   hit("E")
   assert(battery==p.battery and fuel==p.fuel,"retry inventory drift")
   assert(not modal and index==2 and #p.log==1 and p.cash==300 and not carry and not L.cab and not L.unlocked and not inside and L.stage=="idle")
   cases+=1
  end
 end
 pass(("%d wrong-floor sequences. 18/30/60 Hz and both settings. Retreat behind closing doors, step out and back, lethal attack and restart OK"):format(cases))
 menu() tick(3)
 assert(not B.ground.lobby:IsDescendantOf(workspace),"abandoned lobby")
 pass("Depot clear on startup and after reset. One shared lobby on the assigned doorway OK")
 pass(("%d simulation frames"):format(steps))
end
task.wait(1)
local ok,e=pcall(check)
sound.play=oldPlay
pass(ok and "COMPLETE" or "FAILED "..tostring(e))
