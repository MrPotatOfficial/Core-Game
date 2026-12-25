local CoreState = require(script.Parent.Parent.CoreState)

local Scheduler = {}

local incidents = {}
local activeIncidents = {}

local started = false

local function triggerRandom()
	local available = {}

	for _, incident in ipairs(incidents) do
		if not activeIncidents[incident] then
			local success, canTrigger = pcall(incident.canTrigger)

			if success and canTrigger then
				table.insert(available, incident)
			end
		end
	end

	if #available == 0 then return end

	local incident = available[math.random(#available)]

	-- Mark active before spawning to prevent duplicate triggers
	activeIncidents[incident] = true

	task.spawn(function()
		local success, err = xpcall(incident.trigger, debug.traceback)

		-- Allow incident to trigger again
		activeIncidents[incident] = nil

		if not success then
			warn("Incident failed:", err)
		end
	end)
end

local function load(moduleScript)
	local success, incident = pcall(require, moduleScript)

	if not success then
		warn("Failed to load incident:", moduleScript.Name, incident)
		return
	end

	local initialized, err = pcall(incident.init)

	if not initialized then
		warn("Failed to initialize incident:", moduleScript.Name, err)
		return
	end

	table.insert(incidents, incident)
end

function Scheduler.start()
	if started then return end
	started = true

	for _, moduleScript in ipairs(script.Parent:WaitForChild("Incidents"):GetChildren()) do
		task.spawn(load, moduleScript)
	end

	task.spawn(function()
		local elapsed = 0

		while true do
			local deltaTime = task.wait(1)

			if CoreState.Started and CoreState.Status == "Normal" then
				elapsed += deltaTime

				if elapsed >= 300 then
					elapsed -= 300
					triggerRandom()
				end
			end
		end
	end)
end

return Scheduler
