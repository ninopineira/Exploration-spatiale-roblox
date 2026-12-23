-- État de l'éclairage (case 14.1), à coller dans execute_luau (Client ou Edit) : propriétés et effets de Lighting, nuages et eau
-- de Terrain, une ligne chacun. Deux états identiques donnent le même texte.
local Lighting = game:GetService("Lighting")
local out = {}
for _, name in { "Ambient", "OutdoorAmbient", "ColorShift_Top", "ColorShift_Bottom", "Brightness", "ClockTime", "GeographicLatitude",
	"FogEnd", "FogStart", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "ExposureCompensation", "GlobalShadows", "ShadowSoftness" } do
	local value = (Lighting :: any)[name]
	table.insert(out, name .. "=" .. (if typeof(value) == "Color3" then value:ToHex() elseif type(value) == "number" then ("%.3f"):format(value) else tostring(value)))
end
local shown = {
	Sky = { "SkyboxUp", "SkyboxFt", "StarCount", "CelestialBodiesShown", "SunAngularSize" },
	Atmosphere = { "Density", "Offset", "Color", "Decay", "Glare", "Haze" },
	BloomEffect = { "Enabled", "Intensity", "Size", "Threshold" },
	SunRaysEffect = { "Enabled", "Intensity", "Spread" },
	ColorCorrectionEffect = { "Enabled", "Brightness", "Contrast", "Saturation", "TintColor" },
	DepthOfFieldEffect = { "Enabled" },
	Clouds = { "Enabled", "Cover", "Density", "Color" },
}
local effects = {}
for _, root in { Lighting, workspace.Terrain } do
	for _, item in root:GetChildren() do
		local values = {}
		for _, name in shown[item.ClassName] or {} do
			local value = (item :: any)[name]
			table.insert(values, name .. "=" .. (if type(value) == "number" then ("%.3f"):format(value) else tostring(value)))
		end
		table.insert(effects, ("%s %s : %s"):format(item.ClassName, item.Name, table.concat(values, " ")))
	end
end
table.sort(effects)
return table.concat(out, " ") .. "\n" .. table.concat(effects, "\n")
