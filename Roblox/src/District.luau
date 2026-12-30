-- Visual and audio cues use the courier's simulation clock, including after a pause.
local Lighting=game:GetService("Lighting")
local sound=require(script.Parent.Soundscape)
local world=workspace:WaitForChild("Seversk")
local hall=world:WaitForChild("Hall")
local roads=require(script.Parent.Roads)
require(script.Parent.Quarter)()
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local hex=Color3.fromHex
-- Above the apartment blocks but below the parked hall. On lower graphics
-- settings the far horizon can be culled in pieces, exposing a black sky.
local roof=Instance.new("Part")
roof.Name="Overcast" roof.Size=Vector3.new(652,.6,1140)
roof.Anchored=true roof.CanCollide=false roof.CanQuery=false roof.CanTouch=false roof.CastShadow=false
roof.Position=Vector3.new(0,137,-180)
roof.Color=Color3.fromRGB(57,82,84)
roof.Parent=world:WaitForChild("Avenue")
local mist=require(script.Parent.Fog)
local D={}
function D.air(t,eye,indoors,animated,car,range,flash)
 mist.update(t,eye,indoors,animated,car,range,flash,D.index,D.heavy)
end
local profiles={
 -- Visibility, precipitation, fog, ambient fill, exposure.
 {239,.94,"315860","293741",-.04},
 {198,1.19,"415361","2D364C",-.085},
 {148,.53,"3A5251","313E3B",-.14},
 {223,.81,"5B4C4D","42363E",-.065},
 {177,1.31,"304E55","263641",-.08},
 {133,.42,"424455","323145",-.14},
 {202,.82,"40545C","323944",-.10},
}
local lamps,swings,handles={},{},{}
local street={}
for _,o in world:GetDescendants() do
 if o:IsA("Light") then
  local holder=o.Parent
  if holder.Name=="Porch lamp" or (holder.Name=="Bulb" and holder.Parent.Name=="Sodium") then
   table.insert(street,{lamp=o,base=o.Brightness})
  end
 end
end
local ambient=Lighting.OutdoorAmbient
local bloom=Lighting:FindFirstChildOfClass("BloomEffect")
local streetBloom=bloom and {intensity=bloom.Intensity,threshold=bloom.Threshold,size=bloom.Size}
for _,model in world:GetChildren() do
 if model.Name=="Sodium" then
  local list={}
  for _,o in model:GetChildren() do
   if o.Name=="Glint" then table.insert(list,{o,o.Transparency}) end
  end
  table.insert(lamps,{model=model,glints=list})
 end
end
local playground=world:WaitForChild("Playground")
for _,o in playground:GetChildren() do
 if o.Name=="Chain" or o.Name=="Swing" then
  local side=math.sign(o.Position.X-32)
  local pivot=C(32+side*3,11,-144)
  table.insert(swings,{o,pivot,pivot:ToObjectSpace(o.CFrame),side})
 end
end
for _,o in hall:GetChildren() do
 if o.Name=="Handle" then
  local slot=(o.Position.X>0 and 2 or 1)+(o.Position.Z< -20 and 2 or 0)
  handles[slot]={part=o,base=o.CFrame}
 end
end
local function light(o,color,range,power)
 local l=Instance.new("PointLight")
 l.Color=hex(color) l.Range=range l.Brightness=power l.Parent=o
 return l
end
local function part(parent,name,cf,size,color,material)
 local o=Instance.new("Part")
 o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false o.CastShadow=false
 o.Name=name o.Size=size o.CFrame=cf o.Color=hex(color) o.Material=material or Enum.Material.Metal
 o.Parent=parent
 return o
end
-- The original fence had a gate but no returns. Close the sides all the
-- way to the archive wall with the same bars, feet and rail spacing.
for _,side in {-1,1} do
 local z=-275+side*13
 for x=31,46 do
  part(world.Fence,"Bars",C(x,4,z),V(.35,8,.28),"426362")
 end
 for _,height in {2,6} do
  part(world.Fence,"Rail",C(38, height,z),V(16.2,.3,.32),"657371")
 end
 local wall=part(world.Fence,"StreetObstacle",C(38.5,4,z),V(17,8,.54),"426362")
 wall.Transparency=1
end
-- Portable amber work light from the depot, to separate the courier from the road.
local pool=Instance.new("Attachment")
pool.Name="DepotLight" pool.Parent=workspace.Terrain pool.WorldPosition=V(-9,6.1,12)
light(pool,"FFB869",13,.5)
local box=Instance.new("Model")
box.Name="Breaker"
local frame=C(-6.43,204.65,-41.3)
part(box,"Cabinet",frame,V(.85,3.8,2.95),"484F4E")
part(box,"Panel",frame*C(.43,0,0),V(.09,3.37,2.56),"252E2D")
for _,s in {-1,1} do
 part(box,"Bracket",frame*C(.61,-.27,s*.68),V(.35,1.53,.14),"788178")
end
local bulb=part(box,"Power",frame*C(.54,1.17,0),V(.18,.32,1.54),"FF421B",Enum.Material.Neon)
local glow=light(bulb,"FF391A",13,1.65)
local lever=part(box,"Lever",frame,V(.42,.46,1.57),"C8341F")
local function setLever(a)
 lever.CFrame=frame*C(.69,-.27,0)*A(0,0,a)*C(.76,0,0)
end
D.switchPosition=V(-5,0,-41.3)
local function setLamp(row,on)
 if row.on==on then return end
 row.on=on
 local bulb=row.model.Bulb
 for _,o in bulb:GetChildren() do
  if o:IsA("Light") or o:IsA("Beam") then o.Enabled=on end
 end
 bulb.Material=on and Enum.Material.Neon or Enum.Material.Metal
 bulb.Color=hex(on and "FFE29B" or "444845")
 for _,pair in row.glints do pair[1].Transparency=on and pair[2] or 1 end
end
local function power(on)
 D.power=on
 glow.Color=hex(on and "68DF9A" or "FF391A")
 bulb.Color=glow.Color
 hall.Beacon.Lamp.Enabled=on
 hall.Beacon.Color=hex(on and "F16731" or "4B2724")
 hall.Level.Print.Ink.Text=on and ("ЛИФТ     "..D.floor.."   ↓") or "НЕТ СЕТИ"
end
-- A small carbon copy slides under apartment 22 on the way out. It is
-- optional, and is cleared by either reading it or starting the next order.
local slip=Instance.new("Model")
slip.Name="Waybill"
slip.WorldPivot=C()
part(slip,"Sheet",C(),V(2.1,.035,1.36),"F3E4B7",Enum.Material.SmoothPlastic)
part(slip,"Red band",C(.73,.022,0),V(.23,.015,1.36),"AC3623")
for i=0,4 do
 part(slip,"Ink",C(-.78+.23*i,.022,-.13),V(.07,.015,i==4 and .55 or .87),"5B5750")
end
D.slipPosition=V(2.47,0,-10.98)
local release
function D.readSlip()
 D.offered=false
 slip.Parent=nil
 release=nil
end
local shade,restore,door,turnOn
local nextDrip,lastSqueak,wasNear=0,-10,false
local function resetHandle()
 if door then door.part.CFrame=door.base door.leak.Transparency=door.old door=nil end
end
local brightness={.31,.41,.69,.43}
function D.prepare(index,shift,floor)
 resetHandle()
 D.readSlip()
 D.index=index D.floor=floor or 1
 local style=profiles[shift or 1]
 D.rain=style[2] D.heavy=false
 mist.prepare(shift or 1,style)
 Lighting.FogColor=hex(style[3]) Lighting.FogEnd=style[1] Lighting.Ambient=hex(style[4])
 -- Keep the depot and emergency markers readable even with a dead cell.
 Lighting.ExposureCompensation=style[5]-(index and .23 or .42)
 -- In the title shot the courier stands directly under a sodium lamp.
 -- Keep the hood and parcel readable without changing the glare during play.
 if bloom then
  bloom.Intensity=index and streetBloom.intensity or .32
  bloom.Threshold=index and streetBloom.threshold or 1.56
  bloom.Size=index and streetBloom.size or 38
 end
 Lighting.OutdoorAmbient=index and hex("344550") or ambient
 if index then Lighting.Ambient=Lighting.Ambient:Lerp(hex("050912"),.48) end
 for _,row in street do row.lamp.Brightness=row.base*(index and .54 or .86) end
 hall.Draft.Lamp.Brightness=index and .62 or 1.26
 hall.Red.Lamp.Brightness=index and 1.19 or 2.4
 power(true)
 -- A cut or a fresh order can show the hall before the next indoor tick.
 -- Reset tubes dimmed by the last blackout or grab at the transition.
 for i,v in brightness do
  local tube=hall["Tube"..i]
  tube.Lamp.Brightness=v
  tube.Color=Color3.fromRGB(178,201,181)
 end
 D.tripped=false
 shade=nil restore=nil turnOn=nil
 box.Parent=index==11 and hall or nil
 setLever(.9)
 for _,row in lamps do setLamp(row,index~=19) end
 for _,i in roads.ids do
  world["Block"..i].Address.Print.Ink.Text=tostring(i)
 end
 if index==5 then world.Block13.Address.Print.Ink.Text="31" end
 if wasNear then
  for _,piece in swings do piece[1].CFrame=piece[2]*piece[3] end
  wasNear=false
 end
end
function D.arrive(t,goal)
 if D.index==19 then
  turnOn=t
  D.heavy=true
  sound.play("switch",goal+V(0,4,0))
 end
end
function D.arriveInside(t)
 nextDrip=t+2.35
end
function D.fix(t)
 power(true) restore=t
 sound.play("switch",lever.Position)
end
function D.handle(flat,t)
 resetHandle()
 local slot=(flat-1)%4+1
 door=handles[slot]
 door.t=t door.leak=hall["Leak"..slot] door.old=door.leak.Transparency door.played=false
 if D.index==20 then release=t+.47 end
end
local function offerSlip(t,animated)
 if not release or t<release then return end
 local finish=D.slipPosition+V(0,200.115,0)
 local a=animated and 1-(1-math.min(1,(t-release)/.65))^3 or 1
 local position=V(7.92,200.115,-11.2):Lerp(finish,a)
 slip:PivotTo(C(position)*A(0,a*.29,0))
 if not slip.Parent then
  slip.Parent=hall
  sound.play("paper",nil,.82)
 end
 if a>=.6 then D.offered=true end
 if a>=1 then release=nil end
end
local function touchHandle(t,animated)
 if not door then return end
 local age=t-door.t
 if age>2.65 then resetHandle() return end
 if age<.64 then return end
 if not door.played then
  door.played=true
  sound.play(D.index%2==0 and "tap" or "knock",door.base.Position,1-(D.index%5)*.043)
 end
 local a=math.clamp((age-.64)/1.78,0,1)
 local grip=math.sin(math.pi*a)^2
 door.leak.Transparency=door.old>.3 and 1-.94*grip or door.old+.85*grip
 if animated then door.part.CFrame=door.base*C(0,0,-.4)*A(grip*.47,0,0)*C(0,0,.4) end
end
local function yard(t,pos,animated)
 local near=math.abs(pos.Z+144)<76 and pos.X> -46
 if near or wasNear then
  local amplitude=(D.index==14 or D.index==5) and .54 or .135
  for _,piece in swings do
   local angle=0
   if near and animated then
    angle=piece[4]==1 and math.sin(t*2.17)*amplitude or math.sin(t*1.95+1.6)*amplitude*.18
   end
   piece[1].CFrame=piece[2]*A(angle,0,0)*piece[3]
  end
  if near and t-lastSqueak>4.8 and math.sin(t*2.17)>.94 then
   lastSqueak=t sound.play("hinge",V(35,7,-144),.9,amplitude>.2 and .85 or .45)
  end
  wasNear=near
 end
end
function D.update(t,pos,inside,chase,returning,animated,shock)
 if turnOn then
  local elapsed=t-turnOn
  for _,row in lamps do
   if elapsed>=(row.model.Bulb.Position-V(0,20,-86)).Magnitude/150 then setLamp(row,true) end
  end
  if elapsed>2.9 then turnOn=nil end
 end
 if not inside then
  yard(t,pos,animated)
  if door then resetHandle() end
  return
 end
 touchHandle(t,animated)
 offerSlip(t,animated)
 local trip=D.index==11 and not returning and not D.tripped and pos.Z< -17
 if trip then
  D.tripped=true power(false) shade=t
  sound.play("switch",lever.Position,.77)
 end
 if shade and not D.power then setLever(.9-1.8*math.clamp((t-shade)*5,0,1)) end
 if restore then
  setLever(-.9+1.8*math.clamp((t-restore)*5,0,1))
  if t-restore>.85 then restore=nil end
 end
 if t>=nextDrip and not chase and not shock then
  nextDrip=t+5.9+D.index%4
  sound.play("drip",V(-6,204,-24),.83+D.index%4*.11)
 end
 for i,v in brightness do
  local tube=hall["Tube"..i]
  local dip=animated and i==2 and math.sin(t*.92)>.81
  local off=not D.power or (restore and t-restore<(i-1)*.18)
  local weak=i==2 and (D.index==2 or D.index==8 or D.index==16 or D.index==18 or D.index==20)
  local drop=if off then .04 elseif shock and animated then .11 elseif chase then (i==3 and .52 or .17)
   elseif weak then .21 elseif dip then .56 else 1
  tube.Lamp.Brightness=v*drop*(animated and 1+.067*math.sin(t*6.2+i) or 1)
  tube.Color=Color3.fromRGB(178*drop,201*drop,181*drop)
 end
 return trip
end
return D
