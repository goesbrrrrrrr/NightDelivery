-- Kinematics shared by the client, the animation export and the simulator.
-- Distances are studs. Player input, drawing, sound and the recovery penalty
-- stay in Client. Only unpaused simulation time advances this clock.
local Hunt={cost=10,gripTime=1.36,contact=4.64}
local clamp,max,min=math.clamp,math.max,math.min
local function ease(t)
 t=clamp(t,0,1)
 return t*t*(3-2*t)
end
Hunt.ease=ease

-- Anchor important beats to a save's six story variants. A detour or a
-- different frame rate must never re-roll the current delivery.
function Hunt.plan(index,seed)
 local v=(seed*5+index*3)%6
 local boot=({9,14,15,14,9,15})[seed+1]
 -- Place the loud beats on different routes from the rear glass encounter.
 local early=5+seed%2
 local approach=boot==9 and 10 or 9
 local late=boot==14 and 15 or 14
 local shock=if index==early then "lift" elseif index==approach then "stairs"
  elseif index==late then "parcel" elseif index==20 then "paper" else nil
 local shadow=index==2 or index==3 or index==11 or index==18
  or (index==5 or index==6 or index==9 or index==10 or index==14 or index==15) and not shock and index~=boot
 return {
  threshold=index==17 and -21-v*1.6 or nil,
  ambush=index==12+seed%2 and .48+.065*v or nil,
  boot=index==boot, window=(seed+index)%3,
  shadow=shadow, side=v%2==0 and 1 or -1, double=index==19,
  shock=shock, strikeAt=shock=="stairs" and (-16-v) or shock=="parcel" and (-9-v*.7) or -7-v*.3,
  passing=index==8 or index==16 or index==21 or index==12 and seed%2==1,
 }
end

function Hunt.new(index,seed,z,clock,yaw)
 local sign=index==7 and 1 or -1
 local v=(seed*5+index)%6
 local from=sign==1 and 43.4 or -45
 local snap=.20+.054*v
 local release=snap+.66
 local gap=math.min(sign*(from-z),8.35+.18*((v*5)%4))
 return {
  start=clock, look=yaw, from=from, sign=sign, side=v%2==0 and 1 or -1,
  age=0, x=0, z=from, speed=0, gap=sign*(from-z), stop=z+sign*gap,
  snap=snap, turn=release, ready=release+.56, headStart=.343+.017*(v%3),
  timing=.12+v*.061, notice=0, coil=0, surge=0, reach=0, stun=0,
  grip=0, bite=0, run=0, glance=0, free=false,
 }
end

-- Triggering the light during the reveal reserves the pulse for the first
-- vulnerable moment. Tapping it twice can never spend another battery cell.
function Hunt.flash(h,charge)
 if h.grab or h.flashAt or charge<Hunt.cost then return false end
 h.flashAt=max(h.ready,h.age)
 return true
end
-- During a flash the courier can still move, but cannot run through
-- the stationary torso. Keep lateral movement and an immediate escape.
function Hunt.constrain(h,z)
 local contact=h.z-h.sign*Hunt.contact
 return if h.sign>0 then min(z,contact) else max(z,contact)
end
local function burst(t,at,width)
 return ease((t-at)/.115)-ease((t-at-width)/.19)
end
function Hunt.step(h,dt,z,x)
 if h.result then return h.result end
 h.age+=dt
 local t=h.age
 if h.grab then
  local elapsed=t-h.grab
  h.grip=ease(elapsed/.35)
  h.bite=ease((elapsed-.56)/.24)-.58*ease((elapsed-1.11)/.17)
  -- The courier can stand to one side of the open door. Pull the camera
  -- toward the face without sliding the body through the jamb.
  local lateral=h.sign==1 and ease((35-h.grabZ)/2.5) or 1
  h.x=h.grabX+(clamp(x,-3.3,3.3)*lateral-h.grabX)*h.grip
  h.z=h.grabZ-h.sign*(.43*h.grip+.41*h.bite)
  if elapsed>=Hunt.gripTime then h.result="taken" end
  return h.result
 end

 h.notice=ease((t-h.snap)/.098)
 h.coil=h.notice-ease((t-h.snap-.17)/.29)
 local dazzle=h.flashAt and t-h.flashAt or -1
 h.stun=ease(dazzle/.09)-ease((dazzle-.57)/.31)
 h.pulse=dazzle>=0 and dazzle<.17
 h.free=t>=h.ready
 if not h.free then
  -- A still silhouette, a neck snap, then two long steps into the light.
  local launch=ease((t-h.snap-.15)/.48)
  h.z=h.from+(h.stop-h.from)*launch
 else
  if h.sign*(z-2)<=0 then h.result="escaped" return h.result end
  local d=clamp(t-h.ready-h.headStart,0,dt)
  if d>0 then
   -- Keep the same rhythm at low FPS. Stun suspends the gait, including
   -- the burst timer, so a held key cannot queue multiple rushes.
   local steps=math.ceil(d*120)
   for i=1,steps do
    local sub=d/steps
    local u=dazzle-d+i*sub
    local active=1-ease(u/.06)+ease((u-.61)/.26)
    local phase=h.run%1.94
    local surge=burst(phase,h.timing,.285)+burst(phase,1.12+h.timing*.5,.34)
    h.surge=surge*active
    h.speed=(17.3+11.35*surge)*active
    h.run+=sub*active
    h.z-=h.sign*h.speed*sub
   end
  end
 end
 local aim=clamp(x*.77,-2.85,2.85)
 if h.sign==1 and h.z>=34 then aim=0 end
 h.x+=(aim-h.x)*(1-math.exp(-dt*5))
 h.gap=h.sign*(h.z-z)
 h.reach=ease((9.6-h.gap)/5.2)*h.notice*(1-h.stun)
 if h.free and h.gap<=Hunt.contact+.00001 then
  -- Finish the current stride at contact even on a long frame.
  h.gap=Hunt.contact
  h.z=z+h.sign*Hunt.contact
  if h.stun>=.35 then return end
  h.grab=t h.grabZ=h.z h.grabX=h.x
  h.reach=1 h.free=false h.speed=0 h.surge=0
 end
end
return Hunt
