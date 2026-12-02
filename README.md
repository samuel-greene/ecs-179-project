# ECS179 Prototype

A 2D tower-defense prototype built in Godot.

## Run

Import [project.godot](project.godot) in Godot 4.7 and press **F5** to open the title screen. Click to skip the intro, then select **Play** to open the shop.

## Play

1. Buy friendlies or upgrades, then select **Begin Game**.
2. Left-click to place your friendlies. They wander between fights and attack visible enemies automatically.
3. Hover over aliens to damage them and over landed coins to collect them. Unlocked abilities trigger automatically at the cursor.
4. Clear the waves while protecting the core. If the core is destroyed, you return to the shop.

## Development and docs

- Open the battle scene and press **F6** to test it directly. Edit **Waves** on `WaveSpawner` in the Inspector. [Battle scene](Scenes/battle_scene.tscn)
- [All 15 waves and their timing](docs/waves.md)
- [Wave spawner script](Scripts/Core/Spawner.gd)
