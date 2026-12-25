local Panel = require(script.Parent.Panel)

local LASER_TYPES = { "Heating", "Cooling", "Stabilizing" }

local lasers = {}
local locks = {}

local LaserManager = {}

local function isLocked(laserType)
	return next(locks[laserType]) ~= nil
end

local function refresh(laserType, laser)
	if isLocked(laserType) then
		Panel.setStatus(laser.Label, "ERROR")
	else
		Panel.setStatus(laser.Label, if laser.Active then "ENABLED" else "DISABLED")
	end
end

local function toggle(laserType, laser)
	if isLocked(laserType) then
		return
	end
	laser.Active = not laser.Active
	refresh(laserType, laser)
end

function LaserManager.init()
	for _, laserType in LASER_TYPES do
		local folderName = laserType.." Lasers"
		lasers[laserType] = {}
		locks[laserType] = {}

		for _, model in Panel.Buttons:WaitForChild(folderName):GetChildren() do
			local laser = {
				Active = false,
				Label = Panel.getLabel(folderName, model.Name.."_Screen"),
			}
			laser.Detector = Panel.onClick(model, function()
				toggle(laserType, laser)
			end)
			laser.Range = laser.Detector.MaxActivationDistance
			lasers[laserType][model.Name] = laser
			refresh(laserType, laser)
		end
	end
end

-- Stabilizers on, everything else off, for startup
function LaserManager.reset()
	for laserType, group in lasers do
		for _, laser in group do
			laser.Active = laserType == "Stabilizing"
			refresh(laserType, laser)
		end
	end
end

-- Locked laser remembers on/off setting but does nothing until unlocked
function LaserManager.setLocked(laserType: string, source: string, shouldLock: boolean)
	locks[laserType][source] = if shouldLock then true else nil

	local lockedNow = isLocked(laserType)
	for _, laser in lasers[laserType] do
		laser.Detector.MaxActivationDistance = if lockedNow then 0 else laser.Range
		refresh(laserType, laser)
	end
end

-- Returns: number working, total number
function LaserManager.count(laserType: string): (number, number)
	local active, total = 0, 0
	for _, laser in lasers[laserType] do
		total += 1
		if laser.Active and not isLocked(laserType) then
			active += 1
		end
	end
	return active, total
end

return LaserManager
