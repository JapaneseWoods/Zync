local U=require(game.Players.LocalPlayer.PlayerGui.MainHUD.FantasyUI)
local T=U.theme
local px=UDim2.fromOffset
local modes={"High rarity","Low rarity","Name: A–Z","Name: Z–A","Quantity","Recent"}
return function(c)
	local s,w=c.state,c.w
	s.tab=s.tab or "All" s.filter=s.filter or {} s.mode=s.mode or 1
	local narrow=w<745
	U.tabs(c.root,T.categories,w,s.tab,function(name) s.tab=name c:refresh(true) end,112)
	local body,_,h=U.body(c,47)
	local compact=h<270
	local toolbar=narrow and 86 or 47
	local detailHeight=math.min(128,math.max(68,math.floor(h*.26)))
	if compact then detailHeight=40 end
	local gridHeight=math.max(40,h-toolbar-detailHeight-8)
	local grid=U.scroll(body,0,toolbar,w,gridHeight)
	local detail=U.box(body,0,h-detailHeight,w,detailHeight,T.panel)
	U.stroke(detail)
	local function info(item)
		detail:ClearAllChildren()
		U.stroke(detail)
		if not item then U.text(detail,#c.data.rows==0 and "No items collected" or "Select an item to inspect it",0,0,w,detailHeight,18,T.muted,"Center") return end
		local d=detailHeight-16
		local x=d+20
		U.art(detail,item.art,8,8,d,d)
		local col=Color3.fromHex(T.gems[item.rarity])
		U.text(detail,item.name,x,3,w-x-84,31,24,T.ivory,nil,true)
		if not compact then
			U.text(detail,"×"..item.qty,w-80,4,66,28,18,T.ivory,"Right")
		U.text(detail,T.rarity[item.rarity].."  •  "..item.category..(item.equipped and "  •  Equipped" or ""),x,31,w-x-76,22,16,col)
		if detailHeight>88 then U.text(detail,item.description,x,54,w-x-112,23,16,T.muted) end
		if detailHeight>108 then U.text(detail,item.stats or "",x,80,w-x-112,24,16,T.bright) end
		end
		U.button(detail,"Details",w-88,detailHeight-36,80,31,function()
			U.dialog(c.root,w,c.h,item.name,{T.rarity[item.rarity].."  •  "..item.category.."  ×"..item.qty,item.description,item.stats or "",item.equipped and "Equipped" or ""},item.art)
		end)
	end
	local columns=math.clamp(math.floor(w/(compact and 101 or 125)),4,8)
	local step=math.floor((w-6)/columns)
	local size=step-12
	local cards,filtered={},{}
	local first=-1
	local function paint()
		local row=math.max(0,math.floor(grid.CanvasPosition.Y/(step*c.scale))-1)
		if first==row then return end
		first=row
		for i,b in cards do
			local index=i+row*columns
			local item=filtered[index]
			b.Visible=item~=nil
			if item then
				b.Position=px((i-1)%columns*step+step/2,math.floor((index-1)/columns)*step+step/2)
				local color=Color3.fromHex(T.gems[item.rarity])
				local selected=item==s.selected
				U.border(b,selected and T.ivory or color)
				b.UIStroke.Thickness=selected and 3 or 1.5
				b.BackgroundColor3=T.ink:Lerp(color,.23)
				if b:FindFirstChild("Content") then b.Content:Destroy() end
				local a=U.box(b,0,0,size,size) a.Name="Content"
				U.art(a,item.art,4,4,size-8,size-8)
				local mark=U.text(a,"×"..item.qty,size-44,size-26,40,22,16,T.ivory,"Center")
				mark.BackgroundColor3=T.ink mark.BackgroundTransparency=.22
				U.diamond(a,10,10,10,color)
				if item.favorite or item.equipped then U.text(a,item.favorite and "★" or "✓",size-29,2,27,23,19,T.bright,"Center") end
			end
		end
	end
	for i=1,columns*(math.ceil(gridHeight/step)+3) do
		local b=U.button(grid,"",0,0,size,size,function()
			s.selected=filtered[i+first*columns]
			info(s.selected) first=-1 paint()
		end)
		b.Name="Item"..i cards[i]=b
	end
	grid:GetPropertyChangedSignal("CanvasPosition"):Connect(paint)
	local empty=U.box(grid,0,0,w,gridHeight)
	local function filter()
		table.clear(filtered)
		for _,v in c.data.rows do
			local text=string.lower(v.name.." "..v.category.." "..T.rarity[v.rarity].." "..(v.description or ""))
			if (s.tab=="All" or s.tab==v.category) and (not next(s.filter) or s.filter[v.rarity]) and text:find(s.query or "",1,true) then table.insert(filtered,v) end
		end
		table.sort(filtered,function(a,b)
			if s.mode<=2 and a.rarity~=b.rarity then
				if s.mode==1 then return a.rarity>b.rarity end
				return a.rarity<b.rarity
			end
			if s.mode==4 then return a.name>b.name end
			if s.mode==5 and a.qty~=b.qty then return a.qty>b.qty end
			if s.mode==6 and a.acquired and b.acquired and a.acquired~=b.acquired then return a.acquired>b.acquired end
			return a.name<b.name
		end)
		if not table.find(filtered,s.selected) then s.selected=filtered[1] end
		grid.CanvasSize=px(0,math.ceil(#filtered/columns)*step)
		grid.CanvasPosition=Vector2.zero
		empty:ClearAllChildren()
		if #filtered==0 then U.empty(empty,w,gridHeight,#c.data.rows==0 and "Your inventory is empty." or "No matching items.") end
		first=-1 paint() info(s.selected)
	end
	local searchW=narrow and w-158 or w-570
	local search=U.search(body,1,1,searchW,36,"Search items...",function(q) s.query=q filter() end)
	search.Text=s.query or ""
	local offset=narrow and 0 or searchW+16
	local y=narrow and 43 or 1
	local gap=math.min(42,(w-82)/7)
	for i,hex in T.gems do
		local b=U.button(body,"",offset+(i-1)*gap+2,y,gap-5,35,function(btn)
			s.filter[i]=not s.filter[i] or nil
			U.border(btn,s.filter[i] and T.ivory or T.edge)
			btn.UIStroke.Thickness=s.filter[i] and 2 or 1
			filter()
		end,s.filter[i])
		b.Name=T.rarity[i]
		local g=U.diamond(b,(gap-5)/2,17,15,Color3.fromHex(hex))
		U.shade(g,Color3.fromHex(hex),Color3.fromHex(hex):Lerp(T.ink,.55))
	end
	U.button(body,"Reset",offset+gap*7+6,y,68,35,function() c.state={} c:refresh() end)
	local pop
	U.button(body,"Sort   "..modes[s.mode],w-148,1,146,36,function()
		if pop then pop:Destroy() pop=nil return end
		local count=c.data.rows[1] and c.data.rows[1].acquired and 6 or 5
		local height=math.min(h-40,count*37+4)
		pop=U.scroll(body,w-158,40,158,height)
		pop.BackgroundTransparency=0 pop.ZIndex=9 pop.CanvasSize=px(0,count*37+4)
		for i=1,count do U.button(pop,modes[i],4,3+(i-1)*37,144,33,function() s.mode=i c:refresh() end,s.mode==i) end
	end)
	filter()
end