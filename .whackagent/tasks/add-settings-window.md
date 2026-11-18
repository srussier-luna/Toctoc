---
title: Add settings window
summary: régler Toctoc sans menu surchargé
size: large
type: feature
sprint:
blocked_by: []
status: done
wiki: [[character]], [[architecture]]
note: « Fenêtre de paramètres : le menu porte devient trop grand ; réglages déplacés dans une fenêtre (personnage, accessoire, affichage, taille, ouvrir dans, effets activables un par un). »
created: 2026-11-17
---

## Context / Decisions

- Retour utilisateur : le menu porte devient trop grand, les futurs réglages (encoche, taille, terminal, effets, style) n'y tiennent plus.
- Menu porte après la tâche : « Personnage » (choix rapide, inchangé), « Réglages… » (⌘,), « Quitter Toctoc ». Le sous-menu « Accessoire » quitte le menu.
- Fenêtre « Réglages » macOS classique, en onglets. Toctoc n'a pas d'icône dans le Dock : la fenêtre doit passer devant à l'ouverture.
  - **Apparence** : Personnage (liste déroulante), Accessoire (liste déroulante, cuillère seulement pour Noisette, comme aujourd'hui), Style, Taille (Petit · Moyen · Grand), Affichage (Personnage · Encoche).
  - **Comportement** : Ouvrir les sessions dans (Claude · Terminal).
  - **Effets** (cases à cocher) : Transpire quand le Mac force · Suit la souris des yeux · Réagit quand on l'embête · Dit bonjour au lancement · Danse à l'appui long · Transitions douces entre humeurs.
- Personnage et Accessoire marchent dès cette tâche, mêmes stores (`CharacterStore`) que le menu : changer dans l'un se voit dans l'autre et sur le personnage.
- Tous les autres réglages sont affichés grisés, avec la mention « Bientôt » à droite. Chaque tâche suivante branche le sien (`add-notch-mode`, `add-character-resize`, `open-sessions-in-terminal`, `add-cpu-sweat`, `add-character-reactions`, `add-pixel-art-style`).
- Listes déroulantes, pas de vignettes.
- Emplacement : `Clippy/UI/Views/Settings/` (vue + un composant par onglet), scène SwiftUI dans `ClippyApp`.

## Acceptance criteria

- [ ] Le menu porte montre Personnage, « Réglages… » et « Quitter Toctoc » ; plus de sous-menu Accessoire.
- [ ] « Réglages… » ou ⌘, ouvre la fenêtre, au premier plan, avec 3 onglets : Apparence, Comportement, Effets.
- [ ] Changer le personnage ou l'accessoire dans la fenêtre → le personnage change tout de suite et le menu porte suit.
- [ ] La cuillère n'est proposée que si Noisette est le personnage.
- [ ] Style, Taille, Affichage, Ouvrir les sessions dans et les 6 effets sont grisés, avec « Bientôt ».
- [ ] Relance → les choix de personnage et d'accessoire sont gardés.

## Implementation

- Fenêtre : scène `Settings` dans `ClippyApp` → `SettingsView` (TabView 3 onglets, largeur 480) ; `Components/` : `AppearanceSettingsView`, `BehaviorSettingsView`, `EffectsSettingsView`, `UpcomingSetting` (ligne grisée + « Bientôt »), `UpcomingPicker`.
- Menu porte : `CharacterPicker` (partagé menu + fenêtre), `SettingsButton` (« Réglages… », ⌘,), `QuitButton`. `AccessoryMenu` supprimé.
- Premier plan : `SettingsWindowPresenter` (`Core/Settings`) passe Toctoc en app normale (icône Dock) et l'active pendant le clic, ouvre les Réglages ; macOS bascule sur le bureau de la fenêtre, et à l'arrivée (`activeSpaceDidChangeNotification`, 1,5 s max) la fenêtre est remise devant. Fermeture de cette fenêtre seulement (`NSWindow.isSettings`, identifiant `com_apple_SwiftUI_Settings_window`) → plus d'icône Dock (`AppDelegate`).
- Build vert, 73 tests verts, SwiftLint 0 violation.

## Review

Round `validation` — 4 lenses ✓, clean après autofix. 🟡 bascule Dock répartie entre une vue et `AppDelegate` → `SettingsWindowPresenter` · 🟡 fenêtre introuvable sans trace → log d'erreur · 🟡 listes en dur dans les vues → `Constants` · 🟡 ×4 docs (wiki, glossaire, README) citant `AccessoryMenu` → mis à jour. Code déplacé depuis ton test : ouverture/fermeture des Réglages à retester.

Round `validation` 2 (après feedback 1-4, delta `SettingsWindowPresenter`) — 4 lenses ✓. 🟡 elegance : attente du changement de bureau en `Task` + `sleep` + `cancel()` au lieu d'une course `withTaskGroup` → acceptée par l'utilisateur (code testé et validé à la main, pas de bug).

## Verification

- Agent, avant le correctif plein écran : menu porte ✅ (Personnage, Réglages… ⌘,, Quitter ; plus d'Accessoire), fenêtre devant avec 3 onglets ✅, réglages grisés + « Bientôt » ✅.
- Correctif Dock + plein écran : non vérifié à l'écran (Claude en plein écran) → test à la main.
- Non vérifié : synchro perso/accessoire fenêtre ↔ menu, cuillère, relance.

## Feedback

- Round 1 (17/11) — « quand je clique sur Réglages depuis un autre bureau, la vue Réglages s'ouvre bien sur le bon bureau mais passe derrière une application ». Triage : défaut (premier plan), critères inchangés. Fix implémenteur dans `SettingsWindowPresenter` : `orderFrontRegardless()` + fenêtre remise devant (clé) à la prochaine activation de Toctoc si macOS l'active en retard. Build vert, 73 tests, lint 0. Revue : différée (`/wa-validate`). Vérif : à la main, pas lancée par l'agent. Installé dans /Applications.
- Round 2 (17/11) — « test ko toujours le même problème ». Triage : défaut. Logs : fenêtre trouvée, Toctoc jamais actif. Fix : `activate()` remis dans le clic (avant `open()`), la tâche différée ne fait plus que bureau actif + devant. Build vert, 73 tests, lint 0. Revue différée. Vérif à la main. Installé.
- Round 3 (17/11) — « ok quand on est sur le bureau principal ; pas ok quand on change de bureau pour arriver sur le principal et Finder repasse par-dessus ». Triage : défaut. Logs WindowServer : Toctoc devant puis, 0,5 s après, changement de bureau → Finder devant (la fenêtre Réglages cachée reste rattachée au bureau principal). Fix : `.moveToActiveSpace` posé avant `activate()` si la fenêtre existe déjà. Reste : 1re ouverture après lancement non couverte. Build vert, 73 tests, lint 0. Revue différée. Vérif à la main. Installé.
- Round 4 (17/11) — « le changement de vue ne se fait plus, remets comme avant » (les autres bureaux sont des apps plein écran). Triage : ajustement. Fix : plus de `.moveToActiveSpace` (macOS rebascule sur le bureau de la fenêtre) ; à l'arrivée sur ce bureau (`activeSpaceDidChangeNotification`, 1,5 s max) → réactivation + fenêtre devant. Build vert, 73 tests, lint 0. Revue différée. Vérif à la main. Installé.
