# Phase 14 — Mesures (lieu solaire)

## Protocole

- Outils : `tools/perf_bench.luau` (images/s, appels de dessin, triangles), `tools/photo_tour.luau` (6 points de vue de `Config/Viewpoints`), `tools/zone_print.luau` (empreinte des zones), `tools/lighting_print.luau` (éclairage).
- Ordinateur : appareil simulé personnalisé « PC_1366x768 » (forme `Desktop`, fenêtre utile 1365 × 768), qualités 21 et 10. Téléphone : émulation Galaxy A06 (705 × 338), qualité 1. **Le processeur et la carte graphique (Intel Iris Xe) sont ceux du PC** : ces images/s ne prédisent pas celles d'un vrai téléphone.
- Chaque valeur est la médiane de 3 passages. En qualité 21, 25 s de préchauffage, une seule fenêtre Studio, Blender au repos. Une série dont l'écart entre passages atteint 5 % est refaite.
- La dérive d'une série à l'autre atteint 10 % sur ce PC (échauffement) : on mesure la Lune, qui ne change pas, dans la même séance que la Terre, pour distinguer une vraie baisse d'une dérive.

## 14.1 — Avant (2026-12-23)

### Ordinateur, qualité 21

| Vue | Parts | Images/s | Écart | 99e centile (ms) | Appels : scène + ombres | Triangles : scène + ombres |
|---|---|---|---|---|---|---|
| Terre, tour | 585 | 37,9 | 2,4 % | 30,8 | 70 + 87 | 24 696 + 40 467 |
| · arrivée | | 38,9 | 1,7 % | 28,8 | 64 + 18 | 22 102 + 21 252 |
| · plateforme | | 39,5 | 2,4 % | 28,2 | 34 + 18 | 17 734 + 21 234 |
| · village | | 38,7 | 1,4 % | 29,3 | 45 + 0 | 4 448 + 0 |
| · lac | | 39,7 | 1,3 % | 28,5 | 29 + 0 | 4 792 + 0 |
| · intérieur | | 41,8 | 1,4 % | 26,5 | 30 + 0 | 1 192 + 0 |
| · ensemble | | 40,9 | 2,5 % | 27,5 | 59 + 6 | 36 856 + 7 078 |
| Lune, tour | 583 | 38,3 | 1,8 % | 29,5 | 48 + 74 | 19 942 + 39 753 |
| Mars, tour | 567 | 38,0 | 1,9 % | 29,7 | 53 + 75 | 16 638 + 37 007 |

### Ordinateur, qualité 10

| Vue | Images/s | Écart | 99e centile (ms) | Appels : scène + ombres | Triangles : scène + ombres |
|---|---|---|---|---|---|
| Terre, tour | 60,0 | 0,0 % | 18,5 | 72 + 43 | 24 514 + 7 247 |
| · arrivée | 60,0 | 0,0 % | 18,2 | 64 + 24 | 21 418 + 16 572 |
| · plateforme | 60,0 | 0,1 % | 18,2 | 50 + 26 | 17 734 + 17 166 |
| · village | 60,0 | 0,1 % | 18,3 | 28 + 0 | 3 764 + 0 |
| · lac | 60,0 | 0,0 % | 18,1 | 30 + 0 | 4 792 + 0 |
| · intérieur | 60,0 | 0,0 % | 18,5 | 10 + 0 | 508 + 0 |
| · ensemble | 60,0 | 0,0 % | 18,2 | 71 + 0 | 34 708 + 0 |
| Lune, tour | 60,0 | 0,0 % | 18,5 | 58 + 38 | 19 856 + 8 713 |
| Mars, tour | 59,7 | 1,0 % | 19,0 | 50 + 39 | 16 028 + 6 095 |

### Téléphone (Galaxy A06 émulé), qualité 1

| Vue | Images/s | Écart | 99e centile (ms) | Appels de dessin | Triangles |
|---|---|---|---|---|---|
| Terre, tour | 60,0 | 0,0 % | 18,4 | 52 | 25 762 |
| · arrivée | 60,0 | 0,1 % | 18,0 | 43 | 21 560 |
| · plateforme | 60,0 | 0,1 % | 18,4 | 35 | 18 176 |
| · village | 60,0 | 0,0 % | 18,4 | 26 | 4 266 |
| · lac | 60,0 | 0,0 % | 18,5 | 29 | 5 810 |
| · intérieur | 60,0 | 0,0 % | 18,3 | 10 | 556 |
| · ensemble | 60,0 | 0,0 % | 18,1 | 50 | 24 280 |
| Lune, tour | 60,0 | 0,0 % | 18,3 | 38 | 18 882 |
| Mars, tour | 60,0 | 0,0 % | 18,6 | 36 | 16 328 |

Mémoire graphique : textures 84 Mo (le 2026-12-23 au matin, dans une session Studio plus ancienne : 125 Mo), parts 7 Mo, meshes 3 Mo, particules 15 Mo, terrain 0, interface 32 à 35 Mo, parts physiques 28 Mo.

### Empreintes (`zone_print`, en Edit)

| Zone | Parts | Empreinte |
|---|---|---|
| AsteroidBelt | 444 | 935b67f2 |
| Earth | 480 | f95c21b5 |
| Jupiter | 478 | 558b74ab |
| Mars | 462 | dcbb2c68 |
| Mercury | 446 | c53bd08f |
| Moon | 478 | 31974d23 |
| Neptune | 477 | 24580ca7 |
| Saturn | 472 | d6665c73 |
| Uranus | 472 | ef477d16 |
| Venus | 476 | ed6cd6b8 |

Terrain : 0 cellule. `MaterialService` : 0 variante.

### Éclairage (`lighting_print`, côté client)

| Lieu affiché | Ambient | OutdoorAmbient | ColorShift_Top | Brightness |
|---|---|---|---|---|
| Espace | 141622 | 1a1c2a | 000000 | 3,000 |
| Lune | 686a72 | 626674 | 040408 | 2,400 |
| Mars | 7a685e | 886c5c | 120600 | 2,300 |
| Terre | 6c6e76 | 68748c | 0a0800 | 2,500 |

Partout : `ColorShift_Bottom` 000000, `ClockTime` 14,5, `GeographicLatitude` 0, `FogStart` 0, `FogEnd` 1 000 000, `EnvironmentDiffuseScale` 0,15, `EnvironmentSpecularScale` 0,30, `ExposureCompensation` 0, `GlobalShadows` vrai, `ShadowSoftness` 0,2 ; Bloom actif (intensité 1, taille 24, seuil 2), rayons du soleil (0,01, étendue 0,1) et profondeur de champ coupés ; ciel étoilé 168387135, 3 000 étoiles, astres célestes masqués ; ni atmosphère ni nuages.

### Les 6 vues (`docs/captures/terre-avant/`)

Position de la caméra = `ShipSpot` (-40, 20 001, 0) + `eye`. Le tour relancé donne les mêmes positions au millième.

1. **Arrivée du joueur** (-100, 20 013, 24) : le joueur sur sa dalle bleue, Dubois, la plateforme gris foncé et ses 15 croix ; au fond, tour, laboratoire, village. Ciel noir étoilé, bords en blocs sombres.
2. **Plateforme et vaisseau** (56, 20 025, 72) : grande dalle presque vide, hangar en boîte grise, observatoire, fusée d'exposition. Gazon uniforme.
3. **Place du village** (86, 20 018, 30) : fontaine, bancs, trois bâtiments en boîtes aux vitres jaunes très lumineuses, arbres en boules.
4. **Lac** (-128, 20 019, 86) : disques bleus plats et opaques, bordure de sable polygonale, ponton, radeau, cabane.
5. **Intérieur de la cantine** (118, 20 009, 106) : deux tables, comptoir, plafond rouge sombre, deux néons brûlés, tableau noir vide.
6. **Vue d'ensemble** (240, 20 131, 250) : zone circulaire verte et plate, bâtiments épars, falaises en blocs, ciel d'espace.

## 14.2 — Essais, puis effacés (2026-12-23)

Tout a été fait en playtest (perdu à l'arrêt), sauf le bâtiment d'essai, supprimé ensuite. Captures : `docs/captures/essais-14.2/`.

| Essai | Mesure | Décision |
|---|---|---|
| (a) Terrain de 1 000 × 1 000 studs, herbe et lac | 632 582 cellules. Qualité 1 : **136 appels et 224 282 triangles** (tour), contre 52 et 25 762 sans lui. Qualité 21 : 27,0 images/s contre 37,9 | **Refusé** : 5 fois le budget. Solution de repli ci-dessous |
| (a bis) Terrain limité au lac (carré de 192 studs) | 2 572 cellules. Qualité 1 : 62 appels et 19 868 triangles sur la vue du lac, 58 et 28 148 sur la vue d'ensemble. Mémoire du terrain : 36 Mo | **Retenu** : terrain pour le lac et ses berges seulement |
| (b) Terrain vu d'ailleurs | Visible depuis Vénus (anneau de montagnes à l'horizon), caché par le relief depuis la Lune. `LocalTransparencyModifier` n'existe pas pour le terrain | Le client retire le terrain quand une autre zone est affichée et le remet au retour. Essai : 2 572 → 0 → 2 572 cellules ; copie 1 ms, effacement 2 ms, remise 24 ms |
| (c) Ciel, nuages, atmosphère à Y = 20 000, côté client | Posés et retirés sans reste | **Retenu**, dans `Config/Lighting` |
| (d) 100 `MeshPart` à palette | 1 modèle : **1 appel de dessin**, même avec 7 teintes différentes ; 10 modèles : 10 appels. Même coût avec `TextureID` ou `SurfaceAppearance` | Peu de modèles différents, beaucoup de copies |
| (d) Teinte d'une pièce | `TextureID` ignore la transparence de la case `tint` (elle reste blanche). `SurfaceAppearance` en mode `Overlay` laisse voir `MeshPart.Color` | `SurfaceAppearance` pour le kit et les accessoires, `TextureID` pour la végétation et le relief |
| (d) Bandeaux lumineux | Pièce Neon : aucun fichier de plus, 1 appel par modèle. Masque émissif : une image de plus à envoyer | **Pièce Neon**, de couleur foncée pour ne pas brûler |

**Solution de repli pour le terrain** : le sol plat reste une Part (herbe), avec un trou à l'endroit du lac ; les montagnes, collines et rochers sont des `MeshPart` à palette (anneau complet : 2 856 triangles, 3 modèles).

**Budget de triangles à l'écran, qualité 1** (total sous 40 000) :

| Poste | Triangles |
|---|---|
| Terrain (lac et berges) | 14 000 |
| Bâtiments | 9 000 |
| Accessoires | 3 000 |
| Végétation et relief | 7 000 |
| *Sous-total* | *33 000* |
| Reste : personnages, vaisseau, sol, chemins | 7 000 |

Par pièce : 200 triangles au plus. Après l'essai : terrain à 0 cellule, `MaterialService` à 0 variante, empreintes des 10 zones identiques à 14.1.

## 14.3 à 14.5 — Modèles importés

| Fichier | Asset | Modération | Modèles |
|---|---|---|---|
| `earth_kit.fbx` | 136967557976954 | Approved | 15 pièces de bâtiment |
| `earth_props.fbx` | 79658250950505 | Approved | 7 (6 accessoires, le globe du lampadaire à part) |
| `earth_nature.fbx` | 84071552275534 | Approved | 8 |
| `earth_relief.fbx` | 110138404620363 | Approved | 5 (3 montagnes, 2 collines) |
| `earth_special.fbx` | 91886837311871 | Approved | 5 (coupole, porte de hangar, auvent, cabine de tour, serre) |

Les 40 `MeshPart` sont dans `ServerStorage/Assets/EarthKit`, à plat, avec une seule texture (103905914862233). Tailles égales à celles de Blender au centième, 0 script, 0 `PackageLink`. Essai à pied : la porte se franchit (arrêt au centre de la pièce), le mur de fenêtre bloque.

## 14.6 — Lumière de jour

- Espace, Lune et Mars : mêmes valeurs et mêmes objets qu'en 14.1. État de l'espace identique après Terre, Lune, Terre, Mars et après 10 allers-retours.
- Ombre au sol : 40,5 contre 114,1 au soleil (**35 %**), même méthode qu'en 12.3.
- Pixels brûlés (les 3 canaux à 250 ou plus) : arrivée 0,007 %, plateforme 0,023 %, village 0,169 %, lac 0,003 %, intérieur 0,000 %, ensemble 0,003 %.
- Qualité 1 : 53 appels, 25 224 triangles, 60 images/s. Qualité 21 (fenêtre 812 × 404) : Terre 59,4 images/s, Lune 60,0 dans la même séance.

## 14.7 — Terrain et relief

- 468 parts en Edit, 573 avec les PNJ. Terrain : 2 042 cellules au lac, 0 côté client depuis Vénus, la Lune, Mars et l'espace ; le serveur garde le tout.
- 40 marches et courses avec sauts : arrêt entre les rayons 324 et 329. 3 600 rayons de 1 à 45 studs : 0 passage.
- Lac : 4 côtés au clavier. Tactile et manette : simulés par `player:Move()` (16 sur 16), le stick n'étant pas simulable par le MCP.

| Vue, téléphone (qualité 1) | Appels, avant → 14.7 | Triangles, avant → 14.7 |
|---|---|---|
| tour | 52 → 62 | 25 762 → 33 378 |
| arrivée | 43 → 44 | 21 560 → 23 056 |
| plateforme | 35 → 49 | 18 176 → 26 634 |
| village | 26 → 27 | 4 266 → 5 254 |
| lac | 29 → 44 | 5 810 → 14 010 (terrain seul : 7 744) |
| intérieur | 10 → 12 | 556 → 724 |
| ensemble | 50 → 60 | 24 280 → 28 744 |

60 images/s ; textures 89,8 Mo. Qualité 21 : Terre 32,5 images/s, Lune 36,9 dans la même séance.

## 14.8 — Matériaux

`generate_material` échoue 5 fois sur 5 (« MaterialGenTool:232: invalid argument #2 to 'assert' (string expected, got table) »), droits accordés. Repli : 3 textures raccordables de 512 px faites dans Blender (`earth_materials.fbx`, asset 98843086620845, « Approved »).

| Variante | Base | Texture | Parts (Terre seule) |
|---|---|---|---|
| Earth_Tarmac | Asphalt | 101650272086329 | 1 (plateforme) |
| Earth_Concrete | Concrete | 108256708539347 | 46 (chemins, place, socle) |
| Earth_Metal | Metal | 119095493221155 | 12 (cuves, fusée, éoliennes) |

`StudsPerTile` 16, couleur donnée par la Part. Aucun matériau de base remplacé, 0 part hors de la Terre. Qualité 1 (fenêtre PC) : 64 appels, 32 968 triangles, textures 91,2 Mo.

## 14.9 — Bâtiments

14 bâtiments refaits avec le kit (`tools/earth_buildings.luau`), 164 → 189 parts ; zone : 493 parts en Edit, 598 en jeu.

| Bâtiment | Rôle | `Building` | Parts avant → après |
|---|---|---|---|
| Canteen | cantine | open | 30 → 24 |
| Lab | laboratoire | open | 26 → 21 |
| Observatory | observatoire | open | 18 → 15 |
| Greenhouse | serre | open | 19 → 19 |
| CottageRed | maison rouge | closed | 7 → 9 |
| CottageBlue | maison bleue | closed | 7 → 9 |
| MeteoHut | météo | closed | 6 → 9 |
| Boathouse | cabane du lac | closed | 6 → 8 |
| AstroDepot | dépôt | closed | 7 → 13 |
| RocketPavilion | musée spatial | closed | 7 → 9 |
| Market | marché | closed | 10 → 12 |
| Housing | logements | closed | 10 → 17 |
| Hangar | hangar | closed | 6 → 16 |
| ControlTower | tour de contrôle | closed | 5 → 8 |

- Entrée et sortie des 4 visitables au clavier ; au tactile, simulées par `Humanoid:MoveTo`.
- Quêtes : « Les bottes de Sofiane » (`carry`) +57 crédits = 50 × 1,15 (pass VIP du compte) ; « La tournée des pompes » (`fix`) +69 = 60 × 1,15 et 1 pièce. Trajets par `PivotTo`, appuis des mini-jeux par `InputAction:Fire`.
- Qualité 1 : 73 appels, 36 990 triangles (bâtiments 8 926), textures 95,2 Mo, 60 images/s.
- Qualité 21, avant → 14.9 : tour 37,9 → 34,1 ; arrivée 38,9 → 34,9 ; plateforme 39,5 → 34,4 ; village 38,7 → 35,1 ; lac 39,7 → 34,0 (-14,4 %, au plus près du seuil) ; intérieur 41,8 → 36,3 ; ensemble 40,9 → 36,6. Lune 38,3 → 38,3.

## 14.10 — Décor et marquages

- Pelouse commune `Earth_Lawn` (LeafyGrass, texture 110978999014204, 32 studs par motif, RGB 122,188,80) sur les 4 `Ground` et l'emplacement de terrain 13. Raccord quasi invisible sur PC ; fine ligne (environ 4 % de luminosité) en qualité 1 au bord x = -132.
- Copies : EP_Lamppost 9, EP_Bench 6, EP_Crate 10, EP_Antenna 6, EP_Sign 4, EP_Barrier 8, EN_TreeRound 15, EN_TreePine 16, EN_TreeBirch 9, EN_BushRound 8, EN_BushFlower 9, EN_RockSmall 6, EN_RockMedium 6, EN_RockLarge 4.
- Marquages : un `SurfaceGui` sur `Deck`, 0 part (34 retirées), éléments groupés par `ZIndex` : 73 appels au lieu de 125 au premier essai.
- 30 poses de vaisseaux (Pionnier et second vaisseau, 15 emplacements) : 0 contact, marge de 5,8 studs. Tutoriel rejoué jusqu'au premier décollage.
- 464 parts en Edit, 569 en jeu ; 2 220 cellules de terrain.
- Terrain : une fois, le lac s'est affiché incomplet. Le client le retirait au démarrage, caméra dans l'espace, avant de l'avoir reçu en entier. Depuis, il n'y touche plus dans l'espace : 2 220 cellules à l'arrivée, 0 depuis la Lune, 2 220 au retour.

Qualité 1, au plus : PC 73 appels et 34 406 triangles ; A06 74 et 34 934.

| Vue, qualité 21 | Avant | 14.10 | Écart |
|---|---|---|---|
| tour | 37,9 | 36,4 | -4,0 % |
| arrivée | 38,9 | 37,5 | -3,6 % |
| plateforme | 39,5 | 37,4 | -5,3 % |
| village | 38,7 | 36,3 | -6,2 % |
| lac | 39,7 | 36,1 | -9,1 % |
| intérieur | 41,8 | 36,0 | -13,9 % |
| ensemble | 40,9 | 38,4 | -6,1 % |
| Lune (même séance) | 38,3 | 37,4 | -2,3 % |

## 14.11 — Ambiance

- 11 émetteurs dans `Config/Effects.ambience` (fontaine, fumées et vapeurs, pollen, brume du lac), sans part. Débit total 63/s sur ordinateur, 31,5/s au tactile ; 3 émetteurs allumés au plus (les plus proches). 0 sur la Lune, Mars et dans l'espace.
- Intérieurs (4, qualités 1 et 21) : 0,000 % de pixels brûlés ou noirs.
- Images/s, émetteur coupé → actif : fontaine 36,3 → 35,3 ; cantine 37,2 → 37,0 ; serre 36,8 → 37,0 ; cuve 36,4 → 37,0 ; arbres est 35,1 → 36,6 ; bosquet sud-est 39,4 → 39,1 ; bosquet sud 38,8 → 39,5 ; lac 31,0 → 31,5.

## 14.12 — PNJ

15 apparences distinctes (`Config/NpcLooks`), 28 parts en plus : 597 parts en jeu. PNJ des 9 autres zones identiques. Un id inconnu donne un avertissement et le PNJ est placé.

## 14.13 — Après (2026-12-24)

**Allègement** : l'objet `Clouds` du profil de la Terre est retiré. Il coûtait environ 10 % d'images/s et le ciel a déjà des nuages dans sa texture. Même séance, avec → sans : tour 35,9 → 38,5 ; intérieur 36,0 → 40,3.

Le processeur et la carte graphique sont ceux du PC, y compris en émulation : ces images/s ne prédisent pas celles d'un vrai téléphone.

### Ordinateur, qualité 21 (avant → après)

| Vue | Images/s | Écart | 99e centile (ms) | Appels : scène + ombres | Triangles : scène + ombres |
|---|---|---|---|---|---|
| Terre, tour | 37,9 → 38,9 | +2,6 % | 30,8 → 29,4 | 70 + 87 → 85 + 104 | 24 696 + 40 467 → 42 090 + 70 609 |
| · arrivée | 38,9 → 40,7 | +4,6 % | 28,8 → 28,5 | 64 + 18 → 72 + 18 | 22 102 + 21 252 → 26 800 + 21 252 |
| · plateforme | 39,5 → 39,4 | -0,3 % | 28,2 → 28,1 | 34 + 18 → 52 + 18 | 17 734 + 21 234 → 22 802 + 21 234 |
| · village | 38,7 → 41,2 | +6,5 % | 29,3 → 27,5 | 45 + 0 → 54 + 0 | 4 448 + 0 → 8 646 + 0 |
| · lac | 39,7 → 40,2 | +1,3 % | 28,5 → 28,5 | 29 + 0 → 52 + 0 | 4 792 + 0 → 31 534 + 0 |
| · intérieur | 41,8 → 39,9 | -4,5 % | 26,5 → 28,3 | 30 + 0 → 34 + 0 | 1 192 + 0 → 2 570 + 0 |
| · ensemble | 40,9 → 41,3 | +1,0 % | 27,5 → 26,9 | 59 + 6 → 67 + 7 | 36 856 + 7 078 → 41 538 + 7 098 |
| Lune, tour | 38,3 → 37,9 | -1,0 % | 29,5 → 30,1 | 48 + 74 → 48 + 74 | 19 942 + 39 753 → 19 942 + 39 753 |
| Mars, tour | 38,0 → 36,6 | -3,7 % | 29,7 → 30,8 | 53 + 75 → 53 + 76 | 16 638 + 37 007 → 16 578 + 37 007 |

La Lune a un écart entre passages supérieur à 5 % dans ses deux séries (7,1 % puis 23,1 %, un passage isolé chacune) ; les deux médianes concordent (37,5 et 37,9).

### Ordinateur, qualité 10

60 images/s partout (Terre et ses 6 vues, Lune, Mars), comme avant. Terre, tour : 105 + 49 appels, 37 008 + 12 071 triangles.

### Téléphone (Galaxy A06 émulé), qualité 1 (avant → après)

| Vue | Images/s | 99e centile (ms) | Appels (80 au plus) | Triangles (40 000 au plus) |
|---|---|---|---|---|
| Terre, tour | 60,0 → 60,0 | 18,4 → 18,3 | 52 → 73 | 25 762 → 35 230 |
| · arrivée | 60,0 → 60,0 | 18,0 → 18,5 | 43 → 52 | 21 560 → 25 268 |
| · plateforme | 60,0 → 60,0 | 18,4 → 18,5 | 35 → 60 | 18 176 → 26 056 |
| · village | 60,0 → 60,0 | 18,4 → 18,5 | 26 → 34 | 4 266 → 8 736 |
| · lac | 60,0 → 60,0 | 18,5 → 18,2 | 29 → 50 | 5 810 → 13 434 |
| · intérieur | 60,0 → 60,0 | 18,3 → 18,5 | 10 → 16 | 556 → 2 286 |
| · ensemble | 60,0 → 60,0 | 18,1 → 18,2 | 50 → 64 | 24 280 → 33 476 |
| Lune, tour | 60,0 → 60,0 | 18,3 → 18,2 | 38 → 38 | 18 882 → 18 882 |
| Mars, tour | 60,0 → 60,0 | 18,6 → 18,5 | 36 → 36 | 16 328 → 16 316 |

Parts de la Terre, PNJ compris : 585 → 597 (600 au plus). Mémoire : textures 84 → 101 Mo (150 au plus), parts 7 → 7,3, meshes 3 → 3,3, particules 15 → 15,4, terrain 0 → 31,2, interface 32 à 35 → 40, parts physiques 28 → 36.

Piège de mesure : le banc laisse le personnage sur la dernière zone mesurée. En qualité 1, une photo prise ensuite ailleurs est vide, car Roblox ne dessine pas ce qui est loin du personnage. Le ramener avant de photographier.

## 14.18 — Terrain (2026-12-24)

Sol et relief en terrain Roblox (`tools/earth_terrain.luau`) : 138 138 cellules, 24 parois invisibles, 400 parts dans la zone (533 en jeu avec les PNJ). L'herbe à brins est limitée à des touffes : partout, elle coûtait trop d'images/s. Le processeur et la carte graphique sont ceux du PC, y compris en émulation.

### Ordinateur, qualité 21 (1365 × 768)

| Vue | 14.13 | Avant, même séance | Après (3 passages, médiane) | Écart à 14.13 | Appels : scène + ombres | Triangles : scène + ombres |
|---|---|---|---|---|---|---|
| Terre, tour | 38,9 | 45,1 | 35,8 | -8 % | 172 + 449 | 318 553 + 1 074 549 |
| · arrivée | 40,7 | 43,9 | 33,7 | -17 % | 162 + 18 | 276 386 + 21 252 |
| · plateforme | 39,4 | 45,6 | 41,0 | +4 % | 128 + 18 | 224 171 + 21 234 |
| · village | 41,2 | 45,7 | 39,0 | -5 % | 118 + 0 | 186 318 + 0 |
| · lac | 40,2 | 41,6 | 36,2 | -10 % | 99 + 0 | 167 472 + 0 |
| · intérieur | 39,9 | 42,5 | 42,9 | +8 % | 51 + 0 | 92 231 + 0 |
| · ensemble | 41,3 | 43,2 | 37,3 | -10 % | 177 + 6 | 299 319 + 7 078 |
| Lune, tour (témoin) | 37,9 | 35,6 | 40,3 | +6 % | 48 + 74 | 19 894 + 39 753 |

- La vue « arrivée » est à la limite : 38,4 i/s (-6 %) à la série précédente (crête de falaise d'avant la dernière passe, mêmes triangles de scène), 33,7 à la dernière, puis 5 relevés de 28,8 à 36,9 (médiane 34,2, -16 %). La mesure est très dispersée.
- Comparé à la mesure « avant » de la même séance, le tour perd 21 %.

### Ordinateur, qualité 10

Terre, tour 60,0 ; vues de 59,2 à 60,4 ; Lune 59,9 (avant : 59,8 à 60,1). Terre, tour : 173 + 115 appels, 231 113 + 276 728 triangles.

### Téléphone (Galaxy A06 émulé, 705 × 338, tactile), qualité 1 (avant → après)

| Vue | Images/s | 99e centile (ms) | Appels | Triangles |
|---|---|---|---|---|
| Terre, tour | 60,0 → 60,0 | 18,8 | 74 → 127 | 35 192 → 103 008 |
| · arrivée | 60,0 → 60,0 | 18,1 | → 110 | → 92 076 |
| · plateforme | 60,0 → 60,0 | 18,5 | → 105 | → 79 966 |
| · village | 60,0 → 60,0 | 18,4 | → 76 | → 64 410 |
| · lac | 60,0 → 60,0 | 18,5 | → 89 | → 69 358 |
| · intérieur | 60,0 → 60,0 | 18,3 | → 20 | → 8 378 |
| · ensemble | 60,0 → 60,0 | 18,1 | → 131 | → 123 346 |
| Lune, tour | 60,0 → 60,0 | 18,1 | 38 → 38 | 18 810 → 18 858 |

Vues « avant » de la même séance : 16 à 64 appels, 2 290 à 33 480 triangles. Appels (80) et triangles (40 000) sont dépassés : ce sont des repères pour une zone semi-réaliste.

### Mémoire client (Mo)

| Étiquette | PC 21, avant → après | Téléphone, avant → après |
|---|---|---|
| Textures | 74,9 → 71,6 | 78,3 → 71,6 |
| Terrain (GraphicsTerrain) | 31,2 → 43,8 | 31,2 → 43,8 |
| Voxels (TerrainVoxels) | 0,1 → 8,5 | → 8,5 |
| Total | 2 663 → 2 909 | 2 622 → 2 654 |

Sur la Lune, terrain de la Terre retiré : GraphicsTerrain 32,1, TerrainVoxels 11,5. Parts 7,5, meshes 6,8, particules 15,4, parts physiques 30,6.

### Retrait et remise du terrain

Étalés sur plusieurs images (`Flight.terrainSlice`, `terrainBudget`) : 0,9 à 1 s chacun, image la plus longue 31 ms (47 ms après 19 inversions rapides, 51 ms avec un atterrissage en fondu). Cellules identiques avant et après. Mesuré avant la dernière passe sur la crête.

Captures : `docs/captures/terre-semi-realiste/14.18/` (6 vues PC et `phone-*`).

## 14.19 — Banc d’essai des modèles (2026-12-24)

| Modèle | Méthode | Origine (asset) | Parts | Triangles | Textures | Mémoire des textures (calcul) | Appels de dessin |
|---|---|---|---|---|---|---|---|
| Arbre | generate_mesh | 140299562168134 | 1 | 3 996 | 1 (1 024) | 1,3 Mo | 1 |
| Arbre | Creator Store | 96924659951632 (Stridity_1234) | 2 | 8 633 | 4 (taille illisible) | non connue | 2 |
| Arbre | Blender | 127821779048715 | 2 | 1 947 | 3 (1 024 et 2 × 512 × 1 024) | 2,7 Mo | non relevé |
| Rocher | generate_mesh | 101215130780001 | 1 | 1 166 | 1 (1 024) | 1,3 Mo | 1 |
| Rocher | Creator Store | 117784609380408 (r4y_fx76) | 2 | 1 564 | 4 (3 × 1 024, 1 de 4) | 4,0 Mo | 1 |
| Rocher | Blender | 118882556109114 | 1 | 990 | 3 (512) | 1,0 Mo | non relevé |
| Module lunaire | generate_mesh | 128060289813695 | 1 | 5 898 | 1 (1 024) | 1,3 Mo | 1 |
| Module lunaire | Creator Store | 3505316709 (moven_tosh) | 516 | 24 470 | 0 | 0 | 20 |
| Module lunaire | Blender | 127079384126603 | 2 | 4 303 | 4 (1 024) | 5,3 Mo | non relevé |

- 0 script dans les 9 modèles. Écartés après essai : 5 autres arbres, 1 rocher et 1 module du Creator Store (1 564 à 27 696 triangles).
- Mémoire des textures : calculée (1 octet par pixel compressé, mipmaps comprises), pas mesurée ; celle des maillages est négligeable à cette échelle. Les cartes PBR de Blender ne servent pas pour l’instant (voir ci-dessous) : une seule image par matériau est affichée.
- Captures : `docs/captures/banc-14.19/` (ensemble, trois modèles à 50 studs, chacun à 10 studs, en qualité 21 et 1). Prises dans l’éditeur, sous l’éclairage de jour de la Terre remis ensuite à l’identique. À 50 studs, de gauche à droite : generate_mesh, Creator Store, Blender.
- **Images envoyées le jour même** : Roblox n’a pas encore produit leur version compressée (KTX2). `SurfaceAppearance` reste grise ; `TextureID` se rabat sur l’image d’origine, parfois après un premier échec.
- Recommandation : **Blender** pour les quatre types d’objets ; `generate_mesh` en secours pour un objet unique. Le banc est retiré de `Workspace`.

## 14.20 à 14.23 — Vaisseau, décor, PNJ et optimisation (2026-12-24)

Mesures finales, textures visibles, avec le vaisseau, les PNJ de style Roblox et tout le décor remis. Trois passages, médiane, PC sur secteur (une première série, sur batterie, est écartée : la Lune y tombait à 25 images/s). Le processeur et la carte graphique sont ceux du PC, y compris en émulation : seul un vrai téléphone confirmera.

### Ordinateur, qualité 21 (1365 × 768)

| Vue | 14.13 | Final | Écart | 99e centile (ms) | Appels : scène + ombres | Triangles : scène + ombres |
|---|---|---|---|---|---|---|
| Terre, tour | 38,9 | 33,1 | -14,9 % | 35,6 | 245 + 533 | 402 941 + 1 273 309 |
| · arrivée | 40,7 | 35,8 | -12,0 % | 32,6 | 224 + 18 | 349 470 + 21 252 |
| · plateforme | 39,4 | 38,2 | -3,0 % | 30,6 | 156 + 18 | 257 856 + 21 234 |
| · village | 41,2 | 36,0 | -12,6 % | 31,5 | 144 + 0 | 215 408 + 0 |
| · lac | 40,2 | 35,0 | -12,9 % | 32,7 | 110 + 0 | 186 342 + 0 |
| · intérieur | 39,9 | 44,1 | +10,5 % | 26,8 | 60 + 0 | 97 151 + 0 |
| · ensemble | 41,3 | 34,3 | **-16,9 %** | 33,2 | 285 + 6 | 428 291 + 7 078 |
| Lune, tour (témoin, avant et après) | 37,9 | 40,2 et 41,9 | +6 à +11 % | 30,6 | 48 + 74 | 19 892 + 36 143 |

- **Vue d'ensemble à la limite de 15 %** : -16,9 % dans cette série, -13,7 % dans la suivante (8 relevés de 33,4 à 36,5, médiane 35,65). C'est une vue aérienne de comparaison, que le joueur n'a pas à pied. Essais dans la même séance : sans les 26 arbres éloignés, 35,6 à 36,1 images/s ; sans les PNJ, 34,2 ; niveau de détail « Performance » sur les arbres, 33,9 à 35,0. Bloom, rayons, atmosphère, ombres : aucun gain. Feuillage opaque : 37,6, mais les trous entre les feuilles se remplissent. Le coût vient surtout du terrain. Décor gardé.
- La Lune, inchangée, est plus rapide que le jour de 14.13 : la vraie baisse de la Terre est donc un peu plus forte que l'écart affiché.
- **Qualité 10**, relevée sur batterie, un passage : Terre de 50,3 (lac) à 59,1 ; Lune 54,1. Sur secteur, sans les PNJ ni le décor remis, la Terre donnait 54,2 à 60,0 et la Lune 60,0.

### Téléphone (Galaxy A06 émulé, 705 × 338), qualité 1

| Vue | Images/s | 99e centile (ms) | Appels | Triangles |
|---|---|---|---|---|
| Terre, tour | 60,0 | 18,4 | 207 | 196 502 |
| · arrivée | 60,0 | 18,2 | 177 | 171 636 |
| · plateforme | 60,0 | 18,2 | 140 | 122 198 |
| · village | 60,0 | 18,3 | 104 | 96 612 |
| · lac | 60,0 | 18,3 | 103 | 90 688 |
| · intérieur | 60,0 | 18,3 | 27 | 14 314 |
| · ensemble | 60,0 | 18,4 | 220 | 233 909 |
| Lune, tour | 60,0 | 18,3 | 38 | 18 822 |

Cibles d'images/s (55) et de 99e centile (33,3 ms) tenues. Textures : 129,4 Mo dans cette série, mais 194,9 Mo plus tard dans la même séance (non-régression) ; la mesure qui compte est celle du Studio relancé, plus bas : **145,5 Mo, cible tenue**. Appels et triangles : repères dépassés, notés.

### Mémoire client (Mo)

| Étiquette | 14.18 | Final, PC 21 | Final, téléphone |
|---|---|---|---|
| Textures | 71,6 | 132,5 | 129,4 |
| Textures des personnages | non relevé | 30,1 | 30,1 |
| Maillages | 6,8 | 42,7 | 42,7 |
| Terrain | 43,8 | 32,1 (relevé depuis la Lune) | 32,1 (relevé depuis la Lune) |
| Voxels | 8,5 | 12,2 | 12,1 |
| Total du processus, éditeur compris | 2 654 à 2 909 | 3 913 à 4 013 | 3 817 |

La séance Studio était très longue : ces étiquettes gardent des images de l'éditeur, et varient de 129 à 195 Mo pour les textures. À relever dans un Studio relancé, puis sur un vrai téléphone.

**Essai pour isoler le jeu (téléphone émulé, qualité 1)** : 158,5 Mo dans l'éditeur avant même le test ; 193,0 Mo après les 6 vues et les 15 PNJ ; 113,0 Mo une fois les images des modèles, du ciel, des vêtements et du terrain retirées, sans changement 20 s plus tard. Au moins 80 Mo viennent donc de ces images. Les 113 Mo restants mêlent l'éditeur, l'interface et peut-être des images du jeu gardées en cache : la cible de 150 Mo n'est ni prouvée ni démentie.

**Mesure finale, Studio relancé (téléphone émulé, tactile, qualité 1)** : 80,4 Mo dans l'éditeur avant le test, 140,8 à l'arrivée, **145,5 Mo** après les 6 vues et les 15 PNJ, et toujours 145,5 après 20 s de plus. Cible de 150 Mo tenue, avec 4,5 Mo de marge, part de l'éditeur comprise. Les textures des personnages (avatar du joueur et PNJ) sont comptées à part : 36,1 Mo. Maillages 3,9, terrain 44,4, voxels 8,6 ; 60,0 images/s, 99e centile 18,4 ms.

### PNJ : réalistes, puis style Roblox

| Version des 15 PNJ | Mémoire | Parts | Triangles |
|---|---|---|---|
| Corps réalistes, images de 1 024 px | 70,7 Mo (PC) | 30 | 16 000 à 20 000 chacun |
| Corps réalistes, images de 512 px | 23,4 Mo (téléphone) | 30 | 16 000 à 20 000 chacun |
| **Style Roblox (gardés)** | **6,7 Mo** (téléphone) | 109 | 20 900 en tout |

- Écarts mesurés avec et sans les PNJ, dans une même séance, après les avoir tous affichés de près. Gain : 16,7 Mo par rapport à la version de 512 px. Sur PC en qualité 21, les 15 PNJ alignés à l'écran ajoutent 26,6 Mo.
- Projection : 7 ou 8 parts par PNJ, comme le gabarit ; les 600 parts par zone et 6 500 par lieu tiennent.

### Décor remis

7 arbres, 4 buissons, 1 rocher, 3 caisses et 2 barrières, soit 24 parts. Total : 40 arbres, 14 buissons, 4 rochers isolés, 10 caisses, 8 barrières. Zone : 381 parts en Edit, 490 en jeu (600 au plus). `zone_check` : 0 défaut.

### Vaisseau (14.20)

| | Avant | Après |
|---|---|---|
| Masse, centre de masse, siège, attachments | 338,263 | identiques |
| Encombrement (studs) | 14 × 5,5 × 20 | identique |
| Vitesse de croisière, avec boost | 57,5 et 115 | identiques |
| Triangles | non relevé | 6 011 |

Vues avec le vaisseau posé (arrivée, plateforme) : dans les tableaux ci-dessus.

### Optimisation (14.23)

- 3 `MaterialVariant` partagées, 10 images distinctes sur les modèles, 1 024 px au plus ; 6 `PointLight` ; 3 émetteurs allumés au plus, 63 particules/s sur ordinateur et 31,5 au tactile (14.11).
- Petits objets : `CastShadow`, `CanTouch` et `CanQuery` coupés ; restent la plaque de la fusée (ombre) et le `ShipSpot` (invisible). Collisions en `Box` ou `Hull`, sauf chênes, murs à porte et fontaine (`PreciseConvexDecomposition`).
- Personnage envoyé contre 16 types d'objets, 107 passages : aucun blocage, aucun gros modèle traversé. Il contourne, ou grimpe sur la fontaine, les rochers et la fusée (pente maximale par défaut de Roblox).
- **Herbe en relief au tactile : retirée.** En émulation, 60 images/s avec ou sans brins, mais ils ajoutent 11 % (lac) à 39 % (arrivée) de triangles. Le PC ne peut pas prouver qu'un téléphone les supporte : à revoir après l'essai sur un vrai appareil.

### Autres zones

Empreintes des 9 autres zones identiques à 14.1 ; terrain 138 138 cellules. Captures : `docs/captures/terre-semi-realiste/14.22/` (6 vues PC et `phone-*`), `docs/captures/pnj-14.22/`, `docs/captures/vaisseau-14.20/`.
