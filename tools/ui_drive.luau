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
	for _, action in player.PlayerScripts:GetDescendants() do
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

return Drive
