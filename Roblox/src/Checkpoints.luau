-- One owner per live server session. A stale session must never overwrite a
-- different revision. Studio tests inject a plain table in place of a data store.
local Story=require(game:GetService("ReplicatedStorage").Story)
local Http=game:GetService("HttpService")
local Checkpoints={}
Checkpoints.__index=Checkpoints

local function retry(f,waitFor)
 for attempt=1,3 do
  local ok,value=pcall(f)
  if ok then return true,value end
  if attempt<3 then waitFor(attempt*.45) end
 end
 return false
end

function Checkpoints.open(userId,store,waitFor)
 local self=setmetatable({
  id=userId,key="player_"..userId,p=Story.fresh(),store=store,waitFor=waitFor or task.wait,
  cloud=false,recovered=false,busy=false,
 },Checkpoints)
 if not store then return self end
 local ok,row=retry(function() return store:GetAsync(self.key) end,self.waitFor)
 if not ok then return self end
 if row==nil then
  self.cloud=true
 elseif type(row)=="table" then
  if Story.valid(row.current) then self.p=row.current
  elseif Story.valid(row.previous) then self.p=row.previous self.recovered=true
  else return self end
  -- Keep readable progress even if its revision is corrupt. Never write over it.
  local revision=row.rev
  if revision~=nil and (type(revision)~="number" or revision<0 or revision%1~=0 or revision>2^52) then return self end
  self.rev=revision
  self.existing=true
  self.cloud=true
 end
 return self
end

function Checkpoints:commit(nextState)
 if self.busy or not Story.valid(nextState) then return false end
 local previous=self.p
 self.recovered=false
 self.p=nextState
 if not self.cloud then return true end
 self.busy=true
 local record={current=nextState,previous=previous,rev=(self.rev or 0)+1,writeId=Http:GenerateGUID(false)}
 local ok,result=retry(function()
  return self.store:UpdateAsync(self.key,function(row)
   if row~=nil then
    if type(row)~="table" then return nil end
    -- A write can succeed before the transport reports an error. Repeating
    -- that request must not increment the revision twice.
    if row.writeId==record.writeId then return row,{self.id} end
    if not self.existing or row.rev~=self.rev then return nil end
   elseif self.existing then return nil end
   return record,{self.id}
  end)
 end,self.waitFor)
 if ok and result and result.writeId==record.writeId then
  self.rev=result.rev self.existing=true
 else
  self.cloud=false
 end
 self.busy=false
 return true
end
return Checkpoints
