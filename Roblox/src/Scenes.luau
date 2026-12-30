-- Staged with the same objects as gameplay. Everything animated here is restored
-- from its original transform on completion, including a skip on the first frame.
local H=require(script.Parent.HUD)
local sound=require(script.Parent.Soundscape)
local motion=require(script.Parent.Motion)
local cockpit=require(script.Parent.Cockpit)
local NightBus=require(script.Parent.NightBus)
local world=workspace:WaitForChild("Seversk")
local hall=world.Hall
local cam=workspace.CurrentCamera
local lighting=game:GetService("Lighting")
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local look=CFrame.lookAt
local S={running=false,paused=false}
local scenes={}
local function ease(t)
 t=math.clamp(t,0,1)
 return t*t*(3-2*t)
end
local function shot(from,to,near,far,fov,t)
 local u=H.motion and ease(t) or .52
 cam.CFrame=look(from:Lerp(to,u),near:Lerp(far,u))
 cam.FieldOfView=fov
end
local function remember(o,key)
 S.saved[o]=S.saved[o] or {}
 local props=S.saved[o]
 if props[key]==nil then props[key]=o[key] end
 return props[key]
end
local function move(o,pivot,offset)
 local base=remember(o,"CFrame")
 o.CFrame=pivot*offset*pivot:ToObjectSpace(base)
end
local function cue(key,when,name,pos,speed,volume)
 if S.t>=when and not S.played[key] then
  S.played[key]=true sound.play(name,pos,speed,volume)
 end
end
local function cut(n,at)
 if S.t>=at and not S.played[n] then
  S.played[n]=true H.cut(nil,.33)
 end
end
local function boxAt(cf)
 if not S.box then
  S.box,S.offset=motion.caseProp()
  S.box:PivotTo(cf*S.offset)
  S.box.Parent=S.stage
 end
 S.box:PivotTo(cf*S.offset)
end
local function clock()
 if S.clock then return S.clock end
 local window=world.Office.Glass
 remember(window,"Color")
 window.Color=Color3.fromHex("B47946")
 local bloom=lighting:FindFirstChildOfClass("BloomEffect")
 if bloom then remember(bloom,"Intensity") bloom.Intensity=.18 end
 local body=Instance.new("Part")
 body.Anchored=true body.CanCollide=false body.CanTouch=false body.CanQuery=false
 body.Name="ShiftClock" body.Size=V(3.2,1.22,.25) body.CFrame=C(0,5.76,30.96)
 body.Color=Color3.fromHex("11191A") body.Parent=S.stage
 local gui=Instance.new("SurfaceGui")
 gui.CanvasSize=Vector2.new(420,156) gui.LightInfluence=0 gui.Parent=body
 local dial=Instance.new("TextLabel")
 dial.Size=UDim2.fromScale(1,1) dial.BackgroundTransparency=1
 dial.Font=Enum.Font.Code dial.TextColor3=Color3.fromHex("FFAD51")
 dial.TextSize=129 dial.Parent=gui
 S.clock=dial
 return dial
end
local function call(t)
 local at=world.Dispatch.Handset.Position
 cue("ring",.18,"ring",at)
 clock().Text="23:17"
 local shake=H.motion and math.sin(t*82)*.038*ease((2.3-t)/.52) or 0
 for _,o in world.Dispatch:GetChildren() do
  if o.Name=="Handset" or o.Name=="Grip" then
   o.CFrame=remember(o,"CFrame")*C(shake,.5*math.abs(shake),0)
  end
 end
 shot(V(-7,5.85,24.5),V(-4,4.78,26),V(-1.3,4.8,30.3),V(-2.04,4.53,30.3),43,t/2.63)
end
scenes[1]={5.85,"ОКТЯБРЬ  2007     /     ДИСПЕТЧЕРСКАЯ",function(t)
 if t<2.6 then
  call(t)
  return "— Вы мой новый курьер?"
 end
 cut(1,2.6)
 if not S.courier then sound.stop("ring") end
 cue("click",2.69,"relay")
 S.courier=true
 S.turn=H.motion and ease((t-3.1)/1.15) or 0
 shot(V(-16,6.12,12),V(-12,5.1,14.4),V(-4,4.13,5.5),V(-5.3,4.62,6),46,(t-2.6)/3.35)
 return "— Коробки в багажнике. Оставляйте у двери. Ответа не ждите."
end}
local function setWindow(room,energy)
 local glass,wall,lamp=room.Glass,room.Wallpaper,room.Bulb.Lamp
 remember(glass,"Transparency") remember(wall,"Color") remember(wall,"Material")
 remember(lamp,"Brightness") remember(lamp,"Enabled")
 glass.Transparency=.89*energy
 wall.Color=Color3.fromRGB(21,27,30):Lerp(Color3.fromRGB(247,174,88),energy)
 wall.Material=energy>.01 and Enum.Material.Neon or Enum.Material.SmoothPlastic
 lamp.Brightness=2.4*energy lamp.Enabled=energy>.01
end
scenes[4]={4.87,"23:17     /     МИРА, 12      •      ВТОРОЙ ЭТАЖ",function(t)
 local room=world.Block12.WatchRoom
 local root=room:GetPivot()
 local function pt(x,y,z) return root:PointToWorldSpace(V(x,y,z)) end
 local window=pt(0,7,2.4)
 lighting.ExposureCompensation=remember(lighting,"ExposureCompensation")-.5
 local fade=H.motion and ease((t-3.63)/.32) or ease((t-3.35)/.78)
 setWindow(room,.78*(1-fade))
 cue("tick",1.63,"knock",window,.805,.8)
 cue("shift",2.84,"joint",window,.84,.83)
 cue("off",3.78,"relay")
 if t<1.78 then
  shot(pt(8,-4.05,29),pt(2,-2.16,22),pt(0,4.2,0),window,44,t/1.82)
 else
  cut("watch",1.78)
  if not S.window then
   S.window={inView=true,yaw=.22,pitch=.21,reaction=0,variant=1}
   motion.stalk(root,S.window)
  end
  S.window.reaction=H.motion and ease((t-2.73)/.254) or .34
  S.window.yaw=-.31+.46*S.window.reaction
  shot(pt(3.21,4.67,15.2),pt(.22,5.92,12.41),pt(.26,7.36,0),pt(.21,7.96,.5),35,(t-1.78)/3.12)
 end
 return t<2.39 and "Весь второй этаж пустовал." or "Кто-то постучал в стекло. Изнутри."
end}
scenes[7]={4.3,"23:17     •     УЛИЦА МИРА, 13",function(t)
 cue("shaft",.1,"shaft",nil,.82)
 cue("creak",2.3,"hinge",V(4,216,34))
 S.inside=true
 local open=hall.Open
 local pivot=C(3,216.48,36.5)
 local angle=H.motion and 2.10*(1-ease((t-1.6)/2.2)) or 0
 move(open,pivot,A(0,angle,0))
 move(hall.Latch,pivot,A(0,angle,0))
 shot(V(.35,216.44,23),V(-.67,217.36,28.54),V(.2,219,36),V(0,219.3,36),51,t/4.5)
 return t<2.1 and "— Последний этаж?" or "— Десятый. Дальше только пешком."
end}
local function prop(parent,id,cf,size,paint)
 local part=Instance.new("Part")
 part.Name=id part.Size=size part.CFrame=cf part.Color=Color3.fromHex(paint)
 part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false
 part.TopSurface=Enum.SurfaceType.Smooth part.BottomSurface=Enum.SurfaceType.Smooth
 part.Material=Enum.Material.SmoothPlastic
 part.CastShadow=false part.Parent=parent
 return part
end

-- This is the same book that appears on the passenger seat until it is read.
-- Let the car mover carry the ten small parts without rebinding the chassis.
local notebook
local bookPose=C(1.59,2.52,.11)*A(0,-3.04,0)
function S.book(on)
 if not on then
  cockpit.book(nil)
  if notebook then notebook:Destroy() notebook=nil end
  return
 end
 if notebook then return end
 local m=Instance.new("Model") m.Name="LostBook"
 local cover=prop(m,"Cover",C(),V(1.31,.042,1.06),"502421")
 m.PrimaryPart=cover
 local leaf=prop(m,"Page",C(.016,.05,0),V(1.24,.067,.944),"CFBD96")
 prop(m,"Spine",C(-.012,.062,.5),V(1.29,.12,.095),"321914")
 for i=0,6 do prop(m,"Wire",C(-.526+i*.17,.11,.44),V(.021,.024,.172),"6B6557") end
 local gui=Instance.new("SurfaceGui")
 gui.Face=Enum.NormalId.Top gui.CanvasSize=Vector2.new(305,420)
 gui.LightInfluence=.21 gui.Brightness=.77 gui.Parent=leaf
 local function ink(x,y,w,h,size,color,text)
  local l=Instance.new("TextLabel")
  l.Size=UDim2.fromOffset(w,h) l.Position=UDim2.fromOffset(x,y)
  l.TextSize=size l.Font=Enum.Font.Code l.BackgroundTransparency=1
  l.TextColor3=Color3.fromHex(color) l.Text=text l.Parent=gui
  return l
 end
 local Pen=require(script.Parent.Ink)
 local page=Instance.new("Frame") page.BackgroundTransparency=1 page.Size=UDim2.fromOffset(305,420) page.Parent=gui
 for y=65,392,37 do Pen.line(page,{21,y,292,y-1},"9B8B69",1.3) end
 Pen.line(page,{46,0,45,308,46,417},"BC7054",1.8)
 ink(26,12,266,52,30,"352D25","М 444 РА 36")
 ink(42,91,254,51,25,"443D34","СМЕНА  № 7")
 for i=1,7 do
  local x=69+(i-1)*28
  Pen.line(page,{x,207,x+5,165,x+3,182,x+4,166},"342E29",4)
 end
 Pen.line(page,{59,197,174,169,200,167},"8B271E",4)
 local time=ink(45,241,245,80,74,"82281F","04:44") time.Rotation=-6
 Pen.rule(page,72,322,176,"842C1E",2)
 ink(40,350,253,38,21,"443D34","НЕ ЗАБУДЬ")
 notebook=m
 m:PivotTo(world.Car:GetPivot()*bookPose)
 m.Parent=world
 cockpit.book(m,bookPose)
end
scenes[10]={5.28,"23:17     /     ПРЕДЫДУЩИЙ КУРЬЕР",function(t)
 S.inside=true
 local car=world.Car:GetPivot()
 local function pt(x,y,z) return car:PointToWorldSpace(V(x,y,z)) end
 if not S.reading then
  if not notebook then S.temporaryBook=true S.book(true) end
  local key=prop(S.stage,"Reading light",car*C(.67,4.52,-.04),V(.1,.1,.1),"DFAD62")
  key.Transparency=1
  local lamp=Instance.new("PointLight") lamp.Range=5.28 lamp.Brightness=1.36
  lamp.Color=Color3.fromHex("FFEBC0") lamp.Parent=key S.reading=lamp
 end
 local glass=pt(3.43,4.42,.09)
 cue("paper",.23,"paper",nil,.82,.59)
 cue("rap",2.65,"tap",glass,.87,.7)
 cue("second",3.17,"tap",glass,.6,.77)
 if t<2.84 then
  shot(pt(-.41,4.51,.49),pt(.78,4.61,.21),pt(1.46,2.55,.09),pt(1.6,2.58,.16),48,t/2.84)
  return "На сиденье лежал чужой блокнот."
 end
 cut("window",2.84)
 cue("breath",3.59,"inhale",glass,.84,.64)
 S.reading.Brightness=.18+.86*(1-ease((t-2.85)/.48))
 local f=H.motion and ease((t-3.17)/1.57) or .57
 local shutter=H.motion and ease((t-4.42)/.51) or 0
 if not S.reflection then
  S.reflection={lower=1,snap=0,pitch=.053,yaw=-.08}
 end
 S.reflection.snap=H.motion and ease((t-3.68)/.31) or 0
 -- It bends at the knees and waist to look between the pillars, feet planted.
 S.reflection.lower=H.motion and 1.08+.48*f-.43*shutter or 1.51
 motion.stalk(car*C(7.82,0,-.655)*A(0,-math.pi*.5,0),nil,S.reflection)
 shot(pt(-1.36,4.18,-.21),pt(-.63,4.22,.09),pt(3.6,3.84,-.64),pt(3.58,4.26,-.59),50,(t-2.84)/2.46)
 return "Номер машины был мой."
end}
scenes[13]={3.8,"23:17     •     ДВОР МЕЖДУ ДОМАМИ 14 И 16",function(t)
 local gate=world.Fence.Gate
 remember(gate,"Transparency") gate.Transparency=0
 cue("switch",.4,"switch",gate.Position)
 cue("groan",.56,"groan",gate.Position,1.35,.8)
 local arc=H.motion and ease((t-.53)/2.36) or 1
 move(gate,C(30,4,-278.5),A(0,1.62*arc,0))
 shot(V(17,4.58,-280),V(24,5.18,-276),V(30,4,-275),V(41,3,-275),50,t/3.9)
 return "Архив открыли на одну ночь. Кто-то уже был здесь до меня."
end}
scenes[16]={4.15,"04:41     •     ОСТАНОВКА «МИРА»",function(t)
 cue("wind",.15,"gust",nil,.87,.79)
 cue("line",2.04,"signal")
 local times=world["Bus shelter"].Timetable.Print.Ink
 local original=remember(times,"Text")
 times.Text=t>=1.97 and "ОТПРАВЛЕНИЕ\n\n04:44" or original
 shot(V(-19,5.4,-21),V(-28,5.8,-28.3),V(-35,6.4,-24),V(-35,6,-30),48,t/4.25)
 return t<1.96 and "Последний автобус давно ушёл." or "В расписании осталось одно время."
end}
scenes[19]={5.72,"23:17     /     ПОСЛЕДНЯЯ СМЕНА",function(t)
 local handset=world.Dispatch.Handset
 local base=remember(handset,"CFrame")
 local hinge=C(base.Position+V(1.07,0,0))
 clock().Text=t<1.6 and "23:17" or "04:44"
 local dim=H.motion and ease((t-1.6)/1.07) or .76
 world.Office.Glass.Color=Color3.fromHex("B47946"):Lerp(Color3.fromHex("41221A"),dim)
 lighting.ExposureCompensation=remember(lighting,"ExposureCompensation")-.97*dim
 cue("ring",.18,"ring",base.Position,.89,.76)
 cue("pickup",1.58,"relay",nil,.73,.68)
 local h=H.motion and ease((t-1.42)/.88) or (t>1.55 and 1 or 0)
 for _,p in world.Dispatch:GetChildren() do
  if p.Name=="Grip" or p.Name=="Handset" then
   move(p,hinge,C(0,.48*h,-.56*h)*A(.16*h,.21*h,-.41*h))
  end
 end
 if t<2.74 then
  if t>1.6 then sound.stop("ring") end
  shot(V(-5,5.9,24.3),V(-2.7,5.07,26.29),V(-1.19,4.87,30.1),V(-1.59,5.11,30.4),43,t/2.74)
  return "В диспетчерской сегодня выходной."
 end
 cut("answer",2.74)
 sound.stop("ring")
 cue("rustle",2.84,"fabric",nil,.7,.62)
 cue("turn",4.08,"joint",V(-1,5,26),.65,.73)
 S.courier=true
 S.anchor=C(-1.13,0,26.48)*A(0,-.11,0)
 S.turn=0
 S.double=H.motion and ease((t-4.07)/.31) or .76
 shot(V(6.7,4.91,17.2),V(2.94,5.12,19.37),V(-1.3,4.11,26.84),V(-1.03,4.81,26.29),40,(t-2.74)/3)
 return "— Не торопись. Я уже расписался за тебя."
end}
scenes.D={5.7,"КВАРТИРА  36    /    ПОЛУЧАТЕЛЬ",function(t)
 if t<3.12 then
  S.inside=true
  boxAt(C(4.86,200.68,-35)*A(0,.14,0))
  local part=hall.Leak4
  remember(part,"Transparency")
  part.Transparency=.07+.93*ease((t-1.45)/1.3)
  local grip
  for _,o in hall:GetChildren() do
   if o.Name=="Handle" and o.Position.X>0 and o.Position.Z< -30 then grip=o break end
  end
  if grip then
   local a=H.motion and ease((t-1.38)/.74) or 1
   grip.CFrame=remember(grip,"CFrame")*C(0,0,-.4)*A(.58*a,0,0)*C(0,0,.4)
  end
  cue("hit",.41,"tap",V(6,203,-35))
  cue("door",1.56,"hinge",V(6,203,-35))
  shot(V(-3.2,202.4,-32.8),V(-1.35,203.3,-33.5),V(5,201.6,-35),V(6,204.46,-36.35),58,t/3.1)
  return "За дверью звякнули мои ключи."
 end
 cut(1,3.12)
 S.inside=false
 call(t-3.12)
 return "— Вы мой новый курьер?"
end}
-- The everyday map ends in a solid wall. For the departure shot replace
-- that particular backdrop with a stretch of highway fading into the fog.
local function roadBeyond(checkpoint)
 local block=world.Block17
 remember(block,"Parent") block.Parent=nil
 for _,part in checkpoint:GetChildren() do
  if part.Name=="Concrete" or part.Name=="Wire" or part.Name=="Marker"
   or part.Name=="Post" and math.abs(part.Position.X)<13 then
   remember(part,"Transparency") part.Transparency=1
  elseif part.Name=="Stop" or part.Name=="Road sign" or part.Name=="Strike" then
   part.CFrame=remember(part,"CFrame")+V(0,1.27,0)
  end
 end
 local function prop(name,x,y,z,w,h,d,color,material)
  local o=Instance.new("Part")
  o.Name=name o.Anchored=true o.CanCollide=false o.CanQuery=false o.CanTouch=false
  o.CastShadow=false o.Size=V(w,h,d) o.CFrame=C(x,y,z)
  o.Material=material or Enum.Material.Metal o.Color=Color3.fromHex(color) o.Parent=S.stage
 end
 prop("Road",0,-.565,-553,38,1,262,"343E44",Enum.Material.Asphalt)
 for _,side in {-1,1} do
  prop("Sign support",side*11.88,7.56,-409.24,.39,15.12,.41,"4F5859")
  prop("Concrete",side*34,2,-410,38,4,2.85,"717571",Enum.Material.Concrete)
  prop("Rail",side*15,1.66,-525,.44,1.31,231,"717877")
  for i=0,15 do
   prop("Reflector",side*14.86,2.38,-413-14*i,.31,.47,.47,"F48745",Enum.Material.Neon)
   prop("Paint",side*12,-.008,-416-14*i,.25,.034,7,"B9B89F")
  end
 end
 for i=0,20 do prop("Line",0,-.01,-424-i*10,.23,.04,4,"B19770") end
end
scenes.R={5.9,"ПОСТ  17    /    ВЫЕЗД",function(t)
 local checkpoint=world["Last checkpoint"]
 if not S.car then
  S.car=world.Car:GetPivot()
  roadBeyond(checkpoint)
 end
 local drive=H.motion and math.max(0,t-2.42) or 0
 local path=C(0,0,-383-5.7*drive^2)
 S.roadSpeed=11.4*drive
 cockpit.place(world.Car,path)
 cue("lift",.42,"switch",V(-16,4,-404))
 cue("heavy",.65,"groan",V(-16,4,-404),1.23)
 local a=H.motion and ease((t-.54)/3.27) or 1
 for _,o in checkpoint:GetChildren() do
  if o.Name=="Boom" or o.Name=="Flag" then
   move(o,C(-16,4,-404),A(0,0,1.32*a))
  elseif o.Name=="Beacon" then
   local tint=t>2 and Color3.fromHex("70EBBA") or Color3.fromHex("FF3618")
   remember(o,"Color") remember(o.Lamp,"Color")
   o.Color=tint o.Lamp.Color=tint
  end
 end
 local sign=checkpoint.Stop.Print.Ink
 remember(sign,"Text")
 if t>2 then sign.Text="ПРОЕЗЖАЙТЕ" end
 cue("start",2.03,"start",nil,1.2,.65)
 cue("phone",5.05,"sms")
 shot(V(12,5.8,-369),V(8,4.38,-396),V(0,5.5,-389),V(-3,3.98,-419),49,t/5.9)
 return t<3 and "Никто не стал требовать объяснений." or "Только бы за черту города."
end}
scenes.B={6.15,"ЭКСПРЕСС  24    /    ВОЗВРАТ",function(t)
 local a=H.motion and ease((t-.12)/1.18) or 1
 boxAt(C(.33,3.855+.81*(1-a),28.3+1.66*a)*A(0,-.15,0))
 clock().Text=t<2.52 and "04:45" or "04:46"
 cue("paper",.95,"paper")
 cue("switch",2.52,"relay")
 for _,key in {"ExposureCompensation","FogColor","Ambient"} do remember(lighting,key) end
 local dawn=ease((t-2.57)/3.1)
 lighting.ExposureCompensation=-.09+.21*dawn
 lighting.Ambient=Color3.fromHex("303943"):Lerp(Color3.fromHex("877C6D"),dawn)
 lighting.FogColor=Color3.fromHex("40545C"):Lerp(Color3.fromHex("E5B68F"),dawn)
 shot(V(3,5.3,23.2),V(.31,5.62,25.9),V(.58,4.5,30),V(0,5.11,31),49,t/6.2)
 return t<2.56 and "Я положил рядом все три бумаги." or "Впервые за десять лет часы показали 04:46."
end}
scenes.bus={10.45,"РЕЙС  17    /    04:46",function(t)
 if not S.bus then
  S.bus=NightBus.new(S.stage)
  S.car=world.Car:GetPivot()
  cockpit.place(world.Car,C(0,0,-162))
  local lamp=Instance.new("Attachment")
  lamp.Parent=workspace.Terrain lamp.WorldPosition=V(-20,6,-23.5)
  S.stopLamp=lamp
  local fill=Instance.new("PointLight")
  fill.Color=Color3.fromHex("FFE0AA") fill.Brightness=.88 fill.Range=15 fill.Parent=lamp
 end
 local bus=S.bus(H.motion and t or t<3.3 and 2.26 or t<4.64 and 4 or t<6.45 and 5.52 or 7)
 cue("arrival",.12,"gust",nil,.82,.6)
 cue("opening",2.69,"door",nil,.69,.78)
 if t<3.3 then
  shot(V(-26,5.1,10),V(-23,4.76,8),V(-14,6,-13),V(-14,6,-9),49,t/3.3)
  return "По расписанию последний автобус уже ушёл."
 elseif t<4.64 then
  cut("step",3.3)
  shot(V(-24.6,4.62,-10.7),V(-19.1,6.22,-12.7),V(-17,4.75,-12.6),V(-13.1,5.2,-11.1),64,(t-3.3)/1.39)
  return "За рулём никого."
 elseif t<6.45 then
  cut("ticket",4.64) S.inside=true
  shot(V(-16.2,7.77,-12.56),V(-15.53,7.42,-12.02),V(-14.18,5.21,-11.12),V(-14.11,5.09,-11.07),39,(t-4.64)/1.88)
  cue("stub",5.06,"paper")
  cue("closing",5.78,"door",nil,.73)
  return "А билет уже пробит."
 end
 cut("inside",6.45)
 S.courier=true S.turn=H.motion and ease((t-7)/1.8) or 0
 S.anchor=C(-25.8,0,-24.4)*A(0,1.52,0)
 S.inside=true
 cue("engine",6.58,"start",nil,.82,.73)
 local eye=bus:PointToWorldSpace(V(3,6.8,0))
 local target=V(-25.8,4.3,-24.4)
 shot(eye,eye,target,target,62,1)
 return t<8.18 and "У остановки кто-то ждал." or "У него был мой рюкзак."
end}
function S.start(kind,callback)
 local scene=scenes[kind]
 if not scene then callback() return end
 S.t=0 S.running=true S.paused=false S.inside=false S.courier=false
 S.saved={} S.played={} S.callback=callback S.current=scene
 S.stage=Instance.new("Folder") S.stage.Name="Take" S.stage.Parent=world
 H.cut(nil,.53)
 H.hud.Visible=false H.modal.Visible=false H.phone.Visible=false H.map.Visible=false
end
function S.finish()
 if not S.running then return end
 if S.window or S.reflection then motion.stalk(nil) end
 if S.temporaryBook then S.book(false) end
 S.window=nil S.reflection=nil S.double=nil S.reading=nil S.temporaryBook=nil
 S.running=false S.paused=false S.courier=false S.turn=nil S.anchor=nil S.bus=nil S.roadSpeed=nil
 if S.stopLamp then S.stopLamp:Destroy() S.stopLamp=nil end
 sound.clear()
 for obj,props in S.saved do
  for key,val in props do obj[key]=val end
 end
 if S.car then cockpit.place(world.Car,S.car) S.car=nil end
 S.stage:Destroy() S.stage=nil S.clock=nil S.box=nil
 S.saved=nil S.played=nil
 H.scene(nil) H.cut(nil,.49)
 local callback=S.callback S.callback=nil
 callback()
end
function S.tick(dt)
 if not S.paused then S.t+=dt end
 if S.t>=S.current[1] then S.finish() return end
 local line=S.current[3](S.t)
 H.scene(S.current[2],line,S.paused)
end
return S
