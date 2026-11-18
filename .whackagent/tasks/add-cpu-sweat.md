---
title: Add CPU sweat
summary: le personnage transpire quand le Mac force
size: medium
type: feature
sprint:
blocked_by: [add-settings-window]
status: todo
wiki: [[character]]
note: « Sueur CPU : tant que le CPU ≥ 90 %, le perso transpire, se calme quand ça redescend ; s'ajoute à l'humeur des agents ; en encoche comme Coucou ; désactivable. »
created: 2026-11-17
---

## Context / Decisions

- Idée reprise de Coucou (vue par l'utilisateur, absente de sa doc) : le personnage transpire quand le processeur est à fond.
- Tant que la charge du processeur (tous cœurs) est ≥ 90 % → le personnage transpire ; il se calme dès qu'elle redescend sous 90 %. Aucune permission macOS.
- Look : sourcils inquiets + gouttes qui jaillissent et éclaboussent sur les côtés de la tête, comme Mochi (Coucou). Pas de gouttes figées sur le front.
- S'ajoute à l'humeur des agents : l'humeur garde ses yeux et sa bulle ; les gouttes s'ajoutent par-dessus. Sourcils inquiets seulement quand l'humeur n'a pas déjà ses sourcils (repos, travaille).
- 7 personnages, à leur échelle, accessoire compris ; reste dans le panneau du personnage.
- Mode Encoche : une petite goutte sur la tête de la pastille, même règle.
- Réglage « Transpire quand le Mac force » dans l'onglet Effets (grisé depuis `add-settings-window`, branché ici). Activé par défaut. Décoché → plus de mesure, plus de sueur.

## Acceptance criteria

- [ ] Processeur ≥ 90 % (ex. build) → gouttes qui éclaboussent sur les côtés + sourcils inquiets.
- [ ] Charge qui redescend sous 90 % → le personnage se calme.
- [ ] Agent qui a fini pendant la sueur → yeux heureux et bulle « Fini », gouttes en plus.
- [ ] Bien placé sur les 7 personnages, avec et sans accessoire.
- [ ] Mode Encoche → une goutte sur la tête de la pastille.
- [ ] Effets → décocher « Transpire quand le Mac force » → plus jamais de sueur ; gardé après relance.

## Implementation

## Review

## Verification

## Feedback
