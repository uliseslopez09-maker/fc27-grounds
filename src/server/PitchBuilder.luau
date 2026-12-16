local Constants = require(game.ReplicatedStorage.Shared.Constants)

local PitchBuilder = {}

local function part(props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = props.Anchored ~= false
	p.CanCollide = props.CanCollide ~= false
	p.Material = props.Material or Enum.Material.Plastic
	p.Color = props.Color or Color3.new(1, 1, 1)
	p.Size = props.Size
	p.CFrame = props.CFrame
	p.Name = props.Name or "Part"
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = props.CastShadow ~= false
	if props.Transparency then
		p.Transparency = props.Transparency
	end
	if props.Parent then
		p.Parent = props.Parent
	end
	return p
end

local function line(parent: Folder, name: string, size: Vector3, cframe: CFrame)
	return part({
		Name = name,
		Size = size,
		CFrame = cframe,
		Color = Constants.Pitch.LineColor,
		Material = Enum.Material.SmoothPlastic,
		Parent = parent,
		CastShadow = false,
	})
end

function PitchBuilder.build(parent: Instance): Folder
	local pitchFolder = Instance.new("Folder")
	pitchFolder.Name = "Pitch"
	pitchFolder.Parent = parent

	local P = Constants.Pitch
	local G = Constants.Goal
	local halfL = P.Length / 2
	local halfW = P.Width / 2
	local y = P.Y + P.Thickness / 2

	-- Grass surface
	part({
		Name = "Grass",
		Size = Vector3.new(P.Length, P.Thickness, P.Width),
		CFrame = CFrame.new(0, y, 0),
		Color = P.GrassColor,
		Material = Enum.Material.Grass,
		Parent = pitchFolder,
	})

	-- Touchline / goal-line box (outer border)
	local lh = P.LineHeight
	local lt = P.LineThickness
	local lineY = P.Y + P.Thickness + lh / 2

	local markings = Instance.new("Folder")
	markings.Name = "Markings"
	markings.Parent = pitchFolder

	-- Outer rectangle
	line(markings, "TouchlineNorth", Vector3.new(P.Length, lh, lt), CFrame.new(0, lineY, -halfW))
	line(markings, "TouchlineSouth", Vector3.new(P.Length, lh, lt), CFrame.new(0, lineY, halfW))
	line(markings, "GoalLineWest", Vector3.new(lt, lh, P.Width), CFrame.new(-halfL, lineY, 0))
	line(markings, "GoalLineEast", Vector3.new(lt, lh, P.Width), CFrame.new(halfL, lineY, 0))

	-- Halfway line
	line(markings, "Halfway", Vector3.new(lt, lh, P.Width), CFrame.new(0, lineY, 0))

	-- Center circle (segmented ring)
	local circleFolder = Instance.new("Folder")
	circleFolder.Name = "CenterCircle"
	circleFolder.Parent = markings
	local segments = 32
	local radius = P.CenterCircleRadius
	local segmentLength = (2 * math.pi * radius) / segments
	for i = 0, segments - 1 do
		local angle = (i / segments) * math.pi * 2
		local x = math.cos(angle) * radius
		local z = math.sin(angle) * radius
		line(
			circleFolder,
			("Seg%02d"):format(i),
			Vector3.new(segmentLength * 1.05, lh, lt),
			CFrame.new(x, lineY, z) * CFrame.Angles(0, -angle, 0)
		)
	end

	-- Center spot
	part({
		Name = "CenterSpot",
		Size = Vector3.new(1.4, lh, 1.4),
		CFrame = CFrame.new(0, lineY, 0),
		Color = P.LineColor,
		Material = Enum.Material.SmoothPlastic,
		Parent = markings,
		CastShadow = false,
	})

	-- Penalty boxes (simplified)
	local boxDepth = 32
	local boxWidth = 64
	for _, side in { -1, 1 } do
		local goalX = side * halfL
		local inward = -side * (boxDepth / 2)
		local boxCenterX = goalX + inward
		-- back of box (parallel to goal line)
		line(
			markings,
			side < 0 and "PenaltyWest" or "PenaltyEast",
			Vector3.new(lt, lh, boxWidth),
			CFrame.new(boxCenterX + (-side * boxDepth / 2), lineY, 0)
		)
		-- sides of box
		line(
			markings,
			(side < 0 and "PenaltyWest" or "PenaltyEast") .. "North",
			Vector3.new(boxDepth, lh, lt),
			CFrame.new(boxCenterX, lineY, -boxWidth / 2)
		)
		line(
			markings,
			(side < 0 and "PenaltyWest" or "PenaltyEast") .. "South",
			Vector3.new(boxDepth, lh, lt),
			CFrame.new(boxCenterX, lineY, boxWidth / 2)
		)
	end

	-- Goals
	local goalsFolder = Instance.new("Folder")
	goalsFolder.Name = "Goals"
	goalsFolder.Parent = pitchFolder

	for _, side in { -1, 1 } do
		local goalFolder = Instance.new("Folder")
		goalFolder.Name = side < 0 and "WestGoal" or "EastGoal"
		goalFolder.Parent = goalsFolder

		local goalX = side * halfL
		local postY = P.Y + P.Thickness + G.Height / 2
		local halfGoalW = G.Width / 2
		local inward = -side -- posts sit just outside the goal line, opening onto the pitch

		-- Left / right posts (along Z)
		for _, zSign in { -1, 1 } do
			part({
				Name = zSign < 0 and "PostNorth" or "PostSouth",
				Size = Vector3.new(G.PostThickness, G.Height, G.PostThickness),
				CFrame = CFrame.new(goalX, postY, zSign * halfGoalW),
				Color = G.PostColor,
				Material = Enum.Material.Metal,
				Parent = goalFolder,
			})
		end

		-- Crossbar
		part({
			Name = "Crossbar",
			Size = Vector3.new(G.PostThickness, G.PostThickness, G.Width + G.PostThickness),
			CFrame = CFrame.new(goalX, P.Y + P.Thickness + G.Height, 0),
			Color = G.PostColor,
			Material = Enum.Material.Metal,
			Parent = goalFolder,
		})

		-- Back bar + net volume (visual only)
		local backX = goalX + inward * G.Depth
		part({
			Name = "BackBar",
			Size = Vector3.new(G.PostThickness, G.Height, G.Width + G.PostThickness),
			CFrame = CFrame.new(backX, postY, 0),
			Color = G.PostColor,
			Material = Enum.Material.Metal,
			Parent = goalFolder,
			Transparency = 0.15,
		})

		part({
			Name = "Net",
			Size = Vector3.new(G.Depth, G.Height, G.Width),
			CFrame = CFrame.new(goalX + inward * (G.Depth / 2), postY, 0),
			Color = G.NetColor,
			Material = Enum.Material.Fabric,
			Transparency = G.NetTransparency,
			CanCollide = false,
			Parent = goalFolder,
			CastShadow = false,
		})

		-- Goal mouth sensor (future scoring)
		local sensor = part({
			Name = "MouthSensor",
			Size = Vector3.new(2, G.Height - 1, G.Width - 2),
			CFrame = CFrame.new(goalX + inward * 1.5, postY, 0),
			Transparency = 1,
			CanCollide = false,
			Parent = goalFolder,
			CastShadow = false,
		})
		sensor:SetAttribute("GoalSide", side < 0 and "West" or "East")
	end

	-- Soft perimeter walls so the ball stays near the grounds
	local walls = Instance.new("Folder")
	walls.Name = "Perimeter"
	walls.Parent = pitchFolder
	local wallH = 8
	local wallT = 2
	local margin = 6
	part({
		Name = "WallNorth",
		Size = Vector3.new(P.Length + margin * 2, wallH, wallT),
		CFrame = CFrame.new(0, wallH / 2, -(halfW + margin)),
		Transparency = 1,
		Parent = walls,
	})
	part({
		Name = "WallSouth",
		Size = Vector3.new(P.Length + margin * 2, wallH, wallT),
		CFrame = CFrame.new(0, wallH / 2, halfW + margin),
		Transparency = 1,
		Parent = walls,
	})
	part({
		Name = "WallWest",
		Size = Vector3.new(wallT, wallH, P.Width + margin * 2),
		CFrame = CFrame.new(-(halfL + margin + G.Depth), wallH / 2, 0),
		Transparency = 1,
		Parent = walls,
	})
	part({
		Name = "WallEast",
		Size = Vector3.new(wallT, wallH, P.Width + margin * 2),
		CFrame = CFrame.new(halfL + margin + G.Depth, wallH / 2, 0),
		Transparency = 1,
		Parent = walls,
	})

	return pitchFolder
end

function PitchBuilder.createBall(parent: Instance): Part
	local B = Constants.Ball
	local ball = Instance.new("Part")
	ball.Name = "Ball"
	ball.Shape = Enum.PartType.Ball
	ball.Size = Vector3.new(B.Diameter, B.Diameter, B.Diameter)
	ball.Color = B.Color
	ball.Material = Enum.Material.SmoothPlastic
	ball.Anchored = false
	ball.CanCollide = true
	ball.CFrame = CFrame.new(0, B.SpawnY, 0)
	ball.CustomPhysicalProperties = PhysicalProperties.new(B.Density, B.Friction, B.Elasticity)
	ball.TopSurface = Enum.SurfaceType.Smooth
	ball.BottomSurface = Enum.SurfaceType.Smooth
	ball.Parent = parent

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "KickPrompt"
	prompt.ActionText = "Kick"
	prompt.ObjectText = "Ball"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = B.PromptDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = ball

	return ball
end

function PitchBuilder.createSpawn(parent: Instance): SpawnLocation
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "GroundsSpawn"
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Anchored = true
	spawn.CanCollide = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Material = Enum.Material.SmoothPlastic
	spawn.Color = Color3.fromRGB(30, 90, 40)
	spawn.CFrame = CFrame.new(Constants.Spawn.OffsetFromCenter)
	spawn.Parent = parent
	return spawn
end

return PitchBuilder
