-- Separate Studio fixture for checking the scene selector visually.
local preview=Instance.new("StringValue") preview.Name="Preview" preview.Parent=workspace
local report=Instance.new("StringValue") report.Name="Journey" report.Parent=workspace
local function pose(command)
 if command=="home" then rehearsal.home() return end
 if tonumber(command) then rehearsal.choose(tonumber(command)) return end
 press(command)
end
preview.Changed:Connect(function(value)
 local ok,err=pcall(pose,value)
 report.Value=ok and "READY "..value or "FAILED "..tostring(err)
end)
preview.Value="initial"
