-- Modèle de progression (case 11.1). Déterministe, sans écriture dans le place. Lancer par execute_luau (Edit).
local A = {
	overrides = {}, -- ex. ["Quests.deliver_mars.reward.credits"] = 150, ["Ships.odyssey.price"] = 12000
	purchases = {}, -- clés de Config/Monetization (produits ou passes), accordées une fois au départ
	walkSpeed = 16, giverWalk = 16, boardSeconds = 1.5, takeOffSeconds = 2.5, landSeconds = 2.5, -- giverWalk mesuré (11.2)
	boostShare = 0.5, boostMinCredits = 200, fuelReserve = 0.1, routeFactor = 1.03, turnSeconds = 2,
	approachSeconds = 4, navSeconds = 6, dialogNew = 15, dialogRepeat = 5, searchSeconds = 3,
	shopSeconds = 15, introSeconds = 120, jumpSeconds = 25, errorFactor = 1.2, flightFactor = 1.05,
	repairOpen = 4, failureWait = 0.5, -- part du délai de panne imposée passée à attendre (sinon le joueur vole déjà)
	wireSeconds = 1.8, timingPeriods = 0.8,
	maxReps = 3, -- le joueur varie : au-delà, il prend la meilleure autre quête ; s'il n'en reste aucune, il répète (visible au tableau)
	uniqueRatio = 0.5, -- manque de crédits : une unique passe avant la répétable si son taux atteint cette part
	plan = { -- améliorations exigées avant d'acheter le réservoir n (vitesse d'abord)
		starter = { {speed=1}, {speed=2}, {speed=2,hull=1}, {speed=3,reliability=1}, {speed=3,reliability=1} },
		odyssey = { {}, {speed=1}, {speed=2}, {speed=2,reliability=1}, {speed=3,reliability=1} },
	},
	story = {
		Solar = { "visit_moon","story_mars","story_belt","story_jupiter","story_saturn","story_uranus","story_neptune" },
		Zelvaris = { "zel_story_1","zel_story_2","zel_story_3","zel_story_4","zel_story_5" },
	},
	measured = { 12.1, 11.8, 66.9, 87.8, 133.9 }, -- secondes, pilote automate en playtest (11.2)
	loops = { -- boucles de la case 11.2 : quête, vaisseau, niveaux
		{ "moon_mail", "starter", {} }, { "repair_engine", "starter", {} },
		{ "jupiter_relay", "starter", { fuelTank = 2, speed = 2 } },
		{ "zel_story_2", "odyssey", { fuelTank = 1 } }, { "zel_volutaire_haul", "odyssey", { fuelTank = 4, speed = 2 } },
	},
}
local given = (...) or {} -- loadstring(source)({ overrides = …, purchases = …, quick = true }) : remplace les hypothèses ; quick : sans sensibilité ni boucles
for k, v in given do A[k] = v end
local function copy(t) if type(t) ~= "table" then return t end local c = {} for k, v in t do c[k] = copy(v) end return c end
local function child(t, seg)
	if t[seg] ~= nil then return seg elseif t[tonumber(seg)] ~= nil then return tonumber(seg) end
	for k, v in t do if type(v) == "table" and (v.id == seg or v.key == seg) then return k end end
	return seg
end
local function run(A, loop) -- loop : une entrée de A.loops (chronométrage) ; nil : parcours complet
	local C, planet, quest, system, warnings = {}, {}, {}, {}, {}
	for _, n in {"Planets","Ships","Economy","Upgrades","Failures","Flight","Systems","Quests","Npcs","Monetization"} do
		C[n] = copy(require(game.ReplicatedStorage.Shared.Config[n]:Clone()))
	end
	for path, value in A.overrides do
		local segs, t = string.split(path, "."), C
		for i = 1, #segs - 1 do t = t[child(t, segs[i])] end
		t[child(t, segs[#segs])] = value
	end
	for _, p in C.Planets do planet[p.id] = p end
	local npcZone = {}
	for _, n in C.Npcs do npcZone[n.id] = n.zone end
	for _, q in C.Quests do quest[q.id] = q; q.giver = npcZone[q.npc] end -- giver : zone du PNJ donneur
	for _, s in C.Systems do system[s.id] = s end
	local E, L = C.Economy, C.Flight.landing
	local function stats(S) -- mêmes formules que Shared/ShipStats, recopiées pour que les overrides s'appliquent
		local st = copy(C.Ships[S.ship])
		for id, lv in S.levels do if lv > 0 then local u = C.Upgrades[id]; st[u.stat] *= u.levels[lv].multiplier end end
		return st
	end
	local function range(S) local st = stats(S); return st.FuelCapacity / st.FuelPerStud end
	local function cost(S, id, lv) return math.ceil(C.Upgrades[id].levels[lv].cost * C.Ships[S.ship].upgradeCostMultiplier) end
	local function orbit(p) return p.position - p.position.Unit * (p.diameter / 2 + L.orbitAltitude) end
	local function path(a, b, R) -- distance de a à b en contournant la zone de chaleur de l'étoile (plan Y = 0)
		local ab = b - a
		local ra, rb, k = a.Magnitude, b.Magnitude, math.clamp(-(a:Dot(ab)) / ab:Dot(ab), 0, 1)
		if (a + ab * k).Magnitude >= R or ra <= R or rb <= R then return ab.Magnitude end
		local th = math.acos(math.clamp(a.Unit:Dot(b.Unit), -1, 1))
		return math.sqrt(ra^2 - R^2) + math.sqrt(rb^2 - R^2) + R * math.max(0, th - math.acos(R/ra) - math.acos(R/rb))
	end
	local function add(S, key, s) S.t += s; S.by[key] = (S.by[key] or 0) + s end
	local function useParts(S, n) S.credits -= math.max(0, n - S.parts) * E.PartCost; S.parts = math.max(0, S.parts - n) end
	local function repairSeconds(S, id)
		local r = C.Failures[id].repair
		local play = if r.minigame == "wires" then r.wireCount * A.wireSeconds else r.hits * r.period * A.timingPeriods
		return (A.repairOpen + math.max(r.minSeconds, play)) * A.errorFactor + stats(S).MaxSpeed / C.Flight.acceleration
	end
	local function fly(S, d) -- temps, carburant, pannes en espérance ; boost limité par le réservoir et le solde
		local st = stats(S)
		local usable = st.FuelCapacity * (1 - A.fuelReserve) / (d * st.FuelPerStud)
		if d * st.FuelPerStud > st.FuelCapacity then warnings[`trajet de {math.floor(d)} studs > réservoir ({S.ship})`] = true end
		local b = math.clamp((usable - 1) / (st.BoostFuelMultiplier - 1), 0, if S.credits >= A.boostMinCredits then A.boostShare else 0)
		local v = st.MaxSpeed
		local s = (A.turnSeconds + d*(1-b)/v + d*b/(v*st.BoostMultiplier) + v/C.Flight.acceleration + A.approachSeconds) * A.flightFactor
		add(S, "vol", s)
		local fuel = d * st.FuelPerStud * (1 + b * (st.BoostFuelMultiplier - 1)) * E.RefuelCostPerUnit
		S.credits -= fuel; S.fuel += fuel
		S.low = math.min(S.low, S.credits)
		if loop then return end -- chronométrage : pas de panne aléatoire
		for id, f in C.Failures do
			local n = f.chancePerMinute * st.FailureRateMultiplier * s / 60
			add(S, "pannes", n * repairSeconds(S, id))
			useParts(S, n * f.repair.parts)
		end
	end
	local function complete(S, q)
		S.active[q.id] = nil
		S.done[q.id] = (S.done[q.id] or 0) + 1
		S.reps[q.id] = (S.reps[q.id] or 0) + 1
		local c = math.floor(q.reward.credits * (if S.vip then C.Monetization.vipCreditMultiplier else 1))
		S.credits += c; S.gross += c; S.parts += q.reward.parts or 0
	end
	local function available(S, q)
		local p, r = planet[q.giver], range(S)
		if p.system ~= S.sys or S.active[q.id] or (S.done[q.id] and not q.repeatable) then return false end
		if q.prerequisite and not S.done[q.prerequisite] then return false end
		return r >= p.requiredRange and (not q.target or r >= planet[q.target].requiredRange)
	end
	local function station(S, nextDest, want) -- accepte les quêtes utiles (et `want`), ramasse les échantillons
		local talk, collects, home, wanted = 0, {}, system[S.sys].startPlanet, { [S.at] = true }
		if nextDest then wanted[nextDest] = true end
		for _, id in A.story[S.sys] do if not S.done[id] and quest[id].target then wanted[quest[id].target] = true end end
		for _, q in C.Quests do
			if q.giver == S.at and available(S, q) then
				local passing = if q.repeatable
					then q.target ~= nil and (S.reps[q.id] or 0) < A.maxReps and (q.target == nextDest or (q.target == home and S.at ~= home))
					else not q.target or wanted[q.target]
				if q.id == want or (passing and not loop) then
					S.active[q.id] = true
					talk += if S.done[q.id] then A.dialogRepeat else A.dialogNew
				end
			end
		end
		for _, q in C.Quests do
			if S.active[q.id] and q.type == "collect" and q.target == S.at then table.insert(collects, q) end
		end
		if talk == 0 and #collects == 0 then return end
		add(S, "sol", 2 * A.boardSeconds * A.errorFactor) -- descendre et remonter
		if talk > 0 then add(S, "dialogue", (2 * A.giverWalk / A.walkSpeed + talk) * A.errorFactor) end
		for _, q in collects do
			local d, last = 0, Vector3.zero -- mesuré : le ramassage se déclenche à 4 studs du point
			for i = 1, q.amount do local pt = C.Flight.quests.collectPoints[i]; d += (pt - last).Magnitude; last = pt end
			if loop then last = Vector3.zero end -- le chrono s'arrête au dernier échantillon
			add(S, "ramassage", ((d + last.Magnitude) / A.walkSpeed + q.amount * A.searchSeconds) * A.errorFactor)
			complete(S, q)
		end
	end
	local function takeOff(S) -- déclenche et répare les pannes imposées par les quêtes de réparation
		add(S, "décollage", (A.boardSeconds + A.takeOffSeconds + A.navSeconds) * A.errorFactor)
		for _, q in C.Quests do
			if S.active[q.id] and q.type == "repair" and planet[q.giver].system == S.sys then
				add(S, "réparation imposée", C.Flight.quests.failureDelay * A.failureWait + repairSeconds(S, q.failure))
				useParts(S, C.Failures[q.failure].repair.parts)
				complete(S, q)
			end
		end
	end
	local function land(S, to)
		add(S, "atterrissage", A.landSeconds * A.errorFactor)
		S.at = to
		for _, q in C.Quests do
			if S.active[q.id] and (q.type == "deliver" or q.type == "visit") and q.target == to then complete(S, q) end
		end
	end
	local function travel(S, to)
		if S.at == to then return end
		takeOff(S)
		local p = planet[to]
		local from = orbit(planet[S.at])
		local stop, back = L.approachDistance, (from - p.position).Unit
		for _, x in C.Planets do -- près d'un autre astre, on s'approche jusqu'à ce que la cible soit la plus proche (Landing.nearest)
			while x.system == S.sys and x.landable and x ~= p and stop > 10 and (p.position + back * (p.diameter/2 + stop) - x.position).Magnitude - x.diameter/2 < stop do stop -= 1 end
		end
		local d = path(from, p.position, system[S.sys].heat.radius * 1.1) - p.diameter/2 - stop
		fly(S, math.max(0, d) * A.routeFactor)
		land(S, to)
	end
	local function execute(S, q)
		if not S.active[q.id] then
			if S.at ~= q.giver then station(S, q.giver); travel(S, q.giver) end
			station(S, q.target, q.id)
		end
		if S.active[q.id] then
			if q.type == "repair" then takeOff(S); if not loop then fly(S, 100); land(S, S.at) end else travel(S, q.target) end
		end
		station(S, nil)
	end
	local S = { t = 0, credits = E.StartingCredits, parts = E.StartingParts, fuel = 0, gross = 0, spent = 0, losses = 0, low = math.huge,
		sys = "Solar", ship = "starter", at = "Earth", levels = {}, active = {}, done = {}, reps = {}, by = {} }
	if loop then
		local q = quest[loop[1]]
		S.ship, S.levels, S.at, S.sys, S.credits = loop[2], loop[3], q.giver, planet[q.giver].system, 100000
		if q.prerequisite then S.done[q.prerequisite] = 1 end
		execute(S, q)
		assert(S.done[q.id], "boucle impossible " .. q.id)
		return S
	end
	for _, key in A.purchases do
		for _, p in C.Monetization.products do
			if p.key == key then
				S.credits += p.effect.credits or ((p.effect.refuel or p.effect.tow) and p.equivalentCredits) or 0
				S.parts += p.effect.parts or 0
			end
		end
		if key == "vip" then S.vip = true end
	end
	local function money(S) -- joue la meilleure quête (crédits nets et pièces par seconde, trajet à vide compris)
		local best, varied = {}, false
		for _, q in C.Quests do
			varied = varied or (planet[q.giver].system == S.sys and (S.active[q.id] or available(S, q)) and (S.reps[q.id] or 0) < A.maxReps)
		end
		for _, q in C.Quests do
			if (not varied or (S.reps[q.id] or 0) < A.maxReps) and planet[q.giver].system == S.sys and (S.active[q.id] or available(S, q)) then
				local c = table.clone(S)
				for _, k in {"active","done","reps","by","levels"} do c[k] = table.clone(S[k]) end
				execute(c, q)
				local rate = (c.credits - S.credits + (c.parts - S.parts) * E.PartCost) / math.max(1, c.t - S.t)
				local kind = if q.repeatable then "r" else "u"
				if not best[kind] or rate > best[kind].rate then best[kind] = { q = q, rate = rate } end
			end
		end
		local pick = best.r
		if best.u and (not pick or best.u.rate >= A.uniqueRatio * pick.rate) then pick = best.u end
		assert(pick, "aucune quête disponible")
		if pick.rate <= 0 then S.losses += 1 end
		execute(S, pick.q)
	end
	local tiers, mark = {}, { t = 0, gross = 0, by = {} }
	local function closeTier(label)
		local top, n, detail = "-", 0, {}
		for id, c in S.reps do if c > n or (c == n and id < top) then top, n = id, c end end
		for k, v in S.by do
			local m = math.floor((v - (mark.by[k] or 0)) / 6 + 0.5) / 10
			if m > 0 then table.insert(detail, `{k} {m}`) end
		end
		table.sort(detail)
		local dt = S.t - mark.t
		table.insert(tiers, { label = label, dt = dt, t = S.t, rate = if dt > 0 then (S.gross - mark.gross)/dt*3600 else 0,
			spent = S.spent, credits = S.credits, top = top, n = n, detail = table.concat(detail, ", ") })
		mark, S.reps = { t = S.t, gross = S.gross, by = table.clone(S.by) }, {}
	end
	local function pay(amount) S.credits -= amount; S.spent += amount; add(S, "boutique", A.shopSeconds) end
	local function shop(label)
		while true do
			local n = (S.levels.fuelTank or 0) + 1
			if n > 5 then return end
			for _, id in { "speed", "hull", "reliability" } do
				while (S.levels[id] or 0) < (A.plan[S.ship][n][id] or 0) do
					local lv = (S.levels[id] or 0) + 1
					if S.credits < cost(S, id, lv) then return end
					pay(cost(S, id, lv)); S.levels[id] = lv
				end
			end
			if S.credits < cost(S, "fuelTank", n) then return end
			closeTier(`{label} {n - 1}`)
			pay(cost(S, "fuelTank", n)); S.levels.fuelTank = n
		end
	end
	local guard = 0
	local function tick() guard += 1; assert(guard < 600, `boucle sans fin ({S.ship}, {math.floor(S.credits)} cr)`) end
	local function story(label)
		while true do
			tick()
			local q
			for _, id in A.story[S.sys] do if not S.done[id] then q = quest[id]; break end end
			if not q then return end
			shop(label)
			local need = math.max(planet[q.giver].requiredRange, q.target and planet[q.target].requiredRange or 0)
			if range(S) >= need then execute(S, q) else money(S) end
		end
	end
	add(S, "intro", A.introSeconds)
	story("Pionnier")
	closeTier(`Pionnier {S.levels.fuelTank or 0}`)
	local neptune, ody = S.t, C.Ships.odyssey
	while S.credits < ody.price do tick(); money(S) end
	travel(S, ody.soldAt)
	pay(ody.price); pay(0) -- achat puis choix du vaisseau
	S.ship, S.levels, S.active = "odyssey", {}, {}
	takeOff(S)
	fly(S, (system.Solar.jumpPoint - orbit(planet.Earth)).Magnitude)
	add(S, "saut", A.jumpSeconds)
	S.sys, S.at = "Zelvaris", system.Zelvaris.startPlanet
	closeTier("Achat Odyssée et saut")
	story("Odyssée")
	closeTier(`Odyssée {S.levels.fuelTank or 0}`)
	return { tiers = tiers, neptune = neptune, rest = S.t - neptune, S = S, warnings = warnings }
end
local function hm(s) return string.format("%dh%02d", s // 3600, math.floor(s % 3600 / 60)) end
local r, out = run(A), { "palier | min | cumul | cr/h bruts | déblocages cumulés | solde fin | max répétitions | minutes par poste" }
for _, t in r.tiers do
	table.insert(out, string.format("%s | %.1f | %s | %d | %d | %d | %s x%d | %s", t.label, t.dt/60, hm(t.t), t.rate, t.spent, t.credits, t.top, t.n, t.detail))
end
table.insert(out, `Neptune {hm(r.neptune)} (cible 4h00, 3h24-4h36) ; ensuite {hm(r.rest)} (cible 3h00, 2h33-3h27) ; carburant {math.floor(r.S.fuel)} cr ; tours à perte {r.S.losses} ; solde le plus bas {math.floor(r.S.low)}`)
for w in r.warnings do table.insert(out, "ATTENTION " .. w) end
if given.quick then return table.concat(out, "\n"), r end
for _, v in { -- sensibilité
	{"boostShare",0},{"boostShare",0.2},{"boostShare",0.8},{"errorFactor",1},{"errorFactor",1.6},{"flightFactor",1.3},{"dialogNew",30},
	{"plan", {starter={{},{},{},{},{}}, odyssey={{},{},{},{},{}}}},
	{"plan", {starter={{speed=2},{speed=3},{speed=4},{speed=4,reliability=2},{speed=5,reliability=2}}, odyssey={{speed=1},{speed=2},{speed=3},{speed=4},{speed=4}}}},
	{"purchases",{"vip"}},{"purchases",{"credits_large"}},
} do
	local B = copy(A); B[v[1]] = v[2]
	local ok, res = pcall(run, B)
	local label = v[1] .. "=" .. (if type(v[2]) == "table" then game:GetService("HttpService"):JSONEncode(v[2]) else tostring(v[2]))
	table.insert(out, if ok then `{label} : Neptune {hm(res.neptune)}, ensuite {hm(res.rest)}` else `{label} : {res}`)
end
local bot = copy(A) -- pilote automate, constantes mécaniques mesurées en 11.2 : ni hésitation ni lecture
bot.boardSeconds, bot.takeOffSeconds, bot.landSeconds, bot.turnSeconds, bot.approachSeconds, bot.routeFactor = 0.05, 0.4, 0.5, 0.3, 2, 1
bot.repairOpen, bot.failureWait, bot.wireSeconds, bot.timingPeriods = 0, 1, 0, 0
bot.errorFactor, bot.flightFactor, bot.navSeconds, bot.dialogNew, bot.dialogRepeat, bot.searchSeconds = 1, 1, 0, 0.01, 0.01, 0
for i, loop in A.loops do
	for _, v in { {"joueur", A}, {"automate", bot} } do
		local S, parts = run(v[2], loop), {}
		for k, s in S.by do table.insert(parts, `{k} {math.floor(s + 0.5)}`) end
		table.sort(parts)
		local real = A.measured[i]
		table.insert(out, `boucle {i} {loop[1]} ({v[1]}) : {math.floor(S.t * 10) / 10} s = {table.concat(parts, " + ")}` .. (if v[1] == "automate" then ` | mesuré {real} s, écart {math.floor((S.t / real - 1) * 1000 + 0.5) / 10} %` else ""))
	end
end
return table.concat(out, "\n")
