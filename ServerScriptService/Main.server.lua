local modules = script.Parent:WaitForChild("Modules")

local Panel = require(modules:WaitForChild("Panel"))
local CoreState = require(modules:WaitForChild("CoreState"))
local LaserManager = require(modules:WaitForChild("LaserManager"))
local CoolantPump = require(modules:WaitForChild("CoolantPump"))
local CoreSimulation = require(modules:WaitForChild("CoreSimulation"))
local Scheduler = require(modules:WaitForChild("RandomEvents"):WaitForChild("Scheduler"))

LaserManager.init()
CoolantPump.init()
CoreSimulation.init()

local misc = Panel.Buttons:FindFirstChild("Misc")
local startup = misc and misc:FindFirstChild("Startup")
if startup then
	Panel.onClick(startup, function()
		if not CoreState.Started then
			CoreState.start()
			LaserManager.reset()
		end
	end)
end

Scheduler.start()
CoreSimulation.run()
