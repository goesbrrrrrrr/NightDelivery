-- Both rigs face local +Z, with the origin on the ground between the boots.
local M={}
local Rigid=require(script.Parent:WaitForChild("Rigid"))
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local sin,cos,pi,sqrt,clamp=math.sin,math.cos,math.pi,math.sqrt,math.clamp
local world=workspace:WaitForChild("Seversk")
local pkg=world:WaitForChild("Parcel")
local Anatomy=require(script.Parent:WaitForChild("Anatomy"))
local visitor=world:WaitForChild("Visitor")
Anatomy.install(visitor)
-- Reserve the available mesh budget for the creature first.
if visitor:GetAttribute("Detail")=="Mesh" then Anatomy.install(world:WaitForChild("Courier")) end
-- Keep the assemblies in the physics world between shots. Detaching a whole
-- rig invalidates thousands of welds on a single render frame.
local function rig(name)
 local model=world:WaitForChild(name)
 local rest={}
 local buffered=model==visitor and model:GetAttribute("Detail")=="Parts"
 local function joint(key)
  local limb=model:WaitForChild(key)
  local origin=limb:GetPivot()
  local move=Rigid.bind(limb)
  local part={move=move,origin=origin}
  table.insert(rest,part)
  if buffered then
   local bounds,size=limb:GetBoundingBox()
   part.offset=origin:PointToObjectSpace(bounds.Position)
   part.radius=size.Magnitude*.5+.35
   return function(cf) part.pose=cf end
  end
  return move
 end
 local r={visible=false,body=joint("Spine"),head=joint("Hood")}
 if name=="Visitor" then r.nape=joint("Nape") r.jaw=joint("Jaw") r.gaze=joint("Gaze") end
 r.joint=joint
 function r.hide()
  if not r.visible then return end
  for _,part in rest do part.move(part.origin) end
  r.visible=false
 end
 -- During a forward sprint the part rig can be entirely behind the
 -- player. Solve every joint at full speed, but only move the assembly
 -- if a limb could reach the view. A glance restores this frame's pose.
 function r.show(view)
  if buffered then
   if view then
    local behind=true
    for _,part in rest do
     local center=part.pose*part.offset
     if (center-view.Position):Dot(view.LookVector)>-part.radius then behind=false break end
    end
    if behind then r.hide() return end
   end
   for _,part in rest do part.move(part.pose) end
  end
  r.visible=true
 end
 for _,s in {-1,1} do
  r[s]={arm=joint("Arm"..s),wrist=joint("Wrist"..s),
   thigh=joint("Thigh"..s),shin=joint("Shin"..s),boot=joint("Boot"..s),
   fingers=name=="Visitor" and joint("Claw"..s)}
  if name=="Visitor" then
   r[s].lid=joint("Lid"..s)
   r[s].digits={joint("Index"..s),joint("Hook"..s),joint("Ring"..s),joint("Little"..s)}
  end
 end
 return r
end
local courier,foe=rig("Courier"),rig("Visitor")
local pack=courier.joint("Pack")
local box=courier.joint("Case")
local function ease(x)
 x=clamp(x,0,1)
 return x*x*(3-2*x)
end

-- Solve from the hip to an anchored ankle. Knee bends towards the toe.
-- Lower the pelvis if either foot would otherwise extend beyond full reach.
local function limit(hipX,ankle,reach2)
 return ankle.Y+sqrt(math.max(.01,reach2-(ankle.X-hipX)^2-ankle.Z^2))
end
local function leg(bone,root,hip,ankle,toe,pitch,thigh,shin)
 local direction=ankle-hip
 local distance=direction.Magnitude
 local along=direction/distance
 local right=V(sin(toe),0,cos(toe)):Cross(along).Unit
 local d=(thigh*thigh-shin*shin+distance*distance)/(2*distance)
 local joint=hip+along*d+along:Cross(right)*sqrt(math.max(0,thigh*thigh-d*d))
 bone.thigh(root*CFrame.fromMatrix(hip,right,(hip-joint).Unit))
 bone.shin(root*CFrame.fromMatrix(joint,right,(joint-ankle).Unit))
 bone.boot(root*C(ankle)*A(0,toe,0)*A(pitch,0,0))
end
local function lower(r,root,x,y,left,right,lp,rp,toe)
 local thigh,shin,width=1.34,1.30,.49
 if r==foe then thigh,shin,width=2.44,2.34,.385 end
 local reach2=(thigh+shin-.002)^2
 y=math.min(y,limit(x-width,left,reach2),limit(x+width,right,reach2))
 leg(r[-1],root,V(x-width,y,0),left,-toe,lp,thigh,shin)
 leg(r[1],root,V(x+width,y,0),right,toe,rp,thigh,shin)
 return root*C(x,y,0)
end

local titleBase=C(-6.48,0,8.1)*A(0,pi+.18,0)
local leftFoot,rightFoot=V(-.632,.42,-.19),V(.63,.42,.202)
local shoulder=C(1.13,1.78,0)
local elbow=C(0,-1.27,0)
local neck=C(0,2.13,.04)
local function poseCourier(t,turn,anchor,double)
 local breath=sin(t*1.63)
 local weight=sin(t*.72-.6)
 local glance=t%12.4
 local look=turn or ease((glance-2.7)/1.12)-ease((glance-5.22)/1.58)
 local shrug=ease((glance-8.5)/.61)-ease((glance-9.16)/.92)
 local pelvis=lower(courier,anchor or titleBase,-.025+.098*weight,3.012+.012*breath-.025*shrug,
  leftFoot,rightFoot,0,0,.115)
 local body=pelvis*A(.071+.017*breath+.022*shrug,-.092-.155*look,.03+.026*weight+.039*shrug)
 courier.body(body)
 if double then
  -- Boots and parcel remain facing the door. Only the hood looks back.
  courier.head(body*neck*A(.04+.09*double,double*2.12-.12,-.36*double))
 else
  courier.head(body*neck*A(.036+.042*sin(t*1.07)-.063*look,-.21-.48*look+.08*sin(.9*t),-.046+.041*weight))
 end
 pack(body*C(0,1.81,-.66)*A(.025*sin(t*1.63-.48),.013*weight,-.035*sin(.72*t-1.1)))
 local arm=body*C(-1.13,1.78,0)*A(.062+.082*weight,0,-.17-.045*breath)
 courier[-1].arm(arm)
 courier[-1].wrist(arm*elbow*A(-.26+.064*sin(t*.72-1.2),.067,.106))
 -- The right elbow rests outside the upper carton edge. The glove presses
 -- the front corner into the jacket, with the box carried by the same joint.
 local lift=.035*shrug
 arm=body*shoulder*A(.048-lift,0,.89+lift)
 courier[1].arm(arm)
 local joint=arm*elbow
 local grip=C(joint.Position)*body.Rotation
 courier[1].wrist(grip*A(-.83-lift,0,-.049))
 box(grip*C(-.718,-.749,.129)*A(-.034-lift,.032,.009))
end

-- One stride is two steps. The stance segment moves backwards exactly as
-- quickly as the body moves forward. Swing enters and leaves at that speed.
local stride,stance=8*.98,.262
local heelOffset=-.24
-- BuildWorld places the first riser at 7.98, then one every .98.
-- The front lip sits .02 above the tread. Ease up to an edge a little
-- early so the supporting joint never pops through it on a slow frame.
local function stepY(z,lead)
 local tread=clamp(math.floor((z-7)/.98),0,20)
 local nextEdge=7+(tread+1)*.98
 local rise=tread<20 and ease(1+(z-nextEdge)/lead) or 0
 return .6*(tread+rise)+.021*math.min(1,tread+rise)
end
-- The low-density wedges have real thickness below the mesh surface.
-- Compensate at the ankle before the knee is solved, in every stance.
local soleLift=world.Visitor:GetAttribute("Detail")=="Parts" and .0055 or 0
local function foot(root,s,cycle,run,drift)
 local p=(cycle+(s<0 and .5 or 0))%1
 local u=math.max(0,(p-stance)/(1-stance))
 local slide=ease(u)
 local z=heelOffset+stride*(stance*.5-p+slide)
 local up=sin(pi*u)^2
 local pitch=up*(.44+.76*cos(pi*u))
 local x=s*(.564-.142*run)-drift
 local shift=.136*s*(1-run)+z*run
 local swing=up*(.95+.24*sin(2*pi*u))
 if root.Y>=200 and root.Z>1 and root.Z<35 then
  -- Apply stride weight to the pose, not to the ground height. When
  -- he stops to grab the courier his two heels may be on different treads.
  pitch*=run
  local c,b=cos(pitch),sin(pitch)
  local heel=.28*c+math.max(.426*b,-.103*b)+.024
  local sole=.42*c+math.max(.934*b,-.277*b)
  local centerZ=root.Z+root.ZVector.Z*shift
  local ground=stepY(centerZ+heel,.09)
  local startZ=root.Z+root.ZVector.Z*(heelOffset+stride*(stance*.5-p))
  local first=stepY(startZ+.304,.09)
  local last=stepY(startZ+root.ZVector.Z*stride+.304,.09)
  local linear=first+(last-first)*slide
  local ramp=.6*clamp((centerZ-7.5)/.98+.5,0,20)
  local flight=linear+(ramp-linear)*up+swing
  local level=ground+math.max(0,flight-ground)*run
  return V(x,200-root.Y+level+sole+soleLift,shift),pitch
 end
 local y=.42*cos(pitch)+math.max(.9*sin(pitch),-.48*sin(pitch))+swing
 return V(x,.42+(y-.42)*run+soleLift,shift),pitch*run
end

-- The shoulder leads while the distal joint and hooks stay down. The floor
-- target is computed from the actual four claw tips in Visitor.py.
local upperArm,forearm=2.55,3.04
-- Transport the side axis from the resting direction of each segment.
-- Crossing the camera axis must not flip the forearm by a half turn.
local forwardRest=V(0,.6,-.8)
local function boneFrame(root,a,b,rest)
 local up=(a-b).Unit
 rest=rest or Vector3.yAxis
 local denom=1+rest:Dot(up)
 local across=if denom>.0001 then Vector3.xAxis-(rest+up)*(up.X/denom)
  else Vector3.xAxis-up*up.X
 return root*CFrame.fromMatrix(a,across.Unit,up)
end
local function elbowPoint(a,b,pole)
 local axis=b-a
 local d=axis.Magnitude
 local dir=axis/d
 local mid=(upperArm^2-forearm^2+d*d)/(2*d)
 local normal=pole-dir*pole:Dot(dir)
 if normal.Magnitude<.001 then normal=dir:Cross(V(0,1,0)) end
 return a+dir*mid+normal.Unit*sqrt(math.max(0,upperArm^2-mid*mid))
end
-- Each tendon's insertion is the actual base of the finger in Visitor.py.
-- The short outer fingers extend last. The index searches the air while
-- the other three bear weight. All angles use actor space, never camera time.
local fingers={}
for _,s in {-1,1} do
 local rows={}
 for i,base in {-.151,-.049,.066,.175} do
  local length=({.944,1.163,1.028,.831})[i]+.014*s
  local z=({.021,-.042,.016,.083})[i]
  local joint=base*1.33
  local tip=base*1.91+.042*(i-2)-.127-joint
  local width=base*1.65+.043*(i-2)-joint
  rows[i]={
   start=C(s*joint,-.928,.058+z),fan=(i-2.5)*.084,
   tip=V((tip-.087)*s,-length,.047),
   edge=V((tip-.019)*s,-.94*length,.144),
   arch=V((tip+.073)*s,-.812*length,.184),
   joint=V((width+.085)*s,-.362*length,.078),
  }
 end
 fingers[s]=rows
end
-- Return the closest point of this curved nail, in pane space.
function M.contact(pane,s,i)
 local finger=fingers[s][i]
 local name=({"Index","Hook","Ring","Little"})[i]
 local cf=pane.CFrame:ToObjectSpace(world.Visitor[name..s]:GetPivot())
 local point=cf*finger.tip
 for _,other in {finger.edge,finger.arch,finger.joint} do
  local nextPoint=cf*other
  if nextPoint.Z<point.Z then point=nextPoint end
 end
 if point.Z<=pane.Size.Z*.5+.09 then return point end
end
local function shapeHand(s,closed,drag,time,beat,grasp,release)
 local pose={}
 for i,f in fingers[s] do
  local flex=sin(time*(3.74+.43*i)+s*1.13+i*1.75)
  local slip=(beat-.013*(4-i))%1
  local pluck=ease((slip-.18)/.018)-ease((slip-.226)/.096)
  local seize=ease((grasp-.107-.092*(4-i))/.42)
  local weight=clamp(closed,0,1.16)
  local sweep=weight*(.8+.044*i)+.052*flex
  local bend=.096*drag-.058*flex-.21*seize
  if i==1 then
   -- Keep a hooked index extended through the first half of the reach.
   sweep-=.227*(1-seize)*weight
   bend-=.17*pluck*(1-release)
  else
   bend+=.049*i*pluck*(1-release)
  end
  local curl=clamp(sweep+.217*seize-.27*release,-.125,1.426)
  local spread=f.fan*(1-.63*seize+.42*release)
  pose[i]=f.start*A(bend,.071*s+s*spread*.46,s*(spread-curl))
 end
 return pose
end
local function lowPoint(root,palm,angle,s,pose,ankle,wall)
 local stairs=root.Y>=200 and root.Z>1 and root.Z<35
 local clearance,outward,inward=0,0,0
 local function contact(p,r)
  local ground=stairs and 200-root.Y+stepY((root*(palm+p)).Z+r+.042,.36) or 0
  clearance=math.max(clearance,ground-p.Y+r)
  if wall then inward=math.max(inward,(palm.X+p.X)*s+r-wall) end
  if ankle then
   -- The outermost turned toe is .318 studs past the ankle. Fade the
   -- constraint above the lower shin or beyond the reach of the foot.
   local gap=s*(palm.X+p.X-ankle.X)-r
   if gap<.37 then
    local low=ease((1.4+ankle.Y-palm.Y-p.Y)/.76)
    local near=ease((1.89-math.abs(palm.Z+p.Z-ankle.Z))/.78)
    outward=math.max(outward,(.37-gap)*low*near)
   end
  end
 end
 for i,f in fingers[s] do
  local m=angle*pose[i]
  contact(m*f.tip,.002)
  contact(m*f.edge,.016)
  contact(m*f.arch,.027)
  contact(m*f.joint,.03)
 end
 -- A wrist rolled over during a flash may land thumb first.
 contact(angle*V(-.207*s,-1.163,.223),.003)
 contact(angle*V(-.387*s,-.894,.246),.045)
 if wall then
  -- During flash recoil the little finger can flare outside the palm.
  -- Allow for the width of the palm itself, even with a closed fist.
  inward=math.max(inward,palm.X*s+.31-wall)
 end
 return clearance,outward,inward
end
-- Rolling the wrist during a flash or leaning in a window changes the lowest
-- nail after the main IK pass. Clear both the floor and toes, bend the elbow and
-- transport each bone's twist without stretching the forearm.
local function liftHand(root,arm,wrist,hand,s,twist,ankle,tunnel)
 local oldPalm=root:PointToObjectSpace(hand.Position)
 if tunnel==0 and oldPalm.Y>ankle.Y+3.58 and not (root.Y>=200 and root.Z>1 and root.Z<35) then return arm,wrist,hand end
 local angle=root.Rotation:ToObjectSpace(hand.Rotation)
 local wall=tunnel>0 and 2.765 or nil
 local floor,outward,inward=lowPoint(root,oldPalm,angle,s,twist,ankle,wall)
 floor+=.008
 if oldPalm.Y>=floor and outward<=0 and inward<=0 then return arm,wrist,hand end
 local x=oldPalm.X+s*(outward-inward*tunnel)
 local shoulder=root:PointToObjectSpace(arm.Position)
 local side=(x-shoulder.X)^2+(oldPalm.Z-shoulder.Z)^2
 local low=shoulder.Y-sqrt(math.max(.01,(upperArm+forearm-.002)^2-side))
 local target=root*V(x,math.max(floor,oldPalm.Y,low),oldPalm.Z)
 local start,old=arm.Position,wrist.Position
 local joint=elbowPoint(start,target,old-start)
 local function turnBone(cf,at,v)
  local axis=-cf.UpVector
  local direction=v.Unit
  local cross=axis:Cross(direction)
  if cross.Magnitude<.000001 then return C(at)*cf.Rotation end
  return C(at)*CFrame.fromAxisAngle(cross.Unit,math.atan2(cross.Magnitude,axis:Dot(direction)))*cf.Rotation
 end
 return turnBone(arm,start,joint-start),turnBone(wrist,joint,target-joint),C(target)*hand.Rotation
end

-- Above the stairwell the opening is only 5.73 studs wide. Swivel the
-- elbow around the shoulder-palm line while keeping both endpoints fixed.
local function tuck(root,amount,s,arm,wrist,hand)
 local elbow=root:PointToObjectSpace(wrist.Position)
 local excess=s*elbow.X-2.21
 if excess<=0 then return arm,wrist end
 local start=root:PointToObjectSpace(arm.Position)
 local palm=root:PointToObjectSpace(hand.Position)
 local axis=(palm-start).Unit
 local center=start+axis*(elbow-start):Dot(axis)
 local radial=elbow-center
 local outside=Vector3.xAxis-axis*axis.X
 local scale=outside.Magnitude
 if scale<.001 then return arm,wrist end
 local side=outside.Unit*s
 local down=side:Cross(axis)*s
 local limit=excess*excess/(excess+.30)
 local span=math.max(-radial.Magnitude,radial:Dot(side)-amount*limit/scale)
 local depth=sqrt(math.max(0,radial:Dot(radial)-span*span))
 if radial:Dot(down)<0 then depth=-depth end
 elbow=center+side*span+down*depth
 return boneFrame(root,start,elbow),boneFrame(root,elbow,palm,forwardRest)
end

local function weightedArm(root,s,arm,phase,time,run,drag,strain,action,lock,spring)
 local beat=time/4.4
 local start=root:PointToObjectSpace(arm.Position)
 -- A long drag, a tiny coil, then the wrist clears the floor in 90 ms.
 -- Offset the shoulders so each arm tears free separately.
 local p=(phase+(s<0 and .48 or 0))%1
 local draw=ease(p/.41)
 local snap=ease((p-.38)/.112)
 local follow=ease((p-.428)/.134)
 local land=ease((p-.578)/.293)
 local pull=(snap-land)*(1-lock)
 local rake=(follow-ease((p-.61)/.318))*(1-lock)
 local b=(beat+(s<0 and .51 or 0))%1
 local spasm=(ease((b-.29)/.021)-ease((b-.348)/.17))*(1-run)
 local weight=math.max(run,action)
 local load=(1-run)*.5*spasm*(1-lock)
 local reach=math.clamp(weight*pull+load+.094*strain+.99*spring,0,1)
 local fling=math.clamp(rake*weight+.77*load+.09*strain+.87*spring,0,1)
 local closed=.17+.094*drag+.75*fling+.28*strain+.24*spasm
 local twist=shapeHand(s,closed,drag,time,beat,0,0)
 local angle=A(.132+.091*drag+.32*run-1.66*fling,-s*.069,s*(.069-.055*drag-.54*reach))
 local dragZ=(.41-1.69*draw+1.69*land)+.17*drag
 -- Leave room for the foot under the curved index, including toe-out.
 local lane=1.685+.134*drag+.22*run+.52*reach
 local palm=V(s*lane,0,.26+.139*drag+run*(dragZ-.23)+.67*load)
 palm=V(palm.X,0,palm.Z+(4.45-palm.Z)*reach)
 local floor=lowPoint(root,palm,angle,s,twist)
 local lifted=floor+.012+.014*(1+drag)+reach*(2.98+.43*s)+.39*weight*math.max(0,snap-follow)*(1-lock)+.51*spring
 local limitX=upperArm+forearm-.013
 local y=math.max(lifted,start.Y-sqrt(math.max(.01,limitX^2-(palm.X-start.X)^2-(palm.Z-start.Z)^2)))
 palm=V(palm.X,y,palm.Z)
 local dist=(palm-start).Magnitude
 if dist>limitX then palm=start+(palm-start).Unit*limitX end
 local pole=V(s*(.55+.58*reach),-.27,-1)
 local elbow=elbowPoint(start,palm,pole)
 return boneFrame(root,start,elbow),boneFrame(root,elbow,palm,forwardRest),root*C(palm)*angle,closed
end

-- The reach is solved in actor space. Both elbows stay out from the ribs
-- while the wrists brace either side of the player's point of view.
local function clasp(root,arm,wrist,hand,s,grip,bite,glass,strike,digits)
 local start=root:PointToObjectSpace(arm.Position)
 local palm=if glass then V(s*(1.41-.19*bite),3.49+.15*s,4.26+.32*bite)
  else V(s*(1.56-.41*bite),6.1+.31*s+.15*bite,3.83-.34*bite)
 local angle=glass and A(-2.39-.38*bite,0,-s*.235) or A(-1.73-.11*s,0,-s*(.12+.32*bite))
 if glass and strike then
  local step=strike.press or 0
  local slip=math.clamp(1.53*step-(s==strike.side and 0 or .472),0,1)
  local hit=strike.slap or 0
  local away=strike.sink or 0
  -- The rear pane leans 22.35 degrees. Solve the furthest point of
  -- the hand in that direction, not the wrist or its bounding box.
  -- Keep the first hand close to the glass while the other one hits.
  local rake=.380156875/.924922049
  angle=A(-2.379+.383*bite-.069*slip,.102*s*(1-slip),-s*(.211+.097*slip))
  local extent=0
  local function reach(p,r)
   extent=math.max(extent,p.Z-rake*p.Y+r)
  end
  for i,f in fingers[s] do
   local finger=angle*digits[i]
   reach(finger*f.tip,.002)
   reach(finger*f.edge,.019)
   reach(finger*f.arch,.031)
   reach(finger*f.joint,.037)
  end
  reach(angle*V(-.207*s,-1.163,.223),.004)
  reach(angle*V(-.381*s,-.894,.246),.052)
  local y=3.552+.119*s+.272*slip-.243*away
  local z=strike.depth-4.1+rake*(y-4.22)-extent-.047
  local air=1.26*(1-slip)+(s==strike.side and .066 or .475)*(1-hit)+.54*away
  palm=V(s*(1.46-.181*slip+.115*hit),y,z-air)
 end
 if strike and strike.action then
  local lead=s==strike.side
  if strike.action=="lift" then
   palm=V(s*(1.15+.93*bite),6.53-.48*bite,3.54)
   angle=A(-2.68+.46*bite,-s*.39,s*.33)
  elseif strike.action=="stairs" then
   palm=lead and V(s*1.28,7.19-.46*bite,4.16) or V(s*1.73,3.55+.72*bite,3.16)
   angle=lead and A(-1.64,.08,-s*.94) or A(-.93,-s*.62,-s*.13)
  elseif strike.action=="parcel" then
   palm=V(s*(1.46-.53*bite),4.01+.43*bite+(lead and .64 or 0),4.51-.74*bite+(lead and .14 or 0))
   angle=A(-1.78,-s*.31,-s*(.71+.46*bite))
  elseif strike.action=="paper" then
   local peel=strike.peel
   palm=lead and V(s*(.62+1.62*peel),6.96-.41*peel,4.5-.82*peel) or V(s*.37,4.61,3.72)
   angle=lead and A(-2.36,-s*.12,-s*(1.38-.63*peel)) or A(-2.04,.52*s,-s*.23)
  end
 end
 -- Interpolate the wrist target first. Blending two shoulder rotations
 -- separately used to draw the claws through the shins, then through
 -- each other. Let the elbow trace the arc outside the rib cage.
 local pole=glass and V(s,.21,-.35) or V(s,-1,-.38)
 if strike and strike.narrow then
  -- In the lift, tuck both elbows under the hands as they enter the
  -- narrow opening instead of sweeping them through the door frames.
  local tuck=strike.narrow
  pole=V(s*(1-.67*tuck),-1,-.38)
  palm-=V(s*.17*tuck,0,0)
 end
 if grip<1 then
  local pose=root:PointToObjectSpace(hand.Position)
  palm=pose:Lerp(palm,grip)+V(s*.46*4*grip*(1-grip),0,0)
  local elbow=root:PointToObjectSpace(wrist.Position)
  pole=(elbow-start):Lerp(pole*2,grip)
 end
 if strike and strike.narrow and strike.narrow>0 then
  local near=strike.narrow
  local span=math.max(0,s*palm.X-1.47)
  palm-=V(s*near*span,0,0)
 end
 local radius=upperArm+forearm-.002
 if (palm-start).Magnitude>radius then palm=start+(palm-start).Unit*radius end
 local elbow=elbowPoint(start,palm,pole)
 arm=boneFrame(root,start,elbow)
 wrist=boneFrame(root,elbow,palm,forwardRest)
 hand=C(root*palm)*hand.Rotation:Lerp(root.Rotation*angle,grip)
 return arm,wrist,hand
end

local active,previous,atWindow,apparition
local cycle,run,alert,armCycle=0,0,0,0
local headYaw,headTilt,headPitch=0,0,0
local function poseVisitor(root,dt,t,chase)
 -- The head and spine break the stillness first. The hands lift only
 -- after the shoulders have passed them. A catch and the flashlight
 -- interrupt the motion without waiting for an animation to end.
 local arrival=chase and chase.snap and chase.age-chase.snap or nil
 if arrival then t-=math.min(chase.age,chase.snap) end
 local step=previous and (root.Position-previous.Position):Dot(root.ZVector) or 0
 if math.abs(step)>4 then step=0 end
 previous=root
 armCycle=(armCycle+math.abs(step)/(stride*2.35))%1
 local speed=math.max(0,step)/math.max(.001,dt)
 if chase and chase.sign==1 then
  -- Four stair treads between footfalls. This fixes the heel's landing
  -- point on the tread even when the pursuit starts from another distance.
  -- Keep the short flat-floor lunges on their original beat. On the
  -- stair flight the heel needs another .12 of clearance from each riser.
  local plant=chase.snap and 7.55 or 7.67
  cycle=((plant+stride*stance*.5+heelOffset-root.Z)/stride)%1
 else
  cycle=(cycle+step/stride)%1
 end
 local grip=chase and chase.grip or 0
 local bite=chase and chase.bite or 0
 local surge=chase and chase.surge or 0
 local stun=chase and chase.stun or 0
 local coil=chase and chase.coil or 0
 local extend=chase and chase.reach or 0
 local side=chase and chase.side or 1
 local notice=chase and chase.notice or 0
 local stalk=apparition and apparition.lower or 0
 local flinch=apparition and apparition.snap or 0
 local running=(chase or apparition) and ease(speed/12)*(1-grip) or 0
 run+=(running-run)*(1-math.exp(-dt*(running>run and 19 or 11)))
 alert+=(notice-alert)*(1-math.exp(-dt*11))
 local a=cycle*2*pi
 local swing=cos(a-.91)
 local sway=sin(t*1.29)
 local drift=chase and .14*run*swing or 0
 local gait=run
 if apparition and apparition.kind=="floor" then
  -- The slow half-stride still has to plant each foot. Keep the heavy
  -- torso and trailing arms independent of that ground contact.
  gait=math.max(run,.94*(1-grip))
 end
 local left,lp=foot(root,-1,cycle,gait,drift)
 local right,rp=foot(root,1,cycle,gait,drift)
 -- Fold under the low lintel. Drop the shoulders before a burst, then
 -- drive the chest forward. During recoil the weight falls onto the heels.
 local tunnel=root.Y>210 and ease((root.Z-31.25)/3.3) or 0
 local twitch=math.max(0,sin(1.84*t+.4*sin(1.11*t)))^22
 if arrival then twitch*=ease((arrival-.49)/.27) end
 local x=.064*sway+.13*run*swing-.102*side*coil
 local low=math.max(stalk,.72*tunnel,.92*grip,.33*run)
 local height=5.117+.022*sin(2.07*t)-.139*alert-1.09*low-.37*coil-.32*surge
 height-=run*(.214+.139*cos(2*a-1.85))
 local pelvis=lower(foe,root,x,height,left,right,lp,rp,.084-.058*run)
 local lean=.154+.27*alert+.18*run+.022*sin(2.28*t)+.06*twitch+.21*coil+.195*surge-.51*stun
 lean=math.max(lean,.64*tunnel,.22+.71*stalk)+.093*extend+.117*run
 lean+=(.86+.15*bite-lean)*grip
 if atWindow then lean=.082+.011*sway+.094*atWindow.reaction end
 local turn=(.072*sin(.87*t)+.157*run*swing-.16*side*coil+.34*stun*side)*(1-grip)
 local roll=(-.077+.041*sway+.106*run*sin(a)-side*.13*coil+.193*stun*side)*(1-grip)
 local body=pelvis*A(lean,turn,roll)
 foe.body(body)
 -- A small independent cervical joint keeps the head on target as the
 -- shoulder line yaws. It whips sideways before the rest of the body moves.
 local jab=math.max(coil,flinch,twitch*(1-alert))
 local neckTilt=.052*sway+.27*side*jab-.183*side*stun
 local neckPitch=.12*jab-.31*stun+.19*extend+.121*grip
 local nape=body*C(0,2.42,-.01)*A(neckPitch,0,neckTilt)
 foe.nape(nape)
 local follow=1-math.exp(-dt*(9+27*jab+18*grip))
 local facing=-turn*.88+.21*sin(1.43*t)*(1-alert)+.138*jab-.61*stun*side
 local tilt=.281+.121*sway-.687*jab+.086*run*sin(a-.47)
 local nod=-lean-neckPitch+.162+.072*sin(t*1.87)+.082*alert
 local gape=.036+.038*(.5+.5*sin(t*2.7))+.13*jab
 if chase then
  facing=-turn+.042*sway-.69*stun*side
  tilt=side*(.56-1.08*notice+.32*alert+.108*run*sin(a-.47)+.86*stun)
  nod=-lean-neckPitch+.43-.22*notice+.12*coil-.43*stun+.11*run
  nod+=(-.025-lean-neckPitch+.17*bite-nod)*grip
  tilt+=(.281*side-.42*bite-tilt)*grip
  gape=.04+(.71+.15*sin(t*6.3)+.19*surge)*alert+.16*coil-.59*stun
  if arrival then
   -- Keep the mouth almost shut during the head snap. Expose both rows
   -- of teeth on the intake immediately before the rush.
   gape=.032+(gape-.032)*ease((arrival-.106)/.177)
  end
  gape+=(.56+.61*bite-gape)*grip
  if chase.action then
   tilt=chase.twist*grip+tilt*(1-grip)
   if chase.action=="paper" then
    facing+=.47*side*(1-chase.peel)
    gape=.048+1.07*bite
   elseif chase.action=="parcel" then
    nod-=.38*(1-bite)*grip
    gape=.14+.9*bite
   elseif chase.action=="lift" then
    nod+=.19*grip
    gape=.36+.78*bite
   end
  end
 elseif atWindow then
  local r=atWindow.reaction
  facing=-turn+atWindow.yaw*(.34+.66*r)+.11*sway*(1-r)
  tilt=(atWindow.variant==1 and -.43 or .32)+.054*sway+(atWindow.variant==1 and .91 or -.83)*r
  nod=-lean-neckPitch+atWindow.pitch+.12*(1-r)
  gape+=r*(atWindow.variant==2 and .9 or .48)
  follow=1-math.exp(-dt*(11+22*r))
 elseif apparition then
  facing=-turn+(apparition.yaw or 0)
  tilt=-.36+.96*flinch
  nod=-lean-neckPitch+(apparition.pitch or .27)
  gape+=.67*flinch
  if apparition.kind=="street" then follow=1-math.exp(-dt*(13+25*flinch)) end
 end
 headYaw+=(facing-headYaw)*follow
 headTilt+=(tilt-headTilt)*follow
 headPitch+=(nod-headPitch)*follow
 local skull=nape*C(0,.51+.215*extend+.148*jab+.108*grip,.115)*A(headPitch,headYaw,headTilt)
 foe.head(skull)
 -- Eyes settle on the courier before the neck finishes turning.
 local stare=chase and ease((chase.age-.045)/.09) or atWindow and atWindow.reaction or flinch
 local eyeX=clamp((facing-headYaw)*.041+.015*side*(1-stare),-.025,.025)
 local eyeY=clamp((nod-headPitch)*-.042-.009*(1-stare)+.01*stun,-.018,.018)
 -- A tiny refocus precedes a turn. In the flashlight the outside lid
 -- closes first, then one eye reopens while the head is still recoiling.
 local rest=(1-stare)*(1-stun)
 local flick=ease((t%4.4-1.42)/.046)-ease((t%4.4-1.77)/.086)
 eyeX=clamp(eyeX-.017*flick*rest,-.025,.025)
 M.eyes=skull*C(eyeX,.853+eyeY,.704)
 foe.gaze(M.eyes)
 for _,s in {-1,1} do
  local age=(t-.026*s)%5.71
  local blink=ease((age-3.19)/.073)-ease((age-3.31)/.172)
  local lid=(.127+.068*s+.834*blink)*rest
  if arrival and chase.flashAt then
   local u=chase.age-chase.flashAt
   local offset=s==side and 0 or .038
   local shut=ease((u-offset)/.056)-ease((u-.35-3.83*offset)/.32)
   lid=math.max(lid,shut)
  end
  if atWindow then lid+=.27*(1-atWindow.reaction) end
  if apparition and apparition.kind=="behind" then lid+=.41*(1-flinch) end
  foe[s].lid(skull*C(s*.211,.853+s*.017,.615)*A(1.086*clamp(lid,0,1),0,0))
 end
 gape=clamp(gape,0,1.15)
 foe.jaw(skull*C(0,.533-.203*gape,.583+.077*gape)*A(.72*gape,.049*jab,.048*sin(t*8)*gape))
 M.mask=skull:PointToWorldSpace(V(0,.56-.16*gape,.85))
 local hunt=math.max(alert,tunnel)
 for s=-1,1,2 do
  local bone=foe[s]
  local thrust=s*run*cos(a+.43)
  local drag=sin(t*1.72+s)
  -- The near arm reaches first, the far one drags, then the last two
  -- finger joints close a beat after the elbow bends.
  local lead=s==side and 1 or 0
  -- Point the elbow below the prey even at full extension. Arresting
  -- the swing here keeps the claw from sweeping up through the lintel.
  local reach=.122+.096*lead+.052*drag+.46*hunt+.115*run-.423*thrust
  reach+=(.29+.17*lead)*extend+.137*surge-.48*stun-.24*coil
  reach=math.min(reach,1.123-.086*tunnel)
  local spread=.202+.045*lead+.08*hunt+.191*stun-.11*tunnel
  local arm=body*C(.89*s,2.27,0)*A(-lean-reach,.033*s,s*spread)
  local bend=.246+.242*hunt+.12*run*sin(a-.4)*s+1.12*stun
  local wrist=arm*C(0,-upperArm,0)*A(-math.min(bend,1.56-reach),-.033*s,-s*(.124+.097*hunt))
  if atWindow or stalk>.27 then
   -- Keep the hands inside the recess beneath the window and off the car.
   arm=body*C(.89*s,2.27,0)*A(-lean-.02*drag,0,s*.148)
   wrist=arm*C(0,-upperArm,0)*A(-.068-.64*stalk,0,-s*.041)
  end
  local curl=atWindow and (-.089+.053*drag) or (-.477+.646*hunt-.147*drag-.29*jab+.264*run*sin(a-1)*s)
  local hand=wrist*C(0,-forearm,0)*A(curl,.19*s,(atWindow and .084 or -.172)*s+.121*sin(2.31*t+s))
  local close=.18+.11*sin(t*2.48+s)+.23*jab+.36*extend+.27*grip+.47*bite+.22*run
  local twist
  if apparition and apparition.kind=="behind" then
   close=.219+.193*(apparition.press or 0)-.373*flinch+.329*(apparition.sink or 0)
   twist=shapeHand(s,close,drag,t,t/4.4,flinch*.32,0)
   arm,wrist,hand=clasp(root,arm,wrist,hand,s,1,flinch,true,apparition,twist)
  elseif not atWindow then
   local lock,spring=0,0
   if arrival then
    local beat=arrival-(lead==1 and .236 or .361)
    lock=1-ease((beat-.177)/.293)
    spring=(ease(beat/.103)-ease((beat+.012-.184)/.254))*(1-grip)
   end
   local arm1,wrist1,hand1,curl1=weightedArm(root,s,arm,armCycle,t,run,drag,coil,extend,lock,spring)
   -- The flash interrupts a sweep. Preserve bone lengths during the recoil.
   local oldArm,oldWrist,oldHand=arm,wrist,hand
   arm=arm1:Lerp(oldArm,stun)
   wrist=C(arm*V(0,-upperArm,0))*wrist1.Rotation:Lerp(oldWrist.Rotation,stun)
   hand=C(wrist*V(0,-forearm,0))*hand1.Rotation:Lerp(oldHand.Rotation,stun)
   close=curl1+(close-curl1)*math.max(grip,stun)
   if grip>0 then arm,wrist,hand=clasp(root,arm,wrist,hand,s,grip,bite,false,chase) end
  end
  local grasp=math.max(.41*extend,.48*grip+.52*bite,flinch*.91)
  twist=twist or shapeHand(s,close,drag,t,t/4.4,grasp,stun)
  arm,wrist,hand=liftHand(root,arm,wrist,hand,s,twist,s<0 and left or right,tunnel)
  local closeIn=math.max(tunnel,chase and chase.narrow or 0)
  if closeIn>0 then arm,wrist=tuck(root,closeIn,s,arm,wrist,hand) end
  bone.arm(arm)
  bone.wrist(wrist)
  bone.fingers(hand)
  for i,place in bone.digits do place(hand*twist[i]) end
 end
end

-- Separating the carried case lets the hands fall away as the parcel lands.
local boxInHand=pkg:WaitForChild("Case")
local caseOffset=pkg:GetPivot():ToObjectSpace(boxInHand:GetPivot())
local package=boxInHand:Clone()
package.Name="Delivered"
function M.caseProp()
 local prop=boxInHand:Clone()
 prop.Name="CloseUp"
 return prop,caseOffset
end
local armsVisible=true
local sleeves={}
for _,o in pkg:GetChildren() do
 if o.Name=="Sleeve" then
  table.insert(sleeves,{offset=pkg:GetPivot():ToObjectSpace(o:GetPivot()),move=Rigid.bind(o)})
 end
end
local drop
local held=0
local function moveSleeves(frame)
 pkg.WorldPivot=frame
 for _,arm in sleeves do arm.move(frame*arm.offset) end
end
local function hideSleeves()
 if not armsVisible then return end
 local offstage=C(0,-95,0)
 moveSleeves(offstage)
 if boxInHand.Parent then boxInHand:PivotTo(offstage*caseOffset) end
 armsVisible=false
end
function M.leave(flat,t)
 local n=(flat-1)%4+1
 local s=n%2==1 and -1 or 1
 local dest=C(s*5,200.57,n>2 and -35 or -13)*A(0,.14*s,0)
 drop={start=t,from=pkg:GetPivot(),goal=dest}
 boxInHand.Parent=nil
end
function M.remove()
 drop=nil
 held=0
 hideSleeves()
 package.Parent=nil
end
function M.stalk(cf,watch,actor)
 atWindow=watch apparition=actor
 if not cf then
  foe.hide()
  previous=nil M.mask=nil M.eyes=nil
  cycle,run,alert,armCycle=0,0,0,0
  headYaw,headPitch,headTilt=0,0,0
 end
 active=cf
end

local lastTitle,lastPose
function M.update(dt,t,title,chase,show,cam,phase,motion,turn,anchor,double)
 if M.double and not title then
  if lastTitle~=t then poseCourier(t,0,M.double.root,M.double.look) courier.visible=true lastTitle=t end
 elseif title then
  local at=motion and t or 0
  if lastTitle~=at or turn and dt>0 then
   poseCourier(at,turn,anchor,double)
   courier.visible=true
   lastTitle=at
  end
 elseif lastTitle then
  courier.hide()
  lastTitle=nil
 end
 if active and not title then
  if not previous or lastPose~=t and (not atWindow or atWindow.inView) then
   poseVisitor(active,dt,t,chase or (apparition and apparition.strike))
   foe.show(chase and chase.free and chase.glance==0 and chase.lastView)
   lastPose=t
  end
 elseif foe.visible then
  foe.hide()
  previous=nil
 end
 if drop then
  local a=clamp((t-drop.start)/.55,0,1)
  package:PivotTo((drop.from:Lerp(drop.goal,ease(a))+V(0,sin(pi*a)*.28,0))*caseOffset)
  if not package.Parent then package.Parent=world end
  if a>=1 then drop=nil end
 end
 held+=((show and 1 or 0)-held)*(1-math.exp(-dt*11))
 if held>.003 then
  local bob=motion and sin(phase)*.034 or 0
  local roll=motion and cos(phase*.5)*.017 or 0
  local frame=cam*C(.38+roll,-2.81+held*1.485+bob,-2.27)*A(.135,.065,roll-.01)
  moveSleeves(frame)
  if show or boxInHand.Parent then
   boxInHand:PivotTo(frame*caseOffset)
   if not boxInHand.Parent then boxInHand.Parent=pkg end
  end
  armsVisible=true
 else hideSleeves() end
end
return M
