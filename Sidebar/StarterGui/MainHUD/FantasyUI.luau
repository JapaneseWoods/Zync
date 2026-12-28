local T=require(game.ReplicatedStorage.UI.UITheme)
local Tween=game:GetService("TweenService")
local U={theme=T}
local px=UDim2.fromOffset
function U.new(class,parent,props)
	local o=Instance.new(class)
	for k,v in props do o[k]=v end
	o.Parent=parent
	return o
end
function U.box(p,x,y,w,h,color,class)
	return U.new(class or "Frame",p,{Position=px(x,y),Size=px(w,h),BorderSizePixel=0,
		BackgroundTransparency=color and 0 or 1,BackgroundColor3=color or T.ink})
end
function U.tween(o,props,duration)
	local t=Tween:Create(o,TweenInfo.new(duration or .14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props)
	t:Play()
	return t
end
function U.stroke(o,color,width)
	return U.new("UIStroke",o,{Color=color or T.edge,Thickness=width or T.stroke,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
function U.shade(o,a,b,rot)
	o.BackgroundColor3=Color3.new(1,1,1)
	return U.new("UIGradient",o,{Color=ColorSequence.new(a,b),Rotation=rot or 90})
end
function U.text(p,str,x,y,w,h,size,color,align,serif)
	local o=U.box(p,x,y,w,h,nil,"TextLabel")
	o.Font=serif and T.heading or T.body
	o.TextSize=size or T.text
	o.TextColor3=color or T.ivory
	o.TextXAlignment=Enum.TextXAlignment[align or "Left"]
	o.TextTruncate=Enum.TextTruncate.AtEnd
	o.Text=tostring(str)
	return o
end
function U.diamond(p,x,y,s,c)
	local d=U.box(p,x-s/2,y-s/2,s,s,c or T.gold)
	d.Rotation=45
	return d
end
function U.trim(p,w,h)
	U.stroke(p,T.gold,1.5)
	for _,x in {0,w} do for _,y in {0,h} do
		U.box(p,x==0 and 0 or x-36,y==0 and 0 or y-2,36,2,T.bright)
		U.box(p,x==0 and 0 or x-2,y==0 and 0 or y-36,2,36,T.bright)
		local a,b=x==0 and 9 or x-9,y==0 and 9 or y-9
		U.stroke(U.diamond(p,a,b,8,T.ink),T.gold)
		U.diamond(p,a,b,4,T.bright)
	end end
end
function U.art(p,id,x,y,w,h)
	local o=U.box(p,x,y,w,h,nil,"ImageLabel")
	if type(id)=="number" then
		local i=id-1
		o.Image=T.atlas
		o.ImageRectSize=Vector2.new(T.tile-4,T.tile-4)
		o.ImageRectOffset=Vector2.new(i%4*T.tile+2,math.floor(i/4)*T.tile+2)
	else
		o.Image=id or ""
	end
	o.ScaleType=Enum.ScaleType.Fit
	return o
end
function U.map(p,x,y,w,h,opacity)
	local o=U.art(p,T.map,x,y,w,h)
	o.ScaleType=Enum.ScaleType.Crop
	o.ImageTransparency=1-opacity
	return o
end
function U.button(p,title,x,y,w,h,fn,selected,size)
	local o=U.box(p,x+w/2,y+h/2,w,h,selected and T.wood or T.panel,"TextButton")
	o.Name=title~="" and title or "Card"
	o.AnchorPoint=Vector2.new(.5,.5)
	o.AutoButtonColor=false
	o.Text=""
	local stroke=U.stroke(o,selected and T.bright or T.edge)
	if title~="" then U.text(o,title,3,0,w-6,h,size or 17,selected and T.bright or T.ivory,"Center") end
	local scale=U.new("UIScale",o,{Scale=1})
	local function animate(s)
		U.tween(scale,{Scale=s},.1)
		U.tween(stroke,{Color=s>1 and T.bright or (o:GetAttribute("Border") or (selected and T.bright or T.edge))})
	end
	local hover=false
	o.MouseEnter:Connect(function() hover=true animate(T.hover) end)
	o.MouseLeave:Connect(function() hover=false animate(1) end)
	o.MouseButton1Down:Connect(function() animate(.96) end)
	o.MouseButton1Up:Connect(function() animate(hover and T.hover or 1) end)
	o.Activated:Connect(function() animate(hover and T.hover or 1) fn(o) end)
	return o
end
function U.border(o,c)
	o:SetAttribute("Border",c)
	o.UIStroke.Color=c
end
function U.scroll(p,x,y,w,h,horizontal)
	local o=U.box(p,x,y,w,h,nil,"ScrollingFrame")
	o.CanvasSize=px(0,0)
	o.ScrollBarThickness=4
	o.ScrollBarImageColor3=T.gold
	o.ScrollingDirection=horizontal and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
	o.ElasticBehavior=Enum.ElasticBehavior.Never
	return o
end
function U.tabs(p,names,width,current,selectTab,minWidth)
	local step=math.max(minWidth or 110,width/#names)
	local row=U.scroll(p,0,0,width,45,true)
	row.CanvasSize=px(step*#names,0)
	local index=table.find(names,current) or 1
	for i,name in names do
		local b=U.button(row,name,(i-1)*step+4,2,step-8,36,function() selectTab(name) end,name==current,16)
		if current==name then
			local line=U.box(b,step/2-5,35,0,2,T.bright)
			U.tween(line,{Size=px(step-16,2),Position=px(4,35)},.2)
		end
	end
	row.CanvasPosition=Vector2.new(math.max(0,step*(index-.5)-width/2)*p.AbsoluteSize.X/math.max(1,width),0)
	return row
end
function U.search(p,x,y,w,h,placeholder,change)
	local box=U.box(p,x,y,w,h,T.ink,"TextBox")
	box.Name="Search"
	box.Text="" box.PlaceholderText=placeholder box.ClearTextOnFocus=false
	box.PlaceholderColor3=T.muted box.TextColor3=T.ivory box.TextSize=17 box.Font=T.body
	box.TextXAlignment=Enum.TextXAlignment.Left
	U.new("UIPadding",box,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,40)})
	U.stroke(box)
	box:GetPropertyChangedSignal("Text"):Connect(function() change(string.lower(box.Text)) end)
	U.button(p,"×",x+w-34,y+3,31,h-6,function() box.Text="" end)
	return box
end
function U.bar(p,x,y,w,ratio,c)
	local rail=U.box(p,x,y,w,9,T.ink)
	U.stroke(rail)
	local fill=U.box(rail,1,1,0,7,c or T.gold)
	U.shade(fill,c or T.gold,T.bright,0)
	U.tween(fill,{Size=px((w-2)*math.clamp(ratio,0,1),7)},.32)
end
function U.empty(p,w,h,message,icon)
	local mid=h/2
	if h>112 then U.art(p,icon or require(game.ReplicatedStorage.UI.UIConfig).InventoryIconId,w/2-35,mid-62,70,70) end
	U.text(p,message,0,mid+(h>112 and 15 or -16),w,32,22,T.muted,"Center",true)
end
function U.dialog(p,w,h,title,lines,art)
	local layer=U.box(p,0,0,w,h,T.ink,"TextButton")
	layer.Name="Dialog" layer.Text="" layer.AutoButtonColor=false layer.ZIndex=20 layer.BackgroundTransparency=.22
	local width,height=math.min(480,w-14),math.min(430,h-12)
	local page=U.box(layer,(w-width)/2,(h-height)/2,width,height,T.base)
	U.trim(page,width,height)
	U.text(page,title,20,8,width-78,42,26,T.bright,nil,true)
	U.button(page,"×",width-50,10,36,34,function() layer:Destroy() end,false,23)
	local list=U.scroll(page,14,56,width-28,height-66)
	local y=4
	if art then U.art(list,art,width/2-84,y,140,140) y+=152 end
	for _,str in ipairs(lines) do
		if str and str~="" then
			local label=U.text(list,str,10,y,width-48,24,17,T.ivory,"Center")
			label.TextWrapped=true label.TextTruncate=Enum.TextTruncate.None
			local measure=game.TextService:GetTextSize(str,18,Enum.Font.SourceSans,Vector2.new(width-75,5000))
			local heightLine=math.max(26,math.ceil(measure.Y/18)*24)
			label.Size=px(width-48,heightLine)
			y+=heightLine+6
		end
	end
	list.CanvasSize=px(0,y+8)
end
function U.body(ctx,y)
	local body=U.box(ctx.root,0,y+6,ctx.w,ctx.h-y,nil,"CanvasGroup")
	body.Name="Body" body.GroupTransparency=.5
	U.tween(body,{Position=px(0,y),GroupTransparency=0},.17)
	return body,ctx.w,ctx.h-y
end
return U