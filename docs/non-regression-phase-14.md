# Non-régression complète (case 14.25, 2026-12-24)

Rapport de `playtest-verifier` dans le lieu solaire, et compléments de l'agent principal. Zelvaris n'a pas été ouvert : il garde l'ancien code jusqu'à la republication des packages. Ce rapport remplace celui de 14.16.

**Bilan sur 161 cases : 77 PASS rejoués, 36 PASS cités, 38 partiels, 10 remplacées, 0 FAIL.**

- « cité » : preuve reprise du Journal ou d'un rapport antérieur, sur un objet que la phase 14 n'a pas touché.
- « remplacée » : Vérif propre à l'ancien style low-poly.

## Revue de code

`luau-reviewer` : **0 bloquant, 0 à corriger, 5 mineurs**.

- Corrigés : commentaires périmés (NpcService, Flight) ; `ShipPbr` documenté et contrôlé (`earth_textures`) ; ordre des outils noté (`earth_terrain`) ; envois en double signalés (`npc_classic`).
- Non retenu : un `pcall` autour du retrait du terrain. Les tranches viennent des bornes de la zone, et aucune erreur n'est apparue.

## Contrôles

| Contrôle | Mesure |
|---|---|
| Empreintes des 9 autres zones | identiques à 14.1 |
| `zone_check` | 0 défaut sur les 10 zones |
| Parts | Terre 490 (600 au plus), lieu 6 007 (6 500 au plus) |
| Terrain, Terre puis Lune puis Terre | 157 296 cellules dont 708 d'eau (bords partiels compris), 0 depuis la Lune, même empreinte f86513f0 au retour |
| Console | aucune erreur de nos scripts ; seuls les messages « ContentId » de Roblox |
| **Mémoire des textures, téléphone émulé** | 145,5 Mo dans un Studio relancé, pour 150 permis (la longue séance précédente affichait 129 à 194,9 Mo) |

## Compléments de l'agent principal

- 14.22 : quête `carry` terminée au doigt (A06) puis au clavier, +57 crédits à chaque fois.
- 14.20 : saut aller-retour réussi avec l'Odyssée, refusé avec le Pionnier, avant ce rapport.
- 14.21 et 14.23 : leurs captures sont celles du dossier `14.22`, prises une fois tout le décor en place.
- 14.18 : trajets au tactile et à la manette simulés par les actions du jeu ; un vrai appareil reste à essayer.

## Cases

| Case | Résultat | Preuve courte |
|---|---|---|
| 0.1 | PASS | Services et contrôleurs « Init », « Server ready (system Solar) » |
| 0.2 | PASS | « 23 remotes ready » |
| 0.3 | PASS | 21 astres, 142 quêtes, 285 PNJ, 152 points, 0 id en double, diamètre max 2 000, distance max 14 500 |
| 0.4 | PASS | Streaming false, -50000, gravité 196,2, mouselock false, LandscapeSensor, pas d'Atmosphere, FogEnd 1e6, ping = pong |
| 1.1 | PASS | Nouveau Pionnier : 30 parts, 0 script, masse 338,26, 14 x 5,5 x 20, 1 assembly |
| 1.2 | PASS | Vaisseau apparu, owner nil posé, joueur en vol |
| 1.3 | PASS | F monte, Espace laisse assis (posé et en vol) |
| 1.4 | partiel | W à 57,5, D roulis -91°, S arrête, 428 ramené à 57,5. Souris non simulable |
| 1.5 | PASS | Boost 115 à 121, carburant 1,2/s puis environ 7/s |
| 1.6 | PASS | Caméra Scriptable, distance 26,9, champ 75 |
| 1.7 | PASS | HUD vitesse, carburant, coque qui changent (captures) |
| 2.0 | PASS | 69 scripts balayés : `SeatPart` dans ShipService, ShipController, ZoneService, WalkController (usages connus) |
| 2.1 | PASS | Capture : skybox, un seul Soleil |
| 2.2 | PASS cité | Config inchangée ; anneaux de Saturne visibles en vol |
| 2.3 | PASS | 300 astéroïdes, impacts -4,2 à -5,8 |
| 2.4 | PASS | 10 zones affichées et posées |
| 2.5 | PASS | E décolle et atterrit, F sans effet dans l'espace, pilote tué : vaisseau ramené sur une station |
| 2.6 | PASS | « Vénus — 1 656 puis 1 221 studs » |
| 2.7 | PASS | « Hors de portée — Neptune », « refused 10000 < 30400 », puis posé avec 55 000 |
| 2.8 | PASS | E sur les 10 astres depuis l'espace, chacun posé |
| 3.1 | PASS | Profil v2 lu |
| 3.2 | PASS | 669 crédits conservés après relance, puis remis à 662 |
| 3.3 | PASS | Dépense de 100 000 refusée |
| 3.4 | PASS | Coque niv. 2 par clic, HullMax 125 à 150 sans réapparition |
| 3.5 | PASS | Atelier par B, achats par clic |
| 3.6 | PASS | Plein 13 ; panne sèche immobile ; T : -80, posé sur Vénus, carburant 30 |
| 4.1 | PASS | 4 pannes forcées, une panne naturelle observée |
| 4.2 | PASS | MaxSpeed 57,5 à 34,5, FuelPerStud 0,02 à 0,036, brèche, brouillage, Soleil 86,6 à 66,2 en 3 s |
| 4.3 | PASS | « PANNE : Moteur · Carburant · Coque · Navigation [H] Réparer » |
| 4.4 | PASS | Fils par clics réels, minutage réussi ; réponses forgées, trop rapides et réutilisées refusées |
| 4.5 | PASS | « Pièces manquantes », puis pièce consommée et rachetée |
| 4.6 | PASS | Coque 0 : -150, reconstruit à la dernière station, 240/240, pannes effacées, carburant 30 |
| 5.1 | PASS | `visit_moon` terminée à l'atterrissage, +115 |
| 5.2 | PASS | E réel sur Dubois, dialogue, Accepter par clic |
| 5.3 | PASS | Journal J, quête suivie, bouton « Suivie » |
| 5.4 | PASS cité | `mars_supply` +150 rejouée |
| 5.5 | PASS cité | 142 quêtes chargées |
| 5.6 | PASS cité | Seul le chapitre 1 rejoué |
| 6.1 | PASS | Carte sur PC et A06 |
| 6.2 | PASS | Profil remis à neuf : talk, board, takeOff, land, upgrade, « finished the tutorial » |
| 6.3 | PASS | 10 AudioPlayers, « all sounds loaded », moteur et boost actifs |
| 6.4 | PASS | Traînées, flammes, boost, étincelles, fumée |
| 6.5 | PASS | Aucun Color3 ni police hors Config |
| 7.1 | PASS | 6 produits, 2 passes, équivalents lus |
| 7.2 | PASS | Sauvegarde en échec : NotProcessedYet ; reçu pendant une libération et produit inconnu : NotProcessedYet. Succès : cité |
| 7.3 | PASS | vip coupé : +30 ; actif : +150 (x1,15) |
| 7.4 | partiel | Boutique capturée ; achat réel : utilisateur |
| 8.1 | partiel | Deux clients impossibles ici |
| 8.2 | PASS | RemoteFunctions et RemoteEvents saturés d'arguments invalides : tout refusé, aucune erreur |
| 8.3 | PASS | 110 s de vol : 60 i/s, p99 18,3 ms, instances stables à 71 459 |
| 8.4 | PASS | Ce récapitulatif |
| 9.1 | partiel | Mesure « avant » disparue : personne |
| 9.2 | PASS | Abandon confirmé par clics, crédits et pièces inchangés |
| 9.3 | PASS | Coque 60 à 125 à l'atterrissage, crédits inchangés |
| 9.4 | PASS | 10 zones : vaisseau 0,25 à 0,28 s, personnage 0,13 à 0,19 s, rien de perdu |
| 9.5 | PASS | Réplique d'Amadou par E |
| 9.6 | PASS | Terre : 40 marches avec sauts, rayon max 341, aucune chute. Autres zones : empreintes |
| 9.7 | PASS cité | Empreintes identiques |
| 9.8 | PASS | 4 bâtiments visitables : entrée et sortie à pied |
| 9.9 | PASS cité | Empreintes, `zone_check` 0 défaut |
| 9.10 | PASS cité | Idem |
| 9.11 | PASS cité | Idem |
| 9.12 | PASS cité | 570 répliques, 110 caractères au plus, 0 doublon |
| 9.13 | partiel | Parcours d'origine non rejouable |
| 10.1 | PASS | Modules initialisés, DevBridge répond |
| 10.2 | PASS cité | `Config/Planets` requis par `Systems` seul (rejoué) ; forçage Zelvaris cité |
| 10.3 | partiel | Code des deux lieux différent jusqu'à la republication |
| 10.4 | partiel | v1 synthétique migré, idempotent ; aucun vrai profil v1 |
| 10.5 | PASS | 20 cycles identiques, gains refusés pendant la libération ; verrou d'un autre serveur attendu puis session non sauvegardée |
| 10.6 | partiel | Reçu pendant la libération refusé ; partie « autre lieu » non testable |
| 10.7 | PASS | PlaceId 1 : 3 tentatives, annulé, profil repris ; refus à pied, trop loin, panne sèche ; rafale de 30 sans effet |
| 10.8 | partiel | Écran de saut capturé ; écran d'arrivée : second lieu |
| 10.9 | partiel | Allers-retours réels : second lieu |
| 10.10 | PASS | Pionnier 6 000 ; Odyssée 80,5 (améliorée), 10 000, 33 000 puis 55 000 avec réservoir |
| 10.11 | partiel | Odyssée pilotée (24,9 x 27,4) ; deux joueurs : utilisateur |
| 10.12 | PASS cité | Changement de vaisseau rejoué ; achat cité |
| 10.13 | PASS | Onglet Hangar, « Choisir » par clic, stats et livrée |
| 10.14 | PASS | Invite de saut avec l'Odyssée ; refus du Pionnier (message capturé) |
| 10.15 | PASS cité | 0 id en double |
| 10.16 | partiel | Second lieu |
| 10.17 | partiel | Second lieu |
| 10.18 | partiel | Second lieu |
| 10.19 | partiel | Second lieu |
| 10.20 | partiel | Second lieu ; dernière preuve 13.15 |
| 10.21 | partiel | Second lieu |
| 10.22 | partiel | Second lieu |
| 11.1 à 11.7 (7 cases) | 11.1 PASS cité, 11.2 PASS cité, 11.3 PASS cité, 11.4 PASS cité, 11.5 PASS cité, 11.6 PASS cité, 11.7 PASS cité | Économie inchangée : Journal, 12.27 à 12.29, `docs/non-regression-phase-11.md` |
| 12.1 | partiel | `zoneReport` des 10 zones ; « avant » disparu |
| 12.2 | partiel | Terre : W, D, Shift sans mouvement, PivotTo client annulé, owner nil. Souris : utilisateur |
| 12.3 | PASS | Ambiances distinctes sur les 10 zones et l'espace ; ratio d'ombre cité |
| 12.4 | partiel | Zelvaris : second lieu |
| 12.5 | PASS | Donneur loin refusé, E réel, PNJ sans quête : réplique |
| 12.6 | PASS | scan interrompu puis +115 ; collect +115 ; carry +57 (E réel) ; remise de loin refusée |
| 12.7 | PASS | 3 installations au minutage, +69 et 1 pièce ; réparation de loin refusée |
| 12.8 | PASS | Repères d'étape, « ! » des donneurs, rappel de la quête suivie |
| 12.9 | PASS | Shift réel : WalkSpeed 28, 28,0 studs/s mesurés ; 16 sans Shift |
| 12.10 | PASS | Mars : 567 parts, 0 défaut ; marche citée |
| 12.11 | PASS | Terre : 14 bâtiments, 15 PNJ, 4 visitables, tutoriel rejoué |
| 12.12 | PASS cité | Empreintes, `zone_check` |
| 12.13 | PASS cité | Idem |
| 12.14 | PASS cité | Idem |
| 12.15 | PASS cité | Idem |
| 12.16 | partiel | Second lieu |
| 12.17 | partiel | Second lieu |
| 12.18 | partiel | Second lieu |
| 12.19 | PASS | 4 quêtes de la Terre terminées, récompenses exactes |
| 12.20 | PASS cité | Non rejouées |
| 12.21 | partiel | Second lieu |
| 12.22 | partiel | Second lieu |
| 12.23 | PASS | 15 PNJ et 4 donneurs par zone, 0 doublon |
| 12.24 | partiel | Second lieu |
| 12.25 | PASS | `C:\Projets\Jeu_roblox\assets\blender\building_kit.fbx` et aperçu présents ; `Assets/Buildings` 102 éléments, 0 script |
| 12.27 à 12.30 (4 cases) | 12.27 PASS cité, 12.28 PASS cité, 12.29 PASS cité, 12.30 PASS cité | Mesures du jour, `docs/non-regression-phase-12.md` |
| 13.1 | PASS cité | Journal |
| 13.2 | PASS | Aucun `GetMouseDelta`, `InputBegan`, `IsKeyDown` |
| 13.3 | PASS | `InputContext` et `InputBinding` créés par `InputController` seul |
| 13.4 | PASS | Touches sur PC, aucune au tactile, « Croix », « (X) » à la manette |
| 13.5 | PASS | Manette émulée, actions injectées : monter, décoller, 57,5, boost 115, roulis 78°, visée 60°, carte. Vraie manette : utilisateur |
| 13.6 | partiel | A06 : HUD à pied, posé, en vol, aucun bouton sous 44 px ; iPad et portrait non rejoués |
| 13.7 | partiel | Appuis Monter, Décoller, Atterrir, joystick 50, glisser d'orientation 30°, boost tenu 80,7 (poussée injectée). Deux doigts : téléphone |
| 13.8 | partiel | Invite touchée (dialogue), « Courir » 28 ; `carry` et `fix` au doigt non rejoués |
| 13.9 | partiel | A06 : Atelier, Hangar, carte, journal, réparations ; Boutique, Livrées, défilement non rejoués |
| 13.10 | PASS | Focus visible, R1 et L1, B, invite ButtonX, « Accepter » sélectionné |
| 13.11 | PASS | Fils réussis au doigt sur A06, carte avec focus à la manette ; minutage tactile cité |
| 13.12 | PASS | Étape 1 sur A06 sans touche et à la manette avec (X) ; autres étapes citées |
| 13.13 | partiel | A06 Q1 : 60 i/s, p99 18,3 ms ; textures 194,9 Mo (voir point 1) ; 19 zones non rejouées |
| 13.14 | PASS cité | Journal |
| 13.15 | partiel | Deux lieux et sauts : republication requise |
| 14.1 | PASS cité | 6 captures « avant » et `Config/Viewpoints` présents |
| 14.2 | PASS cité | `docs/mesure-phase-14.md` et captures présents |
| 14.3 | remplacée par 14.21 | |
| 14.4 | remplacée par 14.21 | |
| 14.5 | remplacée par 14.21 | |
| 14.6 | PASS | Terre : 5 objets `Zone…`, 0 ailleurs, retour identique. Forçage Zelvaris et ratio d'ombre cités |
| 14.7 | remplacée par 14.18 | |
| 14.8 | PASS | 3 variantes `Earth_…`, chacune utilisée ; remplacements globaux et raccords cités |
| 14.9 | remplacée par 14.21 | |
| 14.10 | remplacée par 14.21 | |
| 14.11 | PASS | PC 7 à 40 particules/s, 3 émetteurs au plus, 0 sur la Lune ; tactile cité |
| 14.12 | remplacée par 14.22 | |
| 14.13 | remplacée par 14.23 | |
| 14.14 | remplacée par les captures de 14.18 à 14.23 | `docs/comparaison-terre.md` à jour (3 états) |
| 14.15 | remplacée par 14.24 | |
| 14.16 | PASS cité | Ancienne Demande répondue, rapport présent |
| 14.17 | PASS cité | `docs/audit-visuel.md` : 19 sections, totaux et captures présents |
| 14.18 | partiel | Voir ci-dessous |
| 14.19 | PASS cité | 25 captures dans `docs/captures/banc-14.19/`, Demande écrite, aucun dossier d'essai dans Workspace |
| 14.20 | partiel | Voir ci-dessous |
| 14.21 | partiel | Voir ci-dessous |
| 14.22 | partiel | Voir ci-dessous |
| 14.23 | partiel | Voir ci-dessous |
| 14.24 | PASS cité | Aucune consigne low-poly dans `docs/style-graphique.md` ; `essai-style-14.24.jpg` présent |

## Détail des partiels de la phase 14
- **14.18** : 138 138 cellules, 0 sur la Lune, Vénus et dans l'espace, entières au retour, image la plus longue 34 ms. Sol sous les PNJ à 0,02 stud au plus, 3 600 rayons sans passage, aucun trou dans un rayon de 380, lac traversé aller-retour, aucun brin sur la plateforme ni dans la cantine. PC : 53 à 60 i/s en Q21, 60 en Q10 ; A06 : 60. Manquent les trajets entre quartiers et sur les pentes au tactile et à la manette : agent principal.
- **14.20** : masse, dimensions, attachments, siège identiques ; vol, 5 livrées, pannes, remorquage, explosion, refus de saut du Pionnier rejoués ; `zone_check` trouve les 15 emplacements libres. Manque le saut aller-retour avec l'Odyssée : second lieu.
- **14.21** : 0 surface visible en plastique non texturée sur la Terre, 4 bâtiments, `carry` +57 et `fix` +69, 0 script dans les kits. L'absence de facettes et de primitives est jugée sur captures, sans recensement complet. Dossier de captures `14.21` absent.
- **14.22** : 15 apparences distinctes, chemise et pantalon, 1 à 2 accessoires, 0 script, planches présentes, rôles donneurs et cuisinier lus en jeu. La quête `carry` n'a été terminée qu'au clavier : au tactile, seul le dialogue a été ouvert. Agent principal.
- **14.23** : 3 variantes, 6 lumières, 3 émetteurs, 60 i/s en A06 Q1, herbe sans brins dès le démarrage au tactile. `CanTouch` coupé, seul `ShipSpot` porte une ombre parmi les petits objets. Restent solides : caisses (exception écrite dans `style-graphique.md`), pompe de la fontaine, boîtier du mât, flèche du pavillon. Textures de 1 024 px au plus et passages de personnage cités. Textures mémoire non démontrées (point 1), dossier de captures absent.

Les autres partiels attendent : le second lieu après republication (agent principal), un vrai téléphone, une souris, deux joueurs ou un achat réel (utilisateur), ou portent sur un état « avant » disparu (personne).

## Observations sans effet sur les statuts
- Si l'on passe du PC au téléphone émulé en cours de partie, les brins d'herbe restent jusqu'à la reconstruction du terrain. Au démarrage au tactile, ils sont absents.
- Toujours après un changement d'appareil en cours de partie, la liste des joueurs de Roblox interceptait le bouton X de l'atelier. Une fois la liste masquée, il ferme normalement : artefact d'émulation, pas un défaut du jeu.
