local player=game.Players.LocalPlayer
local Story=require(script.Parent.Story)
local Ink=require(script.Parent.Ink)
local gui=Instance.new("ScreenGui")
gui.Name="NightDelivery" gui.ResetOnSpawn=false gui.IgnoreGuiInset=true
gui.DisplayOrder=20 gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling gui.Parent=player:WaitForChild("PlayerGui")
local rgb=Color3.fromHex
local dark,white,gold,mute="121211","F3ECDC","E9BF86","C9BFAC"
local rust,red,graph="B14732","D95E43","51483B"
local function frame(parent,x,y,w,h,c,alpha)
 local f=Instance.new("Frame") f.BackgroundColor3=rgb(c or dark) f.BackgroundTransparency=alpha or 0
 f.Position=UDim2.fromOffset(x,y) f.Size=UDim2.fromOffset(w,h) f.BorderSizePixel=0 f.Parent=parent return f
end
local function round(f,r)
 local u=Instance.new("UICorner") u.CornerRadius=UDim.new(0,r) u.Parent=f
end
local function label(f,x,y,w,h,size,c,t,style,center)
 local l=Instance.new("TextLabel") l.Position=UDim2.fromOffset(x,y) l.Size=UDim2.fromOffset(w,h)
 l.BackgroundTransparency=1 l.TextColor3=rgb(c or white) l.Font=Enum.Font[style or "GothamMedium"]
 l.TextXAlignment=center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
 l.TextSize=size l.Text=t or "" l.TextWrapped=true l.Parent=f return l
end
local function onGlass(l)
 l.TextStrokeColor3=rgb("090706")
 l.TextStrokeTransparency=.16
 return l
end
local root=frame(gui,0,0,1280,720,dark,1) root.AnchorPoint=Vector2.new(.5,.5) root.Position=UDim2.fromScale(.5,.5)
local scale=Instance.new("UIScale",root)
local cam=workspace.CurrentCamera
local function resize() scale.Scale=math.max(.1,math.min(cam.ViewportSize.X/1280,cam.ViewportSize.Y/720)) end
scale:GetPropertyChangedSignal("Scale"):Connect(function() Ink.resize(scale.Scale,gui) end)
Ink.resize(scale.Scale,gui)
resize() cam:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
local H={volume=0.8,motion=true,guide=true,sensitivity=1}
H.saving=frame(root,452,655,376,43,"151211",.08)
H.saving.Visible=false H.saving.ZIndex=10
label(H.saving,10,0,356,43,16,gold,"Ждём ответа диспетчера…","GothamBold",true)
local TS=game:GetService("TweenService")
local function tween(o,d,props)
 TS:Create(o,TweenInfo.new(H.motion and d or .01,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props):Play()
end
local function shade(parent,rot,alpha)
 local f=frame(parent,0,0,0,0,"070606",alpha)
 f.Size=UDim2.fromScale(1,1)
 local g=Instance.new("UIGradient",f) g.Rotation=rot
 g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.26,.26),NumberSequenceKeypoint.new(.70,1),NumberSequenceKeypoint.new(1,1)})
 return f
end
local full=frame(gui,0,0,0,0,dark,1) full.Size=UDim2.fromScale(1,1) full.ZIndex=0
shade(full,90,.72) shade(full,-90,.52)
local veil=shade(full,0,.01)
local function bottomShade(parent,height,density)
 local f=frame(parent,-1400,720-height,4080,height,"060504",1-density)
 local g=Instance.new("UIGradient",f)
 g.Rotation=-90
 g.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.01),NumberSequenceKeypoint.new(.36,.09),NumberSequenceKeypoint.new(.8,.71),NumberSequenceKeypoint.new(1,1)})
 f.ZIndex=0
 return f
end
-- Each line can finish on its own. Closing and re-opening never restarts an older tween.
local writing={}
local function write(target,text,duration)
 if writing[target] then writing[target]:Cancel() writing[target]=nil end
 target.Text=text
 local count=utf8.len(text)
 if not H.motion or not count or count<2 then target.MaxVisibleGraphemes=-1 return end
 target.MaxVisibleGraphemes=0
 local tweenLine=TS:Create(target,TweenInfo.new(math.min(duration,count*.012),Enum.EasingStyle.Linear),{MaxVisibleGraphemes=count})
 writing[target]=tweenLine
 tweenLine:Play()
end
local blackout=frame(gui,0,0,0,0,"030708",1) blackout.Size=UDim2.fromScale(1,1) blackout.ZIndex=8
local strip=label(blackout,0,0,0,0,23,white,"","GothamBold",true)
strip.Size=UDim2.fromScale(1,.17) strip.Position=UDim2.fromScale(0,.62)
local film=frame(gui,0,0,0,0,"000000",1)
film.Size=UDim2.fromScale(1,1) film.ZIndex=5 film.Visible=false
local upper=frame(film,0,0,0,0,"020607",.03)
upper.Size=UDim2.fromScale(1,.109)
local lower=frame(film,0,0,0,0,"020607",.03)
lower.Size=UDim2.fromScale(1,.15) lower.Position=UDim2.fromScale(0,.85)
local subtitles=frame(film,0,0,1280,720,dark,1)
subtitles.AnchorPoint=Vector2.new(.5,.5) subtitles.Position=UDim2.fromScale(.5,.5)
local filmScale=Instance.new("UIScale",subtitles)
local slate=label(subtitles,60,37,795,33,16,gold,"","GothamBold")
local skip=label(subtitles,842,37,380,33,15,mute,"","GothamMedium")
skip.TextXAlignment=Enum.TextXAlignment.Right
Ink.rule(subtitles,59,74,114,rust,2)
local line=onGlass(label(subtitles,90,615,1100,82,24,white,"","GothamMedium",true))
function H.scene(tag,text,paused)
 film.Visible=tag~=nil
 if tag then
  filmScale.Scale=scale.Scale
  slate.Text=tag
  if line.Text~=text then write(line,text,.34) end
  skip.Text=paused and "[ P ]   Продолжить" or "Пробел   Пропустить       P   Пауза"
 end
end
function H.cut(text,length)
 blackout.BackgroundTransparency=text and .02 or .19 strip.Text=text or ""
 strip.TextTransparency=0
 -- A title card still needs reading time when camera motion is disabled.
 local fade=TweenInfo.new(length or .42,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
 TS:Create(blackout,fade,{BackgroundTransparency=1}):Play()
 TS:Create(strip,fade,{TextTransparency=1}):Play()
end
local function slide(f,x,y)
 f:GetPropertyChangedSignal("Visible"):Connect(function()
  if not f.Visible then return end
  if not H.motion then f.Position=UDim2.fromOffset(x,y) f.Rotation=0 return end
  f.Position=UDim2.fromOffset(x,y+68)
  f.Rotation=3
  tween(f,.38,{Position=UDim2.fromOffset(x,y),Rotation=0})
 end)
end
local hud=frame(root,0,0,1280,720,dark,1) H.hud=hud
local taskbar=frame(hud,38,64,373,117,dark,1)
Ink.parcel(taskbar,0,6,1.05,gold)
H.shift=onGlass(label(taskbar,45,0,324,20,14,gold,"","Code"))
H.address=onGlass(label(taskbar,44,21,420,32,22,white,"","GothamBold"))
Ink.rule(taskbar,3,56,289,rust,1.65)
H.goal=onGlass(label(taskbar,2,63,331,47,17,white))
H.goal.TextYAlignment=Enum.TextYAlignment.Top
local stats=frame(hud,900,59,342,47,dark,1)
local cash=onGlass(label(stats,0,3,111,36,19,white,"","Code",true))
local fuel=onGlass(label(stats,160,3,69,36,17,white,"","Code",true))
local power=onGlass(label(stats,273,3,69,36,17,white,"","Code",true))
local function tank()
 Ink.line(stats,{2,28,2,3,19,3,19,28,0,28,23,28},gold,1.9,133,6,.83)
 Ink.line(stats,{5,7,16,7,16,15,5,15,5,7},gold,1.3,133,6,.83)
 Ink.line(stats,{19,15,23,15,23,23,26,25,29,23,29,11,25,6,26,11,28,11},gold,1.4,133,6,.83)
 Ink.item(stats,1,242,5,gold)
 Ink.rule(stats,7,43,331,"867456",1.3)
end
tank()
function H.meters(balance,gas,charge,closeup)
 taskbar.Visible=not closeup
 stats.Visible=not closeup
 cash.Text=balance.." ₽"
 fuel.Text=gas.."%"
 power.Text=charge.."%"
 fuel.TextColor3=rgb(gas<=12 and red or white)
 power.TextColor3=rgb(charge<=12 and red or white)
end
local gauges=frame(hud,947,528,299,48,dark,1)
gauges.Visible=false
Ink.rule(gauges,5,45,289,"978467",1.2)
local gear=label(gauges,8,2,34,41,20,gold,"","Code",true)
local velocity=label(gauges,46,2,97,41,16,white,"","GothamBold",true)
local lamps=label(gauges,242,2,52,41,13,mute,"ФАРЫ","GothamBold",true)
onGlass(lamps) onGlass(gear) onGlass(velocity)
frame(gauges,155,23,75,2,"657A7B")
frame(gauges,192,17,1,14,"DBE7D7")
local indicator=frame(gauges,189,19,7,10,gold)
function H.instruments(driving,steer,speed,head,starting)
 gauges.Visible=driving and not H.phone.Visible
 if not gauges.Visible then return end
 gear.Text=speed<-.1 and "R" or speed>.1 and "D" or "N"
 velocity.Text=starting and "СТАРТЕР" or ("%d км/ч"):format(math.round(math.abs(speed)*1.2))
 indicator.Position=UDim2.fromOffset(189-steer*54,19)
 lamps.TextColor3=rgb(head and gold or "75868A")
end
H.nav=label(hud,750,106,490,34,19,gold,"","GothamBold")
H.nav.TextXAlignment=Enum.TextXAlignment.Right H.nav.TextStrokeTransparency=.3
local scanner=label(hud,828,141,410,35,16,"D8C8A7","","GothamBold")
scanner.TextXAlignment=Enum.TextXAlignment.Right scanner.TextStrokeTransparency=.16
local pip=frame(hud,0,0,16,16,gold,.12)
pip.Rotation=45 pip.AnchorPoint=Vector2.new(.5,.5)
local border=Instance.new("UIStroke")
border.Thickness=2 border.Color=rgb("251B15") border.Parent=pip
frame(pip,4,4,8,8,"401C16",.13)
local clue=pip:Clone()
clue.Rotation=0 clue.BackgroundColor3=rgb("F2DFB6")
clue.Parent=hud
local thermos=label(hud,38,182,302,26,14,gold,"КОФЕ    /    БЕГ +20%","GothamBold")
thermos.TextStrokeTransparency=.22
local function waypoint(mark,point)
 mark.Visible=false
 if not point or H.phone.Visible or H.map.Visible then return end
 -- AbsolutePosition uses the same inset as WorldToScreenPoint, including on an IgnoreGuiInset root.
 local point2,visible=cam:WorldToScreenPoint(point)
 if not visible or point2.Z<9 then return end
 local uv=(Vector2.new(point2.X,point2.Y)-root.AbsolutePosition)/root.AbsoluteSize
 if uv.X>.04 and uv.X<.96 and uv.Y>.16 and uv.Y<.79
    and (uv.Y>.28 or uv.X>.31 and uv.X<.69) then
  mark.Position=UDim2.fromScale(uv.X,uv.Y) mark.Visible=true
 end
end
function H.finder(point,evidence,tip,coffee)
 scanner.Visible=tip~=nil and not H.phone.Visible
 scanner.Text=tip or ""
 thermos.Visible=coffee and not H.map.Visible
 waypoint(pip,point)
 waypoint(clue,evidence)
end
local box=frame(hud,310,539,660,48,dark,1) H.box=box
Ink.rule(box,232,44,196,rust,1.7)
H.prompt=onGlass(label(box,2,0,656,44,19,white,"","GothamBold",true))
H.hint=onGlass(label(hud,24,651,1232,46,16,mute,"","GothamMedium",true))
local toast=frame(hud,0,0,1280,720,dark,1) H.toast=toast
bottomShade(toast,164,.75)
H.notice=onGlass(label(toast,150,605,980,76,21,white,"","GothamMedium",true))
function H.notify(text)
 write(H.notice,text,.32)
end
local cross=frame(hud,638,358,4,4,white,.3) round(cross,3)
H.cross=cross
local phone=frame(root,0,0,1280,720,dark,1) H.phone=phone
bottomShade(phone,247,.96)
local dispatch=frame(phone,176,550,928,156,dark,1)
Ink.line(dispatch,{0,1,32,0,31,20,0,21,1,0,16,13,31,1},red,1.7,242,7,.91)
Ink.line(dispatch,{0,20,11,9,16,13,21,9,31,20},rust,1,242,7,.91)
Ink.rule(dispatch,162,36,603,rust,1.4)
H.clock=onGlass(label(dispatch,281,0,550,30,17,gold,"","Code"))
H.sms=onGlass(label(dispatch,10,42,908,68,22,white,"","GothamMedium",true))
onGlass(label(dispatch,10,116,908,27,15,mute,"[ M ]    Закрыть сообщение","GothamMedium",true))
function H.message(info,text)
 H.clock.Text=info
 write(H.sms,text,.81)
end
local ink="2D2A25"
local roads=require(script.Parent.Roads)
local map=frame(root,34,164,335,444,"DDD0AC") H.map=map map.Visible=false
Ink.page(map,335,444,true)
slide(map,34,164)
label(map,18,6,252,34,15,ink,"СЕВЕРСК-17   /   СЕВЕРНЫЙ","GothamBold")
label(map,266,6,56,34,16,ink,"↑  С","GothamBold",true)
Ink.rule(map,14,39,306,"867E6A",1.3)
local function north(z) return 308+z*.545 end
local function east(x) return 235+x*.96 end
local function street(x,y,w,h)
 frame(map,x,y,w,h,"9C9F87")
end
local w,n,s=east(roads.west),north(roads.north),north(roads.south)
street(w-13,n-10,248-w,20)
street(w-13,s-10,176,20)
street(222,n-10,26,220)
street(w-13,n-10,26,s-n+20)
for y=99,306,13 do
 frame(map,234,y,2,7,"DCDAB9")
 if y<=s then frame(map,w-1,y,2,7,"DCDAB9") end
end
for x=100,216,13 do
 frame(map,x,n,7,2,"DCDAB9") frame(map,x,s,7,2,"DCDAB9")
end
local function name(x,y,a,t)
 local title=label(map,x-58,y-9,116,18,12,"46402E",t,"GothamBold",true)
 title.Rotation=a
end
name(112,164,-90,"КОТЕЛЬНАЯ")
name(207,163,-90,"МИРА")
name(184,80,0,"СЕВЕРНЫЙ ПР.")
local homes={}
for _,i in roads.ids do
 local site=roads.blocks[i]
 local p=site.door.Position
 local u,v=east(p.X),north(p.Z)
 local left=site.angle>0
 local x,y=math.round(u)+(i==20 and -21 or left and -31 or -7),math.round(v)-14
 local f=frame(map,x,y,39,28,"496058")
 homes[i]=f
 label(f,0,0,39,28,17,white,tostring(i),"GothamBold",true)
 if i==20 then frame(f,14,28,10,5,ink) else frame(f,left and 39 or -5,9,5,10,ink) end
end
local archive=label(map,251,145,78,26,12,"8F361E","АРХИВ","GothamBold",true)
local depot=frame(map,165,316,140,26,"496058")
label(depot,0,0,140,26,14,white,"ЭКСПРЕСС   24","GothamBold",true)
Ink.rule(map,15,351,306,"867E6A",1)
-- A graphite sketch of the stacks south of the arch.
Ink.line(map,{29,313,28,279,45,272,46,279,61,271,62,281,86,280,86,312,29,312,31,309,83,310},"766B54",1.5)
Ink.line(map,{66,282,68,252,75,251,78,281,72,280,71,256},"766B54",1.6)
Ink.line(map,{66,252,78,252,77,257,66,257},"766B54",1)
for i=0,3 do Ink.line(map,{36+11*i,287,36+11*i,300,41+11*i,300,41+11*i,286,36+11*i,287},"766B54",1.6) end
label(map,88,237,86,26,12,ink,"АРКА","GothamBold",true)
local function carMarker(x,y)
 local f=frame(map,x,y,12,19,"1C4268")
 frame(f,1,3,10,4,"C6DBC5")
 frame(f,1,14,10,2,"8BA2A6")
 round(f,2)
 return f
end
local function pin(x,y)
 local f=frame(map,x,y,12,12,"A12819")
 round(f,6)
 frame(f,5,-8,2,10,"A12819")
 return f
end
pin(29,371)
label(map,49,361,38,27,13,ink,"Ты","GothamBold")
carMarker(111,366)
label(map,131,361,71,27,13,ink,"Авто","GothamBold")
frame(map,211,369,13,13,"B74C18")
label(map,232,361,84,27,13,ink,"Адрес","GothamBold")
label(map,9,399,317,31,14,ink,"[ G ]   СВЕРНУТЬ","GothamBold",true)
local route={}
for i=1,10 do route[i]=frame(map,0,0,0,0,"B74C18",.12) end
local parked=carMarker(0,0)
local dot=pin(0,0)
function H.plot(pos,id,heading,auto,angle,driving,toCar,returnBox,fence)
 local x,y=east(pos.X),north(pos.Z)
 dot.Position=UDim2.fromOffset(x-6,y-6)
 dot.Rotation=-math.deg(heading)
 parked.Visible=not driving
 parked.Position=UDim2.fromOffset(east(auto.X)-6,north(auto.Z)-9.5)
 parked.Rotation=-math.deg(angle)
 for i,f in homes do f.BackgroundColor3=rgb(i==id and "B74C18" or "496058") end
 depot.BackgroundColor3=rgb((not id or returnBox) and "B74C18" or "496058")
 archive.Visible=fence
 local block=roads.blocks[id]
 local goal=toCar and auto or block and block.stop or Vector3.new(0,0,16)
 local path=roads.route(pos,goal)
 if block and not toCar then table.insert(path,block.address) end
 for i,f in route do
  local p=path[i]
  f.Visible=p~=nil
  if p then
   local u,v=east(p.X),north(p.Z)
   f.Position=UDim2.fromOffset((x+u)*.5,(y+v)*.5)
   f.AnchorPoint=Vector2.new(.5,.5)
   f.Size=UDim2.fromOffset(math.sqrt((x-u)^2+(y-v)^2)+2,3.3)
   f.Rotation=math.deg(math.atan2(v-y,u-x))
   x,y=u,v
  end
 end
end

local modal=frame(root,0,0,1280,720,dark,1) H.modal=modal
local function ledger(x,y,w,h)
 local f=frame(modal,x,y,w,h,"1C1916",.055)
 local g=Instance.new("UIGradient",f)
 g.Color=ColorSequence.new(rgb("FFF9EE"),rgb("A19B88")) g.Rotation=79
 Ink.page(f,w,h)
 return f
end
local panel=ledger(76,82,560,562)
local title=frame(modal,77,83,660,559,dark,1)
local tag=onGlass(label(title,6,0,490,25,16,mute,"С Е В Е Р С К – 1 7     /     О К Т Я Б Р Ь   2 0 0 7","Code"))
Ink.title(title)
local subtitle=onGlass(label(title,6,267,550,33,18,white,"","Code"))
local caption=onGlass(label(title,6,529,700,34,15,mute,"","GothamMedium"))
Ink.rule(panel,39,35,34,rust,2)
H.tag=label(panel,84,21,453,30,14,gold,"","GothamBold")
H.title=label(panel,34,58,503,92,37,white,"","GothamBlack")
H.body=label(panel,36,155,490,190,18,"D8CFB9")
H.body.TextYAlignment=Enum.TextYAlignment.Top
H.keys=label(panel,36,300,490,36,15,gold)
local bar=frame(panel,36,338,487,1,graph,1)
Ink.rule(bar,1,0,467,graph)
local actions=frame(modal,78,381,500,310,dark,1)
local buttons={}
local current,same
local function button(i,key,text)
 local b=Instance.new("TextButton") b.Name=key b.AutoButtonColor=false b.Text=""
 b.Size=UDim2.fromOffset(390,43) b.Position=UDim2.fromOffset(0,48*(i-1)) b.BorderSizePixel=0 b.Parent=actions
 b.BackgroundTransparency=1
 local focusMark=frame(b,0,0,390,43,dark,1)
 focusMark.ZIndex=0
 Ink.stroke(focusMark,44,21,328,"792C21",33)
 Ink.circle(b,20,22,14.7,i==1 and red or "A28F70")
 local mark=onGlass(label(b,0,0,40,44,18,gold,key:upper(),"Code",true))
 local textLabel=onGlass(label(b,59,0,324,43,18,white,text,"GothamBold"))
 local function focus(on)
  local selected=on or i==1
  focusMark.Visible=selected
  tween(mark,.19,{TextColor3=rgb(selected and white or gold)})
  tween(textLabel,.19,{TextColor3=rgb(selected and "FFF6E5" or "DFD5BC"),Position=UDim2.fromOffset(on and 67 or 59,0)})
 end
 local code=({["1"]="One",["2"]="Two",["3"]="Three",["4"]="Four",["5"]="Five"})[key] or key
 b.MouseEnter:Connect(function() focus(true) end)
 b.MouseLeave:Connect(function() focus(false) end)
 b.Activated:Connect(function() if H.onpress then H.onpress(code) end end)
 focus(false) buttons[i]=b
end
local menus={
 pause={{"P","Продолжить"},{"J","Журнал смены"},{"O","Настройки"},{"U","Управление"},{"N","В главное меню"}},
 options={{"O","Назад"},{"1","Громкость"},{"2","Движение и скримеры"},{"3","Подсказки"},{"4","Скорость мыши"}},
 help={{"U","Назад"}},
 code={{"E","Загрузить"},{"L","Назад"}},
 journal={{"J","Назад"},{"1","Накладная"},{"2","Блокнот"},{"3","Ведомость"}},
 archive={{"E","К списку улик"}},note={{"E","Сложить в карман"}},
 shop={{"E","Следующая смена"},{"J","Журнал смены"}},
 product={{"E","Купить"},{"M","Назад"}},
 ["end"]={{"N","Начать новую неделю"},{"J","Журнал смены"}},
 restart={{"M","Отмена"},{"E","Начать сначала"}},
 confirm={{"M","Подумать"},{"E","Оставить коробку"}},
 refuse={{"M","Отмена"},{"E","Отказаться"}},
 quit={{"M","Продолжить игру"},{"E","Вернуться в меню"}},
 offline={{"E","Повторить подключение"},{"L","Играть по локальному коду"}},
 lost={{"E","С контрольной точки"},{"M","В главное меню"}},
 radio={{"C","Выключить приёмник"},{"A","Частота ниже"},{"D","Частота выше"}},
}
local input=Instance.new("TextBox")
input.Name="Checkpoint" input.Parent=panel input.Position=UDim2.fromOffset(36,210) input.Size=UDim2.fromOffset(476,43)
input.Font=Enum.Font.Code input.TextSize=22 input.TextColor3=rgb(white) input.PlaceholderText="22 цифры" input.Text=""
input.BackgroundColor3=rgb("322C24") input.BorderSizePixel=0 input.ClearTextOnFocus=false input.Visible=false
input:GetPropertyChangedSignal("Text"):Connect(function()
 local clean=input.Text:gsub("%D",""):sub(1,22)
 if clean~=input.Text then input.Text=clean end
 H.code=clean
end)
input.FocusLost:Connect(function(enter)
 if enter then task.defer(function() if current=="code" and H.onpress then H.onpress("E") end end) end
end)
H.entry=input
local copy=input:Clone()
copy.Name="SaveCode" copy.TextEditable=false copy.TextSize=20 copy.Parent=panel
H.copy=copy
copy.Focused:Connect(function()
 task.defer(function()
  if copy:IsFocused() then copy.CursorPosition=#copy.Text+1 copy.SelectionStart=1 end
 end)
end)
local copyHint=label(panel,36,260,490,20,13,mute,"","GothamMedium")
-- Physical evidence sits beside the courier's thoughts and can be reopened
-- from the journal. Keep the typography independent of the screen resolution.
local sheet=frame(modal,725,114,421,488,"070F10",.41)
sheet.Rotation=-3 sheet.Visible=false
local page=frame(sheet,-8,-7,421,488,"DDD2AD")
local graphite="393F3A"
local carbon="2C4854"
Ink.page(page,421,488,true)
for i=1,16 do
 local hole=frame(page,7,28*i,9,10,"36423F")
 round(hole,5)
end
local issuer=label(page,46,22,222,31,20,graphite,"","Code")
local serial=label(page,273,22,117,31,20,"8D3A32","","Code")
serial.TextXAlignment=Enum.TextXAlignment.Right
Ink.rule(page,44,57,346,graphite,2)
local docName=label(page,45,73,222,41,23,graphite,"","GothamBold")
local docDate=label(page,269,73,122,41,18,graphite,"","Code")
docDate.TextXAlignment=Enum.TextXAlignment.Right
local typed={}
for i=1,5 do
 frame(page,44,129+(i-1)*38,346,1,"999C89")
 typed[i]=label(page,47,131+(i-1)*38,349,36,19,carbon,"","Code")
end
frame(page,44,319,346,1,"999C89")
local stamp=frame(page,205,363,175,48,"824338",1)
stamp.Rotation=-9
local seal=Instance.new("UIStroke")
seal.Parent=stamp seal.Thickness=2 seal.Color=rgb("993E2B")
local printStamp=label(stamp,4,0,167,48,18,"993E2B","","GothamBold",true)
frame(page,45,432,346,1,"999C89")
local folio=label(page,46,442,338,25,16,graphite,"","Code")
for i=1,41 do
 frame(page,49+3.1*i,367,1+i%3,43,graphite,(i%4)*.09)
end
function H.document(index)
 local fields=Story.documents[index]
 issuer.Text=fields[1] serial.Text=fields[2] docName.Text=fields[3] docDate.Text=fields[4]
 for i,o in typed do o.Text=fields[5][i] end
 printStamp.Text=fields[6]
 page.BackgroundColor3=rgb(index==2 and "C4D0BC" or index==3 and "C9BA9C" or index==4 and "EEDAB6" or "DFD2AC")
 sheet.Rotation=index%2==0 and 3 or -3
 folio.Text=index==4 and "СЕВЕРСК-17    •    ВЫДАЧА  04:44" or ("СЕВЕРСК-17    •    УЛИКА   %d / 3"):format(index)
end
local codes={"One","Two","Three","Four","Five","Six","Seven","Eight","Nine","Backspace","Zero","E"}
local shelf=ledger(656,82,548,562)
local inventory={}
label(shelf,43,21,485,28,15,gold,"СКЛАД     /     ВЫБЕРИ ТОВАР ДЛЯ ОСМОТРА","GothamBold")
for i,item in Story.goods do
 local b=Instance.new("TextButton")
 b.Name=item.id b.BorderSizePixel=0 b.AutoButtonColor=false b.Text=""
 b.Position=UDim2.fromOffset(35,66+61*(i-1)) b.Size=UDim2.fromOffset(486,55)
 b.Parent=shelf b.BackgroundTransparency=1
 local accent=frame(b,0,0,486,55,dark,1) accent.ZIndex=0
 Ink.stroke(accent,5,26,480,"682A20",40)
 Ink.rule(b,1,54,477,graph)
 label(b,3,1,27,52,18,mute,tostring(i),"Code",true)
 Ink.item(b,i,41,11,i==7 and red or gold)
 label(b,86,1,262,52,17,white,item.title,"GothamBold")
 local status=label(b,337,0,132,54,16,mute,"","GothamMedium")
 status.TextXAlignment=Enum.TextXAlignment.Right
 local row={accent,status}
 inventory[i]=row
 b.MouseEnter:Connect(function() accent.Visible=true end)
 b.MouseLeave:Connect(function() accent.Visible=row.selected end)
 b.Activated:Connect(function()
  if current=="shop" or current=="product" then H.onpress(codes[i]) end
 end)
end
local wish=label(shelf,41,498,480,48,15,mute,"","GothamMedium")
function H.stock(p,selected)
 for i,item in Story.goods do
  local row=inventory[i]
  local owned=Story.owns(p,item.id)
  row.selected=selected==item row[1].Visible=row.selected
  row[2].TextColor3=rgb(owned and "C2B890" or p.cash>=item.price and gold or mute)
  row[2].Text=owned and (i==1 and "Заряд 100%" or i==6 and "В термосе" or "Куплено") or item.price.." ₽"
 end
 local remaining=Story.goods[7].price-p.cash
 wish.Text=Story.owns(p,"ticket") and "Билет в кармане. После финала загляни на остановку."
  or remaining>0 and ("До билета на последний рейс осталось %d ₽"):format(remaining)
  or "Уже хватает на билет. Можно купить и после финала."
end
local kit=ledger(671,143,500,425)
label(kit,39,21,424,28,15,gold,"СНАРЯЖЕНИЕ    /    ЗА НЕДЕЛЮ","GothamBold")
local income=label(kit,39,55,453,41,17,white,"","GothamMedium")
local itemRows={}
for i,item in Story.goods do
 local y=105+(i-1)*43
 Ink.rule(kit,39,y,431,graph)
 label(kit,39,y,252,42,16,white,item.title,"GothamMedium")
 itemRows[i]=label(kit,272,y,197,42,15,mute,"","GothamBold")
 itemRows[i].TextXAlignment=Enum.TextXAlignment.Right
end
function H.pack(p,charge)
 local earned=Story.revenue(p)
 income.Text=("Доход %d ₽    Траты %d ₽    Остаток %d ₽"):format(earned,earned-p.cash,p.cash)
 for i,item in Story.goods do
  local active=Story.owns(p,item.id)
  local t=itemRows[i]
  t.TextColor3=rgb(active and "E2BD7D" or mute)
  t.Text=if i==1 then charge.."%" elseif not active then "—"
   elseif i==6 then (p.shop and "В термосе" or "Действует") else "Куплено"
 end
end
local radio=frame(modal,692,238,510,232,"28231F")
round(radio,12)
local receiver=frame(radio,13,13,484,206,"372F24")
round(receiver,6)
local band=frame(receiver,14,14,456,137,"161C17")
local freq=label(band,18,8,194,41,31,gold,"","Code")
label(band,215,10,106,38,14,"AA9A74","СИГНАЛ","GothamBold")
local bars={}
for i=1,8 do bars[i]=frame(band,305+i*14,40-3*i,9,3*i,"554D38") end
for i=0,20 do
 local x=28+20*i
 frame(band,x,57,2,i%5==0 and 30 or 17,"967D51")
 if i%5==0 then label(band,x-27,89,54,30,17,"DBC18F",string.format("%.1f",100+i/10),"Code",true) end
end
local needle=frame(band,228,49,3,44,"FF612B")
label(receiver,19,152,450,50,16,"CFB48B","В О Л Н А     •     1 7                С Т Е Р Е О","GothamBold",true)
function H.tune(n,level)
 freq.Text=("%.1f МГц"):format(100+n/10)
 needle.Position=UDim2.fromOffset(28+n*20,49)
 for i,b in bars do b.BackgroundColor3=rgb(i<=level and (level==8 and "FCE9AD" or gold) or "554D38") end
end
local voice=frame(modal,0,0,1280,720,dark,1)
local spoken=onGlass(label(voice,115,645,1050,70,21,white,"","GothamMedium",true))
H.spoken=spoken
function H.transmission(text)
 voice.Visible=text~=nil
 write(spoken,text or "",.72)
end
local danger=frame(root,0,0,1280,720,"B73320",1) H.danger=danger
H.alarm=label(danger,305,464,670,52,21,"FFF2DE","","GothamBlack",true) H.alarm.TextStrokeTransparency=.1
local threat=frame(gui,0,0,0,0,"070404",1)
threat.Size=UDim2.fromScale(1,1) threat.ZIndex=0 threat.Visible=false
local left=shade(threat,0,.7)
local right=shade(threat,180,.7)
left.BackgroundColor3=rgb("440B0B") right.BackgroundColor3=left.BackgroundColor3
local escape=frame(danger,0,0,1280,720,dark,1)
bottomShade(escape,209,.88)
escape.Visible=false
local run=onGlass(label(escape,260,586,760,42,25,"FFF1DB","","GothamBlack",true))
local tools=onGlass(label(escape,245,639,790,38,18,"FFE4BA","","GothamBold",true))
local claw=frame(escape,451,595,42,42,dark,1)
for i=0,2 do
 Ink.line(claw,{3,36,11,15,17,-2,14,11,1,35},red,1.9,10*i,-2*i)
end
local hazard=frame(escape,319,579,642,6,dark,1)
Ink.rule(hazard,0,0,642,"452A24",1.35)
local proximity=frame(hazard,0,0,642,3,"FB795A")
function H.hunt(h,price,charge)
 threat.Visible=h~=nil
 escape.Visible=h~=nil and not h.grab and h.age>=h.snap+.12
 if not h then return end
 H.hud.Visible=false
 H.alarm.Text=""
 local near=math.clamp(1-(h.gap-4.64)/10,0,1)
 local darkness=H.motion and .32+.41*(1-near)+.044*math.sin(5.2*h.age) or .6
 left.BackgroundTransparency=darkness right.BackgroundTransparency=darkness
 threat.BackgroundTransparency=h.grab and 1-math.clamp((h.age-h.grab-1.11)/.21,0,1) or 1
 run.Text="К ЛИФТУ     /     SHIFT + W"
 local light=h.flashAt and (h.age<h.flashAt and "Вспышка готова" or h.stun>.2 and "Он ослеп" or "Вспышка потрачена")
  or charge<price and "Мало заряда" or ("F    Ослепить   −%d%%"):format(price)
 tools.Text="Q    Оглянуться            "..light
 proximity.BackgroundColor3=rgb(h.stun>.2 and "87D7E8" or "FB795A")
 proximity.Size=UDim2.new(near,0,0,3)
 proximity.Position=UDim2.fromScale((1-near)/2,0)
end
function H.show(kind,tagText,heading,body,keys)
 voice.Visible=false
 H.modal.Visible=true H.map.Visible=false H.phone.Visible=false H.hud.Visible=false
 local intro=kind=="intro" or kind=="load"
 same=current==kind current=kind
 panel.Visible=not intro title.Visible=intro veil.Visible=true
 input.Visible=kind=="code"
 radio.Visible=kind=="radio"
 shelf.Visible=kind=="shop" or kind=="product" and not H.afterEnd
 kit.Visible=kind=="journal"
 sheet.Visible=kind=="note" or kind=="archive"
 copy.Visible=kind=="journal" or kind=="shop"
 copyHint.Visible=copy.Visible
 if input.Visible and not same then input.Text="" H.code="" end
 H.tag.Text=tagText H.title.Text=heading H.body.Text=body H.keys.Text=""
 if intro then
  subtitle.Text=body caption.Text=keys
 end
 local rows=menus[kind] or {}
 if kind=="end" then
  rows={{"T",H.ticket and "Рейс 04:46   /   Смотреть" or ("Билет на 04:46   /   %d ₽"):format(Story.goods[7].price)},{"J","Журнал смены"},{"N","Начать новую неделю"}}
 end
 if kind=="product" and not H.canBuy then rows={{"M","Назад"}} end
 if kind=="intro" then
  rows={{"E",H.playText or "Выйти на смену"}}
  if not H.cloud then table.insert(rows,{"L","Ввести код смены"}) end
  table.insert(rows,{"O","Настройки"}) table.insert(rows,{"U","Управление"})
 end
 if kind=="journal" then
  rows={{"J","Назад"}}
  for i=1,3 do if bit32.btest(H.mask or 0,2^(i-1)) then table.insert(rows,menus.journal[i+1]) end end
 end
 local top=math.min(346,548-#rows*48)
 if copy.Visible then
  copy.Text=H.checkpoint
  copy.Position=UDim2.fromOffset(36,top-59)
  copyHint.Position=UDim2.fromOffset(36,top-83)
  copyHint.Text=(H.cloud and "Сохранено в облаке" or "Локальный код").."     /     Выделить и скопировать   Ctrl+C"
 end
 H.body.Size=UDim2.fromOffset(485,top-165)
 H.keys.Position=UDim2.fromOffset(36,copy.Visible and top-117 or top-44) bar.Position=UDim2.fromOffset(36,top-6)
 local origin=intro and UDim2.fromOffset(79,385) or UDim2.fromOffset(112,82+top)
 actions.Position=origin
 for _,b in buttons do b:Destroy() end table.clear(buttons)
 for i,row in rows do button(i,row[1],row[2]) end
 if not same then
  local el=intro and title or panel
  el.Position=UDim2.fromOffset(54,82)
  tween(el,.44,{Position=UDim2.fromOffset(76,82)})
  actions.Position=origin+UDim2.fromOffset(0,15)
  tween(actions,.45,{Position=origin})
 end
end
function H.clear()
 voice.Visible=false
 current=nil H.modal.Visible=false H.hud.Visible=true H.phone.Visible=false H.map.Visible=false veil.Visible=false
end
H.show("load","","","ОКТЯБРЬ  2007","Соединение с диспетчером…")
return H
