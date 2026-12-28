local config = {
	QuestsIconId = "rbxassetid://113857248784016",
	InventoryIconId = "rbxassetid://100388308031587",
	MasteryIconId = "rbxassetid://99012799509349",
	SpellsIconId = "rbxassetid://98566115394968",
	AdminIconId = "rbxassetid://129314081482085",
	ShopIconId = "rbxassetid://113471165322836",
	ButtonSize = 110,
	HorizontalSpacing = 10,
	VerticalSpacing = 10,
	LeftMargin = 26,
	MinimumUIScale = 0.63,
	MaximumUIScale = 2,
	HoverScale = 1.08,
	PressScale = 0.93,
	ActiveScale = 1.04,
	HoverDuration = 0.15,
	ExitDuration = 0.18,
	ClickDuration = 0.07,
	ReleaseDuration = 0.15,
	TooltipDelay = 0.3,
	GlowIntensity = 0.23,
	Background = Color3.fromHex("160E0A"),
	Border = Color3.fromHex("A77B42"),
	Text = Color3.fromHex("F5E9D1"),
	Highlight = Color3.fromHex("E5BE78"),
	Font = Enum.Font.Garamond,
	Labels = {"Inventory", "Spells", "Quests", "Mastery", "Shop", "Admin"},
}

function config.layout(size, admin, touch)
	local w = 2 * config.ButtonSize + config.HorizontalSpacing
	local rows = 3
	local h = rows * config.ButtonSize + (rows-1) * config.VerticalSpacing
	local scale = math.clamp(math.min(size.X/1920, size.Y/1080), config.MinimumUIScale, config.MaximumUIScale)
	if touch then scale = math.max(scale, 0.68) end
	scale = math.min(scale, size.X/(w+config.LeftMargin+158), size.Y/(h+18))
	local y = size.Y/2
	-- Keep the lower left free for the thumbstick on compact landscape displays.
	if touch and size.X > size.Y then
		scale = math.min(scale, math.max(0.25,(size.Y-120)/h))
		y = size.Y/2
	end
	return w,h,scale,y
end

return config