extends Node
## Autoload: swaps the system mouse arrow for a bigger pixel-art one.

## 1 = small (12x19 px). Raise it for a bigger cursor: 3 is a good start, 4 is big.
const SCALE := 3

# '#' = black outline, 'o' = white fill, '.' = transparent. The tip is the top-left corner.
const ARROW: Array[String] = [
	"#...........",
	"##..........",
	"#o#.........",
	"#oo#........",
	"#ooo#.......",
	"#oooo#......",
	"#ooooo#.....",
	"#oooooo#....",
	"#ooooooo#...",
	"#oooooooo#..",
	"#ooooooooo#.",
	"#oooooooooo#",
	"#ooooo######",
	"#oo#oo#.....",
	"#o#.#oo#....",
	"##..#oo#....",
	"#....#oo#...",
	".....#oo#...",
	"......##....",
]


func _ready() -> void:
	var w := ARROW[0].length()
	var h := ARROW.size()
	var img := Image.create_empty(w * SCALE, h * SCALE, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var c := ARROW[y][x]
			if c == ".":
				continue
			var color := Color.BLACK if c == "#" else Color.WHITE
			img.fill_rect(Rect2i(x * SCALE, y * SCALE, SCALE, SCALE), color)
	# the hotspot (where the click lands) is the arrow tip at the top-left corner
	Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), Input.CURSOR_ARROW, Vector2.ZERO)
