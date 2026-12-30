-- The last service runs in its own local scene. Make the bus only for ticket
-- holders and discard it with the scene, so it never blocks the driving route.
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local hex=Color3.fromHex
local api={}
local pi=math.pi
local cream,red,trim,ink="E6CF9B","A73823","879493","1C2729"
local root=C(-13.68,0,-24.4)*A(0,pi,0)

function api.new(stage)
 local bus=Instance.new("Model")
 bus.Name="LastService" bus.WorldPivot=root
 local leaves,hubs,steps={},{},{}
 local function part(name,x,y,z,w,h,d,color,material,angle)
  local o=Instance.new("Part")
  o.Anchored=true o.CanCollide=false o.CanTouch=false o.CanQuery=false
  o.Name=name o.Size=V(w,h,d) o.CFrame=root*C(x,y,z)*(angle or C())
  o.Color=hex(color) o.Material=material or Enum.Material.Metal
  o.CastShadow=w+h+d>9 o.Parent=bus
  return o
 end
 local function sign(name,x,y,z,w,h,text,color,angle)
  local o=part(name,x,y,z,w,h,.12,ink,nil,A(0,angle or 0,0))
  local surface=Instance.new("SurfaceGui")
  surface.CanvasSize=Vector2.new(90*w,90*h)
  surface.LightInfluence=.07 surface.Parent=o
  local t=Instance.new("TextLabel")
  t.Size=UDim2.fromScale(.94,.88) t.Position=UDim2.fromScale(.03,.06)
  t.BackgroundTransparency=1 t.Text=text t.TextColor3=hex(color)
  t.Font=Enum.Font.GothamBold t.TextScaled=true t.Parent=surface
  return o
 end
 local function light(o,range,power,color,front)
  local lamp=Instance.new(front and "SpotLight" or "PointLight")
  if front then lamp.Angle=73 lamp.Face=Enum.NormalId.Front end
  lamp.Range=range lamp.Brightness=power lamp.Color=hex(color) lamp.Parent=o
 end
 local function pane(x,y,z,w,h,d)
  local p=part("Tint",x,y,z,w,h,d,"214452",Enum.Material.SmoothPlastic)
  p.Transparency=.69 p.CastShadow=false
  return p
 end
 local function wheel(x,y,z,r,depth,color)
  local p=part("Wheel",x,y,z,depth,2*r,2*r,color)
  p.Shape=Enum.PartType.Cylinder return p
 end
 part("Axles",0,1.53,0,7.63,1.12,30,ink)
 part("Floor",0,2.77,0,9,.44,31,"434340")
 part("Roof",0,10.36,0,9.2,1.37,31.5,cream)
 part("Top",0,11.19,.1,8.52,.47,30.8,"BAAE8E")
 part("Hatch",0,11.54,2,5,.34,4.2,trim)
 part("Hatch",0,11.54,-8,5,.34,4.2,trim)
 part("Lining",0,9.64,0,8.8,.14,30.6,"7D735C")
 for _,z in {-10,0,10} do
  local bar=part("Ceiling light",0,9.43,z,.72,.24,4.5,"FFD99D",Enum.Material.Neon)
  light(bar,11,.83,"FFBE72")
 end
 for _,s in {-1,1} do
  part("Fascia",0,3.21,s*15.3,9.24,3.69,.75,cream)
  part("Belt",0,4.46,s*15.69,9.31,.53,.095,red)
  part("Strip",0,1.94,s*15.69,9.4,.74,.1,red)
  part("Bumper",0,1.41,s*15.92,9.6,.59,.56,trim)
  part("Rubber",0,1.42,s*16.19,7.82,.21,.08,ink)
  pane(0,7.39,s*15.52,8.82,4.63,.09)
  for _,x in {-4.45,0,4.45} do part("Seal",x,7.39,15.58*s,.19,4.7,.26,ink) end
  part("Window frame",0,5.05,15.59*s,9.35,.17,.24,ink)
  part("Wiper",s*2.15,5.81,-15.75,3.73,.112,.14,ink,nil,A(0,0,-s*.25))
  part("Bracket",s*4.94,9.1,-13.6,1.21,.17,.17,trim)
  part("Mirror",s*5.45,8.36,-13.8,.41,1.64,.8,ink)
  part("Marker",s*3.93,10.57,-15.8,.53,.23,.17,"FF8F29",Enum.Material.Neon)
  part("Rear lamp",s*3.86,3.23,15.78,.74,1.6,.14,"FF371E",Enum.Material.Neon)
  for _,j in {2.86,3.86} do
   local p=part("Lamp ring",s*j,3.36,-15.74,.23,.94,.94,ink,nil,A(0,pi/2,0))
   p.Shape=Enum.PartType.Cylinder
   p=part("Headlamp",s*j,3.36,-15.89,.13,.74,.74,"FFEBAF",Enum.Material.Neon,A(0,pi/2,0))
   p.Shape=Enum.PartType.Cylinder
  end
  local beam=part("Projector",s*3.35,3.33,-16,.14,.12,.1,ink,nil,A(-.19,0,0))
  beam.Transparency=1 light(beam,37,3.1,"FFE6A5",true)
  local x=s*4.52
  for _,z in {-5.25,0,5.25} do
   part("Panel",x,3.04,z,.36,3.84,5.25,cream)
   part("Stripe",s*4.74,4.47,z,.11,.52,5.27,red)
   part("Stripe",s*4.74,1.9,z,.11,.72,5.27,red)
   part("Lower frame",x,5.1,z,.35,.27,5.33,ink)
   pane(x,7.36,z,.09,4.35,5.22)
   part("Vent",x,8.92,z,.23,.13,5.25,trim)
  end
  for _,z in {-7.88,-2.62,2.62,7.88} do
   part("Pillar",x,7.4,z,.39,4.83,.38,cream)
   part("Gasket",s*4.58,7.4,z,.16,4.82,.52,ink)
  end
  for _,z in {-11.67,11.67} do
   if s>0 then
    for _,side in {-1,1} do
     local mid=z+side*1.52
     local function leaf(p)
      if z<0 then table.insert(leaves,{p,root:ToObjectSpace(p.CFrame),side}) end
     end
     leaf(part("Skirt",x,2.95,mid,.26,3.84,3.03,red))
     leaf(part("Lintel",x,9.2,mid,.26,.88,3.05,cream))
     leaf(pane(x,6.93,mid,.1,4.27,2.93))
     for _,edge in {-1,1} do
      leaf(part("Door seal",x,5.31,mid+1.43*edge,.32,8.59,.18,ink))
     end
     leaf(part("Rail",x-.23,5.63,mid-side*.91,.17,3.15,.17,"DEA943"))
    end
    for i=0,2 do
     local step=part("Step",3.9,2.78-i*.54,z,.74,.34,5.95,"383D3D",Enum.Material.DiamondPlate)
     local edge=part("Nosing",4.27,2.86-i*.54,z,.07,.15,5.92,"E8BC4D")
     if z<0 then
      table.insert(steps,{step,root:ToObjectSpace(step.CFrame),i})
      table.insert(steps,{edge,root:ToObjectSpace(edge.CFrame),i})
     end
    end
   else
    part("Side",x,3.05,z,.39,3.92,7.58,cream)
    part("Stripe",s*4.74,4.47,z,.11,.52,7.58,red)
    pane(x,7.35,z,.12,4.79,7.52)
    part("Frame",x,7.3,z,.41,4.76,.18,ink)
   end
   for _,post in {-3.51,3.51} do part("Pillar",x,5.54,z+post,.34,8.46,.79,cream) end
  end
  part("Gutter",x,10.92,0,.37,.11,31.8,trim)
  part("Rail",s*2.54,9,-.6,.12,.16,26.22,"CAA65E")
  for _,z in {-7,6.8} do
   wheel(s*4.16,1.52,z,1.52,1.25,"191B1D")
   wheel(s*4.83,1.52,z,.96,.2,"999489")
   wheel(s*4.96,1.52,z,.4,.14,ink)
   for i=1,6 do
    local p=wheel(s*5,1.52,z,.096,.12,ink)
    table.insert(hubs,{p,C(s*5,1.52,z),i*pi/3})
   end
  end
  for _,z in {-6,-2.2,2.36,6.33,11.8} do
   if z< -4 or s<0 or z>1 then
    part("Seat",s*2.66,4.26,z,2.81,.42,2.39,"723F31",Enum.Material.Leather)
    part("Back",s*2.66,5.37,z+1,2.82,2.35,.39,"5B3125",Enum.Material.Leather,A(.1,0,0))
    part("Base",s*2.66,3.6,z,.31,1.35,.29,trim)
   end
  end
 end
 for j=0,5 do part("Grille",0,2.83+j*.17,-15.73,3.81,.097,.14,ink) end
 sign("Route",0,10.34,-15.83,7.16,1.18,"17     СЕВЕРСК    •    ВОКЗАЛ","FFCF71")
 sign("Plate",0,2.18,-15.86,2.89,.67,"А 046 АА   17","FFEFD7")
 sign("Clock",2.57,6.02,-15.91,2.33,.81,"04:46","FF9836")
 part("Dash",-1.92,4.96,-14.53,4.83,.86,1.73,"353736")
 part("Driver",-2.4,5.49,-11.68,2.68,3.49,.47,"453B35")
 part("Cushion",-2.4,4.11,-12.56,2.68,.64,2.02,"684431",Enum.Material.Leather)
 part("Pedestal",-2.4,3.54,-12.56,1.35,1.09,1.35,ink)
 part("Column",-2.4,5.03,-13.7,.21,1.54,.21,ink,nil,A(.26,0,0))
 for i=1,20 do
  local a=i*pi/10
  local rim=part("Grip",0,0,0,.14,.15,.41,ink)
  rim.CFrame=root*C(-2.4,5.78,-13.5)*A(.52,0,0)*A(0,a,0)*C(1.13,0,0)
 end
 part("Ticket box",.54,4.02,-13.31,.27,2.16,.27,trim)
 part("Tray",.54,5.08,-13.31,1.31,.17,1.24,red)
 local ticket=part("Ticket",.54,5.19,-13.31,.99,.52,.025,"FFE2A7")
 local printFace=Instance.new("SurfaceGui")
 printFace.CanvasSize=Vector2.new(400,210) printFace.LightInfluence=.1 printFace.Parent=ticket
 local function printLine(text,x,y,w,h,fg,bg)
  local l=Instance.new("TextLabel")
  l.Position=UDim2.fromOffset(x,y) l.Size=UDim2.fromOffset(w,h)
  l.Font=Enum.Font.Code l.Text=text l.TextColor3=hex(fg) l.TextScaled=true
  l.BackgroundTransparency=bg and 0 or 1 l.BorderSizePixel=0 l.BackgroundColor3=hex(bg or ink)
  l.Parent=printFace
 end
 printLine("СЕВЕРСК   •   ВОКЗАЛ",0,0,400,44,"FFF2DE","912F24")
 printLine("17",13,55,108,95,ink)
 printLine("04:46",154,55,225,95,ink)
 printLine("БИЛЕТ       АА  0446  17",12,162,376,37,"87281E")
 for _,y in {68,98,128} do
  local hole=Instance.new("Frame")
  hole.Size=UDim2.fromOffset(15,15) hole.Position=UDim2.fromOffset(128,y)
  hole.BorderSizePixel=0 hole.BackgroundColor3=hex("59251F")
  hole.Parent=printFace
  Instance.new("UICorner",hole).CornerRadius=UDim.new(1,0)
 end
 light(ticket,2.4,.4,"FFE1A8")
 for _,x in {1.8,-1.47} do
  part("Stanchion",x,6.19,-9.24,.12,6.52,.12,"E0A73C")
 end
 bus.Parent=stage
 return function(t)
  local offset=math.max(0,2.5-t)^2*1.9-math.max(0,t-7.12)^2*1.7
  local cf=root*C(0,0,offset)
  bus:PivotTo(cf)
  local gap=(math.clamp((t-2.7)*1.47,0,1)-math.clamp((t-5.77)*1.47,0,1))*2.72
  local place=math.clamp((t-4.78)/.66,0,1)
  place=1-(1-place)^3
  ticket.Transparency=t>=4.78 and 0 or 1
  printFace.Enabled=t>=4.78
  ticket.PointLight.Enabled=printFace.Enabled
  ticket.CFrame=cf*C(.54+1.65*(1-place),5.19+(1-place)*.63,-13.31+.46*(1-place))
   *A(.17*(1-place),pi+.63-.48*(1-place),0)*A(pi/2,0,0)
  for _,step in steps do
   step[1].CFrame=cf*C(gap*(.18+step[3]*.19),0,0)*step[2]
  end
  for _,leaf in leaves do
   leaf[1].CFrame=cf*C(math.min(gap,.4),0,leaf[3]*gap)*leaf[2]
  end
  for _,hub in hubs do
   hub[1].CFrame=cf*hub[2]*A(hub[3]+offset/1.52,0,0)*C(0,.64,0)
  end
  return cf
 end
end
return api
