-- Extra poses for test/check_hands.py only. Do not mix with VisitorClips.
-- This block uses the same sampling code as poses.luau.
 local function timed(id,n,pose)
  local origins={}
  capture(id,n,function(t,i)
   local h=pose(t,i)
   if h and h.sign==1 then
    table.insert(origins,{root.Z,root.Y-200,root.ZVector.Z})
   end
   return h
  end)
  local clip=data.clips[#data.clips]
  if #origins>0 then
   assert(#origins==n)
   clip.stairs=origins
  end
 end
 start(zero)
 timed("breathing",157,function() end)
 local w={inView=true,reaction=0,variant=1,pitch=.064,yaw=.44}
 timed("insideWindow",190,function(t)
  w.reaction=Hunt.ease((t-1.6)/.3)-Hunt.ease((t-3.1)/.4)
  w.pitch=.04+.77*w.reaction
  motion.stalk(zero,w)
 end)
 for seed=0,5 do
  local index=({7,12,17,7,13,17})[seed+1]
  local s=index==7 and 1 or -1
  local z=s==1 and 31 or -22-seed
  local h=Hunt.new(index,seed,z,0,0)
  local function at()
   return C(h.x,200+floorY(h.z),h.z)*A(0,s==1 and pi or 0,0)
  end
  start(at())
  local pulse=seed==0 or seed==4
  timed("pursuit"..seed,112,function(t,i)
   if pulse and i==58 then assert(Hunt.flash(h,80)) end
   if h.free then z-=s*math.min(19*dt,math.max(0,math.abs(2-z)-4.5)) end
   Hunt.step(h,dt,z,math.sin(t*5)*3.2)
   assert(not h.result)
   motion.stalk(at())
   return h
  end)
 end
 for _,side in {-1,1} do
  for _,kind in {"lift","stairs","parcel","paper"} do
   start(zero)
   dread.surprise(kind,0,C(3*side,205,-14),side,true)
   local delay=dread.shock.delay
   timed(kind..side,20,function(t)
    dread.strike(t+delay+.015,Cam)
   end)
  end
 end
 start(zero)
 dread.surprise("lift",0,C(0,205,-14),-1,false)
 local delay=dread.shock.delay
 timed("reduced",20,function(t) dread.strike(t+delay+.003,Cam) end)
