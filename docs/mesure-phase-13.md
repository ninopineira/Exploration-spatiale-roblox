# Phase 13 — Mesure de départ et banc d'essai (case 13.1, 2026-12-23)

Lieu solaire, avant toute modification du code. Positions et tailles exactes en 1366 × 768 : `docs/ui-pc-avant-phase-13.txt`.

## Ce que le MCP sait simuler

| Entrée | Simulable | Outil | Valeur reçue côté client |
|---|---|---|---|
| Téléphone, tablette | oui | `StudioDeviceSimulatorService:SetDeviceAsync`, avant le playtest | `PreferredInput = Touch` ; écran utile 705 × 338 (Galaxy A06), 750 × 381 (iPhone 17 Pro), 1179 × 819 (iPad) |
| Toucher | oui | `user_mouse_input` | `InputBegan` de type `Touch`, `Activated` du bouton avec `Touch` |
| Glisser | oui | `mouseButtonDown`, `moveTo`, `mouseButtonUp` | `Touch` avec `Delta` de 2,8 px environ par image ; 100 px demandés, 100 px reçus |
| `TouchDelta` dans une `InputAction` | oui | même geste | déplacement **divisé par la durée de l'image** (2,8 px → 175), puis 0 à chaque image : c'est une vitesse en px/s, pas des pixels |
| Deux doigts à la fois | non | — | un seul pointeur ; le second se remplace par `Fire` |
| Touche de clavier | oui | `user_keyboard_input` | type `Keyboard` ; `PreferredInput` repasse à `KeyboardAndMouse` |
| Bouton de manette par `user_keyboard_input` | non | — | `ButtonX`, `ButtonR2`, sticks et croix arrivent avec le type `Keyboard` : aucune `InputAction` ne réagit |
| Manette branchée | oui | ouvrir la fenêtre Controller Emulator (`open_plugin`, `ControlsEmulator`) | `PreferredInput = Gamepad`, 1 manette ; la fermer la débranche |
| Boutons de la fenêtre Controller Emulator | non | — | son contenu n'est pas lisible par script, donc pas de position à cliquer ; aucune touche envoyée à la fenêtre n'arrive au jeu |
| Appareil Xbox One seul | en partie | `SetDeviceAsync("xbox")` | écran 1919 × 1079, mais `PreferredInput = KeyboardAndMouse` tant que la fenêtre de la manette est fermée |
| `InputBinding:Fire` sur une liaison `Scriptable` | oui | `execute_luau` (Client) | `GetState()` = (0,3 ; −0,7) pour (0,3 ; −0,7) injecté |
| Parcours du focus | oui | `SelectedObject`, puis flèches et Entrée | le focus passe d'un bouton à l'autre, Entrée l'active ; manette débranchée |

**Outil retenu pour la manette** : la fenêtre Controller Emulator branche la manette, et `tools/ui_drive.luau` injecte les valeurs par une liaison `Scriptable` ajoutée à l'action. Les `KeyCode` des liaisons se vérifient par lecture. Un vrai bouton reste à essayer par l'utilisateur.

**Piège** : avec une encoche, `user_mouse_input` vise trop à gauche avec `instance_path` (47 px sur Galaxy A06). Il faut donner `x = AbsolutePosition.X + 47` et `y = AbsolutePosition.Y`.

**`Workspace.PlayerScriptsUseInputActionSystem`** : illisible par script (capacité `RobloxScript`) et absent d'`inspect_instance`. Déduit par l'essai : une valeur injectée dans l'action `MoveAction` de Roblox pendant 1 s déplace le personnage de 16,0 studs dans le lieu solaire et de 16,2 dans Zelvaris. Les commandes de Roblox passent donc par l'Input Action System dans les deux lieux ; rien à changer.

## Défauts relevés par `tools/ui_check.luau`

Nombre de défauts ; entre parenthèses, la plus petite taille de texte.

| Écran | Galaxy A06 | iPhone 17 Pro | iPad 10 | 1366 × 768 |
|---|---|---|---|---|
| HUD à pied | 7 (16) | 7 (16) | 7 (16) | 1 (16) |
| HUD posé | 4 (16) | 3 (16) | 1 (16) | 1 (16) |
| HUD en vol | 4 (16) | 4 (16) | 2 (16) | 2 (16) |
| Atelier | 46 (6,6) | 41 (7,5) | 11 (16) | 12 (16) |
| Hangar | 51 (6,6) | 46 (7,5) | 8 (16) | 9 (16) |
| Boutique | 44 (6,6) | 39 (7,5) | 10 (16) | 11 (16) |
| Livrées | 39 (6,6) | 34 (7,5) | 11 (16) | 12 (16) |
| Journal | 20 (10,5) | 7 (12,1) | 5 (16) | 5 (16) |
| Carte | 49 (8,2) | 49 (9,4) | 28 (16) | 28 (16) |
| Dialogue | 7 (12,1) | 7 (13,9) | 5 (16) | 5 (16) |
| Mini-jeu, minutage | 4 (14,7) | 4 (16) | 2 (16) | 2 (16) |
| Mini-jeu, fils (5) | 13 (14,7) | 13 (16) | 11 (16) | 11 (16) |

Le tutoriel est affiché dans les trois HUD. Une capture par écran et par appareil a été faite.

- Sur téléphone, les panneaux sont réduits en bloc : boutons de 16 px de haut dans l'Atelier, 12 px par astre sur la carte.
- Sur iPad, tout est lisible, mais les boutons font 32 à 40 px au lieu de 44.
- Les boutons Carte et Quêtes et le rappel de quête recouvrent le joystick de Roblox sur les trois appareils tactiles ; sur téléphone, ils recouvrent aussi le bandeau de vol.
- Le bouton Atelier et le haut des grands panneaux passent sous la barre du haut de Roblox.

## Images par seconde, émulation Galaxy A06, 1 min chacune

| Situation | Images/s | 99e centile | Pire image |
|---|---|---|---|
| À pied, Terre | 60,0 | 18,4 ms | 31,4 ms |
| En vol, de la Terre vers le Soleil | 60,0 | 18,7 ms | 20,9 ms |

Le processeur est celui du PC : ces valeurs ne prédisent pas celles d'un vrai téléphone.

# Performance mobile (case 13.13, 2026-12-23)

Émulation Galaxy A06, Studio en qualité graphique 1 (la plus basse). `tools/perf_bench.luau` fait tourner la caméra autour de chaque zone ; `UiDrive.flightBench` mesure le vol. **Le processeur est celui du PC** : ces images/s ne prédisent pas celles d'un vrai téléphone. Les nombres d'appels de dessin, de triangles et de parts, eux, valent aussi sur téléphone.

## Zones du système solaire, avant → après

| Zone | Parts | Images/s | 99e centile (ms) | Appels de dessin | Triangles |
|---|---|---|---|---|---|
| Mercure | 551 | 60,0 → 60,0 | 19,0 → 18,7 | 30 → 30 | 14 504 → 14 504 |
| Vénus | 581 | 60,0 → 60,0 | 18,6 → 18,5 | 64 → 64 | 34 316 → 34 304 |
| Terre | 585 | 60,0 → 60,0 | 18,5 → 18,5 | 60 → 49 | 27 065 → 25 941 |
| Lune | 583 | 60,0 → 60,0 | 18,5 → 18,2 | 38 → 63 | 19 020 → 22 352 |
| Mars | 567 | 60,0 → 60,0 | 18,6 → 18,6 | 36 → 36 | 16 352 → 16 352 |
| Ceinture | 549 | 60,0 → 60,0 | 18,8 → 18,6 | 35 → 35 | 18 143 → 18 167 |
| Jupiter | 583 | 60,0 → 60,0 | 18,6 → 18,8 | 39 → 39 | 21 075 → 21 075 |
| Saturne | 577 | 60,0 → 60,0 | 18,7 → 18,8 | 58 → 58 | 25 064 → 25 076 |
| Uranus | 577 | 60,0 → 60,0 | 18,8 → 19,1 | 52 → 52 | 23 421 → 23 433 |
| Neptune | 582 | 60,0 → 60,0 | 18,5 → 18,6 | 46 → 46 | 22 843 → 22 867 |

Aucune zone n'a été modifiée. L'écart entre la Terre et la Lune vient du vaisseau, posé sur la Terre avant et sur la Lune après.

## Zones de Zelvaris (aucun changement prévu dans les zones, une seule mesure)

| Zone | Parts | Images/s | 99e centile (ms) | Appels de dessin | Triangles |
|---|---|---|---|---|---|
| Frimaze | 556 | 60,0 | 18,4 | 39 | 18 446 |
| Cristavel | 556 | 60,0 | 18,3 | 42 | 16 557 |
| Sirocelle | 562 | 60,0 | 18,4 | 39 | 22 058 |
| Ondrelle | 582 | 60,0 | 18,5 | 70 | 36 596 |
| Nacrine | 562 | 60,0 | 18,3 | 33 | 36 305 |
| Ignavelle | 590 | 60,0 | 18,2 | 35 | 17 599 |
| ShardBelt | 553 | 60,0 | 18,2 | 28 | 26 403 |
| Volutaire | 566 | 60,0 | 18,2 | 52 | 27 133 |
| Tessele | 553 | 60,0 | 18,1 | 28 | 14 130 |

Zelvaris a été mesuré avec l'ancien code client : ses packages ne sont pas encore republiés.

## Vol Terre → Lune (7 s), vaisseau en panne

| Phase | Images/s | 99e centile (ms) | Appels de dessin | Triangles |
|---|---|---|---|---|
| Décollage | 59,8 → 60,0 | 21,0 → 18,5 | 62 → 62 | 22 883 → 22 803 |
| Vol | 60,0 → 60,0 | 18,8 → 18,6 | 44 → 44 | 17 680 → 17 571 |
| Atterrissage | 60,0 → 60,0 | 18,6 → 18,4 | 57 → 57 | 19 793 → 19 701 |

## Effets et mémoire

| Par vaisseau, au boost et en panne | Ordinateur | Tactile |
|---|---|---|
| Particules par seconde, au plus | 230 | 115 |
| Durée de la traînée | 0,70 s | 0,35 s |

- Mémoire graphique du client : textures 125 Mo, parts 7 Mo, meshes 3 Mo, particules 15 Mo, interface 41 à 48 Mo. Parts physiques : 28 Mo. La mémoire totale lue dans Studio comprend l'éditeur : elle ne dit rien du téléphone.
- Ombres : aucun appel de dessin en qualité 1, donc rien à alléger. Les imposteurs du ciel restent : sans eux, le ciel est vide en qualité basse.
- Parts des lieux, en Edit : 5 052 (solaire, dont 367 dans l'espace) et 4 379 (Zelvaris, dont 244).
