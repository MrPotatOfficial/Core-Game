local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local PlayerData = require(script.Parent.Modules.PlayerData)

local DataStore = DataStoreService:GetDataStore("PlayerData")

local Loading = {}
local Saving = {}

local function RetryRequest(callback)
	for attempt = 1, 3 do
		local success, result = pcall(callback)

		if success then
			return true, result
		end

		warn("[DataStore] Attempt "..attempt.." failed:", result)

		if attempt < 3 then
			task.wait(2)
		end
	end

	return false, nil
end

local function LoadPlayer(player)
	if Loading[player] or PlayerData:IsLoaded(player) then
		return
	end

	Loading[player] = true

	local success, savedData = RetryRequest(function()
		return DataStore:GetAsync("Player_" .. player.UserId)
	end)

	Loading[player] = nil

	-- Prevent loading if the player left
	if not player.Parent then
		return
	end

	-- Prevent playing without loaded data
	if not success then
		warn("[PlayerDataLoader] Failed to load:", player.Name)

		player:Kick("Your data could not be loaded. Please rejoin.")
		return
	end

	-- Initialize stats using saved data
	PlayerData:Initialize(player, savedData)

	print("[PlayerDataLoader] Loaded:", player.Name)
end

local function SavePlayer(player)
	-- Wait for an existing save to finish
	while Saving[player] do
		task.wait(0.1)
	end

	if not PlayerData:IsLoaded(player) then
		return false
	end

	Saving[player] = true

	-- Collect player data
	local saveData = {
		Money = PlayerData:GetMoney(player),
		XP = PlayerData:GetXP(player)
	}

	-- Save using UpdateAsync
	local success = RetryRequest(function()
		return DataStore:UpdateAsync(
			"Player_" .. player.UserId,
			function()
				return saveData
			end
		)
	end)

	Saving[player] = nil

	if success then
		print("[PlayerDataLoader] Saved:", player.Name)
		return true
	else
		warn("[PlayerDataLoader] Failed to save:", player.Name)
		return false
	end
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(LoadPlayer, player)
end)

Players.PlayerRemoving:Connect(function(player)
	SavePlayer(player)
	PlayerData:Remove(player)
end)

-- Handle existing players
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(LoadPlayer, player)
end

task.spawn(function()
	while true do
		task.wait(60)

		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(SavePlayer, player)
		end
	end
end)

game:BindToClose(function()
	local pending = 0

	for _, player in ipairs(Players:GetPlayers()) do
		pending += 1

		task.spawn(function()
			SavePlayer(player)
			pending -= 1
		end)
	end

	local startTime = os.clock()

	while pending > 0 and os.clock() - startTime < 25 do
		task.wait(0.1)
	end
end)
