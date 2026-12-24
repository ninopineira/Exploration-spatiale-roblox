-- Décor et marquages de la zone Terre (case 14.10), à coller EN ENTIER dans execute_luau (datamodel Edit), playtest arrêté.
-- Relançable : il efface puis repose le dossier Surfaces/Earth/Decor et le SurfaceGui « Markings » de la plateforme ; au premier
-- passage il retire l'ancien décor en Parts (dossier Nature, troncs, feuillages et caisses de Props, lampadaires des chemins,
-- bancs et massifs de Sites, traits des emplacements). Demande les maillages de ServerStorage.Assets.EarthKit (cases 14.3 à
-- 14.5) et le relief de tools/earth_terrain.luau.
-- Toutes les positions sont en studs (x, z) par rapport au ShipSpot ; le pied de chaque pièce est posé sur le sol trouvé par
-- un rayon. Le script renvoie les comptes par modèle et la liste des pièces qui empiètent sur une place à laisser libre
-- (emplacements, PNJ, points d'intérêt, ramassages, chemins, bâtiments, apparition, lac, relief).
-- Teinte : MeshPart.Color n'a aucun effet sur les maillages à TextureID (vérifié), la variété vient de l'échelle et du lacet.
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

-- Palette (assets/blender/palette.json)
local C = {
	off_white = rgb(236, 234, 226),
	light_gray = rgb(200, 205, 210),
	night_blue = rgb(34, 48, 86),
	blue = rgb(54, 112, 196),
	turquoise = rgb(38, 184, 180),
	hazard_yellow = rgb(255, 206, 24),
	coral = rgb(246, 122, 102),
	wood_mid = rgb(166, 118, 72),
	wood_dark = rgb(112, 76, 50),
	stone_light = rgb(190, 186, 176),
	stone_mid = rgb(148, 144, 138),
}

-- Données de placement ------------------------------------------------------------------------------------------------------

-- Arbres : { x, z, modèle, échelle }. En bosquets ; les lointains sont plus grands pour habiller le gazon sous les montagnes.
local TREES = {
	-- village
	{ 150, 148, "Round", 1 }, { 197, 138, "Birch", 1 }, { 251, 40, "Round", 0.9 }, { 253, 71, "Birch", 1.1 },
	{ 201, -20, "Round", 0.9 }, { 150, -17, "Birch", 0.85 },
	-- prairie du sud
	{ 96, 188, "Round", 1.2 }, { 109, 200, "Birch", 1 }, { 83, 202, "Pine", 1 },
	{ 190, 200, "Round", 1.3 }, { 205, 188, "Round", 0.95 }, { 178, 213, "Birch", 1.1 },
	{ 262, 116, "Pine", 1.2 }, { 272, 96, "Round", 1.1 }, { 96, 260, "Birch", 1.2 },
	{ 58, 262, "Pine", 1.3 }, { 40, 275, "Pine", 1 }, { -14, 234, "Round", 1.2 },
	-- lisières : sud-est, est, nord-est, nord, nord-ouest, ouest (derrière le hangar), sud-ouest
	{ 242, 172, "Pine", 1.3 }, { 228, 188, "Pine", 1.05 },
	{ 294, -30, "Round", 1.2 }, { 288, -52, "Pine", 1.05 },
	{ 232, -168, "Pine", 1.3 }, { 218, -186, "Pine", 1 }, { 248, -150, "Round", 1 },
	{ 100, -240, "Pine", 1.2 }, { 115, -232, "Pine", 0.9 }, { -32, -256, "Round", 1.25 }, { -24, -268, "Pine", 1.1 },
	{ -190, -190, "Pine", 1.3 }, { -174, -212, "Pine", 1.1 }, { -210, -170, "Round", 1 },
	{ -232, -62, "Pine", 1.2 }, { -244, -88, "Round", 1.05 },
	{ -196, 198, "Birch", 1.1 }, { -174, 222, "Round", 1.2 }, { -122, 240, "Pine", 1.2 }, { -102, 254, "Round", 1 },
	-- rive du lac
	{ -194, 106, "Birch", 1 }, { -196, 178, "Birch", 0.85 },
}

-- Buissons : { x, z, "Flower" | "Round", échelle }. Les massifs fleuris restent au village et près du lac.
local BUSHES = {
	{ 163, 28, "Flower", 1.1 }, { 168.5, 29, "Flower", 0.9 }, { 177, 95, "Flower", 1.1 }, { 182.5, 95, "Flower", 0.9 },
	{ 147, 98, "Flower", 1 }, { -106, 119, "Flower", 1.1 },
	{ 91, 195, "Round", 1.2 }, { 198, 207, "Round", 1.3 }, { -205, 188, "Round", 1.1 }, { -226, -48, "Round", 1.2 },
	{ 224, -160, "Round", 1.1 }, { -181, -201, "Round", 1.2 },
}

-- Rochers ajoutés à ceux du relief : { x, z, "Small" | "Medium" | "Large", échelle, lacet }.
local ROCKS = {
	{ -150, -198, "Medium", 1.1, 40 }, { 140, -214, "Small", 1.3, 110 }, { 214, -142, "Medium", 0.9, 200 },
	{ -196, -112, "Large", 0.85, 70 },
}

-- Lampadaires : trois autour de la place, six le long des chemins (lacet 0, ils sont symétriques).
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
	{ -60, 82, 0, 1.2, 0 }, { -55, 82.4, 12, 1, 0 }, { -58.4, 82.2, -18, 0.9, 1 },
	{ 47, -192, 14, 1.1, 0 }, { 52, -192.6, -10, 0.85, 0 },
}

local ANTENNAS = { { 45, -207, 20, 1.2 }, { 186, -152, -60, 1 }, { -47, -222, 45, 0.9 } }

-- Panneaux : { x, z, lacet (face écrite vers +Z tourné de ce lacet), texte }.
local SIGNS = {
	{ 3, 130, 0, "← LAC" },
	{ 96, 9, -90, "VILLAGE →" },
	{ 29, -96, 0, "← OBSERVATOIRE" },
	{ 99, -36, -90, "LABORATOIRE" },
}

-- Barrières de l'astroport : { x, z, lacet }, par paires le long de la plateforme.
local BARRIERS = {
	{ -23.5, -46, 90 }, { -23.5, -37.4, 90 }, { -23.5, 39, 90 }, { -23.5, 47.6, 90 },
	{ 43, -84, 0 }, { 51.6, -84, 0 }, { 84, 57, 90 }, { 84, 65.6, 90 },
}

-- Ancien décor ---------------------------------------------------------------------------------------------------------------

local function destroyNamed(parent: Instance?, names: { [string]: boolean })
	for _, child in if parent then parent:GetChildren() else {} do
		if names[child.Name] then
			child:Destroy()
		end
	end
end

local function removeOldDecor()
	destroyNamed(zone, { Nature = true, Decor = true })
	destroyNamed(zone.Props, { Trunk = true, Leaves = true, Crate = true })
	destroyNamed(zone.Paths, { LampPost = true, LampGlobe = true })
	destroyNamed(zone.Sites, { Bench1 = true, Bench2 = true, Bench3 = true, Bench4 = true, FlowerBed1 = true, FlowerBed3 = true })
	destroyNamed(zone.Sites.WelcomeTerminal, { PlanterBush = true })
	destroyNamed(zone.LandingPad, { SlotMark = true, EdgeN = true, EdgeS = true, EdgeE = true, EdgeW = true })
end

-- Pose -----------------------------------------------------------------------------------------------------------------------

local decor
local placed = {} -- { kind, x, z, radius, label }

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
	local list: { Instance } = { workspace.Terrain }
	for _, child in zone:GetChildren() do
		if child.Name == "Ground" then
			table.insert(list, child)
		end
	end
	params.FilterDescendantsInstances = list
	params.IgnoreWater = true
	local hit = workspace:Raycast(V(spot.X + x, spot.Y + 40, spot.Z + z), V(0, -80, 0), params)
	assert(hit, ("pas de sol en %d, %d"):format(x, z))
	return hit.Position.Y
end

-- Clone du kit, pied à `lift` studs au-dessus du sol. opts : yaw, scale, shadow, lift, sink.
local function put(group: string, mesh: string, x: number, z: number, opts): MeshPart
	local scale = opts.scale or 1
	local item = kit[mesh]:Clone()
	item.Size *= scale
	item.Anchored, item.CanTouch = true, false
	item.CastShadow = opts.shadow == true
	local y = groundY(x, z) + item.Size.Y / 2 + (opts.lift or 0) - (opts.sink or 0.05)
	item.CFrame = CFrame.new(spot.X + x, y, spot.Z + z) * CFrame.Angles(0, math.rad(opts.yaw or 0), 0)
	item.Parent = folder(group)
	table.insert(placed, { group = group, x = x, z = z, radius = math.max(item.Size.X, item.Size.Z) / 2,
		lift = opts.lift, label = ("%s (%g, %g)"):format(mesh, x, z) })
	return item
end

local function spin(index: number): number -- lacet varié mais identique d'un passage à l'autre
	return (index * 137.5) % 360
end

local function buildPlants()
	for index, tree in TREES do
		put("Trees", "EN_Tree" .. tree[3], tree[1], tree[2], { scale = tree[4], yaw = spin(index), shadow = true, sink = 0.2 })
	end
	for index, bush in BUSHES do
		put("Bushes", "EN_Bush" .. bush[3], bush[1], bush[2], { scale = bush[4], yaw = spin(index), sink = 0.2 })
	end
	for _, rock in ROCKS do
		put("Rocks", "EN_Rock" .. rock[3], rock[1], rock[2], { scale = rock[4], yaw = rock[5], shadow = rock[3] == "Large", sink = 0.3 })
	end
	-- Massif du terminal d'accueil : le buisson fleuri prend la place de l'ancienne boule, sur sa jardinière.
	local planter = zone.Sites.WelcomeTerminal.Planter
	local bush = kit.EN_BushFlower:Clone()
	bush.Name = "PlanterBush"
	bush.Size = V(3.2, 2.2, 2.8)
	bush.CFrame = CFrame.new(planter.Position + V(0, planter.Size.Y / 2 + 0.9, 0))
	bush.Anchored, bush.CanTouch, bush.CastShadow = true, false, false
	bush.Parent = folder("Bushes")
end

local function buildLamps()
	for _, lamp in LAMPS do
		local post = put("Lamps", "EP_Lamppost", lamp[1], lamp[2], {})
		local light = kit.EP_LamppostLight:Clone()
		light.CFrame = post.CFrame * CFrame.new(0, 3.9, 0)
		light.Anchored, light.CanTouch, light.CastShadow = true, false, false
		light.Parent = post.Parent
	end
end

local function signText(board: BasePart, text: string)
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back -- face travaillée du panneau (+Z)
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0.4
	gui.MaxDistance = 90 -- au-delà, le texte ne coûte plus d'appel de dessin
	local label = Instance.new("TextLabel")
	label.BackgroundColor3 = C.night_blue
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
		local yaw = math.deg(math.atan2(bench[3] - bench[1], bench[4] - bench[2])) -- assise tournée vers +Z
		put("Benches", "EP_Bench", bench[1], bench[2], { yaw = yaw })
	end
	for _, crate in CRATES do
		put("Crates", "EP_Crate", crate[1], crate[2], { yaw = crate[3], scale = crate[4], lift = if crate[5] == 1 then 4.4 else nil })
	end
	for _, antenna in ANTENNAS do
		put("Antennas", "EP_Antenna", antenna[1], antenna[2], { yaw = antenna[3], scale = antenna[4] })
	end
	for _, sign in SIGNS do
		signText(put("Signs", "EP_Sign", sign[1], sign[2], { yaw = sign[3] }), sign[4])
	end
	for _, barrier in BARRIERS do
		put("Barriers", "EP_Barrier", barrier[1], barrier[2], { yaw = barrier[3] })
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
		local ring = frame(x - 6, z - 6, x + 6, z + 6, C.turquoise)
		ring.BackgroundTransparency = 1
		ring.ZIndex = 2
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = ring
		local stroke = Instance.new("UIStroke")
		stroke.Color, stroke.Thickness = C.turquoise, 0.7 * PIXELS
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

-- Objets de rôle : couleurs de la palette, sans part de plus ----------------------------------------------------------------

local function paint(model: Instance, names: string, color: Color3, material: Enum.Material?)
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and string.find(" " .. names .. " ", " " .. part.Name .. " ", 1, true) then
			part.Color = color
			if material then
				part.Material = material
			end
		end
	end
end

-- Matières regroupées : chaque matière ou relief de plus coûte un appel de dessin en qualité 1 (budget : 78 sur le tour).
local FLAT = { [Enum.Material.Metal] = true, [Enum.Material.Grass] = true, [Enum.Material.Ground] = true,
	[Enum.Material.DiamondPlate] = true }
local function embellish()
	local sites = zone.Sites
	paint(sites.VillageFountain, "Basin Bowl Column", C.stone_light, Enum.Material.SmoothPlastic)
	paint(sites.VillageFountain, "Water", C.turquoise)
	paint(sites.VillageFountain, "Pump", C.blue, Enum.Material.SmoothPlastic)
	paint(sites.ExhibitRocket, "Fin0 Fin1 Fin2 Fin3 Tip BandLow", C.coral, Enum.Material.SmoothPlastic)
	paint(sites.ExhibitRocket, "BandHigh", C.turquoise, Enum.Material.SmoothPlastic)
	paint(sites.WelcomeTerminal, "Planter", C.wood_mid, Enum.Material.SmoothPlastic)
	paint(zone.Props, "TankBand", C.turquoise)
	for _, item in zone:GetDescendants() do -- les couleurs sont gardées ; les variantes Earth_* ne sont pas touchées
		if item:IsA("Part") and item.MaterialVariant == "" and FLAT[item.Material] then
			item.Material = Enum.Material.SmoothPlastic
		end
	end

	-- Transparences chères en qualité 1 (jet de la fontaine en Neon : +2 appels ; cuve du laboratoire en verre : +4).
	for _, part in { sites.VillageFountain.Jet, zone.District.Lab.FurnitureTank } do
		part.Transparency, part.Material = 0, Enum.Material.SmoothPlastic
	end

	local spawn = zone.PlayerSpawn
	spawn.Color, spawn.Material = C.night_blue, Enum.Material.SmoothPlastic
	destroyNamed(spawn, { Markings = true })
	local gui = Instance.new("SurfaceGui")
	gui.Name, gui.Face = "Markings", Enum.NormalId.Top
	gui.SizingMode, gui.PixelsPerStud = Enum.SurfaceGuiSizingMode.PixelsPerStud, PIXELS
	gui.LightInfluence, gui.MaxDistance = 1, 250
	for _, ring in { { 0.86, C.turquoise, 6 }, { 0.5, C.off_white, 4 } } do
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

local function segmentDistance(px: number, pz: number, a: Vector3, b: Vector3): number
	local dx, dz = b.X - a.X, b.Z - a.Z
	local t = math.clamp(((px - a.X) * dx + (pz - a.Z) * dz) / (dx * dx + dz * dz), 0, 1)
	return math.sqrt((px - a.X - t * dx) ^ 2 + (pz - a.Z - t * dz) ^ 2)
end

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
	for _, hill in zone.Relief:GetChildren() do
		if hill.Name:match("^Hill") then
			box(hill, -6)
		end
	end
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
	local paths = {}
	for _, slab in zone.Paths:GetChildren() do
		local half = slab.CFrame.LookVector * slab.Size.Z / 2
		table.insert(paths, { slab.Position + half - spot, slab.Position - half - spot, slab.Size.X / 2 })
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
		-- Sur la place, bancs et lampadaires longent les débouchés des chemins : seule l'emprise de la pièce compte.
		for _, path in paths do
			if segmentDistance(item.x, item.z, path[1], path[2]) < path[3] + r * 0.6 then
				fail("sur un chemin")
				break
			end
		end
		for _, other in boxes do
			local margin = other[4] + r * 0.6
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

removeOldDecor()
decor = Instance.new("Folder")
decor.Name = "Decor"
buildPlants()
buildLamps()
buildProps()
decor.Parent = zone
markings()
embellish()

-- Ombres coupées là où elles ne se voient pas (images par seconde) : montagnes, collines et petits rochers.
for _, part in zone.Edge:GetChildren() do
	part.CastShadow = false
end
for _, part in zone.Relief:GetChildren() do
	part.CastShadow = part:IsA("BasePart") and part.Size.Y >= 10 and part.Name:match("^Rock") ~= nil
end

local parts, counts = 0, {}
for _, item in zone:GetDescendants() do
	if item:IsA("BasePart") then
		parts += 1
		if item:IsA("MeshPart") then
			local mesh = item.MeshId
			for _, template in kit:GetChildren() do
				if template.MeshId == mesh and template.Name:match("^E[NP]_") then
					counts[template.Name] = (counts[template.Name] or 0) + 1
				end
			end
		end
	end
end
local out = { ("Terre : %d parts en Edit"):format(parts) }
for name, count in counts do
	table.insert(out, ("  %s : %d"):format(name, count))
end
local problems = validate()
table.insert(out, if #problems == 0 then "places libres : rien à signaler" else #problems .. " empiètements :")
for _, problem in problems do
	table.insert(out, "  - " .. problem)
end
return table.concat(out, "\n")
