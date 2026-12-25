local TweenService = game:GetService("TweenService")

local Config = require(script.Parent.Config)

local PRESS_TWEEN = TweenInfo.new(0.2, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, true)
local PRESS_OFFSET = Vector3.new(0, -0.06, 0)

local controlRoom = workspace:WaitForChild("Scripted"):WaitForChild("Control Room")
local screens = controlRoom:WaitForChild("Screens")

local STATUS_STYLES = {
	ENABLED = Color3.fromRGB(0, 255, 0),
	DISABLED = Color3.fromRGB(255, 0, 0),
	ERROR = Color3.fromRGB(255, 0, 0),
}

local Panel = {}

Panel.Buttons = controlRoom:WaitForChild("Buttons")

function Panel.getLabel(folderName: string, screenName: string): TextLabel
	local model = screens:WaitForChild(folderName):WaitForChild(screenName)
	return model:WaitForChild("Screen"):WaitForChild("SurfaceGui"):WaitForChild("TextLabel")
end

function Panel.setStatus(label: TextLabel, status: string)
	label.Text = status
	label.TextColor3 = STATUS_STYLES[status]
end

function Panel.onClick(model: Instance, callback: () -> ()): ClickDetector
	local button = model:WaitForChild("Button")
	local detector = button:WaitForChild("ClickDetector")
	local press = TweenService:Create(button, PRESS_TWEEN, { Position = button.Position + PRESS_OFFSET })
	local coolingDown = false

	detector.MouseClick:Connect(function()
		if coolingDown then
			return
		end
		coolingDown = true
		task.delay(1.5, function()
			coolingDown = false
		end)

		press:Play()
		callback()
	end)
	return detector
end

return Panel
