local P=game:GetService("Players")
local U=game:GetService("UserInputService")
local R=game:GetService("RunService")
local me=P.LocalPlayer
local on=false
local fov,smooth,pred=120,.25,.12
local aim,menu=Enum.KeyCode.Q,Enum.KeyCode.Insert
local waiting
local gui=Instance.new("ScreenGui")
gui.Name="GojoPvPAim"
gui.ResetOnSpawn=false
gui.Parent=me:WaitForChild("PlayerGui")
local frame=Instance.new("Frame",gui)
frame.Size=UDim2.fromOffset(240,260)
frame.Position=UDim2.fromOffset(30,150)
frame.BackgroundColor3=Color3.fromRGB(20,20,28)
frame.Active=true
frame.Draggable=true
Instance.new("UICorner",frame)
local title=Instance.new("TextLabel",frame)
title.Size=UDim2.new(1,0,0,32)
title.BackgroundTransparency=1
title.Text="GOJO | PvP AIM"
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
button("FOV: 120",140,function(b) fov=fov+30 if fov>300 then fov=60 end b.Text="FOV: "..fov end)
button("Suavidade: 25%",175,function(b) smooth=smooth+.15 if smooth>1 then smooth=.1 end b.Text="Suavidade: "..math.floor(smooth*100).."%" end)
button("Minimizar",210,function() frame.Visible=false end)
U.InputBegan:Connect(function(i,processed)
 if processed or i.UserInputType~=Enum.UserInputType.Keyboard then return end
 if waiting then
  if waiting=="aim" and i.KeyCode~=menu then aim=i.KeyCode elseif waiting=="menu" and i.KeyCode~=aim then menu=i.KeyCode end
  ab.Text="Tecla Aimbot: "..aim.Name
  mb.Text="Tecla Menu: "..menu.Name
  waiting=nil
 elseif i.KeyCode==aim then on=not on toggle.Text=on and "Aimbot: ON" or "Aimbot: OFF"
 elseif i.KeyCode==menu then frame.Visible=not frame.Visible end
end)
R:BindToRenderStep("GojoAim",Enum.RenderPriority.Camera.Value+1,function()
 if not on then return end
 local c=workspace.CurrentCamera
 if not c then return end
 local best,dist=nil,fov
 local center=c.ViewportSize/2
 local params=RaycastParams.new()
 params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances=me.Character and {me.Character} or {}
 for _,p in ipairs(P:GetPlayers()) do
  if p~=me then
   local ch=p.Character
   local h=ch and ch:FindFirstChildOfClass("Humanoid")
   local root=ch and ch:FindFirstChild("HumanoidRootPart")
   if h and h.Health>0 and root then
    local v,visible=c:WorldToViewportPoint(root.Position)
    local d=(Vector2.new(v.X,v.Y)-center).Magnitude
    if visible and d<dist then
     local hit=workspace:Raycast(c.CFrame.Position,root.Position-c.CFrame.Position,params)
     if not hit or hit.Instance:IsDescendantOf(ch) then best,dist=root,d end
    end
   end
  end
 end
 if best then c.CFrame=c.CFrame:Lerp(CFrame.lookAt(c.CFrame.Position,best.Position+best.AssemblyLinearVelocity*pred),smooth) end
end)
