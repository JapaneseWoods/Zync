local Players = game:GetService("Players")
local config = require(script.Parent.AdminConfig)
local service = {}
local requests = {}

function service.isAdmin(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then return false end
	if type(config.Usernames) ~= "table" then return false end
	local username = string.lower(player.Name)
	for _, name in ipairs(config.Usernames) do
		if type(name) == "string" and string.lower(name) == username then return true end
	end
	return false
end

Players.PlayerRemoving:Connect(function(player)
	requests[player] = nil
end)

-- Keep all future handlers behind this check and validate each argument before use.
function service.request(player, action, ...)
	local now = os.clock()
	local bucket = requests[player]
	if not bucket or now - bucket.start >= 1 then
		bucket = {start = now, count = 0}
		requests[player] = bucket
	end
	bucket.count += 1
	if bucket.count > 6 or not service.isAdmin(player) or select("#", ...) ~= 0 then return false end
	if action == "Visible" then return true end
	if action ~= "Open" then return false end
	local gui = player:FindFirstChildOfClass("PlayerGui")
	if not gui then return false end
	if not gui:FindFirstChild("DivineAdmin") then
		local panel = game.ServerStorage.AdminPanelTemplate:Clone()
		panel.Name = "DivineAdmin"
		panel.Parent = gui
	end
	return true
end

return service