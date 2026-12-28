local U=require(game.Players.LocalPlayer.PlayerGui.MainHUD.FantasyUI)
local T=U.theme
local px=UDim2.fromOffset
return function(c)
	local s,w=c.state,c.w
	s.tab=s.tab or "All"
	U.tabs(c.root,{"All","Weapons","Magic","Abilities"},w,s.tab,function(name) s.tab=name c:refresh(true) end,98)
	local body,_,h=U.body(c,50)
	local list=U.scroll(body,0,0,w,h)
	local n=0
	local thin=w<650
	for _,v in c.data.rows do
		if s.tab~="All" and v.category~=s.tab then continue end
		local width=w-28
		local b=U.button(list,"",10,n*125+6,width,109,function()
			if v.locked then U.dialog(c.root,w,c.h,"???",{"Undiscovered"}) return end
			U.dialog(c.root,w,c.h,v.name,{v.description,"Level "..v.level.."    •    "..v.xp.." / "..v.goal.." XP",v.bonuses,v.future,table.concat(v.milestones,"   •   "),v.requirements},v.art)
		end)
		b.Name="Entry"..(n+1)
		U.shade(b,T.wood,T.ink,15)
		local size=thin and 58 or 93
		local art=U.art(b,v.art,8,(109-size)/2,size,size)
		if v.locked then art.ImageColor3=Color3.new(.1,.09,.08) end
		local x=size+23
		local space=width-x-(thin and 12 or 196)
		U.text(b,v.locked and "???" or v.name,x,6,space-70,30,thin and 19 or 25,T.ivory,nil,true)
		if not v.locked then
			local ratio=v.xp/v.goal
			U.text(b,"Lv. "..v.level,x+space-70,6,70,30,17,T.bright,"Right")
			U.bar(b,x,44,space,ratio)
			U.text(b,v.xp.." / "..v.goal.." XP   •   "..math.floor(ratio*100).."% of level",x,57,space,22,16,T.muted)
			if not thin then U.text(b,v.category,x,79,space,24,15,T.gold) end
		else U.text(b,"Undiscovered",x,40,space,25,16,T.muted) end
		for j=1,3 do
			local state=not v.locked and v.milestones[j]
			local cx=thin and x+12+34*(j-1) or width-155+53*(j-1)
			local cy=thin and 93 or 47
			local color=state=="Ready" and T.green or state=="Done" and T.bright or T.edge
			U.stroke(U.diamond(b,cx,cy,thin and 15 or 29,T.base),color)
			local radius=thin and 7 or 13
			U.box(b,cx-1,cy-radius,2,2*radius,color)
			U.box(b,cx-radius,cy-1,2*radius,2,color)
			U.diamond(b,cx,cy,radius*.78,color)
			if not thin and state=="Ready" then U.text(b,"Ready",cx-26,74,52,23,14,color,"Center") end
		end
		n+=1
	end
	list.CanvasSize=px(0,n*125)
	if n==0 then U.empty(body,w,h,"No mastery records yet.",require(game.ReplicatedStorage.UI.UIConfig).MasteryIconId) end
end