extends Control

const UIStyle = preload("res://scripts/UIStyle.gd")
const DEMO_ARENA_SCRIPT = preload("res://scripts/ModeDemoArena.gd")

var _running: bool = false
var _elapsed: float = 0.0
var _phase: int = 0
var _joined_count: int = 1
var _bot_names: Array[String] = []

var _status_lbl: Label
var _lobby_box: PanelContainer
var _lobby_title: Label
var _lobby_ip: Label
var _slot_rows: Array[Label] = []
var _countdown_lbl: Label
var _vpc: SubViewportContainer
var _vp: SubViewport
var _arena: Node = null


func _ready() -> void:
	custom_minimum_size = Vector2(490, 296)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip_contents = true
	_build_preview_ui()
	set_process(false)


func _build_preview_ui() -> void:
	# Live Map SubViewport (shown during Phase 3: Spawning on Map)
	_vpc = SubViewportContainer.new()
	_vpc.stretch = true
	_vpc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vpc.visible = false
	add_child(_vpc)

	_vp = SubViewport.new()
	_vp.world_2d = World2D.new()
	_vp.size = Vector2i(490, 296)
	_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_vpc.add_child(_vp)

	# Mini Lobby Simulation Overlay (Phases 0-2: Host -> Bots Join -> Starting)
	_lobby_box = PanelContainer.new()
	_lobby_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.08, 0.14, 1.0)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 2
	sb.border_width_bottom = 2
	sb.border_color = Color(0.28, 0.78, 1.0, 0.72)
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	_lobby_box.add_theme_stylebox_override("panel", sb)
	add_child(_lobby_box)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_lobby_box.add_child(v)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	v.add_child(hdr)

	_lobby_title = Label.new()
	_lobby_title.text = "CREATING HOST ROOM..."
	_lobby_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lobby_title.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_lobby_title.add_theme_font_size_override("font_size", 15)
	_lobby_title.modulate = Color(0.38, 0.88, 1.0)
	hdr.add_child(_lobby_title)

	_lobby_ip = Label.new()
	_lobby_ip.text = "LAN 192.168.1.42"
	_lobby_ip.add_theme_font_size_override("font_size", 12)
	_lobby_ip.modulate = Color(1.0, 0.84, 0.32)
	hdr.add_child(_lobby_ip)

	var div := ColorRect.new()
	div.color = Color(0.30, 0.78, 1.0, 0.35)
	div.custom_minimum_size = Vector2(0, 2)
	v.add_child(div)

	_slot_rows.clear()
	for i in range(5):
		var r_panel := PanelContainer.new()
		var rsb := StyleBoxFlat.new()
		rsb.bg_color = Color(0.09, 0.14, 0.22, 0.92)
		rsb.corner_radius_top_left = 5
		rsb.corner_radius_top_right = 5
		rsb.corner_radius_bottom_left = 5
		rsb.corner_radius_bottom_right = 5
		rsb.content_margin_left = 10
		rsb.content_margin_right = 10
		rsb.content_margin_top = 4
		rsb.content_margin_bottom = 4
		r_panel.add_theme_stylebox_override("panel", rsb)
		v.add_child(r_panel)

		var rl := Label.new()
		rl.add_theme_font_size_override("font_size", 13)
		rl.text = "Waiting for player..."
		rl.modulate = Color(0.48, 0.56, 0.68)
		r_panel.add_child(rl)
		_slot_rows.append(rl)

	_countdown_lbl = Label.new()
	_countdown_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_countdown_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_countdown_lbl.add_theme_font_size_override("font_size", 16)
	_countdown_lbl.modulate = Color(0.32, 0.96, 0.52)
	_countdown_lbl.text = ""
	v.add_child(_countdown_lbl)

	# Bottom stage pill overlay (visible during both lobby & map spawn)
	_status_lbl = Label.new()
	_status_lbl.anchor_left = 0.0
	_status_lbl.anchor_right = 1.0
	_status_lbl.anchor_top = 1.0
	_status_lbl.anchor_bottom = 1.0
	_status_lbl.offset_top = -26.0
	_status_lbl.offset_bottom = -4.0
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_status_lbl.add_theme_constant_override("outline_size", 3)
	_status_lbl.modulate = Color(1.0, 0.88, 0.36)
	add_child(_status_lbl)


func start_demo() -> void:
	_running = true
	_reset_cycle()
	set_process(true)


func stop_demo() -> void:
	_running = false
	set_process(false)
	_clear_arena()


func _clear_arena() -> void:
	if is_instance_valid(_arena):
		_arena.queue_free()
		_arena = null
	if is_instance_valid(_vpc):
		_vpc.visible = false


func _reset_cycle() -> void:
	_clear_arena()
	_elapsed = 0.0
	_phase = 0
	_joined_count = 1
	_bot_names.clear()
	_bot_names.append(ProfileManager.player_name)
	for _i in range(4):
		_bot_names.append(ProfileManager.random_player_name())
	if is_instance_valid(_lobby_box):
		_lobby_box.visible = true
	_refresh_lobby_slots()


func _refresh_lobby_slots() -> void:
	for i in range(_slot_rows.size()):
		var rl: Label = _slot_rows[i]
		if not is_instance_valid(rl):
			continue
		if i == 0:
			rl.text = "★ [HOST]  %s   •   READY" % _bot_names[0]
			rl.modulate = Color(1.0, 0.86, 0.30)
		elif i < _joined_count:
			rl.text = "● [JOINED]  %s   •   READY  (12ms)" % _bot_names[i]
			rl.modulate = Color(0.42, 0.96, 0.58)
		else:
			rl.text = "○ Waiting for local player on Wi-Fi..."
			rl.modulate = Color(0.45, 0.52, 0.64)


func _process(delta: float) -> void:
	if not _running:
		return
	_elapsed += delta
	if _elapsed < 1.3:
		_lobby_title.text = "1. CREATING HOST ROOM..."
		_countdown_lbl.text = "Broadcasting on Local Wi-Fi..."
		_countdown_lbl.modulate = Color(0.45, 0.88, 1.0)
		_status_lbl.text = "STEP 1/4: HOSTING LOCAL WI-FI ROOM"
	elif _elapsed < 4.5:
		var target_joined: int = mini(5, 1 + int((_elapsed - 1.3) / 0.72) + 1)
		if target_joined != _joined_count:
			_joined_count = target_joined
			_refresh_lobby_slots()
		_lobby_title.text = "2. PLAYERS JOINING LOBBY (%d/5)" % _joined_count
		_countdown_lbl.text = "Friends & bots joining over Wi-Fi..."
		_countdown_lbl.modulate = Color(0.42, 0.96, 0.58)
		_status_lbl.text = "STEP 2/4: PLAYERS JOINING ROOM"
	elif _elapsed < 6.0:
		if _joined_count < 5:
			_joined_count = 5
			_refresh_lobby_slots()
		var rem: int = maxi(1, int(ceil(6.0 - _elapsed)))
		_lobby_title.text = "3. STARTING MATCH!"
		_countdown_lbl.text = "ALL 5 READY  •  LAUNCHING IN %d..." % rem
		_countdown_lbl.modulate = Color(1.0, 0.86, 0.28)
		_status_lbl.text = "STEP 3/4: STARTING MATCH"
	elif _elapsed < 10.6:
		if _phase < 3:
			_phase = 3
			_lobby_box.visible = false
			_vpc.visible = true
			_arena = DEMO_ARENA_SCRIPT.new()
			_arena.set("demo_is_agent", false)
			_arena.set("zoom_level", 1)
			_vp.add_child(_arena)
		_status_lbl.text = "STEP 4/4: SPAWNING PLAYERS ON MAP!"
	else:
		_reset_cycle()
