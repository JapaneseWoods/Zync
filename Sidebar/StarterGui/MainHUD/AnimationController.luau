local tween = game:GetService("TweenService")
local c = require(game.ReplicatedStorage.UI.UIConfig)
local center = UDim2.fromScale(0.5,0.5)

return function(button, id)
	local art = Instance.new("ImageLabel")
	art.Name = "Art"
	art.BackgroundTransparency = 1
	art.AnchorPoint = Vector2.new(0.5,0.5)
	art.Position = center
	art.Size = UDim2.fromScale(1,1)
	art.ScaleType = Enum.ScaleType.Fit
	art.Image = id
	art.ZIndex = 3
	art.Parent = button
	local glow = art:Clone()
	glow.Name = "Glow"
	glow.ImageColor3 = c.Highlight
	glow.ImageTransparency = 1
	glow.ZIndex = 2
	glow.Parent = button
	local running = {}
	local state = {hover=false, focus=false, down=false, active=false}
	local version = 0

	local function animate(duration, scale, lit, over)
		for _,t in running do t:Cancel() end
		table.clear(running)
		local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		local function play(obj, props)
			local t = tween:Create(obj,info,props)
			table.insert(running,t)
			t:Play()
		end
		local pos = center + UDim2.fromOffset(over and 3 or 0,0)
		local light = state.down and 0.83 or (lit and 1.09 or 1)
		play(art,{Position=pos,Size=UDim2.fromScale(scale,scale),ImageColor3=Color3.new(light,light,light)})
		play(glow,{Position=pos,Size=UDim2.fromScale(scale+0.052,scale+0.052),
			ImageTransparency=lit and 1-c.GlowIntensity or 1})
	end
	local function settle(duration)
		local over = state.hover or state.focus
		local scale = state.down and c.PressScale or over and c.HoverScale or state.active and c.ActiveScale or 1
		animate(duration,scale,over or state.active,over)
	end
	return function(key,value)
		if state[key] == value then return end
		state[key] = value
		version += 1
		local ticket = version
		if key == "down" and not value then
			local over = state.hover or state.focus
			animate(c.ReleaseDuration*0.45,1.03,over or state.active,over)
			task.delay(c.ReleaseDuration*0.45,function()
				if version == ticket and button.Parent then settle(c.ReleaseDuration*0.55) end
			end)
		else
			settle(state.down and c.ClickDuration or value and c.HoverDuration or c.ExitDuration)
		end
	end
end