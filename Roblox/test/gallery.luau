-- Separate Studio fixture for checking staging, text and camera cuts.
-- Change the string Workspace.Preview on the client (e.g. "bus 8.5" or "shop").
local preview=Instance.new("StringValue") preview.Name="Preview" preview.Parent=workspace
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local ordinary=scenes.tick
scenes.tick=function() ordinary(0) end
local function pose(command)
 local key,sec=command:match("^(%S+)%s*(.*)")
 if key=="tick" then scenes.t=tonumber(sec) return end
 if scenes.running then scenes.finish() end
 if key=="press" then press(sec) return end
 if key=="home" then menu() return end
 if key=="firsttitle" then
  assert(save("restore",S.code(S.fresh(0))))
  menu() return
 end
 if key=="firstcash" then
  local initial=S.fresh(0) initial.log="DDD" initial.cash=900 initial.shop=true initial.battery=78
  assert(save("restore",S.code(initial))) resume() return
 end
 local cp=S.fresh(1) cp.log=string.rep("D",18) cp.cash=3800 cp.mask=7
 cp.upgrade=true cp.battery=32 cp.gear=1 cp.shop=true
 assert(save("restore",S.code(cp)))
 if key=="street" or key=="atlas" or key=="porch" or key=="motor" then
  local t=sec:split(" ")
  local n=tonumber(t[1]) or 1
  cp.log=string.rep("D",n-1) cp.cash=300*(n-1) cp.mask=0 cp.shop=false cp.gear=0 cp.upgrade=false
  assert(save("restore",S.code(cp))) resume()
  hold=0 H.phone.Visible=false H.map.Visible=false
  if key=="porch" then
   local site=roads.blocks[q[1]]
   pos=site.door*V(tonumber(t[2]) or 0,0,tonumber(t[3]) or 9)
   yaw=site.angle pitch=tonumber(t[4]) or .06
  else
   pos=V(tonumber(t[2]),0,tonumber(t[3]))
   local d=V(tonumber(t[4]),tonumber(t[5]),tonumber(t[6]))-pos-V(0,5.1,0)
   yaw=math.atan2(-d.X,-d.Z) pitch=math.asin(d.Y/d.Magnitude)
   if key=="motor" then
    auto=pos heading=yaw steer=0 speed=0 placeCar()
    driving=true head=t[8]=="light" carry=true
    yaw=0 pitch=0
   end
   if key=="atlas" then press("G") end
  end
  carry=t[7]=="box" or key=="porch"
  flash=t[8]=="light"
  if t[7]=="clean" then H.hud.Visible=false end
  return
 end
 if key=="shop" then resume() return end
 if key=="journal" then resume() press("J") return end
 if key=="paper" then resume() read(tonumber(sec),false) return end
 if key=="map" then
  cp.shop=false cp.gear=5 cp.cash=2500
  assert(save("restore",S.code(cp))) resume()
  pos=V(-28,0,-230) H.phone.Visible=false hold=0 press("G") return
 end
 local i=tonumber(key) or 21
 cp.log=string.rep("D",i-1) cp.cash=(i-1)*300 cp.mask=0 cp.shop=false cp.gear=0 cp.upgrade=false
 assert(save("restore",S.code(cp)))
 resume() H.phone.Visible=false hold=0
 if i==4 and sec~="sms" and sec~="normal" then hideVisitor() end
 if sec=="sms" then phone() return
 elseif sec=="normal" then return
 elseif sec=="look" then
  yaw=.15 pitch=-.07 hold=0 notify("Я не помню, чтобы оставлял здесь вторую коробку.",4) return
 elseif sec=="waybill" then
  carry=true enter() hold=0
  pos=V(4,0,-13) task.wait(.36) use() pos=V(.37,0,-8) yaw=-.62 pitch=-.8
  return
 elseif sec=="entrance" then
  local site=roads.blocks[q[1]]
  pos=site.door*V(0,0,7) carry=true
  yaw=site.angle use() return
 elseif sec=="room" then
  carry=true enter() pos=V(0,0,-23) yaw=.12
  return
 elseif sec=="car" then
  pos=V(-5.65,0,0) use()
  return
 elseif sec=="radio" then
  pos=V(-5.65,0,0) use() task.wait(.36) press("C") return
 end
 scenes.start(tonumber(key) or key,menu)
 scenes.t=tonumber(sec) or 1
end
preview.Changed:Connect(function(value)
 local ok,err=pcall(pose,value)
 report.Value=ok and "READY "..value or "FAILED "..tostring(err)
end)
preview.Value="shop"
