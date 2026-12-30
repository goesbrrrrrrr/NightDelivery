local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local Run=game:GetService("RunService")
local Cam=workspace.CurrentCamera
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local S=require(RS:WaitForChild("Story"))
local roads=require(RS:WaitForChild("Roads"))
local H=require(RS:WaitForChild("HUD"))
local sound=require(RS:WaitForChild("Soundscape"))
local motion=require(RS:WaitForChild("Motion"))
local Hunt=require(RS:WaitForChild("Hunt"))
local dread=require(RS:WaitForChild("Dread"))
local cockpit=require(RS:WaitForChild("Cockpit"))
local interior=require(RS:WaitForChild("Interior"))
local scenes=require(RS:WaitForChild("Scenes"))
local district=require(RS:WaitForChild("District"))
local passage=require(RS:WaitForChild("Passage"))
local remote=RS:WaitForChild("Dispatch",10)
local town=workspace:WaitForChild("Seversk")
local hall=town:WaitForChild("Hall")
local car=town:WaitForChild("Car")
local obstacles={}
for _,o in town:GetDescendants() do
 if o.Name=="StreetObstacle" then table.insert(obstacles,{o.CFrame,o.Size.X/2+.5,o.Size.Z/2+.5,o.Position}) end
end
local hold=0
local rearView,rearRate,lean,engine=0,0,0,0
local ignition
local lastImpact=-10
local bob=0
local didLook=false
local fx=Instance.new("ColorCorrectionEffect") fx.Parent=Cam
local function curtain(seconds,label)
 hold=seconds*.34
 H.cut(label,seconds)
end
local lamps,parcel={},{}
for _,v in car:GetChildren() do
 if v.Name=="Headlight" then table.insert(lamps,v.Lamp) end
 if v.Name=="Package" then table.insert(parcel,v) end
end
local function marker()
 local part=Instance.new("Part") part.Anchored=true part.CanCollide=false part.CanQuery=false part.Transparency=1 part.Parent=workspace return part
end
local torch=marker()
local spot=Instance.new("SpotLight") spot.Angle=42 spot.Range=46 spot.Brightness=4.2 spot.Shadows=true spot.Color=Color3.fromRGB(255,235,192) spot.Parent=torch
local spill=spot:Clone() spill.Name="Lens" spill.Angle=84 spill.Range=24 spill.Brightness=.58 spill.Shadows=false spill.Parent=torch
local rain=marker() rain.Size=V(68,1,68)
local drops=Instance.new("ParticleEmitter")
drops.Texture="rbxasset://textures/particles/sparkles_main.dds"
drops.Color=ColorSequence.new(Color3.fromRGB(188,214,220)) drops.Rate=380
drops.Speed=NumberRange.new(54,75) drops.Lifetime=NumberRange.new(.58,.68)
drops.Size=NumberSequence.new(.24) drops.Squash=NumberSequence.new(-3.3)
drops.Transparency=NumberSequence.new(.54) drops.LightInfluence=.4
drops.EmissionDirection=Enum.NormalId.Bottom drops.Orientation=Enum.ParticleOrientation.VelocityParallel
drops.Acceleration=V(-9,0,0) drops.Parent=rain
local function paper(group,name,on)
 for _,v in group:GetChildren() do if v.Name==name then
  v.Transparency=on and 0 or 1
  if v:FindFirstChild("Lamp") then v.Lamp.Enabled=on end
 end end
end
local p,cloud,recovered
local pos,yaw,pitch=V(-6,0,11),0,0
local auto,heading,steer,speed=V(),0,0,0
local inside,driving,carry,returning,head,flash=false,false,false,false,false,false
local panic,still,chase=false,0,nil
local now,phase,untilTime=0,0,0
local modal,busy="load",false
local localOnly,lost,warning=false,false,false
local frequency,tuned,radioNoise=10,false,nil
local turn,turnTime=nil,0
local loadGame
local index,q,goal,level,shift,event,lightsOut
local fuel,battery=100,100
local seen,scared=false,false
local plan,ambush,behind,deliveredAt
local promptKey
local function notify(s,duration,key)
 H.notify(s) untilTime=now+(duration or 4) promptKey=key
end
local function open(kind,...)
 modal=kind H.cloud=cloud or false
 if p then H.checkpoint=S.code(p) end
 H.show(kind,...)
end
local function close() modal=nil H.clear() end
-- Invoke in a separate thread. A late reply cannot mutate the client's current
-- session. After an ambiguous write, reload before offering another decision.
local function request(action,arg,timeout)
 if not remote then return nil end
 local response
 task.spawn(function()
  response=table.pack(pcall(function()
   return remote:InvokeServer(action,p and #p.log+1 or 1,arg,math.ceil(fuel),math.ceil(battery))
  end))
 end)
 local untilAt=os.clock()+timeout
 while not response and os.clock()<untilAt do task.wait(.04) end
 if not response or not response[1] then return nil end
 return response[2] or false,response[3],response[4]
end
local function save(action,arg)
 if busy then return false end
 busy=true
 local timer=task.delay(.4,function() H.saving.Visible=true end)
 local nextState,online,repair
 if localOnly then
  if action=="restore" then nextState=S.decode(arg)
  else nextState=S.apply(p,#p.log+1,action,arg,math.ceil(fuel),math.ceil(battery)) end
  online=false
 else
  nextState,online,repair=request(action,arg,12)
 end
 if coroutine.status(timer)~="dead" then task.cancel(timer) end
 H.saving.Visible=false busy=false
 if nextState and S.valid(nextState) then
  if cloud and not online then warning=true end
  p=nextState cloud=online recovered=repair
  -- Keep sub-percent consumption during play. A checkpoint stores whole units.
  if action=="restore" or action=="reset" then fuel=p.fuel battery=p.battery
  elseif action=="next" then fuel=p.fuel
  elseif action=="cell" then battery=p.battery end
  return true
 end
 if not localOnly and (nextState==nil or action~="restore") then
  lost=true
  open("offline","ДИСПЕТЧЕРСКАЯ","Связь прервалась","Проверим последний заказ ещё раз. Можно продолжить локально с предыдущей точки. В этом режиме сохрани код из журнала.","")
 end
 return false
end
local function phone()
 H.map.Visible=false
 H.phone.Visible=not H.phone.Visible
 if H.phone.Visible then
  H.message(("ЭКСПРЕСС   %s    /    №%02d    %s"):format(S.time(index),index,S.address(index)),S.message(p,index))
 end
end
local function placeCar()
 local cf=C(auto)*A(0,heading,0)
 cockpit.place(car,cf)
end
local function home()
 passage.reset()
 scenes.book(false)
 dread.clear() H.hunt(nil) ambush=nil
 motion.remove()
 ignition=nil turn=nil bob=0 phase=0 still=0
 for _,l in lamps do l.Enabled=false end
 for _,v in parcel do v.Transparency=1 end
 sound.clear()
 auto=V() heading=0 steer=0 speed=0 placeCar()
 rearView=0 rearRate=0 lean=0 engine=0
 pos=V(-4.55,0,9.22) yaw=-.48 pitch=-.12
 inside=false driving=false carry=false returning=false flash=false head=false chase=nil
end
local function floorY(z) return math.clamp((z-7.5)*.612,0,12) end
-- Only the three second-shift rooms can hold this encounter. A wall, the
-- awning or a tree can interrupt eye contact. Looking through car glass is OK.
local watch
local glassFilter=RaycastParams.new()
local glassParts={}
for _,p in car:GetChildren() do
 if p.Name=="Side glass" or p.Name=="Rear glass" then table.insert(glassParts,p) end
end
glassFilter.FilterType=Enum.RaycastFilterType.Exclude
glassFilter.FilterDescendantsInstances=glassParts
local function roomLight(room,amount)
 room.Glass.Transparency=.89*amount
 room.Wallpaper.Color=Color3.fromRGB(21,27,30):Lerp(Color3.fromRGB(247,174,88),amount)
 room.Wallpaper.Material=amount>.01 and Enum.Material.Neon or Enum.Material.SmoothPlastic
 room.Bulb.Lamp.Brightness=2.4*amount
 room.Bulb.Lamp.Enabled=amount>.01
end
local function hideVisitor()
 if watch then roomLight(watch.room,0) watch=nil end
 dread.clear()
end
local function beginWatch(block)
 local room=block:WaitForChild("WatchRoom")
 local root=room:GetPivot()
 local variant=Hunt.plan(index,p.seed).window
 watch={room=room,root=root,focus=0,present=false,yaw=0,pitch=.24,reaction=0,variant=variant}
 roomLight(room,1)
end
local function updateWatch(dt)
 local w=watch
 if not w then return end
 if inside or returning or chase then hideVisitor() return end
 local camera=Cam.CFrame
 local eye=w.root:PointToWorldSpace(V(0,8.52,1.14))
 local delta=eye-camera.Position
 local distance=delta.Magnitude
 if distance>100 then
  if w.present then motion.stalk(nil) w.present=false end
  w.focus=0
  return
 end
 w.present=true
 -- Hold a stationary pose while the entire window is out of frame. Keep
 -- tracking the gaze every frame so a quick turn is immediately responsive.
 local screen=camera:PointToObjectSpace(w.root:PointToWorldSpace(V(0,5,0)))
 local viewport=Cam.ViewportSize
 local cone=-screen.Z*math.tan(math.rad(Cam.FieldOfView)/2)
 w.inView=screen.Z<4 and math.abs(screen.Y)<cone+6 and math.abs(screen.X)<cone*viewport.X/math.max(1,viewport.Y)+5
 motion.stalk(w.root,w)
 local localEye=w.root:PointToObjectSpace(camera.Position)
 w.pitch=math.clamp(math.atan2(8.52-localEye.Y,math.max(1,localEye.Z)),.13,.77)
 w.yaw=math.clamp(math.atan2(localEye.X,localEye.Z),-.68,.68)
 if not w.noticed then
  if H.map.Visible or H.phone.Visible or hold>0 then w.focus=0 return end
  local visible=false
  if localEye.Z>2.65 and camera.LookVector:Dot(delta.Unit)>.965 then
   -- Two sightlines keep the narrow window bar from obscuring the entire figure.
   for _,offset in {V(),V(0,-1.05,0)} do
    if not workspace:Raycast(camera.Position,delta+offset,glassFilter) then visible=true break end
   end
  end
  w.focus=visible and w.focus+dt or math.max(0,w.focus-3*dt)
  if w.focus>=.26+.063*w.variant then
   w.noticed=now
   sound.play(w.variant==1 and "joint" or "knock",eye,.88+.09*w.variant)
  end
 else
  local elapsed=now-w.noticed
  local t=math.clamp(elapsed/(.15+.087*w.variant),0,1)
  w.reaction=t*t*(3-2*t)
  if w.variant==2 and elapsed>.33 and not w.hissed then
   w.hissed=true sound.play("hiss",eye,.78,.62)
  end
  if elapsed>=.94 then
   sound.play("relay")
   hideVisitor()
  elseif elapsed>.68 then
   roomLight(w.room,1-(elapsed-.68)/.26)
  end
 end
end
local function startOrder(playScene)
 -- A refusal can advance the order while the courier is already in the car.
 close() didLook=false returning=false carry=driving and S.owns(p,"bag") seen=false scared=false
 frequency=10 tuned=false radioNoise=nil
 index=#p.log+1 shift=S.shift(p) q=S.orders[index] goal=S.house(q[1])
 level=math.ceil(q[2]/4) event=(p.seed+index-1)%6+1 lightsOut=0
 plan=Hunt.plan(index,p.seed) ambush=nil behind=false deliveredAt=nil
 interior.prepare(hall,q[1],level,index)
 district.prepare(index,shift,level)
 passage.prepare(index,level,p.seed)
 drops.Rate=math.round(380*district.rain)
 H.shift.Text=("СМЕНА   %02d   /   07      •      ЗАКАЗ   %02d"):format(shift,index)
 H.address.Text=S.address(index)
 for i=1,4 do hall["Apt"..i].Print.Ink.Text=tostring((level-1)*4+i) end
 hall.FloorNo.Print.Ink.Text=tostring(level)
 hall.Barrier.Transparency=index==7 and 1 or 0
 hall.Warning.Transparency=hall.Barrier.Transparency
 hall.Warning.Print.Enabled=index~=7
 town.Fence.Gate.Transparency=shift==5 and 1 or 0
 car.Clock.Print.Ink.Text=S.time(index)
 hall.Void.Color=Color3.fromRGB(3,3,3)
 paper(hall,"Invoice",shift==2 and not S.has(p,1))
 paper(town.Fence,"Manifest",shift==5 and not S.has(p,3))
 hideVisitor()
 scenes.book(shift==4 and not S.has(p,2))
 local function message()
  close()
  if shift==2 then beginWatch(town["Block"..q[1]]) end
  if index%3==1 then curtain(1.7,("НОЧЬ   %02d      /      %s"):format(shift,S.nights[shift])) end
  sound.play("sms") phone()
 end
 if playScene then scenes.start(index,message) else message() end
end
local product
local function shop(receipt)
 hideVisitor() panic=false
 p.battery=math.min(p.battery,math.ceil(battery))
 product=nil H.afterEnd=false H.stock(p)
 local _,paid=p.log:sub(-3):gsub("D","")
 open("shop",("КАССА     /     СМЕНА %02d ЗАКРЫТА"):format(S.shift(p)),("На руках   %d ₽"):format(p.cash),
  ("Доставлено   %d из 3      /      +%d ₽\nЗаряд   %d%%      /      Фары   %d м"):format(paid,paid*300,p.battery,p.upgrade and 25 or 15),"")
 H.keys.Text=warning and "Нет связи с облаком. Запиши код." or receipt or "Нажми 1–7 или выбери товар справа."
end
local function inspect(item)
 product=item H.afterEnd=#p.log==21 H.stock(p,item)
 local owned=S.owns(p,item.id)
 H.canBuy=not owned and p.cash>=item.price
 open("product",item.tag,item.title,("%s\n\nНа руках  %d ₽      /      Цена  %d ₽"):format(item.desc,p.cash,item.price),"")
 H.keys.Text=owned and (item.id=="cell" and "Батарейка полная." or "Уже куплено.")
  or H.canBuy and ("После покупки останется %d ₽"):format(p.cash-item.price)
  or ("Не хватает %d ₽"):format(item.price-p.cash)
end
local function ending()
 passage.reset()
 hideVisitor() flash=false driving=false panic=false inside=false
 local e=S.endings[p.log:sub(-1)]
 H.ticket=S.owns(p,"ticket")
 local total=S.revenue(p)
 open("end","СЕВЕРСК-17    /    07 ИЗ 07",e[1],e[2]..("\n\nЗа неделю   %d ₽      /      Потрачено   %d ₽\nНа руках   %d ₽"):format(total,total-p.cash,p.cash),"")
end
local function lastBus()
 close()
 scenes.start("bus",ending)
end
local function resume(playScene)
 home() panic=false untilTime=0
 if #p.log==21 then ending() elseif p.shop then shop() else startOrder(playScene and #p.log==0) end
end
local function menu()
 hideVisitor() home() panic=false untilTime=0 hold=0
 district.prepare(nil,1)
 drops.Rate=350
 H.playText=#p.log==0 and "Выйти на смену" or "Продолжить"
 H.cloud=cloud
 open("intro","","",("НОЧЬ   %02d    /    %s"):format(S.shift(p),S.nights[S.shift(p)]),
 recovered and "Восстановлена резервная копия" or warning and "Локальная игра    •    Запиши код из журнала перед выходом" or "Лучше играть в наушниках")
end
local function restore(errorText)
 open("code","ЭКСПРЕСС 24     /     АРХИВ","Код смены","Введи 22 цифры или нажми на поле и вставь код.","")
 H.keys.Text=errorText or "Enter   Загрузить       Backspace   Исправить"
end
local function paused()
 open("pause","СЕВЕРСК-17     /     ИГРА ПРИОСТАНОВЛЕНА","Пауза",
  ("Смена %02d   /   %s\n\n%s\nБаланс   %d ₽"):format(shift,S.nights[shift],S.address(index),p.cash),"")
end
local function options()
 open("options","ЭКСПРЕСС 24     /     ПАРАМЕТРЫ","Настройки",
  ("Звук   %d%%       Движение и скримеры   %s\nПодсказки   %s       Мышь   %.2f×\n\nНажми на параметр, чтобы изменить."):format(math.round(H.volume*100),H.motion and "обычные" or "слабее",H.guide and "вкл" or "выкл",H.sensitivity),"")
end
local function help()
 open("help","ПАМЯТКА КУРЬЕРА","Управление","WASD   Ходьба    /    Shift   Бег    /    E   Действие\nМышь или стрелки   Осмотреться\nW   Газ    /    S   Тормоз, затем задний ход\nA D   Руль   /   Пробел   Стоп   /   Q   Взгляд назад\nH   Фары    /    F   Фонарик    /    G   Карта\nM   Телефон    /    J   Журнал и код смены\nR   Отказ    /    P   Пауза    /    T   Разворот\nB   Блокнот    /    C   Приёмник на стоянке","")
end
local settingsFrom
local back
local function journal()
 H.mask=p.mask H.pack(p,math.ceil(battery))
 local rows={}
 for i=1,3 do table.insert(rows,("%d     %s"):format(i,S.has(p,i) and S.clues[i][1] or "—")) end
 local log=p.log:gsub("(...)", "%1 "):gsub("D","+"):gsub("R","–"):gsub("B","*")
 open("journal","ЗАКАЗЫ     /     + ОПЛАЧЕН     – ОТКАЗ","Журнал",
 (log=="" and "Пока нет закрытых заказов" or log).."\n"..table.concat(rows,"\n"),"")
end
local function read(i,archive)
 local page=i==4 and S.slip or S.clues[i]
 H.document(i)
 open(archive and "archive" or "note",i==4 and "ЭКСПРЕСС   24     /     ЗАКАЗ  21" or "АРХИВ     /     0"..i,page[1],page[2],"")
end
local function collect(i)
 if save("clue",i) then
  if i==2 then scenes.book(false) end
  paper(hall,"Invoice",false) paper(town.Fence,"Manifest",false)
  sound.play("paper") read(i)
 end
end
local function finish(a)
 if not save(a,q[2]) then return end
 if a=="D" then sound.play("paper") if index~=21 then motion.leave(q[2],now) end end
 close() carry=false returning=true hideVisitor()
 if #p.log==21 then
  flash=false panic=false driving=false speed=0
  motion.remove()
  scenes.start(a,ending)
  return
 end
 if a=="D" then
  deliveredAt=now
  district.handle(q[2],now)
  if inside and plan.ambush then ambush=now+plan.ambush end
 else sound.play("sms") end
 notify(a=="D" and "Посылка оставлена   /   +300 ₽" or "Заказ отклонён   /   без оплаты")
 if not inside and not p.shop then startOrder()
 elseif not inside and (auto-V()).Magnitude<23 and p.shop then home() shop() end
end
local function enter(landing,ten)
 hideVisitor()
 inside=true H.phone.Visible=false H.map.Visible=false
 if not landing then curtain(1.2) end
 district.arriveInside(now)
 if not returning and not plan.shown then
  plan.shown=true
  if plan.shadow then
   local where=index==11 and -40.5 or -23-(p.seed%3)*3
   dread.start("shadow",C(plan.side*4.68,200,where)*A(0,-plan.side*.28,0),now,plan.side)
  elseif plan.double then
   dread.start("double",C(2.42,200,-23.9)*A(0,-1.89,0),now)
  end
 end
 if ten or (not landing and index==7 and not scared) then
  if not landing then pos=V(0,0,27) yaw=pi pitch=.06 end
  notify("Лифт показал 10. В SMS сказано, что здесь девять этажей.",6)
 else
  if not landing then pos=V(0,0,3) yaw=0 pitch=0 end
  notify(("Этаж %d   /   квартиры %d – %d"):format(level,level*4-3,level*4),2.6)
 end
end
local function pursuit()
 scared=true ambush=nil H.phone.Visible=false H.map.Visible=false
 untilTime=0 lightsOut=0
 hideVisitor()
 chase=Hunt.new(index,p.seed,pos.Z,now,yaw)
 chase.startTilt=pitch
 dread.begin(chase)
end
local function near(v,r) return (pos-v).Magnitude<r end
local function interaction()
 if chase or dread.shock or turn or (inside and hold>0) then return end
 if passage.active() then return passage.prompt(pos,inside,district.power) end
 if driving then
  if math.abs(speed)>2 then return end
  local book=shift==4 and not S.has(p,2) and not returning
  local radio=S.radio[index] and not returning
  if radio then
   return (book and "[ B ]  Блокнот      " or "").."[ C ]  Приёмник      [ E ]  Выйти","leave"
  end
  if book then return "[ B ]   Блокнот на сиденье     [ E ]   Выйти","book" end
  return "[ E ]    Выйти из машины","leave"
 end
 if inside then
  if district.offered and near(district.slipPosition,5.6) then return "[ E ]    Прочесть листок из-под двери","slip" end
  if not returning and shift==2 and not S.has(p,1) and near(V(-3,0,-6),5) then return "[ E ]    Поднять накладную","invoice" end
  if not district.power and near(district.switchPosition,5.25) then return "[ E ]    Поднять рубильник","breaker" end
  local line,action=passage.prompt(pos,true,district.power)
  if line then return line,action end
  if index==7 and not scared and not returning and near(V(0,0,35),4.8) then return "[ E ]    Войти в открытую дверь","trap" end
  for i=1,4 do
   if near(V(i%2==1 and -5 or 5,0,i>2 and -35 or -13),4.8) then
    local n=(level-1)*4+i
    if n==q[2] and not returning and carry then return "[ E ]    Оставить у квартиры "..n,"deliver" end
    return "Квартира "..n..(returning and "   /   заказ закрыт" or "   /   другой адрес")
   end
  end
  return
 end
 if index==21 and carry and p.mask==7 and near(V(0,0,28),10) then return "[ E ]    Вернуть коробку диспетчеру","back" end
 if shift==5 and not S.has(p,3) and not returning and near(V(38,0,-275),6) then return "[ E ]    Взять ведомость","manifest" end
 if returning and p.shop and auto.Z>=-22 and near(V(0,0,28),12) then return "[ E ]    Закрыть смену","shop" end
 if near(goal,8) and not returning then
  if carry then
   if passage.unlocked then return "Зайди в подъезд через открытую дверь" end
   if passage.stage=="relatch" then return "Замок закрывается" end
   return "[ E ]    Домофон   /   "..S.address(index),"call"
  end
  return "Сначала возьми посылку из багажника"
 end
 if not returning and carry then
  for _,n in roads.ids do
   if n~=q[1] and near(S.house(n),8) then return "[ E ]    Домофон   /   дом "..n.."   ·   нужен "..q[1],"call",n end
  end
 end
 local trunk=car:GetPivot():PointToWorldSpace(V(0,0,7.3))
 if not returning and not carry and not S.owns(p,"bag") and near(trunk,5.1) then return "[ E ]    Взять коробку из багажника","take" end
 if near(auto,11.8) then
  if not carry and not returning and S.owns(p,"bag") then return "[ E ]    Сесть и взять коробку","drive" end
  return "[ E ]    Сесть за руль","drive"
 end
end
local function clearStreet(t)
 if not roads.onFoot(t) then return false end
 for _,o in obstacles do
  if math.abs(t.X-o[4].X)<o[2]+o[3] and math.abs(t.Z-o[4].Z)<o[2]+o[3] then
   local l=o[1]:PointToObjectSpace(t)
   if math.abs(l.X)<o[2] and math.abs(l.Z)<o[3] then return false end
  end
 end
 if t.X>44.6 and math.abs(t.Z+275)<11.8 then return false end
 if math.abs(t.X-30)<1 and math.abs(t.Z+275)<14 and (shift~=5 or math.abs(t.Z+275)>3) then return false end
 return true
end
local function dismount()
 local pivot=car:GetPivot()
 for _,x in {-5.7,5.7,-4.75,4.75} do
  local spot=pivot:PointToWorldSpace(V(x,0,0))
  if clearStreet(spot) then return spot end
 end
 return pivot:PointToWorldSpace(V(0,0,9))
end
local function dial(number)
 H.phone.Visible=false H.map.Visible=false untilTime=0
 hideVisitor()
 passage.dial(number)
end
local function use()
 local _,id,number=interaction()
 if hold>0 and id=="call" then return end
 if id=="take" then carry=true H.phone.Visible=false H.map.Visible=false sound.play("paper") notify("Коробка в руках. Можно сесть за руль.",2.2)
 elseif id=="drive" then
  curtain(.55) untilTime=0 H.phone.Visible=false H.map.Visible=false driving=true
  pitch=-.046 yaw=0 rearView=0 rearRate=0 lean=0 flash=false
  ignition=0 speed=0 steer=0 turn=nil
  sound.play("door") sound.play("start",nil,.97)
  if S.owns(p,"bag") and not carry and not returning then
   carry=true sound.play("paper") notify("Посылка в органайзере. Заберёшь её при выходе.",2.4)
  elseif H.guide and not head then notify("Включи фары   [ H ]",2.4,"H") end
 elseif id=="leave" or id=="book" then
  curtain(.55) ignition=nil driving=false pos=dismount() yaw=heading speed=0 pitch=0
  H.phone.Visible=false H.map.Visible=false sound.stop("start") sound.play("door",nil,.89)
 elseif id=="invoice" then collect(1)
 elseif id=="slip" then district.readSlip() sound.play("paper") read(4)
 elseif id=="manifest" then collect(3)
 elseif id=="call" then dial(number)
 elseif id=="breaker" then district.fix(now) notify("Свет есть. Лифт снова работает.",3)
 elseif id=="summon" then passage.call(inside)
 elseif id=="trap" then pursuit()
 elseif id=="deliver" then
  if index==21 then open("confirm","ПОСЛЕДНЯЯ ДОСТАВКА","Квартира 36","Оставить коробку у своей двери?","[ E ]   Оставить     [ M ]   Подумать") else finish("D") end
 elseif id=="shop" then home() shop()
 elseif id=="back" then finish("B") end
end
local digits={Zero="0",One="1",Two="2",Three="3",Four="4",Five="5",Six="6",Seven="7",Eight="8",Nine="9"}
local function tune(step)
 local broadcast=S.radio[index]
 frequency=math.clamp(frequency+step,0,20)
 local distance=math.abs(broadcast.station-frequency)
 local strength=math.max(1,8-math.ceil(distance*.66))
 H.tune(frequency,strength)
 car.Clock.Print.Ink.Text=("%.1f"):format(100+frequency/10)
 if distance==0 then
  tuned=true radioNoise=.012
  sound.play("signal",nil,1.05,.61)
  H.title.Text=broadcast.source
  H.body.Text="Слышны помехи и чей-то голос.\n\nЧтобы продолжить путь, выключи приёмник."
  H.transmission(broadcast.message)
  H.keys.Text="Сигнал пойман"
 else
  radioNoise=.042+.011*(8-strength)
  sound.play("relay",nil,.9+frequency*.023,.52)
  H.transmission(nil)
  H.title.Text="Между станциями"
  H.body.Text="Сквозь треск пробивается голос.\n\nМеняй частоту клавишами A и D. Чем длиннее шкала сигнала, тем ближе передатчик."
  H.keys.Text=""
 end
end
local function press(k)
 if busy or UIS:GetFocusedTextBox() then return end
 if scenes.running then
  if k=="P" then scenes.paused=not scenes.paused
  elseif k=="Space" or k=="E" then scenes.finish() end
  return
 end
 if modal=="offline" then
  if k=="E" then loadGame()
  elseif k=="L" then
   localOnly=true warning=true cloud=false p=p or S.fresh()
   if lost then resume() else menu() end
  end
  return
 end
 if not p then return end
 if modal=="radio" then
  if k=="C" or k=="E" or k=="M" then
   sound.stop("signal") radioNoise=nil car.Clock.Print.Ink.Text=S.time(index)
   close()
  elseif k=="A" or k=="D" then tune(k=="A" and -1 or 1) end
  return
 end
 if modal=="lost" then
  if k=="E" then resume() elseif k=="M" then menu() end
  return
 end
 if not modal and k~="P" and passage.key(k,digits[k],pos) then return end
 if modal and k~="Backspace" then sound.play("relay") end
 if modal=="code" then
  if k=="L" then menu()
  elseif k=="E" then if save("restore",H.entry.Text) then resume() elseif modal=="code" then restore("Проверь код и количество цифр.") end
  elseif k=="Backspace" then H.entry.Text=H.entry.Text:sub(1,-2)
  elseif digits[k] then H.entry.Text..=digits[k] end
  return
 end
 if modal=="intro" or modal=="pause" then
  if k=="O" or k=="U" then settingsFrom=modal if k=="O" then options() else help() end
  elseif modal=="intro" then
   if k=="E" then resume(true) elseif k=="L" and not cloud then restore() end
  elseif k=="P" then close()
  elseif k=="N" then open("quit","КОНТРОЛЬНАЯ ТОЧКА","Выйти в меню?","Продолжишь с последнего заказа, покупки или найденной улики. Текущее положение в мире сбросится.","")
  elseif k=="J" then back="pause" journal() end
  return
 end
 if modal=="quit" then if k=="E" then menu() elseif k=="M" then close() end return end
 if modal=="options" or modal=="help" then
  if k=="O" or k=="U" then if settingsFrom=="intro" then menu() else paused() end
  elseif modal=="options" then
   if k=="One" then H.volume=((math.round(H.volume*5)+1)%6)/5
   elseif k=="Two" then H.motion=not H.motion
   elseif k=="Three" then H.guide=not H.guide
   elseif k=="Four" then H.sensitivity=H.sensitivity>=1.5 and .5 or H.sensitivity+.25 end
   options()
  end
  return
 end
 if modal=="journal" then
  if k=="J" then if back=="shop" then shop() elseif back=="end" then ending() elseif back=="pause" then paused() else close() end
  elseif digits[k] then local i=tonumber(digits[k]) if i>=1 and i<=3 and S.has(p,i) then read(i,true) end end
  return
 end
 if dread.shock and not modal then
  if k=="P" then paused() end
  return
 end
 if k=="J" and not chase and (not modal or modal=="shop" or modal=="end") then back=modal journal() return end
 if modal=="shop" then
  if k=="E" then if save("next") then home() panic=false untilTime=0 startOrder(true) end
  elseif digits[k] then
   local item=S.goods[tonumber(digits[k])]
   if item then inspect(item) end
  end
 elseif modal=="product" then
  if k=="M" then
   if H.afterEnd then ending() else shop() end
  elseif k=="E" and H.canBuy then
   local item=product
   if save(item.id) then
    sound.play("paper")
    if H.afterEnd then lastBus()
    else shop(("Куплено   /   %s    −%d ₽"):format(item.title,item.price)) end
   end
  elseif digits[k] and not H.afterEnd then
   local item=S.goods[tonumber(digits[k])]
   if item then inspect(item) end
  end
 elseif modal=="end" then
  if k=="T" then
   if S.owns(p,"ticket") then lastBus() else inspect(S.goods[7]) end
  end
  if k=="N" then open("restart","СБРОС ПРОГРЕССА","Ещё одна неделя?","Текущая история будет заменена новой.","[ E ]   Начать сначала     [ M ]   Назад") end
 elseif modal=="restart" then
  if k=="E" and save("reset") then resume(true) elseif k=="M" then ending() end
 elseif modal=="note" or modal=="archive" then
  if k=="E" then if modal=="archive" then journal() else close() end end
 elseif modal=="refuse" or modal=="confirm" then
  if k=="M" then close() elseif k=="E" then finish(modal=="refuse" and "R" or "D") end
 elseif not modal then
  if k=="P" then paused()
  elseif chase then
   if k=="F" and Hunt.flash(chase,battery) then
    battery-=Hunt.cost
    if battery<=0 then flash=false end
    sound.play("relay",nil,1.3)
   end
  elseif turn then
   if k=="T" or k=="Space" then turn=nil speed=0 steer=0 notify("Манёвр прерван",1.3) end
  elseif k=="M" and not chase then phone()
  elseif k=="G" and not chase then
   H.phone.Visible=false
   if inside then
    if not district.power then notify("У окна в конце коридора слева горит красная лампа щитка.",3)
    elseif returning then
     notify("Вызови лифт у красной кнопки и нажми 0.",3)
    else
     local door=(q[2]%4==1 or q[2]%4==2) and "первая" or "вторая"
     notify(("Квартира %d   /   %s дверь %s от %s"):format(q[2],door,q[2]%2==0 and "справа" or "слева","лифта"),3)
    end
   else H.map.Visible=not H.map.Visible end
  elseif k=="T" and driving and ignition then return
  elseif k=="T" and driving and math.abs(speed)<.5 then
   turn=cockpit.turnaround(auto,heading,steer)
   if turn then
    H.phone.Visible=false H.map.Visible=false
    turnTime=0 speed=0 yaw=0 pitch=-.046
   else notify("Выровняй машину вдоль улицы и оставь место спереди и сзади.",3.5) end
  elseif k=="F" and not driving then
   sound.play("relay") flash=not flash and battery>0
   if battery<=0 then notify("Заряд исчерпан. Батарейки продаются в кассе.",3) end
  elseif k=="H" then sound.play("relay") head=not head
  elseif k=="C" and driving and not returning and S.radio[index] then
   if math.abs(speed)>2 then notify("Сначала останови машину.",2) return end
   speed=0
   open("radio","УКВ     /     СЕВЕРСК-17","","","")
   tune(0)
  elseif k=="B" and driving and shift==4 and not S.has(p,2) and math.abs(speed)<2 and not returning then collect(2)
  elseif k=="R" and not returning and not chase then
   open("refuse","ДИСПЕТЧЕР     /     "..S.address(index),"Отказ от заказа","Оплаты за эту доставку не будет. Решение попадёт в журнал.","[ E ]   Отказаться     [ M ]   Назад")
  elseif k=="E" and not (inside and hold>0) then use() end
 end
end
H.onpress=press
UIS.InputBegan:Connect(function(input,used)
 if used or busy or modal or scenes.running then return end
 if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
  if passage.focus then
   passage.click(Cam,Vector2.new(input.Position.X,input.Position.Y),pos)
  elseif not chase and not dread.shock then
   local _,id=interaction()
   if id=="call" or id=="summon" or passage.cab and passage.stage=="ready" then press("E") end
  end
 end
end)
-- InputContext is suspended while a TextBox is focused. Handle only the
-- two fields' own menu shortcuts here, leaving editing and Ctrl+C/V native.
UIS.InputBegan:Connect(function(input)
 if input.UserInputType~=Enum.UserInputType.Keyboard then return end
 local field=UIS:GetFocusedTextBox()
 if field~=H.copy and field~=H.entry then return end
 if UIS:IsKeyDown(Enum.KeyCode.LeftControl) or UIS:IsKeyDown(Enum.KeyCode.RightControl) then return end
 local k=input.KeyCode.Name:gsub("^Keypad","")
 if field==H.entry then
  if k~="E" and k~="L" then return end
 elseif k~="E" and k~="J" and not digits[k] then return end
 local page=modal
 field:ReleaseFocus(false)
 task.defer(function()
  if modal==page then press(k) end
 end)
end)
local keys={}
local context=Instance.new("InputContext") context.Name="Courier" context.Priority=2400 context.Sink=true context.Enabled=true
local function bind(key)
 local act=Instance.new("InputAction") act.Name=key act.Type=Enum.InputActionType.Bool act.Parent=context
 local input=Instance.new("InputBinding") input.KeyCode=Enum.KeyCode[key] input.Parent=act
 act.Pressed:Connect(function() press(key) end) keys[key]=act
end
for key in digits do
 bind(key)
 local num=Instance.new("InputBinding")
 num.KeyCode=Enum.KeyCode["Keypad"..key] num.Parent=keys[key]
end
for _,k in {"P","U","O","W","A","S","D","E","G","M","J","R","F","H","Q","B","N","L","T","C","Backspace","LeftShift","Left","Right","Up","Down","Space"} do bind(k) end
for _,name in {"Return","KeypadEnter"} do
 local action=Instance.new("InputAction")
 action.Name="Submit"..name action.Type=Enum.InputActionType.Bool action.Parent=context
 local binding=Instance.new("InputBinding")
 binding.KeyCode=Enum.KeyCode[name] binding.Parent=action
 action.Pressed:Connect(function()
  if modal=="code" or passage.focus then press("E") end
 end)
end
context.Parent=RS
local function axis(a,b) return (keys[a]:GetState() and 1 or 0)-(keys[b]:GetState() and 1 or 0) end
local function drive(dt,x,z,brake)
 if ignition then
  ignition+=dt
  speed=0
  if sound.running(ignition) then ignition=nil end
  return
 end
 local distance,impact
 if turn then
  turnTime+=dt
  local done
  local prev,oldHeading,s0=auto,heading,speed
  auto,heading,steer,speed,done=cockpit.follow(turn,turnTime)
  if not auto then
   auto=prev heading=oldHeading turn=nil speed=0 steer=0
   notify("Не хватает места. Продолжи разворот вручную.",3)
   return
  end
  fuel=math.max(0,fuel-(math.abs(s0)+math.abs(speed))*.5*dt*.045)
  placeCar()
  if done then turn=nil notify("Разворот завершён",1.3) end
  return
 end
 auto,heading,steer,speed,distance,impact=cockpit.advance(auto,heading,steer,speed,dt,x,z,brake,fuel>0 and 41 or 15,S.owns(p,"brakes"))
 fuel=math.max(0,fuel-distance*.045)
 if distance>0 then placeCar() end
 if impact>2 and now-lastImpact>1.3 then
  lastImpact=now
  sound.play("door")
  if H.guide then notify("Край дороги. Поверни руль и смени направление.",2.3) end
 end
 if returning and p.shop and auto.Z>=-20 and math.abs(speed)<2 then home() shop() end
end
local function walk(dt,x,z)
 local direction=A(0,yaw,0):VectorToWorldSpace(V(x,0,-z))
 local fast=keys.LeftShift:GetState()
 local sprint=S.owns(p,"coffee") and 22.8 or 19
 local delta=direction.Magnitude>0 and direction.Unit*(fast and sprint or 11)*dt or V()
 local previous=pos
 local v=pos+delta
 local transit,angle,change
 if not chase and not driving then transit,angle,change=passage.step(pos,v,yaw,inside,district.power) end
 if transit then
  pos=transit yaw=angle
  if change=="board" then
   inside=false ambush=nil
   hideVisitor() H.map.Visible=false H.phone.Visible=false
   if returning then motion.remove() end
  elseif change=="hall" or change=="ten" then
   enter(pos,change=="ten")
  elseif change=="street" and returning then
   motion.remove() hideVisitor()
   if not p.shop then startOrder() end
  end
  if change then previous=pos end
 elseif inside then
  local maxZ=index==7 and not scared and (not returning or pos.Z>7) and 35 or 7
  if chase and chase.sign==1 then maxZ=36 end
  local targetZ=chase and Hunt.constrain(chase,v.Z) or v.Z
  pos=V(math.clamp(v.X,-5.45,5.45),0,math.clamp(targetZ,-46,maxZ))
  if plan.threshold and pos.Z<plan.threshold and not scared and not returning then pursuit() end
 else
  local function valid(t)
   local localPos=car:GetPivot():PointToObjectSpace(t)
   if math.abs(localPos.X)<4.17 and math.abs(localPos.Z)<8.05 then return false end
   return clearStreet(t)
  end
  -- Keep a coffee-assisted sprint from stepping through a thin railing
  -- on a slow frame. Resolve each axis to preserve sliding along walls.
  local steps=math.ceil(delta.Magnitude/.72)
  for i=1,steps do
   local a=V(pos.X+delta.X/steps,0,pos.Z)
   if valid(a) then pos=a end
   a=V(pos.X,0,pos.Z+delta.Z/steps)
   if valid(a) then pos=a end
  end
 end
 local moved=(pos-previous).Magnitude
 phase+=moved*.78
 return moved/math.max(.001,dt)
end
local function resolveChase(outcome)
 local caught=outcome=="taken"
 curtain(caught and 1.84 or .72)
 sound.stop("inhale") sound.stop("snarl") sound.stop("hiss")
 sound.play(caught and "knock" or "lift",nil,caught and .73 or 1)
 chase=nil panic=true still=0 hideVisitor()
 H.hud.Visible=true H.hunt(nil)
 pitch=0 yaw=0
 if caught then
  motion.remove()
  local lost=math.min(20,math.ceil(battery))
  battery=math.max(0,battery-20)
  flash=false
  local penalty=lost>0 and ("   /   −%d%% заряда"):format(lost) or ""
  if returning then
   -- The dispatcher already signed off. Never pay or post the order twice.
   pos=V(0,0,-39) yaw=pi
   notify("Очнулся у окна. Заказ оплачен. К лифту!"..penalty,5)
  else
   inside=false carry=false
   passage.prepare(index,level,p.seed)
   -- The phantom storey is shown once per attempt, even after a capture.
   if index==7 then passage.tenth=true end
   local trunk=car:GetPivot():PointToWorldSpace(V(0,0,9.46))
   pos=clearStreet(trunk) and trunk or dismount()
   yaw=math.atan2(pos.X-auto.X,pos.Z-auto.Z)
   notify((S.owns(p,"bag") and "Коробка в салоне. Сядь за руль." or "Коробка снова в багажнике.")..penalty,5)
  end
 else
  pos=V(0,0,2)
  local recovery=S.owns(p,"coffee") and " Кофе помогает. Шаги стихнут через 5 секунд." or " Ложные шаги стихнут через 20 секунд в стоящей машине."
  notify("Успел к лифту."..recovery,6)
 end
end
local function startle()
 if not plan.shock or chase or not inside or hold>0 then return end
 local entry=plan.shock=="stairs"
 local approaching=entry and not returning and pos.Z<plan.strikeAt
 local leaving=not entry and deliveredAt and returning and now-deliveredAt>.38
  and pos.Z>=plan.strikeAt and pos.Z< -2.52
 if not (approaching or leaving) then return end
 if H.map.Visible or H.phone.Visible then return end
 dread.surprise(plan.shock,now,Cam.CFrame,plan.side,H.motion)
 plan.shock=nil
end
local function events(dt,glance)
 if watch then updateWatch(dt) end
 startle()
 if dread.shock then
  dread.strike(now,Cam)
  if not dread.shock then H.hud.Visible=true end
 end
 if district.update(now,driving and auto or pos,inside,chase,returning,H.motion,dread.shock) then
  notify("Погас свет. У окна горит красная лампа щитка.",4.5)
 end
 if inside and not returning and not chase and not dread.shock and not didLook and pos.Z< -11 and index~=17 then
  didLook=true
  if plan.passing then
   dread.start("hall",C(0,200,-43),now,event%2==1 and 1 or -1)
  elseif shift>=2 and index~=11 and not (plan.double or plan.shadow or plan.shock) then sound.play("hinge",V(6,204,-35),.9+index%4*.06) end
 end
 -- Give the box time to land. If the player walks all the way to the
 -- window, wait for a clear approach instead of spawning on top of them.
 if ambush and now>=ambush and inside and returning and not scared and pos.Z>=-36 then
  if pos.Z< -13 then pursuit() else ambush=nil end
 end
 if chase then
  local result=Hunt.step(chase,dt,pos.Z,pos.X)
  if result then
   resolveChase(result)
  else
   local root=C(chase.x,200+floorY(chase.z),chase.z)*A(0,chase.sign==1 and pi or 0,0)
   yaw=dread.follow(chase,Cam,root,dt,glance,H.motion)
   pitch=-.064
  end
 end
 if panic then
  local coffee=S.owns(p,"coffee")
  if coffee or driving and math.abs(speed)<.1 then still+=dt else still=0 end
  if still>=(coffee and 5 or 20) then panic=false sound.play("gust") notify("Снова тихо.") end
 end
 local stop=roads.blocks[q[1]].stop
 local at=driving and auto or pos
 if not passage.active() and not returning and not seen and not inside and ((at-stop).Magnitude<34 or (at-goal).Magnitude<30) then
  seen=true
  district.arrive(now,goal)
  if event==1 then sound.play("knock",goal+V(0,5,0))
  elseif event==2 then sound.play("gust")
  elseif event==3 and shift~=2 and index>2 and not plan.boot then dread.roadside(goal,driving and auto or pos,lamps,now)
  elseif event==4 then lightsOut=now+2.7
  elseif event==5 then sound.play("sms") notify("Входящие   /   отправитель не найден")
  else sound.play("lift") end
  if index==3 then sound.play("knock",car:GetPivot():PointToWorldSpace(V(0,2,7))) notify("Из багажника трижды постучали.") end
  if index==9 and not tuned then sound.play("gust") car.Clock.Print.Ink.Text="SOS" notify("Магнитола выключена. Кто передаёт SOS?") end
  if index==19 then notify("Фонари загораются один за другим.") end
  if index==20 then town.Block14.Address.Print.Ink.Text="36" end
  if index==21 then notify("В почтовом ящике твоя фамилия. Ты здесь живёшь.",6) end
 end
 if plan.boot and not behind and seen and not returning and driving and not turn
  and math.abs(speed)<1.9 and (auto-stop).Magnitude<20 and not H.map.Visible and not H.phone.Visible then
  local root=car:GetPivot()*C(0,0,11.38)*A(0,pi,0)
  if clearStreet(root.Position) then
   behind=true
   dread.start("behind",root,now,nil,car["Rear glass"])
   if H.guide then notify("Кто-то скребёт багажник. Оглянись   [ Q ]",2.5,"Q") end
  end
 end
 local blink=event==4 and now<lightsOut and H.motion and math.sin(now*8)>0
 for _,l in lamps do l.Enabled=head and not blink l.Range=p.upgrade and 75 or 45 end
 if not passage.active() and not watch and not chase and not dread.shock then
  dread.update(now,dt,Cam.CFrame,driving,driving and auto or pos,H.motion,flash,H.map.Visible or H.phone.Visible or hold>0)
 end
 for _,v in parcel do v.Transparency=(driving and carry) and 0 or 1 end
end
local function display()
 if passage.stage=="attack" or passage.dead or dread.shock then H.hud.Visible=false H.alarm.Text="" return end
 H.hunt(chase,Hunt.cost,battery)
 if chase then return end
 local text=interaction()
 local message=passage.message()
 if message and message~=passage.lastLine then H.notify(message) untilTime=0 end
 passage.lastLine=message
 H.box.Visible=text~=nil and not passage.focus and not H.phone.Visible and (not driving or rearView<.33) H.prompt.Text=text or ""
 if promptKey and (not driving or promptKey=="H" and head or promptKey=="Q" and rearView>.26) then
  promptKey=nil untilTime=0
 end
 H.toast.Visible=(message~=nil or now<untilTime) and not H.phone.Visible and not (driving and rearView>.26)
 local closeup=passage.focus~=nil or passage.stage=="risk"
 H.meters(p.cash,math.ceil(fuel),math.ceil(battery),closeup)
 local toCar=not passage.active() and not inside and not driving and not near(auto,14) and not carry
 local target=toCar and auto or returning and V(0,0,16) or goal
 local here=driving and auto or pos
 local stop=returning and V(0,0,9) or roads.blocks[q[1]].stop
 local point,remain,hint=target,(target-here).Magnitude,nil
 if driving and (here-stop).Magnitude>=18 then
  point,remain,hint=roads.guide(here,stop,car:GetPivot().LookVector)
 elseif not driving and not inside and (here-target).Magnitude>82 then
  point,remain=roads.guide(here,toCar and auto or stop)
 end
 local delta=point-here
 if H.map.Visible then
  H.plot(here,not returning and q[1],driving and heading or yaw,auto,heading,driving,
   toCar,index==21 and p.mask==7,shift==5 and not S.has(p,3) and S.owns(p,"finder"))
 end
 H.instruments(driving,steer,speed,head,ignition)
 H.cross.Visible=not driving and not passage.focus and not passage.cab
 H.nav.Visible=not closeup and not H.phone.Visible and H.guide and not chase
 local rel=Cam.CFrame:VectorToObjectSpace(delta)
 local arrow=rel.Z>math.abs(rel.X) and "↓" or math.abs(rel.X)>math.abs(rel.Z) and (rel.X<0 and "←" or "→") or "↑"
 H.nav.Text=inside and ("ЭТАЖ   "..(pos.Z>26 and 10 or level)) or ("%s   %d м   %s"):format(toCar and "Машина" or returning and "Склад" or "Дом "..q[1],math.round(remain/3),arrow)
 if passage.active() then
  H.nav.Text=passage.cab and (passage.stage=="riding" and "ЛИФТ" or passage.dock==passage.scene.ten and "ЭТАЖ   10" or passage.floor==0 and "ДВОР" or "ЭТАЖ   "..passage.floor) or (passage.lobby and "ВЕСТИБЮЛЬ" or "ДОМОФОН")
  H.goal.Text=passage.goal(returning) or ""
 elseif turn then H.goal.Text="Разворот   /   Пробел для отмены"
 elseif inside and not district.power then H.goal.Text="Верни питание у окна в конце коридора"
 elseif returning then
  if inside then
   H.goal.Text=pos.Z>8 and "Спустись по лестнице к лифту" or "Вернись к лифту"
  elseif driving then H.goal.Text="Остановись у «Экспресс 24»"
  elseif auto.Z>=-22 and near(V(0,0,28),12) then H.goal.Text="Закрой смену у окна выдачи"
  else H.goal.Text=toCar and "Верни машину на склад" or "Садись за руль. Пора на склад" end
 elseif inside then
  H.goal.Text=pos.Z>9 and "В доме девять этажей. Спустись по лестнице" or ("Найди дверь %d на этаже %d"):format(q[2],level)
 elseif driving then
  if (here-stop).Magnitude>=18 then H.goal.Text="К дому "..q[1].."   /   "..roads.blocks[q[1]].street
  elseif math.abs(speed)>2 then H.goal.Text="Остановись у подъезда"
  else H.goal.Text=carry and "Выйди с коробкой у дома "..q[1] or "Забери коробку из багажника" end
 elseif carry and passage.unlocked then H.goal.Text="Заходи через открытую дверь"
 elseif carry then H.goal.Text=index==21 and p.mask==7 and "К двери или в диспетчерскую" or near(auto,12) and delta.Magnitude>65 and "Садись за руль" or "Отнеси коробку в подъезд"
 else H.goal.Text=near(auto,15) and (S.owns(p,"bag") and "Садись за руль. Коробка в салоне" or "Забери коробку у заднего бампера") or "Вернись к машине за коробкой" end
 if driving and not turn then
  if ignition then H.goal.Text="Завожу двигатель…"
  elseif fuel<=0 then H.goal.Text="Резерв топлива   /   малая скорость"
  elseif H.guide and delta.Magnitude>15 and car:GetPivot().LookVector:Dot(delta.Unit)<-.72 then H.goal.Text="Адрес позади. Разворот   [ T ]"
  elseif H.guide and hint and hint~="" then H.goal.Text=hint..(" через %d м   /   "):format(math.max(1,math.round(delta.Magnitude/3)))..(returning and "склад" or "дом "..q[1]) end
 end
 H.hint.Visible=H.guide and not chase and not H.phone.Visible and (not H.toast.Visible or passage.focus~=nil)
 H.hint.Text=passage.hint() or driving and "W S   газ и тормоз       A D   руль       Пробел   стоп       T   разворот       Q   назад       H   фары       G   карта       P   пауза"
  or "Shift   бег        F   фонарик        G   "..(inside and "этаж" or "карта").."        M   сообщения        J   журнал        R   отказ        P   пауза"
 local coffee=S.owns(p,"coffee")
 H.alarm.Text=not closeup and panic and (still>0 and ("ТРЕВОГА     /     %d с"):format((coffee and 5 or 20)-math.floor(still)) or "ТРЕВОГА   /   ПОСТОЙ В МАШИНЕ") or ""
 local targetPoint,evidence,tip
 if not passage.active() and not returning and not chase and S.owns(p,"finder") then
  if not inside then
   targetPoint=goal+V(0,11,0)
   if shift==2 and not S.has(p,1) then tip="Накладная у лифта"
   elseif shift==4 and not S.has(p,2) then tip="Блокнот в машине   [ B ]"
   elseif shift==5 and not S.has(p,3) then
    local offset=V(38,0,-275)-here
    local direction=math.abs(offset.X)>math.abs(offset.Z) and (offset.X<0 and "к западу" or "к востоку") or (offset.Z<0 and "к северу" or "к югу")
    tip=offset.Magnitude<6 and "Ведомость у твоих ног" or ("Ведомость   %d м   %s"):format(math.round(offset.Magnitude/3),direction)
    if offset.Magnitude<92 then evidence=V(38,4,-275) end
   end
  elseif shift==2 and not S.has(p,1) then
   evidence=V(-3,202,-6) tip="Накладная на полу слева"
  end
 end
 H.finder(targetPoint,evidence,tip,coffee and not closeup)
end
local function render(delta)
 local dt=math.min(delta,.06)
 if driving then dt=math.max(dt,math.min(delta,.12)) end
 local film=scenes.running
 if not busy and not scenes.paused and (not modal or modal=="intro" or modal=="end" or modal=="load") then now+=dt end
 Cam.CameraType=Enum.CameraType.Scriptable
 UIS.MouseIconEnabled=modal~=nil or passage.focus~=nil
 UIS.MouseBehavior=(modal or passage.focus) and Enum.MouseBehavior.Default or Enum.MouseBehavior.LockCenter
 context.Enabled=not UIS:GetFocusedTextBox()
 local title=modal=="intro" or modal=="load" or modal=="offline" or modal=="code" or (modal=="options" or modal=="help") and settingsFrom=="intro"
 if not modal and not busy and not film then hold=math.max(0,hold-dt) end
 local foot=0
 if film then
  scenes.tick(dt)
 elseif title then
  local t=H.motion and now or 0
  Cam.CFrame=CFrame.lookAt(V(-9+math.sin(t*.19)*.45,4.35+.10*math.sin(t*.21),19+.65*math.cos(t*.17)),V(-8.6,5,-11)) Cam.FieldOfView=64
 elseif modal=="end" or modal=="restart" then
  local kind=p.log:sub(-1)
  if kind=="B" then Cam.CFrame=CFrame.lookAt(V(-14,5,11),V(-6,6,32))
  elseif kind=="D" then Cam.CFrame=CFrame.lookAt(V(-23,6,-207),V(-49,11,-198))
  else Cam.CFrame=CFrame.lookAt(V(9,4,-338),V(-4,7,-411)) end
 elseif modal=="shop" then Cam.CFrame=CFrame.lookAt(V(11,5,9),V(4,7,31))
 elseif not modal and not busy then
  local mouse=UIS:GetMouseDelta()*H.sensitivity
  if not passage.locked() and not passage.align and not chase and not dread.shock then
   yaw+=-mouse.X*.0034+axis("Left","Right")*dt*2.35
   pitch=math.clamp(pitch-mouse.Y*.0034+axis("Up","Down")*dt*1.6,-1.23,1.26)
  end
  local glance=keys.Q:GetState()
  if driving then
   yaw=math.clamp(yaw,-1.38,1.38) pitch=math.clamp(pitch,-.55,.37)
   drive(dt,axis("D","A"),axis("W","S"),keys.Space:GetState())
   if modal then return end
   -- The driver leans towards the middle to see between the headrests.
   local lookBack=glance and 1 or 0
   -- Closed-form critically damped look. Releasing Q halfway preserves velocity.
   if H.motion then
    local offset=rearView-lookBack
    local follow=rearRate+offset*12
    local damp=math.exp(-dt*12)
    rearView=lookBack+(offset+follow*dt)*damp
    rearRate=(rearRate-12*follow*dt)*damp
   else
    rearView=lookBack rearRate=0
   end
   local corner=math.clamp(steer*speed/9,-1,1)
   lean=H.motion and lean+(corner-lean)*(1-math.exp(-dt*5)) or 0
   local turn=(yaw+lean*.098)*(1-rearView)-pi*rearView
   local tilt=pitch*(1-rearView)-rearView*.033
   Cam.CFrame=car:GetPivot()*C(-1.43+rearView*1.43,4.27+rearView*.453,.55-rearView*.36+rearView^5*1.96)*A(0,turn,0)*A(tilt,0,-lean*.018)
  else
   local status=passage.tick(dt,pos,inside,district.power,returning,H.motion)
   if status=="lost" then
    H.cut(nil,.84) flash=false
    fuel=p.fuel battery=p.battery
    sound.play("knock",nil,.56,.52)
    open("lost","СЕВЕРСК-17     /     ЧУЖОЙ ЭТАЖ","Смена оборвалась",passage.loss(pos,returning,p.shop),"")
    return
   end
   pos,yaw,pitch=passage.center(pos,yaw,pitch,dt,H.motion)
   if not passage.locked() and hold<=0 and not dread.shock and (not chase or chase.free) then foot=walk(dt,axis("D","A"),axis("W","S")) end
   local y=inside and 200+floorY(pos.Z) or passage.lobby and .21 or 0
   bob+=((foot>0 and H.motion and .056 or 0)-bob)*(1-math.exp(-dt*11))
   local offset=math.sin(phase)*bob
   local roll=bob*.105*math.sin(phase*.5)
   if passage.cab then Cam.CFrame=passage.eye(pos,yaw,pitch,offset,roll,H.motion)
   else Cam.CFrame=C(pos+V(0,y+5.1+offset,0))*A(0,yaw,0)*A(pitch,0,roll) end
   passage.view(Cam,dt,H.motion)
  end
  local lens=driving and (77-(H.motion and 13*rearView^3 or 0)) or chase and H.motion and 82 or 71
  Cam.FieldOfView+=(lens-Cam.FieldOfView)*(1-math.exp(-dt*8))
  if flash and not passage.focus then
   battery=math.max(0,battery-dt*.42)
   if battery==0 then flash=false notify("Батарейка села.",2.6) end
  end
  events(dt,glance) display()
  if warning and cloud==false and now>=untilTime then
   notify("Связи с облаком нет. Сохрани код из журнала [ J ].",5)
   warning=false
  end
 end
 if modal or film then H.alarm.Text="" H.hunt(nil) end
 Cam.Focus=Cam.CFrame*C(0,0,-14)
 torch.CFrame=Cam.CFrame
 spot.Enabled=flash and not passage.focus and not passage.dead and passage.stage~="attack" and not modal and not film and not (chase and chase.grab) and not dread.shock
 spill.Enabled=spot.Enabled
 local indoors=if film then scenes.inside else inside or passage.cab or passage.lobby
 district.air(now,Cam.CFrame,indoors,H.motion,car:GetPivot(),lamps[1].Enabled and lamps[1].Range,spot.Enabled)
 if indoors and drops.Enabled then drops:Clear() end
 rain.Position=Cam.CFrame.Position+V(0,26,0) drops.Enabled=not indoors
 local pulse=(chase or dread.shock) and .071 or indoors and .068 or 0
 if math.abs(pulse-fx.Contrast)<.0001 then fx.Contrast=pulse else fx.Contrast+=(pulse-fx.Contrast)*(1-math.exp(-dt*7)) end
 local departure=scenes.roadSpeed
 if departure then
  cockpit.update(car,scenes.paused and 0 or dt,departure,0,true,head,now)
 else
  cockpit.update(car,(modal or film or busy) and 0 or dt,speed,steer,driving,head,now,ignition)
 end
 local acting=title or scenes.courier
 motion.update(scenes.paused and 0 or dt,now,acting,chase,carry and not driving and not modal and not film and not chase and not dread.shock and not passage.focus and not passage.cab and not passage.from,Cam.CFrame,phase,H.motion,scenes.turn,scenes.anchor,scenes.double)
 if chase and chase.grab and not modal then
  dread.capture(chase,Cam,H.motion)
  Cam.Focus=Cam.CFrame*C(0,0,-2)
 end
 if not modal and not film then
  dread.expose(chase,Cam.CFrame,H.motion,now)
  passage.late(Cam,H.motion)
  if passage.cab then Cam.Focus=Cam.CFrame*C(0,0,-4) end
 end
 local rpm=departure or driving and math.abs(speed)*(speed<0 and 1.45 or 1) or 0
 engine+=(rpm-engine)*(1-math.exp(-dt*7))
 sound.mix(dt,{inside=indoors,car=driving or departure~=nil,starting=ignition~=nil,speed=engine,foot=foot,panic=panic,chase=chase,shock=dread.shock,
  foe=chase and V(chase.x,200+floorY(chase.z),chase.z),time=now,volume=H.volume,
  menu=modal~=nil,tuning=radioNoise,noise=index==9 and seen and driving and not returning and not tuned,
  power=district.power,rain=district.rain or 1,wrong=passage.stage=="risk" or passage.stage=="attack",
  paused=scenes.paused or modal=="pause" or modal=="quit" or modal=="journal" or modal=="archive"
   or settingsFrom=="pause" and (modal=="options" or modal=="help")})
end
local function autoPause()
 if scenes.running then scenes.paused=true
 elseif p and not modal and not busy then paused() end
end
UIS.WindowFocusReleased:Connect(autoPause)
game:GetService("GuiService").MenuOpened:Connect(autoPause)
Run:BindToRenderStep("NightDelivery",Enum.RenderPriority.Camera.Value+5,render)
loadGame=function()
 busy=true
 open("load","","","ОКТЯБРЬ  2007","Соединение с диспетчером…")
 local deadline=os.clock()+14
 local reads=0
 repeat
  remote=remote or RS:FindFirstChild("Dispatch")
  -- The first simulation frame can outlast the initial connection budget.
  -- Give a second read time to complete. Never replay a gameplay action here.
  if remote then reads+=1 end
  local state,c,r=request("load",nil,math.max(2,deadline-os.clock()))
  if state and S.valid(state) then
   busy=false p=state cloud=c recovered=r
   fuel=p.fuel battery=p.battery
   warning=not c and not Run:IsStudio()
   if lost then lost=false resume() else menu() end
   return
  end
  task.wait(.36)
 until os.clock()>=deadline and (not remote or reads>=2)
 busy=false
 open("offline","ЭКСПРЕСС   24","Нет связи","Сервер не ответил. Можно повторить подключение или играть локально. Для продолжения сохрани код из журнала.","")
end
loadGame()
