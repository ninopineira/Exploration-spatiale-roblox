-- Contrôle des écrans affichés (case 13.1), côté client, pendant un playtest : cibles de moins de 44 px, éléments hors de la
-- zone sûre, chevauchements, textes trop petits. Un panneau ouvert est contrôlé seul : le HUD qu'il recouvre ne compte pas.
-- Emploi : le temps des essais, coller ce fichier dans un ModuleScript ReplicatedStorage.UiCheck (à retirer avant save_place),
-- puis, par execute_luau (Client) : return require(game.ReplicatedStorage.UiCheck).report("nom de l'écran")
-- `layout()` renvoie position et taille de tout ce qui est affiché, pour comparer deux versions sur ordinateur.
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local MIN_TARGET, MIN_TEXT, TOLERANCE = 44, 12, 1
local MODALS = { { "ShopUI", "Panel" }, { "QuestUI", "Panel" }, { "QuestUI", "JournalPanel" }, { "MapUI", "MapPanel" }, { "RepairUI", "Panel" } }
local IGNORED = { Fade = true, EdgeLeft = true, EdgeRight = true, EdgeTop = true, EdgeBottom = true, Background = true, LookZone = true }

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local UiCheck = {}

local function rectOf(object)
	local position, size = object.AbsolutePosition, object.AbsoluteSize
	return { left = position.X, top = position.Y, right = position.X + size.X, bottom = position.Y + size.Y }
end

local function intersect(a, b)
	return { left = math.max(a.left, b.left), top = math.max(a.top, b.top), right = math.min(a.right, b.right), bottom = math.min(a.bottom, b.bottom) }
end

local function isEmpty(rect): boolean
	return rect.right - rect.left <= TOLERANCE or rect.bottom - rect.top <= TOLERANCE
end

local function write(rect): string
	return ("%d,%d %dx%d"):format(math.round(rect.left), math.round(rect.top), math.round(rect.right - rect.left), math.round(rect.bottom - rect.top))
end

-- Zone sûre : sous la barre de Roblox et hors de l'encoche.
local function safeArea()
	local probe = Instance.new("ScreenGui")
	probe.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
	probe.Parent = playerGui
	task.wait()
	local rect = rectOf(probe)
	probe:Destroy()
	return rect
end

-- Partie visible d'un élément (nil : caché), et échelle cumulée de ses UIScale.
local function visibleRect(object)
	local rect, scale = rectOf(object), 1
	local current = object
	while current and not current:IsA("LayerCollector") do
		if current:IsA("GuiObject") then
			if not current.Visible then
				return nil
			end
			if current ~= object and current.ClipsDescendants then
				rect = intersect(rect, rectOf(current))
			end
			local uiScale = current:FindFirstChildOfClass("UIScale")
			scale *= if uiScale then uiScale.Scale else 1
		end
		current = current.Parent
	end
	if not current or not current:IsA("ScreenGui") or not current.Enabled or isEmpty(rect) then
		return nil
	end
	return rect, scale
end

local function pathOf(object): string
	local names, current = {}, object
	while current and current ~= playerGui do
		table.insert(names, 1, current.Name)
		current = current.Parent
	end
	return table.concat(names, ".")
end

local function openModal()
	for _, path in MODALS do
		local gui = playerGui:FindFirstChild(path[1])
		local panel = gui and gui.Enabled and gui:FindFirstChild(path[2])
		if panel and panel.Visible then
			return panel
		end
	end
	return nil
end

-- Éléments à contrôler : ceux du panneau ouvert, sinon tout ce qui est affiché. TouchGui est celui de Roblox.
local function collect()
	local modal = openModal()
	local clickables, blocks, texts = {}, {}, {}
	for _, gui in playerGui:GetChildren() do
		if not gui:IsA("ScreenGui") or not gui.Enabled or gui.Name == "JumpUI" then
			continue
		end
		for _, object in gui:GetDescendants() do
			if not object:IsA("GuiObject") or IGNORED[object.Name] or (modal and object ~= modal and not object:IsDescendantOf(modal)) then
				continue
			end
			local rect, scale = visibleRect(object)
			if not rect then
				continue
			end
			local item = { object = object, rect = rect, full = rectOf(object), path = pathOf(object), scale = scale }
			if object:IsA("GuiButton") or (gui.Name == "TouchGui" and object.Name:find("Thumbstick") and object.Name:find("Frame")) then
				-- Zone invisible du joystick de Roblox, plus grande que le joystick dessiné.
				item.activation = gui.Name == "TouchGui" and object.Name:find("^DynamicThumbstick") ~= nil
				table.insert(clickables, item)
			elseif gui.Name == "TouchGui" and object.Name == "ThumbstickStart" then
				table.insert(blocks, item) -- le joystick dessiné
			elseif gui.Name ~= "TouchGui" and object.BackgroundTransparency < 1 and object.Parent == gui then
				table.insert(blocks, item)
			end
			if gui.Name ~= "TouchGui" and (object:IsA("TextLabel") or object:IsA("TextButton")) and object.Text ~= "" then
				table.insert(texts, item)
			end
		end
	end
	return clickables, blocks, texts, modal
end

function UiCheck.report(name: string): string
	local safe = safeArea()
	local clickables, blocks, texts, modal = collect()
	local issues = {}
	local function add(...)
		table.insert(issues, "  - " .. string.format(...))
	end
	local function checkSafe(item)
		local rect = item.rect
		if rect.left < safe.left - TOLERANCE or rect.top < safe.top - TOLERANCE or rect.right > safe.right + TOLERANCE or rect.bottom > safe.bottom + TOLERANCE then
			add("hors zone sûre : %s (%s)", item.path, write(rect))
		end
	end
	for _, item in clickables do
		local width, height = item.full.right - item.full.left, item.full.bottom - item.full.top
		if not item.path:find("^TouchGui") then
			if width < MIN_TARGET - 0.5 or height < MIN_TARGET - 0.5 then
				add("cible trop petite : %s (%.0fx%.0f)", item.path, width, height)
			end
			checkSafe(item)
		end
	end
	for _, item in blocks do
		if not item.path:find("^TouchGui") then
			checkSafe(item)
		end
	end
	-- Chevauchements : entre cibles, et entre une cible ou un bloc et un bloc qui ne la contient pas.
	local items = table.clone(clickables)
	table.move(blocks, 1, #blocks, #items + 1, items)
	for index, first in items do
		for other = index + 1, #items do
			local second = items[other]
			if first.object:IsDescendantOf(second.object) or second.object:IsDescendantOf(first.object) then
				continue
			end
			-- Sous la zone du joystick, seul un bouton gênerait : un cadre ou un texte laisse passer le toucher.
			if (first.activation and not second.object:IsA("GuiButton")) or (second.activation and not first.object:IsA("GuiButton")) then
				continue
			end
			local common = intersect(first.rect, second.rect)
			if not isEmpty(common) then
				add("chevauchement : %s / %s (%s)", first.path, second.path, write(common))
			end
		end
	end
	local smallest, smallestPath = math.huge, "-"
	for _, item in texts do
		local size = item.object.TextSize * item.scale
		if size < smallest then
			smallest, smallestPath = size, item.path
		end
		if size < MIN_TEXT - 0.01 then
			add("texte trop petit : %s (%.1f px)", item.path, size)
		end
		-- Un texte d'une ligne à largeur automatique (NavMarker) n'est jamais coupé, quoi qu'en dise TextFits.
		local autoWidth = item.object.AutomaticSize == Enum.AutomaticSize.X and not item.object.TextWrapped
			and not item.object:FindFirstChildOfClass("UISizeConstraint")
		if not item.object.TextFits and not autoWidth and item.object.TextTruncate == Enum.TextTruncate.None then
			add("texte coupé : %s", item.path)
		end
	end
	local header = ("[ui_check] %s — %s, zone sûre %s, panneau %s, %d cibles, texte min %.1f (%s) : %d défaut(s)"):format(
		name, UserInputService.PreferredInput.Name, write(safe), if modal then pathOf(modal) else "aucun", #clickables, smallest, smallestPath, #issues)
	return header .. (if #issues > 0 then "\n" .. table.concat(issues, "\n") else "")
end

-- Cibles actives affichées, pour comparer au parcours à la manette.
function UiCheck.targets(): { GuiButton }
	local found = {}
	for _, item in (collect()) do
		if item.object:IsA("GuiButton") and item.object.Active then
			table.insert(found, item.object)
		end
	end
	return found
end

-- Position et taille de chaque élément affiché de nos écrans, une ligne par élément.
function UiCheck.layout(name: string): string
	local lines = { "## " .. name }
	for _, gui in playerGui:GetChildren() do
		if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= "TouchGui" and gui.Name ~= "Freecam" then
			for _, object in gui:GetDescendants() do
				if object:IsA("GuiObject") and visibleRect(object) then
					local text = if object:IsA("TextLabel") or object:IsA("TextButton") then (" %q"):format(object.Text) else ""
					table.insert(lines, ("%s %s%s"):format(pathOf(object), write(rectOf(object)), text))
				end
			end
		end
	end
	table.sort(lines, function(a, b)
		return (a:sub(1, 2) == "##") and b:sub(1, 2) ~= "##" or (b:sub(1, 2) ~= "##" and a < b)
	end)
	return table.concat(lines, "\n")
end

UiCheck.insetTop = function(): number
	return GuiService:GetGuiInset().Y
end

return UiCheck
