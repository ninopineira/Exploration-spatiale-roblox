---
name: verify-case
description: Protocole de vérification d'une case de ROADMAP.md par playtest dans Roblox Studio via le MCP (CLAUDE.md, section 6, points 4 et 5) — lancement du playtest, entrées simulées, état forcé par DevBridge, console filtrée sur nos préfixes [NomDuModule], capture, arrêt, puis bloc de preuve standard PASS/FAIL. À utiliser chaque fois qu'il faut prouver qu'une case marche : après toute modification du place, avant de cocher une case, pour une re-vérification ou une non-régression, même si on ne parle que de « tester » ou « vérifier » la case.
---

# verify-case

Une case n'est cochée que sur une **preuve** observée pendant un playtest. Ce protocole produit cette preuve de façon reproductible, pour que l'agent principal, un sous-agent ou une non-régression obtiennent le même genre de résultat.

Entrée : le numéro de case `X.Y`. Lis sa ligne **Vérif** dans `ROADMAP.md` : c'est le critère exact, ni plus ni moins.

## 1. Préparer
1. `list_roblox_studios` → `studio_id` (à redemander si le place a été fermé ou rouvert). Deux lieux depuis la phase 10 : choisis la fenêtre d'après son `placeId`.
2. `get_studio_state`. Si un playtest tourne déjà, arrête-le avec `start_stop_play` : un état laissé par un test précédent fausse la preuve. (Règle Studio partagé : n'arrête un playtest que si c'est toi qui pilotes Studio en ce moment.)
3. Prépare la liste de ce que tu vas mesurer (valeurs avant/après, ce qu'une capture doit montrer). Une Vérif qui parle de « changer », « baisser » ou « avancer » demande une mesure **avant** et une mesure **après**.

## 2. Lancer et attendre que le jeu soit prêt
1. `start_stop_play` pour démarrer.
2. `get_studio_state` jusqu'à voir les datamodels Server et Client.
3. `execute_luau` (`Server`) : attends qu'un joueur et son personnage existent, puis écris un repère dans la console :
   ```lua
   local Players = game:GetService("Players")
   local p = Players:GetPlayers()[1] or Players.PlayerAdded:Wait()
   local char = p.Character or p.CharacterAdded:Wait()
   print("[VerifyCase] start X.Y")
   return p.Name
   ```
   Seules les lignes de console **après** ce repère comptent.

## 3. Mettre en place l'état voulu
- Pour forcer un état, passe par le pont de dev, en `Server` :
  ```lua
  local bridge = game:GetService("ServerStorage"):WaitForChild("DevBridge", 5)
  return bridge:Invoke("setFuel", "<NomJoueur>", 0)
  ```
  Pas de `require` direct d'un module du jeu : `execute_luau` peut obtenir une autre copie du module que celle du jeu (voir CLAUDE.md, section 5, résultat du test de 0.4). Avant la case 0.4, DevBridge n'existe pas : contente-toi de lire des valeurs.
- **N'utilise jamais `execute_luau` en `Edit` pendant une vérification** : ce qui est fait en Edit reste dans le place.

## 4. Agir comme un joueur
- `user_keyboard_input` (F, E, ZQSD, Shift, Espace, M…, d'après `Config/Controls`), `user_mouse_input`, `character_navigation`.
- Laisse au jeu le temps de réagir (une seconde de vol suffit souvent pour mesurer un déplacement).
- Mesure les valeurs avec `execute_luau` (`Server` pour l'état faisant autorité, `Client` pour l'UI et ce que voit le joueur) et `inspect_instance`.

## 5. Preuve visuelle (si la Vérif est visuelle)
- `screen_capture`, en réglant la position de caméra si besoin. Décris précisément ce qu'on voit.
- Si l'image est uniforme (noire ou magenta), note-le dans « Blocages » de `ROADMAP.md` (ou dans ton rapport si tu es un sous-agent sans droit d'écriture) et apporte une autre preuve : valeurs lues par `execute_luau` ou `inspect_instance`.

## 6. Lire la console
`get_console_output`, puis garde ce qui suit le repère `[VerifyCase] start X.Y` :
- toutes les lignes avec un préfixe de nos modules `[NomDuModule]` ;
- **toutes les erreurs**, quelle que soit leur origine.

Règle : **zéro erreur** et **zéro warning venant de nos scripts**. Une erreur qui vient clairement d'un plugin ou de Studio lui-même ne fait pas échouer la case, mais cite-la dans la preuve.

## 7. Arrêter
`start_stop_play` pour arrêter, puis `get_studio_state` pour confirmer le retour en mode Edit. Ne laisse jamais un playtest tourner : le prochain agent ne pourrait plus éditer.

## 8. Bloc de preuve
Termine **toujours** par ce bloc, PASS ou FAIL :
```
### Preuve — case X.Y — PASS | FAIL
Vérif : <texte de la Vérif dans ROADMAP.md>
Console (après le repère) :
  <lignes [NomDuModule] utiles et toute erreur, ou « 0 erreur, 0 warning de nos scripts »>
Valeurs mesurées :
  - <grandeur> : <avant> → <après> (attendu : <critère>)
Capture : <ce qu'on voit, ou « non visuel », ou « image uniforme, voir valeurs »>
Remarques : <écart, erreur tierce, doute, ou « aucune »>
```
PASS seulement si **chaque** élément de la Vérif est démontré par une ligne de ce bloc. Si un point n'a pas pu être testé, c'est un FAIL, avec la raison.
