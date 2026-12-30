-- Cache the visible geometry in each live joint's local frame.
 local rig=town.Visitor
 local vertices={}
 local function points(p)
  if vertices[p] then return vertices[p] end
  local list={}
  if p:IsA("MeshPart") then
   local mesh=p.MeshContent.Object
   assert(mesh and mesh:IsA("EditableMesh"),"missing local geometry")
   for _,id in mesh:GetVertices() do table.insert(list,mesh:GetPosition(id)) end
  else
   for x=-1,1,2 do for y=-1,1,2 do for z=-1,1,2 do
    if not (p.Shape==Enum.PartType.Wedge and y>0 and z<0) then
     table.insert(list,V(x,y,z)*p.Size*.5)
    end
   end end end
  end
  vertices[p]=list
  return list
 end
 local sets={}
 for _,joint in rig:GetChildren() do
  local verts={}
  for _,o in joint:GetChildren() do
   if o:IsA("BasePart") and o.Transparency<.999 then
    local offset=joint:GetPivot():ToObjectSpace(o.CFrame)
    for _,v in points(o) do table.insert(verts,offset*v) end
   end
  end
  assert(#verts>0,joint.Name)
  table.insert(sets,{model=joint,name=joint.Name,verts=verts})
 end
