-- Voxoru Hub | Packet Lagger UI
local P,U,R,T,RS,H,NC=game:GetService("Players"),game:GetService("UserInputService"),game:GetService("RunService"),game:GetService("TweenService"),game:GetService("ReplicatedStorage"),game:GetService("HttpService"),game:GetService("NetworkClient")
local p,pg=P.LocalPlayer,P.LocalPlayer:WaitForChild("PlayerGui")

_G.VoxoruHubGen=(_G.VoxoruHubGen or 0)+1
local GEN=_G.VoxoruHubGen
if _G.VoxoruHubCleanup then pcall(_G.VoxoruHubCleanup) end
if pg:FindFirstChild("PacketLaggerDelta")then pg.PacketLaggerDelta:Destroy()end

local g=Instance.new("ScreenGui");g.Name="PacketLaggerDelta";g.ResetOnSpawn=false;g.IgnoreGuiInset=true;g.DisplayOrder=999999;g.Parent=pg

local C={R=Color3.fromRGB(255,28,52),RM=Color3.fromRGB(160,12,26),RG=Color3.fromRGB(120,8,18),RD=Color3.fromRGB(45,8,14),G=Color3.fromRGB(0,210,82),GD=Color3.fromRGB(5,18,11),BM=Color3.fromRGB(11,11,13),BC=Color3.fromRGB(17,17,20),BI=Color3.fromRGB(13,13,16),FC=Color3.fromRGB(62,16,22),FI=Color3.fromRGB(34,34,40),TM=Color3.fromRGB(240,240,245),TD=Color3.fromRGB(136,136,148)}
local FR=Font.fromEnum(Enum.Font.Gotham);FR.Weight=Enum.FontWeight.Regular
local FM=Font.fromEnum(Enum.Font.Gotham);FM.Weight=Enum.FontWeight.Medium
local F="voxoru_packet_lagger.json"
local cfg={Key="RightShift",Power=20000,Burst=3,Delay=0.01,WalkSpeed=16,SpeedBoost=true}
pcall(function()if isfile and readfile and isfile(F)then local d=H:JSONDecode(readfile(F));if type(d)=="table"then for k,v in pairs(d)do if cfg[k]~=nil and k~="SpeedMode" then cfg[k]=v end end end end end)
local function save()pcall(function()if writefile then writefile(F,H:JSONEncode(cfg))end end)end

local conns={}
local function tr(c)table.insert(conns,c);return c end
local function mk(cl,par,pr)local o=Instance.new(cl);for k,v in pairs(pr or{})do o[k]=v end;o.Parent=par;return o end
local function rnd(o,r)return mk("UICorner",o,{CornerRadius=UDim.new(0,r)})end
local function str(o,c,t,tr)return mk("UIStroke",o,{Color=c,Thickness=t or 1,Transparency=tr or 0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})end
local function lbl(par,pr)pr.BackgroundTransparency=1;pr.ZIndex=pr.ZIndex or 6;return mk("TextLabel",par,pr)end

local ev do local ok,n=pcall(function()local pk=RS:WaitForChild("Packages",5);return pk and pk:WaitForChild("Net",5)end);if ok and n then ev=n:GetChildren()[6]end end
local st={run=false,th=nil,pwr=cfg.Power,bst=cfg.Burst,dly=cfg.Delay,pay=nil}

local function rebuildPayload()
	st.pay=table.create(st.pwr,function()end)
end
local function setPwr(v)local n=math.clamp(math.floor(tonumber(v)or 0),100,100000);st.pwr,cfg.Power=n,n;rebuildPayload();save();return n end
local function setBst(v)local n=math.clamp(math.floor(tonumber(v)or 0),1,25);st.bst,cfg.Burst=n,n;save();return n end
local function setDly(v)local n=math.clamp(math.floor((tonumber(v)or 0)*1000+0.5)/1000,0.005,1);st.dly,cfg.Delay=n,n;save();return n end
local function setSpd(v)local n=math.clamp(math.floor(tonumber(v)or 16),1,100);cfg.WalkSpeed=n;save();return n end

setPwr(cfg.Power);setBst(cfg.Burst);setDly(cfg.Delay);setSpd(cfg.WalkSpeed)

local function startLag()
	if st.run or _G.VoxoruHubGen~=GEN then return end
	if not ev then
		local ok,n=pcall(function()local pk=RS:FindFirstChild("Packages");return pk and pk:FindFirstChild("Net")end)
		if ok and n then ev=n:GetChildren()[6] end
		if not ev then return end
	end
	st.run=true
	if not st.pay then rebuildPayload() end
	pcall(function()if NC and NC.SetOutgoingKBPSLimit then NC:SetOutgoingKBPSLimit(math.huge)end end)
	st.th=task.spawn(function()
		while st.run and _G.VoxoruHubGen==GEN do
			local burst=st.bst
			local payload=st.pay
			for _=1,burst do
				if not st.run or _G.VoxoruHubGen~=GEN then break end
				pcall(function()if ev and st.run then ev:FireServer(payload)end end)
			end
			task.wait(st.dly)
		end
	end)
end

local function stopLag()
	st.run=false
	if st.th then pcall(task.cancel,st.th);st.th=nil end
	pcall(function()if NC and NC.SetOutgoingKBPSLimit then NC:SetOutgoingKBPSLimit(0)end end)
end

tr(R.Heartbeat:Connect(function(dt)
	if _G.VoxoruHubGen~=GEN then return end
	if not cfg.SpeedBoost then return end
	local targetSpd=math.min(cfg.WalkSpeed,50)
	if targetSpd<=16 then return end
	local ch=p.Character
	local h=ch and ch:FindFirstChildOfClass("Humanoid")
	local hrp=ch and ch:FindFirstChild("HumanoidRootPart")
	if not h or not hrp or h.Health<=0 then return end
	if h.MoveDirection.Magnitude>0.05 then
		local bonusSpeed=targetSpd-16
		local step=h.MoveDirection*bonusSpeed*math.min(dt,0.05)
		pcall(function()
			hrp.CFrame=hrp.CFrame+step
		end)
	end
end))

local la=mk("TextButton",g,{Name="Launcher",Size=UDim2.fromOffset(220,54),Position=UDim2.new(0.5,0,0,24),AnchorPoint=Vector2.new(0.5,0),BackgroundColor3=C.BM,Text="",AutoButtonColor=false,FontFace=FR,ZIndex=20});rnd(la,14);str(la,C.R,2,0.1)
lbl(la,{Position=UDim2.fromOffset(12,3),Size=UDim2.fromOffset(30,48),Text="V",TextSize=28,TextColor3=C.R,FontFace=FM,ZIndex=21})
lbl(la,{Position=UDim2.fromOffset(46,7),Size=UDim2.new(1,-54,0,20),Text='Packet <font color="#ff1c34">Lagger</font>',RichText=true,TextSize=15,TextColor3=C.TM,TextXAlignment=0,FontFace=FM,ZIndex=21})
lbl(la,{Position=UDim2.fromOffset(46,27),Size=UDim2.new(1,-54,0,16),Text="Voxoru Hub",TextSize=11,TextColor3=C.TD,TextXAlignment=0,FontFace=FR,ZIndex=21})

local WW,WH=820,520
local gl=mk("Frame",g,{Name="MenuGlow",Size=UDim2.fromOffset(WW+26,WH+26),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.RG,BackgroundTransparency=0.82,BorderSizePixel=0,Visible=false,ZIndex=1});rnd(gl,30);str(gl,C.RM,8,0.72)
local mn=mk("Frame",g,{Name="MainMenu",Size=UDim2.fromOffset(WW,WH),Position=UDim2.fromScale(0.5,0.5),AnchorPoint=Vector2.new(0.5,0.5),BackgroundColor3=C.BM,BackgroundTransparency=0.03,BorderSizePixel=0,Visible=false,ClipsDescendants=true,ZIndex=2});rnd(mn,22)
local ms=str(mn,C.R,2.5,0.05);mk("UIGradient",ms,{Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,35,58)),ColorSequenceKeypoint.new(0.5,Color3.fromRGB(165,14,28)),ColorSequenceKeypoint.new(1,Color3.fromRGB(255,35,58))}),Rotation=35})
local msc,gsc=mk("UIScale",mn,{Scale=1}),mk("UIScale",gl,{Scale=1})
local function fit()local cam=workspace.CurrentCamera;local vp=cam and cam.ViewportSize or Vector2.new(1280,720);local s=math.clamp(math.min((vp.X-28)/WW,(vp.Y-28)/WH),0.42,1.1);msc.Scale,gsc.Scale=s,s end
fit();if workspace.CurrentCamera then tr(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit))end
tr(R.RenderStepped:Connect(function()if _G.VoxoruHubGen~=GEN then return end;gl.Visible=mn.Visible;if mn.Visible then gl.Position=mn.Position end end))

local tb=mk("Frame",mn,{Name="TopBar",Size=UDim2.new(1,0,0,70),BackgroundTransparency=1,ZIndex=5})
local vb=mk("Frame",tb,{BackgroundTransparency=1,Position=UDim2.fromOffset(22,13),Size=UDim2.fromOffset(46,44),ZIndex=6})
mk("Frame",vb,{Size=UDim2.fromOffset(10,44),Position=UDim2.fromOffset(10,0),Rotation=-26,BackgroundColor3=C.R,BorderSizePixel=0,ZIndex=6})
mk("Frame",vb,{Size=UDim2.fromOffset(10,44),Position=UDim2.fromOffset(26,0),Rotation=26,BackgroundColor3=C.RM,BorderSizePixel=0,ZIndex=6})
lbl(tb,{Position=UDim2.fromOffset(80,13),Size=UDim2.new(1,-190,0,24),Text='Packet <font color="#ff1c34">Lagger</font>',RichText=true,TextSize=21,TextColor3=C.TM,TextXAlignment=0,FontFace=FM})
lbl(tb,{Position=UDim2.fromOffset(81,38),Size=UDim2.new(1,-190,0,18),Text="Voxoru Hub",TextSize=13,TextColor3=C.TD,TextXAlignment=0,FontFace=FR})
local minB=mk("TextButton",tb,{Size=UDim2.fromOffset(34,30),Position=UDim2.new(1,-84,0,18),BackgroundTransparency=1,Text="—",TextSize=16,TextColor3=C.TM,FontFace=FR,AutoButtonColor=false,ZIndex=8})
local clsB=mk("TextButton",tb,{Size=UDim2.fromOffset(34,30),Position=UDim2.new(1,-46,0,18),BackgroundTransparency=1,Text="×",TextSize=22,TextColor3=C.TM,FontFace=FR,AutoButtonColor=false,ZIndex=8})
mk("Frame",mn,{Size=UDim2.new(1,-44,0,1),Position=UDim2.fromOffset(22,71),BackgroundColor3=C.R,BackgroundTransparency=0.72,BorderSizePixel=0,ZIndex=5})

local bd=mk("ScrollingFrame",mn,{Position=UDim2.fromOffset(22,82),Size=UDim2.new(1,-44,1,-152),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,ScrollBarImageColor3=C.R,CanvasSize=UDim2.fromOffset(0,0),AutomaticCanvasSize=2,ZIndex=4})
mk("UIListLayout",bd,{Padding=UDim.new(0,11),SortOrder=2})

local function card(lo,h,ic,ti,ds)
	local c=mk("Frame",bd,{LayoutOrder=lo,Size=UDim2.new(1,0,0,h),BackgroundColor3=C.BC,BackgroundTransparency=0.14,BorderSizePixel=0,ZIndex=5});rnd(c,13);str(c,C.FC,1.1,0.25)
	lbl(c,{Position=UDim2.fromOffset(15,11),Size=UDim2.fromOffset(26,26),Text=ic,TextSize=18,TextColor3=C.R,FontFace=FR})
	lbl(c,{Position=UDim2.fromOffset(47,9),Size=UDim2.new(1,-64,0,20),Text=ti,TextSize=16,TextColor3=C.TM,TextXAlignment=0,FontFace=FM})
	lbl(c,{Position=UDim2.fromOffset(47,29),Size=UDim2.new(1,-64,0,15),Text=ds,TextSize=11,TextColor3=C.TD,TextXAlignment=0,FontFace=FR})
	return c
end

local function numField(par,pos,sz,init,up,dn,cm)
	local f=mk("Frame",par,{Position=pos,Size=sz,BackgroundColor3=Color3.fromRGB(9,9,11),BackgroundTransparency=0.35,BorderSizePixel=0,ZIndex=7});rnd(f,6);str(f,C.FI,1,0.35)
	local inp=mk("TextBox",f,{BackgroundTransparency=1,Position=UDim2.fromOffset(6,0),Size=UDim2.new(1,-26,1,0),Text=init,TextSize=13,TextColor3=C.TM,TextXAlignment=2,FontFace=FR,ClearTextOnFocus=false,ZIndex=8})
	local uB=mk("TextButton",f,{BackgroundTransparency=1,Position=UDim2.new(1,-20,0,1),Size=UDim2.fromOffset(18,13),Text="∧",TextSize=9,TextColor3=C.TD,FontFace=FR,AutoButtonColor=false,ZIndex=8})
	local dB=mk("TextButton",f,{BackgroundTransparency=1,Position=UDim2.new(1,-20,0,14),Size=UDim2.fromOffset(18,13),Text="∨",TextSize=9,TextColor3=C.TD,FontFace=FR,AutoButtonColor=false,ZIndex=8})
	tr(uB.Activated:Connect(function()inp.Text=tostring(up())end))
	tr(dB.Activated:Connect(function()inp.Text=tostring(dn())end))
	tr(inp.FocusLost:Connect(function()inp.Text=tostring(cm(inp.Text))end))
	return inp
end

local function spin(par,pos,sz,ic,lb,init,up,dn,cm)
	local b=mk("Frame",par,{Position=pos,Size=sz,BackgroundColor3=C.BI,BackgroundTransparency=0.28,BorderSizePixel=0,ZIndex=6});rnd(b,9);str(b,C.FI,1,0.25)
	lbl(b,{Position=UDim2.fromOffset(10,7),Size=UDim2.fromOffset(20,18),Text=ic,TextSize=14,TextColor3=C.R,FontFace=FR,ZIndex=7})
	lbl(b,{Position=UDim2.fromOffset(31,7),Size=UDim2.new(1,-40,0,18),Text=lb,TextSize=12,TextColor3=C.TM,TextXAlignment=0,FontFace=FM,ZIndex=7})
	return numField(b,UDim2.new(0,9,1,-36),UDim2.new(1,-18,0,28),init,up,dn,cm)
end

local sc=card(1,126,"⚙","Settings","Configure the script")
spin(sc,UDim2.new(0,14,0,50),UDim2.new(0.333,-14,0,64),"⚡","Power",tostring(st.pwr),function()return setPwr(st.pwr+1000)end,function()return setPwr(st.pwr-1000)end,setPwr)
spin(sc,UDim2.new(0.333,6,0,50),UDim2.new(0.333,-12,0,64),"✺","Burst",tostring(st.bst),function()return setBst(st.bst+1)end,function()return setBst(st.bst-1)end,setBst)
spin(sc,UDim2.new(0.666,4,0,50),UDim2.new(0.333,-18,0,64),"🕒","Delay",tostring(st.dly),function()return setDly(st.dly+0.005)end,function()return setDly(st.dly-0.005)end,setDly)

local kc=card(2,98,"⌨","Keybinds","Set your keybind")
lbl(kc,{Position=UDim2.fromOffset(16,50),Size=UDim2.new(0.55,0,0,18),Text="Open Menu Key",TextSize=13,TextColor3=C.TM,TextXAlignment=0,FontFace=FM})
lbl(kc,{Position=UDim2.fromOffset(16,68),Size=UDim2.new(0.55,0,0,15),Text="Choose a key to open the menu",TextSize=11,TextColor3=C.TD,TextXAlignment=0,FontFace=FR})
local ck,waitK=Enum.KeyCode[cfg.Key]or Enum.KeyCode.RightShift,false
local kB=mk("TextButton",kc,{Position=UDim2.new(1,-214,0,52),Size=UDim2.fromOffset(156,34),BackgroundColor3=C.BI,Text=ck.Name,TextSize=12,TextColor3=C.TM,FontFace=FR,AutoButtonColor=false,ZIndex=7});rnd(kB,8);str(kB,C.FI,1,0.25)
local eB=mk("TextButton",kc,{Position=UDim2.new(1,-50,0,52),Size=UDim2.fromOffset(34,34),BackgroundColor3=C.BI,Text="✎",TextSize=15,TextColor3=C.TM,FontFace=FR,AutoButtonColor=false,ZIndex=7});rnd(eB,8);str(eB,C.FI,1,0.25)
local function capK()waitK=true;kB.Text="Press key...";kB.TextColor3=C.R end
tr(kB.Activated:Connect(capK));tr(eB.Activated:Connect(capK))

local spc=card(3,118,"◔","Speed","Adjust your walk speed")

-- Left sub-card: Speed Boost switch toggle
local sbBoost=mk("Frame",spc,{Position=UDim2.new(0,14,0,50),Size=UDim2.new(0.5,-19,0,56),BackgroundColor3=C.BI,BackgroundTransparency=0.22,BorderSizePixel=0,ZIndex=6})
rnd(sbBoost,11);local sbBoostS=str(sbBoost,C.FI,1.2,0.25)
lbl(sbBoost,{Position=UDim2.fromOffset(12,8),Size=UDim2.fromOffset(28,36),Text="◔",TextSize=22,TextColor3=C.R,FontFace=FR,ZIndex=7})
lbl(sbBoost,{Position=UDim2.fromOffset(44,10),Size=UDim2.new(1,-104,0,18),Text="Speed Boost",TextSize=13,TextColor3=C.TM,TextXAlignment=0,FontFace=FM,ZIndex=7})
lbl(sbBoost,{Position=UDim2.fromOffset(44,28),Size=UDim2.new(1,-104,0,15),Text="Enable speed boost",TextSize=11,TextColor3=C.TD,TextXAlignment=0,FontFace=FR,ZIndex=7})

local swTrack=mk("TextButton",sbBoost,{Position=UDim2.new(1,-62,0.5,-13),Size=UDim2.fromOffset(48,26),BackgroundColor3=C.R,BackgroundTransparency=0.15,Text="",AutoButtonColor=false,ZIndex=7})
rnd(swTrack,13);local swTrackS=str(swTrack,C.R,1.2,0.1)
local swKnob=mk("Frame",swTrack,{Size=UDim2.fromOffset(20,20),Position=UDim2.new(1,-23,0.5,-10),BackgroundColor3=C.TM,BorderSizePixel=0,ZIndex=8})
rnd(swKnob,10)

local function paintBoostSwitch()
	local onB=(cfg.SpeedBoost==true)
	T:Create(swTrack,TweenInfo.new(0.14),{BackgroundColor3=onB and C.R or Color3.fromRGB(36,24,28),BackgroundTransparency=onB and 0.12 or 0.35}):Play()
	swTrackS.Color=onB and C.R or C.FI
	sbBoostS.Color=onB and C.FC or C.FI
	T:Create(swKnob,TweenInfo.new(0.14,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
		Position=onB and UDim2.new(1,-23,0.5,-10) or UDim2.new(0,3,0.5,-10),
		BackgroundColor3=onB and C.TM or C.TD
	}):Play()
end
paintBoostSwitch()

tr(swTrack.Activated:Connect(function()
	cfg.SpeedBoost=not cfg.SpeedBoost
	paintBoostSwitch()
	save()
end))

-- Right sub-card: WalkSpeed input
local sbSpd=mk("Frame",spc,{Position=UDim2.new(0.5,5,0,50),Size=UDim2.new(0.5,-19,0,56),BackgroundColor3=C.BI,BackgroundTransparency=0.22,BorderSizePixel=0,ZIndex=6})
rnd(sbSpd,11);str(sbSpd,C.FI,1.2,0.25)
lbl(sbSpd,{Position=UDim2.fromOffset(12,8),Size=UDim2.fromOffset(28,36),Text="🏃",TextSize=20,TextColor3=C.R,FontFace=FR,ZIndex=7})
lbl(sbSpd,{Position=UDim2.fromOffset(44,10),Size=UDim2.new(1,-162,0,18),Text="WalkSpeed",TextSize=13,TextColor3=C.TM,TextXAlignment=0,FontFace=FM,ZIndex=7})
lbl(sbSpd,{Position=UDim2.fromOffset(44,28),Size=UDim2.new(1,-162,0,15),Text="Set your walk speed (1 - 100)",TextSize=11,TextColor3=C.TD,TextXAlignment=0,FontFace=FR,ZIndex=7})
local sb=mk("Frame",sbSpd,{Position=UDim2.new(1,-128,0.5,-15),Size=UDim2.fromOffset(116,30),BackgroundColor3=Color3.fromRGB(9,9,11),BackgroundTransparency=0.35,BorderSizePixel=0,ZIndex=7});rnd(sb,6);str(sb,C.FI,1,0.35)
numField(sb,UDim2.fromOffset(0,1),UDim2.new(1,0,1,-2),tostring(cfg.WalkSpeed),function()return setSpd(cfg.WalkSpeed+1)end,function()return setSpd(cfg.WalkSpeed-1)end,setSpd)

local act=mk("TextButton",mn,{Name="ActivateBtn",Size=UDim2.new(1,-44,0,44),Position=UDim2.new(0,22,1,-56),BackgroundColor3=C.GD,BackgroundTransparency=0.25,Text="Activate",TextSize=16,TextColor3=C.G,FontFace=FR,AutoButtonColor=false,ZIndex=7});rnd(act,10);local actS=str(act,C.G,1.4,0.1)

local function isBtn(o,r)while o and o~=r do if o:IsA("GuiButton")or o:IsA("TextBox")then return true end;o=o.Parent end;return false end
local function drag(tg,hd,clk,all)local ai,mv,sp,tp=nil,false,Vector2.zero,tg.Position
	tr(hd.InputBegan:Connect(function(inp)if ai then return end;if inp.UserInputType==Enum.UserInputType.MouseButton1 or inp.UserInputType==Enum.UserInputType.Touch then
		if not all then for _,o in ipairs(pg:GetGuiObjectsAtPosition(inp.Position.X,inp.Position.Y))do if isBtn(o,tg)then return end end end
		ai,mv,sp,tp=inp,false,inp.Position,tg.Position end end))
	tr(U.InputChanged:Connect(function(inp)if ai and inp==ai and(inp.UserInputType==Enum.UserInputType.MouseMovement or inp.UserInputType==Enum.UserInputType.Touch)then
		local d=inp.Position-sp;if d.Magnitude>5 then mv=true end;local sc=tg==mn and msc.Scale or 1
		tg.Position=UDim2.new(tp.X.Scale,tp.X.Offset+d.X/sc,tp.Y.Scale,tp.Y.Offset+d.Y/sc)end end))
	tr(U.InputEnded:Connect(function(inp)if ai and inp==ai then local wc=not mv;ai=nil;if wc and clk then clk()end end end))
end

local op=false
local function openM()if op then return end;op=true;la.Visible,mn.Visible,gl.Visible=false,true,true;mn.Size=UDim2.fromOffset(WW-70,WH-50);T:Create(mn,TweenInfo.new(0.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(WW,WH)}):Play()end
local function hideM()op=false;mn.Visible,gl.Visible,la.Visible=false,false,true end
drag(la,la,openM,true);drag(mn,mn,nil,false);tr(clsB.Activated:Connect(hideM));tr(minB.Activated:Connect(hideM))

tr(U.InputBegan:Connect(function(inp,pr)if _G.VoxoruHubGen~=GEN then return end
	if waitK then if inp.UserInputType==Enum.UserInputType.Keyboard and inp.KeyCode~=Enum.KeyCode.Unknown then ck=inp.KeyCode;cfg.Key=ck.Name;kB.Text=ck.Name;kB.TextColor3=C.TM;waitK=false;save()end;return end
	if not pr and inp.KeyCode==ck then if op then hideM()else openM()end end end))

local on=false
local function setOn(v)on=v;if on then act.Text,act.BackgroundColor3,act.TextColor3,actS.Color="Deactivate",C.RD,C.R,C.R;startLag()else act.Text,act.BackgroundColor3,act.TextColor3,actS.Color="Activate",C.GD,C.G,C.G;stopLag()end end
tr(act.Activated:Connect(function()setOn(not on)end))

_G.VoxoruHubCleanup=function()
	stopLag()
	for _,c in ipairs(conns)do pcall(function()c:Disconnect()end)end
	conns={}
	if g and g.Parent then pcall(function()g:Destroy()end)end
end

print("Voxoru Hub successfully loaded")
