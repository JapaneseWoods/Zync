local U=require(game.Players.LocalPlayer.PlayerGui.MainHUD.FantasyUI)
local T=U.theme
local px=UDim2.fromOffset
local input=game:GetService("UserInputService")
return function(c)
	local s,w=c.state,c.w
	s.tab=s.tab or "Main Quests"
	U.tabs(c.root,{"Main Quests","Side Quests","Daily Quests","Completed"},w,s.tab,function(name) s.tab=name c:refresh(true) end,124)
	local body,_,h=U.body(c,49)
	local records={}
	for _,v in c.data.rows do records[v.id]=v end
	local function inspect(v)
		if v.state=="Locked" then U.dialog(c.root,w,c.h,"Locked",{"Complete the preceding chapters to unlock this location."}) return end
		local requires={}
		for _,id in v.requires do if records[id] then table.insert(requires,records[id].name) end end
		U.dialog(c.root,w,c.h,v.name,{v.state.."   •   Level "..v.level,v.description,v.objective.."   "..v.amount.." / "..v.total,
			"Location   •   "..v.location,"Quest giver   •   "..v.giver,#requires>0 and "Requires   •   "..table.concat(requires,", ") or "",
			"Reward   •   "..v.reward},v.art)
	end
	if s.tab~="Main Quests" then
		local list=U.scroll(body,0,0,w,h)
		local n=0
		for _,v in c.data.rows do
			if not (v.category==s.tab or (s.tab=="Completed" and v.state=="Completed")) then continue end
			local b=U.button(list,"",9,n*130+6,w-25,116,function() inspect(v) end)
			U.text(b,v.name,14,5,w-168,30,23,T.bright,nil,true)
			U.text(b,v.state,w-156,5,116,30,16,T.green,"Right")
			U.text(b,v.description,14,37,w-55,23,16,T.ivory)
			U.text(b,v.amount.." / "..v.total.."   •   Reward   "..v.reward..(v.endsAt and "   •   "..math.max(0,math.ceil((v.endsAt-workspace:GetServerTimeNow())/60)).." min" or ""),14,62,w-55,22,16,T.muted)
			U.bar(b,14,92,w-56,v.amount/v.total)
			n+=1
		end
		list.CanvasSize=px(0,n*130)
		if n==0 then U.empty(body,w,h,"No quests in this chapter.",require(game.ReplicatedStorage.UI.UIConfig).QuestsIconId) end
		return
	end
	local clip=U.box(body,0,0,w,h,T.ink)
	clip.ClipsDescendants=true clip.Active=true U.stroke(clip)
	local world=U.box(clip,0,0,1640,900,T.base)
	local scale=U.new("UIScale",world,{Scale=1})
	U.map(world,0,0,1640,900,.77)
	local focus=Vector2.new(820,450)
	local pan=Vector2.zero
	local minZoom=math.max(w/1640,h/900)
	local zoom=1
	local function move(pos)
		pan=Vector2.new(math.clamp(pos.X,math.min(0,w-1640*zoom),0),math.clamp(pos.Y,math.min(0,h-900*zoom),0))
		world.Position=px(pan.X,pan.Y)
		scale.Scale=zoom
	end
	local center=Vector2.new(w/2,h/2)
	local function recenter()
		zoom=math.max(minZoom,math.clamp(w/1370,.66,1.1))
		move(center-focus*zoom)
	end
	local function magnify(ratio,pivot)
		local old=zoom zoom=math.clamp(zoom*ratio,minZoom,1.85)
		move(pivot-(pivot-pan)*zoom/old)
	end
	local function point(v) return Vector2.new(v.pos[1],v.pos[2]) end
	for _,v in c.data.rows do
		if not v.pos then continue end
		if v.state=="Active" then focus=point(v) end
		for _,id in v.requires do
			local prev=records[id]
			if not prev or not prev.pos then continue end
			local a,b=point(prev),point(v)
			local delta=b-a
			local mid=(a+b)/2
			local path=U.box(world,mid.X,mid.Y,delta.Magnitude,4,v.state=="Locked" and T.edge or prev.state=="Completed" and T.bright or T.gold)
			path.AnchorPoint=Vector2.new(.5,.5)
			path.Rotation=math.deg(math.atan2(delta.Y,delta.X))
			U.stroke(path,T.ink)
			U.diamond(world,mid.X,mid.Y,10,path.BackgroundColor3)
		end
	end
	local moved=false
	for _,v in c.data.rows do
		if not v.pos then continue end
		local active=v.state=="Active"
		local locked=v.state=="Locked"
		local done=v.state=="Completed"
		local b=U.button(world,"",v.pos[1]-100,v.pos[2]-78,200,156,function() if not moved then inspect(v) end end)
		b.Name="Quest"..v.id
		local col=locked and T.edge or done and T.green or active and T.bright or T.gold
		U.border(b,col)
		b.UIStroke.Thickness=active and 3 or 1.5
		local art=U.map(b,5,5,190,84,locked and .16 or 1)
		art.ImageRectOffset=Vector2.new((v.id*211)%710,(v.id*137)%425)
		art.ImageRectSize=Vector2.new(290,130)
		if v.art then art.Image=v.art art.ImageRectSize=Vector2.zero art.ImageRectOffset=Vector2.zero end
		local tag=U.text(b,active and "CURRENT QUEST" or done and "✓  COMPLETED" or string.upper(v.state),10,-12,180,25,15,col,"Center")
		tag.BackgroundTransparency=0 tag.BackgroundColor3=T.ink U.stroke(tag,col)
		if active then
			local pulse=game.TweenService:Create(tag.UIStroke,TweenInfo.new(1.3,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true),{Thickness=3})
			pulse:Play()
		end
		if locked then
			local lock=U.box(b,91,36,18,23,T.ink)
			U.stroke(lock,T.muted,3)
			U.new("UICorner",lock,{CornerRadius=UDim.new(1,0)})
			U.box(b,84,48,32,23,T.muted)
			U.diamond(b,100,59,7,T.ink)
		end
		U.text(b,locked and "???" or v.name,4,91,192,30,23,T.ivory,"Center",true)
		U.bar(b,12,132,126,v.amount/v.total,col)
		U.text(b,locked and "–" or v.amount.."/"..v.total,142,123,54,24,16,T.muted,"Center")
	end
	recenter()
	local dragging,origin,start
	local function pos(e) return Vector2.new(e.Position.X,e.Position.Y) end
	local function inside(p)
		local a=p-clip.AbsolutePosition
		return a.X>=0 and a.Y>=0 and a.X<clip.AbsoluteSize.X and a.Y<clip.AbsoluteSize.Y
	end
	c:listen(input.InputBegan,function(e)
		if not inside(pos(e)) or c.root:FindFirstChild("Dialog") then return end
		if e.UserInputType==Enum.UserInputType.MouseButton1 or e.UserInputType==Enum.UserInputType.Touch then
			dragging=e origin=pos(e) start=pan moved=false
		end
	end)
	c:listen(input.InputChanged,function(e)
		if c.root:FindFirstChild("Dialog") then return end
		if e.UserInputType==Enum.UserInputType.MouseWheel and inside(pos(e)) then
			magnify(1.13^e.Position.Z,(pos(e)-clip.AbsolutePosition)/c.scale)
		elseif dragging and (dragging==e or (dragging.UserInputType==Enum.UserInputType.MouseButton1 and e.UserInputType==Enum.UserInputType.MouseMovement)) then
			local delta=pos(e)-origin
			if delta.Magnitude>6 then moved=true end
			if moved then move(start+delta/c.scale) end
		end
	end)
	c:listen(input.InputEnded,function(e) if dragging==e then dragging=nil end end)
	local last=1
	c:listen(input.TouchPinch,function(points,factor,_,state)
		if not points[1] or not inside(points[1]) or c.root:FindFirstChild("Dialog") then return end
		if state==Enum.UserInputState.Begin then last=1 end
		dragging=nil moved=true
		magnify(factor/math.max(.01,last),center) last=factor
	end)
	U.button(clip,"Recenter",12,h-51,112,39,recenter)
	U.button(clip,"−",w-104,h-51,40,39,function() magnify(.8,center) end,false,24)
	U.button(clip,"+",w-54,h-51,40,39,function() magnify(1.25,center) end,false,24)
	if not world:FindFirstChildOfClass("TextButton") then
		local label=U.text(clip,"No active chapters",w/2-120,h/2-24,240,48,23,T.bright,"Center",true)
		label.BackgroundTransparency=.1 U.stroke(label)
	end
end