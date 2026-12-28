local gui = script.Parent
local ui = game.ReplicatedStorage:WaitForChild("UI")
local c = require(ui:WaitForChild("UIConfig"))
local animate = require(gui.AnimationController)
local sounds = require(gui.SoundController)
local menus = require(gui.MenuController)
local input = game:GetService("UserInputService")
local root = gui.NavigationContainer
local tooltip = require(gui.TooltipController)(root)
local buttons, animators = {}, {}
local admin = false

local function layout()
	local size = gui.AbsoluteSize
	if math.min(size.X,size.Y) < 1 then return end
	local w,h,scale,y = c.layout(size,admin,input.TouchEnabled)
	root.Size = UDim2.fromOffset(w,h)
	root.Position = UDim2.fromOffset(math.round(c.LeftMargin*scale),math.round(y))
	root.UIScale.Scale = scale
end

local held, connections = {}, {}
local function listen(signal,handler)
	table.insert(connections,signal:Connect(handler))
end
listen(input.InputEnded,function(event)
	local update = held[event]
	if update then
		held[event] = nil
		update("down",false)
	end
end)
listen(input.WindowFocusReleased,function()
	table.clear(held)
	for _,update in animators do
		update("down",false)
		update("hover",false)
	end
	for _,b in buttons do tooltip(b,false) end
end)
gui.Destroying:Connect(function()
	for _,connection in connections do connection:Disconnect() end
	menus.close()
end)

local function add(index)
	local name = c.Labels[index]
	local button = Instance.new("ImageButton")
	button.Name = name.."Button"
	button.BackgroundTransparency = 1
	button.Image = ""
	button.AutoButtonColor = false
	button.Selectable = true
	button.SelectionOrder = index
	local dx,dy = c.ButtonSize+c.HorizontalSpacing,c.ButtonSize+c.VerticalSpacing
	button.Size = UDim2.fromOffset(c.ButtonSize,c.ButtonSize)
	button.Position = UDim2.fromOffset((index==5 and not admin and 0.5 or (index-1)%2)*dx,math.floor((index-1)/2)*dy)
	button.Parent = root
	buttons[index] = button
	local update = animate(button,c[name.."IconId"])
	animators[name] = update
	local focus = false
	local function highlight(key,value)
		if key == "focus" then focus=value end
		update(key,value)
		tooltip(button,(key == "hover" and value) or focus,index==6 and "Admin Panel" or name)
		if value then sounds.play("Hover",name) end
	end
	button.MouseEnter:Connect(function()
		if input.PreferredInput == Enum.PreferredInput.KeyboardAndMouse then highlight("hover",true) end
	end)
	button.MouseLeave:Connect(function() highlight("hover",false) end)
	button.SelectionGained:Connect(function() highlight("focus",true) end)
	button.SelectionLost:Connect(function() highlight("focus",false) update("down",false) end)
	button.InputBegan:Connect(function(event)
		local kind = event.UserInputType
		if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
			held[event] = update
			update("down",true)
		end
	end)
	button.Activated:Connect(function()
		update("down",false)
		sounds.play("Click",name)
		menus.toggle(name)
	end)
end

for i=1,5 do add(i) end
for i=1,3,2 do
	buttons[i].NextSelectionRight = buttons[i+1]
	buttons[i+1].NextSelectionLeft = buttons[i]
end
for i=1,2 do
	buttons[i].NextSelectionDown = buttons[i+2]
	buttons[i+2].NextSelectionUp = buttons[i]
end
local selected = game:GetService("GuiService")
local function pad(down)
	for i,button in buttons do
		if selected.SelectedObject == button then animators[c.Labels[i]]("down",down) end
	end
end
gui.Controls.Press.Pressed:Connect(function() pad(true) end)
gui.Controls.Press.Released:Connect(function() pad(false) end)
gui.Controls.Dismiss.Pressed:Connect(menus.close)
listen(selected.MenuOpened,menus.close)
listen(menus.Changed,function(active)
	for name,update in animators do update("active",name==active) end
end)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
admin = menus.canShowAdmin()
buttons[3].NextSelectionDown = buttons[5]
buttons[4].NextSelectionDown = buttons[5]
buttons[5].NextSelectionUp = buttons[3]
if admin then
	buttons[5].Position = UDim2.fromOffset(0,2*(c.ButtonSize+c.VerticalSpacing))
	add(6)
	buttons[4].NextSelectionDown = buttons[6]
	buttons[6].NextSelectionUp = buttons[4]
	buttons[5].NextSelectionRight = buttons[6]
	buttons[6].NextSelectionLeft = buttons[5]
end