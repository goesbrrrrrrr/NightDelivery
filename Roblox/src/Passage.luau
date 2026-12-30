-- One live visit. All delays, moving parts, playback and loss use the
-- same pausable client clock. Cabinet coordinates only change behind
-- SHUT doors, at a constant camera-to-cage transform.
local B=require(script.Parent.Landings)
local R=require(script.Parent.Roads)
local S=require(script.Parent.Story)
local sound=require(script.Parent.Soundscape)
local stalker=require(script.Parent.BlackFloor)
local H=require(script.Parent.HUD)
local UIS=game:GetService("UserInputService")
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local hex=Color3.fromHex
local pi=math.pi
local clamp,abs,sin=math.clamp,math.abs,math.sin
local function ease(t) t=clamp(t,0,1) return t*t*(3-2*t) end
local L={stage="idle",age=0,scene=B}
local function stage(name)
 L.stage=name L.age=0
end
local function panel()
 return L.focus=="gate" and B.gate.pad or L.focus=="cab" and B.cab.pad or nil
end
local function press(k)
 L.pressed=k L.travel=.14
 sound.play("relay",nil,L.cab and .92 or 1.24,.55)
end
local function focus(name)
 local old=panel()
 if old then old.lamp.Enabled=false end
 L.focus=name
 local active=panel()
 if active then active.lamp.Enabled=true end
 L.zoom=0 L.arc=nil L.span=nil
 L.from=workspace.CurrentCamera.CFrame
 L.hover=nil
end
local function door(t)
 L.open=t
 B.slide(L.dock.shutter,t)
 B.slide(B.cab.shutter,t)
end
local function place(frame)
 L.frame=frame
 B.cab.model:PivotTo(frame)
end
local function number(n,direction)
 local v=n==10 and "10" or tostring(n)
 B.cab.indicator.Text=(direction or "").." "..v
 if L.dock and L.dock.secondary then L.dock.secondary.Text=v end
 B.cab.pad.read.Text=(direction or "").." "..v
 if L.dock and L.dock~=B.ten then L.dock.indicator.Text=(direction or "ЛИФТ").."   "..v end
end
local function noisesOff()
 for _,id in {"buzzer","signal","receiver","line","whisper","lift","shaft","tram","hinge","bell","cable","landing"} do sound.stop(id) end
end
local function hangup()
 for _,id in {"buzzer","signal","receiver","line","whisper"} do sound.stop(id) end
end
local function dim(on)
 B.cab.lamp.Brightness=on and .106 or 1.71
 B.cab.safety.Brightness=on and 1.06 or .67
 B.cab.lens.Color=hex(on and "554335" or "FFE3AE")
end
function L.reset()
 noisesOff() stalker.clear()
 if L.focus then focus(nil) end
 B.reset() dim(false)
 L.cab=false L.lobby=false L.focus=nil L.unlocked=false L.tenth=false
 L.dock=nil L.from=nil L.site=nil L.calling=false L.open=0 L.pressed=nil L.travel=0
 L.align=nil L.selected=nil L.hover=nil L.slam=nil L.dead=false L.returning=false
 L.foreign=nil L.lastLine=nil L.called=nil L.appearing=nil L.stopped=nil L.attempts=0 L.value="" L.waiting=nil
 L.station=0 L.floor=0 L.destination=nil L.note=nil L.messageLeft=0 L.age=0
 stage("idle")
end
function L.prepare(index,level,seed)
 L.reset()
 L.index=index L.target=level L.seed=seed L.flat=S.orders[index][2]
 L.site=R.blocks[S.orders[index][1]] L.entry=S.call(index)
 local gate=B.stage(L.site.id,level)
 L.station=1+(index*3+seed*5+2)%L.site.floors
 B.ground.indicator.Text="ЛИФТ   "..L.station
 B.ground.secondary.Text=tostring(L.station)
 L.frame=B.ground.frame
end
local function say(text,life)
 L.note=text L.messageLeft=life or 3
end
local function resetPhone()
 local pad=B.gate.pad
 pad.diode.Color=hex("FF5129")
 pad.read.Text="- - -"
 B.buttons(pad)
end
function L.dial(number)
 if L.cab or L.lobby or L.focus then return end
 -- Other entrances have real handsets too. They can answer but must
 -- never unlock a different block or relocate the assigned vestibule.
 if number and number~=L.site.id and (L.stage=="street" or L.stage=="relatch") then
  B.swing(B.gate,0)
  L.unlocked=false
  resetPhone()
  stage("idle")
 end
 if L.stage~="idle" then return end
 L.foreign=number and number~=L.site.id and number or nil
 B.gate=B.lobbies[L.foreign or L.site.id]
 H.map.Visible=false H.phone.Visible=false
 L.value="" L.note=nil
 focus("gate")
 stage("dial")
 B.gate.pad.read.Text="— —"
 B.gate.pad.diode.Color=hex("ECAC43")
 sound.play("relay",nil,.82,.47)
end
local function pickup()
 local pad=B.gate.pad
 if #L.value==0 then
  pad.read.Text="— —" say("Сначала набери номер.",1.8) return
 end
 L.correct=not L.foreign and L.value==L.entry.code
 L.wait=1.42+.18*((L.index+L.seed+L.attempts)%4)
 stage("ring")
 L.note=nil
 pad.read.Text=L.value.." •"
 sound.play("buzzer",nil,1.21,.86)
end
local function cancel()
 hangup()
 resetPhone()
 L.value="" L.pressed=nil L.note=nil
 focus(nil)
 L.foreign=nil B.gate=B.lobbies[L.site.id]
 stage("idle")
end
local function ring(dt)
 local pad=B.gate.pad
 local t=L.age
 if L.stage=="ring" then
  if t>=.88 and t-dt<.88 then
   sound.play("buzzer",nil,1.17,.72)
   pad.read.Text=L.value.." ••"
  end
  if t>=L.wait then
   sound.stop("buzzer")
   sound.play("switch",pad.reader.Position,.86,.92)
   if L.correct then
    pad.read.Text="ОТКР"
    pad.diode.Color=hex("61FF87")
    stage("unlock")
   else
    L.attempts+=1
    stage("breath")
    pad.read.Text="СВЯЗЬ"
    sound.play("line",pad.reader.Position,.83,.68)
    sound.play("receiver",pad.reader.Position,.87+.08*(L.attempts%3),1.2)
   end
  end
 elseif L.stage=="breath" then
  if t>=.72 and t-dt<.72 then sound.play("whisper",pad.reader.Position,1.02,1.15) end
  if t>=3.29 then
   hangup()
   sound.play("switch",pad.reader.Position,1.3,1)
   pad.read.Text="— —" L.value="" stage("dial")
   say(L.foreign and ("Не тот дом. На посылке номер "..L.site.id..".") or L.entry.hint,4.2)
  end
 elseif L.stage=="unlock" then
  if t>=.18 and t-dt<.18 then
   sound.play("relay",nil,.77,.96)
   sound.play("hinge",L.site.address+V(0,5,0),.85,.86)
   focus(nil) L.align=.48
  end
  B.swing(B.gate,ease((t-.23)/1.02))
  if t>=1.26 then
   L.unlocked=true L.shutTimer=0 L.appearing=nil
   stage("street")
  end
 end
end
local function summon(where)
 L.dock=where L.floor=where==B.ground and 0 or L.target
 if L.station==L.floor then L.station=L.floor==0 and 1 or 0 end
 L.source=L.station
 L.wait=1.59+.259*math.abs(L.source-L.floor)
 L.waiting=true L.fromCall=where.frame*V(4,4.7,.58)
 place(where.frame)
 door(0)
 where.lamp.Color=hex("FF3921")
 if where.call then where.call.Color=hex("E59047") end
 number(L.station,L.source>L.floor and "↓" or "↑")
 stage("waiting")
 sound.play("switch",L.fromCall,.83,.9)
 sound.play("cable",L.fromCall,.83,.62)
 H.map.Visible=false H.phone.Visible=false
end
local function arrived()
 L.station=L.floor
 L.waiting=nil
 number(L.floor)
 sound.stop("cable")
 sound.play("bell",L.dock.frame*V(0,8,0),1.1,.71)
 if L.dock.call then L.dock.call.Color=hex("BEAB84") end
 if L.dock.lamp then L.dock.lamp.Color=hex("F16731") end
 stage("admit")
end
local function attach(where)
 L.dock=where
 place(where.frame)
 L.station=L.floor
 door(0)
 number(where==B.ten and 10 or L.floor)
end
local function depart(n)
 if n and n>L.site.floors then
  say("В этом доме всего "..L.site.floors.." этажей.",2.2)
  sound.play("buzzer",nil,1.27,.41) return
 end
 if L.stage~="risk" and n==L.floor and L.stage~="sealed" then
  say(n==0 and "Ты уже у выхода во двор." or "Ты уже на этом этаже.",1.3) return
 end
 if L.stage=="risk" and n==L.floor then return end
 if L.stage=="risk" then
  -- With the doors already moving the attempt succeeds. Do not let a
  -- claw or a light from the last floor survive inside the moving car.
  stalker.retreat()
  L.slam=true
 end
 if L.focus then focus(nil) end
 L.note=nil L.selected=n and tostring(n) or "shut"
 L.destination=n L.source=L.floor
 L.align=.69
 L.closeFrom=L.open
 if L.stage=="sealed" then L.closeFrom=0 end
 stage("closing")
 sound.play("switch",L.frame*V(0,8,0),.74)
 if L.closeFrom>.01 then sound.play("landing",L.frame.Position,L.slam and 1.38 or .92,L.slam and 1.27 or .73) end
end
local function journey()
 stalker.clear() dim(false)
 L.slam=nil
 L.selected=L.destination and tostring(L.destination) or nil
 if L.destination==nil then
  stage("sealed") return
 end
 L.diff=L.destination-L.source
 L.trip=1.54+abs(L.diff)*.45
 L.lastFloor=L.source
 L.direction=L.diff>0 and "↑" or "↓"
 -- The cage travels along its own shaft with the player in it. The
 -- landings themselves stay put. Switch dock only while both leaves seal.
 L.dock=nil
 stage("riding")
 sound.play("shaft",nil,.87,.61)
 sound.play("tram",nil,.88,1)
end
local function stop(point,anomaly)
 L.floor=L.destination L.destination=nil
 L.selected=nil L.stopped=true
 if anomaly then L.tenth=true end
 attach(point)
 number(anomaly and 10 or L.floor)
 if point==B.dark then
  B.dark.label.Text=tostring(L.floor)
  dim(true)
 end
 stage("settle")
 sound.stop("tram") sound.stop("shaft")
 sound.play("switch",point.frame*V(0,6,0),.65,.83)
 sound.play("bell",point.frame*V(-2,8,0),anomaly and .68 or point==B.dark and .76 or 1,.68)
end
local function ride(dt,animated)
 local t=L.age
 local u=clamp(t/L.trip,0,1)
 local mark=L.source+ease(u)*L.diff
 local numberNow=math.round(mark)
 if numberNow~=L.lastFloor then
  L.lastFloor=numberNow
  number(numberNow,L.direction)
  sound.play("cable",nil,.85+.04*(numberNow%5),.24)
 end
 local height=158+mark*10.5
 place(C(-122,height,-120))
 local amount=animated and (.032*math.sin(13*t)+.012*math.sin(33*t)) or 0
 if animated and (L.index+L.source+L.destination)%3==1 then
  local dt0=t-L.trip*.61
  if dt0>0 and dt0<.19 then amount-=.9 end
 end
 B.cab.lamp.Brightness=1.67+amount
 if u>=1 then
  local anomaly=L.index==7 and not L.tenth and L.destination==L.target and not L.returning
  local point=L.destination==0 and B.ground or L.destination~=L.target and B.dark or anomaly and B.ten or B.landing
  stop(point,anomaly)
 end
end
function L.key(k,digit,pos)
 if L.stage=="dead" then return true end
 if L.focus=="gate" then
  if k=="M" and L.stage~="unlock" then cancel()
  elseif L.stage=="dial" then
   if k=="E" or k=="B" then press("call") pickup()
   elseif k=="Backspace" or k=="C" then
    press("erase") L.value=L.value:sub(1,-2)
    B.gate.pad.read.Text=L.value=="" and "— —" or L.value
   elseif digit and #L.value<4 then
    press(digit) L.value..=digit L.note=nil B.gate.pad.read.Text=L.value
   end
  end
  return true
 end
 if L.stage=="unlock" then return true end
 if L.cab then
  if L.stage=="attack" then return true end
  if k=="F" and not L.focus then return false end
  if k=="M" and L.focus then focus(nil) return true end
  if L.stage=="risk" and pos.Z>-.72 then
   if k=="E" or digit then say("Вернись в кабину!",1.05) end
   return true
  end
  if L.stage=="ready" or L.stage=="risk" or L.stage=="sealed" then
   if k=="E" and L.stage=="risk" then
    press("shut") depart(nil)
   elseif digit then
    press(digit) depart(tonumber(digit))
   elseif k=="Close" then
    press("shut") depart(nil)
   elseif k=="E" then
    if L.focus then focus(nil)
    else focus("cab") end
   end
  end
  return true
 end
 if L.lobby and k~="E" and k~="F" and k~="M" then return true end
 return false
end

-- Intersect the actual bevelled keys. No screen-space grid: it also
-- works off-centre, on a tall display, and before the zoom has finished.
local function picked(ray)
 local pad=panel()
 if not pad then return end
 local best,distance
 for id,key in pad.keys do
  local cf=key.p.CFrame
  local o=cf:PointToObjectSpace(ray.Origin)
  local d=cf:VectorToObjectSpace(ray.Direction)
  if d.Z<.001 then continue end
  local t=(-key.p.Size.Z*.5-o.Z)/d.Z
  if t<=0 then continue end
  local pt=o+d*t
  if abs(pt.X)<key.p.Size.X*.5+.047 and abs(pt.Y)<key.p.Size.Y*.5+.048 then
   if not distance or t<distance then best=id distance=t end
  end
 end
 return best
end
function L.click(camera,cursor,pos)
 -- InputObject.Position already includes Roblox's top-bar correction.
 -- Convert from screen coordinates so the lit key receives the press.
 local key=picked(camera:ScreenPointToRay(cursor.X,cursor.Y))
 if not key then return end
 if key=="erase" then L.key("Backspace",nil,pos)
 elseif key=="call" then L.key("E",nil,pos)
 elseif key=="shut" then L.key("Close",nil,pos)
 else L.key("",key,pos) end
 return key
end
function L.call(inside)
 if L.stage=="waiting" or L.stage=="admit" or L.stage=="closeEmpty" then return end
 if inside then summon(B.landing)
 elseif L.lobby then summon(B.ground) end
end
function L.prompt(pos,inside,power)
 if L.focus=="gate" then
  local title=({ring="Идёт вызов…",breath="Кто-то снял трубку.",unlock="Замок щёлкнул."})[L.stage]
  return title or "Квартира   "..L.flat.."      /      В   вызов     С   стереть"
 end
 if L.stage=="unlock" then return "Дверь открывается" end
 if L.cab then
  if L.stage=="ready" or L.stage=="sealed" then
   if L.focus then return "Выбери этаж     /     0   двор     M   отойти" end
   if L.stage=="ready" and L.stopped then return "Пройди через открытые двери" end
   return "[ E ]    Панель лифта       /       можно нажать цифру"
  elseif L.stage=="risk" then
   return pos.Z>-.72 and "Назад в лифт!" or "[ E ]    Закрыть двери"
  end
  return
 end
 if not inside and not L.lobby then return end
 if inside and (pos-V(4,0,2)).Magnitude>=5.6 and (pos-V(5.8,0,-2.61)).Magnitude>=4 then return end
 if inside and not power then return "Лифт обесточен. Щиток у окна" end
 if L.stage=="waiting" then return "Вызов принят. Лифт едет." end
 if L.stage=="admit" then return "Дождись открытия дверей" end
 if L.stage=="ready" then return "Зайди в кабину" end
 if L.stage=="closeEmpty" then return "Двери закрываются" end
 if L.lobby then
  local v=L.site.door:PointToObjectSpace(pos)
  if v.Z>B.back+6.6 or v.X< -2.91 then return end
 end
 return inside and "[ E ]    Вызвать лифт вниз" or "[ E ]    Вызвать лифт","summon"
end
function L.goal(returning)
 if L.focus=="gate" then return L.foreign and ("Дом "..L.foreign.."   /   нужен дом "..L.site.id) or "Позвони в квартиру "..L.flat end
 if L.cab then
  if L.stage=="attack" then return "" end
  if L.stage=="risk" then return "Чужой этаж" end
  if L.stage=="riding" or L.stage=="closing" or L.stage=="settle" then return "Лифт     /     "..(L.destination or L.floor) end
  if L.stopped and L.stage=="ready" then
   if L.floor==0 then return "Выйди из лифта во двор" end
   if L.dock==B.ten then return "Здесь не должно быть десятого этажа" end
   return "Выйди на площадку к квартире "..L.flat
  end
  return returning and "Нажми 0, чтобы спуститься" or ("Квартира %d   /   нужен этаж %d"):format(L.flat,L.target)
 end
 if L.lobby then return returning and "Выход на улицу за железной дверью" or "Вызови лифт в конце вестибюля" end
 if L.unlocked then return "Дверь открыта. Проходи внутрь" end
end
function L.hint()
 if L.focus=="gate" then return "Мышь или цифры    Набор       E или Enter    Вызов       Backspace    Стереть       M    Отойти        P    Пауза" end
 if L.focus=="cab" then return "ЛКМ или цифры    Этаж       0    Во двор       M    Отойти       P    Пауза" end
 if L.cab then
  if L.stage=="risk" then return "E    Закрыть двери       0    Во двор       F    Фонарик       P    Пауза" end
  return "WASD    Ходьба       E    Панель       Цифры    Этаж       0    Во двор       F    Фонарик       P    Пауза"
 end
 if L.lobby then return "WASD    Ходьба       E    Вызов       M    Сообщение       F    Фонарик       P    Пауза" end
end
function L.message()
 if L.messageLeft>0 and L.note then return L.note end
 if L.stage=="dial" then return L.foreign and ("Дом "..L.foreign..". На посылке номер "..L.site.id..".") or L.attempts>0 and L.entry.hint or L.entry.voice end
 if L.stage=="ring" then return "Идёт вызов…" end
 if L.stage=="breath" and L.age<=.46 then return "Трубку сняли." end
 if L.focus=="cab" then return L.returning and "Во двор — кнопка «0»." or ("Квартира %d, этаж %d."):format(L.flat,L.target) end
 if L.stage=="breath" and L.age>.46 then return "Слышно только дыхание." end
 if L.stage=="risk" and L.age<1.53 then return "В темноте что-то шевелится." end
 if L.stage=="unlock" and L.age>=.2 then return "Проходи." end
end
-- The checkpoint is the last acknowledged transaction. A death after the
-- handoff resumes on the next order (or at the cash desk), not at this door.
function L.loss(pos,returning,shop)
 local cause=pos.Z>-.72 and "Ты не успел вернуться в кабину. Сменщик догнал тебя на этаже."
  or "Ты не успел закрыть двери. Сменщик вошёл в лифт."
 local nextStep
 if not returning then
  nextStep="Завершённые заказы и находки сохранены. Повтори доставку с контрольной точки."
 elseif shop then
  nextStep="Последний заказ смены закрыт. Деньги и находки сохранены. Продолжишь у кассы."
 else
  nextStep="Заказ закрыт. Деньги и находки сохранены. На складе тебя ждёт следующая посылка."
 end
 return cause.."\n\n"..nextStep
end
function L.active()
 return L.cab or L.lobby or L.focus~=nil or L.stage=="unlock"
end
function L.locked()
 return L.focus~=nil or L.stage=="unlock" or L.stage=="closing" or L.stage=="attack" or L.stage=="dead"
end
local function flat(v) return V(v.X,0,v.Z) end
local function embark(pos,yaw,where)
 local localPos=where.frame:PointToObjectSpace(pos)
 L.cab=true L.lobby=false L.stopped=false
 H.phone.Visible=false H.map.Visible=false
 L.align=nil L.from=nil
 return V(localPos.X,0,localPos.Z),yaw-where.angle,"board"
end
local function through(pos,yaw)
 local stop=L.dock
 local p=flat(stop.frame*pos)
 L.cab=false L.lobby=stop==B.ground L.stopped=true
 L.align=nil L.from=nil
 if L.lobby then
  L.unlocked=true B.swing(B.gate,1)
  return p,yaw+stop.angle,"lobby"
 end
 return p,yaw+stop.angle,stop==B.ten and "ten" or "hall"
end
-- Street and landing coordinates are native while on foot. Only the cage
-- and the corridor beyond a wrong stop use the moving local frame.
function L.step(pos,v,yaw,inside,power)
 if L.cab then
  local aisle=L.stage=="risk" or L.stage=="attack"
  local ready=L.stage=="ready" and L.open>.98
  local limit=aisle and 32.5 or ready and 1.53 or -2.14
  local z=clamp(v.Z,-8.73,limit)
  local x=clamp(v.X,-3.36,3.36)
  if aisle and pos.Z>1.3 then x=clamp(v.X,-5.17,5.17) end
  if z> -2.33 and z<1.3 and abs(x)>2.17 then
   if abs(pos.X)<=2.17 then x=clamp(x,-2.17,2.17)
   else z=pos.Z>0 and 1.31 or -2.34 end
  end
  local p=V(x,0,z)
  if ready and z>=1.06 then return through(p,yaw) end
  return p,yaw
 end
 if inside then
  if L.stage=="ready" and L.dock==B.landing and power then
   -- A diagonal step can cross the jamb and the boarding plane together.
   -- Slide along the rail first, then test the longitudinal threshold.
   if v.X>5.33 and (abs(v.Z-2)<2.13 or pos.X>5.45) then
    local entry=V(v.X,0,clamp(v.Z,-.12,4.12))
    if entry.X>=7.32 then return embark(entry+V(0,200,0),yaw,B.landing) end
    return entry,yaw
   end
  end
  return
 end
 if not L.unlocked then return end
 local relative=L.site.door:PointToObjectSpace(v)
 local x,z=relative.X,relative.Z
 local prior=L.site.door:PointToObjectSpace(pos)
 if not L.lobby then
  if z>2.42 or abs(x)>2.22 or prior.Z<1 or prior.Z>4.42 then return end
  L.lobby=true
  H.phone.Visible=false H.map.Visible=false
  stage("lobby")
  sound.play("fabric",nil,.82,.59)
 end
 x=clamp(x,-5.12,5.51)
 if z> -4.98 then
  if abs(prior.X)>2.22 and abs(x)>2.22 and prior.Z<0 then z=-5
  else x=clamp(x,-2.22,2.22) end
 end
 local ready=L.dock==B.ground and L.stage=="ready" and L.open>.98
 if z<B.back+1.85 then
  if ready and (abs(x)<2.16 or prior.Z<B.back+1.85-.001) then
   x=clamp(x,-2.15,2.15)
   if z<B.back-.57 then return embark(L.site.door*V(x,0,z),yaw,B.ground) end
  else z=B.back+1.85 end
 end
 local out=flat(L.site.door*V(x,0,z))
 if z>3.32 then
  L.lobby=false L.shutTimer=0 L.from=nil
  if L.dock then door(0) L.dock=nil end
  L.station=0 L.stopped=false L.waiting=nil
  noisesOff() stage("street")
  return out,yaw,"street"
 end
 return out,yaw
end
local function closeEmpty()
 L.closeFrom=L.open
 stage("closeEmpty")
 sound.play("landing",L.dock.frame.Position,.8,.44)
end
function L.tick(dt,pos,inside,power,returning,animated)
 if not L.site then return end
 L.returning=returning
 L.age+=dt
 L.messageLeft=math.max(0,L.messageLeft-dt)
 if L.travel>0 then
  L.travel-=dt
  if L.travel<=0 then L.pressed=nil end
 end
 local t=L.age
 if not power and inside and L.dock==B.landing and (L.stage=="waiting" or L.stage=="admit") then
  -- The breaker can trip while an empty car is still answering the call.
  sound.stop("cable") sound.stop("landing") sound.stop("bell")
  door(0)
  L.dock=nil L.stopped=nil L.waiting=nil
  stage("idle")
  return
 end
 if L.stage=="ring" or L.stage=="breath" or L.stage=="unlock" then ring(dt)
 elseif L.stage=="street" and not L.lobby and L.unlocked then
  L.shutTimer+=dt
  if L.shutTimer>12 and (pos-L.site.address).Magnitude>8 then
   L.unlocked=false stage("relatch")
   sound.play("hinge",L.site.address+V(0,4,0),.74,.44)
  end
 elseif L.stage=="relatch" then
  B.swing(B.gate,1-ease(t/1.1))
  if t>1.1 then cancel() end
 elseif L.stage=="waiting" then
  local m=math.round(L.source+(L.floor-L.source)*clamp(t/L.wait,0,1))
  if L.dock.call then
   L.dock.call.CFrame=L.dock.frame*C(4.04,4.77,.784-.077*math.sin(pi*math.min(1,t/.29)))*A(0,pi,0)
  end
  if m~=L.station then
   L.station=m
   number(m,L.source>L.floor and "↓" or "↑")
   sound.play("cable",L.fromCall,.83+.02*m,.29)
  end
  if t>=L.wait then arrived() end
 elseif L.stage=="admit" or L.stage=="settle" then
  local arrival=L.stage=="settle"
  local delay=arrival and .45 or .23
  if L.dock==B.dark then delay=.96 end
  if t>=delay and t-dt<delay then
   sound.play("landing",L.dock.frame.Position,.81,.62)
   if L.dock==B.dark then stalker.start(B.dark,L.floor,L.seed) end
  end
  door(ease((t-delay)/.86))
  if t>=delay+.86 then
   if L.dock==B.dark then stage("risk")
   else
    stage("ready")
    if arrival then
     if L.dock==B.ten then say("На табло 10. У дома всего девять этажей.",3.1)
     elseif L.floor==0 then say("Двор.",1.8)
     else say(("Этаж %d. Квартиры %d – %d."):format(L.floor,L.floor*4-3,L.floor*4),2.3) end
    end
   end
  end
 elseif L.stage=="ready" and not L.cab then
  local eye=pos+V(0,inside and (pos.Z>26 and 212 or 200) or 0,0)
  local v=L.dock.frame:PointToObjectSpace(eye)
  -- A person straddling a threshold keeps both doors open.
  if not power or (L.stopped or t>12) and (v.Z>2.42 or abs(v.X)>2.91 or abs(v.Y)>3) then closeEmpty() end
 elseif L.stage=="closeEmpty" then
  door(L.closeFrom*(1-ease(t/.74)))
  if t>=.74 then
   L.dock=nil L.stopped=nil stage(L.lobby and "lobby" or "idle")
  end
 elseif L.stage=="closing" then
  local length=L.slam and .45 or .86
  door(L.closeFrom*(1-ease(t/length)))
  if t>=length then
   sound.play("switch",L.frame*V(0,4,0),.73,.8)
   journey()
  end
 elseif L.stage=="riding" then ride(dt,animated)
 elseif L.stage=="risk" or L.stage=="attack" then
  local outcome=stalker.step(dt,t,pos,animated)
  if outcome=="attack" and L.stage~="attack" then stage("attack")
  elseif outcome=="lost" then
   L.dead=true
   stage("dead") return "lost"
  end
 end
 if L.cab then
  B.buttons(B.cab.pad,L.selected,L.pressed,L.hover,L.site.floors)
 elseif L.focus=="gate" or L.stage=="unlock" then
  B.buttons(B.gate.pad,nil,L.pressed,L.hover)
 end
end
function L.center(pos,yaw,pitch,dt,animated)
 if not L.align then return pos,yaw,pitch end
 local target=L.cab and pi or L.site.angle
 -- During automatic alignment the view already starts on the panel.
 -- Don't make the camera visit the old walking direction on its way out.
 if L.from and L.zoom==0 then yaw=target pitch=0 end
 local delta=math.atan2(sin(target-yaw),math.cos(target-yaw))
 local u=math.min(1,dt/math.max(.001,L.align))
 local a=animated and 1-(1-u)^2 or 1
 yaw+=delta*a pitch*=1-a
 if L.cab then pos=pos:Lerp(V(0,0,-7.42),a) end
 L.align-=dt
 if L.align<=0 or not animated then L.align=nil end
 return pos,yaw,pitch
end
function L.eye(pos,yaw,pitch,offset,roll,animated)
 local frame=L.frame
 if animated and L.stage=="riding" then
  local t=L.age
  local bump=math.exp(-t*5)+math.exp(-(L.trip-t)*5)
  offset+=.011*sin(t*24)+.071*bump*sin(t*33)
  roll+=.003*sin(t*8)
 end
 return frame*C(pos+V(0,5.1+offset,0))*A(0,yaw,0)*A(pitch,0,roll)
end
-- Interpolating two camera rotations as quaternions can swap shoulders
-- at a half-turn, particularly when the rider has backed into the lift.
-- Track one horizontal arc, keeping pitch separate so the horizon stays level.
local function aim(camera,target,dt,animated)
 L.zoom+=dt
 if not animated or L.span and L.zoom>=L.span then camera.CFrame=target return true end
 local a,b=L.from.LookVector,target.LookVector
 local heading=math.atan2(-a.X,-a.Z)
 local delta=math.atan2(-b.X,-b.Z)-heading
 delta+=2*pi*math.round(((L.arc or 0)-delta)/(2*pi))
 L.arc=delta
 local tilt=math.asin(clamp(a.Y,-1,1))
 local rise=math.asin(clamp(b.Y,-1,1))-tilt
 L.span=L.span or .265+.24*math.sqrt(delta*delta+rise*rise)/pi
 local u=ease(L.zoom/L.span)
 local eye=L.from.Position:Lerp(target.Position,u)
 camera.CFrame=C(eye)*A(0,heading+u*delta,0)*A(tilt+u*rise,0,0)
 return false
end
function L.view(camera,dt,animated)
 if L.focus then
  local pad=panel()
  aim(camera,pad.model:GetPivot()*C(0,.06,L.cab and 5.64 or 4.29),dt,animated)
  -- GetMouseLocation uses the whole viewport, including the top bar.
  local cursor=UIS:GetMouseLocation()
  L.hover=picked(camera:ViewportPointToRay(cursor.X,cursor.Y))
 elseif L.from and aim(camera,camera.CFrame,dt,animated) then
  L.from=nil
 end
end
function L.late(camera,animated)
 if L.cab and L.dock==B.dark then stalker.late(camera,animated,L.stage=="attack") end
end
return L
