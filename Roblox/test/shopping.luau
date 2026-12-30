-- Studio-only register tests. Seed points at the register, then use its controls.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pass(s) report.Value..=s.."\n" end
local function frame(n) for _=1,n or 1 do Run.Heartbeat:Wait() end end
local function hit(k) press(k) frame(2) end
local function check(page)
 assert(modal==page,("Expected %s got %s"):format(tostring(page),tostring(modal)))
 if page then assert(H.body.TextFits and H.title.TextFits and H.keys.TextFits,page.." clipped") end
end
local function cash(n,amount)
 local cp=S.fresh(5)
 cp.log=string.rep("D",n) cp.shop=n<21 cp.cash=amount cp.battery=42
 assert(save("restore",S.code(cp)))
 resume() frame(4)
end
local function buy(button,total)
 local before=p.cash
 hit(button) check("product") assert(p.cash==before)
 hit("E") check("shop") assert(p.cash==total)
 local decoded=assert(S.decode(H.checkpoint))
 assert(decoded.cash==p.cash and decoded.gear==p.gear)
end
local function run()
 if modal=="offline" then hit("E") end
 cash(3,900)
 hit("Seven") check("product") assert(not H.canBuy)
 hit("E") assert(p.cash==900) hit("M") check("shop")
 hit("Two") hit("M") assert(not p.upgrade and p.cash==900)
 buy("Three",100)
 hit("Three") hit("E") check("product") assert(p.cash==100) hit("M")
 buy("One",0)
 hit("One") assert(not H.canBuy) hit("M")
 pass("No accidental spend, failed purchases, brakes and battery")
 local full=S.fresh(5) full.shop=true full.log="DDD" full.cash=900
 assert(save("restore",S.code(full)))
 battery=93.9
 shop()
 assert(S.decode(H.checkpoint).battery==94)
 hit("E") assert(p.battery==94 and math.ceil(battery)==94)
 assert(scenes.running and index==4,"missing second shift")
 hit("Space") assert(not scenes.running and not modal)
 assert(save("restore",S.code(full)))
 battery=91.4 shop()
 buy("One",800)
 assert(battery==100 and p.battery==100)
 pass("Torch use during return trip, next shift and register refill")
 cash(15,4500)
 buy("Five",3200) buy("Four",2100) buy("Six",1900) buy("Two",1300)
 local saveCode=H.checkpoint
 hit("J") check("journal") hit("J") check("shop")
 hit("E") assert(scenes.running) hit("Space")
 assert(index==16 and S.owns(p,"coffee"))
 hit("M") hit("E")
 assert(carry and driving,"organizer")
 for _,l in lamps do assert(l.Range==75) end
 hit("E") frame(18)
 panic=true still=0
 local endTime=now+5.25
 while now<endTime do frame() end
 assert(not panic)
 assert(save("restore",saveCode)) resume() frame(4)
 check("shop") assert(p.cash==1300 and S.owns(p,"finder") and S.owns(p,"coffee"))
 pass("Upgrades, one-shift coffee and loaded register code")
 cash(18,2700) buy("Seven",0) assert(S.owns(p,"ticket"))
 cash(21,2600) hit("T") check("product") hit("E") assert(not H.canBuy)
 hit("M") check("end")
 cash(21,2700)
 hit("T") check("product") hit("E")
 assert(scenes.running and S.owns(p,"ticket") and p.cash==0)
 local deadline=os.clock()+25
 while scenes.running and os.clock()<deadline do frame() end
 assert(not scenes.running and not town:FindFirstChild("Take"))
 check("end")
 hit("J") check("journal") hit("J") check("end")
 hit("T") assert(scenes.running) frame(5) hit("Space")
 check("end") assert(p.cash==0 and H.ticket)
 hit("N") hit("E") hit("Space") assert(p.cash==0 and not p.gear)
 pass("Bonus bus bought before and after finale, played, replayed, skipped and reset")
 pass("COMPLETE")
end
task.wait(1)
local ok,e=pcall(run)
if not ok then pass("FAILED "..tostring(e)) end
