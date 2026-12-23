-- Banc de performance (cases 13.13 et 14.1) : à coller dans execute_luau (Client), pendant un playtest.
-- Pour chaque zone de ZONES (vide : toutes), fait tourner la caméra 8 s autour d'elle, puis, avec VIEWS, la tient SECONDS s sur chaque
-- point de vue de Config/Viewpoints. QUALITY : qualité graphique de Studio (1 la plus basse, 21 la plus haute), rendue à la fin.
-- PASSES passages : chaque valeur est la médiane, et « écart » la différence d'images/s entre passages. Colonnes : images/s, 99e
-- centile, plus grands nombres d'appels de dessin et de triangles (scène + ombres), parts. Le processeur est celui du PC.
-- Budget téléphone : appareil simulé Galaxy A06, QUALITY = 1. La fenêtre de Studio doit rester au premier plan.
local ZONES, QUALITY, PASSES, VIEWS = {}, 1, 1, false

local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local player = game:GetService("Players").LocalPlayer
local camera = workspace.CurrentCamera
local Viewpoints = require(game:GetService("ReplicatedStorage").Shared.Config.Viewpoints)
local SECONDS, RADIUS, HEIGHT = 8, 120, 35
local VIEW_SECONDS, WARMUP = 4, 2 -- chargement exclu de la mesure

local rendering = settings().Rendering
local quality = rendering.QualityLevel
rendering.QualityLevel = Enum.QualityLevel[("Level%02d"):format(QUALITY)]
local fieldOfView = camera.FieldOfView
camera.CameraType = Enum.CameraType.Scriptable

local zones = {}
for _, zone in workspace.Surfaces:GetChildren() do
	if #ZONES == 0 or table.find(ZONES, zone.Name) then
		local parts = 0
		for _, object in zone:GetDescendants() do
			parts += if object:IsA("BasePart") then 1 else 0
		end
		local spot = zone:FindFirstChild("ShipSpot", true).Position
		-- Centre de la zone : 40 studs à l'est du ShipSpot (Flight.zoneCenter).
		table.insert(zones, { name = zone.Name, parts = parts, spot = spot, center = Vector3.new(spot.X + 40, 20003, 0) })
	end
end
table.sort(zones, function(a, b)
	return a.center.X < b.center.X
end)

local function median(values)
	table.sort(values)
	return values[math.ceil(#values / 2)]
end

local function measure(seconds, place)
	local start = os.clock()
	local times, draws, triangles, shadowDraws, shadowTriangles = {}, 0, 0, 0, 0
	RunService:BindToRenderStep("PerfBench", Enum.RenderPriority.Last.Value + 10, function(dt)
		local elapsed = os.clock() - start
		place(elapsed)
		if elapsed > WARMUP then
			table.insert(times, dt)
			draws = math.max(draws, Stats.SceneDrawcallCount)
			triangles = math.max(triangles, Stats.SceneTriangleCount)
			shadowDraws = math.max(shadowDraws, Stats.ShadowsDrawcallCount)
			shadowTriangles = math.max(shadowTriangles, Stats.ShadowsTriangleCount)
		end
	end)
	task.wait(seconds + WARMUP)
	RunService:UnbindFromRenderStep("PerfBench")
	table.sort(times)
	local sum = 0
	for _, dt in times do
		sum += dt
	end
	return { fps = #times / sum, p99 = times[math.ceil(#times * 0.99)] * 1000, draws = draws, shadowDraws = shadowDraws,
		triangles = triangles, shadowTriangles = shadowTriangles }
end

local lines = {}
local function bench(label, parts, seconds, place)
	local runs = {}
	for _ = 1, PASSES do
		local run = measure(seconds, place)
		for key, value in run do
			runs[key] = runs[key] or {}
			table.insert(runs[key], value)
		end
	end
	local spread = (math.max(table.unpack(runs.fps)) - math.min(table.unpack(runs.fps))) / median(runs.fps) * 100
	table.insert(lines, ("| %s | %s | %.1f | %.1f %% | %.1f | %d + %d | %d + %d |"):format(label, parts, median(runs.fps), spread,
		median(runs.p99), median(runs.draws), median(runs.shadowDraws), median(runs.triangles), median(runs.shadowTriangles)))
end

for _, zone in zones do
	player.Character:PivotTo(CFrame.new(zone.center + Vector3.new(0, 8, 0)))
	camera.FieldOfView = 70
	bench(zone.name, zone.parts, SECONDS, function(elapsed)
		local angle = elapsed / SECONDS * 2 * math.pi
		camera.CFrame = CFrame.lookAt(zone.center + Vector3.new(RADIUS * math.cos(angle), HEIGHT, RADIUS * math.sin(angle)), zone.center)
	end)
	for _, view in if VIEWS then Viewpoints[zone.name] or {} else {} do
		bench("· " .. view.id, "", VIEW_SECONDS, function()
			camera.FieldOfView = view.fieldOfView
			camera.CFrame = CFrame.lookAt(zone.spot + view.eye, zone.spot + view.target)
		end)
	end
end

local memory = {}
for _, tag in { "GraphicsTexture", "GraphicsParts", "GraphicsMeshParts", "GraphicsParticles", "GraphicsTerrain", "TerrainVoxels", "Gui", "PhysicsParts" } do
	table.insert(memory, ("%s %.1f Mo"):format(tag, Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag])))
end
rendering.QualityLevel = quality
camera.FieldOfView = fieldOfView
camera.CameraType = Enum.CameraType.Custom
return ("Qualité %d, %s, %d passage(s)\n"):format(QUALITY, tostring(camera.ViewportSize), PASSES)
	.. "| Vue | Parts | Images/s (médiane) | Écart | 99e centile (ms) | Appels : scène + ombres | Triangles : scène + ombres |\n"
	.. table.concat(lines, "\n") .. "\n" .. table.concat(memory, ", ")
