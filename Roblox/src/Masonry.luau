-- Local construction in façade coordinates. Positive Z faces the viewer.
local M={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local hex=Color3.fromHex
local pi=math.pi
function M.model(parent,name,frame)
 local m=Instance.new("Model")
 m.Name=name m.WorldPivot=frame or C() m.Parent=parent
 return m
end
function M.point(part,color,range,power,direction)
 local light=Instance.new(direction and "SpotLight" or "PointLight")
 light.Name="Lamp" light.Color=hex(color) light.Range=range light.Brightness=power
 if direction then light.Face=Enum.NormalId[direction] light.Angle=109 end
 light.Parent=part
 return light
end
function M.build(parent,frame)
 local root=frame or parent:GetPivot()
 local function part(name,x,y,z,w,h,d,color,material,turn,opacity)
  local p=Instance.new("Part")
  p.Name=name p.Anchored=true p.CanCollide=false p.CanTouch=false p.CanQuery=false
  p.Size=V(w,h,d) p.CFrame=root*C(x,y,z)*(turn or C())
  p.Material=Enum.Material[material or "Concrete"]
  p.Color=hex(color) p.Transparency=opacity or 0
  p.CastShadow=w+h+d>6 and material~="Neon" and p.Transparency<.8
  p.Parent=parent
  return p
 end
 local function rod(a,b,d,color,material,name)
  local v=(a+b)*.5
  return part(name or "Iron",v.X,v.Y,v.Z,d,d,(a-b).Magnitude,color,material or "Metal",CFrame.lookAt(v,b).Rotation)
 end
 local function plate(name,x,y,z,w,h,body,ink,words,rot,font)
  local p=part(name,x,y,z,w,h,.064,body,"SmoothPlastic",rot or A(0,pi,0))
  local g=Instance.new("SurfaceGui") g.Name="Print" g.LightInfluence=.39
  g.SizingMode=Enum.SurfaceGuiSizingMode.PixelsPerStud
  g.PixelsPerStud=math.clamp(210/math.max(w,h),27,160)
  g.MaxDistance=math.max(24,16*w) g.Parent=p
  local t=Instance.new("TextLabel")
  t.Name="Ink" t.BackgroundTransparency=1 t.Size=UDim2.fromScale(.94,.88)
  t.Position=UDim2.fromScale(.03,.06) t.Font=Enum.Font[font or "GothamBold"]
  t.TextColor3=hex(ink) t.TextScaled=true t.Text=words t.Parent=g
  return p,t
 end
 local function block(x,z,w,d)
  return part("StreetObstacle",x,3,z,w,6,d,"121719",nil,nil,1)
 end
 return part,plate,rod,block
end
return M
