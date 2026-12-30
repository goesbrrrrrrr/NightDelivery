-- Client-only layout coverage, in an isolated Studio copy. TextFits alone
-- cannot tell if the next prompt has been placed on top of a long paragraph.
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local container=H.hud.Parent
local layer=container:FindFirstChildOfClass("UIScale")
local original=layer.Scale
local factors={.65,.8,1,1.25,1.5,2}
local pages,checked,adjacent=0,0,0
local failures={}
local projected=0
local function checkFinder()
 local markers={}
 for _,o in H.hud:GetChildren() do
  if o:IsA("Frame") and o.AnchorPoint==Vector2.new(.5,.5) and o.Size==UDim2.fromOffset(16,16) then
   markers[o.Rotation]=o
  end
 end
 local front=Cam.CFrame*V(0,0,-30)
 local side=Cam.CFrame*V(-2.2,-1,-30)
 H.finder(front,side,nil,false)
 for angle,world in {[45]=front,[0]=side} do
  local icon=markers[angle]
  local target=Cam:WorldToScreenPoint(world)
  assert(icon and icon.Visible,"missing destination or evidence marker")
  local errorPx=(icon.AbsolutePosition+icon.AbsoluteSize/2-Vector2.new(target.X,target.Y)).Magnitude
  assert(errorPx<1.6,("waypoint misaligned by %.2f pixels"):format(errorPx))
  projected+=1
 end
 H.finder(nil,nil,nil,false)
end
local function visible(o)
 while o:IsA("GuiObject") do
  if not o.Visible then return false end
  o=o.Parent
 end
 return true
end
local function check(page)
 pages+=1
 for _,factor in factors do
  layer.Scale=factor
  Run.Heartbeat:Wait()
  Run.Heartbeat:Wait()
  if page=="menu" then checkFinder() end
  for _,o in container:GetDescendants() do
   if (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox"))
     and visible(o) and o.Text~="" and o.TextTransparency<.98 then
    checked+=1
    if not o.TextFits then table.insert(failures,("%s @ %.2f clipped %s"):format(page,factor,o.Text)) end
   end
  end
  if visible(H.body) then
   -- One row for the code copy hint. Body text always starts at its top edge.
   local limit=math.huge
   if H.copy.Visible then limit=H.copy.AbsolutePosition.Y-24*factor end
   if H.entry.Visible then limit=H.entry.AbsolutePosition.Y end
   if H.keys.Text~="" then limit=math.min(limit,H.keys.AbsolutePosition.Y) end
   if limit<math.huge then
    adjacent+=1
    local bottom=H.body.AbsolutePosition.Y+H.body.TextBounds.Y
    if bottom>limit+1 then
     table.insert(failures,("%s @ %.2f body bottom %.1f exceeds %.1f"):format(page,factor,bottom,limit))
    end
   end
  end
 end
end
local function checkLower(l)
 assert(l.AbsolutePosition.Y-container.AbsolutePosition.Y>=container.AbsoluteSize.Y*.75,"message above lower quarter")
 assert(l.AbsolutePosition.Y+l.AbsoluteSize.Y<=container.AbsolutePosition.Y+container.AbsoluteSize.Y+1,"message out of screen")
end
local function oneLine(l)
 assert(l.TextBounds.Y<l.TextSize*layer.Scale*1.52,("unexpected wrap in %s"):format(l.Text))
end
local function run()
 if modal=="offline" then press("E") end
 assert(modal=="intro")
 H.motion=false
 check("menu")
 assert(#container:GetDescendants()>150)
 local inkLines=0
 for _,shape in container:GetDescendants() do
  if shape:IsA("Path2D") then
   inkLines+=1
   local width=shape:GetAttribute("InkWidth")
   assert(width and math.abs(math.max(.6,width*layer.Scale)-shape.Thickness)<.02,"pen pressure lost during resize")
   for _,point in shape:GetControlPoints() do
    assert(point.Position.X.Offset==0 and point.Position.Y.Offset==0,"absolute pen position")
   end
  end
 end
 assert(inkLines>=100)
 checkLower(H.notice)
 press("U") check("controls") press("U")
 press("O") check("settings") press("O")
 press("L") check("code") press("E") check("wrong code") press("L")
 -- The new dispatcher text can depend on documents found mid-shift.
 for i=1,21 do
  p=S.fresh(0) p.log=string.rep("D",i-1) p.cash=(i-1)*300
  home() startOrder()
  check("SMS "..i)
  assert(H.phone.Visible and not H.hint.Visible and not H.box.Visible)
  assert(H.sms.Text==S.message(p,i))
  checkLower(H.sms) checkLower(H.clock)
  oneLine(H.clock) oneLine(H.address)
  H.phone.Visible=false
  if S.intercom[i] then
   dial() check("intercom "..i)
   press("E") check("intercom tip "..i) press("M")
  end
  if S.radio[i] then
   driving=true
   press("C") check("receiver "..i)
   tune(S.radio[i].station-frequency) check("station "..i)
   assert(visible(H.spoken) and H.spoken.Text==S.radio[i].message) checkLower(H.spoken)
   tune(1) assert(not visible(H.spoken)) press("C")
   driving=false
  end
  for id,night in {2,4,5} do
   if shift>=night then p.mask+=2^(id-1) end
  end
  if S.message(p,i)~=q[3] then phone() check("updated SMS "..i) H.phone.Visible=false end
  if i==13 then
   p.gear=12
   press("G") check("map") press("G")
   press("P") check("pause") press("J") check("journal") press("J") press("P")
  end
 end
 for i=1,4 do read(i,false) check("paper "..i) end
 p.log=string.rep("D",18) p.shop=true p.cash=5400 p.mask=7 p.battery=32 battery=32
 home() shop() check("shop")
 for _,item in S.goods do inspect(item) check("buy "..item.id) end
 p.cash=0
 for _,item in S.goods do inspect(item) check("insufficient "..item.id) end
 p.upgrade=true p.gear=15 p.battery=100 battery=100
 shop() check("equipped")
 for i=1,6 do inspect(S.goods[i]) check("owned "..i) end
 for _,choice in {"R","B","D"} do
  p.log=string.rep("D",20)..choice p.shop=false p.gear=16 p.cash=1000
  ending() check("ending "..choice)
  press("N") check("restart "..choice) press("M")
 end
 p.gear=0
 ending() press("T") check("ticket after ending")
 for _,z in {-7,3} do
  for i=1,3 do
   open("lost","СЕВЕРСК-17     /     ЧУЖОЙ ЭТАЖ","Смена оборвалась",passage.loss(V(0,0,z),i~=1,i==3),"")
   check(("lost z%d result %d"):format(z,i))
  end
 end
 menu()
end
task.wait(1)
local ok,err=pcall(run)
layer.Scale=original
if not ok then table.insert(failures,tostring(err)) end
report.Value=("%d pages x %d sizes, %d text checks, %d adjacent text checks, %d projected markers\n"):format(pages,#factors,checked,adjacent,projected)
 ..(#failures==0 and "COMPLETE" or "FAILED "..table.concat(failures,"\n"))
