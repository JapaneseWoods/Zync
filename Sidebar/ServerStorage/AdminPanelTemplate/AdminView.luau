local U=require(game.Players.LocalPlayer.PlayerGui.MainHUD.FantasyUI)
local T=U.theme
local px=UDim2.fromOffset
local players=game:GetService("Players")
return function(c)
	local w,h=c.w,c.h
	local small=w<690 or h<370
	local left=small and w or math.floor(w*.54)
	local current=players.LocalPlayer
	local count=U.text(c.root,"",0,0,w,41,20,T.bright,"Right",true)
	local list=U.scroll(c.root,0,58,left,h-58)
	local profile=U.box(c.root,left+18,58,math.max(0,w-left-20),h-60,T.panel)
	profile.Visible=not small
	local function inspect(p,clicked)
		current=p
		local status=p.Character and "Character loaded" or "No character"
		if small then
			if clicked then U.dialog(c.root,w,h,"@"..p.Name,{"User ID   "..p.UserId,status}) end
			return
		end
		profile:ClearAllChildren()
		local width=w-left-20
		U.shade(profile,T.wood,T.ink)
		U.trim(profile,width,h-60)
		U.map(profile,0,0,width,h-60,.14)
		local mid=(h-60)/2
		U.art(profile,require(game.ReplicatedStorage.UI.UIConfig).AdminIconId,width/2-60,mid-145,120,120)
		U.text(profile,"@"..p.Name,8,mid-6,width-16,43,29,T.bright,"Center",true)
		U.text(profile,"User ID   "..p.UserId,8,mid+43,width-16,30,18,T.ivory,"Center")
		U.text(profile,status,8,mid+89,width-16,31,17,T.green,"Center")
	end
	local query=""
	local function render(exclude)
		list:ClearAllChildren()
		local n,total=0,0
		local online=players:GetPlayers()
		table.sort(online,function(a,b) return a.Name:lower()<b.Name:lower() end)
		for _,p in online do
			if p==exclude then continue end
			total+=1
			if not p.Name:lower():find(query,1,true) and not tostring(p.UserId):find(query,1,true) then continue end
			local b=U.button(list,"",6,n*79+4,left-18,68,function() inspect(p,true) end)
			U.border(b,T.red)
			U.diamond(b,20,34,11,p.Character and T.green or T.muted)
			U.text(b,"@"..p.Name,42,5,left-68,30,21,T.ivory,nil,true)
			U.text(b,"ID   "..p.UserId,42,35,left-68,25,16,T.muted)
			n+=1
		end
		if n==0 then U.text(list,"No players found",0,0,left,45,17,T.muted,"Center") end
		count.Text=total.." / "..players.MaxPlayers.." online"
		list.CanvasSize=px(0,n*79)
		inspect(current,false)
	end
	U.search(c.root,2,2,math.min(w-140,left-12),40,"Search players...",function(q) query=q render() end)
	local function watch(p)
		c:listen(p:GetPropertyChangedSignal("Character"),function() render() end)
	end
	for _,p in players:GetPlayers() do watch(p) end
	c:listen(players.PlayerAdded,function(p) watch(p) render() end)
	c:listen(players.PlayerRemoving,function(p) if p==current then current=players.LocalPlayer end render(p) end)
	render()
end