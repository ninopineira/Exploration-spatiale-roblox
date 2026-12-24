# Non-régression complète (case 14.16, 2026-12-24)

Rapport de `playtest-verifier` dans le lieu solaire, et contrôles de l'agent principal. Zelvaris n'a pas été ouvert : il garde l'ancien code jusqu'à la republication des packages.

**Bilan : 119 PASS (dont 33 cités), 33 partiels, 0 FAIL**, sur les 152 cases cochées.

- « cité » : preuve reprise du Journal ou d'un rapport antérieur, sur un objet que la phase 14 n'a pas touché.
- « Demande » : « Valider le rendu de la Terre en jeu, sur PC et sur téléphone », dans `ROADMAP.md`. Après la republication, l'agent principal refera les contrôles de Zelvaris.
- « personne » : mesure « avant » ou état d'origine qui n'existe plus. La preuve du jour de la case reste dans le Journal.

## Revue de code

`luau-reviewer` : **0 bloquant**, 2 points à corriger, 7 mineurs. Tout est corrigé, sauf l'influence de la lumière et le fondu des particules, qui restent écrits dans `EffectsController`. Un mineur demandait un contrôle : le lac revient à l'identique après la Lune, l'espace et Mars (2 220 cellules, même empreinte de l'eau et du sol).

- `EffectsController` : une famille d'ambiance inconnue est signalée sans bloquer ; l'herbe du terrain est lue une fois le jeu chargé.
- `NpcService` : une pièce d'apparence fautive n'empêche plus de placer le PNJ.
- `LightingController` : prise en charge des nuages retirée, plus aucun profil n'en a.

## Contrôles de la phase 14

| Contrôle | Mesure |
|---|---|
| Empreintes des 9 autres zones | identiques à 14.1 : AsteroidBelt 935b67f2, Jupiter 558b74ab, Mars dcbb2c68, Mercury c53bd08f, Moon 31974d23, Neptune 24580ca7, Saturn d6665c73, Uranus ef477d16, Venus ed6cd6b8 |
| `zone_check` | aucun défaut sur les 10 zones ; Terre : 14 bâtiments dont 4 visitables, 15 PNJ dont 4 donneurs |
| Éclairage de l'espace, de la Lune et de Mars | identique à 14.1 |
| Parts | Terre 597 (600 au plus), lieu 6 114 (6 500 au plus) |
| Terrain | 2 220 cellules, 0 quand une autre zone est affichée |
| Console | aucune erreur ni alerte inattendue de nos scripts |

## Cases

| Case | Résultat | Preuve |
|---|---|---|
| 0.1 | PASS | Services et contrôleurs « Init », « Server ready (system Solar) » |
| 0.2 | PASS | « [Net] 23 remotes ready » |
| 0.3 | PASS | 21 astres, 142 quêtes, 285 PNJ, 152 points, 0 id en double, diamètre max 2000, distance max 14 499, `requiredRange` solaires = 2 x distance arrondie |
| 0.4 | PASS | Streaming false, -50000, gravité 196,2, mouselock false, LandscapeSensor, pas d'Atmosphere, FogEnd 1e6, ping = pong |
| 1.1 | PASS | Pionnier 20 parts, 0 script, capture |
| 1.2 | PASS | `Ship_12219663402` apparu ; owner nil posé, joueur en vol |
| 1.3 | PASS | F monte, Espace laisse assis (posé et en vol) |
| 1.4 | partiel | Z, Q, D, S réels (0 à 50 u/s, roulis), vitesse forcée 428 ramenée sous 193. Manque la souris verrouillée : utilisateur |
| 1.5 | PASS | Boost 82 à 100 u/s, carburant environ 2,3 contre 0,5 par 0,5 s |
| 1.6 | PASS | Distance 27, champ 75 en vol, 70 à pied |
| 1.7 | PASS | HUD vitesse, carburant, coque qui changent (captures) |
| 2.0 | PASS | 69 scripts balayés ; `SeatPart` dans ShipController, plus les usages serveur et WalkController déjà connus |
| 2.1 | PASS | Capture : skybox, un seul Soleil |
| 2.2 | PASS | Saturne et ses anneaux visibles à 8 236 studs ; limites contrôlées en 0.3 |
| 2.3 | PASS | 300 astéroïdes ; impact -2 de coque, rien de plus 0,3 s après |
| 2.4 | PASS | 10 zones affichées |
| 2.5 | PASS | E décolle et atterrit, F refusé dans l'espace, pilote tué près de Mars : vaisseau ramené sur Mars |
| 2.6 | PASS | « Mars — 2 628 studs », distance qui change |
| 2.7 | PASS | « Hors de portée — Neptune » (capture), « refused on Neptune: range 6000 < 30400 », puis posé avec 33 000 |
| 2.8 | PASS | Atterrissage sur les 10 zones, listé en console |
| 3.1 | PASS | Profil v2 lu |
| 3.2 | PASS | 134 crédits conservés après relance, puis remis à 127 |
| 3.3 | PASS | Dépense de 100 000 refusée |
| 3.4 | PASS | Clic réel Moteur : -200, MaxSpeed 57,5 sans réapparition |
| 3.5 | PASS | Atelier ouvert par B, achat par clic |
| 3.6 | PASS | Panne sèche immobile, T : 127 à 47 (-80), carburant 30 ; plein -23 |
| 4.1 | PASS | 4 pannes forcées, et pannes naturelles observées |
| 4.2 | PASS | MaxSpeed 50 à 30, coque 95/84/71, brouillage 400, FuelPerStud 0,02 à 0,036, Soleil 100 à 75,5 en 3 s. Plafond d'impact rapide : cité |
| 4.3 | PASS | « PANNE : Moteur · Coque [H] Réparer » |
| 4.4 | PASS | Minutage 3/3, fils par clics réels en 12,8 s ; 3 réussites forgées refusées |
| 4.5 | PASS | « Pièces manquantes », puis pièce consommée (1 à 0) |
| 4.6 | PASS | Coque 0 : -150, reconstruit sur Terre, 240/240 |
| 5.1 | PASS | `visit_moon` terminée à l'atterrissage, +115 |
| 5.2 | PASS | E réel sur Dubois, dialogue, Accepter (capture) |
| 5.3 | PASS | Journal J ; « Suivre » change la destination |
| 5.4 | PASS cité | Échantillon rejoué : `mars_supply` +150, `visit_moon` |
| 5.5 | PASS cité | Non rejouée ; 142 quêtes chargées, non-régression 13.15 |
| 5.6 | PASS cité | Seul le chapitre 1 rejoué |
| 6.1 | PASS | Capture de la carte (visités, verrouillés, joueur) |
| 6.2 | PASS | Profil neuf : talk, board, takeOff, land, upgrade, « finished the tutorial » ; profil existant : aucun |
| 6.3 | PASS | 10 AudioPlayers, « all sounds loaded », `engine` et `boost` IsPlaying ; alarme et atterrissage : cités |
| 6.4 | PASS | Traînées, flammes, boost, étincelles, fumée actifs au bon moment ; fondu : cité |
| 6.5 | PASS | Aucun Color3, Font.new ni Enum.Font hors Config |
| 7.1 | PASS | 6 produits, 2 passes, équivalents en temps de jeu lus |
| 7.2 | PASS | Sauvegarde en échec : `NotProcessedYet` sans gain ; nouveau reçu +300 une fois ; rejeu sans gain ; produit inconnu refusé. `PurchaseGranted` sur sauvegarde réussie : cité |
| 7.3 | PASS | `setGamePass` vip bascule l'attribut ; récompense x1,15 |
| 7.4 | partiel | Onglet Boutique capturé. Manque un achat réel : utilisateur (fait le 2026-12-22) |
| 8.1 | partiel | Deux clients impossibles ici : utilisateur, ou agent principal par script |
| 8.2 | PASS | 13 remotes abusés (achats, plein, remorquage, livrée, quêtes, réparations) : tout refusé ; « Trop de demandes » |
| 8.3 | PASS | 120 s de vol : 43,1 i/s, p99 27,4 ms, instances 7736 à 7739, mémoire 3071 à 3088 Mo, aucun warning. Qualité 21, voir anomalie 1 |
| 8.4 | PASS | Ce récapitulatif |
| 9.1 | partiel | Mesure « avant » non rejouable : personne |
| 9.2 | PASS | Abandonner puis Confirmer (clics réels), crédits et pièces inchangés ; un seul type rejoué, les autres cités |
| 9.3 | PASS | Coque 40 puis atterrissage : 100/100, solde 127 inchangé ; volet relance : cité |
| 9.4 | PASS | 10 zones : vaisseau 0,05 à 0,30 s, personnage 0,06 à 0,18 s, crédits et carburant inchangés |
| 9.5 | PASS | E réel et toucher : réplique affichée ; ajout par config seule : cité |
| 9.6 | PASS | Terre : 16 marches avec sauts vers le bord, toutes arrêtées (324 à 329 studs). Autres zones au sol : empreintes identiques, cité |
| 9.7 | PASS cité | Stations non parcourues ; empreintes identiques |
| 9.8 | PASS | Terre : 4 visitables traversés à pied, entrée et sortie |
| 9.9 | PASS cité | Empreintes identiques, `ZoneCheck` sans défaut |
| 9.10 | PASS cité | Idem |
| 9.11 | PASS cité | Idem |
| 9.12 | PASS cité | 570 répliques, 110 caractères au plus, 0 doublon, 15 PNJ par zone ; tableau des sources cité |
| 9.13 | partiel | Parcours d'origine non rejouable : personne |
| 10.1 | PASS | Tous les modules initialisés, DevBridge répond |
| 10.2 | PASS | `Config/Planets` requis par `Systems` seul ; forcé Zelvaris : 10 astres, Land(Moon) refusé. Carte du système forcé : citée (anomalie 2) |
| 10.3 | partiel | Code des deux lieux différent jusqu'à la republication (Demande) |
| 10.4 | partiel | v1 synthétique migré sans perte, v99 refusé ; pas de vrai profil v1 : personne |
| 10.5 | PASS cité | 5 cycles sur 5 identiques, gains refusés pendant la libération, sauvegarde en échec = pas de saut ; 20 cycles et verrou étranger cités |
| 10.6 | partiel | Reçu pendant la libération refusé ; partie « autre lieu » : attend la Demande |
| 10.7 | PASS | PlaceId 1 : 3 tentatives, annulé, profil repris et sauvegardé ; refus à pied ; rafale : citée |
| 10.8 | partiel | « jump screen shown/closed » en console ; écran d'arrivée non vu : attend la Demande |
| 10.9 | partiel | Allers-retours réels : attend la Demande, puis agent principal |
| 10.10 | PASS | Pionnier autonomie 6000 ; Odyssée 70 u/s, coque 160, 10 000, et 55 000 au réservoir 5 |
| 10.11 | partiel | Odyssée pilotée (24,9 x 27,4) ; deux vaisseaux côte à côte à deux joueurs : utilisateur |
| 10.12 | PASS cité | Changement de vaisseau rejoué (stats, HUD) ; achat cité (Odyssée déjà possédée) |
| 10.13 | PASS | Onglet Hangar capturé, « Choisir » par clic réel, livrée portée ; états verrouillé et achetable cités |
| 10.14 | PASS | Refus : Pionnier, à pied, trop loin (message capturé) ; invite de saut ; Odyssée acceptée jusqu'à la sauvegarde (en échec voulu : « cancelled ») ; point sur la carte |
| 10.15 | PASS | Ids uniques ; Ondrelle, Nacrine, Sirocelle au niveau 0 ; max Frimaze 40 300 pour 55 000 au niveau 5 |
| 10.16 | partiel | Second lieu (Demande) ; comparaison de captures : agent principal |
| 10.17 | partiel | Second lieu : attend la Demande |
| 10.18 | partiel | Idem |
| 10.19 | partiel | Idem (lieu solaire forcé : seul `Systems` vérifié) |
| 10.20 | partiel | Attend la Demande ; dernière preuve : 13.15, 66 quêtes sur 66 |
| 10.21 | partiel | Attend la Demande |
| 10.22 | partiel | Attend la Demande |
| 11.1 | PASS cité | Modèle relancé en 12.27 et 12.28 |
| 11.2 | PASS cité | Boucles chronométrées le jour de la case |
| 11.3 | PASS cité | 12.28 |
| 11.4 | PASS cité | 12.28 |
| 11.5 | PASS cité | 12.28 |
| 11.6 | PASS cité | 12.28, 12.29 |
| 11.7 | PASS cité | `docs/non-regression-phase-11.md` |
| 12.1 | partiel | `zoneReport` donne les 10 zones ; mesures « avant » non rejouables : personne |
| 12.2 | partiel | Mars et Jupiter : W, D, Shift 4 s, position inchangée, owner nil ; `PivotTo` client annulé (Terre, Neptune : 0,00). Manque la souris : utilisateur |
| 12.3 | PASS cité | Espace, Terre, Mars distincts et retour identique ; ratio d'ombre et profil ajouté cités |
| 12.4 | partiel | 10 profils solaires tous distincts ; Zelvaris en jeu : attend la Demande |
| 12.5 | PASS | E réel, donneur loin refusé (« Approchez-vous du donneur de quêtes. »), sans quête : réplique |
| 12.6 | PASS | scan interrompu recommencé puis +115 ; collect +115 ; carry aux deux PNJ par E +57 ; mauvais PNJ : cité |
| 12.7 | PASS | 3 installations réparées (minutage), +69 et 1 pièce ; forgés refusés ; fils sur installation : cité |
| 12.8 | PASS | « walk marker on earth_rain_flasks step 1 à 3 », « ! » vus, masqués à bord |
| 12.9 | PASS | Shift réel : 16, 28, 16 studs/s |
| 12.10 | PASS | Mars : 567 parts, 15 bâtiments dont 3 visitables, 15 PNJ, 0 défaut ; marche citée |
| 12.11 | PASS | Terre : bâtiments, PNJ, 4 visitables, tutoriel rejoué |
| 12.12 | PASS cité | Empreintes identiques, `ZoneCheck` sans défaut |
| 12.13 | PASS cité | Idem |
| 12.14 | PASS cité | Idem |
| 12.15 | PASS cité | Idem |
| 12.16 | partiel | Second lieu : attend la Demande |
| 12.17 | partiel | Idem |
| 12.18 | partiel | Idem |
| 12.19 | PASS | 4 quêtes de la Terre terminées, récompenses exactes (x1,15) ; les autres citées |
| 12.20 | PASS cité | Non rejouées |
| 12.21 | partiel | Attend la Demande |
| 12.22 | partiel | Idem |
| 12.23 | PASS | 15 PNJ par zone, 4 donneurs, 0 doublon, 0 défaut ; sources citées |
| 12.24 | partiel | Attend la Demande |
| 12.25 | PASS | `C:\Projets\Jeu_roblox\assets\blender\building_kit.fbx` et l'aperçu présents |
| 12.27 | PASS cité | Chronos du jour de la case |
| 12.28 | PASS cité | Modèle du jour de la case |
| 12.29 | PASS cité | Mesures du jour de la case |
| 12.30 | PASS cité | `docs/non-regression-phase-12.md` |
| 13.1 | PASS cité | Journal |
| 13.2 | PASS | Ni `GetMouseDelta`, `InputBegan` ni `IsKeyDown` ; contextes à pied, menu, mini-jeu observés ; 100 px = 25° : cité |
| 13.3 | PASS | `InputContext` et `InputBinding` créés par `InputController` seul ; B, J, M, E ouvrent et ferment |
| 13.4 | PASS | Crochets sur PC, noms d'action sans touche au tactile ; manette : citée |
| 13.5 | PASS cité | Manette réelle : utilisateur |
| 13.6 | partiel | A06 : HUD à pied, posé, en vol, aucun bouton sous 44 px ; iPad, portrait et `ui_check` non rejoués (agent principal), Zelvaris (Demande) |
| 13.7 | partiel | Vrais appuis Monter, Décoller, Atterrir ; joystick glissé (10 à 18 u/s). Glisser d'orientation et deux doigts : utilisateur sur téléphone |
| 13.8 | partiel | Invite touchée sur A06 (réplique), course au tactile 28 studs/s. `carry` et `fix` au doigt, manette : utilisateur |
| 13.9 | partiel | A06 : Atelier, carte, journal ouverts et fermés par vrais appuis. Hangar, Boutique, Livrées, défilement : utilisateur ou agent principal |
| 13.10 | PASS cité | R1, L1, B injectés rejoués ; focus : cité |
| 13.11 | PASS cité | Un appui tactile pris en compte (« Raté : on recommence »), réussite par action injectée |
| 13.12 | PASS | Étape 1 sans touche sur A06, 5 étapes au clavier ; textes tactiles des 5 lus ; manette : citée |
| 13.13 | partiel | Terre A06 qualité 1 : 73 appels, 35 226 triangles, 104,5 Mo, 60 i/s. 19 zones non rejouées (agent principal), vrai téléphone (utilisateur) |
| 13.14 | PASS cité | Journal |
| 13.15 | partiel | Empreintes des deux lieux et sauts : différentes ou impossibles jusqu'à la republication (Demande) |
| 14.1 | PASS | 6 vues relancées par `TestTools.photo`, vue 1 identique à `docs\captures\terre-apres\1-arrival.jpg` ; captures « avant » présentes |
| 14.2 | PASS cité | `docs/mesure-phase-14.md` et captures présents |
| 14.3 | PASS | `earth_kit.fbx`, `palette.png` présents ; une seule texture en jeu ; dimensions citées |
| 14.4 | PASS | `earth_props.fbx`, `earth_nature.fbx` ; les 14 modèles utilisés |
| 14.5 | PASS | 40 MeshParts, une texture (103905914862233), 0 script, aucun PackageLink relevé hors la racine `Assets` |
| 14.6 | PASS | Espace, Terre, Lune, Terre, espace : 5 objets `Zone…` sur la Terre seule, aucun doublon, idem lieu forcé Zelvaris et après remorquage, pas de Clouds. Réapparition et ratio d'ombre : cités |
| 14.7 | PASS | Marches vers le bord arrêtées ; lac : entrée en nage et sortie sur 4 côtés par `Humanoid:MoveTo` (tactile et manette non refaits) ; 3 600 rayons : cités |
| 14.8 | PASS | Concrete 46, Metal 12, Tarmac 1, Lawn 4 parts, aucune hors Terre, aucun remplacement de matériau de base ; 104,5 Mo ; raccords cités |
| 14.9 | PASS | 14 bâtiments, 4 visitables entrés et sortis, `carry` +57 et `fix` +69 ; façades et toucher cités |
| 14.10 | PASS | Copies : lampadaire 9, banc 6, caisse 10, antenne 6, panneau 4, barrière 8, arbres 15/16/9, buissons 8/9, rochers 6/6/4 ; emplacements sans défaut ; tutoriel rejoué |
| 14.11 | PASS | PC 40/s au point mesuré (150 au plus), tactile moitié (3,5/s pour 7) (60 au plus), 3 allumés au plus, 0 ailleurs ; intérieurs cités sauf la cantine (capturée) |
| 14.12 | PASS | 15 apparences distinctes sur 15, 133 parts de PNJ (105 ailleurs) ; alerte d'apparence inconnue : citée |
| 14.13 | PASS | 597 parts ; A06 Q1 : 73 appels, 35 226 triangles, 104,5 Mo, 60 i/s ; Q21 : Terre 39,8, Lune 38,3, Mars 37,3 ; écarts avec « avant » cités |
| 14.14 | PASS | 6 + 6 images et `docs\comparaison-terre.md` présents |
| 14.15 | PASS | Agent principal : valeurs relues dans le jeu, maison refaite avec le seul document puis supprimée (`docs/captures/essai-style-14.15.jpg`) |

## Remarques

1. **Images/s sur PC en qualité 21** : 37 à 44, sous les 55 visées, comme avant la phase (voir 13.15 : la carte graphique limite). 60 en qualité 10 et en émulation de téléphone.
2. **Texture de la pelouse** : la console répète « ContentId: rbxassetid://93762421219382 failed ». C'est un message de Roblox ; la pelouse s'affiche dans Studio. À regarder dans l'application Roblox (Demande).
3. **Carte sur téléphone** : à l'ouverture, « Point de saut » et « Mars » sont coupés en haut de la vue ; on les voit en faisant glisser. La phase 14 n'y a pas touché.
4. **Commande de test `setSystem`** : la carte, construite au démarrage, garde le système d'origine. Sans effet en jeu, un lieu ne change pas de système.
5. **Lac** : depuis un des 4 côtés, le personnage piloté par script s'est arrêté à 11,7 studs du centre visé, cause non établie ; il en est ressorti.
