local Config = require(script.Parent.Config)
local Announcer = require(script.Parent.Announcer)

local triggered = {}

local Milestones = {}

function Milestones.check(values)
	for _, group in Config.Milestones do
		local value = values[group.Value]
		local sign = if group.Direction == "Above" then 1 else -1

		for _, entry in ipairs(group) do
			local past = (value - entry[1]) * sign

			if past >= 0 and not triggered[entry] then
				triggered[entry] = true
				Announcer.sendAnnouncement(entry[2])
			elseif past < -group.RearmMargin then
				triggered[entry] = nil
			end
		end
	end
end

return Milestones
