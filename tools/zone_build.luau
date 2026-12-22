-- Fonctions de construction d'une zone de surface (phase 12). À coller EN ENTIER dans execute_luau (datamodel Edit),
-- suivi de ses propres appels. Coordonnées : (x, z) par rapport au ShipSpot ; hauteurs locales comptées depuis le sol
-- (Y = -1). yaw en degrés : la façade d'un bâtiment est vers -Z à 0, vers -X à 90, vers +Z à 180, vers +X à -90.
-- Ne modifie ni le kit ni les scripts.
-- ATTENTION : B.folder(nom) DÉTRUIT le dossier existant avant de le recréer (relancer un paquet ne duplique rien). Ne
-- l'appelle jamais sur District, qui porte les bâtiments déjà posés : les déplacer et les alléger à la main.
-- Les écrans et pompes des installations regardent -Z à yaw 0 : tourner le Model (ou l'écran) vers son chemin.
-- Après pose : contrôler avec tools/zone_check.luau, et écarter à 25 studs du bord tout rocher existant trop proche.
--
-- Exemple (Mars) :
--   local B = makeZone("Mars", PALETTES.mars)
--   local district, sites, paths = B.zone.District, B.folder("Sites"), B.folder("Paths")
--   B.kit(district, "Lab", "Lab", 158, -72, 90)                                  -- visitable du kit, recoloré
--   B.dome(district, "HabitatDome", 45, 200, 0)                                  -- volume fermé, 10 parts au plus
--   B.path(paths, { { 40, -80 }, { 68, -100 }, { 68, -182 } }, 7)                -- tronçons de chemin
--   B.bollards(paths, { { 40, -80 }, { 68, -100 }, { 68, -182 } }, 7, 50)        -- bornes, hors PNJ et ramassages
--   B.wreck(sites, -150, 150, 30)                                                -- lieu à découvrir

local rgb = Color3.fromRGB
local Smooth, Metal, Neon = Enum.Material.SmoothPlastic, Enum.Material.Metal, Enum.Material.Neon

-- Une zone voisine reprend les mêmes clés avec ses couleurs.
local PALETTES = {
	mars = {
		wall = rgb(232, 224, 212), wallSand = rgb(214, 172, 138), wallClay = rgb(186, 108, 78), wallSteel = rgb(178, 180, 188),
		roof = rgb(150, 66, 42), roofDark = rgb(92, 62, 62), trim = rgb(205, 100, 45), dark = rgb(45, 50, 60),
		metal = rgb(120, 124, 134), metalLight = rgb(210, 212, 218), window = rgb(176, 138, 78), windowCool = rgb(72, 128, 140),
		light = rgb(255, 240, 190), beacon = rgb(90, 220, 205), path = rgb(150, 126, 118), rock = rgb(128, 62, 48),
		rockLight = rgb(166, 88, 58), ice = rgb(175, 220, 235), panel = rgb(40, 70, 140), warning = rgb(235, 170, 50),
		floor = rgb(125, 100, 90),
	},
	earth = {
		wall = rgb(240, 236, 224), wallSand = rgb(214, 196, 146), wallWood = rgb(172, 124, 82), wallSteel = rgb(220, 224, 232),
		roof = rgb(52, 110, 160), roofRed = rgb(184, 90, 62), roofDark = rgb(62, 76, 100), trim = rgb(58, 152, 170),
		dark = rgb(88, 64, 46), metal = rgb(130, 136, 148), metalLight = rgb(220, 224, 232), window = rgb(255, 214, 130),
		windowCool = rgb(130, 200, 232), light = rgb(255, 236, 180), beacon = rgb(255, 208, 120), path = rgb(204, 186, 150),
		floor = rgb(168, 148, 118), warning = rgb(240, 180, 40), leaf = rgb(72, 142, 58), leafLight = rgb(108, 172, 70),
		pine = rgb(44, 100, 66), trunk = rgb(110, 76, 48), water = rgb(58, 132, 190), stone = rgb(170, 166, 154),
		rock = rgb(170, 166, 154),
	},
	moon = {
		wall = rgb(232, 234, 240), wallSand = rgb(196, 198, 206), wallClay = rgb(168, 172, 184), wallSteel = rgb(214, 220, 230),
		roof = rgb(64, 112, 190), roofDark = rgb(70, 76, 92), trim = rgb(250, 200, 56), dark = rgb(52, 58, 72),
		metal = rgb(130, 138, 152), metalLight = rgb(222, 226, 234), window = rgb(120, 180, 235), windowCool = rgb(80, 170, 255),
		light = rgb(225, 240, 255), beacon = rgb(80, 170, 255), path = rgb(116, 122, 142), floor = rgb(140, 146, 160),
		warning = rgb(250, 196, 40), panel = rgb(40, 70, 140), rock = rgb(128, 128, 134), rockLight = rgb(158, 158, 164),
		ice = rgb(190, 225, 240), regolith = rgb(146, 146, 152), foil = rgb(214, 170, 72),
	},
	mercury = {
		wall = rgb(190, 134, 74), wallSand = rgb(212, 164, 94), wallClay = rgb(142, 92, 54), wallSteel = rgb(166, 118, 72),
		roof = rgb(112, 76, 48), roofDark = rgb(74, 54, 42), trim = rgb(255, 122, 30), dark = rgb(48, 40, 36),
		metal = rgb(128, 104, 84), metalLight = rgb(224, 194, 144), window = rgb(214, 128, 52), windowCool = rgb(255, 170, 80),
		light = rgb(255, 214, 160), beacon = rgb(255, 128, 32), path = rgb(82, 68, 58), floor = rgb(110, 90, 72),
		warning = rgb(255, 122, 30), panel = rgb(52, 44, 60), rock = rgb(98, 88, 80), rockLight = rgb(126, 112, 100),
		ice = rgb(200, 232, 244), regolith = rgb(112, 100, 90), foil = rgb(226, 170, 90),
	},
	venus = {
		wall = rgb(240, 228, 196), wallSand = rgb(222, 190, 132), roof = rgb(214, 132, 34), roofDark = rgb(122, 76, 40),
		trim = rgb(255, 160, 42), dark = rgb(70, 56, 50), metal = rgb(150, 136, 118), metalLight = rgb(236, 228, 210),
		window = rgb(255, 190, 80), light = rgb(255, 228, 170), beacon = rgb(255, 170, 50), floor = rgb(172, 150, 116),
		path = rgb(140, 100, 66), deck = rgb(190, 180, 160), rail = rgb(70, 75, 85), glass = rgb(114, 67, 18),
		bag = rgb(246, 232, 194), leaf = rgb(92, 150, 70), leafLight = rgb(140, 180, 72),
	},
	belt = {
		wall = rgb(104, 110, 114), wallSand = rgb(132, 136, 138), roof = rgb(46, 52, 58), roofDark = rgb(64, 70, 76),
		trim = rgb(36, 188, 160), dark = rgb(30, 34, 38), metal = rgb(92, 98, 106), metalLight = rgb(176, 184, 188),
		window = rgb(50, 152, 136), light = rgb(200, 255, 235), beacon = rgb(50, 240, 190), floor = rgb(74, 78, 84),
		path = rgb(52, 56, 62), rock = rgb(84, 76, 72), rockDark = rgb(60, 55, 54), salt = rgb(236, 246, 250),
		ore = rgb(140, 112, 96), ice = rgb(178, 224, 232),
	},
}

local function makeZone(zoneName, palette)
	local zone = workspace.Surfaces[zoneName]
	local spot = zone:FindFirstChild("ShipSpot", true).Position
	local Config = game:GetService("ReplicatedStorage").Shared.Config
	local P = palette
	local B = { zone = zone, spot = spot, palette = P }

	local function world(x, z, height)
		return spot + Vector3.new(x, -1 + (height or 0), z)
	end

	function B.folder(name)
		local old = zone:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		local folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = zone
		return folder
	end

	-- opts : shape, rot (CFrame), nc (sans collision), t (transparence), shadow
	local function part(parent, name, cframe, size, color, material, opts)
		opts = opts or {}
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Size, p.Color, p.Material = name, true, size, color, material or Smooth
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		if opts.shape then
			p.Shape = opts.shape
		end
		p.CFrame = cframe * (opts.rot or CFrame.identity)
		p.Transparency = opts.t or 0
		if opts.nc then
			p.CanCollide, p.CanQuery, p.CanTouch = false, false, false
		end
		p.CastShadow = if opts.shadow ~= nil then opts.shadow else not (material == Neon or size.Magnitude < 7 or opts.nc)
		p.Parent = parent
		return p
	end

	-- Model posé au sol en (x, z) : renvoie add(nom, x, y, z locaux, taille, couleur, matière, opts) et le Model.
	-- `building` : "open" ou "closed" (Attribute Building) ; nil pour un décor.
	function B.model(parent, name, x, z, yaw, building)
		local model = Instance.new("Model")
		model.Name = name
		local base = CFrame.new(world(x, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0)
		model.WorldPivot = base
		if building then
			model:SetAttribute("Building", building)
		end
		model.Parent = parent
		local function add(partName, lx, ly, lz, size, color, material, opts)
			return part(model, partName, base * CFrame.new(lx, ly, lz), size, color, material, opts)
		end
		return add, model
	end

	local upright = CFrame.Angles(0, 0, math.rad(90)) -- cylindre debout : Size = (hauteur, diamètre, diamètre)
	local alongZ = CFrame.Angles(0, math.rad(90), 0) -- cylindre couché le long de Z
	local Cylinder, Ball = Enum.PartType.Cylinder, Enum.PartType.Ball
	local V = Vector3.new
	local function cylinder(add, name, x, y, z, height, diameter, color, material, opts)
		opts = opts or {}
		opts.shape, opts.rot = Cylinder, opts.rot or upright
		return add(name, x, y, z, V(height, diameter, diameter), color, material, opts)
	end

	-- Bâtiment du kit : paint = { PréfixeDeNom = couleur }, drop = { NomDePart = true } pour alléger un volume fermé.
	function B.kit(parent, kitName, name, x, z, yaw, paint, drop)
		local model = game:GetService("ServerStorage").Assets.Buildings[kitName]:Clone()
		model.Name = name
		model:PivotTo(CFrame.new(world(x, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0))
		for _, p in model:GetDescendants() do
			if p:IsA("BasePart") then
				if drop and drop[p.Name] then
					p:Destroy()
				else
					for prefix, color in paint or {} do
						if string.sub(p.Name, 1, #prefix) == prefix then
							p.Color = color
						end
					end
					if p.Size.Magnitude < 7 or p.Material == Neon then
						p.CastShadow = false
					end
				end
			end
		end
		model.Parent = parent
		return model
	end

	----------------------------------------------------------------------------
	-- Volumes fermés (10 parts au plus)
	----------------------------------------------------------------------------
	function B.dome(parent, name, x, z, yaw, wall)
		local add, model = B.model(parent, name, x, z, yaw, "closed")
		cylinder(add, "Drum", 0, 4, 0, 8, 24, wall or P.wall)
		add("Dome", 0, 8, 0, V(22, 22, 22), P.wallSteel, Smooth, { shape = Ball })
		cylinder(add, "DomeBand", 0, 8, 0, 1, 25, P.trim)
		add("DoorPorch", 0, 3.5, -12, V(8, 7, 3), P.roof)
		add("Door", 0, 3, -13.6, V(5, 6, 0.3), P.dark, Metal)
		add("DoorLight", 0, 6.4, -13.7, V(3, 0.4, 0.3), P.light, Neon)
		add("WindowLeft", -8.2, 4.8, -8.6, V(5, 2.6, 0.5), P.window, Neon, { rot = CFrame.Angles(0, math.rad(44), 0) })
		add("WindowRight", 8.2, 4.8, -8.6, V(5, 2.6, 0.5), P.window, Neon, { rot = CFrame.Angles(0, math.rad(-44), 0) })
		add("Mast", 0, 21.5, 0, V(0.5, 5, 0.5), P.dark, Metal)
		return model
	end

	function B.pods(parent, name, x, z, yaw, hull)
		local add, model = B.model(parent, name, x, z, yaw, "closed")
		cylinder(add, "PodLeft", -8, 6.5, 1, 22, 11, hull or P.wallSand, Smooth, { rot = alongZ })
		cylinder(add, "PodRight", 8, 6.5, 1, 22, 11, hull or P.wallSand, Smooth, { rot = alongZ })
		add("Link", 0, 4.5, 1, V(8, 9, 10), P.roofDark, Metal)
		add("Door", 0, 3, -4.2, V(5, 6, 0.3), P.trim)
		add("LegFront", 0, 0.6, -8, V(26, 1.2, 2), P.dark, Metal)
		add("LegBack", 0, 0.6, 10, V(26, 1.2, 2), P.dark, Metal)
		cylinder(add, "PortLeft", -8, 6.5, -10.1, 0.4, 5, P.window, Neon, { rot = alongZ })
		cylinder(add, "PortRight", 8, 6.5, -10.1, 0.4, 5, P.window, Neon, { rot = alongZ })
		add("Beacon", 0, 9.4, 1, V(1.2, 0.8, 1.2), P.beacon, Neon)
		return model
	end

	function B.stack(parent, name, x, z, yaw, wall)
		local add, model = B.model(parent, name, x, z, yaw, "closed")
		add("Ground", 0, 5, 0, V(28, 10, 18), wall or P.wallClay)
		add("Upper", -4, 14.5, 1, V(18, 9, 16), P.wall)
		add("UpperRoof", -4, 19.4, 1, V(20, 0.8, 18), P.roofDark, Metal)
		add("Rail", 9.5, 10.8, 0, V(8, 1.6, 17), P.trim, Smooth, { t = 0.35 })
		add("Door", 6, 3.5, -9.1, V(5, 7, 0.3), P.dark, Metal)
		add("Canopy", 6, 7.8, -10.2, V(8, 0.5, 2.6), P.trim)
		add("WindowGround", -6, 5, -9.1, V(10, 3, 0.3), P.window, Neon)
		add("WindowUpper", -4, 15, -7.1, V(12, 3, 0.3), P.window, Neon)
		add("Tank", 9, 13.2, 3, V(5, 5, 5), P.metalLight, Metal, { shape = Ball })
		return model
	end

	function B.tower(parent, name, x, z, yaw)
		local add, model = B.model(parent, name, x, z, yaw, "closed")
		add("Base", 0, 4, 0, V(14, 8, 14), P.wall)
		add("Shaft", 0, 17, 0, V(8, 18, 8), P.wallClay)
		add("Cab", 0, 29, 0, V(14, 6, 14), P.windowCool, Enum.Material.Glass, { t = 0.2 })
		add("CabFloor", 0, 25.6, 0, V(16, 0.8, 16), P.roofDark, Metal)
		add("CabRoof", 0, 32.6, 0, V(17, 1.2, 17), P.roof, Metal)
		add("Antenna", 0, 37, 0, V(0.6, 8, 0.6), P.dark, Metal)
		add("Beacon", 0, 41.5, 0, V(1.4, 1.4, 1.4), rgb(255, 80, 60), Neon, { shape = Ball })
		add("Door", 0, 3.5, -7.1, V(5, 7, 0.3), P.dark, Metal)
		add("Stripe", 0, 8.4, 0, V(14.6, 0.8, 14.6), P.trim)
		return model
	end

	function B.warehouse(parent, name, x, z, yaw, wall)
		local add, model = B.model(parent, name, x, z, yaw, "closed")
		add("Body", 0, 5, 0, V(32, 10, 18), wall or P.wallSand)
		cylinder(add, "Vault", 0, 10, 0, 32, 14, P.wallSteel, Metal, { rot = CFrame.identity })
		add("Door", -6, 4, -9.1, V(12, 8, 0.3), P.roofDark, Enum.Material.DiamondPlate)
		add("Stripe", 0, 9.2, -9.1, V(32, 1, 0.3), P.warning)
		add("SideDoor", 10, 3.5, -9.1, V(5, 7, 0.3), P.trim)
		add("LightDoor", -6, 8.6, -9.3, V(4, 0.5, 0.3), P.light, Neon)
		add("CrateLarge", 18.5, 2, -6, V(4, 4, 4), rgb(160, 112, 70), Enum.Material.WoodPlanks)
		add("CrateSmall", 18.5, 1.3, -1.5, V(2.6, 2.6, 2.6), P.trim)
		return model
	end

	function B.plant(parent, name, x, z, yaw)
		local add, model = B.model(parent, name, x, z, yaw, "closed")
		add("Body", -6, 4.5, 0, V(18, 9, 16), P.wallSteel, Metal)
		add("Roof", -6, 9.5, 0, V(19, 1, 17), P.roofDark, Metal)
		cylinder(add, "TankA", 9, 7, -3, 14, 9, P.metalLight, Metal)
		cylinder(add, "TankB", 9, 5, 7, 10, 7, P.wallClay, Metal)
		add("Pipe", 4, 10.5, -3, V(10, 1.2, 1.2), P.trim, Metal)
		add("Door", -8, 3.5, -8.1, V(5, 7, 0.3), P.dark, Metal)
		add("Gauge", -1.5, 5.5, -8.1, V(4, 2, 0.3), P.beacon, Neon)
		cylinder(add, "Chimney", -10, 12.5, 3, 5, 3, P.dark, Metal)
		return model
	end

	function B.clinic(parent, name, x, z, yaw)
		local add, model = B.model(parent, name, x, z, yaw, "closed")
		add("Body", 0, 5.5, 0, V(22, 11, 18), P.wall)
		add("Roof", 0, 11.6, 0, V(24, 1.2, 20), P.wallSteel, Metal)
		add("Door", 0, 3.5, -9.1, V(7, 7, 0.3), P.windowCool, Neon)
		add("Canopy", 0, 7.8, -10.5, V(11, 0.6, 3), P.beacon)
		add("CrossV", 0, 13.9, -9.2, V(1.2, 3.6, 0.5), P.beacon, Neon)
		add("CrossH", 0, 13.9, -9.2, V(3.6, 1.2, 0.5), P.beacon, Neon)
		add("WindowLeft", -7.5, 5.5, -9.1, V(5, 3, 0.3), P.window, Neon)
		add("WindowRight", 7.5, 5.5, -9.1, V(5, 3, 0.3), P.window, Neon)
		add("Band", 0, 0.8, 0, V(22.6, 1.6, 18.6), P.roof)
		return model
	end

	-- Visitable bon marché : abri ouvert en façade, plancher à -0,6 comme le kit.
	function B.garage(parent, name, x, z, yaw, wall)
		local add, model = B.model(parent, name, x, z, yaw, "open")
		add("Floor", 0, 0.2, 0, V(26, 0.4, 20), P.floor, Enum.Material.Concrete)
		add("WallBack", 0, 6, 9.5, V(26, 12, 1), wall or P.wallClay)
		add("WallLeft", -12.5, 6, -0.5, V(1, 12, 19), wall or P.wallClay)
		add("WallRight", 12.5, 6, -0.5, V(1, 12, 19), wall or P.wallClay)
		add("Roof", 0, 12.5, -0.5, V(28, 1, 22), P.roofDark, Metal)
		add("Lintel", 0, 11, -10, V(24, 2, 0.8), P.warning)
		add("Workbench", -3, 2, 7.6, V(14, 3.2, 2.6), P.metal, Metal)
		add("Screen", -3, 6.4, 8.8, V(8, 3.6, 0.3), P.windowCool, Neon)
		add("Shelf", 10.6, 3.4, 3, V(2.6, 6, 8), P.trim)
		add("LightCeiling", 0, 11.8, 0, V(8, 0.4, 3), P.light, Neon)
		add("SpareWheel", -10.4, 2.1, 2, V(1.6, 3.4, 3.4), P.dark, Smooth, { shape = Cylinder })
		return model
	end

	----------------------------------------------------------------------------
	-- Chemins et bornes
	----------------------------------------------------------------------------
	-- Dalles basses sans collision (dessus à 0,12 du sol) : elles ne gênent ni les pas ni les raycasts.
	function B.path(parent, points, width)
		for i = 1, #points - 1 do
			local a, b = world(points[i][1], points[i][2]), world(points[i + 1][1], points[i + 1][2])
			local length = (b - a).Magnitude
			part(parent, "PathSlab", CFrame.lookAt((a + b) / 2, b), V(width or 7, 0.24, length + (width or 7) * 0.5),
				P.path, Enum.Material.Concrete, { nc = true })
		end
	end

	local function nearReserved(position)
		local Flight, Npcs = require(Config.Flight:Clone()), require(Config.Npcs:Clone())
		local Points = require(Config.PointsOfInterest:Clone())
		local offset = position - spot
		if offset.X > -24 and offset.X < 84 and math.abs(offset.Z) < 82 then
			return true
		end
		local list = table.clone(Flight.quests.collectPoints)
		for _, entry in Npcs do
			if entry.zone == zoneName then
				table.insert(list, entry.position)
			end
		end
		for _, entry in Points do
			if entry.zone == zoneName then
				table.insert(list, entry.position)
			end
		end
		for _, reserved in list do
			if ((reserved - offset) * V(1, 0, 1)).Magnitude < 9 then
				return true
			end
		end
		return false
	end

	-- Une borne tous les `spacing` studs à droite du tracé ; saute les zones réservées et les obstacles.
	function B.bollards(parent, points, width, spacing)
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { zone }
		local carried = spacing / 2
		for i = 1, #points - 1 do
			local a, b = world(points[i][1], points[i][2]), world(points[i + 1][1], points[i + 1][2])
			local direction, length = (b - a).Unit, (b - a).Magnitude
			local side = direction:Cross(Vector3.yAxis)
			local d = carried
			while d < length do
				local at = a + direction * d + side * ((width or 7) / 2 + 1.5)
				local blocked = nearReserved(at)
				for _, found in workspace:GetPartBoundsInBox(CFrame.new(at + V(0, 3, 0)), V(3, 4, 3), params) do
					blocked = blocked or found.CanCollide
				end
				if not blocked then
					part(parent, "BollardPost", CFrame.new(at + V(0, 1.4, 0)), V(0.7, 2.8, 0.7), P.dark, Metal)
					part(parent, "BollardLamp", CFrame.new(at + V(0, 3.05, 0)), V(1.1, 0.5, 1.1), P.beacon, Neon, { nc = true })
				end
				d += spacing
			end
			carried = d - length
		end
	end

	----------------------------------------------------------------------------
	-- Lieux à découvrir et installations
	----------------------------------------------------------------------------
	-- Épave d'une sonde anonyme à demi enfouie (fiction).
	function B.wreck(parent, x, z, yaw)
		local add, model = B.model(parent, "ProbeWreck", x, z, yaw)
		cylinder(add, "Scorch", 0, 0.1, 2, 0.2, 30, rgb(96, 52, 44), Enum.Material.Sand, { nc = true })
		add("Hull", 0, 2.6, 0, V(9, 6, 12), P.metalLight, Metal, { rot = CFrame.Angles(math.rad(14), 0, math.rad(17)) })
		add("HullBand", -0.3, 3.1, 0, V(9.4, 1.2, 12.2), P.warning, Metal, { rot = CFrame.Angles(math.rad(14), 0, math.rad(17)) })
		cylinder(add, "Nozzle", 0.6, 2.4, 7.4, 3, 4.6, P.dark, Metal, { rot = CFrame.Angles(math.rad(14), math.rad(90), 0) })
		cylinder(add, "Dish", -9, 2.6, -4, 0.7, 10, P.metalLight, Metal, { rot = CFrame.Angles(0, math.rad(35), math.rad(58)) })
		add("DishArm", -6, 2.2, -2.6, V(6, 0.6, 0.6), P.dark, Metal, { rot = CFrame.Angles(0, math.rad(25), math.rad(-12)) })
		add("PanelStanding", 9.5, 3, 1, V(9, 0.4, 6), P.panel, Metal, { rot = CFrame.Angles(0, math.rad(-20), math.rad(38)) })
		add("PanelFallen", 7, 0.35, -10, V(8, 0.3, 5), P.panel, Metal, { rot = CFrame.Angles(0, math.rad(40), 0) })
		add("LegStrut", -5, 1.2, 6, V(7, 0.8, 0.8), P.dark, Metal, { rot = CFrame.Angles(0, math.rad(-40), math.rad(20)) })
		add("Mound", 1, 0.2, -7, V(12, 1.6, 6), P.rockLight, Enum.Material.Sand, { rot = CFrame.Angles(0, math.rad(8), 0) })
		add("Debris", -11, 0.6, 8, V(2.4, 1.2, 1.8), P.metal, Metal, { rot = CFrame.Angles(0, math.rad(20), math.rad(12)) })
		add("Blink", 2.2, 6.3, -3, V(0.8, 0.8, 0.8), rgb(255, 120, 60), Neon, { shape = Ball })
		return model
	end

	-- Surplomb rocheux avec glace, ouvert vers -Z (on entre à pied).
	function B.overhang(parent, x, z, yaw)
		local add, model = B.model(parent, "IceOverhang", x, z, yaw)
		local rock, sand = Enum.Material.Rock, Enum.Material.Sandstone
		add("Back", 0, 9, 15, V(40, 18, 8), P.rock, rock)
		add("SideLeft", -18, 8, 4, V(8, 16, 22), P.rockLight, sand, { rot = CFrame.Angles(0, math.rad(-8), 0) })
		add("SideRight", 18, 7, 5, V(8, 14, 20), P.rock, rock, { rot = CFrame.Angles(0, math.rad(10), 0) })
		add("Roof", 0, 18, 3, V(46, 5, 30), P.rockLight, sand, { rot = CFrame.Angles(math.rad(-4), 0, 0) })
		add("Crown", -5, 23, 8, V(24, 6, 16), P.rock, rock, { rot = CFrame.Angles(0, math.rad(17), 0) })
		cylinder(add, "IceFloor", 2, 0.12, 4, 0.24, 18, P.ice, Enum.Material.Ice, { nc = true })
		for i, data in { { -10, 8, 7, 14 }, { -6.5, 9, 4.5, -10 }, { 9, 9, 6, -16 } } do
			add("IceCrystal" .. i, data[1], data[3] / 2 - 0.3, data[2], V(2.2, data[3], 2.2), P.ice, Neon,
				{ rot = CFrame.Angles(0, math.rad(45), math.rad(data[4])), t = 0.15 })
		end
		add("Boulder", 21, 2.5, -12, V(7, 6, 6), P.rock, rock, { rot = CFrame.Angles(0, math.rad(35), 0) })
		return model
	end

	-- Trois antennes paraboliques, un mât et l'armoire de commande (installation).
	function B.antennaField(parent, x, z, yaw)
		local add, model = B.model(parent, "AntennaField", x, z, yaw)
		for i, at in { { -18, 6 }, { 2, -10 }, { 20, 8 } } do
			add("DishPost" .. i, at[1], 4, at[2], V(1.6, 8, 1.6), P.metal, Metal)
			cylinder(add, "Dish" .. i, at[1], 9.5, at[2], 0.8, 11, P.metalLight, Metal,
				{ rot = upright * CFrame.Angles(0, math.rad(-35), 0) })
		end
		add("Mast", -2, 14, 14, V(1.2, 28, 1.2), P.dark, Metal)
		add("CrossA", -2, 21, 14, V(8, 0.5, 0.5), P.metal, Metal)
		add("CrossB", -2, 25, 14, V(5, 0.5, 0.5), P.metal, Metal)
		add("MastLight", -2, 28.6, 14, V(1.2, 1.2, 1.2), rgb(255, 80, 60), Neon, { shape = Ball })
		add("Cabinet", 8, 2.4, 2, V(4, 4.8, 2.4), P.wall, Metal)
		add("CabinetScreen", 8, 3.2, 0.7, V(2.6, 1.6, 0.2), P.beacon, Neon)
		add("CableA", -5, 0.15, 4, V(26, 0.3, 0.5), P.dark, Smooth, { nc = true, rot = CFrame.Angles(0, math.rad(8), 0) })
		add("CableB", 5, 0.15, -4, V(0.5, 0.3, 12), P.dark, Smooth, { nc = true, rot = CFrame.Angles(0, math.rad(-20), 0) })
		return model
	end

	-- Petit cratère (bourrelet franchissable) avec carottier et carottes.
	function B.coreSite(parent, x, z, yaw)
		local add, model = B.model(parent, "CoreCrater", x, z, yaw)
		cylinder(add, "Floor", 0, 0.1, 0, 0.2, 38, rgb(120, 64, 50), Enum.Material.Sand, { nc = true })
		for i = 0, 11 do
			if i ~= 0 and i ~= 1 then -- entrée
				local angle = math.rad(i * 30 - 100)
				add("Rim", math.cos(angle) * 21, 0.7, math.sin(angle) * 21, V(5, 2 + (i % 3) * 0.4, 10), P.rockLight,
					Enum.Material.Sandstone, { rot = CFrame.Angles(0, -angle, 0) })
			end
		end
		for i, lean in { { 3, 0, -28, 0 }, { -1.5, 2.6, 14, -24 }, { -1.5, -2.6, 14, 24 } } do
			add("DrillLeg" .. i, lean[1] + 4, 4.6, lean[2] + 4, V(0.6, 10, 0.6), P.metal, Metal,
				{ rot = CFrame.Angles(math.rad(lean[4]), 0, math.rad(-lean[3])) })
		end
		add("DrillHead", 4, 9.4, 4, V(3, 2.4, 3), P.warning, Metal)
		add("DrillRod", 4, 4.5, 4, V(0.8, 8, 0.8), P.dark, Metal)
		add("Rack", -7, 1.8, -3, V(8, 0.5, 4), P.metal, Metal)
		add("RackStand", -7, 0.8, -3, V(6, 1.6, 2), P.dark, Metal)
		for i, color in { P.rock, P.wallSand, P.ice } do
			cylinder(add, "Core" .. i, -7, 2.5, -4.6 + i * 1.1, 7, 0.9, color, Enum.Material.Slate, { rot = CFrame.identity })
		end
		add("FlagPole", -10, 3, 9, V(0.4, 6, 0.4), P.metalLight, Metal)
		add("Flag", -8.6, 5.2, 9, V(2.6, 1.6, 0.2), P.trim, Smooth, { nc = true })
		return model
	end

	-- Derrick de forage avec sa pompe (installation).
	function B.drillRig(parent, x, z, yaw)
		local add, model = B.model(parent, "NorthDrill", x, z, yaw)
		add("Pad", 0, 0.15, 0, V(18, 0.3, 18), P.floor, Enum.Material.DiamondPlate, { nc = true })
		for i, at in { { -5, -5 }, { 5, -5 }, { -5, 5 }, { 5, 5 } } do
			add("Leg" .. i, at[1] * 0.62, 11, at[2] * 0.62, V(0.9, 23, 0.9), P.warning, Metal,
				{ rot = CFrame.Angles(math.rad(-at[2] * 1.7), 0, math.rad(at[1] * 1.7)) })
		end
		add("Crown", 0, 22.5, 0, V(5, 1.4, 5), P.dark, Metal)
		add("Rod", 0, 11, 0, V(0.8, 22, 0.8), P.metal, Metal)
		add("Engine", 0, 2, 0, V(4, 4, 4), P.wallSteel, Metal)
		add("Pump", 8, 1.8, 6, V(3.4, 3.6, 2.6), P.trim, Metal)
		add("PumpScreen", 8, 2.6, 4.6, V(2, 1, 0.2), P.beacon, Neon)
		add("Pipe", 4.5, 1, 3.5, V(8, 0.9, 0.9), P.metalLight, Metal, { rot = CFrame.Angles(0, math.rad(-38), 0) })
		return model
	end

	-- Dépôt de carburant du port : deux cuves et la borne de pompe, façade -Z (installation).
	function B.fuelDepot(parent, x, z, yaw)
		local add, model = B.model(parent, "FuelDepot", x, z, yaw)
		add("Pad", 0, 0.15, 0, V(24, 0.3, 14), P.floor, Enum.Material.DiamondPlate, { nc = true })
		for i, lx in { -7, 3 } do
			cylinder(add, "Tank" .. i, lx, 6, 2, 12, 8, P.metalLight, Metal)
			cylinder(add, "TankBand" .. i, lx, 9, 2, 1.4, 8.3, P.warning)
		end
		add("Pipe", -2, 3, 2, V(4, 1, 1), P.trim, Metal)
		add("Pump", 9.5, 2, -3, V(2.6, 4, 2), P.trim, Metal)
		add("PumpScreen", 9.5, 2.9, -4.1, V(1.8, 1.2, 0.2), P.beacon, Neon)
		add("Hose", 6.2, 0.9, -3, V(4.4, 0.5, 0.5), P.dark, Smooth)
		return model
	end

	function B.rover(parent, x, z, yaw)
		local add, model = B.model(parent, "Rover", x, z, yaw)
		add("Chassis", 0, 2.4, 0, V(7, 1.4, 11), P.metalLight, Metal)
		add("Cabin", 0, 4.5, -2.2, V(6, 3, 5), P.windowCool, Enum.Material.Glass, { t = 0.25 })
		add("Cargo", 0, 3.8, 3, V(5.4, 1.6, 4), P.trim)
		for i, at in { { -4, -3.8 }, { 4, -3.8 }, { -4, 3.8 }, { 4, 3.8 } } do
			add("Wheel" .. i, at[1], 1.6, at[2], V(1.4, 3.2, 3.2), P.dark, Smooth, { shape = Cylinder })
		end
		add("Mast", 2, 7.2, -1, V(0.3, 2.6, 0.3), P.dark, Metal)
		return model
	end

	-- Vanne d'eau sur sa canalisation (installation).
	function B.valve(parent, x, z, yaw)
		local add, model = B.model(parent, "WaterValve", x, z, yaw)
		cylinder(add, "PipeGround", 0, 1, 0, 14, 1.4, P.metal, Metal, { rot = CFrame.identity })
		add("Riser", 0, 2.4, 0, V(1.2, 2.8, 1.2), P.metal, Metal)
		cylinder(add, "Wheel", 0, 3.4, -1.1, 0.4, 2.6, P.trim, Metal, { rot = alongZ })
		add("Gauge", 3, 2.5, 0, V(1.4, 1.4, 0.6), P.beacon, Neon)
		return model
	end

	----------------------------------------------------------------------------
	-- Nature et bourg (Terre, 12.11) : utilisent les clés de PALETTES.earth
	----------------------------------------------------------------------------
	-- yaw qui tourne la façade (-Z) du point (x, z) vers (tx, tz).
	function B.facing(x, z, tx, tz)
		return math.deg(math.atan2(-(tx - x), -(tz - z)))
	end

	local function light(target, range, color)
		local l = Instance.new("PointLight") -- 6 au plus par zone, celles du kit comprises
		l.Range, l.Color, l.Parent = range, color or P.light, target
	end

	-- WedgePart : mêmes arguments que add, pente descendant vers -Z avant `turn` (demi-tour).
	local function wedge(model, name, x, z, lx, ly, lz, size, color, material, turn)
		local p = Instance.new("WedgePart")
		p.Name, p.Anchored, p.Size, p.Color, p.Material = name, true, size, color, material or Smooth
		p.CFrame = CFrame.new(world(x, z)) * CFrame.Angles(0, math.rad(model:GetAttribute("Yaw") or 0), 0)
			* CFrame.new(lx, ly, lz) * CFrame.Angles(0, turn or 0, 0)
		p.Parent = model
		return p
	end

	-- kind : "Pine" (4 parts), "Oak" (3), "Birch" (2) ; feuillage sans collision.
	function B.tree(parent, kind, x, z)
		local add, model = B.model(parent, kind .. "Tree", x, z, 0)
		if kind == "Pine" then
			add("Trunk", 0, 2.5, 0, V(2, 5, 2), P.trunk, Enum.Material.WoodPlanks)
			for i, d in { { 6, 12, 3.6 }, { 9.4, 8.6, 3.4 }, { 12.6, 5, 3.2 } } do
				cylinder(add, "Tier" .. i, 0, d[1], 0, d[3], d[2], P.pine, Enum.Material.Grass, { nc = true })
			end
		elseif kind == "Oak" then
			add("Trunk", 0, 5, 0, V(2.4, 10, 2.4), P.trunk, Enum.Material.WoodPlanks)
			add("Crown", 0, 13, 0, V(12, 12, 12), P.leaf, Enum.Material.Grass, { shape = Ball, nc = true })
			add("CrownSmall", 3.5, 17, 2, V(8, 8, 8), P.leafLight, Enum.Material.Grass, { shape = Ball, nc = true })
		else
			add("Trunk", 0, 6, 0, V(1.4, 12, 1.4), rgb(230, 228, 216))
			add("Crown", 0, 13.5, 0, V(8, 8, 8), P.leafLight, Enum.Material.Grass, { shape = Ball, nc = true })
		end
		return model
	end

	-- Lampadaires (2 parts) aux points donnés : { { x, z }, … }.
	function B.lamps(parent, points)
		for _, at in points do
			part(parent, "LampPost", CFrame.new(world(at[1], at[2], 3.5)), V(0.6, 7, 0.6), P.dark, Enum.Material.WoodPlanks)
			part(parent, "LampGlobe", CFrame.new(world(at[1], at[2], 7.5)), V(1.6, 1.6, 1.6), P.beacon, Neon, { shape = Ball, nc = true })
		end
	end

	-- Maison à toit en pignon, volume fermé de 7 parts.
	function B.cottage(parent, name, x, z, yaw, wall, roof)
		local add, model = B.model(parent, name, x, z, yaw, "closed")
		model:SetAttribute("Yaw", yaw)
		add("Body", 0, 4.5, 0, V(18, 9, 13), wall)
		wedge(model, "RoofFront", x, z, 0, 12, -3.75, V(20.5, 6, 7.5), roof)
		wedge(model, "RoofBack", x, z, 0, 12, 3.75, V(20.5, 6, 7.5), roof, nil, math.pi)
		model:SetAttribute("Yaw", nil)
		add("Door", 0, 3, -6.6, V(4, 6, 0.3), P.dark, Enum.Material.WoodPlanks)
		add("WindowLeft", -5.6, 4.6, -6.6, V(3.8, 3, 0.3), P.window, Neon)
		add("WindowRight", 5.6, 4.6, -6.6, V(3.8, 3, 0.3), P.window, Neon)
		add("Chimney", 6, 13.5, 2.5, V(2, 5, 2), P.roofDark, Enum.Material.Brick)
		return model
	end

	-- Observatoire visitable (18 parts) : salle carrée, coupole en disques, lunette.
	function B.observatory(parent, x, z, yaw)
		local add, model = B.model(parent, "Observatory", x, z, yaw, "open")
		add("Floor", 0, 0.2, 0, V(24, 0.4, 24), P.floor, Enum.Material.WoodPlanks)
		add("WallBack", 0, 5.5, 11.5, V(24, 11, 1), P.wall)
		add("WallLeft", -11.5, 5.5, 0, V(1, 11, 22), P.wall)
		add("WallRight", 11.5, 5.5, 0, V(1, 11, 22), P.wall)
		add("WallFrontLeft", -8, 5.5, -11.5, V(8, 11, 1), P.wall)
		add("WallFrontRight", 8, 5.5, -11.5, V(8, 11, 1), P.wall)
		add("Lintel", 0, 9.8, -11.5, V(8, 2.4, 1), P.trim)
		cylinder(add, "DomeRing", 0, 11.7, 0, 1.4, 31, P.roofDark, Metal)
		cylinder(add, "DomeLower", 0, 14.6, 0, 4.4, 24, P.metalLight, Metal)
		cylinder(add, "DomeMiddle", 0, 18.3, 0, 3, 17, P.metalLight, Metal)
		cylinder(add, "DomeTop", 0, 20.6, 0, 1.6, 9, P.roof, Metal)
		cylinder(add, "OuterTube", 0, 20.5, -8, 15, 3.6, P.roof, Metal, { rot = CFrame.Angles(math.rad(36), 0, 0) * alongZ })
		add("Pier", 0, 2.4, 3, V(3, 4, 3), P.metal, Metal)
		cylinder(add, "Telescope", 0, 6.2, 2.2, 8, 1.8, P.metalLight, Metal, { rot = CFrame.Angles(math.rad(40), 0, 0) * alongZ })
		add("StarMap", 0, 6, 10.8, V(12, 6, 0.3), rgb(40, 60, 120), Neon)
		add("Desk", -8, 2, 5, V(3, 3.2, 8), P.dark, Enum.Material.WoodPlanks)
		light(add("LightCeiling", 0, 10.8, 0, V(7, 0.4, 7), P.light, Neon), 24)
		add("DoorSign", 0, 9.8, -12.1, V(5, 1, 0.3), P.light, Neon)
		return model
	end

	-- Serre visitable (19 parts) : verrières en pignon, bacs de culture.
	function B.greenhouse(parent, x, z, yaw)
		local add, model = B.model(parent, "Greenhouse", x, z, yaw, "open")
		local glass = Enum.Material.Glass
		local function pane(name, lx, ly, lz, size)
			add(name, lx, ly, lz, size, P.windowCool, glass, { t = 0.55 })
		end
		add("Floor", 0, 0.2, 0, V(30, 0.4, 20), P.floor, Enum.Material.WoodPlanks)
		pane("GlassBack", 0, 4.4, 9.7, V(30, 8, 0.6))
		pane("GlassLeft", -14.7, 4.4, 0, V(0.6, 8, 19))
		pane("GlassRight", 14.7, 4.4, 0, V(0.6, 8, 19))
		pane("GlassFrontLeft", -10, 4.4, -9.7, V(9.4, 8, 0.6))
		pane("GlassFrontRight", 10, 4.4, -9.7, V(9.4, 8, 0.6))
		model:SetAttribute("Yaw", yaw)
		wedge(model, "RoofFront", x, z, 0, 11, -5, V(31, 5.2, 10), P.windowCool, glass).Transparency = 0.5
		wedge(model, "RoofBack", x, z, 0, 11, 5, V(31, 5.2, 10), P.windowCool, glass, math.pi).Transparency = 0.5
		model:SetAttribute("Yaw", nil)
		add("Ridge", 0, 13.8, 0, V(31.4, 0.6, 0.8), P.wall)
		add("FrameFront", 0, 8.6, -9.8, V(31, 0.8, 0.8), P.wall)
		add("PostLeft", -4.9, 4.2, -9.8, V(0.8, 8, 0.8), P.wall)
		add("PostRight", 4.9, 4.2, -9.8, V(0.8, 8, 0.8), P.wall)
		add("BedLeft", -10, 1.2, 1, V(5, 1.6, 13), P.dark, Enum.Material.WoodPlanks)
		add("BedRight", 10, 1.2, 1, V(5, 1.6, 13), P.dark, Enum.Material.WoodPlanks)
		for i, d in { { -10, -3, 3.6 }, { -10, 4, 4.4 }, { 10, -3, 4.2 }, { 10, 4, 3.4 } } do
			add("Plant" .. i, d[1], 2 + d[3] / 2 - 0.3, d[2], V(d[3], d[3], d[3]), if i % 2 == 0 then P.leafLight else P.leaf,
				Enum.Material.Grass, { shape = Ball, nc = true })
		end
		light(add("LightRidge", 0, 11.6, 0, V(12, 0.3, 1), P.light, Neon), 22)
		return model
	end

	-- Fusée d'exposition anonyme (fiction), plaque du côté -Z. Texte : cloner un SurfaceGui existant sur "Plaque"
	-- et mettre Adornee = nil (le clone garde sinon l'Adornee d'origine et écrit sur l'ancienne enseigne).
	function B.rocket(parent, x, z, yaw)
		local add, model = B.model(parent, "ExhibitRocket", x, z, yaw)
		model:SetAttribute("Yaw", yaw)
		cylinder(add, "Plinth", 0, 0.3, 0, 0.6, 28, P.stone, Enum.Material.Concrete)
		for i = 0, 3 do
			local turn = math.rad(90 * i + 45)
			wedge(model, "Fin" .. i, x, z, -6 * math.sin(turn), 6.1, -6 * math.cos(turn), V(1.2, 11, 5), P.roofRed, Metal, turn)
		end
		model:SetAttribute("Yaw", nil)
		cylinder(add, "Nozzle", 0, 3, 0, 3, 5, P.roofDark, Metal)
		cylinder(add, "Body", 0, 19, 0, 29, 8.4, P.wall, Metal)
		cylinder(add, "BandLow", 0, 10, 0, 2.4, 8.7, P.roofRed)
		cylinder(add, "BandHigh", 0, 27, 0, 2.4, 8.7, P.roof)
		cylinder(add, "NoseA", 0, 35, 0, 3, 6.8, P.wall, Metal)
		cylinder(add, "NoseB", 0, 37.7, 0, 2.4, 4.8, P.wall, Metal)
		cylinder(add, "NoseC", 0, 39.9, 0, 2, 2.8, P.roofRed, Metal)
		add("Tip", 0, 41.4, 0, V(1.6, 1.6, 1.6), P.roofRed, Metal, { shape = Ball })
		add("Porthole", 0, 23, -4, V(2.6, 2.6, 1), P.windowCool, Neon, { shape = Ball })
		add("PlaquePost", 0, 1.2, -19, V(0.7, 2.4, 0.7), P.dark, Metal)
		add("Plaque", 0, 3.6, -19, V(7, 2.6, 0.4), rgb(18, 24, 40))
		return model
	end

	-- Lac peu profond : eau sans collision au-dessus du sol praticable. discs = { { dx, dz, diamètre }, … }.
	-- Ponton de x local +8 à +40 (dessus à 1 stud du sol, franchissable à pied).
	function B.lake(parent, x, z, discs)
		local add, model = B.model(parent, "Lake", x, z, 0)
		for i, d in discs do
			cylinder(add, "Shore" .. i, d[1], 0.02 + i * 0.015, d[2], 0.1, d[3], P.wallSand, Enum.Material.Sand, { nc = true })
			cylinder(add, "Water" .. i, d[1], 0.24 + i * 0.012, d[2], 0.3, d[3] - 9, P.water, Smooth, { nc = true })
		end
		add("PontoonDeck", 24, 0.7, 0, V(32, 0.6, 7), P.wallWood, Enum.Material.WoodPlanks)
		for i, at in { { 9, -3.8 }, { 9, 3.8 }, { 23, -3.8 }, { 23, 3.8 } } do
			add("PontoonPost" .. i, at[1], 1, at[2], V(1, 2.4, 1), P.dark, Enum.Material.WoodPlanks)
		end
		add("PontoonLantern", 9, 2.8, -3.8, V(1.2, 1.2, 1.2), P.light, Neon, { shape = Ball })
		return model
	end

	-- Fontaine de place (8 parts) avec sa pompe côté -Z (installation).
	function B.fountain(parent, x, z)
		local add, model = B.model(parent, "VillageFountain", x, z, 0)
		cylinder(add, "Plaza", 0, 0.06, 0, 0.12, 46, P.path, Enum.Material.Cobblestone, { nc = true })
		cylinder(add, "Basin", 0, 0.8, 0, 1.6, 18, P.stone, Enum.Material.Marble)
		cylinder(add, "Water", 0, 1.62, 0, 0.2, 16, P.water, Smooth, { nc = true })
		cylinder(add, "Column", 0, 3.4, 0, 3.6, 2.4, P.stone, Enum.Material.Marble)
		cylinder(add, "Bowl", 0, 5.4, 0, 0.8, 7, P.stone, Enum.Material.Marble)
		add("Jet", 0, 7.4, 0, V(1.4, 3.2, 1.4), rgb(160, 220, 250), Neon, { t = 0.45, nc = true })
		add("Pump", 0, 1.6, -13, V(3, 3.2, 1.8), P.trim, Metal)
		add("PumpScreen", 0, 2.4, -14, V(2, 1, 0.2), rgb(120, 240, 220), Neon)
		return model
	end

	function B.bench(parent, x, z, yaw)
		local add, model = B.model(parent, "Bench", x, z, yaw)
		add("Seat", 0, 1.3, 0, V(7, 0.5, 2), P.wallWood, Enum.Material.WoodPlanks)
		add("Back", 0, 2.6, 0.9, V(7, 1.8, 0.4), P.wallWood, Enum.Material.WoodPlanks)
		return model
	end

	-- Éolienne ; `cabinet` ajoute l'armoire de commande, façade -Z (installation).
	function B.turbine(parent, name, x, z, yaw, cabinet)
		local add, model = B.model(parent, name, x, z, yaw)
		cylinder(add, "Mast", 0, 19, 0, 38, 2.6, P.wall, Metal)
		add("Nacelle", 0, 39, -0.6, V(3, 3, 6), P.wall, Metal)
		add("Hub", 0, 39, -4, V(2.4, 2.4, 2.4), P.roofRed, Metal, { shape = Ball })
		for i = 0, 2 do
			local blade = add("Blade" .. i, 0, 39, -4, V(1.5, 16, 0.4), P.metalLight, Metal, { nc = true })
			blade.CFrame = blade.CFrame * CFrame.Angles(0, 0, math.rad(i * 120 + 15)) * CFrame.new(0, 8.5, 0)
		end
		if cabinet then
			add("Cabinet", 6, 2, -1, V(3.4, 4, 2), P.wallSand, Metal)
			add("CabinetScreen", 6, 2.8, -2.1, V(2.2, 1.2, 0.2), rgb(120, 240, 220), Neon)
		end
		return model
	end

	-- Mât météo, boîtier côté -Z (installation).
	function B.weatherMast(parent, x, z, yaw)
		local add, model = B.model(parent, "WeatherMast", x, z, yaw)
		add("Mast", 0, 10, 0, V(0.8, 20, 0.8), P.metalLight, Metal)
		add("Arm", 0, 19, 0, V(8, 0.4, 0.4), P.metal, Metal)
		add("CupLeft", -4, 19, 0, V(1.4, 1.4, 1.4), P.roofRed, Smooth, { shape = Ball })
		add("CupRight", 4, 19, 0, V(1.4, 1.4, 1.4), P.roofRed, Smooth, { shape = Ball })
		add("Vane", 0, 21, 0, V(0.3, 1.6, 4), P.warning, Metal)
		add("Box", 0, 2.4, -1.4, V(3, 3.6, 1.6), P.wall, Metal)
		add("BoxScreen", 0, 3, -2.3, V(2, 1.2, 0.2), rgb(120, 240, 220), Neon)
		return model
	end

	-- Potager avec sa vanne d'arrosage côté -Z (installation).
	function B.garden(parent, x, z, yaw)
		local add, model = B.model(parent, "Garden", x, z, yaw)
		for i = 1, 3 do
			add("Soil" .. i, -12 + i * 6, 0.4, 3, V(4, 0.8, 14), P.dark, Enum.Material.Ground)
			add("Crops" .. i, -12 + i * 6, 1.3, 3, V(2.4, 1, 12.6), ({ P.leaf, P.leafLight, P.roofRed })[i], Enum.Material.Grass,
				{ nc = true })
		end
		add("Riser", 0, 1.4, -7, V(1.2, 2.8, 1.2), P.metal, Metal)
		cylinder(add, "Wheel", 0, 2.9, -7.9, 0.4, 2.6, P.roofRed, Metal, { rot = alongZ })
		cylinder(add, "Pipe", 0, 0.5, -7, 16, 0.9, P.metal, Metal, { rot = CFrame.identity })
		return model
	end

	B.part, B.world, B.light = part, world, light
	return B
end

--------------------------------------------------------------------------------
-- Avant-postes sans atmosphère (Lune et Mercure, 12.12) : à appliquer sur le résultat de makeZone,
--   local B = addOutposts(makeZone("Mercury", PALETTES.mercury))
-- Palettes avec les clés regolith et foil (moon, mercury).
--------------------------------------------------------------------------------
local function addOutposts(B)
	local P, V = B.palette, Vector3.new
	local Metal, Neon, Smooth = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.SmoothPlastic
	local Rock, Sand, Foil = Enum.Material.Rock, Enum.Material.Sand, Enum.Material.Foil
	local alongZ = CFrame.Angles(0, math.rad(90), 0)
	local upright = CFrame.Angles(0, 0, math.rad(90))
	local function cyl(add, name, x, y, z, height, diameter, color, material, rot)
		return add(name, x, y, z, V(height, diameter, diameter), color, material, { shape = Enum.PartType.Cylinder, rot = rot or upright })
	end

	-- WedgePart dans le repère d'un Model : pente vers -Z, tournée de `turn` (rad) autour de Y.
	function B.pivotWedge(model, name, x, y, z, size, color, material, turn)
		local p = Instance.new("WedgePart")
		p.Name, p.Anchored, p.Size, p.Color, p.Material = name, true, size, color, material or Smooth
		p.CFrame = model.WorldPivot * CFrame.new(x, y, z) * CFrame.Angles(0, turn or 0, 0)
		p.Parent = model
		return p
	end

	-- Module pressurisé à demi enterré (9 parts), porte vers -Z.
	function B.buriedModule(parent, name, x, z, yaw, band)
		local add, m = B.model(parent, name, x, z, yaw, "closed")
		cyl(add, "Hull", 0, 3.5, 0, 22, 14, P.wall, Metal, alongZ)
		cyl(add, "Band", 0, 3.5, -5, 2.4, 14.6, band, Smooth, alongZ)
		B.pivotWedge(m, "BermLeft", -9, 3, 1, V(20, 6, 6), P.regolith, Sand, math.rad(90))
		B.pivotWedge(m, "BermRight", 9, 3, 1, V(20, 6, 6), P.regolith, Sand, math.rad(-90))
		B.pivotWedge(m, "BermBack", 0, 3, 14, V(14, 6, 6), P.regolith, Sand, math.pi)
		add("Porch", 0, 4, -12, V(8, 8, 3), P.wallClay, Metal)
		add("Door", 0, 3, -13.6, V(4.6, 6, 0.3), band)
		add("DoorLight", 0, 7, -13.7, V(3, 0.4, 0.3), P.light, Neon)
		cyl(add, "Hatch", 0, 10.8, 3, 1, 5, band, Metal)
		return m
	end

	-- Casemate basse à bouclier thermique (8 parts), porte vers -Z.
	function B.bunker(parent, name, x, z, yaw, wall)
		local add, m = B.model(parent, name, x, z, yaw, "closed")
		add("Body", 0, 4, 0, V(18, 8, 13), wall or P.wall, Metal)
		B.pivotWedge(m, "ButtressLeft", -11.5, 3.5, 0, V(13, 7, 5), P.roofDark, Metal, math.rad(90))
		B.pivotWedge(m, "ButtressRight", 11.5, 3.5, 0, V(13, 7, 5), P.roofDark, Metal, math.rad(-90))
		add("Shield", 0, 11.6, -1, V(25, 0.8, 19), P.foil, Foil, { rot = CFrame.Angles(math.rad(-9), 0, 0) })
		add("ShieldStruts", 0, 9.4, 1, V(14, 3, 1), P.dark, Metal)
		add("Door", -4.5, 3, -6.6, V(4.4, 6, 0.3), P.trim)
		add("Slit", 3.5, 5.2, -6.6, V(8, 1.2, 0.3), P.window, Neon)
		add("Vent", 5, 9, 4, V(4, 2, 3), P.roofDark, Metal)
		return m
	end

	-- Ombrière (6 parts), on passe dessous.
	function B.sunShade(parent, name, x, z, yaw)
		local add, m = B.model(parent, name, x, z, yaw)
		add("Roof", 0, 10, 0, V(16, 0.6, 12), P.foil, Foil, { rot = CFrame.Angles(math.rad(10), 0, 0) })
		add("Edge", 0, 8.9, -6, V(16.4, 0.8, 0.6), P.trim)
		for i, p in { { -7, -5 }, { 7, -5 }, { -7, 5 }, { 7, 5 } } do
			add("Post" .. i, p[1], p[2] < 0 and 4.6 or 5.5, p[2], V(0.7, p[2] < 0 and 9.2 or 11, 0.7), P.dark, Metal)
		end
		return m
	end

	-- Passage surélevé entre deux points { x, z } : tube et deux étais (3 parts) ajoutés au Model `m`.
	function B.tube(m, name, a, b, height)
		local pa, pb = B.world(a[1], a[2], height), B.world(b[1], b[2], height)
		B.part(m, name, CFrame.lookAt((pa + pb) / 2, pb), V((pb - pa).Magnitude, 4.6, 4.6), P.wall, Metal,
			{ shape = Enum.PartType.Cylinder, rot = alongZ })
		for i, t in { 0.33, 0.67 } do
			local at = pa:Lerp(pb, t)
			B.part(m, name .. "Strut" .. i, CFrame.new(at.X, B.spot.Y - 1 + (height - 2.3) / 2, at.Z), V(0.8, height - 2.3, 0.8),
				P.metal, Metal)
		end
	end

	-- Galerie de mine praticable (26 parts, 1 PointLight) : entrée vers -Z, filon au fond.
	function B.mineTunnel(parent, x, z, yaw)
		local add, m = B.model(parent, "MineTunnel", x, z, yaw)
		add("Floor", 0, 0.1, -2, V(14, 0.2, 40), P.floor, Enum.Material.Slate, { nc = true })
		add("WallLeft", -10, 6, -1, V(7, 13, 38), P.rock, Rock, { rot = CFrame.Angles(0, 0, math.rad(-6)) })
		add("WallRight", 10, 6, -1, V(7, 13, 38), P.rock, Rock, { rot = CFrame.Angles(0, 0, math.rad(6)) })
		add("WallBack", 0, 6.5, 20, V(27, 13, 7), P.rock, Rock)
		add("Roof", 0, 14.4, 0, V(28, 4, 42), P.rockLight, Rock)
		add("HumpA", -4, 19, 6, V(18, 6, 22), P.rock, Rock, { rot = CFrame.Angles(0, math.rad(20), math.rad(7)) })
		add("HumpB", 6, 18.4, -9, V(14, 5, 16), P.rock, Rock, { rot = CFrame.Angles(0, math.rad(-28), math.rad(-6)) })
		for i, lz in { -20, -6, 8 } do
			add("PostLeft" .. i, -6.2, 5.8, lz, V(1, 11.6, 1.2), P.warning, Metal)
			add("PostRight" .. i, 6.2, 5.8, lz, V(1, 11.6, 1.2), P.warning, Metal)
			add("Beam" .. i, 0, 12, lz, V(14, 1.2, 1.4), P.warning, Metal)
		end
		add("RailLeft", -2, 0.3, -6, V(0.5, 0.3, 36), P.metalLight, Metal, { nc = true })
		add("RailRight", 2, 0.3, -6, V(0.5, 0.3, 36), P.metalLight, Metal, { nc = true })
		add("Cart", 3, 2.4, 6, V(4.6, 3, 6), P.wallClay, Enum.Material.CorrodedMetal)
		add("CartOre", 3, 4.3, 6, V(3.8, 1.2, 5), P.rockLight, Rock)
		add("CartBase", 3, 0.7, 6, V(3.6, 1.2, 4), P.dark, Metal)
		for i, v in { { -3.4, 4.6, 1.2, 4, 24 }, { 0.6, 6, 0.9, 6, -34 }, { 3.6, 3.4, 1, 3.4, 50 } } do
			add("Vein" .. i, v[1], v[2], 16.4, V(v[3], v[4], 0.5), P.beacon, Neon, { rot = CFrame.Angles(0, 0, math.rad(v[5])) })
		end
		B.light(add("LampDeep", 0, 11, 9, V(3, 0.5, 1), P.light, Neon), 26, P.windowCool)
		add("LampMouth", 0, 11.1, -19.2, V(3, 0.6, 0.5), P.beacon, Neon)
		return m
	end

	-- Foreuse géante (16 parts), pupitre côté +X (installation).
	function B.giantDrill(parent, x, z, yaw)
		local add, m = B.model(parent, "GiantDrill", x, z, yaw)
		add("TrackLeft", -6, 1.8, 0, V(4, 3.6, 18), P.dark, Metal)
		add("TrackRight", 6, 1.8, 0, V(4, 3.6, 18), P.dark, Metal)
		add("Chassis", 0, 4.4, 1, V(11, 2.4, 15), P.roofDark, Metal)
		add("Engine", 0, 8, 5, V(10, 5, 7), P.wall, Metal)
		add("Cab", -2.6, 8.2, -2, V(5, 5.6, 5), P.wallSand, Metal)
		add("CabWindow", -2.6, 9, -4.6, V(4, 2, 0.3), P.window, Neon)
		cyl(add, "Exhaust", 3.4, 13, 6, 6, 1.8, P.dark, Metal)
		add("Boom", 2.6, 11, -6, V(2.4, 2.4, 16), P.warning, Metal, { rot = CFrame.Angles(math.rad(24), 0, 0) })
		add("BoomRam", 2.6, 7.6, -5, V(1.2, 1.2, 11), P.metalLight, Metal, { rot = CFrame.Angles(math.rad(34), 0, 0) })
		cyl(add, "Shaft", 2.6, 9, -13.4, 11, 2.4, P.metalLight, Metal)
		cyl(add, "BitCollar", 2.6, 4, -13.4, 2.4, 6.4, P.dark, Metal)
		cyl(add, "Bit", 2.6, 1.8, -13.4, 2.2, 4, P.metalLight, Metal)
		B.pivotWedge(m, "SpoilA", -3, 1.2, -16, V(7, 2.6, 5), P.rock, Rock, math.rad(30))
		add("SpoilB", 8, 0.8, -17, V(4, 2, 3.4), P.rockLight, Rock, { rot = CFrame.Angles(math.rad(12), math.rad(35), 0) })
		add("Console", 11, 2, 5, V(2.4, 4, 3.4), P.wallSteel, Metal)
		add("ConsoleScreen", 12.3, 3, 5, V(0.2, 1.4, 2.4), P.beacon, Neon)
		return m
	end

	return B
end

--------------------------------------------------------------------------------
-- Vénus et ceinture (12.13). Utilisation :
--   local B = addDecks(makeZone("Venus", PALETTES.venus))     -- aussi pour les stations des géantes (12.14, 12.15)
--   local B = addRockBase(makeZone("X", PALETTES.belt))
--------------------------------------------------------------------------------
-- add, cyl (debout par défaut), ball, model
local function solids(B, parent, name, x, z, yaw, building)
	local add, model = B.model(parent, name, x, z, yaw, building)
	local upright = CFrame.Angles(0, 0, math.rad(90))
	local function cyl(n, lx, ly, lz, height, diameter, color, material, opts)
		opts = if opts then table.clone(opts) else {}
		opts.shape, opts.rot = Enum.PartType.Cylinder, opts.rot or upright
		return add(n, lx, ly, lz, Vector3.new(height, diameter, diameter), color, material, opts)
	end
	local function ball(n, lx, ly, lz, diameter, color, material, opts)
		opts = if opts then table.clone(opts) else {}
		opts.shape = Enum.PartType.Ball
		return add(n, lx, ly, lz, Vector3.new(diameter, diameter, diameter), color, material, opts)
	end
	return add, cyl, ball, model
end

-- Station agrandie : nacelles octogonales à garde-corps reliées par des passerelles au disque central.
local function addDecks(B)
	local P, V = B.palette, Vector3.new
	local HALF = 9.75 -- demi-largeur d'une passerelle

	-- Muret et vitre, comme le garde-corps d'origine ; `pos` relatif au ShipSpot, `normal` vers le vide.
	function B.rail(parent, pos, normal, length)
		local function at(height)
			local p = B.world(pos.X, pos.Z, height)
			return CFrame.lookAt(p, p + normal)
		end
		B.part(parent, "Wall", at(0.75), V(length, 3.5, 1.5), P.rail, Enum.Material.Metal)
		B.part(parent, "Glass", at(8.75), V(length, 12.5, 0.5), P.glass, Enum.Material.Neon, { t = 0.7, shadow = false })
	end

	-- Nacelle (21 parts) et sa passerelle (8). `angle` en degrés depuis `center`, `distance` au centre de la nacelle,
	-- `apothem` du garde-corps central. L'angle doit tomber au milieu d'un pan central, à ouvrir avec B.openRail.
	-- Renvoie { c, u } : centre (relatif au ShipSpot) et direction vers l'extérieur.
	function B.deckPod(parent, name, center, angle, distance, radius, apothem)
		local th = math.rad(angle)
		local u = V(math.cos(th), 0, math.sin(th))
		local c = center + u * distance
		local a = (radius - 1) * math.cos(math.rad(22.5))
		local side = 2 * (radius - 1) * math.sin(math.rad(22.5))
		local _, cyl, ball, model = solids(B, parent, name, c.X, c.Z, 0)
		cyl("Deck", 0, -2, 0, 4, radius * 2, P.deck, Enum.Material.Metal, { shadow = false })
		cyl("Rim", 0, -2.5, 0, 2, radius * 2 + 6, P.trim, nil, { shadow = false })
		ball("FloatBag", 0, -4 - radius * 0.675, 0, radius * 1.35, P.bag, nil, { nc = true, shadow = false })
		for k = 0, 7 do
			local n = th + math.pi + k * math.pi / 4
			local normal = V(math.cos(n), 0, math.sin(n))
			local tangent = V(-normal.Z, 0, normal.X)
			local mid = c + normal * a
			if k == 0 then
				local length = side / 2 - HALF + 0.75
				for _, s in { -1, 1 } do
					B.rail(model, mid + tangent * s * (HALF - 0.15 + length / 2), normal, length)
				end
			else
				B.rail(model, mid, normal, side + 0.7)
			end
		end
		local r1 = distance - a
		local walk = select(2, B.model(parent, name .. "Walkway", c.X, c.Z, 0))
		local across = V(-u.Z, 0, u.X)
		local function along(r, offset, height)
			local p = center + u * r + across * offset
			return B.world(p.X, p.Z, height)
		end
		local mid = (apothem + r1) / 2
		local function slab(partName, offset, height, size, color, material, opts)
			B.part(walk, partName, CFrame.lookAt(along(mid, offset, height), along(mid + 1, offset, height)), size, color,
				material, opts)
		end
		slab("Deck", 0, -1.45, V(HALF * 2 + 1.5, 3, r1 - apothem + 4), P.deck, Enum.Material.Metal, { shadow = false })
		slab("Beam", 0, -5, V(4, 4, r1 - apothem), P.rail, Enum.Material.Metal, { nc = true })
		for _, s in { -1, 1 } do
			local from, to = apothem - 1.1, r1 + 0.4
			B.rail(walk, center + u * ((from + to) / 2) + across * s * HALF, across * s, to - from)
			slab("EdgeLight", s * (HALF - 1.6), 0.12, V(0.5, 0.12, r1 - apothem - 4), P.beacon, Enum.Material.Neon, { nc = true })
		end
		return { c = c, u = u }
	end

	-- Ouvre un pan existant { Wall, Glass } au droit d'une passerelle.
	function B.openRail(segment)
		for _, original in segment:GetChildren() do
			local length = (original.Size.X - (HALF - 0.15) * 2) / 2
			for _, s in { -1, 1 } do
				local p = original:Clone()
				p.Size = V(length, original.Size.Y, original.Size.Z)
				p.CFrame = original.CFrame * CFrame.new(s * (HALF - 0.15 + length / 2), 0, 0)
				p.Parent = segment
			end
			original:Destroy()
		end
	end

	-- Rien de solide à plus de 3 studs du sol à moins de 8 studs d'une vitre.
	function B.railCheck()
		local params = OverlapParams.new()
		params.FilterType = Enum.RaycastFilterType.Include
		params.FilterDescendantsInstances = { B.zone }
		params.MaxParts = 0
		local bad = {}
		for _, glass in B.zone:GetDescendants() do
			if glass.Name == "Glass" and glass:IsA("BasePart") and glass.Material == Enum.Material.Neon then
				local box = CFrame.new(glass.Position.X, B.spot.Y + 22, glass.Position.Z) * glass.CFrame.Rotation
				for _, p in workspace:GetPartBoundsInBox(box, V(glass.Size.X - 2, 40, 16), params) do
					if p.CanCollide and p.Name ~= "Glass" and p.Name ~= "Wall" then
						table.insert(bad, p:GetFullName())
					end
				end
			end
		end
		return if #bad == 0 then "garde-corps dégagés" else table.concat(bad, ", ")
	end
	return B
end

-- Balayage des bords : remplit depuis le ShipSpot par pas de `step`, avec des rayons à `height` studs du sol ; tout
-- vide atteint est une fuite. Vaut aussi pour le relief d'une zone au sol. Faire à 4 et à 8,5 studs.
local function floodEdges(zoneName, step, height)
	local zone = workspace.Surfaces[zoneName]
	local spot = zone:FindFirstChild("ShipSpot", true).Position
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { zone }
	-- décalage non entier : un rayon qui part à l'intérieur d'une vitre ne la voit pas
	local origin = Vector3.new(spot.X + 0.0731, spot.Y - 1 + height, spot.Z + 0.0417)
	local seen, queue, head, leaks = { ["0,0"] = true }, { { 0, 0 } }, 1, {}
	while queue[head] do
		local x, z = queue[head][1], queue[head][2]
		head += 1
		if head % 20000 == 0 then
			task.wait()
		end
		if math.max(math.abs(x), math.abs(z)) * step > 600 then
			table.insert(leaks, "hors bornes")
			break
		end
		local here = origin + Vector3.new(x * step, 0, z * step)
		for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			local nx, nz = x + d[1], z + d[2]
			local key = nx .. "," .. nz
			local dir = Vector3.new(d[1] * step, 0, d[2] * step)
			if not seen[key] and not workspace:Raycast(here, dir, params) and not workspace:Raycast(here + dir, -dir, params) then
				seen[key] = true
				if workspace:Raycast(here + dir, Vector3.new(0, -height - 3, 0), params) then
					table.insert(queue, { nx, nz })
				elseif #leaks < 6 then
					table.insert(leaks, ("%.0f,%.0f"):format(nx * step, nz * step))
				end
			end
		end
	end
	return ("%s : %d cellules, vides atteints : %s"):format(zoneName, #queue, if #leaks == 0 then "aucun" else table.concat(leaks, " "))
end

-- Base sur un petit corps rocheux (ceinture) ; palette `belt`.
local function addRockBase(B)
	local P, V = B.palette, Vector3.new
	local Metal, Neon, Plate, Rock = Enum.Material.Metal, Enum.Material.Neon, Enum.Material.DiamondPlate, Enum.Material.Rock

	-- Module arrimé par trois haubans (9 parts).
	function B.anchorDome(parent, name, x, z, yaw)
		local add, cyl, ball, model = solids(B, parent, name, x, z, yaw, "closed")
		cyl("Drum", 0, 3, 0, 6, 17, P.wall, Metal)
		ball("Dome", 0, 5.5, 0, 14, P.wallSand, Metal)
		cyl("Band", 0, 6.2, 0, 1, 17.6, P.trim)
		add("Porch", 0, 3.5, -8.6, V(7, 7, 3), P.roofDark, Metal)
		add("Door", 0, 3, -10.2, V(4.2, 6, 0.3), P.trim)
		add("Window", 0, 9.6, -6.4, V(5, 2, 0.6), P.window, Neon)
		for i, a in { 90, 210, 330 } do
			local dir = V(math.sin(math.rad(a)), 0, math.cos(math.rad(a)))
			local from, to = dir * 4 + V(0, 11, 0), dir * 14
			add("Cable" .. i, (from.X + to.X) / 2, 5.5, (from.Z + to.Z) / 2, V(0.4, 0.4, (to - from).Magnitude), P.metalLight,
				Metal, { rot = CFrame.lookAt(Vector3.zero, to - from), nc = true })
		end
		return model
	end

	-- Galerie praticable ouverte aux deux bouts (26 parts, 1 PointLight), axe Z local.
	function B.boreGallery(parent, name, x, z, yaw, vein)
		local add, _, _, model = solids(B, parent, name, x, z, yaw, "open")
		add("Floor", 0, 0.1, 0, V(14, 0.2, 40), P.floor, Enum.Material.Slate, { nc = true })
		add("WallLeft", -10, 6, 0, V(7, 13, 36), P.rock, Rock, { rot = CFrame.Angles(0, 0, math.rad(-7)) })
		add("WallRight", 10, 6, 0, V(7, 13, 36), P.rockDark, Rock, { rot = CFrame.Angles(0, 0, math.rad(7)) })
		add("Roof", 0, 14, 0, V(27, 4, 36), P.rock, Rock)
		add("HumpA", -5, 18.5, 5, V(17, 7, 21), P.rockDark, Rock, { rot = CFrame.Angles(0, math.rad(24), math.rad(9)) })
		add("HumpB", 7, 17.4, -9, V(13, 5, 15), P.rock, Rock, { rot = CFrame.Angles(0, math.rad(-31), math.rad(-8)) })
		for i, lz in { -19, 19 } do
			add("PostLeft" .. i, -6.4, 5.8, lz, V(1.2, 11.6, 2.4), P.trim, Metal)
			add("PostRight" .. i, 6.4, 5.8, lz, V(1.2, 11.6, 2.4), P.trim, Metal)
			add("Beam" .. i, 0, 12, lz, V(15.6, 1.4, 2.6), P.trim, Metal)
			add("BeamLight" .. i, 0, 12, lz + (if lz < 0 then -1.4 else 1.4), V(6, 0.5, 0.2), P.beacon, Neon)
		end
		add("RailLeft", -3.6, 0.25, 0, V(0.5, 0.25, 40), P.metalLight, Metal, { nc = true })
		add("RailRight", -1.2, 0.25, 0, V(0.5, 0.25, 40), P.metalLight, Metal, { nc = true })
		for i, v in { { -6.35, 6, -5, 4.6, 30 }, { 6.35, 5, -4, 6, -38 }, { -6.35, 3, -10, 4, 62 } } do
			add("Vein" .. i, v[1], v[2], v[3], V(0.4, v[4], 1), vein, Neon, { rot = CFrame.Angles(math.rad(v[5]), 0, 0) })
		end
		B.light(add("Lamp", 0, 11.6, 0, V(3, 0.5, 1.4), P.light, Neon), 24, vein)
		return model
	end

	-- Entrepôt de minerai à deux pentes et bennes (9 parts).
	function B.oreWarehouse(parent, name, x, z, yaw)
		local add, _, _, model = solids(B, parent, name, x, z, yaw, "closed")
		add("Body", 0, 4.5, 2, V(34, 9, 16), P.wall, Metal)
		for i, lz in { -2.5, 6.5 } do
			local p = Instance.new("WedgePart")
			p.Name, p.Anchored, p.Size, p.Color, p.Material = "Roof", true, V(35, 4, 9), P.roof, Metal
			p.CFrame = model.WorldPivot * CFrame.new(0, 11, lz) * CFrame.Angles(0, (i - 1) * math.pi, 0)
			p.Parent = model
		end
		add("Door", -6, 4, -6.1, V(12, 8, 0.3), P.roofDark, Plate)
		add("Stripe", 0, 8.4, -6.1, V(34, 0.8, 0.3), P.trim)
		add("BinLeft", 7, 1.8, -8.6, V(6, 3.6, 5), P.roofDark, Metal)
		add("BinRight", 14, 1.8, -8.6, V(6, 3.6, 5), P.roofDark, Metal)
		add("OreLeft", 7, 4, -8.6, V(4.6, 2, 3.8), P.ore, Enum.Material.Slate)
		add("OreRight", 14, 4, -8.6, V(4.6, 2, 3.8), P.rock, Enum.Material.Slate)
		return model
	end

	-- Tour relais sur quatre montants (9 parts).
	function B.relayTower(parent, name, x, z, yaw)
		local add, _, ball, model = solids(B, parent, name, x, z, yaw, "closed")
		for i, at in { { -4, -4 }, { 4, -4 }, { -4, 4 }, { 4, 4 } } do
			add("Leg" .. i, at[1], 11, at[2], V(1, 22.4, 1), P.roofDark, Metal,
				{ rot = CFrame.Angles(math.rad(at[2] * 1.1), 0, math.rad(-at[1] * 1.1)) })
		end
		add("Cab", 0, 25, 0, V(11, 6, 11), P.wall, Metal)
		add("CabWindow", 0, 25.6, -5.6, V(8, 2.4, 0.3), P.window, Neon)
		add("CabRoof", 0, 28.5, 0, V(13, 1, 13), P.roof, Metal)
		add("Antenna", 0, 33, 0, V(0.5, 8, 0.5), P.dark, Metal)
		ball("Beacon", 0, 37.6, 0, 1.6, P.beacon, Neon)
		return model
	end
	return B
end
