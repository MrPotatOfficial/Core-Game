local ReplicatedStorage = game:GetService("ReplicatedStorage")

local events = ReplicatedStorage:WaitForChild("Events")

local announceEvent = events:WaitForChild("Announce")
local notifyEvent = events:WaitForChild("Notify")

local Announcer = {}

function Announcer.sendAnnouncement(message: string)
	announceEvent:FireAllClients(message)
end

function Announcer.sendNotice(player: Player, message: string, kind: string?)
	notifyEvent:FireClient(player, message, kind or "Normal")
end

return Announcer
