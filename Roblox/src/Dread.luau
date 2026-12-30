-- Presentation for the courier's double. No damage or input decisions here.
local motion=require(script.Parent.Motion)
local sound=require(script.Parent.Soundscape)
local Hunt=require(script.Parent.Hunt)
local cockpit=require(script.Parent.Cockpit)
local ease=Hunt.ease
local D={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local sin,cos,pi=math.sin,math.cos,math.pi
local anchor=Instance.new("Attachment")
anchor.Name="NightReflection" anchor.Parent=workspace.Terrain
local fill=Instance.new("PointLight")
fill.Range=10.5 fill.Shadows=false fill.Enabled=false fill.Parent=anchor
local function light(point,brightness,color,range)
 anchor.WorldPosition=point
 fill.Range=range or 8.5
 fill.Color=Color3.fromHex(color)
 fill.Brightness=brightness
 fill.Enabled=brightness>.01
end
-- The stage light follows the solved skull, including a bent neck or a
-- crouch behind the car. A soft rim on the opposite cheek keeps the jaw
-- visible against a black landing without relighting the entire corridor.
local rimAnchor=Instance.new("Attachment")
rimAnchor.Name="WetEdge" rimAnchor.Parent=workspace.Terrain
local rim=Instance.new("PointLight")
rim.Name="Rim" rim.Range=7.6 rim.Shadows=false rim.Enabled=false rim.Parent=rimAnchor
-- A nail parts the rain on the actual rear pane. Projection is evaluated
-- after the hand pose, then the mark belongs to the glass, even as the car
-- pulls away. The droplets have no world parts or separate clock.
local rain
local function dry()
 if rain then rain.gui:Destroy() rain=nil end
end
local function mark(pane,id,p,t,s,i)
 local px=180
 if not rain then
  local gui=Instance.new("SurfaceGui")
  gui.Name="Condensation"
  gui.Face=Enum.NormalId.Front
  gui.LightInfluence=.15
  gui.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize
  gui.CanvasSize=Vector2.new(px*pane.Size.X,px*pane.Size.Y)
  gui.MaxDistance=13 gui.Active=false gui.Parent=pane
  rain={gui=gui,start=t,touched={},drops={}}
 end
 rain.touched[id]=true
 local x=(pane.Size.X*.5-p.X)*px
 local y=(pane.Size.Y*.5-p.Y)*px
 -- A broken thin line, a darker wake and a bead at the lower end.
 local function drop(w,h,l,dx,tilt,shade,opacity,bead)
  local f=Instance.new("Frame")
  f.BorderSizePixel=0 f.BackgroundColor3=Color3.fromHex(shade)
  f.BackgroundTransparency=1 f.AnchorPoint=Vector2.new(.5,.5)
  f.Rotation=tilt f.Parent=rain.gui
  if l>0 and not bead then
   local spec=Instance.new("UIGradient")
   local key=NumberSequenceKeypoint.new
   spec.Rotation=90
   spec.Transparency=NumberSequence.new({key(0,.82),key(.076,.03),key(.21,.32),
    key(.22,.6),key(.41,.21),key(.69,.66),key(.8,.41),key(1,.79)})
   spec.Parent=f
  end
  local corner=Instance.new("UICorner")
  corner.CornerRadius=UDim.new(.5,0) corner.Parent=f
  table.insert(rain.drops,{frame=f,t=t,x=x+dx,y=y,w=w,h=h,len=l,alpha=opacity,bead=bead})
 end
 local len=({37,76,51,34})[i]+s*12
 local lean=(i-2.44)*s
 drop(5,14,0,.4,lean*24,"BCC3B9",.093)
 drop(4,4,len,0,lean*2,"090E10",.62)
 drop(1,1,len*.94,-1.7,lean*1.7,"B4CCC6",.47)
 drop(1,1,len*.44,1,lean*3,"FFEAC3",.29)
 drop(2,4,len*.99,-.67,lean*2,"92B4B1",.26,true)
end
local function wet(a,t)
 if a and a.slam and a.pane and a.sink<.2 then
  local pane=a.pane
  for s=-1,1,2 do
   for i=1,4 do
    local id=s*i
    if not rain or not rain.touched[id] then
     local point=motion.contact(pane,s,i)
     if point and math.abs(point.X)<pane.Size.X*.5 and math.abs(point.Y)<pane.Size.Y*.5 then
      mark(pane,id,point,t,s,i)
     end
    end
   end
  end
 end
 if not rain then return end
 if t-rain.start>=3.36 then dry() return end
 local opacity=1-ease((t-rain.start-1.08)/2.28)
 for _,drop in rain.drops do
  local age=(t-drop.t)*(1+.115*math.sin(drop.x))
  local l=drop.len*(.52*ease((age-.091)/.69)+.48*ease((age-.63)/2.63))
  local h=drop.h+(drop.bead and 0 or l)
  local y=drop.y+(drop.bead and l or l*.5)
  drop.frame.Position=UDim2.fromOffset(drop.x,y)
  drop.frame.Size=UDim2.fromOffset(drop.w,h)
  drop.frame.BackgroundTransparency=1-drop.alpha*ease(age/.085)*opacity
 end
end
local actor
function D.expose(h,view,animated,t)
 local hit=D.shock
 local glass=actor and actor.kind=="behind" and actor
 if rain or glass then wet(glass,t) end
 if actor and actor.kind=="street" and motion.mask then
  local intensity=actor.snap or 0
  rimAnchor.WorldPosition=motion.mask+actor.origin:VectorToWorldSpace(V(-1.6*actor.side,1.3,-1.62))
  rim.Color=Color3.fromHex("B1D7DD")
  rim.Brightness=2.65*intensity
  rim.Enabled=intensity>.02
  return
 end
 if not motion.mask or not (hit or h or glass) then rim.Enabled=false return end
 local side=(hit or h or glass).side
 local factor,color,range
 if hit then
  local t=hit.strike.age-hit.delay
  local approach=animated and ease((t-.019)/.119) or .4
  factor=(.12+approach*.88)*(1-ease((t-.413)/.233))
  color=hit.kind=="stairs" and "FFDBAE" or hit.kind=="paper" and "ABCFFF" or "AECDE1"
  range=7.65
 elseif glass then
  factor=(.045+.89*glass.snap)*(1-glass.sink)
  color="FFC6A5" range=6.9
 else
  factor=h.grab and .78+.36*h.bite or .17+.52*h.notice+.14*h.surge
  if h.pulse and animated then factor=1.24 end
  color=h.pulse and "DAF8FF" or h.grab and "C0DBEB" or "B2DADB"
  range=h.grab and 7.7 or 8.55
 end
 local eye=motion.mask
 local base=glass and glass.origin or h and h.root
 local right=base and -base.RightVector or view.RightVector
 local front=base and base.ZVector or -view.LookVector
 light(eye+front*(glass and 1.77 or 2.06)+right*(2.33*side)+V(0,1.29,0),factor*(glass and 4.2 or 2.67),color,range)
 rimAnchor.WorldPosition=eye-right*(1.91*side)-front*1.03+V(0,1.26,0)
 rim.Brightness=1.97*factor
 rim.Color=Color3.fromHex((h and not h.grab or hit and hit.kind=="lift") and "FF9260" or "99CADC")
 rim.Enabled=factor>.03
end
local function hide()
 actor=nil D.shock=nil motion.double=nil
 fill.Enabled=false rim.Enabled=false
 motion.stalk(nil)
end
function D.clear()
 hide()
 dry()
end

-- A pair of quiet, missable sightings between the loud ones. Never attach
-- the double to the moving vehicle. It remains at the last parking spot.
function D.start(kind,cf,t,side,pane)
 D.clear()
 actor={kind=kind,origin=cf,t=t,side=side or 1,attention=0}
 if kind=="behind" then
  actor.pane=pane
  sound.play("knock",cf.Position+V(0,4,0),.74,.81)
 elseif kind=="hall" then
  sound.play("inhale",cf.Position+V(0,6,0),.84)
 end
end
-- Keep a moving target on the same angular branch throughout each camera
-- move. Re-selecting the shortest path every frame can reverse a half turn
-- when the skull passes behind the lens. Track pitch and roll separately so
-- looking up at the ceiling cannot turn the horizon upside down.
local function wrap(a) return math.atan2(sin(a),cos(a)) end
local function arc(prior,angle)
 prior=prior or 0
 return prior+wrap(angle-prior)
end
local function turnView(take,from,to,amount)
 if amount>=1 then return to end
 local px,y,rz=from:ToOrientation()
 local pitch,yaw,roll=to:ToOrientation()
 take.arc=arc(take.arc,yaw-y)
 if amount<=0 then return from end
 return C(from.Position:Lerp(to.Position,amount))*CFrame.fromOrientation(
  px+(pitch-px)*amount,y+take.arc*amount,rz+wrap(roll-rz)*amount)
end

-- A brief close encounter has its own clock, independent of chase penalties.
-- It stops if the player leaves or resumes from a checkpoint. Only the
-- full-motion version cuts to the figure. Reduced motion keeps the lens still.
function D.surprise(kind,t,cam,side,animated)
 D.clear()
 local dir=kind=="stairs" and -1 or 1
 local eye=cam.Position
 local x=math.clamp(eye.X+side*.66,-2.36,2.36)
 local strike={side=side,sign=dir,age=0,stun=0,notice=1,coil=0,surge=0,reach=1,grip=0,bite=0}
 local hit={kind=kind,t=t,side=side,view=cam,animated=animated,strike=strike,
  x=x,dir=dir,delay=({lift=.27,stairs=.105,parcel=.19,paper=.155})[kind]}
 D.shock=hit
 local near=V(x,205,eye.Z+dir*4.8)
 if kind=="lift" then sound.play("lift",nil,.82,.67)
 elseif kind=="parcel" then sound.play("paper",nil,.81,.81)
 elseif kind=="paper" then sound.play("tap",near,.9,.57)
 else sound.play("switch",near,1.14,.91) end
end
function D.strike(t,camera)
 local a=D.shock
 local u=t-a.t-a.delay
 local h=a.strike
 local hard=a.animated
 local eye=a.view.Position
 local side=a.side
 h.age=t-a.t
 if u>=.66 then
  D.clear()
  return
 end
 camera.CFrame=a.view
 if u<0 then return end
 -- Each encounter has its own silhouette and timing. Fold the arms toward
 -- the lens for the parcel, peel the hand off the face for the note.
 local attack=ease(u/.192)
 local release=ease((u-.41)/.23)
 local bite=ease((u-.133)/.155)
 if hard then
  h.action=a.kind
  if a.kind=="stairs" then
   attack=ease(u/.121)
   bite=ease((u-.064)/.126)
   h.twist=side*(.72-1.11*ease((u-.18)/.074))
  elseif a.kind=="parcel" then
   attack=.56*ease(u/.14)+.44*ease((u-.205)/.102)
   bite=.62*ease(u/.136)-.52*ease((u-.145)/.085)+.9*ease((u-.245)/.099)
   h.twist=-side*.29
  elseif a.kind=="paper" then
   attack=ease((u-.134)/.15)
   h.peel=ease((u-.076)/.21)
   bite=ease((u-.278)/.078)
   h.twist=side*(-.67+.94*h.peel)
  else
   h.twist=.07*side
  end
 end
 local thrust=attack*(1-release)
 bite*=1-release
 -- The first hand already covers his face as the page drops.
 local ready=a.kind=="paper" and .949 or .4
 h.grip=hard and (ready+(1-ready)*thrust) or .18
 h.bite=hard and bite or .13
 h.coil=1-attack
 local gap=hard and (7.5-2.16*thrust) or 8.32
 local z=math.clamp(eye.Z+gap*a.dir,-42,6.42)
 local where=V(a.x+side*(1-thrust)*.54,200,z)
 local delta=eye-where
 local cf=C(where)*A(0,math.atan2(delta.X,delta.Z),0)
 local at=cf:PointToWorldSpace(V(0,6,3))
 if not a.sound then
  a.sound=true
  local gain=hard and 1 or .48
  sound.play((a.kind=="lift" or a.kind=="paper") and "snarl" or "hiss",at,.88+side*.11,gain)
  sound.play("joint",at,.82,gain)
 end
 local impact=a.kind=="paper" and .274 or a.kind=="parcel" and .248 or a.kind=="stairs" and .096 or .15
 if not a.slam and u>=impact then
  a.slam=true
  sound.play("rake",at,1.17,hard and 1 or .34)
 end
 motion.stalk(cf,nil,a)
 if hard then
  local face=cf:PointToWorldSpace(V(0,6.31-.53*bite,3.04))
  local view=CFrame.lookAt(eye+V(0,.28*thrust,0),face)*A(0,0,.052*side*thrust)
  -- Allow more time for a look over the shoulder than a frontal scare.
  if not a.pan then
   local pitch,yaw=a.view:ToOrientation()
   local x,y=view:ToOrientation()
   -- At steep pitches the gaze angle understates the horizontal travel.
   local distance=math.sqrt((pitch-x)^2+wrap(y-yaw)^2)
   a.pan=.12+.105*ease((distance-.52)/2.66)
  end
  camera.CFrame=turnView(a,a.view,view,ease(u/a.pan)*(1-release))
 end
end

-- Peripheral silhouettes are keyed to the camera, not the character yaw.
-- A brief look is enough. An open map, SMS or dark transition cannot
-- consume the sighting. The flashlight picks it up in a wider cone.
local function watchShadow(a,age,aim,dt,beam,obscured,distance)
 a.focus=not obscured and aim>(beam and .938 or .993) and (a.focus or 0)+dt or 0
 -- Quantize to the nearest frame. A sweep with a held arrow key crosses
 -- the gaze cone in 2–3 frames at 30 Hz, depending on phase.
 if age>8.5 or distance<9 or a.focus>0 and a.focus+.5*dt>=.071 then
  if age<=8.5 then
   sound.play(beam and "joint" or "gust",a.origin.Position+V(0,6,0),.74,beam and .46 or .29)
  end
  D.clear()
  return
 end
 a.lower=.18+.035*sin(age*1.93)
 a.yaw=-.14*a.side
 a.pitch=.19
 light(a.origin:PointToWorldSpace(V(-2.39*a.side,7.23,1.84)),.27,"9DBBC6",6)
 motion.stalk(a.origin,nil,a)
end

-- The old courier at the far door carries the player's own package.
-- Let the player catch the impossible turn before the light dies away.
local function double(a,age,aim,t,dt,obscured,distance)
 if not obscured and aim>.89 then a.seen=(a.seen or 0)+dt end
 if not a.turn and (a.seen or 0)>.49 then
  a.turn=t
  sound.play("joint",a.origin.Position+V(0,5,0),.57,.54)
 end
 local held=a.turn and t-a.turn or 0
 if distance<7.7 or age>9 or held>2.6 or held>.29 and aim<.67 then
  D.clear()
  sound.play("relay",nil,.87,.61)
  return
 end
 a.look=ease(held/.12)*.39+.61*ease((held-.27)/.43)
 a.root=a.origin
 motion.double=a
 light(a.origin.Position+V(-.96,6.08,3.3),.79*(1-ease((held-2.05)/.55)),"D3E5CF",8)
end

-- A side-on figure at the edge of the road, facing away from the beam.
-- The same address can be approached from either end of the district.
function D.roadside(goal,source,lamps,t)
 local roads=require(game:GetService("ReplicatedStorage").Roads)
 local horizontal=goal.Z<roads.north-20
 local center=horizontal and V(goal.X,0,roads.north) or V(goal.X< -80 and roads.west or 0,0,goal.Z)
 local forward=horizontal and V(source.X<goal.X and 1 or -1,0,0) or V(0,0,source.Z<goal.Z and 1 or -1)
 local outward=(goal-center).Unit
 local side=forward:Cross(outward).Y
 local mark=center+outward*10.8+V(0,.02,0)+forward*10
 local to=source-mark
 local cf=C(mark)*A(0,math.atan2(to.X,to.Z)-.73*side,0)
 D.start("street",cf,t,side)
 actor.lamps=lamps
 actor.blades={}
end
local function inBeam(a)
 local point=a.origin.Position+V(0,5.85,0)
 for _,lamp in a.lamps do
  if not lamp.Enabled then continue end
  local source=lamp.Parent.CFrame
  local ray=point-source.Position
  if ray.Magnitude<=lamp.Range and source.LookVector:Dot(ray.Unit)>math.cos(math.rad(lamp.Angle*.5)) then
   return true
  end
 end
 return false
end
local function roadside(a,t,dt,age,camera,aim,driving,animated,beam,obscured,distance)
 if distance<(driving and 14.6 or 10) or age>(driving and 11 or 4.5) then D.clear() return end
 local lit=driving and inBeam(a) or beam and aim>.937
 local looking=not obscured and aim>(lit and .842 or .987)
 if not a.noticed then
  a.focus=looking and (a.focus or 0)+dt or 0
  if a.focus>=.058 then
   a.noticed=t
   if driving then cockpit.wipe() end
   sound.play("joint",a.origin.Position+V(0,6,0),.81,animated and 1.04 or .49)
  end
 end
 local elapsed=a.noticed and t-a.noticed or 0
 if elapsed>.19 then
  local swept=driving and motion.mask and cockpit.crossed(a.blades,camera.Position,motion.mask)
  if swept or elapsed>(driving and 1.12 or .44) or aim<.735 then
   if swept then sound.play("gust",a.origin.Position+V(0,4,0),.92,animated and .42 or .25) end
   D.clear()
   return
  end
 end
 local target=a.origin:PointToObjectSpace(camera.Position)
 local snap=ease(elapsed/(animated and .128 or .255))
 a.snap=snap*(animated and 1 or .59)
 a.lower=.33-.19*snap
 a.pitch=.67-.49*snap
 a.yaw=-.29*a.side*(1-snap)+math.clamp(math.atan2(target.X,target.Z),-1.19,1.19)*snap
 local face=a.origin:PointToWorldSpace(V(2.84*a.side,7.77,3.54))
 light(face,(lit and .67+2.35*snap or .19+.34*snap),lit and "FFDCAB" or "8CA7B5",7.82)
 motion.stalk(a.origin,nil,a)
end

function D.update(t,dt,camera,driving,position,animated,beam,obscured)
 local a=actor
 if not a then return end
 -- A phone message can take longer to read than the entire appearance.
 -- Stop the wait, but still enforce distance and vehicle separation.
 if obscured and not a.noticed and not a.turn then
  a.t=math.min(t,a.t+dt)
  a.attention=0
  a.seen=0
 end
 local age=t-a.t
 local offset=a.origin.Position+V(0,6,0)-camera.Position
 local aim=camera.LookVector:Dot(offset.Unit)
 if a.kind=="shadow" then
  -- Close up, the actual eyes can sit well above the centre of the chest.
  -- Both count, so staring at the head never leaves the shadow on screen.
  if motion.mask then
   local face=motion.mask-camera.Position
   if face.Magnitude>.01 then aim=math.max(aim,camera.LookVector:Dot(face.Unit)) end
  end
  watchShadow(a,age,aim,dt,beam,obscured,offset.Magnitude)
  return
 end
 if a.kind=="double" then double(a,age,aim,t,dt,obscured,offset.Magnitude) return end
 if a.kind=="street" then
  roadside(a,t,dt,age,camera,aim,driving,animated,beam,obscured,offset.Magnitude)
  return
 end
 local watching=aim>.871 and not obscured
 if watching then a.attention+=dt end
 if a.kind=="behind" then
  local depth=(position-a.origin.Position):Dot(a.origin.ZVector)
  if not driving or depth<11.315 or depth>12.41 or age>5 then hide() return end
  if a.attention>.09 and not a.noticed then
   a.noticed=t
   sound.play("joint",a.origin.Position+V(0,5,0),.94,.76)
  end
  local elapsed=a.noticed and t-a.noticed or 0
  local sink=ease((elapsed-.637)/.39)
  if elapsed>1.04 or elapsed>.29 and not watching then hide() return end
  local slap=ease((elapsed-.249)/.111)
  if not a.slam and elapsed>.348 and depth<11.51 then
   a.slam=true
   local where=a.origin:PointToWorldSpace(V(-1.25*a.side,4.38,7.32))
   sound.play("tap",where,.71,animated and 1 or .59)
   sound.play("rake",where,.72,animated and .66 or .26)
  end
  a.snap=.28*ease(elapsed/.092)+.72*slap
  a.sink=sink a.slap=slap
  a.press=ease((elapsed-.073)/.12)-.49*sink
  a.lower=1.535-.125*a.snap+.32*sink
  a.pitch=.02-.13*slap
  local advance=1.255+(animated and .83*slap or 0)
  a.depth=11.38-advance
  local cf=a.origin*C(.126*sin(age*1.1),0,advance)
  motion.stalk(cf,nil,a)
 elseif a.kind=="hall" then
  if age>2.65 or offset.Magnitude<12 then D.clear() return end
  if a.attention>.18 and not a.noticed then
   a.noticed=t
   sound.play("joint",a.origin.Position+V(0,7,0),.79,.61)
  end
  local elapsed=a.noticed and t-a.noticed or 0
  local stride=ease((elapsed-.27)/.78)
  if elapsed>1.07 or elapsed>.23 and not watching then D.clear() return end
  a.snap=ease(elapsed/.12)
  a.lower=.25*a.snap+.25*stride
  local cf=a.origin*C(a.side*(stride*7.4-3.7),0,5.1*stride)*A(0,a.side*(.53+.53*stride),0)
  a.yaw=-a.side*(.12+.71*a.snap)
  light(cf:PointToWorldSpace(V(0,7,4.7)),.52*(1-stride),"DBFFF6")
  motion.stalk(cf,nil,a)
 end
end

function D.begin(h)
 D.clear()
 sound.stop("groan") sound.stop("shaft")
 local point=V(0,h.sign==1 and 217 or 205,h.from)
 sound.play(h.sign==1 and "hinge" or "rake",point,h.side>0 and .91 or 1.13,.77)
 sound.play("inhale",point,h.side>0 and .89 or 1.02)
end

local function cue(h,key,at,test,name,rate,gain)
 if not h[key] and test then
  h[key]=true sound.play(name,at,rate,gain)
 end
end
-- Run straight even during a shoulder check. Turning the camera cannot
-- invert W or steal the player's lead.
function D.follow(h,camera,root,dt,back,animated)
 local t=h.age
 local at=root:PointToWorldSpace(V(0,6,1.3))
 cue(h,"crack",at,t>=h.snap,"joint",.9+.08*h.side,1.15)
 cue(h,"call",at,t>=h.snap+.24,"snarl",.91-.13*h.side)
 cue(h,"shy",at,h.pulse,"hiss",1.17,.77)
 cue(h,"claw",at,h.surge>.78,"rake",1.25,.67)
 cue(h,"snag",nil,h.grab,"fabric",.87,1.19)
 cue(h,"jaw",at,h.grab and t-h.grab>=.56,"hiss",.81,1.25)
 motion.stalk(root)
 h.root=root

 local escape=h.sign==1 and 0 or pi
 if h.grab then
  h.caughtView=h.caughtView or h.lastView or camera.CFrame
  return escape
 end
 local eye=camera.CFrame.Position
 local aim=root:PointToWorldSpace(V(0,h.sign==1 and 6.1 or 7.08,1.42))-eye
 local face=math.atan2(-aim.X,-aim.Z)
 local pitch=math.atan2(aim.Y,math.max(1,Vector2.new(aim.X,aim.Z).Magnitude))
 local yaw,tilt,roll=escape,-.064,0
 if not h.free then
  local turn=animated and ease((t-h.turn)/(h.ready-h.turn)) or (t>h.turn+.19 and 1 or 0)
  local reveal=animated and ease(t/.235) or 1
  h.revealArc=arc(h.revealArc,face-h.look)
  local see=h.look+h.revealArc*reveal
  if turn>0 then h.turnAngle=arc(h.turnAngle,escape-see) end
  yaw=see+(h.turnAngle or 0)*turn
  tilt=((h.startTilt or 0)*(1-reveal)+pitch*reveal)*(1-turn)-.064*turn
  if animated then roll=.038*h.side*h.coil end
 else
  h.glance=math.clamp(h.glance+(back and 1 or -1)*(animated and dt*4.2 or 1),0,1)
  local peek=ease(h.glance)
  yaw+=peek*(pi*h.side+wrap(face-escape-pi*h.side))
  tilt+=(pitch-tilt)*peek
  if animated then
   roll=.027*h.side*sin(pi*peek)+.008*sin(t*16.1)*h.surge
   tilt+=.013*sin(t*23.4)*h.surge
  end
 end
 camera.CFrame=C(eye)*A(0,yaw,0)*A(tilt,0,roll)
 h.lastView=camera.CFrame
 return escape
end

-- Use the solved mask position from this frame, including the actual neck
-- rotation. The fingers can cross the edge of frame without cutting the lens.
function D.capture(h,camera,animated)
 local root=h.root
 if not root or not motion.mask then return end
 local mask=root:PointToObjectSpace(motion.mask)
 local eye=root:PointToWorldSpace(V(animated and mask.X*.39 or 0,animated and mask.Y+.1 or 6.33,animated and 5.38-.4*h.bite+(h.recoil or 0) or 6.3))
 local target=animated and motion.mask or root:PointToWorldSpace(V(0,6.43,3.35))
 local view=CFrame.lookAt(eye,target)
 if animated then
  view*=A(0,0,h.side*(.076*h.grip-.118*h.bite))
  camera.CFrame=turnView(h,h.caughtView,view,ease((h.age-h.grab)/.275))
 else camera.CFrame=view end
end
return D
