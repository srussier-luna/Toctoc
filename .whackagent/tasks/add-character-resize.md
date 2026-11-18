---
title: Add character resize
summary: réduire ou agrandir le personnage
size: medium
type: feature
sprint:
blocked_by: [add-settings-window]
status: todo
wiki: [[overlay]], [[character]]
note: « Redimensionner le personnage : taille Petit/Moyen/Grand dans les paramètres + ⌥ + molette sur le perso, sans passer en encoche. »
created: 2026-11-17
---

## Context / Decisions

- Retour utilisateur : pouvoir réduire le personnage sans passer en mode Encoche.
- Réglage « Taille : Petit · Moyen · Grand » dans l'onglet Apparence des Réglages (grisé depuis `add-settings-window`, branché ici) = 60 % · 100 % · 150 %. Moyen = taille actuelle (panneau 64×136).
- ⌥ + molette sur le personnage : taille libre entre 60 % et 150 %. Hors des 3 paliers, les Réglages affichent « Personnalisée ».
- Taille gardée après relance. Le personnage reste entièrement à l'écran (même règle que le glisser), accessoire et animations compris.
- Les bulles gardent leur taille ; seul le personnage change. Le mode Encoche n'est pas touché.

## Acceptance criteria

- [ ] Réglages → Taille « Petit » : le personnage passe à 60 % tout de suite ; « Grand » : 150 %.
- [ ] ⌥ + molette sur le personnage : il grandit ou rétrécit, sans dépasser 60 % ni 150 % ; les Réglages montrent « Personnalisée ».
- [ ] L'accessoire et les animations suivent la taille, sans être coupés.
- [ ] Les bulles gardent leur taille et restent collées au personnage.
- [ ] Près d'un bord, agrandir garde le personnage entier à l'écran.
- [ ] Relance → même taille.

## Implementation

## Review

## Verification

## Feedback
