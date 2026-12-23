-- Empreinte des zones de surface du lieu (case 14.1), à coller dans execute_luau (Edit) : une ligne par zone, avec le nombre de
-- parts et une somme de contrôle des parts (chemin, classe, taille, position, orientation, couleur, matériau, transparence,
-- collision) et des lumières. Deux passages sans changement donnent les mêmes lignes. Ajoute terrain, matériaux et Lighting.
local function hashOf(lines)
	table.sort(lines)
	local hash = 5381
	for _, line in lines do
		for index = 1, #line do
			hash = bit32.bxor((hash * 33) % 2 ^ 32, line:byte(index))
		end
	end
	return hash
end

local function describe(item)
	if item:IsA("BasePart") then
		local position, rotation = item.Position, item.Orientation
		return ("%s %s %.2f %.2f %.2f %.2f %.2f %.2f %.1f %.1f %.1f %s %s %s %.2f %s"):format(item:GetFullName(), item.ClassName,
			item.Size.X, item.Size.Y, item.Size.Z, position.X, position.Y, position.Z, rotation.X + 0, rotation.Y + 0, rotation.Z + 0,
			item.Color:ToHex(), item.Material.Name, item.MaterialVariant, item.Transparency, tostring(item.CanCollide))
	elseif item:IsA("Light") then
		return ("%s %.2f %.1f %s"):format(item:GetFullName(), item.Brightness, (item :: any).Range, item.Color:ToHex())
	end
	return nil
end

local out = {}
local zones = workspace.Surfaces:GetChildren()
table.sort(zones, function(a, b)
	return a.Name < b.Name
end)
for _, zone in zones do
	local lines, parts = {}, 0
	for _, item in zone:GetDescendants() do
		local line = describe(item)
		if line then
			table.insert(lines, line)
			parts += if item:IsA("BasePart") then 1 else 0
		end
	end
	table.insert(out, ("%s | %d | %08x"):format(zone.Name, parts, hashOf(lines)))
end

table.insert(out, ("Terrain : %d cellules, %d enfants ; MaterialService : %d variantes"):format(workspace.Terrain:CountCells(),
	#workspace.Terrain:GetChildren(), #game:GetService("MaterialService"):GetChildren()))
return table.concat(out, "\n")
