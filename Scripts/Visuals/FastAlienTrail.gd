extends CPUParticles2D

const MIN_SPEED := 100.0
const TRAIL_OFFSET := 18.0
const FOOT_OFFSET := Vector2(0.0, 18.0)
const PUFF_PIXELS := [
	"....###....",
	"..##+++##..",
	".#+++++++#.",
	"#+++++++++#",
	".#+++++###.",
	"..#######..",
	"....###....",
]
const PUFF_LIGHT := Color("#e8e1d6")
const PUFF_SHADOW := Color("#b4a9a0")

static var _puff_texture: ImageTexture

@onready var _body := get_parent() as Node2D

var _last_position: Vector2
var _has_last_position := false


func _ready() -> void:
	if _puff_texture == null:
		_puff_texture = _make_puff_texture()
	texture = _puff_texture


func _physics_process(delta: float) -> void:
	var displacement := _body.global_position - _last_position
	_last_position = _body.global_position

	var minimum_distance := MIN_SPEED * delta
	emitting = _has_last_position and displacement.length_squared() >= minimum_distance * minimum_distance
	_has_last_position = true
	if emitting:
		direction = -displacement.normalized()
		global_position = _last_position + direction * TRAIL_OFFSET + FOOT_OFFSET


static func _make_puff_texture() -> ImageTexture:
	var puff := Image.create_empty(PUFF_PIXELS[0].length(), PUFF_PIXELS.size(), false, Image.FORMAT_RGBA8)
	for y in PUFF_PIXELS.size():
		var row: String = PUFF_PIXELS[y]
		for x in row.length():
			match row[x]:
				"+":
					puff.set_pixel(x, y, PUFF_LIGHT)
				"#":
					puff.set_pixel(x, y, PUFF_SHADOW)
	return ImageTexture.create_from_image(puff)
