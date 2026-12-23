# Non-régression complète (case 12.30, 2026-12-23)

Rapport de `playtest-verifier`, suivi de ce que l'agent principal a rejoué et corrigé ensuite.

**Bilan final : 98 PASS, 23 partiels, 0 FAIL** sur les 121 cases cochées des phases 0 à 12 (le vérificateur seul : 95 PASS, 26 partiels). 10.7, 10.8 et 11.1 ont été complétées ensuite. Sur les 98 PASS, 11 sont cités : prouvés le jour même par l'agent principal, sans second passage par le vérificateur. L'anomalie 2 est corrigée. Chaque partiel restant dit plus bas ce qui manque et qui peut le tester. Cases en attente : 12.26 (import du kit) et la republication des packages.

## Rapport du vérificateur

**Résultat : 95 PASS, 26 partiels, 0 FAIL sur 121 cases.** Parmi les PASS, 11 sont cités (prouvés aujourd'hui par l'agent principal ou couverts par son travail, non rejoués par moi) : 10.21, 11.3 à 11.6, 12.21, 12.22, 12.24, 12.27 à 12.29. La case 12.26 est en attente et n'est pas comptée.

### Lieux et méthode
- **S** = système solaire (125713626224529), **Z** = second lieu (99173380713466).
- La partie de Z a été jouée après un vrai saut depuis S, dans la fenêtre de S (`2ecdea70`), PlaceId vérifié à 99173380713466, puis retour par un vrai saut.
- **Z tourne avec l'ancien code** (packages d'avant la phase 12). Empreintes S / Z : Shared f3454356 / c9645844, Server 9292c595 / f8f3d738, Client b5152f11 / 4279cf2d ; Assets (29e7f768) et ReplicatedFirst (901d686e) identiques. Z n'a ni `Config/PointsOfInterest` ni `Config/Lighting`.
- Rien édité en Edit, aucun `execute_luau` en Edit, pas de `save_place`. En Edit : lectures de scripts et captures seulement. En playtest : RemoteFunctions de test (`TestTp`, `TestUnder`) et connexions, perdues à l'arrêt.
- Les deux fenêtres sont en Edit, playtest arrêté.

### Profil Nints02 (restauré le 2026-12-23 : 260 crédits, 4 pièces, Pionnier, comme avant les essais)
État avant mes essais : 100 crédits, 3 pièces, vaisseau actif odyssey ; starter (fuelTank 5, carburant 597,7) et odyssey (fuelTank 5, carburant 1013) ; livrée standard ; `tutorialDone` true ; `visitedSystems` Solar et Zelvaris ; `visitedPlanets` Earth, Ignavelle, Ondrelle, Mars ; aucun pass, aucune quête, aucun achat.
Il a été remis à neuf plusieurs fois et contient maintenant des quêtes terminées, environ 6 000 crédits, un pass VIP simulé et le faux reçu `test-zz-1`.

### Tableau

| Case | Résultat | Preuve |
|------|----------|--------|
| 0.1 | PASS | Console S : tous les services et contrôleurs « Init », « Server ready (system Solar) », 0 warning |
| 0.2 | PASS | 23 remotes listés avec leur classe |
| 0.3 | PASS | Configs lues : 21 astres, 142 quêtes, 285 PNJ, 152 points, aucun id en double, diamètre max 2000, portée max 14 689 |
| 0.4 | PASS | S et Z : Streaming false, FallenParts -50000, Gravity 196,2, mouselock false, FogEnd 1e6, pas d'Atmosphere, CelestialBodiesShown false, 1 SpawnLocation ; S : ping = pong |
| 1.1 | PASS | Vaisseau de 20 parts, 0 script, PrimaryPart Root, PilotSeat ; capture sur la plateforme |
| 1.2 | PASS | Vaisseau apparu à la Terre, F monte, propriétaire réseau Nints02 en vol |
| 1.3 | PASS | F monte et descend ; Espace en vol laisse assis (anomalie 2 pour le vaisseau posé) |
| 1.4 | partiel | W/S/D réels : position 4600 vers 3922, 50 u/s, roulis ; vitesse forcée 300 corrigée à 120. Souris non simulable : à tester par l'utilisateur |
| 1.5 | PASS | 50 vers 100 u/s avec Shift, carburant de ~1/s à 6/s |
| 1.6 | PASS | Captures caméra de vol et à pied |
| 1.7 | PASS | HUD vitesse, carburant, coque qui changent |
| 2.0 | PASS | Balayage des 66 scripts : SeatPart côté client seulement dans ShipController (WalkController teste `nil`), pas de couleur ni police hors Config |
| 2.1 | PASS | Captures : skybox étoilée, Soleil Neon, lumière sombre |
| 2.2 | PASS | Astres aux diamètres et rayons lus ; anneaux de Saturne et astres visibles à plus de 11 000 studs |
| 2.3 | PASS | Impacts réels : 100, 95, 90,6, 88,6, 85,7, espacés d'au moins 1 s ; 300 astéroïdes |
| 2.4 | PASS | 10 zones vues de dessus ; apparition à la station terrestre |
| 2.5 | PASS | E atterrit et décolle, ownership rendue ; F refusé dans l'espace ; pilote tué près de Mars : vaisseau posé sur Mars |
| 2.6 | PASS | Repère et distance (408, 837, 1373 studs, puis 60 près de Jupiter) |
| 2.7 | PASS | « Hors de portée : Jupiter (6 000 / 11 900) », puis atterrissage avec fuelTank 2 |
| 2.8 | PASS | Atterrissage sur les 10 zones |
| 3.1 | PASS | Profil v2 lu en JSON |
| 3.2 | PASS | Après arrêt et relance : crédits, pièces, améliorations, carburant, livrée et passes conservés |
| 3.3 | PASS | « Crédits insuffisants. » |
| 3.4 | PASS | Vitesse 1 achetée : MaxSpeed 57,5, mesurée 57,50 en vol |
| 3.5 | PASS | Capture de l'atelier, achat par clic réel (300 vers 100) |
| 3.6 | PASS | Panne sèche, T : remorquage à Mercure, 80 crédits, carburant 30 ; R : +80 pour 20 crédits |
| 4.1 | PASS | Moteur, coque, navigation et fuite forcées ; Range inchangé à 6000 |
| 4.2 | PASS | MaxSpeed 50 vers 30, coque -0,5/s, fuite 0,02 vers 0,036 ; Soleil ~8/s à 1200 studs ; impacts proportionnels |
| 4.3 | PASS | Capture de l'alerte « PANNE : Moteur, Carburant, Coque, Navigation [H] » |
| 4.4 | PASS | Réponses forgées refusées ; fils réparés par clics réels ; minutage par remote avec la règle `Repair` |
| 4.5 | PASS | Pièces 3, 2, 1 ; « 2 requises » ; achat refusé en vol |
| 4.6 | PASS | Coque 0 : 500 vers 350 crédits, coque 100, retour à Mars |
| 5.1 | PASS | `visit_moon` terminée à l'atterrissage, +100 |
| 5.2 | PASS | E réel près de Dubois, dialogue, clic Accepter, destination Lune |
| 5.3 | PASS | Capture du journal ; « Suivre » change la destination |
| 5.4 | PASS | Quêtes intérieures jouées par les remotes réels, récompenses exactes |
| 5.5 | PASS | Refus avec le réservoir de base ; quêtes extérieures terminées avec fuelTank 5 |
| 5.6 | PASS | Fil rouge de `visit_moon` à `story_return` sans erreur |
| 6.1 | PASS | Carte : Vous, Suivie, Visitée, Accessible, Hors de portée, Point de saut |
| 6.2 | PASS | 5 étapes du tutoriel jusqu'à « terminé » ; absent ensuite |
| 6.3 | PASS | 10 AudioPlayers vus `IsPlaying` (audibilité non jugée) |
| 6.4 | PASS | Traînées, boost, étincelles capturés ; `ScreenFade` reçu au décollage (true puis false) ; 11 imposteurs |
| 6.5 | PASS | Aucun Color3 ni Enum.Font hors Config |
| 7.1 | PASS | 6 produits, chacun avec un équivalent en jeu ; IDs provisoires négatifs sauf `credits_small` |
| 7.2 | PASS | Chaque produit accordé une fois ; rejeu sans effet ; échec DataStore : `NotProcessedYet`, puis un seul gain |
| 7.3 | PASS | VIP : 30 vers 35 (et 130 vers 150) ; cosmétiques actifs |
| 7.4 | partiel | Capture de la boutique. Achat de test réel non rejoué : utilisateur |
| 8.1 | partiel | 2 clients impossibles par le MCP : utilisateur (Test > Clients and Servers) |
| 8.2 | PASS | 15 jeux de valeurs invalides et rafales sur les 23 remotes : rien accordé hormis les appels sans argument légitimes (plein, achat de pièce, sous cooldown) |
| 8.3 | PASS | 121 s de vol : 59,7 i/s, p99 23,1 ms, instances 7339 vers 7308, mémoire stable, aucun warning du jeu |
| 8.4 | PASS | Ce récapitulatif |
| 9.1 | partiel | Mesure « avant » non rejouable ; parcours fixe non refait à l'identique (voir 8.3 et 12.29) |
| 9.2 | PASS | 4 quêtes abandonnées par doubles clics réels, soldes inchangés, destination effacée, panne imposée annulée, rafale refusée |
| 9.3 | PASS | Coque 40 sauvegardée, relance : 100, solde inchangé |
| 9.4 | PASS | 10 zones : personnage revenu en 0,17 à 0,40 s, vaisseau en 0,13 à 0,22 s ; vaisseau sans `Zone` sous Neptune non posé |
| 9.5 | PASS | E réel sur un PNJ, réplique affichée ; PNJ des autres zones masqués (0/105). Ajout par config seule non rejoué |
| 9.6 | PASS | 1080 rayons par zone sans fuite ; course et saut vers les bords contenus |
| 9.7 | PASS | Stations : arrêt contre les garde-corps à y = 2, y compris dans les modules d'angle |
| 9.8 | PASS | Entrée et sortie de 3 bâtiments (toit au-dessus), emplacements et ramassages libres, vue de dessus. Pas de capture d'intérieur |
| 9.9 | PASS | Idem, Lune, Mars, Mercure |
| 9.10 | PASS | Idem, Vénus et ceinture |
| 9.11 | PASS | Idem, Jupiter, Saturne, Uranus, Neptune |
| 9.12 | partiel | 570 répliques, 110 caractères max, 0 doublon, au moins 2 par PNJ, 0 défaut de sol ou de mur. Un seul PNJ solaire lu par E ; tableau des sources non refait : agent principal |
| 9.13 | partiel | Parcours de 9.1 non rejoué à l'identique ; quêtes rejouées, fps vus en 8.3 |
| 10.1 | PASS | Tous les modules initialisés, DevBridge répond, non-régression courte faite |
| 10.2 | PASS | `Config/Planets` requis seulement par `Shared/Systems` ; en Z, carte et atterrissage ne voient que Zelvaris |
| 10.3 | partiel | Chaque lieu affiche son système sans erreur ; empreintes différentes tant que les packages ne sont pas republiés : utilisateur |
| 10.4 | partiel | 4 profils v1 synthétiques migrés sans perte, v99 refusé. Profil v1 réel indisponible |
| 10.5 | partiel | 20 cycles identiques, gains refusés pendant la libération, échec DataStore : profil actif. Verrou d'un autre serveur non testable |
| 10.6 | PASS | Reçu pendant libération : `NotProcessedYet` puis une fois ; `test-zz-1` accordé en Z, rejoué en Z puis en S sans gain ; VIP gardé |
| 10.7 | partiel | Refus (à quai, à pied, Pionnier, loin, panne sèche) et 2 sauts réels réussis. Échec forcé à 3 tentatives et rafale pendant un départ non rejoués |
| 10.8 | partiel | Écran capturé au départ dans les deux sens ; console « arrival ready ». Écran d'arrivée et disparition après échec non vus |
| 10.9 | partiel | 1 aller-retour sur 3 : crédits, pièces, vaisseaux, améliorations, carburant, coque, quêtes et VIP identiques à chaque saut, consoles sans erreur du jeu |
| 10.10 | PASS | Stats des 2 vaisseaux ; `DEFAULT_SHIP` seulement dans ShipStats et les usages prévus (DataService profil neuf, repli ShipService) |
| 10.11 | partiel | 36 parts, 23 × 27,8 studs, vol, effets et caméra vus. Deux Odyssées côte à côte : 2 joueurs, utilisateur |
| 10.12 | PASS | Refus sans quête, sans crédits, mort, hors Terre, en vol ; débit unique sur 40 appels ; changement dans les deux sens ; avec l'Odyssée : Terre, Mars, plein, `mars_supply` livrée (+150) |
| 10.13 | PASS | Captures verrouillé, achetable, possédé ; clics réels Acheter, Choisir, livrée Nébuleuse (vue inférieure à 1366 × 768) |
| 10.14 | PASS | Invite et refus, départ accepté par E réel, point sur la carte et repère |
| 10.15 | PASS | Ids uniques, limites tenues, 3 astres à portée de base de l'Odyssée, tous sous l'autonomie au niveau 5 (55 000) ; paliers 1, 3, 4 non recalculés |
| 10.16 | PASS | Z : positions à 0 d'écart, diamètres lus, 150 astéroïdes, captures, coque qui baisse près de l'étoile (155 vers 124 en 3 s) |
| 10.17 | partiel | Z, 9 zones : atterrissage, descente, décollage, filet, bâtiments visités, bords, emplacements libres. Aucun donneur de quêtes dans le jeu actuel (anomalie 1) : après republication |
| 10.18 | partiel | Idem 10.17 |
| 10.19 | PASS | Z : carte Zelvaris, Frimaze refusée puis acceptée, remorquage à Volutaire (80 crédits), journal « Dans un autre système : Système solaire ». Orphelin et remorquage sans crédits non rejoués |
| 10.20 | partiel | 36 quêtes locales de Zelvaris jouées (12.21 et 12.22). Quêtes de trajet hors fil rouge et refus d'autonomie non rejoués ici ; en jeu en Z après republication |
| 10.21 | PASS (cité) | Fil rouge joué aujourd'hui (5 chapitres, 12.28) |
| 10.22 | partiel | Z : 4 568 parts, 244 dans l'espace ; fps cités (12.29). Durée du saut non mesurée, empreintes différentes |
| 11.1 | partiel | Données `Config/` conformes au Journal ; modèle non relancé : agent principal |
| 11.2 | partiel | Les 5 boucles chronométrées ne sont pas rejouées (15 quêtes chronométrées aujourd'hui en 12.27) |
| 11.3 | PASS (cité) | Économie, coûts et récompenses conformes au Journal ; 12.28 |
| 11.4 | PASS (cité) | Odyssée 10 000, coefficient 1,4 ; 12.28 |
| 11.5 | PASS (cité) | VIP 1,15, packs 300 / 1500 / 4500 ; 12.28 |
| 11.6 | PASS (cité) | 12.28 et 12.29 |
| 11.7 | PASS | Ce récapitulatif, 0 FAIL |
| 12.1 | partiel | La mesure « avant » et l'essai de charge ne sont pas rejouables ; `zoneReport` des 10 zones vu |
| 12.2 | partiel | Mars : W, D, Shift 3 à 5 s, position serveur inchangée (1,5e-6) ; vitesse et `PivotTo` client sans effet. Souris non simulée ; Terre et Jupiter non refaits |
| 12.3 | partiel | Espace, Terre, Mars, espace : valeurs distinctes et retour identique. Ratio d'ombre non remesuré, profil ajouté non testable, réapparition et remorquage non relus |
| 12.4 | partiel | 10 profils solaires lus, tous différents. Captures d'ombre et d'intérieur non refaites ; les 9 de Zelvaris attendent la republication |
| 12.5 | PASS | E réels sur Dubois et Sofiane, chacun ses quêtes ; mauvais PNJ, loin, autre zone, en pilotant : refusés. Ajout par config non rejoué |
| 12.6 | PASS | collect, scan, carry terminées ; analyse interrompue repart (5,8 s) ; mauvais PNJ et distance refusés ; reprise après relance. Signalement d'erreurs de config non rejoué |
| 12.7 | PASS | E réel ouvre le panneau ; sans défi, trop rapide, fausse, réutilisée, hors de portée, autre quête refusées ; réussite +90 et 1 pièce ; quêtes `engine`, `fuelLeak`, `navigation` terminées |
| 12.8 | PASS | Repères PNJ, analyse, ramassage ; « ! » ; disparaît à la fin, à l'abandon, à bord, panneau ouvert |
| 12.9 | PASS | 16 puis 28 puis 16 studs/s ; montée à bord, carte, réapparition ; bords tenus en courant et sautant |
| 12.10 | PASS | Mars : 567 parts, 15 bâtiments dont 3, 15 PNJ, 0 défaut, 3 entrées-sorties, 4 quarts atteignables, vue de dessus |
| 12.11 | PASS | Terre : 585 parts, 14 / 4, idem ; tutoriel rejoué |
| 12.12 | PASS | Lune 583 (14 / 4), Mercure 551 (13 / 3), idem |
| 12.13 | PASS | Vénus 581 (16 / 4), ceinture 549 (15 / 5), idem |
| 12.14 | PASS | Jupiter 583 et Saturne 577 (12 / 4), idem |
| 12.15 | PASS | Uranus 577 et Neptune 582 (11 / 3), idem |
| 12.16 | partiel | Z : Ondrelle 498, Nacrine 478, Sirocelle 478 parts ; 13 ou 14 bâtiments, au moins 3 par quart, 0 défaut, entrées-sorties à pied. Comptes PNJ et points d'après la nouvelle config non vus en jeu : après republication |
| 12.17 | partiel | Ignavelle 506, Ceinture des Éclats 469, Cristavel 472 ; idem |
| 12.18 | partiel | Tessèle 469, Volutaire 482, Frimaze 472 ; idem |
| 12.19 | PASS | 24 quêtes locales terminées par les remotes, récompenses exactes (avec téléportation) |
| 12.20 | PASS | 21 quêtes locales, idem |
| 12.21 | PASS (cité) | Quêtes locales de Zelvaris jouées aujourd'hui, récompenses exactes (36 avec 12.22) |
| 12.22 | PASS (cité) | Idem |
| 12.23 | PASS | 15 PNJ par zone solaire, aucun défaut de sol, de mur ou d'emplacement, 0 doublon. Lecture par quartier et sources non rejouées |
| 12.24 | PASS (cité) | 135 PNJ, 36 lus (agent principal) ; en Z après republication |
| 12.25 | PASS | `building_kit.fbx` et image présents et regardés, demande d'import dans ROADMAP.md ; triangles selon le Journal |
| 12.27 | PASS (cité) | 15 quêtes chronométrées |
| 12.28 | PASS (cité) | Deux fils rouges (8 et 5 chapitres) et 76 quêtes locales |
| 12.29 | PASS (cité) | fps des deux lieux |

### Cases en attente
- **12.26** : import du kit par l'utilisateur.
- **Republication des packages** par l'utilisateur : ensuite, revérifier en Z 10.3, 10.17, 10.18, 10.20, 10.22, 12.4 et 12.16 à 12.18.

### Anomalies

1. **Zelvaris sans donneur de quêtes dans l'état actuel (élevée si publié tel quel).**
   - Où : Z, `[QuestController] Init (0 quest givers)` à l'arrivée. 27 PNJ d'ambiance, aucun modèle donneur dans `Workspace.Surfaces`.
   - Cause probable (déduite, non vérifiée dans le code de Z) : le monde a suivi la case 12.5 (modèles `QuestGiver` retirés) mais le code de Z est ancien (`npcName` encore présent dans `Config/Planets`).
   - Reproduire : sauter vers Zelvaris et lire la console.
   - Conséquence : aucune quête à prendre en Zelvaris avant la republication. Ne pas publier le jeu avant.

2. **Espace éjecte le pilote d'un vaisseau posé (faible).**
   - Où : S, station de la Terre, reproduit 3 fois. Console : `[ShipService] Nints02 left the pilot seat`.
   - Reproduire : F sur le vaisseau posé, puis Espace.
   - La Vérif de 1.3 (en vol) passe, mais cela contredit CLAUDE.md (« La touche Espace n'éjecte pas le pilote »).

3. **Ceinture, filet sous la roche (faible, connue depuis la phase 11).** Personnage placé sous la zone : à hauteur relative 0,1 après 1 s, au lieu de la station.

4. **Outil de test seulement (faible).** `giveShip` pendant un pilotage dans l'espace remplace le vaisseau et laisse le personnage tomber dans le vide.

### Console
Aucun warning ni erreur de nos scripts dans les relevés faits. Les erreurs `AssistantCommand` et le message « changed camera type » viennent de mes propres scripts et captures. Les warnings provoqués (échec DataStore simulé, profil v99) sont attendus.

## Rejoué ensuite par l'agent principal (2026-12-23, lieu solaire)

| Case | Bilan | Preuve |
|---|---|---|
| 1.3 (anomalie 2) | régression 1.3 corrigée | Cause : posé, le serveur simule le personnage, et l'état « saut désactivé » réglé par le client n'est pas répliqué (Jumping `false` côté client, `true` côté serveur). `ShipService` le règle désormais aussi. Rejoué : 3 appuis sur Espace, posé sur la Terre → toujours assis ; de même sur Jupiter après un vrai atterrissage, avec l'Odyssée comme avec le Pionnier, et en vol ; F descend ; saut à pied de 7,3 studs ; saut rétabli après la mort du pilote et après un changement de vaisseau à bord. Revue : 0 bloquant, 1 commentaire complété |
| 10.7 | complet | PlaceId 1 : 3 essais, message « Saut interrompu… », profil repris (+7 crédits accordés après), vaisseau rendu au pilote puis posé sur Jupiter ; 30 `RequestJump` pendant le saut : aucun autre saut lancé |
| 10.8 | complet | écran affiché, puis retiré 3,4 s plus tard, après l'échec du saut |
| 11.1 | complet | `tools/progression_model.luau` relancé pour 12.27 et 12.28 : sans quête locale, Neptune en 3 h 42 et second système en 3 h 01, comme en 11.6 |
| 12.2 | Terre et Jupiter faits | touches 5 s : 0 et 5e-7 stud d'écart côté serveur ; vitesse de 200 et `PivotTo` de 300 studs côté client : vaisseau revenu à 0,000 en 1 s ; E → orbite et commandes rendues |
| 12.3 | remorquage et réapparition faits | Mars dans les deux cas : Ambient 0,48 / 0,41 / 0,37, Brightness 2,30 ; Jupiter et espace distincts |

## Partiels restants : ce qui manque, et qui peut le tester

| Case | Ce qui manque | Qui |
|---|---|---|
| 1.4, 12.2 | la souris verrouillée, que le MCP ne simule pas (1.4 testée à la main par l'utilisateur) ; pour 12.2, les essais après un plein, une réparation et une remontée (faits le jour de la case, Journal) | utilisateur ; agent principal |
| 7.4 | un achat de test (petit pack déjà acheté le 2026-12-22 ; les autres produits n'ont pas d'ID) | utilisateur |
| 8.1, 10.11 | deux joueurs à la fois (8.1 faite par `StudioTestService` et deux Odyssées mesurées côte à côte le 2026-12-22, Journal) | utilisateur, ou agent principal par script |
| 9.1, 9.13, 12.1 | mesures « avant » : l'état d'alors n'existe plus. La mesure actuelle est en 12.29 | personne : non rejouables |
| 9.12 | tableau « fait — source » (affiché le jour de la case) et une réplique lue dans chaque zone | agent principal |
| 10.3, 10.17, 10.18, 10.20, 10.22 | le second lieu avec le code de la phase 12 | agent principal, après la republication par l'utilisateur |
| 10.4 | un vrai profil v1 : il n'en reste plus (13 relus sans écart en phase 11) | personne : non rejouable |
| 10.5 | un verrou tenu par un autre serveur (simulé le jour de la case) | agent principal |
| 10.9 | 2 allers-retours sur 3 (3 faits le 2026-12-22, 1 aujourd'hui) | agent principal, après la republication |
| 11.2 | les 5 boucles de vol ne sont pas rechronométrées ; écart avec le modèle recalculé : 8,6 % au plus | agent principal |
| 12.3, 12.4 | rapport ombre / lumière et profil ajouté par la seule config (faits le jour des cases, Journal) ; les 9 zones de Zelvaris en jeu | agent principal, après la republication |
| 12.16, 12.17, 12.18 | les PNJ et les points des quêtes locales vus dans le second lieu (déjà joués dans le lieu solaire forcé à Zelvaris : 36 quêtes, 135 PNJ) | agent principal, après la republication |

## Suite donnée aux anomalies
- **1 (Zelvaris sans donneur de quêtes)** : confirmée. Le code du second lieu lit encore `npcName` dans `Config/Planets`. Seule la republication des packages la règle ; elle est dans « Demandes à l'utilisateur ». **Ne pas publier le jeu avant.**
- **2 (Espace éjecte le pilote posé)** : corrigée, voir plus haut.
- **3 (filet sous la roche de la ceinture)** : placement artificiel, connu depuis la phase 11 ; une chute normale n'entre pas dans la roche. Laissée telle quelle.
- **4 (`giveShip` en vol)** : commande de test seulement. Laissée telle quelle.
