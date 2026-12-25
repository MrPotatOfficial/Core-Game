local TweenService = game:GetService("TweenService")
local Announcer = require(script.Parent.Announcer)

local core = game.Workspace:WaitForChild("Core")

local EVENTS = {
	Meltdown = {
		Message = "The core has reached critical temperatures. Meltdown imminent. Evacuate the core immediately.",
		Color = Color3.fromRGB(255, 67, 0),
		Duration = 12,
	},
	Freezedown = {},
	Implosion = {},
}

local CoreState = {
	Started = false,
	Status = "Normal", -- "Normal", "Meltdown", "Freezedown" or "Implosion"
}

function CoreState.start()
	CoreState.Started = true
	core.Color = Color3.fromRGB(255, 255, 255)
	print("[CoreState] Core started")
end

-- Only the first event counts
function CoreState.triggerEvent(name: string)
	if CoreState.Status ~= "Normal" then
		return
	end
	CoreState.Status = name
	print("[CoreState] Initiating " .. name)

	local event = EVENTS[name]
	if event.Message then
		Announcer.sendAnnouncement(event.Message)
	end
	if event.Color then
		local info = TweenInfo.new(event.Duration, Enum.EasingStyle.Linear)
		TweenService:Create(core, info, { Color = event.Color }):Play()
	end
end

return CoreState
