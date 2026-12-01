# Battle waves

The battle has 15 waves. Enemy spawn order is shuffled within each wave. The delay is the wait before the first spawn. The interval is the time between spawns. The next wave starts after the current wave finishes spawning and all its enemies are defeated.

| Wave | Basic | Fast | Heavy | Gun | Total | Delay (s) | Interval (s) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 4 | 0 | 0 | 0 | 4 | 2.0 | 0.25 |
| 2 | 5 | 0 | 0 | 0 | 5 | 2.0 | 0.25 |
| 3 | 0 | 5 | 0 | 3 | 8 | 2.0 | 0.25 |
| 4 | 5 | 0 | 2 | 0 | 7 | 2.5 | 0.55 |
| 5 | 4 | 5 | 1 | 0 | 10 | 2.25 | 0.50 |
| 6 | 3 | 3 | 2 | 3 | 11 | 2.25 | 0.45 |
| 7 | 5 | 6 | 2 | 0 | 13 | 2.0 | 0.45 |
| 8 | 4 | 3 | 3 | 3 | 13 | 2.0 | 0.42 |
| 9 | 3 | 7 | 2 | 3 | 15 | 2.0 | 0.40 |
| 10 | 5 | 4 | 4 | 3 | 16 | 2.5 | 0.40 |
| 11 | 4 | 8 | 2 | 4 | 18 | 2.0 | 0.38 |
| 12 | 6 | 4 | 5 | 4 | 19 | 2.0 | 0.35 |
| 13 | 4 | 9 | 4 | 4 | 21 | 2.0 | 0.33 |
| 14 | 5 | 6 | 6 | 5 | 22 | 2.0 | 0.33 |
| 15 | 6 | 9 | 6 | 5 | 26 | 3.0 | 0.30 |

Edit these values in the **Waves** property on `WaveSpawner`. [Battle scene](../Scenes/battle_scene.tscn)
