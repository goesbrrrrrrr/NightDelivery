-- Repeatable first-person frames. Run in an isolated Studio client only.
local preview=Instance.new("StringValue") preview.Name="Preview" preview.Parent=workspace
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local dt=1/30
local keysByDigit={}
for k,v in digits do keysByDigit[v]=k end
local function run(value)
 for _,cmd in value:split(";") do
  table.clear(held)
  local a=cmd:split(" ")
  local op=a[1]
  local n=tonumber(a[2])
  local count=1
  if op=="at" then
   local cp=S.fresh(0) cp.log=string.rep("D",n-1) cp.cash=300*(n-1)
   assert(save("restore",S.code(cp))) resume()
   pos=passage.site.door*V(0,0,9.3) yaw=passage.site.angle pitch=-.03
   carry=true hold=0 H.phone.Visible=false
   count=11
  elseif op=="dial" then
   for c in a[2]:gmatch(".") do press(keysByDigit[c]) render(dt) end
  elseif op=="press" then press(a[2])
  elseif op=="walk" then held[a[2]]=true count=tonumber(a[3])
  elseif op=="turn" then yaw=math.rad(n) pitch=tonumber(a[3]) or 0
  elseif op=="wait" then count=n
  elseif op=="until" then
   for i=1,450 do
    if passage.stage==a[2] then break end
    render(dt) if i%16==0 then Run.Heartbeat:Wait() end
   end
   assert(passage.stage==a[2],"stuck "..passage.stage)
  else error("unknown "..cmd) end
  for i=1,count do render(dt) if i%16==0 then Run.Heartbeat:Wait() end end
 end
 table.clear(held)
 return ("%s  %.2f  %s  yaw %.1f  %s  %s"):format(passage.stage,passage.age,tostring(pos),math.deg(yaw),tostring(modal),H.prompt.Text)
end
task.wait(1)
Run:UnbindFromRenderStep("NightDelivery")
localOnly=true
preview.Changed:Connect(function(value)
 local ok,err=pcall(run,value)
 report.Value=ok and "READY "..value.." "..err or "FAILED "..tostring(err)
end)
preview.Value="at 1"
