---
name: close-case
description: Clôture d'une case de ROADMAP.md après une vérification réussie (CLAUDE.md, section 6, point 6) — cocher la case, ajouter une ligne datée à docs/journal.md, save_place avec la note « Case X.Y validée », commit git. À utiliser dès qu'une case vient de passer sa Vérif (bloc de preuve PASS de verify-case), avant de passer à la case suivante.
---

# close-case

La clôture fige un état connu et bon : le place sauvegardé et l'historique git doivent toujours correspondre à des cases vérifiées. Fais-la tout de suite après une Vérif réussie, jamais en lot à la fin d'une phase.

Entrée : le numéro de case `X.Y`.

## 1. Contrôler la preuve
Il faut, dans la conversation, un bloc `### Preuve — case X.Y — PASS` issu de `verify-case`, et il doit couvrir **chaque** point de la Vérif.
- Si la preuve vient d'un sous-agent, relis-la point par point. Si un point n'est pas démontré, refais la Vérif toi-même avec `verify-case`. **Une case ne se coche jamais sur la seule parole d'un sous-agent.**
- Pas de preuve PASS : pas de clôture. Reprends la case.

## 2. Mettre à jour ROADMAP.md et le journal
1. Dans `ROADMAP.md`, coche la case : `- [ ] **X.Y` devient `- [x] **X.Y`. Ne touche à rien d'autre sur la ligne.
2. Ajoute une ligne à la fin de `docs/journal.md` (par exemple avec `cat >>`, sans relire le fichier) :
   ```
   - AAAA-MM-JJ — X.Y — <ce qui a été fait, en une phrase> — <scripts et instances touchés>
   ```
   Prends la date du jour sur la machine (`date +%F`) : ne la devine pas.
3. Si la case avait une entrée dans « Blocages », ajoute à cette entrée « — résolu le AAAA-MM-JJ ».
4. Si la case a produit un résultat à reporter dans `CLAUDE.md` (par exemple le résultat du test d'`execute_luau` en 0.4), mets-le à jour maintenant.

## 3. Sauvegarder le place
1. `get_studio_state` : il faut être en mode Edit, playtest arrêté. Sinon, arrête le playtest d'abord.
2. `save_place` avec la note exacte `Case X.Y validée`, dans **chaque lieu modifié** par la case (deux lieux depuis la phase 10 : vérifie le `placeId` de chaque `studio_id`). Si la case a modifié une des 4 racines partagées, elles ne l'ont été que dans le lieu solaire.
3. Si `save_place` échoue (par exemple, le place n'a jamais été sauvegardé à la main), dis-le et ajoute la demande correspondante dans « Demandes à l'utilisateur » s'il n'y en a pas déjà une. Continue quand même avec le commit.

Ne publie jamais : la publication est faite par l'utilisateur.

## 4. Commit git
Le code du jeu vit dans le place ; git suit les `.md`, `docs/`, `tools/`, `assets/` et `.claude/`. Regarde `git status`, puis ajoute tout ce que la case a touché, et rien d'autre :
```
git add ROADMAP.md docs/journal.md <autres fichiers touchés par la case>
git commit -m "Case X.Y validée : <titre de la case>"
```
Termine le message par les lignes d'attribution que l'environnement demande, s'il y en a. Pas de `git push`.

## 5. Enchaîner
Selon CLAUDE.md, section 6, point 10 : pas de résumé qui annonce la suite, pas d'attente. Si c'était la dernière case de la phase, lance le skill `phase-gate` ; sinon, passe directement à la case suivante, dans le même message que ton prochain appel d'outil.
