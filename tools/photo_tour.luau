-- Tour de photos d'une zone (case 14.1), à coller dans execute_luau (Client) pendant un playtest, une fois par point de vue :
-- change VIEW (1 à 6, ou 0 pour rendre la caméra), puis prends la photo avec screen_capture (sans position de caméra).
-- Lit Config/Viewpoints. Masque les interfaces, fixe la qualité et tient la caméra immobile. Renvoie sa position exacte.
-- Taille des photos « avant/après » : 1366 × 768, qualité 21 (appareil simulé, voir docs/mesure-phase-14.md).
local ZONE, VIEW, QUALITY = "Earth", 1, 21

local RunService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer
local camera = workspace.CurrentCamera
local Viewpoints = require(game:GetService("ReplicatedStorage").Shared.Config.Viewpoints)

RunService:UnbindFromRenderStep("PhotoTour")
local show = VIEW == 0
for _, gui in player.PlayerGui:GetChildren() do
	if gui:IsA("ScreenGui") then
		if gui:GetAttribute("PhotoWas") == nil then
			gui:SetAttribute("PhotoWas", gui.Enabled)
		end
		gui.Enabled = show and gui:GetAttribute("PhotoWas")
		if show then
			gui:SetAttribute("PhotoWas", nil)
		end
	end
end
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All, show)
if show then
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70
	return "caméra rendue"
end

settings().Rendering.QualityLevel = Enum.QualityLevel[("Level%02d"):format(QUALITY)]
local view = Viewpoints[ZONE][VIEW]
local spot = workspace.Surfaces[ZONE]:FindFirstChild("ShipSpot", true).Position
camera.CameraType = Enum.CameraType.Scriptable
RunService:BindToRenderStep("PhotoTour", Enum.RenderPriority.Last.Value, function()
	camera.FieldOfView = view.fieldOfView
	camera.CFrame = CFrame.lookAt(spot + view.eye, spot + view.target)
end)
task.wait(3)
return ("%s | caméra %s | direction %s | champ %d | %s | qualité %d"):format(view.id, tostring(camera.CFrame.Position),
	tostring(camera.CFrame.LookVector), camera.FieldOfView, tostring(camera.ViewportSize), QUALITY)
