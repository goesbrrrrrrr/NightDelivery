-- Client-local meshes. Studio and the turntable share the Visitor stream.
-- For the courier only the uniform's wedge pairs are consolidated.
-- Both complete rigs stay available as parts without editable mesh capacity.
local Anatomy={}
local storage=game:GetService("ReplicatedStorage")
local assets=game:GetService("AssetService")
local encoding=game:GetService("EncodingService")
local live={}
local function source(courier)
 if courier then
  local uniform=assert(storage:FindFirstChild("CourierSurface"),"No local uniform")
  return encoding:Base64Decode(buffer.fromstring(require(uniform)))
 end
 local pieces={}
 local i=1
 while true do
  local s=storage:FindFirstChild("Sculpt"..i)
  if not s then break end
  pieces[i]=require(s)
  i+=1
 end
 assert(#pieces>0,"Sculpt data unavailable")
 return encoding:Base64Decode(buffer.fromstring(table.concat(pieces)))
end
local function read(rig,staged,retained)
 local courier=rig.Name=="Courier"
 local data=source(courier)
 local cursor=0
 local function str(n)
  local s=buffer.readstring(data,cursor,n)
  cursor+=n
  return s
 end
 local function byte() cursor+=1 return buffer.readu8(data,cursor-1) end
 local function u16() cursor+=2 return buffer.readu16(data,cursor-2) end
 local function coord() cursor+=2 return buffer.readi16(data,cursor-2)/8000 end
 local version,bones=str(3),byte()
 assert(version=="ND4" and bones==(courier and 13 or 27))
 local total=0
 for i=1,bones do
  local key=str(byte())
  local bone=assert(rig:FindFirstChild(key),key)
  local mesh=assert(assets:CreateEditableMesh(),"Mesh memory budget")
  retained[i]=mesh
  local count=u16()
  for j=1,count do
   local r,g,b,material=byte(),byte(),byte(),byte()
   local n,f=u16(),u16()
   local ids,normals,colors={},{},{}
   local tones={}
   -- Vertex colour is independent of the light. A little mottling keeps
   -- large, continuous skin surfaces legible during the flashlight sweep.
   for k=0,n-1 do
    local x,y,z=coord(),coord(),coord()
    ids[k]=mesh:AddVertex(Vector3.new(x,y,z))
    normals[k]=mesh:AddNormal()
    -- Baked recesses stay dark under a bright flashlight. Reuse a small
    -- palette in each mesh to keep the memory budget predictable.
    local gain=byte()/200
    if material==0 then
     gain*=1+.34*math.noise(x*8.6,y*7.9,z*10.4)+.228*math.noise(y*36.6,z*51,x*45)
    end
    local step=math.round(math.clamp(gain,.24,1.52)*24)
    if not tones[step] then
     local factor=step/24*(material==4 and 1 or material==0 and 1.53 or material==2 and 1.19 or 1.02)
     tones[step]=mesh:AddColor(Color3.fromRGB(math.min(255,r*factor),math.min(255,g*factor),math.min(255,b*factor)),1)
    end
    colors[k]=tones[step]
   end
   for k=1,f do
    local a,b,c=u16(),u16(),u16()
    local face=mesh:AddTriangle(ids[a],ids[b],ids[c])
    mesh:SetFaceNormals(face,{normals[a],normals[b],normals[c]})
    mesh:SetFaceColors(face,{colors[a],colors[b],colors[c]})
   end
   total+=f
  end
  -- The topology never changes in play. Freeze each surface immediately,
  -- then release its editable builder before starting the next limb.
  mesh:RemoveUnused()
  -- Center the data and its bounding box around the same point.
  local center=mesh:GetCenter()
  for _,id in mesh:GetVertices() do mesh:SetPosition(id,mesh:GetPosition(id)-center) end
  local fixed=assert(assets:CreateEditableMeshAsync(Content.fromObject(mesh),{FixedSize=true}),"Mesh memory limit")
  mesh:Destroy()
  mesh=fixed retained[i]=mesh
  local part=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
  staged[i]={part,bone}
  part.Name=courier and "Uniform" or "Sculpt"
  -- The amber jacket sits under a warm point light in the opening shot.
  -- Keep the hood legible through bloom. Patches retain their part colors.
  local jacket=courier and (key=="Hood" or key=="Spine" or key:match("^Arm") or key:match("^Wrist"))
  part.Color=jacket and Color3.fromRGB(214,191,209) or Color3.new(1,1,1)
  local cloth=courier and (key:match("^Thigh") or key:match("^Shin"))
  part.Material=cloth and Enum.Material.Fabric or Enum.Material.SmoothPlastic
  part.CanCollide=false part.CanTouch=false part.CanQuery=false part.Anchored=true
  part.CastShadow=key~="Gaze"
  part.CFrame=bone:GetPivot()*CFrame.new(center)
 end
 assert(cursor==buffer.len(data),"Unconsumed mesh data")
 return total
end

function Anatomy.install(rig)
 if rig:GetAttribute("Detail") then return end
 local staged,retained={},{}
 local ok,result=pcall(read,rig,staged,retained)
 if not ok then
  for _,pair in staged do pair[1]:Destroy() end
  for _,mesh in retained do mesh:Destroy() end
  rig:SetAttribute("Detail","Parts")
  warn(rig.Name.." uses the local part model. "..tostring(result))
  return
 end
 -- Commit only after every joint succeeded. Preserve the two glints on
 -- the Visitor and all non-wedge details on the delivery uniform.
 local courier=rig.Name=="Courier"
 for _,pair in staged do
  local part,bone=pair[1],pair[2]
  for _,old in bone:GetChildren() do
   if old:IsA("BasePart") and old.Name~="Pin light" then
    if not courier or old:IsA("Part") and old.Shape==Enum.PartType.Wedge then old:Destroy() end
   end
  end
  part.Parent=bone
 end
 live[rig]=retained
 rig:SetAttribute("Detail","Mesh")
 rig:SetAttribute("Triangles",result)
end
return Anatomy
