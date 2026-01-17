--// SERVICES
local Players = game:GetService("Players")
local lp = Players.LocalPlayer
local UIS = game:GetService("UserInputService")

--// CONTROLE
local MAX_DRAW = nil
local active = false
local autoObby = false
local autoObbyThread = nil

--// FUNÇÃO APLICAR
local function applyValue(value)
	MAX_DRAW = value
	active = true
	lp:SetAttribute("MaxLead", MAX_DRAW)
end

--// PROTEÇÃO (SÓ ATIVA DEPOIS DO BOTÃO)
lp:GetAttributeChangedSignal("MaxLead"):Connect(function()
	if active and lp:GetAttribute("MaxLead") < MAX_DRAW then
		lp:SetAttribute("MaxLead", MAX_DRAW)
	end
end)

local function getStarCFrame()
	if workspace:FindFirstChild("Star") then
		local star = workspace.Star
		if star:FindFirstChild("Star") then
			return star.Star.CFrame
		elseif star:IsA("BasePart") then
			return star.CFrame
		end
	end
	return nil
end

local function startAutoObby()
	if autoObbyThread then return end

	autoObbyThread = task.spawn(function()
		while autoObby do
			task.wait(1)

			local char = lp.Character or lp.CharacterAdded:Wait()
			local hrp = char:WaitForChild("HumanoidRootPart", 5)

			local targetCF = getStarCFrame()
			if hrp and targetCF then
				hrp.CFrame = targetCF + Vector3.new(0, 3, 0)
			end
		end
	end)
end

local function stopAutoObby()
	autoObby = false
	autoObbyThread = nil
end

--// GUI
local gui = Instance.new("ScreenGui")
gui.Name = "MaxDrawGui"
gui.ResetOnSpawn = false
gui.Parent = lp:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromScale(0.30, 0.40)
frame.Position = UDim2.fromScale(0.34, 0.50)
frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
frame.BorderSizePixel = 0
frame.Active = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,16)

--// DRAG PC + MOBILE
local dragging, dragStart, startPos

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UIS.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
	or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

--// TÍTULO
local title = Instance.new("TextLabel", frame)
title.Size = UDim2.fromScale(1, 0.16)
title.Position = UDim2.fromScale(0, 0.00000000000001)
title.BackgroundTransparency = 1
title.Text = "Doodle Obby"
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.TextColor3 = Color3.new(1,1,1)

--// TEXTBOX
local box = Instance.new("TextBox", frame)
box.Size = UDim2.fromScale(0.8, 0.22)
box.Position = UDim2.fromScale(0.1, 0.46)
box.Text = ""
box.PlaceholderText = "Digite o valor"
box.ClearTextOnFocus = false
box.Font = Enum.Font.Gotham
box.TextScaled = true
box.TextColor3 = Color3.new(1,1,1)
box.BackgroundColor3 = Color3.fromRGB(35,35,35)
box.BorderSizePixel = 0
Instance.new("UICorner", box).CornerRadius = UDim.new(0,10)

--// BOTÃO
local button = Instance.new("TextButton", frame)
button.Size = UDim2.fromScale(0.5, 0.22)
button.Position = UDim2.fromScale(0.25, 0.73)
button.Text = "Aplicar"
button.Font = Enum.Font.GothamBold
button.TextScaled = true
button.TextColor3 = Color3.new(1,1,1)
button.BackgroundColor3 = Color3.fromRGB(45,45,45)
button.BorderSizePixel = 0
Instance.new("UICorner", button).CornerRadius = UDim.new(0,10)

local obbyBtn = Instance.new("TextButton", frame)
obbyBtn.Size = UDim2.fromScale(0.7, 0.2)
obbyBtn.Position = UDim2.fromScale(0.15, 0.19)
obbyBtn.Text = "Auto Obby: OFF"
obbyBtn.Font = Enum.Font.GothamBold
obbyBtn.TextScaled = true
obbyBtn.TextColor3 = Color3.new(1,1,1)
obbyBtn.BackgroundColor3 = Color3.fromRGB(120,40,40)
obbyBtn.BorderSizePixel = 0
Instance.new("UICorner", obbyBtn).CornerRadius = UDim.new(0,10)

obbyBtn.MouseButton1Click:Connect(function()
	autoObby = not autoObby

	if autoObby then
		obbyBtn.Text = "Auto Obby: ON"
		obbyBtn.BackgroundColor3 = Color3.fromRGB(40,120,40)
		startAutoObby()
	else
		obbyBtn.Text = "Auto Obby: OFF"
		obbyBtn.BackgroundColor3 = Color3.fromRGB(120,40,40)
		stopAutoObby()
	end
end)

--// CLICK
button.MouseButton1Click:Connect(function()
	local value = tonumber(box.Text)
	if value and value > 0 then
		applyValue(math.floor(value))
	end
end)

-- NOTIFICAÇÃO
game:GetService("StarterGui"):SetCore("SendNotification", {
    Title = "Made by Old Scripts";
    Text = "Script loaded";
    Icon = "rbxassetid://288817482"; -- icone de virus so pra dar um pouco de susto kkkk
    Duration = 6;
    Button1 = "OK";
    Callback = callback;
})

-- Somzinho de carregado
task.spawn(function()
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://3023237993"
    s.Volume = 0.4
    s.Parent = game:GetService("SoundService")
    s:Play()
    task.delay(3, function() s:Destroy() end)
end)

print("[loaded]")
