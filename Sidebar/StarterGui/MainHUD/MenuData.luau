-- Presentational snapshots only. Publish from the existing replication layer
-- with set(menu, {rows=..., capacity=..., slots=..., balances=...}).
-- Never treat these snapshots as proof of ownership or permission.
local event=Instance.new("BindableEvent")
local data={Changed=event.Event}
local snapshots={}
function data.set(name,snapshot)
	assert(type(snapshot.rows)=="table","Menu snapshot needs rows")
	snapshots[name]=snapshot
	event:Fire(name)
end
function data.get(name)
	return snapshots[name] or {rows={}}
end
if game:GetService("RunService"):IsStudio() then
	local function update()
		snapshots=script:GetAttribute("Preview") and require(script.Parent.StudioSamples)() or {}
		event:Fire()
	end
	script:GetAttributeChangedSignal("Preview"):Connect(update)
	update()
end
return data