extends Control
class_name SkillTreePanel
## The shop's Upgrades tab (skill tree): sections (Allies, Abilities, Base Stats, Buildings) of upgrade
## tracks bought with gold. Sections wrap and scroll when the window is too small for them.
## Each row shows 4 level pips and a capstone diamond, built in code like the end screen.

signal spent(amount: int)
signal failed(message: String)

const THEME := preload("res://Themes/PixelTheme.tres")
const GOLD_ICON := preload("res://Sprites/coin.png")
const LOCK_ICON := preload("res://Sprites/lock.png")
const PIP_EMPTY := preload("res://Sprites/pip_empty.png")
const PIP_LIT := preload("res://Sprites/pip_lit.png")
const CAP_EMPTY := preload("res://Sprites/capstone_empty.png")
const CAP_LIT := preload("res://Sprites/capstone_lit.png")

## UI art is shown at 3x, the same as the coin and scrap counters
const ART_SCALE := 3.0
const PANEL_COLOR := Color(0.07, 0.08, 0.16)
const ALLIES_ACCENT := Color(0.616, 1.0, 0.541)
const ABILITIES_ACCENT := Color(0.55, 0.95, 1.0)
const BASE_ACCENT := Color(1.0, 0.79, 0.2)
const BUILDINGS_ACCENT := Color(0.78, 0.62, 1.0)  # NEW
## Width of one track row; three sections of this fit across the 1280px shop
const ROW_WIDTH := 350.0
const SCROLL_TRACK := Color(0.07, 0.08, 0.16, 0.9)
const SCROLL_GRAB := Color(0.616, 1.0, 0.541)
const NAME_COLOR := Color(0.616, 1.0, 0.541)
const TEXT_COLOR := Color(1.0, 0.95, 0.8)
const CAPSTONE_COLOR := Color(1.0, 0.79, 0.2)
const LOCKED_COLOR := Color(0.6, 0.62, 0.7)
const LINE_LIT := Color(0.192, 0.933, 0.208)
const LINE_DIM := Color(0.227, 0.247, 0.329)
## Same tint the shop cards use when you can't afford them
const UNAFFORDABLE_COLOR := Color(0.52, 0.52, 0.52)

# one entry per track: {id, track, row, icon, pips, lines, cap, desc, button}
var _rows: Array[Dictionary] = []
var _shown_gold: int = -1
# button icons blown up 2x with nearest scaling (buttons can shrink icons but not grow them)
var _gold_icon: Texture2D
var _lock_icon: Texture2D


func _ready() -> void:
	theme = THEME
	_gold_icon = _scaled(GOLD_ICON, 2)
	_lock_icon = _scaled(LOCK_ICON, 2)
	_build()
	refresh()


func refresh() -> void:
	for row in _rows:
		_refresh_row(row)


# rows pop in one after another, like the shop cards
func play_intro() -> void:
	refresh()
	for i in _rows.size():
		var row: Control = _rows[i].row
		row.modulate.a = 0.0
		var tween := row.create_tween()
		tween.tween_property(row, "modulate:a", 1.0, 0.2).set_delay(i * 0.06)


# hovering a row wiggles its icon, like hovering a shop card
func _process(_delta: float) -> void:
	if not is_visible_in_tree():
		return
	# re-tint rows when the gold balance changes
	if GameData.currency != _shown_gold:
		_shown_gold = GameData.currency
		refresh()
	var mouse := get_global_mouse_position()
	for row in _rows:
		var hovering: bool = (row.row as Control).get_global_rect().has_point(mouse)
		if hovering != row.hovering:
			row.hovering = hovering
			_set_icon_wiggle(row, hovering)
			if hovering:
				UISounds.play("hover", 0.05)


# ---------- building ----------

func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# sections sit side by side and wrap onto new lines when the window is narrow;
	# the scroll bar appears once they don't fit
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_style_scroll_bar(scroll.get_v_scroll_bar())
	add_child(scroll)

	var sections := HFlowContainer.new()
	sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sections.alignment = FlowContainer.ALIGNMENT_CENTER
	sections.add_theme_constant_override("h_separation", 16)
	sections.add_theme_constant_override("v_separation", 16)
	scroll.add_child(sections)

	sections.add_child(_make_column("ALLIES", "allies", ALLIES_ACCENT))
	sections.add_child(_make_column("ABILITIES", "abilities", ABILITIES_ACCENT))
	sections.add_child(_make_column("BASE STATS", "base", BASE_ACCENT))
	sections.add_child(_make_column("BUILDINGS", "buildings", BUILDINGS_ACCENT))  # NEW

	# testing helper, left out of exported builds
	if OS.is_debug_build():
		var reset := Button.new()
		reset.text = "Reset progress"
		reset.theme_type_variation = &"SilverButton"
		reset.add_theme_font_size_override("font_size", 12)
		reset.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
		reset.position += Vector2(20.0, 30.0)  # below the panels, left of Begin Game
		reset.pressed.connect(func() -> void:
			GameData.reset_progress()
			refresh())
		add_child(reset)


func _make_column(title: String, branch: String, accent: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.set_border_width_all(4)
	style.border_color = accent
	style.set_content_margin_all(16)
	panel.add_theme_stylebox_override("panel", style)
	panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN  # short sections don't stretch to match tall ones

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var header := Label.new()
	header.text = title
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_theme_font_size_override("font_size", 28)
	header.add_theme_color_override("font_color", accent)
	box.add_child(header)

	for track in SkillTree.TRACKS:
		if track.branch == branch:
			box.add_child(_make_row(track))
	return panel


func _make_row(track: Dictionary) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.custom_minimum_size = Vector2(ROW_WIDTH, 0.0)

	var icon_box := CenterContainer.new()
	icon_box.custom_minimum_size = Vector2(50.0, 50.0)
	row.add_child(icon_box)
	var icon := TextureRect.new()
	icon.texture = track.icon
	icon.custom_minimum_size = Vector2(46.0, 46.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_box.add_child(icon)

	var middle := VBoxContainer.new()
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	middle.add_theme_constant_override("separation", 6)
	row.add_child(middle)

	var title := Label.new()
	title.text = track.name
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", NAME_COLOR)
	middle.add_child(title)

	# 4 level pips joined by lines, then the capstone diamond
	var track_line := HBoxContainer.new()
	track_line.add_theme_constant_override("separation", 0)
	middle.add_child(track_line)
	var pips: Array[TextureRect] = []
	var lines: Array[ColorRect] = []
	for i in SkillTree.STAT_LEVELS:
		pips.append(_make_art(PIP_EMPTY))
		track_line.add_child(pips[i])
		lines.append(_make_line())
		track_line.add_child(lines[i])
	var cap := _make_art(CAP_EMPTY)
	track_line.add_child(cap)

	var desc := Label.new()
	desc.add_theme_font_size_override("font_size", 12)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc.custom_minimum_size = Vector2(170.0, 0.0)
	middle.add_child(desc)

	var button := Button.new()
	button.custom_minimum_size = Vector2(104.0, 40.0)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 16)
	button.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	button.set_meta("ui_sound", "")
	row.add_child(button)

	var entry := {
		"id": track.id, "track": track, "row": row, "icon": icon, "title": title,
		"pips": pips, "lines": lines, "cap": cap, "desc": desc, "button": button,
		"hovering": false, "wiggle": null,
	}
	button.pressed.connect(_on_upgrade_pressed.bind(entry))
	_rows.append(entry)
	return row


func _make_art(texture: Texture2D) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.custom_minimum_size = texture.get_size() * ART_SCALE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return art


# square pixel scroll bar: navy track with a 2px border, green grabber
func _style_scroll_bar(bar: ScrollBar) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = SCROLL_TRACK
	track.set_border_width_all(2)
	track.border_color = Color(0.227, 0.247, 0.329)
	track.content_margin_left = 6.0
	track.content_margin_right = 6.0
	bar.add_theme_stylebox_override("scroll", track)
	bar.add_theme_stylebox_override("scroll_focus", track)
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		var grab := StyleBoxFlat.new()
		grab.bg_color = SCROLL_GRAB if state == "grabber" else SCROLL_GRAB.lightened(0.25)
		grab.set_border_width_all(2)
		grab.border_color = Color.BLACK
		bar.add_theme_stylebox_override(state, grab)


func _scaled(texture: Texture2D, factor: int) -> Texture2D:
	var image := texture.get_image()
	image.resize(image.get_width() * factor, image.get_height() * factor, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(image)


# a one-art-pixel-tall line between pips
func _make_line() -> ColorRect:
	var line := ColorRect.new()
	line.custom_minimum_size = Vector2(ART_SCALE * 3.0, ART_SCALE)
	line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return line


# ---------- state ----------

func _refresh_row(row: Dictionary) -> void:
	var id: String = row.id
	var track: Dictionary = row.track
	var level := SkillTree.level(id)
	var unlocked := SkillTree.is_unlocked(id)
	var button: Button = row.button
	var desc: Label = row.desc

	for i in SkillTree.STAT_LEVELS:
		(row.pips[i] as TextureRect).texture = PIP_LIT if level > i else PIP_EMPTY
		(row.lines[i] as ColorRect).color = LINE_LIT if level > i + 1 else LINE_DIM
	(row.cap as TextureRect).texture = CAP_LIT if SkillTree.has_capstone(id) else CAP_EMPTY

	var greyed := Color(0.55, 0.55, 0.6) if not unlocked else Color.WHITE
	(row.icon as TextureRect).modulate = greyed
	(row.title as Label).modulate = greyed

	if not unlocked:
		var tab := "Buildings" if track.branch == "buildings" else "Abilities"  # NEW
		desc.text = "Buy %s in %s to unlock" % [track.name, tab]
		desc.add_theme_color_override("font_color", LOCKED_COLOR)
		_set_button(button, "LOCKED", _lock_icon, false)
	elif SkillTree.has_capstone(id):
		desc.text = "%s: %s" % [track.capstone.to_upper(), track.capstone_text]
		desc.add_theme_color_override("font_color", CAPSTONE_COLOR)
		_set_button(button, "MAXED", null, false)
	else:
		if level >= SkillTree.STAT_LEVELS:
			desc.text = "Next: %s - %s" % [track.capstone.to_upper(), track.capstone_text]
			desc.add_theme_color_override("font_color", CAPSTONE_COLOR)
		else:
			desc.text = "Next: %s" % track.level_text
			desc.add_theme_color_override("font_color", TEXT_COLOR)
		var cost := SkillTree.next_cost(id)
		var affordable := GameData.currency >= cost
		_set_button(button, str(cost), _gold_icon, affordable)
		if not affordable:
			button.theme_type_variation = &""  # stays green under the grey tint, like the shop's Buy

	var rest := _rest_color(row)
	var row_node: Control = row.row
	if row_node.modulate != rest:
		row_node.create_tween().tween_property(row_node, "modulate", rest, 0.12)


func _rest_color(row: Dictionary) -> Color:
	var id: String = row.id
	var buyable := SkillTree.is_unlocked(id) and not SkillTree.has_capstone(id)
	if buyable and GameData.currency < SkillTree.next_cost(id):
		return UNAFFORDABLE_COLOR
	return Color.WHITE


# green and active, or the grey silver style used for the shop's UNLOCKED button
func _set_button(button: Button, text: String, icon: Texture2D, active: bool) -> void:
	button.text = text
	button.icon = icon
	button.disabled = not active
	button.theme_type_variation = &"" if active else &"SilverButton"
	button.add_theme_color_override("font_disabled_color", Color(0.75, 0.75, 0.75))


# ---------- buying ----------

func _on_upgrade_pressed(row: Dictionary) -> void:
	var id: String = row.id
	var cost := SkillTree.next_cost(id)
	if not SkillTree.try_upgrade(id):
		UISounds.play("error")
		_play_fail(row.row)
		failed.emit("Not enough gold")
		return

	UISounds.play("buy")
	_refresh_row(row)
	var level := SkillTree.level(id)
	var capstone := SkillTree.has_capstone(id)
	_flash(row.row, Color(1.7, 1.5, 0.8) if capstone else Color(1.7, 1.7, 1.3), _rest_color(row))
	_pop(row.cap if capstone else row.pips[level - 1])
	spent.emit(cost)


# same flash as ShopItem.play_success
func _flash(target: Control, color: Color, rest: Color) -> void:
	target.modulate = color
	target.create_tween().tween_property(target, "modulate", rest, 0.3)


# the newly lit pip pops, like the shop card's icon
func _pop(target: Control) -> void:
	target.pivot_offset = target.size / 2.0
	target.scale = Vector2(1.6, 1.6)
	target.create_tween().tween_property(target, "scale", Vector2.ONE, 0.3) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


# same red flash and wobble as ShopItem.play_fail
func _play_fail(target: Control) -> void:
	target.modulate = Color(1.6, 0.5, 0.5)
	target.create_tween().tween_property(target, "modulate", Color.WHITE, 0.3)
	target.pivot_offset = target.size / 2.0
	var shake := target.create_tween()
	for angle in [2.0, -2.0, 1.5, -1.5, 0.75, 0.0]:
		shake.tween_property(target, "rotation", deg_to_rad(angle), 0.04)


func _set_icon_wiggle(row: Dictionary, on: bool) -> void:
	var icon: TextureRect = row.icon
	var tween: Tween = row.wiggle
	if tween != null and tween.is_valid():
		tween.kill()
	icon.pivot_offset = icon.size / 2.0
	tween = icon.create_tween()
	if on:
		tween.set_loops()
		tween.tween_property(icon, "rotation", deg_to_rad(5.0), 0.5) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(icon, "rotation", deg_to_rad(-5.0), 0.5) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	else:
		tween.tween_property(icon, "rotation", 0.0, 0.15)
	row.wiggle = tween
