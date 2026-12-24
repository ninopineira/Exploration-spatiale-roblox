-- Textures de la Terre et du Pionnier (phase 14), à coller dans execute_luau (Edit), après earth_buildings et earth_decor.
-- MODE "simple" : une image de couleur (TextureID). MODE "pbr" : SurfaceAppearance complètes, reprises du kit et de ShipPbr.
-- Pourquoi « simple » : le 2026-12-24, Roblox n'avait pas produit la version KTX2 des images envoyées ce jour-là. Une
-- SurfaceAppearance reste alors grise ; TextureID se rabat sur le PNG. Repasser en « pbr » dès qu'elle s'affiche.
-- TextureID ignore MeshPart.Color : les bâtiments ont une image par teinte (la plus proche de Color est choisie), et les
-- pièces de livrée du vaisseau n'ont pas d'image, seulement un matériau, pour rester colorables.
local MODE = "simple"

local storage = game:GetService("ServerStorage")
local kit, ship, shipPbr = storage.Assets.EarthKit, storage.Assets.Ship, storage:FindFirstChild("ShipPbr")
local BUILDINGS = "rbxassetid://118050575830328"
local TINTS = {
	{ Color3.fromRGB(226, 222, 212), "rbxassetid://86824649873234" },
	{ Color3.fromRGB(200, 186, 160), "rbxassetid://136569301209785" },
	{ Color3.fromRGB(170, 182, 190), "rbxassetid://116124458856955" },
	{ Color3.fromRGB(142, 74, 58), "rbxassetid://105411183038977" },
	{ Color3.fromRGB(66, 76, 88), "rbxassetid://131411704814236" },
}

if not shipPbr then
	shipPbr = Instance.new("Folder")
	shipPbr.Name = "ShipPbr"
	for _, part in ship:GetChildren() do
		local look = part:FindFirstChildOfClass("SurfaceAppearance")
		if look then
			local copy = look:Clone()
			copy.Name = part.Name
			copy.Parent = shipPbr
		end
	end
	shipPbr.Parent = storage
end
-- ServerStorage.ShipPbr garde les SurfaceAppearance du vaisseau, retirées du modèle : ne pas le supprimer.
assert(#shipPbr:GetChildren() > 0, "ShipPbr est vide : réimporter assets/blender/ship_pioneer.fbx")

local looks = {} -- MeshId -> SurfaceAppearance d'origine
for _, look in kit:GetDescendants() do
	if look:IsA("SurfaceAppearance") then
		looks[look.Parent.MeshId] = look
	end
end

local function tinted(color: Color3): string
	local best, bestDistance = nil, math.huge
	for _, tint in TINTS do
		local distance = (Vector3.new(tint[1].R, tint[1].G, tint[1].B) - Vector3.new(color.R, color.G, color.B)).Magnitude
		if distance < bestDistance then
			best, bestDistance = tint[2], distance
		end
	end
	return best
end

local function apply(part: MeshPart, look: SurfaceAppearance, livery: boolean)
	local current = part:FindFirstChildOfClass("SurfaceAppearance")
	if current then
		current:Destroy()
	end
	local leaves = look.AlphaMode == Enum.AlphaMode.Transparency
	if MODE == "pbr" then
		part.TextureID = ""
		part.Transparency = 0
		local copy = look:Clone()
		copy.Name = "SurfaceAppearance"
		copy.Parent = part
	elseif livery then
		part.TextureID, part.Material = "", Enum.Material.Metal
	else
		part.TextureID = if look.ColorMap == BUILDINGS then tinted(part.Color) else look.ColorMap
		part.Transparency = if leaves then 0.02 else 0 -- sous 1, l'alpha de l'image découpe les feuilles
	end
end

local count = 0
for _, part in workspace.Surfaces.Earth:GetDescendants() do
	if part:IsA("MeshPart") and looks[part.MeshId] then
		apply(part, looks[part.MeshId], false)
		count += 1
	end
end
for _, look in shipPbr:GetChildren() do
	apply(ship[look.Name], look, look.Name ~= "HullMesh")
	count += 1
end
return MODE .. " : " .. count .. " pièces"
