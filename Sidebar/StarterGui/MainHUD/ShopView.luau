local U=require(game.Players.LocalPlayer.PlayerGui.MainHUD.FantasyUI)
local T=U.theme
local px=UDim2.fromOffset
return function(c)
	local s,w=c.state,c.w
	local categories,featured={},{}
	for _,v in c.data.rows do
		if v.featured then table.insert(featured,v) end
		if not table.find(categories,v.category) then table.insert(categories,v.category) end
	end
	if #featured>0 then table.insert(categories,1,"Featured") end
	s.tab=s.tab or categories[1]
	if #categories>0 then U.tabs(c.root,categories,w,s.tab,function(name) s.tab=name c:refresh(true) end,115) end
	local body,_,h=U.body(c,#categories>0 and 48 or 0)
	local list=U.scroll(body,0,0,w,h)
	local function preview(v)
		U.dialog(c.root,w,c.h,v.name,{v.category,v.description,v.contents,v.owned and "Owned" or v.priceLabel or "Purchases unavailable"},v.art)
	end
	local y=4
	if s.tab=="Featured" or not s.tab then
		local height=math.clamp(math.floor(h*.38),165,244)
		local banner=U.box(list,5,4,w-18,height,T.base)
		U.map(banner,0,0,w-18,height,.46)
		U.trim(banner,w-18,height)
		local current
		local function show(index)
			if current then current:Destroy() end
			current=U.box(banner,0,0,w-18,height,nil,"CanvasGroup")
			current.GroupTransparency=1 U.tween(current,{GroupTransparency=0},.26)
			s.index=index
			local v=featured[index]
			local size=math.min(height-26,math.floor(w*.28))
			U.art(current,v and v.art or require(game.ReplicatedStorage.UI.UIConfig).ShopIconId,w-size-38,(height-size)/2,size,size)
			local width=w-size-72
			U.text(current,v and "FEATURED   /   "..index.." OF "..#featured or "THE MERCHANT",19,12,width,23,15,T.bright)
			U.text(current,v and v.name or "The Royal Vault",18,37,width,40,w<550 and 22 or 34,T.ivory,nil,true)
			local desc=U.text(current,v and v.description or "The merchant has no offers at present.",20,77,width,49,16,T.ivory)
			desc.TextWrapped=true
			if height<180 and v then desc.Size=px(width,36) end
			if v then
				U.button(current,"Preview",20,height-45,100,34,function() preview(v) end,true)
				if #featured>1 then
					U.button(current,"‹",130,height-45,38,34,function() show((index-2)%#featured+1) end,false,24)
					U.button(current,"›",176,height-45,38,34,function() show(index%#featured+1) end,false,24)
				end
			end
		end
		show(s.index or 1)
		y=height+17
	end
	if #categories==0 then
		if h>y+50 then U.text(list,"No products available",0,y,w,42,21,T.muted,"Center",true) end
		list.CanvasSize=px(0,y)
		return
	end
	U.text(list,s.tab=="Featured" and "Merchant’s collection" or s.tab,10,y,w-20,35,25,T.bright,nil,true)
	y+=42
	local cols=math.max(2,math.floor(w/200))
	local step=math.floor((w-8)/cols)
	local n=0
	for _,v in c.data.rows do
		if s.tab~="Featured" and v.category~=s.tab then continue end
		local b=U.button(list,"",n%cols*step+6,y+math.floor(n/cols)*228+4,step-14,214,function() preview(v) end)
		b.Name=v.name U.shade(b,T.wood,T.ink)
		local width=step-14
		U.art(b,v.art,width/2-56,6,112,112)
		U.text(b,v.name,3,121,width-6,29,21,T.ivory,"Center",true)
		U.text(b,v.category,3,150,width-6,22,15,T.muted,"Center")
		local action=U.text(b,v.owned and "Owned" or v.priceLabel or "View details",8,177,width-16,29,16,T.bright,"Center")
		action.BackgroundTransparency=0 action.BackgroundColor3=T.wood
		n+=1
	end
	list.CanvasSize=px(0,y+math.ceil(n/cols)*228)
end