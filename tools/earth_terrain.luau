-- Sol et relief de la zone Terre (cases 14.7 et 14.18), à coller EN ENTIER dans execute_luau (datamodel Edit), playtest arrêté.
-- Relançable : il réécrit tout le terrain de la zone (plaine, sentiers, lac, collines, montagnes, falaises, affleurements),
-- les emplacements de matériaux, l'herbe et l'eau, et les parois de collision invisibles (dossier Edge). Il retire les
-- anciennes Parts « Ground », les maillages de relief (Edge, Relief), les dalles des chemins (Paths, dossier gardé vide) et les
-- gros rochers en maillage (plus de 10 studs : ils sont en terrain). Il ne demande aucun maillage.
-- Écrit sur le dossier de la zone les Attributes TerrainMin / TerrainMax (studs), lus par CameraController pour retirer le
-- terrain quand une autre zone est affichée.
-- Plaine à Y = 20 000 exactement sous et autour de tout ce qui est posé (contrôle : tools/zone_check.luau, où le terrain
-- compte comme sol). Le sol dépend de ce qui est posé (aplats, sous-bois) : zone vide au départ, le relancer après earth_decor.
-- Occupation d'une cellule : la surface d'une colonne est au centre de sa dernière cellule + 4 x occupation
-- (mesuré pour Grass et Ground : 0,5 sur la cellule du haut donne 19 999,98).

local zone = workspace.Surfaces.Earth
local Config = game:GetService("ReplicatedStorage").Shared.Config
local Npcs = require(Config.Npcs:Clone())
local Points = require(Config.PointsOfInterest:Clone())
local Flight = require(Config.Flight:Clone())
local terrain = workspace.Terrain
local V = Vector3.new
local rgb = Color3.fromRGB
local clamp, noise, sqrt, floor, max, min, abs = math.clamp, math.noise, math.sqrt, math.floor, math.max, math.min, math.abs

local GROUND_Y = 20000 -- dessus de la plaine
local spot = zone.LandingPad.ShipSpot.Position

-- Réglages ---------------------------------------------------------------------------------------------------------------

local GRASS_LENGTH = 0.3

-- Emplacements de matériaux : { emplacement, matériau, couleur }. 10 et 23 sont les deux herbes à brins (Config/Effects).
local SLOT = { grass = 10, rock = 11, sand = 12, grass2 = 23, leaf = 24, dirt = 25, gravel = 26, slate = 27, snow = 28, pale = 29, meadow = 30 }
local SLOTS = {
	{ SLOT.grass, Enum.Material.Grass, rgb(106, 140, 68) },
	{ SLOT.grass2, Enum.Material.Grass, rgb(122, 150, 76) },
	{ SLOT.leaf, Enum.Material.LeafyGrass, rgb(96, 118, 60) },
	{ SLOT.dirt, Enum.Material.Ground, rgb(124, 102, 74) },
	{ SLOT.gravel, Enum.Material.Ground, rgb(158, 144, 120) },
	{ SLOT.sand, Enum.Material.Sand, rgb(206, 184, 138) },
	{ SLOT.rock, Enum.Material.Rock, rgb(146, 136, 118) },
	{ SLOT.slate, Enum.Material.Slate, rgb(120, 111, 97) },
	{ SLOT.snow, Enum.Material.Snow, rgb(232, 236, 240) },
	{ SLOT.pale, Enum.Material.Rock, rgb(178, 164, 138) },
	{ SLOT.meadow, Enum.Material.LeafyGrass, rgb(112, 142, 70) },
}

-- Région écrite (multiples de 4).
local REGION_MIN = V(-480, GROUND_Y - 16, -480)
local REGION_MAX = V(480, GROUND_Y + 144, 480)

local PATH_HALF = 3.5
-- Tracés des anciennes dalles : { x1, z1, x2, z2 }.
local PATHS = {
	{ -49.7, 139.9, -8.3, 142.1 }, { 109.2, 51.2, 82.8, 24.8 }, { -98.3, -17.9, -128.7, -20.1 }, { -10, 78.2, -10, 143.8 },
	{ -82.7, -180.8, -112.3, -207.2 }, { -74.3, -9.4, -101.7, -18.6 }, { -75.9, 22.3, -78.1, 61.7 }, { 64.3, 55.8, 109.7, 62.2 },
	{ -69.2, 160.8, -48.8, 181.2 }, { -70, -148.2, -70, -167.8 }, { -115.1, 176.5, -123.9, 191.5 }, { -11.7, 142.1, 41.7, 139.9 },
	{ -68.3, -157.7, -111.7, -166.3 }, { 84.7, 27.6, 71.3, -1.6 }, { 72, 1.7, 70, -93.7 }, { 38.5, 140.9, 79.5, 117.1 },
	{ -99.2, 146.5, -116.8, 179.5 }, { -66.4, 162.7, -101.6, 147.3 }, { 70.3, -90.3, 59.7, -146.7 }, { 133.6, 41.7, 139.4, 14.3 },
	{ -30.7, -114.8, -71.3, -151.2 }, { -98.3, 147.9, -135.7, 150.1 }, { 115.3, 75.8, 86.7, 103.2 }, { 38.3, -10.5, 73.7, 0.5 },
	{ 126.3, -130, 157.7, -130 }, { -50, 178.3, -50, 189.7 }, { 38, -166.3, 38, -176.7 }, { -46.8, 138.7, -69.2, 163.3 },
	{ -108.3, -166, -152.7, -165 }, { -48, 100.2, -48, 141.8 }, { -66.6, 160.9, -86.4, 176.1 }, { 61.2, -143.7, 36.8, -169.3 },
	{ 128.2, -128.3, 121.8, -189.7 }, { 109.2, -94.5, 128.8, -131.5 }, { -67.5, 89, -46.5, 103 }, { 148.4, 51.8, 172.6, 39.2 },
	{ 108.3, -95.8, 144.7, -100.2 }, { -19.4, -78.3, -32.6, -117.7 }, { 130, 82.2, 130, 102.8 }, { 68.3, -91.8, 111.7, -96.2 },
	{ 148.5, 73.1, 172.5, 86.9 }, { -78.6, 58.4, -65.4, 91.6 }, { 38.5, 39.1, 67.5, 56.9 }, { 68.3, -50, 86.7, -50 },
}

-- Lac : forme de la case 14.7. Union de cercles (x, z, rayon), recopiée dans earth_decor.luau.
local LAKE = { { -178, 150, 34 }, { -158, 162, 18 }, { -196, 130, 17 } }
local LAKE_MIN_X, LAKE_MAX_X, LAKE_MIN_Z, LAKE_MAX_Z = -224, -132, 96, 192
local MOUNDS = { { -215, 182, 8, 1.8 }, { -212, 111, 6, 1.5 }, { -150, 113, 8, 1.6 }, { -219, 140, 5, 1.2 } }
local WATER_Y = GROUND_Y - 1
local BED_Y = GROUND_Y - 6.5

-- Collines, aux places des anciennes : { angle (degrés), rayon, largeur, profondeur, hauteur }.
local HILLS = {
	{ 10, 296, 76, 56, 12 }, { 50, 304, 50, 42, 8.5 }, { 80, 296, 72, 52, 11 }, { 115, 296, 80, 54, 13 },
	{ 175, 296, 68, 50, 11 }, { 210, 304, 48, 40, 8 }, { 250, 296, 74, 56, 12 }, { 290, 304, 52, 40, 9 }, { 340, 304, 46, 38, 8 },
}

-- Affleurements (gros rochers, plus de 10 studs) : { x, z, demi-largeur, demi-hauteur, demi-profondeur, lacet }.
local OUTCROPS = {
	{ 268.8, -168, 8, 8.5, 6.5, 32 }, { -304.7, 87.4, 7.5, 9, 6.5, 196 }, { -219, 168, 6.5, 7.5, 5.5, 30 },
	{ -236, -112, 7, 7, 6, 70 },
}

-- Montagnes : pied de falaise entre FOOT_MIN et FOOT_MAX, falaise en surplomb (le mur rentre de OVERHANG stud par stud de
-- hauteur, un personnage ne peut donc pas la gravir), puis versant jusqu'à une crête irrégulière.
local FOOT_MIN, FOOT_MAX = 322, 356
local OVERHANG = 0.26
local SHELL = 14 -- épaisseur de la coque (studs) : l'intérieur est creux
local BACK = 14 -- studs gardés derrière la crête, le dos n'est pas construit
local WALLS = 24

-- Outils -----------------------------------------------------------------------------------------------------------------

local function smooth(t: number): number
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function around(angle: number, cycles: number, seed: number): number -- bruit périodique sur le tour, environ -1 à 1
	local k = cycles / 6.2832
	return clamp(noise(math.cos(angle) * k + seed * 7.31, math.sin(angle) * k - seed * 3.17, seed * 0.613) * 1.8, -1, 1)
end

local function footOf(angle: number): number -- rayon du pied de falaise
	local spur = max(0, 1 - abs(around(angle, 11, 3)) * 3.2) -- contreforts qui avancent
	local radius = 340 + 11 * around(angle, 6, 1) + 4 * around(angle, 19, 2) - 12 * spur
	return clamp(radius, FOOT_MIN, FOOT_MAX)
end

-- Ravines : la crête s'abaisse et un cône d'éboulis monte du pied.
local function gullyOf(angle: number): number
	return clamp((around(angle, 13, 31) - 0.4) / 0.5, 0, 1)
end

-- Hauteur de la crête, très inégale. Jamais sous 31 : la falaise reste infranchissable.
local function cliffOf(angle: number): number
	local crest = 44 + 12 * around(angle, 6, 24) + 9 * around(angle, 14, 4) + 5 * around(angle, 31, 5)
	return clamp(crest - 12 * gullyOf(angle), 31, 66)
end

local function peakOf(angle: number): number -- hauteur de la crête
	return clamp(86 + 34 * around(angle, 5, 6) + 18 * around(angle, 13, 7), 58, 126)
end

local function depthOf(angle: number): number -- distance du pied à la crête
	return clamp(58 + 16 * around(angle, 9, 8) + 8 * around(angle, 21, 9), 40, 76)
end

local function ribOf(angle: number): number -- cannelures verticales de la falaise
	return 5 * around(angle, 46, 10) + 1.8 * around(angle, 130, 11)
end

local function ridged(x: number, z: number): number -- bruit « ridged » à 3 octaves, 0 à 1
	local sum = 0
	for _, octave in { { 74, 0.6, 0.31 }, { 33, 0.28, 0.67 }, { 16, 0.12, 0.93 } } do
		local value = clamp(1 - abs(noise(x / octave[1] + 0.37, z / octave[1] - 0.21, octave[3])) * 2.2, 0, 1)
		sum += value * value * octave[2]
	end
	return sum
end

-- Retraits ---------------------------------------------------------------------------------------------------------------

local function clean()
	for _, child in zone:GetChildren() do
		if child.Name == "Ground" then
			child:Destroy()
		end
	end
	local edge = zone:FindFirstChild("Edge") or Instance.new("Model")
	edge.Name = "Edge"
	edge:ClearAllChildren()
	edge.Parent = zone
	for _, name in { "Relief", "Paths" } do
		local folder = zone:FindFirstChild(name) or Instance.new("Folder")
		folder.Name = name
		folder:ClearAllChildren()
		folder.Parent = zone
	end
	local rocks = zone:FindFirstChild("Decor") and zone.Decor:FindFirstChild("Rocks")
	for _, rock in if rocks then rocks:GetChildren() else {} do
		if rock:IsA("BasePart") and max(rock.Size.X, rock.Size.Z) > 10 then
			rock:Destroy()
		end
	end
end

-- Cartes au sol : distance à ce qui est posé, sentiers, sols couverts ------------------------------------------------------

local SIZE_X = (REGION_MAX.X - REGION_MIN.X) / 4
local SIZE_Y = (REGION_MAX.Y - REGION_MIN.Y) / 4
local SIZE_Z = (REGION_MAX.Z - REGION_MIN.Z) / 4

local flatDistance, pathDistance, cover = {}, {}, {} -- [index de colonne]

local function columnX(i: number): number
	return REGION_MIN.X + i * 4 - 2
end
local function columnZ(k: number): number
	return REGION_MIN.Z + k * 4 - 2
end
local function index(i: number, k: number): number
	return (i - 1) * SIZE_Z + k
end

local function eachColumn(x0: number, x1: number, z0: number, z1: number, callback)
	for i = max(1, floor((x0 - REGION_MIN.X) / 4)), min(SIZE_X, floor((x1 - REGION_MIN.X) / 4) + 2) do
		for k = max(1, floor((z0 - REGION_MIN.Z) / 4)), min(SIZE_Z, floor((z1 - REGION_MIN.Z) / 4) + 2) do
			callback(index(i, k), columnX(i), columnZ(k))
		end
	end
end

local function rectDistance(x: number, z: number, rect): number
	local dx = max(rect[1] - x, x - rect[2], 0)
	local dz = max(rect[3] - z, z - rect[4], 0)
	return sqrt(dx * dx + dz * dz)
end

local function stampFlat(rect)
	eachColumn(rect[1] - 24, rect[2] + 24, rect[3] - 24, rect[4] + 24, function(at, x, z)
		local distance = rectDistance(x, z, rect)
		if distance < (flatDistance[at] or math.huge) then
			flatDistance[at] = distance
		end
	end)
end

local function footprint(part: BasePart): ({ number }, number, number) -- rectangle au sol, bas et haut
	local cf, half = part.CFrame, part.Size / 2
	local r, u, l = cf.RightVector * half.X, cf.UpVector * half.Y, cf.LookVector * half.Z
	local x = abs(r.X) + abs(u.X) + abs(l.X)
	local y = abs(r.Y) + abs(u.Y) + abs(l.Y)
	local z = abs(r.Z) + abs(u.Z) + abs(l.Z)
	local p = cf.Position
	return { p.X - x, p.X + x, p.Z - z, p.Z + z }, p.Y - y, p.Y + y
end

local function flatData()
	for _, part in zone:GetDescendants() do
		if part:IsA("BasePart") and not part:IsDescendantOf(zone.Edge) then
			local rect, bottom, top = footprint(part)
			if bottom <= GROUND_Y + 1.6 and top >= GROUND_Y - 0.5 then
				stampFlat(rect)
			end
		end
	end
	local function spotRect(position: Vector3, half: number)
		stampFlat({ position.X - half, position.X + half, position.Z - half, position.Z + half })
	end
	for _, npc in Npcs do
		if npc.zone == "Earth" then
			spotRect(spot + npc.position, 5)
		end
	end
	for _, point in Points do
		if point.zone == "Earth" then
			spotRect(spot + point.position, 5)
		end
	end
	for _, offset in Flight.quests.collectPoints do
		spotRect(spot + offset, 4)
	end
	for _, segment in PATHS do
		local ax, az, bx, bz = table.unpack(segment)
		local dx, dz = bx - ax, bz - az
		local lengthSquared = dx * dx + dz * dz
		eachColumn(min(ax, bx) - 24, max(ax, bx) + 24, min(az, bz) - 24, max(az, bz) + 24, function(at, x, z)
			local t = clamp(((x - ax) * dx + (z - az) * dz) / lengthSquared, 0, 1)
			local px, pz = x - ax - t * dx, z - az - t * dz
			local distance = sqrt(px * px + pz * pz)
			if distance < (pathDistance[at] or math.huge) then
				pathDistance[at] = distance
			end
			if distance - PATH_HALF < (flatDistance[at] or math.huge) then
				flatDistance[at] = max(0, distance - PATH_HALF)
			end
		end)
	end
end

-- Sols sans brins : sous les planchers et la plateforme (marge d'une cellule, bord irrégulier), et sous les bâtiments fermés.
local function coverRect(rect, margin: number, slot: number)
	eachColumn(rect[1] - margin - 4, rect[2] + margin + 4, rect[3] - margin - 4, rect[4] + margin + 4, function(at, x, z)
		local reach = margin + 3 * max(0, noise(x / 9, z / 9, 4.4))
		if x >= rect[1] - reach and x <= rect[2] + reach and z >= rect[3] - reach and z <= rect[4] + reach then
			cover[at] = slot
		end
	end)
end

local function coverDisk(cx: number, cz: number, radius: number, margin: number, slot: number)
	eachColumn(cx - radius - margin - 4, cx + radius + margin + 4, cz - radius - margin - 4, cz + radius + margin + 4, function(at, x, z)
		if sqrt((x - cx) ^ 2 + (z - cz) ^ 2) <= radius + margin + 3 * max(0, noise(x / 9, z / 9, 4.4)) then
			cover[at] = slot
		end
	end)
end

local function coverData()
	for _, building in zone.District:GetChildren() do
		if building:GetAttribute("Building") ~= "open" then
			local cf, size = building:GetBoundingBox()
			local rect = footprint({ CFrame = cf, Size = size } :: any)
			coverRect({ rect[1] + 3, rect[2] - 3, rect[3] + 3, rect[4] - 3 }, 0, SLOT.dirt)
		end
		for _, part in building:GetDescendants() do
			if part:IsA("BasePart") and (part.Name == "Floor" or part.Name == "Plinth" or part.Name == "Base") then
				coverRect((footprint(part)), if part.Name == "Floor" then 4 else 1.5, SLOT.dirt)
			end
		end
	end
	coverRect((footprint(zone.LandingPad.Deck)), 4, SLOT.gravel)
	coverRect((footprint(zone.PlayerSpawn)), 2, SLOT.gravel)
	local plaza = zone.Sites.VillageFountain.Plaza
	coverDisk(plaza.Position.X, plaza.Position.Z, max(plaza.Size.Y, plaza.Size.Z) / 2, 3, SLOT.gravel)
	local pad = zone.Sites.ExhibitRocket.Plinth
	coverDisk(pad.Position.X, pad.Position.Z, max(pad.Size.Y, pad.Size.Z) / 2, 3, SLOT.gravel)
	coverRect((footprint(zone.Sites.FuelPump.Pad)), 3, SLOT.gravel)
	for _, soil in zone.Sites.Garden:GetChildren() do
		if soil:IsA("BasePart") and soil.Name:match("^Soil") then
			coverRect((footprint(soil)), 2, SLOT.dirt)
		end
	end
	-- Sous-bois : au pied des arbres.
	local trees = zone:FindFirstChild("Decor") and zone.Decor:FindFirstChild("Trees")
	for _, tree in if trees then trees:GetChildren() else {} do
		local p, radius = tree.Position, max(tree.Size.X, tree.Size.Z) * 0.45
		eachColumn(p.X - radius - 8, p.X + radius + 8, p.Z - radius - 8, p.Z + radius + 8, function(at, x, z)
			if not cover[at] and sqrt((x - p.X) ^ 2 + (z - p.Z) ^ 2) < radius + 7 * noise(x / 7, z / 7, 2.2) then
				cover[at] = SLOT.leaf
			end
		end)
	end
end

-- Colonnes : hauteur de la plaine (collines, lac, éboulis) et de la montagne ------------------------------------------------

local columns = {} -- [index] = { r, angle, foot, cliff, plain, mountain, plainSlot, rubble }

local function shoreDistance(x: number, z: number): number -- négative dans l'eau
	local distance = math.huge
	for _, circle in LAKE do
		distance = min(distance, sqrt((x - circle[1]) ^ 2 + (z - circle[2]) ^ 2) - circle[3])
	end
	return distance + noise(x / 17, z / 17, 0.5) * 2.5
end

local function inLakeBox(x: number, z: number): boolean
	return x >= LAKE_MIN_X and x <= LAKE_MAX_X and z >= LAKE_MIN_Z and z <= LAKE_MAX_Z
end

local function grassSlot(x: number, z: number): number
	local value = noise(x / 46, z / 46, 8.8) + noise(x / 13, z / 13, 1.3) * 0.45
	return if value > 0.08 then SLOT.grass2 else SLOT.grass
end

-- Herbe en relief par touffes (plus denses au pied de ce qui est posé), pré ras ailleurs.
local function lawnSlot(x: number, z: number, at: number, r: number): number
	local flat = flatDistance[at] or math.huge
	local value = noise(x / 27, z / 27, 15.5) + noise(x / 9, z / 9, 0.7) * 0.5
	if flat < 6 then
		value += 0.3
	end
	if r > 310 then
		value -= 0.5
	end
	return if value > 0.1 then grassSlot(x, z) else SLOT.meadow
end

local function plainColumn(x: number, z: number, at: number, r: number, foot: number): (number, number)
	local flat = flatDistance[at] or math.huge
	local height, slot = GROUND_Y, lawnSlot(x, z, at, r)

	-- Ondulations douces et collines, loin de tout ce qui est posé.
	if not inLakeBox(x, z) then
		height += 2.5 * clamp(noise(x / 41, z / 41, 6.1) * 2.2, 0, 1) * smooth((flat - 8) / 14)
		for _, hill in HILLS do
			local angle = math.rad(hill[1])
			local cx, cz = hill[2] * math.cos(angle), -hill[2] * math.sin(angle)
			local radial = (x - cx) * math.cos(angle) - (z - cz) * math.sin(angle)
			local tangent = (x - cx) * math.sin(angle) + (z - cz) * math.cos(angle)
			local q = (tangent / (hill[3] / 2)) ^ 2 + (radial / (hill[4] / 2)) ^ 2
			q *= 1 + noise(x / 15, z / 15, 3.3) * 0.7
			if q < 1 then
				height += hill[5] * (1 - q) ^ 1.6 * smooth((flat - 3) / 18)
			end
		end
	end

	-- Teintes du sol.
	if noise(x / 31, z / 31, 12.7) + noise(x / 8, z / 8, 5.2) * 0.35 > 0.52 and flat > 3 then
		slot = SLOT.dirt
	end
	slot = cover[at] or slot
	local path = pathDistance[at]
	if path then
		local jitter = noise(x / 6.5, z / 6.5, 9.9) * 1.6
		if path + jitter < 3.6 then
			slot = SLOT.gravel
		elseif path + jitter < 5.8 then
			slot = if noise(x / 3.7, z / 3.7, 2.7) > -0.05 then SLOT.dirt else SLOT.gravel
		end
	end

	-- Lac.
	if inLakeBox(x, z) then
		local d = shoreDistance(x, z)
		if d < 0 then
			height = max(BED_Y, WATER_Y + d * 0.45)
			slot = if height <= BED_Y and noise(x / 11, z / 11, 3.5) > 0.1 then SLOT.rock else SLOT.sand
		elseif d < 4 then
			height, slot = WATER_Y + d / 4, SLOT.sand
		else
			local edge = min(x - LAKE_MIN_X, LAKE_MAX_X - x, z - LAKE_MIN_Z, LAKE_MAX_Z - z)
			for _, mound in MOUNDS do
				local t = 1 - ((x - mound[1]) ^ 2 + (z - mound[2]) ^ 2) / mound[3] ^ 2
				if t > 0 then
					height += mound[4] * t * clamp((edge - 2) / 4, 0, 1)
				end
			end
		end
	end

	-- Pied de falaise : terre et éboulis de roche.
	local scree = r - foot + 11 + noise(x / 8, z / 8, 7.7) * 9
	if scree > 0 and flat > 6 then
		slot = if noise(x / 5, z / 5, 1.9) > 0.05 then SLOT.dirt else slot
		local rubble = (noise(x / 9.5, z / 9.5, 14.2) - 0.08) * 11 * clamp(scree / 9, 0, 1)
		if rubble > 0 then
			height = GROUND_Y + min(rubble, 4.5)
			slot = if noise(x / 11, z / 11, 6.6) > 0.1 then SLOT.slate else SLOT.rock
		end
	end

	-- Cônes d'éboulis par endroits, en partie enherbés : le bas de la falaise n'est pas une ligne droite.
	local direction = math.atan2(-z, x)
	local cone = max(around(direction, 17, 13) - 0.15, 0.9 * gullyOf(direction))
	local reach = r - (foot - 24)
	if cone > 0 and reach > 0 and flat > 8 then
		local rise = cone * 15 * clamp(reach / 24, 0, 1) ^ 1.5 * (1 + noise(x / 9, z / 9, 16.4) * 0.7)
		if GROUND_Y + rise > height then
			height = GROUND_Y + min(rise, 13)
			if rise > 1.5 then
				local mix = noise(x / 8, z / 8, 17.2) + noise(x / 3.5, z / 3.5, 3.1) * 0.3
				slot = if mix > 0.16 then SLOT.rock elseif mix > -0.04 then SLOT.dirt else SLOT.meadow
			end
		end
	end
	return height, slot
end

local function buildColumns()
	for i = 1, SIZE_X do
		local x = columnX(i)
		for k = 1, SIZE_Z do
			local z = columnZ(k)
			local at = index(i, k)
			local r = sqrt(x * x + z * z)
			local angle = math.atan2(-z, x)
			local column = { r = r, angle = angle }
			local foot = if r > 280 then footOf(angle) else FOOT_MAX
			column.foot = foot
			if r <= foot + SHELL then
				column.plain, column.plainSlot = plainColumn(x, z, at, r, foot)
			end
			if r > foot - 18 and r > 280 then
				local cliff, depth = cliffOf(angle), depthOf(angle)
				local u = r - foot
				if u <= depth + BACK then
					local height
					if u <= 4 then
						height = cliff + 2.5 * noise(x / 11, z / 11, 4.9)
					else
						local t = clamp((u - 4) / depth, 0, 1)
						local peak = max(peakOf(angle), cliff + 16)
						height = cliff + (peak - cliff) * t ^ (0.75 + 0.4 * around(angle, 10, 12)) * (0.55 + 0.6 * ridged(x, z))
						height += 6 * noise(x / 15, z / 15, 2.8) + 2.5 * noise(x / 7, z / 7, 0.9)
						if u > depth then
							height -= (u - depth) * 1.2
						end
					end
					-- Pitons sur le rebord : la ligne du haut de la falaise n'est pas droite.
					height += max(0, noise(x / 24 + 0.5, z / 24, 8.1) - 0.04) * 22 * clamp(1 - abs(u - 7) / 16, 0, 1)
					column.cliff = cliff
					column.mountain = GROUND_Y + clamp(height, 20, 134)
					column.rib = ribOf(angle)
				end
			end
			columns[at] = column
		end
		if i % 24 == 0 then
			task.wait()
		end
	end

	-- Sommets adoucis : une moyenne sur 5 x 5 colonnes arrondit les pics en aiguille.
	local rounded = {}
	for i = 3, SIZE_X - 2 do
		for k = 3, SIZE_Z - 2 do
			local column = columns[index(i, k)]
			if column.mountain and column.mountain - GROUND_Y > 58 then
				local sum = 0
				for a = -2, 2 do
					for b = -2, 2 do
						sum += columns[index(i + a, k + b)].mountain or column.mountain
					end
				end
				rounded[column] = min(column.mountain, sum / 25 + 2)
			end
		end
		if i % 48 == 0 then
			task.wait()
		end
	end
	for column, height in rounded do
		column.mountain = height
	end
end

-- Matériau du dessus d'une colonne de montagne, selon la pente et l'altitude.
local function mountainSlot(i: number, k: number, column): number
	local function heightAt(a: number, b: number): number
		local other = columns[index(clamp(a, 1, SIZE_X), clamp(b, 1, SIZE_Z))]
		return other.mountain or other.plain or column.mountain
	end
	local x, z = columnX(i), columnZ(k)
	local dx = (heightAt(i + 2, k) - heightAt(i - 2, k)) / 16
	local dz = (heightAt(i, k + 2) - heightAt(i, k - 2)) / 16
	local slope = math.deg(math.atan(sqrt(dx * dx + dz * dz))) + noise(x / 10, z / 10, 3.9) * 16
	local altitude = column.mountain - GROUND_Y
	local high = smooth((altitude - 60) / 40) * 9 -- l'herbe se raréfie en montant
	if altitude > 101 + noise(x / 14, z / 14, 5.5) * 14 and slope < 56 then
		return SLOT.snow
	elseif column.r - column.foot < 10 and noise(x / 13, z / 13, 18.3) > -0.12 then
		-- Rebord de la falaise : roche nue par endroits, pas un liseré d'herbe continu.
		return if noise(x / 6, z / 6, 2.9) > 0.1 then SLOT.dirt else SLOT.rock
	elseif slope < 35 - high then
		return SLOT.meadow -- loin du joueur : sans brins
	elseif slope < 45 - high then
		return if noise(x / 7, z / 7, 2.1) > 0 then SLOT.dirt else SLOT.meadow
	end
	return if noise(x / 24, z / 24, 9.4) + noise(x / 7, z / 7, 4.1) * 0.3 > 0.14 then SLOT.slate else SLOT.rock
end

-- Hauteur minimale autour d'une colonne : ce qui est bien en dessous et derrière la face n'est pas rempli (coque creuse).
local function localMinimum(i: number, k: number): number
	local lowest = math.huge
	for a = max(1, i - 2), min(SIZE_X, i + 2) do
		for b = max(1, k - 2), min(SIZE_Z, k + 2) do
			local other = columns[index(a, b)]
			lowest = min(lowest, other.mountain or GROUND_Y)
		end
	end
	return lowest
end

local function outcropOccupancy(x: number, y: number, z: number): number
	local best = 0
	for _, rock in OUTCROPS do
		local dx, dz = x - rock[1], z - rock[2]
		if abs(dx) < 14 and abs(dz) < 14 then
			local yaw = math.rad(rock[6])
			local a = dx * math.cos(yaw) - dz * math.sin(yaw)
			local b = dx * math.sin(yaw) + dz * math.cos(yaw)
			local dy = y - (GROUND_Y + 2)
			local q = sqrt((a / rock[3]) ^ 2 + (dy / rock[4]) ^ 2 + (b / rock[5]) ^ 2)
			q += noise(x / 6, y / 6, z / 6) * 0.45
			best = max(best, clamp((1 - q) * min(rock[3], rock[5]) / 4 + 0.5, 0, 1))
		end
	end
	return best
end

-- Écriture du terrain, par tuiles de 32 x 32 colonnes --------------------------------------------------------------------

local TILE = 32

local function writeTile(tileI: number, tileK: number)
	local lastI, lastK = min(tileI + TILE - 1, SIZE_X), min(tileK + TILE - 1, SIZE_Z)
	local materials, solid, liquid = {}, {}, {}
	for i = tileI, lastI do
		local x = columnX(i)
		local m, s, l = {}, {}, {}
		for j = 1, SIZE_Y do
			m[j], s[j], l[j] = {}, {}, {}
		end
		for k = tileK, lastK do
			local z = columnZ(k)
			local column = columns[index(i, k)]
			local r = column.r
			local topSlot, lowest
			if column.mountain then
				topSlot, lowest = mountainSlot(i, k, column), localMinimum(i, k)
			end
			local n = k - tileK + 1
			for j = 1, SIZE_Y do
				local bottom = REGION_MIN.Y + (j - 1) * 4
				local y = bottom + 2
				local occupancy, slot = 0, column.plainSlot or SLOT.rock
				-- Couche mince de la plaine (8 studs) ; le lac descend plus bas.
				if column.plain and (bottom >= GROUND_Y - 8 or (inLakeBox(x, z) and column.plain < GROUND_Y - 0.5)) then
					occupancy = clamp((column.plain - y) / 4, 0, 1)
				end
				if column.mountain and bottom >= GROUND_Y - 8 then
					local height = y - GROUND_Y
					local face = column.foot - OVERHANG * clamp(height, 0, column.cliff) + column.rib
						+ noise(height / 9, column.angle * 14, 7.3) * 1.2
					local rock = min(clamp((r - face) / 4 + 0.5, 0, 1), clamp((column.mountain - y) / 4, 0, 1))
					if rock > 0 and y < lowest - SHELL and r > face + SHELL then
						rock = 0
					end
					if rock > occupancy then
						occupancy = rock
						if y > column.mountain - 6 then
							slot = topSlot
						else
							-- Falaise : bancs de roche et d'ardoise.
							-- Strates inclinées, coulées de terre verticales et touffes accrochées.
							local dip = height + 11 * around(column.angle, 8, 19)
							local band = noise(dip / 6.5 + noise(column.angle * 40, height / 30, 1.1) * 1.4, column.angle * 3, 5.9)
							slot = if gullyOf(column.angle) > 0.35 and noise(column.angle * 50, height / 7, 23.5) > -0.1 then
									(if noise(height / 5, column.angle * 25, 25.1) > 0.15 then SLOT.meadow else SLOT.dirt)
								elseif noise(column.angle * 31, height / 45, 20.7) > 0.4 then SLOT.dirt
								elseif noise(column.angle * 19, height / 8, 21.9) > 0.33 then SLOT.meadow
								elseif band > 0.14 then SLOT.slate
								elseif band < -0.42 then SLOT.dirt
								elseif noise(dip / 4.2, column.angle * 7, 8.4) > 0.22 then SLOT.pale
								else SLOT.rock
						end
					end
				end
				if r > 180 then
					local stone = outcropOccupancy(x, y, z)
					if stone > 0 and stone >= occupancy - 0.01 and bottom >= GROUND_Y - 4 then
						occupancy = max(occupancy, stone)
						slot = if noise(x / 9, y / 5, z / 9) > 0.15 then SLOT.slate else SLOT.rock
					end
				end
				m[j][n] = slot
				s[j][n] = occupancy
				l[j][n] = if occupancy < 1 and column.plain and column.plain < WATER_Y + 0.9 and inLakeBox(x, z)
					then clamp((WATER_Y - bottom) / 4, 0, 1)
					else 0
			end
		end
		local a = i - tileI + 1
		materials[a], solid[a], liquid[a] = m, s, l
	end
	local low = V(columnX(tileI) - 2, REGION_MIN.Y, columnZ(tileK) - 2)
	local high = V(columnX(lastI) + 2, REGION_MAX.Y, columnZ(lastK) + 2)
	terrain:WriteVoxelChannels(Region3.new(low, high), 4,
		{ SolidMaterialIndex = materials, SolidOccupancy = solid, LiquidOccupancy = liquid })
end

local function buildTerrain()
	terrain:ResetMaterialSlot(13)
	for _, entry in SLOTS do
		terrain:SetMaterialSlot(entry[1], entry[2], "", entry[3])
	end
	-- Propriétés globales du terrain : la Terre est la seule zone qui en a.
	terrain.WaterColor = rgb(36, 170, 188)
	terrain.WaterTransparency = 0.45
	terrain.WaterReflectance = 0.12
	terrain.WaterWaveSize = 0.08
	terrain.WaterWaveSpeed = 8
	terrain.GrassLength = GRASS_LENGTH
	for tileI = 1, SIZE_X, TILE do
		for tileK = 1, SIZE_Z, TILE do
			writeTile(tileI, tileK)
			task.wait()
		end
	end
	zone:SetAttribute("TerrainMin", REGION_MIN)
	zone:SetAttribute("TerrainMax", REGION_MAX)
end

-- Parois de collision invisibles, cachées dans la roche : un personnage ne passe pas, même s'il trouvait une prise sur la
-- falaise. Chacune est derrière la face visible la plus reculée de son arc, et plus basse que la falaise.
local function buildWalls()
	local edge = zone.Edge
	local step = 2 * math.pi / WALLS
	for wall = 1, WALLS do
		local middle = (wall - 0.5) * step
		local distance, height = 0, math.huge
		for sample = 0, 40 do
			local angle = middle - step / 2 + sample / 40 * step
			-- La face visible la plus reculée est au pied (hauteur nulle), cannelures comprises.
			distance = max(distance, footOf(angle) + ribOf(angle) + 2.5)
			height = min(height, cliffOf(angle))
		end
		local part = Instance.new("Part")
		part.Name = ("Boundary%02d"):format(wall)
		part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.CastShadow = true, true, false, false, false
		part.Transparency = 1
		part.Size = V(2 * (distance + 2) * math.tan(step / 2) + 1, height - 3 + 4, 2)
		local position = V((distance + 1) * math.cos(middle), GROUND_Y - 4 + part.Size.Y / 2, -(distance + 1) * math.sin(middle))
		part.CFrame = CFrame.lookAt(position, V(0, position.Y, 0))
		part.Parent = edge
	end
end

-- Accessoires du lac, posés sur l'eau et la berge (places de la case 14.7 ; modèles posés par earth_decor.luau, case 14.21).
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
	for name, place in { Reed1 = { -209.5, 154 }, Reed2 = { -208.5, 160 }, Reed4 = { -166, 180 } } do
		local height = plainColumn(place[1], place[2], -1, 0, FOOT_MAX)
		moveTo(name, place[1], height + lake[name].Size.Y / 2 - 0.3, place[2])
	end
	for n = 1, 4 do
		local post = lake["PontoonPost" .. n]
		post.Size = V(1, 10.2, 1)
		moveTo(post.Name, post.Position.X, GROUND_Y + 2.2 - 5.1, post.Position.Z)
	end
end

-- La pelouse « Earth_Lawn » de la case 14.10 ne sert plus : retirée si plus rien ne l'emploie.
local function dropLawnVariant()
	local variant = game:GetService("MaterialService"):FindFirstChild("Earth_Lawn")
	if not variant then
		return
	end
	for _, part in workspace:GetDescendants() do
		if part:IsA("BasePart") and part.MaterialVariant == variant.Name then
			return
		end
	end
	variant:Destroy()
end

local start = os.clock()
clean()
flatData()
coverData()
buildColumns()
buildTerrain()
buildWalls()
dressLake()
dropLawnVariant()

local parts = 0
for _, item in zone:GetDescendants() do
	parts += if item:IsA("BasePart") then 1 else 0
end
return ("Terre : %d parts, %d cellules de terrain, %.0f s"):format(parts, terrain:CountCells(), os.clock() - start)
