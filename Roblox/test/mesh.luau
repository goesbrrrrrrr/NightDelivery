-- Client-side support for live small meshes and per-vertex shading, with or without a network.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function check()
 local assets=game:GetService("AssetService")
 local encoding=game:GetService("EncodingService")
 assert(buffer.tostring(encoding:Base64Decode(buffer.fromstring("YWJj")))=="abc")
 local mesh=assert(assets:CreateEditableMesh())
 local pts={Vector3.new(-.5,0,.2),Vector3.new(.5,0,.2),Vector3.new(0,1,.4)}
 local v,n={},{}
 for i,point in pts do
  v[i]=mesh:AddVertex(point)
  n[i]=mesh:AddNormal()
 end
 local c=mesh:AddColor(Color3.fromRGB(28,27,26),1)
 local f=mesh:AddTriangle(v[1],v[2],v[3])
 mesh:SetFaceColors(f,{c,c,c})
 mesh:SetFaceNormals(f,n)
 local part=assets:CreateMeshPartAsync(Content.fromObject(mesh),{CollisionFidelity=Enum.CollisionFidelity.Box})
 part.Anchored=true part.CanCollide=false part.CanTouch=false part.CanQuery=false part.Massless=true
 report.Value=("COMPLETE %d/%d/%d size %s centre %s"):format(#mesh:GetVertices(),#mesh:GetNormals(),#mesh:GetColors(),tostring(part.Size),tostring(mesh:GetCenter()))
 part:Destroy() mesh:Destroy()
end
task.wait(1)
local ok,e=pcall(check)
if not ok then report.Value="FAILED "..tostring(e) end
