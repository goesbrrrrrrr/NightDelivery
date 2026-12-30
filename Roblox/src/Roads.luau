-- All street geometry, driver bounds, porch transforms, map routes and signs
-- use the same lane centres. A quarter turn is a real junction, no teleport.
local R={}
local V,C,A=Vector3.new,CFrame.new,CFrame.Angles
local pi=math.pi
R.west=-156 R.south=-146 R.north=-380
R.half=18.75
R.ids={11,12,13,14,15,16,18,19,20}
R.blocks={}
local function add(n,street,x,z,angle,levels)
 local door=C(x,0,z)*A(0,angle,0)
 R.blocks[n]={id=n,street=street,door=door,angle=angle,floors=levels or 9,
  address=door*V(0,0,3),stop=door*V(0,0,49)}
end
for n=11,16 do
 local s=n%2==1 and -1 or 1
 add(n,"Мира",49*s,-86-120*math.floor((n-11)/2),-s*pi/2)
end
add(18,"Котельная",R.west-49,-314,pi/2)
add(19,"Котельная",R.west-49,-209,pi/2,5)
add(20,"Северный пр.",-109,R.north-49,0)
-- The complement of the ring is a rectangular courtyard and the exterior.
-- Testing the swept box against both keeps the kerb under the entire car,
-- including the inside corners of each turn.
function R.clear(p,hx,hz)
 local edge=R.half
 local l,r=p.X-hx,p.X+hx
 local t,b=p.Z-hz,p.Z+hz
 if r>edge or l<R.west-edge or t< -402 or b>22 then return false end
 if l>=-edge then return true end
 if t<R.north-edge or b>R.south+edge then return false end
 return r<=R.west+edge or b<=R.north+edge or t>=R.south-edge
end
function R.onFoot(p)
 local x,z=p.X,p.Z
 if math.abs(x)<=47 and z>=-402 and z<=27 then return true end
 if x>0 or x<R.west-47 or z<R.north-47 or z>R.south+46 then return false end
 return x<R.west+47 or z<R.north+46 or z>R.south-46
end
-- Clockwise distance along the loop, starting at the southern junction.
local width,height=-R.west,R.south-R.north
local span=width+height
local length=2*span
local corners={0,width,span,span+width}
local function lane(s)
 s%=length
 if s<=width then return V(-s,0,R.south) end
 if s<=span then return V(R.west,0,R.south-(s-width)) end
 if s<=span+width then return V(R.west+s-span,0,R.north) end
 return V(0,0,R.north+s-span-width)
end
local function snap(p)
 local x,z=p.X,p.Z
 if (x>=-R.half or x>=-48 and z>R.south+46) and z>R.south then return V(0,0,z),0,true end
 if x>=-R.half and z<R.north then return V(0,0,z),span+width,true end
 local s=math.clamp(-x,0,width)
 local d=(p-lane(s)).Magnitude
 local function closer(t)
  local dist=(p-lane(t)).Magnitude
  if dist<d then s=t d=dist end
 end
 closer(width+math.clamp(R.south-z,0,height))
 closer(span+math.clamp(x-R.west,0,width))
 closer(span+width+math.clamp(z-R.north,0,height))
 return lane(s),s%length,false
end
-- Return centre-line waypoints. The same list guides the driver, the pencil
-- line on the map and isolated Studio route tests.
function R.route(from,to)
 local a,s,tail=snap(from)
 local b,t,tip=snap(to)
 local path={}
 local function push(p)
  if ((path[#path] or from)-p).Magnitude>.05 then table.insert(path,p) end
 end
 push(a)
 if not (tail and tip and s==t) then
  if tail then push(lane(s)) end
  local delta=(t-s+span)%length-span
  local dir=math.sign(delta)
  local stops={}
  for _,u in corners do
   local dist=(dir*(u-s))%length
   if dist>.01 and dist<math.abs(delta)-.01 then table.insert(stops,dist) end
  end
  table.sort(stops)
  for _,dist in stops do push(lane(s+dir*dist)) end
  if tip then push(lane(t)) end
 end
 push(b)
 push(to)
 return path
end
function R.guide(from,to,direction)
 local path=R.route(from,to)
 local point=path[#path] or to
 local total=0
 local last=from
 local hint
 for i,p in path do
  local leg=p-last
  total+=leg.Magnitude
  if not hint and (p-from).Magnitude>10 then
   point=p
   if direction and i<#path and (p-from).Magnitude<56 then
    local nextLeg=path[i+1]-p
    local side=direction:Cross(nextLeg.Unit).Y
    if math.abs(side)>.55 then hint=side>0 and "Налево" or "Направо" end
   end
   hint=hint or ""
  end
  last=p
 end
 return point,total,hint
end
-- Closest longitudinal road and signed distance to its centre.
function R.axis(p)
 local v=math.abs(p.X)<math.abs(p.X-R.west) and 0 or R.west
 local h=math.abs(p.Z-R.south)<math.abs(p.Z-R.north) and R.south or R.north
 return p.X<=0 and math.abs(p.Z-h)<math.abs(p.X-v),v,h
end
return R
