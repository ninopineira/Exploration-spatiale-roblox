-- Contrôle d'une zone de surface (phase 12), à coller dans execute_luau (datamodel Edit ou Server), ZONE à changer.
-- Lit le monde et Config/ ; ne modifie rien. Renvoie les nombres par quart, le total de parts et les défauts trouvés.
local ZONE = "Mars"

local Config = game:GetService("ReplicatedStorage").Shared.Config
local Npcs = require(Config.Npcs:Clone())
local Points = require(Config.PointsOfInterest:Clone())
local Flight = require(Config.Flight:Clone())

local zone = workspace.Surfaces[ZONE]
local spot = zone:FindFirstChild("ShipSpot", true).Position
local center = spot + Flight.zoneCenter
local problems, quarters = {}, {}
local parts, buildings, open = 0, 0, 0

local function quarter(position)
	local key = (if position.X >= center.X then "+X" else "-X") .. (if position.Z >= center.Z then "+Z" else "-Z")
	quarters[key] = quarters[key] or { buildings = 0, npcs = 0, points = 0 }
	return quarters[key]
end
for _, key in { Vector3.new(1, 0, 1), Vector3.new(1, 0, -1), Vector3.new(-1, 0, 1), Vector3.new(-1, 0, -1) } do
	quarter(center + key)
end

for _, item in zone:GetDescendants() do
	if item:IsA("BasePart") then
		parts += 1
		if not item.Anchored then
			table.insert(problems, "non ancrée : " .. item:GetFullName())
		end
	elseif item:IsA("LuaSourceContainer") then
		table.insert(problems, "script : " .. item:GetFullName())
	end
	local kind = item:GetAttribute("Building")
	if kind then
		buildings += 1
		open += if kind == "open" then 1 else 0
		quarter(item:GetPivot().Position).buildings += 1
	end
end

-- Parts solides de la zone dans une boîte, PNJ exclus.
local params = OverlapParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = { zone }
params.MaxParts = 0
local npcFolder = zone:FindFirstChild("Npcs")
local function blockers(position, size)
	local found = {}
	for _, part in workspace:GetPartBoundsInBox(CFrame.new(position), size, params) do
		if part.CanCollide and not (npcFolder and part:IsDescendantOf(npcFolder)) then
			table.insert(found, part.Name)
		end
	end
	return found
end
local function check(label, position, size)
	local found = blockers(position, size)
	if #found > 0 then
		table.insert(problems, label .. " gêné par " .. table.concat(found, ", ", 1, math.min(#found, 4)))
	end
end

-- 15 emplacements : 26 x 28 studs, vaisseau posé sur la plateforme (Y = 0).
for column = 0, 2 do
	for row = -2, 2 do
		check(("emplacement %d/%d"):format(column, row), spot + Vector3.new(column * 30, 7, row * 30), Vector3.new(26, 13, 28))
	end
end

local ray = RaycastParams.new()
ray.FilterType = Enum.RaycastFilterType.Include
ray.FilterDescendantsInstances = { zone, workspace.Terrain } -- le terrain compte comme sol (case 14.18)
ray.IgnoreWater = true
local function ground(position) -- hauteur du sol sous `position`, ou nil
	local hit = workspace:Raycast(position, Vector3.new(0, -12, 0), ray)
	return hit and hit.Position.Y
end

local function checkPoint(label, position)
	local height = ground(position)
	if not height then
		table.insert(problems, label .. " : pas de sol")
	elseif math.abs(position.Y - height - 3) > 1.2 then
		table.insert(problems, ("%s : à %.1f studs du sol (3 attendus)"):format(label, position.Y - height))
	end
	check(label, position, Vector3.new(4, 4, 4))
end
for index, offset in Flight.quests.collectPoints do
	checkPoint("ramassage " .. index, spot + offset)
end
for _, point in Points do
	if point.zone == ZONE then
		checkPoint("point " .. point.id, spot + point.position)
		quarter(spot + point.position).points += 1
	end
end

local npcCount, givers, placed = 0, 0, {}
for _, npc in Npcs do
	if npc.zone == ZONE then
		npcCount += 1
		givers += if npc.quests then 1 else 0
		local feet = spot + npc.position
		quarter(feet).npcs += 1
		local height = ground(feet + Vector3.new(0, 2, 0))
		if not height or math.abs(height - feet.Y) > 0.15 then
			table.insert(problems, ("PNJ %s : sol à %s, pieds à %.2f"):format(npc.id, if height then ("%.2f"):format(height) else "?", feet.Y))
		end
		check("PNJ " .. npc.id, feet + Vector3.new(0, 3, 0), Vector3.new(3, 5, 3))
		for id, other in placed do
			if (other - feet).Magnitude < 5 then
				table.insert(problems, npc.id .. " trop près de " .. id)
			end
		end
		placed[npc.id] = feet
		for column = 0, 2 do
			for row = -2, 2 do
				local offset = feet - spot - Vector3.new(column * 30, 0, row * 30)
				if math.abs(offset.X) < 14 and math.abs(offset.Z) < 15 then
					table.insert(problems, npc.id .. " sur un emplacement")
				end
			end
		end
	end
end

local out = { ("%s : %d parts, %d bâtiments dont %d visitables, %d PNJ dont %d donneurs"):format(ZONE, parts, buildings, open, npcCount, givers) }
for key, count in quarters do
	table.insert(out, ("  %s : %d bâtiments, %d PNJ, %d points"):format(key, count.buildings, count.npcs, count.points))
end
table.insert(out, if #problems == 0 then "aucun défaut" else #problems .. " défauts :")
for _, problem in problems do
	table.insert(out, "  - " .. problem)
end
return table.concat(out, "\n")
