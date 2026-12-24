-- PNJ de style Roblox (case 14.22) : corps R6 classique, Shirt et Pants dessinés par rôle, un ou deux accessoires du catalogue Roblox.
-- À coller dans execute_luau (Edit). Crée les corps dans ServerStorage.Assets.<FOLDER>. ONLY : ids à refaire (vide : tous).
-- Chaque passage envoie de nouvelles images : remplir ONLY pour retoucher un seul PNJ.
local FOLDER, ONLY = "NpcBodies", {}
local AssetService, Players = game:GetService("AssetService"), game:GetService("Players")
local W, H = 585, 559
local function c(r, g, b) return { r, g, b } end
local WHITE, BLACK, NAVY, GOLD, YELLOW, SILVER = c(236, 236, 232), c(34, 34, 38), c(30, 42, 84), c(214, 172, 60), c(240, 214, 40), c(200, 204, 206)

-- Toile au format des vêtements classiques ; chaque aplat reçoit une ombre légère vers le bas et sur les bords.
local function canvas()
	local pixels = buffer.create(W * H * 4)
	local self = {}
	function self.rect(x, y, w, h, color, flat)
		for j = math.max(0, y), math.min(H, y + h) - 1 do
			for i = math.max(0, x), math.min(W, x + w) - 1 do
				local shade = 1
				if not flat then
					shade = 1.04 - 0.14 * (j - y) / h
					if i - x < 3 or x + w - 1 - i < 3 then shade -= 0.08 end
				end
				local at = (j * W + i) * 4
				for k = 1, 3 do buffer.writeu8(pixels, at + k - 1, math.clamp(color[k] * shade, 0, 255)) end
				buffer.writeu8(pixels, at + 3, 255)
			end
		end
	end
	function self.publish(name)
		local image = AssetService:CreateEditableImage({ Size = Vector2.new(W, H) })
		image:WritePixelsBuffer(Vector2.zero, image.Size, pixels)
		local content = AssetService:CreatePlatformContentAsync(image, Enum.AssetType.Image, { Name = name })
		image:Destroy()
		return content.Uri
	end
	return self
end
-- Faces du torse : avant (231,74), dos (427,74), droite (165,74), gauche (361,74). Membres : 4 faces de 64 × 128 à y = 355.
local function torso(k, color)
	k.rect(231, 8, 128, 64, color, true) k.rect(231, 204, 128, 64, color, true)
	k.rect(231, 74, 128, 128, color) k.rect(427, 74, 128, 128, color) k.rect(165, 74, 64, 128, color) k.rect(361, 74, 64, 128, color)
end
local function limbs(k, color, from, to, cap)
	for _, x in { 19, 85, 151, 217, 308, 374, 440, 506 } do k.rect(x, 355 + from, 64, to - from, color) end
	if from == 0 then k.rect(217, 289, 64, 64, color, true) k.rect(308, 289, 64, 64, color, true) end
	if cap then k.rect(217, 485, 64, 64, cap, true) k.rect(308, 485, 64, 64, cap, true) end
end
local function around(k, y, h, color) for _, x in { 165, 231, 361, 427 } do k.rect(x, 74 + y, if x == 165 or x == 361 then 64 else 128, h, color, true) end end
local function collar(k, inner, edge) -- encolure en V
	for j = 0, 39 do local half = math.floor((40 - j) * 0.55) k.rect(295 - half, 74 + j, half * 2, 1, inner, true)
		k.rect(295 - half - 6, 74 + j, 6, 1, edge, true) k.rect(295 + half, 74 + j, 6, 1, edge, true) end
end
local function buttons(k, color, x, from) for j = from, 112, 20 do k.rect(x - 2, 74 + j, 5, 5, color, true) end end
local function pocket(k, x, y, w, h, color) k.rect(x, y, w, h, color) k.rect(x, y, w, 3, c(color[1] * 0.7, color[2] * 0.7, color[3] * 0.7), true) end

local SHIRTS = {
	dubois = function(k) torso(k, NAVY) limbs(k, NAVY, 0, 106) limbs(k, GOLD, 92, 96) limbs(k, GOLD, 100, 104) collar(k, WHITE, c(20, 28, 60)) k.rect(292, 80, 6, 34, BLACK, true)
		buttons(k, GOLD, 280, 48) buttons(k, GOLD, 311, 48) k.rect(231, 40, 26, 32, GOLD, true) k.rect(333, 40, 26, 32, GOLD, true) end,
	guard = function(k) torso(k, YELLOW) limbs(k, c(44, 50, 66), 0, 106) collar(k, c(44, 50, 66), c(210, 184, 30)) around(k, 62, 14, SILVER) around(k, 96, 14, SILVER)
		for _, x in { 245, 333, 441, 529 } do k.rect(x, 74, 12, 62, SILVER, true) end k.rect(294, 112, 2, 90, c(150, 130, 20), true) end,
	mechanic = function(k) local o = c(214, 106, 34) torso(k, o) limbs(k, o, 0, 106) limbs(k, SILVER, 54, 62) collar(k, c(70, 74, 82), c(180, 84, 24)) k.rect(294, 112, 3, 90, c(120, 56, 16), true)
		pocket(k, 243, 116, 32, 30, c(200, 96, 30)) pocket(k, 315, 116, 32, 30, c(200, 96, 30)) around(k, 116, 12, c(60, 44, 32)) k.rect(286, 188, 18, 16, SILVER, true) end,
	controller = function(k) torso(k, WHITE) limbs(k, WHITE, 0, 60) collar(k, c(210, 214, 220), c(214, 216, 216)) k.rect(291, 96, 8, 70, NAVY, true) k.rect(231, 40, 26, 32, NAVY, true) k.rect(333, 40, 26, 32, NAVY, true)
		pocket(k, 316, 114, 28, 26, c(224, 226, 226)) k.rect(243, 120, 24, 8, GOLD, true) end,
	teacher = function(k) local g = c(96, 108, 58) torso(k, g) limbs(k, WHITE, 0, 106) collar(k, WHITE, c(76, 86, 44)) k.rect(290, 78, 10, 36, c(140, 44, 40), true) buttons(k, c(60, 66, 36), 295, 56) around(k, 118, 10, c(80, 90, 46)) end,
	researcher = function(k) torso(k, WHITE) limbs(k, WHITE, 0, 106) k.rect(277, 74, 36, 128, c(96, 140, 190)) k.rect(271, 74, 6, 128, c(206, 208, 210), true) k.rect(313, 74, 6, 128, c(206, 208, 210), true)
		pocket(k, 238, 150, 28, 34, c(222, 224, 226)) pocket(k, 324, 150, 28, 34, c(222, 224, 226)) pocket(k, 326, 106, 24, 24, c(222, 224, 226)) k.rect(332, 98, 4, 14, c(40, 80, 170), true) end,
	cook = function(k) torso(k, WHITE) limbs(k, WHITE, 0, 106) limbs(k, c(190, 40, 40), 98, 106) k.rect(271, 74, 48, 14, c(190, 40, 40), true) buttons(k, BLACK, 278, 24) buttons(k, BLACK, 311, 24) k.rect(231, 172, 128, 30, c(52, 54, 60)) around(k, 96, 6, c(52, 54, 60)) end,
	merchant = function(k) local m = c(206, 156, 48) torso(k, m) limbs(k, m, 0, 106) limbs(k, c(128, 40, 52), 96, 106) k.rect(231, 74, 36, 128, c(128, 40, 52)) k.rect(323, 74, 36, 128, c(128, 40, 52)) k.rect(427, 74, 128, 128, c(128, 40, 52))
		k.rect(165, 74, 64, 128, c(128, 40, 52)) k.rect(361, 74, 64, 128, c(128, 40, 52)) around(k, 100, 10, c(90, 60, 36)) end,
	boatman = function(k) local s = c(226, 220, 204) torso(k, s) limbs(k, s, 0, 106) for j = 14, 118, 22 do around(k, j, 9, c(44, 60, 104)) end for j = 14, 92, 22 do limbs(k, c(44, 60, 104), j, j + 9) end
		k.rect(251, 74, 14, 60, YELLOW, true) k.rect(325, 74, 14, 60, YELLOW, true) k.rect(251, 134, 88, 68, c(232, 190, 36)) k.rect(165, 170, 64, 32, c(232, 190, 36)) k.rect(361, 170, 64, 32, c(232, 190, 36)) k.rect(427, 160, 128, 42, c(232, 190, 36)) end,
	oceanographer = function(k) local t = c(28, 118, 116) torso(k, t) limbs(k, t, 0, 106) limbs(k, c(20, 88, 90), 96, 106) collar(k, c(18, 78, 80), c(20, 88, 90)) k.rect(293, 112, 5, 90, SILVER, true) around(k, 58, 8, c(236, 130, 40)) pocket(k, 242, 154, 34, 32, c(24, 104, 104)) pocket(k, 314, 154, 34, 32, c(24, 104, 104)) end,
	horticulturist = function(k) local a, b = c(188, 70, 58), c(228, 214, 196) torso(k, a) limbs(k, a, 0, 74) for i = 0, 7 do for _, x in { 231, 427 } do k.rect(x + i * 16, 74, 5, 128, b, true) end end for j = 6, 118, 16 do around(k, j, 4, b) end
		k.rect(255, 104, 80, 98, c(78, 112, 62)) k.rect(255, 74, 10, 32, c(78, 112, 62), true) k.rect(325, 74, 10, 32, c(78, 112, 62), true) pocket(k, 273, 146, 44, 34, c(68, 100, 54)) end,
	meteo = function(k) local s = c(92, 172, 224) torso(k, s) limbs(k, s, 0, 106) limbs(k, WHITE, 40, 48) collar(k, WHITE, c(64, 138, 190)) k.rect(294, 112, 3, 90, WHITE, true) around(k, 46, 8, WHITE) k.rect(318, 90, 24, 18, YELLOW, true) end,
	museum = function(k) local g = c(48, 84, 56) torso(k, g) limbs(k, g, 0, 106) limbs(k, WHITE, 102, 108) collar(k, WHITE, c(36, 64, 42)) buttons(k, GOLD, 295, 56) pocket(k, 242, 154, 32, 28, c(42, 74, 50)) pocket(k, 316, 154, 32, 28, c(42, 74, 50)) k.rect(320, 104, 26, 10, GOLD, true) end,
	storekeeper = function(k) local g = c(132, 138, 146) torso(k, g) limbs(k, g, 0, 74) limbs(k, c(108, 114, 122), 66, 74) collar(k, c(60, 64, 72), c(108, 114, 122)) buttons(k, c(70, 74, 82), 295, 48) pocket(k, 243, 112, 32, 28, c(120, 126, 134)) pocket(k, 315, 112, 32, 28, c(120, 126, 134)) around(k, 116, 12, c(96, 64, 38)) k.rect(286, 188, 18, 16, SILVER, true) end,
	postman = function(k) local b = c(40, 88, 168) torso(k, b) limbs(k, b, 0, 106) limbs(k, YELLOW, 60, 70) collar(k, WHITE, c(30, 68, 134)) around(k, 54, 12, YELLOW) k.rect(294, 112, 3, 90, c(24, 54, 108), true)
		for j = 0, 127 do k.rect(231 + math.floor(j * 0.9), 74 + j, 12, 1, c(104, 70, 42), true) end end,
}
local function pants(leg, shoe, waist, extra) return function(k) torso(k, leg) limbs(k, leg, 0, 112) limbs(k, shoe, 104, 128, shoe) around(k, 110, 18, waist or leg) if extra then extra(k) end end end
local PANTS = {
	navy = pants(c(34, 44, 78), BLACK), black = pants(c(44, 46, 52), BLACK), orange = pants(c(214, 106, 34), c(66, 50, 40), nil, function(k) limbs(k, SILVER, 72, 80) end),
	beige = pants(c(186, 164, 126), c(96, 62, 40)), check = pants(c(96, 100, 110), BLACK), wader = pants(c(232, 190, 36), c(44, 48, 52), nil, function(k) limbs(k, c(44, 48, 52), 78, 128, BLACK) end),
	khaki = pants(c(92, 104, 78), c(78, 60, 44)), grey = pants(c(92, 96, 104), c(84, 58, 42)), jeans = pants(c(58, 80, 116), c(150, 108, 64)),
}
local L, M, D, X = Color3.fromRGB(244, 206, 172), Color3.fromRGB(214, 162, 118), Color3.fromRGB(146, 98, 66), Color3.fromRGB(98, 64, 46)
-- { pantalon, peau, accessoires { champ de HumanoidDescription = identifiant, créateur Roblox } }. Les cheveux récents (72…, 92…) ne
-- tiennent pas sur un corps R6 : prendre des accessoires classiques.
local PEOPLE = {
	dubois = { "navy", L, { Hat = 1098283 } }, guard = { "black", X, { Hat = 48474313 } }, mechanic = { "orange", L, { Hair = 81688919 } },
	controller = { "navy", M, { Hat = 54578891, Hair = 376527350 } }, teacher = { "beige", L, { Face = 11884330, Hair = 62241601 } },
	researcher = { "black", L, { Hair = 77800073 } }, cook = { "check", X, { Hat = 12314404 } }, merchant = { "black", D, { Hair = 48395623 } },
	boatman = { "wader", L, { Hat = 81708856, Face = 158066137 } }, oceanographer = { "khaki", D, { Hair = 12270248 } },
	horticulturist = { "jeans", M, { Hat = 207158880 } }, meteo = { "grey", X, { Hair = 80922251 } }, museum = { "grey", L, { Hat = 9471278, Neck = 57781259 } },
	storekeeper = { "jeans", M, { Hat = 1080951 } }, postman = { "navy", L, { Hair = 376526888 } },
}
local assets = game:GetService("ServerStorage").Assets
local folder = assets:FindFirstChild(FOLDER) or Instance.new("Folder")
folder.Name, folder.Parent = FOLDER, assets
local pantsIds, log = {}, {}
for id, person in PEOPLE do
	if #ONLY > 0 and not table.find(ONLY, id) then continue end
	local ok, problem = pcall(function()
		local top = canvas() SHIRTS[id](top)
		if not pantsIds[person[1]] then local bottom = canvas() PANTS[person[1]](bottom) pantsIds[person[1]] = bottom.publish("npc_pants_" .. person[1]) end
		local description = Instance.new("HumanoidDescription")
		for _, key in { "HeadColor", "TorsoColor", "LeftArmColor", "RightArmColor", "LeftLegColor", "RightLegColor" } do description[key] = person[2] end
		for field, asset in person[3] do description[field .. "Accessory"] = tostring(asset) end
		local model = Players:CreateHumanoidModelFromDescriptionAsync(description, Enum.HumanoidRigType.R6)
		-- Accessoires : placés d'après leur soudure, puis tout est ancré, sans articulation ni script.
		for _, accessory in model:GetChildren() do
			local handle = accessory:IsA("Accessory") and accessory:FindFirstChild("Handle")
			local weld = handle and handle:FindFirstChildWhichIsA("Weld")
			if weld then
				local first = weld.Part0 == handle
				local base = if first then weld.Part1 else weld.Part0
				handle.CFrame = base.CFrame * (if first then weld.C1 * weld.C0:Inverse() else weld.C0 * weld.C1:Inverse())
			end
		end
		for _, object in model:GetDescendants() do
			if object:IsA("LuaSourceContainer") or object:IsA("Sound") or object:IsA("Animator") or object:IsA("JointInstance")
				or object:IsA("HumanoidDescription") or object.Name == "Status" or object.Name == "roblox" then object:Destroy()
			elseif object:IsA("BasePart") then object.Anchored, object.CanCollide, object.CanTouch, object.CanQuery = true, false, false, false end
		end
		model.HumanoidRootPart:Destroy()
		local shirt, trousers = Instance.new("Shirt"), Instance.new("Pants")
		shirt.ShirtTemplate, trousers.PantsTemplate = top.publish("npc_shirt_" .. id), pantsIds[person[1]]
		shirt.Parent, trousers.Parent = model, model
		local humanoid = model:FindFirstChildOfClass("Humanoid")
		humanoid.DisplayDistanceType, humanoid.HealthDisplayType = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.EvaluateStateMachine, humanoid.RequiresNeck, humanoid.BreakJointsOnDeath = false, false, false
		model.PrimaryPart = model.Torso
		model.Name = "earth_" .. id
		local previous = folder:FindFirstChild(model.Name) if previous then previous:Destroy() end
		model.Parent = folder
		local parts = 0 for _, object in model:GetDescendants() do parts += object:IsA("BasePart") and 1 or 0 end
		table.insert(log, ("%s %d parts %s"):format(id, parts, tostring(model:GetExtentsSize())))
	end)
	if not ok then table.insert(log, id .. " ERR " .. tostring(problem)) end
	task.wait(0.5)
end
return table.concat(log, "\n")
