local modules = script.Parent.Parent.Parent
local Announcer = require(modules.Announcer)
local PlayerData = require(modules.PlayerData)
local CoreSimulation = require(modules.CoreSimulation)

local box, prompt
local lights
local broken = false

local ElectricalBox = {}

local function setLights(isOn)
	for _, model in lights:GetChildren() do
		if not model:IsA("Model") then
			continue
		end

		local bar = model:FindFirstChild("LightBar", true)
		if bar then
			bar.Color = if isOn then Color3.fromRGB(140, 255, 255) else Color3.fromRGB(0, 0, 0)
		end

		for _, item in model:GetDescendants() do
			if item:IsA("SpotLight") then item.Enabled = isOn end
		end
	end
end

local function setBroken(isBroken)
	broken = isBroken
	prompt.Enabled = isBroken
	setLights(not isBroken)
	CoreSimulation.setScreensOffline(isBroken)
end

function ElectricalBox.init()
	local building = workspace:WaitForChild("Building")
	box = building:WaitForChild("ElectricalBox")
	lights = building:WaitForChild("Lights")

	prompt = box:FindFirstChildWhichIsA("ProximityPrompt", true)
	if not prompt then
		error("ElectricalBox needs a ProximityPrompt inside it")
	end
	setBroken(false)

	prompt.Triggered:Connect(function(player)
		if broken then
			setBroken(false)
			Announcer.sendAnnouncement("The Electrical Box has been repaired. Power has been restored.")
			PlayerData:AddMoney(player, 30)
			PlayerData:AddXP(player, 30)
			Announcer.sendNotice(player, "Electrical Box repaired. +30$, +30 XP.")
		end
	end)
end

function ElectricalBox.canTrigger()
	return not broken
end

function ElectricalBox.trigger()
	setBroken(true)
	Announcer.sendAnnouncement("The Electrical Box has been damaged. Please repair it immediately.")
end

return ElectricalBox
