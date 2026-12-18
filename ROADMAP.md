# ROADMAP.md — Jeu d'exploration spatiale

Règles : une case à la fois, dans l'ordre. Une case n'est cochée qu'après avoir réussi sa **Vérif** pendant un playtest dans Studio, sans aucune erreur dans la console. Voir CLAUDE.md, section 6 (méthode, clôture de case, fin de phase).

Le tag `exec:` indique qui implémente la case : `principal` (l'agent principal) ou le sous-agent nommé. La vérification reste toujours sous la responsabilité de l'agent principal.

---

## Phase 0 — Mise en place

- [x] **0.1 Arborescence** `exec: principal` : créer les dossiers et modules vides décrits dans CLAUDE.md (section 4), avec `Main.server` et `Main.client` qui chargent tous les modules.
  - Vérif : un playtest affiche dans la console un message d'initialisation par service et par contrôleur, sans erreur.
- [x] **0.2 Remotes** `exec: principal` : un module crée tous les RemoteEvents/RemoteFunctions nécessaires depuis une liste centrale.
  - Vérif : `execute_luau` (Server) liste les remotes présents dans `ReplicatedStorage/Remotes`.
- [x] **0.3 Configs** `exec: game-data-author` : remplir `Planets`, `Ships`, `Upgrades`, `Failures`, `Controls`, `Theme` et `Quests` avec des données de départ (les quêtes peuvent rester vides). Planètes : diamètre ≤ 2 048 studs, distance à l'origine ≤ 15 000 studs, un `requiredRange` cohérent avec les niveaux du réservoir.
  - Vérif : `execute_luau` charge chaque module de config et affiche le nombre d'entrées, et un contrôle automatique confirme les limites de taille et de distance des planètes.
- [x] **0.4 Réglages du place et outils de dev** `exec: principal` : supprimer la Baseplate et le SpawnLocation du modèle de départ (ils seraient au milieu du Soleil) ; appliquer les réglages de CLAUDE.md (section 3, « Réglages du place ») ; créer `Dev/DevCommands` et la BindableFunction `ServerStorage/DevBridge` ; tester si `execute_luau` (Server) partage le cache `require` des scripts du jeu et noter le résultat dans CLAUDE.md, section 5.
  - Vérif : `execute_luau` (Server) affiche les valeurs des réglages, et `DevBridge:Invoke("ping")` renvoie `"pong"`.

## Phase 1 — Vol du vaisseau

- [x] **1.1 Vaisseau de base** `exec: luau-implementer` : un modèle de vaisseau low-poly provisoire (Parts ou mesh généré) dans `ServerStorage/Assets/Ship`, avec une seule assembly, une PrimaryPart et un siège pilote. En parallèle, `blender-modeler` peut préparer la version finale.
  - Vérif : `screen_capture` du vaisseau dans la scène.
- [x] **1.2 Apparition** `exec: principal` : ShipService fait apparaître un vaisseau par joueur sur une plateforme d'apparition provisoire `Workspace/Surfaces/Earth/SpawnPad` (la vraie station arrive en 2.4), et donne au joueur la network ownership quand il monte à bord.
  - Vérif : en playtest, le vaisseau apparaît et `execute_luau` confirme le propriétaire réseau quand le joueur est assis.
- [x] **1.3 Monter / descendre** `exec: principal` : touche F près du vaisseau. Espace n'éjecte pas le pilote.
  - Vérif : une entrée clavier simulée fait monter puis descendre le joueur ; un appui sur Espace en vol le laisse assis.
- [x] **1.4 Pilotage** `exec: principal` : poussée avant/arrière, roulis, orientation à la souris, avec une inertie légère et une vitesse max lue dans les Attributes publiés par le serveur. Le serveur ramène tout vaisseau trop rapide dans la limite.
  - Vérif : des entrées simulées font avancer et tourner le vaisseau, et la position change de façon cohérente (positions avant/après affichées) ; une vitesse forcée au-delà de la limite est corrigée par le serveur.
- [x] **1.5 Boost** `exec: principal` : Shift augmente la vitesse et consomme du carburant (consommation calculée par le serveur).
  - Vérif : la vitesse mesurée avec boost dépasse la vitesse sans boost, et le carburant baisse plus vite.
- [x] **1.6 Caméra** `exec: luau-implementer` : une caméra de vol qui suit le vaisseau avec un léger retard et revient en caméra normale à pied.
  - Vérif : `screen_capture` en vol et à pied.
- [x] **1.7 HUD de vol** `exec: luau-implementer` : vitesse, carburant, état de la coque, construits par UIController avec `Config/Theme`.
  - Vérif : `screen_capture` montrant le HUD avec des valeurs qui changent pendant le vol.

## Phase 2 — Univers

- [x] **2.0 Refactor client et noms partagés** `exec: principal` : centraliser dans ShipController le critère « je pilote mon vaisseau » (Humanoid.SeatPart = `PilotSeat` du vaisseau dont `OwnerUserId` est le joueur), aujourd'hui recopié dans ShipController, CameraController et UIController, avec `getPilotedShip()` et `onPilotedShipChanged(callback)`, et y abonner CameraController et UIController ; regrouper dans `Config/Flight.names` les noms partagés codés en dur dans ShipService et les trois contrôleurs (Attributes `OwnerUserId`, `Fuel`, `Hull`, `HullMax`… ; instances `PilotSeat`, `Thrust`, `Steering`, `ThrustAttachment`, `ExitAttachment`, `Ships`) ; `PilotUserId`, lu par personne, est supprimé ou utilisé (par ZoneService en 2.5).
  - Vérif : `script_grep` ne trouve plus le critère de pilotage hors de ShipController ni ces noms codés en dur hors de `Config/Flight` ; la non-régression de la phase 1 (1.1–1.7) passe.
- [x] **2.1 Ambiance spatiale** `exec: luau-implementer` : skybox étoilée, éclairage sombre, le Soleil au centre (réglages d'éclairage de CLAUDE.md, section 3).
  - Vérif : `screen_capture` depuis l'espace, avec un seul soleil visible.
- [x] **2.2 Système solaire** `exec: luau-implementer` : les planètes de la config sont construites en datamodel Edit autour du Soleil, à des distances compressées, toutes dans un rayon d'environ 15 000 studs ; Saturne a ses anneaux.
  - Vérif : `execute_luau` liste chaque planète avec sa position, son diamètre et sa distance à l'origine (aucune au-delà des limites) ; `screen_capture` d'au moins 3 planètes, dont une prise depuis plus de 5 000 studs pour montrer qu'elle reste visible de loin.
- [x] **2.3 Ceinture d'astéroïdes** `exec: principal` : 300 astéroïdes au plus entre Mars et Jupiter. Le serveur détecte les impacts (requête spatiale autour du vaisseau à intervalle court, avec un cooldown) et abîme la coque.
  - Vérif : une collision simulée fait baisser l'état de la coque, une seule fois par cooldown.
- [x] **2.4 Surfaces** `exec: luau-implementer` : une petite zone de surface pour la Terre (la station de départ remplace le SpawnPad) et pour Mars, placées selon CLAUDE.md (Y = 20 000).
  - Vérif : `screen_capture` de chaque surface, et le vaisseau apparaît désormais à la station terrestre.
- [ ] **2.5 Atterrissage / décollage** `exec: principal` : près d'une planète, la touche E (« Atterrir ») déplace le joueur et son vaisseau vers la surface avec un fondu ; le décollage ramène en orbite. F est refusé dans l'espace.
  - Vérif : un cycle atterrissage puis décollage simulé, positions avant/après affichées, ownership rendue au joueur, sans erreur ; un appui sur F dans l'espace ne fait pas descendre le joueur.
  - À faire aussi : refuser F dans l'espace dans `onToggleBoard` (ShipService) à partir d'un état posé/amarré fourni par ZoneService (par ex. un Attribute `Zone` sur le Model, nom ajouté à `Config/Flight.names`), sans dupliquer la logique de zone. L'Attribute `PilotUserId` a été supprimé en 2.0 : côté serveur, le pilote se lit avec `ShipService.getShip(player).pilot`.
  - À faire aussi : vaisseau orphelin — si le pilote meurt ou quitte le jeu en plein vol, son vaisseau ne reste pas figé dans l'espace : il est ramené à la station la plus proche (ou à la station terrestre) quand le joueur réapparaît. Vérif : pilote tué en vol → vaisseau ramené.
  - À faire aussi : déplacer le vaisseau avec `ShipService.moveShip(player, cframe)` (ajouté en 2.3 : reprend l'ownership, `PivotTo`, vitesses et `lastSamplePosition` remises à zéro, puis rend l'ownership au pilote), sans recoder ce déplacement dans ZoneService, sinon `correctSpeed` se déclenche à tort et le carburant est surfacturé. Vérif : aucune correction de vitesse ni débit anormal de carburant pendant le cycle.
  - À faire aussi (revue 2.3) : ShipController garde localement sa consigne d'orientation et sa vitesse visée ; après un `moveShip` qui change l'orientation, le vaisseau retournerait vers l'ancienne consigne. Prévenir le client (remote de `Net`, ou relecture de l'orientation du root) pour qu'il reparte de l'orientation du vaisseau avec une vitesse visée nulle. Vérif : orientation après l'atterrissage = celle posée par le serveur, une seconde plus tard.
- [ ] **2.6 Navigation** `exec: luau-implementer` : un marqueur à l'écran vers la destination active, avec la distance affichée. Tant que les quêtes n'existent pas, la destination se règle avec `DevBridge:Invoke("setDestination", ...)`.
  - Vérif : `screen_capture` avec le marqueur et la distance qui diminue en approchant.
- [ ] **2.7 Verrouillage par stats** `exec: principal` : une planète dont le `requiredRange` dépasse l'autonomie du vaisseau affiche « Hors de portée » et refuse l'atterrissage.
  - Vérif : un test avec des stats de base sur une planète lointaine est refusé, puis accepté avec des stats boostées via DevBridge.
- [ ] **2.8 Surfaces restantes** `exec: luau-implementer` : une zone de surface pour chaque autre planète ou lune atterrissable (pour Vénus, une station flottante dans les nuages ; pour les géantes gazeuses, une station en orbite).
  - Vérif : un atterrissage réussi sur chacune, listé dans la console.

## Phase 3 — Économie, améliorations et sauvegarde

- [ ] **3.1 Profil joueur** `exec: principal` : DataService crée un profil versionné (crédits, pièces, niveaux d'amélioration, quêtes, planètes visitées).
  - Vérif : `execute_luau` affiche le profil d'un joueur en playtest.
  - À faire aussi : `DataService` est encore un stub ; `pcall` sur chaque appel DataStore et champ `version` dans le profil font partie de la Vérif.
- [ ] **3.2 Sauvegarde** `exec: principal` : DataStore avec `pcall`, sauvegarde à la sortie, sauvegarde périodique et `BindToClose`.
  - Vérif : modifier les crédits, arrêter le playtest, relancer : les crédits sont conservés. (Nécessite la publication et l'accès API activés par l'utilisateur ; sinon, le noter dans « Demandes à l'utilisateur » et passer à la suite.)
  - À faire aussi : sauvegarde à la sortie, sauvegarde périodique et `BindToClose` font partie de la Vérif.
- [ ] **3.3 Crédits** `exec: principal` : EconomyService ajoute et retire des crédits, toujours côté serveur.
  - Vérif : une tentative de dépense supérieure au solde est refusée.
- [ ] **3.4 Améliorations** `exec: principal` (données : `game-data-author`) : vitesse max, réservoir de carburant, coque et fiabilité, avec 5 niveaux chacune ; les coûts et effets sont lus dans la config.
  - Vérif : acheter un niveau de vitesse augmente la vitesse max mesurée en vol.
  - À faire aussi : `ship.stats` n'est calculé qu'au spawn. Ajouter `ShipService.refreshStats(player)` (`ShipStats.compute` avec les niveaux d'amélioration et les pannes actives, puis republication des Attributes), appelé à chaque achat (et par FailureService à chaque panne, 4.1), sinon la limite de vitesse et le HUD divergent des vraies stats. Vérif : après l'achat, les Attributes et le HUD montrent la nouvelle vitesse max sans réapparition du vaisseau.
- [ ] **3.5 Boutique** `exec: luau-implementer` : une UI de boutique à la station, qui affiche le niveau actuel, le coût et l'effet du niveau suivant.
  - Vérif : `screen_capture` de la boutique et un achat simulé qui met l'UI à jour.
- [ ] **3.6 Carburant** `exec: principal` : la consommation dépend de la distance et du boost ; on fait le plein payant aux stations ; à 0, le vaisseau dérive et le joueur peut demander un remorquage payant vers la station la plus proche.
  - Vérif : carburant à 0 → vaisseau immobile → remorquage → retour à une station, crédits débités.
  - À faire aussi : `Config/Ships` n'a ni prix du plein ni prix du remorquage : ajouter `RefuelCostPerUnit`, `TowCost` et `TowFuelRefill` (game-data-author). Vérif : le plein et le remorquage débitent les montants lus dans la config.

## Phase 4 — Pannes et réparations

- [ ] **4.1 Moteur de pannes** `exec: principal` (données : `game-data-author`) : FailureService tire des pannes pendant le vol, selon les probabilités de la config, réduites par l'amélioration de fiabilité.
  - Vérif : `DevBridge:Invoke("forceFailure", ...)` force chaque type de panne et affiche son effet.
- [ ] **4.2 Effets** `exec: principal` : moteur (vitesse max réduite), coque (perte d'intégrité progressive), navigation (marqueur brouillé), fuite de carburant (consommation accrue).
  - Vérif : chaque effet est mesuré en vol après une panne forcée.
- [ ] **4.3 Alertes** `exec: luau-implementer` : une notification et une alarme visuelle sur le HUD quand une panne survient.
  - Vérif : `screen_capture` d'une alerte.
- [ ] **4.4 Mini-jeux de réparation** `exec: principal` : au moins 2 mini-jeux simples (ex. reconnecter des câbles, appuyer au bon moment). Le serveur génère le défi (séquence ou graine, durée minimale), le client renvoie ses réponses, et le serveur vérifie les réponses et le délai.
  - Vérif : réussir le mini-jeu (entrées simulées) supprime la panne ; un faux remote de réussite envoyé depuis `execute_luau` (Client) sans avoir joué est refusé, et la panne reste active.
- [ ] **4.5 Pièces détachées** `exec: principal` : certaines réparations consomment des pièces, achetables ou gagnées en quête.
  - Vérif : sans pièce, la réparation est impossible ; avec une pièce, elle est consommée.
  - À faire aussi : `Config/Ships` n'a pas de pièces de départ : ajouter `StartingParts` (game-data-author). Vérif : un nouveau profil reçoit `StartingParts` pièces.
- [ ] **4.6 Coque à 0** `exec: principal` : le vaisseau est détruit, le joueur réapparaît à la dernière station et paie des frais de réparation.
  - Vérif : coque forcée à 0 → réapparition → crédits débités, sans erreur.

## Phase 5 — Quêtes

- [ ] **5.1 Moteur de quêtes** `exec: principal` : QuestService gère des quêtes définies en données (types : livrer, visiter, collecter, réparer), suit leur progression et donne les récompenses.
  - Vérif : `execute_luau` démarre, fait progresser et termine une quête de test.
- [ ] **5.2 PNJ donneurs de quêtes** `exec: luau-implementer` : un PNJ par station, avec une interaction par la touche E et une boîte de dialogue.
  - Vérif : une interaction simulée affiche la quête proposée (`screen_capture`).
- [ ] **5.3 Journal de quêtes** `exec: luau-implementer` : une UI des quêtes actives et terminées, avec la quête suivie qui remplace la destination réglée par DevBridge.
  - Vérif : `screen_capture` du journal ; suivre une quête change la destination du marqueur.
- [ ] **5.4 Quêtes du système intérieur** `exec: game-data-author` : au moins 6 quêtes entre la Terre, la Lune, Mars, Vénus et Mercure.
  - Vérif : chaque quête est terminée en playtest (trajets accélérés autorisés via `DevBridge:Invoke("teleportShip", ...)`).
- [ ] **5.5 Quêtes du système extérieur** `exec: game-data-author` : au moins 6 quêtes vers la ceinture, Jupiter, Saturne, Uranus et Neptune, nécessitant des améliorations.
  - Vérif : idem 5.4, et chaque quête est refusée tant que les stats sont insuffisantes.
- [ ] **5.6 Fil rouge** `exec: game-data-author` : une suite de quêtes principales qui guide le joueur de la Terre jusqu'à Neptune.
  - Vérif : enchaînement complet simulé, sans erreur.

## Phase 6 — Interface et finitions

- [ ] **6.1 Carte du système** `exec: luau-implementer` : touche M, planètes visitées et verrouillées, position du joueur.
  - Vérif : `screen_capture`.
- [ ] **6.2 Tutoriel** `exec: luau-implementer` : premières minutes guidées (monter dans le vaisseau, voler, atterrir sur la Lune, première amélioration).
  - Vérif : un nouveau profil déclenche le tutoriel, un profil existant non.
- [ ] **6.3 Sons** `exec: luau-implementer` : moteur, boost, alarme de panne, atterrissage, interface. Sons trouvés avec `search_asset` (audio public ou publié par Roblox uniquement) ; s'il manque un son convenable, l'ajouter aux « Demandes à l'utilisateur ».
  - Vérif : `execute_luau` liste les Sounds présents et confirme qu'ils sont déclenchés aux bons événements.
- [ ] **6.4 Effets visuels** `exec: luau-implementer` : traînée de réacteur, particules de boost, étincelles en cas de panne, fondu d'atterrissage.
  - Vérif : `screen_capture` de chaque effet.
- [ ] **6.5 Cohérence de l'UI** `exec: luau-implementer` : mêmes polices, couleurs et marges partout, toutes lues dans `Config/Theme` ; lisible en 1366×768.
  - Vérif : `screen_capture` de chaque écran d'UI, et `script_grep` ne trouve aucune couleur ou police codée en dur hors de `Config/Theme`.
  - À faire aussi : les libellés du HUD (« Vitesse », « Carburant », « Coque », « u/s ») sont codés en dur dans UIController : les déplacer dans `Config/Theme.hud` ou un `Config/Strings`, et `script_grep` ne les trouve plus hors de `Config/`. Revoir aussi le haut du panneau du HUD, qui touche le bas du vaisseau à l'écran (Journal 1.7).

## Phase 7 — Stabilité

- [ ] **7.1 Multijoueur** `exec: principal` : test avec 2 joueurs : chacun son vaisseau et ses données, pas d'interférence.
  - Vérif : playtest serveur local avec 2 clients, sans erreur. Si le MCP ne sait pas lancer 2 clients, ajouter aux « Demandes à l'utilisateur » un test manuel précis (Test > Clients and Servers) et passer à la suite.
- [ ] **7.2 Sécurité des remotes** `exec: principal` (revue : `luau-reviewer`) : chaque remote rejette les arguments invalides et le spam.
  - Vérif : un script de test, lancé avec `execute_luau` (Client), envoie des valeurs invalides à chaque remote ; tout est refusé proprement.
- [ ] **7.3 Performance** `exec: principal` : pas de boucle `while true` sans attente, connexions nettoyées, nombre de parts raisonnable (compte affiché).
  - Vérif : un vol de 2 minutes en playtest, sans warning ni chute notable (observations notées).
- [ ] **7.4 Non-régression complète** `exec: playtest-verifier` : rejouer les vérifications de toutes les phases.
  - Vérif : un récapitulatif, case par case, de la vérification rejouée.

---

## Journal
<!-- Une ligne par case validée : date — case — ce qui a été fait — fichiers touchés -->
- 2026-12-18 — 0.1 — Arborescence de CLAUDE.md §4 créée : services et contrôleurs vides avec `Init()`, configs vides, `Main` serveur et client qui initialisent tout dans l'ordre (scripts nommés `Main` dans Studio) — ReplicatedStorage/Shared/{Config/*, ShipStats, Util/{Signal,Trove,Format}}, ServerScriptService/{Main, Services/*, Dev/}, StarterPlayerScripts/{Main, Controllers/*}, ServerStorage/Assets, Workspace/{Space,Surfaces,Ships}
- 2026-12-18 — 0.2 — Module `Net` : liste centrale de 13 remotes (7 RemoteEvent, 6 RemoteFunction) créés par `Net.Init()` au démarrage du serveur dans `ReplicatedStorage/Remotes`, accès par `Net.get(nom)` — ReplicatedStorage/Shared/Net (nouveau), ServerScriptService/Main
- 2026-12-18 — 0.3 — Configs de départ écrites par game-data-author : 11 corps célestes (diamètre ≤ 2 000, bord ≤ 14 600 studs, Y = 0), vaisseau `starter` (autonomie de base 6 000 studs), 4 améliorations × 5 niveaux, 4 pannes, touches ZQSD/WASD, thème UI, quêtes vides ; requiredRange = aller-retour depuis la Terre, Neptune seulement au réservoir niveau 5 — ReplicatedStorage/Shared/Config/{Planets, Ships, Upgrades, Failures, Controls, Theme, Quests}
- 2026-12-18 — 0.4 — Baseplate et SpawnLocation supprimées ; StreamingEnabled false, FallenPartsDestroyHeight -50 000 (minimum), Gravity 196,2, EnableMouseLockOption false, Atmosphere supprimée, FogEnd 1e6, Sky.CelestialBodiesShown false ; `DevCommands` (Studio uniquement) crée `ServerStorage/DevBridge` avec la commande `ping` ; test : le cache `require` d'`execute_luau` n'est pas partagé (noté dans CLAUDE.md §5) ; `Net` : `Definitions` gelée et warning si un remote existant a la mauvaise classe (revue 0.2) — Workspace, Lighting, StarterPlayer, ServerScriptService/{Main, Dev/DevCommands (nouveau)}, ReplicatedStorage/Shared/Net, CLAUDE.md
- 2026-12-18 — Phase 0 (revue) — Revue de phase sans bloquant ; corrigé : Lighting.SunRays et Lighting.DepthOfField désactivés (`Enabled = false`, à régler en 2.1), `Net` gelé (`table.freeze`) ; laissés pour plus tard (mineurs) : `pcall` autour des `Init()` dans les deux `Main`, timeout sur `Net.get`, `pcall` autour des commandes de DevCommands ; non-régression 0.1–0.4 : 4 PASS / 0 FAIL — Lighting, ReplicatedStorage/Shared/Net
- 2026-12-18 — Phase 0 (seconde revue, rapports précédents non conservés) — Réponses aux Questions ouvertes appliquées : pas de Server Authority, `requiredRange` aller-retour et progression par réservoir inscrits dans CLAUDE.md §3 ; Vénus en `cloudStation` (station flottante dans les nuages, description revue). luau-reviewer : 0 bloquant ; corrigé : `pcall` + warning nommé autour des `Init()` des deux `Main`, préfixe client `[Main.client]`, timeout de 10 s sur `Net.get`, `pcall` autour des commandes DevBridge, CLAUDE.md (`surfaceType` dans `Surfaces/`, `Net` dans l'arborescence, touche M) ; non-régression 0.1–0.4 : 4 PASS / 0 FAIL, puis playtest après corrections sans erreur — ReplicatedStorage/Shared/{Net, Config/Planets}, ServerScriptService/{Main, Dev/DevCommands}, StarterPlayerScripts/Main, CLAUDE.md
- 2026-12-18 — 1.1 — Gabarit du vaisseau « Pionnier » par luau-implementer : 20 parts soudées à `Root` (PrimaryPart, RootPriority 127, LookVector = avant), une seule assembly, `PilotSeat` (Seat), verrière en verre, réacteurs Neon, attachments `ThrustAttachment` et `ExitAttachment` (côté gauche) ; aucun script ni contrainte — ServerStorage/Assets/Ship
- 2026-12-18 — 1.2 — Plateforme provisoire `Surfaces/Earth/SpawnPad` (sol 160×160 à Y = 20 000, SpawnLocation, repère `ShipSpot`) ; ShipService fait apparaître un vaisseau par joueur (emplacements espacés de 30 studs), publie les stats en Attributes (MaxSpeed, BoostMultiplier, FuelCapacity, FuelPerStud, BoostFuelMultiplier, FailureRateMultiplier, Fuel, Hull, HullMax, Range, OwnerUserId), crée LinearVelocity `Thrust` et AlignOrientation `Steering`, garde le vaisseau immobile côté serveur et donne la network ownership au propriétaire assis dans `PilotSeat` (siège `Disabled` hors montée à bord) ; `ShipStats` (stats effectives, autonomie, limite de vitesse) et `Trove` implémentés — Workspace/Surfaces/Earth/SpawnPad (nouveau), ServerScriptService/Services/ShipService, ReplicatedStorage/Shared/{ShipStats, Util/Trove}
- 2026-12-18 — 1.3 — F (Input Action System, touches de Config/Controls) envoie `ToggleBoard` ; ShipService le limite par `Net.RateLimit` (0,5 s), fait monter si le personnage est vivant à ≤ 20 studs et non assis, fait descendre à côté du vaisseau (ExitAttachment) après la sortie effective du siège ; ShipController active `FlightContext` et désactive le saut tant que le joueur pilote. Revue 1.2 appliquée : réglages dans le nouveau `Config/Flight`, grille de stationnement 3 × 5 sur la plateforme, `pcall` sur `SetNetworkOwner`, drapeau `pilot`, `Trove` protégé par `pcall`, warning `ShipStats` sur niveau inconnu, convention `Hull`/`HullMax` dans CLAUDE.md §3 — ReplicatedStorage/Shared/{Net, ShipStats, Util/Trove, Config/Flight (nouveau)}, ServerScriptService/Services/ShipService, StarterPlayerScripts/Controllers/ShipController, CLAUDE.md
- 2026-12-18 — 1.4 — ShipController pilote localement (PreSimulation) : la souris verrouillée oriente (`GetMouseDelta`, sensibilité de Config/Controls), Thrust (W/Z, S) et Roll (D, A/Q) passent par l’Input Action System, la vitesse visée rejoint la vitesse réelle à `Flight.acceleration` (inertie), stats lues dans les Attributes ; ShipService vérifie la vitesse à chaque Heartbeat et, au-delà de MaxSpeed × BoostMultiplier × 1,2, reprend l’ownership, ramène la vitesse à MaxSpeed puis la rend au pilote. Revue 1.3 appliquée : jeton contre la course du délai de grâce du siège, `pcall` sur tous les `SetNetworkOwner`, gardes au spawn, drapeau `exiting`, `CharacterRemoving` → arrêt du vol, réglages ajoutés à Config/Flight ; refus de F dans l’espace reporté à 2.5 (ZoneService) — StarterPlayerScripts/Controllers/ShipController, ServerScriptService/Services/ShipService, ReplicatedStorage/Shared/{Config/Flight, Net, ShipStats}
- 2026-12-18 — 1.5 — Shift (Input Action System) multiplie la vitesse visée par BoostMultiplier côté client ; ShipService mesure toutes les 0,5 s la distance parcourue d’après les positions observées et débite `Fuel` à FuelPerStud, ×BoostFuelMultiplier quand la vitesse de l’assembly dépasse MaxSpeed × 1,05 ; un déplacement de plus de 2 × la limite par échantillon est corrigé (téléportation). Revue 1.4 appliquée : orientation figée et garde NaN pendant la correction de vitesse, jeton de correction, `Net.Init` idempotent ; côté client, delta souris lu au rendu, orientation orthonormalisée, contraintes mises en cache — ServerScriptService/Services/ShipService, StarterPlayerScripts/Controllers/ShipController, ReplicatedStorage/Shared/{Config/Flight, Net}
- 2026-12-18 — 1.6 — CameraController (luau-implementer) : en vol, caméra Scriptable liée au rendu (Camera+1), placée derrière et au-dessus du vaisseau dans un repère lissé (1 − e^(−k·dt), position et rotation séparées), regard devant le vaisseau, FOV 75 ; à pied, mort ou respawn : caméra Custom sur le Humanoid et FOV d’origine ; réglages dans `Config/Flight.camera` — StarterPlayerScripts/Controllers/CameraController, ReplicatedStorage/Shared/Config/Flight
- 2026-12-18 — Revue 1.5 appliquée — trajet facturé au tarif boost (jusqu’à la distance plausible) pendant une correction de vitesse ou après un déplacement anormal, `PreRender` au lieu de `RenderStepped` (obsolète), consigne locale remise à zéro à la descente, variables renommées ; re-vérification : vol à 49,4 studs/s, 0,0205 carburant/stud, 0 erreur — ServerScriptService/Services/ShipService, StarterPlayerScripts/Controllers/ShipController
- 2026-12-18 — 1.7 — UIController (luau-implementer) construit au runtime la ScreenGui `FlightHUD` (panneau en bas au centre : vitesse en u/s, carburant « x / max », coque en %, avec barres qui passent en warning sous 25 % et en danger sous 10 %), entièrement stylée par `Config/Theme` (nouvelle table `hud`), visible seulement en pilotage ; carburant et coque mis à jour par les Attributes, vitesse au PreRender ; le haut du panneau touche le bas du vaisseau à l’écran, à revoir en 6.5 — StarterPlayerScripts/Controllers/UIController, ReplicatedStorage/Shared/Config/Theme
- 2026-12-18 — Revue de fin de phase 1 (luau-reviewer) : 0 bloquant. Corrigé : ShipService vérifie la présence de `ServerStorage.Assets`, `Workspace.Surfaces`, `Workspace.Ships`, ainsi que de `ThrustAttachment` et `ExitAttachment` du gabarit ; `park` annule une correction de vitesse en cours ; `Init` est idempotent ; ShipController renonce au vol avec un warning si `Thrust` ou `Steering` manque. Re-revue : 0 bloquant, 0 à corriger. Points reportés en début de phase 2 (« Blocages ») : critère de pilotage dupliqué dans trois contrôleurs, table des noms partagés, libellés du HUD, facturation du boost d’après les positions. Fichiers : ServerScriptService/Services/ShipService, StarterPlayerScripts/Controllers/ShipController
- 2026-12-18 — Phase 1 validée. Revue luau-reviewer : 0 bloquant ; les points « À corriger » sont corrigés ou reportés dans « Blocages ». Non-régression playtest-verifier : 11 PASS / 0 FAIL (0.1–0.4, 1.1–1.7) ; la rotation à la souris de 1.4 reste à tester par l’utilisateur.
- 2026-12-18 — Remise en ordre avant la phase 2 — test manuel de 1.4 par l’utilisateur : souris et ZQSD OK ; « Blocages » vidé (aucune case bloquée après 3 tentatives) : points résolus supprimés, points ouverts déplacés en « À faire aussi » sous 2.5, 3.1, 3.2, 3.4, 3.6, 4.5 et 6.5 ; nouvelle case 2.0 (refactor client et noms partagés) ; autonomie sans panne et décisions « Non retenu » inscrites dans CLAUDE.md §3 ; règle des remarques de revue dans CLAUDE.md §6 et dans le skill phase-gate — ROADMAP.md, CLAUDE.md, .claude/skills/phase-gate/SKILL.md
- 2026-12-18 — 2.0 — Critère de pilotage centralisé dans ShipController (`getPilotedShip()`, `onPilotedShipChanged(callback)`, abonnés notifiés chacun dans son thread, sur une copie de la liste), CameraController et UIController abonnés et sans suivi du siège ; noms d'instances et d'Attributes partagés dans `Config/Flight.names` ; Attribute `PilotUserId` supprimé (pilote serveur : `ShipService.getShip(player).pilot`) ; revue luau-reviewer : 0 bloquant, mineurs corrigés ; non-régression 1.1–1.7 : 7 PASS / 0 FAIL — ReplicatedStorage/Shared/Config/Flight, ServerScriptService/Services/ShipService, StarterPlayerScripts/Controllers/{ShipController, CameraController, UIController}, CLAUDE.md
- 2026-12-18 — 2.1 — Ambiance spatiale (luau-implementer) : Soleil `Workspace/Space/Sun` (Ball Neon 2 000 studs à l'origine, valeurs de Config/Planets, ancré, CanCollide/CanTouch false, CastShadow false) ; Sky étoilé sans disque de soleil (textures de l'asset « Sunless Space Skybox », asset supprimé après lecture, 0 script restant), StarCount 3000, CelestialBodiesShown false ; Ambient (20,22,34), OutdoorAmbient (26,28,42), EnvironmentDiffuseScale 0,15, EnvironmentSpecularScale 0,3 ; SunRays et DepthOfField laissés désactivés ; direction du soleil de Lighting fixe (ClockTime 14,5), non alignée sur le vrai Soleil (sous l'horizon, Roblox passerait en lumière lunaire) — Workspace/Space/Sun (nouveau), Lighting, Lighting/Sky
- 2026-12-18 — 2.2 — Système solaire (luau-implementer) construit en Edit depuis Config/Planets : un Model par corps dans `Workspace/Space/Planets/<id>` (Attribute `PlanetId`, PrimaryPart `Body` = Ball ancrée, CanCollide true, CanTouch false, CastShadow false), sphère `Atmosphere` transparente sans collision pour Terre, Vénus, Mars et les géantes, anneaux de Saturne en une Union (rayons 560–950, trou intérieur), astéroïde type Cérès (noyau + 7 bosses) pour `AsteroidBelt` sans l'anneau (2.3) ; 25 parts ; Neptune, le plus loin, à 14 400 studs (bord 14 600) — Workspace/Space/Planets (nouveau)
- 2026-12-18 — 2.3 — 300 astéroïdes (blocs Rock pivotés, 8 à 36 studs, graine fixe) construits en Edit dans l'anneau de Config/Planets (rayon 7 200–8 400, |Y| ≤ 100), à l'écart de l'astéroïde atterrissable ; nouveau `AsteroidService` : toutes les 0,1 s, `GetPartBoundsInBox` (filtre Include sur la ceinture, marge 2 studs) autour de chaque vaisseau piloté proche de l'anneau, 10 points de coque par impact, cooldown 1 s, rien à coque 0 ; ShipService gagne `setHull`, `damageHull` et `moveShip` (déplacement serveur avec reprise d'ownership et remise à zéro de l'échantillon carburant) ; DevCommands `teleportShip` et `setHull` ; réglages dans `Config/Flight.asteroidImpact`, noms dans `Flight.names` ; revue luau-reviewer : 0 bloquant, mineurs corrigés, orientation client après `moveShip` reportée en 2.5 — Workspace/Space/AsteroidBelt (nouveau), ServerScriptService/{Main, Services/AsteroidService (nouveau), Services/ShipService, Dev/DevCommands}, ReplicatedStorage/Shared/Config/Flight, CLAUDE.md
- 2026-12-18 — 2.4 — Surfaces Terre et Mars (luau-implementer), construites en Edit : un Model `Surfaces/<id>` par corps (Attribute `PlanetId`), centre en X = (k − 2) × 2 500, Y = 20 000, Z = 0 (k = rang parmi les corps atterrissables de Config/Planets : Earth en 0, Mars en 5 000), toutes les parts dans 700 × 700 ; chaque zone a un `LandingPad` (100 × 160, 15 croix de stationnement) avec un `ShipSpot` invisible, origine de la grille et orientation des vaisseaux posés ; Terre : « Station Aurore » (hangar, tour de contrôle, enseigne SurfaceGui stylée par Config/Theme, réservoirs, arbres) et l'unique SpawnLocation du jeu ; Mars : sol de la couleur de Config/Planets, avant-poste, panneaux solaires, rochers ; l'ancien SpawnPad est supprimé ; ShipService fait apparaître les vaisseaux sur `Surfaces/Earth/LandingPad/ShipSpot` (`START_PLANET`, noms `surfacesFolder`, `landingPad`, `shipSpot` ajoutés à `Flight.names`) — Workspace/Surfaces/{Earth, Mars} (nouveaux), ServerScriptService/Services/ShipService, ReplicatedStorage/Shared/Config/Flight

## Blocages
<!-- Case — problème — tentatives faites. Seulement une case réellement bloquée après 3 tentatives (CLAUDE.md §6, point 8) ; une remarque de revue à traiter plus tard va sous la case concernée. -->

## Demandes à l'utilisateur
<!-- Ce qui nécessite une action manuelle : modèles Blender, accès API, publication… L'utilisateur coche quand c'est fait. -->
- [x] Publier le place une fois, puis activer « Enable Studio Access to API Services » (Game Settings > Security). Nécessaire pour 3.2.
- [x] Sauvegarder le place une fois à la main dans Studio, si ce n'est pas déjà fait : `save_place` ne fonctionne qu'ensuite.
- [x] Redémarrer Claude Code dans `C:\Projets\Jeu_roblox` pour charger `.claude/settings.json`, les 6 agents et les 3 skills.
- [x] Tester à la main l'orientation à la souris en vol (case 1.4) : en playtest, monte à bord avec F, puis bouge la souris. Le vaisseau doit tourner à gauche et à droite, monter et piquer. Le MCP ne peut pas la simuler : ses mouvements de souris sont des positions absolues, et la souris est verrouillée au centre. Signale si le sens ou la sensibilité (`Config/Controls.mouse`) ne conviennent pas.

## Questions ouvertes
<!-- Choix de game design à faire valider. Les choix ci-dessous sont déjà appliqués à titre provisoire et ne bloquent rien. -->
- Coûts des améliorations et probabilités de pannes : valeurs de départ non équilibrées, à ajuster en playtest.
- Le Soleil n'a pas de collision : le vaisseau peut le traverser sans dommage. Choix le plus simple pour l'instant ; on peut plus tard le rendre solide ou en faire une zone qui abîme la coque.
- La lumière de `Lighting` vient d'une direction fixe (ClockTime 14,5), pas du vrai Soleil : la face éclairée des planètes ne regarde pas toujours le Soleil. L'aligner exigerait de gérer le passage sous l'horizon de Roblox (lumière lunaire).
- Impacts d'astéroïdes : dégâts fixes (10 points de coque), quelle que soit la vitesse, et un vaisseau qui reste au contact perd 10 points par seconde (`Config/Flight.asteroidImpact`). On pourrait faire dépendre les dégâts de la vitesse d'impact.