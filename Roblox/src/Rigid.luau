-- Local visual assemblies only. Every moving chunk keeps its original pivot.
-- One anchored part drives its massless children. The hand-authored parts in
-- the place stay independently editable, and no joints are sent to the server.
local Rigid={}

function Rigid.bind(model)
 local root=Instance.new("Part")
 root.Name="Joint" root.Size=Vector3.new(.1,.1,.1) root.Transparency=1
 root.Anchored=true root.CanCollide=false root.CanTouch=false root.CanQuery=false root.CastShadow=false
 root.CFrame=model:GetPivot()
 -- Only bind direct parts. The wipers, steering and wheels have their own pivots.
 for _,o in model:GetChildren() do
  if o:IsA("BasePart") then
   local weld=Instance.new("WeldConstraint")
   weld.Part0=root weld.Part1=o weld.Parent=root
   o.Massless=true o.Anchored=false
  end
 end
 root.Parent=model model.PrimaryPart=root
 return function(cf)
  -- Constraints are inactive in storage. Place the whole group once, before
  -- showing it, so its parts never acquire a different offset on reattachment.
  if root:IsDescendantOf(workspace) then root.CFrame=cf else model:PivotTo(cf) end
 end
end

return Rigid
