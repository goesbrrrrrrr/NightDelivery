local Players=game:GetService("Players")
Players.CharacterAutoLoads=false
local RS=game:GetService("ReplicatedStorage")
local S=require(RS.Story)
local Checkpoints=require(script.Parent.Checkpoints)
local db
if not game:GetService("RunService"):IsStudio() and game.GameId>0 then
 local ok,store=pcall(function()
  return game:GetService("DataStoreService"):GetDataStore("NightDelivery_v1")
 end)
 if ok then db=store end
end

local sessions={}
local closing=false
local function init(player)
 if sessions[player] or closing then return end
 local slot={}
 sessions[player]=slot
 slot.data=Checkpoints.open(player.UserId,db)
end
Players.PlayerAdded:Connect(init)
for _,player in Players:GetPlayers() do task.spawn(init,player) end
RS.Dispatch.OnServerInvoke=function(player,action,index,arg,fuel,battery)
 local slot=sessions[player]
 local u=slot and slot.data
 if not u or u.busy or closing or player.Presence~=Enum.PlayerPresence.Connected then return nil end
 if action=="load" then return u.p,u.cloud,u.recovered end
 if type(action)~="string" or #action>10 then return nil end
 local q
 if action=="restore" and not u.cloud then
  q=S.decode(arg)
 else
  q=S.apply(u.p,index,action,arg,fuel,battery)
 end
 if not q or not u:commit(q) then return nil end
 return u.p,u.cloud,u.recovered
end

-- Don't remove a pending writer from the shutdown wait set on disconnect.
Players.PlayerRemoving:Connect(function(player)
 local slot=sessions[player]
 if not slot then return end
 while slot.data and slot.data.busy do task.wait(.1) end
 sessions[player]=nil
end)
game:BindToClose(function()
 closing=true
 local deadline=os.clock()+25
 repeat
  local pending=false
  for _,slot in sessions do
   if slot.data and slot.data.busy then pending=true break end
  end
  if not pending then break end
  task.wait(.1)
 until os.clock()>=deadline
end)
