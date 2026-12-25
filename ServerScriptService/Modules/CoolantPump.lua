local Panel = require(script.Parent.Panel)
local Announcer = require(script.Parent.Announcer)
local CoreState = require(script.Parent.CoreState)
local LaserManager = require(script.Parent.LaserManager)

local PUMP_NAME = "CP1"

local enabled = true

local CoolantPump = {}

function CoolantPump.init()
	local pumps = workspace:WaitForChild("Scripted"):WaitForChild("Coolant Pumps")
	local buttons = pumps:WaitForChild("Buttons")
	local screen = pumps:WaitForChild("Screens"):WaitForChild(PUMP_NAME .. "_Screen")
	local label = screen:WaitForChild("Screen"):WaitForChild("SurfaceGui"):WaitForChild("TextLabel")
	Panel.setStatus(label, "ENABLED")

	Panel.onClick(buttons:WaitForChild(PUMP_NAME), function()
		if not CoreState.Started then
			return
		end

		enabled = not enabled
		Panel.setStatus(label, if enabled then "ENABLED" else "DISABLED")
		LaserManager.setLocked("Cooling", "CoolantPump", not enabled)

		if enabled then
			Announcer.sendAnnouncement("Coolant pump has been enabled.")
		else
			Announcer.sendAnnouncement("Coolant pump has been disabled. Please reactivate it immediately.")
		end
	end)
end

return CoolantPump
