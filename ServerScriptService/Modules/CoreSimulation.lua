local TweenService = game:GetService("TweenService")

local Config = require(script.Parent.Config)
local Panel = require(script.Parent.Panel)
local CoreState = require(script.Parent.CoreState)
local LaserManager = require(script.Parent.LaserManager)
local Milestones = require(script.Parent.Milestones)

local values = {
	Temperature = Config.Temperature.Start,
	Stability = Config.Stability.Start,
}

local temperatureLabel, stabilityLabel, changeLabel
local changeColor
local changeTween
local screensOffline = false
local savedScreens = {}

local CoreSimulation = {}

-- Blends between two color stops on either side of value
local function gradientColor(stops, value)
	if value <= stops[1][1] then
		return stops[1][2]
	end
	for i = 2, #stops do
		local low, high = stops[i - 1], stops[i]
		if value <= high[1] then
			return low[2]:Lerp(high[2], (value - low[1]) / (high[1] - low[1]))
		end
	end
	return stops[#stops][2]
end

local function updateChangeScreen(rate)
	changeLabel.Text = string.format("%+d K/s", math.round(rate))

	local color = gradientColor(Config.ChangeColors, rate)
	if color ~= changeColor then
		changeColor = color
		local info = TweenInfo.new(1, Enum.EasingStyle.Linear)
		changeTween = TweenService:Create(changeLabel, info, { TextColor3 = color })
		changeTween:Play()
	end
end

local function updateScreens(rate)
	if screensOffline then
		return
	end

	temperatureLabel.Text = string.format("%dK", math.floor(values.Temperature))
	temperatureLabel.TextColor3 = gradientColor(Config.TemperatureColors, values.Temperature)
	stabilityLabel.Text = string.format("%d%%", math.floor(values.Stability))
	updateChangeScreen(rate)
end

local function step(deltaTime)
	local settings = Config.Temperature

	-- Temperature
	local heating = LaserManager.count("Heating")
	local cooling = LaserManager.count("Cooling")

	local rate = settings.IdleRise
	if heating > 0 or cooling > 0 then
		rate = heating * settings.HeatingPerLaser - cooling * settings.CoolingPerLaser
	end
	values.Temperature = math.clamp(values.Temperature + rate * deltaTime, 0, settings.Meltdown)

	-- Stability
	local active = LaserManager.count("Stabilizing")
	local change = Config.Stability.RatePerSecond[active]
	values.Stability = math.clamp(values.Stability + change * deltaTime, 0, Config.Stability.Max)

	updateScreens(rate)

	if CoreState.Status ~= "Normal" then
		return
	end

	Milestones.check(values)

	if values.Temperature >= settings.Meltdown then
		CoreState.triggerEvent("Meltdown")
	elseif values.Temperature <= settings.Freezedown then
		CoreState.triggerEvent("Freezedown")
	elseif values.Stability <= 0 then
		CoreState.triggerEvent("Implosion")
	end
end

function CoreSimulation.init()
	temperatureLabel = Panel.getLabel("Main", "Temperature")
	stabilityLabel = Panel.getLabel("Main", "Stability")
	changeLabel = Panel.getLabel("Main", "Change")
end

-- Shows ERROR on the main screens
-- core itself keeps running
function CoreSimulation.setScreensOffline(isOffline: boolean)
	if isOffline == screensOffline then
		return
	end
	screensOffline = isOffline

	-- Stop any color fade so it can't paint over the ERROR text
	if changeTween then
		changeTween:Cancel()
	end
	changeColor = nil

	for _, label in { temperatureLabel, stabilityLabel, changeLabel } do
		if isOffline then
			savedScreens[label] = { label.Text, label.TextColor3 }
			label.Text = "ERROR"
			label.TextColor3 = Color3.fromRGB(255, 0, 0)
		else
			label.Text, label.TextColor3 = table.unpack(savedScreens[label])
		end
	end
end

-- Runs forever- task.wait hands control back to server between steps
function CoreSimulation.run()
	while true do
		local deltaTime = task.wait(Config.TickRate)
		if CoreState.Started then
			step(deltaTime)
		end
	end
end

return CoreSimulation
