-- Run in a local Studio server. Only disposable clones are moved.
local Run=game:GetService("RunService")
assert(Run:IsStudio() and Run:IsRunning() and Run:IsServer())
local Rigid=require(game.ReplicatedStorage.Rigid)
local town=workspace.Seversk
local total,count,offset,errorR=0,0,0,0
local function check(source)
 local group=source:Clone()
 local parts={}
 local cf=group:GetPivot()
 for _,part in group:GetChildren() do
  if part:IsA("BasePart") then
   table.insert(parts,{part,cf:ToObjectSpace(part.CFrame)})
  end
 end
 local move=Rigid.bind(group)
 local function sample(goal)
  assert((goal.Position-group:GetPivot().Position).Magnitude<.0003)
  for _,row in parts do
   local part=row[1]
   local expect=goal*row[2]
   offset=math.max(offset,(part.Position-expect.Position).Magnitude)
   errorR=math.max(errorR,(part.CFrame.UpVector-expect.UpVector).Magnitude,(part.CFrame.LookVector-expect.LookVector).Magnitude)
   assert(part.AssemblyRootPart==group.PrimaryPart,"disconnected "..source.Name)
   count+=1
  end
 end
 local ok,err=pcall(function()
  for i=1,16 do
   local goal=CFrame.new(12*math.sin(i),-155+i,-90-i*15)*CFrame.Angles(.3*math.sin(i),i*.5,.6)
   if i%4==1 then
    group.Parent=nil
    move(goal)
    group.Parent=workspace
   else
    move(goal)
   end
   if i%4==1 then Run.Heartbeat:Wait() end
   sample(goal)
  end
 end)
 group:Destroy()
 assert(ok,err)
 total+=#parts
end
for _,model in {town.Courier,town.Visitor,town.Parcel} do
 for _,o in model:GetChildren() do
  if o:IsA("Model") and (model~=town.Parcel or o.Name=="Sleeve") then check(o) end
 end
end
check(town.Car)
check(town.Puddles)
assert(offset<.001 and errorR<.0001,("drift %f / %f"):format(offset,errorR))
return ("OK: %d parts, %d poses, max positional drift %.7f, orientation vector error %.7f"):format(total,count,offset,errorR)
