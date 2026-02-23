-- SAB Spawner - Steal a Brainrot
-- Right Ctrl to toggle GUI

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local Char = LP.Character or LP.CharacterAdded:Wait()
local HRP = Char:WaitForChild("HumanoidRootPart")

LP.CharacterAdded:Connect(function(c)
	Char = c
	HRP = c:WaitForChild("HumanoidRootPart")
end)

local STYLE = {
	bgDark = Color3.fromRGB(16, 16, 20),
	bgMid = Color3.fromRGB(20, 20, 26),
	bgCard = Color3.fromRGB(26, 26, 32),
	bgInput = Color3.fromRGB(30, 30, 38),
	accent = Color3.fromRGB(80, 50, 180),
	accentDim = Color3.fromRGB(50, 35, 90),
	textPrimary = Color3.fromRGB(200, 180, 255),
	textSecondary = Color3.fromRGB(120, 120, 140),
	textMuted = Color3.fromRGB(80, 80, 100),
	success = Color3.fromRGB(100, 255, 140),
	warning = Color3.fromRGB(255, 200, 0),
	error = Color3.fromRGB(255, 80, 80),
	glow = Color3.fromRGB(80, 50, 180),
	radius = 10,
	radiusSm = 4,
}

local function corner(obj, r) Instance.new("UICorner", obj).CornerRadius = UDim.new(0, r or 4) end
local function stroke(obj, col) local s = Instance.new("UIStroke", obj) s.Color = col or STYLE.glow s.Thickness = 1.5 end

local GUI_NAME = "SabSpawner_" .. math.random(10000, 99999)
pcall(function()
	for _, g in pairs(game.CoreGui:GetChildren()) do
		if g:IsA("ScreenGui") and string.find(g.Name, "SabSpawner_") then g:Destroy() end
	end
end)

local BRAINROTS = {
	{name = "Strawberry Elephant", rarity = "OG", income = "750M/s"},
	{name = "Meowl", rarity = "OG", income = "500M/s"},
	{name = "Skibidi Toilet", rarity = "OG", income = "400M/s"},
	{name = "Hydra Dragon Cannelloni", rarity = "Secret", income = "350M/s"},
	{name = "Headless Horseman", rarity = "Secret", income = "325M/s"},
	{name = "Dragon Gingerini", rarity = "Secret", income = "300M/s"},
	{name = "Cerberus", rarity = "Secret", income = "175M/s"},
	{name = "Noobini Pizzanini", rarity = "Common", income = "1/s"},
	{name = "Lirili Larila", rarity = "Common", income = "3/s"},
	{name = "Tim Cheese", rarity = "Common", income = "5/s"},
	{name = "FluriFlura", rarity = "Common", income = "7/s"},
	{name = "Svinina Bombardino", rarity = "Common", income = "10/s"},
	{name = "Pipi Kiwi", rarity = "Common", income = "13/s"},
}

local RARITY_COLORS = {
	["OG"] = Color3.fromRGB(255, 215, 0),
	["Secret"] = Color3.fromRGB(200, 50, 255),
	["Brainrot God"] = Color3.fromRGB(255, 80, 80),
	["Mythic"] = Color3.fromRGB(255, 50, 150),
	["Legendary"] = Color3.fromRGB(255, 170, 0),
	["Epic"] = Color3.fromRGB(160, 60, 255),
	["Rare"] = Color3.fromRGB(0, 150, 255),
	["Common"] = Color3.fromRGB(160, 160, 160),
}

local function normalizeName(s)
	return string.lower(string.gsub(s or "", "%s+", ""))
end

local function nameMatches(a, b)
	return normalizeName(a) == normalizeName(b) or string.find(normalizeName(a), normalizeName(b), 1, true)
end

local function getFolder()
	for _, m in pairs({"Mold", "mold"}) do
		local mold = ReplicatedStorage:FindFirstChild(m)
		if mold then
			for _, mn in pairs({"Models", "models"}) do
				local models = mold:FindFirstChild(mn)
				if models then
					local animals = models:FindFirstChild("Animals") or models:FindFirstChild("animals")
					if animals then return animals end
				end
			end
		end
	end
	return nil
end

local function findTemplate(itemName)
	local folder = getFolder()
	if folder then
		local t = folder:FindFirstChild(itemName)
		if t then return t end
		for _, obj in pairs(folder:GetChildren()) do
			if nameMatches(obj.Name, itemName) then return obj end
		end
	end
	for _, obj in pairs(ReplicatedStorage:GetDescendants()) do
		if (obj:IsA("Model") or obj:IsA("BasePart")) and nameMatches(obj.Name, itemName) then
			if obj:IsA("Model") and obj:FindFirstChildOfClass("BasePart") then return obj end
			if obj:IsA("BasePart") then return obj end
		end
	end
	for _, obj in pairs(workspace:GetDescendants()) do
		if obj:IsA("Model") and obj:FindFirstChildOfClass("BasePart") and nameMatches(obj.Name, itemName) then
			return obj
		end
	end
	return nil
end

local function findMyBase()
	for _, obj in pairs(workspace:GetChildren()) do
		if string.find(obj.Name, LP.Name) then return obj end
	end
	return nil
end

local function findSpawnPoint(base)
	if not base then return nil end
	for _, obj in pairs(base:GetDescendants()) do
		if obj:IsA("BasePart") and (string.find(obj.Name:lower(), "gate") or string.find(obj.Name:lower(), "conveyor") or string.find(obj.Name:lower(), "spawn")) then
			return obj.CFrame
		end
	end
	return nil
end

local Gui = Instance.new("ScreenGui")
Gui.Name = GUI_NAME
Gui.ResetOnSpawn = false
Gui.Parent = game.CoreGui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 340, 0, 480)
Main.Position = UDim2.new(0.5, -170, 0.5, -240)
Main.BackgroundColor3 = STYLE.bgDark
Main.BorderSizePixel = 0
Main.Parent = Gui
corner(Main, STYLE.radius)
stroke(Main)

local Bar = Instance.new("Frame")
Bar.Size = UDim2.new(1, 0, 0, 34)
Bar.BackgroundColor3 = STYLE.bgMid
Bar.BorderSizePixel = 0
Bar.Parent = Main
corner(Bar, STYLE.radius)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -110, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "SAB Spawner"
TitleLabel.TextColor3 = STYLE.textPrimary
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Bar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 26)
CloseBtn.Position = UDim2.new(1, -32, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(140, 30, 30)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 12
CloseBtn.Parent = Bar
corner(CloseBtn)
CloseBtn.MouseButton1Click:Connect(function() Gui:Destroy() end)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 26)
MinBtn.Position = UDim2.new(1, -64, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
MinBtn.Text = "-"
MinBtn.TextColor3 = STYLE.textPrimary
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 16
MinBtn.Parent = Bar
corner(MinBtn)

local dragging, dragInput, dragStart, startPos
Bar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = Main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then dragging = false end
		end)
	end
end)
Bar.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input == dragInput then
		local d = input.Position - dragStart
		Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
	end
end)

local minimized = false
MinBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	for _, c in pairs(Main:GetChildren()) do
		if c ~= Bar and c:IsA("GuiObject") then c.Visible = not minimized end
	end
	Main.Size = minimized and UDim2.new(0, 340, 0, 34) or UDim2.new(0, 340, 0, 480)
	MinBtn.Text = minimized and "+" or "-"
end)

local Search = Instance.new("TextBox")
Search.Size = UDim2.new(1, -16, 0, 28)
Search.Position = UDim2.new(0, 8, 0, 44)
Search.BackgroundColor3 = STYLE.bgInput
Search.BorderSizePixel = 0
Search.PlaceholderText = "Search brainrots..."
Search.PlaceholderColor3 = STYLE.textMuted
Search.TextColor3 = STYLE.textPrimary
Search.Font = Enum.Font.Gotham
Search.TextSize = 12
Search.ClearTextOnFocus = false
Search.Parent = Main
corner(Search)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -16, 0, 340)
Scroll.Position = UDim2.new(0, 8, 0, 78)
Scroll.BackgroundColor3 = STYLE.bgMid
Scroll.BorderSizePixel = 0
Scroll.ScrollBarThickness = 3
Scroll.ScrollBarImageColor3 = STYLE.accent
Scroll.Parent = Main
corner(Scroll)
Instance.new("UIListLayout", Scroll).Padding = UDim.new(0, 2)
local scrollPad = Instance.new("UIPadding", Scroll)
scrollPad.PaddingTop = UDim.new(0, 3)
scrollPad.PaddingLeft = UDim.new(0, 3)
scrollPad.PaddingRight = UDim.new(0, 3)

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, -16, 0, 18)
Status.Position = UDim2.new(0, 8, 1, -26)
Status.BackgroundTransparency = 1
Status.Text = "Ready"
Status.TextColor3 = STYLE.textSecondary
Status.Font = Enum.Font.Gotham
Status.TextSize = 10
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Main

local SpawnBtn = Instance.new("TextButton")
SpawnBtn.Size = UDim2.new(1, -16, 0, 32)
SpawnBtn.Position = UDim2.new(0, 8, 1, -62)
SpawnBtn.BackgroundColor3 = STYLE.accent
SpawnBtn.Text = "SPAWN SELECTED"
SpawnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
SpawnBtn.Font = Enum.Font.GothamBold
SpawnBtn.TextSize = 13
SpawnBtn.Parent = Main
corner(SpawnBtn)

local function trySpawn(itemName)
	if not itemName or itemName == "" then
		Status.Text = "Nothing selected!"
		Status.TextColor3 = STYLE.error
		return
	end
	Status.Text = "Spawning: " .. itemName
	Status.TextColor3 = STYLE.warning

	if not Char or not Char.Parent then
		Char = LP.Character or LP.CharacterAdded:Wait()
		HRP = Char:WaitForChild("HumanoidRootPart", 5)
	end

	local template = findTemplate(itemName)
	if not template then
		Status.Text = "Template not found: " .. itemName
		Status.TextColor3 = STYLE.error
		return
	end

	local ok, err = pcall(function()
		local clone = template:Clone()
		for _, s in pairs(clone:GetDescendants()) do
			if s:IsA("Script") then s:Destroy() end
		end
		local base = findMyBase()
		local parent = base or workspace
		local part = clone:FindFirstChildOfClass("BasePart") or (clone:IsA("Model") and clone.PrimaryPart)
		local pos = HRP and (HRP.CFrame * CFrame.new(0, 2, -6)) or CFrame.new(0, 5, 0)
		local spawnCf = findSpawnPoint(base)
		if spawnCf then pos = spawnCf * CFrame.new(0, 1, 0) end
		if part then
			if clone:IsA("Model") and clone.PrimaryPart then
				clone:SetPrimaryPartCFrame(pos)
			else
				part.CFrame = pos
			end
		end
		clone.Parent = parent
		for _, p in pairs(clone:GetDescendants()) do
			if p:IsA("BasePart") then p.Anchored = true p.CanCollide = false end
		end
	end)

	if not ok then
		Status.Text = "Error: " .. tostring(err):sub(1, 40)
		Status.TextColor3 = STYLE.error
		return
	end
	Status.Text = "Spawned: " .. itemName
	Status.TextColor3 = STYLE.success
end

local selected = nil

local function renderList(filter)
	for _, c in pairs(Scroll:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	selected = nil
	local f = filter and string.lower(filter) or ""

	for _, b in pairs(BRAINROTS) do
		if f == "" or string.find(string.lower(b.name), f, 1, true) or string.find(string.lower(b.rarity), f, 1, true) then
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -4, 0, 32)
			row.BackgroundColor3 = STYLE.bgCard
			row.BorderSizePixel = 0
			row.Parent = Scroll
			corner(row)

			local dot = Instance.new("Frame")
			dot.Size = UDim2.new(0, 4, 0, 20)
			dot.Position = UDim2.new(0, 4, 0.5, -10)
			dot.BackgroundColor3 = RARITY_COLORS[b.rarity] or STYLE.textSecondary
			dot.BorderSizePixel = 0
			dot.Parent = row
			Instance.new("UICorner", dot).CornerRadius = UDim.new(0, 2)

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Size = UDim2.new(1, -110, 1, 0)
			nameLabel.Position = UDim2.new(0, 14, 0, 0)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Text = b.name
			nameLabel.TextColor3 = Color3.fromRGB(220, 210, 240)
			nameLabel.Font = Enum.Font.Gotham
			nameLabel.TextSize = 11
			nameLabel.TextXAlignment = Enum.TextXAlignment.Left
			nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			nameLabel.Parent = row

			local infoLabel = Instance.new("TextLabel")
			infoLabel.Size = UDim2.new(0, 100, 1, 0)
			infoLabel.Position = UDim2.new(1, -104, 0, 0)
			infoLabel.BackgroundTransparency = 1
			infoLabel.Text = b.income
			infoLabel.TextColor3 = RARITY_COLORS[b.rarity] or STYLE.textSecondary
			infoLabel.Font = Enum.Font.Code
			infoLabel.TextSize = 10
			infoLabel.TextXAlignment = Enum.TextXAlignment.Right
			infoLabel.Parent = row

			local itemName = b.name
			row.MouseButton1Click:Connect(function()
				selected = itemName
				for _, r in pairs(Scroll:GetChildren()) do
					if r:IsA("Frame") then r.BackgroundColor3 = STYLE.bgCard end
				end
				row.BackgroundColor3 = STYLE.accentDim
			end)
		end
	end
end

Search:GetPropertyChangedSignal("Text"):Connect(function() renderList(Search.Text) end)
SpawnBtn.MouseButton1Click:Connect(function() trySpawn(selected) end)
Search.FocusLost:Connect(function(enter)
	if enter and selected then trySpawn(selected) end
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then return end
	if input.KeyCode == Enum.KeyCode.RightControl then
		Main.Visible = not Main.Visible
	end
end)

renderList()
