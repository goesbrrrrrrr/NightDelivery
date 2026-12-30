-- Studio-only timing for complete real-time runs. Delta spans the last
-- render interval. The callback is timed separately, in wall-clock ms.
do
 local metrics=game:GetService("Stats")
 local weeks,areas={},{}
 local original=render
 local function sample(groups,key,delta,cost,cpu,gpu)
  local row=groups[key]
  if not row then
   row={elapsed={},game={},cpu={},gpu={},stalls=0,heavy=0}
   groups[key]=row
  end
  local i=#row.elapsed+1
  row.elapsed[i]=delta*1000
  row.game[i]=cost
  row.cpu[i]=cpu*1000
  row.gpu[i]=gpu*1000
  if delta>.05 then row.stalls+=1 end
  if cost>16.667 then row.heavy+=1 end
 end
 local active=true
 render=function(delta)
  if not active then return original(delta) end
  local phaseName=if scenes.running then "Film" elseif modal then "Menu"
   elseif chase or dread.shock then "Hunt" elseif driving then "Car"
   elseif passage.cab then "Lift" elseif passage.lobby or passage.focus then "Entrance"
   elseif inside then "Landing" else "Street"
  local night=shift
  local start=os.clock()
  original(delta)
  local own=(os.clock()-start)*1000
  local cpu,gpu=metrics.RenderCPUFrameTime,metrics.RenderGPUFrameTime
  sample(areas,phaseName,delta,own,cpu,gpu)
  if night then
   sample(weeks,night,delta,own,cpu,gpu)
   local row=weeks[night]
   if not row.count and not scenes.running and not modal and not busy and not driving and not inside and not passage.active() then
    -- First exterior frame after each shift's introductory scene.
    row.count=metrics.InstanceCount
    row.mem=metrics:GetTotalMemoryUsageMb()
   end
  end
 end
 -- BIND RENDER
 local function pair(values)
  table.sort(values)
  return ("%.2f/%.2f"):format(values[math.ceil(#values*.5)],values[math.ceil(#values*.95)])
 end
 local function stats(name,row)
  if not row then return end
  local memory=row.count and (" inst=%d RAM=%.1f"):format(row.count,row.mem) or ""
  record(("%s frames=%d frame=%s lua=%s cpu=%s gpu=%s >50ms=%d lua>16.67ms=%d%s")
   :format(name,#row.elapsed,pair(row.elapsed),pair(row.game),pair(row.cpu),pair(row.gpu),row.stalls,row.heavy,memory))
 end
 samples.finishIntervals=function()
  active=false
  record(("Studio median/p95 ms. Actor %s. Courier %s. Frame interval, game render callback, renderer CPU/GPU. RAM in MB.")
   :format(town.Visitor:GetAttribute("Detail"),town.Courier:GetAttribute("Detail")))
  for night=1,7 do stats("Night"..night,weeks[night]) end
  for _,area in {"Menu","Film","Street","Car","Entrance","Lift","Landing","Hunt"} do stats(area,areas[area]) end
 end
end
