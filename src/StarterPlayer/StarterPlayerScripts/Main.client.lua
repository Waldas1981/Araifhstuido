-- Basic HUD and click-to-place controls for the tower defence prototype.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local state = ReplicatedStorage:WaitForChild("TowerDefenceState")
local remotes = ReplicatedStorage:WaitForChild("TowerDefenceRemotes")
local placeTowerRequest = remotes:WaitForChild("PlaceTowerRequest")
local placeTowerResult = remotes:WaitForChild("PlaceTowerResult")

local gui = Instance.new("ScreenGui")
gui.Name = "TowerDefenceHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Position = UDim2.fromOffset(18, 18)
panel.Size = UDim2.fromOffset(260, 160)
panel.BackgroundColor3 = Color3.fromRGB(27, 35, 48)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local function makeLabel(name, text, position, size, fontSize)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = Color3.fromRGB(245, 247, 255)
	label.TextSize = fontSize
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = panel
	return label
end

makeLabel("Title", "TOWER DEFENCE", UDim2.fromOffset(14, 8), UDim2.new(1, -28, 0, 28), 18)
local statsLabel = makeLabel("Stats", "Wave 0   •   Lives 20   •   Cash $250", UDim2.fromOffset(14, 40), UDim2.new(1, -28, 0, 25), 13)

local placeButton = Instance.new("TextButton")
placeButton.Name = "PlaceTowerButton"
placeButton.Position = UDim2.fromOffset(14, 74)
placeButton.Size = UDim2.new(1, -28, 0, 42)
placeButton.BackgroundColor3 = Color3.fromRGB(59, 151, 226)
placeButton.BorderSizePixel = 0
placeButton.Font = Enum.Font.GothamBold
placeButton.Text = "Place Basic Tower  •  $100"
placeButton.TextColor3 = Color3.new(1, 1, 1)
placeButton.TextSize = 14
placeButton.Parent = panel
local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 8)
buttonCorner.Parent = placeButton

local statusLabel = makeLabel("Status", "Choose a tower to begin.", UDim2.fromOffset(14, 124), UDim2.new(1, -28, 0, 24), 12)
statusLabel.TextColor3 = Color3.fromRGB(196, 211, 230)

local placingTower = false
placeButton.Activated:Connect(function()
	placingTower = not placingTower
	if placingTower then
		placeButton.Text = "Cancel Tower Placement"
		placeButton.BackgroundColor3 = Color3.fromRGB(205, 125, 53)
		statusLabel.Text = "Tap or click an open patch of grass."
	else
		placeButton.Text = "Place Basic Tower  •  $100"
		placeButton.BackgroundColor3 = Color3.fromRGB(59, 151, 226)
		statusLabel.Text = "Placement cancelled."
	end
end)

local function updateStats()
	local leaderstats = player:FindFirstChild("leaderstats")
	local cash = leaderstats and leaderstats:FindFirstChild("Cash")
	local wave = state:FindFirstChild("Wave")
	local lives = state:FindFirstChild("Lives")
	if cash and wave and lives then
		statsLabel.Text = string.format("Wave %d   •   Lives %d   •   Cash $%d", wave.Value, lives.Value, cash.Value)
	end
end

local function bindStats()
	local leaderstats = player:WaitForChild("leaderstats")
	local cash = leaderstats:WaitForChild("Cash")
	cash:GetPropertyChangedSignal("Value"):Connect(updateStats)
	state:WaitForChild("Wave"):GetPropertyChangedSignal("Value"):Connect(updateStats)
	state:WaitForChild("Lives"):GetPropertyChangedSignal("Value"):Connect(updateStats)
	updateStats()
end

task.spawn(bindStats)

placeTowerResult.OnClientEvent:Connect(function(success, message)
	statusLabel.Text = tostring(message)
	statusLabel.TextColor3 = if success then Color3.fromRGB(133, 240, 153) else Color3.fromRGB(255, 151, 133)
	if success then
		placingTower = false
		placeButton.Text = "Place Basic Tower  •  $100"
		placeButton.BackgroundColor3 = Color3.fromRGB(59, 151, 226)
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or not placingTower then
		return
	end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then
		return
	end

	local camera = workspace.CurrentCamera
	if not camera then
		return
	end
	local position = input.Position
	local ray = camera:ScreenPointToRay(position.X, position.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if player.Character then
		params.FilterDescendantsInstances = {player.Character}
	end
	local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
	if result then
		placeTowerRequest:FireServer(result.Position)
	end
end)
