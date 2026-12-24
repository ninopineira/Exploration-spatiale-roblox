# ROADMAP.md — Jeu d'exploration spatiale

Ce fichier ne contient que ce qui reste à faire. Une case à la fois, dans l'ordre ; elle n'est cochée qu'après avoir réussi sa **Vérif** pendant un playtest, sans aucune erreur dans la console. Méthode, clôture et fin de phase : CLAUDE.md, section 6.

Le tag `exec:` indique qui implémente la case : `principal` (l'agent principal) ou le sous-agent nommé. La vérification reste toujours sous la responsabilité de l'agent principal.

**Historique, à chercher avec Grep, jamais à lire en entier :**
- `docs/roadmap-archive.md` : cases des phases terminées avec leur Vérif, demandes faites, choix de conception.
- `docs/journal.md` : une ligne par case validée. Les nouvelles lignes s'y ajoutent, pas ici.

## Phases terminées

0 Mise en place · 1 Vol · 2 Univers · 3 Économie et sauvegarde · 4 Pannes · 5 Quêtes · 6 Interface · 7 Monétisation · 8 Stabilité · 9 Surfaces vivantes · 10 Second vaisseau et Zelvaris · 11 Équilibrage · 12 Vie des bases · 13 Mobile, tablette et manette · 14 Terre semi-réaliste.

Toutes leurs cases sont validées, sauf 12.26 (ancien kit de bâtiments), sans objet depuis le passage au semi-réaliste.

## Phase 15 — Déploiement du style

**Conditions remplies le 2026-12-24 : rendu de la Terre validé, méthode choisie (Blender partout). À commencer quand l'utilisateur le demande.**

But : traiter, zone par zone, tout ce que recense `docs/audit-visuel.md`, avec les méthodes choisies par l'utilisateur et la recette de `docs/style-graphique.md`. 18 zones : 9 dans le système solaire, 9 dans Zelvaris. La Terre (phase 14) sert de modèle. S'y ajoutent le second vaisseau (15.11) et les PNJ de ces zones (15.12, 15.13).

Règles de la phase :
- **Packages republiés le 2026-12-24** (Shared 7, Server 4, Client 6, Assets 4), Zelvaris étant fermé : à sa prochaine ouverture, attendre la mise à jour automatique, comparer les empreintes (`tools/code_hash.luau`), vérifier un démarrage sans erreur, puis `save_place`. Republier avant 15.7 et 15.13, puis dès qu'une case du second lieu dépend d'un changement de package.
- **Modèles** : `blender-modeler` prépare d'abord ceux de la zone (rochers isolés, végétation, objets, pièces de bâtiment), en réutilisant `Assets/EarthKit` ; Claude les importe, puis l'agent de la case les pose.
- **Des matériaux propres à chaque astre, pas d'herbe partout** (tableau ci-dessous, précisé en 15.1). Système solaire : aspect fidèle aux connaissances réelles. Zelvaris : fiction, une ambiance par astre.
- Rôle et nom des bâtiments, positions des PNJ, des objets de quête, des emplacements et des plateformes inchangés. Aucun matériau de base remplacé pour tout un lieu, aucune couleur de terrain globale.
- Le terrain et les `MaterialVariant` ne sont pas dans les packages : ceux de Zelvaris se créent dans le second lieu.
- Claude importe lui-même les modèles (CLAUDE.md, section 5, « Importer un modèle »).
- **Vérif commune des zones** (15.2 à 15.10) : chaque ligne de l'audit pour la zone est traitée, recensement refait à 0 ; captures avant/après depuis des points de vue ajoutés à `Config/Viewpoints` (arrivée, plateforme, quartier de vie, vue d'ensemble) ; images/s et mémoire client sur PC et en émulation téléphone, dans les cibles de `docs/style-graphique.md` ; bords essayés à pied, sans sortie, chute ni blocage ; sol à 0,25 stud près sous les PNJ et objets de quête ; une quête à pied terminée ; atterrissage, décollage et filet ; terrain invisible depuis les zones voisines et l'espace ; 600 parts au plus ; empreintes des zones non concernées identiques ; console sans erreur.

| Astre | Sol et matériaux | Zone |
|---|---|---|
| Lune | régolithe gris, cratères | sol |
| Mercure | roche brûlée, sombre | sol |
| Mars | poussière et roche rouges | sol |
| Ceinture (type Cérès) | roche sombre, poussière | astéroïde |
| Vénus | métal et verre, dans les nuages | station |
| Jupiter, Saturne, Uranus, Neptune | métal et verre ; accents propres à chaque planète | stations en orbite |
| Ondrelle | océan : eau, sable, bois et métal usés par le sel | à préciser en 15.1 |
| Ignavelle | lave, basalte | à préciser en 15.1 |
| Sirocelle | désert : sable, grès | à préciser en 15.1 |
| Cristavel | cristaux, roche claire | à préciser en 15.1 |
| Frimaze | glace et neige | à préciser en 15.1 |
| Volutaire | géante à anneaux : métal, verre, givre | station |
| Nacrine, Tessèle | lunes de Zelvaris : glace et neige si l'astre est glacé, sinon sol propre à sa description | à préciser en 15.1 |
| Ceinture des Éclats | roche à minerai | astéroïde |

- [ ] **15.1 Matériaux par astre** `exec: principal` : relire l'audit et les choix de l'utilisateur. Écrire dans `docs/style-graphique.md`, pour chaque astre : matériaux du sol, règles de pente et d'altitude, variantes, modèles, lumière, d'après sa description dans `Config/Planets`. Partager les variantes entre astres quand c'est possible.
  - Vérif : 18 fiches ; chaque ligne de l'audit est rattachée à une case de 15.2 à 15.10 ; nombre de variantes et de textures par lieu, avec leur mémoire estimée ; fiches du système solaire sourcées.
- [ ] **15.2 Lune** `exec: luau-implementer` (modèles : `blender-modeler`) : première zone après la Terre ; en tirer une projection de mémoire pour l'univers complet, PNJ compris (la Terre seule prend 145,5 Mo de textures sur 150), après avoir relevé en émulation téléphone la mémoire de Zelvaris, jamais mesurée ainsi (14.17). Si la projection dépasse la cible, alléger ; si cela ne suffit pas, écrire la Question décrite en 15.15 avant de commencer 15.3.
  - Vérif : vérif commune ; projection écrite dans `docs/mesure-phase-15.md`.
- [ ] **15.3 Mercure et Mars** `exec: luau-implementer` (modèles : `blender-modeler`)
  - Vérif : vérif commune, pour chaque zone.
- [ ] **15.4 Ceinture d'astéroïdes et Vénus** `exec: luau-implementer` (modèles : `blender-modeler`)
  - Vérif : vérif commune, pour chaque zone.
- [ ] **15.5 Stations de Jupiter et Saturne** `exec: luau-implementer` (modèles : `blender-modeler`)
  - Vérif : vérif commune, pour chaque station ; garde-corps continus.
- [ ] **15.6 Stations d'Uranus et Neptune** `exec: luau-implementer` (modèles : `blender-modeler`)
  - Vérif : comme 15.5.
- [ ] **15.7 Ondrelle et Nacrine** `exec: luau-implementer` (modèles : `blender-modeler`) (second lieu)
  - Vérif : vérif commune, pour chaque zone.
- [ ] **15.8 Sirocelle et Ignavelle** `exec: luau-implementer` (modèles : `blender-modeler`) (second lieu)
  - Vérif : vérif commune, pour chaque zone.
- [ ] **15.9 Cristavel et Ceinture des Éclats** `exec: luau-implementer` (modèles : `blender-modeler`) (second lieu)
  - Vérif : vérif commune, pour chaque zone.
- [ ] **15.10 Tessèle, Volutaire et Frimaze** `exec: luau-implementer` (modèles : `blender-modeler`) (second lieu)
  - Vérif : vérif commune, pour chaque zone.
- [ ] **15.11 Second vaisseau** `exec: principal` (version Blender : `blender-modeler`) : l'Odyssée (`Assets/ShipOdyssey`) traitée comme le Pionnier en 14.20 : modèle 3D texturé fait avec la méthode choisie, mêmes contraintes (une seule assembly, PrimaryPart, siège, attachments, masse, collisions, livrées, budget mobile), 26 × 28 studs au plus.
  - Vérif : comme 14.20, avec l'Odyssée, dans les deux lieux ; saut hyperspatial réussi dans les deux sens ; captures en vol et posé.
- [ ] **15.12 PNJ du système solaire** `exec: luau-implementer` (données : `game-data-author`) : les PNJ des 9 autres zones, avec la recette de 14.22 (`docs/style-graphique.md`, section 8, `tools/npc_classic.luau`) : style Roblox classique, jamais réaliste, tenue classique aux couleurs du rôle, un ou deux accessoires simples ; en extérieur sans air, combinaison dessinée sur la tenue et casque léger. Position, dialogues et quêtes inchangés.
  - Vérif : comme 14.22, pour chaque zone ; budget mémoire des PNJ tenu (10 Mo par zone) ; total de parts du lieu : 6 500 au plus.
- [ ] **15.13 PNJ de Zelvaris** `exec: luau-implementer` (données : `game-data-author`, second lieu) : les PNJ des 9 zones, même recette et même budget (style Roblox classique), avec des tenues propres à chaque astre fictif.
  - Vérif : comme 15.12, dans le second lieu.
- [ ] **15.14 Optimisation mobile de tout l'univers** `exec: principal` : règles de 14.23 appliquées partout, espace et vol compris ; variantes et textures en double fusionnées.
  - Vérif : en émulation téléphone, tableau des 19 zones et de l'espace, dans les deux lieux : images/s, 99e centile et mémoire client, chacun dans les cibles de `docs/style-graphique.md` ; contrôles automatiques de 14.23 à 0 défaut ; sur PC, baisse d'images/s de 15 % au plus.
- [ ] **15.15 Mémoire de l'univers complet** `exec: principal` : mesurer la mémoire client de chaque lieu entièrement chargé, sur PC et en émulation téléphone, à l'arrivée puis après la visite de toutes les zones. **Si elle dépasse la cible mobile** : écrire une solution dans « Questions ouvertes » (par exemple activer `StreamingEnabled` en gardant les planètes en mode `Persistent` et en appelant `RequestStreamAroundAsync` avant chaque atterrissage ou saut), avec son gain estimé et ses risques, **sans l'appliquer avant la réponse de l'utilisateur** : elle revient sur une décision de CLAUDE.md, section 3. Continuer le reste de la phase en attendant.
  - Vérif : tableau par lieu et par catégorie (textures, maillages, terrain, parts, interface), comparé à la cible et à la mesure de 14.17 ; si la cible est dépassée, la Question est écrite et `StreamingEnabled` vaut toujours `false` dans les deux lieux.
- [ ] **15.16 Non-régression et test sur téléphone** `exec: playtest-verifier` (Demande et revue : `principal`) : revue `luau-reviewer` de la phase, non-régression des phases 0 à 15 dans les deux lieux, puis ajout à « Demandes à l'utilisateur » de « **Tester tout l'univers sur mon téléphone** » : packages à republier, publication en privé des deux lieux, zones à visiter, saut entre systèmes, images/s et mémoire à relever, cibles.
  - Vérif : récapitulatif dans `docs/non-regression-phase-15.md`, 0 FAIL ; empreintes du code identiques dans les deux lieux ; la Demande est écrite.

## Blocages
<!-- Case — problème — tentatives faites. Seulement une case réellement bloquée après 3 tentatives (CLAUDE.md §6, point 8) ; une remarque de revue à traiter plus tard va sous la case concernée. -->

## Demandes à l'utilisateur
<!-- Ce que Claude ne peut pas faire. Une demande faite est déplacée dans docs/roadmap-archive.md. -->
- [ ] **Publier les deux lieux** (File > Publish to Roblox), ensemble et une fois Zelvaris mis à jour et enregistré (voir les règles de la phase 15), l'expérience restant **privée** pendant les essais ; puis redémarrer les serveurs. Un serveur resté sur une ancienne version ne sait pas lire un profil déjà passé en version 2. Nécessaire pour les trois essais suivants.
- [ ] **Essai sur PC, dans le vrai client Roblox** (13.15, 14.25), qualité graphique au maximum, une seule application ouverte :
  1. Textures bien affichées sur la Terre (aucun arbre, mur ou vaisseau gris) : Studio ne peut pas le garantir. Vues à comparer : `docs/comparaison-terre.md`.
  2. Images/s (Maj + F5) et mémoire (F9), à pied au village et au lac, puis en vol en plein écran.
  3. Souris en vol (13.2) : même sens et même sensibilité qu'avant (0,25° par pixel). Le MCP ne sait pas bouger une souris verrouillée.
- [ ] **Essai sur un vrai téléphone** (phases 13 et 14), avec l'application Roblox et le compte créateur : `https://www.roblox.com/games/125713626224529`. L'émulation ne simule ni deux doigts à la fois, ni la puissance d'un téléphone.
  1. Toucher l'invite « Parler » ; marcher au joystick entre les quartiers et sur les pentes ; décoller ; tenir le joystick **et** glisser à droite en même temps ; booster ; se poser ; réparer une panne ; acheter à l'Atelier ; lire la carte et le journal ; faire un saut si le vaisseau le permet.
  2. Vérifier que le voile rouge d'une panne et le fondu d'atterrissage couvrent tout l'écran, encoche comprise, et que les textures s'affichent.
  3. Relever le modèle du téléphone, les images/s (30 au moins) et la mémoire des textures (« /console », 150 Mo au plus), à pied au village, près du lac et en vol.
  4. Dire ce qui gêne : bouton trop petit ou mal placé, sensibilité, texte illisible, ralentissement.
- [ ] **Essai avec une vraie manette** (facultatif) : mêmes essais ; sensibilité du stick droit ; A valide sans faire sauter le personnage ; B ferme les panneaux ; la fenêtre d'achat de Roblox s'ouvre et se ferme ; HUD visible sur un téléviseur.
- [ ] **Questionnaire de classification par âge** sur le Creator Dashboard, avant d'ouvrir le jeu au public.
- [ ] **Sons à l'oreille** (6.3) : voler, booster, atterrir, ouvrir l'atelier, acheter ; dire ce qui est trop fort, trop faible ou désagréable (`Config/Sounds`).
- [ ] **Étiquette de quête** (5.2) : accepter « Poussière de Lune » auprès du PNJ de la Lune et regarder si « Échantillon 1/3 » flotte au-dessus du cristal cyan.

## Questions ouvertes
<!-- Seulement les choix encore à trancher ; ils ne bloquent rien. Les choix déjà appliqués sont dans docs/roadmap-archive.md. -->
- **Pass VIP** : l'avantage est passé de +50 % à +15 % de crédits (11.5), mais le prix est resté à 399 Robux. À revoir avant la publication.
- **Textures en `TextureID`** : provisoire, sans relief ni métal, jusqu'à ce que Roblox produise la version compressée des images. Repasser alors en « pbr » (`tools/earth_textures.luau`).
- **Textes de Zelvaris** : la Boutique y parle encore de destinations du système solaire et des prix du Pionnier, et le rappel d'une quête solaire n'y dit pas qu'elle est dans un autre système. À corriger si cela gêne.
