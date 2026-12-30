-- Steering angle and body heading are independent. Distances are in studs.
local Rigid=require(game:GetService("ReplicatedStorage"):WaitForChild("Rigid"))
local roads=require(game:GetService("ReplicatedStorage"):WaitForChild("Roads"))
local A=CFrame.Angles
local V=Vector3.new
local axle=3.1
local function towards(value,target,maxChange)
 return value+math.clamp(target-value,-maxChange,maxChange)
end
local function project(pos,heading,angle,distance)
 -- Integrate the rear axle along a circular arc, then recover the body centre.
 local turn=distance*math.tan(angle)/(2*axle)
 local mid=heading+turn*.5
 local chord=math.abs(turn)<.00001 and distance or distance*(2*math.sin(turn*.5)/turn)
 local off=2*axle*math.sin(turn*.5)
 local dx=-math.sin(mid)*chord-math.cos(mid)*off
 local dz=-math.cos(mid)*chord+math.sin(mid)*off
 local nextHeading=heading+turn
 local nextPos=pos+V(dx,0,dz)
 -- Project all four corners onto the kerbs, depot setback and barrier.
 local s,c=math.abs(math.sin(nextHeading)),math.abs(math.cos(nextHeading))
 local halfWidth=3.87*c+7.7*s
 local halfDepth=7.7*c+3.87*s
 if not roads.clear(nextPos,halfWidth,halfDepth) then
  return nil
 end
 return nextPos,nextHeading
end
local function advance(pos,heading,steer,speed,dt,x,z,brake,top,upgraded)
 local n=math.max(1,math.ceil(dt*120))
 local h=dt/n
 local travel,impact=0,0
 for i=1,n do
  local maximum=math.min(.65,math.atan(10.23/math.max(.1,math.abs(speed))))
  steer=towards(steer,-x*maximum,(x==0 and 4.2 or 3.2)*h)
  local target=brake and 0 or z>0 and top or z<0 and -14 or 0
  local opposing=target*speed<0
  local rate=brake and (upgraded and 96 or 64) or z==0 and 12 or opposing and 37 or z<0 and 13 or 17
  local v=towards(speed,opposing and 0 or target,rate*h)
  local distance=(speed+v)*.5*h
  if distance~=0 then
   local nextPos,nextHeading=project(pos,heading,steer,distance)
   if nextPos then
    travel+=math.abs(distance)
    pos,heading=nextPos,nextHeading
   else
    impact=math.max(impact,math.abs(speed))
    -- Advance to the last safe point on this arc, then end the frame at rest.
    -- Otherwise a held throttle accelerates again in the remaining substeps.
    local lo,hi=0,1
    if math.abs(distance)>.0005 then
     for _=1,13 do
      local mid=(lo+hi)*.5
      if project(pos,heading,steer,distance*mid) then lo=mid else hi=mid end
     end
     if lo>0 then
      pos,heading=project(pos,heading,steer,distance*lo)
      travel+=math.abs(distance)*lo
     end
    end
    local rest=(n-i)*h
    steer=towards(steer,-x*.65,(x==0 and 4.2 or 3.2)*rest)
    return pos,heading,steer,0,travel,impact
   end
  end
  speed=v
 end
 return pos,heading,steer,speed,travel,impact
end
-- Optional parking assist. Preview the entire three-point turn with the same
-- swept footprint as manual steering before taking control. Speed is the
-- derivative of the arc length, zero at each reversal and at both endpoints.
local function turnaround(pos,heading,steer)
 local _,v,h=roads.axis(pos)
 local horizontal=math.abs(math.cos(heading))<.38
 if horizontal then
  if math.abs(pos.Z-h)>roads.half or pos.X>0 then return nil end
 elseif math.abs(math.sin(heading))>.38 or math.abs(pos.X-v)>roads.half then
  return nil
 end
 local orientation=horizontal and math.pi*.5 or 0
 local offsetFromLane=horizontal and (h-pos.Z) or (pos.X-v)
 local angle=.65
 local radius=2*axle/math.tan(angle)
 local forward=math.sign(math.cos(heading-orientation))
 local primary=offsetFromLane*forward>=0 and 1 or -1
 for _,side in {primary,-primary} do
  local plan={start=steer}
  local yaw,p=heading,pos
  local final=orientation+(forward==1 and math.pi or 0)
  local offset=math.atan2(math.sin(final-heading-side*math.pi),math.cos(final-heading-side*math.pi))
  -- Shorten the reversing leg when starting next to the kerb. Three equal
  -- arcs work from the centre but swing the tail back into the near kerb.
  local outer=math.acos(.5-math.abs(offsetFromLane)*.73/(4*radius))
  local sweeps={outer,math.pi-2*outer,outer}
  local clear=true
  for i=1,3 do
   local gear=i==2 and -1 or 1
   local wheel=gear*side*angle
   local distance=gear*radius*(sweeps[i]+offset*side/3)
   plan[i]={p=p,yaw=yaw,wheel=wheel,distance=distance}
   for n=1,100 do
    local check=project(p,yaw,wheel,distance*n/100)
    if not check then clear=false break end
   end
   if not clear then break end
   p,yaw=project(p,yaw,wheel,distance)
  end
  if clear then return plan end
 end
end
local function follow(plan,t)
 local period,shift=1.73,.41
 local i=math.min(3,math.floor(t/period)+1)
 local leg=plan[i]
 local age=t-(i-1)*period
 local u=math.clamp((age-shift)/(period-shift),0,1)
 local travelled=leg.distance*u*u*(3-2*u)
 local p,yaw=project(leg.p,leg.yaw,leg.wheel,travelled)
 local start=i==1 and plan.start or plan[i-1].wheel
 local steer=start+(leg.wheel-start)*math.min(age/shift,1)
 local v=leg.distance*6*u*(1-u)/(period-shift)
 if age>period then steer=towards(steer,0,(age-period)*4.2) end
 return p,yaw,steer,v,t>=3*period+.16
end
local state
local function init(car)
 local s={car=car,time=0,swing=0,velocity=0,lastSpeed=0,brakes={},lenses={}}
 local root=car:GetPivot()
 for _,key in {"Steering","Wiper1","Wiper2","Charm"} do
  local m=car:WaitForChild(key)
  s[key]={model=m,neutral=root:ToObjectSpace(m:GetPivot())}
 end
 for _,o in car:GetChildren() do
  if o.Name=="Brake" then table.insert(s.brakes,o)
  elseif o.Name=="Beam" then table.insert(s.lenses,o) end
 end
 -- Capture the original hub centres before animating. Only the road wheels
 -- belong to these groups, the rings around the headlamps stay on the body.
 s.wheels={}
 local trim={Tyre=true,Rim=true,Wheelwell=true,Cover=true,Bolt=true}
 local parts=car:GetChildren()
 for _,tyre in parts do
  if tyre.Name~="Tyre" then continue end
  local p=root:PointToObjectSpace(tyre.Position)
  local wheel=Instance.new("Model")
  wheel.Name=(p.Z<0 and "Front" or "Rear")..(p.X<0 and "Left" or "Right")
  wheel.WorldPivot=root*CFrame.new(p)
  for _,o in parts do
   if trim[o.Name] and o:IsA("BasePart") and (tyre.Position-o.Position).Magnitude<1.12 then o.Parent=wheel end
  end
  wheel.Parent=car
  table.insert(s.wheels,{model=wheel,center=CFrame.new(p),front=p.Z<0,side=math.sign(p.X),spin=0})
 end
 s.body=Rigid.bind(car)
 s.puddles=Rigid.bind(car.Parent:WaitForChild("Puddles"))
 s.tach=car.Tachometer.Face.Needle
 s.speed=car.Speedometer.Face.Needle
 car.Temp.Face.Needle.Rotation=49
 return s
end
local function rotate(root,joint,turn)
 joint.model:PivotTo(root*joint.neutral*A(0,0,turn))
end
local book,seat
local function setBook(model,offset)
 book=model seat=offset
end
local function place(car,cf)
 if not state or state.car~=car then state=init(car) end
 state.body(cf)
 state.puddles(cf)
 if book then book:PivotTo(cf*seat) end
 state.parked=false
end
-- Start an extra wipe only while the blades are parked. A sweep already
-- in flight keeps its velocity and direction.
local cycle=1.53
local function wipe()
 if state and state.time>=cycle then state.time=0 end
end

-- Project the sightline into the rotating rubber strip's local plane.
-- At low frame rates it can pass from one side to the other in one step.
local function crossed(history,eye,point)
 if not state then return false end
 for i,joint in {state.Wiper1,state.Wiper2} do
  local blade=joint.model.Blade
  local basis=blade.CFrame
  local a=basis:PointToObjectSpace(eye)
  local b=basis:PointToObjectSpace(point)
  local last=history[i]
  history[i]=nil
  if a.Z<=0 or b.Z>=0 then continue end
  local p=a:Lerp(b,a.Z/(a.Z-b.Z))
  if math.abs(p.X)>blade.Size.X*.5 then continue end
  history[i]=p.Y
  if math.abs(p.Y)<=blade.Size.Y*.5 or last and last*p.Y<0 then return true end
 end
 return false
end

local function update(car,dt,speed,steer,driving,head,now,starting)
 if not state or state.car~=car then state=init(car) end
 local s=state
 local braking=driving and (math.abs(speed)<.25 or math.abs(speed)<s.lastSpeed-.01)
 if braking~=s.braking then
  s.braking=braking
  for _,o in s.brakes do o.Color=Color3.fromHex(braking and "FF3914" or "A8221C") end
 end
 local lit=head and car.Headlight.Lamp.Enabled
 if lit~=s.lit then
  s.lit=lit
  for _,o in s.lenses do
   o.Material=lit and Enum.Material.Neon or Enum.Material.Metal
   o.Color=Color3.fromHex(lit and "FFE9A7" or "A7A595")
  end
 end
 if not driving and s.parked then return end
 s.parked=not driving
 local root=car:GetPivot()
 local velocity=math.abs(speed)
 local acceleration=(velocity-s.lastSpeed)/math.max(.001,dt)
 s.lastSpeed=velocity
 s.time=driving and (s.time+dt)%3.75 or 0
 local sweep=math.min(1,s.time/cycle)
 local angle=(1-math.cos(2*math.pi*sweep))*.843
 rotate(root,s.Wiper1,angle)
 rotate(root,s.Wiper2,angle)
 rotate(root,s.Steering,steer*2.35)
 local bend=math.tan(steer)/(2*axle)
 for _,w in s.wheels do
  local ratio=1+w.side*3.23*bend
  local angle=w.front and math.atan2(math.tan(steer),ratio) or 0
  local travelled=dt*speed*ratio/math.cos(angle)
  w.spin=(w.spin-travelled/1.275)%(2*math.pi)
  w.model:PivotTo(root*w.center*A(0,angle,0)*A(w.spin,0,0))
 end
 local target=driving and (steer*.66*math.min(1,velocity/11)+math.sin(now*3.1)*.025) or 0
 local count=math.max(1,math.ceil(dt*60))
 local h=dt/count
 for i=1,count do
  s.velocity+=((target-s.swing)*32-4.4*s.velocity)*h
  s.swing=math.clamp(s.swing+s.velocity*h,-.49,.49)
 end
 if not driving then s.swing=0 s.velocity=0 end
 rotate(root,s.Charm,s.swing)
 s.speed.Rotation=-120+velocity*2.4
 local rev=driving and (.87+velocity*(speed<0 and .093 or .064)+math.clamp(acceleration*.019,-.22,.65)+math.sin(now*17)*.03) or 0
 if starting then rev=.14+.052*math.sin(31*starting) end
 s.tach.Rotation+=(-120+rev*40-s.tach.Rotation)*(1-math.exp(-dt*9))
 if not driving then s.tach.Rotation=-120 end
end
return {update=update,advance=advance,turnaround=turnaround,follow=follow,place=place,book=setBook,wipe=wipe,crossed=crossed}
