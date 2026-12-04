extends Control
class_name AbilityPanel
## Column of see-through squares in the top-right of the HUD, one per unlocked ability
## (none until one is bought). Each square shows the ability's icon, fills from the bottom
## as it charges, and has a key cap in its corner. When ready it pops, pings and glows gold,
## and a small key tag shows next to the cursor until you press the key.
## Add it under the HUD, set `manager`, then call add_row() for each unlocked ability.

const SQ := 54.0           # square size
const GAP := 10.0          # space between squares
const BORDER := 3.0
const KEY := 18.0          # key cap size
const MARGIN := 16.0       # distance from the screen edge
const ICON_BOX := 40.0     # icons are scaled by whole steps to fit this
const BG_ALPHA := 0.4      # how see-through the squares are
## Makes the whole column bigger or smaller (1.0 = as sketched)
const UI_SCALE := 1.0

const GOLD := Color(1.0, 0.93, 0.6)
const INK := Color(0.03, 0.06, 0.10)
const FILL := Color(0.06, 0.14, 0.22)

var manager: AbilityManager
var rows: Array[Dictionary] = []

var _t := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	z_index = 1
	visible = false
	_fit()


## Returns the row's index, which you can pass to deny().
func add_row(timer: Timer, color: Color, icon: Texture2D, key_label: String, is_ready: Callable) -> int:
	rows.append({
		"timer": timer, "color": color, "icon": icon, "key": key_label,
		"is_ready": is_ready, "ready": false, "ready_at": 0.0,
		"charge": 0.0, "flash": 0.0, "shake": 0.0,
		"icon_rect": icon.get_image().get_used_rect(),  # the drawn part, without empty padding
	})
	_fit()
	return rows.size() - 1


## Shakes a square: the player pressed its key before the ability was ready.
func deny(row_index: int) -> void:
	if row_index >= 0 and row_index < rows.size():
		rows[row_index]["shake"] = 1.0


func _fit() -> void:
	var n := maxi(rows.size(), 1)
	size = Vector2(SQ, n * SQ + (n - 1) * GAP) * UI_SCALE


func _process(delta: float) -> void:
	_t += delta
	visible = not rows.is_empty() and (manager == null or not manager.game_ended)
	if not visible:
		return

	# top-right corner, new abilities stack below
	position = Vector2(get_viewport_rect().size.x - size.x - MARGIN, MARGIN)

	for row in rows:
		var timer := row["timer"] as Timer
		var is_ready: bool = row["is_ready"].call()
		var was_ready: bool = row["ready"]
		if is_ready and not was_ready:
			row["ready_at"] = _t
			UISounds.play("tab", 0.05)  # one quiet blip when it becomes ready
		elif was_ready and not is_ready:
			row["flash"] = 1.0  # it just fired
		row["ready"] = is_ready

		var charge: float = row["charge"]
		if is_ready:
			charge = 1.0
		elif not timer.is_stopped() and timer.wait_time > 0.0:
			charge = 1.0 - timer.time_left / timer.wait_time
		row["charge"] = charge

		row["flash"] = maxf(0.0, float(row["flash"]) - delta * 2.5)
		row["shake"] = maxf(0.0, float(row["shake"]) - delta * 4.0)
	queue_redraw()


func _box(x: float, y: float, w: float, h: float, c: Color) -> void:
	draw_rect(Rect2(x, y, w, h), c)


func _outline(x: float, y: float, w: float, h: float, c: Color, t: float = 1.0) -> void:
	_box(x, y, w, t, c)
	_box(x, y + h - t, w, t, c)
	_box(x, y, t, h, c)
	_box(x + w - t, y, t, h, c)


func _draw() -> void:
	var font := get_theme_default_font()
	var base := Vector2.ONE * UI_SCALE
	var pulse := 0.5 + 0.5 * sin(_t * 4.0)
	var half := SQ * 0.5

	for i in rows.size():
		var row := rows[i]
		var color: Color = row["color"]
		var charge: float = row["charge"]
		var charged: bool = row["ready"]
		var rflash: float = row["flash"]
		var rshake: float = row["shake"]
		var since: float = _t - float(row["ready_at"])
		var center := Vector2(half, i * (SQ + GAP) + half)

		# each square is drawn around its own centre so it can pop bigger when it becomes ready
		var sc := 1.0
		if charged and since < 0.35:
			sc = 1.0 + 0.2 * sin(since / 0.35 * PI)
		var sx := roundf(sin(_t * 60.0) * 3.0 * rshake)
		draw_set_transform((center + Vector2(sx, 0.0)) * UI_SCALE, 0.0, base * sc)

		# while it waits: a ring pings off the square, plus one big ring on arrival
		if charged:
			var ph := fmod(since * 0.8, 1.0)
			var g := roundf(2.0 + ph * 12.0)
			_outline(-half - g, -half - g, SQ + g * 2.0, SQ + g * 2.0, Color(GOLD, (1.0 - ph) * 0.6))
			if since < 0.5:
				var p2 := since / 0.5
				var g2 := roundf(p2 * 22.0)
				_outline(-half - g2, -half - g2, SQ + g2 * 2.0, SQ + g2 * 2.0,
					Color(1, 1, 1, (1.0 - p2) * 0.8))

		# body: drop shadow, dark border, see-through fill
		_box(-half + 3.0, -half + 3.0, SQ, SQ, Color(0, 0, 0, BG_ALPHA * 0.5))
		_box(-half, -half, SQ, SQ, Color(INK, BG_ALPHA + 0.2))
		var inner := SQ - BORDER * 2.0
		var top := -half + BORDER
		var left := -half + BORDER
		_box(left, top, inner, inner, Color(FILL, BG_ALPHA))

		# charge rises from the bottom in the ability's colour, snapped to 2px steps
		var fh := roundf(inner * charge / 2.0) * 2.0
		if fh > 0.0:
			var tint := color.darkened(0.35)
			if charged:
				tint = color.darkened(0.45).lerp(color, 0.25 + 0.35 * pulse)
			_box(left, top + inner - fh, inner, fh, Color(tint, BG_ALPHA + 0.1))
			if not charged:
				_box(left, top + inner - fh, inner, 2.0, Color(1, 1, 1, 0.7))  # glowing leading edge

		# icon, dim while charging and full once ready
		var icon: Texture2D = row["icon"]
		var src: Rect2i = row["icon_rect"]
		var steps := maxf(1.0, floorf(ICON_BOX / maxf(src.size.x, src.size.y)))
		var isz := Vector2(src.size) * steps
		var icon_mod := Color(1, 1, 1, 1.0) if charged else Color(0.75, 0.75, 0.8, 0.55)
		draw_texture_rect_region(icon, Rect2((-isz * 0.5).round(), isz), Rect2(src), icon_mod)

		# frame: gold and pulsing when ready, faint when charging; flashes white on fire, red on deny
		var frame := Color(GOLD, 0.45 + 0.5 * pulse) if charged else Color(color, 0.35)
		frame = frame.lerp(Color(1, 1, 1, 1), rflash)
		frame = frame.lerp(Color(0.9, 0.25, 0.25, 1.0), rshake * 0.8)
		_outline(left, top, inner, inner, frame, 2.0)
		if rflash > 0.0:
			_box(left, top, inner, inner, Color(1, 1, 1, rflash * 0.6))

		# key cap in the bottom-left corner, hanging off the edge
		var kx := -half - 6.0
		var ky := half - KEY + 6.0
		_box(kx - 1.0, ky - 1.0, KEY + 2.0, KEY + 2.0, INK)
		var face := Color(0.11, 0.20, 0.29)
		if charged:
			face = color.darkened(0.55).lerp(color, 0.35 + 0.55 * pulse)
		face = face.lerp(Color.WHITE, rflash)
		if rshake > 0.0:
			face = face.lerp(Color(0.78, 0.24, 0.24), rshake * 0.6)
		_box(kx, ky, KEY, KEY, face)
		_box(kx, ky, KEY, 3.0, Color(1, 1, 1, 0.25 if charged else 0.1))
		var letter_alpha := (0.75 + 0.25 * pulse) if charged else 0.6
		draw_string(font, Vector2(kx, ky + 14.0), str(row["key"]), HORIZONTAL_ALIGNMENT_CENTER,
			KEY, 12, Color(1, 1, 1, letter_alpha))

	# small key tags beside the cursor for every ability that is ready
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var mouse := get_local_mouse_position()
	var tag_pulse := 0.5 + 0.5 * sin(_t * 5.0)
	var tag_index := 0
	for row in rows:
		if not row["ready"]:
			continue
		var tc: Color = row["color"]
		var tx := mouse.x + 16.0 + tag_index * 17.0
		var ty := mouse.y - 24.0
		_box(tx - 1.0, ty - 1.0, 16.0, 16.0, INK)
		_box(tx, ty, 14.0, 14.0, tc.darkened(0.5).lerp(tc, 0.4 + 0.5 * tag_pulse))
		_outline(tx, ty, 14.0, 14.0, Color(GOLD, 0.4 + 0.5 * tag_pulse))
		draw_string(font, Vector2(tx, ty + 11.0), str(row["key"]), HORIZONTAL_ALIGNMENT_CENTER,
			14.0, 10, Color(1, 1, 1, 0.8 + 0.2 * tag_pulse))
		tag_index += 1
