# Style graphique : semi-réaliste (modèle : la Terre)

Référence : la berge du lac de la Terre, herbe en relief, terre et eau. Tout le reste s'accorde avec elle, sans mélanger deux styles. Les valeurs sont celles du jeu. Sources : `Config/Lighting`, `Assets/EarthKit`, `Assets/NpcBodies`, `tools/earth_terrain.luau`, `earth_buildings.luau`, `earth_decor.luau`, `earth_textures.luau`, `npc_classic.luau`.

## 1. Règles

| Élément | Règle | Interdit |
|---|---|---|
| Sol naturel, collines, montagnes, falaises, gros rochers | terrain Roblox texturé, peint selon la pente et l'altitude | sol en Part unie, relief en maillage |
| Zones herbeuses | herbe en relief par touffes, y compris au pied des bâtiments | pelouse lisse d'une seule couleur |
| Sentiers | terre ou gravier peints dans le terrain, bords fondus | dalle posée, bord net |
| Arbres, buissons, petits rochers | vrais modèles texturés | aplats de couleur, facettes visibles |
| Bâtiments | kit texturé, teintes sobres | surface visible en SmoothPlastic ou en Plastic |
| Objets reconnaissables | vrai modèle 3D en une pièce | assemblage de pavés et de cylindres |
| Murs, dalles, plateformes, meubles simples | primitives permises, avec un matériau texturé | |
| Vaisseaux | modèle 3D texturé, vol inchangé | |
| PNJ | **style Roblox classique**, une tenue par rôle, 1 ou 2 accessoires simples | corps ou têtes réalistes, vêtements superposés |

**Rochers** : falaise, affleurement ou rocher de plus de 10 studs environ : terrain (Rock, Slate). Rocher isolé plus petit : modèle.

Chaque astre a ses propres matériaux : pas d'herbe partout.

## 2. Terrain

Une cellule mesure 4 studs. Le sol plat est à Y = 20 000 exactement sous tout ce qui est posé. Tout s'écrit en une fois par `tools/earth_terrain.luau` (138 138 cellules pour la Terre), jamais à la main.

### Matériaux de la Terre

Une couleur se donne à un **emplacement** (`Terrain:SetMaterialSlot`), jamais au matériau entier : les autres zones garderaient la teinte.

| Emplacement | Matériau | RGB | Emploi |
|---|---|---|---|
| 10 | Grass | 106,140,68 | touffes à brins |
| 23 | Grass | 122,150,76 | touffes à brins, plus claires |
| 24 | LeafyGrass | 96,118,60 | herbe sombre, sans brins |
| 30 | LeafyGrass | 112,142,70 | prairie sans brins, versants |
| 25 | Ground | 124,102,74 | terre, pied des bâtiments, rebords |
| 26 | Ground | 158,144,120 | gravier : sentiers, places, plateforme |
| 12 | Sand | 206,184,138 | berge |
| 11 | Rock | 146,136,118 | falaises, affleurements |
| 29 | Rock | 178,164,138 | strates claires |
| 27 | Slate | 120,111,97 | bandes sombres des parois |
| 28 | Snow | 232,236,240 | sommets |

Écriture : `Terrain:WriteVoxelChannels(région, 4, { SolidMaterialIndex = …, SolidOccupancy = … })`, où l’index est le numéro d’emplacement. Procéder par tuiles, avec un `task.wait()` entre deux.

Les teintes sont ternes exprès : une couleur vive efface la texture.

- **Brins d'herbe** : `GrassLength` 0,3, sur des touffes seulement, à 4 studs au moins des portes, bancs et autres objets bas : elles les cachent. Partout, ils coûtaient trop d'images/s. Au tactile, le jeu les retire (`Config/Effects`) : ils ajoutent jusqu'à 39 % de triangles.
- **Sentiers** : 3,5 studs de demi-largeur, en gravier, tracés d'un lieu à l'autre.
- **Eau** : niveau 1 stud sous la plaine, fond à 6,5 ; couleur 36,170,188 ; transparence 0,45.

### Peindre un relief

Pente mesurée sur 4 colonnes, plus un bruit de 16° au maximum pour casser les lignes. On applique la première règle vraie :

| Condition | Matériau |
|---|---|
| plus de 101 studs de haut (± 14) et pente sous 56° | neige |
| à moins de 10 studs du bord de la falaise | roche ou terre, par taches |
| pente sous 35° | prairie sans brins |
| pente de 35 à 45° | terre et prairie mêlées |
| au-delà | roche, avec des bandes d'ardoise |

Entre 60 et 100 studs de haut, les seuils de pente baissent de 0 à 9° : l'herbe se raréfie en montant.

### Forme du bord

Pied de falaise entre 322 et 356 studs du centre, crête entre 31 et 66 studs, versant derrière. La paroi rentre de 0,26 stud par stud de haut : on ne peut pas la gravir. Le relief est creux (coque de 14 studs) et son dos n'est pas construit. 24 parois invisibles, cachées dans la roche, servent de filet. Collines : 46 à 80 studs de large, 8 à 13 de haut.

La zone porte les Attributes `TerrainMin` et `TerrainMax` : le client retire ce terrain quand une autre zone est affichée.

## 3. Lumière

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

Contrôles : l'ombre au sol vaut 25 à 40 % de la partie éclairée ; moins de 0,2 % de pixels brûlés sur chaque vue. Néons sombres seulement (152,132,92 au chaud, 104,140,156 au froid) : un Néon clair brûle en plein jour.

## 4. Fabriquer un modèle

Méthode provisoire, en attendant le choix de l'utilisateur (Demande de 14.19) : **Blender** pour la végétation, les rochers, les objets et les vaisseaux ; `generate_mesh` en secours, pour un objet unique (ex. la lunette de l'observatoire).

1. Modéliser en studs, origine au centre, normales lissées sur les formes rondes.
2. Un atlas par famille : bâtiments, objets, feuillage, écorces, roche. 1 024 px au plus, 512 px si l'objet est petit.
3. Exporter en FBX dans `assets/blender/`, puis importer. L'import tourne les pièces de 180° : mesurer le sens de chacune.
4. Ranger le gabarit dans `Assets/EarthKit`. On le clone, on ne le modifie jamais.
5. Poser `CollisionFidelity` une fois le maillage chargé, puis la relire. Box par défaut, Hull pour un volume simple, PreciseConvexDecomposition seulement pour ce qu'on traverse (mur à porte) ou contourne de près (tronc, fontaine).

**Repères de coût** : arbre 2 pièces et environ 2 000 triangles ; rocher 1 pièce et 1 000 ; objet 1 pièce ; vaisseau 6 011 triangles.

### Images

- **Deux façons d'habiller une pièce** : `SurfaceAppearance` (couleur, relief, métal) ou `TextureID` (couleur seule). La Terre et le Pionnier sont en `TextureID`.
- **Pourquoi** : une image envoyée le jour même n'a pas encore sa version compressée (KTX2). `SurfaceAppearance` reste alors grise ; `TextureID` se rabat sur l'image d'origine. `tools/earth_textures.luau` passe de l'un à l'autre (`MODE`).
- `TextureID` ignore `MeshPart.Color`. Il faut donc une image par teinte de bâtiment (5 pour la Terre), et une pièce à recolorer, comme une livrée, n'a pas d'image : seulement le matériau Metal.
- **Après un clone** : les gabarits du kit gardent leur `SurfaceAppearance`. La retirer et donner à la pièce l’image de sa famille (liste dans `tools/earth_textures.luau`), sinon elle reste grise.
- **Feuillage** : image avec transparence, `Transparency` = 0,02 pour que les feuilles se découpent, `CastShadow` gardé.
- Si une image reste grise en test, la lire une fois en Edit ; ne pas la précharger par `PreloadAsync`, qui fige l'échec.

## 5. Bâtiments

Kit `EK_`, assemblé par `tools/earth_buildings.luau` : murs de 8, 16 et 24 studs (12 de haut, 1,5 d'épaisseur), avec porte, fenêtre ou baie ; angle, corniche, toit plat et toit en pente, auvent, coupole, serre, porte de hangar, cabine de tour.

Repère : sol à y = 0, façade vers -Z.

1. Murs avant et arrière sur toute la largeur ; ceux des côtés tiennent entre eux. Face travaillée des murs, portes et corniches vers +Z : les tourner de 180°.
2. Un angle à chaque coin, corniche à y = 12,6, puis le toit. Sans corniche, descendre le toit en pente de 1,2 stud.
3. Visitable : dalle à +0,4, ouverture de 5 × 9 au moins, 5 studs de passage.
4. Une enseigne et un détail de métier : la silhouette doit suffire à reconnaître le lieu.
5. Une pièce ne s'étire que de 0,8 à 1,3. Deux faces ne sont jamais coplanaires : 0,02 à 0,05 stud d'écart.

| Teinte de mur ou de toit | RGB |
|---|---|
| blanc cassé | 226,222,212 |
| beige | 200,186,160 |
| gris bleuté | 170,182,190 |
| brique | 142,74,58 |
| ardoise | 66,76,88 |

Deux voisins n'ont pas la même paire mur et toit. Les couleurs vives restent à la signalisation (jaune 232,188,40, rouge 172,60,48).

**Variantes de matériau** (`MaterialService` du lieu) : `Earth_Tarmac` (Asphalt, plateforme), `Earth_Concrete` (Concrete, socles), `Earth_Metal` (Metal, tôles), motif de 16 studs. Trois suffisent. Aucun matériau de base n'est remplacé : il changerait toutes les zones.

## 6. Placement du décor

Terre, 700 studs de large : 40 arbres (3 essences), 14 buissons, 4 rochers isolés, 9 lampadaires, 6 bancs, 10 caisses, 8 barrières, 6 antennes, 4 panneaux.

- En bosquets de 2 à 5, jamais semés régulièrement. Pins et chênes en lisière, bouleaux et fleurs près des habitations et de l'eau.
- Un quartier = une ambiance : barrières et caisses à l'astroport, bancs et fleurs au village, antennes au quartier technique.
- Le pied de chaque pièce se pose sur le terrain trouvé par un rayon.
- Un arbre = un tronc et un feuillage, chacun avec son décalage par rapport au pied (`TREE_PARTS` dans `tools/earth_decor.luau`).
- Échelle de 0,65 à 1,3 et lacet varié : trois modèles suffisent.
- Rien dans les 15 emplacements (26 × 28), à moins de 8 studs d'un PNJ ou d'un point d'intérêt, de 6 d'un ramassage, ni sur un chemin.
- Marquages au sol : un seul `SurfaceGui`, éléments groupés par `ZIndex`.

## 7. Vaisseaux

- Le modèle visible est à part de la physique : les anciennes Parts restent, invisibles, avec leur masse et leurs collisions. Le vol ne change pas.
- Même `PrimaryPart`, même siège, mêmes attachments (`Config/Flight.names`), aux mêmes positions. Une seule assembly.
- Coque en un maillage texturé. Pièces de livrée séparées, sans image, en Metal. Verrière en Glass, à part.
- Contrôler masse, centre de masse, vitesse, consommation, pannes, livrées et 15 vaisseaux posés.

## 8. PNJ

**Seul le décor est semi-réaliste.** Les personnages gardent le style Roblox (décision de l'utilisateur, 2026-12-24) :

- proportions et visages classiques, comme les avatars des joueurs ; ni corps ni tête réalistes, pas de `generate_avatar` ;
- pas de vêtements superposés (« layered ») ;
- le rôle se reconnaît aux couleurs de la tenue et à **un ou deux accessoires simples** (casque, casquette, toque, écharpe, coiffure).

Recette, avec `tools/npc_classic.luau` :

1. **Corps** : R6 classique, 6 parts, couleur de peau variée, visage Roblox.
2. **Tenue** : `Shirt` et `Pants` classiques, dessinés par le code (585 × 559 px) puis envoyés. Un pantalon sert à plusieurs PNJ.
3. **Accessoires** : articles classiques du créateur Roblox, par les champs `HatAccessory`, `HairAccessory`, `FaceAccessory` et `NeckAccessory` de `HumanoidDescription`. Les coiffures récentes, en couches, ne tiennent pas sur un corps R6.
4. **Nettoyage** : ni script, ni son, ni articulation ; tout est ancré, sans collision, contact ni requête ; `EvaluateStateMachine` coupé ; `PrimaryPart` = `Torso`.
5. **Ranger** dans `Assets/NpcBodies`, puis citer le nom du modèle dans `appearance` (`Config/Npcs`). Sans `appearance`, le PNJ garde le gabarit coloré par `look`. Un nom inconnu est signalé dans la console et ne bloque rien.

| PNJ de la Terre | Tenue | Accessoires |
|---|---|---|
| Capitaine Dubois | uniforme bleu nuit, galons | casquette |
| Léa, mécanicienne | combinaison orange à bandes | coiffure |
| Sofiane, océanographe | haut bleu-vert | coiffure |
| Awa, agente de piste | gilet jaune | casquette |
| Amadou, cuisinier | veste blanche, liseré rouge | toque |
| Ingrid, chercheuse | blouse blanche | coiffure |
| Mateo, horticulteur | chemise et salopette | chapeau de paille |
| Priya, marchande | tunique jaune, gilet rouge | coiffure |
| Kenji, instituteur | gilet, cravate | lunettes, coiffure |
| Ronan, batelier | marinière, cuissardes jaunes | bonnet, barbe |
| Yasmine, contrôleuse | chemise blanche | casque audio, coiffure |
| Lucien, guide d'expo | veste, écharpe | béret, écharpe |
| Nia, prévisionniste | coupe-vent bleu ciel | coiffure |
| Diego, magasinier | chemise de travail | casque de chantier |
| Hanna, factrice | veste bleue à bande jaune | coiffure |

**Budget des PNJ d'une zone (15 PNJ), en émulation téléphone** :

| Mesure | Budget | Terre |
|---|---|---|
| Mémoire (`GraphicsTexture` + `GraphicsTextureCharacter`) | 10 Mo au plus | 6,7 Mo |
| Parts | 120 au plus, 8 par PNJ | 109 |
| Triangles, tous les PNJ à l'écran | 25 000 au plus | 20 900 |

Mesurer par écart dans une même séance, avec puis sans les PNJ, après les avoir tous affichés de près : une image jamais affichée ne compte pas. Les corps réalistes abandonnés prenaient 23,4 Mo en images de 512 px et 70,7 Mo en 1 024 px.

## 9. Cibles téléphone

Une cible non tenue fait alléger la zone ; elle ne se relève pas.

| Mesure | Cible | D'où vient le chiffre |
|---|---|---|
| Images/s, Galaxy A06 émulé, qualité 1 | 55 au moins | notre budget (phase 13) ; Roblox vise 60 images/s, soit 16,67 ms par image [1] |
| Images/s, vrai téléphone | 30 au moins | notre choix, à vérifier par l'utilisateur |
| 99e centile du temps d'image, en émulation | 33,3 ms au plus | notre choix : jamais moins de 30 images/s hors 1 % des images |
| Mémoire des textures | 150 Mo au plus | notre budget (13.13) ; Roblox ne publie pas de chiffre |
| Taille d'une texture | 1 024 px au plus, 512 px dès que possible | une image de 1 024 px coûte 4 fois celle de 512 px [2] |
| Appels de dessin, triangles | 80 et 40 000, repères | nos repères ; l'exemple de Roblox est bien plus haut : 1 000 et 1 000 000 [1] |

- **Mémoire client totale** : pas de cible en Mo dans Studio. La valeur lue y comprend l'éditeur, plus de 2 Go (skill `roblox-performance`). On suit les catégories (textures, maillages, terrain) et l'écart avec la mesure précédente. Le total se juge sur un vrai téléphone : environ 60 % des joueurs Android ont 2 à 4 Go de mémoire [3], et Roblox ne publie pas de seuil de plantage.
- L'émulation reproduit l'écran et la qualité, pas la puissance : le processeur reste celui du PC.

Sources : [1] https://create.roblox.com/docs/performance-optimization/design · [2] https://create.roblox.com/docs/performance-optimization/improve · [3] https://create.roblox.com/docs/performance-optimization/test-on-hardware

## 10. Règles d'optimisation

- Peu de modèles, beaucoup de copies : un modèle copié 100 fois coûte un appel de dessin, tant que son image est la même.
- Un atlas commun plutôt qu'une image par objet ; 3 variantes de matériau au plus par zone.
- `CastShadow` seulement au-dessus de 12 studs environ, et sur les arbres.
- `CanTouch` coupé partout. `CanCollide` et `CanQuery` coupés sur les petites pièces (lanterne, volant, tuyau) ; une caisse, un banc ou un pupitre reste solide.
- 6 lumières dans la zone ; seuls les 3 émetteurs les plus proches de la caméra sont allumés.
- 600 parts par zone, PNJ compris. Sur PC, baisse de 15 % d'images/s au plus par rapport à la mesure d'avant.

## 11. Pièges

- Une vitre en `Glass` qui n'est pas un pavé coûte plusieurs appels de dessin.
- Ne jamais copier ni retirer le terrain au démarrage, caméra dans l'espace : il n'est pas encore reçu en entier.
- `Terrain.Decoration` ne s'écrit pas en jeu : au tactile, l'emplacement à brins prend le matériau de la prairie.
- `Material` reste visible sous une image absente : donner à chaque gabarit un matériau texturé, jamais Plastic.
- Sur ce PC, les images/s dérivent jusqu'à 10 % : mesurer la Lune dans la même séance, et prendre la médiane de 3 passages.
- L'éclairage d'Edit est celui de l'espace : juger une zone de jour en test, jamais en Edit.

## 12. Refaire une autre planète

1. Photos et mesures « avant » (`tools/photo_tour.luau`, `tools/perf_bench.luau`) et empreintes (`tools/zone_print.luau`).
2. Profil de lumière dans `Config/Lighting` (section 3).
3. Terrain (section 2) : choisir 6 à 11 emplacements libres, garder les règles de pente, changer les matériaux.
4. Bâtiments (section 5), objets et décor (section 6), PNJ (section 8).
5. Après chaque étape : `tools/zone_check.luau`, empreintes des autres zones, contrôle en qualité 1.
6. Photos aux mêmes positions, puis comparaison.

### Ce qui change selon le lieu

| Lieu | À changer |
|---|---|
| Sol sans vie (Mars, Mercure, Lune) | ni herbe, ni eau, ni arbre : Sand, Ground, Basalt, Rock, Slate ou Salt selon l'astre. Cratères et éboulis en terrain. L'intérêt vient du relief, des rochers et des traces au sol. En extérieur, combinaison dessinée sur la tenue et casque léger (section 8). |
| Station (Vénus, géantes) | aucun terrain. Ponts en DiamondPlate, Metal et Concrete, garde-corps, modules texturés. La végétation reste en bac ou en serre. |
| Second lieu (Zelvaris) | `Assets` et `Shared` arrivent par les packages. Le terrain, les emplacements de matériaux et les `MaterialVariant` appartiennent au lieu : relancer les scripts dans le second lieu. |
