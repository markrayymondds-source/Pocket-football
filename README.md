# Pocket Football — Godot 4 Project

Complete FC Mobile-style soccer game built entirely in GDScript (procedural meshes, no external art assets required).

## How to run

1. Open **Godot 4.3+**
2. **Import** this folder (select `project.godot`)
3. Press **F5**

Main scene is the **Main Menu**. From there you can start a match, manage squad, open the store, or play the Champions Cup.

To jump straight into a match for testing, change `run/main_scene` in Project Settings to `res://scenes/MainMatch.tscn`.

## Project layout

```
project.godot
scenes/
  MainMenu.tscn      — title / team select
  MainMatch.tscn     — the match itself
  Stadium.tscn
  Player.tscn
  Ball.tscn
scripts/
  GameData.gd        — Autoload singleton (teams, roster, save, coins)
  MainMenu.gd
  SquadMenu.gd
  StoreMenu.gd
  TournamentMenu.gd
  MatchManager.gd
  AIManager.gd
  PlayerController.gd
  Goalkeeper.gd
  BallPhysics.gd
  Stadium.gd
  CameraRig.gd
  TouchControls.gd
  RadarUI.gd
  AudioManager.gd
  CharacterAnimator.gd
  Humanoid.gd
  PenaltyShootout.gd
resources/
  PlayerStats.gd     — class_name resource
docs/from_pdf/       — raw code blocks extracted from the original setup PDF
```

## Controls

**Touch / mouse (emulated touch):**
- Left half of screen: virtual joystick
- Right side buttons: Pass / Through / Shoot / Sprint (attack) or Press / Sprint / Slide / Tackle (defence)
- Hold Pass/Through/Shoot to charge power

**Keyboard (user-controlled player):**
- WASD move, Shift sprint
- J pass, hold K shoot, L finesse

## Notes from the original PDF steps

The code was developed in 7 progressive steps:

1. Pitch, Ball, Player core
2. Touch controls, Camera, AI, Match management
3. Audio, Radar, set-piece polish
4. Main menu, Squad management, Character animator
5. Coins, Transfer store / packs, Knockout tournament, Penalties
6. Stadium atmosphere, nameplates, goal replay camera
7. Lighting, grass, Humanoid physicality / injuries

Core match scripts are the complete Step 1–2 versions. Later systems (menus, store, tournament, humanoid, advanced goalkeeper, etc.) are included from Steps 3–7. Some progressive “edits” described in the PDF (extra signals, injury rolls, instant replay wiring) may need minor stitching when you enable the more advanced features — see `docs/from_pdf/` for every original code block.

Godot was not available when the original scripts were written, so expect possible small runtime adjustments (missing signals, null checks, etc.). Paste any errors and they can be fixed quickly.

## Features present

- Procedural 105×68 m pitch + goals
- 11v11 with formation AI, pressing, support runs
- Touch UI with charge bars
- Broadcast-style camera
- Goalkeepers with dive logic
- Main menu, squad cards, store packs, 8-team cup
- Penalty shootout mode
- Save system (coins + roster)
- Optional Humanoid / CharacterAnimator visual systems
