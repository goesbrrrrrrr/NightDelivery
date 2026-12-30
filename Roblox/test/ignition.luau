-- Hold the real inputs through startup. Do not assign a position or speed.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(x) report.Value..=x.."\n" end
local function run()
 Run:UnbindFromRenderStep("NightDelivery")
 localOnly=true
 local player=game.SoundService.NightDelivery.start
 local deadline=os.clock()+6
 while not player.IsReady and os.clock()<deadline do task.wait(.1) end
 local count=0
 for _,rate in {15,20,30,60,120} do
  for _,button in {"W","S"} do
   table.clear(held) p=S.fresh() resume() hold=0 H.phone.Visible=false
   press("E") held[button]=true press("E")
   assert(driving and ignition==0 and carry)
   local old,angle,gas=auto,heading,fuel
   local delay=0
   repeat
    press("T")
    assert(not turn)
    if rate==30 and delay==0 then
     press("P")
     for k=1,20 do render(.05) end
     assert(ignition==0 and modal=="pause" and auto==old)
     press("P")
    end
    render(1/rate)
    delay+=1/rate
    assert(heading==angle and auto==old and speed==0 and fuel==gas and not turn,"early torque")
    if rate==60 or math.round(delay*rate)%10==0 then Run.Heartbeat:Wait() end
    assert(delay<3.2,"stalled starter")
   until not ignition
   assert(delay>=2.04 and (not player.IsPlaying or player.TimePosition>=1.96))
   if rate==60 then
    pass(("Real %s free at %.2f game seconds, audio %.3f s / %.3f s"):format(button,delay,player.TimePosition,player.TimeLength))
   end
   render(1/rate)
   assert((button=="W" and speed>0 or button=="S" and speed<0) and auto~=old and fuel<gas)
   count+=1
  end
 end
 table.clear(held)
 p=S.fresh() resume() hold=0 H.phone.Visible=false
 press("E") press("E") render(.06) press("E") render(.06)
 assert(not player.IsPlaying and not ignition and not driving and carry)
 press("E") assert(driving and ignition==0)
 press("P") press("N") press("E") render(.06)
 assert(not ignition and not driving and not player.IsPlaying)
 pass(("%d held inputs. Both directions, no automatic turn, pause, exit, retry and menu OK"):format(count))
end
task.wait(1)
local ok,e=pcall(run)
pass(ok and "COMPLETE" or "FAILED "..tostring(e))
