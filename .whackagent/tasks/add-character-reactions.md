---
title: Add character reactions
summary: un personnage vivant quand on le touche
size: large
type: feature
sprint:
blocked_by: [add-settings-window]
status: todo
wiki: [[character]]
note: « Réactions du personnage, chacune désactivable : yeux qui suivent la souris + survol (cligne, yeux grossissent), agacé si on clique / étourdi après 3 clics rapides, bonjour au lancement, petite danse à l'appui long, transitions douces entre humeurs. Pas de sons. »
created: 2026-11-17
---

## Context / Decisions

- Retour utilisateur : pas d'effet « delight ». Repris de Coucou (Mochi) et Hopet, sans rien d'imposé : chaque réaction répond à un geste de l'utilisateur ou reste discrète. Pas de sons.
- 5 réactions, chacune une case dans l'onglet Effets (grisées depuis `add-settings-window`, branchées ici), toutes cochées par défaut, gardées après relance :
  - **Suit la souris des yeux** : souris à moins de ~300 pt → les yeux la suivent ; survol du personnage → il cligne et ses yeux grossissent. Au-delà, il regarde devant lui.
  - **Réagit quand on l'embête** : 1 clic = inchangé (bulles effacées, Claude s'ouvre). 3 clics rapides → il s'écrase, prend un air agacé puis étourdi ~2 s ; Claude ne s'ouvre qu'une fois.
  - **Dit bonjour au lancement** : geste de coucou (patte, aile, feuille…) ~1,5 s à l'ouverture de Toctoc, sans bulle.
  - **Danse à l'appui long** : clic maintenu ~0,5 s → une danse propre à chaque personnage (~2 s), arrêtée si on relâche. Ne déclenche ni le clic ni le glisser.
  - **Transitions douces entre humeurs** : fondu au lieu d'un changement sec (comme Hopet).
- 7 personnages, accessoire compris, dans leur panneau. Mode Encoche : non concerné, sauf les transitions douces.

## Acceptance criteria

- [ ] Souris proche → les yeux la suivent ; loin → regard droit devant.
- [ ] Survol du personnage → clignement + yeux qui grossissent.
- [ ] 1 clic → comme aujourd'hui ; 3 clics rapides → écrasé, agacé puis étourdi, Claude ouvert une seule fois.
- [ ] Lancement de Toctoc → geste de coucou, sans bulle.
- [ ] Appui long → danse du personnage ; relâcher l'arrête ; un glisser déplace toujours le personnage.
- [ ] Changement d'humeur → fondu.
- [ ] Chaque case décochée dans Effets coupe sa réaction ; gardé après relance.

## Implementation

## Review

## Verification

## Feedback
