-- Build in Edit mode. Coordinates in local facade space, +Z faces the street.
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
local function col(h) return Color3.fromHex(h) end
local rng=Random.new(771)
local function rand(a,b) return rng:NextNumber(a,b) end
local old=workspace:FindFirstChild("Seversk")
if old then old:Destroy() end
local function make(t,n,p)
 local o=Instance.new(t) o.Name=n o.Parent=p return o
end
local world=make("Folder","Seversk",workspace)
local parent,base=world,C()
local L=game.Lighting
L.LightingStyle=Enum.LightingStyle.Realistic
L.ClockTime=0.25 L.Brightness=2.2 L.ExposureCompensation=-.095
L.Ambient=col("293741") L.OutdoorAmbient=col("536C7A")
L.EnvironmentDiffuseScale=.28 L.EnvironmentSpecularScale=.6
L.FogColor=col("315860") L.FogStart=8 L.FogEnd=239
L.GlobalShadows=true
for _,o in L:GetChildren() do if o.Name=="ND" or o:IsA("Atmosphere") then o:Destroy() end end
local bloom=make("BloomEffect","ND",L)
bloom.Intensity=.48 bloom.Size=46 bloom.Threshold=1.17
local grade=make("ColorCorrectionEffect","ND",L)
grade.Contrast=.1 grade.Saturation=-.11 grade.TintColor=col("FFF5EB")
local function group(n,cf)
 parent=make("Model",n,world) base=cf parent.WorldPivot=cf
 return parent
end
local function b(n,x,y,z,w,h,d,c,m,rot,alpha)
 local o=Instance.new("Part")
 o.Name=n o.Anchored=true o.Size=V(w,h,d) o.CFrame=base*C(x,y,z)*(rot or C())
 o.Material=Enum.Material[m or "Concrete"] o.Color=col(c)
 o.TopSurface=0 o.BottomSurface=0 o.Transparency=alpha or 0
 o.CanCollide=false o.CanTouch=false o.CastShadow=(w+h+d>6 and m~="Neon")
 o.Parent=parent return o
end
local function rod(n,a,e,r,c,m)
 local mid=(a+e)/2
 return b(n,mid.X,mid.Y,mid.Z,r,r,(e-a).Magnitude,c,m or "Metal",CFrame.lookAt(mid,e).Rotation)
end
local function light(o,c,range,power,face)
 local l=make(face and "SpotLight" or "PointLight","Lamp",o)
 l.Color=col(c) l.Brightness=power l.Range=range
 if face then l.Face=Enum.NormalId[face] l.Angle=105 end
 return l
end
local function sign(n,x,y,z,w,h,bg,fg,str,rotation)
 local p=b(n,x,y,z,w,h,.12,bg,"SmoothPlastic",A(0,rotation or pi,0))
 local g=make("SurfaceGui","Print",p) g.LightInfluence=.24 g.PixelsPerStud=45
 g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
 local t=make("TextLabel","Ink",g)
 t.Text=str t.BackgroundTransparency=1 t.Size=UDim2.fromScale(.96,.88) t.Position=UDim2.fromScale(.02,.06)
 t.Font=Enum.Font.GothamBold t.TextColor3=col(fg) t.TextScaled=true
 return p
end
local black,steel,cream,fire="151D22","535C60","D5C9A6","FFBE65"
local function paper(n,x,y,z)
 local p=b(n,x,y,z,1.65,.06,2,"FFE5AA","Neon",A(0,.27,0))
 light(p,"FFE0AA",5,1.3)
 for i=-2,2 do b(n,x+i*.096,y+.04,z+i*.35,1.25,.02,.055,"594330",nil,A(0,.27,0)) end
end
group("Avenue",C())
for _,s in {-1,1} do
 b("Horizon",s*315,120,-180,2,620,1140,"305157").CastShadow=false
 b("Horizon",0,120,-180+s*560,640,620,2,"305157").CastShadow=false
 for i=-4,0 do
  b("Silhouette",s*106,35,100*i,60,rand(70,126),99,"374952")
 end
end
b("Cloud",0,345,-180,650,2,1150,"385864").CastShadow=false
b("Outskirts",0,-2,-180,640,2,1140,"273637")
local ground=b("Wet asphalt",0,-.52,-180,120,1,510,"343E44","Asphalt") ground.CanCollide=true
for i=-41,3 do
 b("Paint",0,0,i*10,.23,.02,3.8,"978E76")
 for s=-1,1,2 do
  b("Kerb",s*19,.13,i*10,.5,.34,9.92,"898884")
  b("Walk",s*34,.05,i*10,29.5,.19,9.94,"585F60")
 end
end
for i=1,380 do
 local p=b("Rainwater",rand(-18,18),.01,rand(-410,30),rand(1,7),.018,rand(.3,3),"233B44","Glass",A(0,rand(-.4,.4),0),.26) p.Reflectance=.16
end
for s=-1,1,2 do
 for i=0,6 do
  local z=12-i*65+(s==1 and -21 or 0)
  group("Sodium",C(21*s,0,z)*A(0,s*pi/2,0))
  b("Mast",0,10,0,.4,20,.43,steel)
  b("Foot",0,2,0,.74,4,.72,"434B48")
  rod("Arm",V(0,19,0),V(0,22,-5),.27,steel)
  b("Cap",0,22,-5.7,1.8,.47,3,black)
  local lamp=b("Bulb",0,21.65,-5.7,1.42,.22,2.55,"FFE29B","Neon")
  light(lamp,"FF8D38",37,4.6,"Bottom") light(lamp,"FF9F54",9,2)
  local a=make("Attachment","Top",lamp)
  local e=make("Attachment","Bottom",lamp) e.Position=V(0,-21,0)
  local beam=make("Beam","Mist",lamp) beam.Attachment0=a beam.Attachment1=e beam.Width0=1.5 beam.Width1=21
  beam.FaceCamera=true beam.Color=ColorSequence.new(col("FFAF5C")) beam.LightEmission=.82
  beam.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.74),NumberSequenceKeypoint.new(.45,.94),NumberSequenceKeypoint.new(1,1)})
  for j=1,14 do
   b("Glint",rand(-1.6,1.6),.04,rand(-9,-5),rand(.18,2),.015,rand(.04,.32),"FFA954","Neon",nil,rand(.36,.86))
  end
  if i<6 then
   for k=0,3 do
    local function cable(t) return V(t*65*s,19.5-2*math.sin(pi*t),0) end
    rod("Wire",cable(k/4),cable((k+1)/4),.065,black)
   end
  end
 end
end
local function block(cf,id,tint)
 group("Block"..id,cf)
 b("Prefabricated",0,49,-16,112,98,32,tint)
 b("Basement",0,2,.1,112,4,.3,"464F4A")
 b("Coping",0,98, -16,114,1.2,34,steel)
 for a=-4,4 do b("Joint",a*12,50,.05,.16,96,.08,"424D4E") end
 for row=1,9 do
  local y=7+(row-1)*10.5
  b("Seam",0,y-3.8,.06,112,.14,.12,"435351")
  for a=-4,4 do
   local x=a*12
   if a~=0 or row>1 then
    local lit=rng:NextInteger(1,7)==1
    local glass=lit and (rand(0,1)<.7 and "FFB466" or "FDE2A6") or (rand(0,1)<.6 and "152630" or "24383D")
    b("Casing",x,y,.17,6.6,5.7,.32,"424949")
    b("Pane",x,y,.36,6.1,5.15,.1,glass,lit and "Neon" or "SmoothPlastic")
    b("Transom",x+1,y,.49,.21,5.22,.14,steel)
    b("Sill",x,y-2.85,.54,7,.28,1.12,"81847E")
    if lit then b("Blind",x-1.95,y,.48,1.85,5.16,.06,"8B5C42",nil,nil,.32) end
    if math.abs(a)==3 and row>1 then
     b("Loggia",x,y-2,2,9,3.5,1,"677069")
     b("Slab",x,y-3.57,1.5,9.5,.52,3.6,"9C9686")
     b("Rail",x,y+.16,2.5,9,.14,.12,black)
    end
   end
  end
 end
 for _,x in {-50,-6,50} do b("Drain",x,48,.65,.46,96,.48,"52534A","Metal") end
 b("Porch",0,.32,3,12,.5,6,"888378")
 b("Door",0,4.7,.55,6,9,.6,"25403E","CorrodedMetal")
 b("Pull",-2,4,1,.22,2.2,.35,steel)
 b("Awning",0,10,2.5,13,1,6,"797469")
 light(b("Porch lamp",0,9.32,2,2,.23,.94,"FFE29B","Neon"),"FFAC56",23,3.8)
 sign("Address",8,8,.65,4.4,3.4,"174565","FFFFFF",tostring(id))
 sign("Street",8,5.65,.65,5.6,1.1,"174565","FFFFFF","УЛ. МИРА")
 sign("Flats",0,7,.96,2.8,.78,black,cream,"КВ. 1 – 36")
 for j=1,7 do b("Flyer",rand(-11,-7),rand(3,6),.48,1.25,1.75,.07,rand(0,1)<.5 and "ABAA96" or "C7B177",nil,A(0,0,rand(-.3,.3))) end
 for _,x in {-18,18} do
  for k=0,3 do b("Plank",x,1.5+math.max(k-1,0)*.55,7+k*.46,9,.4,.45,"794B30","Wood") end
  for _,dx in {-3,3} do b("Stand",x+dx,.83,7.6,.5,1.6,2,steel) end
 end
end
for j=0,2 do
 for s=-1,1,2 do
  local id=11+j*2+(s==1 and 1 or 0)
  block(C(49*s,0,-86-120*j)*A(0,-s*pi/2,0),id,s==1 and "88847A" or "777D77")
 end
end
block(C(0,0,-421),17,"6C7470")
for _,s in {-1,1} do
 for once=1,16 do
  local z=-once*24+rand(-6,6)
  if math.abs((z+86+60)%120-60)>12 then
   group("Birch",C(s*rand(24,36),0,z))
   local tip=V(rand(-2,2),rand(14,24),rand(-2,2))
   rod("Bark",V(),tip,.79,"868575","Wood")
   for k=1,9 do
    local v=tip*rand(.27,.96)
    local p=v+V(rand(-6,6),rand(4,9),rand(-6,6))
    rod("Limb",v,p,.29,"312F29","Wood")
    for j=1,3 do
     local endp=p+V(rand(-4,4),rand(1,5),rand(-4,4))
     rod("Twig",p,endp,.114,"302B26","Wood")
     if j==2 then b("Leaves",endp.X,endp.Y,endp.Z,3,1.3,3,"79502A","Grass",A(.1,k,.3),.2).Shape=Enum.PartType.Ball end
    end
   end
  end
 end
end
for j=1,360 do
 local x=rand(-47,47)
 b("Leaf",x,math.abs(x)>19 and .18 or .047,rand(-400,20),.4,.025,.62,rand(0,1)<.5 and "BC712E" or "844326","Wood",A(0,j,0))
end
group("Playground",C(32,0,-144))
for _,x in {-7,7} do
 for _,s in {-1,1} do rod("Brace",V(x,0,s*4),V(x,11,0),.35,"AC512C") end
end
b("Bar",0,11,0,15,.4,.4,"AA5437")
for _,x in {-3,3} do
 for _,s in {-1,1} do b("Chain",x+s*1.72,6.7,0,.1,8.7,.1,black) end
 b("Swing",x,2.4,0,4,.4,2,"B4953C","Wood")
end
group("Fence",C(30,0,-275))
for i=-13,13 do
 if i< -3 or i>3 then b("Bars",0,4,i,.28,8,.35,"426362") end
end
for _,z in {-9,9} do for _,y in {2,6} do b("Rail",0,y,z,.32,.3,11,"657371") end end
sign("No entry",-.3,5,8,6,2,"882718","FFFFFF","ПРОХОДА НЕТ",pi/2)
b("Gate",0,4,0,.4,8,7,"426362","DiamondPlate")
paper("Manifest",8,.24,0)
group("Office",C(0,0,32)*A(0,pi,0))
b("Depot",0,7,-10,72,14,20,"8E8273","Brick")
b("Roof",0,14,-8,76,.8,28,steel)
b("Fascia",0,12,1,69,3.8,2,"24373A")
sign("Express",0,12,2.1,28,3.45,"233435","FFBC59","ЭКСПРЕСС   24")
for _,x in {-22,22} do
 b("Shutter",x,5,.3,15,10,.5,"415454","DiamondPlate")
 for i=1,10 do b("Slat",x,i,.6,15,.12,.1,steel) end
 light(b("Fluorescent",x,10.4,1,7,.25,1,"D3EEF1","Neon"),"ADE8EA",20,2)
end
b("Glass",0,6,.24,15,6,.35,"FFBC65","Neon")
for x=-7,7,2 do b("Frame",x,6,.65,.16,6,.5,black) end
b("Counter",0,3,1,16,.47,3,"653C29","Wood")
sign("Memo",0,1.6,1,10,1.6,"193237","F3D69A","ДИСПЕТЧЕРСКАЯ")
light(b("Lamp",0,9.5,2,3,.4,1,"FFF6CA","Neon"),"FFB660",27,2)
for i=1,11 do
 local x=i%4*3+9
 b("Box",x,1.25+math.floor(i/4)*2.5,3,2.93,2.5,3,"BD8952","Wood")
 b("Tape",x,1.25+math.floor(i/4)*2.5,4.52,.62,2.5,.04,"846432")
end
group("Car",C())
do
 local car=parent
 local paint,edge,rubber,trim,vinyl="B9B194","928870","14181B","A49E8A","372D27"
 local function chrome(n,x,y,z,w,h,d,rot)
  local p=b(n,x,y,z,w,h,d,trim,"Metal",rot)
  p.Reflectance=.16
  return p
 end
 local function disk(n,x,y,z,r,depth,color,m)
  local p=b(n,x,y,z,depth,2*r,2*r,color,m or "SmoothPlastic",A(0,pi/2,0))
  p.Shape=Enum.PartType.Cylinder
  return p
 end
 local function mechanism(name,cf)
  parent=make("Model",name,car)
  parent.WorldPivot=cf
  base=cf
 end
 local function body() parent=car base=C() end
 b("Skirt",0,1.22,0,6.65,.85,13.97,edge,"Metal")
 -- Hollow shell between the bulkheads. Keep the driver footwell below the steering rim.
 b("Saloon",0,1.52,0,6.82,.21,14.4,paint,"Metal")
 b("Engine bay",0,2.29,-5.015,6.82,1.47,4.37,paint,"Metal")
 b("Trunk body",0,2.29,5.325,6.82,1.47,3.75,paint,"Metal")
 b("Cabin",0,1.666,.31,6.36,.10,6.53,"211F20","Fabric")
 b("Firewall",0,2.33,-2.79,6.32,1.39,.14,"211F20","Fabric")
 b("Lower dash",0,2.814,-2.401,5.92,.291,.84,"241F1B","Leather",A(-.23,0,0))
 b("Knee pad",1.77,2.64,-2.258,2.35,.244,.63,"342924","Leather",A(-.27,0,0))
 for _,s in {-1,1} do
  b("Outer door",s*3.278,2.288,.31,.264,1.474,6.28,paint,"Metal")
  b("Door card",s*3.05,2.322,.32,.213,1.369,6.14,"352B26","Leather")
  b("Armrest",s*2.881,2.56,-.88,.24,.144,1.36,"211F1E","Leather")
  b("Release",s*2.918,2.82,-1.493,.062,.105,.411,trim,"Metal")
  b("Front cushion",s*1.54,2.152,.206,2.39,.576,1.697,"46372D","Leather",A(.075,0,0))
  for j=-2,2 do b("Cushion rib",s*1.54+j*.378,2.44,.201,.348,.093,1.487,"564337","Leather",A(.075,0,0)) end
  for _,side in {-1,1} do
   b("Bolster",s*1.54+side*1.068,2.409,.151,.28,.284,1.522,"382D28","Leather",A(.075,0,0))
  end
  b("Mat",s*1.589,1.746,-1.63,2.218,.06,2.025,"111719","Rubber")
  for i=-5,5 do b("Mat ridge",s*1.589+i*.18,1.783,-1.57,.052,.022,1.66,"282928","Rubber") end
 end
 b("Rear cushion",0,2.386,2.671,5.83,1.395,1.79,"45372C","Leather")
 b("Tunnel",0,1.929,-.264,.695,.455,4.417,"292623","Fabric")
 b("Console",.042,2.42,-2.016,.944,.936,.629,"24201D","Leather",A(-.16,0,0))
 b("Heater",.042,2.658,-1.63,.829,.227,.072,rubber,"SmoothPlastic",A(-.16,0,0))
 for i=-1,1 do
  b("Slider",.042,2.66+i*.064,-1.579-i*.011,.6,.018,.022,"777162","Metal")
  b("Slide knob",.086+i*.183,2.659+i*.064,-1.557-i*.011,.085,.043,.047,"D3BD93","SmoothPlastic")
 end
 b("Ashtray",.048,2.356,-1.638,.784,.231,.201,"493322","Wood",A(-.23,0,0))
 b("Lip",.049,2.39,-1.521,.47,.03,.044,trim,"Metal")
 for j=0,3 do b("Gaiter",.016,2.18+.057*j,-.891,.539-.081*j,.064,.589-.081*j,"161819","Rubber") end
 rod("Shifter",V(.016,2.319,-.89),V(.018,2.908,-.709),.078,trim,"Metal")
 b("Gear knob",.018,2.963,-.69,.294,.311,.319,"291F1A","Leather").Shape=Enum.PartType.Ball
 b("Cap",.018,3.099,-.69,.171,.027,.171,trim,"Metal").Shape=Enum.PartType.Ball
 rod("Column",V(-1.43,2.734,-2.275),V(-1.43,3.072,-1.441),.243,"191A19","SmoothPlastic")
 for i,x in {-2.15,-1.57,-1.017} do
  rod("Pedal arm",V(x,2.715,-2.54),V(x,2.015,-2.173),.066,"3B3D39","Metal")
  b("Pedal",x,2.019,-2.142,i==3 and .206 or .352,.365,.095,"151514","Rubber",A(-.46,0,0))
  for j=-1,1 do b("Tread",x,2.043+j*.084,-2.09-j*.042,i==3 and .158 or .3,.027,.02,"4B4941","Rubber",A(-.46,0,0)) end
 end
 b("Bonnet",0,3,-4.88,6.78,.24,4.5,paint,"Metal")
 b("Boot",0,3,5.51,6.8,.22,3.35,paint,"Metal")
 b("Roof",0,5.58,.65,6.07,.23,6.15,paint,"Metal")
 b("Headliner",0,5.43,.65,5.91,.09,6.1,"50463B","SmoothPlastic")
 b("Rear glass",0,4.22,4.10,6,2.58,.065,"1D3440","SmoothPlastic",A(-.39,0,0),.34)
 for k=-3,3 do b("Defroster",0,4.22+k*.26,4.15-k*.107,5.84,.016,.02,"5B4738","Metal") end
 b("Window seal",0,3.1,4.61,5.8,.11,.08,rubber)
 b("Back seat",0,3.42,3.11,5.9,1.22,.93,"45372C","Leather",A(-.08,0,0))
 b("Front mask",0,2.35,-7.21,6.54,1.14,.11,rubber)
 for i=0,5 do chrome("Fin",0,1.94+i*.16,-7.29,3.03,.047,.09) end
 sign("Badge",0,2.76,7.25,1.11,.26,"332D26","C2C0AA","1 6 0 0").Print.PixelsPerStud=110
 b("Rear apron",0,2.12,7.23,3.16,1.03,.08,"353336")
 for _,s in {-1,1} do
  for _,z in {-4.72,4.72} do
   b("Tyre",s*3.23,1.27,z,.94,2.55,2.55,"141414","Rubber").Shape=Enum.PartType.Cylinder
   b("Rim",s*3.73,1.27,z,.1,1.66,1.66,"949086","Metal").Shape=Enum.PartType.Cylinder
   b("Wheelwell",s*3.79,1.27,z,.04,1.33,1.33,"363632","Metal").Shape=Enum.PartType.Cylinder
   chrome("Cover",s*3.83,1.27,z,.11,.94,.94).Shape=Enum.PartType.Cylinder
   for k=1,6 do
    local ang=k*pi/3
    b("Bolt",s*3.9,1.27+.32*math.sin(ang),z+.32*math.cos(ang),.05,.095,.095,"443D35","Metal").Shape=Enum.PartType.Cylinder
   end
   b("Flap",s*3.23,.87,z+1.36,.91,1.18,.13,rubber,"Rubber")
  end
  chrome("Beltline",s*3.44,2.06,0,.065,.09,14.21)
  chrome("Window trim",s*3.35,3.1,.42,.13,.09,8.05)
  chrome("Gutter",s*3.06,5.49,.62,.094,.1,6.26)
  b("Rocker",s*3.4,1.23,0,.055,.16,6.82,"54483A","Metal")
  b("Bonnet seam",s*2.83,3.125,-5.24,.037,.021,3.7,"514939")
  b("Boot seam",s*2.81,3.116,5.89,.034,.022,2.31,"514939")
  for _,z in {-3.29,.49,4.04} do b("Line",s*3.425,2.21,z,.028,1.56,.035,"594F42") end
  for _,z in {-.19,3.27} do
   b("Recess",s*3.451,2.66,z,.06,.24,.89,rubber)
   chrome("Latch",s*3.51,2.7,z,.12,.1,.76)
   b("Lock",s*3.478,2.38,z+.23,.09,.13,.13,trim,"Metal").Shape=Enum.PartType.Cylinder
  end
  rod("A post",V(s*3.31,3,-3.56),V(s*2.92,5.46,-2.35),.24,paint)
  rod("Weather strip",V(s*3.15,3,-3.54),V(s*2.78,5.42,-2.35),.12,rubber)
  rod("C post",V(s*3.31,3,4.42),V(s*2.89,5.43,3.45),.57,paint)
  b("B post",s*3.1,4.18,.43,.33,2.5,.4,rubber)
  b("Quarterlight",s*3.1,4.18,-2.1,.11,2.48,.078,trim,"Metal")
  b("Side glass",s*3.1,4.18,.54,.045,2.35,6.65,"345061","SmoothPlastic",nil,.75)
  rod("Mirror arm",V(s*3.24,3.21,-2.7),V(s*3.74,3.62,-2.44),.13,rubber)
  b("Side mirror",s*3.82,3.65,-2.48,.85,.53,.28,rubber,"SmoothPlastic",A(0,-s*.25,0))
  b("Mirror glass",s*3.78,3.65,-2.32,.72,.4,.04,"496167","Metal",A(0,-s*.25,0)).Reflectance=.27
  chrome("Bumper",0,1.41,s*7.35,7,.4,.42)
  b("Rub strip",0,1.4,s*7.57,6.95,.13,.06,rubber,"Rubber")
  for _,x in {-1.95,1.95} do b("Overrider",x,1.41,s*7.46,.27,.68,.44,rubber,"Rubber") end
  sign("Plate",0,2.12,s*7.31,2.82,.74,"DEDCCE",black,"М 444 РА  36",s==1 and pi or 0).Print.PixelsPerStud=95
  b("Lamp surround",s*2.46,2.25,7.244,1.79,.93,.12,"242322")
  b("Brake",s*2.25,2.29,7.321,1.15,.66,.08,"AE271B","Neon")
  light(b("Tail",s*2.25,1.975,7.36,1.13,.14,.08,"EA3015","Neon"),"FF3912",7,1.25)
  b("Signal",s*3.08,2.27,7.32,.39,.73,.081,"CF6D1F","Neon")
  for _,dx in {-.32,0,.32} do b("Rib",s*(2.25+dx),2.29,7.369,.024,.72,.025,"903D2E") end
  b("Marker",s*3.43,2.6,-6.63,.068,.23,.47,"F18132","Neon")
  for i=0,1 do
   local x=s*(2.01+i*.88)
   disk("Rim",x,2.36,-7.265,.43,.125,trim,"Metal")
   disk("Lens",x,2.36,-7.35,.355,.11,"D2C59D","Glass")
   disk("Beam",x,2.36,-7.41,.295,.042,"FFEDBD","Neon")
  end
  -- Keep the spotlight facing along the model's negative Z axis.
  local projector=b("Headlight",s*2.37,2.33,-7.49,.1,.1,.08,"FFF6D6","SmoothPlastic",A(-.09,-s*.078,0),1)
  local l=light(projector,"FFDFAC",45,5,"Front")
  l.Angle=67 l.Enabled=false
  b("Seat",s*1.54,3.62,1.19,2.43,2.03,.54,"453830","Leather",A(.11,0,0))
  for j=-2,2 do b("Pleat",s*1.54+j*.38,3.69,.89,.34,1.68,.16,"564337","Leather",A(.11,0,0)) end
  b("Head restraint",s*1.54,4.84,1.3,1.42,.58,.47,"39302C","Leather")
  b("Door trim",s*3.04,3.04,-.9,.25,.24,3.6,vinyl,"Leather")
  b("Visor",s*1.42,5.338,-2.16,2.19,.137,.97,"64584A","SmoothPlastic",A(.095,0,0))
 end
 b("Exhaust",-2.49,.92,7.08,.24,.24,1.24,steel,"Metal")
 b("Dash",0,3.12,-2.55,6.16,.65,1.21,"211E1B","Leather")
 b("Walnut",0,3.23,-1.92,5.87,.52,.11,"704731","Wood")
 b("Glove box",1.82,3.21,-1.847,2.13,.38,.07,"4D3526","Wood")
 chrome("Handle",1.82,3.29,-1.793,.42,.067,.053)
 b("Hood",-1.56,3.45,-2.468,2.42,.735,.81,"25211E","Leather")
 b("Cluster",-1.56,3.4,-2.016,2.27,.777,.11,"111515","SmoothPlastic",A(-.26,0,0))
 b("Cowling",-1.56,3.837,-2.32,2.43,.08,.834,"30261F","Leather")
 local function dial(name,x,r,limit,unit)
  local y,z=3.423,-1.91
  local trimRing=disk("Bezel",x,y,z,r+.016,.068,"8A7C63","Metal")
  trimRing.CFrame=C(x,y,z)*A(-.26,pi/2,0)
  local panel=disk(name,x,y,z+.03,r,.075,"0A1111")
  panel.CFrame=C(x,y,z+.03)*A(-.26,0,0)*A(0,pi/2,0)
  local surface=make("SurfaceGui","Face",panel)
  surface.Face=Enum.NormalId.Left surface.CanvasSize=Vector2.new(420,420) surface.LightInfluence=.07
  local function line(n,u,v,w,h,ang,c)
   local f=make("Frame",n,surface) f.AnchorPoint=Vector2.new(.5,.5)
   f.Position=UDim2.fromOffset(u,v) f.Size=UDim2.fromOffset(w,h)
   f.BackgroundColor3=col(c) f.BorderSizePixel=0 f.Rotation=ang return f
  end
  local function legend(u,v,s,size)
   local t=make("TextLabel","Scale",surface) t.AnchorPoint=Vector2.new(.5,.5)
   t.Position=UDim2.fromOffset(u,v) t.Size=UDim2.fromOffset(98,42)
   t.TextColor3=col("F7CE84") t.BackgroundTransparency=1 t.Text=s t.TextSize=size t.Font=Enum.Font.Code
  end
  for i=0,24 do
   local ang=-120+i*10 local a=math.rad(ang)
   local dx,dy=math.sin(a),-math.cos(a)
   local major=i%4==0
   line("Tick",210+dx*174,210+dy*174,major and 8 or 4,major and 44 or 22,ang,i>=22 and "E96337" or "FBBE6B")
   if major then legend(210+dx*120,210+dy*120,tostring(math.floor(i*limit/24)),37) end
  end
  legend(210,282,unit,29)
  local needle=line("Needle",210,210,8,318,-120,"FC5C26")
  local grad=make("UIGradient","Tip",needle)
  grad.Rotation=90
  grad.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.63,0),NumberSequenceKeypoint.new(.64,1),NumberSequenceKeypoint.new(1,1)})
  local center=line("Boss",210,210,39,39,0,"B59D70") make("UICorner","Edge",center).CornerRadius=UDim.new(1,0)
 end
 dial("Tachometer",-1.835,.351,6,"×1000")
 dial("Speedometer",-1.034,.351,120,"км/ч")
 dial("Temp",-2.438,.175,120,"°C")
 for i=0,2 do b("Pilot",-2.52+i*.092,3.18,-1.903,.056,.046,.039,i==0 and "6DA050" or "AA6D29","Neon") end
 light(b("Amber",-1.4,3.745,-1.824,.28,.022,.03,"FFAD45","Neon"),"FFAA4B",2.4,.43)
 b("Stereo",.086,3.253,-1.799,1.19,.55,.215,"1D201D","SmoothPlastic")
 local clock=sign("Clock",.086,3.382,-1.701,.695,.201,"101613","FFBC62","23:17")
 clock.Print.Ink.Font=Enum.Font.Code clock.Print.PixelsPerStud=290
 for i=-3,3 do b("Key",.086+i*.108,3.123,-1.661,.083,.086,.093,steel,"SmoothPlastic") end
 for _,s in {-1,1} do
  disk("Volume",.086+s*.472,3.259,-1.656,.084,.162,"161914")
  b("Notch",.086+s*.472,3.304,-1.568,.019,.053,.02,"E8BF7A","Neon")
 end
 b("Vents",.09,3.56,-2.33,1.12,.258,.64,rubber)
 for i=-1,1 do b("Slat",.09,3.56+i*.069,-2,.99,.02,.07,"565049","SmoothPlastic") end
 b("Package",1.68,3.827,-2.545,1.78,.759,1.19,"B37C44","Wood")
 b("Package",1.68,3.827,-2.545,.24,.776,1.216,"D9B078","SmoothPlastic")
 b("Package",2.092,3.862,-1.938,.39,.232,.023,"EFE4C4","SmoothPlastic")
 for i=0,5 do b("Package",1.985+i*.04,3.86,-1.921,.02,.119,.024,"514433","SmoothPlastic") end
 -- Driver sightline stays clear through the middle of the windscreen.
 rod("Stem",V(.08,5.43,-2.24),V(.08,5.1,-2.09),.073,rubber)
 b("Mirror",.08,5.031,-2.078,1.14,.389,.132,"1A1D1D","SmoothPlastic",A(0,-.17,0))
 b("Silver",.065,5.031,-2.007,1.047,.298,.035,"425759","Metal",A(0,-.17,0)).Reflectance=.165
 mechanism("Charm",C(.369,4.85,-2.02))
 b("Cord",0,-.141,0,.014,.283,.015,"322D24")
 b("Token",0,-.398,0,.18,.235,.054,"864329","Wood")
 b("Cross",0,-.398,.037,.021,.173,.016,"D6BB6B","Metal")
 b("Cross",0,-.375,.037,.11,.024,.016,"D6BB6B","Metal")
 mechanism("Steering",C(-1.43,3.072,-1.412)*A(-.235,0,0))
 for i=0,29 do
  local a=i*pi/15
  b("Grip",math.cos(a)*.837,math.sin(a)*.837,0,.19,.114,.117,"29221E","Leather",A(0,0,a+pi/2))
 end
 for _,s in {-1,1} do
  rod("Spoke",V(.24*s,.027,0),V(.82*s,.155,0),.106,"402F23","Leather")
  rod("Insert",V(.287*s,.064,.061),V(.767*s,.172,.061),.018,trim)
 end
 b("Horn",0,0,0,.762,.287,.168,"27201A","Leather")
 chrome("Badge",0,0,.092,.218,.088,.024)
 for j=1,2 do
  mechanism("Wiper"..j,C(j==1 and -2.716 or -.12,3.241,-3.567)*A(.444,0,0))
  b("Pivot",0,0,0,.133,.107,.079,rubber)
  rod("Strut",V(),V(1.512,.128,0),.035,"1A1D1B")
  b("Blade",1.521,.072,0,1.556,.058,.044,"11191A","SmoothPlastic")
 end
 body()
end
-- Shared landing; Interior.prepare restores the building's finishes at each stop.
group("Hall",C(0,200,0))
do
 local soot,iron,ivory,brass="151D1C","46504D","CEC2A2","B49256"
 local function plate(n,x,y,z,w,h,bg,fg,str,rotation)
  local p=sign(n,x,y,z,w,h,bg,fg,str,rotation)
  p.Print.PixelsPerStud=72
  return p
 end
 local function pipe(n,x,y,z,len,r,c,rotation)
  local p=b(n,x,y,z,len,r,r,c,"Metal",rotation)
  p.Shape=Enum.PartType.Cylinder
  return p
 end
 b("Barrier",0,5.5,7.6,14,11,.4,"49675D")
 plate("Warning",0,5.6,7.3,5,1.3,"273A33","EFD9B6","←   ЛИФТ",0)
 b("Floor",0,-.3,-20,14,.6,56,"484C46","Concrete")
 b("Ceiling",0,11.4,-20,14,.8,56,"877D6B","Plaster")
 -- Masonry joints and worn terrazzo borders.
 for i=-6,6 do b("Grout",i*1.04,.008,-20,.025,.016,55,"2B302D") end
 for i=0,51 do b("Grout",0,.008,7-i*1.05,13.7,.016,.028,"262A28") end
 for i=1,42 do
  local x=rng:NextInteger(-6,6)
  local z=rng:NextInteger(1,51)
  b("Patch",(x+.5)*1.04,.011,7.525-z*1.05,.98,.014,1,i%3==0 and "534F40" or "43453F")
 end
 for _,s in {-1,1} do
  b("Wall",s*7.3,5.5,-20,.6,11,56,"B4AD97","Plaster")
  b("Enamel",s*6.99,2.44,-20,.1,4.96,56,"32716B")
  b("Stripe",s*6.92,4.96,-20,.1,.15,56,"1F3930")
  b("Base",s*6.91,.37,-20,.19,.74,56,"343832")
  b("Border",s*5.25,.019,-20,.32,.022,55,"613D2E")
  b("Border",s*5.58,.019,-20,.092,.022,55,"978A6F")
  for i=1,29 do
   local y,z=rand(.5,4.55),rand(-46,6)
   b("Chip",s*6.91,y,z,.063,rand(.06,.32),rand(.12,.77),"9F927B","Plaster",A(rand(-.55,.55),0,0))
   b("Chip",s*6.91,y-.17,z+.24,.064,.11,.14,"786E5D","Plaster")
  end
  -- Cracks in the upper plaster, damp streaks below cable brackets.
  for _,z in {-44,-29,-19,-6} do
   local x=s*6.945
   rod("Crack",V(x,10.96,z),V(x,8.5,z+.75),.058,"564F42")
   rod("Crack",V(x,8.5,z+.75),V(x,7.1,z+.41),.043,"564F42")
   rod("Crack",V(x,8.94,z+.6),V(x,8,z+1.6),.037,"564F42")
   for k=1,3 do
    local h=rand(.45,2.92)
    b("Damp",s*6.966,10.96-h/2,z+.34*k,.04,h,.36,"63583D",nil,nil,.52)
   end
  end
  for _,x in {5.8,6.42} do
   pipe("Heating",s*x,10.34,-20,55.6,.33,iron,A(0,pi/2,0))
   for z=-41,7,12 do pipe("Coupling",s*x,10.34,z,.26,.45,"332E27",A(0,pi/2,0)) end
  end
  for z=-41,7,12 do
   b("Clamp",s*6.07,10.05,z,1.75,.12,.19,iron)
   b("Bolt",s*5.31,10.47,z,.11,.96,.11,iron)
  end
  for _,z in {-13,-35} do
   local i=(s==1 and 2 or 1)+(z==-35 and 2 or 0)
   local a=s*pi/2
   b("Frame",s*6.83,4.52,z,.47,9.04,6.25,soot)
   b("Door"..i,s*6.55,4.36,z,.34,8.64,5.62,"533D2D","Wood")
   for _,k in {-1,1} do
    b("Rebate",s*6.38,4.38,z+k*2.52,.092,8.08,.12,"30241D","Wood")
    b("Moulding",s*6.38,4.38+k*4.06,z,.092,.15,5.16,"30241D","Wood")
    b("Hinge",s*6.47,4.6+k*2.47,z+2.85,.29,.62,.22,iron,"Metal")
   end
   b("Saddle",s*6.42,.09,z,.83,.17,5.6,iron,"Metal")
   b("Leak"..i,s*6.1,.19,z,.1,.086,4.79,"EEAE68","Neon")
   b("Inset",s*6.38,3.83,z,.07,.075,4.9,"271E19")
   b("Inset",s*6.38,3.29,z,.07,.075,4.9,"271E19")
   b("Brass rim",s*6.315,6.48,z,.13,1.28,1.98,brass,"Metal")
   plate("Apt"..i,s*6.223,6.48,z,1.84,1.15,"191F20","FFE7AB",tostring(i),a)
   pipe("Spyhole",s*6.29,5.23,z,.23,.26,brass)
   pipe("Glass",s*6.14,5.23,z,.1,.16,soot)
   b("Lock",s*6.28,3.72,z-2,.2,1.14,.42,brass,"Metal")
   b("Keyway",s*6.17,3.42,z-2,.04,.16,.083,soot)
   pipe("Spindle",s*6.13,3.96,z-2,.31,.16,brass)
   b("Handle",s*5.97,3.96,z-1.6,.2,.17,.97,brass,"Metal")
   b("Button",s*6.79,4.55,z-3.57,.29,.72,.47,"DDD0AD")
   pipe("Bell",s*6.57,4.55,z-3.57,.18,.28,soot)
   b("Mat"..i,s*4.96,.053,z,2.48,.065,4.32,"623C2F","SmoothPlastic")
   for j=-2,2 do b("Weave",s*4.96,.092,z+j*.78,2.22,.016,.072,"AB966D","SmoothPlastic") end
   -- Projecting enamel number plate faces the elevator, visible from down the hall.
   b("Bracket",s*5.99,8.62,z+2.8,2,.14,.27,soot,"Metal")
   plate("Flag"..i,s*5.64,7.97,z+2.84,1.44,1.11,"223537","F4D6A0",tostring(i))
  end
 end
 -- Recessed night window with dirty mullions and a second block across the yard.
 b("End",0,1.88,-48,14,3.76,.46,"455749")
 b("End",0,10.5,-48,14,1.12,.46,"807963")
 for _,s in {-1,1} do
  b("Jamb",s*5.32,6.83,-48,3.42,6.44,.46,"93896D")
  b("Window",s*3.64,6.87,-47.74,.34,6.22,.36,ivory,"Wood")
 end
 b("Sky",0,6.9,-50,20,13,.4,"2B525C","Neon")
 for i=-4,4 do
  for j=0,3 do
   b("Lights",i*1.77,3.93+j*1.76,-49.67,.88,1.09,.1,rand(0,1)>.78 and "CC8851" or "16292F","Neon")
  end
 end
 b("Smog",0,6.6,-48.12,8.6,7,.17,"284555","SmoothPlastic",nil,.39)
 b("Sill",0,3.87,-47.53,7.98,.32,.99,ivory,"Wood")
 b("Window",0,8.51,-47.67,7.38,.21,.33,ivory,"Wood")
 b("Window",-.86,6.87,-47.68,.22,6.34,.33,ivory,"Wood")
 b("Window",0,9.92,-47.67,7.68,.21,.33,ivory,"Wood")
 light(b("Draft",0,6.43,-47.03,.1,.1,.1,soot,nil,nil,1),"71A8CC",14,1.26)
 for i=-7,7 do b("Radiator",.39*i,1.89,-47.36,.29,2.48,.77,"998D70","Metal") end
 for _,y in {.93,2.81} do pipe("Heat",0,y,-47.43,13.9,.26,"8C7451") end
 -- Aging yellow receipts in the lockboxes, noticeboard and 2007 district bulletins.
 for i=1,4 do
  local z=-26.9+(i-1)*1.84
  b("Mailbox",-6.62,4.64,z,.6,2.7,1.81,"4B5B54","Metal")
  b("Slot",-6.3,5.31,z,.068,.19,1.54,soot)
  if i%2==0 then b("Letter",-6.16,5.56,z,.045,.66,1.13,ivory,nil,A(.05,0,-.47)) end
  plate("Box"..i,-6.258,4.5,z,.73,.45,"AFB19A","262C2C",tostring(i),-pi/2)
  pipe("Lock",-6.25,3.96,z-.57,.2,.15,brass)
 end
 b("Board",6.83,5.6,-24,.24,5.6,8.21,"4F3927","Wood")
 plate("BoardTitle",6.56,7.72,-24,7.61,1.04,"32291D","E6DEBF","ОБЪЯВЛЕНИЯ",pi/2)
 for i=1,3 do
  local z=-28.7+i*2.34
  local y=5.1+rand(-.3,.28)
  b("Sheet",6.56,y,z,.14,3.06,2.16,"CCB98E")
  plate("Ad"..i,6.45,y+.42,z,2,1.76,"CCB98E","31291F",({"РЕМОНТ\nОКОН","ЖЭК 17\n14.10.97","ПРОПАЛ\nКОТ"})[i],pi/2)
  for j=-3,3 do b("Strip",6.46,y-1.29,z+j*.26,.08,.51,.056,"64442B") end
 end
 plate("Rules",-6.77,6.99,-23.9,7.48,1.18,"773823","F0D8B6","СОБЛЮДАЙТЕ  ТИШИНУ",-pi/2)
 -- Switched lift, grimy sill, metal surround and red seven-segment indicator.
 b("Lift",6.73,4.66,2,.52,9.32,7,"5F6C67","Metal")
 b("Gap",6.43,4.64,2,.1,9.3,.13,soot)
 for _,z in {-1.58,5.58} do b("Lift frame",6.51,4.75,z,.74,9.5,.41,"363F3B","Metal") end
 b("Lintel",6.52,9.45,2,.74,.72,7.58,"353D37","Metal")
 b("Threshold",6.17,.08,2,1.42,.15,7.48,iron,"DiamondPlate")
 for i=1,4 do b("Track",5.55+i*.19,.16,2,.06,.02,6.99,soot) end
 plate("Level",6.01,9.45,2,3.78,.78,soot,fire,"ЛИФТ",pi/2)
 b("Console",6.65,4.51,-2.61,.39,1.74,.82,iron,"Metal")
 pipe("Button",6.41,4.64,-2.61,.16,.46,soot)
 light(b("Beacon",6.28,4.64,-2.61,.11,.23,.23,"F16731","Neon"),"FF632F",4,.69)
 plate("FloorNo",-6.74,6.79,2,3,3,"254A4B","F2E6C7","9",-pi/2)
 plate("Building",-6.74,4.46,2,5.72,.92,"163738","E3D8B7","УЛ. МИРА   11",-pi/2)
 paper("Invoice",-3,.12,-6)
 -- The false landing is taller than the real floors. The black hall behind the
 -- open door recedes past the wall instead of using a flat rectangle.
 b("Landing",0,11.67,32,14,.62,10,"65635A")
 b("Upper",0,23.5,22,14,1,30,"756D5B")
 for i=1,20 do
  local z=7.5+i*.98
  b("Stair",0,.6*i-.32,z,14,.64,1,"706D60")
  b("Edge",0,.6*i,z-.46,14,.04,.08,"9C8D72")
 end
 for _,s in {-1,1} do
  b("Stair wall",s*7.3,12,22.5,.61,24,30,"827963","Plaster")
  b("Enamel",s*6.99,14.4,32.2,.1,4.8,9.3,"425B51")
  b("Enamel",s*6.99,7,17.35,.1,6.45,22.82,"425B51",nil,A(-.55,0,0))
  rod("Stripe",V(s*6.9,4.96,7.53),V(s*6.9,16.9,27.18),.17,"293733")
  rod("Rail",V(s*6.12,3,7.72),V(s*6.12,15,27.5),.26,"67432A","Wood")
  for i=0,5 do b("Post",s*6.12,1.66+2.4*i,7.88+i*3.92,.17,3.05,.17,iron,"Metal") end
  b("Black",s*5,17.5,37,4,11,.5,"564B3B")
  b("Frame",s*3.1,16.57,36.55,.47,9.14,.47,"291E19","Wood")
  b("Tunnel",s*3.18,16.67,41,.38,9.69,8.35,"070A0B")
 end
 b("Black",0,21.94,37,6,2.1,.5,"564B3B")
 b("Void",0,16.55,45,6,9.42,.2,"030506","SmoothPlastic")
 b("Floor",0,11.8,41,6,.37,8.31,"171210","WoodPlanks")
 b("Roof",0,21.28,41,6,.49,8.32,"100F0F")
 b("Lintel",0,21.06,36.54,6.68,.37,.45,"211B15","Wood")
 b("Open",4.45,16.48,34.02,5.75,8.94,.37,"492D23","Wood",A(0,1.04,0))
 b("Latch",5.33,15.59,32.08,.41,1.02,.37,brass,"Metal",A(0,1.04,0))
 plate("Trap",0,21.98,36.53,5.72,1.24,"250F0B","FFA465","10   /   36",0)
 plate("DoNotAnswer",-4.88,17.11,36.57,2.54,1.81,"D3BC90","5E201A","НЕ\nСТУЧИ",0)
 for j=1,7 do
  local z=36-j*1.03
  local x=math.cos(j*pi)*.47-.43
  b("Heel",x,11.995,z,.46,.026,.29,"29221E",nil,A(0,.15,0))
  b("Sole",x+.063,11.995,z+.44,.47,.026,.44,"29221E",nil,A(0,.15,0))
 end
 for i,z in {-41,-22,-3,26} do
  local y=z>0 and 22.58 or 10.65
  b("Fixture",0,y+.23,z,5.42,.28,1.46,iron,"Metal")
  for _,x in {-2.29,2.29} do b("Cap",x,y,z,.29,.43,1.12,soot) end
  local tube=b("Tube"..i,0,y,z,4.33,.25,.6,"C9E9CC","Neon")
  light(tube,i%2==0 and "9CDFCC" or "FFB663",i==4 and 16 or 21,({.72,1.03,1.29,.87})[i])
 end
 light(b("Red",-.04,20.72,35.81,1.21,.17,.23,"FF4925","Neon"),"FF4824",12,2.4)
 light(b("Step light",-.15,13,16,.2,.11,.14,soot,nil,nil,1),"77A3AC",12,.91)
end
-- Courier and his double. Pivot-defined rigid segments, procedural gait on the client.
group("Puddles",C())
for _,s in {-1,1} do
 for i=1,28 do
  b("Tail sheen",s*2.35+rand(-.28,.28),.054,7.53+i*.23,rand(.26,1.67),.012,rand(.04,.18),"FF4314","Neon",A(0,rand(-.09,.09),0),rand(.52,.88))
 end
end
light(b("Depot glow",-7,7,5,.1,.1,.1,"EEA353",nil,nil,1),"FFB95C",12,1.28)
-- Wedges and boxes are baked once. No asset uploads or runtime mesh permissions.
local function cast(world)
local src=game:GetService("HttpService"):JSONDecode([==[{"Courier":{"Spine":[[0,3.06,0],[["Shell","E89A20",[[0.49927,-0.235,0.61754],[0.94176,-0.235,0.31753],[0.94176,-0.235,-0.35953],[0.49927,-0.235,-0.65954],[-0.49927,-0.235,-0.65954],[-0.94176,-0.235,-0.35953],[-0.94176,-0.235,0.31753],[-0.49927,-0.235,0.61754],[0.54991,0.2612,0.60757],[0.91085,0.24657,0.29082],[0.86704,0.22751,-0.34575],[0.41419,0.21517,-0.59821],[-0.49591,0.2168,-0.56757],[-0.85685,0.23143,-0.25082],[-0.81304,0.25049,0.38575],[-0.36019,0.26283,0.63821],[0.36232,0.66336,0.58455],[0.78393,0.68436,0.33232],[0.80995,0.7157,-0.27705],[0.44278,0.73901,-0.56668],[-0.44432,0.74064,-0.58455],[-0.86593,0.71964,-0.33232],[-0.89195,0.6883,0.27705],[-0.52478,0.66499,0.56668],[0.52081,1.536,0.68438],[0.98237,1.536,0.37504],[0.98237,1.536,-0.32304],[0.52081,1.536,-0.63238],[-0.52081,1.536,-0.63238],[-0.98237,1.536,-0.32304],[-0.98237,1.536,0.37504],[-0.52081,1.536,0.68438],[0.54087,1.825,0.61776],[1.03794,1.825,0.32751],[1.03794,1.825,-0.32751],[0.54087,1.825,-0.61776],[-0.58087,1.825,-0.61776],[-1.07794,1.825,-0.32751],[-1.07794,1.825,0.32751],[-0.58087,1.825,0.61776],[0.36957,2.106,0.52347],[0.69711,2.106,0.28691],[0.69711,2.106,-0.24691],[0.36957,2.106,-0.48347],[-0.36957,2.106,-0.48347],[-0.69711,2.106,-0.24691],[-0.69711,2.106,0.28691],[-0.36957,2.106,0.52347]],[[1,2,10],[1,10,9],[2,3,10],[3,11,10],[3,4,12],[3,12,11],[4,5,12],[5,13,12],[5,6,14],[5,14,13],[6,7,14],[7,15,14],[7,8,16],[7,16,15],[8,1,16],[1,9,16],[9,10,17],[10,18,17],[10,11,19],[10,19,18],[11,12,19],[12,20,19],[12,13,21],[12,21,20],[13,14,21],[14,22,21],[14,15,23],[14,23,22],[15,16,23],[16,24,23],[16,9,17],[16,17,24],[17,18,26],[17,26,25],[18,19,26],[19,27,26],[19,20,28],[19,28,27],[20,21,28],[21,29,28],[21,22,30],[21,30,29],[22,23,30],[23,31,30],[23,24,32],[23,32,31],[24,17,32],[17,25,32],[25,26,33],[26,34,33],[26,27,35],[26,35,34],[27,28,35],[28,36,35],[28,29,37],[28,37,36],[29,30,37],[30,38,37],[30,31,39],[30,39,38],[31,32,39],[32,40,39],[32,25,33],[32,33,40],[33,34,42],[33,42,41],[34,35,42],[35,43,42],[35,36,44],[35,44,43],[36,37,44],[37,45,44],[37,38,46],[37,46,45],[38,39,46],[39,47,46],[39,40,48],[39,48,47],[40,33,48],[33,41,48],[1,8,7],[7,6,5],[5,4,3],[3,2,1],[1,7,5],[5,3,1],[48,41,42],[42,43,44],[44,45,46],[46,47,48],[48,42,44],[44,46,48]]],["Raised collar","FFB52E",[[0.59312,1.79929,0.6297],[0.95785,1.79143,0.26684],[0.88809,1.78156,-0.42055],[0.37633,1.77546,-0.67917],[-0.59312,1.77671,-0.6297],[-0.95785,1.78457,-0.26684],[-0.88809,1.79444,0.42055],[-0.37633,1.80054,0.67917],[0.42269,2.0405,0.70827],[0.81591,2.0654,0.38207],[0.81591,2.1006,-0.35407],[0.42269,2.1255,-0.68027],[-0.46469,2.1255,-0.68027],[-0.85791,2.1006,-0.35407],[-0.85791,2.0654,0.38207],[-0.46469,2.0405,0.70827],[0.49841,2.22636,0.59405],[0.78126,2.2928,0.25285],[0.72818,2.37634,-0.39542],[0.33349,2.42805,-0.63994],[-0.41641,2.41764,-0.59405],[-0.69926,2.3512,-0.25285],[-0.64618,2.26766,0.39542],[-0.25149,2.21595,0.63994]],[[1,2,10],[1,10,9],[2,3,10],[3,11,10],[3,4,12],[3,12,11],[4,5,12],[5,13,12],[5,6,14],[5,14,13],[6,7,14],[7,15,14],[7,8,16],[7,16,15],[8,1,16],[1,9,16],[9,10,17],[10,18,17],[10,11,19],[10,19,18],[11,12,19],[12,20,19],[12,13,21],[12,21,20],[13,14,21],[14,22,21],[14,15,23],[14,23,22],[15,16,23],[16,24,23],[16,9,17],[16,17,24],[1,8,7],[7,6,5],[5,4,3],[3,2,1],[1,7,5],[5,3,1],[24,17,18],[18,19,20],[20,21,22],[22,23,24],[24,18,20],[20,22,24]]],["Collar seam","A75419",[0.041,2.21837,0.64327],[0.031,0.043,0.79021],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Collar seam","A75419",[0.60469,2.24814,0.49215],[0.031,0.043,0.47239],[0.16948,-0.98553,0.0,0.6428,0.11054,0.75802]],["Collar seam","A75419",[0.77778,2.32,0.0],[0.031,0.043,0.69623],[1.0,0.0,0.0,0.0,0.99247,0.12251]],["Collar seam","A75419",[0.60469,2.39186,-0.49215],[0.031,0.043,0.47239],[0.16948,0.98553,0.0,-0.6428,0.11054,0.75802]],["Collar seam","A75419",[0.041,2.42163,-0.64327],[0.031,0.043,0.79021],[0.0,1.0,0.0,0.0,0.0,1.0]],["Collar seam","A75419",[-0.52269,2.39186,-0.49215],[0.031,0.043,0.47239],[-0.16948,0.98553,0.0,0.6428,0.11054,0.75802]],["Collar seam","A75419",[-0.69578,2.32,0.0],[0.031,0.043,0.69623],[-1.0,0.0,0.0,0.0,0.99247,0.12251]],["Collar seam","A75419",[-0.52269,2.24814,0.49215],[0.031,0.043,0.47239],[-0.16948,-0.98553,0.0,-0.6428,0.11054,0.75802]],["Lower seam","A75419",[0.0,-0.177,0.62793],[0.031,0.089,1.02057],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Lower seam","A75419",[0.72991,-0.177,0.47548],[0.031,0.089,0.55112],[0.0,-1.0,0.0,0.56242,0.0,0.82685]],["Lower seam","A75419",[0.95404,-0.177,-0.021],[0.031,0.089,0.69707],[-1.0,0.0,0.0,0.0,-1.0,0.0]],["Lower seam","A75419",[0.72991,-0.177,-0.51748],[0.031,0.089,0.55112],[0.0,1.0,0.0,-0.56242,0.0,0.82685]],["Lower seam","A75419",[0.0,-0.177,-0.66993],[0.031,0.089,1.02057],[0.0,1.0,0.0,0.0,0.0,1.0]],["Lower seam","A75419",[-0.72991,-0.177,-0.51748],[0.031,0.089,0.55112],[0.0,1.0,0.0,0.56242,0.0,0.82685]],["Lower seam","A75419",[-0.95404,-0.177,-0.021],[0.031,0.089,0.69707],[-1.0,0.0,0.0,0.0,1.0,0.0]],["Lower seam","A75419",[-0.72991,-0.177,0.47548],[0.031,0.089,0.55112],[0.0,-1.0,0.0,-0.56242,0.0,0.82685]],["Waterproof zip","090E14",[0.0,0.089,0.638],[0.061,0.061,0.60312],[-1.0,0.0,0.0,0.0,0.0202,0.9998]],["Waterproof zip","090E14",[0.0,0.6375,0.627],[0.061,0.061,0.5121],[-1.0,0.0,0.0,0.0,0.01988,0.9998]],["Waterproof zip","090E14",[0.006,1.2725,0.66],[0.061,0.061,0.77985],[-0.99988,0.01564,0.0,-0.00154,-0.09858,0.99513]],["Waterproof zip","090E14",[0.0275,1.898,0.701],[0.061,0.061,0.49403],[-0.99796,0.06392,0.0,-0.00079,-0.01234,0.99992]],["Snap","96A6A1m",[-0.087,0.041,0.634],[0.036,0.039,0.037],[1.0,0.0,0.0,0.0,1.0,0.0]],["Snap","96A6A1m",[-0.087,0.425,0.634],[0.036,0.039,0.037],[1.0,0.0,0.0,0.0,1.0,0.0]],["Snap","96A6A1m",[-0.087,0.809,0.634],[0.036,0.039,0.037],[1.0,0.0,0.0,0.0,1.0,0.0]],["Snap","96A6A1m",[-0.087,1.193,0.673],[0.036,0.039,0.037],[1.0,0.0,0.0,0.0,1.0,0.0]],["Snap","96A6A1m",[-0.087,1.577,0.673],[0.036,0.039,0.037],[1.0,0.0,0.0,0.0,1.0,0.0]],["Zip tag","96A6A1m",[0.044,1.76,0.731],[0.064,0.221,0.044],[0.99027,0.13917,0.0,-0.13915,0.99012,0.01745]],["Shoulder harness","121C23f",[-0.9245,0.435,-0.028],[0.191,0.081,0.6216],[-0.99944,-0.03331,-0.0,0.02806,-0.84185,0.53899]],["Shoulder harness","121C23f",[-0.811,0.7195,0.3985],[0.191,0.081,0.4858],[-0.70859,0.70562,0.0,-0.49874,-0.50083,0.70741]],["Shoulder harness","121C23f",[-0.698,1.105,0.592],[0.191,0.081,0.54348],[-0.99975,-0.02255,0.0,0.00211,-0.09352,0.99561]],["Shoulder harness","121C23f",[-0.7605,1.625,0.5875],[0.191,0.081,0.53275],[-0.97614,-0.21713,0.0,-0.02446,0.10996,0.99363]],["Shoulder harness","121C23f",[-0.767,1.9935,0.4035],[0.191,0.081,0.40639],[-0.91643,0.40019,0.0,0.31117,0.71259,0.6288]],["Shoulder harness","121C23f",[-0.704,2.113,-0.0105],[0.191,0.081,0.52875],[-0.35898,0.93335,0.0,0.932,0.35846,0.0536]],["Shoulder harness","121C23f",[-0.6345,1.9645,-0.55],[0.191,0.081,0.65755],[0.93845,0.34542,0.0,0.29826,-0.81032,0.50441]],["Buckle","96A6A1m",[-0.807,1.176,0.677],[0.028,0.197,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[-0.706,1.0915,0.677],[0.229,0.028,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[-0.605,1.176,0.677],[0.028,0.197,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[-0.706,1.2605,0.677],[0.229,0.028,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tongue","96A6A1m",[-0.706,1.164,0.677],[0.209,0.027,0.05],[1.0,0.0,0.0,0.0,1.0,0.0]],["Reflective piping","FFE1A0",[-0.8365,1.7735,0.585],[0.03,0.03,0.21384],[-0.97161,-0.23661,0.0,-0.05776,0.23716,0.96975]],["Slanted pocket","A75419",[-0.627,0.3695,0.571],[0.094,0.094,0.55969],[-0.73977,-0.67286,0.0,-0.21016,0.23106,0.94997]],["Zip teeth","121C23f",[-0.631,0.3935,0.596],[0.031,0.031,0.56299],[-0.75387,-0.65702,0.0,-0.20399,0.23406,0.95058]],["Crease","A75419",[[-0.928,0.789,0.119],[-0.836,0.664,0.499],[-0.51,0.69,0.604]],[[1,2,3]]],["Fold","FFB52E",[[-0.22,0.849,0.639],[-0.91,1.315,0.443],[-0.708,1.041,0.549]],[[1,3,2]]],["Shoulder harness","121C23f",[0.9245,0.435,-0.028],[0.191,0.081,0.6216],[-0.99944,0.03331,0.0,-0.02806,-0.84185,0.53899]],["Shoulder harness","121C23f",[0.811,0.7195,0.3985],[0.191,0.081,0.4858],[-0.70859,-0.70562,0.0,0.49874,-0.50083,0.70741]],["Shoulder harness","121C23f",[0.698,1.105,0.592],[0.191,0.081,0.54348],[-0.99975,0.02255,0.0,-0.00211,-0.09352,0.99561]],["Shoulder harness","121C23f",[0.7605,1.625,0.5875],[0.191,0.081,0.53275],[-0.97614,0.21713,0.0,0.02446,0.10996,0.99363]],["Shoulder harness","121C23f",[0.767,1.9935,0.4035],[0.191,0.081,0.40639],[-0.91643,-0.40019,0.0,-0.31117,0.71259,0.6288]],["Shoulder harness","121C23f",[0.704,2.113,-0.0105],[0.191,0.081,0.52875],[-0.35898,-0.93335,-0.0,-0.932,0.35846,0.0536]],["Shoulder harness","121C23f",[0.6345,1.9645,-0.55],[0.191,0.081,0.65755],[0.93845,-0.34542,0.0,-0.29826,-0.81032,0.50441]],["Buckle","96A6A1m",[0.605,1.176,0.677],[0.028,0.197,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[0.706,1.0915,0.677],[0.229,0.028,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[0.807,1.176,0.677],[0.028,0.197,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[0.706,1.2605,0.677],[0.229,0.028,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tongue","96A6A1m",[0.706,1.164,0.677],[0.209,0.027,0.05],[1.0,0.0,0.0,0.0,1.0,0.0]],["Reflective piping","FFE1A0",[0.8365,1.7735,0.585],[0.03,0.03,0.21384],[-0.97161,0.23661,0.0,0.05776,0.23716,0.96975]],["Slanted pocket","A75419",[0.627,0.3695,0.571],[0.094,0.094,0.55969],[-0.73977,0.67286,0.0,0.21016,0.23106,0.94997]],["Zip teeth","121C23f",[0.631,0.3935,0.596],[0.031,0.031,0.56299],[-0.75387,0.65702,0.0,0.20399,0.23406,0.95058]],["Crease","A75419",[[0.928,0.789,0.119],[0.836,0.664,0.499],[0.51,0.69,0.604]],[[1,3,2]]],["Fold","FFB52E",[[0.22,0.849,0.639],[0.91,1.315,0.443],[0.708,1.041,0.549]],[[1,2,3]]],["Service badge","121C23f",[-0.357,1.402,0.708],[0.451,0.246,0.05],[0.99619,0.0,0.08716,0.0,1.0,0.0]],["Dispatch","FFB52E",[-0.41976,1.36312,0.747],[0.04175,0.04174,0.13803],[-0.66473,0.74708,0.0,0.0,0.0,1.0]],["Dispatch","FFB52E",[-0.41976,1.44888,0.747],[0.04175,0.04174,0.13803],[0.66473,0.74708,0.0,0.0,0.0,1.0]],["Dispatch","FFB52E",[-0.28541,1.36312,0.747],[0.04175,0.04174,0.13803],[-0.66473,0.74708,0.0,0.0,0.0,1.0]],["Dispatch","FFB52E",[-0.28541,1.44888,0.747],[0.04175,0.04174,0.13803],[0.66473,0.74708,0.0,0.0,0.0,1.0]],["Speed line","FFB52E",[-0.5412,1.33997,0.747],[0.09639,0.03491,0.03567],[1.0,0.0,0.0,0.0,1.0,0.0]],["Speed line","FFB52E",[-0.5412,1.47203,0.747],[0.09639,0.03491,0.03567],[1.0,0.0,0.0,0.0,1.0,0.0]]]],"Hood":[[0,5.19,0.04],[["Storm hood","E89A20",[[-0.044,1.09,-0.684],[0.2846,1.0328,-0.68675],[0.4542,0.8612,-0.695],[0.486,0.5596,-0.7095],[0.4224,0.206,-0.7265],[0.221,0.076,-0.73275],[-0.044,0.05,-0.734],[-0.3302,0.0864,-0.73225],[-0.5263,0.2528,-0.72425],[-0.574,0.5856,-0.70825],[-0.521,0.8872,-0.69375],[-0.3408,1.0432,-0.68625],[0.012,1.414,-0.31],[0.50056,1.34216,-0.3122],[0.75272,1.08814,-0.3188],[0.8,0.62912,-0.3304],[0.70544,0.0862,-0.344],[0.406,-0.1218,-0.349],[0.012,-0.174,-0.35],[-0.41352,-0.13192,-0.3486],[-0.70508,0.11291,-0.3422],[-0.776,0.61882,-0.3294],[-0.6972,1.08184,-0.3178],[-0.42928,1.32854,-0.3118],[0.012,1.513,0.458],[0.5235,1.39327,0.4437],[0.7875,1.09568,0.4008],[0.837,0.59274,0.3254],[0.738,0.0107,0.237],[0.4245,-0.18985,0.2045],[0.012,-0.213,0.198],[-0.4335,-0.13099,0.2071],[-0.73875,0.15997,0.2487],[-0.813,0.71589,0.3319],[-0.7305,1.21243,0.4073],[-0.45,1.45773,0.4463],[-0.033,1.449,1.085],[0.41588,1.34576,1.05618],[0.64756,1.07608,0.96972],[0.691,0.61516,0.81776],[0.60412,0.07972,0.6396],[0.329,-0.1084,0.5741],[-0.033,-0.135,0.561],[-0.42396,-0.06552,0.57934],[-0.69184,0.19754,0.66318],[-0.757,0.70676,0.83086],[-0.6846,1.16352,0.98282],[-0.43844,1.39228,1.06142]],[[1,14,2],[1,13,14],[2,14,3],[3,14,15],[3,16,4],[3,15,16],[4,16,5],[5,16,17],[5,18,6],[5,17,18],[6,18,7],[7,18,19],[7,20,8],[7,19,20],[8,20,9],[9,20,21],[9,22,10],[9,21,22],[10,22,11],[11,22,23],[11,24,12],[11,23,24],[12,24,1],[1,24,13],[13,25,14],[14,25,26],[14,27,15],[14,26,27],[15,27,16],[16,27,28],[16,29,17],[16,28,29],[17,29,18],[18,29,30],[18,31,19],[18,30,31],[19,31,20],[20,31,32],[20,33,21],[20,32,33],[21,33,22],[22,33,34],[22,35,23],[22,34,35],[23,35,24],[24,35,36],[24,25,13],[24,36,25],[25,38,26],[25,37,38],[26,38,27],[27,38,39],[27,40,28],[27,39,40],[28,40,29],[29,40,41],[29,42,30],[29,41,42],[30,42,31],[31,42,43],[31,44,32],[31,43,44],[32,44,33],[33,44,45],[33,46,34],[33,45,46],[34,46,35],[35,46,47],[35,48,36],[35,47,48],[36,48,25],[25,48,37],[11,12,1],[1,2,3],[3,4,5],[5,6,7],[7,8,9],[9,10,11],[11,1,3],[3,5,7],[7,9,11],[3,7,11]]],["Bound edge","FFB52E",[[-0.033,1.449,1.085],[0.41588,1.34576,1.05618],[0.64756,1.07608,0.96972],[0.691,0.61516,0.81776],[0.60412,0.07972,0.6396],[0.329,-0.1084,0.5741],[-0.033,-0.135,0.561],[-0.42396,-0.06552,0.57934],[-0.69184,0.19754,0.66318],[-0.757,0.70676,0.83086],[-0.6846,1.16352,0.98282],[-0.43844,1.39228,1.06142],[-0.028,1.314,1.05],[0.34524,1.22148,1.0236],[0.53788,0.99012,0.9444],[0.574,0.59856,0.8052],[0.50176,0.1452,0.642],[0.273,-0.0114,0.582],[-0.028,-0.03,0.57],[-0.35308,0.03324,0.5868],[-0.57582,0.25938,0.6636],[-0.63,0.69216,0.8172],[-0.5698,1.07892,0.9564],[-0.36512,1.27032,1.0284]],[[1,14,2],[1,13,14],[2,14,3],[3,14,15],[3,16,4],[3,15,16],[4,16,5],[5,16,17],[5,18,6],[5,17,18],[6,18,7],[7,18,19],[7,20,8],[7,19,20],[8,20,9],[9,20,21],[9,22,10],[9,21,22],[10,22,11],[11,22,23],[11,24,12],[11,23,24],[12,24,1],[1,24,13]]],["Lining","693815",[[-0.028,1.314,1.05],[0.34524,1.22148,1.0236],[0.53788,0.99012,0.9444],[0.574,0.59856,0.8052],[0.50176,0.1452,0.642],[0.273,-0.0114,0.582],[-0.028,-0.03,0.57],[-0.35308,0.03324,0.5868],[-0.57582,0.25938,0.6636],[-0.63,0.69216,0.8172],[-0.5698,1.07892,0.9564],[-0.36512,1.27032,1.0284],[0.0,1.253,0.55],[0.34968,1.18337,0.539],[0.53016,0.97448,0.506],[0.564,0.60734,0.448],[0.49632,0.1769,0.38],[0.282,0.01865,0.355],[0.0,-0.013,0.35],[-0.30456,0.03131,0.357],[-0.51324,0.23387,0.389],[-0.564,0.63899,0.453],[-0.5076,1.00613,0.511],[-0.31584,1.19603,0.541]],[[1,2,14],[1,14,13],[2,3,14],[3,15,14],[3,4,16],[3,16,15],[4,5,16],[5,17,16],[5,6,18],[5,18,17],[6,7,18],[7,19,18],[7,8,20],[7,20,19],[8,9,20],[9,21,20],[9,10,22],[9,22,21],[10,11,22],[11,23,22],[11,12,24],[11,24,23],[12,1,24],[1,13,24],[24,13,14],[14,15,16],[16,17,18],[18,19,20],[20,21,22],[22,23,24],[24,14,16],[16,18,20],[20,22,24],[16,20,24]]],["Hood welt","A75419",[0.643,0.59436,-0.51995],[0.024,0.024,0.50614],[-0.21617,0.97636,0.0,-0.74454,-0.16484,0.64691]],["Hood welt","A75419",[0.8185,0.61093,-0.0025],[0.024,0.024,0.66685],[0.70111,0.71305,0.0,-0.71083,0.69892,0.07888]],["Hood welt","A75419",[0.764,0.60395,0.57158],[0.024,0.024,0.52304],[-0.15178,-0.98841,0.0,0.94673,-0.14538,0.28735]],["Hood welt","A75419",[-0.675,0.60221,-0.51882],[0.024,0.024,0.43962],[-0.16227,-0.98675,0.0,0.86811,-0.14277,0.47539]],["Hood welt","A75419",[-0.7945,0.66736,0.00125],[0.024,0.024,0.67841],[-0.93442,-0.35617,0.0,0.35186,-0.9231,0.15519]],["Hood welt","A75419",[-0.785,0.71132,0.58138],[0.024,0.024,0.51118],[0.16091,0.98697,0.0,-0.98065,0.15988,0.11299]],["Crown stitch","D38214",[-0.022,0.8315,-0.706],[0.022,0.022,0.52973],[-0.9964,-0.0848,0.0,0.00717,-0.08419,0.99642]],["Crown stitch","D38214",[-0.016,1.252,-0.497],[0.022,0.022,0.50698],[-0.98539,0.17032,0.0,-0.12791,-0.74005,0.66027]],["Crown stitch","D38214",[0.012,1.4635,0.074],[0.022,0.022,0.78335],[-1.0,0.0,0.0,0.0,-0.99179,0.12785]],["Crown stitch","D38214",[-0.0105,1.481,0.7715],[0.022,0.022,0.64086],[0.81803,-0.57517,0.0,0.57075,0.81174,0.12382]],["Toggle","121C23f",[-0.527,0.4085,0.7505],[0.061,0.061,0.13718],[0.97838,0.20681,0.0,0.04034,-0.19082,0.9808]],["Drawstring","FFE1A0",[-0.472,0.2785,0.751],[0.03,0.03,0.26904],[0.92901,0.37006,0.0,-0.02562,0.06431,0.9976]],["Drawstring","FFE1A0",[-0.4195,-0.029,0.742],[0.03,0.03,0.38484],[0.99971,0.02406,0.0,0.0023,-0.09576,0.9954]],["Ferrule","96A6A1m",[-0.415,-0.202,0.726],[0.059,0.131,0.055],[1.0,0.0,0.0,0.0,1.0,0.0]],["Toggle","121C23f",[0.527,0.4085,0.7505],[0.061,0.061,0.13718],[0.97838,-0.20681,0.0,-0.04034,-0.19082,0.9808]],["Drawstring","FFE1A0",[0.472,0.2785,0.751],[0.03,0.03,0.26904],[0.92901,-0.37006,0.0,0.02562,0.06431,0.9976]],["Drawstring","FFE1A0",[0.4195,0.027,0.742],[0.03,0.03,0.27361],[0.99941,-0.03433,0.0,-0.00467,-0.13597,0.9907]],["Ferrule","96A6A1m",[0.415,-0.09,0.726],[0.059,0.131,0.055],[1.0,0.0,0.0,0.0,1.0,0.0]],["Face","975B3F",[[0.16526,0.16,0.65635],[0.31171,0.16,0.59511],[0.31171,0.16,0.45689],[0.16526,0.16,0.39565],[-0.16526,0.16,0.39565],[-0.31171,0.16,0.45689],[-0.31171,0.16,0.59511],[-0.16526,0.16,0.65635],[0.2594,0.54,0.73214],[0.4893,0.54,0.63717],[0.4893,0.54,0.42283],[0.2594,0.54,0.32786],[-0.2594,0.54,0.32786],[-0.4893,0.54,0.42283],[-0.4893,0.54,0.63717],[-0.2594,0.54,0.73214],[0.23737,1.0,0.70425],[0.44774,1.0,0.62614],[0.44774,1.0,0.44986],[0.23737,1.0,0.37175],[-0.23737,1.0,0.37175],[-0.44774,1.0,0.44986],[-0.44774,1.0,0.62614],[-0.23737,1.0,0.70425]],[[1,2,10],[1,10,9],[2,3,10],[3,11,10],[3,4,12],[3,12,11],[4,5,12],[5,13,12],[5,6,14],[5,14,13],[6,7,14],[7,15,14],[7,8,16],[7,16,15],[8,1,16],[1,9,16],[9,10,17],[10,18,17],[10,11,19],[10,19,18],[11,12,19],[12,20,19],[12,13,21],[12,21,20],[13,14,21],[14,22,21],[14,15,23],[14,23,22],[15,16,23],[16,24,23],[16,9,17],[16,17,24],[1,8,7],[7,6,5],[5,4,3],[3,2,1],[1,7,5],[5,3,1],[24,17,18],[18,19,20],[20,21,22],[22,23,24],[24,18,20],[20,22,24]]],["Cap","121C23f",[[0.28444,0.874,0.85644],[0.53653,0.874,0.70776],[0.53653,0.874,0.37224],[0.28444,0.874,0.22356],[-0.28444,0.874,0.22356],[-0.53653,0.874,0.37224],[-0.53653,0.874,0.70776],[-0.28444,0.874,0.85644],[0.22235,1.2,0.72344],[0.4194,1.2,0.56677],[0.4194,1.2,0.21323],[0.22235,1.2,0.05656],[-0.22235,1.2,0.05656],[-0.4194,1.2,0.21323],[-0.4194,1.2,0.56677],[-0.22235,1.2,0.72344]],[[1,2,10],[1,10,9],[2,3,10],[3,11,10],[3,4,12],[3,12,11],[4,5,12],[5,13,12],[5,6,14],[5,14,13],[6,7,14],[7,15,14],[7,8,16],[7,16,15],[8,1,16],[1,9,16],[1,8,7],[7,6,5],[5,4,3],[3,2,1],[1,7,5],[5,3,1],[16,9,10],[10,11,12],[12,13,14],[14,15,16],[16,10,12],[12,14,16]]],["Visor","263138f",[[0.4975,0.9425,0.533],[0.5385,0.9015,0.533],[0.5385,0.8925,0.533],[0.4975,0.8515,0.533],[-0.4975,0.8515,0.533],[-0.5385,0.8925,0.533],[-0.5385,0.9015,0.533],[-0.4975,0.9425,0.533],[0.4975,0.9425,1.073],[0.5385,0.9015,1.073],[0.5385,0.8925,1.073],[0.4975,0.8515,1.073],[-0.4975,0.8515,1.073],[-0.5385,0.8925,1.073],[-0.5385,0.9015,1.073],[-0.4975,0.9425,1.073]],[[1,10,2],[1,9,10],[2,10,3],[3,10,11],[3,12,4],[3,11,12],[4,12,5],[5,12,13],[5,14,6],[5,13,14],[6,14,7],[7,14,15],[7,16,8],[7,15,16],[8,16,1],[1,16,9],[7,8,1],[1,2,3],[3,4,5],[5,6,7],[7,1,3],[3,5,7],[10,9,16],[16,15,14],[14,13,12],[12,11,10],[10,16,14],[14,12,10]]],["Brow","32231D",[-0.232,0.791,0.756],[0.232,0.052,0.059],[0.98289,-0.13814,0.12187,0.13917,0.99027,0.0]],["Eye shadow","382524",[-0.204,0.697,0.751],[0.146,0.063,0.05],[1.0,0.0,0.0,0.0,1.0,0.0]],["Catchlight","DAB588",[-0.184,0.7,0.783],[0.031,0.029,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Brow","32231D",[0.232,0.791,0.756],[0.232,0.052,0.059],[0.98289,0.13814,-0.12187,-0.13917,0.99027,0.0]],["Eye shadow","382524",[0.204,0.697,0.751],[0.146,0.063,0.05],[1.0,0.0,0.0,0.0,1.0,0.0]],["Catchlight","DAB588",[0.184,0.7,0.783],[0.031,0.029,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Bridge","B67855",[[-0.064,0.509,0.799],[0.078,0.505,0.811],[0.0,0.788,0.747]],[[1,2,3]]],["Buff","263138f",[[0.24288,0.053,0.71886],[0.45813,0.053,0.62966],[0.45813,0.053,0.42834],[0.24288,0.053,0.33914],[-0.24288,0.053,0.33914],[-0.45813,0.053,0.42834],[-0.45813,0.053,0.62966],[-0.24288,0.053,0.71886],[0.28745,0.374,0.81953],[0.54219,0.374,0.71967],[0.54219,0.374,0.49433],[0.28745,0.374,0.39447],[-0.28745,0.374,0.39447],[-0.54219,0.374,0.49433],[-0.54219,0.374,0.71967],[-0.28745,0.374,0.81953],[0.27943,0.571,0.8147],[0.52708,0.571,0.71617],[0.52708,0.571,0.49383],[0.27943,0.571,0.3953],[-0.27943,0.571,0.3953],[-0.52708,0.571,0.49383],[-0.52708,0.571,0.71617],[-0.27943,0.571,0.8147]],[[1,2,10],[1,10,9],[2,3,10],[3,11,10],[3,4,12],[3,12,11],[4,5,12],[5,13,12],[5,6,14],[5,14,13],[6,7,14],[7,15,14],[7,8,16],[7,16,15],[8,1,16],[1,9,16],[9,10,17],[10,18,17],[10,11,19],[10,19,18],[11,12,19],[12,20,19],[12,13,21],[12,21,20],[13,14,21],[14,22,21],[14,15,23],[14,23,22],[15,16,23],[16,24,23],[16,9,17],[16,17,24],[1,8,7],[7,6,5],[5,4,3],[3,2,1],[1,7,5],[5,3,1],[24,17,18],[18,19,20],[20,21,22],[22,23,24],[24,18,20],[20,22,24]]],["Scarf seam","435056f",[-0.305,0.3915,0.8045],[0.025,0.025,0.40784],[-0.15453,0.98799,0.0,-0.1412,-0.02208,0.98973]],["Scarf seam","435056f",[0.02,0.425,0.83],[0.025,0.025,0.26914],[-0.02307,0.99973,0.0,0.02306,0.00053,0.99973]],["Scarf seam","435056f",[0.345,0.47,0.7775],[0.025,0.025,0.42004],[-0.21056,0.97758,0.0,0.23545,0.05071,0.97056]]]],"Pack":[[0,4.87,-0.66],[["Messenger bag","121C23f",[[0.725,0.207,-0.846],[0.906,0.026,-0.846],[0.906,-1.738,-0.846],[0.725,-1.919,-0.846],[-0.725,-1.919,-0.846],[-0.906,-1.738,-0.846],[-0.906,0.026,-0.846],[-0.725,0.207,-0.846],[0.725,0.207,0.072],[0.906,0.026,0.072],[0.906,-1.738,0.072],[0.725,-1.919,0.072],[-0.725,-1.919,0.072],[-0.906,-1.738,0.072],[-0.906,0.026,0.072],[-0.725,0.207,0.072]],[[1,10,2],[1,9,10],[2,10,3],[3,10,11],[3,12,4],[3,11,12],[4,12,5],[5,12,13],[5,14,6],[5,13,14],[6,14,7],[7,14,15],[7,16,8],[7,15,16],[8,16,1],[1,16,9],[7,8,1],[1,2,3],[3,4,5],[5,6,7],[7,1,3],[3,5,7],[10,9,16],[16,15,14],[14,13,12],[12,11,10],[10,16,14],[14,12,10]]],["Cargo pocket","263138f",[[0.658,-0.4865,-1.0825],[0.788,-0.6165,-1.0825],[0.788,-1.6435,-1.0825],[0.658,-1.7735,-1.0825],[-0.658,-1.7735,-1.0825],[-0.788,-1.6435,-1.0825],[-0.788,-0.6165,-1.0825],[-0.658,-0.4865,-1.0825],[0.658,-0.4865,-0.7315],[0.788,-0.6165,-0.7315],[0.788,-1.6435,-0.7315],[0.658,-1.7735,-0.7315],[-0.658,-1.7735,-0.7315],[-0.788,-1.6435,-0.7315],[-0.788,-0.6165,-0.7315],[-0.658,-0.4865,-0.7315]],[[1,10,2],[1,9,10],[2,10,3],[3,10,11],[3,12,4],[3,11,12],[4,12,5],[5,12,13],[5,14,6],[5,13,14],[6,14,7],[7,14,15],[7,16,8],[7,15,16],[8,16,1],[1,16,9],[7,8,1],[1,2,3],[3,4,5],[5,6,7],[7,1,3],[3,5,7],[10,9,16],[16,15,14],[14,13,12],[12,11,10],[10,16,14],[14,12,10]]],["Rain flap","344148f",[[0.874,-0.831,-0.891],[0.874,-0.831,-1.147],[-0.874,-0.831,-1.147],[-0.874,-0.831,-0.891],[0.936,-0.55,-0.827],[0.936,-0.55,-1.135],[-0.936,-0.55,-1.135],[-0.936,-0.55,-0.827],[0.869,0.122,-0.638],[0.869,0.122,-0.986],[-0.869,0.122,-0.986],[-0.869,0.122,-0.638]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Binding","121C23f",[0.0,-0.805,-1.155],[0.052,0.052,1.753],[0.0,1.0,0.0,0.0,0.0,1.0]],["Webbing","121C23f",[-0.581,-1.7605,-0.999],[0.148,0.05,0.29389],[-1.0,0.0,0.0,0.0,0.77223,0.63534]],["Webbing","121C23f",[-0.581,-1.243,-1.1195],[0.148,0.05,0.86326],[-1.0,0.0,0.0,0.0,0.02458,0.9997]],["Webbing","121C23f",[-0.581,-0.588,-1.1485],[0.148,0.05,0.4665],[-1.0,0.0,0.0,0.0,0.08087,0.99672]],["Webbing","121C23f",[-0.581,-0.137,-1.0905],[0.148,0.05,0.48051],[-1.0,0.0,0.0,0.0,-0.32449,0.94589]],["Webbing","121C23f",[-0.581,0.133,-0.8025],[0.148,0.05,0.44232],[-1.0,0.0,0.0,0.0,-0.97619,0.21693]],["Webbing","121C23f",[-0.581,0.1555,-0.309],[0.148,0.05,0.57512],[1.0,0.0,0.0,0.0,0.99625,0.08655]],["Buckle","96A6A1m",[-0.673,-1.008,-1.171],[0.028,0.218,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[-0.581,-1.103,-1.171],[0.211,0.028,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[-0.489,-1.008,-1.171],[0.028,0.218,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[-0.581,-0.913,-1.171],[0.211,0.028,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tongue","96A6A1m",[-0.581,-1.02,-1.171],[0.191,0.027,0.05],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tail","121C23f",[-0.581,-1.281,-1.145],[0.134,0.358,0.053],[0.99452,0.10453,0.0,-0.10396,0.98907,0.10453]],["Reflector","D1B778",[-0.581,-1.429,-1.181],[0.133,0.059,0.02],[1.0,0.0,0.0,0.0,1.0,0.0]],["Side pocket","263138f",[-0.92,-1.378,-0.481],[0.221,0.865,0.62],[1.0,0.0,0.0,0.0,1.0,0.0]],["Elastic","435056f",[-0.929,-1.017,-0.481],[0.231,0.127,0.65],[1.0,0.0,0.0,0.0,1.0,0.0]],["Seam","435056f",[-0.767,-1.2315,-1.092],[0.03,0.03,0.828],[-1.0,0.00244,0.0,0.0,0.0,1.0]],["Webbing","121C23f",[0.581,-1.7605,-0.999],[0.148,0.05,0.29389],[-1.0,0.0,0.0,0.0,0.77223,0.63534]],["Webbing","121C23f",[0.581,-1.243,-1.1195],[0.148,0.05,0.86326],[-1.0,0.0,0.0,0.0,0.02458,0.9997]],["Webbing","121C23f",[0.581,-0.588,-1.1485],[0.148,0.05,0.4665],[-1.0,0.0,0.0,0.0,0.08087,0.99672]],["Webbing","121C23f",[0.581,-0.137,-1.0905],[0.148,0.05,0.48051],[-1.0,0.0,0.0,0.0,-0.32449,0.94589]],["Webbing","121C23f",[0.581,0.133,-0.8025],[0.148,0.05,0.44232],[-1.0,0.0,0.0,0.0,-0.97619,0.21693]],["Webbing","121C23f",[0.581,0.1555,-0.309],[0.148,0.05,0.57512],[1.0,0.0,0.0,0.0,0.99625,0.08655]],["Buckle","96A6A1m",[0.489,-1.008,-1.171],[0.028,0.218,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[0.581,-1.103,-1.171],[0.211,0.028,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[0.673,-1.008,-1.171],[0.028,0.218,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Buckle","96A6A1m",[0.581,-0.913,-1.171],[0.211,0.028,0.045],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tongue","96A6A1m",[0.581,-1.02,-1.171],[0.191,0.027,0.05],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tail","121C23f",[0.581,-1.281,-1.145],[0.134,0.358,0.053],[0.99452,-0.10453,0.0,0.10396,0.98907,0.10453]],["Reflector","D1B778",[0.581,-1.429,-1.181],[0.133,0.059,0.02],[1.0,0.0,0.0,0.0,1.0,0.0]],["Side pocket","263138f",[0.92,-1.378,-0.481],[0.221,0.865,0.62],[1.0,0.0,0.0,0.0,1.0,0.0]],["Elastic","435056f",[0.929,-1.017,-0.481],[0.231,0.127,0.65],[1.0,0.0,0.0,0.0,1.0,0.0]],["Seam","435056f",[0.767,-1.2315,-1.092],[0.03,0.03,0.828],[-1.0,-0.00244,0.0,0.0,0.0,1.0]],["Handle","263138f",[-0.214,0.2335,-0.586],[0.086,0.086,0.29242],[-0.96862,0.24855,0.0,-0.0649,-0.25291,0.96531]],["Handle","263138f",[0.0,0.366,-0.549],[0.086,0.086,0.369],[0.0,1.0,0.0,0.0,0.0,1.0]],["Handle","263138f",[0.214,0.2335,-0.586],[0.086,0.086,0.29242],[0.96862,0.24855,0.0,0.0649,-0.25291,0.96531]],["Patch","121C23f",[0.0,-0.429,-1.112],[0.859,0.464,0.071],[1.0,0.0,0.0,0.0,0.97437,-0.22495]],["Dispatch","FFB52E",[-0.12555,-0.49727,-1.159],[0.07425,0.07425,0.23849],[-0.66473,-0.74708,0.0,0.0,0.0,1.0]],["Dispatch","FFB52E",[-0.12555,-0.34473,-1.159],[0.07425,0.07425,0.23849],[0.66473,-0.74708,0.0,0.0,0.0,1.0]],["Dispatch","FFB52E",[0.1134,-0.49727,-1.159],[0.07425,0.07425,0.23849],[-0.66473,-0.74708,0.0,0.0,0.0,1.0]],["Dispatch","FFB52E",[0.1134,-0.34473,-1.159],[0.07425,0.07425,0.23849],[0.66473,-0.74708,0.0,0.0,0.0,1.0]],["Speed line","FFB52E",[0.3294,-0.53845,-1.159],[0.17145,0.0621,0.06345],[1.0,0.0,0.0,0.0,1.0,0.0]],["Speed line","FFB52E",[0.3294,-0.30355,-1.159],[0.17145,0.0621,0.06345],[1.0,0.0,0.0,0.0,1.0,0.0]],["Pocket zip","121C23f",[0.0,-1.306,-1.099],[0.807,0.045,0.03],[1.0,0.0,0.0,0.0,1.0,0.0]],["Zip tab","96A6A1m",[0.341,-1.395,-1.126],[0.058,0.171,0.033],[0.96971,-0.24177,-0.0349,0.24369,0.96734,0.06971]],["Bartack","9C7746",[-0.29,-1.575,-1.106],[0.052,0.085,0.023],[0.94552,-0.32557,0.0,0.32557,0.94552,0.0]],["Bartack","9C7746",[-0.19,-1.575,-1.106],[0.052,0.085,0.023],[0.94552,-0.32557,0.0,0.32557,0.94552,0.0]],["Bartack","9C7746",[-0.09,-1.575,-1.106],[0.052,0.085,0.023],[0.94552,-0.32557,0.0,0.32557,0.94552,0.0]],["Bartack","9C7746",[0.01,-1.575,-1.106],[0.052,0.085,0.023],[0.94552,-0.32557,0.0,0.32557,0.94552,0.0]],["Thermos","96A6A1m",[0.93,-0.886,-0.477],[0.237,0.319,0.433],[1.0,0.0,0.0,0.0,1.0,0.0]],["Stopper","121C23f",[0.93,-0.681,-0.477],[0.215,0.12,0.325],[1.0,0.0,0.0,0.0,1.0,0.0]]]],"Case":[[1.49,3.012,0.107],[["Kraft","B78251",[0.0,0.0,0.0],[1.24,1.22,1.52],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tape","D7AA76",[0.045,0.0,0.0],[0.262,1.242,1.54],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tape seam","986338",[0.02,0.622,0.0],[0.015,0.01,1.538],[1.0,0.0,0.0,0.0,1.0,0.0]],["Overwrap","A96F3A",[0.0,0.007,0.28],[1.259,1.237,0.125],[1.0,0.0,0.0,0.0,1.0,0.0]],["Postage","F0D8AD",[-0.229,0.633,0.28],[0.385,0.017,0.683],[1.0,0.0,0.0,0.0,1.0,0.0]],["Waybill","F0D8AD",[0.374,0.109,-0.771],[0.397,0.449,0.018],[0.99756,-0.06976,0.0,0.06976,0.99756,0.0]],["Barcode","121C23f",[0.2242,0.144,-0.787],[0.01725,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Barcode","121C23f",[0.26215,0.144,-0.787],[0.03795,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Barcode","121C23f",[0.3001,0.144,-0.787],[0.01932,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Barcode","121C23f",[0.33805,0.144,-0.787],[0.02139,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Barcode","121C23f",[0.376,0.144,-0.787],[0.0345,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Barcode","121C23f",[0.41395,0.144,-0.787],[0.01242,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Barcode","121C23f",[0.4519,0.144,-0.787],[0.03174,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Barcode","121C23f",[0.48985,0.144,-0.787],[0.01794,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Barcode","121C23f",[0.5278,0.144,-0.787],[0.03795,0.104,0.012],[1.0,0.0,0.0,0.0,1.0,0.0]],["Fragile","AD4132",[0.36,0.03,-0.787],[0.249,0.037,0.017],[1.0,0.0,0.0,0.0,1.0,0.0]],["This side up","553D28",[-0.503,-0.317,-0.774],[0.028,0.174,0.022],[1.0,0.0,0.0,0.0,1.0,0.0]],["Arrow","553D28",[[-0.556,-0.248,-0.788],[-0.45,-0.248,-0.788],[-0.503,-0.144,-0.788]],[[1,3,2]]],["This side up","553D28",[-0.357,-0.317,-0.774],[0.028,0.174,0.022],[1.0,0.0,0.0,0.0,1.0,0.0]],["Arrow","553D28",[[-0.41,-0.248,-0.788],[-0.304,-0.248,-0.788],[-0.357,-0.144,-0.788]],[[1,3,2]]],["Seal","553D28",[-0.429,-0.44,-0.774],[0.276,0.034,0.023],[1.0,0.0,0.0,0.0,1.0,0.0]]]],"Arm-1":[[-1.13,4.84,0],[["Sleeve","E89A20",[[0.17484,-1.377,0.32098],[0.288,-1.377,0.0],[0.17484,-1.377,-0.32098],[-0.17484,-1.377,-0.32098],[-0.288,-1.377,-0.0],[-0.17484,-1.377,0.32098],[0.23196,-1.02717,0.33837],[0.33347,-1.05408,-0.09786],[0.15615,-1.0769,-0.38085],[-0.26796,-1.07283,-0.33837],[-0.36947,-1.04592,0.09786],[-0.19215,-1.0231,0.38085],[0.2398,-0.755,0.36981],[0.395,-0.755,-0.026],[0.2398,-0.755,-0.42181],[-0.2398,-0.755,-0.42181],[-0.395,-0.755,-0.026],[-0.2398,-0.755,0.36981],[0.25195,-0.056,0.44269],[0.415,-0.056,0.0],[0.25195,-0.056,-0.44269],[-0.25195,-0.056,-0.44269],[-0.415,-0.056,-0.0],[-0.25195,-0.056,0.44269],[0.22595,0.235,0.29048],[0.345,0.235,-0.035],[0.22595,0.235,-0.36048],[-0.14195,0.235,-0.36048],[-0.261,0.235,-0.035],[-0.14195,0.235,0.29048]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[30,25,26],[26,27,28],[28,29,30],[26,28,30]]],["Visibility tape","FFE1A0",[0.0,-0.767,0.38963],[0.031,0.092,0.51168],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Visibility tape","FFE1A0",[0.33267,-0.767,0.18631],[0.031,0.092,0.44696],[0.0,-1.0,0.0,0.92847,0.0,0.37141]],["Visibility tape","FFE1A0",[0.33267,-0.767,-0.22031],[0.031,0.092,0.44696],[0.0,1.0,0.0,-0.92847,0.0,0.37141]],["Visibility tape","FFE1A0",[0.0,-0.767,-0.42363],[0.031,0.092,0.51168],[0.0,1.0,0.0,0.0,0.0,1.0]],["Visibility tape","FFE1A0",[-0.33267,-0.767,-0.22031],[0.031,0.092,0.44696],[0.0,1.0,0.0,0.92847,0.0,0.37141]],["Visibility tape","FFE1A0",[-0.33267,-0.767,0.18631],[0.031,0.092,0.44696],[0.0,-1.0,0.0,-0.92847,0.0,0.37141]],["Tape binding","A75419",[0.0,-0.855,0.38883],[0.031,0.046,0.50196],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Tape binding","A75419",[0.32624,-0.855,0.18641],[0.031,0.046,0.44412],[0.0,-1.0,0.0,0.93038,0.0,0.36661]],["Tape binding","A75419",[0.32624,-0.855,-0.21841],[0.031,0.046,0.44412],[0.0,1.0,0.0,-0.93038,0.0,0.36661]],["Tape binding","A75419",[0.0,-0.855,-0.42083],[0.031,0.046,0.50196],[0.0,1.0,0.0,0.0,0.0,1.0]],["Tape binding","A75419",[-0.32624,-0.855,-0.21841],[0.031,0.046,0.44412],[0.0,1.0,0.0,0.93038,0.0,0.36661]],["Tape binding","A75419",[-0.32624,-0.855,0.18641],[0.031,0.046,0.44412],[0.0,-1.0,0.0,-0.93038,0.0,0.36661]],["Cuff fold","FFB52E",[[-0.389,-0.501,-0.122],[-0.202,-0.657,-0.371],[-0.379,-0.238,-0.25]],[[1,2,3]]],["Sleeve patch","263138f",[-0.406,-0.33,0.0],[0.062,0.39,0.36],[1.0,0.0,0.0,0.0,1.0,0.0]],["Patch detail","FFB52E",[-0.445,-0.35,-0.039],[0.021,0.044,0.111],[1.0,0.0,0.0,0.0,1.0,0.0]],["Patch detail","FFB52E",[-0.445,-0.272,-0.039],[0.021,0.044,0.154],[1.0,0.0,0.0,0.0,1.0,0.0]],["Patch detail","FFB52E",[-0.445,-0.194,-0.039],[0.021,0.044,0.197],[1.0,0.0,0.0,0.0,1.0,0.0]]]],"Wrist-1":[[-1.13,3.57,0],[["Sleeve lower","E89A20",[[0.15967,-0.948,0.27229],[0.263,-0.948,0.0],[0.15967,-0.948,-0.27229],[-0.15967,-0.948,-0.27229],[-0.263,-0.948,-0.0],[-0.15967,-0.948,0.27229],[0.24566,-0.66986,0.33754],[0.33885,-0.70258,-0.07899],[0.16246,-0.72971,-0.33899],[-0.24566,-0.72414,-0.29354],[-0.33885,-0.69142,0.12299],[-0.16246,-0.66429,0.38299],[0.21841,-0.35723,0.3735],[0.39048,-0.31204,0.07066],[0.27772,-0.2608,-0.36423],[-0.15841,-0.25477,-0.3975],[-0.33048,-0.29996,-0.09466],[-0.21772,-0.3512,0.34023],[0.18031,0.132,0.30204],[0.297,0.132,0.0],[0.18031,0.132,-0.30204],[-0.18031,0.132,-0.30204],[-0.297,0.132,-0.0],[-0.18031,0.132,0.30204]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Cuff","A75419",[0.0,-0.841,0.31106],[0.031,0.133,0.38783],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Cuff","A75419",[0.25071,-0.841,0.15553],[0.031,0.133,0.34334],[0.0,-1.0,0.0,0.93036,0.0,0.36665]],["Cuff","A75419",[0.25071,-0.841,-0.15553],[0.031,0.133,0.34334],[0.0,1.0,0.0,-0.93036,0.0,0.36665]],["Cuff","A75419",[0.0,-0.841,-0.31106],[0.031,0.133,0.38783],[0.0,1.0,0.0,0.0,0.0,1.0]],["Cuff","A75419",[-0.25071,-0.841,-0.15553],[0.031,0.133,0.34334],[0.0,1.0,0.0,0.93036,0.0,0.36665]],["Cuff","A75419",[-0.25071,-0.841,0.15553],[0.031,0.133,0.34334],[0.0,-1.0,0.0,-0.93036,0.0,0.36665]],["Tab","263138f",[-0.299,-0.807,0.048],[0.068,0.135,0.271],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tab rivet","96A6A1m",[-0.339,-0.815,0.109],[0.029,0.059,0.062],[1.0,0.0,0.0,0.0,1.0,0.0]],["Glove","263138f",[[0.148,-1.362,0.256],[0.148,-1.362,-0.256],[-0.148,-1.362,-0.256],[-0.148,-1.362,0.256],[0.186,-1.136,0.28],[0.186,-1.136,-0.242],[-0.186,-1.136,-0.242],[-0.186,-1.136,0.28],[0.209,-0.89,0.204],[0.209,-0.89,-0.204],[-0.209,-0.89,-0.204],[-0.209,-0.89,0.204]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Finger","121C23f",[0.0,-1.359,-0.174],[0.272,0.265,0.107],[0.98769,0.15643,0.0,-0.15643,0.98769,0.0]],["Knuckle","435056f",[-0.171,-1.268,-0.174],[0.041,0.1,0.087],[1.0,0.0,0.0,0.0,1.0,0.0]],["Finger","121C23f",[0.0,-1.389,-0.054],[0.272,0.265,0.107],[0.98769,0.15643,0.0,-0.15643,0.98769,0.0]],["Knuckle","435056f",[-0.171,-1.268,-0.054],[0.041,0.1,0.087],[1.0,0.0,0.0,0.0,1.0,0.0]],["Finger","121C23f",[0.0,-1.419,0.066],[0.272,0.265,0.107],[0.98769,0.15643,0.0,-0.15643,0.98769,0.0]],["Knuckle","435056f",[-0.171,-1.268,0.066],[0.041,0.1,0.087],[1.0,0.0,0.0,0.0,1.0,0.0]],["Finger","121C23f",[0.0,-1.389,0.186],[0.272,0.265,0.107],[0.98769,0.15643,0.0,-0.15643,0.98769,0.0]],["Knuckle","435056f",[-0.171,-1.268,0.186],[0.041,0.1,0.087],[1.0,0.0,0.0,0.0,1.0,0.0]],["Thumb","121C23f",[0.075,-1.2135,0.2445],[0.155,0.155,0.30487],[0.78646,0.61764,0.0,-0.35279,0.44922,0.82082]]]],"Thigh-1":[[-0.49,3.06,0],[["Cargo pants","333C41f",[[0.1882,-1.459,0.3455],[0.31,-1.459,0.011],[0.1882,-1.459,-0.3235],[-0.1882,-1.459,-0.3235],[-0.31,-1.459,0.011],[-0.1882,-1.459,0.3455],[0.26159,-1.08015,0.30827],[0.35725,-1.06045,-0.15842],[0.16823,-1.0443,-0.44403],[-0.26159,-1.04785,-0.39027],[-0.35725,-1.06755,0.07642],[-0.16823,-1.0837,0.36203],[0.2823,-0.346,0.46343],[0.465,-0.346,0.0],[0.2823,-0.346,-0.46343],[-0.2823,-0.346,-0.46343],[-0.465,-0.346,-0.0],[-0.2823,-0.346,0.46343],[0.24952,0.125,0.44089],[0.411,0.125,0.0],[0.24952,0.125,-0.44089],[-0.24952,0.125,-0.44089],[-0.411,0.125,-0.0],[-0.24952,0.125,0.44089]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Thigh pocket","121C23f",[-0.415,-0.69,-0.046],[0.158,0.582,0.617],[0.99604,0.08714,-0.01745,-0.08716,0.99619,0.0]],["Flap","263138f",[-0.477,-0.537,-0.049],[0.113,0.198,0.653],[0.99255,0.12187,0.0,-0.12187,0.99255,0.0]],["Snap","96A6A1m",[-0.541,-0.581,-0.24],[0.021,0.051,0.056],[1.0,0.0,0.0,0.0,1.0,0.0]],["Snap","96A6A1m",[-0.541,-0.581,0.156],[0.021,0.051,0.056],[1.0,0.0,0.0,0.0,1.0,0.0]]]],"Shin-1":[[-0.49,1.72,0],[["Leg","333C41f",[[0.18092,-1.318,0.28311],[0.298,-1.318,0.0],[0.18092,-1.318,-0.28311],[-0.18092,-1.318,-0.28311],[-0.298,-1.318,-0.0],[-0.18092,-1.318,0.28311],[0.22541,-0.77908,0.26946],[0.31889,-0.72633,-0.14438],[0.1596,-0.68125,-0.41622],[-0.22541,-0.68892,-0.37746],[-0.31889,-0.74167,0.03638],[-0.1596,-0.78675,0.30822],[0.20377,-0.16,0.36515],[0.346,-0.16,0.0],[0.20377,-0.16,-0.36515],[-0.23577,-0.16,-0.36515],[-0.378,-0.16,-0.0],[-0.23577,-0.16,0.36515],[0.16999,0.14,0.28401],[0.28,0.14,0.0],[0.16999,0.14,-0.28401],[-0.16999,0.14,-0.28401],[-0.28,0.14,-0.0],[-0.16999,0.14,0.28401]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Knee reinforcement","121C23f",[[0.219,-0.431,0.39],[0.219,-0.431,0.234],[-0.219,-0.431,0.234],[-0.219,-0.431,0.39],[0.262,-0.091,0.437],[0.262,-0.091,0.215],[-0.262,-0.091,0.215],[-0.262,-0.091,0.437],[0.186,0.119,0.314],[0.186,0.119,0.194],[-0.186,0.119,0.194],[-0.186,0.119,0.314]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Gaiter","121C23f",[0.0,-0.907,0.30501],[0.031,0.112,0.42061],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Gaiter","121C23f",[0.2724,-0.907,0.1355],[0.031,0.112,0.37323],[0.0,-1.0,0.0,0.93074,0.0,0.36568]],["Gaiter","121C23f",[0.2724,-0.907,-0.2035],[0.031,0.112,0.37323],[0.0,1.0,0.0,-0.93074,0.0,0.36568]],["Gaiter","121C23f",[0.0,-0.907,-0.37301],[0.031,0.112,0.42061],[0.0,1.0,0.0,0.0,0.0,1.0]],["Gaiter","121C23f",[-0.2724,-0.907,-0.2035],[0.031,0.112,0.37323],[0.0,1.0,0.0,0.93074,0.0,0.36568]],["Gaiter","121C23f",[-0.2724,-0.907,0.1355],[0.031,0.112,0.37323],[0.0,-1.0,0.0,-0.93074,0.0,0.36568]]]],"Boot-1":[[-0.49,0.42,0],[["Sole","14191D",[0.0,-0.304,0.193],[0.682,0.172,1.292],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,-0.344],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,-0.129],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,0.086],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,0.301],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,0.516],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,0.731],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Leather upper","282725",[[0.348,-0.247,0.847],[0.348,-0.247,-0.459],[-0.348,-0.247,-0.459],[-0.348,-0.247,0.847],[0.319,-0.043,0.709],[0.319,-0.043,-0.433],[-0.319,-0.043,-0.433],[-0.319,-0.043,0.709],[0.313,0.127,0.334],[0.313,0.127,-0.416],[-0.313,0.127,-0.416],[-0.313,0.127,0.334],[0.325,0.323,0.291],[0.325,0.323,-0.379],[-0.325,0.323,-0.379],[-0.325,0.323,0.291]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[4,3,2],[4,2,1],[13,14,15],[13,15,16]]],["Toe cap","121C23f",[0.0,-0.141,0.694],[0.627,0.206,0.318],[1.0,0.0,0.0,0.0,0.98769,0.15643]],["Heel loop","A75419",[0.0,0.166,-0.398],[0.127,0.31,0.046],[1.0,0.0,0.0,0.0,1.0,0.0]],["Lace","947352",[0.0,0.0625,0.512],[0.03,0.03,0.43407],[-0.08776,0.99614,0.0,0.12655,0.01115,0.9919]],["Lace","947352",[0.0,0.143,0.432],[0.03,0.03,0.43398],[-0.0854,0.99635,0.0,0.1266,0.01085,0.99189]],["Lace","947352",[0.0,0.2235,0.352],[0.03,0.03,0.4339],[-0.08305,0.99655,0.0,0.12665,0.01055,0.99189]]]],"Arm1":[[1.13,4.84,0],[["Sleeve","E89A20",[[0.17484,-1.377,0.32098],[0.288,-1.377,0.0],[0.17484,-1.377,-0.32098],[-0.17484,-1.377,-0.32098],[-0.288,-1.377,-0.0],[-0.17484,-1.377,0.32098],[0.26796,-1.02717,0.33837],[0.36947,-1.05408,-0.09786],[0.19215,-1.0769,-0.38085],[-0.23196,-1.07283,-0.33837],[-0.33347,-1.04592,0.09786],[-0.15615,-1.0231,0.38085],[0.2398,-0.755,0.36981],[0.395,-0.755,-0.026],[0.2398,-0.755,-0.42181],[-0.2398,-0.755,-0.42181],[-0.395,-0.755,-0.026],[-0.2398,-0.755,0.36981],[0.25195,-0.056,0.44269],[0.415,-0.056,0.0],[0.25195,-0.056,-0.44269],[-0.25195,-0.056,-0.44269],[-0.415,-0.056,-0.0],[-0.25195,-0.056,0.44269],[0.14195,0.235,0.29048],[0.261,0.235,-0.035],[0.14195,0.235,-0.36048],[-0.22595,0.235,-0.36048],[-0.345,0.235,-0.035],[-0.22595,0.235,0.29048]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[30,25,26],[26,27,28],[28,29,30],[26,28,30]]],["Visibility tape","FFE1A0",[0.0,-0.767,0.38963],[0.031,0.092,0.51168],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Visibility tape","FFE1A0",[0.33267,-0.767,0.18631],[0.031,0.092,0.44696],[0.0,-1.0,0.0,0.92847,0.0,0.37141]],["Visibility tape","FFE1A0",[0.33267,-0.767,-0.22031],[0.031,0.092,0.44696],[0.0,1.0,0.0,-0.92847,0.0,0.37141]],["Visibility tape","FFE1A0",[0.0,-0.767,-0.42363],[0.031,0.092,0.51168],[0.0,1.0,0.0,0.0,0.0,1.0]],["Visibility tape","FFE1A0",[-0.33267,-0.767,-0.22031],[0.031,0.092,0.44696],[0.0,1.0,0.0,0.92847,0.0,0.37141]],["Visibility tape","FFE1A0",[-0.33267,-0.767,0.18631],[0.031,0.092,0.44696],[0.0,-1.0,0.0,-0.92847,0.0,0.37141]],["Tape binding","A75419",[0.0,-0.855,0.38883],[0.031,0.046,0.50196],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Tape binding","A75419",[0.32624,-0.855,0.18641],[0.031,0.046,0.44412],[0.0,-1.0,0.0,0.93038,0.0,0.36661]],["Tape binding","A75419",[0.32624,-0.855,-0.21841],[0.031,0.046,0.44412],[0.0,1.0,0.0,-0.93038,0.0,0.36661]],["Tape binding","A75419",[0.0,-0.855,-0.42083],[0.031,0.046,0.50196],[0.0,1.0,0.0,0.0,0.0,1.0]],["Tape binding","A75419",[-0.32624,-0.855,-0.21841],[0.031,0.046,0.44412],[0.0,1.0,0.0,0.93038,0.0,0.36661]],["Tape binding","A75419",[-0.32624,-0.855,0.18641],[0.031,0.046,0.44412],[0.0,-1.0,0.0,-0.93038,0.0,0.36661]],["Cuff fold","FFB52E",[[0.389,-0.501,-0.122],[0.202,-0.657,-0.371],[0.379,-0.238,-0.25]],[[1,3,2]]],["Sleeve patch","263138f",[0.406,-0.33,0.0],[0.062,0.39,0.36],[1.0,0.0,0.0,0.0,1.0,0.0]],["Patch detail","FFB52E",[0.445,-0.35,-0.039],[0.021,0.044,0.111],[1.0,0.0,0.0,0.0,1.0,0.0]],["Patch detail","FFB52E",[0.445,-0.272,-0.039],[0.021,0.044,0.154],[1.0,0.0,0.0,0.0,1.0,0.0]],["Patch detail","FFB52E",[0.445,-0.194,-0.039],[0.021,0.044,0.197],[1.0,0.0,0.0,0.0,1.0,0.0]]]],"Wrist1":[[1.13,3.57,0],[["Sleeve lower","E89A20",[[0.15967,-0.948,0.27229],[0.263,-0.948,0.0],[0.15967,-0.948,-0.27229],[-0.15967,-0.948,-0.27229],[-0.263,-0.948,-0.0],[-0.15967,-0.948,0.27229],[0.24566,-0.66986,0.33754],[0.33885,-0.70258,-0.07899],[0.16246,-0.72971,-0.33899],[-0.24566,-0.72414,-0.29354],[-0.33885,-0.69142,0.12299],[-0.16246,-0.66429,0.38299],[0.15841,-0.35723,0.3735],[0.33048,-0.31204,0.07066],[0.21772,-0.2608,-0.36423],[-0.21841,-0.25477,-0.3975],[-0.39048,-0.29996,-0.09466],[-0.27772,-0.3512,0.34023],[0.18031,0.132,0.30204],[0.297,0.132,0.0],[0.18031,0.132,-0.30204],[-0.18031,0.132,-0.30204],[-0.297,0.132,-0.0],[-0.18031,0.132,0.30204]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Cuff","A75419",[0.0,-0.841,0.31106],[0.031,0.133,0.38783],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Cuff","A75419",[0.25071,-0.841,0.15553],[0.031,0.133,0.34334],[0.0,-1.0,0.0,0.93036,0.0,0.36665]],["Cuff","A75419",[0.25071,-0.841,-0.15553],[0.031,0.133,0.34334],[0.0,1.0,0.0,-0.93036,0.0,0.36665]],["Cuff","A75419",[0.0,-0.841,-0.31106],[0.031,0.133,0.38783],[0.0,1.0,0.0,0.0,0.0,1.0]],["Cuff","A75419",[-0.25071,-0.841,-0.15553],[0.031,0.133,0.34334],[0.0,1.0,0.0,0.93036,0.0,0.36665]],["Cuff","A75419",[-0.25071,-0.841,0.15553],[0.031,0.133,0.34334],[0.0,-1.0,0.0,-0.93036,0.0,0.36665]],["Tab","263138f",[0.299,-0.807,0.048],[0.068,0.135,0.271],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tab rivet","96A6A1m",[0.339,-0.815,0.109],[0.029,0.059,0.062],[1.0,0.0,0.0,0.0,1.0,0.0]],["Glove","263138f",[[0.148,-1.362,0.256],[0.148,-1.362,-0.256],[-0.148,-1.362,-0.256],[-0.148,-1.362,0.256],[0.186,-1.136,0.28],[0.186,-1.136,-0.242],[-0.186,-1.136,-0.242],[-0.186,-1.136,0.28],[0.209,-0.89,0.204],[0.209,-0.89,-0.204],[-0.209,-0.89,-0.204],[-0.209,-0.89,0.204]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Finger","121C23f",[0.0,-1.359,-0.174],[0.272,0.265,0.107],[0.98769,-0.15643,0.0,0.15643,0.98769,0.0]],["Knuckle","435056f",[0.171,-1.268,-0.174],[0.041,0.1,0.087],[1.0,0.0,0.0,0.0,1.0,0.0]],["Finger","121C23f",[0.0,-1.389,-0.054],[0.272,0.265,0.107],[0.98769,-0.15643,0.0,0.15643,0.98769,0.0]],["Knuckle","435056f",[0.171,-1.268,-0.054],[0.041,0.1,0.087],[1.0,0.0,0.0,0.0,1.0,0.0]],["Finger","121C23f",[0.0,-1.419,0.066],[0.272,0.265,0.107],[0.98769,-0.15643,0.0,0.15643,0.98769,0.0]],["Knuckle","435056f",[0.171,-1.268,0.066],[0.041,0.1,0.087],[1.0,0.0,0.0,0.0,1.0,0.0]],["Finger","121C23f",[0.0,-1.389,0.186],[0.272,0.265,0.107],[0.98769,-0.15643,0.0,0.15643,0.98769,0.0]],["Knuckle","435056f",[0.171,-1.268,0.186],[0.041,0.1,0.087],[1.0,0.0,0.0,0.0,1.0,0.0]],["Thumb","121C23f",[-0.075,-1.2135,0.2445],[0.155,0.155,0.30487],[0.78646,-0.61764,0.0,0.35279,0.44922,0.82082]]]],"Thigh1":[[0.49,3.06,0],[["Cargo pants","333C41f",[[0.1882,-1.459,0.3455],[0.31,-1.459,0.011],[0.1882,-1.459,-0.3235],[-0.1882,-1.459,-0.3235],[-0.31,-1.459,0.011],[-0.1882,-1.459,0.3455],[0.26159,-1.08015,0.30827],[0.35725,-1.06045,-0.15842],[0.16823,-1.0443,-0.44403],[-0.26159,-1.04785,-0.39027],[-0.35725,-1.06755,0.07642],[-0.16823,-1.0837,0.36203],[0.2823,-0.346,0.46343],[0.465,-0.346,0.0],[0.2823,-0.346,-0.46343],[-0.2823,-0.346,-0.46343],[-0.465,-0.346,-0.0],[-0.2823,-0.346,0.46343],[0.24952,0.125,0.44089],[0.411,0.125,0.0],[0.24952,0.125,-0.44089],[-0.24952,0.125,-0.44089],[-0.411,0.125,-0.0],[-0.24952,0.125,0.44089]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Thigh pocket","121C23f",[0.415,-0.69,-0.046],[0.158,0.582,0.617],[0.99604,-0.08714,-0.01745,0.08716,0.99619,0.0]],["Flap","263138f",[0.477,-0.537,-0.049],[0.113,0.198,0.653],[0.99255,-0.12187,0.0,0.12187,0.99255,0.0]],["Snap","96A6A1m",[0.541,-0.581,-0.24],[0.021,0.051,0.056],[1.0,0.0,0.0,0.0,1.0,0.0]],["Snap","96A6A1m",[0.541,-0.581,0.156],[0.021,0.051,0.056],[1.0,0.0,0.0,0.0,1.0,0.0]]]],"Shin1":[[0.49,1.72,0],[["Leg","333C41f",[[0.18092,-1.318,0.28311],[0.298,-1.318,0.0],[0.18092,-1.318,-0.28311],[-0.18092,-1.318,-0.28311],[-0.298,-1.318,-0.0],[-0.18092,-1.318,0.28311],[0.22541,-0.77908,0.26946],[0.31889,-0.72633,-0.14438],[0.1596,-0.68125,-0.41622],[-0.22541,-0.68892,-0.37746],[-0.31889,-0.74167,0.03638],[-0.1596,-0.78675,0.30822],[0.23577,-0.16,0.36515],[0.378,-0.16,0.0],[0.23577,-0.16,-0.36515],[-0.20377,-0.16,-0.36515],[-0.346,-0.16,-0.0],[-0.20377,-0.16,0.36515],[0.16999,0.14,0.28401],[0.28,0.14,0.0],[0.16999,0.14,-0.28401],[-0.16999,0.14,-0.28401],[-0.28,0.14,-0.0],[-0.16999,0.14,0.28401]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Knee reinforcement","121C23f",[[0.219,-0.431,0.39],[0.219,-0.431,0.234],[-0.219,-0.431,0.234],[-0.219,-0.431,0.39],[0.262,-0.091,0.437],[0.262,-0.091,0.215],[-0.262,-0.091,0.215],[-0.262,-0.091,0.437],[0.186,0.119,0.314],[0.186,0.119,0.194],[-0.186,0.119,0.194],[-0.186,0.119,0.314]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Gaiter","121C23f",[0.0,-0.907,0.30501],[0.031,0.112,0.42061],[0.0,-1.0,0.0,0.0,0.0,1.0]],["Gaiter","121C23f",[0.2724,-0.907,0.1355],[0.031,0.112,0.37323],[0.0,-1.0,0.0,0.93074,0.0,0.36568]],["Gaiter","121C23f",[0.2724,-0.907,-0.2035],[0.031,0.112,0.37323],[0.0,1.0,0.0,-0.93074,0.0,0.36568]],["Gaiter","121C23f",[0.0,-0.907,-0.37301],[0.031,0.112,0.42061],[0.0,1.0,0.0,0.0,0.0,1.0]],["Gaiter","121C23f",[-0.2724,-0.907,-0.2035],[0.031,0.112,0.37323],[0.0,1.0,0.0,0.93074,0.0,0.36568]],["Gaiter","121C23f",[-0.2724,-0.907,0.1355],[0.031,0.112,0.37323],[0.0,-1.0,0.0,-0.93074,0.0,0.36568]]]],"Boot1":[[0.49,0.42,0],[["Sole","14191D",[0.0,-0.304,0.193],[0.682,0.172,1.292],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,-0.344],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,-0.129],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,0.086],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,0.301],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,0.516],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Tread","090E14",[0.0,-0.387,0.731],[0.696,0.066,0.147],[1.0,0.0,0.0,0.0,1.0,0.0]],["Leather upper","282725",[[0.348,-0.247,0.847],[0.348,-0.247,-0.459],[-0.348,-0.247,-0.459],[-0.348,-0.247,0.847],[0.319,-0.043,0.709],[0.319,-0.043,-0.433],[-0.319,-0.043,-0.433],[-0.319,-0.043,0.709],[0.313,0.127,0.334],[0.313,0.127,-0.416],[-0.313,0.127,-0.416],[-0.313,0.127,0.334],[0.325,0.323,0.291],[0.325,0.323,-0.379],[-0.325,0.323,-0.379],[-0.325,0.323,0.291]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[4,3,2],[4,2,1],[13,14,15],[13,15,16]]],["Toe cap","121C23f",[0.0,-0.141,0.694],[0.627,0.206,0.318],[1.0,0.0,0.0,0.0,0.98769,0.15643]],["Heel loop","A75419",[0.0,0.166,-0.398],[0.127,0.31,0.046],[1.0,0.0,0.0,0.0,1.0,0.0]],["Lace","947352",[0.0,0.0625,0.512],[0.03,0.03,0.43407],[-0.08776,0.99614,0.0,0.12655,0.01115,0.9919]],["Lace","947352",[0.0,0.143,0.432],[0.03,0.03,0.43398],[-0.0854,0.99635,0.0,0.1266,0.01085,0.99189]],["Lace","947352",[0.0,0.2235,0.352],[0.03,0.03,0.4339],[-0.08305,0.99655,0.0,0.12665,0.01055,0.99189]]]]},"Visitor":{"Spine":[[0,5.2,0],[["Thorax","191819s",[[0.0,-0.33347,0.04482],[0.0923,-0.31152,0.04706],[0.15975,-0.33901,-0.041],[0.11022,-0.32209,-0.14698],[0.0,-0.31853,-0.26988],[-0.11961,-0.34048,-0.15636],[-0.11803,-0.31299,-0.041],[-0.10006,-0.32991,0.05481],[0.0,0.01536,0.25051],[0.35939,0.02535,0.19423],[0.52837,0.0,-0.04],[0.35624,0.02586,-0.27108],[0.0,0.01464,-0.44811],[-0.36275,0.00465,-0.27759],[-0.47644,0.03,-0.04],[-0.36066,0.00414,0.1955],[-0.012,0.28241,0.2098],[0.32543,0.28106,0.16617],[0.49062,0.26244,-0.056],[0.32772,0.29012,-0.28046],[-0.012,0.26959,-0.41715],[-0.35043,0.27094,-0.27918],[-0.46858,0.28956,-0.056],[-0.36401,0.26188,0.18075],[0.004,0.9249,0.09281],[0.21339,0.90068,0.0646],[0.35184,0.90828,-0.096],[0.23577,0.92175,-0.27898],[0.004,0.8951,-0.42259],[-0.24147,0.91932,-0.29268],[-0.32818,0.91172,-0.096],[-0.23692,0.89825,0.09613],[0.013,1.15452,0.19666],[0.33915,1.12707,0.14081],[0.52912,1.14376,-0.092],[0.34994,1.14761,-0.33561],[0.013,1.12548,-0.49547],[-0.34283,1.15293,-0.35449],[-0.47771,1.13624,-0.092],[-0.30971,1.13239,0.13738],[0.025,1.7648,0.43801],[0.52473,1.74656,0.35112],[0.80031,1.77421,0.002],[0.57149,1.75334,-0.39388],[0.025,1.7552,-0.53524],[-0.50896,1.77344,-0.38134],[-0.7154,1.74579,0.002],[-0.4511,1.76666,0.32749],[0.0,2.20424,0.39766],[0.5991,2.20428,0.32673],[0.86136,2.22385,0.043],[0.64368,2.19613,-0.28531],[0.0,2.21576,-0.39297],[-0.63047,2.21572,-0.2721],[-0.82065,2.19615,0.043],[-0.6052,2.22387,0.33283],[0.0,2.3315,0.34444],[0.53236,2.33727,0.28186],[0.77203,2.35236,0.038],[0.55263,2.32525,-0.22613],[0.0,2.3485,-0.34285],[-0.54068,2.34273,-0.21418],[-0.74206,2.32764,0.038],[-0.51548,2.35475,0.26498],[0.0,2.54776,0.18848],[0.15747,2.56252,0.1485],[0.22966,2.56867,0.008],[0.1743,2.54521,-0.14933],[0.0,2.57224,-0.2397],[-0.17012,2.55748,-0.14515],[-0.23033,2.55133,0.008],[-0.16739,2.57479,0.15842]],[[1,2,10],[1,10,9],[2,3,10],[3,11,10],[3,4,12],[3,12,11],[4,5,12],[5,13,12],[5,6,14],[5,14,13],[6,7,14],[7,15,14],[7,8,16],[7,16,15],[8,1,16],[1,9,16],[9,10,17],[10,18,17],[10,11,19],[10,19,18],[11,12,19],[12,20,19],[12,13,21],[12,21,20],[13,14,21],[14,22,21],[14,15,23],[14,23,22],[15,16,23],[16,24,23],[16,9,17],[16,17,24],[17,18,26],[17,26,25],[18,19,26],[19,27,26],[19,20,28],[19,28,27],[20,21,28],[21,29,28],[21,22,30],[21,30,29],[22,23,30],[23,31,30],[23,24,32],[23,32,31],[24,17,32],[17,25,32],[25,26,33],[26,34,33],[26,27,35],[26,35,34],[27,28,35],[28,36,35],[28,29,37],[28,37,36],[29,30,37],[30,38,37],[30,31,39],[30,39,38],[31,32,39],[32,40,39],[32,25,33],[32,33,40],[33,34,42],[33,42,41],[34,35,42],[35,43,42],[35,36,44],[35,44,43],[36,37,44],[37,45,44],[37,38,46],[37,46,45],[38,39,46],[39,47,46],[39,40,48],[39,48,47],[40,33,48],[33,41,48],[41,42,49],[42,50,49],[42,43,51],[42,51,50],[43,44,51],[44,52,51],[44,45,53],[44,53,52],[45,46,53],[46,54,53],[46,47,55],[46,55,54],[47,48,55],[48,56,55],[48,41,49],[48,49,56],[49,50,58],[49,58,57],[50,51,58],[51,59,58],[51,52,60],[51,60,59],[52,53,60],[53,61,60],[53,54,62],[53,62,61],[54,55,62],[55,63,62],[55,56,64],[55,64,63],[56,49,64],[49,57,64],[57,58,65],[58,66,65],[58,59,67],[58,67,66],[59,60,67],[60,68,67],[60,61,69],[60,69,68],[61,62,69],[62,70,69],[62,63,71],[62,71,70],[63,64,71],[64,72,71],[64,57,65],[64,65,72],[1,8,7],[7,6,5],[5,4,3],[3,2,1],[1,7,5],[5,3,1],[72,65,66],[66,67,68],[68,69,70],[70,71,72],[72,66,68],[68,70,72]]],["Clavicle","232022s",[[-0.0549,2.03247,0.445],[-0.04155,2.06269,0.46398],[-0.04455,2.06384,0.42602],[-0.20503,2.06453,0.45787],[-0.19295,2.13324,0.49634],[-0.17202,2.12624,0.41979],[-0.7852,2.24136,0.22594],[-0.78173,2.34081,0.27478],[-0.73708,2.32683,0.17429],[-0.97665,2.30224,0.08143],[-0.98191,2.33271,0.0927],[-0.96344,2.32805,0.06587]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[7,8,11],[7,11,10],[8,9,11],[9,12,11],[9,7,10],[9,10,12],[3,2,1],[10,11,12]]],["Trapezius","191819s",[[-0.93418,2.42601,-0.12],[-0.90295,2.26242,0.04546],[-0.84582,2.10599,-0.12],[-0.87705,2.26958,-0.28546],[-0.3035,2.59874,-0.0669],[-0.26554,2.43816,0.0981],[-0.1945,2.28726,-0.0651],[-0.23246,2.44784,-0.2301],[-0.1288,2.62795,-0.03262],[-0.09519,2.54353,0.06051],[-0.0312,2.47205,-0.02738],[-0.06481,2.55647,-0.12051]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Clavicle","232022s",[[0.0391,2.07353,0.445],[0.04945,2.04216,0.46398],[0.05245,2.04331,0.42602],[0.17497,2.15147,0.45813],[0.20798,2.08976,0.49621],[0.18705,2.08276,0.41966],[0.7508,2.36464,0.22406],[0.79892,2.27917,0.27571],[0.75427,2.26519,0.17522],[0.97135,2.33976,0.07857],[0.98456,2.31395,0.09413],[0.96609,2.30929,0.0673]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[7,8,11],[7,11,10],[8,9,11],[9,12,11],[9,7,10],[9,10,12],[3,2,1],[10,11,12]]],["Trapezius","191819s",[[0.84582,2.10599,-0.12],[0.90295,2.26242,0.04546],[0.93418,2.42601,-0.12],[0.87705,2.26958,-0.28546],[0.1945,2.28726,-0.0651],[0.26554,2.43816,0.0981],[0.3035,2.59874,-0.0669],[0.23246,2.44784,-0.2301],[0.0312,2.47205,-0.02738],[0.09519,2.54353,0.06051],[0.1288,2.62795,-0.03262],[0.06481,2.55647,-0.12051]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]]]],"Nape":[[0,7.62,-0.01],[["Gullet","191819s",[[0.0,-0.252,0.21374],[0.23929,-0.252,0.11166],[0.2189,-0.252,-0.13188],[0.0,-0.252,-0.24824],[-0.23729,-0.252,-0.1425],[-0.21511,-0.252,0.0977],[0.0,0.187,0.22758],[0.19178,0.187,0.12322],[0.16728,0.187,-0.06708],[0.0,0.187,-0.17411],[-0.18683,0.187,-0.07836],[-0.17049,0.187,0.11093],[0.0,0.391,0.28485],[0.16002,0.391,0.17339],[0.1407,0.391,-0.01223],[0.0,0.391,-0.12287],[-0.1556,0.391,-0.02083],[-0.1448,0.391,0.1646],[0.0,0.923,0.37182],[0.17557,0.923,0.25086],[0.17975,0.923,0.04272],[0.0,0.923,-0.07947],[-0.17404,0.923,0.04602],[-0.17563,0.923,0.2509]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]]]],"Hood":[[0,8.13,0.105],[["Cranium","232022s",[[0.005,0.2518,0.26001],[0.09262,0.23986,0.22032],[0.13455,0.25581,0.11232],[0.14151,0.24733,-0.01059],[0.08831,0.2451,-0.1104],[0.005,0.2518,-0.16333],[-0.08205,0.23446,-0.11555],[-0.13443,0.24708,-0.01154],[-0.12747,0.23861,0.11327],[-0.08635,0.2397,0.22546],[-0.006,0.42378,0.65364],[0.18269,0.41566,0.5682],[0.30067,0.42703,0.3804],[0.29609,0.42845,0.13564],[0.18552,0.41478,-0.06729],[-0.006,0.42378,-0.13424],[-0.19821,0.40396,-0.06825],[-0.30565,0.4081,0.13643],[-0.31023,0.40952,0.37906],[-0.19538,0.40308,0.56938],[0.0,0.50333,0.77752],[0.2249,0.49874,0.66571],[0.34302,0.50617,0.39076],[0.35224,0.51228,0.04837],[0.2192,0.49496,-0.23429],[0.0,0.50333,-0.3381],[-0.21713,0.48518,-0.23145],[-0.35022,0.48425,0.04902],[-0.341,0.49036,0.39079],[-0.22283,0.48141,0.66317],[0.008,0.70002,0.84175],[0.25712,0.70409,0.67166],[0.40793,0.69852,0.37694],[0.41724,0.71279,0.00157],[0.25136,0.69526,-0.27727],[0.008,0.70002,-0.40364],[-0.24712,0.69475,-0.29346],[-0.39009,0.68341,0.00519],[-0.38078,0.69769,0.37751],[-0.25287,0.68593,0.66368],[0.008,0.82786,0.82322],[0.26848,0.82929,0.54686],[0.41835,0.81209,0.33595],[0.40991,0.82707,-0.04499],[0.2737,0.82003,-0.35711],[0.008,0.82786,-0.47735],[-0.26384,0.84071,-0.36556],[-0.39256,0.83057,-0.04455],[-0.401,0.84555,0.3303],[-0.25862,0.83145,0.5024],[-0.016,1.06915,0.78501],[0.28508,1.09338,0.69313],[0.44226,1.08593,0.3342],[0.44053,1.09191,-0.06268],[0.28615,1.08968,-0.39198],[-0.016,1.06915,-0.51117],[-0.31417,1.07523,-0.38652],[-0.48025,1.05655,-0.06519],[-0.48198,1.06254,0.33379],[-0.31311,1.07153,0.6503],[-0.031,1.36124,0.5241],[0.20503,1.37575,0.4446],[0.34512,1.38222,0.2012],[0.35387,1.37174,-0.09736],[0.19962,1.38222,-0.33007],[-0.031,1.36124,-0.42427],[-0.26487,1.36124,-0.33455],[-0.40382,1.35875,-0.09344],[-0.39506,1.34827,0.19546],[-0.27028,1.36772,0.44469],[-0.036,1.4606,0.37284],[0.11322,1.46696,0.3012],[0.20475,1.47741,0.12781],[0.19527,1.46354,-0.081],[0.11909,1.47553,-0.26429],[-0.036,1.4606,-0.31801],[-0.1878,1.45755,-0.25977],[-0.28782,1.4622,-0.08767],[-0.2973,1.44832,0.13505],[-0.18194,1.46613,0.29591],[-0.038,1.53165,0.06717],[-0.01715,1.52965,0.06028],[-0.00927,1.54084,0.0295],[-0.00468,1.52579,-0.00494],[-0.01999,1.53895,-0.0304],[-0.038,1.53165,-0.04631],[-0.05647,1.52859,-0.03103],[-0.07156,1.53913,-0.00502],[-0.06697,1.52408,0.02942],[-0.0593,1.53789,0.0606]],[[1,2,12],[1,12,11],[2,3,12],[3,13,12],[3,4,14],[3,14,13],[4,5,14],[5,15,14],[5,6,16],[5,16,15],[6,7,16],[7,17,16],[7,8,18],[7,18,17],[8,9,18],[9,19,18],[9,10,20],[9,20,19],[10,1,20],[1,11,20],[11,12,21],[12,22,21],[12,13,23],[12,23,22],[13,14,23],[14,24,23],[14,15,25],[14,25,24],[15,16,25],[16,26,25],[16,17,27],[16,27,26],[17,18,27],[18,28,27],[18,19,29],[18,29,28],[19,20,29],[20,30,29],[20,11,21],[20,21,30],[21,22,32],[21,32,31],[22,23,32],[23,33,32],[23,24,34],[23,34,33],[24,25,34],[25,35,34],[25,26,36],[25,36,35],[26,27,36],[27,37,36],[27,28,38],[27,38,37],[28,29,38],[29,39,38],[29,30,40],[29,40,39],[30,21,40],[21,31,40],[31,32,41],[32,42,41],[32,33,43],[32,43,42],[33,34,43],[34,44,43],[34,35,45],[34,45,44],[35,36,45],[36,46,45],[36,37,47],[36,47,46],[37,38,47],[38,48,47],[38,39,49],[38,49,48],[39,40,49],[40,50,49],[40,31,41],[40,41,50],[41,42,52],[41,52,51],[42,43,52],[43,53,52],[43,44,54],[43,54,53],[44,45,54],[45,55,54],[45,46,56],[45,56,55],[46,47,56],[47,57,56],[47,48,58],[47,58,57],[48,49,58],[49,59,58],[49,50,60],[49,60,59],[50,41,60],[41,51,60],[51,52,61],[52,62,61],[52,53,63],[52,63,62],[53,54,63],[54,64,63],[54,55,65],[54,65,64],[55,56,65],[56,66,65],[56,57,67],[56,67,66],[57,58,67],[58,68,67],[58,59,69],[58,69,68],[59,60,69],[60,70,69],[60,51,61],[60,61,70],[61,62,72],[61,72,71],[62,63,72],[63,73,72],[63,64,74],[63,74,73],[64,65,74],[65,75,74],[65,66,76],[65,76,75],[66,67,76],[67,77,76],[67,68,78],[67,78,77],[68,69,78],[69,79,78],[69,70,80],[69,80,79],[70,61,80],[61,71,80],[71,72,81],[72,82,81],[72,73,83],[72,83,82],[73,74,83],[74,84,83],[74,75,85],[74,85,84],[75,76,85],[76,86,85],[76,77,87],[76,87,86],[77,78,87],[78,88,87],[78,79,89],[78,89,88],[79,80,89],[80,90,89],[80,71,81],[80,81,90],[1,10,9],[9,8,7],[7,6,5],[5,4,3],[3,2,1],[1,9,7],[7,5,3],[7,3,1],[90,81,82],[82,83,84],[84,85,86],[86,87,88],[88,89,90],[90,82,84],[84,86,88],[84,88,90]]],["Pharynx","030405s",[[0.005,-0.21,0.267],[0.15742,-0.21,0.2135],[0.15742,-0.21,0.1065],[0.005,-0.21,0.053],[-0.14742,-0.21,0.1065],[-0.14742,-0.21,0.2135],[0.0,0.14,0.412],[0.24162,0.14,0.3125],[0.24162,0.14,0.1135],[0.0,0.14,0.014],[-0.24162,0.14,0.1135],[-0.24162,0.14,0.3125],[0.0,0.573,0.55],[0.15848,0.573,0.4585],[0.15848,0.573,0.2755],[0.0,0.573,0.184],[-0.15848,0.573,0.2755],[-0.15848,0.573,0.4585]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[18,13,14],[14,15,16],[16,17,18],[14,16,18]]],["Socket","030405s",[[-0.24045,0.71342,0.59757],[-0.21981,0.70986,0.59767],[-0.21473,0.70784,0.58384],[-0.2303,0.70938,0.56991],[-0.25095,0.71293,0.5698],[-0.25602,0.71495,0.58363],[-0.25945,0.79481,0.67609],[-0.11304,0.76959,0.67683],[-0.07704,0.75525,0.57876],[-0.18745,0.76613,0.47994],[-0.33387,0.79134,0.4792],[-0.36987,0.80568,0.57727],[-0.23855,0.91587,0.66606],[-0.09213,0.89066,0.6668],[-0.05613,0.87632,0.56873],[-0.16655,0.88719,0.46991],[-0.31296,0.91241,0.46917],[-0.34896,0.92675,0.56724],[-0.1957,0.97262,0.57609],[-0.17505,0.96907,0.5762],[-0.16998,0.96705,0.56237],[-0.18555,0.96858,0.54843],[-0.20619,0.97214,0.54833],[-0.21127,0.97416,0.56216]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Brow","191819s",[[-0.041,0.91584,0.79058],[-0.03302,0.92764,0.78136],[-0.041,0.92216,0.76742],[-0.04898,0.91036,0.77664],[-0.11695,0.97698,0.82353],[-0.09831,1.00529,0.79355],[-0.09305,0.97102,0.76447],[-0.11169,0.94271,0.79445],[-0.35418,0.98448,0.67778],[-0.32858,1.01131,0.64944],[-0.30582,0.97352,0.63422],[-0.33142,0.94669,0.66256],[-0.44495,0.91835,0.44649],[-0.43496,0.92756,0.43892],[-0.42505,0.91565,0.43751],[-0.43504,0.90644,0.44508]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[4,3,2],[4,2,1],[13,14,15],[13,15,16]]],["Zygomatic arch","232022s",[[-0.42,0.69635,0.31265],[-0.35251,0.77011,0.32193],[-0.42,0.82565,0.37135],[-0.48749,0.75189,0.36207],[-0.31665,0.57618,0.60575],[-0.25228,0.63141,0.62797],[-0.30535,0.66982,0.68625],[-0.36972,0.61459,0.66403],[-0.29706,0.49009,0.61606],[-0.26737,0.49394,0.63206],[-0.28294,0.48991,0.66194],[-0.31263,0.48606,0.64594]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Masseter","191819s",[[-0.387,0.78336,0.11067],[-0.28702,0.80921,0.20935],[-0.387,0.80664,0.31133],[-0.48698,0.78079,0.21265],[-0.35367,0.54962,0.11812],[-0.2307,0.56523,0.23814],[-0.34833,0.54038,0.36188],[-0.4713,0.52477,0.24186],[-0.26425,0.05698,0.12159],[-0.20459,0.06261,0.17965],[-0.25975,0.04102,0.23841],[-0.31941,0.03539,0.18035],[-0.19906,-0.09929,0.10682],[-0.16093,-0.0922,0.14604],[-0.19494,-0.11471,0.18318],[-0.23307,-0.1218,0.14396]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[4,3,2],[4,2,1],[13,14,15],[13,15,16]]],["Naris","030405s",[[-0.08952,0.56708,0.83538],[-0.08414,0.5634,0.82934],[-0.09065,0.5638,0.82329],[-0.09604,0.56749,0.82934],[-0.06386,0.64162,0.84264],[-0.03391,0.62111,0.809],[-0.07014,0.62338,0.77536],[-0.10009,0.64389,0.809],[-0.04335,0.7012,0.79471],[-0.03796,0.69751,0.78866],[-0.04448,0.69792,0.78262],[-0.04986,0.7016,0.78866]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Socket","030405s",[[0.24045,0.74742,0.59757],[0.25602,0.74895,0.58363],[0.25095,0.74693,0.5698],[0.2303,0.74338,0.56991],[0.21473,0.74184,0.58384],[0.21981,0.74386,0.59767],[0.25945,0.82881,0.67609],[0.36987,0.83968,0.57727],[0.33387,0.82534,0.4792],[0.18745,0.80013,0.47994],[0.07704,0.78925,0.57876],[0.11304,0.80359,0.67683],[0.23855,0.94987,0.66606],[0.34896,0.96075,0.56724],[0.31296,0.94641,0.46917],[0.16655,0.92119,0.46991],[0.05613,0.91032,0.56873],[0.09213,0.92466,0.6668],[0.1957,1.00662,0.57609],[0.21127,1.00816,0.56216],[0.20619,1.00614,0.54833],[0.18555,1.00258,0.54843],[0.16998,1.00105,0.56237],[0.17505,1.00307,0.5762]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Brow","191819s",[[0.041,0.91701,0.79083],[0.05079,0.91216,0.77785],[0.041,0.92099,0.76717],[0.03121,0.92584,0.78015],[0.11459,1.01678,0.82324],[0.11668,0.97863,0.79899],[0.09541,0.99922,0.76476],[0.09332,1.03737,0.78901],[0.35324,1.0256,0.67575],[0.33681,0.98275,0.66728],[0.30676,1.0004,0.63625],[0.32319,1.04325,0.64472],[0.44471,0.95458,0.44573],[0.43717,0.94097,0.44597],[0.42529,0.94742,0.43827],[0.43283,0.96103,0.43803]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[4,3,2],[4,2,1],[13,14,15],[13,15,16]]],["Zygomatic arch","232022s",[[0.42,0.73035,0.31265],[0.48749,0.78589,0.36207],[0.42,0.85965,0.37135],[0.35251,0.80411,0.32193],[0.31665,0.61018,0.60575],[0.36972,0.64859,0.66403],[0.30535,0.70382,0.68625],[0.25228,0.66541,0.62797],[0.29706,0.52409,0.61606],[0.31263,0.52006,0.64594],[0.28294,0.52391,0.66194],[0.26737,0.52794,0.63206]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Masseter","191819s",[[0.387,0.78336,0.11067],[0.48698,0.78079,0.21265],[0.387,0.80664,0.31133],[0.28702,0.80921,0.20935],[0.35367,0.54962,0.11812],[0.4713,0.52477,0.24186],[0.34833,0.54038,0.36188],[0.2307,0.56523,0.23814],[0.26425,0.05698,0.12159],[0.31941,0.03539,0.18035],[0.25975,0.04102,0.23841],[0.20459,0.06261,0.17965],[0.19906,-0.09929,0.10682],[0.23307,-0.1218,0.14396],[0.19494,-0.11471,0.18318],[0.16093,-0.0922,0.14604]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[4,3,2],[4,2,1],[13,14,15],[13,15,16]]],["Naris","030405s",[[0.08952,0.58408,0.83538],[0.09604,0.58449,0.82934],[0.09065,0.5808,0.82329],[0.08414,0.5804,0.82934],[0.06386,0.65862,0.84264],[0.10009,0.66089,0.809],[0.07014,0.64038,0.77536],[0.03391,0.63811,0.809],[0.04335,0.7182,0.79471],[0.04986,0.7186,0.78866],[0.04448,0.71492,0.78262],[0.03796,0.71451,0.78866]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Receding gum","3B1A19w",[[-0.297,0.3554,0.53312],[-0.26305,0.39484,0.50868],[-0.297,0.4366,0.52888],[-0.33095,0.39716,0.55332],[-0.20571,0.36592,0.67142],[-0.17931,0.40129,0.64184],[-0.21009,0.44018,0.66088],[-0.23649,0.40481,0.69046],[-0.08479,0.40314,0.78007],[-0.06713,0.43811,0.73861],[-0.09341,0.48177,0.76423],[-0.11107,0.4468,0.80569],[0.00204,0.42053,0.80141],[0.00035,0.4466,0.76446],[-0.00204,0.48347,0.79059],[-0.00035,0.4574,0.82754],[0.09246,0.4309,0.77614],[0.077,0.44882,0.75247],[0.08574,0.47707,0.76816],[0.1012,0.45915,0.79183],[0.21031,0.434,0.67143],[0.18796,0.45454,0.64961],[0.20549,0.48558,0.66087],[0.22784,0.46504,0.68269],[0.29763,0.40155,0.53736],[0.27732,0.42006,0.51907],[0.29637,0.44645,0.52464],[0.31668,0.42794,0.54293]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[17,18,22],[17,22,21],[18,19,22],[19,23,22],[19,20,24],[19,24,23],[20,17,24],[17,21,24],[21,22,25],[22,26,25],[22,23,27],[22,27,26],[23,24,27],[24,28,27],[24,21,25],[24,25,28],[4,3,2],[4,2,1],[25,26,27],[25,27,28]]],["Labial ridge","302522s",[[-0.297,0.39176,0.54125],[-0.25786,0.43543,0.50806],[-0.297,0.48624,0.52875],[-0.33614,0.44257,0.56194],[-0.1777,0.41665,0.71125],[-0.14491,0.4573,0.67416],[-0.1787,0.50626,0.69795],[-0.21149,0.4656,0.73504],[-0.05527,0.43956,0.79935],[-0.04444,0.47157,0.75172],[-0.06353,0.5193,0.77945],[-0.07436,0.48728,0.82708],[0.06564,0.47239,0.79914],[0.04845,0.49597,0.75622],[0.05316,0.54204,0.77966],[0.07035,0.51846,0.82258],[0.18265,0.46721,0.71367],[0.15458,0.48893,0.68402],[0.17375,0.52941,0.69553],[0.20182,0.50769,0.72518],[0.30124,0.43812,0.5433],[0.27237,0.45886,0.51925],[0.29276,0.49588,0.5267],[0.32163,0.47514,0.55075]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[17,18,22],[17,22,21],[18,19,22],[19,23,22],[19,20,24],[19,24,23],[20,17,24],[17,21,24],[4,3,2],[4,2,1],[21,22,23],[21,23,24]]],["Fang","8D7756t",[[-0.29403,0.40738,0.52119],[-0.28036,0.41403,0.54391],[-0.3077,0.41466,0.54372],[-0.29643,0.31333,0.55409],[-0.28523,0.31216,0.57424],[-0.30803,0.30866,0.57349],[-0.26839,0.25027,0.51147],[-0.2671,0.24928,0.51327],[-0.26938,0.24857,0.51289]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","C4AC7Ct",[[-0.22869,0.41001,0.62929],[-0.21977,0.4165,0.64339],[-0.23761,0.41509,0.64396],[-0.22197,0.33793,0.66124],[-0.21425,0.33861,0.67421],[-0.22859,0.33384,0.67419],[-0.18838,0.29273,0.62006],[-0.18688,0.29196,0.6218],[-0.18898,0.29081,0.62141]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","AB9065t",[[-0.19602,0.42015,0.6644],[-0.18181,0.42535,0.68851],[-0.21023,0.42377,0.68879],[-0.18644,0.25327,0.69771],[-0.1743,0.25404,0.71843],[-0.19805,0.25041,0.71855],[-0.15292,0.14046,0.66444],[-0.15163,0.14003,0.66645],[-0.15396,0.13938,0.66635]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","A58763t",[[-0.16335,0.43686,0.70141],[-0.14986,0.44784,0.72234],[-0.17684,0.44457,0.72376],[-0.15386,0.3724,0.73364],[-0.14184,0.37472,0.75309],[-0.16341,0.36682,0.75378],[-0.12276,0.33105,0.70293],[-0.1212,0.33039,0.70467],[-0.12327,0.32917,0.70436]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","8D7756t",[[-0.13068,0.45467,0.73149],[-0.11875,0.46179,0.751],[-0.14261,0.45988,0.75159],[-0.12232,0.35983,0.76404],[-0.11193,0.36106,0.78134],[-0.13171,0.35688,0.7817],[-0.09709,0.29876,0.73462],[-0.09569,0.29811,0.7365],[-0.09797,0.29728,0.73633]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","C4AC7Ct",[[-0.06534,0.44768,0.77208],[-0.05497,0.45454,0.78869],[-0.07571,0.45438,0.78875],[-0.06468,0.37634,0.80407],[-0.05589,0.37659,0.81921],[-0.07336,0.37535,0.81924],[-0.05682,0.33268,0.77912],[-0.05553,0.33158,0.78085],[-0.05793,0.33125,0.78073]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","AB9065t",[[-0.03267,0.44922,0.77788],[-0.01926,0.4551,0.80038],[-0.04608,0.45603,0.80012],[-0.03664,0.34416,0.81071],[-0.02551,0.3438,0.83045],[-0.04816,0.34454,0.83022],[-0.03846,0.27646,0.79155],[-0.0373,0.27556,0.79347],[-0.03972,0.27563,0.79345]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","A58763t",[[0.0,0.46133,0.78276],[0.01241,0.46865,0.80313],[-0.01241,0.47102,0.80211],[-0.00773,0.39427,0.81485],[0.00196,0.39317,0.83352],[-0.01881,0.39655,0.83262],[-0.01845,0.35389,0.79783],[-0.01753,0.35248,0.79957],[-0.01989,0.35305,0.7996]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","8D7756t",[[0.03267,0.47449,0.78329],[0.04187,0.48073,0.79825],[0.02347,0.48338,0.79684],[0.02256,0.42098,0.81474],[0.02906,0.41896,0.82892],[0.01408,0.42362,0.82772],[0.00505,0.39064,0.79177],[0.00561,0.38884,0.79328],[0.00343,0.3899,0.79342]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","786244t",[[0.06534,0.47414,0.77232],[0.07518,0.47846,0.78895],[0.0555,0.4806,0.78825],[0.0544,0.38423,0.80453],[0.06203,0.38229,0.81928],[0.0457,0.38584,0.81871],[0.03285,0.32785,0.77901],[0.03371,0.32646,0.7808],[0.03143,0.32727,0.78089]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","C4AC7Ct",[[0.09801,0.45974,0.75313],[0.11105,0.46698,0.77474],[0.08497,0.46983,0.77356],[0.08901,0.39078,0.78537],[0.09874,0.38715,0.80494],[0.07739,0.39301,0.80411],[0.06589,0.34753,0.76012],[0.06659,0.34582,0.76169],[0.06439,0.34681,0.76188]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","AB9065t",[[0.13068,0.45489,0.73035],[0.14358,0.46033,0.75206],[0.11778,0.46165,0.75168],[0.12487,0.3501,0.76312],[0.13532,0.34753,0.78208],[0.11378,0.35089,0.78188],[0.1031,0.28178,0.7346],[0.10409,0.28044,0.73636],[0.10176,0.2811,0.7365]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","A58763t",[[0.16335,0.46114,0.70557],[0.17301,0.46756,0.72103],[0.15369,0.46781,0.72092],[0.16232,0.39348,0.73747],[0.17026,0.39065,0.75144],[0.15418,0.39343,0.75161],[0.14351,0.35149,0.70298],[0.14443,0.3497,0.70433],[0.14213,0.35041,0.70465]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","8D7756t",[[0.19602,0.47148,0.66602],[0.20885,0.47608,0.68777],[0.18319,0.47541,0.68791],[0.20023,0.31638,0.69907],[0.21118,0.31486,0.71771],[0.18953,0.31578,0.71791],[0.1848,0.21222,0.66446],[0.18598,0.21122,0.66633],[0.18358,0.21153,0.66644]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","786244t",[[0.22869,0.46576,0.6249],[0.24137,0.47372,0.64551],[0.21601,0.4715,0.64623],[0.23742,0.37688,0.65756],[0.24888,0.37452,0.6756],[0.2274,0.37492,0.67648],[0.22509,0.31849,0.62002],[0.22632,0.317,0.62148],[0.22393,0.31727,0.62177]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","AB9065t",[[0.29403,0.43647,0.52505],[0.30405,0.44245,0.54154],[0.28401,0.44002,0.54223],[0.30794,0.33141,0.55753],[0.31719,0.32958,0.57173],[0.30016,0.32935,0.57256],[0.29519,0.26254,0.51146],[0.29649,0.26111,0.51293],[0.29409,0.26132,0.51324]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Lid-1":[[-0.211,8.966000000000001,0.72],[["Retracted lid","211B1Cs",[[-0.142,0.05977,0.05012],[-0.142,0.06747,0.04835],[-0.142,0.07475,0.03833],[-0.142,0.07361,0.02259],[-0.142,0.0631,0.01937],[-0.142,0.06124,0.03392],[-0.142,0.05453,0.0439],[-0.071,0.07765,0.09247],[-0.071,0.09146,0.0863],[-0.071,0.10932,0.06415],[-0.071,0.11565,0.03105],[-0.071,0.10503,0.0282],[-0.071,0.09434,0.06174],[-0.071,0.07511,0.08409],[0.0,0.07723,0.11073],[0.0,0.09421,0.10356],[0.0,0.11786,0.07739],[0.0,0.12871,0.03726],[0.0,0.11815,0.0342],[0.0,0.10221,0.07537],[0.0,0.07615,0.10164],[0.071,0.06863,0.09935],[0.071,0.08296,0.09451],[0.071,0.10281,0.07413],[0.071,0.11223,0.04177],[0.071,0.10192,0.03793],[0.071,0.08813,0.07032],[0.071,0.06688,0.09077],[0.142,0.04935,0.0604],[0.142,0.05724,0.0601],[0.142,0.06627,0.05162],[0.142,0.06809,0.03595],[0.142,0.05836,0.03082],[0.142,0.05382,0.04476],[0.142,0.04536,0.05331]],[[1,9,2],[1,8,9],[2,9,3],[3,9,10],[3,11,4],[3,10,11],[4,11,5],[5,11,12],[5,13,6],[5,12,13],[6,13,7],[7,13,14],[7,8,1],[7,14,8],[8,15,9],[9,15,16],[9,17,10],[9,16,17],[10,17,11],[11,17,18],[11,19,12],[11,18,19],[12,19,13],[13,19,20],[13,21,14],[13,20,21],[14,21,8],[8,21,15],[15,23,16],[15,22,23],[16,23,17],[17,23,24],[17,25,18],[17,24,25],[18,25,19],[19,25,26],[19,27,20],[19,26,27],[20,27,21],[21,27,28],[21,22,15],[21,28,22],[22,29,23],[23,29,30],[23,31,24],[23,30,31],[24,31,25],[25,31,32],[25,33,26],[25,32,33],[26,33,27],[27,33,34],[27,35,28],[27,34,35],[28,35,22],[22,35,29],[6,7,1],[1,2,3],[3,4,5],[5,6,1],[1,3,5],[30,29,35],[34,33,32],[30,35,34],[32,31,30],[34,32,30]]]]],"Lid1":[[0.211,9.0,0.72],[["Retracted lid","211B1Cs",[[-0.142,0.04935,0.0604],[-0.142,0.05724,0.0601],[-0.142,0.06627,0.05162],[-0.142,0.06809,0.03595],[-0.142,0.05836,0.03082],[-0.142,0.05382,0.04476],[-0.142,0.04536,0.05331],[-0.071,0.06863,0.09935],[-0.071,0.08296,0.09451],[-0.071,0.10281,0.07413],[-0.071,0.11223,0.04177],[-0.071,0.10192,0.03793],[-0.071,0.08813,0.07032],[-0.071,0.06688,0.09077],[0.0,0.07723,0.11073],[0.0,0.09421,0.10356],[0.0,0.11786,0.07739],[0.0,0.12871,0.03726],[0.0,0.11815,0.0342],[0.0,0.10221,0.07537],[0.0,0.07615,0.10164],[0.071,0.07765,0.09247],[0.071,0.09146,0.0863],[0.071,0.10932,0.06415],[0.071,0.11565,0.03105],[0.071,0.10503,0.0282],[0.071,0.09434,0.06174],[0.071,0.07511,0.08409],[0.142,0.05977,0.05012],[0.142,0.06747,0.04835],[0.142,0.07475,0.03833],[0.142,0.07361,0.02259],[0.142,0.0631,0.01937],[0.142,0.06124,0.03392],[0.142,0.05453,0.0439]],[[1,9,2],[1,8,9],[2,9,3],[3,9,10],[3,11,4],[3,10,11],[4,11,5],[5,11,12],[5,13,6],[5,12,13],[6,13,7],[7,13,14],[7,8,1],[7,14,8],[8,15,9],[9,15,16],[9,17,10],[9,16,17],[10,17,11],[11,17,18],[11,19,12],[11,18,19],[12,19,13],[13,19,20],[13,21,14],[13,20,21],[14,21,8],[8,21,15],[15,23,16],[15,22,23],[16,23,17],[17,23,24],[17,25,18],[17,24,25],[18,25,19],[19,25,26],[19,27,20],[19,26,27],[20,27,21],[21,27,28],[21,22,15],[21,28,22],[22,29,23],[23,29,30],[23,31,24],[23,30,31],[24,31,25],[25,31,32],[25,33,26],[25,32,33],[26,33,27],[27,33,34],[27,35,28],[27,34,35],[28,35,22],[22,35,29],[6,7,1],[1,2,3],[3,4,5],[5,6,1],[1,3,5],[30,29,35],[34,33,32],[30,35,34],[32,31,30],[34,32,30]]]]],"Gaze":[[0,8.99,0.81],[["Clouded cornea","78725Et",[[-0.207,-0.03848,0.00334],[-0.20232,-0.03848,0.00172],[-0.20411,-0.03848,-0.00089],[-0.20989,-0.03848,-0.00089],[-0.21168,-0.03848,0.00172],[-0.207,-0.017,0.014],[-0.18098,-0.017,0.00502],[-0.19092,-0.017,-0.00952],[-0.22308,-0.017,-0.00952],[-0.23302,-0.017,0.00502],[-0.207,0.00448,0.00334],[-0.20232,0.00448,0.00172],[-0.20411,0.00448,-0.00089],[-0.20989,0.00448,-0.00089],[-0.21168,0.00448,0.00172]],[[1,2,7],[1,7,6],[2,3,7],[3,8,7],[3,4,9],[3,9,8],[4,5,9],[5,10,9],[5,1,6],[5,6,10],[6,7,11],[7,12,11],[7,8,13],[7,13,12],[8,9,13],[9,14,13],[9,10,15],[9,15,14],[10,6,15],[6,11,15],[1,5,4],[4,3,2],[4,2,1],[15,11,12],[12,13,14],[12,14,15]]],["Pin light","FFF4D1*",[-0.215,-0.009,0.018],[0.012,0.014,0.008],[1.0,0.0,0.0,0.0,1.0,0.0]],["Clouded cornea","78725Et",[[0.207,-1e-05,0.00334],[0.2107,-1e-05,0.00172],[0.20929,-1e-05,-0.00089],[0.20471,-1e-05,-0.00089],[0.2033,-1e-05,0.00172],[0.207,0.017,0.014],[0.2276,0.017,0.00502],[0.21973,0.017,-0.00952],[0.19427,0.017,-0.00952],[0.1864,0.017,0.00502],[0.207,0.03401,0.00334],[0.2107,0.03401,0.00172],[0.20929,0.03401,-0.00089],[0.20471,0.03401,-0.00089],[0.2033,0.03401,0.00172]],[[1,2,7],[1,7,6],[2,3,7],[3,8,7],[3,4,9],[3,9,8],[4,5,9],[5,10,9],[5,1,6],[5,6,10],[6,7,11],[7,12,11],[7,8,13],[7,13,12],[8,9,13],[9,14,13],[9,10,15],[9,15,14],[10,6,15],[6,11,15],[1,5,4],[4,3,2],[4,2,1],[15,11,12],[12,13,14],[12,14,15]]],["Pin light","FFF4D1*",[0.199,0.025,0.018],[0.012,0.014,0.008],[1.0,0.0,0.0,0.0,1.0,0.0]]]],"Jaw":[[0,8.663,0.688],[["Mandible","191819s",[[-0.02298,-0.74958,0.14459],[0.0241,-0.74006,0.12086],[0.04594,-0.73716,0.06359],[0.02973,-0.75079,0.00631],[-0.01502,-0.73442,-0.01741],[-0.0621,-0.74394,0.00631],[-0.08394,-0.74684,0.06359],[-0.06773,-0.73321,0.12086],[-0.00312,-0.56543,0.26606],[0.15098,-0.54881,0.19137],[0.21663,-0.56014,0.01106],[0.15539,-0.56074,-0.16925],[0.00312,-0.54857,-0.24394],[-0.15098,-0.56519,-0.16925],[-0.21663,-0.55386,0.01106],[-0.15539,-0.55326,0.19137],[0.01223,-0.4959,0.24558],[0.20268,-0.48004,0.15742],[0.27968,-0.49477,-0.05542],[0.19812,-0.4898,-0.26826],[0.00577,-0.4821,-0.35642],[-0.18468,-0.49796,-0.26826],[-0.26168,-0.48323,-0.05542],[-0.18012,-0.4882,0.15742],[0.008,-0.3975,0.10398],[0.19861,-0.38566,0.03661],[0.27288,-0.40229,-0.12602],[0.1873,-0.39061,-0.28866],[-0.008,-0.3905,-0.35602],[-0.19861,-0.40234,-0.28866],[-0.27288,-0.38571,-0.12602],[-0.1873,-0.39739,0.03661]],[[1,2,10],[1,10,9],[2,3,10],[3,11,10],[3,4,12],[3,12,11],[4,5,12],[5,13,12],[5,6,14],[5,14,13],[6,7,14],[7,15,14],[7,8,16],[7,16,15],[8,1,16],[1,9,16],[9,10,17],[10,18,17],[10,11,19],[10,19,18],[11,12,19],[12,20,19],[12,13,21],[12,21,20],[13,14,21],[14,22,21],[14,15,23],[14,23,22],[15,16,23],[16,24,23],[16,9,17],[16,17,24],[17,18,26],[17,26,25],[18,19,26],[19,27,26],[19,20,28],[19,28,27],[20,21,28],[21,29,28],[21,22,30],[21,30,29],[22,23,30],[23,31,30],[23,24,32],[23,32,31],[24,17,32],[17,25,32],[1,8,7],[7,6,5],[5,4,3],[3,2,1],[1,7,5],[5,3,1],[32,25,26],[26,27,28],[28,29,30],[30,31,32],[32,26,28],[28,30,32]]],["Jaw hinge","191819s",[[-0.297,0.06345,-0.40996],[-0.2316,0.05635,-0.3625],[-0.25658,0.05568,-0.28533],[-0.33742,0.06236,-0.28509],[-0.3624,0.06717,-0.36212],[-0.31316,-0.13104,-0.4319],[-0.22838,-0.10792,-0.37731],[-0.25778,-0.08491,-0.28083],[-0.36073,-0.09381,-0.2758],[-0.39495,-0.12232,-0.36917],[-0.24115,-0.54258,-0.26633],[-0.15368,-0.47101,-0.23854],[-0.19103,-0.39943,-0.15472],[-0.30158,-0.42676,-0.13071],[-0.33255,-0.51523,-0.19969],[-0.09484,-0.5937,0.0954],[-0.05138,-0.54022,0.08748],[-0.08203,-0.48368,0.11344],[-0.14442,-0.5022,0.13741],[-0.15233,-0.5702,0.12626]],[[1,2,7],[1,7,6],[2,3,7],[3,8,7],[3,4,9],[3,9,8],[4,5,9],[5,10,9],[5,1,6],[5,6,10],[6,7,11],[7,12,11],[7,8,13],[7,13,12],[8,9,13],[9,14,13],[9,10,15],[9,15,14],[10,6,15],[6,11,15],[11,12,17],[11,17,16],[12,13,17],[13,18,17],[13,14,19],[13,19,18],[14,15,19],[15,20,19],[15,11,16],[15,16,20],[1,5,4],[4,3,2],[4,2,1],[20,16,17],[17,18,19],[17,19,20]]],["Jaw hinge","191819s",[[0.297,0.06345,-0.40996],[0.3624,0.06717,-0.36212],[0.33742,0.06236,-0.28509],[0.25658,0.05568,-0.28533],[0.2316,0.05635,-0.3625],[0.31316,-0.13104,-0.4319],[0.39495,-0.12232,-0.36917],[0.36073,-0.09381,-0.2758],[0.25778,-0.08491,-0.28083],[0.22838,-0.10792,-0.37731],[0.24115,-0.54258,-0.26633],[0.33255,-0.51523,-0.19969],[0.30158,-0.42676,-0.13071],[0.19103,-0.39943,-0.15472],[0.15368,-0.47101,-0.23854],[0.09484,-0.5937,0.0954],[0.15233,-0.5702,0.12626],[0.14442,-0.5022,0.13741],[0.08203,-0.48368,0.11344],[0.05138,-0.54022,0.08748]],[[1,2,7],[1,7,6],[2,3,7],[3,8,7],[3,4,9],[3,9,8],[4,5,9],[5,10,9],[5,1,6],[5,6,10],[6,7,11],[7,12,11],[7,8,13],[7,13,12],[8,9,13],[9,14,13],[9,10,15],[9,15,14],[10,6,15],[6,11,15],[11,12,17],[11,17,16],[12,13,17],[13,18,17],[13,14,19],[13,19,18],[14,15,19],[15,20,19],[15,11,16],[15,16,20],[1,5,4],[4,3,2],[4,2,1],[20,16,17],[17,18,19],[17,19,20]]],["Receding gum","3B1A19w",[[-0.247,-0.41118,-0.06743],[-0.2113,-0.36614,-0.06879],[-0.247,-0.33682,-0.03457],[-0.2827,-0.38186,-0.03321],[-0.17141,-0.46434,0.06082],[-0.14275,-0.42034,0.05277],[-0.17439,-0.39364,0.08606],[-0.20305,-0.43764,0.09411],[-0.07189,-0.48418,0.15826],[-0.05079,-0.43434,0.14025],[-0.07631,-0.40779,0.18382],[-0.09741,-0.45763,0.20183],[-0.00325,-0.48788,0.17962],[0.0015,-0.4457,0.16393],[0.00325,-0.43012,0.20638],[-0.0015,-0.4723,0.22207],[0.06983,-0.48374,0.16117],[0.06119,-0.45216,0.15421],[0.07837,-0.44157,0.18091],[0.08701,-0.47315,0.18787],[0.16492,-0.46173,0.06481],[0.15359,-0.42648,0.05958],[0.18088,-0.41437,0.08207],[0.19221,-0.44962,0.0873],[0.23804,-0.46097,-0.05601],[0.22905,-0.42974,-0.06185],[0.25596,-0.41903,-0.04599],[0.26495,-0.45026,-0.04015]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[17,18,22],[17,22,21],[18,19,22],[19,23,22],[19,20,24],[19,24,23],[20,17,24],[17,21,24],[21,22,25],[22,26,25],[22,23,27],[22,27,26],[23,24,27],[24,28,27],[24,21,25],[24,25,28],[4,3,2],[4,2,1],[25,26,27],[25,27,28]]],["Labial ridge","302522s",[[-0.247,-0.46181,-0.06321],[-0.20605,-0.40871,-0.06991],[-0.247,-0.37219,-0.03079],[-0.28795,-0.42529,-0.02409],[-0.14838,-0.516,0.09346],[-0.11266,-0.46391,0.08276],[-0.14802,-0.43102,0.12486],[-0.18374,-0.48311,0.13556],[-0.04856,-0.54357,0.17413],[-0.03374,-0.49198,0.1511],[-0.05024,-0.46526,0.20035],[-0.06506,-0.51685,0.22338],[0.04617,-0.52954,0.1741],[0.03618,-0.48204,0.15573],[0.05263,-0.46131,0.20038],[0.06262,-0.50882,0.21875],[0.13933,-0.52319,0.10008],[0.12482,-0.48042,0.0901],[0.15707,-0.46292,0.11824],[0.17158,-0.50568,0.12822],[0.23799,-0.51099,-0.0545],[0.22297,-0.4714,-0.06146],[0.25601,-0.45501,-0.0395],[0.27103,-0.4946,-0.03254]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[17,18,22],[17,22,21],[18,19,22],[19,23,22],[19,20,24],[19,24,23],[20,17,24],[17,21,24],[4,3,2],[4,2,1],[21,22,23],[21,23,24]]],["Fang","AB9065t",[[-0.23475,-0.40174,-0.01244],[-0.22108,-0.39384,-0.03476],[-0.24841,-0.39449,-0.03498],[-0.23734,-0.30285,0.01677],[-0.22572,-0.30777,-0.00256],[-0.24849,-0.30408,-0.0034],[-0.20992,-0.24835,-0.04902],[-0.20896,-0.25012,-0.05037],[-0.21124,-0.2494,-0.05077]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","8D7756t",[[-0.17362,-0.44789,0.08192],[-0.1647,-0.44246,0.06738],[-0.18253,-0.44093,0.06804],[-0.16594,-0.3715,0.11209],[-0.15943,-0.37562,0.09909],[-0.1737,-0.37065,0.09915],[-0.13443,-0.33099,0.05748],[-0.13387,-0.33295,0.05616],[-0.13596,-0.33178,0.05577]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","786244t",[[-0.14305,-0.44804,0.12726],[-0.12885,-0.44404,0.10293],[-0.15725,-0.44226,0.10329],[-0.13287,-0.29109,0.15601],[-0.12134,-0.294,0.13514],[-0.14505,-0.29014,0.13533],[-0.10187,-0.19126,0.09981],[-0.10086,-0.19239,0.09793],[-0.10318,-0.19172,0.09782]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","C4AC7Ct",[[-0.11248,-0.44945,0.15658],[-0.09902,-0.44108,0.13446],[-0.12595,-0.43751,0.13616],[-0.10098,-0.37689,0.1866],[-0.09169,-0.3823,0.16629],[-0.11311,-0.37405,0.1673],[-0.07362,-0.34073,0.13414],[-0.07317,-0.34265,0.13273],[-0.07522,-0.34139,0.13244]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","AB9065t",[[-0.08192,-0.46007,0.17926],[-0.06999,-0.45448,0.15926],[-0.09384,-0.45239,0.15996],[-0.07256,-0.36343,0.20882],[-0.06325,-0.3661,0.19108],[-0.08302,-0.36193,0.19158],[-0.05079,-0.30747,0.1614],[-0.04992,-0.30895,0.15968],[-0.0522,-0.30814,0.15954]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","A58763t",[[-0.05135,-0.4792,0.19225],[-0.04229,-0.47416,0.17735],[-0.06041,-0.47308,0.17776],[-0.04557,-0.39365,0.2223],[-0.03831,-0.395,0.20887],[-0.05346,-0.39274,0.20919],[-0.03193,-0.34474,0.181],[-0.03096,-0.34619,0.17931],[-0.03331,-0.3456,0.1792]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","8D7756t",[[-0.02079,-0.48535,0.20226],[-0.01041,-0.47831,0.18572],[-0.03116,-0.47805,0.18584],[-0.01969,-0.40943,0.23238],[-0.01102,-0.40972,0.21717],[-0.02852,-0.40893,0.21727],[-0.01569,-0.36783,0.19313],[-0.01455,-0.36917,0.19146],[-0.01697,-0.36898,0.19141]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","786244t",[[0.00978,-0.47481,0.2074],[0.0232,-0.46736,0.18537],[-0.00363,-0.46828,0.18508],[0.00593,-0.37201,0.2367],[0.01744,-0.37107,0.2172],[-0.00518,-0.37245,0.21695],[2e-05,-0.31092,0.19581],[0.0013,-0.31171,0.19391],[-0.00111,-0.31194,0.19392]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","C4AC7Ct",[[0.04035,-0.47169,0.19949],[0.05275,-0.46117,0.18057],[0.02794,-0.46359,0.17941],[0.032,-0.40053,0.22964],[0.04312,-0.39826,0.21189],[0.0226,-0.40292,0.21094],[0.01723,-0.36356,0.18615],[0.01874,-0.36444,0.18447],[0.01646,-0.36526,0.18461]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","AB9065t",[[0.07091,-0.47965,0.18308],[0.08018,-0.47356,0.16811],[0.06165,-0.47543,0.16748],[0.06027,-0.38413,0.21296],[0.06844,-0.38276,0.19959],[0.05309,-0.38616,0.19911],[0.03814,-0.328,0.16934],[0.03957,-0.32862,0.16748],[0.03729,-0.32946,0.1676]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Incisor","A58763t",[[0.10148,-0.48912,0.1625],[0.11131,-0.48189,0.1469],[0.09165,-0.48416,0.14604],[0.09019,-0.40296,0.19244],[0.09893,-0.40131,0.17828],[0.08289,-0.40599,0.17771],[0.06358,-0.35439,0.14486],[0.06506,-0.35503,0.14305],[0.06289,-0.35608,0.14325]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","786244t",[[0.16261,-0.46067,0.10563],[0.17885,-0.45452,0.07816],[0.14637,-0.45564,0.07794],[0.15701,-0.30303,0.13406],[0.17082,-0.30259,0.11036],[0.14362,-0.30618,0.11032],[0.12917,-0.20343,0.07375],[0.13045,-0.20398,0.07177],[0.12811,-0.20458,0.07189]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","C4AC7Ct",[[0.19318,-0.45615,0.05382],[0.20284,-0.44888,0.03874],[0.18351,-0.449,0.03869],[0.19264,-0.38479,0.08402],[0.2006,-0.38529,0.06979],[0.18479,-0.38924,0.07043],[0.16693,-0.34925,0.02653],[0.16837,-0.35038,0.02494],[0.16617,-0.35127,0.02543]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Fang","A58763t",[[0.25431,-0.45716,-0.05191],[0.26696,-0.45066,-0.07304],[0.24166,-0.44798,-0.07202],[0.26492,-0.36796,-0.0225],[0.27451,-0.37083,-0.04153],[0.25312,-0.37223,-0.03995],[0.24398,-0.32106,-0.08954],[0.24516,-0.32243,-0.09116],[0.24282,-0.32285,-0.09067]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Arm-1":[[-0.89,7.47,0],[["Humerus","191819s",[[0.0,-2.681,0.0645],[0.07928,-2.681,0.03427],[0.07089,-2.681,-0.05543],[0.0,-2.681,-0.1195],[-0.07487,-2.681,-0.05773],[-0.08326,-2.681,0.03657],[-0.005,-2.47,0.12304],[0.11472,-2.47,0.04812],[0.10157,-2.47,-0.10453],[-0.005,-2.47,-0.19896],[-0.12604,-2.47,-0.11288],[-0.13918,-2.47,0.05647],[-0.031,-1.91,0.17003],[0.08091,-1.91,0.10061],[0.06878,-1.91,-0.03761],[-0.031,-1.91,-0.10397],[-0.12867,-1.91,-0.03639],[-0.1408,-1.91,0.09939],[-0.065,-1.19,0.22687],[0.08082,-1.19,0.12569],[0.08443,-1.19,-0.07177],[-0.065,-1.19,-0.15913],[-0.2067,-1.19,-0.06731],[-0.20309,-1.19,0.12123],[-0.047,-0.344,0.25808],[0.13856,-0.344,0.12713],[0.1553,-0.344,-0.1028],[-0.047,-0.344,-0.21192],[-0.25808,-0.344,-0.10787],[-0.24134,-0.344,0.1322],[0.041,0.107,0.25527],[0.23065,0.107,0.12249],[0.24154,0.107,-0.09678],[0.041,0.107,-0.19473],[-0.16946,0.107,-0.10251],[-0.15857,0.107,0.12822],[0.104,0.261,0.08271],[0.14358,0.261,0.03085],[0.15689,0.261,-0.03854],[0.104,0.261,-0.06129],[0.04658,0.261,-0.04115],[0.0599,0.261,0.03346]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[25,26,32],[25,32,31],[26,27,32],[27,33,32],[27,28,34],[27,34,33],[28,29,34],[29,35,34],[29,30,36],[29,36,35],[30,25,36],[25,31,36],[31,32,37],[32,38,37],[32,33,39],[32,39,38],[33,34,39],[34,40,39],[34,35,41],[34,41,40],[35,36,41],[36,42,41],[36,31,37],[36,37,42],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[42,37,38],[38,39,40],[40,41,42],[38,40,42]]]]],"Wrist-1":[[-0.89,4.92,0],[["Radius and ulna","191819s",[[0.0,-3.17,0.08293],[0.06533,-3.17,0.06722],[0.05414,-3.17,-0.00876],[0.0,-3.17,-0.05907],[-0.04552,-3.17,-0.00378],[-0.05671,-3.17,0.06224],[0.007,-2.908,0.10075],[0.09404,-2.908,0.06675],[0.08363,-2.908,-0.02674],[0.007,-2.908,-0.09525],[-0.07744,-2.908,-0.03125],[-0.08784,-2.908,0.07126],[0.031,-2.186,0.12142],[0.09935,-2.186,0.07746],[0.08982,-2.186,-0.01396],[0.031,-2.186,-0.07258],[-0.03748,-2.186,-0.01954],[-0.04701,-2.186,0.08304],[0.012,-1.263,0.12239],[0.11911,-1.263,0.05984],[0.12325,-1.263,-0.06223],[0.012,-1.263,-0.11561],[-0.09393,-1.263,-0.05916],[-0.08979,-1.263,0.05677],[-0.029,-0.55,0.18361],[0.1118,-0.55,0.09179],[0.13381,-0.55,-0.0845],[-0.029,-0.55,-0.16839],[-0.19131,-0.55,-0.08421],[-0.1693,-0.55,0.0915],[0.0,-0.092,0.14797],[0.09794,-0.092,0.04955],[0.11779,-0.092,-0.11501],[0.0,-0.092,-0.19403],[-0.12896,-0.092,-0.12145],[-0.10911,-0.092,0.05599],[0.0,0.146,0.03427],[0.03538,0.146,-0.01307],[0.04616,0.146,-0.06515],[0.0,0.146,-0.07773],[-0.05295,0.146,-0.06907],[-0.04217,0.146,-0.00915]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[25,26,32],[25,32,31],[26,27,32],[27,33,32],[27,28,34],[27,34,33],[28,29,34],[29,35,34],[29,30,36],[29,36,35],[30,25,36],[25,31,36],[31,32,37],[32,38,37],[32,33,39],[32,39,38],[33,34,39],[34,40,39],[34,35,41],[34,41,40],[35,36,41],[36,42,41],[36,31,37],[36,37,42],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[42,37,38],[38,39,40],[40,41,42],[38,40,42]]],["Olecranon","232022s",[[0.0,0.12363,-0.14109],[0.07434,0.0809,-0.01929],[-0.07434,0.08947,-0.01662],[-0.01686,-0.15092,-0.19886],[0.03724,-0.15823,-0.1084],[-0.06838,-0.15585,-0.10675],[-0.02361,-0.87753,-0.16096],[0.00934,-0.87521,-0.10605],[-0.05473,-0.87526,-0.10499],[-0.01315,-2.25448,-0.05999],[-0.00513,-2.25371,-0.04664],[-0.02072,-2.25381,-0.04638]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[7,8,11],[7,11,10],[8,9,11],[9,12,11],[9,7,10],[9,10,12],[3,2,1],[10,11,12]]]]],"Claw-1":[[-0.89,1.88,0],[["Palm","191819s",[[-0.024,-0.824,0.06892],[0.1039,-0.824,0.02984],[0.11899,-0.824,-0.03855],[-0.024,-0.824,-0.06708],[-0.1663,-0.824,-0.03816],[-0.15121,-0.824,0.02945],[-0.008,-0.626,0.11319],[0.1985,-0.626,0.05372],[0.21728,-0.626,-0.06057],[-0.008,-0.626,-0.10881],[-0.22759,-0.626,-0.05728],[-0.2088,-0.626,0.05043],[0.0,-0.467,0.10123],[0.16994,-0.467,0.04562],[0.19149,-0.467,-0.04606],[0.0,-0.467,-0.09077],[-0.19898,-0.467,-0.05038],[-0.17744,-0.467,0.04994],[0.0,-0.228,0.11479],[0.11479,-0.228,0.04877],[0.13255,-0.228,-0.05703],[0.0,-0.228,-0.10121],[-0.13636,-0.228,-0.05923],[-0.11859,-0.228,0.05097],[0.0,0.116,0.07937],[0.05325,0.116,0.02674],[0.06403,0.116,-0.03297],[0.0,0.116,-0.05063],[-0.07319,0.116,-0.03826],[-0.06241,0.116,0.03203]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[30,25,26],[26,27,28],[28,29,30],[26,28,30]]],["Thumb","232022s",[[0.047,-0.24093,-0.05148],[0.10663,-0.16172,0.01135],[0.047,-0.19307,0.10748],[-0.01263,-0.27228,0.04465],[0.32058,-0.50658,0.04631],[0.37432,-0.4514,0.09904],[0.31742,-0.46542,0.17169],[0.26368,-0.5206,0.11896],[0.41789,-0.77208,0.15963],[0.47397,-0.75327,0.21439],[0.41611,-0.73792,0.26837],[0.36003,-0.75673,0.21361],[0.33329,-0.98693,0.24356],[0.35369,-0.98922,0.26694],[0.33271,-0.97707,0.28644],[0.31231,-0.97478,0.26306]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[4,3,2],[4,2,1],[13,14,15],[13,15,16]]],["Thumb talon","574333t",[[0.407,-0.82727,0.20902],[0.44145,-0.84165,0.27546],[0.37255,-0.80908,0.27452],[0.293,-1.06755,0.23707],[0.30863,-1.0799,0.27157],[0.27438,-1.05955,0.27136],[0.2073,-1.16252,0.22108],[0.20815,-1.16438,0.22387],[0.20555,-1.1621,0.22404]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Knuckle","191819s",[[0.12533,-0.57509,-0.06244],[0.18289,-0.55416,-0.00578],[0.12533,-0.55891,0.05444],[0.06777,-0.57984,-0.00222],[0.18536,-0.83867,-0.02267],[0.2392,-0.81542,0.03056],[0.18308,-0.81333,0.08641],[0.12924,-0.83658,0.03318],[0.21169,-1.00784,0.06058],[0.24846,-0.98822,0.09671],[0.20809,-0.98016,0.13342],[0.17132,-0.99978,0.09729]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Knuckle","191819s",[[0.04067,-0.56843,-0.06298],[0.09951,-0.56266,-0.0041],[0.04067,-0.56557,0.05498],[-0.01817,-0.57134,-0.0039],[0.06005,-0.83095,-0.05352],[0.11567,-0.82241,0.00221],[0.05951,-0.82105,0.05804],[0.00389,-0.82959,0.00231],[0.06854,-1.00122,-0.00432],[0.10706,-0.99206,0.03407],[0.06768,-0.98678,0.07232],[0.02916,-0.99594,0.03393]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Knuckle","191819s",[[-0.05478,-0.57457,-0.06251],[0.00394,-0.57274,-0.00326],[-0.05478,-0.55943,0.05451],[-0.1135,-0.56126,-0.00474],[-0.08103,-0.83824,-0.02512],[-0.02472,-0.83071,0.03006],[-0.08001,-0.81376,0.08416],[-0.13632,-0.82129,0.02898],[-0.09253,-1.00755,0.05544],[-0.05282,-0.99656,0.09211],[-0.09095,-0.98045,0.12856],[-0.13066,-0.99144,0.09189]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Knuckle","191819s",[[-0.14525,-0.58136,-0.06122],[-0.08809,-0.58117,-0.00044],[-0.14525,-0.55264,0.05322],[-0.20241,-0.55283,-0.00756],[-0.21511,-0.84564,0.00859],[-0.15877,-0.83755,0.06366],[-0.21189,-0.80636,0.11343],[-0.26823,-0.81445,0.05836],[-0.24568,-1.01329,0.12519],[-0.20478,-1.00032,0.15984],[-0.24082,-0.97471,0.19281],[-0.28172,-0.98768,0.15816]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]]]],"Index-1":[[-0.6891700000000001,0.952,0.079],[["Finger","232022s",[[-0.00906,0.05198,-0.05472],[0.03626,0.07841,-0.01164],[-0.00906,0.07402,0.03872],[-0.05438,0.04759,-0.00436],[0.09079,-0.22507,0.01583],[0.13374,-0.2099,0.05611],[0.09185,-0.20831,0.10017],[0.0489,-0.22348,0.05989],[0.06665,-0.39754,0.03771],[0.11128,-0.38816,0.08005],[0.06799,-0.3818,0.12429],[0.02336,-0.39118,0.08195],[0.10656,-0.64144,0.09033],[0.14809,-0.61978,0.1313],[0.10808,-0.6308,0.17767],[0.06655,-0.65246,0.1367],[0.22606,-0.78213,0.10305],[0.24528,-0.76749,0.12483],[0.2291,-0.78213,0.14895],[0.20988,-0.79677,0.12717]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[4,3,2],[4,2,1],[17,18,19],[17,19,20]]],["Nail","574333t",[[0.10832,-0.63084,0.13511],[0.12764,-0.62146,0.17666],[0.089,-0.64768,0.17423],[0.26097,-0.85455,0.12096],[0.27933,-0.85212,0.15226],[0.25044,-0.87408,0.14978],[0.34284,-0.92886,0.04553],[0.34523,-0.92943,0.04798],[0.34267,-0.93171,0.04749]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Hook-1":[[-0.82483,0.952,0.016],[["Finger","232022s",[[-0.00294,0.05361,-0.05507],[0.04499,0.0656,-0.00852],[-0.00294,0.07239,0.03907],[-0.05087,0.0604,-0.00748],[0.0156,-0.27465,0.01556],[0.05868,-0.26814,0.05799],[0.01576,-0.26078,0.10044],[-0.02732,-0.26729,0.05801],[-0.0084,-0.48782,0.03747],[0.03566,-0.48011,0.08073],[-0.00824,-0.47504,0.12453],[-0.0523,-0.48275,0.08127],[0.03153,-0.79002,0.09019],[0.07409,-0.77425,0.13276],[0.03183,-0.78181,0.17781],[-0.01073,-0.79759,0.13524],[0.12559,-0.96573,0.10302],[0.14677,-0.9556,0.12554],[0.12725,-0.96689,0.14898],[0.10607,-0.97702,0.12646]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[4,3,2],[4,2,1],[17,18,19],[17,19,20]]],["Nail","574333t",[[0.03268,-0.78045,0.13508],[0.05391,-0.77371,0.17619],[0.01145,-0.79325,0.17473],[0.16066,-1.05748,0.12077],[0.17919,-1.0567,0.15206],[0.14741,-1.07429,0.15018],[0.24187,-1.14784,0.04547],[0.24408,-1.14858,0.04803],[0.24131,-1.15058,0.04751]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Ring-1":[[-0.97778,0.952,0.07400000000000001],[["Finger","232022s",[[0.00396,0.05266,-0.05487],[0.05082,0.05283,-0.00576],[0.00396,0.07334,0.03887],[-0.0429,0.07317,-0.01024],[-0.06378,-0.24404,0.01571],[-0.02184,-0.24392,0.05974],[-0.06446,-0.22848,0.10029],[-0.1064,-0.2286,0.05626],[-0.08763,-0.43206,0.0376],[-0.04415,-0.42329,0.08123],[-0.08861,-0.41767,0.1244],[-0.13209,-0.42644,0.08077],[-0.04773,-0.69808,0.09023],[-0.0054,-0.68308,0.1333],[-0.04851,-0.68907,0.17777],[-0.09084,-0.70407,0.1347],[0.01712,-0.85187,0.10303],[0.03897,-0.84398,0.12579],[0.01832,-0.85368,0.14897],[-0.00353,-0.86157,0.12621]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[4,3,2],[4,2,1],[17,18,19],[17,19,20]]],["Nail","574333t",[[-0.04712,-0.68825,0.1351],[-0.02546,-0.68291,0.1762],[-0.06878,-0.70044,0.17471],[0.05193,-0.93184,0.12099],[0.07063,-0.93247,0.15218],[0.0386,-0.94954,0.14983],[0.13317,-1.01276,0.04553],[0.13536,-1.01361,0.04808],[0.13263,-1.01563,0.04739]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Little-1":[[-1.12275,0.952,0.14100000000000001],[["Finger","232022s",[[0.0105,0.0509,-0.05445],[0.05198,0.03962,-0.00191],[0.0105,0.0751,0.03845],[-0.03098,0.08638,-0.01409],[-0.14122,-0.1999,0.01608],[-0.10244,-0.20662,0.06243],[-0.14278,-0.18082,0.09992],[-0.18156,-0.17411,0.05357],[-0.1648,-0.35116,0.03791],[-0.12206,-0.34025,0.0818],[-0.1672,-0.33349,0.12409],[-0.20994,-0.3444,0.0802],[-0.12495,-0.56429,0.09035],[-0.08309,-0.54908,0.13381],[-0.12705,-0.55337,0.17765],[-0.16891,-0.56857,0.13419],[-0.0879,-0.68578,0.10304],[-0.06547,-0.68048,0.126],[-0.0871,-0.68841,0.14896],[-0.10953,-0.69371,0.126]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[4,3,2],[4,2,1],[17,18,19],[17,19,20]]],["Nail","574333t",[[-0.125,-0.55355,0.13515],[-0.10305,-0.54979,0.17627],[-0.14695,-0.5658,0.17458],[-0.05347,-0.74827,0.12147],[-0.0346,-0.75082,0.15246],[-0.06643,-0.76808,0.14908],[0.02792,-0.81566,0.04563],[0.03011,-0.81664,0.04813],[0.02747,-0.8187,0.04723]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Thigh-1":[[-0.385,5.2,0],[["Femur","191819s",[[0.0,-2.556,0.09998],[0.0686,-2.556,0.05461],[0.05952,-2.556,-0.04936],[0.0,-2.556,-0.12402],[-0.07343,-2.556,-0.05739],[-0.08251,-2.556,0.06264],[-0.005,-2.295,0.19876],[0.15087,-2.295,0.11849],[0.13905,-2.295,-0.05167],[-0.005,-2.295,-0.14724],[-0.15397,-2.295,-0.05451],[-0.16579,-2.295,0.12133],[0.022,-1.79,0.19167],[0.14545,-1.79,0.10778],[0.13893,-1.79,-0.06201],[0.022,-1.79,-0.14633],[-0.09357,-1.79,-0.06122],[-0.1001,-1.79,0.10699],[0.033,-0.735,0.29148],[0.21284,-0.735,0.15033],[0.22717,-0.735,-0.12061],[0.033,-0.735,-0.24652],[-0.15782,-0.735,-0.11867],[-0.14348,-0.735,0.14839],[0.084,-0.201,0.2939],[0.30387,-0.201,0.12194],[0.32255,-0.201,-0.19672],[0.084,-0.201,-0.3481],[-0.15858,-0.201,-0.19906],[-0.13991,-0.201,0.12428],[0.126,0.179,0.2015],[0.26603,0.179,0.08384],[0.27735,0.179,-0.11238],[0.126,0.179,-0.1965],[-0.03015,0.179,-0.11516],[-0.01883,0.179,0.08662]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[25,26,32],[25,32,31],[26,27,32],[27,33,32],[27,28,34],[27,34,33],[28,29,34],[29,35,34],[29,30,36],[29,36,35],[30,25,36],[25,31,36],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[36,31,32],[32,33,34],[34,35,36],[32,34,36]]]]],"Shin-1":[[-0.385,2.76,0],[["Tibia","191819s",[[0.0,-2.443,0.04858],[0.06636,-2.443,0.02031],[0.05228,-2.443,-0.03818],[0.0,-2.443,-0.08342],[-0.06527,-2.443,-0.04569],[-0.07936,-2.443,0.02782],[-0.018,-2.141,0.12355],[0.05842,-2.141,0.07662],[0.04791,-2.141,-0.01456],[-0.018,-2.141,-0.07245],[-0.09574,-2.141,-0.02138],[-0.10624,-2.141,0.08344],[-0.021,-1.48,0.13306],[0.06759,-1.48,0.06565],[0.06446,-1.48,-0.07384],[-0.021,-1.48,-0.13094],[-0.09349,-1.48,-0.06635],[-0.09662,-1.48,0.05816],[-0.047,-0.815,0.15734],[0.09398,-0.815,0.0534],[0.10886,-0.815,-0.14399],[-0.047,-0.815,-0.23666],[-0.2022,-0.815,-0.1436],[-0.18732,-0.815,0.05301],[-0.048,-0.516,0.16763],[0.09954,-0.516,0.05418],[0.12193,-0.516,-0.16111],[-0.048,-0.516,-0.26637],[-0.22089,-0.516,-0.16282],[-0.1985,-0.516,0.05589],[0.0,-0.048,0.19988],[0.12577,-0.048,0.09761],[0.14404,-0.048,-0.06816],[0.0,-0.048,-0.14812],[-0.15829,-0.048,-0.07639],[-0.14002,-0.048,0.10584],[0.0,0.156,0.1041],[0.05039,0.156,0.04009],[0.06129,0.156,-0.04638],[0.0,0.156,-0.0759],[-0.06739,0.156,-0.04991],[-0.05649,0.156,0.04362]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[25,26,32],[25,32,31],[26,27,32],[27,33,32],[27,28,34],[27,34,33],[28,29,34],[29,35,34],[29,30,36],[29,36,35],[30,25,36],[25,31,36],[31,32,37],[32,38,37],[32,33,39],[32,39,38],[33,34,39],[34,40,39],[34,35,41],[34,41,40],[35,36,41],[36,42,41],[36,31,37],[36,37,42],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[42,37,38],[38,39,40],[40,41,42],[38,40,42]]],["Patella","232022s",[[0.0,-0.16302,0.16256],[0.02496,-0.16302,0.1525],[0.01542,-0.16302,0.13622],[-0.01542,-0.16302,0.13622],[-0.02496,-0.16302,0.1525],[0.0,0.017,0.229],[0.13885,0.017,0.17303],[0.08582,0.017,0.08247],[-0.08582,0.017,0.08247],[-0.13885,0.017,0.17303],[0.0,0.19702,0.16256],[0.02496,0.19702,0.1525],[0.01542,0.19702,0.13622],[-0.01542,0.19702,0.13622],[-0.02496,0.19702,0.1525]],[[1,2,7],[1,7,6],[2,3,7],[3,8,7],[3,4,9],[3,9,8],[4,5,9],[5,10,9],[5,1,6],[5,6,10],[6,7,11],[7,12,11],[7,8,13],[7,13,12],[8,9,13],[9,14,13],[9,10,15],[9,15,14],[10,6,15],[6,11,15],[1,5,4],[4,3,2],[4,2,1],[15,11,12],[12,13,14],[12,14,15]]]]],"Boot-1":[[-0.385,0.42,0],[["Heel","191819s",[[0.0,-0.42,0.465],[0.13423,-0.42,0.294],[0.13423,-0.42,-0.048],[0.0,-0.42,-0.219],[-0.13423,-0.42,-0.048],[-0.13423,-0.42,0.294],[0.0,-0.307,0.647],[0.16281,-0.307,0.419],[0.16281,-0.307,-0.037],[0.0,-0.307,-0.265],[-0.16281,-0.307,-0.037],[-0.16281,-0.307,0.419],[0.0,-0.131,0.287],[0.11518,-0.131,0.179],[0.11518,-0.131,-0.037],[0.0,-0.131,-0.145],[-0.11518,-0.131,-0.037],[-0.11518,-0.131,0.179],[0.0,0.097,0.103],[0.07708,0.097,0.0515],[0.07708,0.097,-0.0515],[0.0,0.097,-0.103],[-0.07708,0.097,-0.0515],[-0.07708,0.097,0.0515]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Toe","232022s",[[0.05055,-0.24902,0.20247],[0.08986,-0.17784,0.20641],[0.01125,-0.18213,0.22712],[0.15717,-0.34403,0.58751],[0.21073,-0.25167,0.59905],[0.10602,-0.2563,0.62244],[0.19606,-0.39906,0.82455],[0.22762,-0.3488,0.83693],[0.16778,-0.35014,0.84652]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Toe","232022s",[[0.01495,-0.24902,0.20247],[0.05553,-0.17933,0.21361],[-0.02562,-0.18064,0.21993],[0.0464,-0.34376,0.58649],[0.10044,-0.25338,0.60752],[-0.00667,-0.25486,0.61499],[0.05783,-0.39834,0.78763],[0.08882,-0.34959,0.80601],[0.02829,-0.35007,0.80936]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Toe","232022s",[[-0.05625,-0.24902,0.20247],[-0.01725,-0.18236,0.2282],[-0.09524,-0.17762,0.20534],[-0.17407,-0.34328,0.58492],[-0.12522,-0.25751,0.62721],[-0.22804,-0.25121,0.59687],[-0.2159,-0.39585,0.71306],[-0.19212,-0.35293,0.74865],[-0.25008,-0.34922,0.73129]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Arm1":[[0.89,7.47,0],[["Humerus","191819s",[[0.0,-2.681,0.0645],[0.07928,-2.681,0.03427],[0.07089,-2.681,-0.05543],[0.0,-2.681,-0.1195],[-0.07487,-2.681,-0.05773],[-0.08326,-2.681,0.03657],[0.005,-2.47,0.12304],[0.12472,-2.47,0.04812],[0.11157,-2.47,-0.10453],[0.005,-2.47,-0.19896],[-0.11604,-2.47,-0.11288],[-0.12918,-2.47,0.05647],[0.031,-1.91,0.17003],[0.14291,-1.91,0.10061],[0.13078,-1.91,-0.03761],[0.031,-1.91,-0.10397],[-0.06667,-1.91,-0.03639],[-0.0788,-1.91,0.09939],[0.065,-1.19,0.22687],[0.21082,-1.19,0.12569],[0.21443,-1.19,-0.07177],[0.065,-1.19,-0.15913],[-0.0767,-1.19,-0.06731],[-0.07309,-1.19,0.12123],[0.047,-0.344,0.25808],[0.23256,-0.344,0.12713],[0.2493,-0.344,-0.1028],[0.047,-0.344,-0.21192],[-0.16408,-0.344,-0.10787],[-0.14734,-0.344,0.1322],[-0.041,0.107,0.25527],[0.14865,0.107,0.12249],[0.15954,0.107,-0.09678],[-0.041,0.107,-0.19473],[-0.25146,0.107,-0.10251],[-0.24057,0.107,0.12822],[-0.104,0.261,0.08271],[-0.06442,0.261,0.03085],[-0.05111,0.261,-0.03854],[-0.104,0.261,-0.06129],[-0.16142,0.261,-0.04115],[-0.1481,0.261,0.03346]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[25,26,32],[25,32,31],[26,27,32],[27,33,32],[27,28,34],[27,34,33],[28,29,34],[29,35,34],[29,30,36],[29,36,35],[30,25,36],[25,31,36],[31,32,37],[32,38,37],[32,33,39],[32,39,38],[33,34,39],[34,40,39],[34,35,41],[34,41,40],[35,36,41],[36,42,41],[36,31,37],[36,37,42],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[42,37,38],[38,39,40],[40,41,42],[38,40,42]]]]],"Wrist1":[[0.89,4.92,0],[["Radius and ulna","191819s",[[0.0,-3.17,0.08293],[0.06533,-3.17,0.06722],[0.05414,-3.17,-0.00876],[0.0,-3.17,-0.05907],[-0.04552,-3.17,-0.00378],[-0.05671,-3.17,0.06224],[-0.007,-2.908,0.10075],[0.08004,-2.908,0.06675],[0.06963,-2.908,-0.02674],[-0.007,-2.908,-0.09525],[-0.09144,-2.908,-0.03125],[-0.10184,-2.908,0.07126],[-0.031,-2.186,0.12142],[0.03735,-2.186,0.07746],[0.02782,-2.186,-0.01396],[-0.031,-2.186,-0.07258],[-0.09948,-2.186,-0.01954],[-0.10901,-2.186,0.08304],[-0.012,-1.263,0.12239],[0.09511,-1.263,0.05984],[0.09925,-1.263,-0.06223],[-0.012,-1.263,-0.11561],[-0.11793,-1.263,-0.05916],[-0.11379,-1.263,0.05677],[0.029,-0.55,0.18361],[0.1698,-0.55,0.09179],[0.19181,-0.55,-0.0845],[0.029,-0.55,-0.16839],[-0.13331,-0.55,-0.08421],[-0.1113,-0.55,0.0915],[0.0,-0.092,0.14797],[0.09794,-0.092,0.04955],[0.11779,-0.092,-0.11501],[0.0,-0.092,-0.19403],[-0.12896,-0.092,-0.12145],[-0.10911,-0.092,0.05599],[0.0,0.146,0.03427],[0.03538,0.146,-0.01307],[0.04616,0.146,-0.06515],[0.0,0.146,-0.07773],[-0.05295,0.146,-0.06907],[-0.04217,0.146,-0.00915]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[25,26,32],[25,32,31],[26,27,32],[27,33,32],[27,28,34],[27,34,33],[28,29,34],[29,35,34],[29,30,36],[29,36,35],[30,25,36],[25,31,36],[31,32,37],[32,38,37],[32,33,39],[32,39,38],[33,34,39],[34,40,39],[34,35,41],[34,41,40],[35,36,41],[36,42,41],[36,31,37],[36,37,42],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[42,37,38],[38,39,40],[40,41,42],[38,40,42]]],["Olecranon","232022s",[[0.0,0.12363,-0.14109],[0.07434,0.08947,-0.01662],[-0.07434,0.0809,-0.01929],[0.01686,-0.15092,-0.19886],[0.06838,-0.15585,-0.10675],[-0.03724,-0.15823,-0.1084],[0.02361,-0.87753,-0.16096],[0.05473,-0.87526,-0.10499],[-0.00934,-0.87521,-0.10605],[0.01315,-2.25448,-0.05999],[0.02072,-2.25381,-0.04638],[0.00513,-2.25371,-0.04664]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[7,8,11],[7,11,10],[8,9,11],[9,12,11],[9,7,10],[9,10,12],[3,2,1],[10,11,12]]]]],"Claw1":[[0.89,1.88,0],[["Palm","191819s",[[0.024,-0.824,0.06892],[0.1519,-0.824,0.02984],[0.16699,-0.824,-0.03855],[0.024,-0.824,-0.06708],[-0.1183,-0.824,-0.03816],[-0.10321,-0.824,0.02945],[0.008,-0.626,0.11319],[0.2145,-0.626,0.05372],[0.23328,-0.626,-0.06057],[0.008,-0.626,-0.10881],[-0.21159,-0.626,-0.05728],[-0.1928,-0.626,0.05043],[0.0,-0.467,0.10123],[0.16994,-0.467,0.04562],[0.19149,-0.467,-0.04606],[0.0,-0.467,-0.09077],[-0.19898,-0.467,-0.05038],[-0.17744,-0.467,0.04994],[0.0,-0.228,0.11479],[0.11479,-0.228,0.04877],[0.13255,-0.228,-0.05703],[0.0,-0.228,-0.10121],[-0.13636,-0.228,-0.05923],[-0.11859,-0.228,0.05097],[0.0,0.116,0.07937],[0.05325,0.116,0.02674],[0.06403,0.116,-0.03297],[0.0,0.116,-0.05063],[-0.07319,0.116,-0.03826],[-0.06241,0.116,0.03203]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[30,25,26],[26,27,28],[28,29,30],[26,28,30]]],["Thumb","232022s",[[-0.047,-0.24093,-0.05148],[0.01263,-0.27228,0.04465],[-0.047,-0.19307,0.10748],[-0.10663,-0.16172,0.01135],[-0.32058,-0.50658,0.04631],[-0.26368,-0.5206,0.11896],[-0.31742,-0.46542,0.17169],[-0.37432,-0.4514,0.09904],[-0.41789,-0.77208,0.15963],[-0.36003,-0.75673,0.21361],[-0.41611,-0.73792,0.26837],[-0.47397,-0.75327,0.21439],[-0.33329,-0.98693,0.24356],[-0.31231,-0.97478,0.26306],[-0.33271,-0.97707,0.28644],[-0.35369,-0.98922,0.26694]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[4,3,2],[4,2,1],[13,14,15],[13,15,16]]],["Thumb talon","574333t",[[-0.407,-0.82727,0.20902],[-0.37255,-0.80908,0.27452],[-0.44145,-0.84165,0.27546],[-0.293,-1.06755,0.23707],[-0.27438,-1.05955,0.27136],[-0.30863,-1.0799,0.27157],[-0.2073,-1.16252,0.22108],[-0.20555,-1.1621,0.22404],[-0.20815,-1.16438,0.22387]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Knuckle","191819s",[[-0.12533,-0.57509,-0.06244],[-0.06777,-0.57984,-0.00222],[-0.12533,-0.55891,0.05444],[-0.18289,-0.55416,-0.00578],[-0.18536,-0.83867,-0.02267],[-0.12924,-0.83658,0.03318],[-0.18308,-0.81333,0.08641],[-0.2392,-0.81542,0.03056],[-0.21169,-1.00784,0.06058],[-0.17132,-0.99978,0.09729],[-0.20809,-0.98016,0.13342],[-0.24846,-0.98822,0.09671]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Knuckle","191819s",[[-0.04067,-0.56843,-0.06298],[0.01817,-0.57134,-0.0039],[-0.04067,-0.56557,0.05498],[-0.09951,-0.56266,-0.0041],[-0.06005,-0.83095,-0.05352],[-0.00389,-0.82959,0.00231],[-0.05951,-0.82105,0.05804],[-0.11567,-0.82241,0.00221],[-0.06854,-1.00122,-0.00432],[-0.02916,-0.99594,0.03393],[-0.06768,-0.98678,0.07232],[-0.10706,-0.99206,0.03407]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Knuckle","191819s",[[0.05478,-0.57457,-0.06251],[0.1135,-0.56126,-0.00474],[0.05478,-0.55943,0.05451],[-0.00394,-0.57274,-0.00326],[0.08103,-0.83824,-0.02512],[0.13632,-0.82129,0.02898],[0.08001,-0.81376,0.08416],[0.02472,-0.83071,0.03006],[0.09253,-1.00755,0.05544],[0.13066,-0.99144,0.09189],[0.09095,-0.98045,0.12856],[0.05282,-0.99656,0.09211]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]],["Knuckle","191819s",[[0.14525,-0.58136,-0.06122],[0.20241,-0.55283,-0.00756],[0.14525,-0.55264,0.05322],[0.08809,-0.58117,-0.00044],[0.21511,-0.84564,0.00859],[0.26823,-0.81445,0.05836],[0.21189,-0.80636,0.11343],[0.15877,-0.83755,0.06366],[0.24568,-1.01329,0.12519],[0.28172,-0.98768,0.15816],[0.24082,-0.97471,0.19281],[0.20478,-1.00032,0.15984]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[4,3,2],[4,2,1],[9,10,11],[9,11,12]]]]],"Index1":[[0.6891700000000001,0.952,0.079],[["Finger","232022s",[[0.00906,0.05221,-0.05477],[0.05448,0.04787,-0.00451],[0.00906,0.07379,0.03877],[-0.03636,0.07813,-0.01149],[-0.0908,-0.23139,0.01579],[-0.04887,-0.22985,0.05981],[-0.09184,-0.21504,0.10021],[-0.13377,-0.21658,0.05619],[-0.06667,-0.40905,0.03767],[-0.02335,-0.40287,0.08192],[-0.06797,-0.39376,0.12433],[-0.11129,-0.39994,0.08008],[-0.10658,-0.66043,0.09031],[-0.06639,-0.67121,0.13657],[-0.10806,-0.65012,0.17769],[-0.14825,-0.63933,0.13143],[-0.22612,-0.80563,0.10305],[-0.20967,-0.82006,0.12711],[-0.22904,-0.80573,0.14895],[-0.24549,-0.7913,0.12489]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[4,3,2],[4,2,1],[17,18,19],[17,19,20]]],["Nail","574333t",[[-0.10832,-0.64998,0.13511],[-0.08882,-0.66646,0.17429],[-0.12782,-0.64076,0.1766],[-0.26107,-0.88053,0.12092],[-0.25024,-0.89975,0.14985],[-0.27943,-0.87817,0.15223],[-0.34286,-0.95686,0.04552],[-0.34265,-0.9597,0.0475],[-0.34523,-0.95744,0.04798]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Hook1":[[0.82483,0.952,0.016],[["Finger","232022s",[[0.00294,0.05378,-0.05511],[0.05087,0.06045,-0.0075],[0.00294,0.07222,0.03911],[-0.04499,0.06555,-0.0085],[-0.0156,-0.28103,0.01554],[0.02732,-0.27382,0.05801],[-0.01576,-0.26745,0.10046],[-0.05868,-0.27466,0.05799],[0.0084,-0.4994,0.03744],[0.0523,-0.49445,0.08126],[0.00824,-0.48692,0.12456],[-0.03566,-0.49187,0.08074],[-0.03154,-0.80908,0.09018],[0.0108,-0.81648,0.13518],[-0.03182,-0.80106,0.17782],[-0.07416,-0.79365,0.13282],[-0.12562,-0.98927,0.10302],[-0.10596,-1.00036,0.12644],[-0.12722,-0.99044,0.14898],[-0.14688,-0.97935,0.12556]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[4,3,2],[4,2,1],[17,18,19],[17,19,20]]],["Nail","574333t",[[-0.03268,-0.79957,0.13507],[-0.01136,-0.8121,0.17476],[-0.054,-0.79294,0.17616],[-0.16072,-1.08347,0.12074],[-0.14729,-1.1,0.15022],[-0.17924,-1.08271,0.15204],[-0.24188,-1.17585,0.04546],[-0.24129,-1.17857,0.04751],[-0.24409,-1.17659,0.04803]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Ring1":[[0.97778,0.952,0.07400000000000001],[["Finger","232022s",[[-0.00396,0.05287,-0.05492],[0.04294,0.07298,-0.01015],[-0.00396,0.07313,0.03892],[-0.05086,0.05302,-0.00585],[0.06379,-0.25039,0.01568],[0.10643,-0.23529,0.05633],[0.06445,-0.23519,0.10032],[0.02181,-0.25029,0.05967],[0.08764,-0.44361,0.03756],[0.13209,-0.43813,0.08077],[0.0886,-0.42959,0.12444],[0.04415,-0.43506,0.08123],[0.04773,-0.71712,0.09022],[0.09091,-0.72296,0.13465],[0.04851,-0.70834,0.17778],[0.00533,-0.7025,0.13335],[-0.01716,-0.87542,0.10302],[0.00361,-0.88492,0.12619],[-0.01828,-0.87722,0.14898],[-0.03905,-0.86773,0.12581]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[4,3,2],[4,2,1],[17,18,19],[17,19,20]]],["Nail","574333t",[[0.04712,-0.70738,0.13509],[0.06887,-0.71928,0.17475],[0.02537,-0.70215,0.17616],[-0.05201,-0.95785,0.12095],[-0.03847,-0.97522,0.14989],[-0.07068,-0.95848,0.15216],[-0.13318,-1.04077,0.04552],[-0.13262,-1.04362,0.0474],[-0.13536,-1.04161,0.04808]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Little1":[[1.12275,0.952,0.14100000000000001],[["Finger","232022s",[[-0.0105,0.05119,-0.05452],[0.03122,0.086,-0.01384],[-0.0105,0.07481,0.03852],[-0.05222,0.04,-0.00216],[0.14124,-0.20617,0.01602],[0.18172,-0.18098,0.05376],[0.14276,-0.1876,0.09998],[0.10228,-0.21279,0.06224],[0.16482,-0.36261,0.03786],[0.20995,-0.35606,0.0802],[0.16718,-0.3455,0.12414],[0.12205,-0.35205,0.0818],[0.12496,-0.58326,0.09033],[0.16897,-0.58742,0.13412],[0.12704,-0.5727,0.17767],[0.08303,-0.56854,0.13388],[0.08785,-0.70936,0.10304],[0.10959,-0.71705,0.12598],[0.08715,-0.71193,0.14896],[0.06541,-0.70424,0.12602]],[[1,2,6],[1,6,5],[2,3,6],[3,7,6],[3,4,8],[3,8,7],[4,1,8],[1,5,8],[5,6,9],[6,10,9],[6,7,11],[6,11,10],[7,8,11],[8,12,11],[8,5,9],[8,9,12],[9,10,14],[9,14,13],[10,11,14],[11,15,14],[11,12,16],[11,16,15],[12,9,16],[9,13,16],[13,14,17],[14,18,17],[14,15,19],[14,19,18],[15,16,19],[16,20,19],[16,13,17],[16,17,20],[4,3,2],[4,2,1],[17,18,19],[17,19,20]]],["Nail","574333t",[[0.125,-0.57271,0.13514],[0.14704,-0.58459,0.17464],[0.10296,-0.56904,0.17622],[0.05337,-0.77433,0.1214],[0.06659,-0.79371,0.14919],[0.03454,-0.77683,0.15241],[-0.02794,-0.84367,0.04562],[-0.02745,-0.84669,0.04725],[-0.03011,-0.84465,0.04813]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]],"Thigh1":[[0.385,5.2,0],[["Femur","191819s",[[0.0,-2.556,0.09998],[0.0686,-2.556,0.05461],[0.05952,-2.556,-0.04936],[0.0,-2.556,-0.12402],[-0.07343,-2.556,-0.05739],[-0.08251,-2.556,0.06264],[0.005,-2.295,0.19876],[0.16087,-2.295,0.11849],[0.14905,-2.295,-0.05167],[0.005,-2.295,-0.14724],[-0.14397,-2.295,-0.05451],[-0.15579,-2.295,0.12133],[-0.022,-1.79,0.19167],[0.10145,-1.79,0.10778],[0.09493,-1.79,-0.06201],[-0.022,-1.79,-0.14633],[-0.13757,-1.79,-0.06122],[-0.1441,-1.79,0.10699],[-0.033,-0.735,0.29148],[0.14684,-0.735,0.15033],[0.16117,-0.735,-0.12061],[-0.033,-0.735,-0.24652],[-0.22382,-0.735,-0.11867],[-0.20948,-0.735,0.14839],[-0.084,-0.201,0.2939],[0.13587,-0.201,0.12194],[0.15455,-0.201,-0.19672],[-0.084,-0.201,-0.3481],[-0.32658,-0.201,-0.19906],[-0.30791,-0.201,0.12428],[-0.126,0.179,0.2015],[0.01403,0.179,0.08384],[0.02535,0.179,-0.11238],[-0.126,0.179,-0.1965],[-0.28215,0.179,-0.11516],[-0.27083,0.179,0.08662]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[25,26,32],[25,32,31],[26,27,32],[27,33,32],[27,28,34],[27,34,33],[28,29,34],[29,35,34],[29,30,36],[29,36,35],[30,25,36],[25,31,36],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[36,31,32],[32,33,34],[34,35,36],[32,34,36]]]]],"Shin1":[[0.385,2.76,0],[["Tibia","191819s",[[0.0,-2.443,0.04858],[0.06636,-2.443,0.02031],[0.05228,-2.443,-0.03818],[0.0,-2.443,-0.08342],[-0.06527,-2.443,-0.04569],[-0.07936,-2.443,0.02782],[0.018,-2.141,0.12355],[0.09442,-2.141,0.07662],[0.08391,-2.141,-0.01456],[0.018,-2.141,-0.07245],[-0.05974,-2.141,-0.02138],[-0.07024,-2.141,0.08344],[0.021,-1.48,0.13306],[0.10959,-1.48,0.06565],[0.10646,-1.48,-0.07384],[0.021,-1.48,-0.13094],[-0.05149,-1.48,-0.06635],[-0.05462,-1.48,0.05816],[0.047,-0.815,0.15734],[0.18798,-0.815,0.0534],[0.20286,-0.815,-0.14399],[0.047,-0.815,-0.23666],[-0.1082,-0.815,-0.1436],[-0.09332,-0.815,0.05301],[0.048,-0.516,0.16763],[0.19554,-0.516,0.05418],[0.21793,-0.516,-0.16111],[0.048,-0.516,-0.26637],[-0.12489,-0.516,-0.16282],[-0.1025,-0.516,0.05589],[0.0,-0.048,0.19988],[0.12577,-0.048,0.09761],[0.14404,-0.048,-0.06816],[0.0,-0.048,-0.14812],[-0.15829,-0.048,-0.07639],[-0.14002,-0.048,0.10584],[0.0,0.156,0.1041],[0.05039,0.156,0.04009],[0.06129,0.156,-0.04638],[0.0,0.156,-0.0759],[-0.06739,0.156,-0.04991],[-0.05649,0.156,0.04362]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[19,20,25],[20,26,25],[20,21,27],[20,27,26],[21,22,27],[22,28,27],[22,23,29],[22,29,28],[23,24,29],[24,30,29],[24,19,25],[24,25,30],[25,26,32],[25,32,31],[26,27,32],[27,33,32],[27,28,34],[27,34,33],[28,29,34],[29,35,34],[29,30,36],[29,36,35],[30,25,36],[25,31,36],[31,32,37],[32,38,37],[32,33,39],[32,39,38],[33,34,39],[34,40,39],[34,35,41],[34,41,40],[35,36,41],[36,42,41],[36,31,37],[36,37,42],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[42,37,38],[38,39,40],[40,41,42],[38,40,42]]],["Patella","232022s",[[0.0,-0.16302,0.16256],[0.02496,-0.16302,0.1525],[0.01542,-0.16302,0.13622],[-0.01542,-0.16302,0.13622],[-0.02496,-0.16302,0.1525],[0.0,0.017,0.229],[0.13885,0.017,0.17303],[0.08582,0.017,0.08247],[-0.08582,0.017,0.08247],[-0.13885,0.017,0.17303],[0.0,0.19702,0.16256],[0.02496,0.19702,0.1525],[0.01542,0.19702,0.13622],[-0.01542,0.19702,0.13622],[-0.02496,0.19702,0.1525]],[[1,2,7],[1,7,6],[2,3,7],[3,8,7],[3,4,9],[3,9,8],[4,5,9],[5,10,9],[5,1,6],[5,6,10],[6,7,11],[7,12,11],[7,8,13],[7,13,12],[8,9,13],[9,14,13],[9,10,15],[9,15,14],[10,6,15],[6,11,15],[1,5,4],[4,3,2],[4,2,1],[15,11,12],[12,13,14],[12,14,15]]]]],"Boot1":[[0.385,0.42,0],[["Heel","191819s",[[0.0,-0.42,0.465],[0.13423,-0.42,0.294],[0.13423,-0.42,-0.048],[0.0,-0.42,-0.219],[-0.13423,-0.42,-0.048],[-0.13423,-0.42,0.294],[0.0,-0.307,0.647],[0.16281,-0.307,0.419],[0.16281,-0.307,-0.037],[0.0,-0.307,-0.265],[-0.16281,-0.307,-0.037],[-0.16281,-0.307,0.419],[0.0,-0.131,0.287],[0.11518,-0.131,0.179],[0.11518,-0.131,-0.037],[0.0,-0.131,-0.145],[-0.11518,-0.131,-0.037],[-0.11518,-0.131,0.179],[0.0,0.097,0.103],[0.07708,0.097,0.0515],[0.07708,0.097,-0.0515],[0.0,0.097,-0.103],[-0.07708,0.097,-0.0515],[-0.07708,0.097,0.0515]],[[1,2,8],[1,8,7],[2,3,8],[3,9,8],[3,4,10],[3,10,9],[4,5,10],[5,11,10],[5,6,12],[5,12,11],[6,1,12],[1,7,12],[7,8,13],[8,14,13],[8,9,15],[8,15,14],[9,10,15],[10,16,15],[10,11,17],[10,17,16],[11,12,17],[12,18,17],[12,7,13],[12,13,18],[13,14,20],[13,20,19],[14,15,20],[15,21,20],[15,16,22],[15,22,21],[16,17,22],[17,23,22],[17,18,24],[17,24,23],[18,13,24],[13,19,24],[1,6,5],[5,4,3],[3,2,1],[5,3,1],[24,19,20],[20,21,22],[22,23,24],[20,22,24]]],["Toe","232022s",[[-0.05055,-0.24902,0.20247],[-0.01125,-0.18213,0.22712],[-0.08986,-0.17784,0.20641],[-0.15717,-0.34403,0.58751],[-0.10602,-0.2563,0.62244],[-0.21073,-0.25167,0.59905],[-0.19606,-0.39906,0.82455],[-0.16778,-0.35014,0.84652],[-0.22762,-0.3488,0.83693]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Toe","232022s",[[-0.01495,-0.24902,0.20247],[0.02562,-0.18064,0.21993],[-0.05553,-0.17933,0.21361],[-0.0464,-0.34376,0.58649],[0.00667,-0.25486,0.61499],[-0.10044,-0.25338,0.60752],[-0.05783,-0.39834,0.78763],[-0.02829,-0.35007,0.80936],[-0.08882,-0.34959,0.80601]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]],["Toe","232022s",[[0.05625,-0.24902,0.20247],[0.09524,-0.17762,0.20534],[0.01725,-0.18236,0.2282],[0.17407,-0.34328,0.58492],[0.22804,-0.25121,0.59687],[0.12522,-0.25751,0.62721],[0.2159,-0.39585,0.71306],[0.25008,-0.34922,0.73129],[0.19212,-0.35293,0.74865]],[[1,2,5],[1,5,4],[2,3,5],[3,6,5],[3,1,4],[3,4,6],[4,5,7],[5,8,7],[5,6,9],[5,9,8],[6,4,9],[4,7,9],[3,2,1],[7,8,9]]]]]}}]==])
 local V,C=Vector3.new,CFrame.new
 local stage={}
 local function vec(t) return V(t[1],t[2],t[3]) end
 for name,rig in src do
  local root=Instance.new("Model")
  root.Name=name
  root.WorldPivot=C(0,-95,0)
  root:SetAttribute("Source","Night Delivery / Cast.blend")
  local count=0
  for joint,definition in rig do
   local limb=Instance.new("Model")
   limb.Name=joint
   local pivot=root:GetPivot()*C(vec(definition[1]))
   limb.WorldPivot=pivot
   local function part(n,color,size,cf,wedge)
    local p=Instance.new("Part")
    p.Name=n
    p.Anchored=true
    p.CanCollide=false p.CanTouch=false p.CanQuery=false
    p.Material=({m=Enum.Material.Metal,["*"]=Enum.Material.Neon,f=Enum.Material.Fabric})[color:sub(7)] or Enum.Material.SmoothPlastic
    p.Color=Color3.fromHex(color:sub(1,6))
    p.CastShadow=size.Magnitude>.46 and p.Material~=Enum.Material.Neon
    if wedge then p.Shape=Enum.PartType.Wedge end
    p.Size=size
    p.CFrame=pivot*cf
    p.TopSurface=Enum.SurfaceType.Smooth
    p.BottomSurface=Enum.SurfaceType.Smooth
    p.Parent=limb count+=1
   end
   local function triangle(n,color,a,b,c)
    -- Split along the altitude to the longest edge so both projections stay inside.
    local ab,ac,bc=b-a,c-a,c-b
    local x,y,z=ab:Dot(ab),ac:Dot(ac),bc:Dot(bc)
    if x>=y and x>z then a,c=c,a elseif y>z then a,b=b,a end
    ab,ac,bc=b-a,c-a,c-b
    local normal=ac:Cross(ab)
    if normal.Magnitude<.000003 then return end
    local r=normal.Unit
    local back=bc.Unit
    local up=back:Cross(r)
    local h=math.abs(ab:Dot(up))
    local d1,d2=math.abs(ab:Dot(back)),math.abs(ac:Dot(back))
    if d1>.0007 then part(n,color,V(.011,h,d1),CFrame.fromMatrix((a+b)/2,r,up,back),true) end
    if d2>.0007 then part(n,color,V(.011,h,d2),CFrame.fromMatrix((a+c)/2,-r,up,-back),true) end
   end
   for _,element in definition[2] do
    local n,color,points,faces,axes=table.unpack(element)
    if axes then
     part(n,color,vec(faces),CFrame.fromMatrix(vec(points),vec(axes),V(axes[4],axes[5],axes[6])):Orthonormalize())
    else
     local v={}
     for i,p in points do v[i]=vec(p) end
     for _,f in faces do triangle(n,color,v[f[1]],v[f[2]],v[f[3]]) end
    end
   end
   limb.Parent=root
  end
  assert(#root:GetChildren()==(name=="Visitor" and 27 or 14) and count>500)
  stage[name]=root
 end
 assert(stage.Courier and stage.Visitor)
 for name,root in stage do
  local old=world:FindFirstChild(name)
  if old then old:Destroy() end
  root.Parent=world
 end
end
cast(workspace.Seversk)
-- First person uses the actual rig meshes, scaled around the same joints.
do
 local source=world.Courier
 local rig=Instance.new("Model")
 rig.Name="Parcel"
 local at=C(0,-87,0)
 rig.WorldPivot=at
 local box=source.Case:Clone()
 box:ScaleTo(.91)
 box:PivotTo(at*A(0,-math.pi/2,0))
 box.Parent=rig
 for i,width in {.011,.02,.012,.025,.014,.017,.024,.01,.011} do
  local bar=Instance.new("Part")
  bar.Name="Barcode" bar.Anchored=true
  bar.Size=V(width,.007,.123)
  bar.CFrame=at*C(-.427+.034*i,.588,-.213)
  bar.Color=Color3.fromHex("352A23")
  bar.CanTouch=false bar.CanQuery=false bar.CanCollide=false
  bar.Parent=box
 end
 for _,s in {-1,1} do
  local hand=source["Wrist"..(-s)]:Clone()
  hand.Name="Sleeve"
  hand:ScaleTo(.71)
  hand:PivotTo(at*C(.792*s,.238,-.235)*A(.32,.096*s,0)*A(0,math.pi,0)*A(-math.pi/2,0,0)*C(0,.881,0))
  hand.Parent=rig
 end
 for _,p in rig:GetDescendants() do
  if p:IsA("BasePart") then p.CastShadow=false end
 end
 local old=world:FindFirstChild("Parcel")
 if old then old:Destroy() end
 rig.Parent=world
end

-- The street is built in Edit mode. Fronts face local +Z.
do
 local rust, zinc, pine, ink = "854932","848683","35524D","1B2425"
 local function obstacle(x,z,w,d)
  local p=b("StreetObstacle",x,3,z,w,6,d,ink,nil,nil,1)
  p.CanQuery=false p.CastShadow=false
 end
 local function round(n,x,y,z,w,h,color,material)
  local p=b(n,x,y,z,h,w,w,color,material or "Metal",A(0,0,pi/2))
  p.Shape=Enum.PartType.Cylinder
  return p
 end
 local function slack(a,e,sag)
  local prev=a
  for i=1,7 do
   local t=i/7
   local nextPoint=a:Lerp(e,t)-V(0,4*sag*t*(1-t),0)
   rod("Overhead",prev,nextPoint,.075,"17191B")
   prev=nextPoint
  end
 end
 local brick={"724E43","38554B","526270","895835","68644D","464849"}
 local leaflets={"СДАМ\nГАРАЖ","НАЙДЕН\nКЛЮЧ","ЖДЁМ\nДОМА","СМЕНА\n22:00","ПРОПАЛ\nЧЕЛОВЕК","ОТКЛЮЧЕНИЕ\nВОДЫ"}
 for id=11,16 do
  local blockModel=world["Block"..id]
  group("Entrance"..id,blockModel:GetPivot())
  local paint=brick[id-10]
  blockModel.Door.Material=Enum.Material.Metal
  blockModel.Door.Color=col(paint)
  for _,s in {-1,1} do
   b("Surround",s*3.24,4.9,.65,.41,9.3,.8,steel,"Metal")
   b("Edge",s*5.84,.77,3.55,.34,.45,6.65,steel)
   rod("Canopy brace",V(s*5.45,7.15,.42),V(s*5.45,9.47,5.1),.23,steel)
   for i=1,2 do b("Riser bar",s*5.84,1.8,i*3,.16,2.4,.16,paint,"Metal") end
   b("Handrail",s*5.84,3.07,4,.23,.22,6.25,paint,"Metal")
   b("Door rib",s*2.7,4.72,.88,.13,8.25,.13,steel,"Metal")
   for k=0,3 do b("Kick slot",s*1.21,1.1+k*.18,.9,1.93,.085,.12,ink) end
   b("Patch",s*5,9.52,5.47,1.85,.17,.1,"6C5949")
   obstacle(18*s,7.7,9,2.3)
   obstacle(5.85*s,4,.25,6.3)
  end
  b("Step",0,.26,6.55,11.44,.27,1.12,"908C80")
  b("Doormat",0,.6,2.83,5.8,.075,2.48,ink,"DiamondPlate")
  b("Drip edge",0,10.43,5.54,13.4,.31,.18,paint,"Metal")
  b("Backplate",3.9,4.54,.78,1.03,1.9,.7,ink,"Metal")
  sign("Reader",3.9,5.08,1.18,.79,.37,"101813","FF4D2B","- - -")
  for r=0,3 do for k=-1,1 do
   b("Key",3.9+k*.225,4.69-r*.23,1.16,.155,.145,.09,"BCB4A3","Metal")
  end end
  b("Diode",3.9,3.84,1.16,.14,.08,.08,"FF5129","Neon")
  b("Cork",-9,4.95,.36,5,4,.16,"574632","Wood")
  sign("Notice",-9.8,5.37,.67,2.2,2.42,"CFBF9D","5D2824",leaflets[id-10])
  sign("Notice",-7.7,4.15,.69,1.6,1.8,"9AB2A2","263237","ЖЭК\n№ 17")
  sign("Notice",-.3,5.25,.98,2.26,1.05,"C7C4AF","473F2E","ЗАКРЫВАЙТЕ\nДВЕРЬ")
  round("Bin",7.5,1.33,4,1.85,2.35,pine)
  round("Rim",7.5,2.55,4,2,.19,zinc)
  round("Inside",7.5,2.67,4,1.68,.06,ink)
  obstacle(7.5,4,1.85,1.85)
  -- Each tenement has a distinct colour band, porch, grilles, blankets and TV aerial.
  b("Gas main",0,12,1.17,111,.25,.28,"9F7D45","Metal")
  for k=-2,2 do b("Clamp",k*25,12,.73,.27,.54,1.2,"483E34","Metal") end
  b("Riser",-41,6.4,1.18,.26,11.3,.28,"AB8747","Metal")
  b("Stopcock",-41,3,1.42,.84,.21,.49,"99382A","Metal")
  for k=-4,4 do
   local x=k*12
   if k~=0 then
    b("Rail",x,8.1,.56,6.38,.2,.17,"666660")
    b("Vent",x,1.83,.34,4.12,1.58,.16,ink)
    for i=0,2 do b("Louvre",x,1.37+i*.48,.46,4,.13,.16,steel) end
    if math.abs(k)==2 then
     for i=-3,3 do b("Grille",x+i*.89,7,1,.095,5.35,.1,ink,"Metal") end
     b("Grille",x,6.17,1,6.32,.11,.14,ink,"Metal")
    end
    if (k+id)%3==0 then
     b("Curtain",x+2.4,7,.63,1.16,4.98,.06,paint,"SmoothPlastic")
     b("Pot",x-.98,4.85,.59,1.24,.84,.23,"643D28")
     b("Sprig",x-.98,5.63,.62,1.5,1.13,.14,"2F4739","Grass").Shape=Enum.PartType.Ball
    end
    if math.abs(k)==3 then
     local m=(id+k)%3
     for i=0,2 do
      b("Blanket",x+i-1,17.1+10.5*m,2.62,.99,3.41,.12,({paint,cream,paint})[i+1],"SmoothPlastic")
     end
     for i=0,1 do
      b("Balcony glazing",x,29+i*10.5,2.24,8.74,5.82,.15,"23373A","Glass",nil,.34)
      b("Balcony framing",x,29+i*10.5,2.4,.21,5.82,.2,steel)
     end
    end
   end
  end
  local aerial=(id%3-1)*32
  b("Antenna",aerial,105,-4,.32,16,.32,ink,"Metal")
  for i=0,4 do b("Dipole",aerial,111-i,-4,9-i,.12,.14,ink,"Metal") end
  for _,s in {-1,1} do
   local x=s*28
   b("Soil",x,.24,16,30,.28,9,"494635","Grass")
   b("Garden rail",x,1.83,20.68,30,.21,.2,pine,"Metal")
   b("Garden rail",x,.63,20.68,30,.16,.17,pine,"Metal")
   for i=-3,3 do b("Picket",x+i*5,1,20.68,.15,1.85,.16,pine,"Metal") end
   for i=-2,2 do
    b("Hedge",x+i*4,.99,15+rand(-2,2),rand(3.2,5.4),rand(1.7,3.3),3.7,
     (i+s+id)%2==0 and "494827" or "50422D","Grass",A(.05,rand(-.4,.4),.12)).Shape=Enum.PartType.Ball
   end
   obstacle(x,20.68,30,.22)
  end
 end
 -- Re-seat the birches in the strips of soil instead of the playground and kiosks.
 local counts={0,0}
 for _,model in world:GetChildren() do
  if model.Name=="Birch" then
   local s=math.sign(model:GetPivot().X)
   local slot=s<0 and 1 or 2
   local i=counts[slot]
   counts[slot]+=1
   local z=-86-120*(i%3)+((i%6)<3 and 1 or -1)*(i<6 and 21 or i<12 and 37 or 29)
   model:PivotTo(C(s*rand(30,34),0,z+rand(-1.3,1.3)))
   parent=model base=model:GetPivot()
   obstacle(0,0,1,1)
   for k=0,5 do
    local h=1+k*1.26
    local p=base:PointToObjectSpace(model.Bark.Position)
    local xz=p*h/p.Y
    b("Birch knot",xz.X+.38*(-s),h,xz.Z,.15,.24,.63,"343632","Wood",A(-.23,k*.05,0))
   end
   for k=1,7 do
    b("Fallen",rand(-3.6,3.6),.42,rand(-2,2),rand(.4,1.1),.055,rand(.4,1.3),
     k%2==1 and "A55F28" or "8E5026","Grass",A(0,k,.05))
   end
  elseif model.Name=="Sodium" then
   parent=model base=model:GetPivot()
   obstacle(0,0,.7,.7)
   b("Band",0,4,0,.65,.53,.65,"CCCCAF")
   b("Cable box",0,6,.17,.75,1.5,.57,pine,"Metal")
  end
 end
 group("Public works",C())
 for _,z in {-33,-155,-262,-376} do
  slack(V(-49,31,z),V(49,31,z),9)
  slack(V(-49,32,z-2),V(49,32,z-2),7)
 end
 for _,z in {-49,-176,-350} do
  for i=-4,4 do b("Crossing",i*4,.048,z,2.03,.026,7.61,"A59F85","Concrete",nil,.38) end
 end
 for _,z in {-28,-114,-189,-292,-371} do
  for _,s in {-1,1} do
   b("Drain",s*17.78,.057,z,1.56,.035,3.7,ink,"Metal")
   for i=-3,3 do b("Slit",s*17.78,.094,z+i*.47,1.42,.044,.18,steel,"Metal") end
  end
  round("Manhole",8,.043,z,4.1,.058,steel)
  round("Cover",8,.084,z,3.9,.04,"272A29","DiamondPlate")
  for i=-2,2 do b("Tread",8,.123,z+i*.51,3.13-math.abs(i)*.27,.039,.127,"464D4C","Metal") end
  if z==-28 or z==-189 then
   local mist=make("ParticleEmitter","Steam",b("Steam vent",8,.18,z,1,.06,.6,ink,"Metal"))
   mist.Texture="rbxasset://textures/particles/smoke_main.dds"
   mist.Rate=4 mist.Speed=NumberRange.new(1.8,2.5) mist.Acceleration=V(-1.3,.55,-.4)
   mist.Lifetime=NumberRange.new(1.5,2.5) mist.Rotation=NumberRange.new(-180,180)
   mist.Size=NumberSequence.new(1.6,6)
   mist.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.98),NumberSequenceKeypoint.new(.33,.86),NumberSequenceKeypoint.new(1,1)})
  end
 end
 -- The first pool of fluorescent light belongs to a long closed press kiosk.
 group("Newsstand",C(38,0,-18)*A(0,-pi/2,0))
 local blue="325C64"
 obstacle(0,0,17,10)
 b("Kiosk",0,6,0,17,12,10,blue,"Metal")
 b("Eaves",0,12.12,1.3,18.6,.64,13.8,zinc,"Metal")
 b("Awning",0,10.05,6.65,18,1,3.8,blue,"Metal",A(.14,0,0))
 for i=-5,5 do b("Stripes",i*1.6,9.78,8.48,.8,1,.11,"BCB8A1","Metal",A(.14,0,0)) end
 sign("Kiosk title",0,11.06,5.24,16,1.69,"D6CEAC","AF3F24","С О Ю З П Е Ч А Т Ь")
 b("Window",0,5.72,5.12,15,6,.2,"273B3C")
 b("Roller shutter",0,5.76,5.28,5.6,6,.2,zinc,"Metal")
 for i=0,13 do b("Stripe",0,3.15+i*.41,5.41,5.59,.094,.1,steel,"Metal") end
 b("Counter",0,3.3,5.92,6,.27,2.1,steel,"Metal")
 sign("Closed",0,5.9,5.51,4.7,1.55,"A4371F","EFE2B7","ЗАКРЫТО")
 local mastheads={"ТРУД","СПОРТ","АиФ","ДОМ","17","РЕЙС","НОЧЬ","КИНО","МИР","ЗАРЯ","24","ЖИЗНЬ"}
 for i,name in mastheads do
  local x=((i-1)%2*2.15+4)*(i<7 and -1 or 1)
  local y=7.49-math.floor((i-1)%6/2)*1.78
  local bg,fg=(i%2==0 and "CBBCA1" or "A5B5AA"),brick[i%6+1]
  b("Paper",x,y,5.32,1.89,1.66,.08,bg)
  sign("Issue",x,y+.51,5.44,1.85,.5,fg,bg,name)
  b("Photo",x-.35,y-.28,5.41,.84,.83,.08,fg)
  for j=0,2 do b("Column",x+.52,y-.61+.29*j,5.43,.57,.11,.08,"726B5B") end
 end
 for i=-7,7 do b("Cladding",i*1.12,1.33,5.05,.14,2.52,.14,"557579","Metal") end
 light(b("Tube",0,9.14,6,10,.23,.47,"AAF4EA","Neon"),"8EDBEC",19,1.5)
 group("Bus shelter",C(-35,0,-23)*A(0,pi/2,0))
 b("Back",0,5,0,24,10,.3,"244744","Metal")
 b("Cap",0,10.71,4,25,.6,11,"325F5A","Metal")
 obstacle(0,0,24,.4)
 for _,s in {-1,1} do
  obstacle(s*11.88,3.8,.4,7.6)
  b("Panel",s*11.88,5,3.8,.17,9.8,7.6,"416465","Glass",nil,.34)
  for i=0,2 do b("Post",s*11.88,5.26,i*3.8,.3,10.44,.32,pine,"Metal") end
  for i=0,2 do b("Band",s*11.88,2.13+i*2.92,3.8,.27,.25,7.6,pine,"Metal") end
  b("Support",s*5,1.08,2,.64,2,2.13,zinc)
 end
 obstacle(0,2,14,2.58)
 for i=0,4 do b("Slat",0,2.1,1+i*.54,14,.32,.5,"844C2E","Wood") end
 sign("Route",0,9,8.4,22,2.37,blue,"F5EFD5","ОСТ.   МИРА                  17   43   67")
 sign("Timetable",7.31,5.98,.37,4.65,4.14,"D4C599","263237","ОТПРАВЛЕНИЕ\n23:45    00:17\n01:16    03:40\n04:44    04:44")
 sign("Banner",-3.22,5.98,.36,13,4.14,"763A27","EEDFBC","СЕВЕРСКУ   50   ЛЕТ\n1947 — 1997")
 light(b("Tube",-6,10,4,5.6,.2,.39,"C0FFD2","Neon"),"AFD8BC",16,1.5)
 -- The swing and slide form a single muted red and mustard play area.
 group("Schoolyard",C(33,0,-144))
 b("Sand",0,.18,0,25,.17,23,"736445","Sand")
 for _,s in {-1,1} do
  b("Frame",s*12.44,.46,0,.4,.65,23,"88472A","Wood")
  b("Frame",0,.46,s*11.5,25,.65,.4,"714732","Wood")
 end
 obstacle(-1,0,15,.54)
 for _,x in {-8,6} do for _,z in {-3,3} do obstacle(x,z,.43,.65) end end
 obstacle(1,-7,14,4)
 local mustard="AC8C3A"
 b("Slide",2.5,3.52,-7,11,.33,3.7,"7D8D91","Metal",A(0,0,-.55))
 b("Platform",-3.64,6.33,-7,3,.32,4,mustard,"Metal")
 for i=1,7 do b("Rung",-5,.8*i,-7,.21,.21,3.55,mustard,"Metal") end
 for _,s in {-1,1} do
  for _,x in {-5,-2.36} do b("Rail",x,4.72,-7+s*1.82,.21,9.34,.21,rust,"Metal") end
  b("Rail",-3.68,9.37,-7+s*1.82,2.81,.2,.2,rust,"Metal")
  b("Runner",2.5,3.95,-7+s*1.78,11,.94,.18,rust,"Metal",A(0,0,-.55))
 end
 for i=0,5 do
  local tire=b("Tyre",8.5,.58,9-i*2.28,.96,2.14,2.14,({mustard,rust,pine})[i%3+1],"Rubber")
  tire.Shape=Enum.PartType.Cylinder
  b("Hole",8.5,.58,9-i*2.28,1.02,1.18,1.18,ink,"Rubber").Shape=Enum.PartType.Cylinder
 end
 group("Cooperative",C(-46,0,-146)*A(0,pi/2,0))
 for i=-1,1 do
  local x=i*15.3
  local metal=({pine,"68453A","636E76"})[i+2]
  b("Garage",x,5,-4,15,10,17,metal,"Metal")
  b("Eaves",x,10.3,-4,15.2,.39,18.8,zinc,"Metal")
  obstacle(x,-4,15,17)
  for k=-6,6 do b("Rib",x+k*1.07,5,4.58,.22,9.88,.21,metal,"Metal") end
  b("Join",x,5,4.71,.15,9.91,.15,ink)
  sign("Number",x-3,8.03,4.88,2.36,1.4,metal,"D8D7BE",tostring(i+24))
  for _,s in {-1,1} do
   b("Lock",x+s*.52,4.41,4.77,.57,1.51,.22,zinc,"Metal")
   for k=1,2 do b("Hinge",x+s*6.8,1.3+k*2.73,4.86,.8,.42,.24,ink,"Metal") end
  end
 end
 light(b("Porcelain",0,10.3,5.42,1.3,.52,.56,"FFCF7F","Neon"),"FFAC62",20,2.1)
 -- A neglected estate car at the garage. No use of third-party mesh assets.
 group("Wreck",C(-30,0,-146)*A(0,.15,0))
 obstacle(0,0,7.4,15.2)
 local red="743C2D"
 b("Body",0,2.21,0,6.9,1.95,14.7,red,"Metal")
 b("Roof",0,5.59,1.8,6.25,.25,10,red,"Metal")
 b("Windows",0,4.34,1.79,6.19,2.44,9.87,"1D292A","SmoothPlastic")
 b("Rack",0,6,2,6,.24,8,ink,"Metal")
 for _,s in {-1,1} do
  b("Rack",s*2.9,6.35,2,.16,.68,8,steel)
  b("Bumper",0,1.41,s*7.51,7.28,.46,.42,zinc,"Metal")
  b("Tail",s*2.75,2.4,7.4,1.02,1.06,.21,"622626","Glass")
  b("Head",s*2.51,2.41,-7.4,1.45,.95,.18,"AEA489","Glass")
  for i=0,3 do b("Pillars",s*3.13,4.35,-3+i*3.19,.25,2.45,.31,red,"Metal") end
  for _,z in {-4.78,4.78} do
   b("Tyre",s*3.26,1.25,z,.91,2.34,2.34,ink,"Rubber").Shape=Enum.PartType.Cylinder
   b("Hub",s*3.71,1.25,z,.14,1.41,1.41,zinc,"Metal").Shape=Enum.PartType.Cylinder
  end
  b("Side trim",s*3.48,2,0,.09,.16,14,zinc,"Metal")
 end
 sign("Plate",0,2.31,7.45,3,.85,"D8D2BE",ink,"Т 017 ЕС  36")
 for i=1,14 do b("Leaf",rand(-3,3),3.22,rand(-7,-3.6),.33,.038,.44,"A9702C","Grass",A(0,i,0)) end
 group("Substation",C(-38,0,-268)*A(0,pi/2,0))
 b("Transformer",0,6,-3,26,12,16,"73614C","Brick")
 obstacle(0,-3,26,16)
 b("Roof",0,12.41,-3,27,.83,18,zinc)
 for _,s in {-1,1} do
  local x=s*5.7
  b("Steel door",x,4.93,5.2,8.94,9.78,.44,"41534D","Metal")
  for i=0,6 do b("Vent",x,1+i*.36,5.49,7,.15,.19,ink,"Metal") end
  sign("Danger",x,6.03,5.5,4.6,2.77,"D7B84C","3E2119","НЕ ВЛЕЗАЙ\nУБЬЁТ!")
  b("Latch",x-3.49,4.5,5.57,.14,.8,.29,steel)
  for i=0,2 do
   round("Isolator",x-2+i*2,14.1,-3,1.56,2.7,"9DA4A3")
   for k=0,2 do round("Collar",x-2+i*2,13.4+k*.7,-3,1.98,.2,"756C60") end
  end
  slack(V(x,15.46,-3),V(24*s,33,-11),4)
 end
 sign("Box ID",0,11.02,5.21,6.23,1.41,"444A48","FCF0C1","ТП  04 – 44")
 light(b("Cage light",0,9.4,6,.68,.75,.66,"F27A4B","Neon"),"FE6730",17,1.82)
 group("Archive",C(46,0,-275)*A(0,-pi/2,0))
 b("Store",0,5,-4,23,10,9,"685D47","Brick")
 b("Overhang",0,10.43,-1,24,.82,17,"585C5B","Metal")
 b("Shutter",0,4,.72,8,8,.35,pine,"Metal")
 for i=-6,6 do b("Profile",i*.55,4,.95,.16,7.88,.18,pine,"Metal") end
 sign("Name",0,8.95,1.16,12,1.45,"153D49","D7CDC0","ШТАБ   ЭВАКУАЦИИ")
 for _,s in {-1,1} do
  for i=0,2 do
   local x=(5.31+i*2.35)*s
   b("Crate",x,1.27,2.4,2.28,2.29,3.54,"684F39","WoodPlanks")
   b("Strap",x,1.27,2.4,.33,2.37,3.63,"342F27","Metal")
  end
  obstacle(s*7.71,2.4,7,3.53)
 end
 sign("Memo",-2,4.83,1.21,2.03,2.56,"DAD0AB","6D261C","14.10.97\nВСЕ\nВЫЕХАЛИ")
 light(b("Bulb",0,9.81,5.2,2,.29,.45,"FFE8C5","Neon"),"C6DECD",18,1.2)
 group("Last checkpoint",C(0,0,-407))
 b("Concrete",0,2.04,-3,106,4,2.83,"717571")
 for i=-6,6 do
  local x=i*7.3
  b("Marker",x,3.22,-1.47,6.6,.53,.2,"D8BE80")
  b("Post",x,7.27,-3,.29,7,.31,ink,"Metal")
 end
 for i=0,6 do b("Wire",0,4+i,-3,100,.07,.07,ink,"Metal") end
 for _,s in {-1,1} do
  b("Arm support",s*16,3,3,1.63,6,1.62,steel,"Metal")
  light(b("Beacon",s*16,6.46,3,1,.94,1,"FF3C1D","Neon"),"FF3814",11,1.21)
 end
 b("Boom",0,4,3,34,.81,.61,"DED7BB","Metal")
 for i=-5,5 do b("Flag",i*3,4,3.34,1.65,.83,.08,"9F371F","Metal",A(0,0,.13)) end
 sign("Stop",0,8,-2,25,4.25,"7D241C","FCDEB3","ВЫЕЗД   ЗАКРЫТ")
 sign("Road sign",0,13,-2,37,4.65,"1B4762","FBF2D9","СЕВЕРСК – 17")
 b("Strike",0,13,-1.86,35,.54,.11,"AD372A",nil,A(0,0,.1))
 -- The depot counter is visible both from the return route and from the shop.
 group("Dispatch",C(0,0,32)*A(0,pi,0))
 obstacle(13.5,3,12,3)
 for _,x in {-13.9,13.9} do
  b("Vent pipe",x,7,.59,.56,14,.62,zinc,"Metal")
  for i=1,3 do b("Coupler",x,i*4,.64,.76,.38,.76,steel,"Metal") end
 end
 for _,x in {-22,22} do
  sign("Bay",x,7.11,.84,3.58,2.24,ink,"D8BF79",x<0 and "02" or "01")
  for _,s in {-1,1} do
   b("Strip",x+s*7.99,3.1,.81,.8,6.2,.53,"E3AD44","Metal")
   for i=0,4 do b("Stripe",x+s*7.99,.64+i*1.21,1.1,.81,.51,.08,ink,"Metal",A(0,0,.26)) end
  end
 end
 for i=-7,7 do b("Shade",i,8.42,.84,.83,.87,.18,"7E5332","Wood") end
 for i=0,5 do b("Blind",0,8.03-i*.29,1,14.8,.15,.15,"634729","Wood") end
 for _,x in {-6,6} do
  b("Binder",x,4.02,1.31,1.44,1.69,.55,pine,"SmoothPlastic")
  b("Index",x,4.02,1.61,.91,.32,.06,cream)
 end
 b("Desk lamp",-3.31,3.38,1.61,1.44,.24,1.33,ink,"Metal")
 rod("Neck",V(-3.31,3.4,1.61),V(-4,5.17,1.61),.16,ink)
 rod("Neck",V(-4,5.17,1.61),V(-2.87,6.18,1.93),.16,ink)
 round("Shade",-2.68,5.94,1.92,1.58,.65,pine)
 light(round("Light",-2.68,5.61,1.92,1.3,.12,"FFCE7A","Neon"),"FFCB7A",5.2,1.55)
 for i=1,5 do b("Ledger",-.94,3.3+i*.085,1.64,2.43,.08,1.44,"C7B58E","SmoothPlastic",A(0,.05*i,0)) end
 b("Telephone",2.4,3.62,1.66,2.43,.77,1.45,"502B1F","SmoothPlastic")
 b("Handset",2.4,4.26,1.42,2.89,.38,.49,ink,"SmoothPlastic")
 for _,s in {-1,1} do b("Grip",2.4+s*1.22,4.11,1.42,.64,.67,.68,ink,"SmoothPlastic") end
 for k=1,4 do b("Dial",1.56+k*.33,3.61,2.41,.2,.26,.15,cream) end
 sign("Hours",-10.64,6,.53,5,4.19,pine,"E6D9B6","ВЫДАЧА\n22:00 – 04:44")
 sign("Leave",10.3,9,.61,4.57,1.66,"7D3B25","FFE5B6","ПОСТ № 1")
 for k=1,9 do
  local x=k%4*3+9
  sign("Order",x+.85,1.4+math.floor(k/4)*2.5,4.59,.94,.64,"D1C2A0",ink,"0"..k)
 end
end
-- Second shift. Cut an actual window through the facade and leave space behind the sill.
do
 local prev,origin=parent,base
 for _,id in {12,13,16} do
  local blockModel=world["Block"..id]
  local cf=blockModel:GetPivot()
  local original=blockModel.Prefabricated
  local wallColor=original.Color:ToHex()
  local frame=cf*C(-12,0,0)
  for _,p in blockModel:GetChildren() do
   if p:IsA("BasePart") then
    local v=frame:PointToObjectSpace(p.Position)
    if math.abs(v.X)<3 and math.abs(v.Y-17.5)<.2 and
      (p.Name=="Casing" or p.Name=="Pane" or p.Name=="Blind" or p.Name=="Transom") then
     p:Destroy()
    elseif p.Name=="Joint" and math.abs(v.X)<.1 then
     local upper=p:Clone()
     p.Size=V(.16,12.83,.08) p.CFrame=frame*C(0,8.415,.05)
     upper.Size=V(.16,77.83,.08) upper.CFrame=frame*C(0,59.085,.05) upper.Parent=blockModel
    end
   end
  end
  original.Size=V(112,98,23)
  original.CFrame=cf*C(0,49,-20.5)
  parent=blockModel base=frame
  b("West panel",-23.525,49,-4.5,40.95,98,9,wallColor)
  b("East panel",35.525,49,-4.5,64.95,98,9,wallColor)
  b("Spandrel",0,7.4625,-.17,6.1,14.925,.34,wallColor)
  b("Lintel",0,59.0375,-4.5,6.1,77.925,9,wallColor)
  local room=make("Model","WatchRoom",blockModel)
  room.WorldPivot=frame*C(-.19,10.43,-3.08)
  parent=room
  b("Floor",0,5.215,-4.67,6.1,10.43,8.66,"3D322B","WoodPlanks")
  b("Wallpaper",0,15.25,-8.853,6.1,9.65,.22,"282828","SmoothPlastic")
  for _,s in {-1,1} do
   b("Jamb",s*3.165,17.5,.17,.23,5.62,.35,"383F41","Metal")
   b("Crosspiece",0,17.5+s*2.675,.17,6.31,.2,.35,"383F41","Metal")
   for k=0,3 do
    b("Drape",s*(2.44+.161*k),17.55,-.49-.094*(k%2),.202,5.67,.147,k%2==1 and "493932" or "645047","Fabric")
   end
  end
  b("Mullion",1.58,17.5,.46,.153,5.16,.19,"526164","Metal")
  local glass=b("Glass",0,17.5,.352,6.1,5.15,.058,"17262F","SmoothPlastic")
  glass.CanQuery=false glass.CastShadow=false
  local bulb=b("Bulb",-1.56,19.77,-4.65,.27,.39,.27,"60452B","SmoothPlastic")
  bulb.Shape=Enum.PartType.Ball
  local lamp=light(bulb,"FFB45D",9,2.4)
  lamp.Enabled=false
 end
 parent,base=prev,origin
end
workspace.CurrentCamera.CFrame=CFrame.lookAt(V(-9,4.4,19),V(-8.6,5,-11))
return #world:GetDescendants()
