# Art generators

Python scripts that draw the pixel art in `Sprites/`. Each takes an output folder and writes its PNGs there. Needs [Pillow](https://pypi.org/project/Pillow/).

```sh
python3 tools/art/space.py Sprites
```

| Script | Writes |
|---|---|
| `draw.py` | `bomb.png`, `knockback.png` |
| `lawn.py` | `lawn.png` |
| `roads.py` | `roads.png`, `lot.png` |
| `space.py` | `space.png`, `space_twinkle.png`, `ufo.png` |
| `logo.py` | `title_logo.png`, `shop_logo.png` |
| `buttons.py` | `button_green.png`, `button_silver.png` |
| `ui_art.py` | `panel.png`, `shop_bg.png` |
| `wizard.py` | `Wizard.png`, `WizardFireball.png.png` |
| `neighbor.py` | `mower.png` |
| `skills.py` | `scrap.png`, `pip_empty.png`, `pip_lit.png`, `capstone_empty.png`, `capstone_lit.png`, `lock.png` |

Overwriting a PNG in `Sprites/` keeps its Godot import UID, so scenes that use it don't need updating. The lot walkways are drawn into `roads.png`, so if a lot moves in `EnvironmentExample.tscn`, update the lot positions in `roads.py` too.
