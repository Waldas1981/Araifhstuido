--!strict
-- Small, server-authoritative tower defence prototype.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local STARTING_CASH = 250
local TOWER_COST = 100
local MAX_TOWERS = 25
local TOWER_RANGE = 26
local TOWER_DAMAGE = 20
local TOWER_COOLDOWN = 0.8
local ENEMY_SPEED = 10
local STARTING_LIVES = 20

local PATH_POINTS = {
	Vector3.new(-55, 1.5, -25),
	Vector3.new(-25, 1.5, -25),
	Vector3.new(-25, 1.5, 25),
	Vector3.new(10, 1.5, 25),
	Vector3.new(10, 1.5, -15),
	Vector3.new(45, 1.5, -15),
	Vector3.new(55, 1.5, 0),
}

local function makePart(parent: Instance, name: string, size: Vector3, cframe: CFrame, color: Color3, material: Enum.Material): Part
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.CFrame = cframe
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

-- Build a simple playable test map so the prototype works in a blank place.
local oldMap = workspace:FindFirstChild("GeneratedTowerDefenceMap")
if oldMap then
	oldMap:Destroy()
end
local map = Instance.new("Folder")
map.Name = "GeneratedTowerDefenceMap"
map.Parent = workspace

makePart(map, "Ground", Vector3.new(140, 1, 100), CFrame.new(0, -0.5, 0), Color3.fromRGB(70, 139, 75), Enum.Material.Grass)
for index = 1, #PATH_POINTS - 1 do
	local startPoint = PATH_POINTS[index]
	local endPoint = PATH_POINTS[index + 1]
	local flatStart = Vector3.new(startPoint.X, 0.12, startPoint.Z)
	local flatEnd = Vector3.new(endPoint.X, 0.12, endPoint.Z)
	local middle = (flatStart + flatEnd) / 2
	local length = (flatEnd - flatStart).Magnitude + 11
	local road = makePart(map, "PathSegment", Vector3.new(12, 0.35, length), CFrame.lookAt(middle, flatEnd), Color3.fromRGB(112, 105, 91), Enum.Material.Ground)
	road.CanCollide = true
end

local spawn = Instance.new("SpawnLocation")
spawn.Name = "PlayerSpawn"
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(-61, 0.5, 39)
spawn.Anchored = true
spawn.Neutral = true
spawn.Material = Enum.Material.Neon
spawn.Color = Color3.fromRGB(74, 190, 255)
spawn.Parent = map

makePart(map, "EnemyBase", Vector3.new(10, 7, 10), CFrame.new(58, 3.5, 5), Color3.fromRGB(180, 55, 55), Enum.Material.Brick)

local state = Instance.new("Folder")
state.Name = "TowerDefenceState"
state.Parent = ReplicatedStorage
local waveValue = Instance.new("IntValue")
waveValue.Name = "Wave"
waveValue.Value = 0
waveValue.Parent = state
local livesValue = Instance.new("IntValue")
livesValue.Name = "Lives"
livesValue.Value = STARTING_LIVES
livesValue.Parent = state

local remotes = Instance.new("Folder")
remotes.Name = "TowerDefenceRemotes"
remotes.Parent = ReplicatedStorage
local placeTowerRequest = Instance.new("RemoteEvent")
placeTowerRequest.Name = "PlaceTowerRequest"
placeTowerRequest.Parent = remotes
local placeTowerResult = Instance.new("RemoteEvent")
placeTowerResult.Name = "PlaceTowerResult"
placeTowerResult.Parent = remotes

local enemies = Instance.new("Folder")
enemies.Name = "Enemies"
enemies.Parent = workspace
local towers = Instance.new("Folder")
towers.Name = "Towers"
towers.Parent = workspace

local function getCashValue(player: Player): IntValue?
	local leaderstats = player:FindFirstChild("leaderstats")
	local cash = leaderstats and leaderstats:FindFirstChild("Cash")
	if cash and cash:IsA("IntValue") then
		return cash
	end
	return nil
end

local function setupPlayer(player: Player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player
	local cash = Instance.new("IntValue")
	cash.Name = "Cash"
	cash.Value = STARTING_CASH
	cash.Parent = leaderstats
end

Players.PlayerAdded:Connect(setupPlayer)
for _, player in Players:GetPlayers() do
	if not player:FindFirstChild("leaderstats") then
		setupPlayer(player)
	end
end

local function distanceToPath(position: Vector3): number
	local point = Vector3.new(position.X, 0, position.Z)
	local bestDistance = math.huge
	for index = 1, #PATH_POINTS - 1 do
		local a = Vector3.new(PATH_POINTS[index].X, 0, PATH_POINTS[index].Z)
		local b = Vector3.new(PATH_POINTS[index + 1].X, 0, PATH_POINTS[index + 1].Z)
		local segment = b - a
		local denominator = segment:Dot(segment)
		local alpha = if denominator > 0 then math.clamp((point - a):Dot(segment) / denominator, 0, 1) else 0
		local nearest = a + segment * alpha
		bestDistance = math.min(bestDistance, (point - nearest).Magnitude)
	end
	return bestDistance
end

local lastPlacementAt: {[number]: number} = {}
placeTowerRequest.OnServerEvent:Connect(function(player: Player, requestedPosition: any)
	local function reject(message: string)
		placeTowerResult:FireClient(player, false, message)
	end

	if typeof(requestedPosition) ~= "Vector3" then
		reject("Invalid placement position.")
		return
	end
	local now = os.clock()
	if now - (lastPlacementAt[player.UserId] or 0) < 0.25 then
		return
	end
	lastPlacementAt[player.UserId] = now
	if requestedPosition.X < -64 or requestedPosition.X > 64 or requestedPosition.Z < -44 or requestedPosition.Z > 44 then
		reject("Place towers on the grass inside the map.")
		return
	end
	if distanceToPath(requestedPosition) < 10 then
		reject("Leave space around the enemy path.")
		return
	end
	if #towers:GetChildren() >= MAX_TOWERS then
		reject("Tower limit reached.")
		return
	end
	for _, tower in towers:GetChildren() do
		if tower:IsA("Model") and tower.PrimaryPart and (tower.PrimaryPart.Position - requestedPosition).Magnitude < 6 then
			reject("Towers need more space.")
			return
		end
	end

	local cash = getCashValue(player)
	if not cash or cash.Value < TOWER_COST then
		reject("You need $" .. TOWER_COST .. " for a tower.")
		return
	end
	cash.Value -= TOWER_COST

	local tower = Instance.new("Model")
	tower.Name = "BasicTower"
	local base = makePart(tower, "Base", Vector3.new(4, 1, 4), CFrame.new(requestedPosition.X, 0.5, requestedPosition.Z), Color3.fromRGB(55, 91, 135), Enum.Material.Metal)
	local body = makePart(tower, "Turret", Vector3.new(2.4, 3, 2.4), CFrame.new(requestedPosition.X, 2.5, requestedPosition.Z), Color3.fromRGB(75, 157, 218), Enum.Material.Metal)
	body.Shape = Enum.PartType.Cylinder
	body.CFrame *= CFrame.Angles(0, 0, math.rad(90))
	tower.PrimaryPart = base
	tower:SetAttribute("OwnerUserId", player.UserId)
	tower.Parent = towers
	placeTowerResult:FireClient(player, true, "Tower placed!")

	task.spawn(function()
		while tower.Parent do
			task.wait(TOWER_COOLDOWN)
			if not tower.Parent then
				break
			end
			local origin = body.Position + Vector3.new(0, 1.5, 0)
			local target: BasePart? = nil
			local closestDistance = TOWER_RANGE
			for _, enemy in enemies:GetChildren() do
				if enemy:IsA("BasePart") and enemy:GetAttribute("Health") and enemy:GetAttribute("Health") > 0 then
					local distance = (enemy.Position - origin).Magnitude
					if distance < closestDistance then
						closestDistance = distance
						target = enemy
					end
				end
			end
			if target and target.Parent then
				local health = target:GetAttribute("Health")
				if typeof(health) == "number" and health > 0 then
					health -= TOWER_DAMAGE
					target:SetAttribute("Health", health)
					local bar = target:FindFirstChild("HealthBar")
					local background = bar and bar:FindFirstChild("Background")
					local fill = background and background:FindFirstChild("Fill")
					if fill and fill:IsA("Frame") then
						local maxHealth = target:GetAttribute("MaxHealth") or 1
						fill.Size = UDim2.fromScale(math.clamp(health / maxHealth, 0, 1), 1)
					end

					local distance = (target.Position - origin).Magnitude
					local beam = makePart(workspace, "TowerShot", Vector3.new(0.18, 0.18, distance), CFrame.lookAt((origin + target.Position) / 2, target.Position), Color3.fromRGB(255, 231, 92), Enum.Material.Neon)
					beam.CanCollide = false
					beam.CanQuery = false
				task.delay(0.08, function()
						if beam.Parent then
							beam:Destroy()
						end
					end)

					if health <= 0 and target.Parent then
						target:Destroy()
						for _, activePlayer in Players:GetPlayers() do
							local activeCash = getCashValue(activePlayer)
							if activeCash then
								activeCash.Value += 25
							end
						end
					end
				end
			end
		end
	end)
end)

local function spawnEnemy(wave: number)
	local enemy = makePart(enemies, "Enemy", Vector3.new(3, 3, 3), CFrame.new(PATH_POINTS[1]), Color3.fromRGB(210, 74, 67), Enum.Material.Slate)
	enemy.Shape = Enum.PartType.Ball
	enemy.CanCollide = false
	enemy:SetAttribute("MaxHealth", 50 + wave * 12)
	enemy:SetAttribute("Health", 50 + wave * 12)

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "HealthBar"
	billboard.Size = UDim2.fromOffset(44, 7)
	billboard.StudsOffset = Vector3.new(0, 2.2, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = enemy
	local background = Instance.new("Frame")
	background.Name = "Background"
	background.Size = UDim2.fromScale(1, 1)
	background.BackgroundColor3 = Color3.fromRGB(45, 35, 35)
	background.BorderSizePixel = 0
	background.Parent = billboard
	local fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.fromScale(1, 1)
	fill.BackgroundColor3 = Color3.fromRGB(85, 225, 103)
	fill.BorderSizePixel = 0
	fill.Parent = background

	task.spawn(function()
		for index = 2, #PATH_POINTS do
			if not enemy.Parent or (enemy:GetAttribute("Health") or 0) <= 0 then
				return
			end
			local destination = PATH_POINTS[index]
			local duration = (enemy.Position - destination).Magnitude / ENEMY_SPEED
			local tween = TweenService:Create(enemy, TweenInfo.new(duration, Enum.EasingStyle.Linear), {Position = destination})
			tween:Play()
			tween.Completed:Wait()
		end
		if enemy.Parent and (enemy:GetAttribute("Health") or 0) > 0 then
			livesValue.Value = math.max(0, livesValue.Value - 1)
			enemy:Destroy()
		end
	end)
end

task.spawn(function()
	while livesValue.Value > 0 do
		task.wait(4)
		if livesValue.Value <= 0 then
			break
		end
		waveValue.Value += 1
		local wave = waveValue.Value
		local enemyCount = 4 + wave * 2
		for _ = 1, enemyCount do
			if livesValue.Value <= 0 then
				break
			end
			spawnEnemy(wave)
			task.wait(1.1)
		end
		task.wait(8)
	end
end)
