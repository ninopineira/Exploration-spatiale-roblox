-- Bâtiments de la zone Terre avec le kit low-poly (case 14.9), à coller EN ENTIER dans execute_luau (datamodel Edit),
-- playtest arrêté. Relançable : chaque bâtiment est reconstruit à sa place (même nom, dossier, Attribute Building, pivot),
-- puis l'ancien est retiré. STAGE = true : construit d'abord 150 studs plus haut dans Surfaces/Earth/Staging, sans rien
-- retirer, pour contrôler avant de remplacer. Pièces : ServerStorage.Assets.EarthKit (cases 14.3 à 14.5), jamais modifiées.
-- Contrôler ensuite avec tools/zone_check.luau.
--
-- Règles d'assemblage (base du guide de style) :
-- - Repère d'un bâtiment : sol à y = 0, façade vers -Z. Murs de 12 de haut et 1,5 d'épaisseur.
-- - Les murs avant et arrière couvrent toute la largeur ; les murs de côté tiennent entre eux (bord à bord, sans face
--   superposée). Une pièce n'est étirée que de 0,8 à 1,3 en largeur (corniche libre : profil sans détail), et en hauteur
--   pour le hangar seulement.
-- - Sens des pièces importées : murs, façade vers -Z. Serre (entrée), auvent (haut contre le mur), coupole (fente), porte de
--   hangar et panneau : face travaillée vers +Z, donc tournés de 180° (90° pour le hangar).
-- - Visitable : dalle « Floor » dont le dessus est à 0,4 ; les murs sont posés dessus, la porte reste libre (5 × 9 au moins).
-- - Couleurs : palette assets/blender/palette.json. Néon sombre seulement. Ombres coupées sur les petites pièces.
-- - Budget d'affichage : les faces peu regardées sont des Parts pleines (12 triangles) plutôt que des murs du kit ;
--   une vitre en Glass qui n'est pas un pavé coûte des appels de dessin (pignons en SmoothPlastic).

local STAGE = false

local zone = workspace.Surfaces.Earth
local kit = game:GetService("ServerStorage").Assets.EarthKit
local V = Vector3.new
local rgb = Color3.fromRGB

local C = {
	off_white = rgb(236, 234, 226),
	light_gray = rgb(200, 205, 210),
	mid_gray = rgb(148, 155, 166),
	dark_gray = rgb(96, 104, 118),
	anthracite = rgb(52, 58, 70),
	light_metal = rgb(198, 208, 220),
	night_blue = rgb(34, 48, 86),
	blue = rgb(54, 112, 196),
	light_blue = rgb(124, 180, 236),
	turquoise = rgb(38, 184, 180),
	glass_sky = rgb(140, 206, 244),
	yellow = rgb(250, 206, 72),
	orange = rgb(244, 142, 52),
	coral = rgb(246, 122, 102),
	red = rgb(212, 60, 58),
	tile_red = rgb(176, 80, 62),
	sand = rgb(224, 198, 140),
	beige = rgb(218, 202, 170),
	wood_light = rgb(208, 164, 108),
	wood_mid = rgb(166, 118, 72),
	wood_dark = rgb(112, 76, 50),
	leaf_mid = rgb(96, 172, 74),
	stone_light = rgb(190, 186, 176),
	-- Néon sombres : un Néon clair brûle en plein jour.
	lamp = rgb(152, 132, 92),
	lamp_cool = rgb(104, 140, 156),
}

local SMOOTH, NEON, GLASS = Enum.Material.SmoothPlastic, Enum.Material.Neon, Enum.Material.Glass
local FONT = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold)
local WALL_HEIGHT = 12

local staging
if STAGE then
	staging = zone:FindFirstChild("Staging") or Instance.new("Folder")
	staging.Name, staging.Parent = "Staging", zone
	staging:ClearAllChildren()
end

---------------------------------------------------------------------------------------------------------------------------
-- Fonctions d'assemblage
---------------------------------------------------------------------------------------------------------------------------

local Builder = {}
Builder.__index = Builder

-- position : pied du bâtiment ; yaw en degrés ; kind : "open" (visitable) ou "closed".
local function building(name: string, position: Vector3, yaw: number, kind: string)
	local model = Instance.new("Model")
	model.Name = name
	model:SetAttribute("Building", kind)
	local base = CFrame.new(position + V(0, if STAGE then 150 else 0, 0)) * CFrame.Angles(0, math.rad(yaw), 0)
	model.WorldPivot = base
	return setmetatable({ name = name, model = model, base = base, axisX = 0, front = 0, back = 0 }, Builder)
end

local function place(self, item: BasePart, x: number, y: number, z: number, rotation: CFrame?)
	item.CFrame = self.base * CFrame.new(x, y, z) * (rotation or CFrame.identity)
	item.Anchored, item.CanTouch = true, false
	item.Parent = self.model
end

-- Pièce du kit, centre en (x, y, z). opts : yaw, size, color, name, shadow, collide.
function Builder:mesh(piece: string, x: number, y: number, z: number, opts)
	opts = opts or {}
	local item = kit[piece]:Clone()
	item.Name = opts.name or piece
	item.Size = opts.size or item.Size
	if opts.color then
		item.Color = opts.color
	end
	if opts.collide ~= nil then
		item.CanCollide = opts.collide
	end
	item.CastShadow = if opts.shadow ~= nil then opts.shadow else item.Size.Magnitude >= 12
	place(self, item, x, y, z, CFrame.Angles(0, math.rad(opts.yaw or 0), 0))
	return item
end

-- Part simple. opts : material, rot, shape, t (transparence), collide, shadow, class.
function Builder:part(name: string, x: number, y: number, z: number, size: Vector3, color: Color3, opts)
	opts = opts or {}
	local item = Instance.new(opts.class or "Part")
	item.Name, item.Size, item.Color, item.Material = name, size, color, opts.material or SMOOTH
	item.TopSurface, item.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if opts.shape then
		(item :: Part).Shape = opts.shape
	end
	item.Transparency = opts.t or 0
	if opts.collide == false then
		item.CanCollide, item.CanQuery = false, false
	end
	if opts.shadow ~= nil then
		item.CastShadow = opts.shadow
	else
		item.CastShadow = size.Magnitude >= 12 and item.Material ~= NEON and item.Transparency == 0
	end
	place(self, item, x, y, z, opts.rot)
	return item
end

-- Cylindre debout (ou couché avec opts.rot).
function Builder:cylinder(name: string, x: number, y: number, z: number, height: number, diameter: number, color: Color3, opts)
	opts = if opts then table.clone(opts) else {}
	opts.shape = Enum.PartType.Cylinder
	opts.rot = opts.rot or CFrame.Angles(0, 0, math.rad(90))
	return self:part(name, x, y, z, V(height, diameter, diameter), color, opts)
end

-- Plan des murs : axes à ±axisX, façade à `front`, arrière à `back`.
function Builder:walls(axisX: number, front: number, back: number)
	self.axisX, self.front, self.back = axisX, front, back
end

-- Mur du kit sur un côté ("front", "back", "left", "right") : `along` le long du côté, `length` sa longueur.
function Builder:wall(piece: string, side: string, along: number, length: number, color: Color3, bottom: number?, height: number?)
	local x, z, yaw = along, self.front, 0
	if side == "back" then
		z, yaw = self.back, 180
	elseif side == "left" then
		x, z, yaw = -self.axisX, along, 90
	elseif side == "right" then
		x, z, yaw = self.axisX, along, -90
	end
	local tall = height or WALL_HEIGHT
	return self:mesh(piece, x, (bottom or 0) + tall / 2, z, { yaw = yaw, size = V(length, tall, 1.5), color = color, shadow = true })
end

-- Mur plein d'une Part (12 triangles) pour les faces peu regardées ; `plinth` ajoute le socle sombre des murs du kit.
function Builder:plain(side: string, along: number, length: number, color: Color3, plinth: boolean?, bottom: number?, height: number?)
	local x, z, yaw = along, self.front, 0
	if side == "back" then
		z, yaw = self.back, 180
	elseif side == "left" then
		x, z, yaw = -self.axisX, along, 90
	elseif side == "right" then
		x, z, yaw = self.axisX, along, -90
	end
	local tall, low = height or WALL_HEIGHT, bottom or 0
	local rot = CFrame.Angles(0, math.rad(yaw), 0)
	self:part("Wall", x, low + tall / 2, z, V(length, tall, 1.5), color, { rot = rot, shadow = true })
	if plinth then
		self:part("Plinth", x, low + 0.75, z, V(length + 0.06, 1.5, 1.56), C.dark_gray, { rot = rot, shadow = false })
	end
end

-- Panneau à texte : la face écrite regarde -Z (tourner avec opts.yaw). opts : yaw, bg, fg, distance.
function Builder:sign(x: number, y: number, z: number, width: number, height: number, text: string, opts)
	opts = opts or {}
	local board = self:part("Sign", x, y, z, V(width, height, 0.4), opts.bg or C.night_blue,
		{ rot = CFrame.Angles(0, math.rad(opts.yaw or 0), 0), shadow = false })
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 30
	gui.LightInfluence = 0.3
	gui.MaxDistance = opts.distance or 160 -- au-delà, le texte ne coûte plus d'appel de dessin
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(0.92, 0.84)
	label.Position = UDim2.fromScale(0.04, 0.08)
	label.FontFace = FONT
	label.TextColor3 = opts.fg or C.off_white
	label.TextScaled = true
	label.Text = text
	label.Parent = gui
	gui.Parent = board
	return board
end

-- Dalle d'un visitable : dessus à 0,4 ; `primary` en fait la PrimaryPart sans déplacer le pivot.
function Builder:floor(width: number, depth: number, color: Color3, primary: boolean?)
	local slab = self:part("Floor", 0, 0.15, 0, V(width, 0.5, depth), color, { shadow = false })
	if primary then
		slab.PivotOffset = slab.CFrame:ToObjectSpace(self.base)
		self.model.PrimaryPart = slab
	end
	return slab
end

function Builder:lamp(x: number, y: number, z: number, color: Color3, lightColor: Color3)
	local lamp = self:part("LightCeiling", x, y, z, V(5, 0.4, 2), color, { material = NEON, collide = false })
	local light = Instance.new("PointLight")
	light.Range, light.Brightness, light.Color, light.Shadows = 16, 1, lightColor, false
	light.Parent = lamp
end

function Builder:finish(parent: Instance)
	if not STAGE then
		for _, old in parent:GetChildren() do
			if old.Name == self.name and old ~= self.model then
				old:Destroy()
			end
		end
	end
	self.model.Parent = staging or parent
end

local built = {}
local function done(b, parent)
	b:finish(parent)
	local parts = 0
	for _, item in b.model:GetDescendants() do
		parts += if item:IsA("BasePart") then 1 else 0
	end
	table.insert(built, { b.name, parts })
end

local district = zone.District
local warm, cool = rgb(255, 224, 170), rgb(205, 228, 255)

---------------------------------------------------------------------------------------------------------------------------
-- Cantine (visitable) : murs crème, toit corail, baies, auvent et enseigne. 36 × 28.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("Canteen", V(130, 20000, 118), 0, "open")
	b:floor(37, 29, C.wood_light, true)
	b:walls(17.25, -13.25, 13.25)
	b:wall("EK_WallDoor8", "front", 0, 9, C.beige, 0.4)
	for _, side in { -1, 1 } do
		b:wall("EK_WallWindow16", "front", side * 11.25, 13.5, C.beige, 0.4)
	end
	b:plain("back", 0, 36, C.beige, true, 0.4)
	b:wall("EK_WallBay24", "left", 0, 25, C.beige, 0.4)
	b:wall("EK_WallBay24", "right", 0, 25, C.beige, 0.4)
	b:part("Roof", 0, 13, 0, V(38, 1.2, 30), C.coral)
	b:part("RoofTop", 0, 14.3, 1, V(30, 1.4, 22), C.tile_red)
	b:mesh("EK_Cornice24", 0, 11.8, -13.27, { size = V(36.1, 1.2, 2), color = C.off_white })
	b:mesh("EK_Awning", 0, 9.95, -16.52, { yaw = 180, color = C.coral })
	b:sign(0, 15.2, -14.5, 15, 3, "CANTINE", { bg = C.tile_red })
	-- Salle : deux tables et leurs bancs, comptoir, menu lisible. Le cuisinier reste au centre.
	for _, side in { -1, 1 } do
		b:part("FurnitureTable", side * 11, 2.2, -3.5, V(7, 2.4, 3), C.wood_mid)
		b:part("FurnitureBenchFront", side * 11, 1.2, -7.3, V(8, 1.6, 1.4), C.coral)
		b:part("FurnitureBenchBack", side * 11, 1.2, 0.3, V(8, 1.6, 1.4), C.coral)
	end
	b:part("FurnitureCounter", -5, 2, 8.2, V(18, 3.2, 2.4), C.wood_mid)
	b:part("FurnitureCounterTop", -5, 3.85, 8.2, V(19, 0.5, 3.2), C.off_white)
	b:sign(-5, 7.4, 12.25, 13, 5.6, "MENU DU JOUR\nSoupe de lentilles\nPâtes aux herbes\nCompote de pommes",
		{ bg = C.anthracite, distance = 60 })
	b:lamp(-9, 12.2, -1, C.lamp, warm)
	b:lamp(9, 12.2, -1, C.lamp, warm)
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Laboratoire (visitable) : blanc et turquoise, antenne, écrans, table holographique. 32 × 28, porte décalée à gauche.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("Lab", V(102, 20000, -50), 90, "open")
	b:floor(33, 29, C.light_metal, true)
	b:walls(15.25, -13.25, 13.25)
	b:wall("EK_WallDoor8", "front", -5, 8, C.off_white, 0.4)
	b:wall("EK_WallWindow8", "front", -12.5, 7, C.off_white, 0.4)
	b:wall("EK_WallWindow16", "front", 7.5, 17, C.off_white, 0.4)
	b:plain("back", 0, 32, C.off_white, true, 0.4)
	b:plain("left", 0, 25, C.off_white, true, 0.4)
	b:wall("EK_WallBay24", "right", 0, 25, C.off_white, 0.4)
	b:part("Roof", 0, 13, 0, V(34, 1.2, 30), C.turquoise)
	b:mesh("EK_Cornice24", 0, 11.8, -13.27, { size = V(32.1, 1.2, 2), color = C.turquoise })
	b:mesh("EP_Antenna", 8, 19.6, 4, { color = C.off_white })
	b:sign(4, 15.1, -14.4, 16, 2.8, "LABORATOIRE", { bg = C.night_blue })
	b:part("FurnitureBench", -2, 2, 10.9, V(22, 3.2, 3), C.dark_gray)
	b:part("FurnitureScreenLeft", -7, 7.6, 12.3, V(8, 4.4, 0.3), rgb(18, 58, 80), { material = NEON })
	b:part("FurnitureScreenRight", 4, 7.6, 12.3, V(8, 4.4, 0.3), rgb(20, 66, 50), { material = NEON })
	b:cylinder("FurnitureHoloTable", 7.5, 1.7, 0.5, 2.6, 6.4, C.anthracite)
	b:part("FurnitureHologram", 7.5, 5.2, 0.5, V(3, 3, 3), rgb(34, 82, 118),
		{ material = NEON, shape = Enum.PartType.Ball, t = 0.35, collide = false })
	b:cylinder("FurnitureTank", 11.6, 4.6, 9.4, 8.4, 3.6, C.turquoise, { material = GLASS, t = 0.5 })
	b:lamp(-8, 12.2, 0, C.lamp_cool, cool)
	b:lamp(8, 12.2, 0, C.lamp_cool, cool)
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Observatoire (visitable) : salle carrée de 24, grande coupole fendue, lunette, carte du ciel.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("Observatory", V(-165, 20000, -165), -90, "open")
	b:floor(25, 25, C.wood_mid)
	b:walls(11.25, -11.25, 11.25)
	b:wall("EK_WallDoor8", "front", 0, 8, C.off_white, 0.4)
	b:wall("EK_WallWindow8", "front", -8, 8, C.off_white, 0.4)
	b:wall("EK_WallWindow8", "front", 8, 8, C.off_white, 0.4)
	b:plain("back", 0, 24, C.off_white, false, 0.4)
	b:plain("left", 0, 21, C.off_white, false, 0.4)
	b:plain("right", 0, 21, C.off_white, false, 0.4)
	b:part("Roof", 0, 13, 0, V(26, 1.2, 26), C.blue)
	b:mesh("EK_Dome", 0, 19.62, 0, { yaw = 180, color = C.light_metal })
	b:sign(0, 14.9, -13, 15, 2.6, "OBSERVATOIRE", { bg = C.night_blue })
	-- La lunette surplombe le point d'intérêt (0 ; 3,4 ; -2) sans le gêner.
	b:part("Pier", 0, 2.4, 3, V(2.4, 4, 2.4), C.dark_gray)
	b:cylinder("Telescope", 0, 6.4, 2.2, 8.4, 1.8, C.light_metal,
		{ rot = CFrame.Angles(math.rad(40), 0, 0) * CFrame.Angles(0, math.rad(90), 0), collide = false })
	b:sign(0, 6.2, 10.3, 13, 6.4, "CARTE DU CIEL\n•   ·   *   ·   •\n·   *   ·   •   ·", { fg = C.yellow, distance = 60 })
	b:part("Desk", -8.6, 2, 3, V(3, 3.2, 8), C.wood_dark)
	b:lamp(0, 12.2, 0, C.lamp, warm)
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Serre (visitable) : ossature du kit, verre très transparent, bacs de culture.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("Greenhouse", V(-85, 20000, 186), 0, "open")
	b:floor(32.8, 20.8, C.stone_light)
	-- La boîte englobante de l'ossature couvre toute la salle : elle ne bloque pas, les vitres s'en chargent jusqu'au sol.
	b:mesh("EK_Greenhouse", 0, 7.4, 0, { yaw = 180, color = C.off_white, collide = false })
	local function pane(name, x, y, z, size, opts)
		opts = opts or {}
		opts.material, opts.t, opts.shadow = opts.material or GLASS, 0.7, false
		return b:part(name, x, y, z, size, C.glass_sky, opts)
	end
	pane("GlassFrontLeft", -9.45, 5, -9.6, V(12.1, 9.2, 0.2))
	pane("GlassFrontRight", 9.45, 5, -9.6, V(12.1, 9.2, 0.2))
	pane("GlassBack", 0, 5, 9.6, V(31, 9.2, 0.2))
	for _, side in { -1, 1 } do
		pane("GlassSide", side * 15.6, 5, 0, V(0.2, 9.2, 19.4))
		-- Pignons : deux demi-triangles de verre sous les rampants.
		-- SmoothPlastic : en Glass, ces quatre coins coûtent 14 appels de dessin (2 sinon).
		pane("GlassGable", side * 15.6, 11.8, -4.7, V(0.2, 4.4, 9.4), { class = "WedgePart", material = SMOOTH })
		pane("GlassGable", side * 15.6, 11.8, 4.7, V(0.2, 4.4, 9.4),
			{ class = "WedgePart", material = SMOOTH, rot = CFrame.Angles(0, math.pi, 0) })
		b:part("Planter", side * 11.8, 1.2, 1, V(4.2, 1.6, 13), C.wood_mid)
	end
	b:mesh("EN_BushRound", -11.8, 3.2, -2.6, { size = V(4.4, 2.6, 4.4) })
	b:mesh("EN_BushFlower", -11.8, 3.2, 4.2, { size = V(4.4, 2.6, 3.6) })
	b:mesh("EN_BushFlower", 11.8, 3.2, -2.6, { size = V(4.4, 2.6, 3.6) })
	b:mesh("EN_BushRound", 11.8, 3.2, 4.2, { size = V(4.4, 2.6, 4.4) })
	b:sign(0, 10.7, -10.2, 7, 2, "SERRE", { bg = C.leaf_mid })
	b:lamp(0, 12, 0, C.lamp, warm)
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Maisons à toit en pente : une rouge, une bleue. Volumes fermés de 20,8 × 12,5.
---------------------------------------------------------------------------------------------------------------------------
local function cottage(name, position, yaw, wall, roof)
	local b = building(name, position, yaw, "closed")
	b:walls(9.65, -5.5, 5.5)
	b:wall("EK_WallDoor8", "front", 0, 8, wall)
	b:wall("EK_WallWindow8", "front", -7.2, 6.4, wall)
	b:wall("EK_WallWindow8", "front", 7.2, 6.4, wall)
	b:plain("back", 0, 20.8, wall, true)
	b:wall("EK_WallWindow8", "left", 0, 9.5, wall)
	b:wall("EK_WallWindow8", "right", 0, 9.5, wall)
	b:mesh("EK_Door", 0, 4.5, -5.5, { color = roof })
	b:mesh("EK_RoofGable", 0, 16, 0, { size = V(22.8, 8, 14.4), color = roof })
	done(b, district)
end
cottage("CottageRed", V(82, 20000, 108), -46.2189, C.off_white, C.tile_red)
cottage("CottageBlue", V(140, 20000, 8), 169.5085, C.sand, C.blue)

---------------------------------------------------------------------------------------------------------------------------
-- Cabane météo : petite, antenne à parabole.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("MeteoHut", V(152, 20000, -100), 90, "closed")
	b:walls(7.25, -5.95, 5.95)
	b:wall("EK_WallDoor8", "front", -4, 8, C.off_white)
	b:wall("EK_WallWindow8", "front", 4, 8, C.off_white)
	b:plain("back", 0, 16, C.off_white)
	b:wall("EK_WallWindow8", "left", 0, 10.4, C.off_white)
	b:wall("EK_WallWindow8", "right", 0, 10.4, C.off_white)
	b:mesh("EK_Door", -4, 4.5, -5.95, { color = C.turquoise })
	b:part("Roof", 0, 12.6, 0, V(17.6, 1.2, 15), C.turquoise)
	b:mesh("EP_Antenna", 4, 19.2, 1.5, { color = C.off_white })
	b:sign(0, 14.2, -7.1, 8, 2, "MÉTÉO", { bg = C.night_blue })
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Hangar à bateaux : bois, toit en pente, grande porte et barque.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("Boathouse", V(-128, 20000, 198), 44.3969, "closed")
	b:walls(9.25, -7.15, 7.15)
	b:plain("front", -3.6, 12.8, C.wood_mid)
	b:wall("EK_WallWindow8", "front", 6.4, 7.2, C.wood_mid)
	b:plain("back", 0, 20, C.wood_mid)
	b:wall("EK_WallWindow16", "left", 0, 12.8, C.wood_mid)
	b:wall("EK_WallWindow16", "right", 0, 12.8, C.wood_mid)
	b:mesh("EK_RoofGable", 0, 16, 0, { size = V(21.6, 8, 18), color = C.night_blue })
	local door = b:part("BoatDoor", -3.6, 4.5, -7.95, V(10.6, 9, 0.3), C.turquoise)
	-- Double porte à planches, dessinée sans part de plus.
	local gui = Instance.new("SurfaceGui")
	gui.Face, gui.SizingMode, gui.PixelsPerStud = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 20
	gui.LightInfluence, gui.MaxDistance = 1, 140
	local function stripe(x: number, y: number, width: number, height: number, color: Color3)
		local frame = Instance.new("Frame")
		frame.AnchorPoint, frame.Position = Vector2.new(0.5, 0.5), UDim2.fromScale(x, y)
		frame.Size, frame.BackgroundColor3, frame.BorderSizePixel = UDim2.fromScale(width, height), color, 0
		frame.Parent = gui
	end
	for _, x in { 0.015, 0.25, 0.75, 0.985 } do
		stripe(x, 0.5, 0.025, 1, rgb(26, 130, 128))
	end
	stripe(0.5, 0.015, 1, 0.035, C.off_white)
	stripe(0.5, 0.5, 0.035, 1, C.off_white)
	for _, x in { 0.43, 0.57 } do
		stripe(x, 0.55, 0.035, 0.12, C.anthracite)
	end
	gui.Parent = door
	-- Canoë accroché au mur : un ellipsoïde allongé.
	local canoe = b:part("Canoe", 10.9, 3.6, 0, V(1.8, 2.4, 12), C.orange)
	local hull = Instance.new("SpecialMesh")
	hull.MeshType, hull.Parent = Enum.MeshType.Sphere, canoe
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Dépôt : entrepôt à large porte, voûte bleue et caisse.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("AstroDepot", V(38, 20000, -185), 180, "closed")
	b:walls(14.25, -8.25, 8.25)
	b:plain("front", -4, 22, C.sand, true)
	b:wall("EK_WallDoor8", "front", 11, 8, C.sand)
	b:plain("back", 0, 30, C.sand)
	b:plain("left", 0, 15, C.sand, true)
	b:wall("EK_WallWindow16", "right", 0, 15, C.sand)
	b:mesh("EK_Door", 11, 4.5, -8.25, { color = C.turquoise })
	b:part("BigDoor", -5, 4.2, -9.12, V(12.4, 8.4, 0.3), C.anthracite)
	b:part("Roof", 0, 12.6, 0, V(31.5, 1.2, 19.5), C.dark_gray)
	b:cylinder("Vault", 0, 13.2, 0, 26.8, 12, C.blue, { rot = CFrame.identity })
	b:mesh("EP_Crate", 17.4, 2, -5, { color = C.wood_light })
	b:sign(-5, 10.4, -9.25, 11, 2.4, "DÉPÔT", { bg = C.night_blue, fg = C.yellow })
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Pavillon d'exposition : rotonde à coupole (musée).
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("RocketPavilion", V(-122, 20000, -212), -117.4397, "closed")
	b:cylinder("Base", 0, 0.7, 0, 1.6, 23.4, C.dark_gray)
	b:cylinder("Drum", 0, 6.4, 0, 12, 22, C.off_white)
	b:cylinder("WindowBand", 0, 7.4, 0, 2.6, 22.3, C.night_blue)
	b:cylinder("Rim", 0, 12.9, 0, 1.2, 25, C.turquoise)
	b:mesh("EK_Dome", 0, 19.22, 0, { size = V(22.8, 11.4, 22.8), color = C.coral })
	b:part("Porch", 0, 4.9, -11.4, V(7.4, 9.8, 2.6), C.turquoise)
	b:mesh("EK_Door", 0, 4.5, -12.8, { color = C.off_white })
	b:cylinder("Spire", 0, 26.4, 0, 3.6, 1.2, C.red)
	b:sign(0, 11.1, -13, 11, 2.2, "MUSÉE SPATIAL", { bg = C.night_blue })
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Marché : grande vitrine, auvents rayés, étal et caisses.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("Market", V(182, 20000, 34), 118.3008, "closed")
	b:walls(13.25, -5.25, 10.25)
	b:wall("EK_WallBay24", "front", 0, 28, C.sand)
	b:plain("back", 0, 28, C.sand)
	b:wall("EK_WallWindow16", "left", 2.5, 14, C.sand)
	b:plain("right", 2.5, 14, C.sand, true)
	b:part("Roof", 0, 12.6, 2.5, V(29.6, 1.2, 18.6), C.tile_red)
	b:mesh("EK_Awning", -7, 10.2, -8.52, { yaw = 180, size = V(13.9, 2.5, 5), color = C.coral })
	b:mesh("EK_Awning", 7, 10.2, -8.52, { yaw = 180, size = V(13.9, 2.5, 5), color = C.yellow })
	b:part("Stall", -9, 1.3, -9.2, V(8, 2.8, 2.6), C.wood_mid)
	b:part("Produce", -9, 3.2, -9.2, V(6.6, 1, 2), C.orange)
	b:mesh("EP_Crate", 8.6, 1.6, -8.2, { size = V(3.2, 3.2, 3.2), color = C.wood_light })
	b:sign(0, 14.5, -6.6, 13, 2.6, "MARCHÉ", { bg = C.tile_red })
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Logements : deux niveaux de murs, toit en pente, porte centrée sous un auvent.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("Housing", V(182, 20000, 92), 60.0184, "closed")
	b:walls(14.65, -9.25, 10.25)
	b:wall("EK_WallDoor8", "front", 0, 10, C.light_blue)
	b:wall("EK_WallWindow8", "front", -10.2, 10.4, C.light_blue)
	b:wall("EK_WallWindow8", "front", 10.2, 10.4, C.light_blue)
	b:wall("EK_WallWindow16", "front", -7.7, 15.4, C.light_blue, 12)
	b:wall("EK_WallWindow16", "front", 7.7, 15.4, C.light_blue, 12)
	b:plain("back", 0, 30.8, C.light_blue, true, 0, 24)
	for _, side in { "left", "right" } do
		b:plain(side, 0.5, 18, C.light_blue, true)
		b:wall("EK_WallWindow16", side, 0.5, 18, C.light_blue, 12)
	end
	b:mesh("EK_Cornice24", 0, 12, -9.27, { size = V(30.9, 1.2, 2), color = C.off_white })
	b:mesh("EK_Door", 0, 4.5, -9.25, { size = V(6.25, 9, 0.5), color = C.night_blue })
	b:mesh("EK_Awning", 0, 10.1, -12.52, { yaw = 180, color = C.yellow })
	b:mesh("EK_RoofGable", 0, 28, 0.5, { size = V(31.2, 8, 23.4), color = C.anthracite })
	done(b, district)
end

---------------------------------------------------------------------------------------------------------------------------
-- Grand hangar (86 × 33 × 126) : murs étirés en hauteur, portes doublées en façade +X.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("Hangar", V(-170, 20000, -20), 0, "closed")
	b.model.WorldPivot = b.base + V(0, 16.5, 0)
	b:walls(39.25, -59.25, 59.25)
	local tall = 30
	for _, side in { -1, 1 } do
		b:wall("EK_WallWindow16", "right", side * 50, 20, C.light_gray, 0, tall)
		b:mesh("EK_HangarDoor", 39.25, 11, side * 20, { yaw = 90, size = V(40, 22, 1.5), color = C.off_white })
		b:plain(if side < 0 then "front" else "back", 0, 77, C.light_gray, false, 0, tall)
		-- Pilastres : ils rythment les grands murs pleins.
		b:part("Pilaster", -13, 15, side * 60.1, V(3, 30, 0.6), C.dark_gray, { shadow = false })
		b:part("Pilaster", 13, 15, side * 60.1, V(3, 30, 0.6), C.dark_gray, { shadow = false })
	end
	b:plain("left", 0, 120, C.light_gray, false, 0, tall)
	-- Socle : sous les murs des côtés et de l'arrière (la façade a ses portes au sol).
	b:part("Plinth", -39.25, 1.9, 0, V(1.6, 3.8, 120.06), C.dark_gray)
	b:part("Lintel", 39.25, 26, 0, V(1.5, 8, 80), C.blue)
	b:part("Roof", 0, 31, 0, V(83, 2, 123), C.night_blue)
	b:part("RoofSpine", 0, 32.9, 0, V(36, 1.8, 118), C.dark_gray)
	b:sign(40.35, 26, 0, 30, 5, "HANGAR", { yaw = -90, bg = C.night_blue, fg = C.yellow, distance = 300 })
	done(b, zone)
end

---------------------------------------------------------------------------------------------------------------------------
-- Tour de contrôle : fût annelé, cabine vitrée du kit et antenne.
---------------------------------------------------------------------------------------------------------------------------
do
	local b = building("ControlTower", V(80, 20000, -120), 0, "closed")
	b.model.WorldPivot = (b.base + V(0, 35, 0)) * CFrame.Angles(0, 0, math.rad(90))
	b:cylinder("Base", 0, 1.4, 0, 3, 17, C.dark_gray)
	b:cylinder("Shaft", 0, 22.5, 0, 40, 10.5, C.off_white)
	b:cylinder("ShaftBand", 0, 27, 0, 3, 11, C.coral)
	b:cylinder("Collar", 0, 42.6, 0, 1.6, 19, C.anthracite)
	b:mesh("EK_TowerCab", 0, 50.02, 0, { size = V(26.6, 13.3, 26.6), color = C.off_white })
	b:mesh("EP_Antenna", 0, 62.6, 0, { color = C.off_white })
	b:part("Porch", 0, 5, 5.6, V(7.4, 10, 3), C.coral)
	b:mesh("EK_Door", 0, 4.7, 7.2, { yaw = 180, color = C.off_white })
	done(b, zone)
end

local total, lines = 0, {}
for _, entry in built do
	total += entry[2]
	table.insert(lines, entry[1] .. "=" .. entry[2])
end
return ("%s : %d bâtiments, %d parts (%s)"):format(if STAGE then "essai" else "posés", #built, total, table.concat(lines, ", "))
