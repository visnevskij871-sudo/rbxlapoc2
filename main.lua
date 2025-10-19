-- ==============================================================
-- 🌪️ NDS CHEATS • v2.1 (Cyberpunk UI)
-- 🔒 Official Channel: https://t.me/rbxlcheats
-- ⚠️ All scripts are from public sources. We are not responsible for their use.
-- ==============================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

-- ==================== KEY SYSTEM ====================
local KeySystem = {
	_validKey = "NDS-SURVIVAL-FREE",
	_activated = false
}

function KeySystem:Validate(inputKey)
	if self._activated then return true end
	if inputKey == self._validKey then
		self._activated = true
		return true, "✅ ACTIVATED!"
	else
		return false, "❌ INVALID KEY!"
	end
end

function KeySystem:IsValid()
	return self._activated
end

-- ==================== ANTI-BAN ====================
local AntiBan = {
	_lastUpdate = tick(),
	_safeActions = 0,
	_randomDelays = true,
	_protectionEnabled = true
}

function AntiBan:SimulateHumanBehavior()
	if not self._protectionEnabled then return end
	if self._randomDelays and math.random(1, 100) < 25 then
		wait(math.random(0.05, 0.2))
	end
	local currentTime = tick()
	if currentTime - self._lastUpdate < 0.08 then
		self._safeActions = self._safeActions + 1
		if self._safeActions > 10 then
			wait(0.15)
		end
	else
		self._safeActions = 0
	end
	self._lastUpdate = currentTime
end

function AntiBan:ProtectScript()
	pcall(function()
		script.Name = HttpService:GenerateGUID(false)
		getfenv(0).debug = nil
	end)
end

-- ==================== MAIN TOOL ====================
local NDSTool = {
	Version = "v2.1",
	ESPEnabled = false,
	FlyEnabled = false,
	NoClipEnabled = false,
	JumpBoostEnabled = false,

	MaxESPDistance = 1500,
	ESPElements = {},
	BodyVelocity = nil,
	JumpPowerOriginal = nil,
	Connections = {},
	GUIInitialized = false
}

-- ==================== ESP ====================
function NDSTool:ToggleESP()
	if not KeySystem:IsValid() then return end
	self.ESPEnabled = not self.ESPEnabled
	if self.ESPEnabled then
		self.Connections.esp = RunService.RenderStepped:Connect(function()
			AntiBan:SimulateHumanBehavior()
			self:UpdateESP()
		end)
	else
		if self.Connections.esp then
			self.Connections.esp:Disconnect()
			self.Connections.esp = nil
		end
		self:ClearESP()
	end
end

function NDSTool:UpdateESP()
	local playerCharacter = player.Character
	if not playerCharacter then return end
	local playerRoot = playerCharacter:FindFirstChild("HumanoidRootPart")
	if not playerRoot then return end

	for _, otherPlayer in pairs(Players:GetPlayers()) do
		if otherPlayer ~= player then
			local character = otherPlayer.Character
			if character then
				self:CreateOrUpdateESP(otherPlayer, character, playerRoot)
			end
		end
	end

	for otherPlayer, elements in pairs(self.ESPElements) do
		if not otherPlayer or not otherPlayer.Character then
			if elements.billboard and elements.billboard.Parent then elements.billboard:Destroy() end
			self.ESPElements[otherPlayer] = nil
		end
	end
end

function NDSTool:CreateOrUpdateESP(otherPlayer, character, playerRoot)
	if not otherPlayer or not character or not playerRoot then return end

	local rootPart = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChild("Humanoid")
	if not rootPart or not humanoid or not humanoid.Health then return end

	local distance = (playerRoot.Position - rootPart.Position).Magnitude
	if distance > self.MaxESPDistance then
		if self.ESPElements[otherPlayer] and self.ESPElements[otherPlayer].billboard then
			self.ESPElements[otherPlayer].billboard:Destroy()
			self.ESPElements[otherPlayer] = nil
		end
		return
	end

	local espData = self.ESPElements[otherPlayer]
	if not espData or not espData.billboard or not espData.billboard.Parent then
		local billboard = Instance.new("BillboardGui")
		billboard.Name = "NDS_ESP"
		billboard.Size = UDim2.new(0, 160, 0, 50)
		billboard.StudsOffset = Vector3.new(0, 3.5, 0)
		billboard.AlwaysOnTop = true
		billboard.LightInfluence = 0
		billboard.ResetOnSpawn = false
		billboard.Adornee = rootPart
		billboard.Parent = character

		local bg = Instance.new("Frame")
		bg.Size = UDim2.new(1, 0, 1, 0)
		bg.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
		bg.BackgroundTransparency = 0.7
		bg.BorderSizePixel = 0
		bg.Parent = billboard

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, 0, 0, 20)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Text = otherPlayer.Name
		nameLabel.TextColor3 = Color3.fromRGB(0, 245, 212)
		nameLabel.TextSize = 11
		nameLabel.Font = Enum.Font.SourceSansSemibold
		nameLabel.Parent = billboard

		local infoLabel = Instance.new("TextLabel")
		infoLabel.Name = "Info"
		infoLabel.Size = UDim2.new(1, 0, 0, 22)
		infoLabel.Position = UDim2.new(0, 0, 0, 22)
		infoLabel.BackgroundTransparency = 1
		infoLabel.TextColor3 = Color3.fromRGB(220, 240, 255)
		infoLabel.TextSize = 10
		infoLabel.Font = Enum.Font.SourceSans
		infoLabel.Parent = billboard

		self.ESPElements[otherPlayer] = { billboard = billboard, infoLabel = infoLabel }
	end

	local health = math.floor(humanoid.Health)
	local infoLabel = self.ESPElements[otherPlayer].infoLabel
	if infoLabel then
		infoLabel.Text = string.format("❤️ %d HP | 📏 %d m", health, math.floor(distance))
		infoLabel.TextColor3 = health < 40 and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(70, 255, 100)
	end
end

function NDSTool:ClearESP()
	for _, data in pairs(self.ESPElements) do
		if data.billboard and data.billboard.Parent then data.billboard:Destroy() end
	end
	self.ESPElements = {}
end

-- ==================== FLY ====================
function NDSTool:ToggleFly()
	if not KeySystem:IsValid() then return end
	self.FlyEnabled = not self.FlyEnabled
	local character = player.Character
	if not character then return end
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return end

	if self.FlyEnabled then
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid.PlatformStand = true end

		self.BodyVelocity = Instance.new("BodyVelocity")
		self.BodyVelocity.Velocity = Vector3.zero
		self.BodyVelocity.MaxForce = Vector3.new(50000, 50000, 50000)
		self.BodyVelocity.Parent = rootPart

		self.Connections.fly = RunService.RenderStepped:Connect(function()
			if not self.FlyEnabled or not rootPart.Parent then
				self:ToggleFly()
				return
			end

			local cam = workspace.CurrentCamera
			if not cam then return end

			local dir = Vector3.zero
			local speed = 120

			if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end

			if dir.Magnitude > 0 then dir = dir.Unit * speed end
			self.BodyVelocity.Velocity = dir
		end)
	else
		if self.BodyVelocity then
			self.BodyVelocity:Destroy()
			self.BodyVelocity = nil
		end
		if self.Connections.fly then
			self.Connections.fly:Disconnect()
			self.Connections.fly = nil
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then humanoid.PlatformStand = false end
	end
end

-- ==================== NOCLIP ====================
function NDSTool:ToggleNoClip()
	if not KeySystem:IsValid() then return end
	self.NoClipEnabled = not self.NoClipEnabled
	if self.NoClipEnabled then
		self.Connections.noclip = RunService.RenderStepped:Connect(function()
			local char = player.Character
			if char then
				for _, part in pairs(char:GetDescendants()) do
					if part:IsA("BasePart") then
						part.CanCollide = false
					end
				end
			end
		end)
	else
		if self.Connections.noclip then
			self.Connections.noclip:Disconnect()
			self.Connections.noclip = nil
		end
		local char = player.Character
		if char then
			for _, part in pairs(char:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanCollide = true
				end
			end
		end
	end
end

-- ==================== SUPER JUMP ====================
function NDSTool:ToggleJumpBoost()
	if not KeySystem:IsValid() then return end
	self.JumpBoostEnabled = not self.JumpBoostEnabled
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	if self.JumpBoostEnabled then
		self.JumpPowerOriginal = humanoid.JumpPower
		humanoid.JumpPower = 150
	else
		if self.JumpPowerOriginal then
			humanoid.JumpPower = self.JumpPowerOriginal
			self.JumpPowerOriginal = nil
		end
	end
end

-- ==================== DRAGGABLE UI ====================
local function makeDraggable(frame, dragBar)
	local dragging = false
	local dragStart = nil
	local startPos = nil

	dragBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = UserInputService:GetMouseLocation()
			startPos = frame.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement and dragging then
			local delta = UserInputService:GetMouseLocation() - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
end

-- ==================== CYBERPUNK UI ====================
function NDSTool:CreateModernUI()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "NDS_Cheats_UI"
	screenGui.Parent = player:WaitForChild("PlayerGui")
	screenGui.ResetOnSpawn = false
	screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	local main = Instance.new("Frame")
	main.Size = UDim2.new(0, 620, 0, 340)
	main.Position = UDim2.new(0.5, -310, 0.1, 0)
	main.BackgroundColor3 = Color3.fromRGB(15, 15, 21)
	main.BorderColor3 = Color3.fromRGB(0, 245, 212)
	main.BorderSizePixel = 1
	main.Visible = false
	main.Parent = screenGui

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 32)
	topBar.Position = UDim2.new(0, 0, 0, 0)
	topBar.BackgroundColor3 = Color3.fromRGB(10, 10, 16)
	topBar.BorderSizePixel = 0
	topBar.Parent = main

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(0, 400, 1, 0)
	title.Position = UDim2.new(0, 12, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = "⚡ NDS CHEATS • v2.1"
	title.TextColor3 = Color3.fromRGB(0, 245, 212)
	title.TextSize = 16
	title.Font = Enum.Font.SourceSansSemibold
	title.Parent = topBar

	local tg = Instance.new("TextLabel")
	tg.Size = UDim2.new(0, 160, 1, 0)
	tg.Position = UDim2.new(0.5, -80, 0, 0)
	tg.BackgroundTransparency = 1
	tg.Text = "t.me/rbxlcheats"
	tg.TextColor3 = Color3.fromRGB(100, 200, 255)
	tg.TextSize = 11
	tg.Font = Enum.Font.SourceSansSemibold
	tg.Parent = topBar

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 28, 0, 24)
	closeBtn.Position = UDim2.new(1, -30, 0.5, -12)
	closeBtn.Text = "✕"
	closeBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
	closeBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
	closeBtn.TextSize = 18
	closeBtn.Font = Enum.Font.SourceSansBold
	closeBtn.BorderSizePixel = 0
	closeBtn.Parent = topBar

	makeDraggable(main, topBar)

	local tabs = Instance.new("Frame")
	tabs.Size = UDim2.new(1, -20, 0, 30)
	tabs.Position = UDim2.new(0, 10, 0, 40)
	tabs.BackgroundTransparency = 1
	tabs.Parent = main

	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, -20, 0, 240)
	content.Position = UDim2.new(0, 10, 0, 75)
	content.BackgroundTransparency = 1
	content.Parent = main

	local mainTab = self:CreateCyberTab("MAIN", 0, tabs, true)
	local visualTab = self:CreateCyberTab("VISUAL", 1, tabs, false)
	local moveTab = self:CreateCyberTab("MOVEMENT", 2, tabs, false)

	local mainContent = self:CreateMainTab(content)
	local visualContent = self:CreateVisualTab(content)
	local moveContent = self:CreateMovementTab(content)

	mainContent.Visible = true
	visualContent.Visible = false
	moveContent.Visible = false

	local function hoverEffect(btn, normal, hover)
		btn.MouseEnter:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = hover}):Play()
		end)
		btn.MouseLeave:Connect(function()
			TweenService:Create(btn, TweenInfo.new(0.12), {BackgroundColor3 = normal}):Play()
		end)
	end

	hoverEffect(closeBtn, Color3.fromRGB(30,30,40), Color3.fromRGB(50,30,30))

	mainTab.MouseButton1Click:Connect(function()
		self:SwitchCyberTab(mainTab, mainContent, {visualTab, moveTab}, {visualContent, moveContent})
	end)
	visualTab.MouseButton1Click:Connect(function()
		self:SwitchCyberTab(visualTab, visualContent, {mainTab, moveTab}, {mainContent, moveContent})
	end)
	moveTab.MouseButton1Click:Connect(function()
		self:SwitchCyberTab(moveTab, moveContent, {mainTab, visualTab}, {mainContent, visualContent})
	end)

	closeBtn.MouseButton1Click:Connect(function()
		screenGui:Destroy()
	end)

	UserInputService.InputBegan:Connect(function(input, gp)
		if not gp and input.KeyCode == Enum.KeyCode.Insert then
			main.Visible = not main.Visible
		end
	end)

	self.MainGUI = main
end

function NDSTool:CreateCyberTab(name, index, parent, active)
	local tab = Instance.new("TextButton")
	tab.Size = UDim2.new(0.32, -5, 1, 0)
	tab.Position = UDim2.new(0.333 * index, 0, 0, 0)
	tab.Text = name
	tab.BackgroundColor3 = active and Color3.fromRGB(0, 40, 50) or Color3.fromRGB(20, 20, 30)
	tab.BorderColor3 = active and Color3.fromRGB(0, 245, 212) or Color3.fromRGB(50, 50, 70)
	tab.BorderSizePixel = 1
	tab.TextColor3 = active and Color3.fromRGB(0, 245, 212) or Color3.fromRGB(180, 220, 255)
	tab.TextSize = 12
	tab.Font = Enum.Font.SourceSansSemibold
	tab.Parent = parent

	tab.MouseEnter:Connect(function()
		if not active then
			TweenService:Create(tab, TweenInfo.new(0.15), {
				BackgroundColor3 = Color3.fromRGB(30, 30, 45),
				BorderColor3 = Color3.fromRGB(100, 200, 255)
			}):Play()
		end
	end)
	tab.MouseLeave:Connect(function()
		if not active then
			TweenService:Create(tab, TweenInfo.new(0.15), {
				BackgroundColor3 = Color3.fromRGB(20, 20, 30),
				BorderColor3 = Color3.fromRGB(50, 50, 70)
			}):Play()
		end
	end)

	return tab
end

function NDSTool:SwitchCyberTab(activeTab, activeContent, otherTabs, otherContents)
	for i, tab in ipairs(otherTabs) do
		tab.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
		tab.BorderColor3 = Color3.fromRGB(50, 50, 70)
		tab.TextColor3 = Color3.fromRGB(180, 220, 255)
		otherContents[i].Visible = false
	end
	activeTab.BackgroundColor3 = Color3.fromRGB(0, 40, 50)
	activeTab.BorderColor3 = Color3.fromRGB(0, 245, 212)
	activeTab.TextColor3 = Color3.fromRGB(0, 245, 212)
	activeContent.Visible = true
end

function NDSTool:CreateMainTab(parent)
	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, 0, 1, 0)
	content.BackgroundTransparency = 1
	content.Parent = parent

	local keyInput = Instance.new("TextBox")
	keyInput.Size = UDim2.new(0.55, 0, 0, 34)
	keyInput.Position = UDim2.new(0.22, 0, 0, 20)
	keyInput.PlaceholderText = "Enter activation key..."
	keyInput.Text = ""
	keyInput.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	keyInput.BorderColor3 = Color3.fromRGB(60, 60, 80)
	keyInput.BorderSizePixel = 1
	keyInput.TextColor3 = Color3.fromRGB(220, 240, 255)
	keyInput.Font = Enum.Font.SourceSansSemibold
	keyInput.Parent = content

	local activateBtn = Instance.new("TextButton")
	activateBtn.Size = UDim2.new(0.28, 0, 0, 34)
	activateBtn.Position = UDim2.new(0.68, 0, 0, 20)
	activateBtn.Text = "⚡ ACTIVATE"
	activateBtn.BackgroundColor3 = Color3.fromRGB(0, 50, 60)
	activateBtn.BorderColor3 = Color3.fromRGB(0, 200, 255)
	activateBtn.BorderSizePixel = 1
	activateBtn.TextColor3 = Color3.fromRGB(200, 255, 255)
	activateBtn.TextSize = 12
	activateBtn.Font = Enum.Font.SourceSansBold
	activateBtn.Parent = content

	local infoLabel = Instance.new("TextLabel")
	infoLabel.Size = UDim2.new(1, -20, 0, 160)
	infoLabel.Position = UDim2.new(0, 10, 0, 70)
	infoLabel.BackgroundTransparency = 1
	infoLabel.Text = "NDS CHEATS — Natural Disaster Survival\n\n📢 Get your key on Telegram:\nhttps://t.me/rbxlcheats\n\n⚡ Features:\n• Player ESP (up to 1500m)\n• Flight during disasters\n• NoClip through obstacles\n• Super Jump for quick escapes\n\n🛡️ Anti-ban v2.1 enabled\n\n⌨️ Insert — Open/Close menu"
	infoLabel.TextColor3 = Color3.fromRGB(180, 220, 250)
	infoLabel.TextSize = 12
	infoLabel.Font = Enum.Font.SourceSans
	infoLabel.TextXAlignment = Enum.TextXAlignment.Left
	infoLabel.TextYAlignment = Enum.TextYAlignment.Top
	infoLabel.Parent = content

	activateBtn.MouseButton1Click:Connect(function()
		local key = keyInput.Text:upper():gsub("%s+", "")
		if key == "" then return end
		local success, message = KeySystem:Validate(key)
		if success then
			keyInput.Visible = false
			activateBtn.Visible = false
			infoLabel.Text = "✅ " .. message .. "\n\n⚡ All features unlocked!\n\n🌪️ NDS CHEATS • v2.1\n📢 t.me/rbxlcheats\n🛡️ Anti-ban active"
		else
			infoLabel.Text = "❌ " .. message .. "\n\n📢 Get your key on Telegram:\nhttps://t.me/rbxlcheats"
		end
	end)

	return content
end

function NDSTool:CreateVisualTab(parent)
	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, 0, 1, 0)
	content.BackgroundTransparency = 1
	content.Parent = parent

	self:CreateFeatureButton("🔴 Player ESP (1500m)", "Show name, HP, and distance", 10, 10, content, function()
		self:ToggleESP()
	end)

	return content
end

function NDSTool:CreateMovementTab(parent)
	local content = Instance.new("Frame")
	content.Size = UDim2.new(1, 0, 1, 0)
	content.BackgroundTransparency = 1
	content.Parent = parent

	self:CreateFeatureButton("🦅 Flight", "Fly to avoid disasters", 10, 10, content, function()
		self:ToggleFly()
	end)

	self:CreateFeatureButton("👻 NoClip", "Walk through walls & terrain", 10, 60, content, function()
		self:ToggleNoClip()
	end)

	self:CreateFeatureButton("🦘 Super Jump", "Jump 3x higher for escapes", 10, 110, content, function()
		self:ToggleJumpBoost()
	end)

	return content
end

function NDSTool:CreateFeatureButton(name, desc, x, y, parent, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.45, 0, 0, 38)
	btn.Position = UDim2.new(0, x, 0, y)
	btn.Text = name
	btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
	btn.BorderColor3 = Color3.fromRGB(60, 60, 80)
	btn.BorderSizePixel = 1
	btn.TextColor3 = Color3.fromRGB(220, 240, 255)
	btn.TextSize = 12
	btn.Font = Enum.Font.SourceSansSemibold
	btn.Parent = parent

	btn.MouseEnter:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), {
			BackgroundColor3 = Color3.fromRGB(35, 35, 50),
			BorderColor3 = Color3.fromRGB(0, 200, 255)
		}):Play()
	end)

	btn.MouseLeave:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), {
			BackgroundColor3 = Color3.fromRGB(25, 25, 35),
			BorderColor3 = Color3.fromRGB(60, 60, 80)
		}):Play()
	end)

	btn.MouseButton1Click:Connect(callback)

	local descLabel = Instance.new("TextLabel")
	descLabel.Size = UDim2.new(1, 0, 0, 12)
	descLabel.Position = UDim2.new(0, 0, 1, -12)
	descLabel.BackgroundTransparency = 1
	descLabel.Text = desc
	descLabel.TextColor3 = Color3.fromRGB(140, 200, 230)
	descLabel.TextSize = 9
	descLabel.Font = Enum.Font.SourceSans
	descLabel.Parent = btn

	return btn
end

-- ==================== INIT ====================
AntiBan:ProtectScript()

local function init()
	if NDSTool.GUIInitialized then return end
	NDSTool.GUIInitialized = true
	NDSTool:CreateModernUI()
end

if player.Character then
	init()
else
	player.CharacterAdded:Connect(init)
end

print("✅ NDS CHEATS • v2.1 loaded!")
print("📢 Official Channel: https://t.me/rbxlcheats")
print("🔑 Key: NDS-SURVIVAL-FREE")
print("🛡️ Anti-ban & optimizations enabled")
print("⌨️ Press Insert to open menu")
