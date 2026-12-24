# CLAUDE.md — Jeu Roblox d'exploration spatiale

Ce fichier décrit le projet, son architecture et les règles de travail. Lis-le en entier au début de chaque session, puis ouvre `ROADMAP.md` pour savoir quoi faire ensuite. L'historique est à part : `docs/journal.md` (cases validées) et `docs/roadmap-archive.md` (cases terminées, avec leur Vérif). Ne lis jamais ces deux fichiers en entier : cherche-y un numéro de case ou un module avec Grep. Les numéros de case 0.1 à 14.25 cités ici y renvoient.

## 1. Le jeu en une phrase

Le joueur pilote un vaisseau à travers une version réduite du vrai système solaire. Il accomplit des quêtes, gagne des crédits, améliore son vaisseau pour aller plus vite et plus loin, et doit régulièrement réparer des pannes. Une fois Neptune atteinte, un second vaisseau lui ouvre un autre système stellaire, inventé (phase 10).

## 2. Boucle de jeu principale

1. Le joueur prend une quête dans une station (ex. « livre ce module sur Mars »).
2. Il décolle, navigue jusqu'à la destination et atterrit.
3. Pendant le trajet, des pannes peuvent survenir : moteur, coque, carburant, navigation. Il faut les réparer.
4. Il termine la quête et reçoit des crédits et parfois des pièces.
5. Il dépense ses crédits en améliorations : vitesse, carburant, coque, fiabilité.
6. Ces améliorations débloquent des destinations plus lointaines, donc de nouvelles quêtes.

## 3. Décisions techniques (ne pas les remettre en cause sans demander)

### Monde : un lieu par système, à échelle réduite
- **Chaque système stellaire est un lieu (place) distinct de la même expérience** (phase 10). Le système solaire est le lieu de départ. À l'intérieur d'un système, tout tient dans un seul lieu : espace et surfaces, sans TeleportService.
- **Chaque lieu sait quel système il héberge** par `Config/Systems` (PlaceId → système). Un PlaceId inconnu vaut le système solaire, avec un warning. Le code ne lit les astres que par `Shared/Systems`, qui ne renvoie que ceux du système courant. Les ids d'astres et de quêtes sont uniques entre systèmes.
- **Code partagé par packages.** Quatre racines sont des packages Roblox à mise à jour automatique : `Shared`, `Server`, `Client` et `Assets` (section 4). On ne les modifie que dans le lieu solaire : une modification dans le second lieu y couperait la mise à jour automatique. Le monde (`Space`, `Surfaces`), l'éclairage et les réglages du place sont propres à chaque lieu. Claude publie lui-même une nouvelle version dès que le second lieu en a besoin (section 5, « Republier un package »). Avant tout test dans le second lieu, on compare les empreintes du code des deux lieux (`tools/code_hash.luau`).
- **Saut hyperspatial** : `TeleportService:TeleportAsync`, appelé par le serveur seul (JumpService), depuis le point de saut du système, avec un vaisseau à hyperpropulseur. Le saut est gratuit et ne consomme pas de carburant. Un écran de chargement personnalisé couvre le trajet ; à l'arrivée, Roblox l'oublie avant que les contrôleurs démarrent, d'où `ReplicatedFirst/ArrivalScreen`, hors packages et identique dans chaque lieu, qui le garde pour `JumpController`. L'arrivée se fait à la station principale du système. Aucune donnée de jeu ne passe par les TeleportData : tout passe par le profil.
- **Profil et saut** : le profil est bloqué, sauvegardé, puis libéré avant le saut, et rechargé à l'arrivée. Pas de saut si la sauvegarde échoue ; si le saut échoue, le serveur reprend le verrou. Le verrou de session s'appuie sur un identifiant créé au démarrage du serveur, pas sur `game.JobId`, qui est vide dans les tests Studio.
- **Ajouter un système** ne demande que des données (`Config/Systems`, `Planets`, `Quests`, `Npcs`) et un lieu construit, aucune nouvelle logique.
- **Distances compressées.** Les planètes gardent leur ordre et des tailles relatives plausibles. Chaque système tient dans un rayon d'environ 15 000 studs autour de l'origine, à peu près dans le plan Y = 0.
- **Une Part ne dépasse pas 2 048 studs par axe.** Aucun astre, Soleil compris, ne dépasse 2 048 studs de diamètre : les tailles relatives sont compressées en conséquence.
- **Chaque planète a deux représentations :**
  - une **sphère vue depuis l'espace**, dans `Workspace/Space` ;
  - une **zone de surface** (petite carte au sol, station, PNJ) dans `Workspace/Surfaces/<NomPlanète>`, à Y = 20 000, les zones espacées de 2 500 studs (rang compté dans leur système) et chacune de 1 000 × 1 000 studs au plus. Son contenu dépend du `surfaceType` de `Config/Planets` (zone au sol, astéroïde, station dans les nuages ou station en orbite), avec les mêmes règles de position et de taille. Comme les zones se voient entre elles, le client (`CameraController`) masque localement toutes les zones sauf la plus proche quand la caméra est au niveau des surfaces. Le sol naturel et le relief des zones sont en terrain Roblox (section 5 ; la Terre d'abord, les autres zones avec la phase 15). Le terrain ne se masque pas : une zone qui en porte a les Attributes `TerrainMin` et `TerrainMax`, et le client retire ses cellules quand une autre zone est affichée et en vol dans l’espace, par tranches étalées sur plusieurs images. Ses couleurs passent par `Terrain:SetMaterialSlot`, jamais par une couleur globale.
- **Atterrissage et décollage** : le serveur reprend la network ownership du vaisseau, le déplace avec son pilote par `PivotTo` entre l'espace et la surface, puis la rend au joueur. Le client affiche un fondu.
- **Verrouillage par stats, pas par des murs**, dans chaque système. Chaque planète a un `requiredRange` dans `Config/Planets`. L'autonomie du vaisseau vaut capacité du réservoir / consommation par stud à vitesse de croisière, calculée dans le seul module `Shared/ShipStats`. Si l'autonomie est inférieure à `requiredRange`, la planète affiche « Hors de portée » et l'atterrissage est refusé.
  - `requiredRange` vaut l'aller-retour depuis la station principale du système (la Terre pour le système solaire) : 2 × distance, arrondi à la centaine supérieure.
  - Progression du Pionnier par niveau du réservoir : niveau 0 → Lune, Vénus, Mercure, Mars ; 1 → ceinture d'astéroïdes ; 2 → Jupiter ; 3 → Saturne ; 4 → Uranus ; 5 → Neptune.
  - L'autonomie comparée à `requiredRange` est celle **sans panne** (base + améliorations) : une panne, comme une fuite de carburant, ne verrouille jamais une destination.
- **Planètes fixes** (pas d'orbite animée) dans cette version.
- **Vaisseau posé, vaisseau verrouillé.** Tant que le vaisseau a l'Attribute `Zone`, le serveur garde la physique et le tient immobile ; le client ignore la poussée, le roulis, le boost et la souris, et ramène le vaisseau à `DockCFrame` s'il a bougé localement. Seul le décollage (E) retire `Zone`. F, atelier, plein, réparation, carte et journal restent possibles à bord.
- **On ne descend du vaisseau que posé sur une surface ou amarré à une station.** F est refusé dans l'espace.
- **Une zone de surface ne s'ouvre que par un atterrissage depuis l'espace**, donc avec l'autonomie requise.

### Surfaces vivantes (phase 9)
- **Bords** : chaque zone est fermée par un relief naturel (falaises, montagnes, cratères) ou, sur une station, par des garde-corps. Jamais un mur invisible comme seule barrière.
- **Filet de sécurité** : le serveur ramène à la station de la zone tout personnage ou vaisseau passé sous elle, sans pénalité. Pour un vaisseau, seulement s'il est rattaché à cette zone (Attribute `Zone`) : le filet ne doit jamais poser un vaisseau sur une planète hors de portée.
- **Bases** (phase 12) : au moins 12 bâtiments par zone au sol et 8 par station, dont 3 visitables, bâtis avec un kit texturé semi-réaliste, sur le modèle de la Terre (`Assets/EarthKit`, `tools/earth_buildings.luau`) : un astroport, un quartier de vie, un quartier technique et au moins 2 lieux à découvrir, reliés par des chemins et répartis dans les 4 quarts de la zone. `tools/zone_check.luau` contrôle une zone. Les emplacements de stationnement, les abords des donneurs de quêtes et les points de ramassage (`Flight.quests.collectPoints`) restent libres.
- **PNJ** : tous décrits dans `Config/Npcs`, donneurs de quêtes compris (`role`, `quests = true`) ; aucun n'est posé en Edit. Chaque quête cite son donneur (`npc`), et le serveur contrôle la distance à ce PNJ. Un donneur sans quête à proposer dit une réplique. Ils sont ancrés, avec une animation d'attente au plus. Leur apparence est optionnelle (`appearance` : nom d'un corps de `Assets/NpcBodies`, à la place du gabarit coloré par `look`) ; seule la Terre s'en sert. Leurs répliques sont courtes : des faits exacts dans le système solaire, de la fiction dans un système inventé.
- **Budget** : 600 parts au plus par zone, 6 500 par lieu hors vaisseaux (confirmé par l’essai de charge de 12.1), 55 images/s au moins en moyenne en émulation téléphone (qualité 1). Sur PC, où la carte graphique limite en qualité 21 : baisse de 15 % au plus par rapport à la mesure d'avant. Mesure avant et après chaque phase.
- **Budget téléphone** (13.13, qualité graphique 1, `tools/perf_bench.luau`) : 80 appels de dessin et 40 000 triangles au plus à l'écran, 150 Mo de textures, 120 particules/s par vaisseau. Au tactile, `EffectsController` applique `Effects.light` (particules et traînées réduites) ; l'ordinateur garde le rendu complet. Pour une zone en style semi-réaliste, les cibles d'images/s et de mémoire client de `docs/style-graphique.md` décident ; appels de dessin et triangles y sont des repères, dont tout dépassement est mesuré et noté.

### Réglages du place (posés en 0.4, identiques dans chaque lieu, revérifiés à chaque non-régression)
- `Workspace.StreamingEnabled = false` : les planètes lointaines doivent rester visibles, et un déplacement vers une surface ne doit pas attendre le streaming. En contrepartie, on tient un budget de parts (voir 8.3).
- `Workspace.FallenPartsDestroyHeight` à la plus petite valeur acceptée. Avec la valeur par défaut (-500), le vaisseau serait détruit dès qu'il passe sous Y = -500.
- `Workspace.Gravity` reste standard pour les surfaces. Dans l'espace, c'est le `LinearVelocity` du vaisseau qui compense la gravité.
- `StarterPlayer.EnableMouseLockOption = false`, car Shift sert au boost.
- `StarterGui.ScreenOrientation = LandscapeSensor` : le jeu reste en paysage sur téléphone et tablette.
- Éclairage : `Config/Lighting` donne un profil par système pour l'espace et un par zone de surface, appliqués côté client par `LightingController` quand la zone affichée change (un profil d'espace garde des ombres très sombres, un profil de zone les éclaircit : l'ombre vaut 25 à 40 % de la partie éclairée). Un profil peut aussi avoir `extra` (autres propriétés) et `objects` (ciel, atmosphère, effets ; pas de `Clouds`, qui coûte 10 % d'images/s) : `LightingController` les crée à l'affichage de la zone, à la place de l'objet du lieu de même classe, et remet l'original en la quittant. Seule la Terre s'en sert (ciel de jour). Partout ailleurs, les valeurs de l'espace sont aussi posées en Edit dans chaque lieu, avec sa skybox : pas d'objet `Atmosphere`, `FogEnd` très grand, `Sky.CelestialBodiesShown = false` pour éviter un second soleil. Une `PointLight` ne porte qu'à 60 studs : le Soleil est donc une sphère Neon, et la lumière vient de `Lighting`. Sa direction est fixe (ClockTime 14,5), non alignée sur le vrai Soleil : la face éclairée d'une planète ne regarde pas toujours le Soleil, et c'est accepté (l'aligner ferait passer Roblox en lumière lunaire sous l'horizon).
- Astres lointains : en qualité graphique Automatic, Roblox raccourcit la distance d'affichage et ne dessine plus les astres lointains. Des imposteurs côté client les gardent visibles (case 6.4).

### Astres prévus
Système solaire : Mercure, Vénus, Terre (avec la Lune et la station de départ), Mars, ceinture d'astéroïdes, Jupiter, Saturne, Uranus, Neptune. Les noms sont réels. Les descriptions en jeu restent courtes et factuellement correctes.
Vénus n'a pas de zone au sol mais une station flottante dans les nuages, les géantes gazeuses ont une station en orbite, et la ceinture un astéroïde atterrissable type Cérès (champ `surfaceType` de `Config/Planets`).

Second système (phase 10), inventé : une étoile bleue, 6 planètes aux ambiances distinctes, 2 lunes, une ceinture, au moins 8 quêtes et son propre fil rouge. Noms et descriptions inventés, en français, sans reprendre un astre réel, et toujours présentés comme fictifs.

### Vol du vaisseau
- Le vaisseau est un Model avec une `PrimaryPart`, une seule assembly et un siège pilote. Il est piloté par `LinearVelocity` et `AlignOrientation`, jamais par des BodyMovers obsolètes.
- Le pilote reçoit la network ownership de son vaisseau dans l'espace seulement ; `ShipService.updateOwner` est la seule fonction qui la donne. Le client, propriétaire de la physique, règle localement `LinearVelocity` et `AlignOrientation` à partir de ses entrées.
- **Pas de Server Authority** (`Workspace.AuthorityMode`), malgré les best practices Roblox : il impose `StreamingEnabled`, contraire à nos réglages, et l'anti-triche n'est pas critique pour ce jeu. On garde la network ownership du pilote et le contrôle de vitesse côté serveur ci-dessous.
- **Le serveur est maître des stats.** Il les publie en Attributes sur le Model (`MaxSpeed`, `BoostMultiplier`, `Fuel`, `FuelCapacity`, `Hull`…). Le client les lit et ne les écrit jamais. Convention : `Hull` est l'intégrité courante et `HullMax` son maximum (la stat `Hull` de `ShipStats`) ; `Range` est l'autonomie, `OwnerUserId` le propriétaire (seul le propriétaire pilote : le serveur sait qui est assis par `ShipService`). Ces noms, et ceux des instances du vaisseau, sont lus dans `Config/Flight.names`, jamais codés en dur. Côté client, seul `ShipController` décide si le joueur pilote (`getPilotedShip()`, `onPilotedShipChanged(callback)`).
- Le serveur calcule le carburant consommé à partir des positions qu'il observe. Il contrôle aussi la vitesse : au-delà de `MaxSpeed × BoostMultiplier × 1,2`, il reprend l'ownership et ramène la vitesse dans la limite.
- **Non retenu** (anti-triche non critique) : ni compteur de violations ni expulsion après des excès de vitesse répétés ; pas de facturation du boost d'après la vitesse moyenne observée par positions, que le bruit de réplication fait surfacturer en vol normal (un client qui déplace son vaisseau par CFrame peut donc aller jusqu'à 2 × la limite au tarif de croisière).
- **Soleil** : sans collision, mais entouré d'une zone de chaleur qui abîme la coque quand on s'en approche. Le serveur la détecte par la distance au Soleil, comme les impacts d'astéroïdes (case 4.2).
- **Astéroïdes** : les dégâts d'un impact sont proportionnels à la vitesse d'impact, avec un plafond (case 4.2).
- La touche Espace n'éjecte pas le pilote : le saut est désactivé pendant le pilotage.
- Commandes, toutes définies dans `Config/Controls` : ZQSD/WASD pour la poussée et le roulis, la souris pour l'orientation (souris verrouillée au centre en vol), Shift pour le boost (consomme plus de carburant) et, à pied, pour courir (`Flight.runSpeed`), F pour monter et descendre du vaisseau, E pour interagir, M pour la carte.

### Appareils et commandes (phase 13)
- Appareils visés : ordinateur, téléphone, tablette et manette. La VR est désactivée dans les réglages du jeu.
- **Tout nouvel écran ou action doit fonctionner au clavier/souris, au tactile et à la manette.**
- Toutes les entrées passent par l'Input Action System (`InputContext`, `InputAction`, `InputBinding`). `Config/Controls` est la source unique des liaisons : chaque action y a une liaison clavier/souris, une manette et une tactile. Un contexte par situation : à pied, en vol, posé, menu, mini-jeu.
- Au tactile, le HUD prend la disposition compacte de `Theme.touch` (`UIKit.adapt`), mesurée depuis la zone sûre (`UIKit.safeArea`) ; ailleurs, il garde la sienne. Les deux coins du bas sont réservés aux commandes : rien d'autre n'y entre. Un panneau ouvert y remplit la zone sûre, à l'échelle 1, avec une liste déroulante (`UIKit.compactPanel` et les fonctions `compact…`).
- À pied, les commandes de Roblox (joystick, saut) restent actives et rien de chez nous ne les recouvre. Parler, remettre un colis et réparer une installation passent par une seule `ProximityPrompt`, créée côté client par `QuestController` et coupée à bord ou derrière un panneau ; le serveur contrôle toujours la distance et la quête.
- Au doigt : cibles de 44 px au moins, dans la zone sûre de l'écran. À la manette : focus visible, B pour fermer, L1 et R1 pour les onglets. `UIKit.focusPanel` est seul à gérer le focus : un panneau s'y inscrit une fois, et ses boutons gardent des noms stables. Ce qui s'ouvre seul ne s'inscrit pas. Mini-jeux de réparation : un appui compte à l'enfoncement, par la seule action `repairHit`.
- Les commandes affichées suivent l'appareil utilisé (`UserInputService.PreferredInput`). Un texte nomme une commande par `{commande}` (clé de `Controls.keys`), entre crochets pour une invite : `InputController.render` écrit la touche, le bouton de manette, ou rien au tactile. Un texte écrit une seule fois se réécrit sur `InputController.deviceChanged`. Une étape du tutoriel a trois textes : `text` (clavier et souris), `gamepad` et `touch`.

### Vaisseaux (phase 10)
- `Config/Ships` est un catalogue. Le Pionnier est le vaisseau de départ. Le second vaisseau, plus grand, a de meilleures stats de base et un hyperpropulseur ; il s'achète à l'atelier de la Terre, **en crédits seulement**, une fois Neptune atteinte (`story_neptune`). Il navigue aussi dans tout le système solaire, avec les mêmes règles que le Pionnier.
- Le joueur choisit son vaisseau actif dans une station. Chaque vaisseau garde ses propres niveaux d'amélioration, son carburant et sa coque. Hors du système solaire, seul un vaisseau à hyperpropulseur peut être actif.
- Un vaisseau tient dans un emplacement de stationnement (30 studs d'écart) : 26 × 28 studs au plus.

### Économie, réparations et quêtes (choix validés)
- **Atelier** : il s'ouvre par le bouton « Atelier [B] » ou la touche B dès que le vaisseau est posé à une station, à pied ou à bord, sans terminal ni PNJ. Une amélioration achetée garde le carburant et la coque courants.
- **Carburant** : un joueur n'est jamais bloqué. Le remorquage mène à la station la plus proche, ou à la station principale du système si le solde ne suffit pas à le payer ; il ne prend jamais plus que le solde, et un plein de secours gratuit remonte le carburant jusqu'à `TowFuelRefill`. Le carburant est gardé d'une session à l'autre ; la coque est toujours pleine à la connexion, car le vaisseau y apparaît posé à une station.
- **Réparations** : depuis le cockpit (touche H), vaisseau à l'arrêt. Un mini-jeu raté se recommence sans pénalité. La panne de navigation se répare sans pièce.
- **Coque** : se poser à une station la répare gratuitement. À 0, le vaisseau explose puis repart remis à neuf de sa dernière station, pour `WreckCost` crédits au plus (jamais plus que le solde).
- **Quêtes répétables** : une quête `repeatable` se reprend après avoir été terminée, pour qu'un joueur ait toujours un revenu.
- **Quêtes à pied** (phase 12) : elles se jouent dans la zone où le vaisseau est posé, et le serveur vérifie position, zone et durée. `collect` : ramasser à des points ; `scan` : rester près de chaque point, un éloignement fait recommencer l'analyse ; `carry` : E près de chaque PNJ, dans l'ordre ; `fix` : E près d'une installation ouvre un mini-jeu de réparation, sans pièce ni pénalité. Les lieux sont dans `Config/PointsOfInterest`. Une quête locale paie 80 % du taux horaire brut des trajets de son palier, pièce comprise (calculé par `tools/progression_model.luau`).
- **Abandon** (case 9.2) : une quête en cours s'abandonne depuis le journal, sans pénalité. Seule sa progression est perdue.

### Monétisation
- **Pas d'achat aléatoire** : ni œuf, ni caisse, ni récompense tirée au sort contre des Robux.
- **Tout ce qui est payant se gagne aussi en jouant** : chaque produit du catalogue (`Config/Monetization`) a un équivalent atteignable sans payer.
- **Les achats ne sont accordés que par le serveur**, dans `ProcessReceipt` (MonetizationService), de façon idempotente (PurchaseId enregistré dans le profil). Aucun remote client n'accorde un achat. La possession des game passes est vérifiée côté serveur. Tout cela vaut dans chaque lieu ; un reçu arrivé pendant un saut (profil libéré) renvoie `NotProcessedYet`.
- **Cosmétiques** : le game pass débloque toutes les livrées, sur tous les vaisseaux. En jouant, chaque livrée se débloque par un chapitre du fil rouge. Aucun avantage en vol.
- **IDs provisoires** : tant qu'un ID est négatif dans `Config/Monetization`, le jeu affiche « Bientôt disponible » et n'ouvre aucune fenêtre d'achat.
- **Achat sans objet** (plein réservoir plein, remorquage vaisseau posé) : converti en crédits, car un reçu ne peut pas être remboursé.
- **Aucun produit indispensable** : un achat pris seul fait gagner 30 % du parcours au plus (phase 11).

## 4. Architecture du code

Tout le code est en Luau. Chaque système vit dans un ModuleScript, et les Scripts et LocalScripts ne font qu'initialiser les modules.

`[package]` marque les 4 racines partagées entre les lieux.

```
ReplicatedStorage/
  Shared/            -- [package]
    Config/
      Systems        -- systèmes stellaires : PlaceId, étoile, station principale, point de saut
      Lighting       -- profils d'éclairage : espace de chaque système, zones de surface, profil de repli
      Planets        -- système, nom, position, rayon, requiredRange, description
      Ships          -- catalogue des vaisseaux : gabarit, stats de base, prix, déblocage, hyperpropulseur
      Economy        -- réglages communs : crédits de départ, prix du plein, du remorquage, d'une pièce, de la reconstruction
      Npcs           -- PNJ, donneurs de quêtes compris : zone, nom, rôle, position, répliques, apparence
      PointsOfInterest -- lieux des quêtes à pied : zone, nom, position
      Upgrades       -- niveaux, coûts et effets de chaque amélioration
      Quests         -- définitions des quêtes (données uniquement)
      Failures       -- types de pannes, probabilités, effets, réparation
      Controls       -- liaisons de chaque action : clavier/souris ; manette et tactile avec la phase 13
      Flight         -- réglages communs du vol : forces, tolérance de vitesse, montée à bord, stationnement, pilotage, noms partagés (names)
      Viewpoints     -- points de vue fixes des photos de comparaison, par zone (tools/photo_tour.luau)
      Theme          -- polices, couleurs, tailles, marges de l'UI
      Monetization   -- developer products et game passes : ID, prix indicatif en Robux, effet (phase 7)
      Tutorial       -- étapes et textes du tutoriel
      Sounds         -- assets, volumes et réglages des sons
      Effects        -- réglages des effets visuels, de l'ambiance par zone et des imposteurs du ciel
      Strings        -- textes affichés au joueur, par écran
    Systems          -- système du lieu courant et ses astres ; seul lecteur de Config/Planets
    JumpPoint        -- point de saut du système courant : où il mène, portée, présentation sur la carte et le repère
    ShipStats        -- stats effectives (base + améliorations + pannes) et autonomie
    Landing          -- planète atterrissable la plus proche, point d'orbite du décollage (serveur et client)
    Repair           -- règles des mini-jeux de réparation (affichage côté client, vérification côté serveur)
    QuestRules       -- règles des quêtes : état, quêtes proposées par une station, position ou PNJ de l'étape en cours (serveur et client)
    Perks            -- règles des game passes et des livrées (serveur et boutique)
    Net              -- liste centrale des remotes ; Net.Init() (serveur) les crée, Net.get(nom) les renvoie
    Util/            -- Signal, Maid/Trove, formatage
  Remotes/           -- RemoteEvents / RemoteFunctions, créés par un module dédié

ServerStorage/
  Assets/            -- [package] modèles sources (vaisseaux, station, astéroïde), imports Blender
    Buildings/       -- ancien kit des quartiers, encore utilisé par les zones non refaites ; pas pour du neuf
    EarthKit/        -- kit semi-réaliste de la Terre : pièces de bâtiment (EK_), nature (RN_), objets (RP_)
    NpcBodies/       -- corps des PNJ (style Roblox classique R6, 7 ou 8 parts), cités par `appearance` ; faits avec `tools/npc_classic.luau`
    Npc              -- gabarit des PNJ
  ShipPbr            -- hors packages : SurfaceAppearance du Pionnier, gardées pour `tools/earth_textures.luau`
  DevBridge          -- BindableFunction créée par DevCommands (Studio uniquement)

ServerScriptService/
  Server/              -- [package]
    Main.server        -- initialise tous les services dans l'ordre
    Services/
      DataService      -- profils joueurs, DataStore, sauvegarde automatique
      ShipService      -- apparition des vaisseaux, ownership, stats côté serveur, carburant, coque, déplacement (moveShip)
      AsteroidService  -- impacts des astéroïdes de la ceinture sur la coque
      UpgradeService   -- achat et application des améliorations
      EconomyService   -- crédits et pièces
      RepairService    -- défis et réponses des mini-jeux de réparation, pour les pannes et les installations
      FailureService   -- déclenchement et réparation des pannes
      QuestService     -- quêtes actives, progression, récompenses
      HangarService    -- achat et choix du vaisseau actif
      MonetizationService -- ProcessReceipt idempotent, game passes, choix de la livrée (phase 7)
      ZoneService      -- atterrissage/décollage (Attribute Zone du vaisseau), vaisseau orphelin, verrouillage des destinations
      TutorialService  -- étape du tutoriel déduite de l'état du joueur (Attribute TutorialStep)
      NpcService       -- place les PNJ du système courant
      JumpService      -- saut entre systèmes : contrôles, libération du profil, TeleportAsync, reprise après échec
    Dev/
      DevCommands      -- commandes de test, actives seulement si RunService:IsStudio()

StarterPlayer/StarterPlayerScripts/
  Client/              -- [package]
    Main.client        -- initialise tous les contrôleurs
    Controllers/
      UIKit              -- briques d'UI partagées (panneau, texte, bouton, mise à l'échelle), zone sûre et disposition tactile du HUD (`adapt`)
      InputController    -- contextes et actions construits depuis Config/Controls, contexte actif selon la situation
      TouchController    -- commandes tactiles : joystick virtuel, zone d'orientation, boutons utiles à la situation (masque celles de Roblox à bord)
      ShipController     -- entrées de vol, réglage local des contraintes
      HangarController   -- onglet Hangar du panneau ShopUI : vaisseaux comparés, achat et choix
      StoreController    -- onglets Boutique (Robux) et Livrées du panneau ShopUI
      CameraController   -- caméra de vol / caméra à pied ; zone de surface affichée (shownZoneChanged)
      LightingController -- applique à Lighting le profil de la zone affichée ou de l'espace
      UIController       -- construit et met à jour les ScreenGui (sauf RepairUI, QuestUI, MapUI, TutorialUI et le repère de navigation)
      RepairController   -- panneau RepairUI et mini-jeux de réparation côté client (pannes, installations des quêtes)
      WalkController     -- course à pied : Shift maintenu au clavier, bascule à la manette (L3) et au tactile
      NavController      -- repère NavMarker : destination en vol, étape de la quête suivie à pied, avec la distance
      QuestController    -- PNJ ou installation le plus proche et sa ProximityPrompt (registerTalker), dialogue des donneurs et « ! » au-dessus de ceux qui ont une quête disponible, cristal de l'étape des quêtes à pied (construit QuestUI)
      JournalController  -- journal de quêtes et rappel de la quête suivie (dans QuestUI)
      MapController      -- carte du système, touche M (construit MapUI)
      TutorialController -- panneau du tutoriel et repères (PNJ, vaisseau), construit TutorialUI
      SoundController    -- sons du vol, des pannes et de l'interface (AudioPlayer, côté client)
      EffectsController  -- traînées, boost, étincelles de panne, pour tous les vaisseaux ; ambiance (vapeur, poussière) de la zone affichée
      SkyController      -- imposteurs des astres lointains
      NpcController      -- PNJ inscrits auprès de QuestController ; répliques (construit NpcUI)
      JumpController     -- écran de saut (construit JumpUI) ; l'invite du point de saut est dans le HUD (UIController)

ReplicatedFirst/
  ArrivalScreen      -- LocalScript hors packages, à copier dans chaque lieu : retient l'écran de saut reçu à l'arrivée

StarterGui/          -- vide : UIController construit HUD et ShopUI, RepairController RepairUI, QuestController QuestUI, MapController MapUI, TutorialController TutorialUI, à partir de Config/Theme

Workspace/
  Space/             -- étoile, planètes et ceinture du système du lieu, point de saut (JumpPoint)
  Surfaces/<NomPlanète>/ -- zones du système du lieu ; PNJ placés au runtime
  Ships/             -- vaisseaux des joueurs, créés au runtime
```

### Règles de code
- **Données d'abord.** Les quêtes, améliorations, pannes, planètes et touches sont décrites dans `Config/`. Ajouter une quête, un PNJ, un vaisseau ou un système ne doit demander aucune nouvelle logique.
- **Le serveur fait autorité.** Tout ce qui touche aux crédits, aux stats, à la progression des quêtes et aux réparations est validé côté serveur. On ne fait jamais confiance à une valeur envoyée par le client.
- **Remotes** : un seul module crée les remotes, et chaque remote reçu est validé (types, distances, cooldown).
- **DataStore** : tous les appels sont enveloppés dans `pcall`, avec un schéma versionné (`version` dans le profil), une sauvegarde à la déconnexion, une sauvegarde périodique et `BindToClose`.
- **Monde statique construit en datamodel Edit** (planètes, surfaces, gabarit du vaisseau) et sauvegardé dans le place. Seul ce qui est dynamique (vaisseaux des joueurs, effets) est créé au runtime, avec les PNJ, placés d'après `Config/Npcs`.
- **DevCommands** expose les commandes de test (`ping`, `setFuel`, `setHull`, `addCredits`, `setUpgradeLevel`, `forceFailure`, `setDestination`, `teleportShip`, `advanceQuest`, `setSystem`…) via `ServerStorage/DevBridge:Invoke(commande, nomJoueur, ...)`. Les vérifications passent par ce pont plutôt que par un `require` direct, qui peut renvoyer une autre copie du module que celle du jeu. Rien de tout cela n'existe hors de Studio.
- **Logs** : chaque `print`/`warn` est préfixé par `[NomDuModule]`, pour distinguer nos messages de ceux de Studio et des plugins.
- **Pas de modèles gratuits contenant des scripts.** Un asset inséré depuis la Toolbox ou le Creator Store est nettoyé de tout Script ou LocalScript avant usage.
- Noms en anglais dans le code, textes affichés au joueur en français.
- Pas de `wait()`, `spawn()` ou `delay()` : on utilise `task.wait`, `task.spawn` et `task.delay`.

## 5. Outils disponibles

### MCP Roblox Studio
- Appelle d'abord `list_roblox_studios` pour obtenir le `studio_id`, et rappelle-le si le place a été fermé ou rouvert (l'identifiant peut changer).
- Avant d'éditer ou de lancer un playtest, vérifie le mode avec `get_studio_state`. **Les scripts et le monde s'éditent playtest arrêté.**
- `execute_luau` demande un `datamodel_type` : `Edit` modifie le place (et c'est conservé), `Server` et `Client` agissent sur le playtest en cours (et c'est perdu à l'arrêt).
- Scripts : `script_read`, `multi_edit`, `script_search`, `script_grep`. Exploration : `search_game_tree`, `inspect_instance`.
- Playtest : `start_stop_play`, `get_console_output`, `screen_capture` (position de caméra réglable), `user_keyboard_input`, `user_mouse_input`, `character_navigation`.
- Doc officielle Roblox : `http_get`. Utilise-le, ou l'agent `roblox-docs`, avant d'employer une API dont tu n'es pas sûr.
- Assets : `generate_mesh`, `generate_procedural_model`, `generate_material`, `search_asset`, `insert_asset`.
- `save_place` enregistre une nouvelle version avec une note. Ne publie jamais.
- **Republier un package** (fait par Claude, accord permanent de l'utilisateur) : en Edit dans le lieu solaire, compare d'abord la version en ligne (`InsertService:LoadAsset`) au dossier local, pour ne publier que les changements voulus ; clone le dossier sans son `PackageLink`, puis `AssetService:CreatePlatformContentAsync(clone, Enum.AssetType.Model, { UpdateTarget = "rbxassetid://<id>" })`. Le second lieu, s'il est ouvert, se met à jour en quelques secondes : compare les empreintes, puis `save_place` dans les deux lieux. Le `PackageLink` du lieu solaire garde son ancien numéro et reste marqué « modifié » : c'est normal, ne récupère pas la version en ligne par-dessus.
- **Importer un modèle** (fait par Claude, accès donné par l'utilisateur) : envoi du FBX à l'API Assets par `open_cloud_invoke`, suivi de l'opération jusqu'à l'ID d'asset, puis `insert_asset`. Le modèle est nettoyé de tout script et `PackageLink`, puis rangé dans `ServerStorage/Assets`. Contrôle les tailles, l'orientation et l'état de modération.
- `open_place` et `upload_image` sont permis pour les besoins d'une case ; `close_place` reste interdit.
- **Deux lieux (phase 10)** : chaque lieu a sa propre fenêtre de Studio. S'il manque le second, ouvre-le avec `open_place`, sans toucher à la fenêtre du premier ; en cas d'échec, demande-le à l'utilisateur. Deux fenêtres ouvertes peuvent saturer la mémoire du PC : enregistre avant. `list_roblox_studios` donne un `studio_id` par fenêtre : vérifie le `placeId` avant chaque édition. `save_place` se fait dans chaque lieu modifié.
- **Test d'un saut** : `TeleportAsync` fonctionne en mode Test, sans publier ; le lieu d'arrivée s'ouvre comme un nouveau serveur de test, dans la même fenêtre et avec le même `studio_id` : le MCP la voit en mode Edit pendant 30 à 60 s, puis de nouveau en Play. Le lieu d'arrivée est chargé dans sa version **enregistrée** : `save_place` avant le test, sinon les modifications n'y sont pas. Dans ces tests, `JobId` et `PrivateServerId` sont vides.
- Si `screen_capture` renvoie une image uniforme (noire ou magenta), dis-le dans la preuve et apporte une autre preuve (valeurs lues par `execute_luau`, `inspect_instance`).
- Résultat du test de 0.4 sur le contexte d'`execute_luau` (2026-12-18) : **le cache `require` n'est pas partagé**. Un `require` fait dans `execute_luau` (Server) renvoie une autre copie du module que celle du jeu (`DevCommands.initialized` vaut `false` alors que `Main` l'a initialisé). Pour lire ou modifier l'état du jeu, passe toujours par `ServerStorage/DevBridge:Invoke(...)`, ou par les Attributes et les instances. Les modules de pures données (`Config/`) peuvent être lus par `require` sans risque.
- `Workspace.FallenPartsDestroyHeight` : la plus petite valeur acceptée est -50 000.

### Règle Studio partagé
**Un seul agent à la fois pilote Studio** (édition, `execute_luau` en Edit, playtest). Deux playtests ou deux éditions en parallèle se marchent dessus. La règle vaut pour l'ensemble des fenêtres Studio ouvertes. Les agents en lecture seule (`luau-reviewer`, `roblox-docs`) et `blender-modeler` peuvent tourner en parallèle.

### MCP Blender
Utilisé uniquement par l'agent `blender-modeler` pour préparer des modèles exportés dans `assets/blender/`. L'import dans Roblox est fait ensuite par l'agent principal (voir « Importer un modèle »). S'il échoue, continue avec un modèle provisoire en Parts et ajoute l'import aux « Demandes à l'utilisateur ».

### Visuel
- **Méthode de création : Blender** (choix de l'utilisateur, 2026-12-24), pour la végétation, les rochers isolés, les objets reconnaissables et les vaisseaux de toutes les zones. `generate_mesh` et le Creator Store ne servent plus qu'en secours, pour un objet unique que Blender ne permet pas, en le signalant à l'utilisateur.
- **Direction artistique : décor semi-réaliste, personnages de style Roblox.** La référence est la berge du lac de la Terre : herbe en relief, terre, eau. Recette dans `docs/style-graphique.md`. N'utilise pas de skill low-poly dans ce projet.
- **Sol et relief** : terrain Roblox texturé pour tout le sol naturel, les collines, les montagnes, les falaises, les affleurements et les rochers intégrés au relief ou de plus de 10 studs environ (roche, ardoise), peint selon la pente et l'altitude, avec l'herbe en relief sur les zones herbeuses. Aucun relief en maillage à facettes.
- **Arbres, buissons, rochers isolés de moins de 10 studs environ** : vrais modèles texturés (écorce, feuillage, roche), sans facettes.
- **Bâtiments et objets** : matériaux texturés (`Concrete`, `Metal`, `DiamondPlate`, `Slate`, `Asphalt`, `Wood`, `Glass`…) et `MaterialVariant` partagées. Aucune surface visible en `SmoothPlastic` ni en `Plastic` uni.
- **Objets reconnaissables** (module lunaire, véhicules, machines…) : vrais modèles 3D faits dans Blender. Les primitives sont réservées aux formes réellement simples (murs, dalles, plateformes) et aux modèles provisoires.
- **Vaisseaux** : modèles 3D texturés, faits dans Blender, sans changer le vol : une seule assembly, mêmes PrimaryPart, siège pilote et attachments (`Config/Flight.names`), masse et collisions équivalentes (cases 14.20 et 15.11).
- **PNJ : style Roblox, jamais réaliste.** Seul le décor est semi-réaliste. Proportions et visages classiques ; le rôle se reconnaît aux couleurs et à un ou deux accessoires simples ; vêtements classiques (`Shirt`, `Pants`) et accessoires légers nettoyés de tout script. Ni `generate_avatar`, ni vêtements superposés. Budget par zone : 10 Mo de textures, 120 parts (`docs/style-graphique.md`, section 8).
- **Matériaux propres à chaque astre** : pas d'herbe partout (phase 15).
- Terre (phase 14, modèle des autres zones) : kit `Assets/EarthKit`, corps `Assets/NpcBodies`, variantes `Earth_…` et emplacements de terrain (du lieu, hors packages ; aucun matériau de base remplacé). Se rebâtit par `tools/earth_terrain.luau`, `earth_buildings.luau`, `earth_decor.luau`, puis `earth_textures.luau`, dans cet ordre. Textures en `TextureID` tant que `SurfaceAppearance` reste grise (`docs/style-graphique.md`, section 4).
- Planètes : sphères aux matériaux et couleurs distincts, anneaux pour Saturne, atmosphère simulée par une sphère légèrement transparente.
- Espace : skybox étoilée, éclairage sombre, Soleil en Neon (voir section 3).

## 6. Méthode de travail (obligatoire)

1. **Une case de ROADMAP.md à la fois**, dans l'ordre, sauf si une case dépend d'une autre non faite.
2. **Avant de coder**, relis les modules concernés. Réutilise l'existant et ne duplique pas un système.
3. **Délégation.** Chaque case porte un tag `exec:` qui dit qui l'implémente : `principal` (toi), ou un sous-agent de `.claude/agents/`. Donne au sous-agent la case, les modules concernés et la règle Studio partagé. Tu restes responsable de la vérification : **ne coche jamais une case sur la seule parole d'un sous-agent**, relis sa preuve ou refais la Vérif.
4. **Après chaque modification :**
   - lance un playtest (`start_stop_play`) ;
   - lis la console (`get_console_output`) : **zéro erreur** et zéro warning venant de nos scripts (préfixes `[NomDuModule]`) ;
   - teste réellement la fonctionnalité, en simulant les entrées si besoin, et prends un `screen_capture` quand c'est visuel ;
   - arrête le playtest.
5. **Ne coche une case que si sa vérification est réussie**, et montre la preuve dans la conversation : extrait de console, résultat d'`execute_luau`, description de la capture.
6. **Clôture d'une case** : `save_place` avec la note « Case X.Y validée », une ligne à la fin de `docs/journal.md` (ce qui a été fait, fichiers touchés), puis commit git de tous les fichiers du dépôt touchés par la case.
7. **Fin de phase** : l'agent `luau-reviewer` relit le code de la phase et tu corriges tout point bloquant ; l'agent `playtest-verifier` rejoue les Vérif de toutes les cases déjà cochées ; si quelque chose est cassé, répare-le avant d'avancer ; `save_place` avec la note « Phase N validée » ; les cases de la phase passent dans `docs/roadmap-archive.md`.
8. **Si tu es bloqué** après 3 tentatives sur la même case, écris le problème dans « Blocages » et passe à la case suivante si elle est indépendante. Une remarque de revue à traiter plus tard va sous la case concernée de ROADMAP.md, jamais dans Blocages.
9. **Choix de game design non couverts ici** : prends l'option la plus simple et la plus facile à défaire, note-la dans « Questions ouvertes », et continue.
10. **Pas d'arrêt pour faire un point.** Ne termine pas un tour par un résumé qui annonce l'étape suivante, ni par une proposition d'attendre ou une liste de décisions qui ne bloquent rien. Mets tes notes d'état dans le même message que ton prochain appel d'outil et continue. Tu ne t'arrêtes que si plus rien ne peut avancer sans l'utilisateur.
11. Ne publie jamais le jeu. `save_place` suffit, et la publication est faite par l'utilisateur.

## 7. Ce qui nécessite l'utilisateur

- Garder Studio ouvert sur le place, avec « Enable Studio as MCP server » activé.
- Avoir sauvegardé le place une fois à la main (`save_place` ne fonctionne qu'ensuite).
- Pour tester le DataStore : publier le place une fois, puis activer « Enable Studio Access to API Services » (Game Settings > Security).
- Faire les essais que le MCP ne permet pas : vrai téléphone, vraie manette, souris en vol, écoute des sons.
- Valider ou modifier les choix notés dans « Questions ouvertes ».
- Publier le jeu.

## 8. Agents et skills

Agents (`.claude/agents/`), appelés selon le tag `exec:` des cases :
- `luau-implementer` (sonnet) : implémente une case `exec: luau-implementer` et fait sa Vérif. Toujours au premier plan ; tu ne touches pas Studio pendant ce temps.
- `luau-reviewer` (sonnet, lecture seule) : revue du code. Après toute case qui touche `Services/`, les Remotes ou le DataStore, et en fin de phase. Peut tourner en parallèle.
- `playtest-verifier` (sonnet) : rejoue des Vérif sans rien modifier. Fin de phase, cases de non-régression, toute re-vérification. Jamais pendant que tu utilises Studio.
- `game-data-author` (sonnet) : écrit et équilibre `Config/` (cases `exec: game-data-author` ou « données : game-data-author »). Pilote Studio : premier plan.
- `roblox-docs` (haiku, lecture seule) : une question précise sur l'API Roblox. Peut tourner en parallèle.
- `blender-modeler` (sonnet) : modèle semi-réaliste texturé, exporté en FBX dans `assets/blender/` ; l'agent principal l'importe. Ne touche pas Studio : peut tourner en arrière-plan.

Skills (`.claude/skills/`) :
- `verify-case` : vérification d'une case par playtest, avec bloc de preuve PASS/FAIL (section 6, points 4 et 5). Après chaque modification, avant de cocher.
- `close-case` : coche, ligne dans `docs/journal.md`, `save_place` « Case X.Y validée », commit (point 6). Juste après une preuve PASS.
- `phase-gate` : revue, non-régression, `save_place` « Phase N validée », archivage de la phase, état de ROADMAP.md (point 7). Après la dernière case d'une phase.

Skills installés au niveau utilisateur (`~/.claude/skills/`, hors du dépôt, communs à tous les projets). Ils sont génériques : en cas de désaccord, ce fichier prime (`StreamingEnabled = false`, pas de Server Authority, jamais de publication du jeu, même par l'API Open Cloud).
- Roblox (TabooHarmony/roblox-brain) : `roblox-input`, `roblox-ui`, `roblox-building`, `roblox-animation-vfx`, `roblox-performance`, `roblox-cloud`. À charger avant de travailler sur le sujet correspondant.
- Roblox (EL4CTEO/roblox-skills) : `roblox-world-building`, pour construire le monde par code (terrain, matériaux, éclairage, effets).
- Blender (arjun988/blender-skills) : `realistic-style`, `vegetation-artist`, `lookdev`, `blender-environment-artist`, `blender-set-dressing`, `blender-materials`, `blender-uv-workflow`, `blender-texture-workflow`, `blender-asset-optimization`, `blender-export-pipeline`. Utilisés par l'agent `blender-modeler`, qui précise quand charger chacun.
- Quêtes : `quest-mission-design` et `quest-narrative-coherence` (fcsouza/agent-skills), `game-narrative` (mattstruble/skills). À charger avant de concevoir une quête, un fil rouge ou des répliques, par l'agent principal comme par `game-data-author`. `Config/Quests`, `Config/Npcs` et `Config/PointsOfInterest` restent la seule source : pas de second registre dans `docs/`, pas de code repris de leur exemple TypeScript, et un conflit de cohérence se règle selon la section 6, point 9.
- Retiré : `blender-lowpoly-style`, archivé dans `~/.claude/skills-archive/` (non chargé), pour un autre jeu.
