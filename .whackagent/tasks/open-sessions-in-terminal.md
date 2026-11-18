---
title: Open sessions in terminal
summary: rouvrir la session là où elle tourne
size: medium
type: feature
sprint:
blocked_by: [add-settings-window]
status: todo
wiki: [[events]], [[sessions]]
note: « Ouvrir la session dans son terminal : le hook retient TERM_PROGRAM + tty ; clic → bon terminal/onglet ; origine inconnue → préférence « Ouvrir dans : Claude app / Terminal » (Terminal = dernier utilisé, sinon Terminal.app). »
created: 2026-11-17
---

## Context / Decisions

- Retour utilisateur : pouvoir ouvrir le terminal et pas seulement l'app Claude.
- Le hook envoie l'app d'où vient la session (variables d'environnement du terminal, ex. `TERM_PROGRAM`), gardée par session.
- Clic sur une bulle (ou la pastille d'encoche), dans cet ordre :
  1. session de l'app Claude (fichier `local_<id>.json` trouvé, comme aujourd'hui) → sa conversation dans Claude ;
  2. session d'un terminal connu (Terminal, iTerm, Ghostty…) → ce terminal passe au premier plan, sur l'onglet où il était ;
  3. session du terminal intégré de VS Code ou Cursor → l'éditeur passe au premier plan ;
  4. origine inconnue → préférence « Ouvrir les sessions dans ».
- Pas de pilotage d'onglet (pas d'AppleScript, pas de demande de permission macOS).
- Préférence « Ouvrir les sessions dans : Claude · Terminal » dans l'onglet Comportement des Réglages (grisé depuis `add-settings-window`, branché ici). Par défaut : Claude. « Terminal » = dernier terminal vu, sinon Terminal.app.
- Clic sur le personnage : inchangé (ouvre Claude).

## Acceptance criteria

- [ ] Session lancée dans Terminal → clic sur sa bulle → Terminal passe au premier plan.
- [ ] Idem iTerm et Ghostty, si installés.
- [ ] Session lancée dans le terminal de VS Code → clic → VS Code au premier plan.
- [ ] Session de l'app Claude → clic → sa conversation s'ouvre, comme aujourd'hui.
- [ ] Origine inconnue + préférence Claude → Claude s'ouvre ; préférence Terminal → le dernier terminal vu (sinon Terminal.app).
- [ ] Aucune demande de permission macOS.

## Implementation

## Review

## Verification

## Feedback
