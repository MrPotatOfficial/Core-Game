return {
	TickRate = 0.1,

	Temperature = {
		Start = 9000,
		Meltdown = 150000,
		Freezedown = 1000,
		HeatingPerLaser = 178,
		CoolingPerLaser = 175,
		IdleRise = 2,
	},

	Stability = {
		Start = 100,
		Max = 100,

		RatePerSecond = {
			[0] = -1,
			[1] = -0.5,
			[2] = 1.5,
			[3] = 3,
		},
	},

	-- Temperature text color
	-- coldest to hottest
	TemperatureColors = {
		{ 1000, Color3.fromRGB(0, 255, 234) },
		{ 8500, Color3.fromRGB(0, 255, 0) },
		{ 25000, Color3.fromRGB(255, 255, 0) },
		{ 75000, Color3.fromRGB(255, 165, 0) },
		{ 120000, Color3.fromRGB(255, 0, 0) },
	},

	-- Change screen color by K per second
	-- fastest cooling to fastest heating
	ChangeColors = {
		{ -350, Color3.fromRGB(0, 120, 255) }, -- blue (cooling)
		{ 0, Color3.fromRGB(0, 255, 0) }, -- green (steady)
		{ 175, Color3.fromRGB(255, 255, 0) }, -- yellow (warming)
		{ 350, Color3.fromRGB(255, 0, 0) }, -- red (heating fast)
	},

	Milestones = {
		{
			Value = "Temperature", Direction = "Below", RearmMargin = 500,
			{ 6000, "Core temperature extremely low. Increase core temperature." },
			{ 4000, "Core temperature critically low. Increase core temperature." },
			{ 2000, "Freezedown imminent. Initiate freezedown procedures immediately." },
		},
		{
			Value = "Temperature", Direction = "Above", RearmMargin = 500,
			{ 15000, "Core temperature dangerously high. Reduce core temperature immediately." },
			{ 30000, "Core temperature critically high. Activate cooling lasers immediately." },
			{ 60000, "Core temperatures have reached 60,000 Kelvin. Initiate heat dissipation procedures immediately." },
			{ 100000, "Core temperatures have reached 100,000 Kelvin. Initiate meltdown procedures immediately." },
		},
		{
			Value = "Stability", Direction = "Below", RearmMargin = 5,
			{ 100, "Integrity Stable" },
			{ 75, "Core integrity reached 75%. Activate stability lasers immediately." },
			{ 50, "Core integrity reached 50%. Activate stability lasers immediately." },
			{ 25, "Core integrity reached 25%. Activate stability lasers immediately." },
			{ 10, "Core integrity reached 10%. Initiate evacuation protocols immediately." },
		},
	},
}
