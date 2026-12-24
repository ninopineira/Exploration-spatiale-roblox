-- Relief et lac de la zone Terre (case 14.7), à coller EN ENTIER dans execute_luau (datamodel Edit), playtest arrêté.
-- Relançable : il efface puis reconstruit le terrain (et les réglages Terrain : emplacements 10 à 13, herbe, eau), le sol en 4 Parts
-- autour du trou du lac, les 18 montagnes (dossier Edge), les collines et rochers (dossier Relief) et les accessoires du lac.
-- La pelouse commune est la MaterialVariant « Earth_Lawn » (texture envoyée pour la phase 14), créée ici : elle habille les
-- 4 Parts du sol et l'emplacement 13 du terrain, avec la même couleur, pour que le raccord ne se voie pas.
-- Écrit sur le dossier de la zone les Attributes TerrainMin / TerrainMax (studs), lus par CameraController pour retirer le
-- terrain quand une autre zone est affichée. Demande les maillages de ServerStorage.Assets.EarthKit (cases 14.3 à 14.5).
-- Après pose : contrôler avec tools/zone_check.luau (le terrain compte comme sol).

local ServerStorage = game:GetService("ServerStorage")
local zone = workspace.Surfaces.Earth
local kit = ServerStorage.Assets.EarthKit
local terrain = workspace.Terrain
local V = Vector3.new

local GROUND_Y = 20000 -- dessus du sol, et des cellules du terrain qui l'affleurent
local center = V(0, GROUND_Y, 0) -- centre de la zone (ShipSpot + Flight.zoneCenter), au niveau du sol

-- Palette (assets/blender/palette.json)
local GRASS = Color3.fromRGB(122, 188, 80)
local STONE = Color3.fromRGB(148, 144, 138)
local SAND = Color3.fromRGB(224, 198, 140)
-- 13 : pelouse sans brins (LeafyGrass + Earth_Lawn, comme le sol en Parts) loin de l'eau, pour que le carré du terrain ne
-- tranche pas. Au tactile, EffectsController met aussi l'emplacement 10 sur ce réglage (Effects.light.lawnSlot).
local SLOT_GRASS, SLOT_ROCK, SLOT_SAND, SLOT_LAWN = 10, 11, 12, 13
local LAWN_VARIANT, LAWN_TEXTURE, LAWN_STUDS = "Earth_Lawn", "rbxassetid://110978999014204", 32

-- Raccord de la pelouse : sur le dessus d'une Part, le motif part de son bord +X et +Z ; sur le terrain, de l'origine du monde
-- (mesuré). Il est donc continu si ces deux bords de chaque Part du sol sont des multiples de LAWN_STUDS (32).
-- Trou du sol (multiples de 4) et région du terrain : une cellule de plus de chaque côté, sous les Parts, pour que le bord du
-- terrain ne se courbe pas dans le vide.
local HOLE_MIN_X, HOLE_MAX_X, HOLE_MIN_Z, HOLE_MAX_Z = -224, -132, 96, 192 -- MIN_X, MIN_Z et MAX_Z : multiples de 32
local GROUND_EDGE = 352 -- bord +X et +Z du sol (multiple de 32) ; l'autre bord reste à -350
local REGION_MIN = V(HOLE_MIN_X - 4, GROUND_Y - 16, HOLE_MIN_Z - 4)
local REGION_MAX = V(HOLE_MAX_X + 4, GROUND_Y + 4, HOLE_MAX_Z + 4)
local UNDER_PART_HEIGHT = GROUND_Y - 0.02 -- sous les Parts du sol : ni rainure au bord ni scintillement (même pelouse)

local WATER_Y = GROUND_Y - 1
local BED_Y = GROUND_Y - 6.5 -- fond le plus bas ; le terrain descend à GROUND_Y - 16, soit 9 studs de fond sous l'eau
-- Eau : union de cercles (x, z, rayon). La forme évite l'océanographe, le passeur, le hangar à bateaux et le bout du chemin.
local LAKE = { { -178, 150, 34 }, { -158, 162, 18 }, { -196, 130, 17 } } -- recopié dans earth_decor.luau (contrôle des empiètements, relatif au ShipSpot)
-- Buttes d'herbe sur les berges (x, z, rayon, hauteur)
local MOUNDS = { { -215, 182, 8, 1.8 }, { -212, 111, 6, 1.5 }, { -150, 113, 8, 1.6 }, { -219, 140, 5, 1.2 } }

-- Pelouse commune au sol et au terrain ------------------------------------------------------------------------------------

local function buildLawnVariant()
	local materials = game:GetService("MaterialService")
	local variant = materials:FindFirstChild(LAWN_VARIANT) or Instance.new("MaterialVariant")
	variant.Name = LAWN_VARIANT
	variant.BaseMaterial = Enum.Material.LeafyGrass
	variant.ColorMap = LAWN_TEXTURE
	variant.StudsPerTile = LAWN_STUDS
	variant.Parent = materials
end

-- Terrain ----------------------------------------------------------------------------------------------------------------

local function shoreDistance(x: number, z: number): number -- négative dans l'eau
	local distance = math.huge
	for _, circle in LAKE do
		distance = math.min(distance, math.sqrt((x - circle[1]) ^ 2 + (z - circle[2]) ^ 2) - circle[3])
	end
	return distance + math.noise(x / 17, z / 17, 0.5) * 2.5
end

local function column(x: number, z: number): (number, number) -- hauteur de la surface et emplacement de matériau
	if x < HOLE_MIN_X or x > HOLE_MAX_X or z < HOLE_MIN_Z or z > HOLE_MAX_Z then
		return UNDER_PART_HEIGHT, SLOT_LAWN
	end
	local d = shoreDistance(x, z)
	if d < 0 then
		local height = math.max(BED_Y, WATER_Y + d * 0.45)
		return height, if height <= BED_Y and math.noise(x / 11, z / 11, 3.5) > 0.1 then SLOT_ROCK else SLOT_SAND
	elseif d < 4 then
		return WATER_Y + d / 4, SLOT_SAND
	end
	local edge = math.min(x - HOLE_MIN_X, HOLE_MAX_X - x, z - HOLE_MIN_Z, HOLE_MAX_Z - z)
	local height = GROUND_Y
	for _, mound in MOUNDS do
		local t = 1 - ((x - mound[1]) ^ 2 + (z - mound[2]) ^ 2) / mound[3] ^ 2
		if t > 0 then
			height += mound[4] * t * math.clamp((edge - 2) / 4, 0, 1)
		end
	end
	return height, if d > 10 + math.noise(x / 9, z / 9, 1.7) * 8 then SLOT_LAWN else SLOT_GRASS
end

local function buildTerrain()
	local oldMin, oldMax = zone:GetAttribute("TerrainMin"), zone:GetAttribute("TerrainMax")
	if oldMin and oldMax then
		terrain:FillRegion(Region3.new(oldMin, oldMax), 4, Enum.Material.Air)
	end
	terrain:SetMaterialSlot(SLOT_GRASS, Enum.Material.Grass, "", GRASS)
	terrain:SetMaterialSlot(SLOT_ROCK, Enum.Material.Rock, "", STONE)
	terrain:SetMaterialSlot(SLOT_SAND, Enum.Material.Sand, "", SAND)
	terrain:SetMaterialSlot(SLOT_LAWN, Enum.Material.LeafyGrass, LAWN_VARIANT, GRASS)
	-- Propriétés globales du terrain : la Terre est la seule zone qui en a.
	terrain.WaterColor = Color3.fromRGB(36, 170, 188)
	terrain.WaterTransparency = 0.45
	terrain.WaterReflectance = 0.12
	terrain.WaterWaveSize = 0.08
	terrain.WaterWaveSpeed = 8
	terrain.GrassLength = 0.25 -- herbe en relief courte : le carré du terrain tranche moins sur le sol en Parts

	local size = (REGION_MAX - REGION_MIN) / 4
	local materials, solid, liquid = {}, {}, {}
	for i = 1, size.X do
		materials[i], solid[i], liquid[i] = {}, {}, {}
		for j = 1, size.Y do
			materials[i][j], solid[i][j], liquid[i][j] = {}, {}, {}
		end
		local x = REGION_MIN.X + i * 4 - 2
		for k = 1, size.Z do
			local z = REGION_MIN.Z + k * 4 - 2
			local height, slot = column(x, z)
			for j = 1, size.Y do
				local bottom = REGION_MIN.Y + (j - 1) * 4
				-- La surface d'une colonne est au centre de sa dernière cellule occupée + 4 x son occupation.
				local occupancy = math.clamp((height - (bottom + 2)) / 4, 0, 1)
				materials[i][j][k] = slot
				solid[i][j][k] = occupancy
				liquid[i][j][k] = if occupancy < 1 and height < WATER_Y + 0.9 then math.clamp((WATER_Y - bottom) / 4, 0, 1) else 0
			end
		end
	end
	terrain:WriteVoxelChannels(Region3.new(REGION_MIN, REGION_MAX), 4,
		{ SolidMaterialIndex = materials, SolidOccupancy = solid, LiquidOccupancy = liquid })
	zone:SetAttribute("TerrainMin", REGION_MIN)
	zone:SetAttribute("TerrainMax", REGION_MAX)
end

-- Sol : 4 Parts autour du trou ----------------------------------------------------------------------------------------------

local function buildGround()
	local old = {}
	for _, child in zone:GetChildren() do
		if child.Name == "Ground" then
			table.insert(old, child)
		end
	end
	local template = old[1]:Clone()
	for _, part in old do
		part:Destroy()
	end
	for _, rect in {
		{ -350, GROUND_EDGE, -350, HOLE_MIN_Z },
		{ -350, GROUND_EDGE, HOLE_MAX_Z, GROUND_EDGE },
		{ -350, HOLE_MIN_X, HOLE_MIN_Z, HOLE_MAX_Z },
		{ HOLE_MAX_X, GROUND_EDGE, HOLE_MIN_Z, HOLE_MAX_Z },
	} do
		local part = template:Clone()
		part.Size = V(rect[2] - rect[1], 4, rect[4] - rect[3])
		part.Position = V((rect[1] + rect[2]) / 2, GROUND_Y - 2, (rect[3] + rect[4]) / 2)
		part.Color, part.Material, part.MaterialVariant = GRASS, Enum.Material.LeafyGrass, LAWN_VARIANT
		part.Parent = zone
	end
end

-- Maillages -----------------------------------------------------------------------------------------------------------------

local function place(parent: Instance, mesh: string, name: string, cframe: CFrame)
	local part = kit[mesh]:Clone()
	part.Name = name
	part.Anchored = true
	part.CFrame = cframe
	part.CastShadow = false -- montagnes, collines : des ombres inutiles pour les images par seconde
	part.Parent = parent
	return part
end

local function onRing(angle: number, radius: number, height: number): CFrame -- axe -Z de la pièce tourné vers le centre
	local rad = math.rad(angle)
	local position = center + V(radius * math.cos(rad), height, -radius * math.sin(rad))
	return CFrame.lookAt(position, V(center.X, position.Y, center.Z))
end

local function buildMountains()
	local edge = zone.Edge
	edge:ClearAllChildren()
	local order = "ACBABCBACABCACBABC"
	for index = 1, #order do
		local mesh = "ER_Mountain" .. order:sub(index, index)
		-- La falaise du maillage importé regarde +Z (vérifié sur ses sommets) : demi-tour pour la tourner vers le centre.
		place(edge, mesh, "Mountain" .. index, onRing((index - 1) * 20, 370, kit[mesh].Size.Y / 2) * CFrame.Angles(0, math.pi, 0))
	end
end

local function buildRelief()
	local folder = zone:FindFirstChild("Relief")
	if folder then
		folder:Destroy()
	end
	folder = Instance.new("Folder")
	folder.Name = "Relief"
	-- Collines : angle, modèle, rayon (hors chemins, bâtiments, PNJ, points et lac).
	for index, hill in {
		{ 10, "A", 296 }, { 50, "B", 304 }, { 80, "A", 296 }, { 115, "A", 296 }, { 175, "A", 296 },
		{ 210, "B", 304 }, { 250, "A", 296 }, { 290, "B", 304 }, { 340, "B", 304 },
	} do
		local mesh = "ER_Hill" .. hill[2]
		place(folder, mesh, "Hill" .. index, onRing(hill[1], hill[3], kit[mesh].Size.Y / 2 - 0.3))
	end
	-- Rochers : au pied des montagnes puis autour du lac (x, z, taille, lacet).
	local rocks = {}
	for _, spot in { { 32, "Large" }, { 66, "Small" }, { 137, "Medium" }, { 196, "Large" }, { 262, "Medium" }, { 322, "Small" } } do
		local rad = math.rad(spot[1])
		table.insert(rocks, { 317 * math.cos(rad), -317 * math.sin(rad), spot[2], spot[1] })
	end
	for _, rock in {
		{ -219, 168, "Large", 30 }, { -211, 177, "Small", 80 }, { -151, 112, "Medium", 10 },
		{ -143, 116, "Small", 140 }, { -219, 122, "Medium", 75 }, { -186, 107.5, "Small", 200 },
	} do
		table.insert(rocks, rock)
	end
	for index, rock in rocks do
		local mesh = "EN_Rock" .. rock[3]
		local y = GROUND_Y + kit[mesh].Size.Y / 2 - 0.3
		local part = place(folder, mesh, "Rock" .. index, CFrame.new(rock[1], y, rock[2]) * CFrame.Angles(0, math.rad(rock[4]), 0))
		part.CastShadow = rock[3] == "Large"
	end
	folder.Parent = zone
end

-- Accessoires du lac : les disques d'eau et de sable et les anciens rochers disparaissent, le reste est posé sur la nouvelle eau.
local function dressLake()
	local lake = zone.Sites.Lake
	for _, child in lake:GetChildren() do
		if child.Name:match("^Shore%d") or child.Name:match("^Water%d") or child.Name:match("^Rock%d") then
			child:Destroy()
		end
	end
	local function moveTo(name: string, x: number, y: number, z: number)
		local part = lake[name]
		part.CFrame = part.CFrame.Rotation + V(x, y, z)
	end
	moveTo("BoatHull", -181, WATER_Y + 0.3, 137)
	moveTo("LilyPad1", -193, WATER_Y + 0.08, 164)
	for name, spot in { Reed1 = { -209.5, 154 }, Reed2 = { -208.5, 160 }, Reed4 = { -166, 180 } } do
		local height = column(spot[1], spot[2])
		moveTo(name, spot[1], height + lake[name].Size.Y / 2 - 0.3, spot[2])
	end
	-- Pilotis prolongés jusqu'au fond ; le dessus ne change pas (20 002,2).
	for index = 1, 4 do
		local post = lake["PontoonPost" .. index]
		post.Size = V(1, 10.2, 1)
		moveTo(post.Name, post.Position.X, GROUND_Y + 2.2 - 5.1, post.Position.Z)
	end
end

buildLawnVariant()
buildTerrain()
buildGround()
buildMountains()
buildRelief()
dressLake()

local parts = 0
for _, item in zone:GetDescendants() do
	parts += if item:IsA("BasePart") then 1 else 0
end
return ("Terre : %d parts, %d cellules de terrain"):format(parts, terrain:CountCells())
