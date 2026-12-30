-- A wrong stop is a distinct, escapable loss condition. The actor is
-- posed by the same joints as the pursuit. His eyes are attached to the
-- solved gaze, never painted over the doors or through the cage walls.
local motion=require(script.Parent.Motion)
local dread=require(script.Parent.Dread)
local sound=require(script.Parent.Soundscape)
local ease=require(script.Parent.Hunt).ease
local X={}
local C,A,V=CFrame.new,CFrame.Angles,Vector3.new
local sin,clamp,abs=math.sin,math.clamp,math.abs
local floor,attack,actor,retiring
local function pose()
 local h=attack
 -- Raise the stride over the two nested door tracks and the rubber
 -- strips in the car. Only the last step can reach this threshold.
 local plate=.173*ease((3.47-abs(h.z+.4))/1.08)
 local deck=.054*ease((.8-h.z)/.9)
 local p=floor.frame*V(h.x,math.max(plate,deck),h.z)
 local root=C(p)*A(0,math.pi+h.turn,0)
 h.root=root
 motion.stalk(root,nil,actor)
 return p
end
local function darken()
 if floor then
  floor.face.Brightness=0
  for _,o in floor.eyes do o.Transparency=1 o.Cornea.Enabled=false end
  floor.near.Brightness=.21 floor.distant.Brightness=.24
 end
end
local function hushed()
 sound.distance(nil)
 for _,key in {"tread","heel","throat","hiss","snarl","rake","inhale","joint"} do sound.stop(key) end
end
function X.clear()
 if attack then
  darken() hushed()
  dread.clear()
 end
 floor=nil attack=nil actor=nil retiring=nil
end
function X.start(landing,n,seed)
 X.clear()
 dread.clear()
 floor=landing
 local side=(n+seed)%2==1 and 1 or -1
 attack={age=0,x=side*.51,z=41.4,turn=0,side=side,notice=.12,reach=0,
  surge=0,coil=0,grip=0,bite=0,sign=-1,step=0,stun=0,beat=.84+.04*((seed+n)%4)}
 actor={kind="floor",strike=attack}
 local p=pose()+V(0,6,0)
 sound.play("throat",p,.69,.79)
 sound.distance(p,.14)
end
function X.retreat()
 if not attack then return end
 retiring=true hushed()
 -- Once the occupant has managed to press a key let the actual doors
 -- slide across the visible eyes. Stop the attack immediately.
 sound.play("knock",attack.root.Position,.72,.76)
end
local function footstep(p,beat,hard)
 local gain=hard and 1 or .59
 sound.play("tread",p,beat%2==0 and .98 or .81,gain)
 sound.play("heel",p,beat%2==0 and .84 or 1.03,gain*.89)
 if beat==3 or beat==6 then
  sound.play("throat",p+V(0,7,0),beat==3 and .71 or .87,gain)
 elseif beat==5 then
  sound.play("joint",p+V(0,5,0),.64,gain*.51)
 end
end
local function strike(h,player,animated)
 local t=h.rush
 local dash=ease(t/(animated and .49 or .76))
 local reach=ease((t-.05)/.24)
 local grab=animated and .4 or .62
 h.grip=ease((t-.12)/(grab-.03))
 h.coil=1-ease(t/.18)
 h.surge=math.sin(math.pi*dash)*.92
 h.notice=1 h.reach=reach
 -- Pass through the centre of the frame. Leave room for a rider
 -- against the side panel to turn towards the face before the hands
 -- close. The final half-step follows the turn of the camera.
 local width=player.Z<2 and 0 or 2.24
 -- During the camera turn a hand can pass across the field of view.
 -- Keep that hand in front of the lens until the turn is complete.
 h.recoil=animated and 2.46*(1-ease((t-grab-.239)/.24)) or 0
 local stop=animated and 5.38+h.recoil or 7.24
 h.x=h.initialX+(clamp(player.X*.71,-width,width)-h.initialX)*dash
 h.z=h.initialZ+(player.Z+stop-h.initialZ)*dash
 h.narrow=ease((10.18-h.z)/3.1)
 h.turn=h.initialTurn*(1-dash)*(1-h.narrow)
 if t>=grab and not h.grab then
  h.grab=h.age
  h.caughtView=workspace.CurrentCamera.CFrame
  sound.play("snarl",h.root.Position+V(0,6,0),.85,animated and 1.05 or .36)
  sound.play("rake",h.root.Position+V(0,5,0),.87,animated and .9 or .31)
 end
 if h.grab then
  local dt=h.age-h.grab
  h.bite=ease((dt-.25)/.159)-.41*ease((dt-.5)/.14)
  if dt>.85 then X.clear() return "lost" end
 end
 pose()
 return "attack"
end
function X.step(dt,t,pos,animated)
 if not attack or retiring then return end
 local h=attack
 h.age+=dt
 if h.rush then
  h.rush+=dt
  return strike(h,pos,animated)
 end
 -- Feet cover one half-stride per impact. In the silence before the
 -- ninth step the body settles, but his neck still follows the player.
 local cycle=clamp((t-.68)/h.beat,0,8)
 local i=math.floor(cycle)
 local f=cycle-i
 local distance=(i+.28*f+.72*ease(f))*3.92
 h.z=41.4-distance
 local take=clamp((t-(.68+8*h.beat))/.78,0,1)
 h.x=h.side*(.44*math.cos(cycle*math.pi)+.38*sin(t*.71))
 h.turn=clamp(math.atan2(h.x-pos.X,math.max(1,h.z-pos.Z)),-.36,.36)
 h.notice=.13+.87*ease((t-1.08)/2.6)
 h.coil=ease(take/.71)
 h.reach=.38*ease((20-h.z)/8)
 local p=pose()
 if i>h.step then
  h.step=i footstep(p+V(i%2==0 and -.58 or .58,.06,0),i,animated)
 end
 local near=1-clamp((h.z-pos.Z-6)/40,0,1)
 sound.distance(p+V(0,6.6,0),.21+.79*near)
 floor.near.Brightness=.14+.09*near
 floor.distant.Brightness=.35-.29*near
 if h.z-pos.Z<9.46 or take>=1 then
  h.rush=0 h.initialX=h.x h.initialZ=h.z h.initialTurn=h.turn
  sound.play("hiss",p+V(0,6,0),1.2,animated and 1 or .38)
  sound.play("joint",p+V(0,4,0),.78,animated and .93 or .36)
  return "attack"
 end
end
function X.late(camera,animated,caught)
 if not attack or not motion.eyes then return end
 local h=attack
 if h.grab and not retiring and animated then dread.capture(h,camera,true) end
 local eye=motion.eyes
 local d=(eye.Position-camera.CFrame.Position).Magnitude
 local n=clamp((d-5)/35,0,1)
 for s,o in floor.eyes do
  local size=(.056+.18*n)*(s<0 and 1.06 or .92)
  local thin=.96-.25*n
  o.Size=V(size,size*thin,.053)
  o.CFrame=eye*C(s*.207,.017*s,.045+.079*n)
  o.Transparency=(h.grab or d<3) and .39 or 0
  local light=o.Cornea
  light.Enabled=d>8 and not h.grab
  local glint=clamp((d-8)/28,0,1)
  light.Brightness=1.36+1.86*glint
  local diameter=.264+.606*glint
  light.Size=UDim2.fromScale(diameter,diameter*.91)
 end
 local face=floor.face
 face.Parent.Position=(eye*V(-1.85,1.03,1.82))
 face.Brightness=retiring and .17 or h.rush and (animated and 3.67 or 1.41) or .059+1.12*(1-n)^3
end
return X
