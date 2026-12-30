-- Fine haze sets the view distance. These lower, wind-driven banks occupy
-- street coordinates, so the courier and the headlights can move through them.
local lighting=game:GetService("Lighting")
local roads=require(script.Parent.Roads)
local V=Vector3.new
local clamp,sin,cos=math.clamp,math.sin,math.cos
local Fog={}
-- Far edge, body colour, foreground opacity. A cold front on nights 3 and 6.
local shifts={
 {148,"607E87",.72},{134,"737E8A",.82},{106,"66847F",1.14},
 {145,"89746F",.71},{125,"54757E",.95},{99,"717388",1.17},{137,"6D8389",.81}
}
local random=Random.new(19791014)
local function between(a,b) return random:NextNumber(a,b) end
local banks={}
local function lane(start,direction,length)
 local lateral=direction:Cross(Vector3.yAxis)
 local along=between(7,11)
 while along<length do
  local p=start+direction*along+lateral*between(-15,15)
  for n=1,3 do
   local drift=V(between(-6,-3),0,between(-2.2,-.5))
   local center=p+direction*between(-6,6)+lateral*between(-7,7)
   table.insert(banks,{
    center=center+V(0,n==3 and between(2.4,4.2) or between(.3,1.94),0),
    drift=drift,phase=between(-math.pi,math.pi),rate=between(.12,.22),
    size=between(11.5,17.1),squash=n==3 and between(-1.26,-.77) or between(-1.84,-1.23),
    alpha=between(.29,.50)*(n==3 and .48 or 1)
   })
  end
  along+=between(19,31)
 end
end
lane(V(0,0,20),-Vector3.zAxis,415)
lane(V(roads.west,0,roads.south),-Vector3.zAxis,roads.south-roads.north)
for _,z in {roads.north,roads.south} do lane(V(0,0,z),-Vector3.xAxis,-roads.west) end

-- One stationary particle per visible tuft, translated by its attachment.
-- Nothing is spawned over time. Pause and reduced motion freeze even the edges.
local strengths={}
for i=0,64 do strengths[i]=NumberSequence.new(1-i/64) end
local function make(b)
 local anchor=Instance.new("Attachment")
 anchor.Name="Street fog" anchor.Parent=workspace.Terrain
 local f=Instance.new("ParticleEmitter")
 f.Name="Low mist" f.Enabled=false f.Rate=0 f.Speed=NumberRange.new(0)
 f.Texture="rbxasset://textures/particles/smoke_main.dds"
 f.LockedToPart=true f.TimeScale=0 f.Lifetime=NumberRange.new(20)
 f.Orientation=Enum.ParticleOrientation.FacingCameraWorldUp
 f.LightInfluence=.07 f.LightEmission=.09
 f.Size=NumberSequence.new(b.size) f.Squash=NumberSequence.new(b.squash)
 f.Rotation=NumberRange.new(b.phase*1.12)
 f.Transparency=strengths[0]
 f.Parent=anchor
 b.f=f b.anchor=anchor
end
local function hide(b)
 if b.live then b.f:Clear() b.live=false end
end
local profile,palette,insideColor,insideRange
local warm=Color3.fromHex("FFE2A7")
local previous
function Fog.prepare(shift,style)
 profile=shifts[shift]
 insideRange=style[1] insideColor=Color3.fromHex(style[3])
 local cold=Color3.fromHex(profile[2])
 palette={}
 for i=0,12 do palette[i]=ColorSequence.new(cold:Lerp(warm,i/18)) end
 for _,b in banks do b.shade=nil end
 previous=nil
end
local function smooth(x)
 x=clamp(x,0,1)
 return x*x*(3-2*x)
end
function Fog.update(t,eye,indoors,animated,car,range,flash,index,blackout)
 if not profile then return end
 if indoors then
  if previous~="inside" then
   for _,b in banks do hide(b) end
   lighting.FogStart=8 lighting.FogEnd=insideRange lighting.FogColor=insideColor
   previous="inside"
  end
  return
 end
 local origin=eye.Position
 local u=animated and t or 0
 if previous~="street" then
  lighting.FogStart=6.5
  lighting.FogColor=insideColor:Lerp(Color3.fromHex(profile[2]),.47)
  previous="street"
 end
 -- Thicker near the boiler plant and the two underpasses, with smooth
 -- edges so crossing the edge of a bank at full speed never flashes.
 local x,z=origin.X,origin.Z
 local wet=smooth((-x-32)/117)
 local swell=.46*sin(.109*u+.023*z)+.54*cos(.163*u-.029*x+.016*z)
 local reach=math.max(86,profile[1]*(1-.108*wet-.073*swell))
 if index==19 then reach=math.min(reach,blackout and 91 or 111) end
 lighting.FogEnd=reach
 local density=profile[3]*(1+.23*wet+.08*swell)
 for _,b in banks do
  local ray=b.center-origin
  local distance=ray.Magnitude
  if distance>reach+10 or ray:Dot(eye.LookVector)<-28 then hide(b) continue end
  local a=u*b.rate+b.phase
  local p=b.center+b.drift*sin(a)+V(0,.37*cos(a*1.67),1.83*cos(a*.74))
  local d=(p-origin).Magnitude
  local alpha=b.alpha*density*smooth((d-7)/15)*smooth((reach-d)/41)*(.82+.18*cos(a*1.26))
  local lift=0
  if range then
   local beam=car:PointToObjectSpace(p)
   local into=-beam.Z-6.8
   lift=smooth((range-into)/19)*smooth(into/7)*smooth(1-math.abs(beam.X)/(9+.31*math.max(0,into)))
  end
  if flash and d>0 then
   local facing=(p-origin):Dot(eye.LookVector)/d
   lift=math.max(lift,smooth((facing-.78)/.19)*smooth((46-d)/19))
  end
  local strength=math.min(56,math.round(alpha*(1+.56*lift)*64))
  if strength<1 then hide(b) continue end
  if not b.f then make(b) end
  local shade=math.round(12*lift)
  if b.shade~=shade then b.f.Color=palette[shade] b.f.Brightness=.86+.077*shade b.shade=shade end
  if b.strength~=strength then b.f.Transparency=strengths[strength] b.strength=strength end
  b.anchor.WorldPosition=p
  if not b.live then b.f:Emit(1) b.live=true end
 end
end
return Fog
