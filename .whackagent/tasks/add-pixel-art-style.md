---
title: Add character styles
summary: choisir le dessin du personnage
size: large
type: feature
sprint:
blocked_by: [add-settings-window]
status: todo
wiki: [[character]]
note: « Style graphique au choix : « Doux » (vectoriel actuel soigné : volume, ombres, contours, expressions) ou « Pixel » (comme Hopet, sprites image par image) pour les 7 personnages. »
created: 2026-11-17
---

## Context / Decisions

- Retour utilisateur : le graphisme fait beaucoup du charme de Hopet (pixel art).
- Travail commencé par une autre session (4 styles : Original, Pixel art, Cartoon, 3D + fenêtre « Comparer les styles »), non commité, déplacé le 17/11 dans le worktree `../Clippy-styles`, branche `feature/character-styles`.

- On garde les 4 styles déjà faits : Original, Pixel art, Cartoon, 3D, et la fenêtre « Comparer les styles ».
- Réglage « Style » dans l'onglet Apparence des Réglages (grisé depuis `add-settings-window`, branché ici) au lieu du sous-menu « Style graphique » du menu porte. Par défaut : Original. Gardé après relance.
- À reprendre depuis le worktree : rebaser sur `main` une fois `add-settings-window` livré, puis passer la revue.

## Acceptance criteria

- [ ] Réglages → Style : Original, Pixel art, Cartoon, 3D ; le choix s'applique tout de suite au personnage.
- [ ] Les 7 personnages et leurs accessoires s'affichent dans chaque style, humeurs et animations comprises.
- [ ] « Comparer les styles » ouvre la fenêtre de comparaison.
- [ ] Plus de sous-menu « Style graphique » dans le menu porte.
- [ ] Relance → même style.

## Implementation

## Review

## Verification

## Feedback
