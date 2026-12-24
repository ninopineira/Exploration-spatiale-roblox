# Style graphique : semi-réaliste (modèle : la Terre)

> **Le style « low-poly stylisé » est abandonné (2026-12-24)**, au profit du style semi-réaliste décrit ici. La partie « Ancienne recette », plus bas, décrit ce qui est encore en place sur la Terre : ne l'applique à aucune nouvelle zone. La case 14.24 la remplacera par la recette complète.

## Direction semi-réaliste

**Référence** : la berge du lac de la Terre (herbe en relief, terre, eau). Tout le reste doit s'accorder avec elle, sans mélange de deux styles.

| Élément | Règle | Interdit |
|---|---|---|
| Sol naturel, collines, montagnes, falaises, affleurements, gros rochers | terrain Roblox texturé (herbe, terre, roche, ardoise, sable, boue, neige…), peint selon la pente et l'altitude | sol en Part unie, relief en maillage à facettes |
| Zones herbeuses | herbe en relief, comme au bord du lac, y compris au pied des bâtiments | pelouse lisse d'une seule couleur |
| Sentiers | terre ou gravier, transitions douces avec l'herbe | bord net entre deux couleurs unies |
| Arbres, buissons, petits rochers isolés | vrais modèles texturés : écorce, feuillage, roche | facettes, aplats de couleur |
| Bâtiments | matériaux texturés (Concrete, Metal, DiamondPlate, Slate, Asphalt, Wood, Glass…) et `MaterialVariant` partagées | surface visible en SmoothPlastic ou en Plastic uni |
| Objets reconnaissables | vrais modèles 3D : `generate_mesh`, Creator Store nettoyé de tout script, ou Blender | assemblage de pavés et de cylindres |
| Murs, dalles, plateformes | primitives permises, avec un matériau texturé | |
| Vaisseaux | modèles 3D texturés, comportement en vol inchangé | assemblage de primitives, surface unie en SmoothPlastic |
| PNJ | proportions Roblox R15, tenue cohérente avec le rôle, visages et couleurs variés | accessoires et vêtements superposés en nombre |

**Règle des rochers** :

- falaise, affleurement, rocher intégré au relief, ou rocher de plus de 10 studs environ : **terrain** (roche, ardoise), pour garder la même texture que le sol ;
- rocher isolé plus petit : **modèle**, fait avec la méthode retenue au banc d'essai (14.19).

Chaque astre a ses propres matériaux : pas d'herbe partout (phase 15).

**À compléter par la phase 14** :

- méthode par type d'objet : banc d'essai (14.19), choix de l'utilisateur ;
- recette des PNJ (tenue par rôle, source des vêtements, nombre d'accessoires, coût d'un PNJ) : 14.22, reprise dans les autres zones par la phase 15 ;
- cibles téléphone, images/s et mémoire client : 14.23. D'ici là, cibles provisoires de la phase 13 : 55 images/s en émulation, 30 sur un vrai téléphone, 150 Mo de textures ; la mémoire client totale est mesurée en 14.17, pas encore de cible ;
- matériaux par type de sol, règles de pente et d'altitude, variantes, règles d'optimisation : 14.24.

---

# Ancienne recette (low-poly, abandonnée)

Restent utiles pour la suite : la lumière (section 2), les règles de placement (section 6) et les pièges (section 8). La palette, le kit, les matériaux et le relief (sections 1, 3, 4 et 5) seront remplacés.

Cette partie décrit le style posé sur la Terre par les cases 14.1 à 14.16. Les valeurs sont celles du jeu. Sources : `Config/Lighting`, `ServerStorage/Assets/EarthKit`, `MaterialService`, `assets/blender/palette.json`, `tools/earth_terrain.luau`, `tools/earth_buildings.luau`, `tools/earth_decor.luau`.

**L'idée en une phrase** : des volumes simples à facettes, des aplats de couleur vifs, une lumière de jour franche, et peu de modèles différents copiés beaucoup de fois.

## 1. Palette

Une seule texture (`rbxassetid://103905914862233`) sert à tout le kit. Codes RGB :

| Rôle | Couleurs |
|---|---|
| Murs | off_white 236,234,226 · beige 218,202,170 · light_blue 124,180,236 · light_gray 200,205,210 |
| Toits, enseignes, portes | blue 54,112,196 · night_blue 34,48,86 · turquoise 38,184,180 · coral 246,122,102 · tile_red 176,80,62 · anthracite 52,58,70 |
| Accents | yellow 250,206,72 · hazard_yellow 255,206,24 · orange 244,142,52 · red 212,60,58 |
| Socles, cadres | dark_gray 96,104,118 · mid_gray 148,155,166 · soft_black 30,32,38 |
| Métal | light_metal 198,208,220 · metal 142,154,170 · dark_metal 86,96,112 |
| Vitres (opaques) | glass_sky 140,206,244 · glass_dark 42,78,132 · glass_warm 255,212,128 |
| Bois | wood_light 208,164,108 · wood_mid 166,118,72 · wood_dark 112,76,50 · trunk 122,88,62 |
| Sol et pierre | grass 122,188,80 · sand 224,198,140 · stone_light 190,186,176 · stone_mid 148,144,138 · stone_dark 104,100,100 |
| Végétation | leaf_light 150,208,86 · leaf_mid 96,172,74 · leaf_dark 60,128,66 · fir_green 42,100,80 |
| Fleurs | flower_pink 244,138,182 · flower_white 248,246,242 · flower_purple 162,112,210 |
| Lueurs | cyan_glow 112,244,255 · lamp_glow 255,236,176 · green_glow 128,255,162 |

Règle : un bâtiment = une couleur de mur claire, une couleur de toit vive, socle et cadres sombres. Deux voisins n'ont pas le même toit.

## 2. Lumière

Profil de la zone dans `Config/Lighting` ; `LightingController` le pose et le retire. Rien n'est réglé en Edit.

| Réglage | Terre |
|---|---|
| Ambient / OutdoorAmbient | 118,120,128 / 122,134,156 |
| ColorShift_Top / Brightness | 14,10,0 / 3 |
| EnvironmentDiffuseScale / SpecularScale | 0,35 / 0,35 |
| ShadowSoftness | 0,35 |
| Atmosphere | Density 0,24 · Offset 0,1 · Haze 1 · Glare 0,1 |
| Clouds | aucun : environ 10 % d’images/s, et le ciel a déjà des nuages |
| ColorCorrection | Contrast 0,06 · Saturation 0,1 |
| Bloom | Intensity 0,35 · Size 20 · Threshold 1,8 |
| SunRays | Intensity 0,06 · Spread 0,6 |

Contrôles : l'ombre au sol vaut 25 à 40 % de la partie éclairée (Terre : 35 %) ; moins de 0,2 % de pixels brûlés sur chaque vue.

## 3. Kit

40 `MeshPart` à plat dans `Assets/EarthKit`. On les clone, on ne les modifie jamais. L'origine est au centre.

- `EK_` (bâtiment) et `EP_` (accessoires) : `SurfaceAppearance` en `AlphaMode` Overlay. `MeshPart.Color` colore les murs, toits et portes ; cadres et vitres gardent leur couleur.
- `EN_` (nature) et `ER_` (relief) : `TextureID`. `Color` n'a aucun effet : on varie l'échelle (0,8 à 1,3) et le lacet.

| Pièce | Taille (L × H × P) |
|---|---|
| EK_Wall8, 16, 24 · WallDoor8 · WallWindow8, 16 · WallBay16, 24 | largeur × 12 × 1,5 (ouverture de porte 5 × 9) |
| EK_Corner · EK_Cornice24 | 2 × 12 × 2 · 24 × 1,2 × 2 |
| EK_RoofFlat · EK_RoofGable | 24 × 2 × 24 · 24 × 8 × 18 |
| EK_Door · EK_Floor · EK_LightStrip | 5 × 9 × 0,5 · 24 × 1 × 24 · 8 × 0,4 × 0,4 |
| EK_Awning · EK_Dome · EK_HangarDoor | 12 × 2,5 × 5 · 24 × 12 × 24 · 40 × 20 × 1,5 |
| EK_TowerCab · EK_Greenhouse | 28 × 14 × 28 · 32 × 14 × 20 |
| EP_Lamppost · Bench · Crate · Antenna · Sign · Barrier | 2 × 10 × 2 · 6 × 3 × 2,4 · 4 × 4 × 4 · 4 × 12 × 4 · 4 × 7 × 0,8 · 8 × 3,5 × 0,6 |
| EN_TreeRound · TreePine · TreeBirch | 12 × 18 × 12 · 9 × 20 × 9 · 8 × 16 × 8 |
| EN_BushRound · BushFlower | 5 × 3 × 5 · 5 × 3 × 4 |
| EN_RockSmall · RockMedium · RockLarge | 3 × 2 × 3 · 7 × 5 × 6 · 14 × 11 × 12 |
| ER_MountainA · B · C | 130 de large, 90 de profondeur, 95 · 72 · 108 de haut |
| ER_HillA · HillB | 70 × 12 × 52 · 44 × 8 × 38 |

**Assembler un bâtiment de 24 × 16** (repère : sol à Y = 0, façade vers -Z) :

1. Murs : axes à x = ±12 et z = ±8, centre à Y = 6. Façade à lacet 0, arrière 180, côté x = -12 à +90, côté x = +12 à -90. Les murs avant et arrière couvrent toute la largeur ; ceux des côtés tiennent entre eux.
2. Angles aux 4 coins (`Color` laissée blanche) ; corniche à Y = 12,6, facultative.
3. Toit plat 22 × 2 × 14 à Y = 13, ou toit en pente 27 × 8 × 20,4 à Y = 17,2 au-dessus d'une corniche. **Sans corniche, le toit en pente descend à Y = 16**, sinon un jour de 1,2 stud reste visible.
4. Porte à Y = 4,5. Bâtiment visitable : pas de porte, dalle dont le dessus est à +0,4, ouverture de 5 × 9 au moins, circulation de 5 studs.
5. Auvent : lacet 180, centre à Y = 10,4 et 3,25 studs devant l'axe du mur ; `Color` donne la couleur des bandes (coral ou yellow), l'autre bande reste blanche.
6. Une enseigne (`SurfaceGui` sur une Part) et un détail de métier : la silhouette doit suffire à reconnaître le lieu.

Règles : une pièce ne s'étire que de 0,8 à 1,3 en largeur. Les faces peu regardées sont des Parts pleines (12 triangles). Deux faces ne sont jamais coplanaires : 0,02 à 0,05 stud d'écart. `CastShadow` est coupé sur ce qui mesure moins de 12 studs.

**Sens** : face travaillée vers -Z pour les murs et la porte ; vers **+Z** pour l'auvent, la coupole, l'entrée de la serre, la porte de hangar, le panneau et la falaise des montagnes. Il faut donc les tourner de 180°.

**Banc** : à lacet 0, le dossier est du côté -Z et l'assise regarde +Z.

**Lampadaire** : `EP_LamppostLight` à +3,9 du centre de `EP_Lamppost`.

## 4. Matériaux

Par défaut, `SmoothPlastic`. Chaque matériau de plus coûte un appel de dessin.

| Variante (`MaterialService`) | Base | Studs par motif | Emploi et couleur de la Part |
|---|---|---|---|
| Earth_Tarmac | Asphalt | 16 | plateforme 116,124,138 |
| Earth_Concrete | Concrete | 16 | chemins 232,214,176 · place 240,226,194 · socle 214,216,218 |
| Earth_Metal | Metal | 16 | cuves 240,243,248 · fusée et éoliennes 244,246,250 |
| Earth_Lawn | LeafyGrass | 32 | sol et pelouse du terrain 122,188,80 |

La texture est presque blanche : la couleur vient de la Part. Aucun matériau de base n'est remplacé (`SetBaseMaterialOverride` interdit) : il changerait toutes les zones. Néons : couleurs sombres seulement (152,132,92 au chaud, 104,140,156 au froid, 196,168,104 pour les lampadaires) ; un Néon clair brûle.

## 5. Sol, relief et terrain

- Sol plat : des Parts en `Earth_Lawn`, RGB 122,188,80. Il se perce là où il y a du terrain.
- Terrain Roblox : petites surfaces seulement (le lac, environ 100 × 100 studs, 2 220 cellules). Un terrain de zone entière coûte 224 000 triangles en qualité 1.
- Emplacements : 10 herbe à brins, 11 roche, 12 sable, 13 pelouse sans brins. Les couleurs passent par `SetMaterialSlot`.
- Attributes `TerrainMin` et `TerrainMax` sur la zone : le client retire ce terrain quand une autre zone est affichée.
- Raccord invisible : même variante et même couleur des deux côtés, bords du trou alignés sur le motif de 32 studs, terrain 0,02 stud sous les Parts.
- Bord : anneau de 18 montagnes (3 modèles, rayon 370, tous les 20°), puis 9 collines et des rochers au pied. Il remplace un mur : aucun passage.

## 6. Densité du décor

Pour 700 studs de large : 40 arbres (3 modèles), 17 buissons, 16 rochers, 9 lampadaires, 6 bancs, 10 caisses, 8 barrières, 6 antennes, 4 panneaux.

- En bosquets de 2 à 5, jamais semés régulièrement. Pins et arbres ronds en lisière, bouleaux et fleurs près des habitations et de l'eau.
- Un quartier = une ambiance : barrières et caisses à l'astroport, bancs et fleurs au village, antennes et rochers au quartier technique.
- Rien dans les 15 emplacements (26 × 28), à moins de 8 studs d'un PNJ ou d'un point d'intérêt, à moins de 6 d'un ramassage, ni sur un chemin.
- Marquages au sol : un seul `SurfaceGui`, sans part, éléments groupés par `ZIndex` (73 appels au lieu de 125).

## 7. Budgets

| | Ordinateur (qualité 21) | Téléphone (qualité 1) |
|---|---|---|
| Parts de la zone, PNJ compris | 600 | 600 |
| Appels de dessin | | 80 |
| Triangles à l'écran | | 40 000 |
| Textures | | 150 Mo |
| Images/s | baisse de 15 % au plus | 55 au moins |
| Particules d'ambiance | 150 par seconde | 60 par seconde |

Répartition des triangles en qualité 1 : terrain 14 000, bâtiments 9 000, végétation et relief 7 000, accessoires 3 000, reste 7 000. Une pièce : 200 triangles au plus. Un modèle copié 100 fois = 1 appel, même avec des teintes différentes ; 10 modèles = 10 appels.

## 8. Pièges

- `TextureID` ignore la transparence de la case de teinte : il faut `SurfaceAppearance` en Overlay pour colorer une pièce.
- `CollisionFidelity` posée avant le chargement du maillage est perdue : la reposer ensuite, puis la relire.
- Une vitre en `Glass` qui n'est pas un pavé coûte plusieurs appels (pignons de la serre : 14 ; en `SmoothPlastic` : 2).
- Ne jamais copier ni retirer le terrain au démarrage, caméra dans l'espace : il n'est pas encore reçu en entier.
- `Terrain.Decoration` ne s'écrit pas en jeu : au tactile, l'emplacement à brins prend le matériau de la pelouse.
- `generate_material` est en panne : les textures raccordables viennent de Blender, envoyées dans un FBX.
- Sur ce PC, les images/s dérivent jusqu'à 10 % : mesurer la Lune dans la même séance.

## 9. Refaire une autre planète

1. Prendre les photos et mesures « avant » (`tools/photo_tour.luau`, `tools/perf_bench.luau`) et l'empreinte des zones (`tools/zone_print.luau`).
2. Écrire son profil de lumière dans `Config/Lighting` (section 2) et contrôler l'ombre et les pixels brûlés.
3. Choisir 2 couleurs de murs, 3 de toits et 1 accent dans la palette ; ajouter au plus 3 couleurs propres à la planète.
4. Sol et bord (section 5), puis bâtiments (section 3), chemins et matériaux (section 4), décor (section 6).
5. Après chaque étape : `tools/zone_check.luau`, empreintes des autres zones, qualité 1.
6. Refaire les photos aux mêmes positions et comparer.

Ce qui change :

- **Sol sans vie (Lune, Mars, Mercure)** : ni végétation ni lac ; rochers et relief seuls. Le relief `ER_` a de l'herbe dans sa texture et ne se teinte pas : il faut en exporter une version de roche nue depuis Blender.
- **Station (Vénus, géantes gazeuses)** : ni sol ni montagnes ; garde-corps, plateforme en `Metal`, bâtiments compacts, lumière d'espace ou de nuages.
- **Second lieu** : le kit et la config arrivent par les packages, une fois ceux-ci republiés. Les **variantes de matériau, le terrain et les réglages d'eau ne sont pas dans les packages** : il faut les recréer dans ce lieu.

**Essai du 2026-12-24** : une maison de 24 × 16, son chemin, deux arbres, un buisson, un lampadaire et un banc refaits avec ce seul document ([capture](captures/essai-style-14.15.jpg)), puis supprimés. Les manques trouvés sont ajoutés ci-dessus : hauteur du toit sans corniche, teinte et place de l'auvent, sens du banc, couleurs des sols.
