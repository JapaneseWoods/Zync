local menus = {}
local gui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
local ui = game.ReplicatedStorage.UI
local active, window, wanted
local revision = 0
local changed = Instance.new("BindableEvent")
menus.Changed = changed.Event

local function allowed(action)
	local remote = ui:WaitForChild("AdminRequest",10)
	if not remote then return false end
	local ok, result = pcall(remote.InvokeServer, remote, action)
	return ok and result == true
end

function menus.canShowAdmin()
	return allowed("Visible")
end

local hud=script.Parent
local U=require(hud.FantasyUI)
local T=U.theme
local data=require(hud.MenuData)
local px=UDim2.fromOffset
local nav=hud.NavigationContainer
local overlay=U.box(hud,0,0,0,0,T.ink,"TextButton")
overlay.Name="Backdrop"
overlay.Text="" overlay.AutoButtonColor=false overlay.Active=true
overlay.Size=UDim2.fromScale(1,1) overlay.Visible=false overlay.BackgroundTransparency=1
local input=game:GetService("UserInputService")
local focusConnection=input.TextBoxFocused:Connect(function(box)
	hud.TextGuard.Enabled=box:IsDescendantOf(hud)
end)
local blurConnection=input.TextBoxFocusReleased:Connect(function() hud.TextGuard.Enabled=false end)

local function draw(name,view,previous)
	local w,h,s,compact=T.metrics(hud.AbsoluteSize)
	local margin=compact and 12 or T.pad
	local header=compact and 51 or 76
	local x=compact and .5 or .56
	local y=compact and .5+24/hud.AbsoluteSize.Y or .5
	nav.Visible=not compact
	local shell=U.box(hud,0,0,w,h,nil,"CanvasGroup")
	shell:SetAttribute("DivineMenu",true)
	shell.Name=name.."Menu" shell.ZIndex=4 shell.AnchorPoint=Vector2.new(.5,.5)
	shell.Position=UDim2.new(x,0,y,16) shell.GroupTransparency=1
	local scale=U.new("UIScale",shell,{Scale=s*.94})
	local page=U.box(shell,3,3,w-6,h-6,T.base)
	U.shade(page,T.wood,T.ink,65)
	U.map(page,0,0,w-6,h-6,.085)
	U.trim(page,w-6,h-6)
	local crest=header-16
	U.art(shell,require(ui.UIConfig)[name.."IconId"],margin,9,crest,crest)
	U.text(shell,name=="Admin" and "ADMIN PANEL" or name:upper(),margin+crest+10,4,w-2*margin-crest-58,header-6,compact and 24 or 37,T.bright,nil,true)
	local close=U.button(shell,"×",w-margin-42,math.floor((header-40)/2),40,40,menus.close,false,30)
	close.Name="Close" close.BackgroundColor3=T.red
	U.box(shell,margin,header,w-2*margin,1,T.gold)
	U.diamond(shell,w/2,header,9,T.bright)
	local content=U.box(shell,margin,header+10,w-margin*2,h-header-10-margin)
	local snapshot=data.get(name)
	local badge=snapshot.preview and "STUDIO PREVIEW" or ""
	if snapshot.capacity then badge..="    "..#snapshot.rows.." / "..snapshot.capacity end
	if snapshot.balances then badge..="    "..snapshot.balances end
	if w>560 then U.text(shell,badge,w-385,0,300,header,15,T.muted,"Right")
	elseif snapshot.preview then U.text(shell,"PREVIEW",w-134,0,72,header,13,T.muted,"Right") end
	local context={root=content,w=w-margin*2,h=h-header-10-margin,small=compact,scale=s,data=snapshot,
		connections={},state=previous or {},shell=shell}
	function context:listen(signal,fn)
		table.insert(self.connections,signal:Connect(fn))
	end
	function context:dispose()
		for _,c in self.connections do c:Disconnect() end
		table.clear(self.connections)
	end
	local function render()
		if not shell.Parent then return end
		context:dispose()
		content:ClearAllChildren()
		context.data=data.get(name)
		if context.data.error or context.data.loading then
			U.empty(content,context.w,context.h,context.data.error or "Loading…")
		else
			local ok,err=pcall(view,context)
			if not ok then
				warn(name,err)
				content:ClearAllChildren()
				U.empty(content,context.w,context.h,"Unable to load this page.")
			end
		end
	end
	function context:refresh(tab)
		if tab then
			local old=self.root:FindFirstChild("Body")
			if old then
				U.tween(old,{Position=old.Position-UDim2.fromOffset(10,0),GroupTransparency=1},.09)
				self.transition=(self.transition or 0)+1
				local id=self.transition
				task.delay(.095,function()
					if shell.Parent and self.transition==id then render() end
				end)
				return
			end
		end
		render()
	end
	render()
	context.view=view
	context.scaleObject=scale
	U.tween(shell,{Position=UDim2.fromScale(x,y),GroupTransparency=0},T.open)
	U.tween(scale,{Scale=s},T.open)
	U.tween(page.UIStroke,{Color=T.bright},T.open).Completed:Once(function()
		if page.Parent then U.tween(page.UIStroke,{Color=T.gold},.35) end
	end)
	return context
end

local ending=0
local function transition(name)
	revision+=1
	local ticket=revision
	wanted=name
	if window then
		local old=window
		window=nil active=nil
		old.transition=-1
		old:dispose()
		ending=os.clock()+T.close
		old.shell.Interactable=false
		hud.TextGuard.Enabled=false
		changed:Fire(nil)
		U.tween(old.scaleObject,{Scale=old.scale*.96},T.close)
		U.tween(old.shell,{GroupTransparency=1},T.close)
		task.delay(T.close,function() old.shell:Destroy() end)
	end
	if not name then
		U.tween(overlay,{BackgroundTransparency=1},T.close)
		task.delay(T.close,function()
			if ticket==revision then overlay.Visible=false nav.Visible=true end
		end)
		return
	end
	overlay.Visible=true
	U.tween(overlay,{BackgroundTransparency=.42},T.open)
	local view
	if name=="Admin" then
		local container=allowed("Open") and gui:WaitForChild("DivineAdmin",4)
		view=container and container:WaitForChild("AdminView",4)
	else
		view=hud:FindFirstChild(name.."View")
	end
	if ending>os.clock() then task.wait(ending-os.clock()) end
	if ticket~=revision then return end
	if not view then menus.close() return end
	for _,child in hud:GetChildren() do
		if child:IsA("CanvasGroup") and child:GetAttribute("DivineMenu") then child:Destroy() end
	end
	local ok,component=pcall(require,view)
	if ticket~=revision then return end
	if not ok then warn(component) menus.close() return end
	active=name
	window=draw(name,component)
	changed:Fire(name)
end
function menus.close() transition(nil) end
function menus.toggle(name) if wanted==name then menus.close() else transition(name) end end
function menus.GetActiveMenu() return active end
function menus.IsOpen(name) return active==name end
function menus.Open(name) if name~=wanted then transition(name) end end

local subscription=data.Changed:Connect(function(name)
	if window and (not name or active==name) then
		local view=window.view
		local state=window.state
		state.current=nil state.index=nil state.selected=nil
		if active=="Shop" then state.tab=nil end
		window:dispose() window.shell:Destroy()
		window=draw(active,view,state)
	end
end)
local resize=0
hud:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	resize+=1
	local last=resize
	task.delay(.12,function()
		if resize==last and window and hud.AbsoluteSize.Y>0 then
			local view=window.view
			window:dispose() window.shell:Destroy()
			window=draw(active,view,window.state)
		end
	end)
end)
hud.Destroying:Connect(function()
	revision+=1
	subscription:Disconnect()
	focusConnection:Disconnect()
	blurConnection:Disconnect()
	if window then window:dispose() end
end)
return menus