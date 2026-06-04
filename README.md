# 菌潮

Godot 4.x survivor-like prototype about mutant spores and fungal outbreak pressure, built with a Steam-oriented project structure.

Current prototype:
- Start menu
- Settings panel with English/Chinese language selection
- WASD movement
- ESC pause menu
- Pause menu stats and item sections
- Mutant spore/fungus enemy spawning and chase behavior
- Automatic shooting at the nearest enemy
- Spore XP drops and harvest magnet
- Level-up choices with six starter upgrades
- Victory/defeat result panel with restart and main menu buttons
- Health, level, XP, timer, kill count, victory/defeat state

Enemy direction:
- Mutant spores: fast, fragile pressure units
- Mutant fungi: slower, tougher bodies
- Mycelial elites: future wave anchors with special behaviors

Art/UI direction:
- Interface mood: post-collapse archive terminal, subject file, infection diagnostics
- World mood: extreme fungal occupation, bone-like mycelium, pale mutated tissue
- Player arc: immune by aversion, then gradually weaponized through fungal assimilation
- UI should stay live and data-driven, with image assets used as replaceable texture layers

Project folders:
- `scenes`: playable scenes and entities
- `scripts`: gameplay logic
- `assets`: future art and audio
- `data`: future weapon, enemy, upgrade, and balance tables
- `ui`: future menu and HUD scenes
- `autoload`: future global systems such as save, settings, localization
