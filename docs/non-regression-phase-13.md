# Non-régression complète (case 13.15, 2026-12-23)

Rapports de `playtest-verifier` dans le lieu solaire, puis dans Zelvaris après la republication des packages, et contrôles de l'agent principal, dont les sauts entre systèmes.

**Bilan des deux lieux : 108 PASS (dont 16 cités), 28 partiels, 0 FAIL** sur les 136 cases cochées. Le tableau du lieu solaire, plus bas, donnait 98 PASS et 38 partiels : 10 partiels attendaient Zelvaris et sont maintenant PASS (10.3, 10.6, 10.8, 10.19, 10.20, 10.21, 10.22, 12.21, 12.22, 12.24).

## Contrôles de l'agent principal

### Empreintes du code (`tools/code_hash.luau`)

| Racine | Solaire | Zelvaris | |
|---|---|---|---|
| Shared (package version 6) | 438b62b7 | 438b62b7 | identique |
| Client (package version 5) | c5c56d1f | c5c56d1f | identique |
| Server | da39255b | da39255b | identique |
| Assets | 6637229e | 6637229e | identique |
| ReplicatedFirst | 901d686e | 901d686e | identique |

`Shared` et `Client` ont été republiés le 2026-12-23, après comparaison avec la version en ligne : 7 modules de `Config` et 17 scripts du client, tous de la phase 13, rien de supprimé. Zelvaris s'est mis à jour en moins de 20 s. L'anomalie 5 du rapport solaire (« aucun donneur de quêtes » dans Zelvaris) n'existe plus.

### Sauts entre systèmes

| Saut | Commandes | Résultat |
|---|---|---|
| Solaire → Zelvaris | Tactile (Galaxy A06), vrais appuis : Monter, Décoller, joystick tenu sur 350 studs, Sauter | Arrivée à Ondrelle, 9 s |
| Solaire → Zelvaris | Manette (Xbox, Controller Emulator, actions injectées) : Y, X, stick gauche, X | Arrivée à Ondrelle, 7 s |
| Zelvaris → solaire | Manette, idem | Arrivée sur la Terre, 7 s |

- Durée : de la libération du profil à sa reprise. Le vaisseau a été rapproché du point de saut par `teleportShip` (120 à 400 studs).
- Crédits, pièces, vaisseaux, améliorations, coque, quêtes, passes et reçus identiques après chaque saut ; carburant égal à celui du départ, au freinage final près (0,26 au retour).
- Écran de saut plein écran, avec « Système fictif » vers Zelvaris ; retiré à l'arrivée (« arrival ready »). Console : aucune erreur ni alerte du jeu.
- Reçu `vz-13.15` accordé dans Zelvaris puis rejoué dans le lieu solaire et de nouveau dans Zelvaris : aucun second gain.
- Manette dans Zelvaris : Atelier, onglets (R1, L1), carte, journal et dialogue prennent le focus, B le rend. Textes : « [X] Décoller », « [LB] Plein », « [X] Saut vers… », « Carte [Croix ↑] ». Le chapitre 1 de « L'Écho » est proposé dès l'arrivée.

### Anomalie 1, images par seconde sur ordinateur : la limite est la carte graphique

Terre, à pied, fenêtre émulée de 1365 × 768, deux fenêtres Studio ouvertes, 1,1 Go de mémoire libre :

| Qualité graphique de Studio | Images/s | 99e centile |
|---|---|---|
| 21 (la plus haute) | 28,1 à 29,3 | 41 à 44 ms |
| 21, toute l'interface masquée | 28,1 | 41,3 ms |
| 17 | 41,9 | 29,7 ms |
| 14 | 54,3 | 24,1 ms |
| 10 | 59,9 | 19,3 ms |
| 1 | 60,0 | 19,2 ms |
| Automatique, après 15 s | 27,7 | 44,4 ms |

L'interface n'y est pour rien et le code tient 60 images/s dès que la qualité baisse : c'est le rendu en haute qualité qui coûte, sur ce PC. Les 60 images/s mesurées jusqu'ici l'étaient dans une fenêtre d'environ 800 × 400. Rien ne dit si c'était déjà le cas avant la phase 13 (aucune mesure à cette taille). À mesurer dans le vrai client Roblox, en plein écran.

### Partiels de la phase 13 : preuve du jour de la case

| Case | Non rejoué par le vérificateur | Où est la preuve |
|---|---|---|
| 13.6 à 13.9 | commandes et écrans au tactile dans toutes les situations | Journal de ROADMAP.md, le jour des cases ; 0 défaut `ui_check` revu en 13.14 sur A06 (9 écrans) et iPad (10 écrans) |
| 13.13 | les 19 zones | `docs/mesure-phase-13.md` |

### Les 28 partiels : ce qui manque, et qui peut le tester

| Cases | Ce qui manque | Qui |
|---|---|---|
| 13.7, 13.13 | deux doigts à la fois, puissance d'un vrai téléphone | utilisateur, sur téléphone |
| 1.4, 12.2 | la souris verrouillée | utilisateur |
| 7.4 | un achat réel (fait le 2026-12-22) | utilisateur |
| 8.1, 10.11 | deux joueurs à la fois (fait par script le 2026-12-22) | utilisateur, ou agent principal par script |
| 10.7 | 3 essais vers un lieu invalide, demandes en rafale (faits le jour de la case) | agent principal |
| 10.9 | 3 sauts refaits sur 6 ; les 6 ont été faits le jour de la case | agent principal |
| 10.16 | comparaison avec la capture du système solaire | agent principal |
| 10.17, 10.18, 12.16 à 12.18 | bords et bâtiments parcourus à pied | agent principal |
| 12.4 | ratio d'ombre et intérieurs de Zelvaris | agent principal |
| 13.6 | demande de portrait au simulateur | agent principal |
| 13.8, 13.9 | `carry` au doigt, vitesse de course, défilement au doigt | utilisateur, sur téléphone |
| 9.12, 10.5, 10.15, 11.2, 12.3 | essais longs faits le jour des cases, non refaits | agent principal |
| 9.1, 9.13, 10.4, 12.1 | mesures « avant » et vrai profil v1, qui n'existent plus | personne : non rejouables |

De plus, 13.5 et 13.10 sont PASS avec des entrées injectées : vrais boutons et sticks à essayer par l'utilisateur, avec une manette.

## Rapport du vérificateur dans Zelvaris

Lieu 99173380713466, après la republication. Aucune erreur du jeu dans la console, hors échecs de sauvegarde simulés et verrou qui en découle. Aucune image noire, aucun texte coupé.

| Case | Résultat | Mesure du 2026-12-23 |
|---|---|---|
| 10.3 | PASS | « Server ready (system Zelvaris) », 23 remotes, 142 quêtes, 135 PNJ ; empreintes et propagation ci-dessus |
| 10.6 | PASS | Reçu : NotProcessedYet profil libéré, puis accordé une fois (127 → 427) ; rejeu dans l'autre lieu sans gain ; passes actifs |
| 10.8 | PASS | Voir « Sauts entre systèmes » |
| 10.16 | partiel | Astres conformes à la config ; coque 240 → 209 en 3 s à 1 100 studs de l'étoile ; 4 captures d'orbite |
| 10.17, 10.18 | partiel | 9 zones : `zone_check` 0 défaut, atterrissage, décollage, filet du vaisseau (0,02 à 0,27 s) et du personnage (0,21 à 0,43 s) |
| 10.19 | PASS | Frimaze refusée aux réservoirs 0 à 4, acceptée au 5 ; remorquage vers Cristavel (80 crédits), gratuit vers Ondrelle à 0 crédit ; carte et journal du système |
| 10.20 | PASS | 36 quêtes refusées faute d'autonomie ; 66 quêtes sur 66 terminées, récompenses exactes (× 1,15 avec le pass VIP) |
| 10.21 | PASS | Chapitres 1 à 5 enchaînés, 5 réservoirs payés par les seuls gains ; proposé après un vrai saut ; retour fait |
| 10.22 | PASS | À pied 59,5 images/s, en vol 58,6, atterrissage 59,0 (fenêtre 812 × 404, qualité 21) ; 5 324 parts sur 6 500, zone la plus chargée 590 sur 600 ; saut de 7 à 9 s |
| 12.4 | partiel | 9 profils appliqués, tous différents ; 9 captures lisibles, dominante bleue |
| 12.16 à 12.18 | partiel | 9 zones : 553 à 590 parts, 13 ou 14 bâtiments dont 3 ou 4 visitables, 4 donneurs, 8 points, 0 défaut |
| 12.21, 12.22 | PASS | Comprises dans les 66 quêtes |
| 12.24 | PASS | 135 PNJ répondent, 270 répliques, 105 caractères au plus, 0 doublon |
| 13.6 | partiel | A06, iPad et ordinateur : 0 défaut `ui_check` à pied, posé et en vol |
| 13.7 | partiel | Vrais appuis sur Monter, Décoller, Atterrir, Réparer ; joystick et Sauter pendant le saut au tactile |
| 13.8 | partiel | Dialogue, acceptation et installation réparée sur A06 et iPad ; E sur ordinateur |
| 13.9 | partiel | A06 : achat, livrée, quête suivie puis abandonnée, 11 éléments de la carte ; iPad : achat, onglets, dialogue, carte |
| 13.10 | PASS | Voir « Sauts entre systèmes » |
| 13.11 | PASS (cité) | Fils au doigt (11,6 s) et à la souris (15,9 s) ; minutage sur A06 et iPad ; clavier et manette : jour de la case |
| 13.12 | sans objet | Pas de tutoriel dans Zelvaris |

Remarques mineures, sans effet sur une Vérif : la Boutique parle de destinations du système solaire et des prix du Pionnier, même dans Zelvaris avec l'Odyssée ; le rappel d'une quête solaire n'y dit pas qu'elle est dans un autre système (le journal le dit) ; sur ordinateur, le titre du panneau reste « Atelier » sur tous ses onglets.

Profil Nints02 : 127 crédits et 1 pièce, inchangés ; carburant de l'Odyssée 105,13 après les sauts ; reçu d'essai `vz-13.15` ajouté à l'historique.

## Rapport du vérificateur dans le lieu solaire

Lieu : solaire seul (PlaceId 125713626224529). La fenêtre Zelvaris n'a pas été touchée et aucun saut réel n'a été fait.

**Total : 98 PASS / 0 FAIL, plus 38 partiels, sur 136 cases cochées.** Parmi les 98 PASS, 16 sont « cités » : ils reposent en tout ou partie sur les preuves de l'agent principal (Journal) ou de la non-régression 12.30.

La Vérif de 13.15 n'est pas satisfaite en entier. Il manque la comparaison des empreintes entre les deux lieux et un saut au tactile et à la manette, qui attendent la republication des packages. `docs/non-regression-phase-13.md` reste à écrire : je n'ai modifié aucun fichier.

Limites de méthode :
- Aucune manette réelle ni émulée n'était branchée. En émulation Xbox, les actions ont été injectées par UiDrive et `PreferredInput` restait `KeyboardAndMouse`.
- Au tactile, les boutons ont été touchés réellement, mais le vol utilisait une injection (`flyTo`).

### Tableau

| Case | Résultat | Preuve |
|---|---|---|
| 0.1 | PASS | Tous les services et contrôleurs « Init », « Server ready (system Solar) » |
| 0.2 | PASS | 23 remotes listés |
| 0.3 | PASS | 142 quêtes, 285 PNJ, aucun id en double, diamètre max 2000, bord max 14 690 (mon contrôle de `requiredRange` n'est pas concluant) |
| 0.4 | PASS | Streaming false, -50000, gravité 196,2, mouselock false, LandscapeSensor, pas d'Atmosphere, ping = pong |
| 1.1 | PASS | Pionnier : 20 parts, 0 script |
| 1.2 | PASS | Vaisseau apparu à chaque playtest |
| 1.3 | PASS | F monte et descend, Espace laisse assis (posé et avant le vol) |
| 1.4 | partiel | ZQSD/WASD réels, roulis 90°/s, vitesse forcée 300 corrigée ; souris non simulable (utilisateur) |
| 1.5 | PASS | 50 vers 100 u/s, carburant 120 vers 97 |
| 1.6 | PASS | Captures caméra à pied et en vol |
| 1.7 | PASS | HUD vitesse, carburant, coque |
| 2.0 | PASS | 67 scripts balayés, `SeatPart` et noms partagés conformes |
| 2.1 | PASS | Captures skybox et Soleil |
| 2.2 | PASS | 21 astres en config ; capture des anneaux de Saturne et d'astres lointains |
| 2.3 | PASS | Impacts en vol -5,0 / -3,3 / -5,3, cooldown 1 s, 300 astéroïdes |
| 2.4 | PASS | 10 zones |
| 2.5 | PASS | E réel : décollage et atterrissage, 10 zones |
| 2.6 | PASS | Repère et distance |
| 2.7 | PASS | Refus hors de portée |
| 2.8 | PASS | 10 zones posées et quittées |
| 3.1 | PASS | Profil v2 lu |
| 3.2 | PASS | 134 crédits conservés après relance (puis remis à 127) |
| 3.3 | PASS | « Crédits insuffisants. », soldes inchangés |
| 3.4 | PASS | MaxSpeed 50 vers 57,5 |
| 3.5 | PASS | B réel, achat par clic réel |
| 3.6 | PASS | Remorquage 80 crédits, plein |
| 4.1 | PASS | Pannes forcées |
| 4.2 | PASS | Effets, chaleur du Soleil |
| 4.3 | PASS | Bandeau d'alarme |
| 4.4 | PASS | Fils résolus à la souris, minutage, réponses forgées refusées |
| 4.5 | PASS | Pièce consommée, achat en rafale limité à 1 |
| 4.6 | PASS | Coque 0 : reconstruction à 150 crédits |
| 5.1 | PASS | `visit_moon` terminée à l'atterrissage |
| 5.2 | PASS | E réel sur Dubois, Accepter |
| 5.3 | PASS | Journal J |
| 5.4 | PASS | Quêtes par remotes réels, récompenses exactes |
| 5.5 | PASS | Idem, système extérieur |
| 5.6 | PASS | Fil rouge jusqu'à `story_return` |
| 6.1 | PASS | Carte M |
| 6.2 | PASS | 5 étapes jusqu'à « terminé » |
| 6.3 | PASS | 10 AudioPlayers sur 10 vus `IsPlaying` (audibilité non jugée) |
| 6.4 | PASS | Fondu, traînées, flammes, étincelles |
| 6.5 | PASS | Aucun Color3 ni Font hors Config |
| 7.1 | PASS | 6 produits, 2 passes |
| 7.2 | PASS | Avec sauvegarde en échec : octroi unique, rejeu sans effet, `NotProcessedYet` ; `PurchaseGranted` volontairement non observé |
| 7.3 | PASS | Livrée refusée puis appliquée avec le pass, VIP x1,15 |
| 7.4 | partiel | Capture de la boutique ; achat réel : utilisateur |
| 8.1 | partiel | Deux clients impossibles ici : utilisateur |
| 8.2 | PASS | 13 RemoteFunctions et les RemoteEvents abusés, rafales de 60 : rien accordé |
| 8.3 | PASS | 121 s de vol : 60,0 i/s, p99 19,2 ms, instances 70739 vers 70744, mémoire stable ; réserve en anomalie 1 |
| 8.4 | PASS | Ce récapitulatif |
| 9.1 | partiel | Mesure « avant » non rejouable |
| 9.2 | PASS | Abandonner puis « Confirmer ? » par clics réels |
| 9.3 | PASS | Coque 40 vers 240/240 après relance |
| 9.4 | PASS | Filet : vaisseau 0,03 à 0,29 s, personnage 0,11 à 0,24 s, 10 zones |
| 9.5 | PASS | E réel, bulle de réplique ; ajout par config non rejoué |
| 9.6 | PASS | Marche et saut, 16 directions, remplissage sans trou |
| 9.7 | PASS | Garde-corps tenus |
| 9.8 | PASS | Bâtiments visitables traversés à pied |
| 9.9 | PASS | Idem |
| 9.10 | PASS | Idem |
| 9.11 | PASS | Idem (37 bâtiments au total) |
| 9.12 | partiel | 570 répliques, 110 caractères max, 0 doublon ; tableau des sources non refait (agent principal) |
| 9.13 | partiel | Parcours d'origine non rejouable |
| 10.1 | PASS | Tous les modules initialisés |
| 10.2 | PASS | `Config/Planets` lu par `Systems` seul (lieu solaire) |
| 10.3 | partiel | Attend la republication |
| 10.4 | partiel | v1 synthétique migré, v99 refusé ; pas de profil v1 réel |
| 10.5 | partiel | Libération refusée sur sauvegarde en échec ; 20 cycles et verrou étranger non rejoués |
| 10.6 | partiel | Reçus vus dans le lieu solaire seul ; attend la republication |
| 10.7 | partiel | Refus, puis E réel avec sauvegarde en échec : saut annulé, profil repris ; saut réussi : attend la republication |
| 10.8 | partiel | Écran affiché puis retiré ; écran d'arrivée non vu |
| 10.9 | partiel | Attend la republication |
| 10.10 | PASS | Statistiques de l'Odyssée (70, 200, 160, 10000) |
| 10.11 | partiel | Deux joueurs côte à côte : utilisateur |
| 10.12 | PASS | 9999 refusé, 10000 accepté, rachat refusé, changement de vaisseau |
| 10.13 | PASS | Onglet verrouillé vu, achat et choix par les remotes |
| 10.14 | PASS | Invite « [E] Saut vers Système de Zelvaris (système fictif) » et refus |
| 10.15 | partiel | Ids uniques ; paliers non recalculés (agent principal) |
| 10.16 | partiel | Attend la republication |
| 10.17 | partiel | Attend la republication |
| 10.18 | partiel | Attend la republication |
| 10.19 | partiel | `setSystem` non rejoué ; attend la republication |
| 10.20 | partiel | Attend la republication |
| 10.21 | partiel | Attend la republication (joué en système forcé selon 12.30) |
| 10.22 | partiel | Attend la republication |
| 11.1 | PASS (cité) | Modèle relancé pour 12.27 et 12.28 |
| 11.2 | partiel | Boucles non rechronométrées (agent principal) |
| 11.3 | PASS (cité) | 12.28 |
| 11.4 | PASS (cité) | 12.28 |
| 11.5 | PASS (cité) | 12.28 |
| 11.6 | PASS (cité) | 12.28, 12.29 |
| 11.7 | PASS | Ce récapitulatif |
| 12.1 | partiel | Mesure « avant » non rejouable |
| 12.2 | partiel | Posé : W, D, Shift sans effet, `PivotTo` client annulé ; souris non simulée |
| 12.3 | partiel | 10 profils et remorquage vus ; ratio d'ombre et profil ajouté non refaits |
| 12.4 | partiel | 10 profils solaires ; Zelvaris attend la republication |
| 12.5 | PASS | E réel, refus (inconnu, loin, déjà active, rafale) |
| 12.6 | PASS | collect, scan, carry, fix ; analyse interrompue recommencée ; refus |
| 12.7 | PASS | Réponses forgées, trop rapides et hors de portée refusées |
| 12.8 | PASS | Repère « Analyser : Lunette de l'observatoire — 405 studs », « ! » |
| 12.9 | PASS | Shift réel : 16, 28, 16 studs/s |
| 12.10 | PASS | Contrôle de zone : parts, bâtiments, 15 PNJ, 0 défaut |
| 12.11 | PASS | Idem |
| 12.12 | PASS | Idem |
| 12.13 | PASS | Idem |
| 12.14 | PASS | Idem |
| 12.15 | PASS | Idem (10 zones : 549 à 585 parts, 11 à 16 bâtiments dont 3 à 5 visitables) |
| 12.16 | partiel | Attend la republication |
| 12.17 | partiel | Attend la republication |
| 12.18 | partiel | Attend la republication |
| 12.19 | PASS | Quêtes locales terminées, récompenses exactes |
| 12.20 | PASS | Idem |
| 12.21 | partiel | Attend la republication |
| 12.22 | partiel | Attend la republication |
| 12.23 | PASS | 15 PNJ par zone, 0 défaut ; sources non rejouées |
| 12.24 | partiel | Attend la republication |
| 12.25 | PASS | `C:\Projets\Jeu_roblox\assets\blender\building_kit.fbx` et `building_kit_preview.png` présents (image non rouverte) |
| 12.27 | PASS (cité) | 15 quêtes chronométrées |
| 12.28 | PASS (cité) | Fils rouges et quêtes locales |
| 12.29 | PASS (cité) | Mesures du jour de la case |
| 12.30 | PASS | `C:\Projets\Jeu_roblox\docs\non-regression-phase-12.md` |
| 13.1 | PASS (cité) | Journal ; `ui_check` réutilisé, disposition PC conforme à `ui-pc-avant-phase-13.txt` |
| 13.2 | PASS (cité) | `GetMouseDelta`, `InputBegan`, `IsKeyDown` absents (67 scripts) ; un contexte à pied, posé, en vol, menu, mini-jeu, après une mort ; les 100 px = 25° sont cités |
| 13.3 | PASS | `InputContext` et `InputBinding` créés par `InputController` seul ; B, J, M, H, E ; W et E sans effet panneau ouvert ; W tenu puis relâché carte ouverte : 0,000 stud en 2 s ensuite |
| 13.4 | PASS (cité) | Crochets sur PC, aucun au tactile (observés) ; manette : Journal |
| 13.5 | PASS (cité) | Journal ; décollage, vol de 371 studs et atterrissage par actions injectées |
| 13.6 | partiel | A06 et iPad : 0 défaut `ui_check`, paysage ; portrait non redemandé, Zelvaris attend la republication |
| 13.7 | partiel | Monter, Décoller, Atterrir, Réparer touchés réellement (A06 et iPad) ; tableau complet des situations, glisser à 100 px et deux doigts non rejoués |
| 13.8 | partiel | Dialogue par invite sur les 3 appareils, course au clavier ; `carry` et `fix` au tactile et à la manette, course tactile et manette, intersection `TouchGui` non rejoués |
| 13.9 | partiel | Atelier, carte, journal, dialogue touchés (A06 et iPad), 0 défaut ; Hangar, Boutique, Livrées et sélection de chaque astre non rejoués |
| 13.10 | PASS (cité) | 61/61 (Journal) ; ouvertures, fermetures et changement d'onglet injectés |
| 13.11 | PASS (cité) | Fils par touchers réels (A06, iPad) ; 12/12 au Journal |
| 13.12 | PASS (cité) | 5 étapes observées sur A06 et au clavier ; manette : Journal |
| 13.13 | partiel | A06 : 60,0 i/s (Lune, posé) ; tableau des 19 zones non rejoué ; vrai téléphone : utilisateur |
| 13.14 | PASS (cité) | A06 : cycle avec entrées « Touch » seules (20), vol injecté ; manette : Journal |

### Anomalies (aucune classée FAIL)

1. **Images par seconde sur ordinateur selon la taille émulée.** Ma cause supposée (charge de l'hôte ou du GPU) n'est pas démontrée. À mesurer par l'utilisateur en plein écran.

| Affichage | Mesure |
|---|---|
| Fenêtre native 802 x 404 | 60,0 i/s (121 s de vol) |
| Galaxy A06 | 60,0 i/s |
| iPad | 58,1 i/s, p99 22,1 ms |
| `average_windows` 1365 x 768 | 38,0 i/s, p99 36,8 ms (121 s de vol) ; 32,8 à 45,6 à d'autres moments |
| Xbox 1919 x 1079, posé sur la Lune | 20,0 i/s, p99 55,7 ms |

2. **Notification « Tutoriel terminé »** (mineur) : sur PC, elle recouvre brièvement les onglets de l'Atelier. Reproduction : finir l'étape 5 en achetant une amélioration.
3. **Émulation Xbox** : `ui_check` signale `ShopUI.OpenButton` « hors zone sûre (1735,-63 160x44) », posé et en vol. Le bouton est dans la bande du haut, à environ 99 % de la largeur. C'est à regarder pour une TV.
   - Il signale aussi 5 boutons du dialogue sous 44 px (Close 36x36, Previous et Next 44x32, Accept et Fermer 150x40). Ce sont les tailles de l'ordinateur, sans doigt en jeu : je ne le compte pas comme un défaut.
4. **Avant tout `save_place`** : `UiDrive` et `UiCheck` sont encore dans `ReplicatedStorage` du place en Edit. Je ne les ai pas créés pendant cette passe et je ne les ai pas retirés.
5. **Connues depuis 12.30** : Zelvaris n'a aucun donneur de quêtes avant la republication (ne pas publier le jeu), filet de la ceinture sous la roche, `giveShip` en vol.

### Console

Aucune erreur ni aucun warning inattendu de nos scripts.

- **Provoqués** : « simulated DataStore failure », « lock of Nints02 not released », « held by another server » et « session only » au playtest suivant, « not saved yet » et « unknown product » (Monetization), refus de la version 99 (DevCommands).
- **Dus à mes scripts** : erreurs `AssistantCommand` et `BoundLog`, « changed camera type », lignes « [ZoneService] caught below » du test des bords, « speed corrected 18224 > 120 » après un `PivotTo` d'essai.

### Profil Nints02

- **Avant** : 127 crédits, 1 pièce, version 2, vaisseau actif odyssey (coque 240, carburant 125,58, coque 2, vitesse 1) ; starter (coque 100, carburant 90,32, tout à 0) ; livrée standard ; tutoriel fait ; passes vip et cosmetics ; visités : Solar, Zelvaris, Earth, Moon, Venus, Ondrelle, Mars ; quêtes actives `mars_supply` (suivie) et `venus_stay_afloat` à 0 ; aucun achat.
- **Après** : données identiques, relues par `readStoredProfile`. Seuls `lastSaved`, le verrou et `lastServer` peuvent différer. Un playtest sans échec forcé (caméra seule) a resauvegardé les mêmes données.

### État laissé

- Playtest arrêté, Studio en mode Edit, simulateur d'appareil rendu (`StopSimulationAsync`).
- Qualité graphique abaissée le temps d'une mesure, puis restaurée.
- Aucun script, instance ni fichier modifié, pas de `save_place` ni de commit.
- Le dernier playtest a laissé le verrou du profil : un playtest lancé dans les 5 minutes aura un profil provisoire non sauvegardé.

Total : 98 PASS / 0 FAIL (38 partiels).
