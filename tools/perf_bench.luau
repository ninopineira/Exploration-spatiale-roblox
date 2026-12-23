-- Banc de performance (case 13.13) : à coller dans execute_luau (Client), pendant un playtest en émulation Galaxy A06.
-- Met Studio en qualité graphique 1 (la plus basse), puis fait tourner la caméra 8 s autour de chaque zone de surface du lieu.
-- Par zone : images/s, 99e centile, plus grands nombres d'appels de dessin et de triangles (scène + ombres), parts, mémoire
-- graphique. À la fin, la qualité de Studio est rendue. Le processeur est celui du PC.
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local player = game:GetService("Players").LocalPlayer
local camera = workspace.CurrentCamera
local SECONDS, RADIUS, HEIGHT = 8, 120, 35

local rendering = settings().Rendering
local quality = rendering.QualityLevel
rendering.QualityLevel = Enum.QualityLevel.Level01

local zones = {}
for _, zone in workspace.Surfaces:GetChildren() do
	local parts, total = 0, Vector3.zero
	for _, object in zone:GetDescendants() do
		if object:IsA("BasePart") then
			parts += 1
			total += object.Position
		end
	end
	table.insert(zones, { name = zone.Name, parts = parts, center = Vector3.new((total / parts).X, 20003, 0) })
end
table.sort(zones, function(a, b)
	return a.center.X < b.center.X
end)

local lines = {}
for _, zone in zones do
	player.Character:PivotTo(CFrame.new(zone.center + Vector3.new(0, 8, 0)))
	local start = os.clock()
	local times, draws, triangles, shadowDraws, shadowTriangles = {}, 0, 0, 0, 0
	RunService:BindToRenderStep("PerfBench", Enum.RenderPriority.Last.Value + 10, function(dt)
		local elapsed = os.clock() - start
		local angle = elapsed / SECONDS * 2 * math.pi
		camera.CFrame = CFrame.lookAt(zone.center + Vector3.new(RADIUS * math.cos(angle), HEIGHT, RADIUS * math.sin(angle)), zone.center)
		if elapsed > 2 then -- chargement de la zone affichée exclu
			table.insert(times, dt)
			draws = math.max(draws, Stats.SceneDrawcallCount)
			triangles = math.max(triangles, Stats.SceneTriangleCount)
			shadowDraws = math.max(shadowDraws, Stats.ShadowsDrawcallCount)
			shadowTriangles = math.max(shadowTriangles, Stats.ShadowsTriangleCount)
		end
	end)
	task.wait(SECONDS + 2)
	RunService:UnbindFromRenderStep("PerfBench")
	table.sort(times)
	local sum = 0
	for _, dt in times do
		sum += dt
	end
	table.insert(lines, ("| %s | %d | %.1f | %.1f | %d + %d | %d + %d |"):format(zone.name, zone.parts, #times / sum,
		times[math.floor(#times * 0.99)] * 1000, draws, shadowDraws, triangles, shadowTriangles))
end

local memory = {}
for _, tag in { "GraphicsTexture", "GraphicsParts", "GraphicsMeshParts", "GraphicsParticles", "Gui", "PhysicsParts" } do
	table.insert(memory, ("%s %.0f Mo"):format(tag, Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag])))
end
rendering.QualityLevel = quality
return "| Zone | Parts | Images/s | 99e centile (ms) | Appels : scène + ombres | Triangles : scène + ombres |\n"
	.. table.concat(lines, "\n") .. "\n" .. table.concat(memory, ", ")
