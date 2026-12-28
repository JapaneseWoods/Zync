local U=require(game.Players.LocalPlayer.PlayerGui.MainHUD.FantasyUI)
local T=U.theme
local px=UDim2.fromOffset
return function(c)
	local s,w,h=c.state,c.w,c.h
	s.tab=s.tab or "All"
	if s.current and not table.find(c.data.rows,s.current) then s.current=nil end
	local small=w<820 or h<410
	local function selectTab(name) s.tab=name s.current=nil c:refresh(true) end
	if small then U.tabs(c.root,T.elements,w,s.tab,selectTab,98)
	else
		local list=U.scroll(c.root,0,0,169,h-76)
		for i,name in T.elements do
			local b=U.button(list,"",4,4+(i-1)*47,154,40,function() selectTab(name) end,s.tab==name)
			b.Name=name
			U.diamond(b,20,20,10,Color3.fromHex(T.hues[i]))
			U.text(b,name,38,0,111,40,18,s.tab==name and T.bright or T.ivory)
		end
		list.CanvasSize=px(0,478)
	end
	local x=small and 0 or 178
	local d=small and 0 or math.floor(w*.29)
	local body,_,bh=U.body(c,small and 48 or 0)
	local bottom=bh-(small and 52 or 78)
	local area=w-x-d
	local list=U.scroll(body,x,0,area,bottom)
	local cols=math.max(2,math.floor(area/160))
	local step=math.floor((area-6)/cols)
	local selected
	local function details(v)
		local lines={v.element.."   •   "..T.rarity[v.rarity]}
		if v.locked then table.insert(lines,"Locked   •   "..v.requirement)
		else
			for _,line in {v.description,"Mastery "..v.level.."    •    "..v.mana.." mana    •    "..v.cooldown.."s",v.effect,v.nextBonus,v.equipped and "Equipped" or ""} do table.insert(lines,line) end
		end
		if small then U.dialog(c.root,w,h,v.name,lines,v.art) return end
		if selected then selected:Destroy() end
		selected=U.scroll(body,w-d+8,2,d-10,bottom-5)
		selected.BackgroundTransparency=.22 U.stroke(selected)
		local width=d-10
		U.art(selected,v.art,width/2-65,14,130,130)
		U.text(selected,v.name,5,148,width-10,38,26,T.bright,"Center",true)
		local y=189
		for i,line in lines do
			local label=U.text(selected,line,12,y,width-24,i==2 and 68 or 35,16,i==1 and T.bright or T.ivory,"Center")
			label.TextWrapped=true y+=label.Size.Y.Offset
		end
		selected.CanvasSize=px(0,y)
	end
	local n=0
	for _,v in c.data.rows do
		if s.tab~="All" and v.element~=s.tab then continue end
		local col=Color3.fromHex(T.hues[table.find(T.elements,v.element) or 1])
		local b=U.button(list,"",n%cols*step+6,math.floor(n/cols)*184+5,step-12,172,function()
			s.current=v details(v)
		end)
		b.Name=v.name U.border(b,col)
		local width=step-12
		local art=U.art(b,v.art,width/2-44,6,88,88)
		if v.locked then art.ImageColor3=T.edge end
		U.text(b,v.name,2,94,width-4,27,21,T.ivory,"Center",true)
		U.text(b,v.element.." • "..T.rarity[v.rarity],2,121,width-4,22,14,col,"Center")
		U.text(b,v.locked and "Locked" or (v.equipped and "✓  " or "").."Lv. "..v.level.."  •  "..v.mana.." MP",2,144,width-4,21,15,T.muted,"Center")
		n+=1
		s.current=s.current or v
	end
	list.CanvasSize=px(0,math.ceil(n/cols)*184)
	if n==0 then U.empty(list,area,bottom,"No spells learned.",require(game.ReplicatedStorage.UI.UIConfig).SpellsIconId)
	elseif not small then details(s.current) end
	U.box(body,0,bottom+4,w,1,T.edge)
	local start=small and 0 or 168
	if not small then U.text(body,"Equipped spells",0,bottom+12,165,52,21,T.bright,nil,true) end
	local slots=c.data.slots or {}
	if #slots==0 then U.text(body,"No spell slots available",start,bottom+8,w-start,bh-bottom-10,16,T.muted,"Center") end
	local slotWidth=math.min(166,(w-start)/math.max(1,#slots))
	for i,slot in slots do
		local spell=c.data.rows[slot.spell]
		local box=U.box(body,start+(i-1)*slotWidth+4,bottom+11,slotWidth-8,bh-bottom-16,T.ink)
		U.stroke(box)
		U.text(box,slot.key,5,0,21,bh-bottom-16,16,T.bright)
		if spell then
			local size=bh-bottom-20
			U.art(box,spell.art,23,2,size,size)
			if not small then U.text(box,spell.name,84,0,slotWidth-94,60,15,T.ivory) end
		end
	end
end