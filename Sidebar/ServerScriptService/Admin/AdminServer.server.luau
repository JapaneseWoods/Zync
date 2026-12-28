local service = require(script.Parent.AdminService)
local remote = Instance.new("RemoteFunction")
remote.Name = "AdminRequest"
remote.OnServerInvoke = service.request
remote.Parent = game.ReplicatedStorage.UI