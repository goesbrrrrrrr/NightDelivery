-- Extensions to the prebuilt district. No destructive edit to the source
-- map. Each client prepares the same streets before caching its obstacles.
local R=require(script.Parent.Roads)
local M=require(script.Parent.Masonry)
local town=workspace:WaitForChild("Seversk")
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local hex=Color3.fromHex
local pi=math.pi
local iron,moss,coal,sand,ochre,rust="4B5554","38534A","161C1F","C9BF9E","F3BB6B","82492F"
local rand=Random.new(174619)
local function between(a,b) return rand:NextNumber(a,b) end
local function relocate()
 local avenue=town.Avenue
 for _,p in avenue:GetChildren() do
  if p.Name=="Silhouette" and p.Position.X<0 then
   p.Position+=V(-158,-5,0)
  elseif (p.Name=="Kerb" or p.Name=="Walk") and p.Position.X<0 then
   local z=p.Position.Z
   for _,at in {R.south,R.north} do
    local dz=z-at
    local cut=24-math.abs(dz)
    if cut>=9.92 then p:Destroy() break end
    if cut>0 then p.Size-=V(0,0,cut) p.Position+=V(0,0,math.sign(dz)*cut*.5) end
   end
  end
 end
 local garage=town.Cooperative
 garage:PivotTo(C(-110,0,-203)*A(0,-pi/2,0))
 town.Wreck:PivotTo(C(-125,0,-202)*A(0,-.27,0))
 local lamp,trees
 for _,o in town:GetChildren() do
  if o.Name=="Sodium" then
   local pos=o:GetPivot().Position
   if pos.X<0 then
    lamp=lamp or o
    if math.abs(pos.Z-R.north)<22 then o:PivotTo(o:GetPivot()+V(0,0,-356-pos.Z)) end
   end
  elseif o.Name=="Birch" then
   local pos=o:GetPivot().Position
   trees=trees or o
   if pos.X<0 and (math.abs(pos.Z-R.south)<23 or math.abs(pos.Z-R.north)<25) then
    o:PivotTo(C(-122,0,pos.Z<R.south-50 and -343 or -244))
   end
  end
 end
 local road=M.model(town,"Котельная")
 local p,label,rod,block=M.build(road)
 local function asphalt(x,z,w,d)
  local o=p("Patch",x,-.53,z,w,1,d,"363F42","Asphalt")
  o.CanCollide=true
 end
 asphalt(-133,-254,158,358)
 -- The original main road is 120 studs wide under its pavements. Breaks
 -- at the kerb are cut above it, avoiding a lip across the junction.
 local function path(x,z,w,d)
  p("Paving",x,.026,z,w,.19,d,"585D5A")
 end
 for _,s in {-1,1} do
  for i=0,22 do
   local z=-153-i*10
   if s==-1 or i>=2 and i<=20 then
    local x=R.west+s*19
    p("Kerb",x,.125,z,.5,.32,9.86,"828783")
    path(x+s*15,z,29.45,9.93)
   end
  end
 end
 for _,z in {R.south,R.north} do
  local outward=z==R.south and 1 or -1
  for k=0,10 do
   local x=-25-k*10.6
   p("Line",x,-.008,z,4.4,.022,.23,"A99D7F")
   for _,s in {-1,1} do
    p("Kerb",x,.13,z+19*s,10.48,.33,.5,"86887F")
    if k>=3 then path(x,z+34*s,10.53,29.42) end
   end
  end
  path(-167,z+34*outward,62,29.42)
  p("Kerb",-156,.13,z+19*outward,38,.33,.5,"878980")
  p("Kerb",-175,.13,z+13*outward,.5,.33,12,"878980")
  for i=1,4 do
   p("Yield",-26,.079,z-12+i*4,.62,.03,2.4,"C6B392","Concrete",nil,.27)
  end
 end
 for k=0,21 do
  p("Line",R.west,-.005,-159-k*10,.21,.03,3.8,"9C8F72")
 end
 for n=1,270 do
  local axis=n%3==0
  local x=axis and -156+between(-17,17) or between(-164,-24)
  local z=axis and between(-390,-129) or (n%2==0 and R.north or R.south)+between(-17,17)
  local o=p("Oil",x,.009,z,between(1,7),.018,between(.31,3),"1F343F","Glass",A(0,between(-.5,.5)+(axis and pi*.5 or 0),0),.33)
  o.Reflectance=.16
 end
 for _,row in {{-70,-125,pi},{-133,-168,-pi/2},{-177,-247,pi/2},{-135,-283,-pi/2},{-177,-355,pi/2},{-92,-359,pi}} do
  local obj=lamp:Clone()
  for _,o in obj:GetChildren() do
   if o.Name=="Wire" then o:Destroy() end
  end
  obj:PivotTo(C(row[1],0,row[2])*A(0,row[3]+pi,0))
  obj.Parent=town
 end
 for _,row in {{-186,-186},{-188,-233},{-124,-274},{-189,-293},{-183,-341},{-121,-348},{-85,-405},{-147,-414}} do
  local tree=trees:Clone()
  tree:PivotTo(C(row[1],0,row[2])*A(0,between(-pi,pi),0))
  tree.Parent=town
 end
end
-- Clip the original western slabs back to the arch. Split the ground
-- floor around a 14.8 stud vestibule with intact upper storeys. The lit
-- room on the second floor still has its own wall and sill.
local function split(model,part,low,high)
 local frame=model:GetPivot()
 local at=frame:PointToObjectSpace(part.Position)
 local left,right=math.max(at.X-part.Size.X*.5,low),math.min(at.X+part.Size.X*.5,high)
 local foot,top=at.Y-part.Size.Y*.5,at.Y+part.Size.Y*.5
 local function slice(a,b,bottom,y)
  if b-a<.02 or y-bottom<.02 then return end
  local q=part:Clone()
  q.Size=V(b-a,y-bottom,part.Size.Z)
  q.CFrame=frame*C((a+b)*.5,(bottom+y)*.5,at.Z)
  q.Parent=model
 end
 slice(left,right,math.max(foot,10.48),top)
 if foot<10.48 then
  slice(left,math.min(-7.3,right),foot,math.min(top,10.48))
  slice(math.max(7.3,left),right,foot,math.min(top,10.48))
 end
 part:Destroy()
end
local function fronts(n)
 local model=town["Block"..n]
 local porch=town["Entrance"..n]
 local frame=model:GetPivot()
 local low=n==13 and -35.6 or -56
 local high=n==11 and 35.6 or n==15 and 28.7 or 56
 local skin=({[11]="7D8070",[12]="736458",[13]="65716E",[14]="A08A6F",[15]="5D6A6F",[16]="69605B"})[n]
 for _,group in {model,porch} do
  for _,o in group:GetChildren() do
   if not o:IsA("BasePart") then continue end
   local v=frame:PointToObjectSpace(o.Position)
   local x,y,z=v.X,v.Y,v.Z
   local name=o.Name
   if name=="West panel" or name=="East panel" or name=="Prefabricated" or name=="Basement" then
    if name~="Basement" then o.Color=hex(skin) end
    split(model,o,low,high)
   elseif name=="Coping" or name=="Seam" or name=="Gas main" then
    if low>-56 or high<56 then
     o.Size=V(high-low+(name=="Coping" and 1 or 0),o.Size.Y,o.Size.Z)
     o.CFrame=frame*C((high+low)*.5,y,z)
    end
    if y<9 and name=="Seam" then o:Destroy() end
   elseif x<low or x>high or (name=="Joint" and math.abs(x)<.5 and y<61)
    or name=="Joint" and math.abs(x)<.5 and y<15
    or name=="Soil" and (x-15<low or x+15>high)
    or (name=="Garden rail" or name=="StreetObstacle") and (x-15<low or x+15>high) and math.abs(z-20.68)<1 then
    o:Destroy()
   elseif name=="Picket" or name=="Hedge" then
    if x<0 and low>-56 or x>0 and high<56 then o:Destroy() end
   elseif name=="Flyer" and x> -8 then o:Destroy()
   elseif name=="Seam" and y>10 and n==12 then o.Color=hex("332421") end
  end
 end
 local p,label,rod,block=M.build(model,frame)
 block((low-7)*.5,-15,-7-low,30)
 block((high+7)*.5,-15,high-7,30)
 -- The west lane faces the original back walls. Give them utility
 -- windows, ducts and survey marks so that the loop is two-sided.
 if n%2==1 then
  for x=math.ceil((low+4)/12)*12,high-4,12 do
   for j=0,8 do
    local bright=between(0,1)<.064
    p("Rear window",x,6+j*10.51,-32.13,5.22,5.2,.3,bright and "A87849" or "1D3036",bright and "Neon" or "Glass")
    p("Rear mullion",x-.83,6+j*10.51,-32.32,.19,5.21,.2,iron)
   end
  end
  for _,x in {low+1,high-1} do p("Waste stack",x,43,-32.53,.61,86,.56,iron,"Metal") end
 end
 if n==11 then
  for j=0,3 do
   local x=low+6+j*11
   p("Band",x,14.7,.34,10.93,1.58,.41,j%2==0 and "6B422D" or "B99969","Brick")
  end
 elseif n==12 then
  p("Brickband",0,10.72,.28,111,1.18,.44,"814B35","Brick")
  for x=-42,42,12 do p("Pier",x,43,.2,1.64,85,.76,"794A37","Brick") end
 elseif n==13 then
  for k=1,16 do
   local start=between(8,38)
   local drop=between(2,12)
   p("Water line",start,32-drop/2,.27,between(.22,1.3),drop,.11,"292C27","Concrete",nil,.34)
  end
  for i=0,2 do
   p("Board",12,5.7+i*1.41,.84+i*.07,7.88,.97,.15,"574631","Wood",A(0,0,i==1 and -.53 or .21))
  end
 elseif n==14 then
  for _,s in {-1,1} do
   p("Fire escape",s*28,41,2.1,10.48,1.22,3.98,"8E774C")
   for k=1,4 do
    p("Balcony",s*24,k*10.5+3.36,2.1,10.07,.62,4.19,"8C9483")
    for j=-4,4 do p("Baluster",s*24+j,k*10.5+5,4.05,.14,3.26,.14,"554633","Metal") end
    p("Railing",s*24,k*10.5+6.6,4.05,9.3,.14,.15,"554633","Metal")
   end
  end
 elseif n==15 then
  for j=1,8 do
   p("Elevator spine",6,7+10.5*j,1.2,2.47,10.5,2.68,"555355")
   p("Slit",6,8+10.5*j,2.6,.64,6.11,.12,j==3 and "A13927" or "251E23",j==3 and "Neon" or "Glass")
  end
  for _,x in {-9,9} do rod(V(x,10.7,1),V(x,26,4),.24,rust) end
 else
  for _,x in {-25,-12,24} do
   for j=0,3 do
    p("Blister",x+between(-2,2),8+4*j,.7,between(.6,3),between(5,15),.13,"241F20","Concrete",nil,.32)
   end
   p("Crate",x,4.1,.98,7.68,.78,.28,"614A34","Wood",A(0,0,-.55))
  end
 end
end
local function newBlock(n)
 local site=R.blocks[n]
 local frame=site.door
 local tower=M.model(town,"Block"..n,frame)
 local entry=M.model(town,"Entrance"..n,frame)
 local p,label,rod,block=M.build(tower,frame)
 local hostel=n==19
 local broken=n==18
 local height=site.floors*10.5+10.7
 local brick=hostel and "Brick" or "Concrete"
 local tint=hostel and "804C3C" or broken and "706459" or "717C7F"
 local accent=hostel and "435940" or broken and "814C36" or "324C61"
 local width=hostel and 44 or 45
 local right=broken and 19 or width
 local function wall(a,b)
  p("Foundation",(a+b)*.5,5.25,-16,b-a,10.5,32,tint,brick)
  p("Basement",(a+b)*.5,1.3,0,b-a,2.6,.57,"484B49")
  block((a+b)*.5,-16,b-a,32)
 end
 wall(-width,-7.3) wall(7.3,right)
 p("Floors",(right-width)*.5,5.25+height*.5,-16,width+right,height-10.5,32,tint,brick)
 p("Roof",(right-width)*.5,height,-16,width+right+1.6,1.15,33.8,iron)
 p("Lift housing",3,height+4,-13,15,8,13,tint)
 p("Air vent",3,height+6,-6.32,7.26,1.64,.55,iron,"Metal")
 local function window(x,y)
  local lit=between(0,1)<(broken and .045 or hostel and .23 or .11)
  local color=lit and (hostel and "F0AD64" or broken and "B9643D" or "B3CEC9") or (between(0,1)>.65 and "1A2228" or "20343A")
  local w=hostel and 4.68 or 6.05
  p("Lintel",x,y,.14,w+.6,6.1,.38,hostel and "AB8B6D" or "53554C",brick)
  p("Pane",x,y,.36,w,5.41,.2,color,lit and "Neon" or "Glass")
  p("Transom",x+.42,y,.56,.18,5.47,.18,hostel and sand or iron,"Wood")
  p("Sill",x,y-2.89,.44,w+.97,.38,1.48,"9B9382")
  if hostel or lit then
   p("Divider",x,y+1.1,.54,w,.17,.22,hostel and sand or iron,"Wood")
   if lit then p("Blind",x-1.11,y,.49,2.16,5.32,.052,"52422F","Fabric",nil,.34) end
  end
 end
 for j=0,site.floors do
  local y=6.1+j*10.5
  for i=-3,broken and 1 or 3 do
   local x=12*i
   if i~=0 or j>0 and n~=20 then window(x,y) end
  end
  if hostel or j>0 and not broken then
   p("Course",0,y-3.63,.32,2*width,.51,1.22,hostel and "BA916D" or "4D666D",brick)
  end
 end
 for _,s in {-1,1} do
  local q=s<0 and -width or right
  p("Soil pipe",q-s*.65,height*.49,.67,.5,height*.98,.51,"3C423D","Metal")
  for i=0,site.floors-1 do
   p("Side",q+s*.08,6.1+10.5*i,-19,.22,4.15,3.8,"1B272B","Glass")
   p("Coupling",q-s*.65,i*10.5+6,.69,.66,.29,.71,iron,"Metal")
  end
 end
 if broken then
  -- A portable inspection lamp grazes the remains of the stairwell.
  for _,s in {-1,1} do
   rod(V(26,3.54,16),V(26+1.75*s,.18,16+1.12*s),.16,iron)
  end
  rod(V(26,3.54,16),V(26,.18,14.4),.16,iron)
  p("Tripod",26,3,16,.21,5.6,.24,"8E6326","Metal")
  local lamp=CFrame.lookAt(V(0,0,0),V(4,14,-13))
  p("Housing",26,5.8,16,2.4,1.58,1.38,"47443C","Metal",lamp)
  local lens=p("Inspection light",26.17,6.36,15.46,2.2,1.2,.26,"96D1E4","Neon",lamp)
  local cone=M.point(lens,"9BD1DF",43,6.95,"Front")
  cone.Angle=73
  block(26,16,2.8,2.6)
  M.point(p("Dust",32,30,-4,.2,.2,.2,"21303A",nil,nil,1),"A3BDC8",24,2.3)
  M.point(p("Spark",25,43,-5,.34,.23,.49,"F77537","Neon"),"FF6817",19,2.88)
  for _,v in {V(25,4,0),V(38,25,-1)} do
   local smoke=Instance.new("ParticleEmitter")
   smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
   smoke.Color=ColorSequence.new(hex("A9B6B6"))
   smoke.Rate=2.1 smoke.Lifetime=NumberRange.new(2.6,4)
   smoke.Acceleration=V(-2.2,1,1) smoke.Speed=NumberRange.new(1.3,1.95)
   smoke.Size=NumberSequence.new(2,9)
   smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.92),NumberSequenceKeypoint.new(.47,.8),NumberSequenceKeypoint.new(1,1)})
   smoke.Parent=p("Draft",v.X,v.Y,v.Z,.3,.2,.3,iron,nil,nil,1)
  end
  -- Shell with an exposed end. Each room has depth, a return wall,
  -- a scorched beam, projecting rebar and a different fracture line.
  p("Burnt stack",30.6,36,-30,23.2,72,3.6,"393936","Brick")
  for j=0,7 do
   local endX=if j<4 then 44 elseif j==4 then 40 elseif j==5 then 36 elseif j==6 then 28 else 22
   local y=j*10.5
   local z=math.max(1,(j-2)*1.4)
   local tilt=j>2 and -.031*between(.3,2) or 0
   p("Spine",20.1,y+4.9,-12,1,9.79,23.6,"474137","Brick")
   if j<5 then
    p("Jamb",endX-.54,y+4.8,-18,1.08,9.6,21,"383331","Brick")
    p("Char",27,y+4.1,-19,13.4,8.2,.62,"292827")
    p("Black door",30,y+3.86,-18.48,4.4,7.64,.53,"101A1A")
   end
   p("Slab",(19+endX)*.5,y+.2,-14-z*.5,endX-19,.94,28-z,"615A50",nil,A(0,0,tilt))
   for i=1,7 do
    local x=between(19.2,endX)
    local length=between(.6,3)
    p("Break",x,y+tilt*(x-26),-z+length*.41,between(.74,2.8),between(.62,1.37),length,"736954","Concrete",A(between(-.5,.5),.21,between(-.5,.5)))
    rod(V(x,y+.28,-z),V(x+between(-1,1),y-between(0,2),-z+length+1),.093,rust)
   end
   if j==3 or j==5 then
    p("Loose slab",33,y+6,-3,14.4,.83,9.1,"6C6356","Concrete",A(.15,0,-.52))
    rod(V(26,y+9.4,-5),V(37,y+1.3,-1),.2,rust)
   end
   if j==2 then
    local light=p("Emergency",28,y+7,-7,2.6,.41,.38,"C55930","Neon")
    M.point(light,"FA591C",17,1.6)
    p("Bed",24,y+1.24,-4,4,.48,7,"5D4836","Wood")
   end
  end
  for i=1,39 do
   local x=between(19,43)
   p("Rubble",x,between(.6,1.7),between(-2,10),between(1,8),between(.85,2.8),between(1,5),i%2==0 and "6A6156" or "454441","Concrete",A(between(0,.82),i,between(-.73,.73)))
  end
  for _,x in {16,26,36,46} do
   p("Stanchion",x,2.68,12,.3,5.36,.3,rust,"Metal",A(0,0,.03))
   block(x,12,.45,.45)
  end
  for j=1,2 do
   p("Tape",31,1.46+j*.94,12,30,.46,.05,"CBA765","Fabric",A(0,0,.042))
   for i=-7,7 do p("Stripe",31+i*2,1.46+j*.94+i*.084,12.05,.74,.46,.05,"88331E","Fabric",A(0,0,.035)) end
  end
  block(31,2,31,20)
  label("Condemned",18,4.43,12.35,7.5,2,"772918","FFE4BD","ОБВАЛ")
  label("Inspection",10,3.94,.76,5.34,1.31,"704630","FFCEA3","АВАРИЙНЫЙ")
 elseif hostel then
  for i=-3,3 do p("Pier",i*12+5,31,.46,1.05,62,.93,"663B2C","Brick") end
  for i=0,4 do
   local y=10.4+i*10.5
   p("Escape",-27,y,3.54,16,.47,6.34,rust,"DiamondPlate")
   for k=-3,3 do p("Bar",-27+k*2.35,y+1.6,6.55,.18,3.27,.2,iron,"Metal") end
   for _,h in {1,3.07} do p("Handrail",-27,y+h,6.55,15,.15,.18,iron,"Metal") end
   local s=i%2==0 and 1 or -1
   for k=1,14 do p("Rung",-27+s*(k*.78-5.8),y+.75*k,3.74,1.18,.18,3.6,iron,"DiamondPlate") end
   for _,z in {2,5.45} do rod(V(-27-s*5.58,y+2,z),V(-27+s*5.42,y+12.5,z),.19,rust) end
  end
  for _,x in {-34,-20} do p("Prop",x,31,5.66,.47,62,.5,rust,"Metal") block(x,5.66,.58,.58) end
  label("Board",-24,9.76,6.84,16.3,2.27,"283D38","DCBC85","ОБЩЕЖИТИЕ № 2")
  for i=0,5 do
   local x=18+3.25*i
   local y=17-.34*math.sin(math.pi*i/5)
   p("Drying",x,y-1.8,3.55,2.82,3.62,.08,i%2==1 and "A79B85" or "625454","Fabric",A(0,0,.11*i-.27))
  end
  rod(V(15,17,3.61),V(39,17,3.61),.086,iron)
  label("Faculty",24,10.72,.99,19.5,1.93,"3F302D","DEBF91","ТЕПЛОСЕТЬ     •     1958")
 else
  for k=1,9 do
   local y=5.8+k*10.5
   p("Glazing",0,y,1.8,9.56,9.91,.54,k==6 and "597D78" or "1D383C",k==6 and "Neon" or "Glass")
   for _,x in {-4.78,4.78} do p("Fin",x,y,1.82,.47,10.5,4.3,"778B86") end
   for x=-3,3,1.5 do p("Mullion",x,y,2.17,.17,10.5,.27,iron,"Metal") end
   for _,s in {-1,1} do
    p("Wind break",s*23,y-2.12,2.4,16,3.88,1.12,k%2==0 and "3E606B" or "697875")
    p("Slab",s*23,y-4.22,1.84,16.7,.58,4.25,"838889")
   end
  end
  label("Number",-29,22,3.82,15,17,"293F47","B7C7B7","20",nil,"Code")
  for i=-5,5 do
   p("Icicle",17+i,10.24,.84,.18,between(1.02,3.61),.17,"766758","Metal")
  end
 end
 -- Reuse the street's construction details. The intercom, lock and
 -- moving leaf are fitted on all addresses by the same carpenter.
 for _,o in town.Block14:GetChildren() do
  if table.find({"Door","Pull","Porch","Awning","Porch lamp","Address","Street","Flats"},o.Name) then
   local copy=o:Clone() copy.CFrame=frame*town.Block14:GetPivot():ToObjectSpace(o.CFrame)
   if o.Name=="Address" then copy.Print.Ink.Text=tostring(n)
   elseif o.Name=="Street" then copy.Print.Ink.Text=site.street
   elseif o.Name=="Door" then copy.Color=hex(accent)
   elseif o.Name=="Flats" then copy.Print.Ink.Text="КВ. 1 – "..site.floors*4 end
   copy.Parent=tower
  end
 end
 for _,o in town.Entrance14:GetChildren() do
  if o:IsA("BasePart") then
   local cf=town.Entrance14:GetPivot():ToObjectSpace(o.CFrame)
   if math.abs(cf.X)<=11 and cf.Y<10.7 and o.Name~="Clamp" then
    local copy=o:Clone() copy.CFrame=frame*cf copy.Parent=entry
   end
  end
 end
 local lamp=tower["Porch lamp"].Lamp
 lamp.Color=hex(broken and "FF632D" or (hostel and "CBDB89" or "80C5D8"))
end
local function landmark()
 -- Brick opening and flats over the access road. The tram clearance
 -- leaves a dark slice of sky beyond the roofs when the driver turns.
 local m=M.model(town,"Проезд под домом",C(-49,0,R.south)*A(0,pi/2,0))
 local p,label,rod,block=M.build(m)
 for _,side in {-1,1} do
  p("Pier",side*22.38,8,-16,5.08,16,32,"57463A","Brick")
  block(side*22.38,-16,5,32)
  p("Guard",side*19.68,1.21,-16,.62,2.4,32,"302F2B")
  for i=0,3 do
   p("Reflector",side*19.53,2.5,-i*9,.56,.4,1.4,"C98D49","Neon")
   p("Rib",side*18.6,13.43,-i*10,3.8,4,1.76,"695E4D",nil,A(0,0,-side*.6))
  end
 end
 p("Passage",0,26.8,-16,50,24,32,"766956","Brick")
 p("Top",0,39.16,-16,51,1.23,33,iron)
 for _,side in {0,-32} do
  for i=-3,3 do
   p("Pane",i*6.28,30.18,side,4.2,6.56,.44,i==-2 and "915F3B" or "1D2124",i==-2 and "Neon" or "Glass")
   p("Frame",i*6.28+.58,30.18,side,.21,6.66,.62,iron)
  end
  local front=side==0
  label("Direction",0,19.5,front and .27 or -32.27,29,3.95,"1A393D","E6D7AA",front and "↑   КОТЕЛЬНАЯ    18 • 19" or "↑   УЛИЦА   МИРА",front and A(0,pi,0) or C())
 end
 for i=1,2 do
  local z=-6-(i-1)*19
  local source=p("Tunnel",0,14.18,z,4.1,.38,1.35,"F99D55","Neon")
  M.point(source,"FB7635",24,2.3,"Bottom")
 end
 for i=-1,1 do
  p("Main",i*1.17+12,14.16,-16,.58,.64,32,"44372D","Metal")
 end
 local boiler=M.model(town,"Котельная № 4",C(-146,0,-99)*A(0,pi,0))
 p,label,rod,block=M.build(boiler)
 p("Hall",0,12.5,-12,74,25,24,"674131","Brick")
 p("Tin",0,25.36,-12,76,.82,26,iron,"Metal")
 p("Stack",-22,53,-16,108,14,14,"824433","Brick",A(0,0,pi*.5)).Shape=Enum.PartType.Cylinder
 for i=1,9 do
  p("Band",-22,29+i*8.46,-16,i%2==0 and 4 or .62,14.1,14.1,i%2==0 and "AD9F86" or "553A29","Concrete",A(0,0,pi*.5)).Shape=Enum.PartType.Cylinder
 end
 p("Lip",-22,108,-16,2.45,14.7,14.7,coal,"Concrete",A(0,0,pi*.5)).Shape=Enum.PartType.Cylinder
 local beacon=p("Aircraft light",-22,110,-12,.74,.92,.72,"ED4629","Neon")
 M.point(beacon,"FF220B",8,1.62)
 local smoke=Instance.new("ParticleEmitter")
 smoke.Color=ColorSequence.new(hex("47514C")) smoke.Rate=2.6 smoke.Speed=NumberRange.new(3,5)
 smoke.Texture="rbxasset://textures/particles/smoke_main.dds"
 smoke.Acceleration=V(-3,1,1) smoke.Lifetime=NumberRange.new(3.3,4.1)
 smoke.Size=NumberSequence.new(9,24)
 smoke.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,.63),NumberSequenceKeypoint.new(.44,.8),NumberSequenceKeypoint.new(1,1)})
 smoke.Parent=beacon
 for i=-4,4 do
  local x=i*7.9
  p("Foundry glass",x,11,.17,6.3,16,.21,i==-1 and "AD532F" or "17292E",i==-1 and "Neon" or "Glass")
  p("Mullion",x,11,.31,.17,16,.18,iron)
  for y=5,18,3.66 do p("Brace",x,y,.33,6.38,.22,.21,iron) end
 end
 label("Works",7,21.83,.56,31,3.22,"543628","E7D7B3","КОТЕЛЬНАЯ   № 4")
 for _,x in {17,26} do
  p("Steam",x,8,2,.8,17,.8,iron,"Metal")
  rod(V(x,16,2),V(x,16,27),.8,iron)
  rod(V(x,16,27),V(x-63,16,27),.8,iron)
 end
 M.point(p("Furnace",-6,6,2,.6,.82,.39,"C56129","Neon"),"FF692F",24,2.58)
 for _,x in {22,-39} do
  for _,s in {-1,1} do
   p("Trestle",x+s*6.4,8,27,.56,16,.58,"543D30","Metal")
   rod(V(x+s*6.4,11,27),V(x+s*1.41,15.31,27),.37,iron)
   block(x+s*6.4,27,.62,.62)
  end
  p("Bearer",x,15.4,27,13.66,.58,.83,iron,"Metal")
 end
 for _,x in {-46,-37} do rod(V(x,16,27),V(x,16,-9),.77,iron) end
 rod(V(-46,16,-9),V(-35,16,-9),.77,iron)
 for x=-36,36,3 do p("Fence",x,3.5,6,.22,7,.21,iron,"Metal") end
 for _,y in {2,5.88} do p("Rail",0,y,6,74,.27,.25,iron,"Metal") end
 block(0,3,75,6.25)
 local signage=M.model(town,"Проезд")
 p,label,rod,block=M.build(signage)
 local function post(x,z,angle,text,base)
  p("Post",x,5,z,.21,10,.21,iron,"Metal")
  local o=label("Direction",x,8.84,z,13.32,2.63,base or "193E49","FDE6BA",text,A(0,angle,0))
  o.Print.LightInfluence=.17
  o.CFrame*=C(0,0,-.17)
  block(x,z,.49,.5)
 end
 post(-26,-120,pi-.21,"←   КОТЕЛЬНАЯ")
 post(-26,-172,.32,"КОТЕЛЬНАЯ  →")
 post(-26,-356,pi-.28,"←   СЕВЕРНЫЙ ПР.")
 post(-184,-128,-pi/2,"18    •    19   →")
 post(-129,-403,2.92,"МИРА     →")
 post(-112,-354,.15,"←   МИРА")
 local first=V(-177,18,-355)
 for _,v in {V(-177,18,-247),V(-177,18,-184),V(-70,18,-125),V(-21,19,-118)} do
  for k=0,7 do
   local function point(j) return first:Lerp(v,j/8)-V(0,3*math.sin(pi*j/8),0) end
   rod(point(k),point(k+1),.072,coal)
  end
  first=v
 end
end
local function init()
 if town:FindFirstChild("Котельная") then return end
 relocate()
 for _,n in R.ids do
  if n>16 then newBlock(n) else fronts(n) end
 end
 landmark()
end
return init
