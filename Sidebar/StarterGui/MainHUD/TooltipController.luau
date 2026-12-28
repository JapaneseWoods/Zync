local c = require(game.ReplicatedStorage.UI.UIConfig)
local tween = game:GetService("TweenService")
return function(root)
	local tip = Instance.new("CanvasGroup")
	tip.Name = "Tooltip"
	tip.Size = UDim2.fromOffset(136,44)
	tip.AnchorPoint = Vector2.new(0,0.5)
	tip.BackgroundTransparency = 1
	tip.GroupTransparency = 1
	tip.ZIndex = 10
	tip.Visible = false
	tip.Parent = root
	local shadow = Instance.new("Frame")
	shadow.Position = UDim2.fromOffset(4,6)
	shadow.Size = UDim2.fromOffset(128,36)
	shadow.BackgroundColor3 = Color3.new()
	shadow.BackgroundTransparency = 0.52
	shadow.BorderSizePixel = 0
	shadow.Parent = tip
	local label = Instance.new("TextLabel")
	label.Size = shadow.Size
	label.Position = UDim2.fromOffset(3,3)
	label.BackgroundColor3 = c.Background
	label.TextColor3 = c.Text
	label.Font = c.Font
	label.TextSize = 23
	label.BorderSizePixel = 0
	label.ZIndex = 2
	label.Parent = tip
	local stroke = Instance.new("UIStroke")
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = c.Border
	stroke.Parent = label
	local owner, current
	local version = 0
	return function(button,show,title)
		if not show and owner ~= button then return end
		version += 1
		local ticket = version
		owner = show and button or nil
		if current then current:Cancel() end
		if show then
			tip.Visible = false
			task.delay(c.TooltipDelay,function()
				if version ~= ticket or not root.Parent then return end
				label.Text = title
				tip.Position = UDim2.new(1,10,0,button.Position.Y.Offset+c.ButtonSize/2)
				tip.GroupTransparency = 1
				tip.Visible = true
				current = tween:Create(tip,TweenInfo.new(0.15),{Position=tip.Position+UDim2.fromOffset(5,0),GroupTransparency=0})
				current:Play()
			end)
		elseif tip.Visible then
			current = tween:Create(tip,TweenInfo.new(0.12),{GroupTransparency=1})
			current:Play()
			task.delay(0.13,function() if version == ticket then tip.Visible = false end end)
		end
	end
end