-- Shared tuning for the Legacy grounds pitch prototype.
-- Dimensions are in Roblox studs (not real-world meters).

local Constants = {}

Constants.Pitch = {
	Length = 220, -- touchline to touchline (X)
	Width = 140, -- goal line to goal line (Z)
	Thickness = 1,
	Y = 0,
	GrassColor = Color3.fromRGB(46, 125, 50),
	LineColor = Color3.fromRGB(245, 245, 245),
	LineHeight = 0.12,
	LineThickness = 0.8,
	CenterCircleRadius = 18,
}

Constants.Goal = {
	Width = 24,
	Height = 10,
	Depth = 6,
	PostThickness = 1,
	PostColor = Color3.fromRGB(240, 240, 240),
	NetColor = Color3.fromRGB(220, 220, 230),
	NetTransparency = 0.55,
}

Constants.Ball = {
	Diameter = 2.2,
	SpawnY = 2.5,
	Color = Color3.fromRGB(245, 245, 245),
	Density = 0.7,
	Friction = 0.4,
	Elasticity = 0.55,
	KickSpeed = 72,
	KickUpSpeed = 18,
	PromptDistance = 10,
}

Constants.Spawn = {
	OffsetFromCenter = Vector3.new(0, 3, 18),
}

return Constants
