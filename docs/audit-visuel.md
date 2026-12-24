# Audit visuel (case 14.17)

Recensement en lecture seule, le 2026-12-24, avant la reconstruction de la Terre en semi-réaliste. Il sert à la phase 15.

**État : 10 zones sur 19.** Les 9 zones de Zelvaris attendent l'ouverture du second lieu (voir « Demandes à l'utilisateur » de ROADMAP.md).

## Règles de comptage

- **(a)** part dont le matériau est naturel (Rock, Slate, Sand, Sandstone, Basalt, Ice, Grass, LeafyGrass, Ground…), ou rangée dans `Ground`, `Edge`, `Rocks`, `Craters`, `Relief`, `Body` ou `Fragment`. Quand un modèle n'a que quelques parts en (a), la ligne dit « 3 sur 9 ».
- **(b)** part visible (`Transparency` < 1) en `SmoothPlastic` ou en `Plastic`.
- **(c)** `MeshPart` à facettes : il n'y en a que sur la Terre.
- **(d)** objet qu'on doit reconnaître (rover, foreuse, module lunaire…) assemblé en pavés, cylindres et sphères. Les bâtiments sont dans (a) et (b), pas ici.
- « … » après un nom : plusieurs instances numérotées. Une part peut compter à la fois en (a) et en (b).

## Totaux

| Zone | Parts | (a) | (b) | Second comptage (a) / (b) |
|---|---|---|---|---|
| AsteroidBelt | 444 | 108 | 36 | 108 / 36 |
| Earth | 464 | 43 | 365 | 43 / 365 |
| Jupiter | 478 | 0 | 78 | 0 / 78 |
| Mars | 462 | 87 | 107 | 87 / 107 |
| Mercury | 446 | 100 | 49 | 100 / 49 |
| Moon | 478 | 122 | 79 | 122 / 79 |
| Neptune | 477 | 1 | 92 | 1 / 92 |
| Saturn | 472 | 23 | 79 | 23 / 79 |
| Uranus | 472 | 7 | 97 | 7 / 97 |
| Venus | 476 | 5 | 89 | 5 / 89 |

Le second comptage parcourt toutes les parts à plat, sans passer par les lignes ci-dessous.

## Recensés à part

| Élément | Parts | Matériaux | Remarque |
|---|---|---|---|
| Pionnier (`Assets.Ship`) | 20 | SmoothPlastic 17, Neon 2, Glass 1 | remplacé en 14.20 |
| Odyssée (`Assets.ShipOdyssey`) | 25 | SmoothPlastic 22, Neon 3 | maillages Blender à facettes ; phase 15 |
| PNJ (`Assets.Npc`) | 7 | SmoothPlastic 7 | 150 PNJ dans le lieu, 28 parts d'apparence en plus sur la Terre ; Terre en 14.22, reste en phase 15 |

## AsteroidBelt

444 parts : 108 en (a), 36 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.AsteroidBelt.Body.Core…` | 1 | Rock 1 | corps de l’astéroïde |
| `Surfaces.AsteroidBelt.Body.Crust…` | 1 | Rock 1 | corps de l’astéroïde |
| `Surfaces.AsteroidBelt.Body.Mantle…` | 1 | Basalt 1 | corps de l’astéroïde |
| `Surfaces.AsteroidBelt.Body.Tip…` | 1 | Basalt 1 | corps de l’astéroïde |
| `Surfaces.AsteroidBelt.Craters.Crater…` | 6 | Rock 6 | rebords de cratères |
| `Surfaces.AsteroidBelt.District.BoreGallery` | 6 sur 20 | Slate 1, Rock 5, Neon 6, Metal 8 | bâtiment « BoreGallery » |
| `Surfaces.AsteroidBelt.District.OreGallery` | 6 sur 20 | Slate 1, Rock 5, Neon 6, Metal 8 | bâtiment « OreGallery » |
| `Surfaces.AsteroidBelt.District.OreWarehouse` | 2 sur 9 | Slate 2, DiamondPlate 1, SmoothPlastic 1, Metal 5 | bâtiment « OreWarehouse » |
| `Surfaces.AsteroidBelt.Edge.Crest…` | 22 | Basalt 18, Rock 4 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.AsteroidBelt.Edge.Wall…` | 22 | Basalt 18, Rock 4 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.AsteroidBelt.Fragment` | 4 | Rock 4 | fragments d’astéroïde |
| `Surfaces.AsteroidBelt.Rocks.Rock…` | 10 | Rock 10 | rochers |
| `Surfaces.AsteroidBelt.Sites.IceRig` | 4 sur 11 | Ice 4, Metal 7 | plateforme de forage de glace |
| `Surfaces.AsteroidBelt.Sites.MiningWreck` | 3 sur 10 | Neon 1, Glass 1, Slate 3, Metal 5 | épave d’engin minier |
| `Surfaces.AsteroidBelt.Sites.OreCart-60` | 1 sur 3 | Slate 1, Metal 2 | wagonnet de minerai |
| `Surfaces.AsteroidBelt.Sites.OreCart-70` | 1 sur 3 | Slate 1, Metal 2 | wagonnet de minerai |
| `Surfaces.AsteroidBelt.Sites.OreCart206` | 1 sur 3 | Slate 1, Metal 2 | wagonnet de minerai |
| `Surfaces.AsteroidBelt.Sites.OreConveyor` | 3 sur 13 | Neon 1, DiamondPlate 1, Slate 3, Metal 8 | convoyeur à minerai |
| `Surfaces.AsteroidBelt.Sites.OrePile-124` | 2 | Slate 2 | tas de minerai |
| `Surfaces.AsteroidBelt.Sites.OrePile-66` | 2 | Slate 2 | tas de minerai |
| `Surfaces.AsteroidBelt.Sites.OrePile236` | 2 | Slate 2 | tas de minerai |
| `Surfaces.AsteroidBelt.Sites.PortDrill` | 1 sur 6 | Slate 1, DiamondPlate 3, Neon 1, Metal 1 | petite foreuse du port |
| `Surfaces.AsteroidBelt.Sites.SaltDeposit` | 6 sur 9 | Ice 5, Slate 1, SmoothPlastic 2, Metal 1 | gisement de sel et son matériel |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.AsteroidBelt.District.AnchorDomeEast` | 2 sur 9 | Neon 1, SmoothPlastic 2, Metal 6 | bâtiment « AnchorDomeEast » |
| `Surfaces.AsteroidBelt.District.AnchorDomeNorth` | 2 sur 9 | Neon 1, SmoothPlastic 2, Metal 6 | bâtiment « AnchorDomeNorth » |
| `Surfaces.AsteroidBelt.District.Canteen` | 9 sur 30 | SmoothPlastic 9, DiamondPlate 1, Neon 8, Metal 12 | bâtiment « Canteen » |
| `Surfaces.AsteroidBelt.District.Concentrator` | 3 sur 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | bâtiment « Concentrator » |
| `Surfaces.AsteroidBelt.District.ControlPost` | 1 sur 3 | Glass 1, SmoothPlastic 1, Metal 1 | bâtiment « ControlPost » |
| `Surfaces.AsteroidBelt.District.Hangar` | 3 sur 10 | SmoothPlastic 3, DiamondPlate 2, Neon 2, Metal 3 | bâtiment « Hangar » |
| `Surfaces.AsteroidBelt.District.Housing` | 2 sur 10 | Neon 4, DiamondPlate 1, SmoothPlastic 2, Metal 3 | bâtiment « Housing » |
| `Surfaces.AsteroidBelt.District.Infirmary` | 2 sur 7 | SmoothPlastic 2, Neon 3, Metal 2 | bâtiment « Infirmary » |
| `Surfaces.AsteroidBelt.District.MinerStall` | 1 sur 8 | DiamondPlate 1, Neon 2, WoodPlanks 1, SmoothPlastic 1, Metal 3 | bâtiment « MinerStall » |
| `Surfaces.AsteroidBelt.District.OreWarehouse` | 1 sur 9 | Slate 2, DiamondPlate 1, SmoothPlastic 1, Metal 5 | bâtiment « OreWarehouse » |
| `Surfaces.AsteroidBelt.District.SaltLab` | 1 sur 16 | DiamondPlate 1, Neon 4, Glass 1, SmoothPlastic 1, Metal 9 | bâtiment « SaltLab » |
| `Surfaces.AsteroidBelt.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.AsteroidBelt.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.AsteroidBelt.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.AsteroidBelt.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.AsteroidBelt.Sites.FuelDepot` | 3 sur 9 | SmoothPlastic 3, DiamondPlate 1, Neon 1, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.AsteroidBelt.Sites.SaltDeposit` | 2 sur 9 | Ice 5, Slate 1, SmoothPlastic 2, Metal 1 | gisement de sel et son matériel |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.AsteroidBelt.Sites.AnchorWinch` | 8 | DiamondPlate 1, Neon 1, Metal 6 | treuil d’ancrage |
| `Surfaces.AsteroidBelt.Sites.Crates-96` | 3 | WoodPlanks 1, Metal 2 | caisses |
| `Surfaces.AsteroidBelt.Sites.Crates158` | 3 | WoodPlanks 1, Metal 2 | caisses |
| `Surfaces.AsteroidBelt.Sites.Crates96` | 3 | Metal 2, WoodPlanks 1 | caisses |
| `Surfaces.AsteroidBelt.Sites.Dish` | 5 | Neon 1, Metal 4 | antenne parabolique |
| `Surfaces.AsteroidBelt.Sites.DrillConsole` | 2 | Neon 1, Metal 1 | pupitre de forage |
| `Surfaces.AsteroidBelt.Sites.FuelDepot` | 9 | SmoothPlastic 3, DiamondPlate 1, Neon 1, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.AsteroidBelt.Sites.GiantDrill` | 11 | Neon 2, Metal 9 | foreuse géante |
| `Surfaces.AsteroidBelt.Sites.IceRig` | 11 | Ice 4, Metal 7 | plateforme de forage de glace |
| `Surfaces.AsteroidBelt.Sites.MiningWreck` | 10 | Neon 1, Glass 1, Slate 3, Metal 5 | épave d’engin minier |
| `Surfaces.AsteroidBelt.Sites.OldDrill` | 2 | Metal 2 | ancienne foreuse |
| `Surfaces.AsteroidBelt.Sites.OreBox` | 1 | Metal 1 | bac à minerai |
| `Surfaces.AsteroidBelt.Sites.OreCart-60` | 3 | Slate 1, Metal 2 | wagonnet de minerai |
| `Surfaces.AsteroidBelt.Sites.OreCart-70` | 3 | Slate 1, Metal 2 | wagonnet de minerai |
| `Surfaces.AsteroidBelt.Sites.OreCart206` | 3 | Slate 1, Metal 2 | wagonnet de minerai |
| `Surfaces.AsteroidBelt.Sites.OreConveyor` | 13 | Neon 1, DiamondPlate 1, Slate 3, Metal 8 | convoyeur à minerai |
| `Surfaces.AsteroidBelt.Sites.OrePile-124` | 2 | Slate 2 | tas de minerai |
| `Surfaces.AsteroidBelt.Sites.OrePile-66` | 2 | Slate 2 | tas de minerai |
| `Surfaces.AsteroidBelt.Sites.OrePile236` | 2 | Slate 2 | tas de minerai |
| `Surfaces.AsteroidBelt.Sites.Pipeline` | 9 | Metal 9 | canalisation |
| `Surfaces.AsteroidBelt.Sites.PortDrill` | 6 | Slate 1, DiamondPlate 3, Neon 1, Metal 1 | petite foreuse du port |
| `Surfaces.AsteroidBelt.Sites.SaltDeposit` | 9 | Ice 5, Slate 1, SmoothPlastic 2, Metal 1 | gisement de sel et son matériel |
| `Surfaces.AsteroidBelt.Sites.SolarPanel1` | 3 | Metal 3 | panneau solaire |
| `Surfaces.AsteroidBelt.Sites.SolarPanel2` | 3 | Metal 3 | panneau solaire |
| `Surfaces.AsteroidBelt.Sites.SolarPanel3` | 3 | Metal 3 | panneau solaire |

## Earth

464 parts : 43 en (a), 365 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Earth.Edge.Mountain…` | 18 | SmoothPlastic 18 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Earth.Ground` | 4 | LeafyGrass 4 | sol de la zone |
| `Surfaces.Earth.Relief.Hill…` | 9 | SmoothPlastic 9 | collines et rochers |
| `Surfaces.Earth.Relief.Rock…` | 12 | SmoothPlastic 12 | collines et rochers |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Earth.ControlTower.Base…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.Collar…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.EK_Door…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.EK_TowerCab…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.EP_Antenna…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.Porch…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.Shaft…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.ShaftBand…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.Decor.Antennas` | 3 | SmoothPlastic 3 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Barriers` | 8 | SmoothPlastic 8 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Benches` | 6 | SmoothPlastic 6 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Bushes` | 13 | SmoothPlastic 13 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Crates` | 8 | SmoothPlastic 8 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Lamps` | 9 sur 18 | SmoothPlastic 9, Neon 9 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Rocks` | 4 | SmoothPlastic 4 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Signs` | 4 | SmoothPlastic 4 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Trees` | 40 | SmoothPlastic 40 | décor à facettes du kit |
| `Surfaces.Earth.District.AstroDepot` | 13 | SmoothPlastic 13 | bâtiment « AstroDepot » |
| `Surfaces.Earth.District.Boathouse` | 8 | SmoothPlastic 8 | bâtiment « Boathouse » |
| `Surfaces.Earth.District.Canteen` | 22 sur 24 | SmoothPlastic 22, Neon 2 | bâtiment « Canteen » |
| `Surfaces.Earth.District.CottageBlue` | 9 | SmoothPlastic 9 | bâtiment « CottageBlue » |
| `Surfaces.Earth.District.CottageRed` | 9 | SmoothPlastic 9 | bâtiment « CottageRed » |
| `Surfaces.Earth.District.Greenhouse` | 13 sur 19 | Glass 5, SmoothPlastic 13, Neon 1 | bâtiment « Greenhouse » |
| `Surfaces.Earth.District.Housing` | 17 | SmoothPlastic 17 | bâtiment « Housing » |
| `Surfaces.Earth.District.Lab` | 16 sur 21 | SmoothPlastic 16, Neon 5 | bâtiment « Lab » |
| `Surfaces.Earth.District.Market` | 12 | SmoothPlastic 12 | bâtiment « Market » |
| `Surfaces.Earth.District.MeteoHut` | 9 | SmoothPlastic 9 | bâtiment « MeteoHut » |
| `Surfaces.Earth.District.Observatory` | 14 sur 15 | SmoothPlastic 14, Neon 1 | bâtiment « Observatory » |
| `Surfaces.Earth.District.RocketPavilion` | 9 | SmoothPlastic 9 | bâtiment « RocketPavilion » |
| `Surfaces.Earth.Edge.Mountain…` | 18 | SmoothPlastic 18 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Earth.Hangar.EK_HangarDoor…` | 2 | SmoothPlastic 2 | hangar |
| `Surfaces.Earth.Hangar.EK_WallWindow…` | 2 | SmoothPlastic 2 | hangar |
| `Surfaces.Earth.Hangar.Lintel…` | 1 | SmoothPlastic 1 | hangar |
| `Surfaces.Earth.Hangar.Pilaster…` | 4 | SmoothPlastic 4 | hangar |
| `Surfaces.Earth.Hangar.Plinth…` | 1 | SmoothPlastic 1 | hangar |
| `Surfaces.Earth.Hangar.Roof…` | 1 | SmoothPlastic 1 | hangar |
| `Surfaces.Earth.Hangar.RoofSpine…` | 1 | SmoothPlastic 1 | hangar |
| `Surfaces.Earth.Hangar.Sign…` | 1 | SmoothPlastic 1 | hangar |
| `Surfaces.Earth.Hangar.Wall…` | 3 | SmoothPlastic 3 | hangar |
| `Surfaces.Earth.PlayerSpawn` | 1 | SmoothPlastic 1 | dalle d’apparition |
| `Surfaces.Earth.Props.TankBand…` | 3 | SmoothPlastic 3 | bande de cuve |
| `Surfaces.Earth.Relief.Hill…` | 9 | SmoothPlastic 9 | collines et rochers |
| `Surfaces.Earth.Relief.Rock…` | 12 | SmoothPlastic 12 | collines et rochers |
| `Surfaces.Earth.Sign.Board…` | 1 | SmoothPlastic 1 | panneau |
| `Surfaces.Earth.Sign.Post…` | 2 | SmoothPlastic 2 | panneau |
| `Surfaces.Earth.Sites.ExhibitRocket` | 10 sur 16 | Concrete 1, Neon 1, SmoothPlastic 10, Metal 4 | fusée exposée |
| `Surfaces.Earth.Sites.FuelPump` | 3 sur 4 | SmoothPlastic 3, Neon 1 | pompe à carburant |
| `Surfaces.Earth.Sites.Garden` | 9 | SmoothPlastic 9 | potager |
| `Surfaces.Earth.Sites.Lake` | 5 sur 11 | Neon 1, SmoothPlastic 5, WoodPlanks 5 | accessoires du lac (ponton, barque, roseaux, radeau) |
| `Surfaces.Earth.Sites.VillageFountain` | 6 sur 8 | Concrete 1, SmoothPlastic 6, Neon 1 | fontaine |
| `Surfaces.Earth.Sites.WeatherMast` | 5 sur 7 | Neon 1, SmoothPlastic 5, Metal 1 | mât météo |
| `Surfaces.Earth.Sites.WelcomeTerminal` | 2 sur 3 | Neon 1, SmoothPlastic 2 | terminal d’accueil |
| `Surfaces.Earth.Sites.WindTurbine` | 5 sur 8 | Neon 1, SmoothPlastic 5, Metal 2 | éolienne |
| `Surfaces.Earth.Sites.WindTurbineFar` | 4 sur 6 | SmoothPlastic 4, Metal 2 | éolienne lointaine |

**(c) Modèles low-poly à facettes**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Earth.ControlTower.EK_Door…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.EK_TowerCab…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.ControlTower.EP_Antenna…` | 1 | SmoothPlastic 1 | tour de contrôle |
| `Surfaces.Earth.Decor.Antennas` | 3 | SmoothPlastic 3 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Barriers` | 8 | SmoothPlastic 8 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Benches` | 6 | SmoothPlastic 6 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Bushes` | 13 | SmoothPlastic 13 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Crates` | 8 | SmoothPlastic 8 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Lamps` | 18 | SmoothPlastic 9, Neon 9 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Rocks` | 4 | SmoothPlastic 4 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Signs` | 4 | SmoothPlastic 4 | décor à facettes du kit |
| `Surfaces.Earth.Decor.Trees` | 40 | SmoothPlastic 40 | décor à facettes du kit |
| `Surfaces.Earth.Edge.Mountain…` | 18 | SmoothPlastic 18 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Earth.Hangar.EK_HangarDoor…` | 2 | SmoothPlastic 2 | hangar |
| `Surfaces.Earth.Hangar.EK_WallWindow…` | 2 | SmoothPlastic 2 | hangar |
| `Surfaces.Earth.Relief.Hill…` | 9 | SmoothPlastic 9 | collines et rochers |
| `Surfaces.Earth.Relief.Rock…` | 12 | SmoothPlastic 12 | collines et rochers |

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Earth.Props.FuelTank…` | 3 | Metal 3 | cuve de carburant |
| `Surfaces.Earth.Props.TankBand…` | 3 | SmoothPlastic 3 | bande de cuve |
| `Surfaces.Earth.Sites.ExhibitRocket` | 16 | Concrete 1, Neon 1, SmoothPlastic 10, Metal 4 | fusée exposée |
| `Surfaces.Earth.Sites.FuelPump` | 4 | SmoothPlastic 3, Neon 1 | pompe à carburant |
| `Surfaces.Earth.Sites.Garden` | 9 | SmoothPlastic 9 | potager |
| `Surfaces.Earth.Sites.Lake` | 11 | Neon 1, SmoothPlastic 5, WoodPlanks 5 | accessoires du lac (ponton, barque, roseaux, radeau) |
| `Surfaces.Earth.Sites.VillageFountain` | 8 | Concrete 1, SmoothPlastic 6, Neon 1 | fontaine |
| `Surfaces.Earth.Sites.WeatherMast` | 7 | Neon 1, SmoothPlastic 5, Metal 1 | mât météo |
| `Surfaces.Earth.Sites.WelcomeTerminal` | 3 | Neon 1, SmoothPlastic 2 | terminal d’accueil |
| `Surfaces.Earth.Sites.WindTurbine` | 8 | Neon 1, SmoothPlastic 5, Metal 2 | éolienne |
| `Surfaces.Earth.Sites.WindTurbineFar` | 6 | SmoothPlastic 4, Metal 2 | éolienne lointaine |

## Jupiter

478 parts : 0 en (a), 78 en (b).

**(a) Sols et reliefs hors terrain** : aucun.

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Jupiter.Decks.Balcony` | 1 sur 15 | SmoothPlastic 1, Neon 6, Metal 8 | ponts et passerelles de la station |
| `Surfaces.Jupiter.Decks.ModuleNorthEast` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Jupiter.Decks.ModuleNorthWest` | 2 sur 18 | SmoothPlastic 2, DiamondPlate 1, Neon 6, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Jupiter.Decks.ModuleSouthEast` | 2 sur 18 | SmoothPlastic 2, DiamondPlate 1, Neon 6, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Jupiter.Decks.ModuleSouthWest` | 2 sur 18 | SmoothPlastic 2, DiamondPlate 1, Neon 6, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Jupiter.District.Canteen` | 11 sur 25 | Neon 7, WoodPlanks 1, Concrete 1, CorrodedMetal 1, SmoothPlastic 11, Metal 4 | bâtiment « Canteen » |
| `Surfaces.Jupiter.District.ControlTower` | 2 sur 8 | Neon 1, SmoothPlastic 2, Metal 5 | bâtiment « ControlTower » |
| `Surfaces.Jupiter.District.Hangar` | 3 sur 10 | DiamondPlate 1, Neon 3, Concrete 1, SmoothPlastic 3, Metal 2 | bâtiment « Hangar » |
| `Surfaces.Jupiter.District.Housing` | 3 sur 10 | Neon 3, SmoothPlastic 3, Metal 4 | bâtiment « Housing » |
| `Surfaces.Jupiter.District.Market` | 3 sur 10 | WoodPlanks 1, SmoothPlastic 3, Neon 3, Metal 3 | bâtiment « Market » |
| `Surfaces.Jupiter.District.ProbeHangar` | 4 sur 14 | Foil 1, Neon 2, DiamondPlate 1, SmoothPlastic 4, Metal 6 | bâtiment « ProbeHangar » |
| `Surfaces.Jupiter.District.ProbeWorkshop` | 1 sur 8 | Neon 1, DiamondPlate 1, SmoothPlastic 1, Metal 5 | bâtiment « ProbeWorkshop » |
| `Surfaces.Jupiter.District.RadShelter` | 3 sur 16 | Glass 2, Neon 2, Concrete 7, Fabric 1, SmoothPlastic 3, Metal 1 | bâtiment « RadShelter » |
| `Surfaces.Jupiter.District.RedSpotObservatory` | 2 sur 10 | SmoothPlastic 2, Neon 2, Metal 6 | bâtiment « RedSpotObservatory » |
| `Surfaces.Jupiter.District.ShieldedDorm` | 2 sur 8 | Concrete 3, Neon 1, SmoothPlastic 2, Metal 2 | bâtiment « ShieldedDorm » |
| `Surfaces.Jupiter.District.StormLab` | 9 sur 29 | Glass 2, Neon 10, Concrete 1, SmoothPlastic 9, Metal 7 | bâtiment « StormLab » |
| `Surfaces.Jupiter.District.WaterShield` | 2 sur 9 | SmoothPlastic 2, Neon 1, Metal 6 | bâtiment « WaterShield » |
| `Surfaces.Jupiter.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Jupiter.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Jupiter.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Jupiter.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Jupiter.OrbitStation.Door…` | 1 | SmoothPlastic 1 | module principal de la station |
| `Surfaces.Jupiter.OrbitStation.Trim…` | 1 | SmoothPlastic 1 | module principal de la station |
| `Surfaces.Jupiter.PlanetBackdrop.Body…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Jupiter.PlanetBackdrop.Haze…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Jupiter.PlanetBackdrop.Spot…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Jupiter.Sites.CloudBandModel` | 5 sur 7 | SmoothPlastic 5, Metal 2 | maquette des bandes nuageuses |
| `Surfaces.Jupiter.Sites.Dosimeter` | 2 sur 5 | SmoothPlastic 2, Neon 1, Metal 2 | dosimètre |
| `Surfaces.Jupiter.Sites.FuelDepot` | 3 sur 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Jupiter.Sites.RadioArray` | 2 sur 10 | Neon 1, SmoothPlastic 2, Metal 7 | réseau d’antennes radio |
| `Surfaces.Jupiter.Sites.RecyclerTank` | 1 sur 3 | SmoothPlastic 1, Metal 2 | cuve de recyclage |
| `Surfaces.Jupiter.Sites.SpotScope` | 1 sur 4 | DiamondPlate 1, SmoothPlastic 1, Metal 2 | lunette d’observation |
| `Surfaces.Jupiter.Sites.WorkshopCrates` | 1 sur 3 | DiamondPlate 1, SmoothPlastic 1, Metal 1 | caisses d’atelier |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Jupiter.Sites.LampGlobe…` | 14 | Neon 14 | lampadaire (globe) |
| `Surfaces.Jupiter.Sites.LampPost…` | 14 | Metal 14 | lampadaire (mât) |
| `Surfaces.Jupiter.Sites.CloudBandModel` | 7 | SmoothPlastic 5, Metal 2 | maquette des bandes nuageuses |
| `Surfaces.Jupiter.Sites.Dosimeter` | 5 | SmoothPlastic 2, Neon 1, Metal 2 | dosimètre |
| `Surfaces.Jupiter.Sites.FuelDepot` | 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Jupiter.Sites.ProbeCradle` | 8 | Foil 1, DiamondPlate 1, Metal 6 | sonde sur son berceau |
| `Surfaces.Jupiter.Sites.RadioArray` | 10 | Neon 1, SmoothPlastic 2, Metal 7 | réseau d’antennes radio |
| `Surfaces.Jupiter.Sites.RecyclerTank` | 3 | SmoothPlastic 1, Metal 2 | cuve de recyclage |
| `Surfaces.Jupiter.Sites.SpotScope` | 4 | DiamondPlate 1, SmoothPlastic 1, Metal 2 | lunette d’observation |
| `Surfaces.Jupiter.Sites.WaterValve` | 4 | Neon 1, Metal 3 | vanne d’eau |
| `Surfaces.Jupiter.Sites.WorkshopCrates` | 3 | DiamondPlate 1, SmoothPlastic 1, Metal 1 | caisses d’atelier |

## Mars

462 parts : 87 en (a), 107 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Mars.District.Greenhouse` | 2 sur 6 | Grass 2, Glass 1, Neon 1, CorrodedMetal 1, SmoothPlastic 1 | bâtiment « Greenhouse » |
| `Surfaces.Mars.Edge.Mesa…` | 15 | Sandstone 15 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Mars.Edge.Pillar…` | 8 | Rock 8 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Mars.Edge.Wall…` | 22 | Sandstone 7, Rock 15 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Mars.Ground` | 1 | Sand 1 | sol de la zone |
| `Surfaces.Mars.Rocks.Rock…` | 16 | Rock 16 | rochers |
| `Surfaces.Mars.Sites.CoreCrater` | 14 sur 23 | Sand 1, SmoothPlastic 1, Metal 8, Slate 3, Sandstone 10 | carottage du cratère (carottes, trépied) |
| `Surfaces.Mars.Sites.IceOverhang` | 7 sur 10 | Ice 1, Rock 4, Neon 3, Sandstone 2 | surplomb de glace et capteurs |
| `Surfaces.Mars.Sites.ProbeWreck` | 2 sur 12 | Sand 2, Neon 1, Metal 9 | épave de sonde |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Mars.District.Canteen` | 15 sur 30 | Neon 8, CorrodedMetal 1, Concrete 1, WoodPlanks 1, SmoothPlastic 15, Metal 4 | bâtiment « Canteen » |
| `Surfaces.Mars.District.ControlTower` | 3 sur 9 | Neon 1, Glass 1, SmoothPlastic 3, Metal 4 | bâtiment « ControlTower » |
| `Surfaces.Mars.District.FreightWarehouse` | 4 sur 8 | DiamondPlate 1, Neon 1, WoodPlanks 1, SmoothPlastic 4, Metal 1 | bâtiment « FreightWarehouse » |
| `Surfaces.Mars.District.Greenhouse` | 1 sur 6 | Grass 2, Glass 1, Neon 1, CorrodedMetal 1, SmoothPlastic 1 | bâtiment « Greenhouse » |
| `Surfaces.Mars.District.HabitatDome` | 4 sur 9 | SmoothPlastic 4, Neon 3, Metal 2 | bâtiment « HabitatDome » |
| `Surfaces.Mars.District.HabitatPods` | 3 sur 9 | SmoothPlastic 3, Neon 3, Metal 3 | bâtiment « HabitatPods » |
| `Surfaces.Mars.District.HabitatStack` | 4 sur 9 | Neon 2, SmoothPlastic 4, Metal 3 | bâtiment « HabitatStack » |
| `Surfaces.Mars.District.Hangar` | 3 sur 10 | DiamondPlate 1, Neon 2, Concrete 1, SmoothPlastic 3, Metal 3 | bâtiment « Hangar » |
| `Surfaces.Mars.District.Housing` | 2 sur 10 | Neon 5, CorrodedMetal 1, Concrete 1, SmoothPlastic 2, Metal 1 | bâtiment « Housing » |
| `Surfaces.Mars.District.Infirmary` | 3 sur 9 | Neon 5, SmoothPlastic 3, Metal 1 | bâtiment « Infirmary » |
| `Surfaces.Mars.District.Lab` | 8 sur 26 | Glass 2, Neon 10, Concrete 1, SmoothPlastic 8, Metal 5 | bâtiment « Lab » |
| `Surfaces.Mars.District.Market` | 4 sur 10 | Neon 3, CorrodedMetal 1, Concrete 1, SmoothPlastic 4, Metal 1 | bâtiment « Market » |
| `Surfaces.Mars.District.Outpost` | 1 sur 5 | Glass 1, SmoothPlastic 1, Metal 3 | bâtiment « Outpost » |
| `Surfaces.Mars.District.RoverWorkshop` | 6 sur 11 | Concrete 1, Neon 2, SmoothPlastic 6, Metal 2 | bâtiment « RoverWorkshop » |
| `Surfaces.Mars.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Mars.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Mars.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Mars.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Mars.LandingPad.SlotMark…` | 30 | SmoothPlastic 30 | plateforme d’atterrissage |
| `Surfaces.Mars.Sites.AntennaField` | 2 sur 12 | Neon 1, SmoothPlastic 2, Metal 9 | champ d’antennes |
| `Surfaces.Mars.Sites.CoreCrater` | 1 sur 23 | Sand 1, SmoothPlastic 1, Metal 8, Slate 3, Sandstone 10 | carottage du cratère (carottes, trépied) |
| `Surfaces.Mars.Sites.FuelDepot` | 3 sur 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Mars.Sites.MarketStalls` | 1 sur 3 | SmoothPlastic 1, WoodPlanks 2 | étals |
| `Surfaces.Mars.Sites.Rover` | 5 sur 8 | Glass 1, SmoothPlastic 5, Metal 2 | rover |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Mars.Sites.AntennaField` | 12 | Neon 1, SmoothPlastic 2, Metal 9 | champ d’antennes |
| `Surfaces.Mars.Sites.CoreCrater` | 23 | Sand 1, SmoothPlastic 1, Metal 8, Slate 3, Sandstone 10 | carottage du cratère (carottes, trépied) |
| `Surfaces.Mars.Sites.FuelDepot` | 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Mars.Sites.IceOverhang` | 10 | Ice 1, Rock 4, Neon 3, Sandstone 2 | surplomb de glace et capteurs |
| `Surfaces.Mars.Sites.MarketStalls` | 3 | SmoothPlastic 1, WoodPlanks 2 | étals |
| `Surfaces.Mars.Sites.NorthDrill` | 11 | DiamondPlate 1, Neon 1, Metal 9 | foreuse du nord |
| `Surfaces.Mars.Sites.ProbeWreck` | 12 | Sand 2, Neon 1, Metal 9 | épave de sonde |
| `Surfaces.Mars.Sites.Rover` | 8 | Glass 1, SmoothPlastic 5, Metal 2 | rover |
| `Surfaces.Mars.Sites.SolarFarm` | 10 | Neon 1, Metal 9 | ferme solaire |
| `Surfaces.Mars.Sites.WaterValve` | 4 | Neon 1, Metal 3 | vanne d’eau |

## Mercury

446 parts : 100 en (a), 49 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Mercury.Craters.Crater…` | 8 | Slate 8 | rebords de cratères |
| `Surfaces.Mercury.District.Canteen` | 1 sur 30 | Neon 8, WoodPlanks 1, Slate 1, SmoothPlastic 15, Metal 5 | bâtiment « Canteen » |
| `Surfaces.Mercury.District.Hangar` | 1 sur 10 | DiamondPlate 1, Neon 2, Slate 1, SmoothPlastic 4, Metal 2 | bâtiment « Hangar » |
| `Surfaces.Mercury.District.Market` | 1 sur 10 | DiamondPlate 1, Neon 3, Slate 1, SmoothPlastic 4, Metal 1 | bâtiment « Market » |
| `Surfaces.Mercury.Edge.Crest…` | 22 | Basalt 7, Slate 15 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Mercury.Edge.Wall…` | 22 | Slate 15, Basalt 7 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Mercury.Ground` | 1 | Slate 1 | sol de la zone |
| `Surfaces.Mercury.Rocks.Rock…` | 12 | Rock 12 | rochers |
| `Surfaces.Mercury.Sites.Conveyor` | 3 sur 11 | Neon 1, Rock 3, SmoothPlastic 1, Metal 6 | convoyeur |
| `Surfaces.Mercury.Sites.GiantDrill` | 2 sur 16 | Rock 2, Neon 2, Metal 12 | foreuse géante |
| `Surfaces.Mercury.Sites.IceCrater` | 19 sur 21 | Rock 12, Neon 1, Metal 1, Slate 1, Ice 6 | cratère de glace et instruments |
| `Surfaces.Mercury.Sites.MineTunnel` | 8 sur 26 | Rock 7, Neon 5, CorrodedMetal 1, Slate 1, Metal 12 | entrée de mine |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Mercury.District.ArmoredOutpost` | 2 sur 10 | Foil 1, SmoothPlastic 2, Metal 7 | bâtiment « ArmoredOutpost » |
| `Surfaces.Mercury.District.BunkerEast` | 1 sur 8 | SmoothPlastic 1, Foil 1, Neon 1, Metal 5 | bâtiment « BunkerEast » |
| `Surfaces.Mercury.District.BunkerNorth` | 1 sur 8 | SmoothPlastic 1, Foil 1, Neon 1, Metal 5 | bâtiment « BunkerNorth » |
| `Surfaces.Mercury.District.BunkerSouth` | 1 sur 8 | Neon 1, Foil 1, SmoothPlastic 1, Metal 5 | bâtiment « BunkerSouth » |
| `Surfaces.Mercury.District.Canteen` | 15 sur 30 | Neon 8, WoodPlanks 1, Slate 1, SmoothPlastic 15, Metal 5 | bâtiment « Canteen » |
| `Surfaces.Mercury.District.ControlTurret` | 1 sur 9 | Neon 2, Foil 1, SmoothPlastic 1, Metal 5 | bâtiment « ControlTurret » |
| `Surfaces.Mercury.District.DrillWorkshop` | 1 sur 13 | Foil 1, Neon 1, Concrete 1, SmoothPlastic 1, Metal 9 | bâtiment « DrillWorkshop » |
| `Surfaces.Mercury.District.Hangar` | 4 sur 10 | DiamondPlate 1, Neon 2, Slate 1, SmoothPlastic 4, Metal 2 | bâtiment « Hangar » |
| `Surfaces.Mercury.District.Infirmary` | 1 sur 9 | SmoothPlastic 1, Foil 1, Neon 3, Metal 4 | bâtiment « Infirmary » |
| `Surfaces.Mercury.District.Market` | 4 sur 10 | DiamondPlate 1, Neon 3, Slate 1, SmoothPlastic 4, Metal 1 | bâtiment « Market » |
| `Surfaces.Mercury.District.MineControl` | 1 sur 16 | DiamondPlate 1, Neon 3, Foil 1, SmoothPlastic 1, Metal 10 | bâtiment « MineControl » |
| `Surfaces.Mercury.District.OreSilo` | 2 sur 8 | SmoothPlastic 2, CorrodedMetal 1, Neon 1, Metal 4 | bâtiment « OreSilo » |
| `Surfaces.Mercury.District.Smelter` | 2 sur 9 | Neon 1, CorrodedMetal 1, SmoothPlastic 2, Metal 5 | bâtiment « Smelter » |
| `Surfaces.Mercury.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Mercury.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Mercury.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Mercury.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Mercury.Sites.Conveyor` | 1 sur 11 | Neon 1, Rock 3, SmoothPlastic 1, Metal 6 | convoyeur |
| `Surfaces.Mercury.Sites.FuelDepot` | 3 sur 12 | Foil 1, Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 6 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Mercury.Sites.SunShade1` | 1 sur 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |
| `Surfaces.Mercury.Sites.SunShade2` | 1 sur 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |
| `Surfaces.Mercury.Sites.SunShade3` | 1 sur 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |
| `Surfaces.Mercury.Sites.SunShade4` | 1 sur 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |
| `Surfaces.Mercury.Sites.SunShade5` | 1 sur 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Mercury.Sites.Conveyor` | 11 | Neon 1, Rock 3, SmoothPlastic 1, Metal 6 | convoyeur |
| `Surfaces.Mercury.Sites.FuelDepot` | 12 | Foil 1, Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 6 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Mercury.Sites.GiantDrill` | 16 | Rock 2, Neon 2, Metal 12 | foreuse géante |
| `Surfaces.Mercury.Sites.HeatWalls` | 4 | Metal 2, Foil 2 | écrans thermiques |
| `Surfaces.Mercury.Sites.IceCrater` | 21 | Rock 12, Neon 1, Metal 1, Slate 1, Ice 6 | cratère de glace et instruments |
| `Surfaces.Mercury.Sites.MineTunnel` | 26 | Rock 7, Neon 5, CorrodedMetal 1, Slate 1, Metal 12 | entrée de mine |
| `Surfaces.Mercury.Sites.PortBeacons` | 12 | Neon 6, Metal 6 | balises du port |
| `Surfaces.Mercury.Sites.Radiators` | 11 | Neon 1, Metal 10 | radiateurs |
| `Surfaces.Mercury.Sites.SolarArrays` | 8 | Metal 8 | panneaux solaires |
| `Surfaces.Mercury.Sites.SolarFurnace` | 21 | Foil 8, Neon 2, Metal 11 | four solaire |
| `Surfaces.Mercury.Sites.SunShade1` | 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |
| `Surfaces.Mercury.Sites.SunShade2` | 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |
| `Surfaces.Mercury.Sites.SunShade3` | 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |
| `Surfaces.Mercury.Sites.SunShade4` | 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |
| `Surfaces.Mercury.Sites.SunShade5` | 6 | Foil 1, SmoothPlastic 1, Metal 4 | pare-soleil |

## Moon

478 parts : 122 en (a), 79 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Moon.Craters.Crater…` | 8 | Slate 8 | rebords de cratères |
| `Surfaces.Moon.District.BuriedGreenhouse` | 6 sur 18 | Grass 2, Neon 3, Sand 4, Concrete 1, SmoothPlastic 4, Metal 4 | bâtiment « BuriedGreenhouse » |
| `Surfaces.Moon.District.HabitatAlpha` | 3 sur 9 | SmoothPlastic 2, Sand 3, Neon 1, Metal 3 | bâtiment « HabitatAlpha » |
| `Surfaces.Moon.District.HabitatBeta` | 3 sur 9 | Sand 3, SmoothPlastic 2, Neon 1, Metal 3 | bâtiment « HabitatBeta » |
| `Surfaces.Moon.District.ObservationDome` | 2 sur 9 | Sand 2, Neon 2, SmoothPlastic 2, Metal 3 | bâtiment « ObservationDome » |
| `Surfaces.Moon.District.Outpost` | 3 sur 10 | Metal 4, Glass 1, SmoothPlastic 2, Sand 3 | bâtiment « Outpost » |
| `Surfaces.Moon.District.RoverGarage` | 2 sur 15 | DiamondPlate 1, Neon 2, Sand 2, SmoothPlastic 4, Metal 6 | bâtiment « RoverGarage » |
| `Surfaces.Moon.District.StoreModule` | 3 sur 9 | Neon 1, Metal 3, SmoothPlastic 2, Sand 3 | bâtiment « StoreModule » |
| `Surfaces.Moon.Edge.Crest…` | 22 | Slate 8, Rock 14 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Moon.Edge.Wall…` | 22 | Slate 8, Rock 14 | relief du bord (falaises, crêtes, montagnes) |
| `Surfaces.Moon.Ground` | 1 | Slate 1 | sol de la zone |
| `Surfaces.Moon.Rocks.Rock…` | 10 | Rock 10 | rochers |
| `Surfaces.Moon.Rocks.Boulders` | 6 | Rock 6 | rochers |
| `Surfaces.Moon.Sites.DescentStage` | 1 sur 19 | Foil 2, Sand 1, Metal 16 | module lunaire (étage de descente) |
| `Surfaces.Moon.Sites.LaserReflector` | 1 sur 13 | Sand 1, Glass 6, Neon 1, Metal 5 | réflecteur laser |
| `Surfaces.Moon.Sites.LavaTube` | 18 sur 23 | Neon 3, Rock 17, Slate 1, Metal 2 | tunnel de lave équipé |
| `Surfaces.Moon.Sites.SeismoCrater` | 11 sur 18 | Rock 10, Neon 1, Slate 1, Foil 1, SmoothPlastic 1, Metal 4 | sismomètre et cratère |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Moon.District.BuriedGreenhouse` | 4 sur 18 | Grass 2, Neon 3, Sand 4, Concrete 1, SmoothPlastic 4, Metal 4 | bâtiment « BuriedGreenhouse » |
| `Surfaces.Moon.District.Canteen` | 15 sur 30 | Neon 8, WoodPlanks 1, Concrete 1, SmoothPlastic 15, Metal 5 | bâtiment « Canteen » |
| `Surfaces.Moon.District.ControlTurret` | 2 sur 9 | Neon 1, Glass 1, SmoothPlastic 2, Metal 5 | bâtiment « ControlTurret » |
| `Surfaces.Moon.District.HabitatAlpha` | 2 sur 9 | SmoothPlastic 2, Sand 3, Neon 1, Metal 3 | bâtiment « HabitatAlpha » |
| `Surfaces.Moon.District.HabitatBeta` | 2 sur 9 | Sand 3, SmoothPlastic 2, Neon 1, Metal 3 | bâtiment « HabitatBeta » |
| `Surfaces.Moon.District.Hangar` | 4 sur 10 | DiamondPlate 1, Neon 2, Concrete 1, SmoothPlastic 4, Metal 2 | bâtiment « Hangar » |
| `Surfaces.Moon.District.Housing` | 3 sur 10 | DiamondPlate 1, Neon 4, Concrete 1, SmoothPlastic 3, Metal 1 | bâtiment « Housing » |
| `Surfaces.Moon.District.Lab` | 8 sur 26 | Glass 2, Neon 10, Concrete 1, SmoothPlastic 8, Metal 5 | bâtiment « Lab » |
| `Surfaces.Moon.District.Market` | 4 sur 10 | Neon 3, WoodPlanks 1, Concrete 1, SmoothPlastic 4, Metal 1 | bâtiment « Market » |
| `Surfaces.Moon.District.ObservationDome` | 2 sur 9 | Sand 2, Neon 2, SmoothPlastic 2, Metal 3 | bâtiment « ObservationDome » |
| `Surfaces.Moon.District.Outpost` | 2 sur 10 | Metal 4, Glass 1, SmoothPlastic 2, Sand 3 | bâtiment « Outpost » |
| `Surfaces.Moon.District.OxygenPlant` | 3 sur 10 | Neon 1, SmoothPlastic 3, Metal 6 | bâtiment « OxygenPlant » |
| `Surfaces.Moon.District.RoverGarage` | 4 sur 15 | DiamondPlate 1, Neon 2, Sand 2, SmoothPlastic 4, Metal 6 | bâtiment « RoverGarage » |
| `Surfaces.Moon.District.StoreModule` | 2 sur 9 | Neon 1, Metal 3, SmoothPlastic 2, Sand 3 | bâtiment « StoreModule » |
| `Surfaces.Moon.EarthClouds` | 1 | SmoothPlastic 1 | nuages de la Terre dans le ciel |
| `Surfaces.Moon.EarthInSky` | 1 | SmoothPlastic 1 | Terre dans le ciel |
| `Surfaces.Moon.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Moon.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Moon.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Moon.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Moon.Sites.CommAntenna` | 2 sur 8 | Neon 2, SmoothPlastic 2, Metal 4 | antenne de communication |
| `Surfaces.Moon.Sites.FuelDepot` | 3 sur 11 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 6 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Moon.Sites.OutpostSign` | 2 sur 4 | SmoothPlastic 2, Metal 2 | panneau de l’avant-poste |
| `Surfaces.Moon.Sites.Rover` | 6 sur 9 | SmoothPlastic 6, Metal 3 | rover |
| `Surfaces.Moon.Sites.SeismoCrater` | 1 sur 18 | Rock 10, Neon 1, Slate 1, Foil 1, SmoothPlastic 1, Metal 4 | sismomètre et cratère |
| `Surfaces.Moon.Sites.SolarFarm` | 2 sur 12 | Neon 1, SmoothPlastic 2, Metal 9 | ferme solaire |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Moon.Sites.Cargo` | 8 | Metal 8 | fret |
| `Surfaces.Moon.Sites.CommAntenna` | 8 | Neon 2, SmoothPlastic 2, Metal 4 | antenne de communication |
| `Surfaces.Moon.Sites.DescentStage` | 19 | Foil 2, Sand 1, Metal 16 | module lunaire (étage de descente) |
| `Surfaces.Moon.Sites.FuelDepot` | 11 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 6 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Moon.Sites.LaserReflector` | 13 | Sand 1, Glass 6, Neon 1, Metal 5 | réflecteur laser |
| `Surfaces.Moon.Sites.LavaTube` | 23 | Neon 3, Rock 17, Slate 1, Metal 2 | tunnel de lave équipé |
| `Surfaces.Moon.Sites.OutpostSign` | 4 | SmoothPlastic 2, Metal 2 | panneau de l’avant-poste |
| `Surfaces.Moon.Sites.PortBeacons` | 12 | Neon 6, Metal 6 | balises du port |
| `Surfaces.Moon.Sites.Rover` | 9 | SmoothPlastic 6, Metal 3 | rover |
| `Surfaces.Moon.Sites.SeismoCrater` | 18 | Rock 10, Neon 1, Slate 1, Foil 1, SmoothPlastic 1, Metal 4 | sismomètre et cratère |
| `Surfaces.Moon.Sites.SolarFarm` | 12 | Neon 1, SmoothPlastic 2, Metal 9 | ferme solaire |
| `Surfaces.Moon.Sites.Tubes` | 12 | Metal 12 | tubes de liaison |

## Neptune

477 parts : 1 en (a), 92 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Neptune.District.WindLab` | 1 sur 24 | SmoothPlastic 7, Neon 4, Slate 1, Metal 12 | bâtiment « WindLab » |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Neptune.Decks.Balcony` | 1 sur 15 | SmoothPlastic 1, Neon 6, Metal 8 | ponts et passerelles de la station |
| `Surfaces.Neptune.Decks.Dressing` | 3 sur 11 | SmoothPlastic 3, Neon 4, Metal 4 | ponts et passerelles de la station |
| `Surfaces.Neptune.Decks.ModuleNorthEast` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Neptune.Decks.ModuleNorthWest` | 2 sur 18 | SmoothPlastic 2, DiamondPlate 1, Neon 6, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Neptune.Decks.ModuleSouthEast` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Neptune.Decks.ModuleSouthWest` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Neptune.District.BalloonShed` | 3 sur 7 | DiamondPlate 1, SmoothPlastic 3, Metal 3 | bâtiment « BalloonShed » |
| `Surfaces.Neptune.District.Canteen` | 16 sur 31 | Neon 8, WoodPlanks 1, Concrete 1, SmoothPlastic 16, Metal 5 | bâtiment « Canteen » |
| `Surfaces.Neptune.District.DockOffice` | 3 sur 8 | Neon 1, SmoothPlastic 3, Metal 4 | bâtiment « DockOffice » |
| `Surfaces.Neptune.District.Hangar` | 3 sur 10 | Neon 3, DiamondPlate 1, SmoothPlastic 3, Metal 3 | bâtiment « Hangar » |
| `Surfaces.Neptune.District.Housing` | 4 sur 10 | SmoothPlastic 4, Neon 4, Metal 2 | bâtiment « Housing » |
| `Surfaces.Neptune.District.HyperdriveShop` | 7 sur 24 | SmoothPlastic 7, DiamondPlate 1, Neon 12, Metal 4 | bâtiment « HyperdriveShop » |
| `Surfaces.Neptune.District.Lighthouse` | 4 sur 9 | SmoothPlastic 4, Neon 2, Metal 3 | bâtiment « Lighthouse » |
| `Surfaces.Neptune.District.TradingPost` | 3 sur 8 | Metal 2, Neon 2, SmoothPlastic 3, WoodPlanks 1 | bâtiment « TradingPost » |
| `Surfaces.Neptune.District.TravellerLodge` | 2 sur 8 | WoodPlanks 1, SmoothPlastic 2, Neon 3, Metal 2 | bâtiment « TravellerLodge » |
| `Surfaces.Neptune.District.WindLab` | 7 sur 24 | SmoothPlastic 7, Neon 4, Slate 1, Metal 12 | bâtiment « WindLab » |
| `Surfaces.Neptune.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Neptune.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Neptune.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Neptune.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Neptune.OrbitStation.Door…` | 1 | SmoothPlastic 1 | module principal de la station |
| `Surfaces.Neptune.OrbitStation.Trim…` | 1 | SmoothPlastic 1 | module principal de la station |
| `Surfaces.Neptune.PlanetBackdrop.Body…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Neptune.PlanetBackdrop.Haze…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Neptune.PlanetBackdrop.Spot…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Neptune.Sites.Anemometer` | 3 sur 8 | Neon 1, SmoothPlastic 3, Metal 4 | anémomètre |
| `Surfaces.Neptune.Sites.FuelDepot` | 3 sur 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Neptune.Sites.PortCrates` | 1 sur 3 | DiamondPlate 1, SmoothPlastic 1, Metal 1 | caisses du port |
| `Surfaces.Neptune.Sites.SystemMap` | 10 sur 13 | Neon 2, SmoothPlastic 10, Metal 1 | maquette du système |
| `Surfaces.Neptune.Sites.TravellerMemorial` | 1 sur 10 | SmoothPlastic 1, Marble 3, Neon 6 | mémorial des voyageurs |
| `Surfaces.Neptune.Sites.WindRig` | 1 sur 8 | SmoothPlastic 1, Neon 2, Metal 5 | banc d’essai au vent |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Neptune.Sites.AntennaBase…` | 1 | Metal 1 | antenne (socle) |
| `Surfaces.Neptune.Sites.AntennaBeacon…` | 1 | Neon 1 | antenne (feu) |
| `Surfaces.Neptune.Sites.AntennaDish…` | 1 | Metal 1 | antenne (parabole) |
| `Surfaces.Neptune.Sites.AntennaMast…` | 1 | Metal 1 | antenne (mât) |
| `Surfaces.Neptune.Sites.LampGlobe…` | 7 | Neon 7 | lampadaire (globe) |
| `Surfaces.Neptune.Sites.LampPost…` | 7 | Metal 7 | lampadaire (mât) |
| `Surfaces.Neptune.Sites.Anemometer` | 8 | Neon 1, SmoothPlastic 3, Metal 4 | anémomètre |
| `Surfaces.Neptune.Sites.AntennaConsole` | 2 | Neon 1, Metal 1 | pupitre d’antenne |
| `Surfaces.Neptune.Sites.Bench` | 4 | WoodPlanks 4 | banc |
| `Surfaces.Neptune.Sites.FuelDepot` | 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Neptune.Sites.LampDesk` | 2 | Neon 1, Metal 1 | bureau éclairé |
| `Surfaces.Neptune.Sites.PortCrates` | 3 | DiamondPlate 1, SmoothPlastic 1, Metal 1 | caisses du port |
| `Surfaces.Neptune.Sites.SystemMap` | 13 | Neon 2, SmoothPlastic 10, Metal 1 | maquette du système |
| `Surfaces.Neptune.Sites.TestCoil` | 10 | Neon 8, Metal 2 | bobine d’essai |
| `Surfaces.Neptune.Sites.TravellerMemorial` | 10 | SmoothPlastic 1, Marble 3, Neon 6 | mémorial des voyageurs |
| `Surfaces.Neptune.Sites.WindRig` | 8 | SmoothPlastic 1, Neon 2, Metal 5 | banc d’essai au vent |

## Saturn

472 parts : 23 en (a), 79 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Saturn.District.ColdStore` | 2 sur 8 | Metal 4, DiamondPlate 1, Neon 1, Ice 2 | bâtiment « ColdStore » |
| `Surfaces.Saturn.District.Greenhouse` | 4 sur 19 | Grass 4, Glass 7, Neon 1, WoodPlanks 3, SmoothPlastic 4 | bâtiment « Greenhouse » |
| `Surfaces.Saturn.District.IceLab` | 4 sur 19 | DiamondPlate 1, Neon 2, Glass 1, Metal 3, SmoothPlastic 8, Ice 4 | bâtiment « IceLab » |
| `Surfaces.Saturn.Sites.BirchTree-146_184` | 1 sur 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.BirchTree-160_172` | 1 sur 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.BirchTree-170_186` | 1 sur 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.Garden` | 6 sur 9 | Grass 3, Ground 3, Metal 3 | potager |
| `Surfaces.Saturn.Sites.IceMelter` | 1 sur 7 | Ice 1, Glass 1, Neon 1, Metal 4 | fondoir à glace |
| `Surfaces.Saturn.Sites.IceYard` | 3 sur 8 | DiamondPlate 1, Ice 3, Metal 4 | parc à glace |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Saturn.Decks.Balcony` | 1 sur 15 | Neon 6, SmoothPlastic 1, Metal 8 | ponts et passerelles de la station |
| `Surfaces.Saturn.Decks.ModuleNorthEast` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Saturn.Decks.ModuleNorthWest` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Saturn.Decks.ModuleSouthEast` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Saturn.Decks.ModuleSouthWest` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Saturn.District.RingLabGlobe…` | 1 | SmoothPlastic 1 | bâtiment « RingLabGlobe » |
| `Surfaces.Saturn.District.RingLabRingInner…` | 1 | SmoothPlastic 1 | bâtiment « RingLabRingInner » |
| `Surfaces.Saturn.District.RingLabRingOuter…` | 1 | SmoothPlastic 1 | bâtiment « RingLabRingOuter » |
| `Surfaces.Saturn.District.Canteen` | 12 sur 24 | Neon 7, WoodPlanks 1, Concrete 1, SmoothPlastic 12, Metal 3 | bâtiment « Canteen » |
| `Surfaces.Saturn.District.ControlTower` | 1 sur 8 | SmoothPlastic 1, Neon 1, Metal 6 | bâtiment « ControlTower » |
| `Surfaces.Saturn.District.Greenhouse` | 4 sur 19 | Grass 4, Glass 7, Neon 1, WoodPlanks 3, SmoothPlastic 4 | bâtiment « Greenhouse » |
| `Surfaces.Saturn.District.Hangar` | 3 sur 10 | DiamondPlate 1, Neon 3, Concrete 1, SmoothPlastic 3, Metal 2 | bâtiment « Hangar » |
| `Surfaces.Saturn.District.Housing` | 4 sur 10 | Concrete 1, Neon 4, SmoothPlastic 4, Metal 1 | bâtiment « Housing » |
| `Surfaces.Saturn.District.IceLab` | 8 sur 19 | DiamondPlate 1, Neon 2, Glass 1, Metal 3, SmoothPlastic 8, Ice 4 | bâtiment « IceLab » |
| `Surfaces.Saturn.District.Market` | 5 sur 8 | Neon 1, SmoothPlastic 5, Metal 2 | bâtiment « Market » |
| `Surfaces.Saturn.District.RelayTower` | 1 sur 8 | SmoothPlastic 1, Neon 2, Metal 5 | bâtiment « RelayTower » |
| `Surfaces.Saturn.District.RingBelvedere` | 3 sur 16 | Neon 1, WoodPlanks 3, SmoothPlastic 3, Metal 9 | bâtiment « RingBelvedere » |
| `Surfaces.Saturn.District.RingDome` | 1 sur 8 | Neon 3, SmoothPlastic 1, Metal 4 | bâtiment « RingDome » |
| `Surfaces.Saturn.District.SeedHouse` | 3 sur 7 | Neon 2, Brick 1, SmoothPlastic 3, WoodPlanks 1 | bâtiment « SeedHouse » |
| `Surfaces.Saturn.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Saturn.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Saturn.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Saturn.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Saturn.OrbitStation.Door…` | 1 | SmoothPlastic 1 | module principal de la station |
| `Surfaces.Saturn.OrbitStation.Trim…` | 1 | SmoothPlastic 1 | module principal de la station |
| `Surfaces.Saturn.PlanetBackdrop.Body…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Saturn.PlanetBackdrop.Haze…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Saturn.PlanetBackdrop.Rings…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Saturn.Sites.BirchTree-146_184` | 1 sur 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.BirchTree-160_172` | 1 sur 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.BirchTree-170_186` | 1 sur 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.DomeCrates` | 1 sur 3 | DiamondPlate 1, SmoothPlastic 1, Metal 1 | caisses du dôme |
| `Surfaces.Saturn.Sites.FreightCrates` | 1 sur 3 | DiamondPlate 1, SmoothPlastic 1, Metal 1 | caisses de fret |
| `Surfaces.Saturn.Sites.FuelDepot` | 3 sur 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Saturn.Sites.RingTable` | 5 sur 6 | SmoothPlastic 5, Metal 1 | table des anneaux |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Saturn.Sites.LampGlobe…` | 14 | Neon 14 | lampadaire (globe) |
| `Surfaces.Saturn.Sites.LampPost…` | 14 | Metal 14 | lampadaire (mât) |
| `Surfaces.Saturn.Sites.BirchTree-146_184` | 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.BirchTree-160_172` | 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.BirchTree-170_186` | 2 | Grass 1, SmoothPlastic 1 | bouleau en pot |
| `Surfaces.Saturn.Sites.DomeCrates` | 3 | DiamondPlate 1, SmoothPlastic 1, Metal 1 | caisses du dôme |
| `Surfaces.Saturn.Sites.FreightCrates` | 3 | DiamondPlate 1, SmoothPlastic 1, Metal 1 | caisses de fret |
| `Surfaces.Saturn.Sites.FuelDepot` | 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Saturn.Sites.Garden` | 9 | Grass 3, Ground 3, Metal 3 | potager |
| `Surfaces.Saturn.Sites.IceMelter` | 7 | Ice 1, Glass 1, Neon 1, Metal 4 | fondoir à glace |
| `Surfaces.Saturn.Sites.IceYard` | 8 | DiamondPlate 1, Ice 3, Metal 4 | parc à glace |
| `Surfaces.Saturn.Sites.RangeFinder` | 6 | DiamondPlate 1, Neon 2, Metal 3 | télémètre |
| `Surfaces.Saturn.Sites.RingTable` | 6 | SmoothPlastic 5, Metal 1 | table des anneaux |

## Uranus

472 parts : 7 en (a), 97 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Uranus.District.InsulatedGreenhouse` | 4 sur 25 | Grass 4, Glass 6, Neon 2, WoodPlanks 3, SmoothPlastic 10 | bâtiment « InsulatedGreenhouse » |
| `Surfaces.Uranus.Sites.IceCores` | 3 sur 7 | Metal 2, Glass 1, Neon 1, Ice 3 | carottes de glace |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Uranus.Decks.Balcony` | 1 sur 15 | Neon 6, SmoothPlastic 1, Metal 8 | ponts et passerelles de la station |
| `Surfaces.Uranus.Decks.Dressing` | 14 | SmoothPlastic 14 | ponts et passerelles de la station |
| `Surfaces.Uranus.Decks.ModuleNorthEast` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Uranus.Decks.ModuleNorthWest` | 2 sur 18 | SmoothPlastic 2, DiamondPlate 1, Neon 6, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Uranus.Decks.ModuleSouthEast` | 2 sur 18 | SmoothPlastic 2, DiamondPlate 1, Neon 6, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Uranus.Decks.ModuleSouthWest` | 2 sur 18 | Neon 6, DiamondPlate 1, SmoothPlastic 2, Metal 9 | ponts et passerelles de la station |
| `Surfaces.Uranus.District.Hangar` | 3 sur 10 | Neon 3, DiamondPlate 1, SmoothPlastic 3, Metal 3 | bâtiment « Hangar » |
| `Surfaces.Uranus.District.HeatPlant` | 1 sur 10 | SmoothPlastic 1, Neon 2, Metal 7 | bâtiment « HeatPlant » |
| `Surfaces.Uranus.District.HeatedMarket` | 8 | SmoothPlastic 8 | bâtiment « HeatedMarket » |
| `Surfaces.Uranus.District.Housing` | 4 sur 10 | SmoothPlastic 4, Neon 4, Metal 2 | bâtiment « Housing » |
| `Surfaces.Uranus.District.IglooNorth` | 4 sur 8 | Neon 2, SmoothPlastic 4, Metal 2 | bâtiment « IglooNorth » |
| `Surfaces.Uranus.District.IglooWest` | 4 sur 8 | Neon 2, SmoothPlastic 4, Metal 2 | bâtiment « IglooWest » |
| `Surfaces.Uranus.District.InsulatedGreenhouse` | 10 sur 25 | Grass 4, Glass 6, Neon 2, WoodPlanks 3, SmoothPlastic 10 | bâtiment « InsulatedGreenhouse » |
| `Surfaces.Uranus.District.MethaneLab` | 10 sur 28 | Glass 1, Neon 10, Concrete 1, SmoothPlastic 10, Metal 6 | bâtiment « MethaneLab » |
| `Surfaces.Uranus.District.RingTower` | 3 sur 9 | Neon 1, Glass 1, SmoothPlastic 3, Metal 4 | bâtiment « RingTower » |
| `Surfaces.Uranus.District.ThermalCanteen` | 11 sur 25 | WoodPlanks 4, Neon 4, SmoothPlastic 11, Metal 6 | bâtiment « ThermalCanteen » |
| `Surfaces.Uranus.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Uranus.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Uranus.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Uranus.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Uranus.OrbitStation.Door…` | 1 | SmoothPlastic 1 | module principal de la station |
| `Surfaces.Uranus.OrbitStation.Trim…` | 1 | SmoothPlastic 1 | module principal de la station |
| `Surfaces.Uranus.PlanetBackdrop.Body…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Uranus.PlanetBackdrop.Haze…` | 1 | SmoothPlastic 1 | planète en toile de fond |
| `Surfaces.Uranus.Sites.FuelDepot` | 3 sur 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Uranus.Sites.Spectrometer` | 1 sur 9 | SmoothPlastic 1, DiamondPlate 1, Neon 4, Metal 3 | spectromètre |
| `Surfaces.Uranus.Sites.TiltedGlobe` | 3 sur 10 | SmoothPlastic 3, Neon 3, Metal 4 | globe incliné |
| `Surfaces.Uranus.Sites.WeatherBalloon` | 1 sur 7 | SmoothPlastic 1, DiamondPlate 1, Neon 1, Metal 4 | ballon météo |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Uranus.Sites.LampGlobe…` | 6 | Neon 6 | lampadaire (globe) |
| `Surfaces.Uranus.Sites.LampPost…` | 6 | Metal 6 | lampadaire (mât) |
| `Surfaces.Uranus.Sites.MethaneTank…` | 2 | Metal 2 | cuve de méthane |
| `Surfaces.Uranus.Sites.MethaneTankBand…` | 2 | Neon 2 | bande de cuve de méthane |
| `Surfaces.Uranus.Sites.Bench` | 2 | WoodPlanks 2 | banc |
| `Surfaces.Uranus.Sites.FuelDepot` | 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Uranus.Sites.Gyroscope` | 8 | Neon 2, Metal 6 | gyroscope |
| `Surfaces.Uranus.Sites.HeatRegulator` | 6 | Neon 1, Metal 5 | régulateur de chaleur |
| `Surfaces.Uranus.Sites.IceCores` | 7 | Metal 2, Glass 1, Neon 1, Ice 3 | carottes de glace |
| `Surfaces.Uranus.Sites.Spectrometer` | 9 | SmoothPlastic 1, DiamondPlate 1, Neon 4, Metal 3 | spectromètre |
| `Surfaces.Uranus.Sites.TiltedGlobe` | 10 | SmoothPlastic 3, Neon 3, Metal 4 | globe incliné |
| `Surfaces.Uranus.Sites.WaterValve` | 4 | Neon 1, Metal 3 | vanne d’eau |
| `Surfaces.Uranus.Sites.WeatherBalloon` | 7 | SmoothPlastic 1, DiamondPlate 1, Neon 1, Metal 4 | ballon météo |

## Venus

476 parts : 5 en (a), 89 en (b).

**(a) Sols et reliefs hors terrain**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Venus.District.SkyGreenhouse` | 5 sur 22 | Grass 5, Glass 10, Neon 1, WoodPlanks 4, SmoothPlastic 1, Metal 1 | bâtiment « SkyGreenhouse » |

**(b) Surfaces visibles en SmoothPlastic**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Venus.CloudStation.Balloon…` | 3 | SmoothPlastic 3 | station flottante |
| `Surfaces.Venus.CloudStation.Trim…` | 1 | SmoothPlastic 1 | station flottante |
| `Surfaces.Venus.Clouds.CloudDeep…` | 1 | SmoothPlastic 1 | nuages |
| `Surfaces.Venus.Clouds.CloudMid…` | 1 | SmoothPlastic 1 | nuages |
| `Surfaces.Venus.Clouds.Puff…` | 12 | SmoothPlastic 12 | nuages |
| `Surfaces.Venus.Decks.PodEnvelopes` | 2 sur 21 | SmoothPlastic 2, Neon 9, Metal 10 | ponts et passerelles de la station |
| `Surfaces.Venus.Decks.PodGardens` | 2 sur 21 | SmoothPlastic 2, Neon 9, Metal 10 | ponts et passerelles de la station |
| `Surfaces.Venus.Decks.PodHarvest` | 2 sur 21 | SmoothPlastic 2, Neon 9, Metal 10 | ponts et passerelles de la station |
| `Surfaces.Venus.Decks.PodProbes` | 2 sur 21 | Neon 9, SmoothPlastic 2, Metal 10 | ponts et passerelles de la station |
| `Surfaces.Venus.District.GasTank…` | 2 | SmoothPlastic 2 | bâtiment « GasTank » |
| `Surfaces.Venus.District.BalloonTower` | 1 sur 8 | Neon 1, Glass 1, SmoothPlastic 1, Metal 5 | bâtiment « BalloonTower » |
| `Surfaces.Venus.District.BubbleHouseEast` | 4 sur 7 | Neon 1, SmoothPlastic 4, Metal 2 | bâtiment « BubbleHouseEast » |
| `Surfaces.Venus.District.BubbleHouseProbes` | 4 sur 7 | Neon 1, SmoothPlastic 4, Metal 2 | bâtiment « BubbleHouseProbes » |
| `Surfaces.Venus.District.BubbleHouseWest` | 4 sur 7 | Neon 1, SmoothPlastic 4, Metal 2 | bâtiment « BubbleHouseWest » |
| `Surfaces.Venus.District.CableStore` | 1 sur 5 | WoodPlanks 1, SmoothPlastic 1, Metal 3 | bâtiment « CableStore » |
| `Surfaces.Venus.District.ChemModule` | 3 sur 9 | Neon 2, SmoothPlastic 3, Metal 4 | bâtiment « ChemModule » |
| `Surfaces.Venus.District.DropletSilo` | 2 sur 5 | Neon 1, SmoothPlastic 2, Metal 2 | bâtiment « DropletSilo » |
| `Surfaces.Venus.District.EnvelopeWorkshop` | 3 sur 7 | Neon 2, SmoothPlastic 3, Fabric 1, Metal 1 | bâtiment « EnvelopeWorkshop » |
| `Surfaces.Venus.District.Hangar` | 3 sur 10 | DiamondPlate 1, Neon 2, Fabric 1, SmoothPlastic 3, Metal 3 | bâtiment « Hangar » |
| `Surfaces.Venus.District.Housing` | 4 sur 10 | SmoothPlastic 4, Neon 4, Metal 2 | bâtiment « Housing » |
| `Surfaces.Venus.District.Lab` | 8 sur 26 | Neon 10, Glass 2, SmoothPlastic 8, Metal 6 | bâtiment « Lab » |
| `Surfaces.Venus.District.OriginStation` | 1 sur 5 | SmoothPlastic 1, Glass 1, Neon 1, Metal 2 | bâtiment « OriginStation » |
| `Surfaces.Venus.District.SkyCafe` | 8 sur 17 | Glass 4, Neon 1, WoodPlanks 2, SmoothPlastic 8, Metal 2 | bâtiment « SkyCafe » |
| `Surfaces.Venus.District.SkyGreenhouse` | 1 sur 22 | Grass 5, Glass 10, Neon 1, WoodPlanks 4, SmoothPlastic 1, Metal 1 | bâtiment « SkyGreenhouse » |
| `Surfaces.Venus.District.SkyMarket` | 3 sur 9 | Fabric 3, WoodPlanks 1, SmoothPlastic 3, Metal 2 | bâtiment « SkyMarket » |
| `Surfaces.Venus.District.SkyObservatory` | 3 sur 16 | Glass 3, Neon 2, WoodPlanks 1, SmoothPlastic 3, Metal 7 | bâtiment « SkyObservatory » |
| `Surfaces.Venus.LandingPad.EdgeE…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Venus.LandingPad.EdgeN…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Venus.LandingPad.EdgeS…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Venus.LandingPad.EdgeW…` | 1 | SmoothPlastic 1 | plateforme d’atterrissage |
| `Surfaces.Venus.Sites.FuelDepot` | 3 sur 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Venus.Sites.ProbeCradle` | 1 sur 7 | SmoothPlastic 1, Neon 1, Metal 5 | sonde sur son berceau |

**(c) Modèles low-poly à facettes** : aucun `MeshPart` dans cette zone.

**(d) Objets reconnaissables faits de primitives**

| Instance | Parts | Matériaux | Ce que c’est |
|---|---|---|---|
| `Surfaces.Venus.Sites.CloudNet265` | 4 | Fabric 1, Metal 3 | filet à nuages |
| `Surfaces.Venus.Sites.CloudNet272` | 4 | Fabric 1, Metal 3 | filet à nuages |
| `Surfaces.Venus.Sites.Compressor` | 5 | Neon 1, Metal 4 | compresseur |
| `Surfaces.Venus.Sites.Condenser` | 6 | Neon 1, Metal 5 | condenseur |
| `Surfaces.Venus.Sites.DropletStand` | 5 | Glass 3, WoodPlanks 1, Metal 1 | présentoir à gouttelettes |
| `Surfaces.Venus.Sites.EnvelopeRepair` | 6 | Fabric 4, WoodPlanks 2 | enveloppe de ballon en réparation |
| `Surfaces.Venus.Sites.FuelDepot` | 9 | Neon 1, DiamondPlate 1, SmoothPlastic 3, Metal 4 | dépôt de carburant (cuves, pompe) |
| `Surfaces.Venus.Sites.GasPumpPanel` | 2 | Neon 1, Metal 1 | pupitre de pompe à gaz |
| `Surfaces.Venus.Sites.ProbeCradle` | 7 | SmoothPlastic 1, Neon 1, Metal 5 | sonde sur son berceau |
| `Surfaces.Venus.Sites.Turbine-146_-216` | 5 | Metal 5 | éolienne de station |
| `Surfaces.Venus.Sites.Turbine-151_221` | 5 | Metal 5 | éolienne de station |
| `Surfaces.Venus.Sites.Turbine277_172` | 5 | Metal 5 | éolienne de station |
| `Surfaces.Venus.Sites.WeatherBox` | 2 | Neon 1, Metal 1 | abri météo |
