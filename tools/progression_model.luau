-- Modèle de progression (cases 11.1 et 12.27). Déterministe, sans écriture dans le place. Lancer par execute_luau (Edit).
-- Deux joueurs types : `locals = "none"` ne fait aucune quête locale (à pied, dans la zone du donneur, ajoutées en phase 12),
-- `locals = "all"` fait toutes celles que son autonomie permet, palier par palier, quitte à faire un détour pour les zones restantes.
local A = {
	overrides = {}, -- ex. ["Quests.deliver_mars.reward.credits"] = 150, ["Ships.odyssey.price"] = 12000
	purchases = {}, -- clés de Config/Monetization (produits ou passes), accordées une fois au départ
	walkSpeed = 16, giverWalk = 16, boardSeconds = 1.5, takeOffSeconds = 2.5, landSeconds = 2.5, -- giverWalk mesuré (11.2)
	boostShare = 0.5, boostMinCredits = 200, fuelReserve = 0.1, routeFactor = 1.03, turnSeconds = 2,
	approachSeconds = 4, navSeconds = 6, dialogNew = 15, dialogRepeat = 5, searchSeconds = 3,
	shopSeconds = 15, introSeconds = 120, jumpSeconds = 25, errorFactor = 1.2, flightFactor = 1.05,
	repairOpen = 4, failureWait = 0.5, -- part du délai de panne imposée passée à attendre (sinon le joueur vole déjà)
	wireSeconds = 1.8, timingPeriods = 0.8,
	locals = "none", runShare = 0.5, -- part des trajets à pied faite en courant (Maj)
	detour = 1.12, stepSeconds = 1.5, fixOpen = 0, -- trajet à pied / ligne droite, à défaut de chemin mesuré ; remise d'un colis ; ouverture du panneau (automate)
	walks = [[ -- studs, chemins de PathfindingService sur le terrain des deux lieux (12.27) : vaisseau > donneur > étape 1 > étape 2…
		asteroidbelt_drill_bit=14/138/94 asteroidbelt_salt_cousins=127/208/383 asteroidbelt_sparks=142/251/120 asteroidbelt_three_types=126/227/289/207 earth_forgotten_boots=14/61/87
		earth_pump_round=74/60/77/229 earth_welcome_tour=63/102/101/341 jupiter_badges=439/428/466 jupiter_probe_armor=443/30/423/708 jupiter_static=14/591/199
		jupiter_storm_watch=429/35/60 mars_ice_samples=14/290/317/504 mars_rover_marks=173/289/484 mars_salad_water=120/206/369/134 mars_tasting=110/149/133
		mercury_flask_back=100/106/62 mercury_hot_cold=116/304/445 mercury_line_restart=14/163/44/326 mercury_three_stones=116/334/341/445 moon_dust_compare=114/216/274/412
		moon_night_check=14/124/334/168 moon_shaky_scope=101/296/323 moon_spare_battery=126/174/93 neptune_calculated_world=438/55/65 neptune_gale_bulletin=439/654
		neptune_long_message=14/603/527/383 neptune_lost_log=587/242/65/418 saturn_gap_route=14/601/544 saturn_late_book=439/766/434 saturn_ring_soup=423/491/406/385
		saturn_thaw=444/416/469 uranus_false_comet=583/596/432 uranus_three_scarves=14/424/369/603 uranus_tilted_launch=440/398/603 uranus_warm_up=420/421/214/701
		venus_acid_samples=130/164/403/530 venus_lunch_tray=119/117 venus_stay_afloat=14/191/256/133 venus_wind_watch=128/328/422 cristavel_flat_note=200/312/336
		cristavel_thesis=54/81/316/177 cristavel_two_hands=14/213 cristavel_visor_offcuts=176/57/143/306 frimaze_old_mittens=20/164/157 frimaze_spilled_load=141/152/247/249
		frimaze_tenth_winter=111/56/17 frimaze_warm_ice=203/49/222/249 ignavelle_bell_clapper=103/161/127 ignavelle_cadenced_lava=14/111/130 ignavelle_hot_forge=115/93/148/373
		ignavelle_lost_sensors=109/303/163/227 nacrine_breakdowns=52/47/197/222 nacrine_necklace=174/175/250/128 nacrine_purring_probe=14/164/209 nacrine_wrong_parcel=192/185/164
		ondrelle_dive_bell=143/43/94 ondrelle_floats=194/31/149/237 ondrelle_late_supper=113/229/184 ondrelle_tinkling=14/137/178 shardbelt_carved_metal=141/216/323
		shardbelt_flying_plates=112/75/244/96 shardbelt_fourth_pebble=14/137 shardbelt_frequency_twelve=103/50/294 sirocelle_flatbread=112/146 sirocelle_markers=165/221/258/185
		sirocelle_storm_prep=113/100/169/206 sirocelle_three_notes=14/226/295/262 tessele_groove_bearing=14/238/110/246 tessele_register=124/149/231 tessele_splint=102/149
		tessele_survey_gear=125/192/252/79 volutaire_fallen_balloons=14/198/115/161 volutaire_slack_shrouds=147/68/39 volutaire_tablecloth=191/183/163 volutaire_three_beats=53/136/200
	]],
	npcRadius = 8, pointRadius = 6, fixRadius = 9, -- studs : distance où l'on s'arrête devant un PNJ, un lieu, une installation
	measuredLocals = { -- secondes, de l'acceptation à la récompense, à pied sans téléportation (12.19, 12.20 ; mars_salad_water rejouée en 12.27), pilote automate à 16 studs/s
		mars_salad_water = 54.7, mars_ice_samples = 69.1, mars_rover_marks = 56.7, mars_tasting = 17.4,
		neptune_long_message = 108.3, neptune_lost_log = 44.7, neptune_calculated_world = 22.6, neptune_gale_bulletin = 41.5,
		saturn_thaw = 61.9, saturn_ring_soup = 79.7, saturn_gap_route = 88.0, saturn_late_book = 74.7, -- 12.27
		earth_pump_round = 33.8, earth_welcome_tour = 46.3, earth_forgotten_boots = 9.8,
	},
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
	for _, n in {"Planets","Ships","Economy","Upgrades","Failures","Flight","Systems","Quests","Npcs","Monetization","PointsOfInterest"} do
		C[n] = copy(require(game.ReplicatedStorage.Shared.Config[n]:Clone()))
	end
	for path, value in A.overrides do
		local segs, t = string.split(path, "."), C
		for i = 1, #segs - 1 do t = t[child(t, segs[i])] end
		t[child(t, segs[#segs])] = value
	end
	for _, p in C.Planets do planet[p.id] = p end
	local npc, point, walks = {}, {}, {}
	for id, legs in A.walks:gmatch("([%w_]+)=(%S+)") do walks[id] = string.split(legs, "/") end
	for _, n in C.Npcs do npc[n.id] = n end
	for _, p in C.PointsOfInterest do point[p.id] = p end
	for _, q in C.Quests do
		quest[q.id] = q; q.giver = npc[q.npc].zone -- giver : zone du PNJ donneur
		q.isLocal = q.points ~= nil or q.npcs ~= nil or q.id == "earth_rain_flasks"
	end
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
	local function playSeconds(id) -- mini-jeu, sans hésitation
		local r = C.Failures[id].repair
		return A.repairOpen + math.max(r.minSeconds, if r.minigame == "wires" then r.wireCount * A.wireSeconds else r.hits * r.period * A.timingPeriods)
	end
	local function repairSeconds(S, id) return playSeconds(id) * A.errorFactor + stats(S).MaxSpeed / C.Flight.acceleration end
	local function walkTo(from, to, radius, path) -- secondes, et position d'arrêt à `radius` studs du but ; `path` : longueur mesurée
		local leg = (to - from) * Vector3.new(1, 0, 1)
		local d = math.max(0, leg.Magnitude - radius)
		return (if path then math.max(0, path - radius) else d * A.detour) * ((1 - A.runShare) / A.walkSpeed + A.runShare / C.Flight.runSpeed), if d > 0 then from + leg.Unit * d else from
	end
	local function localSeconds(q, pos) -- étapes d'une quête locale depuis `pos`, sans hésitation ; renvoie aussi la position finale
		local total, s = 0, 0
		for i = 1, #(q.points or q.npcs or table.create(q.amount or 0, 0)) do
			local target = if q.npcs then npc[q.npcs[i]].position elseif q.points then point[q.points[i]].position else C.Flight.quests.collectPoints[i]
			s, pos = walkTo(pos, target, if q.npcs then A.npcRadius elseif q.type == "fix" then A.fixRadius else A.pointRadius, walks[q.id] and tonumber(walks[q.id][i + 1]))
			total += s + (if q.type == "scan" then q.seconds or C.Flight.quests.scanSeconds elseif q.type == "fix" then A.fixOpen + playSeconds(q.repair)
				elseif q.type == "carry" then A.stepSeconds else A.searchSeconds)
		end
		return total, pos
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
		if q.isLocal or p.system ~= S.sys or S.active[q.id] or (S.done[q.id] and not q.repeatable) then return false end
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
	local function localTour(S) -- fait les quêtes locales de la zone où l'on est posé, l'une après l'autre, puis revient au vaisseau
		local pos, any = Vector3.zero, false
		for _, q in C.Quests do
			if q.isLocal and q.giver == S.at and not S.done[q.id] then
				if not any then add(S, "sol", 2 * A.boardSeconds * A.errorFactor) end
				any = true
				local toGiver, there = walkTo(pos, npc[q.npc].position, A.npcRadius, if pos == Vector3.zero and walks[q.id] then tonumber(walks[q.id][1]) else nil)
				local s
				s, pos = localSeconds(q, there)
				add(S, "quêtes locales", (toGiver + A.dialogNew + s) * A.errorFactor)
				S.localTime += (toGiver + A.dialogNew + s) * A.errorFactor
				S.localCredits += q.reward.credits + (q.reward.parts or 0) * E.PartCost
				complete(S, q)
			end
		end
		if any then add(S, "quêtes locales", (walkTo(pos, Vector3.zero, 0))) end
	end
	local S = { t = 0, credits = E.StartingCredits, localTime = 0, localCredits = 0, parts = E.StartingParts, fuel = 0, gross = 0, spent = 0, losses = 0, low = math.huge,
		sys = "Solar", ship = "starter", at = "Earth", levels = {}, active = {}, done = {}, reps = {}, by = {} }
	if type(loop) == "string" then -- chronométrage d'une quête locale, à partir de l'acceptation
		local q = quest[loop]
		local g = npc[q.npc].position
		local target = if q.npcs then npc[q.npcs[1]].position else point[q.points[1]].position
		return (localSeconds(q, g + ((target - g) * Vector3.new(1, 0, 1)).Unit * A.npcRadius))
	end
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
			varied = varied or (not q.isLocal and planet[q.giver].system == S.sys and (S.active[q.id] or available(S, q)) and (S.reps[q.id] or 0) < A.maxReps)
		end
		for _, q in C.Quests do
			if not q.isLocal and (not varied or (S.reps[q.id] or 0) < A.maxReps) and planet[q.giver].system == S.sys and (S.active[q.id] or available(S, q)) then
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
		tiers[#tiers].localTime, tiers[#tiers].localCredits = S.localTime - (mark.localTime or 0), S.localCredits - (mark.localCredits or 0)
		mark, S.reps = { t = S.t, gross = S.gross, by = table.clone(S.by), localTime = S.localTime, localCredits = S.localCredits }, {}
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
	local function allLocals() -- toutes les quêtes locales à portée ; d'abord celles d'ici, puis la zone la plus proche
		while true do
			tick(); localTour(S)
			local best, dist
			for _, q in C.Quests do
				local p = planet[q.giver]
				if q.isLocal and not S.done[q.id] and p.system == S.sys and range(S) >= p.requiredRange then
					local d = (orbit(planet[S.at]) - p.position).Magnitude
					if not dist or d < dist then best, dist = q.giver, d end
				end
			end
			if not best then return end
			station(S, best); travel(S, best)
		end
	end
	local function story(label)
		while true do
			tick()
			local q
			for _, id in A.story[S.sys] do if not S.done[id] then q = quest[id]; break end end
			if not q then return end
			shop(label)
			if A.locals == "all" then allLocals(); shop(label) end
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
local r, out = run(A), { `joueur : quêtes locales {A.locals}`, "palier | min | cumul | cr/h bruts | dont quêtes locales : min, cr/h | déblocages cumulés | solde fin | max répétitions | minutes par poste" }
for _, t in r.tiers do
	table.insert(out, string.format("%s | %.1f | %s | %d | %.1f, %d | %d | %d | %s x%d | %s", t.label, t.dt/60, hm(t.t), t.rate, t.localTime/60,
		if t.localTime > 0 then t.localCredits/t.localTime*3600 else 0, t.spent, t.credits, t.top, t.n, t.detail))
end
table.insert(out, `Neptune {hm(r.neptune)} (cible 4h00, 3h24-4h36) ; ensuite {hm(r.rest)} (cible 3h00, 2h33-3h27) ; carburant {math.floor(r.S.fuel)} cr ; tours à perte {r.S.losses} ; solde le plus bas {math.floor(r.S.low)}`)
for w in r.warnings do table.insert(out, "ATTENTION " .. w) end
if given.quick then return table.concat(out, "\n"), r end
for _, v in { -- sensibilité
	{"locals",if A.locals == "all" then "none" else "all"},{"runShare",0},{"runShare",1},{"boostShare",0},{"boostShare",0.2},{"boostShare",0.8},{"errorFactor",1},{"errorFactor",1.6},{"flightFactor",1.3},{"dialogNew",30},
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
bot.runShare, bot.stepSeconds, bot.fixOpen = 0, 0.5, 0.7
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
for id, real in A.measuredLocals do -- calage des quêtes locales (12.27)
	local t = run(bot, id)
	table.insert(out, `à pied {id} : modèle {math.floor(t * 10) / 10} s, mesuré {real} s, écart {math.floor((t / real - 1) * 1000 + 0.5) / 10} %, joueur {math.floor(run(A, id) * A.errorFactor)} s`)
end
return table.concat(out, "\n")
