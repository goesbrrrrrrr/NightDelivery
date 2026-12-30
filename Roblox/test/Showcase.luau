-- A standalone Studio rehearsal. build_showcase.py substitutes this block
-- for the last loadGame() call, only in the separate local preview.
-- All movements and events are the real ones. Only the starting positions,
-- the index screen and restart shortcuts are specific to this place.
local rehearsal={}
local function installShowcase()
 local Ink=require(RS.Ink)
 local entries={
  {"Заднее стекло",9,"Зажми Q, когда услышишь стук."},
  {"В конце коридора",17,"Иди вперёд. При броске зажми Shift и W. Вспышка — F."},
  {"Свет погас",11,"Иди к щитку. В темноте помогут F и красная лампа."},
  {"На краю зрения",2,"Медленно повернись вправо. Можно включить фонарик."},
  {"Чужая квартира",4,"Подними взгляд к светлому окну."},
  {"Лифт",5,"Иди к лифту. Не сворачивай."},
  {"Открытая дверь",7,"Нажми E, чтобы переступить порог. При броске беги."},
  {"Следующий за мной",12,"Оставь коробку по E. Когда он приблизится, беги."},
  {"Внизу лестницы",10,"Пройди дальше по коридору."},
  {"Такая же коробка",19,"Посмотри, что держит человек справа."},
  {"Уже доставлено",14,"Иди вперёд к лифту."},
  {"Почерк на бланке",20,"Иди к лифту. Прислушайся к шороху."},
  {"В свете фар",15,"Включи фары   [ H ]    Смотри на левую обочину."},
  {"Чужой этаж",3,"Набери 27 и нажми вызов. В лифте попробуй четвёртый."},
 }
 -- Retry always starts the selected scene, even after a parcel was left.
 local loss=passage.loss
 passage.loss=function(where) return loss(where,false,false) end
 local original=press
 local layout=H.hud.Parent
 local rgb=Color3.fromHex
 local function frame(parent,x,y,w,h,kind)
  local f=Instance.new(kind or "Frame")
  f.Size=UDim2.fromOffset(w,h) f.Position=UDim2.fromOffset(x,y)
  f.BackgroundTransparency=1 f.BorderSizePixel=0 f.Parent=parent
  return f
 end
 local function text(owner,x,y,w,h,words,size,font,color)
  local l=frame(owner,x,y,w,h,"TextLabel")
  l.TextXAlignment=Enum.TextXAlignment.Left l.Font=Enum.Font[font]
  l.Text=words l.TextSize=size l.TextColor3=rgb(color) l.TextStrokeTransparency=.63
  return l
 end
 local view=frame(layout,0,0,1280,720)
 view.Name="Rehearsal"
 local fade=frame(view,-720,-120,1600,960)
 fade.BackgroundColor3=rgb("090A09") fade.BackgroundTransparency=.01
 local shade=Instance.new("UIGradient")
 local function point(x,y) return NumberSequenceKeypoint.new(x,y) end
 shade.Transparency=NumberSequence.new({point(0,0),point(.58,.039),point(.735,.12),point(.91,.8),point(1,1)})
 shade.Parent=fade
 local title=frame(view,93,76,492,113)
 local cream,amber,carmine="E7E0CE","DBB07C","CA4935"
 Ink.parcel(title,3,-16,.6,amber)
 text(title,30,-21,510,23,"НОЧНАЯ ДОСТАВКА     /     ПРОБЫ",15,"Code",amber)
 local function letter(x,points)
  Ink.line(title,points,cream,6,x,22,.86,.75)
  Ink.line(title,points,cream,1.3,x+4,20,.86,.76)
  Ink.line(title,points,"9C9686",1,x-3,26,.86,.74)
 end
 letter(3,{46,14,39,6,26,8,13,22,4,58,8,92,26,90,42,74})
 letter(52,{0,91,9,7,18,2,31,72,43,33,57,3,62,7,60,93})
 letter(117,{44,4,10,9,5,92,44,86})
 letter(117,{8,49,32,45,38,47})
 letter(163,{10,0,4,78,3,89}) letter(163,{5,51,46,46}) letter(163,{48,1,44,61,44,88})
 letter(214,{6,2,3,90,65,84,66,106}) letter(214,{34,1,31,86}) letter(214,{61,1,58,85})
 letter(281,{7,-3,4,86,48,-2,48,28,44,86})
 letter(333,{10,-3,3,86}) letter(333,{51,-7,42,12,9,47,45,86})
 Ink.line(title,{1,102,24,97,181,96,370,90,395,93,235,94,34,101},carmine,3)
 Ink.line(title,{49,105,200,94,392,92,407,88},carmine,1.5)
 Ink.line(title,{190,94,187,110,188,119},carmine,1.6)
 local rows={}
 local choose,homePage,markRow
 local current,selected=1,nil
 for i,r in entries do
  local b=frame(view,92,199+27*(i-1),387,27,"TextButton")
  b.Text="" b.AutoButtonColor=false
  local n=text(b,3,0,45,27,("%02d"):format(i),16,"Code",amber)
  local l=text(b,46,0,318,27,r[1],17,"GothamMedium",cream)
  local scratch=frame(b,-8,2,7,27)
  Ink.line(scratch,{4,0,0,24,1,22,6,4},carmine,2.4)
  rows[i]={n,l,scratch}
  b.MouseEnter:Connect(function() if view.Visible then markRow(i) end end)
  b.Activated:Connect(function() if view.Visible then choose(i) end end)
 end
 markRow=function(id)
  current=(id-1)%#rows+1
  for i,b in rows do
   b[1].TextColor3=rgb(i==current and "FC876A" or "AD957D")
   b[2].TextColor3=rgb(i==current and "FFEBDD" or "C7C4B9")
   b[2].Font=i==current and Enum.Font.GothamBold or Enum.Font.GothamMedium
   b[3].Visible=i==current
  end
 end
 local volume=frame(view,94,591,165,33,"TextButton")
 local mode=frame(view,261,591,330,33,"TextButton")
 for _,b in {volume,mode} do
  b.TextXAlignment=Enum.TextXAlignment.Left b.Font=Enum.Font.Code b.TextSize=17
  b.TextColor3=rgb(amber)
 end
 local function settings()
  mode.Text="M   Движение   "..(H.motion and "обычное" or "слабее")
  volume.Text="V   Звук   "..math.round(H.volume*100).."%"
 end
 local function soundLevel()
  H.volume=(math.round(H.volume*5)+1)%6/5
  settings() sound.play("relay",nil,1,.6)
 end
 local function soften() H.motion=not H.motion settings() end
 volume.Activated:Connect(soundLevel) mode.Activated:Connect(soften)
 text(view,94,633,660,28,"↑ ↓   Сцена     E   Играть     R   Заново     Backspace   К списку",15,"Code","B3AC9D")
 text(view,94,664,592,26,"Есть внезапные звуки и вспышки света.",14,"GothamMedium","BBAF96")
 local bar=text(layout,354,20,572,28,"",15,"Code",cream)
 bar.TextXAlignment=Enum.TextXAlignment.Center
 bar.Name="RehearsalKeys"
 local function lamp(name,pos,color,power,range)
  local a=Instance.new("Attachment")
  a.Name=name a.Parent=workspace.Terrain a.WorldPosition=pos
  local l=Instance.new("PointLight")
  l.Color=rgb(color) l.Range=range l.Shadows=false l.Brightness=power
  l.Parent=a l.Enabled=false
  return l
 end
 local key=lamp("TestKey",V(.64,208.3,-17.65),"B7CED3",1.9,6.9)
 local rim=lamp("TestRim",V(4.14,209.1,-21.5),"DD734E",2.8,7.6)
 local floor=lamp("TestFloor",V(2.93,201.65,-22.16),"8FAEC3",1.16,6.6)
 local timer=0
 local function reset()
  if scenes.running then scenes.finish() end
  if UIS:GetFocusedTextBox() then UIS:GetFocusedTextBox():ReleaseFocus(false) end
  hideVisitor() home() H.clear()
  untilTime=0 hold=0 panic=false radioNoise=nil
  bar.Visible=false
  H.cut(nil,.12)
 end
 homePage=function()
  reset()
  interior.prepare(hall,13,5,17)
  district.prepare(17,6,5)
  for i,n in {.051,.047,.16,.18} do
   local tube=hall["Tube"..i]
   tube.Lamp.Brightness=n tube.Color=Color3.fromRGB(34,40,39)
   hall["Apt"..i].Print.Ink.Text=tostring(16+i)
  end
  game.Lighting.ExposureCompensation=-.51
  timer=0
  H.hud.Visible=false modal="rehearsal"
  inside=true
  key.Enabled=true rim.Enabled=true floor.Enabled=true
  motion.stalk(C(2.49,200,-20.25)*A(0,-.32,0))
  settings() markRow(current)
  view.Visible=true
 end
 choose=function(i)
  reset()
  view.Visible=false
  key.Enabled=false rim.Enabled=false floor.Enabled=false
  local order=entries[i][2]
  selected=i current=i
  local point=S.fresh(0)
  point.log=string.rep("D",order-1) point.cash=300*(order-1)
  assert(save("restore",S.code(point)))
  resume()
  hold=0
  H.phone.Visible=false
  auto=V(0,0,goal.Z) heading=0 placeCar()
  carry=true
  if i==1 then
   pos=auto+V(-5.65,0,0)
   use() head=true
  elseif i==14 then
   local site=passage.site
   auto=site.stop placeCar()
   pos=site.door*V(0,0,9.3) yaw=site.angle pitch=.01
  elseif i==13 then
   auto=V(-2.2,0,goal.Z+14) placeCar()
   pos=auto+V(-5.65,0,0)
   use() head=false
  elseif i==5 then
   pos=town.Block12:GetPivot():PointToWorldSpace(V(-7,0,24))
   local d=watch.root:PointToWorldSpace(V(0,8.52,1.14))-pos-V(0,5.1,0)
   yaw=math.atan2(-d.X,-d.Z) pitch=math.asin(d.Unit.Y)-.255
  else
   enter() hold=0
   if i==2 then pos=V(.25,0,plan.threshold+5.25)
   elseif i==3 then pos=V(0,0,-12)
   elseif i==4 then pos=V(-1.7,0,-9)
   elseif i==7 then pos=V(0,0,32.2)
   elseif i==8 then pos=V(-4,0,-35) yaw=pi
   elseif i==9 then pos=V(.3,0,plan.strikeAt+5)
   elseif i==10 then pos=V(-2.2,0,-8) yaw=.14
   else
    local slot=(q[2]-1)%4+1
    pos=V(slot%2==1 and -4 or 4,0,slot>2 and -35 or -13)
    use()
    assert(returning)
    pos=V(.1,0,plan.strikeAt-5) yaw=pi
   end
  end
  H.cut(nil,.39)
  notify(entries[i][3],5,i==13 and "H" or i==1 and "Q" or nil)
  bar.Text=("%02d    /    R   Заново      Backspace   К списку"):format(i)
 end
 -- Reuse the game's input context so regular keyboard, numpad and clicks
 -- all work, without creating a second controller for the playable scenes.
 local function command(k)
  if busy then return end
  if modal=="rehearsal" then
   if k=="Up" or k=="Left" then markRow(current-1)
   elseif k=="Down" or k=="Right" then markRow(current+1)
   elseif k=="E" or k=="Space" or k=="Return" or k=="KeypadEnter" then choose(current)
   elseif k=="M" then soften()
   elseif k=="V" then soundLevel()
   elseif digits[k] then choose(k=="Zero" and 10 or tonumber(digits[k])) end
   return
  end
  if modal=="lost" and selected and (k=="E" or k=="R") then choose(selected) return end
  if k=="Backspace" and (modal or passage.focus~="gate") then homePage() return end
  if k=="R" and selected and (not modal or modal=="pause") then choose(selected) return end
  original(k)
  if modal=="intro" then homePage() end
 end
 localOnly=true cloud=false warning=false p=S.fresh(0)
 H.volume=.6
 press=command
 H.onpress=command
 bind("V")
 for _,name in {"Return","KeypadEnter"} do
  context["Submit"..name].Pressed:Connect(function()
   if modal=="rehearsal" then command(name) end
  end)
 end
 local function aim(delta)
  if modal=="rehearsal" then
   if H.motion then
    local dt=math.min(.06,delta)
    now+=dt timer=(timer+dt)%25
   end
   local near=Hunt.ease((timer-4.9)/6.7)-Hunt.ease((timer-17.5)/6.5)
   local drift=.065*math.sin(timer*math.pi*.16)
   local eye=V(.07,204.3,-7.39):Lerp(V(1.16,207.39,-15.08),near)
   local target=V(-2.41,204.66,-20.4):Lerp(V(.23,207.91,-20.43),near)
   Cam.CFrame=CFrame.lookAt(eye+V(drift,0,0),target)
   Cam.FieldOfView=53+2*near
  end
  bar.Visible=not modal and not chase and not dread.shock and not scenes.running and not passage.focus
   and passage.stage~="risk" and passage.stage~="attack"
 end
 Run:BindToRenderStep("PreviewLens",Enum.RenderPriority.Camera.Value+4,aim)
 rehearsal.aim=aim
 rehearsal.choose=choose rehearsal.home=homePage rehearsal.list=entries rehearsal.view=view
 homePage()
end
installShowcase()
