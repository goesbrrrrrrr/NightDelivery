-- Edit mode. Exercise the same integrator with no scene movement.
local advance=require(game.ReplicatedStorage.Cockpit:Clone()).advance
local result={}
for _,fps in {15,30,60,120} do
 local pos,yaw,steer,speed=Vector3.new(9,0,-200),0,0,0
 local total,peak,impact=0,0,0
 local function step(x,z,stop)
  local distance,hit
  pos,yaw,steer,speed,distance,hit=advance(pos,yaw,steer,speed,1/fps,x,z,stop,41)
  total+=distance
  impact=math.max(impact,hit)
  peak=math.max(peak,math.abs(pos.X)+3.87*math.abs(math.cos(yaw))+7.7*math.abs(math.sin(yaw)))
 end
 for i=1,fps do step(-1,0,true) end
 assert(speed==0 and yaw==0 and total==0 and steer>.64)
 for i=1,fps*9 do
  if yaw>=math.pi then break end
  step(-1,speed<7 and 1 or 0,false)
 end
 assert(math.abs(yaw-math.pi)<.08 and impact==0)
 for i=1,fps do step(0,0,true) end
 assert(speed==0 and math.abs(steer)<.001)
 local start=pos
 for i=1,fps do step(0,-1,false) end
 assert(speed<0 and pos.Z<start.Z)
 local edge=Vector3.new(0,0,-394)
 local blocked,_,_,halted,_,hit=advance(edge,0,0,24,.06,0,1,false,41)
 assert(blocked.Z>=-394.301 and halted==0 and hit>0)
 for j=1,2*fps do
  local p,_,_,v=advance(blocked,0,0,0,1/fps,0,1,false,41)
  assert((p-blocked).Magnitude<.0005 and v==0,"drift against barrier")
 end
 local retreat=advance(blocked,0,0,0,.06,0,-1,false,41)
 assert(retreat.Z>blocked.Z)
 table.insert(result,("%d fps | arc %.2f degrees | clearance %.2f studs | reverse OK | barrier OK"):format(fps,math.deg(yaw),18.75-peak))
end
return table.concat(result,"\n")
