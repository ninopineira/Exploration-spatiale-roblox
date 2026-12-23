-- Pilote les écrans et les commandes pendant un playtest (case 13.1), côté client : ajoute à une action une liaison `Scriptable`
-- et y injecte une valeur. Sert de manette et de second doigt, que le MCP ne simule pas (docs/mesure-phase-13.md).
-- Emploi : à coller, le temps des essais, dans un ModuleScript ReplicatedStorage.UiDrive, à côté de UiCheck (tools/ui_check.luau),
-- à retirer avant save_place. Exemple : require(game.ReplicatedStorage.UiDrive).press("Map")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local UiCheck = require(script.Parent.UiCheck)
local Drive = { layouts = {} }

local function bindingOf(name)
	-- Les actions de Roblox (MoveAction…) sont sous StarterPlayer.PlayerModule, les nôtres sous PlayerScripts.
	local root = if name == "MoveAction" then game:GetService("StarterPlayer").PlayerModule else player.PlayerScripts
	for _, action in root:GetDescendants() do
		if action:IsA("InputAction") and action.Name == name and action.Parent.Enabled then
			local binding = action:FindFirstChild("TestFire")
			if not binding then
				binding = Instance.new("InputBinding")
				binding.Name = "TestFire"
				binding.Type = Enum.InputBindingType.Scriptable
				binding.Parent = action
			end
			return binding
		end
	end
	error("action inactive : " .. name)
end

function Drive.set(name, value)
	bindingOf(name):Fire(value)
end

function Drive.press(name, hold)
	local binding = bindingOf(name)
	binding:Fire(true)
	task.wait(hold or 0.1)
	binding:Fire(false)
	task.wait(0.5)
end

function Drive.find(path)
	local object = player.PlayerGui
	for name in path:gmatch("[^%.]+") do
		object = object:WaitForChild(name, 2)
	end
	return object
end

function Drive.select(path)
	GuiService.SelectedObject = Drive.find(path)
end

function Drive.sum(name, full)
	GuiService.SelectedObject = nil
	task.wait(0.1)
	table.insert(Drive.layouts, UiCheck.layout(name))
	local report = UiCheck.report(name)
	if full then
		return report
	end
	local counts, list = {}, {}
	for kind in report:gmatch("  %- ([^:]+) :") do
		counts[kind] = (counts[kind] or 0) + 1
	end
	for kind, count in counts do
		table.insert(list, kind .. "=" .. count)
	end
	table.sort(list)
	return report:match("^[^\n]*") .. "\n   " .. table.concat(list, ", ")
end

function Drive.perf(label, seconds)
	local times, sum = {}, 0
	local connection = RunService.RenderStepped:Connect(function(dt)
		table.insert(times, dt)
	end)
	task.wait(seconds)
	connection:Disconnect()
	table.sort(times)
	for _, dt in times do
		sum += dt
	end
	return ("[perf] %s : %.1f im/s, 99e centile %.1f ms, max %.1f ms (%d images)"):format(label, #times / sum, times[math.floor(#times * 0.99)] * 1000, times[#times] * 1000, #times)
end

-- Contextes actifs, d'après InputController.
function Drive.context()
	local list = {}
	for _, context in player.PlayerScripts.Inputs:GetChildren() do
		if context.Enabled then
			table.insert(list, context.Name)
		end
	end
	return table.concat(list, "+")
end

-- Enregistre toutes les 0,1 s contexte, vitesse et rotation du vaisseau du joueur, puis Drive.stopRecord() les renvoie.
function Drive.record()
	local lines, previous, clock, startedAt = {}, nil, 0, os.clock()
	Drive.recording = RunService.PostSimulation:Connect(function(dt)
		clock += dt
		if clock < 0.1 then
			return
		end
		local ship = nil
		for _, model in workspace.Ships:GetChildren() do
			if model:GetAttribute("OwnerUserId") == player.UserId then
				ship = model.PrimaryPart
			end
		end
		local angle = 0
		if ship and previous then
			local _, turned = previous:ToObjectSpace(ship.CFrame.Rotation):ToAxisAngle()
			angle = math.deg(turned) / clock
		end
		previous = ship and ship.CFrame.Rotation
		local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		table.insert(lines, ("%.1f %s v=%.0f rot=%.0f°/s marche=%s"):format(os.clock() - startedAt, Drive.context(),
			if ship then ship.AssemblyLinearVelocity.Magnitude else -1, angle, humanoid and humanoid.WalkSpeed or "?"))
		clock = 0
	end)
	Drive.lines = lines
end

function Drive.stopRecord(every)
	Drive.recording:Disconnect()
	local kept = {}
	for index = 1, #Drive.lines, every or 1 do
		table.insert(kept, Drive.lines[index])
	end
	return table.concat(kept, "\n")
end

function Drive.ship()
	for _, model in workspace.Ships:GetChildren() do
		if model:GetAttribute("OwnerUserId") == player.UserId then
			return model
		end
	end
	return nil
end

-- Texte de l'invite de vol, ou "" si elle est masquée.
function Drive.prompt()
	local prompt = player.PlayerGui.FlightHUD:FindFirstChild("Prompt", true)
	return if prompt.Visible then prompt.Text else ""
end

-- Vole vers `target` par les seules actions injectées, jusqu'à ce que l'invite contienne `untilPrompt` : `look` (pixels/s)
-- ou `lookStick` oriente, `moveStick` pousse, `boost` accélère quand on est loin. Renvoie le résumé du trajet.
function Drive.flyTo(target, untilPrompt, look, timeout)
	local part, startedAt = Drive.ship().PrimaryPart, os.clock()
	local origin, top = part.Position, 0
	local scale = if look == "look" then 480 else 1 -- 480 px/s = 120°/s
	Drive.set("moveStick", Vector2.new(0, 1))
	while os.clock() - startedAt < (timeout or 180) and not Drive.prompt():find(untilPrompt, 1, true) do
		local offset = target - part.Position
		local direction = part.CFrame:VectorToObjectSpace(offset.Unit)
		local error = Vector2.new(math.atan2(direction.X, -direction.Z), math.asin(math.clamp(direction.Y, -1, 1)))
		local stick = if error.Magnitude < 0.01 then Vector2.zero else error.Unit * math.clamp(error.Magnitude, 0.12, 1)
		if look == "look" then
			stick = Vector2.new(stick.X, -stick.Y)
		end
		Drive.set(look, stick * scale)
		Drive.set("boost", offset.Magnitude > 600 and error.Magnitude < 0.2)
		top = math.max(top, part.AssemblyLinearVelocity.Magnitude)
		task.wait()
	end
	Drive.set(look, Vector2.zero)
	Drive.set("boost", false)
	Drive.set("moveStick", Vector2.zero)
	return ("%.0f s, %.0f studs, %.0f studs/s au plus, invite « %s »"):format(os.clock() - startedAt, (part.Position - origin).Magnitude, top, Drive.prompt())
end

-- Case 13.11 : boutons du panneau de réparation (coordonnées de l'outil souris, décalage `dx`), mini-jeu « timing » gagné par
-- l'action au bon moment, installation ouverte par son invite.
function Drive.repairButtons(dx)
	local out = {}
	for _, button in player.PlayerGui.RepairUI.Panel:GetDescendants() do
		if button:IsA("GuiButton") then
			local center = button.AbsolutePosition + button.AbsoluteSize / 2
			table.insert(out, ("%s « %s » %d,%d %dx%d"):format(button:GetFullName():match("Panel%.(.*)"), button.Text, center.X + (dx or 0), center.Y, button.AbsoluteSize.X, button.AbsoluteSize.Y))
		end
	end
	return table.concat(out, "\n")
end

function Drive.timing()
	local panel = player.PlayerGui.RepairUI.Panel
	local game_ = panel.Body.Game
	while game_.Parent and game_.Hit.Active do
		if math.abs(game_.Bar.Cursor.Position.X.Scale - game_.Bar.Zone.Position.X.Scale) < 0.04 then
			Drive.set("repairHit", true)
			task.wait(0.05)
			Drive.set("repairHit", false)
			task.wait(0.1)
		end
		task.wait()
	end
	task.wait(1.5)
	return panel.Message.Text
end

function Drive.fixAt(position)
	player.Character:PivotTo(CFrame.new(position))
	task.wait(1.8)
	local prompt = workspace.Terrain.TalkAnchor.ProximityPrompt
	local text = prompt.ObjectText .. "/" .. prompt.ActionText .. "/" .. tostring(prompt.Enabled)
	if prompt.Enabled then
		prompt:InputHoldBegin()
		task.wait(0.1)
		prompt:InputHoldEnd()
		task.wait(1.2)
	end
	return text .. " -> " .. Drive.context() .. " « " .. player.PlayerGui.RepairUI.Panel.Title.Text .. " »"
end

function Drive.boardShip()
	player.Character:PivotTo(Drive.ship():GetPivot() * CFrame.new(-14, 1.25, -2))
	task.wait(1.5)
	Drive.press("board")
	task.wait(1.5)
	return Drive.context()
end

-- Case 13.13 : Terre -> Lune au boost en qualité graphique 1, au tactile. Images/s, appels de dessin et triangles par phase.
function Drive.flightBench()
	local Stats = game:GetService("Stats")
	local rendering = settings().Rendering
	local quality = rendering.QualityLevel
	local out, current = {}, nil
	local connection = RunService.RenderStepped:Connect(function(dt)
		if current then
			table.insert(current.times, dt)
			current.draws = math.max(current.draws, Stats.SceneDrawcallCount)
			current.triangles = math.max(current.triangles, Stats.SceneTriangleCount)
		end
	end)
	local function phase(label, run)
		current = { times = {}, draws = 0, triangles = 0 }
		local text = run()
		local done, sum = current, 0
		current = nil
		table.sort(done.times)
		for _, dt in done.times do
			sum += dt
		end
		table.insert(out, ("| %s | %.1f | %.1f | %d | %d | %s"):format(label, #done.times / sum, done.times[math.max(1, math.floor(#done.times * 0.99))] * 1000, done.draws, done.triangles, text or ""))
	end
	Drive.boardShip()
	rendering.QualityLevel = Enum.QualityLevel.Level01
	phase("Décollage", function()
		Drive.press("interact")
		task.wait(4)
	end)
	phase("Vol au boost, en panne", function()
		return Drive.flyTo(Vector3.new(4950, 0, 120), "Lune", "look", 150)
	end)
	local effects = {}
	for _, effect in Drive.ship():GetDescendants() do
		if effect:IsA("ParticleEmitter") then
			table.insert(effects, ("%s %.0f/s%s"):format(effect.Name, effect.Rate, effect.Enabled and " actif" or ""))
		elseif effect:IsA("Trail") then
			table.insert(effects, ("%s %.2f s"):format(effect.Name, effect.Lifetime))
		end
	end
	phase("Atterrissage", function()
		Drive.press("interact")
		task.wait(5)
	end)
	connection:Disconnect()
	rendering.QualityLevel = quality
	for _, tag in { "GraphicsTexture", "GraphicsParts", "GraphicsMeshParts", "GraphicsParticles", "Gui", "PhysicsParts" } do
		table.insert(effects, ("%s %.0f Mo"):format(tag, Stats:GetMemoryUsageMbForTag(Enum.DeveloperMemoryTag[tag])))
	end
	return table.concat(out, "\n") .. "\n" .. table.concat(effects, ", ")
end

-- Case 13.14 : marche réelle vers `target` en poussant l'action de déplacement de Roblox (saut si le personnage est coincé).
function Drive.walkTo(target, reach, timeout)
	local character = player.Character
	local root, humanoid = character.HumanoidRootPart, character.Humanoid
	local start, origin = os.clock(), root.Position
	local last, lastAt, side = root.Position, os.clock(), 0
	local function flat(v)
		return Vector3.new(v.X, 0, v.Z)
	end
	while flat(target - root.Position).Magnitude > (reach or 5) and os.clock() - start < (timeout or 40) do
		if os.clock() - lastAt > 1 then
			if (root.Position - last).Magnitude < 4 then
				humanoid.Jump = true
				side = if side == 0 then 1 else -side
			else
				side = 0
			end
			last, lastAt = root.Position, os.clock()
		end
		local direction = flat(target - root.Position).Unit
		direction = (direction + direction:Cross(Vector3.yAxis) * side * 1.5).Unit
		local look = flat(workspace.CurrentCamera.CFrame.LookVector).Unit
		local right = look:Cross(Vector3.yAxis)
		Drive.set("MoveAction", Vector2.new(direction:Dot(right), direction:Dot(look)))
		task.wait()
	end
	Drive.set("MoveAction", Vector2.zero)
	task.wait(0.6)
	return ("marche %.0f studs en %.0f s, reste %.1f"):format((root.Position - origin).Magnitude, os.clock() - start, flat(target - root.Position).Magnitude)
end

-- Journal de toutes les entrées reçues par le client, par type et touche.
function Drive.logInputs()
	Drive.inputs = {}
	game:GetService("UserInputService").InputBegan:Connect(function(input)
		local key = input.UserInputType.Name .. (if input.KeyCode ~= Enum.KeyCode.Unknown then " " .. input.KeyCode.Name else "")
		Drive.inputs[key] = (Drive.inputs[key] or 0) + 1
	end)
end

function Drive.inputLog()
	local list = {}
	for key, count in Drive.inputs do
		table.insert(list, key .. " x" .. count)
	end
	table.sort(list)
	return "entrées : " .. (if #list > 0 then table.concat(list, ", ") else "aucune")
end

return Drive
