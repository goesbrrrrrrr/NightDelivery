-- Local pen drawings. The silhouettes, letterforms and menu marks live in the
-- place and scale with the HUD, without web fonts or uploaded image assets.
local Ink={}
local rgb=Color3.fromHex
local scale=1
local host
function Ink.resize(factor,layer)
 host=layer
 if scale==factor then return end
 scale=factor
 -- Store each width on its own stroke. A weak table of Instance wrappers
 -- loses pens during loading, before Studio delivers its real viewport.
 for _,pen in host:GetDescendants() do
  if pen:IsA("Path2D") then
   local w=pen:GetAttribute("InkWidth")
   if w then pen.Thickness=math.max(.6,w*scale) end
  end
 end
end
local function path(parent,pts,color,width,x,y,sx,sy,depth)
 -- Path2D ignores UIScale for pixel offsets. Relative positions are resolved
 -- against the actual parent rectangle even on an ultrawide or a small screen.
 local w,h=parent.Size.X.Offset,parent.Size.Y.Offset
 local points=table.create(#pts/2)
 for i=1,#pts,2 do
  points[#points+1]=Path2DControlPoint.new(UDim2.fromScale(((x or 0)+pts[i]*(sx or 1))/w,((y or 0)+pts[i+1]*(sy or sx or 1))/h))
 end
 local pen=Instance.new("Path2D")
 pen.Name="Ink" pen.Color3=rgb(color)
 local localScale=host and parent:IsDescendantOf(host) and scale or 1
 pen:SetAttribute("InkWidth",width or 1)
 pen.Thickness=math.max(.6,(width or 1)*localScale)
 pen.ZIndex=depth or 0 pen.Parent=parent
 pen:SetControlPoints(points)
 return pen
end
Ink.line=path

function Ink.rule(parent,x,y,len,color,weight)
 path(parent,{0,0,.24,-1.3,.57,-.7,.76,-1,1,.3},color,weight or 1,x,y,len,1)
 path(parent,{.07,1.9,.26,.1,.47,.3,.92,1.2},color,1,x,y,len,1)
end

function Ink.circle(parent,x,y,r,color)
 path(parent,{.41,-.92,-.13,-1,-.68,-.72,-.99,-.21,-.96,.29,-.71,.76,-.28,.94,.24,1,.74,.72,1.03,.22,.93,-.33,.68,-.81,.12,-.98,-.28,-.89},color,1.7,x,y,r)
 path(parent,{-.92,.21,-.93,-.31,-.62,-.91,-.21,-1.11,.26,-1.06,.82,-.66},color,.85,x,y,r)
end

function Ink.parcel(parent,x,y,r,color)
 path(parent,{2,9,16,2,31,9,30,25,17,33,3,26,2,8,17,16,31,9},color,2.1,x,y,r)
 path(parent,{17,16,16,34,17,29},color,1.55,x,y,r)
 path(parent,{9,6,24,13,23,20,25,17},color,2.2,x,y,r)
 path(parent,{5,20,12,23,5,21,10,25},color,1,x,y,r)
end

function Ink.stroke(parent,x,y,width,color,h)
 path(parent,{0,.2,9,.12,26,.1,74,.03,91,.08,98,.01},color,h*.7,x,y,width/100,h)
 path(parent,{2,.4,14,.32,58,.21,94,.22},color,h*.32,x,y,width/100,h)
 path(parent,{-1,-.25,36,-.24,78,-.21,101,-.33},color,h*.11,x,y,width/100,h)
 path(parent,{1,.57,28,.48,66,.43,89,.54},color,h*.084,x,y,width/100,h)
 path(parent,{1,-.42,35,-.3,76,-.44,90,-.45},color,1.5,x,y,width/100,h)
 path(parent,{8,.62,16,.47,48,.65,93,.5},color,.95,x,y,width/100,h)
end

-- Original rough capitals. Each stroke is retraced at a different pressure.
local letters={
 ["Н"]={{8,3,5,51,3,95},{42,-1,39,62,38,98},{4,51,22,47,43,48}},
 ["О"]={{28,3,12,8,6,33,5,71,10,91,21,97,35,90,43,67,44,28,40,9,32,3,21,5}},
 ["Ч"]={{6,4,4,30,6,48,17,54,38,49},{42,1,39,43,38,98}},
 ["А"]={{0,98,22,5,27,0,33,39,43,99},{11,62,40,57}},
 ["Я"]={{44,2,40,52,40,96},{42,4,16,9,6,19,6,36,13,47,35,51,40,51},{27,48,7,88,2,98}},
 ["Д"]={{7,90,14,66,21,7,40,2,39,41,38,90},{-2,106,-3,92,16,89,48,90,49,107}},
 ["С"]={{44,13,37,5,25,4,12,15,4,43,4,75,10,93,26,95,40,81}},
 ["Т"]={{0,9,23,6,47,6},{26,6,20,91,21,99}},
 ["В"]={{7,4,4,52,3,96},{8,8,27,3,38,8,42,22,37,37,19,49,35,50,43,66,41,84,31,93,7,96}},
 ["К"]={{7,0,6,39,3,97},{44,2,24,31,8,50,24,66,43,98}},
}
local function word(parent,chars,x,y,sx,sy,color,seed)
 local gen=Random.new(seed)
 for i,c in chars do
  local h=gen:NextNumber(.92,1.04)*sy
  local offset=y+gen:NextNumber(-2,3)-i*1.52
  for _,stroke in letters[c] do
   local arr={}
   for k=1,#stroke,2 do
    local u,v=stroke[k],stroke[k+1]
    if k>1 then
     local a,b=stroke[k-2],stroke[k-1]
     local n=math.floor(math.max(math.abs(u-a),math.abs(v-b))/16)
     for j=1,n do
      local t=j/(n+1)
      table.insert(arr,a+(u-a)*t+gen:NextNumber(-.89,.89))
      table.insert(arr,b+(v-b)*t+gen:NextNumber(-.68,.68))
     end
    end
    table.insert(arr,u) table.insert(arr,v)
   end
   local thickness=gen:NextNumber(5.2,8.2)
   path(parent,arr,color,thickness,x,offset,sx,h)
   path(parent,stroke,color,1.02,x+thickness*.64,offset+1.6,sx,h)
   path(parent,stroke,color,1.45,x-2.85,offset+2.7,sx,h*1.03)
   local a,b=arr[1],arr[2]
   path(parent,{a+2,b-6,a-1,b+3,arr[3],arr[4]},color,1.2,x,offset,sx,h)
  end
  -- Cracks and dry marks are kept away from the letter counters.
  for j=1,7 do
   local u,v=gen:NextNumber(-3,47),gen:NextNumber(0,89)
   path(parent,{u,v,u+gen:NextNumber(-2.2,2.2),v+gen:NextNumber(1,11)},"181819",gen:NextNumber(.6,1.5),x,offset,sx,h)
  end
  x+=sx*gen:NextNumber(54.5,59)
 end
end
function Ink.title(parent)
 local ivory="E8E1CC"
 local vermilion="CF4935"
 word(parent,{"Н","О","Ч","Н","А","Я"},9,46,1.02,.86,ivory,97)
 word(parent,{"Д","О","С","Т","А","В","К","А"},5,145,1.022,.92,vermilion,49)
 path(parent,{2,246,64,240,172,236,362,231,476,226,229,231,71,242},vermilion,2.7)
 path(parent,{25,249,193,234,292,235,447,230},vermilion,1.2)
 path(parent,{285,223,285,234,282,260,282,253},vermilion,1.2)
 path(parent,{288,230,286,242},vermilion,.8)
 -- A suspended parcel on the end of a power line.
 local muted="827A68"
 path(parent,{347,53,372,59,402,62,432,60,459,53,484,43},muted,1.3)
 path(parent,{351,44,381,53,419,53,462,44,481,35},muted,.9)
 path(parent,{415,62,416,84,413,91},muted,1.5)
 Ink.parcel(parent,396,87,1.03,ivory)
 path(parent,{385,92,382,107,384,117,388,122},muted,1.2)
 path(parent,{433,86,436,108,433,120},muted,1.2)
end

function Ink.page(parent,w,h,paper)
 local line=paper and "8E8067" or "423E37"
 local edge=paper and "BCAC88" or "151514"
 local dry=paper and "D9CBA9" or "211F1B"
 -- Uneven edges and double-printed rules on the dispatcher's counterfoils.
 for _,y in {2,h-2} do
  path(parent,{-3,1,44,-2,119,1,206,-3,w-129,0,w-53,-4,w,1},edge,8,0,y)
  path(parent,{5,0,36,1,94,-3,w*.66,-1,w-39,2,w,0},dry,2,0,y)
 end
 for _,x in {2,w-2} do
  path(parent,{0,0,-3,46,1,112,-4,h*.58,1,h-76,-2,h},edge,8,x)
  path(parent,{-3,24,1,59,0,101,-1,h*.67,-4,h-61,-1,h-9},dry,1.5,x)
 end
 for k=1,13 do
  local u=math.sin(11*k+2)*3
  local y=34+k*(h-62)/14
  path(parent,{13,y+u,20+u,y+1,19,y+1.5},line,2)
 end
 path(parent,{28,9,28.5,h*.42,27,h-7},line,1)
 path(parent,{w-13,12,w-32,14,w-13,13,w-15,37},line,1.2)
end

local icons={
 {{7,5,7,28,24,28,24,5,7,5,12,5,12,1,20,1,20,5},{11,13,20,13},{16,9,16,17},{11,23,20,23}},
 {{15,5,8,6,4,11,3,18,6,24,12,26,16,25,15,5},{19,9,29,5},{19,15,30,13},{19,21,29,22}},
 {{16,2,5,6,2,16,6,26,16,29,27,24,30,14,25,5,16,2},{16,11,11,15,16,21,21,16,16,11},{21,5,25,10,25,20,21,25}},
 {{2,11,15,4,29,10,28,25,15,30,3,23,2,11,16,17,29,10},{15,18,15,30},{8,8,21,14,21,19}},
 {{8,22,3,13,5,5,15,2,22,8,23,15,17,22,8,22},{19,20,28,29,30,26,22,17},{8,11,12,8,17,12,13,15,8,11}},
 {{6,12,9,28,23,28,25,11,6,12},{24,13,29,15,29,20,24,23},{12,8,10,5,13,2},{19,7,21,4,19,1}},
 {{2,8,30,5,29,13,26,16,29,18,29,24,3,27,2,21,5,18,2,15,2,8},{20,8,21,12},{21,15,21,18},{22,20,22,24},{8,14,16,13},{9,19,14,18}},
}
function Ink.item(parent,id,x,y,color)
 for _,pts in icons[id] do path(parent,pts,color,1.7,x,y,1,1,1) end
end

return Ink
