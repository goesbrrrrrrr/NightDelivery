local cockpit=require(game.ReplicatedStorage.Cockpit:Clone())
local count,refused,clearance=0,0,20
local pi=math.pi
for _,start in {0,pi} do
 for x=-14,14,2 do
  for _,drift in {-.32,0,.32} do
   for _,z in {-390,-206,-10,11} do
    local yaw=start+drift
    local plan=cockpit.turnaround(Vector3.new(x,0,z),yaw,.33)
    if plan then
     for i=0,337 do
      local p,h,steer,speed,done=cockpit.follow(plan,i/60)
      assert(p and p.X==p.X and math.abs(speed)<15 and math.abs(steer)<.651)
      local c,s=math.abs(math.cos(h)),math.abs(math.sin(h))
      local width,depth=3.87*c+7.7*s,7.7*c+3.87*s
      clearance=math.min(clearance,18.75-width-math.abs(p.X),p.Z-depth+402,22-p.Z-depth)
      assert(clearance>=-.00001)
      if done then
       assert(speed==0 and steer==0 and math.cos(h)*math.cos(start)<-.99999)
       count+=1 break
      end
     end
    else
     assert(z~=-206 or drift~=0,"Failed turn on a clear road")
     refused+=1
    end
   end
   task.wait()
  end
 end
end
assert(count>0 and refused>0)
assert(not cockpit.turnaround(Vector3.new(0,0,-200),1,0))
return ("Assisted turns: %d completed, %d declined, clearance %.3f"):format(count,refused,clearance)
