local P=game:GetService("Players")
local U=game:GetService("UserInputService")
local R=game:GetService("RunService")
local me=P.LocalPlayer
R:UnbindFromRenderStep("GojoAim")
local pg=me:WaitForChild("PlayerGui")
for _,name in ipairs({"GojoPvPAim","GojoTargetLine"}) do local old=pg:FindFirstChild(name) if old then old:Destroy() end end
local on=false
local aimRange,lineRange=150,150
local fov,smooth,pred=90,.4,.08
local aim,menu=Enum.KeyCode.Q,Enum.KeyCode.Insert
local waiting
local gui=Instance.new("ScreenGui")
gui.Name="GojoPvPAim"
gui.ResetOnSpawn=false
gui.Parent=me:WaitForChild("PlayerGui")
local frame=Instance.new("Frame",gui)
frame.Size=UDim2.fromOffset(240,390)
frame.Position=UDim2.fromOffset(30,60)
frame.BackgroundColor3=Color3.fromRGB(20,20,28)
frame.Active=true
frame.Draggable=true
Instance.new("UICorner",frame)
local tracerGui=Instance.new("ScreenGui",gui.Parent)
tracerGui.Name="GojoTargetLine"
tracerGui.IgnoreGuiInset=true
tracerGui.ResetOnSpawn=false
tracerGui.DisplayOrder=1
local line=Instance.new("Frame",tracerGui)
line.AnchorPoint=Vector2.new(.5,.5)
line.BackgroundColor3=Color3.fromRGB(180,130,255)
line.BorderSizePixel=0
line.Visible=false
local showLine=true
local showHitbox=false
local hitbox=Instance.new("BoxHandleAdornment")
hitbox.Name="GojoHitbox"
hitbox.Color3=Color3.fromRGB(180,130,255)
hitbox.Transparency=.65
hitbox.AlwaysOnTop=false
hitbox.Visible=false
hitbox.Parent=gui
local title=Instance.new("TextLabel",frame)
title.Size=UDim2.new(1,0,0,32)
title.BackgroundTransparency=1
title.Text="GOJO | PvP AIM V1.4"
title.TextColor3=Color3.fromRGB(180,130,255)
title.TextSize=18
local function button(t,y,fn)
 local b=Instance.new("TextButton",frame)
 b.Size=UDim2.new(1,-16,0,30)
 b.Position=UDim2.fromOffset(8,y)
 b.BackgroundColor3=Color3.fromRGB(48,36,75)
 b.TextColor3=Color3.new(1,1,1)
 b.TextSize=14
 b.Text=t
 Instance.new("UICorner",b)
 b.Activated:Connect(function() fn(b) end)
 return b
end
local toggle=button("Aimbot: OFF",35,function(b)
 on=not on
 b.Text=on and "Aimbot: ON" or "Aimbot: OFF"
end)
local ab=button("Tecla Aimbot: Q",70,function(b) waiting="aim" b.Text="Pressione uma tecla..." end)
local mb=button("Tecla Menu: Insert",105,function(b) waiting="menu" b.Text="Pressione uma tecla..." end)
button("FOV: 90",140,function(b) fov=fov+30 if fov>300 then fov=60 end b.Text="FOV: "..fov end)
button("Suavidade: 40%",175,function(b) smooth=smooth+.15 if smooth>1 then smooth=.1 end b.Text="Suavidade: "..math.floor(smooth*100).."%" end)
button("Minimizar",210,function() frame.Visible=false end)
button("Linha: ON",245,function(b) showLine=not showLine b.Text=showLine and "Linha: ON" or "Linha: OFF" line.Visible=false end)
button("Hitbox: OFF",280,function(b) showHitbox=not showHitbox b.Text=showHitbox and "Hitbox: ON" or "Hitbox: OFF" hitbox.Visible=false end)
local function rangeInput(label,y,initial,apply)
 local l=Instance.new("TextLabel",frame)
 l.Size=UDim2.fromOffset(142,25)
 l.Position=UDim2.fromOffset(8,y)
 l.BackgroundTransparency=1
 l.TextColor3=Color3.new(1,1,1)
 l.TextSize=12
 l.Text=label
 local b=Instance.new("TextBox",frame)
 b.Size=UDim2.fromOffset(78,25)
 b.Position=UDim2.fromOffset(154,y)
 b.BackgroundColor3=Color3.fromRGB(48,36,75)
 b.TextColor3=Color3.new(1,1,1)
 b.Text=tostring(initial)
 b.ClearTextOnFocus=false
 Instance.new("UICorner",b)
 local value=initial
 b.FocusLost:Connect(function()
  local n=tonumber(b.Text)
  if n and n==n then value=math.floor(math.clamp(n,10,5000)) end
  b.Text=tostring(value)
  apply(value)
 end)
end
rangeInput("Dist. Aimbot (studs)",315,aimRange,function(v) aimRange=v end)
rangeInput("Dist. Linha (studs)",345,lineRange,function(v) lineRange=v end)
local inputConnection=U.InputBegan:Connect(function(i,processed)
 if processed or i.UserInputType~=Enum.UserInputType.Keyboard then return end
 if waiting then
  if waiting=="aim" and i.KeyCode~=menu then aim=i.KeyCode elseif waiting=="menu" and i.KeyCode~=aim then menu=i.KeyCode end
  ab.Text="Tecla Aimbot: "..aim.Name
  mb.Text="Tecla Menu: "..menu.Name
  waiting=nil
 elseif i.KeyCode==aim then on=not on toggle.Text=on and "Aimbot: ON" or "Aimbot: OFF"
 elseif i.KeyCode==menu then frame.Visible=not frame.Visible end
end)
gui.Destroying:Connect(function() inputConnection:Disconnect() end)
R:BindToRenderStep("GojoAim",Enum.RenderPriority.Camera.Value+2,function(dt)
 line.Visible=false
 hitbox.Visible=false
 hitbox.Adornee=nil
 if not on then return end
 local c=workspace.CurrentCamera
 if not c then return end
 local ownRoot=me.Character and me.Character:FindFirstChild("HumanoidRootPart")
 if not ownRoot then return end
 local best,dist=nil,math.huge
 local center=c.ViewportSize/2
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances=me.Character and {me.Character} or {}
 for _,p in ipairs(P:GetPlayers()) do
  if p~=me then
   local ch=p.Character
   local h=ch and ch:FindFirstChildOfClass("Humanoid")
   local root=ch and ch:FindFirstChild("HumanoidRootPart")
   if h and h.Health>0 and root and (root.Position-ownRoot.Position).Magnitude<=aimRange then
    local v,visible=c:WorldToViewportPoint(root.Position)
    local d=(Vector2.new(v.X,v.Y)-center).Magnitude
    local worldDist=(root.Position-ownRoot.Position).Magnitude
    if visible and d<=fov and worldDist<dist then
     local hit=workspace:Raycast(c.CFrame.Position,root.Position-c.CFrame.Position,params)
     if not hit or hit.Instance:IsDescendantOf(ch) then best,dist=root,worldDist end
    end
   end
  end
 end
 if best then
  if showHitbox then
   hitbox.Adornee=best
   hitbox.Size=best.Size
   hitbox.Visible=true
  end
  c.CFrame=c.CFrame:Lerp(CFrame.lookAt(c.CFrame.Position,best.Position+best.AssemblyLinearVelocity*pred),1-(1-smooth)^(math.min(dt,.1)*60))
  if showLine and (best.Position-ownRoot.Position).Magnitude<=lineRange then
   local v,visible=c:WorldToViewportPoint(best.Position)
   if visible then
    local start=Vector2.new(c.ViewportSize.X/2,c.ViewportSize.Y-12)
    local finish=Vector2.new(v.X,v.Y)
    local delta=finish-start
    local mid=(start+finish)/2
    line.Position=UDim2.fromOffset(mid.X,mid.Y)
    line.Size=UDim2.fromOffset(delta.Magnitude,2)
    line.Rotation=math.deg(math.atan2(delta.Y,delta.X))
    line.Visible=true
   end
  end
 end
end)
