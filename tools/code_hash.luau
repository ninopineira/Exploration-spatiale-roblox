-- Empreinte des 4 racines partagées et de ReplicatedFirst, hors packages (chemins, classes, sources, parts), à lancer par execute_luau en Edit dans chaque lieu.
-- Les deux lieux doivent donner les mêmes lignes avant tout test dans le second (case 10.3).
-- En Edit seulement : un script du jeu n'a pas le droit de lire Source.
local roots = {
	Shared = game.ReplicatedStorage:FindFirstChild("Shared"),
	Server = game.ServerScriptService:FindFirstChild("Server"),
	Client = game.StarterPlayer.StarterPlayerScripts:FindFirstChild("Client"),
	Assets = game.ServerStorage:FindFirstChild("Assets"),
	First = game.ReplicatedFirst,
}
local report = { ("place %d"):format(game.PlaceId) }
for _, name in { "Shared", "Server", "Client", "Assets", "First" } do
	local root = roots[name]
	local lines = {}
	for _, item in if root then root:GetDescendants() else {} do
		if not item:IsA("PackageLink") then
			local content = if item:IsA("LuaSourceContainer") then item.Source
				elseif item:IsA("BasePart") then ("%s %s"):format(tostring(item.Size), tostring(item.Color))
				else ""
			table.insert(lines, ("%s %s %s"):format(item:GetFullName(), item.ClassName, content))
		end
	end
	table.sort(lines)
	local text = table.concat(lines, "\n")
	local hash = 5381
	for index = 1, #text do
		hash = bit32.bxor((hash * 33) % 2 ^ 32, text:byte(index))
	end
	table.insert(report, if root then ("%s %08x (%d)"):format(name, hash, #text) else name .. " absent")
end
return table.concat(report, "\n")
