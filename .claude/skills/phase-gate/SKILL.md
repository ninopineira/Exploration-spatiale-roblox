---
name: phase-gate
description: Contrôle de fin de phase de ROADMAP.md (CLAUDE.md, section 6, point 7) — revue du code par luau-reviewer, corrections, non-régression de toutes les cases cochées par playtest-verifier, réparations, save_place « Phase N validée », archivage de la phase, puis affichage des Blocages, des Demandes à l'utilisateur et des Questions ouvertes. À utiliser dès que la dernière case d'une phase est clôturée, avant d'attaquer la phase suivante, ou quand on demande un bilan ou une non-régression de phase.
---

# phase-gate

Une phase n'est finie que si son code est relu et si **toutes** les cases déjà cochées (pas seulement celles de la phase) passent encore leur Vérif. Une phase plus tard casse souvent une phase plus ancienne : c'est ici qu'on l'attrape.

Entrée : le numéro de phase `N`.

## 1. Rassembler
Les cases de la phase N dans `ROADMAP.md` ; la liste des cases des phases précédentes avec `grep -oE '^- \[x\] \*\*[0-9]+\.[0-9]+[^*]*' docs/roadmap-archive.md` ; les scripts et instances touchés pendant la phase N, dans les lignes `N.` de `docs/journal.md` (Grep, sans lire le fichier en entier).

## 2. Revue de code
Lance l'agent `luau-reviewer` avec la phase, la liste des scripts touchés et l'architecture attendue (CLAUDE.md, section 4). Il est en lecture seule : il peut tourner pendant que tu prépares la suite, mais n'édite rien dans Studio tant que tu n'as pas son rapport, sinon il relirait du code qui change.

## 3. Corriger
- **Bloquant** : corrige tout, puis refais la Vérif des cases touchées avec `verify-case`.
- **À corriger** : corrige ce qui est rapide et sans risque. Le reste va sous la case concernée de ROADMAP.md, en sous-ligne « À faire aussi : … » qui fait partie de sa Vérif, avec le chemin du script et la correction proposée (jamais dans « Blocages »).
- **Mineur** : corrige s'il n'y a presque rien à faire, sinon ignore.
Si une correction change du code, relance `luau-reviewer` sur les scripts modifiés seulement.

## 4. Non-régression
1. Avant de lancer l'agent, laisse Studio en mode Edit, playtest arrêté.
2. Lance l'agent `playtest-verifier` **au premier plan** avec la liste de toutes les cases cochées. **Tu ne touches pas Studio pendant qu'il travaille** (règle Studio partagé, CLAUDE.md, section 5) : deux playtests en parallèle se marchent dessus.
3. Relis son tableau. Une ligne PASS sans preuve concrète vaut un FAIL.
4. Pour chaque FAIL : répare, refais la Vérif toi-même avec `verify-case`, et note la régression dans `docs/journal.md` (« régression X.Y corrigée — … »). Après 3 tentatives sans succès, inscris-la dans « Blocages ».

## 5. Valider et archiver la phase
1. `get_studio_state` (mode Edit), puis `save_place` avec la note exacte `Phase N validée`, dans chaque lieu modifié.
2. Archive : déplace la section de la phase N de `ROADMAP.md` vers `docs/roadmap-archive.md`, juste avant « ## Demandes faites », par script et sans changer le texte. Ajoute la phase à la ligne « Phases terminées » de `ROADMAP.md`. Déplace aussi les Demandes faites et les Questions tranchées à la fin de leur section dans l'archive.
3. Commit, après `git status` :
   ```
   git add ROADMAP.md docs/journal.md docs/roadmap-archive.md <autres fichiers touchés>
   git commit -m "Phase N validée"
   ```
   Termine le message par les lignes d'attribution que l'environnement demande, s'il y en a. Pas de `git push`.

## 6. Afficher l'état
Relis `ROADMAP.md` et affiche, telles quelles, les sections `## Blocages`, `## Demandes à l'utilisateur` et `## Questions ouvertes`, précédées d'une ligne : `Phase N validée — revue : <n> bloquants corrigés — non-régression : <p> PASS / <f> FAIL réparés`.

Puis, selon CLAUDE.md, section 6, point 10, enchaîne sur la première case de la phase suivante, sauf si plus rien ne peut avancer sans l'utilisateur.
