local modules = script.Parent.Parent.Parent
local Announcer = require(modules.Announcer)
local LaserManager = require(modules.LaserManager)
local PlayerData = require(modules.PlayerData)
local Notifier = require(modules.Notifier)

local emitter, prompt
local broken = false

local CoolantPipe = {}

local function setBroken(isBroken)
	broken = isBroken
	emitter.Enabled = isBroken
	prompt.Enabled = isBroken
	LaserManager.setLocked("Cooling", "CoolantPipe", isBroken)
end

function CoolantPipe.init()
	local part = game.Workspace.Building.CoolantArea.BreakablePipe.Emitter
	emitter = part:WaitForChild("ParticleEmitter")
	prompt = part:WaitForChild("ProximityPrompt")
	setBroken(false)

	prompt.Triggered:Connect(function(player)
		if broken then
			setBroken(false)
			Announcer.sendAnnouncement()("The Coolant Pipe has been repaired. Operations may resume as normal.")
			PlayerData:AddMoney(player, 30)
			PlayerData:AddXP(player, 30)
			Announcer.sendNotice(player, "Coolant Pipe repaired. +30$, +30 XP.")
		end
	end)
end

function CoolantPipe.canTrigger()
	return not broken
end

function CoolantPipe.trigger()
	setBroken(true)
	Announcer.sendAnnouncement("A Coolant Pipe has been broken. Please repair it immediately.")
end

return CoolantPipe
