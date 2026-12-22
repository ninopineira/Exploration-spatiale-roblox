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

	return B
end
