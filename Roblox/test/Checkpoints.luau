-- Pure store fixture. Never enables Studio API access or touches user data.
local Store=require(game.ServerScriptService.Checkpoints:Clone())
local S=require(game.ReplicatedStorage.Story:Clone())
local db={reads=0,writes=0}
function db:GetAsync(key)
 assert(key=="player_124")
 self.reads+=1
 if self.reads<2 or self.readError then error("read interrupted") end
 return self.row
end
function db:UpdateAsync(key,transform)
 self.writes+=1
 if self.writeError then error("write interrupted") end
 local row,ids=transform(self.row)
 if not row then return nil end
 assert(key=="player_124" and ids[1]==124)
 self.row=row
 if self.writes==1 then error("ack lost") end
 return row
end
local function open() return Store.open(124,db,function() end) end
local function deliver(u)
 local i=#u.p.log+1
 assert(u:commit(S.apply(u.p,i,"D",S.orders[i][2],96,80)))
end
local a=open()
local b=open()
assert(a.cloud and b.cloud and db.reads==3)
deliver(a)
assert(a.rev==1 and db.writes==2 and db.row.current.cash==300 and db.row.previous.cash==0)
deliver(b)
assert(not b.cloud and db.row.current==a.p,"competing first write")
local c=open()
deliver(a) deliver(c)
assert(not c.cloud and db.row.rev==2,"stale revision")
db.row.current={log="broken"}
local d=open()
assert(d.recovered and d.p.cash==300)
deliver(d)
assert(d.cloud and not d.recovered and db.row.previous.cash==300 and db.row.current.cash==600)
db.writeError=true
deliver(d)
assert(not d.cloud and d.p.cash==900 and db.row.current.cash==600 and not d.busy)
db.readError=true
local e=open()
assert(not e.cloud and e.p.cash==0)
db.readError=false
db.row.rev="unknown"
local f=open()
assert(not f.cloud and f.p.cash==600)
db.row.previous=false db.row.current={log="D"}
assert(not open().cloud)
db.row=nil
local g=open()
deliver(g)
assert(not g.cloud and g.p.cash==300)
return "OK: retries, lost acknowledgment, UserIds, revision conflicts, backup, read/write failures and corrupt data"
