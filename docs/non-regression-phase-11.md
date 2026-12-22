# Non-régression complète (case 11.7, 2026-12-22)

Rapport de `playtest-verifier`. Après ce rapport : corrections de la revue `luau-reviewer` appliquées et rejouées (2.5, 3.6). L'anomalie 1 est une erreur de repère : mesurés depuis le `ShipSpot`, comme dans le jeu, les 54 points de ramassage du second lieu sont libres. L'anomalie 2 est corrigée.

## Case 11.7 : non-régression des phases 0 à 11

**Résultat : 68 PASS, 17 partiels, 0 FAIL** sur 85 cases cochées. 7 cases en attente, non comptées.

La Vérif de 11.7 (0 FAIL, chaque partiel expliqué) est remplie. Je n'ai rien édité dans les places ni dans les fichiers, et je n'ai ni sauvegardé ni publié. Les deux fenêtres sont en mode Edit.

**Lieux** : S = solaire (125713626224529), Z = second lieu (99173380713466). Sauf mention de Z, tout a été rejoué dans S.

**Ce que j'ai créé ou changé pendant les playtests** (perdu à l'arrêt) : des RemoteFunctions `VerifyDriver` et `VerifyShip`, des connexions et la caméra côté client, des clones temporaires de l'Odyssée et une Part de mesure dans Z. Dans le DataStore, le profil Nints02 a servi aux tests puis a été remis à neuf (100 crédits, 3 pièces, Pionnier seul, aucun pass, aucun achat) et enregistré.

## Tableau

| Case | Résultat | Preuve |
|---|---|---|
| 0.1 | PASS | Tous les services et contrôleurs « Init », « Server ready (system Solar) », 0 warning |
| 0.2 | PASS | 21 remotes listés, classes correctes |
| 0.3 | PASS | 21 astres, 66 quêtes, 57 PNJ, 2 vaisseaux ; aucun astre > 2048 ni au-delà de 15 000 |
| 0.4 | PASS | Streaming false, Fallen -50000, Gravity 196,2, MouseLock false, FogEnd 1e6, pas d'Atmosphere, ping = pong ; mêmes valeurs principales dans Z |
| 1.1 | PASS | Gabarit 20 parts, 1 assembly, 0 script ; capture |
| 1.2 | PASS | Vaisseau apparu, network owner Nints02 une fois assis |
| 1.3 | PASS | F monte et descend, Espace laisse assis |
| 1.4 | partiel | W, S et D mesurés (4600 → 3931, 50 u/s) ; vitesse forcée corrigée (« 122 > 120 ») ; vaisseau aligné sur 3 rotations envoyées par ShipMoved. Manque l'orientation à la souris (non simulable) : test manuel par l'utilisateur |
| 1.5 | PASS | 50 → 100 u/s avec Shift, carburant environ 1,0 → 6,1/s |
| 1.6 | PASS | Captures en vol et à pied |
| 1.7 | PASS | HUD : vitesse, carburant et coque changent en vol |
| 2.0 | PASS | grep : aucun nom partagé codé en dur ; phase 1 rejouée (1.4 partielle) |
| 2.1 | PASS | Skybox, un seul Soleil (captures) |
| 2.2 | PASS | Astres listés (Neptune à r = 14 600 au plus) ; capture de loin avec Soleil, Jupiter, Saturne |
| 2.3 | PASS | 3 impacts en vol : 48 u/s → -4,8 ; 17 u/s → -2,0 (x2), espacés pendant environ 5 s de contact ; aucun dégât à l'arrêt |
| 2.4 | PASS | Captures Terre et Mars ; apparition à la Station Aurore |
| 2.5 | PASS | E atterrit et décolle, ownership rendue, F refusé dans l'espace ; pilote tué en vol → vaisseau ramené |
| 2.6 | PASS | « Lune — 1 044 studs » → 408 studs, flèche au bord |
| 2.7 | PASS | Jupiter refusé au réservoir 0 (6 000 / 11 900), accepté au niveau 2 |
| 2.8 | PASS | Atterrissages sur les 10 zones ; 3 décollages de la ceinture, coque 160 → 160, 0 impact |
| 3.1 | PASS | Profil v2 affiché en JSON |
| 3.2 | PASS | Après arrêt et relance : 46 731 crédits, 17 pièces, niveaux par vaisseau, carburant 77, Odyssée active, livrée |
| 3.3 | PASS | Dépense de 10 000 refusée, solde inchangé |
| 3.4 | PASS | Moteur acheté : MaxSpeed 57,5 (Pionnier) ; Odyssée niveau 1 mesurée à 80,50 pour MaxSpeed 80,5 |
| 3.5 | PASS | Captures et achat par clic réel, UI à jour |
| 3.6 | PASS | Carburant 0 → immobile ; T → Terre, -80 crédits ; plein de 100 unités = 25 crédits |
| 4.1 | PASS | 4 types forcés, effets affichés |
| 4.2 | PASS | Vitesse 50 → 30, fuite 0,0345/stud, coque -0,5/s, brouillage ; Soleil environ -8/s à 1200 studs, rien à 1400 |
| 4.3 | PASS | Capture de l'alarme, « [H] Réparer » |
| 4.4 | PASS | 2 mini-jeux réussis ; 8 SubmitRepair forgés refusés |
| 4.5 | PASS | Pièces 3 → 1 ; à 0, « Pièces insuffisantes » ; achat à 40 |
| 4.6 | PASS | Coque 0 → reconstruit à la station, -150 crédits |
| 5.1 | PASS | Quête acceptée, avancée, terminée (+100) |
| 5.2 | PASS | E réel sur Capitaine Dubois, dialogue, Accepter |
| 5.3 | PASS | Capture du journal ; clic « Suivre » → destination Moon |
| 5.4 | PASS | 36 quêtes solaires terminées, récompenses exactes, 0 écart |
| 5.5 | PASS | Idem ; `acceptQuest` avec stats de base : belt, jupiter, saturn et uranus « Autonomie insuffisante » ; atterrissage Jupiter refusé |
| 5.6 | PASS | Chaîne `visit_moon` → `story_return` depuis un profil neuf, sans erreur (réservoir posé par DevBridge) |
| 6.1 | PASS | Capture de la carte : « Vous » sur la Terre, visitées, hors de portée, destination, point de saut |
| 6.2 | PASS | Étapes 1 à 5 puis « Tutoriel terminé » ; profil existant : TutorialStep = nil après relance |
| 6.3 | PASS | 10 AudioPlayer, les 10 vus IsPlaying sur leurs événements (audibilité non jugée) |
| 6.4 | PASS | Traînées, boost, étincelles de panne (captures) ; fondu : transparence minimale 0 ; 11 imposteurs |
| 6.5 | PASS | 0 couleur, police ou texte en dur hors Config ; captures des écrans |
| 7.1 | PASS | Catalogue avec équivalent de jeu par produit, IDs négatifs, VIP 399, Cosmétiques 249 |
| 7.2 | PASS | 6 produits accordés une fois (300, 1 500, 4 500 crédits, +5 pièces, +80, +80), rejeu sans effet ; DataStore en échec → NotProcessedYet |
| 7.3 | PASS | VIP : `moon_mail` 30 → 35 ; Nébuleuse refusée sans pass, portée avec |
| 7.4 | partiel | Onglet Boutique capturé, « Bientôt disponible ». Manque l'achat de test : IDs provisoires, à faire par l'utilisateur après création des produits |
| 8.1 | partiel | Non rejouable : le MCP ne lance pas 2 clients. Utilisateur : Test > Clients and Servers |
| 8.2 | PASS | 21 remotes attaqués (16 valeurs invalides chacun), rafales de 300 : une traitée, 299 « Trop de demandes. », aucune erreur. Les 2 seuls « acceptés » sont 2 BuyPart légitimes (le remote n'a pas d'argument) |
| 8.3 | PASS | Vol de 121 s : 60,0 images/s, p99 19,1 ms, instances 2761 → 2761, mémoire 2598 → 2608 Mo, 0 warning |
| 8.4 | PASS | Le présent récapitulatif |
| 9.1 | PASS | `perfReport` et parcours mesurés (voir Mesures) |
| 9.2 | PASS | Les 4 types abandonnés par clic réel, crédits 100 et pièces 3 inchangés, destination et rappel effacés ; reprises faites (visite, réparation, ramassage, livraison) ; réparation abandonnée → pas de panne ; rafales et ids inconnus refusés |
| 9.3 | PASS | Posé à 40 → 100 ; Odyssée enregistrée à 40 en vol, relance → 160/160, solde inchangé |
| 9.4 | PASS | 10 zones : vaisseau reposé en 0,07 à 0,28 s, personnage ramené, stats inchangées ; vaisseau sans Zone non posé sous Neptune |
| 9.5 | partiel | 3 PNJ par zone, E réel puis réplique, donneur fonctionnel. Manque : ajout d'un PNJ par Config seule (édition interdite, agent principal) et masquage des PNJ des autres zones (non observé) |
| 9.6 | PASS | 0 rayon sortant sur 3 600 ; marche et saut contenus (Mars 7/8 au critère, position finale encore enclose) |
| 9.7 | PASS | 0 rayon sortant, 8 directions contenues sur les 5 stations |
| 9.8 | PASS | Terre : captures, entrée et sortie à pied, emplacements et points libres, 4 bâtiments, 237 parts |
| 9.9 | PASS | Lune, Mars, Mercure : mêmes contrôles, 3 bâtiments chacun |
| 9.10 | PASS | Vénus et ceinture : idem (0 nuage ne perce la plateforme) |
| 9.11 | PASS | 4 stations orbitales : idem, intérieurs éclairés |
| 9.12 | partiel | 3 PNJ par zone, 2 répliques au moins, 103 caractères au plus, sol sous chacun et aucun dans un mur (30 PNJ solaires), 1 réplique lue par zone. Manque le tableau « fait — source » (agent principal ou game-data-author) |
| 9.13 | PASS | Mesures dans le budget ; 36 quêtes réalisées |
| 10.1 | PASS | Services et contrôleurs initialisés, pong, 1.4, 2.5, 3.4, 4.4, 5.1, 6.1 rejoués |
| 10.2 | partiel | Seul `Shared/Systems` requiert Config/Planets ; forcé à Zelvaris : 10 astres, Terre inconnue de `Landing`. Manque le système test à 2 astres (édition de config) et une carte reconstruite en système forcé |
| 10.4 | partiel | 4 profils v1 + 1 complet : 0 champ perdu, rejeu sans effet, version 99 refusée. Manque un vrai profil v1 relu du DataStore (plus aucun disponible) |
| 10.5 | partiel | 20/20 cycles, 20/20 gains et dépenses refusés, profil identique ; sauvegarde en échec → pas de saut. Manque le verrou tenu par un autre serveur (2 serveurs : agent principal en 10.9) |
| 10.6 | partiel | Reçu pendant libération → NotProcessedYet puis accordé une fois ; rejeu après `simulateRejoin` sans second gain ; pass Cosmétiques conservé après relance. Manque le verrou d'un autre serveur et l'effet VIP après rechargement ; second lieu en 10.9 |
| 10.7 | partiel | PlaceId 1 : 3 tentatives, message, profil et vol rendus ; second appel pendant le saut refusé ; à pied refusé ; pilote mort pendant le saut → vaisseau ramené (Vénus) et personnage à côté. Manque la rafale par le remote RequestJump valide (partirait réellement) |
| 10.8 | PASS | Capture « Saut vers Système de Zelvaris / Système fictif », disparu après l'échec |
| 10.10 | PASS | Pionnier 50 / 6 000 → 100 / 33 000 ; Odyssée 70 / 10 000 → 140 / 55 000 ; DEFAULT_SHIP conforme |
| 10.11 | PASS | 36 parts, 23 x 27,8, 0 script ; vol, effets, montée ; côte à côte 0 intersection (écarts 7,0 et 2,2) |
| 10.12 | PASS | Refus sans quête, à 9 999, en vol, sur Mars, mort, id inconnu ; 40 appels → 1 accepté (50 000 → 40 000) ; changement dans les 2 sens ; Mars, plein, `deliver_mars` ; actif après relance |
| 10.13 | partiel | Captures verrouillé et possédé, choix par clic réel, livrée sur l'Odyssée. Manque : capture « achetable », achat par clic réel (fait par remote), 1366 x 768 (utilisateur ou agent principal) |
| 10.14 | partiel | Refus à distance, à sec, à pied et avec le Pionnier, avec message ; invite et repère à 100 studs ; point sur la carte. Manque le départ accepté réel par E (10.9) |
| 10.15 | partiel | Contrôle par require entièrement vert (10 astres, ids uniques, paliers 3, 4, 5, 6, 8, 9) ; le reste repose sur le Journal (système forcé non rejoué en jeu) |
| 10.16 | partiel | Z : positions conformes à Config, 150 astéroïdes, captures (station principale, Volutaire, Frimaze, Cristavel, étoile bleue). Manque la coque près de l'étoile (pas de code dans Z) |
| 10.20 | partiel | 30 quêtes `zel_`, 3 PNJ par zone en config ; enchaînement non rejoué, preuve du Journal |
| 11.1 | PASS | Modèle relancé, identique au Journal |
| 11.2 | partiel | Écarts recalculés -7,5 ; +8,6 ; +3 ; +1,3 ; +1,9 % (≤ 15 %) ; boucles non rechronométrées (agent principal) |
| 11.3 | PASS | Neptune en 3 h 42, 3 répétitions au plus, fil rouge rejoué. Le modèle donne un solde minimal de -131, couvert en jeu par le plein de secours |
| 11.4 | partiel | 3 h 01 (dans 2 h 33 à 3 h 27) ; fil rouge Zelvaris non rejoué, preuve du Journal (10.9, 10.21) |
| 11.5 | PASS | Seuls : 4,0 / 9,7 / 18,4 / 0,7 / 0,7 / 4,5 / VIP 27,9 / 0 % ; cumul 41,7 % |
| 11.6 | PASS | Tableau du modèle conforme au Journal ; parts et images/s mesurées dans les deux lieux (Z : à pied seulement) |

## Cases en attente (conversion en packages)

| Case | Constat |
|---|---|
| 10.3 | PlaceId posé, réglages de Z conformes. Aucun code ni asset dans Z (0 descendant dans ReplicatedStorage, ServerScriptService, ServerStorage). Empreintes non calculées : `tools/code_hash.luau` se lance en Edit, qui m'est interdit |
| 10.9 | Aucun saut réel possible sans code dans Z |
| 10.17 / 10.18 | 9 zones présentes, 187 à 242 parts ; 0 rayon sortant sur 6 480 ; 3 à 5 bâtiments ; SpawnLocation sur Ondrelle seule ; points de ramassage libres 52/54 (test par boîte, voir anomalie 1). Atterrissage, décollage, filet et PNJ impossibles sans code. Bords non retestés à pied |
| 10.19 | Rien à voir dans Z ; la partie « solaire forcé » n'a pas été rejouée au-delà de 10.2 |
| 10.21 | Données présentes ; enchaînement non rejoué |
| 10.22 | Parts et images/s mesurées ; manquent la durée d'un saut et les empreintes |

## Console

- **Démarrage (S)** : 0 warning, 0 erreur. **Z** : 0 warning, 0 erreur.
- **Warnings dans S, tous provoqués par mes tests** :
  - `[DataService] save Nints02 failed after 3 attempts: ...DataService:269: simulated DataStore failure` (3 fois)
  - `[DataService] lock of Nints02 not released (it expires after 300 s)` (2 fois)
  - `[DevCommands] migrateProfile failed: ...DataService:116: profile version 99 is newer than schema 2`
- Les prints « speed corrected », « refused » et « impact » viennent aussi des tests forcés. La seule erreur restante venait de mes propres scripts de test (`execute_luau`).

## Mesures

| | S | Z |
|---|---|---|
| Parts, total (budget 3 000) | 2 109 | 2 091 |
| Zone la plus chargée (budget 250) | Terre 237 | Ondrelle 242 |
| Espace | 367 | 244 |
| Marche 60 s | 60,0 img/s, p99 19,1 ms | 59,9 img/s, p99 22,2 ms |
| Vol 60 s | 59,5 img/s, p99 23,4 ms | impossible (pas de code) |
| Atterrissage sur Mars, 8 s | 60,0 img/s, p99 18,8 ms | — |
| Vol 121 s | 60,0 img/s, p99 19,1 ms | — |

Zones de S : Terre 237, Mars 212, Lune 173, Mercure 176, ceinture 176, Vénus 156, Saturne 155, Neptune 155, Jupiter 151, Uranus 151.
Zones de Z : Ondrelle 242, Tessèle 217, Nacrine 211, Volutaire 209, Frimaze 208, Cristavel 195, Ignavelle 190, ShardBelt 188, Sirocelle 187.

## Anomalies et remarques (aucune ne fait échouer une case)

1. **Z, points de ramassage** : à ShardBelt (85, -85), un `Props.Boulder` contient le point à y = 20 003, mais pas à y = 20 002. À Tessèle (85, 85), un `Props.Slab` touche une boîte 3x4x3 autour du point, mais pas le point lui-même. Reproduction : playtest Z, `GetPartBoundsInBox` en (7585, 20004, -85) et (12585, 20004, 85). À vérifier avec un vrai échantillon une fois le code dans Z.
2. **Z, `SunRaysEffect.Enabled` = true**, alors qu'il est désactivé dans S. Sans effet visible relevé.
3. **S, ceinture** : un personnage placé à l'intérieur de la roche `Mantle`, sous la plateforme, reste à terre environ 3 s après le retour du filet (8/8). Placement artificiel : une chute normale n'entre pas dans la roche.
4. **S, HUD** : le libellé du repère de navigation collé au bord de l'écran peut recouvrir le panneau du tutoriel ou le rappel de quête (fenêtre 810 x 404).
5. **S, Neptune** : le toit de `MainModule` atteint le rayon des garde-corps (x = -146). Cela ne compte que si l'on peut monter sur un toit à 21 studs ; je n'ai pas réussi à pied.
6. **S, reçu avec DataStore en échec** : les crédits sont ajoutés en mémoire aussitôt (46 460 → 46 760) alors que la réponse est NotProcessedYet. Au nouvel essai : PurchaseGranted, sans second gain. Comportement cohérent, signalé pour information.

Total : 68 PASS / 0 FAIL (17 partiels, 7 en attente).


## Partiels rejoués ensuite par l'agent principal (2026-12-22)

| Case | Bilan | Preuve |
|---|---|---|
| 1.4 | complet | orientation à la souris testée à la main par l'utilisateur (« Demandes à l'utilisateur », cochée) |
| 7.4 | complet | achat de test du petit pack fait par l'utilisateur (Journal, 2026-12-22) |
| 8.1 | complet | deux joueurs simulés par `StudioTestService` (Journal, 2026-12-22) |
| 9.5 | complet | PNJ ajouté dans `Config/Npcs` seul : placé, réplique lue par un appui réel sur E ; PNJ des 9 autres zones masqués (21/21 pièces chacune) |
| 9.12 | complet | tableau « fait — source » affiché dans la conversation (23 lignes, nasa.gov et usgs.gov) |
| 10.2 | complet | système de test à 2 astres : `Landing` et la carte (capture) ne voient qu'eux |
| 10.4 | complet le jour de la case | profil v1 réel relu, migré et rechargé en v2 (Journal, 10.4) ; rejoué ensuite sur 13 profils v1 de l'historique du DataStore, 0 écart |
| 10.5, 10.6 | complets le jour de la case | verrou et reçu d'un autre serveur simulés, comme le demande la Vérif (Journal) ; suite réelle en 10.9 |
| 10.7 | complet | 30 demandes en rafale par le vrai remote : un seul saut, 3 essais, profil repris |
| 10.13 | complet | captures « achetable » puis « possédé », achat par clic réel : 12 000 → 2 000 crédits |
| 10.14 | complet | invite puis départ par un appui réel sur E, écran de saut capturé, carburant inchangé (200 → 200) |
| 10.15, 10.20, 11.4 | complets le jour de la case | 22 quêtes de Zelvaris jouées en système forcé, puis fil rouge rejoué après l'équilibrage (Journal) |
| 10.16 | complet | système forcé à Zelvaris : coque 160 → 160 à 1 450 studs, 144,5 → 119 en 3 s à 1 300 studs |
| 11.2 | complet le jour de la case | 5 boucles chronométrées (Journal) ; écarts recalculés par le vérificateur |
