-- Décor, objets et marquages de la zone Terre, en semi-réaliste (case 14.21), à coller EN ENTIER dans execute_luau (datamodel
-- Edit), playtest arrêté. Relançable : il efface puis repose le dossier Surfaces/Earth/Decor, les objets de Sites et de Props
-- (modèles à la place des primitives, mêmes noms de modèles) et le SurfaceGui « Markings » de la plateforme. Demande les
-- maillages de ServerStorage.Assets.EarthKit (chaque gabarit porte sa texture, sa collision et un Material texturé, jamais
-- Plastic) et le terrain de tools/earth_terrain.luau.
-- Toutes les positions sont en studs (x, z) par rapport au ShipSpot ; le pied de chaque pièce est posé sur le terrain trouvé
-- par un rayon. Le script renvoie les comptes par modèle, les surfaces visibles en SmoothPlastic ou Plastic (0 attendu) et
-- les pièces qui empiètent sur une place à laisser libre (emplacements, PNJ, points d'intérêt, ramassages, bâtiments,
-- apparition, lac, montagnes). Les chemins sont peints dans le terrain : positions inchangées depuis la case 14.10.
-- Sens des maillages RP_ à lacet 0 : la face « avant » (écran, parabole, assise, proue, porte de nacelle) regarde -Z.
-- Contrôler ensuite avec tools/zone_check.luau.

local zone = workspace.Surfaces.Earth
local kit = game:GetService("ServerStorage").Assets.EarthKit
local Config = game:GetService("ReplicatedStorage").Shared.Config
local Npcs = require(Config.Npcs:Clone())
local Points = require(Config.PointsOfInterest:Clone())
local Flight = require(Config.Flight:Clone())
local V = Vector3.new
local rgb = Color3.fromRGB

local spot = zone.LandingPad.ShipSpot.Position

-- Teintes sobres ; les vives ne restent que sur la signalisation.
local C = {
	off_white = rgb(226, 222, 212),
	concrete = rgb(184, 182, 176),
	cobble = rgb(176, 166, 150),
	metal = rgb(150, 156, 164),
	metal_dark = rgb(78, 82, 90),
	panel = rgb(34, 42, 58),
	spawn = rgb(140, 138, 132),
	tarmac = rgb(100, 100, 100),
	ring = rgb(168, 190, 204),
	hazard_yellow = rgb(232, 188, 40),
	red = rgb(172, 60, 48),
	water = rgb(86, 136, 150),
}

-- Données de placement ------------------------------------------------------------------------------------------------------

-- Arbres : { x, z, essence, échelle }. En bosquets ; les lointains habillent le gazon sous les montagnes.
local TREES = {
	-- village
	{ 150, 148, "Oak", 0.7 }, { 197, 138, "Birch", 1 }, { 253, 71, "Birch", 1.05 },
	{ 201, -20, "Oak", 0.7 }, { 150, -17, "Birch", 0.85 },
	-- prairie du sud
	{ 96, 188, "Oak", 0.85 }, { 109, 200, "Birch", 1 }, { 83, 202, "Pine", 0.85 },
	{ 190, 200, "Oak", 0.9 }, { 205, 188, "Oak", 0.65 }, { 178, 213, "Birch", 1.1 },
	{ 272, 96, "Oak", 0.75 }, { 58, 262, "Pine", 1.1 }, { -14, 234, "Oak", 0.85 },
	-- lisières : sud-est, est, nord-est, nord, nord-ouest, ouest (derrière le hangar), sud-ouest
	{ 242, 172, "Pine", 1.1 }, { 228, 188, "Pine", 0.9 },
	{ 294, -30, "Oak", 0.85 }, { 288, -52, "Pine", 0.9 },
	{ 232, -168, "Pine", 1.1 }, { 248, -150, "Oak", 0.7 },
	{ 100, -240, "Pine", 1 }, { -32, -256, "Oak", 0.9 },
	{ -190, -190, "Pine", 1.1 }, { -174, -212, "Pine", 0.9 },
	{ -232, -62, "Pine", 1 }, { -244, -88, "Oak", 0.7 },
	{ -196, 198, "Birch", 1.1 }, { -174, 222, "Oak", 0.85 }, { -122, 240, "Pine", 1 }, { -102, 254, "Oak", 0.7 },
	-- rive du lac
	{ -194, 106, "Birch", 1 }, { -196, 178, "Birch", 0.85 }, { 262, 116, "Pine", 1 },
	-- Remis avec la mémoire rendue par les PNJ classiques (14.22).
	{ 251, 40, "Oak", 0.7 }, { 96, 260, "Birch", 1.2 }, { 40, 275, "Pine", 0.9 }, { 218, -186, "Pine", 0.9 },
	{ 115, -232, "Pine", 0.8 }, { -24, -268, "Pine", 0.95 }, { -210, -170, "Oak", 0.75 },
}
-- Pièces d'un arbre : centre par rapport au pied, à lacet 0 (mesuré à l'import).
local TREE_PARTS = {
	Oak = { { "RN_OakTrunk", V(-0.12, 5.97, 0.09) }, { "RN_OakLeaves", V(0, 10.77, 0) } },
	Pine = { { "RN_PineTrunk", V(0.31, 12.4, -0.39) }, { "RN_PineNeedles", V(0, 13.57, 0) } },
	Birch = { { "RN_BirchTrunk", V(-0.19, 8.28, -0.27) }, { "RN_BirchLeaves", V(0, 12.32, 0) } },
}

-- Buissons : { x, z, "Bush" | "BushFlower", échelle }.
local BUSHES = {
	{ 163, 28, "BushFlower", 1.1 }, { 177, 95, "BushFlower", 1.1 }, { 147, 98, "BushFlower", 1 }, { -106, 119, "BushFlower", 1.1 },
	{ 91, 195, "Bush", 1.2 }, { 198, 207, "Bush", 1.3 }, { -205, 188, "Bush", 1.1 }, { 224, -160, "Bush", 1.1 },
	{ 168.5, 29, "BushFlower", 0.9 }, { 182.5, 95, "BushFlower", 0.9 }, { -226, -48, "Bush", 1.2 }, { -181, -201, "Bush", 1.2 },
}

-- Rochers isolés (10 studs au plus ; les plus gros sont en terrain) : { x, z, "Small" | "Medium", échelle, lacet }.
local ROCKS = { { -150, -198, "Medium", 1.1, 40 }, { 140, -214, "Small", 1.3, 110 }, { 214, -142, "Medium", 0.9, 200 },
	{ -196, -112, "Medium", 1.3, 70 } }

-- Lampadaires : trois autour de la place, six le long des chemins.
local LAMPS = {
	{ 176, 84 }, { 184, 42 }, { 160, 41 },
	{ 40, 136 }, { -64, 142 }, { 22, -97 }, { -51, 52 }, { 88, 52 }, { 117, -78 },
}

-- Bancs : { x, z, cible x, cible z } — le banc regarde sa cible (fontaine, puis lac).
local BENCHES = {
	{ 187, 62, 170, 62 }, { 178.5, 77, 170, 62 }, { 163, 77.5, 170, 62 }, { 153.5, 68, 170, 62 },
	{ -105, 127, -138, 150 }, { -168, 182, -150, 150 },
}

-- Caisses : { x, z, lacet, échelle, étage } (étage 1 = posée sur la pile).
local CRATES = {
	{ -80, -48, 8, 1.1, 0 }, { -80, -43.4, -6, 1.1, 0 }, { -80, -45.8, 24, 0.9, 1 },
	{ -60, 82, 0, 1.2, 0 }, { -58.4, 82.2, -18, 0.9, 1 }, { -55, 82.4, 12, 1, 0 },
	{ 47, -192, 14, 1.1, 0 }, { 52, -192.6, -10, 0.85, 0 },
}

local ANTENNAS = { { 45, -207, 20, 1.2 }, { 186, -152, -60, 1 }, { -47, -222, 45, 0.9 } }

-- Panneaux : { x, z, lacet de la face écrite (0 = vers +Z), texte }.
local SIGNS = {
	{ 3, 130, 0, "← LAC" },
	{ 96, 9, -90, "VILLAGE →" },
	{ 29, -96, 0, "← OBSERVATOIRE" },
	{ 99, -36, -90, "LABORATOIRE" },
}

-- Barrières de l'astroport : { x, z, lacet }, par paires le long de la plateforme.
local BARRIERS = {
	{ -23.5, -46, 90 }, { -23.5, -37.4, 90 }, { -23.5, 39, 90 }, { -23.5, 47.6, 90 },
	{ 84, 57, 90 }, { 84, 65.6, 90 }, { 43, -84, 0 }, { 51.6, -84, 0 },
}

-- Pose -----------------------------------------------------------------------------------------------------------------------

local decor
local placed = {} -- { group, x, z, radius, reach, lift, label }

local function destroyNamed(parent: Instance?, names: { [string]: boolean })
	for _, child in if parent then parent:GetChildren() else {} do
		if names[child.Name] then
			child:Destroy()
		end
	end
end

local function folder(name: string): Instance
	local found = decor:FindFirstChild(name)
	if not found then
		found = Instance.new("Folder")
		found.Name = name
		found.Parent = decor
	end
	return found
end

local function groundY(x: number, z: number): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { workspace.Terrain }
	params.IgnoreWater = true
	local hit = workspace:Raycast(V(spot.X + x, spot.Y + 40, spot.Z + z), V(0, -80, 0), params)
	assert(hit, ("pas de sol en %d, %d"):format(x, z))
	return hit.Position.Y
end

-- Clone d'une pièce du kit, centre donné.
local function clone(mesh: string, cframe: CFrame, parent: Instance, opts): MeshPart
	local item = kit[mesh]:Clone()
	item.Name = opts.name or mesh
	item.Size = opts.size or item.Size * (opts.scale or 1)
	item.Anchored, item.CanTouch = true, false
	item.CastShadow = opts.shadow == true
	item.CFrame = cframe
	item.Parent = parent
	return item
end

-- Pièce posée au pied `lift` studs au-dessus du sol. opts : yaw, scale, size, shadow, lift, sink, name.
local function put(group: string, mesh: string, x: number, z: number, opts): MeshPart
	local size = opts.size or kit[mesh].Size * (opts.scale or 1)
	local y = groundY(x, z) + size.Y / 2 + (opts.lift or 0) - (opts.sink or 0.05)
	local item = clone(mesh, CFrame.new(spot.X + x, y, spot.Z + z) * CFrame.Angles(0, math.rad(opts.yaw or 0), 0), folder(group), opts)
	local radius = math.max(item.Size.X, item.Size.Z) / 2
	table.insert(placed, { group = group, x = x, z = z, radius = radius, reach = radius, lift = opts.lift,
		label = ("%s (%g, %g)"):format(mesh, x, z) })
	return item
end

local function spin(index: number): number -- lacet varié mais identique d'un passage à l'autre
	return (index * 137.5) % 360
end

local function buildPlants()
	for index, tree in TREES do
		local x, z, kind, scale = table.unpack(tree)
		local foot = CFrame.new(spot.X + x, groundY(x, z) - 0.25, spot.Z + z) * CFrame.Angles(0, math.rad(spin(index)), 0)
		local trunk, canopy
		for piece, entry in TREE_PARTS[kind] do
			local item = clone(entry[1], foot * CFrame.new(entry[2] * scale), folder("Trees"), { scale = scale, shadow = true })
			if piece == 1 then
				trunk = item
			else
				canopy = item
			end
		end
		-- Le tronc seul gêne le passage ; le feuillage, sans collision, ne doit pas entrer dans un bâtiment.
		local radius = if kind == "Oak" then 2.2 * scale else math.max(trunk.Size.X, trunk.Size.Z) / 2
		table.insert(placed, { group = "Trees", x = x, z = z, radius = radius, reach = canopy.Size.X * 0.4,
			label = ("%s (%g, %g)"):format(kind, x, z) })
	end
	for index, bush in BUSHES do
		put("Bushes", "RN_" .. bush[3], bush[1], bush[2], { scale = bush[4], yaw = spin(index), sink = 0.25 })
	end
	for _, rock in ROCKS do
		put("Rocks", "RN_Rock" .. rock[3], rock[1], rock[2], { scale = rock[4], yaw = rock[5], sink = 0.3 })
	end
end

local function buildLamps()
	for _, lamp in LAMPS do
		local post = put("Lamps", "RP_Lamppost", lamp[1], lamp[2], {})
		local light = clone("RP_LamppostLight", post.CFrame * CFrame.new(0, 4.22, 0), post.Parent, {})
		light.Material = Enum.Material.Neon
	end
end

local function signText(board: BasePart, text: string)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front -- face travaillée du panneau (-Z)
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0.4
	gui.MaxDistance = 90 -- au-delà, le texte ne coûte plus d'appel de dessin
	local label = Instance.new("TextLabel")
	label.BackgroundColor3 = C.panel
	label.BorderSizePixel = 0
	label.Position, label.Size = UDim2.fromScale(0.07, 0.05), UDim2.fromScale(0.86, 0.33)
	label.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
	label.TextColor3 = C.off_white
	label.TextScaled, label.TextWrapped = true, true
	label.Text = text
	label.Parent = gui
	gui.Parent = board
end

local function buildProps()
	for _, bench in BENCHES do
		local yaw = math.deg(math.atan2(bench[3] - bench[1], bench[4] - bench[2])) + 180 -- assise tournée vers -Z
		put("Benches", "RP_Bench", bench[1], bench[2], { yaw = yaw })
	end
	for _, crate in CRATES do
		put("Crates", "RP_Crate", crate[1], crate[2], { yaw = crate[3], scale = crate[4], lift = if crate[5] == 1 then 4.4 else nil })
	end
	for _, antenna in ANTENNAS do
		put("Antennas", "RP_Antenna", antenna[1], antenna[2], { yaw = antenna[3], scale = antenna[4] })
	end
	for _, sign in SIGNS do
		signText(put("Signs", "RP_Sign", sign[1], sign[2], { yaw = sign[3] + 180 }), sign[4])
	end
	for _, barrier in BARRIERS do
		put("Barriers", "RP_Barrier", barrier[1], barrier[2], { yaw = barrier[3] })
	end
end

-- Objets des lieux (Sites et Props) : modèles à la place des primitives, mêmes noms de modèles -------------------------------

local function at(x: number, y: number, z: number, yaw: number?): CFrame -- y par rapport au ShipSpot
	return CFrame.new(spot + V(x, y, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0)
end

local function surface(part: BasePart?, material: Enum.Material, color: Color3, variant: string?)
	if part then
		part.Material, part.Color, part.MaterialVariant = material, color, variant or ""
	end
end

local Metal, Concrete = Enum.Material.Metal, Enum.Material.Concrete

-- Pupitre d'un point d'intérêt ou d'une installation de quête, pied posé sur la plaine (l'écran regarde -Z à lacet 0).
local function desk(model: Instance, name: string, screen: string, x: number, z: number, yaw: number, scale: number)
	destroyNamed(model, { [name] = true, [screen] = true })
	local size = kit.RP_Terminal.Size * scale
	clone("RP_Terminal", at(x, -1 + size.Y / 2, z, yaw), model, { name = name, size = size })
end

local function exhibitRocket(model: Instance)
	destroyNamed(model, { NoseA = true, NoseB = true, NoseC = true, BandLow = true, BandHigh = true, Fin0 = true, Fin1 = true,
		Fin2 = true, Fin3 = true, Body = true, Porthole = true, Nozzle = true, Tip = true, Rocket = true })
	local plinth = model.Plinth
	surface(plinth, Concrete, C.concrete, "Earth_Concrete")
	surface(model.Plaque, Metal, C.panel)
	surface(model.PlaquePost, Metal, C.metal_dark)
	local top = plinth.Position.Y + plinth.Size.X / 2 - spot.Y
	clone("RP_Rocket", at(-30, top + 20, -188), model, { name = "Rocket", shadow = true })
end

local function fountain(model: Instance)
	destroyNamed(model, { Basin = true, Bowl = true, Column = true, Jet = true, Fountain = true })
	local size = V(18, 9, 18)
	clone("RP_Fountain", at(170, -1 + size.Y / 2, 62), model, { name = "Fountain", size = size, shadow = true })
	local water = model.Water
	water.Size = V(0.2, 15.4, 15.4)
	water.CFrame = at(170, 0.35, 62) * CFrame.Angles(0, 0, math.rad(90))
	water.Transparency = 0.3
	surface(water, Enum.Material.Glass, C.water)
	surface(model.Plaza, Enum.Material.Cobblestone, C.cobble)
	model.Plaza.Position = at(170, -0.79, 62).Position -- dessus au ras du terrain, sans le toucher
	desk(model, "Pump", "PumpScreen", 170, 49, 0, 0.6)
end

local function turbine(model: Instance, x: number, z: number, yaw: number)
	destroyNamed(model, { Mast = true, Nacelle = true, Blade0 = true, Blade1 = true, Blade2 = true, Hub = true,
		TurbineMast = true, TurbineRotor = true })
	local foot = at(x, -1, z, yaw)
	clone("RP_TurbineMast", foot * CFrame.new(0, 20, 0), model, { name = "TurbineMast", shadow = true })
	clone("RP_TurbineRotor", foot * CFrame.new(0, 39.15, -3.5), model, { name = "TurbineRotor", shadow = true })
	if model:FindFirstChild("Cabinet") then
		desk(model, "Cabinet", "CabinetScreen", 162, -195, 180, 0.7)
	end
end

local function weatherMast(model: Instance)
	destroyNamed(model, { Mast = true, Vane = true, CupLeft = true, CupRight = true, Arm = true, Station = true })
	clone("RP_WeatherMast", at(204, 10, -130, 90), model, { name = "Station", shadow = true })
	-- Boîtier du point d'intérêt, devant le mât.
	desk(model, "Box", "BoxScreen", 201, -130, 90, 0.6)
end

local function terminal(model: Instance)
	destroyNamed(model, { Screen = true, Stand = true, Planter = true, PlanterBush = true, Terminal = true })
	clone("RP_Terminal", at(-47, 2, -17, -139), model, { name = "Terminal" })
end

local function garden(model: Instance)
	destroyNamed(model, { Crops1 = true, Crops2 = true, Crops3 = true, Soil1 = true, Soil2 = true, Soil3 = true })
	for n, x in { -16, -10, -4 } do
		clone("RP_PlanterBed", at(x, -0.3, 201, 90), model, { name = "Soil" .. n })
	end
	surface(model.Pipe, Enum.Material.CorrodedMetal, C.metal)
	surface(model.Riser, Enum.Material.CorrodedMetal, C.metal)
	surface(model.Wheel, Metal, C.red)
end

local function lake(model: Instance)
	destroyNamed(model, { Reed1 = true, Reed2 = true, Reed4 = true, BoatHull = true, PontoonDeck = true, LilyPad1 = true })
	clone("RP_Rowboat", at(-141, -1.5, 137, 114), model, { name = "BoatHull", size = V(4.4, 1.6, 10) })
	clone("RP_Pontoon", at(-111, -0.5, 150, 90), model, { name = "PontoonDeck", size = V(7, 1, 32) })
	-- Pieux à cheval sur les bords du tablier (la lanterne suit le premier).
	for name, z in { PontoonPost1 = 146.6, PontoonPost2 = 153.4, PontoonPost3 = 146.6, PontoonPost4 = 153.4, PontoonLantern = 146.6 } do
		local part = model[name]
		part.Position = V(part.Position.X, part.Position.Y, spot.Z + z)
	end
	for name, place in { Reed1 = { -169.5, 154 }, Reed2 = { -168.5, 160 }, Reed4 = { -126, 180 } } do
		local y = groundY(place[1], place[2]) - spot.Y + kit.RN_Reeds.Size.Y / 2 - 0.3
		clone("RN_Reeds", at(place[1], y, place[2]), model, { name = name })
	end
end

local function fuelPump(model: Instance)
	destroyNamed(model, { Hose = true, PumpScreen = true, Pump = true })
	local pad = model.Pad
	surface(pad, Concrete, C.concrete)
	local top = pad.Position.Y + pad.Size.Y / 2 - spot.Y
	clone("RP_FuelPump", at(-18, top + 2.5, 110, -90), model, { name = "Pump" })
end

local function fuelTanks(props: Instance)
	destroyNamed(props, { FuelTank = true, TankBand = true })
	for _, x in { -62, -48, -34 } do
		clone("RP_FuelTank", at(x, 8, 112), props, { name = "FuelTank", size = V(12, 18, 12), shadow = true })
	end
end

local function buildSites()
	local sites = zone.Sites
	exhibitRocket(sites.ExhibitRocket)
	fountain(sites.VillageFountain)
	turbine(sites.WindTurbine, 168, -196, 180)
	turbine(sites.WindTurbineFar, 205, -165, 0)
	weatherMast(sites.WeatherMast)
	terminal(sites.WelcomeTerminal)
	garden(sites.Garden)
	lake(sites.Lake)
	fuelPump(sites.FuelPump)
	fuelTanks(zone.Props)
	for _, part in zone.Sign:GetChildren() do
		surface(part, Metal, if part.Name == "Board" then C.panel else C.metal_dark)
	end
end

-- Marquages de la plateforme : un seul SurfaceGui sur la dalle, sans aucune part --------------------------------------------

local PIXELS = 10 -- pixels par stud
local CROSSWALKS = { -- débouchés des chemins : côté de la dalle, position le long de ce côté
	{ "north", 21 }, { "south", 30 }, { "east", -11 }, { "east", 39 }, { "west", 0 },
}

local function markings()
	local deck = zone.LandingPad.Deck
	destroyNamed(deck, { Markings = true })
	surface(deck, Enum.Material.Asphalt, C.tarmac, "Earth_Tarmac")
	local center = deck.Position - spot
	local minX, maxX = center.X - deck.Size.X / 2, center.X + deck.Size.X / 2
	local minZ, maxZ = center.Z - deck.Size.Z / 2, center.Z + deck.Size.Z / 2

	local gui = Instance.new("SurfaceGui")
	gui.Name = "Markings"
	gui.Face = Enum.NormalId.Top
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = PIXELS
	gui.LightInfluence, gui.Brightness = 1, 1
	gui.MaxDistance = 900 -- invisible depuis l'espace et les zones voisines

	-- Toile de la face du dessus : abscisse vers -Z, ordonnée vers +X. Traits (ZIndex 1), ronds (2) et numéros (3) sont
	-- groupés par ZIndex : entremêlés, chaque rond et chaque numéro coûtaient un appel de dessin (+42 sur la plateforme).
	local function frame(x0: number, z0: number, x1: number, z1: number, color: Color3): Frame
		local item = Instance.new("Frame")
		item.Position = UDim2.fromOffset((maxZ - z1) * PIXELS, (x0 - minX) * PIXELS)
		item.Size = UDim2.fromOffset((z1 - z0) * PIXELS, (x1 - x0) * PIXELS)
		item.BackgroundColor3, item.BorderSizePixel = color, 0
		item.Parent = gui
		return item
	end

	-- Bordure jaune, interrompue aux passages piétons.
	local function border(side: string, at: number, from: number, to: number)
		local gaps = {}
		for _, walk in CROSSWALKS do
			if walk[1] == side then
				table.insert(gaps, walk[2])
			end
		end
		table.sort(gaps)
		table.insert(gaps, to + 4.5)
		local start = from
		for _, gap in gaps do
			local stop = math.min(gap - 4.5, to)
			if stop > start then
				if side == "north" or side == "south" then
					frame(start, at - 0.7, stop, at + 0.7, C.hazard_yellow)
				else
					frame(at - 0.7, start, at + 0.7, stop, C.hazard_yellow)
				end
			end
			start = gap + 4.5
		end
	end
	border("north", minZ + 3, minX + 2.3, maxX - 2.3)
	border("south", maxZ - 3, minX + 2.3, maxX - 2.3)
	border("west", minX + 3, minZ + 3, maxZ - 3)
	border("east", maxX - 3, minZ + 3, maxZ - 3)

	for _, walk in CROSSWALKS do
		local side, along = walk[1], walk[2]
		for stripe = -3, 3, 2 do
			local a, b = along + stripe - 0.55, along + stripe + 0.55
			if side == "north" then
				frame(a, minZ + 0.4, b, minZ + 6, C.off_white)
			elseif side == "south" then
				frame(a, maxZ - 6, b, maxZ - 0.4, C.off_white)
			elseif side == "west" then
				frame(minX + 0.4, a, minX + 6, b, C.off_white)
			else
				frame(maxX - 6, a, maxX - 0.4, b, C.off_white)
			end
		end
	end

	-- Allées des vaisseaux : pointillés entre les colonnes d'emplacements.
	local spacing = Flight.parkingSpacing
	for column = 0, Flight.parkingColumns - 2 do
		local x = column * spacing + spacing / 2
		for z = -70, 62, 12 do
			frame(x - 0.4, z, x + 0.4, z + 7, C.hazard_yellow)
		end
	end

	-- Emplacements : quatre équerres, un rond et le numéro dans l'ordre d'attribution (ShipService.slotOffset).
	for slot = 0, Flight.parkingColumns * Flight.parkingRows - 1 do
		local column, row = slot % Flight.parkingColumns, slot // Flight.parkingColumns
		local x = column * spacing
		local z = (if row % 2 == 0 then row // 2 else -(row + 1) // 2) * spacing
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				local cx, cz = x + sx * 11.5, z + sz * 12.5
				frame(math.min(cx, cx - sx * 5), math.min(cz, cz - sz * 0.9), math.max(cx, cx - sx * 5), math.max(cz, cz - sz * 0.9), C.off_white)
				frame(math.min(cx, cx - sx * 0.9), math.min(cz, cz - sz * 5), math.max(cx, cx - sx * 0.9), math.max(cz, cz - sz * 5), C.off_white)
			end
		end
		local ring = frame(x - 6, z - 6, x + 6, z + 6, C.ring)
		ring.BackgroundTransparency = 1
		ring.ZIndex = 2
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = ring
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness = C.ring, 0.7 * PIXELS
		stroke.Parent = ring
		local number = Instance.new("TextLabel")
		number.BackgroundTransparency = 1
		number.ZIndex = 3
		number.AnchorPoint = Vector2.new(0.5, 0.5)
		number.Position = UDim2.fromOffset((maxZ - z) * PIXELS, (x - minX) * PIXELS)
		number.Size = UDim2.fromOffset(9 * PIXELS, 6.5 * PIXELS)
		number.Rotation = 180 -- lisible depuis l’apparition, en regardant vers l’est
		number.FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
		number.TextColor3 = C.off_white
		number.TextSize = 6.5 * PIXELS
		number.Text = ("%02d"):format(slot + 1)
		number.Parent = gui
	end
	gui.Parent = deck
end

-- Point d'apparition : béton, anneaux au sol -------------------------------------------------------------------------------

local function spawnPad()
	local spawn = zone.PlayerSpawn
	surface(spawn, Concrete, C.spawn, "Earth_Concrete")
	destroyNamed(spawn, { Markings = true })
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face = "Markings", Enum.NormalId.Top
	gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, PIXELS
	gui.LightInfluence, gui.MaxDistance = 1, 250
	for _, ring in { { 0.86, C.ring, 6 }, { 0.5, C.off_white, 4 } } do
		local item = Instance.new("Frame")
		item.AnchorPoint, item.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5)
		item.Size, item.BackgroundTransparency = UDim2.fromScale(ring[1], ring[1]), 1
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = item
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness = ring[2], ring[3]
		stroke.Parent = item
		item.Parent = gui
	end
	gui.Parent = spawn
end

-- Contrôle des places à laisser libres --------------------------------------------------------------------------------------

-- Demi-emprise d'une part ou d'un modèle sur les axes X et Z.
local function footprint(item: Instance): (Vector3, Vector3)
	local low, high = Vector3.one * math.huge, -Vector3.one * math.huge
	local list = item:GetDescendants()
	table.insert(list, item)
	for _, part in list do
		if part:IsA("BasePart") then
			local cf, half = part.CFrame, part.Size / 2
			local r, u, l = cf.RightVector * half.X, cf.UpVector * half.Y, cf.LookVector * half.Z
			local extent = V(math.abs(r.X) + math.abs(u.X) + math.abs(l.X), 0, math.abs(r.Z) + math.abs(u.Z) + math.abs(l.Z))
			low, high = low:Min(cf.Position - extent - spot), high:Max(cf.Position + extent - spot)
		end
	end
	return low, high
end

local function validate(): { string }
	local problems = {}
	local boxes = {} -- { nom, min, max, marge }
	local function box(item: Instance, margin: number)
		local low, high = footprint(item)
		table.insert(boxes, { item.Name, low, high, margin })
	end
	for _, building in zone.District:GetChildren() do
		box(building, 2)
	end
	box(zone.Hangar, 2)
	box(zone.ControlTower, 2)
	box(zone.Sign, 2)
	box(zone.Props, 2)
	box(zone.LandingPad.Deck, 0.5)
	for _, site in zone.Sites:GetChildren() do
		if site.Name ~= "Lake" and site.Name ~= "VillageFountain" then
			box(site, 1)
		end
	end
	box(zone.Sites.Lake.PontoonDeck, 1)

	local circles = { { "apparition", zone.PlayerSpawn.Position - spot, 10 } }
	for _, npc in Npcs do
		if npc.zone == "Earth" then
			table.insert(circles, { npc.id, npc.position, 8 })
		end
	end
	for _, point in Points do
		if point.zone == "Earth" then
			table.insert(circles, { point.id, point.position, 8 })
		end
	end
	for index, offset in Flight.quests.collectPoints do
		table.insert(circles, { "ramassage " .. index, offset, 6 })
	end
	local lake = { { -138, 150, 34 }, { -118, 162, 18 }, { -156, 130, 17 } } -- LAKE de earth_terrain.luau, relatif au ShipSpot
	local center = Flight.zoneCenter

	for _, item in placed do
		local function fail(what: string)
			table.insert(problems, item.label .. " : " .. what)
		end
		local r = item.radius
		for _, circle in circles do
			if math.sqrt((item.x - circle[2].X) ^ 2 + (item.z - circle[2].Z) ^ 2) < circle[3] + r * 0.8 then
				fail("trop près de " .. circle[1])
			end
		end
		for _, other in boxes do
			local margin = other[4] + item.reach * 0.6
			if item.x > other[2].X - margin and item.x < other[3].X + margin and item.z > other[2].Z - margin
				and item.z < other[3].Z + margin then
				fail("dans " .. other[1])
			end
		end
		for _, circle in lake do
			if math.sqrt((item.x - circle[1]) ^ 2 + (item.z - circle[2]) ^ 2) < circle[3] + 1 + r * 0.3 then
				fail("dans le lac")
				break
			end
		end
		if math.sqrt((item.x - center.X) ^ 2 + (item.z - center.Z) ^ 2) > 320 - r * 0.5 then
			fail("dans les montagnes")
		end
	end
	for i, a in placed do
		for j = i + 1, #placed do
			local b = placed[j]
			if not a.lift and not b.lift and a.group ~= "Bushes" and b.group ~= "Bushes"
				and math.sqrt((a.x - b.x) ^ 2 + (a.z - b.z) ^ 2) < (a.radius + b.radius) * 0.55 then
				table.insert(problems, a.label .. " chevauche " .. b.label)
			end
		end
	end
	return problems
end

---------------------------------------------------------------------------------------------------------------------------

destroyNamed(zone, { Decor = true })
decor = Instance.new("Folder")
decor.Name = "Decor"
buildSites()
buildPlants()
buildLamps()
buildProps()
decor.Parent = zone
markings()
spawnPad()

-- Ombres coupées sur les parois invisibles.
for _, part in zone.Edge:GetChildren() do
	part.CastShadow = false
end

local parts, counts, flat = 0, {}, {}
for _, item in zone:GetDescendants() do
	if item:IsA("BasePart") then
		parts += 1
		if item.Transparency < 1 and (item.Material == Enum.Material.SmoothPlastic or item.Material == Enum.Material.Plastic) then
			table.insert(flat, item:GetFullName())
		end
		if item:IsA("MeshPart") then
			local template = kit:FindFirstChild(item.Name)
			local name = if template then item.Name else nil
			if not name then
				for _, candidate in kit:GetChildren() do
					if candidate.MeshId == item.MeshId then
						name = candidate.Name
					end
				end
			end
			counts[name or ("hors kit : " .. item:GetFullName())] = (counts[name or ("hors kit : " .. item:GetFullName())] or 0) + 1
		end
	end
end
-- Petites pièces de décor : ni collision, ni requête, ni ombre. Caisses, bancs et pupitres restent solides.
local LOOSE = { PontoonLantern = true, Wheel = true, Riser = true, PlaquePost = true }
for _, item in zone:GetDescendants() do
	if item:IsA("BasePart") and item.Name ~= "PlayerSpawn" then
		item.CanTouch = false
		if LOOSE[item.Name] and item:IsDescendantOf(zone.Sites) then
			item.CanCollide, item.CanQuery, item.CastShadow = false, false, false
		end
	end
end
local out = { ("Terre : %d parts en Edit, %d surfaces en SmoothPlastic ou Plastic"):format(parts, #flat) }
for _, name in flat do
	table.insert(out, "  uni : " .. name)
end
for name, count in counts do
	table.insert(out, ("  %s : %d"):format(name, count))
end
local problems = validate()
table.insert(out, if #problems == 0 then "places libres : rien à signaler" else #problems .. " empiètements :")
for _, problem in problems do
	table.insert(out, "  - " .. problem)
end
return table.concat(out, "\n")
