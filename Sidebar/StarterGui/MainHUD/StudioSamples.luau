-- Set MainHUD.MenuData.Preview in Studio to inspect the isolated UI fixtures.
return function()
	assert(game:GetService("RunService"):IsStudio())
	local t=require(game.ReplicatedStorage.UI.UITheme)
	local d={}
	for _,name in {"Inventory","Spells","Mastery","Quests","Shop"} do d[name]={rows={},preview=true} end
	local names={"Longsword","Greathelm","Crown","Elixir","Shard","Key","Codex","Wings"}
	local titles={"Dawn","Eclipse","Oracle","Warden","Aether","Storm","Hollow","Ember"}
	d.Inventory.capacity=96
	for i=1,56 do
		local j=(i-1)%8+1
		local category=t.categories[({2,3,4,5,6,7,4,4})[j]]
		table.insert(d.Inventory.rows,{name=titles[math.ceil(i/8)].." "..names[j],category=category,
			art=j,qty=j>=4 and i%15+1 or 1,rarity=8-math.ceil(i/8),acquired=57-i,
			description="A relic of the first pilgrims, etched with the seal of the eastern spire.",
			stats="Requires level "..(i%12+1),equipped=i==1,favorite=i%5==2})
	end
	local spells={"Cinderfall","Tidal Surge","Stone Ward","Zephyr","Skybreaker","Frost Veil","Dawnstar","Nightfall","Rift"}
	for i=1,27 do
		local j=(i-1)%9+1
		local s={name=spells[j]..({""," II"," III"})[math.ceil(i/9)],art=math.min(8+j,16),element=t.elements[j+1],
			rarity=i%7+1,level=2+i%8,mana=10+i,cooldown=2+j,locked=i%6==0,equipped=i<=3,
			description="Trace a sigil in the air to channel the power of "..t.elements[j+1]..".",
			effect="Power  "..(i*5).."    •    Range  18 studs",nextBonus="Next rank   +2 power",requirement="Reach rank 12"}
		table.insert(d.Spells.rows,s)
	end
	d.Spells.slots={{key="1",spell=1},{key="2",spell=2},{key="3",spell=3},{key="4"},{key="5"}}
	local locations={"Pilgrim's Gate","Amber Vale","Ivory Keep","Sunken Shrine","High Pass","Black Crag","Starfall","Old Watch","Thornwood","First Light","Moonlit Road","Ash Coast"}
	local coords={{280,365},{555,240},{820,360},{550,530},{1100,230},{1140,535},{1390,380}}
	for i,name in locations do
		local state=({"Completed","Completed","Active","Available","Available","Locked","Locked","Active","Available","Active","Completed","Completed"})[i]
		table.insert(d.Quests.rows,{id=i,name=name,category=i<=7 and "Main Quests" or i<=9 and "Side Quests" or "Daily Quests",
			pos=coords[i],requires=({{}, {1},{2},{1},{3},{3,4},{5,6}})[i] or {},state=state,
			amount=state=="Completed" and 5 or state=="Active" and 3 or 0,total=5,
			description="Follow the lanterns and restore the wards before dusk.",objective="Light the beacons",giver="Warden Elian",
			reward="Silver seal",level=i,location=name})
	end
	for i=1,21 do
		table.insert(d.Mastery.rows,{name=i%3==1 and d.Inventory.rows[i].name or d.Spells.rows[i].name,art=i%3==1 and d.Inventory.rows[i].art or d.Spells.rows[i].art,
			category=({"Weapons","Magic","Abilities"})[(i-1)%3+1],locked=i%5==0,level=23-i,xp=(i*347)%1000,goal=1000,
			bonuses="Current   +3 focus",future="Next   +1 focus",milestones={"Done",i%2==0 and "Ready" or "Done","Locked"},
			description="Master the ancient disciplines of the order.",requirements="Reach level 25 to unlock the final seal."})
	end
	for i,name in {"Seraph's Mantle","Royal Regalia","Dawnblade","Keeper's Tome","Sapphire Cache","Crimson Elixir","Oracle's Key","Gilded Helm","Sun Seal","Storm Sigil","Frost Sigil","Eclipse"} do
		table.insert(d.Shop.rows,{name=name,art=({8,3,1,7,5,4,6,2,15,13,14,16})[i],
			category=({"Cosmetics","Bundles","Cosmetics","Bundles","Bundles","Boosts"})[(i-1)%6+1],
			description="Treasures from the high sanctum, kept beneath the last light of the sun.",
			contents="Includes  •  "..name,featured=i<=3})
	end
	return d
end