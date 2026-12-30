-- The street door, vestibule, cage, upper landing and dark passage are
-- actual geometry. Coordinates in each dock face OUT from the lift (+Z).
local M=require(script.Parent.Masonry)
local R=require(script.Parent.Roads)
local world=workspace:WaitForChild("Seversk")
local hall=world:WaitForChild("Hall")
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local hex=Color3.fromHex
local pi=math.pi
local iron,zinc,rust,tan,dark,brass="3F4442","87877C","79432B","D0BE99","151A1A","97744C"
local red,amber="FD4425","FFAB4E"
local B={lobbies={},back=-17.4}
local paints={[11]="365549",[12]="4E6262",[13]="344D42",[14]="684C3B",[15]="454F43",[16]="465358",
 [18]="56382E",[19]="566245",[20]="354956"}
local function display(label,name,x,y,z,w,h,body,ink,value,turn)
 local face,text=label(name,x,y,z,w,h,body,ink,value,turn,"Code")
 face.Print.LightInfluence=.09
 face.Print.Brightness=1.6
 face.Print.PixelsPerStud=108
 return text,face
end
local function screws(p,x,y,z,w,h)
 for _,s in {-1,1} do
  for _,t in {-1,1} do
   local bx,by=x+s*(w*.5-.085),y+t*(h*.5-.085)
   p("Cap",bx,by,z,.074,.074,.045,"5B584C","Metal",A(0,0,.7))
   p("Slot",bx,by,z+.025,.053,.014,.013,"262421","Metal",A(0,0,t*1.1))
  end
 end
end
-- Raised, individually lit steel keys. Hit detection uses these poses so
-- the artwork, pointer and travel of each key stay together during a zoom.
local function keypad(parent,frame,cab)
 local panel=M.model(parent,cab and "Панель" or "Вызов",frame)
 local p,label,rod=M.build(panel)
 local sx,sy=cab and 2.45 or 1.87,cab and 4.99 or 3.64
 p("Gasket",0,0,-.139,sx+.16,sy+.14,.3,dark,"DiamondPlate")
 p("Fascia",0,0,.018,sx,sy,.124,cab and "857459" or "6B706C","Metal")
 screws(p,0,0,.093,sx,sy)
 local y=cab and 1.97 or 1.05
 p("Rim",0,y,.102,sx-.36,.58,.099,iron,"Metal")
 local read,reader=display(label,"Reader",0,y,.18,sx-.45,.456,"120F0A",red,"- - -")
 local diode=p("Diode",sx*.5-.11,y,.153,.089,.092,.057,red,"Neon")
 local result={model=panel,keys={},reader=reader,read=read,diode=diode,focus=frame*C(0,0,cab and 4.6 or 3.63)}
 -- The tiny courtesy light comes on with the handset. Keep the keys
 -- legible during a blackout without lifting the whole street or corridor.
 local socket=Instance.new("Attachment")
 socket.Name="Key light" socket.Parent=reader
 socket.Position=reader.CFrame:PointToObjectSpace(frame*V(.36,-.31,cab and 2.45 or 1.94))
 result.lamp=M.point(socket,cab and "FFDC94" or "FFDAA6",cab and 4.65 or 3.95,cab and .93 or 2.2)
 result.lamp.Enabled=false
 if not cab then
  for j=-1,1 do
   p("Grille",-.13,1.56+.079*j,.098,1.02,.04,.034,dark,"Metal")
  end
  p("Speaker",.61,1.57,.091,.18,.18,.064,dark,"SmoothPlastic").Shape=Enum.PartType.Ball
  label("Type",0,.531,.114,1.3,.24,"373936","CDCAA8","ВИЗИТ   •   17",nil,"Code")
 else
  label("Plaque",0,1.38,.118,1.84,.39,"514C38","DDD3AA","ЭТАЖ",nil,"Code")
 end
 local function key(value,x,y,w,h,caption,face)
  local color=face or (cab and "B4A17C" or "AFAE9D")
  local lip=p("Bezel",x,y,.143,w+.062,h+.066,.117,dark,"Metal")
  local button,text=label("Key"..value,x,y,.245,w,h,color,"191A15",caption or value,nil,"GothamBold")
  button.Size=V(w,h,.116) button.Material=Enum.Material.Metal
  button.Print.PixelsPerStud=155
  button.Print.LightInfluence=.27
  result.keys[value]={p=button,text=text,lip=lip,original=caption or value,color=hex(color),at=panel:GetPivot():ToObjectSpace(button.CFrame)}
 end
 if cab then
  for i=1,9 do key(tostring(i),((i-1)%3-1)*.674,-.49+math.floor((i-1)/3)*.65,.537,.496) end
  key("0",0,-1.23,1.89,.5,"0   •   ДВОР","C29467")
  key("shut",0,-1.96,1.89,.48,"▶│◀","AC6643")
 else
  for i=1,9 do key(tostring(i),((i-1)%3-1)*.509,.134-math.floor((i-1)/3)*.47,.375,.348) end
  key("0",0,-1.276,.375,.348)
  key("erase",-.509,-1.276,.375,.348,"С","C17352")
  key("call",.509,-1.276,.375,.348,"В","8DB497")
 end
 return result
end
function B.buttons(panel,selected,down,hover,top)
 for id,k in panel.keys do
  local disabled=tonumber(id) and tonumber(id)>(top or 9)
  local state=disabled and 4 or down==id and 3 or selected==id and 2 or hover==id and 1 or 0
  if state~=k.state then
   k.state=state
   k.p.CFrame=panel.model:GetPivot()*k.at*C(0,0,state==3 and .075 or 0)
   k.p.Color=state==4 and hex("504C43") or state==3 and hex("E66637") or state==2 and hex("F69934")
    or state==1 and k.color:Lerp(hex("FFEEC4"),.57) or k.color
   k.p.Material=state==2 and Enum.Material.Neon or Enum.Material.Metal
   k.text.Text=state==4 and "–" or k.original
   k.lip.Color=state==1 and hex("FFF1C7") or hex(dark)
   k.lip.Material=state==1 and Enum.Material.Neon or Enum.Material.Metal
  end
 end
end
local function door(parent,frame,inner)
 local result={frame=frame}
 for _,side in {-1,1} do
  local f=frame*C(side*1.42,0,0)
  local wing=M.model(parent,side==-1 and "Левая" or "Правая",f)
  local p,label,rod=M.build(wing)
  p("Leaf",0,4.52,0,2.875,9.04,.23,inner and "666552" or "515A58","Metal")
  local surface=inner and -.137 or .137
  for _,s in {-1,1} do
   p("Rebate",s*1.234,4.46,surface,.059,8.52,.04,iron,"Metal")
  end
  p("Buffer",-1.38*side,4.53,0,.108,8.96,.28,"272626","Rubber")
  for i=1,6 do
   p("Scrape",math.cos(3.21*i)*.96,1.3+i*.82,surface,.032,.18+i*.052,.02,
    i%2==1 and rust or "9B8B72","Metal",A(0,0,i*.7))
  end
  p("Kick",0,.62,surface,2.4,.78,.044,"48483E","DiamondPlate")
  if inner then
   label("Keep clear",0,6.21,-.19,2.18,1.17,"C2B28B","4D2418",side==1 and "К ДВЕРЯМ" or "НЕ ПРИСЛОНЯТЬСЯ",C())
  end
  result[side]=wing
 end
 return result
end
function B.slide(pair,t)
 if pair.shift==t then return end
 pair.shift=t
 local f=pair.parent and pair.parent:GetPivot()*pair.offset or pair.frame
 for _,s in {-1,1} do
  local a=math.clamp(t+(s>0 and -.038 or .027)*math.sin(pi*t),0,1)
  pair[s]:PivotTo(f*C(s*(1.42+2.86*a),0,0))
 end
end
local function dock(parent,frame,name,button)
 local model=M.model(parent,name,frame)
 local p,label,rod=M.build(model)
 for _,s in {-1,1} do
  p("Architrave",s*3.05,4.58,.04,.42,9.19,.67,"414541","Metal")
  p("Seal",s*2.83,4.53,.03,.096,9.12,.47,"292620","Metal")
 end
 p("Header",0,9.49,.05,6.52,.92,.72,iron,"Metal")
 p("Cover",0,10.43,0,6.63,1.14,.32,"665F4F")
 p("Saddle",0,.065,.09,6.35,.13,1.16,"594F42","DiamondPlate")
 for j=-1,1 do p("Track",0,.143,.08+j*.33,5.91,.042,.076,dark,"Metal") end
 local indicator=display(label,"Indicator",0,9.43,.451,3.83,.71,"1C1916",amber,"0")
 local call,glow,secondary
 if button then
  p("Console",4.04,4.83,.54,1.21,2.04,.27,iron,"Metal")
  screws(p,4.04,4.83,.7,1.11,1.94)
  call=label("Button",4.04,4.77,.784,.72,.72,"BEAB84","332821","↑")
  glow=p("Lamp",4.04,5.36,.71,.43,.089,.08,"D07535","Neon")
  M.point(glow,"FF7235",3.9,.61)
  secondary=display(label,"CallLight",4.04,5.55,.744,.71,.28,"1C120F",amber,"0")
 end
 return {model=model,frame=frame,shutter=door(model,frame,false),lamp=glow,call=call,indicator=indicator,secondary=secondary}
end
local function entrance(n)
 local front=world["Block"..n]
 local face=world["Entrance"..n]
 local root=front:GetPivot()
 local color=paints[n]
 local hinge=root*C(-2.95,0,.46)
 local leaf=M.model(face,"Створка",hinge)
 for _,key in {"Door","Pull","Flats"} do front[key].Parent=leaf end
 for _,o in face:GetChildren() do
  if o.Name=="Kick slot" or o.Name=="Door rib"
   or o.Name=="Notice" and math.abs(root:PointToObjectSpace(o.Position).X)<2 then o.Parent=leaf
  elseif o.Name=="Key" or o.Name=="Backplate" or o.Name=="Reader" or o.Name=="Diode" then o:Destroy() end
 end
 local p,label,rod=M.build(leaf,root)
 p("Exit bar",1.93,4.76,.04,.32,2.4,.4,zinc,"Metal")
 label("Return",0,6.45,.16,2.83,1,"324E3F","D2DBBB","ВЫХОД",C())
 p,label,rod=M.build(face,root)
 for _,s in {-1,1} do
  p("Reveal",s*5.16,4.74,.043,4.34,9.48,.57,"7B796B","Plaster")
  p("Enamel",s*5.16,2.5,-.285,4.33,5,.14,color)
  p("Jamb",s*3.12,4.7,.45,.34,9.39,.76,iron,"Metal")
 end
 p("Lintel",0,9.9,0,14.7,1.3,1.02,"7F7C66")
 p("Return spring",-1.71,8.86,1.26,2.17,.54,.46,iron,"Metal")
 p("Magnet",2.63,8.82,1.04,.45,.63,.3,iron,"Metal")
 for j=0,3 do p("Hinge",-2.94,1.54+2.14*j,.78,.28,.56,.47,"453F37","Metal") end
 local panel=keypad(face,root*C(4.31,4.97,1.09),false)
 front.Street.CFrame+=root.RightVector*.48
 front.Address.CFrame+=root.RightVector*.48
 local old=front["Porch lamp"].Lamp
 old.Shadows=true
 B.lobbies[n]={door=leaf,hinge=hinge,root=root,pad=panel,porchLight=old}
end
function B.swing(gate,t)
 if gate.angle==t then return end
 gate.angle=t
 gate.door:PivotTo(gate.hinge*A(0,1.564*t,0))
end
local function vestibule()
 -- The origin is the depot. Stage the shared lobby off the map until
 -- its entrance has been chosen, including on first launch and in menus.
 local m=M.model(nil,"Вестибюль",C())
 local p,label,rod=M.build(m)
 local floor=B.back
 p("Floor",0,.052,-8.56,14.55,.29,18.42,"525042")
 p("Ceiling",0,10.36,-8.6,14.6,.59,17.9,"989283","Plaster")
 p("Saddle",0,.26,.23,6,.45,1.96,iron,"DiamondPlate")
 for i=-6,6 do p("Grout",i*1.1,.207,-8.9,.023,.02,16.9,"262926") end
 for k=1,15 do p("Grout",0,.205,-k*1.09,14,.017,.024,"2D302A") end
 p("Mat",0,.229,-2.61,6.62,.054,3.54,"302E27","DiamondPlate")
 local colors={}
 for _,s in {-1,1} do
  p("Masonry",s*7,5.25,-8.82,.51,10.5,17.65,"A19276","Plaster")
  table.insert(colors,p("Enamel",s*6.7,2.51,-8.74,.18,5.05,17.6,"42675C"))
  p("Stripe",s*6.57,5.08,-8.88,.13,.17,17.61,"262C26")
  p("Plinth",s*6.54,.48,-8.74,.29,.58,17.6,"36382D")
  p("Wall",s*5.04,5.23,floor-.06,3.93,10.46,.6,"9E8967")
  table.insert(colors,p("Enamel",s*5,2.56,floor+.26,3.92,5.18,.13,"42675C"))
  for k=0,6 do
   p("Damp",s*6.72,8.73+k*.126,-16+k*.25,.083,2.7-.25*k,.38,"594C32","Concrete",nil,.39)
  end
  for i=0,2 do
   local x=5.81-i*.53
   p("Pipe",s*x,9.73,-8.8,.29,.28,17.57,"545851","Metal")
   for k=1,3 do p("Sleeve",s*x,9.73,-k*5,.39,.39,.36,iron,"Metal") end
  end
  for k=1,5 do
   local v=V(s*6.69,10,-k*3)
   rod(v,v+V(0,-1.62,.44),.044,"574638")
   rod(v+V(0,-1.62,.44),v+V(0,-2.53,-.42),.037,"574638")
  end
 end
 for k=0,3 do
  local z=-11.38+k*1.85
  for j=0,2 do
   local y=3.35+j*1.36
   p("Mailbox",-6.26,y,z,.72,1.31,1.82,j==2 and k==2 and rust or "4D5953","Metal")
   p("Slot",-5.86,y+.46,z,.09,.13,1.42,dark)
   label("Number",-5.84,y,z,.68,.44,"A4997A","272620",tostring(j*4+k+1),A(0,-pi/2,0))
   p("Lock",-5.84,y-.37,z-.5,.13,.14,.14,brass,"Metal")
   if (k+j)%4==2 then p("Letter",-5.74,y+.73,z,.072,.63,1.16,tan,nil,A(.1,0,-.26)) end
  end
 end
 p("Board",6.47,5.31,-8.53,.39,5.72,7.53,"60432E","Wood")
 label("News",6.23,7.43,-8.55,6.58,.85,"342B20","D4BA8A","ЖИЛЬЦАМ",A(0,pi/2,0))
 for j,str in {"ЗАКРОЙТЕ\nДВЕРЬ","ПРОПАЛ\nСЫН","ЖЭК 17\nАВАРИЯ"} do
  label("Advert",6.18,5.26,-13+j*2.22,2.02,2.91,j==2 and "C5A677" or "DFCEA1","49291C",str,A(0,pi/2,0))
  for k=0,4 do p("Tag",6.12,3.59,-13.7+j*2.22+k*.39,.04,.59,.31,tan) end
 end
 local card=label("Floors",-4.84,5.62,floor+.4,3.04,3.93,"BFAF8B","262117","",nil,"Code")
 card.Print.Ink.Text="ЭТАЖИ\n1 — кв. 1–4\n2 — кв. 5–8\n3 — кв. 9–12"
 label("Rule",-4.92,2.93,floor+.48,3.24,1.14,"502E21","FDCA80","ЧУЖИМ\nНЕ ОТКРЫВАТЬ")
 label("Call",4.66,6.46,floor+.4,2.67,.76,"37362A","D9C8A3","ВЫЗОВ")
 p("Guard",0,9.96,-8.85,4.72,.24,1.96,iron,"Metal")
 local light=p("Lamp",0,9.74,-8.85,4.15,.22,.85,"DFD7A6","Neon")
 local bulb=M.point(light,"E2BF7E",16,1.26)
 bulb.Shadows=true
 for i=-2,2 do p("Wire",i*.86,9.59,-8.84,.086,.14,1.24,iron,"Metal") end
 local stop=dock(m,C(0,0,floor),"Лифт",true)
 stop.lobby=m stop.colors=colors stop.bulb=bulb stop.card=card.Print.Ink
 return stop
end
local function cage()
 local origin=C(0,272,-70)
 local m=M.model(world,"Кабина",origin)
 local p,label,rod=M.build(m,origin)
 p("Floor",0,-.18,-5.27,9.24,.4,10.14,"463F36","DiamondPlate")
 p("Ceiling",0,9.58,-5.3,9.45,.44,10.64,"6D6758","Metal")
 for i=-4,4 do
  p("Rubber",i*.94,.032,-5.62,.67,.03,8.46,"292C26","Rubber")
 end
 p("Rail",0,.062,-.85,9.22,.16,1.19,iron,"DiamondPlate")
 p("Rear",0,4.71,-10.16,9.52,9.49,.4,"664B38","Wood")
 p("Header",0,9.12,-.86,9.32,.68,.53,"63594C","Metal")
 local floorNumber=display(label,"Этаж",0,8.94,-1.193,3.48,.62,"19120F",red,"0",C())
 for _,s in {-1,1} do
  p("Side",s*4.68,4.7,-5.39,.47,9.4,9.89,"655441","WoodPlanks")
  p("Front",s*3.86,4.66,-.91,2.15,9.44,.48,"676050","Metal")
  p("Doorjamb",s*2.78,4.51,-.89,.18,9.05,.51,"3F392E","Metal")
  for i=0,4 do
   p("Veneer",s*4.426,4.6,-1.96-1.79*i,.094,8.76,1.7,i%2==1 and "644B32" or "70533D","Wood")
  end
  for _,y in {.38,3.29,8.98} do p("Strip",s*4.33,y,-5.33,.16,.23,9.51,zinc,"Metal") end
  for _,z in {-2.25,-8.91} do p("Bracket",s*4.18,3.56,z,.69,.21,.23,iron,"Metal") end
  p("Handrail",s*3.992,3.67,-5.5,.23,.26,7.82,brass,"Metal")
  for k=1,9 do
   local z=-1.38-k*.86
   p("Vent",s*4.329,8.21,z,.052,.65,.3,dark,"Metal")
  end
  p("Corner",s*4.31,4.58,-9.88,.36,9.17,.31,zinc,"Metal")
  p("Strip",s*3.72,4.71,-1.24,.16,9.32,.11,iron,"Metal")
 end
 for i=-3,3 do
  p("Panel",i*1.24,4.73,-9.92,1.17,8.95,.16,i%2==1 and "684B34" or "715139","Wood")
 end
 label("Inspection",-1.27,6.81,-9.75,4.5,1.43,"282A24","BFA56F","ЛИФТ  •  320 кг\n4 ЧЕЛОВЕКА",nil,"Code")
 local note=label("Paper",-1.06,4.62,-9.72,3.67,2.05,"CDBE98","481B13","ПРОВЕРЬ ЭТАЖ\nПЕРЕД ВЫХОДОМ",A(0,pi,-.042),"Code")
 note.Print.LightInfluence=.76
 for _,s in {-1,1} do p("Tape",-1.02+s*1.53,5.51,-9.64,.52,.71,.06,"99855D","Fabric",A(0,0,s*.17)) end
 label("Works",-1.08,2.95,-9.72,3.84,.66,"3D3027","AA9069","ЩЛЗ    №  0444   /   1974",nil,"Code")
 label("Etching",-4.285,6.37,-5.98,4.53,1.39,"533921","AE8C55","ОН УЖЕ ЕДЕТ",A(0,-pi/2,0),"Code")
 for i=1,14 do
  local x=3.85*math.cos(i*13.72)
  p("Scar",x,1.17+.83*math.sin(1.43*i),-9.825,.032,.88,.03,dark,"Wood",A(0,0,math.cos(i*2)))
 end
 p("Diffuser",0,9.09,-5.93,5.24,.42,2.04,iron,"Metal")
 local lens=p("Tube",0,8.85,-5.93,4.6,.27,1.56,"FFE3AE","Neon")
 local lamp=M.point(lens,"FFC784",11,1.71) lamp.Shadows=true
 for i=-3,3 do p("Mesh",.76*i,8.67,-5.91,.068,.14,1.8,"584D40","Metal") end
 p("Pilot housing",-3.43,6.43,-1.23,.71,.64,.22,"453830","Metal")
 local bulb=p("Emergency",-3.43,6.43,-1.43,.34,.23,.17,"872E18","Neon")
 for i=-1,1 do p("Guard",-3.43+i*.13,6.43,-1.54,.02,.29,.034,iron,"Metal") end
 local safety=M.point(bulb,"FF421E",8,.67)
 local pad=keypad(m,origin*C(2.61,4.87,-9.52),true)
 local offset=C(0,0,-.4)
 local doors=door(m,origin*offset,true)
 doors.parent=m doors.offset=offset
 return {model=m,shutter=doors,lamp=lamp,lens=lens,safety=safety,pad=pad,indicator=floorNumber}
end
local function slot(o,z,r)
 local a,b=o.Position.Z-o.Size.Z*.5,o.Position.Z+o.Size.Z*.5
 for _,range in {{a,math.min(b,z-r)},{math.max(a,z+r),b}} do
  local lo,hi=range[1],range[2]
  if hi-lo>.04 then
   local q=o:Clone()
   q.CFrame=o.CFrame+V(0,0,(lo+hi)*.5-o.Position.Z)
   q.Size=V(o.Size.X,o.Size.Y,hi-lo)
   q.Parent=hall
  end
 end
 o:Destroy()
end
local function upstairs()
 local upperZ=31.44
 for _,o in hall:GetChildren() do
  if not o:IsA("BasePart") then continue end
  local n,x,y,z=o.Name,o.Position.X,o.Position.Y,o.Position.Z
  if (n=="Lift" or n=="Gap" or n=="Lift frame" or n=="Track" or n=="Threshold" or n=="Lintel" and z==2) then
   o:Destroy()
  elseif x>6 and z==-20 and o.Size.Z>54 and (n=="Wall" or n=="Enamel" or n=="Stripe" or n=="Base") then
   slot(o,2,3.04)
  elseif x>6 and n=="Chip" and math.abs(z-2)<3.3 then
   o:Destroy()
  elseif x< -6 and (n=="Stair wall" or n=="Enamel" and z>30) then
   slot(o,upperZ,3.05)
  end
 end
 local normal=dock(hall,C(6.88,200,2)*A(0,-pi/2,0),"Девять остановок",false)
 normal.model.Indicator:Destroy()
 normal.indicator=hall.Level.Print.Ink
 normal.lamp=hall.Beacon
 normal.angle=-pi/2
 local anomaly=dock(hall,C(-6.93,212,upperZ)*A(0,pi/2,0),"Верхняя остановка",false)
 anomaly.angle=pi/2
 anomaly.indicator.Text="1 0"
 local p=M.build(anomaly.model,anomaly.frame)
 p("Transom",0,11.44,0,6.6,1.22,.74,"675344")
 return normal,anomaly
end
local function wrongFloor()
 local frame=C(85,264,-243)
 local model=M.model(world,"Чужой этаж",frame)
 local p,label,rod=M.build(model,frame)
 local stop=dock(model,frame,"Площадка",false)
 stop.angle=0
 p("Floor",0,-.21,29,14.4,.42,60,"1B1F20","Concrete")
 p("Ceiling",0,11.61,29,14.4,.59,60,"25282A","Plaster")
 p("End",0,5.83,58,14.7,11.66,.47,"070B0C")
 for i=0,30 do p("Grout",0,.01,i*1.82,13.7,.02,.048,"080D0D") end
 for _,s in {-1,1} do
  p("Return",s*5.06,5.87,-.23,4.07,11.74,.44,"323734")
  p("Wall",s*7,5.81,29,.54,11.68,59,"454640","Plaster")
  p("Blue",s*6.66,2.52,29,.14,5.12,59,"243337")
  p("Stripe",s*6.53,5.1,29,.12,.17,59,"1F241C")
  p("Skirt",s*6.55,.29,29,.27,.54,59,"222827")
  p("Main",s*5.8,10.36,29,.53,.42,57,"333631","Metal")
  for i=0,3 do
   local z=9+i*13
   p("Frame",s*6.5,4.54,z,.62,9.24,6.21,"080B0A")
   p("Door",s*6.17,4.32,z,.32,8.64,5.61,"26241F","Wood")
   p("Slot",s*5.96,2.7,z,.14,.37,2.49,"0F100F")
   p("Knob",s*5.72,4.16,z-1.95,.58,.34,.26,"5A4939","Metal")
   p("Number",s*5.94,6.2,z,.06,1.29,1.77,"191A19")
   for k=0,1 do p("Tube",s*5.84,10.32,z+k*.54,.64,.65,.25,"2F322D") end
   if i==1 and s==1 then
    p("Crack",s*5.91,2.8,z+2.86,.058,5.6,.045,"982912","Neon")
   end
  end
  for i=0,8 do
   local z=2+i*6
   local f=V(6.7*s,11.32,z)
   rod(f,f-V(0,3,i%3*.45),.085,"292721")
  end
 end
 for i=1,5 do
  local z=4+(i-1)*11.5
  p("Extinct",0,10.81,z,5.5,.57,1.61,"262622","Metal")
  local lamp=p("Tube",0,10.45,z,4.75,.22,.59,"242925")
  if i==1 then stop.near=M.point(lamp,"939E91",18,.21) end
  if i==4 then stop.distant=M.point(lamp,"597B84",21,.24) end
 end
 p("Pane",0,6.68,57.56,6.6,7.36,.41,"0A1518","Neon")
 p("Sash",0,6.72,57.28,.27,7.41,.2,"050908")
 p("Transom",0,7.56,57.3,6.66,.21,.23,"050908")
 p("Sill",0,3,56.94,7.8,.46,1.47,"363C3B")
 for i=-5,5 do p("Radiator",.57*i,1.42,57,.39,2.51,.74,"33332C") end
 stop.label=label("FloorNo",-6.5,5.99,3.56,2.97,3.1,"282B26","ADAC93","?",A(0,-pi/2,0)).Print.Ink
 stop.red=M.point(p("Safety light",-5,7.36,1.22,.44,.33,.32,"952B16","Neon"),"FE3D13",8,1.31)
 stop.face=M.point(p("Breath",0,5,55,.06,.06,.06,dark,nil,nil,1),"96B4B5",9,0)
 stop.eyes={}
 for _,s in {-1,1} do
  local eye=p("Reflection",0,0,0,.14,.14,.106,"FFE3AE","Neon",nil,1)
  eye.Shape=Enum.PartType.Ball
  local catch=Instance.new("BillboardGui")
  catch.Name="Cornea" catch.AlwaysOnTop=false catch.MaxDistance=85 catch.LightInfluence=0
  catch.Brightness=3.12 catch.Size=UDim2.fromScale(.82,.78) catch.Enabled=false catch.Parent=eye
  for i,t in {.927,.86,.54,.06} do
   local ring=Instance.new("Frame")
   ring.Name="Glow"..i ring.BorderSizePixel=0 ring.BackgroundColor3=hex(i>2 and "FFF6CC" or "FF9C50")
   ring.BackgroundTransparency=t ring.AnchorPoint=Vector2.one*.5 ring.Position=UDim2.fromScale(.5,.5)
   local w=({1,.71,.46,.27})[i]
   ring.Size=UDim2.fromScale(w,w*.94) ring.Parent=catch
   local corner=Instance.new("UICorner") corner.CornerRadius=UDim.new(1,0) corner.Parent=ring
  end
  stop.eyes[s]=eye
 end
 return stop
end
function B.reset()
 B.ground.lobby.Parent=nil
 if B.gate then
  B.swing(B.gate,0)
  B.gate.pad.read.Text="- - -" B.gate.pad.diode.Color=hex(red)
  B.buttons(B.gate.pad)
 end
 for _,where in {B.ground,B.landing,B.ten,B.dark} do
  B.slide(where.shutter,0)
 end
 B.slide(B.cab.shutter,0)
 B.cab.model:PivotTo(C(0,272,-70))
 B.cab.lamp.Brightness=1.71
 B.cab.safety.Brightness=.67
 B.ground.lamp.Color=hex("C06029")
 B.ground.call.Color=hex("BEAB84")
 B.ground.call.CFrame=B.ground.frame*C(4.04,4.77,.784)*A(0,pi,0)
 B.dark.face.Brightness=0
 for _,eye in B.dark.eyes do eye.Transparency=1 eye.Cornea.Enabled=false end
 B.gate=nil
end
function B.stage(n,level)
 B.reset()
 local site=R.blocks[n]
 local gate=B.lobbies[n]
 B.gate=gate
 B.ground.lobby:PivotTo(gate.root)
 B.ground.lobby.Parent=world
 B.ground.frame=gate.root*C(0,0,B.back)
 B.ground.angle=site.angle
 B.ground.shutter.frame=B.ground.frame
 for _,wall in B.ground.colors do wall.Color=hex(paints[n]) end
 B.ground.bulb.Color=hex(n==20 and "8BB6BC" or n==19 and "B4BF85" or n==18 and "F9AE72" or "DFCEA8")
 local floors={"ЭТАЖ      КВ."}
 for i=1,site.floors do table.insert(floors,("%d     %02d – %02d"):format(i,4*i-3,i*4)) end
 B.ground.card.Text=table.concat(floors,"\n")
 B.landing.indicator.Text="ЛИФТ    "..level.."   ↓"
 B.buttons(B.cab.pad,nil,nil,nil,site.floors)
 return gate
end
for _,n in R.ids do entrance(n) end
B.ground=vestibule()
B.landing,B.ten=upstairs()
B.dark=wrongFloor()
B.cab=cage()
B.reset()
return B
