local hex = Color3.fromHex
local t = {
	ink=hex("0D0907"), base=hex("160E0A"), panel=hex("21150F"), wood=hex("352218"),
	gold=hex("B78A46"), bright=hex("F2D18B"), edge=hex("765027"), ivory=hex("FFF2D6"),
	muted=hex("C4AD8D"), red=hex("852F2F"), green=hex("80D6A4"),
	heading=Enum.Font.Garamond, body=Enum.Font.BuilderSansMedium,
	rarity={"Common","Uncommon","Rare","Epic","Legendary","Mythic","Divine"},
	gems={"A8A8A8","54B879","518DD9","A16BE0","EDB84D","D95353","FFF1BC"},
	elements={"All","Fire","Water","Earth","Wind","Lightning","Ice","Light","Darkness","Chaos"},
	hues={"F2D18B","FF8451","61ACF0","ADBC63","7FDEC8","FFDA65","ADEAFF","FFF1BC","BE86EB","EB9ADA"},
	categories={"All","Weapons","Armor","Artifacts","Consumables","Materials","Quest Items"},
	atlas="rbxassetid://123182495343683", map="rbxassetid://119999121243602",
	tile=256, pad=22, open=0.28, close=0.17, hover=1.04, stroke=1, text=17,
}
function t.metrics(size)
	local compact = size.X<1000 or size.Y<620
	local scale = compact and math.max(.55, math.min(math.clamp(size.X/900,0.84,1), (size.Y-72)/314)) or math.min(size.X/1540,size.Y/860,2.4)
	local width = math.floor((compact and size.X-14 or math.min(size.X*.725,scale*1170))/scale)
	local height = math.floor((compact and size.Y-78 or size.Y*.81)/scale)
	return width,math.max(300,height),scale,compact
end
return t