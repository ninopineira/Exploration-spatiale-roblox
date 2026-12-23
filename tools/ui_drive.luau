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

return Drive
