---
title: Add notch mode
summary: un Toctoc discret autour de l'encoche
size: large
type: feature
sprint:
blocked_by: [add-settings-window]
status: todo
wiki: [[overlay]], [[sessions]]
note: « Mode encoche : choix Personnage / Encoche dans les paramètres ; pastille autour de l'encoche (tête du perso, bulles au survol), barre en haut au centre sur écran sans encoche, comme Coucou. »
created: 2026-11-17
---

## Context / Decisions

- Retour utilisateur : le personnage est trop distrayant pour certains ; besoin d'un mode moins déconcentrant.
- Réglage « Affichage : Personnage · Encoche » dans l'onglet Apparence des Réglages (grisé depuis `add-settings-window`, branché ici). Gardé après relance. Par défaut : Personnage.
- Mode Encoche : le personnage et son panneau disparaissent, remplacés par une pastille noire collée en haut de l'écran.
  - Écran avec encoche → la pastille entoure l'encoche ; écran sans encoche → petite barre en haut au centre.
  - Écran = celui où Toctoc est posé (position sauvegardée). Glisser la pastille vers un autre écran → elle s'y colle en haut ; gardé après relance.
- À gauche de l'encoche : la tête du personnage choisi, toujours visible (même au repos), avec son humeur.
- À droite : un point de couleur pour la session la plus urgente — orange = t'attend, rouge = oups, vert = fini. Rien au repos ni quand ça travaille.
- Urgence : On t'attend > Oups > Fini ; à égalité, la plus récente.
- Aucune bulle ne descend toute seule. Survol de la pastille → une seule bulle, la plus urgente, sous l'encoche, tant que la souris est dessus.
- Clic : comme en mode Personnage. Sur la pastille → bulles effacées, Claude s'ouvre ; sur la bulle → sa conversation.
- Mêmes règles de vie des bulles qu'aujourd'hui (Fini jusqu'au clic, On t'attend jusqu'à la réponse, Oups 10 s).
- Repasser en mode Personnage → le personnage revient à sa place sauvegardée.

## Acceptance criteria

- [ ] Réglages → Affichage « Encoche » : le personnage disparaît, la pastille apparaît autour de l'encoche (ou en haut au centre sans encoche).
- [ ] Au repos, seule la tête est visible à gauche, sans point.
- [ ] Un agent travaille → la tête bouge, pas de point.
- [ ] Un agent a fini → point vert ; t'attend → orange ; oups → rouge ; plusieurs → couleur la plus urgente.
- [ ] Survol → une bulle, la plus urgente ; souris partie → elle remonte.
- [ ] Clic sur la bulle → sa conversation s'ouvre ; clic sur la pastille → Claude s'ouvre, bulles effacées.
- [ ] Glisser la pastille vers l'autre écran → elle s'y colle ; relance → même écran, même mode.
- [ ] Retour en « Personnage » → le personnage revient où il était.

## Implementation

## Review

## Verification

## Feedback
