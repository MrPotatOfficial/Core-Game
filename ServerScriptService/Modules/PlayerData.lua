local PlayerData = {}

local LevelRequirements = {
	[0] = 0,
	[1] = 450,
	[2] = 1000,
	[3] = 1650,
	[4] = 2400,
	[5] = 3500,
	[6] = 4750
}

local Data = {}

local function CalculateLevel(xp)
	local level = 0

	for i = 1, 6 do
		if xp >= LevelRequirements[i] then
			level = i
		else
			break
		end
	end

	return level
end

local function UpdateLevel(player)
	local playerData = Data[player]

	if not playerData then
		return
	end

	playerData.Level.Value = CalculateLevel(playerData.XP.Value)
end

function PlayerData:Initialize(player, savedData)
	if Data[player] then
		return
	end

	savedData = savedData or {}

	-- Create leaderstats
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local money = Instance.new("IntValue")
	money.Name = "Money"
	money.Value = savedData.Money or 0
	money.Parent = leaderstats

	local xp = Instance.new("IntValue")
	xp.Name = "XP"
	xp.Value = savedData.XP or 0
	xp.Parent = player

	local level = Instance.new("IntValue")
	level.Name = "Level"
	level.Value = CalculateLevel(xp.Value)
	level.Parent = player

	Data[player] = {
		Money = money,
		XP = xp,
		Level = level
	}

	xp.Changed:Connect(function()
		UpdateLevel(player)
	end)
end

function PlayerData:Remove(player)
	Data[player] = nil
end

function PlayerData:IsLoaded(player)
	return Data[player] ~= nil
end

function PlayerData:Get(player, stat)
	local playerData = Data[player]

	if not playerData or not playerData[stat] then
		warn("Invalid stat or player:", player, stat)
		return nil
	end

	return playerData[stat].Value
end

function PlayerData:Set(player, stat, amount)
	local playerData = Data[player]

	if not playerData or not playerData[stat] then
		warn("Invalid stat or player:", player, stat)
		return false
	end

	-- Level is calculated automatically
	if stat == "Level" then
		return false
	end

	if type(amount) ~= "number" or amount < 0 then
		return false
	end

	playerData[stat].Value = amount
	return true
end

function PlayerData:Add(player, stat, amount)
	if type(amount) ~= "number" or amount < 0 then
		return false
	end

	local current = self:Get(player, stat)

	if current == nil then
		return false
	end

	return self:Set(player, stat, current + amount)
end

function PlayerData:Subtract(player, stat, amount)
	if type(amount) ~= "number" or amount < 0 then
		return false
	end

	local current = self:Get(player, stat)

	if current == nil then
		return false
	end

	return self:Set(player, stat, math.max(0, current - amount))
end

function PlayerData:GetMoney(player)
	return self:Get(player, "Money")
end

function PlayerData:SetMoney(player, amount)
	return self:Set(player, "Money", amount)
end

function PlayerData:AddMoney(player, amount)
	return self:Add(player, "Money", amount)
end

function PlayerData:RemoveMoney(player, amount)
	return self:Subtract(player, "Money", amount)
end

function PlayerData:GetXP(player)
	return self:Get(player, "XP")
end

function PlayerData:SetXP(player, amount)
	return self:Set(player, "XP", amount)
end

function PlayerData:AddXP(player, amount)
	return self:Add(player, "XP", amount)
end

function PlayerData:RemoveXP(player, amount)
	return self:Subtract(player, "XP", amount)
end

function PlayerData:GetLevel(player)
	return self:Get(player, "Level")
end

return PlayerData
