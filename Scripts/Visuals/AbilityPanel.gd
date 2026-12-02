extends Control
class_name AbilityPanel
## Arcade-style panel in the top-right corner of the HUD: one vertical column per
## unlocked ability (bomb = B, knockback = H). Each column has a key cap, the icon and a
## segmented bar that fills upward. When an ability is ready its key cap pops, pings and
## pulses, and a small key tag shows next to the cursor until you press the key.
## Add it under the HUD, set `manager`, then call add_row() for each unlocked ability.

const SEGS := 10
const SEG_W := 22.0
const SEG_H := 8.0
const SEG_GAP := 3.0
const PAD := 10.0
const COL_W := 50.0
const COL_GAP := 8.0
const HEADER_H := 22.0
const KEY := 24.0
const MARGIN := 16.0
## Makes the whole panel bigger or smaller (1.0 = as sketched)
const UI_SCALE := 1.0

const BAR_TOP := HEADER_H + 4.0 + KEY + 4.0 + 20.0 + 6.0
const BAR_H := SEGS * (SEG_H + SEG_GAP)
const BASE_H := BAR_TOP + BAR_H + 8.0 + 14.0 + 8.0

const GOLD := Color(1.0, 0.93, 0.6)
const INK := Color(0.03, 0.06, 0.10)
const CYAN := Color(0.45, 0.85, 1.0)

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
	})
	_fit()
	return rows.size() - 1


## Shakes a key cap: the player pressed it before the ability was ready.
func deny(row_index: int) -> void:
	if row_index >= 0 and row_index < rows.size():
		rows[row_index]["shake"] = 1.0


func _fit() -> void:
	var n := maxi(rows.size(), 1)
	size = Vector2(PAD * 2.0 + n * COL_W + (n - 1) * COL_GAP, BASE_H) * UI_SCALE


func _process(delta: float) -> void:
	_t += delta
	visible = not rows.is_empty() and (manager == null or not manager.game_ended)
	if not visible:
		return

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


func _outline(x: float, y: float, w: float, h: float, c: Color) -> void:
	_box(x, y, w, 1.0, c)
	_box(x, y + h - 1.0, w, 1.0, c)
	_box(x, y, 1.0, h, c)
	_box(x + w - 1.0, y, 1.0, h, c)


func _draw() -> void:
	var font := get_theme_default_font()
	var base := Vector2.ONE * UI_SCALE
	draw_set_transform(Vector2.ZERO, 0.0, base)

	var w := size.x / UI_SCALE
	var h := size.y / UI_SCALE

	var any_ready := false
	var flash := 0.0
	var pop := 0.0
	for row in rows:
		if row["ready"]:
			any_ready = true
			var since: float = _t - float(row["ready_at"])
			if since < 0.5:
				pop = maxf(pop, 1.0 - since / 0.5)
		flash = maxf(flash, float(row["flash"]))

	# panel body: drop shadow, dark border, deep blue fill, scanlines
	_box(4, 4, w, h, Color(0, 0, 0, 0.35))
	_box(0, 0, w, h, INK)
	_box(3, 3, w - 6, h - 6, Color(0.06, 0.14, 0.22, 0.94))
	var sy := 4.0
	while sy < h - 4.0:
		_box(3, sy, w - 6, 1, Color(0, 0, 0, 0.12))
		sy += 3.0

	# inner frame: warmer once something is ready, flares on arrival and on firing
	var frame := CYAN.lerp(GOLD, 0.6 if any_ready else 0.0)
	frame = frame.lerp(Color.WHITE, maxf(flash, pop * 0.8))
	frame.a = minf(1.0, 0.4 + (0.2 if any_ready else 0.0) + 0.4 * flash)
	_outline(6, 6, w - 12, h - 12, frame)

	# corner studs
	var stud := Color(0.75, 0.95, 1.0).lerp(Color.WHITE, flash)
	_box(0, 0, 5, 5, stud)
	_box(w - 5, 0, 5, 5, stud)
	_box(0, h - 5, 5, 5, stud)
	_box(w - 5, h - 5, 5, 5, stud)

	# header: title and three little lights chasing left to right
	draw_string(font, Vector2(PAD + 2.0, 17.0), "ABILITIES", HORIZONTAL_ALIGNMENT_LEFT, -1, 9,
		Color(0.75, 0.92, 1.0, 0.95))
	var lit_light := int(_t * 4.0) % 3
	for i in 3:
		var lc := Color(CYAN, 0.9) if i == lit_light else Color(1, 1, 1, 0.15)
		_box(w - PAD - 22.0 + i * 8.0, 11.0, 5, 5, lc)
	_box(PAD, HEADER_H - 2.0, w - PAD * 2.0, 1, Color(CYAN, 0.3))

	var pulse := 0.5 + 0.5 * sin(_t * 4.0)

	for i in rows.size():
		var row := rows[i]
		var color: Color = row["color"]
		var charge: float = row["charge"]
		var charged: bool = row["ready"]
		var rflash: float = row["flash"]
		var rshake: float = row["shake"]
		var timer := row["timer"] as Timer
		var since: float = _t - float(row["ready_at"])
		var cx := PAD + i * (COL_W + COL_GAP) + COL_W * 0.5
		var ky := HEADER_H + 4.0

		# while it waits: a ring pings off the key cap, plus one big ring on arrival
		if charged:
			var ph := fmod(since * 0.8, 1.0)
			var g := 2.0 + ph * 14.0
			_outline(cx - 12.0 - g, ky - g, KEY + g * 2.0, KEY + g * 2.0,
				Color(GOLD, (1.0 - ph) * 0.8))
			if since < 0.5:
				var p2 := since / 0.5
				var g2 := p2 * 26.0
				_outline(cx - 12.0 - g2, ky - g2, KEY + g2 * 2.0, KEY + g2 * 2.0,
					Color(1, 1, 1, (1.0 - p2) * 0.9))

		# the key cap, drawn around its own center so it can pop bigger on arrival
		var sc := 1.0
		if charged and since < 0.35:
			sc = 1.0 + 0.35 * sin(since / 0.35 * PI)
		draw_set_transform(Vector2(cx, ky + 12.0) * UI_SCALE, 0.0, base * sc)
		var sx := sin(_t * 60.0) * 2.0 * rshake
		_box(-14.0 + sx, -14.0, KEY + 4.0, KEY + 4.0, INK)
		var face := Color(0.11, 0.20, 0.29)
		if charged:
			face = color.darkened(0.55).lerp(color, 0.35 + 0.55 * pulse)
		face = face.lerp(Color.WHITE, rflash)
		if rshake > 0.0:
			face = face.lerp(Color(0.78, 0.24, 0.24), rshake * 0.6)
		_box(-12.0 + sx, -12.0, KEY, KEY, face)
		_box(-12.0 + sx, -12.0, KEY, 3.0, Color(1, 1, 1, 0.25 if charged else 0.1))
		if charged:
			_outline(-13.0 + sx, -13.0, KEY + 2.0, KEY + 2.0, Color(GOLD, 0.35 + 0.5 * pulse))
		var letter_alpha := (0.7 + 0.3 * pulse) if charged else 0.45
		draw_string(font, Vector2(-12.0 + sx, 6.0), str(row["key"]), HORIZONTAL_ALIGNMENT_CENTER,
			KEY, 15, Color(1, 1, 1, letter_alpha))
		draw_set_transform(Vector2.ZERO, 0.0, base)

		draw_texture_rect(row["icon"], Rect2(cx - 10.0, ky + 30.0, 20.0, 20.0), false)

		# the vertical segmented bar, filling from the bottom
		var bx := cx - SEG_W * 0.5
		var sweep := int(_t * 12.0) % (SEGS + 10)
		for s in SEGS:
			var segy := BAR_TOP + (SEGS - 1 - s) * (SEG_H + SEG_GAP)
			_box(bx, segy, SEG_W, SEG_H, Color(1, 1, 1, 0.09))
			var f := clampf(charge * SEGS - s, 0.0, 1.0)
			if f > 0.0:
				var fh := maxf(2.0, roundf(SEG_H * f / 2.0) * 2.0)
				var top := segy + SEG_H - fh
				var tint := color
				if charged:
					tint = tint.lerp(Color.WHITE, 0.12 + 0.12 * pulse)
				elif s == sweep:
					tint = tint.lerp(Color.WHITE, 0.55)  # shimmer travelling up the bar
				_box(bx, top, SEG_W, fh, tint.darkened(0.25))
				_box(bx, top, SEG_W, minf(fh, 3.0), tint.lerp(Color.WHITE, 0.4))
				if f < 1.0 and not charged:
					_box(bx, top, SEG_W, 2.0, Color.WHITE)  # glowing leading edge
			if rflash > 0.0:
				_box(bx, segy, SEG_W, SEG_H, Color(1, 1, 1, rflash * 0.85))

		# countdown, or READY
		var text := "--"
		var tcol := color.lerp(Color.WHITE, 0.35)
		if charged:
			text = "READY"
			tcol = color.lerp(Color.WHITE, 0.5)
		elif not timer.is_stopped():
			text = "%.1fS" % timer.time_left
		draw_string(font, Vector2(cx - COL_W * 0.5, BAR_TOP + BAR_H + 16.0), text,
			HORIZONTAL_ALIGNMENT_CENTER, COL_W, 10, tcol)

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
