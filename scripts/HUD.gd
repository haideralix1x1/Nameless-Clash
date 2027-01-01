extends CanvasLayer

signal add_bot_requested
signal remove_bot_requested
signal pickup_weapon_requested(crate_idx: int)
signal interact_requested(inter_idx: int)

const UIStyle = preload("res://scripts/UIStyle.gd")
const TEX_JOY_MOVE_RING: Texture2D = preload("res://assets/ui/tactical_ui/joystick_ring_move.png")
const TEX_JOY_AIM_RING: Texture2D = preload("res://assets/ui/tactical_ui/joystick_ring_aim.png")
const TEX_JOY_MOVE_KNOB: Texture2D = preload("res://assets/ui/tactical_ui/joystick_knob_move.png")
const TEX_JOY_AIM_KNOB: Texture2D = preload("res://assets/ui/tactical_ui/joystick_knob_aim.png")
const STICK_RADIUS: float = 94.0
const KNOB_RADIUS: float = 36.0
const AIM_FIRE_THRESHOLD: float = 0.50
const PRESET_SELECT_DURATION: float = 5.0
const INDICATOR_MAX_RANGE: float = 1150.0
const INDICATOR_EDGE_MARGIN: float = 34.0

var local_player: Node = null

var _left_touch_idx: int = -1
var _left_mouse_active: bool = false
var _left_center: Vector2 = Vector2(128.0, 585.0)
var _left_knob_offset: Vector2 = Vector2.ZERO

var _right_touch_idx: int = -1
var _right_mouse_active: bool = false
var _right_center: Vector2 = Vector2(1152.0, 585.0)
var _right_knob_offset: Vector2 = Vector2.ZERO

var _killfeed_lines: Array[Dictionary] = []

var _stick_canvas: Control
var _last_layout_vp_size: Vector2 = Vector2(-1.0, -1.0)
var _indicator_overlay: Control
var _scope_overlay: Control
var _flashbang_overlay: ColorRect
var _active_weapon: WeaponData = null
var _hp_bar: ProgressBar
var _hp_label: Label
var _fuel_bar: ProgressBar
var _fuel_label: Label
var _weapon_icon: TextureRect
var _agent_portrait: TextureRect
var _agent_hat_overlay: TextureRect
var _target_portrait: TextureRect
var _target_hat_overlay: TextureRect
var _secondary_weapon_icon: TextureRect
var _bomb_hud_icon: BombHudIcon
var _bomb_hud_label: Label
var _weapon_name_label: Label
var _ammo_label: Label
var _target_refresh_accum: float = 0.0
var _net_status_label: Label
var _map_mode_label: Label
var _scoreboard_label: Label
var _kad_label: Label
var _kad_btn: Button
var _kad_score_rich: RichTextLabel
var _live_kda_overlay: Control
var _live_kda_table: VBoxContainer
var _cull_debug_overlay: Control
var _cull_debug_label: Label
var _perf_stats_visible: bool = false
var _perf_bar: HBoxContainer
var _perf_toggle_btn: Button
var _perf_cull_btn: Button
var _perf_box_btn: Button
var _killfeed_box: VBoxContainer
var _diag_label: Label
var _match_timer_pill: PanelContainer
var _match_timer_label: Label
var _timer_sep: ColorRect
var _test_chase_role_btn: Button
var _test_timer_btn: Button
var _combo_banner_label: Label
var _match_end_overlay: Control
var _match_end_title: Label
var _match_end_table: VBoxContainer
var _match_end_again_btn: Button
var _match_end_lobby_btn: Button
var _respawn_panel: PanelContainer
var _respawn_label: Label
var _add_bot_btn: Button
var _rem_bot_btn: Button
var _bot_count_label: Label
var _test_bot_btn: Button
var _agent_swap_row: HBoxContainer

var _top_bar_node: Control
var _top_hud_box: PanelContainer
var _btn_reload: Button
var _btn_switch: Button
var _btn_bomb: Button
var _btn_knife: Button
var _btn_presets: Button
var _btn_zoom: Button
var _btn_shoe: Button
var _btn_pickup: Button
var _nearby_crate_idx: int = -1
var _btn_interact: Button
var _nearby_inter_idx: int = -1
var _nearby_pick_inter_idx: int = -1
var _btn_throw_prop: Button

var _chat_toggle_btn: Button
var _chat_panel: PanelContainer
var _chat_log: RichTextLabel
var _chat_input: LineEdit
var _chat_lines: Array[String] = []
var _chat_toast_label: RichTextLabel
var _chat_toast_items: Array[Dictionary] = []

var _preset_backdrop: ColorRect
var _preset_overlay: PanelContainer
var _preset_timer_label: Label
var _preset_cards: Array[Button] = []
var _bomb_type_buttons: Dictionary = {}
var _chosen_bomb_type: String = ""
var _preset_time_left: float = 0.0
var _preset_selection_done: bool = false
var _chosen_preset_idx: int = -1
var _preset_keep_btn: Button
var _preset_rand_btn: Button
var _econ_top_bar: HBoxContainer
var _econ_menu_cash_lbl: Label
var _econ_buy_shield_btn: Button
var _econ_buy_helmet_btn: Button
var _econ_hud_cash_lbl: Label
var _lightning_zone_overlay: ColorRect
var _lightning_warn_lbl: Label

var _btn_ability_1: Button
var _btn_ability_2: Button
var _btn_ability_3: Button
var _btn_ult: Button
var _ready_fx_time: float = 0.0
var _hud_redraw_accum: float = 0.0
var _stun_banner: PanelContainer
var _stun_label: Label

var _layout_overlay: Control
var _drawer_panel: Control
var _layout_handles: Dictionary = {}
var _dragging_key: String = ""
var _selected_layout_key: String = "left_stick"
var _layout_sel_lbl: Label
var _layout_size_slider: HSlider
var _drag_center_offset: Vector2 = Vector2.ZERO


const TEX_UI_BUTTON_ICONS: Texture2D = preload("res://assets/sprites/ui/ui_button_icons.webp")
const UI_ICON_CELL: float = 128.0


class HudBtnIcon extends Control:
	var kind: String = ""
	var accent: Color = Color.WHITE
	var bomb_type: String = "frag"
	var count: int = 3
	var zoom_level: int = 1
	var max_zoom: int = 2
	var prop_kind: String = "stone"

	func _icon_cell_pos() -> Vector2i:
		match kind:
			"reload":
				return Vector2i(0, 0)
			"swap":
				return Vector2i(1, 0)
			"bomb":
				match bomb_type:
					"time":
						return Vector2i(3, 2)
					"sticky":
						return Vector2i(0, 3)
					"mine":
						return Vector2i(1, 3)
					"cluster":
						return Vector2i(2, 3)
					_:
						return Vector2i(2, 0)
			"throw":
				return Vector2i(3, 0)
			"use":
				return Vector2i(0, 1)
			"pick":
				return Vector2i(1, 1)
			"zoom":
				return Vector2i(2, 1)
			"prop":
				var pk := prop_kind.to_lower()
				if pk.contains("crate") or pk.contains("box"):
					return Vector2i(0, 2)
				elif pk.contains("chair"):
					return Vector2i(1, 2)
				elif pk.contains("barrel"):
					return Vector2i(2, 2)
				else:
					return Vector2i(3, 1)
			"kit":
				return Vector2i(3, 3)
		return Vector2i(-1, -1)

	func _draw() -> void:
		var c: Vector2 = size * 0.5
		var font: Font = ThemeDB.fallback_font
		var cell := _icon_cell_pos()
		if cell.x >= 0 and TEX_UI_BUTTON_ICONS != null:
			var icon_ratio: float = 0.52 if kind == "zoom" else 0.68
			var icon_sz: float = minf(size.x, size.y) * icon_ratio
			var dst_offset := Vector2(0.0, -7.0) if kind == "zoom" else (Vector2(0.0, -3.0) if kind == "bomb" else Vector2.ZERO)
			var dst := Rect2(c - Vector2(icon_sz, icon_sz) * 0.5 + dst_offset, Vector2(icon_sz, icon_sz))
			var src := Rect2(Vector2(cell.x * UI_ICON_CELL, cell.y * UI_ICON_CELL), Vector2(UI_ICON_CELL, UI_ICON_CELL))
			draw_texture_rect_region(TEX_UI_BUTTON_ICONS, dst, src, Color.WHITE)
		elif kind == "knife":
			var s: float = minf(size.x, size.y) * 0.0145
			var col := Color(0.96, 0.98, 1.0, 0.96)
			var dim := Color(0.74, 0.80, 0.88, 0.92)
			draw_set_transform(c, deg_to_rad(-45.0), Vector2.ONE)
			# Sharp tactical combat blade
			draw_colored_polygon(PackedVector2Array([
				Vector2(-2.0 * s, -4.2 * s),
				Vector2(14.5 * s, -4.2 * s),
				Vector2(21.5 * s, 0.0),
				Vector2(14.0 * s, 4.4 * s),
				Vector2(-2.0 * s, 3.6 * s),
			]), col)
			# Subtle fuller / spine groove for crisp detail
			draw_line(Vector2(1.0 * s, -1.2 * s), Vector2(13.0 * s, -1.2 * s), dim, 1.4 * s, true)
			# Crossguard
			draw_colored_polygon(PackedVector2Array([
				Vector2(-4.8 * s, -8.0 * s),
				Vector2(-1.6 * s, -8.0 * s),
				Vector2(-1.6 * s, 8.0 * s),
				Vector2(-4.8 * s, 8.0 * s),
			]), col)
			# Grip handle
			draw_colored_polygon(PackedVector2Array([
				Vector2(-16.5 * s, -3.4 * s),
				Vector2(-4.8 * s, -3.4 * s),
				Vector2(-4.8 * s, 3.4 * s),
				Vector2(-16.5 * s, 3.4 * s),
			]), col)
			# Pommel cap
			draw_circle(Vector2(-17.8 * s, 0.0), 3.6 * s, col)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif kind == "throw_enemy":
			var s: float = minf(size.x, size.y) * 0.0145
			var col := Color.WHITE
			# Thrown enemy figure (tilted forward-right)
			draw_circle(c + Vector2(-4.0 * s, -9.0 * s), 5.2 * s, col)
			draw_line(c + Vector2(-6.0 * s, -2.5 * s), c + Vector2(-11.0 * s, 9.0 * s), col, 5.2 * s, true)
			draw_line(c + Vector2(-7.5 * s, 1.0 * s), c + Vector2(2.0 * s, -3.5 * s), col, 3.6 * s, true)
			draw_line(c + Vector2(-11.0 * s, 9.0 * s), c + Vector2(-16.0 * s, 17.0 * s), col, 3.6 * s, true)
			draw_line(c + Vector2(-10.0 * s, 9.0 * s), c + Vector2(-3.0 * s, 16.0 * s), col, 3.6 * s, true)
			# Curved throw motion arc + arrowhead
			draw_arc(c + Vector2(2.0 * s, 6.0 * s), 15.0 * s, deg_to_rad(-130.0), deg_to_rad(-20.0), 14, col, 3.2 * s, true)
			var tip := c + Vector2(16.5 * s, 0.5 * s)
			draw_colored_polygon(PackedVector2Array([
				tip,
				tip + Vector2(-8.5 * s, -2.5 * s),
				tip + Vector2(-3.0 * s, -8.5 * s),
			]), col)
		if kind == "bomb" and font != null:
			draw_string(font, c + Vector2(6.0, 20.0), "x%d" % maxi(0, count), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
		elif kind == "zoom" and font != null:
			var z_txt := "%dx" % zoom_level
			var tsz := font.get_string_size(z_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 12)
			draw_string(font, c + Vector2(-tsz.x * 0.5, 24.0), z_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)


func _attach_btn_icon(btn: Button, kind: String, accent_col: Color) -> HudBtnIcon:
	btn.text = ""
	var ic := HudBtnIcon.new()
	ic.name = "BtnIcon"
	ic.kind = kind
	ic.accent = accent_col
	ic.z_index = 1
	ic.set_anchors_preset(Control.PRESET_FULL_RECT)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(ic)
	btn.set_meta("hud_icon", ic)
	return ic


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_flashbang_overlay = ColorRect.new()
	_flashbang_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flashbang_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flashbang_overlay.color = Color(1.0, 1.0, 1.0, 0.0)
	_flashbang_overlay.visible = false
	add_child(_flashbang_overlay)
	move_child(_flashbang_overlay, 0)

	_lightning_zone_overlay = ColorRect.new()
	_lightning_zone_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lightning_zone_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lightning_zone_overlay.color = Color(0.08, 0.42, 1.0, 0.20)
	_lightning_zone_overlay.visible = false
	add_child(_lightning_zone_overlay)
	move_child(_lightning_zone_overlay, 0)

	_lightning_warn_lbl = Label.new()
	_lightning_warn_lbl.text = "⚡ OUTSIDE SAFE ZONE — LIGHTNING DAMAGE ⚡"
	_lightning_warn_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_lightning_warn_lbl.offset_top = 86.0
	_lightning_warn_lbl.offset_bottom = 122.0
	_lightning_warn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lightning_warn_lbl.add_theme_font_size_override("font_size", 20)
	_lightning_warn_lbl.add_theme_color_override("font_color", Color(0.52, 0.92, 1.0))
	_lightning_warn_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.08, 0.24, 0.96))
	_lightning_warn_lbl.add_theme_constant_override("outline_size", 5)
	_lightning_warn_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lightning_warn_lbl.visible = false
	add_child(_lightning_warn_lbl)

	_setup_countdown_label()

	NetworkManager.player_list_updated.connect(_refresh_scoreboard)
	if NetworkManager.has_signal("peer_pings_updated"):
		NetworkManager.peer_pings_updated.connect(_on_peer_pings_updated)
	NetworkManager.killfeed_event.connect(_on_killfeed_event)
	NetworkManager.chat_message_received.connect(_on_chat_message_received)
	NetworkManager.match_timer_updated.connect(_on_match_timer_updated)
	NetworkManager.match_ended.connect(_on_match_ended)
	NetworkManager.combo_achieved.connect(_on_combo_achieved)
	if has_node("/root/AchievementManager"):
		get_node("/root/AchievementManager").achievement_unlocked.connect(_on_achievement_unlocked)
	if NetworkManager.has_signal("game_rules_updated"):
		NetworkManager.game_rules_updated.connect(_sync_mode_hud_visibility)
	if NetworkManager.has_signal("economy_money_changed"):
		NetworkManager.economy_money_changed.connect(_on_economy_money_changed)
	if NetworkManager.has_signal("chase_event"):
		NetworkManager.chase_event.connect(_on_chase_event)
	if NetworkManager.has_signal("chase_state_updated"):
		NetworkManager.chase_state_updated.connect(_refresh_chase_banner)
	if NetworkManager.has_signal("gun_master_stage_changed"):
		NetworkManager.gun_master_stage_changed.connect(_on_gun_master_stage_changed)
	SettingsManager.touch_layout_changed.connect(_update_stick_and_button_positions)
	_refresh_scoreboard()
	_update_stick_and_button_positions()
	call_deferred("_update_stick_and_button_positions")
	if not NetworkManager.is_agent_clash_mode() and not NetworkManager.is_chase_mode() and not NetworkManager.is_gun_master_mode() and not NetworkManager.are_all_guns_blocked():
		_open_preset_selector(PRESET_SELECT_DURATION)
	_refresh_gun_master_banner()
	_refresh_team_score_banner()


const ModeIntroBannerScript = preload("res://scripts/ModeIntroBanner.gd")
var _countdown_lbl: Label = null
var _countdown_was_active: bool = false
var _countdown_fight_tween: Tween = null
var _mode_intro_banner: Control = null


func _setup_countdown_label() -> void:
	_countdown_lbl = Label.new()
	_countdown_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_countdown_lbl.set_anchors_preset(Control.PRESET_CENTER)
	_countdown_lbl.offset_left = -220
	_countdown_lbl.offset_right = 220
	_countdown_lbl.offset_top = -90
	_countdown_lbl.offset_bottom = 30
	_countdown_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_countdown_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_countdown_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_countdown_lbl.add_theme_font_size_override("font_size", 76)
	_countdown_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.95))
	_countdown_lbl.add_theme_constant_override("outline_size", 10)
	_countdown_lbl.visible = false
	add_child(_countdown_lbl)

	_mode_intro_banner = ModeIntroBannerScript.new()
	_mode_intro_banner.z_index = 120
	_mode_intro_banner.finished.connect(func():
		if _pending_preset_open_after_intro:
			_pending_preset_open_after_intro = false
			_open_preset_selector(_pending_preset_duration)
	)
	add_child(_mode_intro_banner)


var _pending_preset_open_after_intro: bool = false
var _pending_preset_duration: float = PRESET_SELECT_DURATION


func play_mode_intro_announcement() -> void:
	if not is_instance_valid(_mode_intro_banner):
		return
	if NetworkManager.is_shooting_range_mode():
		return
	# Defer Gun Preset / Buy Menu until the mode announcement banner finishes
	if is_instance_valid(_preset_overlay) and _preset_overlay.visible:
		_pending_preset_open_after_intro = true
		_pending_preset_duration = _preset_time_left if _preset_time_left > 0.0 else PRESET_SELECT_DURATION
		_preset_overlay.visible = false
		_set_preset_pause(false)
	var title: String = "GUN GAME"
	var subtitle: String = "FREE-FOR-ALL ARENA"
	var c_main := Color(0.80, 0.08, 0.10)
	var c_hot := Color(1.0, 0.24, 0.14)
	if NetworkManager.is_agent_clash_mode():
		title = "AGENT CLASH"
		subtitle = "UNIQUE ABILITIES & ULTIMATES"
		c_main = Color(0.80, 0.08, 0.10)
		c_hot = Color(1.0, 0.24, 0.14)
	elif NetworkManager.is_gun_master_mode():
		title = "WEAPON MASTER"
		subtitle = "14-STAGE KILL LADDER"
		c_main = Color(0.82, 0.34, 0.06)
		c_hot = Color(1.0, 0.56, 0.12)
	elif NetworkManager.is_chase_mode():
		title = "CHASE MODE"
		subtitle = "ELIMINATION — OUTRUN THE CHASER" if NetworkManager.chase_elimination else "TAG MATCH — DON'T BE IT"
		c_main = Color(0.56, 0.10, 0.72)
		c_hot = Color(0.86, 0.22, 0.95)
	elif NetworkManager.is_team_mode():
		title = "TEAM BATTLE"
		subtitle = "FIRST TEAM TO 100 KILLS"
		c_main = Color(0.10, 0.36, 0.82)
		c_hot = Color(0.22, 0.64, 1.0)
	_mode_intro_banner.play_intro(title, subtitle, c_main, c_hot)


func is_mode_intro_playing() -> bool:
	return is_instance_valid(_mode_intro_banner) and _mode_intro_banner.is_playing()


func update_start_countdown(remaining: float) -> void:
	if not is_instance_valid(_countdown_lbl):
		return
	if remaining > 0.0:
		_countdown_was_active = true
		if is_instance_valid(_mode_intro_banner) and _mode_intro_banner.is_playing():
			_countdown_lbl.visible = false
			return
		var sec_num: int = int(ceil(remaining))
		_countdown_lbl.visible = true
		_countdown_lbl.modulate = Color(1.0, 0.86, 0.28, 1.0)
		_countdown_lbl.text = "GET READY\n%d" % sec_num
	elif _countdown_was_active:
		_countdown_was_active = false
		_countdown_lbl.visible = true
		_countdown_lbl.text = "FIGHT!"
		_countdown_lbl.modulate = Color(0.40, 1.0, 0.58, 1.0)
		if _countdown_fight_tween != null and _countdown_fight_tween.is_valid():
			_countdown_fight_tween.kill()
		_countdown_fight_tween = create_tween()
		_countdown_fight_tween.tween_interval(0.35)
		_countdown_fight_tween.tween_property(_countdown_lbl, "modulate:a", 0.0, 0.35)
		_countdown_fight_tween.tween_callback(func():
			if is_instance_valid(_countdown_lbl):
				_countdown_lbl.visible = false
		)


func _exit_tree() -> void:
	_set_preset_pause(false)


func _process(delta: float) -> void:
	var cur_vp_size: Vector2 = get_viewport().get_visible_rect().size
	if cur_vp_size != _last_layout_vp_size:
		_last_layout_vp_size = cur_vp_size
		_update_stick_and_button_positions()
	if not get_tree().paused:
		_tick_killfeed(delta)
		_tick_chat_toasts(delta)
	_push_input_to_player()
	_update_scope_overlay()
	_hud_redraw_accum += delta
	var do_hud_redraw: bool = false
	if _hud_redraw_accum >= 0.05:
		_hud_redraw_accum = 0.0
		do_hud_redraw = true
	if NetworkManager.is_agent_clash_mode():
		_ready_fx_time += delta
		if do_hud_redraw:
			for ab_b in [_btn_ability_1, _btn_ability_2, _btn_ability_3, _btn_ult]:
				if is_instance_valid(ab_b) and ab_b.has_meta("ready_fx"):
					var rfx: Control = ab_b.get_meta("ready_fx") as Control
					if is_instance_valid(rfx) and rfx.visible:
						rfx.queue_redraw()
	_target_refresh_accum += delta
	if _target_refresh_accum >= 0.12:
		_target_refresh_accum = 0.0
		if NetworkManager.is_agent_clash_mode():
			_refresh_top_info_pill()
		_refresh_pick_button()
		_refresh_throw_button()
		if NetworkManager.is_gun_master_mode() and is_instance_valid(_btn_ability_1) and _btn_ability_1.visible and local_player != null and is_instance_valid(local_player):
			var d_cd: float = float(local_player.get("chase_dash_cd"))
			var lbl1: Label = _btn_ability_1.get_meta("status_lbl") as Label if _btn_ability_1.has_meta("status_lbl") else null
			if lbl1 != null:
				lbl1.text = "" if d_cd <= 0.0 else "%.0fs" % ceilf(d_cd)
				lbl1.visible = d_cd > 0.0
				lbl1.modulate = Color(1.0, 0.92, 0.45)
			_btn_ability_1.modulate = Color(1, 1, 1, 1) if d_cd <= 0.0 else Color(0.52, 0.56, 0.64, 0.85)
	if is_instance_valid(_flashbang_overlay):
		var fb_t: float = float(local_player.get("flashbang_timer")) if local_player != null else 0.0
		_flashbang_overlay.visible = fb_t > 0.01
		if _flashbang_overlay.visible:
			var fb_col: Color = (local_player.get("flashbang_color") as Color) if (local_player != null and "flashbang_color" in local_player) else Color.WHITE
			var fb_alpha: float = 1.0 if fb_t > 0.35 else clampf(fb_t / 0.35, 0.0, 1.0)
			_flashbang_overlay.color = Color(fb_col.r, fb_col.g, fb_col.b, fb_alpha)
	var in_lz: bool = local_player != null and is_instance_valid(local_player) and bool(local_player.get("in_lightning_zone")) and (not bool(local_player.get("is_dead")))
	if is_instance_valid(_lightning_zone_overlay):
		_lightning_zone_overlay.visible = in_lz
		if in_lz:
			var lz_p: float = 0.14 + 0.10 * sin(Time.get_ticks_msec() * 0.012)
			_lightning_zone_overlay.color = Color(0.08, 0.42, 1.0, lz_p)
	if is_instance_valid(_lightning_warn_lbl):
		_lightning_warn_lbl.visible = in_lz
		if in_lz:
			_lightning_warn_lbl.modulate.a = 0.65 + 0.35 * sin(Time.get_ticks_msec() * 0.015)
	if do_hud_redraw and is_instance_valid(_indicator_overlay):
		_indicator_overlay.queue_redraw()
	if is_instance_valid(_cull_debug_overlay):
		var show_box: bool = NetworkManager.debug_cull_visual and NetworkManager.culling_enabled
		_cull_debug_overlay.visible = show_box
		if show_box and do_hud_redraw:
			_cull_debug_overlay.queue_redraw()
	if is_instance_valid(_cull_debug_label):
		var show_stats: bool = _perf_stats_visible or NetworkManager.debug_cull_visual
		_cull_debug_label.visible = show_stats
		if show_stats and do_hud_redraw:
			var vis_c: int = 0
			var culled_c: int = 0
			for p in NetworkManager.get_players_cached():
				if not is_instance_valid(p) or bool(p.get("is_local_human")):
					continue
				var rig: Node = p.get("_modular_rig") as Node
				if rig != null and bool(rig.get("_is_offscreen")):
					culled_c += 1
				else:
					vis_c += 1
			var arena_n: Node = get_parent()
			if arena_n != null:
				var inters: Variant = arena_n.get("_interactables")
				if inters is Array:
					for it in inters:
						if is_instance_valid(it):
							if it.get_meta("_cull_hid", false):
								culled_c += 1
							elif bool(it.get("visible")):
								vis_c += 1
				var crates: Variant = arena_n.get("_crate_nodes")
				if crates is Array:
					for cr in crates:
						if cr is Dictionary and bool(cr.get("active", false)):
							var ar: Node = cr.get("area", null) as Node
							if is_instance_valid(ar):
								if bool(ar.get("visible")):
									vis_c += 1
								else:
									culled_c += 1
				var statics: Variant = arena_n.get("_static_map_visuals")
				if statics is Array:
					for sv in statics:
						if sv is Dictionary:
							var snd: Node = sv.get("node", null) as Node
							if is_instance_valid(snd):
								if bool(snd.get("visible")):
									vis_c += 1
								else:
									culled_c += 1
			var dc: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			var nodes_cnt: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
			var vram_mb: float = Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0
			var ram_mb: float = Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0
			var cull_tag: String = "ON" if NetworkManager.culling_enabled else "OFF"
			_cull_debug_label.text = "PERF  •  CULL: %s  |  WORLD VISIBLE: %d  |  CULLED: %d\nDRAW CALLS: %d  |  NODES: %d  |  VRAM: %.1f MB  |  RAM: %.1f MB" % [cull_tag, vis_c, culled_c, dc, nodes_cnt, vram_mb, ram_mb]
	if is_instance_valid(_diag_label):
		_diag_label.visible = SettingsManager.show_diagnostics
		if _diag_label.visible:
			_diag_label.text = "FPS: %d | PLAYERS: %d" % [Engine.get_frames_per_second(), NetworkManager.get_players_cached().size()]
	if is_instance_valid(_btn_shoe) and _btn_shoe.visible and local_player != null:
		_btn_shoe.text = ""
		var has_held: bool = is_instance_valid(local_player.get("held_time_bomb")) or (not str(local_player.get("held_prop_kind")).is_empty()) or (int(local_player.get("grabbed_player_id")) != 0) or (not (local_player.get("held_throwables") as Array).is_empty())
		var w_t: float = float(local_player.get("_shoe_windup_timer"))
		var cd_t: float = float(local_player.get("shoe_cooldown_timer"))
		if has_held:
			_btn_shoe.modulate = Color(1.0, 0.92, 0.55)
		elif w_t > 0.01:
			_btn_shoe.modulate = Color(1.0, 0.78, 0.28)
		elif cd_t > 0.05:
			_btn_shoe.modulate = Color(0.55, 0.58, 0.65)
		else:
			_btn_shoe.modulate = Color.WHITE

	if is_instance_valid(_preset_overlay) and _preset_overlay.visible and not NetworkManager.is_test_mode() and not NetworkManager.is_scene_loading():
		_preset_time_left = maxf(0.0, _preset_time_left - delta)
		if is_instance_valid(_preset_timer_label) and NetworkManager.economy_mode:
			_preset_timer_label.text = "BUY MENU (%ds) — TAP PRESET OR SAVE (GLOCK)" % int(ceilf(_preset_time_left))
		if _preset_time_left <= 0.001:
			if NetworkManager.economy_mode:
				_confirm_eco_save()
			else:
				var fallback_idx: int = _chosen_preset_idx if _chosen_preset_idx >= 0 else 0
				_confirm_preset(fallback_idx)

	if Input.is_action_just_pressed("open_lobby"):
		NetworkManager.go_to_lobby()


func _update_scope_overlay() -> void:
	if is_instance_valid(_scope_overlay):
		_scope_overlay.visible = false


func bind_local_player(player: Node) -> void:
	local_player = player
	if local_player == null:
		return
	local_player.health_changed.connect(_on_health_changed)
	local_player.fuel_changed.connect(_on_fuel_changed)
	local_player.ammo_changed.connect(_on_ammo_changed)
	local_player.weapon_changed.connect(_on_weapon_changed)
	local_player.died_signal.connect(_on_player_died)
	local_player.respawned_signal.connect(_on_player_respawned)
	if local_player.has_signal("bombs_changed"):
		local_player.bombs_changed.connect(_on_bombs_changed)
	if local_player.has_signal("zoom_changed"):
		local_player.zoom_changed.connect(_on_zoom_changed)
	if local_player.has_signal("agent_state_changed"):
		local_player.agent_state_changed.connect(_on_agent_state_changed)
	if local_player.has_signal("nearby_weapon_changed"):
		local_player.nearby_weapon_changed.connect(_on_nearby_weapon_changed)
	if local_player.has_signal("nearby_interactable_changed"):
		local_player.nearby_interactable_changed.connect(_on_nearby_interactable_changed)
	if local_player.has_signal("held_prop_changed"):
		local_player.held_prop_changed.connect(_on_held_prop_changed)
	if local_player.has_signal("agent_abilities_changed"):
		local_player.agent_abilities_changed.connect(func():
			_refresh_agent_hud(local_player.ability_cooldowns, local_player.ability_max_cooldowns, local_player.held_throwable_id, local_player.stun_timer)
		)
	if local_player.has_signal("chase_abilities_changed"):
		local_player.chase_abilities_changed.connect(_on_chase_abilities_changed)
	if NetworkManager.economy_mode and not NetworkManager.is_agent_clash_mode() and not NetworkManager.is_chase_mode():
		if local_player.has_method("apply_eco_glock_only"):
			local_player.apply_eco_glock_only()
	elif not NetworkManager.random_guns_mode and not NetworkManager.is_chase_mode():
		if _chosen_preset_idx >= 0 and not NetworkManager.is_agent_clash_mode() and local_player.has_method("apply_gun_preset"):
			local_player.apply_gun_preset(_chosen_preset_idx)
		if not _chosen_bomb_type.is_empty() and not NetworkManager.is_agent_clash_mode() and local_player.has_method("set_bomb_type"):
			local_player.set_bomb_type(_chosen_bomb_type)
	_on_fuel_changed(float(local_player.get("jetpack_fuel")), 100.0)
	_on_bombs_changed(int(local_player.get("bomb_count")), str(local_player.get("bomb_type")))
	if NetworkManager.is_chase_mode() and bool(local_player.get("is_chase_soul")):
		_on_zoom_changed(int(local_player.get("chase_soul_zoom_level")), 3)
	elif local_player.has_method("get_max_zoom_level"):
		_on_zoom_changed(int(local_player.get("current_zoom_level")), local_player.get_max_zoom_level())
	_sync_mode_hud_visibility()
	if NetworkManager.is_agent_clash_mode():
		_refresh_agent_hud(local_player.ability_cooldowns, local_player.ability_max_cooldowns, local_player.held_throwable_id, local_player.stun_timer)


func _hide_all_gameplay_controls() -> void:
	for ctrl in [
		_stick_canvas, _top_bar_node, _btn_reload, _btn_switch, _btn_bomb,
		_btn_knife, _btn_shoe, _btn_zoom, _btn_presets, _btn_pickup,
		_btn_interact, _btn_throw_prop, _btn_ability_1, _btn_ability_2,
		_btn_ability_3, _btn_ult, _respawn_panel, _chase_banner,
		_gun_master_banner, _team_score_banner, _drawer_panel, _preset_overlay
	]:
		if is_instance_valid(ctrl):
			ctrl.visible = false


func _sync_mode_hud_visibility() -> void:
	if NetworkManager.match_over or (is_instance_valid(_match_end_overlay) and _match_end_overlay.visible):
		_hide_all_gameplay_controls()
		return
	if is_instance_valid(_stick_canvas):
		_stick_canvas.visible = true
	if is_instance_valid(_top_bar_node):
		_top_bar_node.visible = true
	var is_agent: bool = NetworkManager.is_agent_clash_mode()
	var is_chase: bool = NetworkManager.is_chase_mode()
	var is_soul: bool = is_chase and local_player != null and is_instance_valid(local_player) and bool(local_player.get("is_chase_soul"))
	var hide_guns: bool = is_agent or is_chase
	var is_gm: bool = NetworkManager.is_gun_master_mode()
	var gm_throw: bool = is_gm and local_player != null and is_instance_valid(local_player) and local_player.has_method("is_gun_master_throwables_stage") and bool(local_player.call("is_gun_master_throwables_stage"))
	var gm_knife: bool = is_gm and local_player != null and is_instance_valid(local_player) and local_player.has_method("is_gun_master_knife_stage") and bool(local_player.call("is_gun_master_knife_stage"))
	var all_guns_blk: bool = NetworkManager.are_all_guns_blocked()
	if is_instance_valid(_btn_reload):
		_btn_reload.visible = (not hide_guns) and (not gm_throw) and (not gm_knife) and (not all_guns_blk)
	if is_instance_valid(_btn_switch):
		_btn_switch.visible = (not hide_guns) and (not is_gm) and (not all_guns_blk)
	if is_instance_valid(_btn_bomb):
		_btn_bomb.visible = gm_throw or ((not hide_guns) and (not is_gm) and NetworkManager.allow_explosives)
	if is_instance_valid(_btn_knife):
		_btn_knife.visible = not hide_guns
	if is_instance_valid(_btn_presets):
		_btn_presets.visible = NetworkManager.is_test_mode() and not hide_guns and not NetworkManager.random_guns_mode and not is_gm and not all_guns_blk
	_refresh_gun_master_banner()
	_refresh_team_score_banner()
	if is_instance_valid(_btn_zoom):
		_btn_zoom.visible = (not hide_guns) or (is_chase and is_soul)
	_refresh_throw_button()
	_refresh_pick_button()
	if (hide_guns or NetworkManager.random_guns_mode) and is_instance_valid(_preset_overlay):
		_preset_overlay.visible = false
		_set_preset_pause(false)
	if is_instance_valid(_btn_zoom):
		_btn_zoom.visible = is_soul
	if is_instance_valid(_btn_ability_1):
		_btn_ability_1.visible = is_agent or (is_chase and not is_soul) or gm_knife
		if gm_knife:
			var ic1: TextureRect = _btn_ability_1.get_meta("icon_rect") as TextureRect if _btn_ability_1.has_meta("icon_rect") else null
			if is_instance_valid(ic1):
				ic1.texture = AgentData.get_ability_icon_texture("dash_speed")
				ic1.custom_minimum_size = Vector2(36, 36)
	if is_instance_valid(_btn_ability_2):
		_btn_ability_2.visible = is_agent or (is_chase and not is_soul)
	if is_instance_valid(_btn_ability_3):
		_btn_ability_3.visible = is_agent
	if is_instance_valid(_btn_ult):
		_btn_ult.visible = is_agent
	if is_chase:
		_ensure_chase_hud_banner()
		_refresh_chase_banner()
	elif is_instance_valid(_chase_banner):
		_chase_banner.visible = false
	if is_agent and local_player != null:
		_refresh_top_info_pill()
	elif is_instance_valid(_stun_banner):
		_stun_banner.visible = false
		_refresh_top_info_pill()


func _clamp_control_pos(center_px: Vector2, ctrl_size: Vector2, vp_size: Vector2) -> Vector2:
	var m: Dictionary = UIStyle.get_safe_area_margins(get_viewport())
	var min_x: float = 10.0 + float(m["left"])
	var max_x: float = maxf(min_x, vp_size.x - ctrl_size.x - 10.0 - float(m["right"]))
	var min_y: float = 10.0 + float(m["top"])
	var max_y: float = maxf(min_y, vp_size.y - ctrl_size.y - 10.0 - float(m["bottom"]))
	return Vector2(
		clampf(center_px.x - ctrl_size.x * 0.5, min_x, max_x),
		clampf(center_px.y - ctrl_size.y * 0.5, min_y, max_y)
	)


func _apply_control_layout(ctrl: Control, key: String, vp_size: Vector2) -> void:
	if not is_instance_valid(ctrl):
		return
	var sc: float = SettingsManager.get_touch_element_scale(key)
	var rot_deg: float = SettingsManager.get_touch_element_rot(key)
	ctrl.pivot_offset = ctrl.size * 0.5
	ctrl.scale = Vector2(sc, sc)
	ctrl.rotation = deg_to_rad(rot_deg)
	ctrl.position = _clamp_control_pos(SettingsManager.get_touch_element_px(key, vp_size), ctrl.size, vp_size)


func _update_stick_and_button_positions() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var m: Dictionary = UIStyle.get_safe_area_margins(get_viewport())
	var l_sc: float = SettingsManager.get_touch_element_scale("left_stick")
	var r_sc: float = SettingsManager.get_touch_element_scale("right_stick")
	var l_rad: float = STICK_RADIUS * l_sc
	var r_rad: float = STICK_RADIUS * r_sc
	var pad_l: float = l_rad + 14.0 + float(m["left"])
	var pad_r: float = r_rad + 14.0 + float(m["right"])
	var pad_t_l: float = l_rad + 14.0 + float(m["top"])
	var pad_b_l: float = l_rad + 14.0 + float(m["bottom"])
	var pad_t_r: float = r_rad + 14.0 + float(m["top"])
	var pad_b_r: float = r_rad + 14.0 + float(m["bottom"])
	_left_center = SettingsManager.get_touch_element_px("left_stick", vp_size)
	_left_center.x = clampf(_left_center.x, pad_l, maxf(pad_l, vp_size.x - l_rad - 14.0 - float(m["right"])))
	_left_center.y = clampf(_left_center.y, pad_t_l, maxf(pad_t_l, vp_size.y - pad_b_l))
	_right_center = SettingsManager.get_touch_element_px("right_stick", vp_size)
	_right_center.x = clampf(_right_center.x, r_rad + 14.0 + float(m["left"]), maxf(r_rad + 14.0 + float(m["left"]), vp_size.x - pad_r))
	_right_center.y = clampf(_right_center.y, pad_t_r, maxf(pad_t_r, vp_size.y - pad_b_r))

	_apply_control_layout(_btn_reload, "btn_reload", vp_size)
	_apply_control_layout(_btn_switch, "btn_switch", vp_size)
	_apply_control_layout(_btn_bomb, "btn_bomb", vp_size)
	_apply_control_layout(_btn_knife, "btn_bomb" if NetworkManager.is_gun_master_mode() else "btn_knife", vp_size)
	_apply_control_layout(_btn_shoe, "btn_shoe", vp_size)
	_apply_control_layout(_btn_zoom, "btn_zoom", vp_size)
	_apply_control_layout(_btn_presets, "btn_presets", vp_size)
	_apply_control_layout(_btn_pickup, "btn_pickup", vp_size)
	_apply_control_layout(_btn_interact, "btn_interact", vp_size)
	_apply_control_layout(_btn_throw_prop, "btn_throw_prop", vp_size)
	_apply_control_layout(_btn_ability_1, "btn_switch" if NetworkManager.is_gun_master_mode() else "ability_0", vp_size)
	_apply_control_layout(_btn_ability_2, "ability_1", vp_size)
	_apply_control_layout(_btn_ability_3, "ability_2", vp_size)
	_apply_control_layout(_btn_ult, "ability_3", vp_size)

	if is_instance_valid(_top_bar_node):
		var tb_sc: float = SettingsManager.get_touch_element_scale("top_bar_hud")
		var tb_rot: float = SettingsManager.get_touch_element_rot("top_bar_hud")
		var tb_pos: Vector2 = SettingsManager.get_touch_element_px("top_bar_hud", vp_size)
		var avail_w: float = maxf(320.0, vp_size.x - 20.0 - float(m["left"]) - float(m["right"]))
		_top_bar_node.size.x = avail_w
		_top_bar_node.pivot_offset = _top_bar_node.size * 0.5
		_top_bar_node.scale = Vector2(tb_sc, tb_sc)
		_top_bar_node.rotation = deg_to_rad(tb_rot)
		_top_bar_node.position = Vector2(
			clampf(tb_pos.x - _top_bar_node.size.x * 0.5, 10.0 + float(m["left"]), maxf(10.0 + float(m["left"]), vp_size.x - _top_bar_node.size.x - 10.0 - float(m["right"]))),
			maxf(6.0 + float(m["top"]), tb_pos.y - _top_bar_node.size.y * 0.5)
		)

	var editing_layout: bool = is_instance_valid(_layout_overlay) and _layout_overlay.visible
	if is_instance_valid(_top_bar_node) and is_instance_valid(_top_hud_box) and not editing_layout:
		var tb_sc_eff: float = _top_bar_node.scale.x
		var hb_min: Vector2 = _top_hud_box.get_combined_minimum_size()
		var hb_w: float = maxf(_top_hud_box.size.x, hb_min.x) * tb_sc_eff
		var hb_h: float = maxf(maxf(_top_hud_box.size.y, hb_min.y), _top_bar_node.size.y) * tb_sc_eff
		var tb_cx: float = _top_bar_node.position.x + _top_bar_node.size.x * 0.5
		var hb_rect := Rect2(Vector2(tb_cx - hb_w * 0.5, _top_bar_node.position.y), Vector2(hb_w, hb_h))
		var hb_padded := hb_rect.grow(8.0)
		var fps_guard := Rect2(4.0, 2.0, 74.0, 26.0) if OS.has_feature("editor") else Rect2()
		var below_tb_y: float = hb_rect.end.y + 8.0

		if is_instance_valid(_btn_zoom):
			var z_sz: Vector2 = _btn_zoom.size * _btn_zoom.scale
			var z_rect := Rect2(_btn_zoom.position, z_sz)
			if z_rect.intersects(hb_padded) or (OS.has_feature("editor") and z_rect.intersects(fps_guard)):
				_btn_zoom.position.y = maxf(_btn_zoom.position.y, below_tb_y)
				z_rect.position = _btn_zoom.position
			if is_instance_valid(_btn_presets):
				var p_sz: Vector2 = _btn_presets.size * _btn_presets.scale
				var p_rect := Rect2(_btn_presets.position, p_sz)
				if p_rect.intersects(hb_padded) or (OS.has_feature("editor") and p_rect.intersects(fps_guard)):
					_btn_presets.position.y = maxf(_btn_presets.position.y, below_tb_y)
					p_rect.position = _btn_presets.position
				if _btn_zoom.visible and p_rect.intersects(z_rect.grow(6.0)):
					_btn_presets.position.x = minf(vp_size.x - p_sz.x - 10.0, z_rect.end.x + 10.0)
			for sub_btn in [_btn_throw_prop, _btn_shoe]:
				if is_instance_valid(sub_btn):
					var sb_sz: Vector2 = sub_btn.size * sub_btn.scale
					var sb_rect := Rect2(sub_btn.position, sb_sz)
					if sb_rect.intersects(z_rect.grow(6.0)):
						sub_btn.position.y = minf(vp_size.y - sb_sz.y - 10.0, z_rect.end.y + 8.0)

		if is_instance_valid(_perf_bar):
			var perf_expanded: bool = _perf_stats_visible or NetworkManager.debug_cull_visual
			var perf_w: float = 246.0 if perf_expanded else 68.0
			var perf_left: float = vp_size.x - 10.0 - perf_w
			var perf_top: float = (hb_rect.end.y + 6.0) if (perf_left < hb_rect.end.x + 8.0) else 8.0
			_perf_bar.offset_top = perf_top
			_perf_bar.offset_bottom = perf_top + 28.0
			if is_instance_valid(_cull_debug_label):
				var dbg_top: float = maxf(hb_rect.end.y + 6.0, (_perf_bar.offset_bottom + 4.0) if perf_top > 10.0 else (hb_rect.end.y + 6.0))
				_cull_debug_label.offset_top = dbg_top
				_cull_debug_label.offset_bottom = dbg_top + 52.0

	if is_instance_valid(_stick_canvas):
		_stick_canvas.queue_redraw()
	_update_killfeed_offset()
	if is_instance_valid(_layout_overlay) and _layout_overlay.visible:
		_position_hud_layout_handles()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(_layout_overlay) and _layout_overlay.visible:
			_layout_overlay.visible = false
			_sync_offline_pause_state()
		elif is_instance_valid(_live_kda_overlay) and _live_kda_overlay.visible:
			_live_kda_overlay.visible = false
		elif is_instance_valid(_drawer_panel):
			if not NetworkManager.match_over:
				_drawer_panel.visible = not _drawer_panel.visible
				_sync_offline_pause_state()


func _input(event: InputEvent) -> void:
	if OS.has_feature("editor") and event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo and (event as InputEventKey).keycode == KEY_F9:
		NetworkManager.debug_cull_visual = not NetworkManager.debug_cull_visual
		if NetworkManager.debug_cull_visual:
			_perf_stats_visible = true
		_sync_perf_debug_buttons()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(_layout_overlay) and _layout_overlay.visible:
		if not _dragging_key.is_empty():
			if event is InputEventMouseMotion:
				_move_hud_layout_handle(_dragging_key, (event as InputEventMouseMotion).position - _drag_center_offset)
			elif event is InputEventMouseButton and not (event as InputEventMouseButton).pressed:
				_dragging_key = ""
			elif event is InputEventScreenDrag:
				_move_hud_layout_handle(_dragging_key, (event as InputEventScreenDrag).position - _drag_center_offset)
			elif event is InputEventScreenTouch and not (event as InputEventScreenTouch).pressed:
				_dragging_key = ""
		return

	if is_instance_valid(_preset_overlay) and _preset_overlay.visible:
		return

	if is_instance_valid(_live_kda_overlay) and _live_kda_overlay.visible:
		if event is InputEventKey and (event as InputEventKey).pressed and (event as InputEventKey).keycode == KEY_ESCAPE:
			_set_live_kda_visible(false)
			get_viewport().set_input_as_handled()
		return

	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed:
			if _is_over_control(te.position):
				return
			var l_rad: float = STICK_RADIUS * SettingsManager.get_touch_element_scale("left_stick")
			var r_rad: float = STICK_RADIUS * SettingsManager.get_touch_element_scale("right_stick")
			if te.position.distance_to(_left_center) <= l_rad + 28.0 and _left_touch_idx == -1:
				_left_touch_idx = te.index
				_update_left_stick(te.position)
				get_viewport().set_input_as_handled()
			elif te.position.distance_to(_right_center) <= r_rad + 28.0 and _right_touch_idx == -1:
				_right_touch_idx = te.index
				_update_right_stick(te.position)
				if local_player != null and is_instance_valid(local_player):
					var snap_norm: Vector2 = _right_knob_offset / maxf(1.0, r_rad)
					local_player.virtual_aim = snap_norm
					if local_player.has_method("snap_virtual_aim"):
						local_player.snap_virtual_aim(snap_norm)
				get_viewport().set_input_as_handled()
		else:
			if te.index == _left_touch_idx:
				_left_touch_idx = -1
				_left_knob_offset = Vector2.ZERO
				_stick_canvas.queue_redraw()
			elif te.index == _right_touch_idx:
				_right_touch_idx = -1
				_right_knob_offset = Vector2.ZERO
				_stick_canvas.queue_redraw()

	elif event is InputEventScreenDrag:
		var de := event as InputEventScreenDrag
		if de.index == _left_touch_idx:
			_update_left_stick(de.position)
		elif de.index == _right_touch_idx:
			_update_right_stick(de.position)

	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				var l_rad: float = STICK_RADIUS * SettingsManager.get_touch_element_scale("left_stick")
				var r_rad: float = STICK_RADIUS * SettingsManager.get_touch_element_scale("right_stick")
				if mb.position.distance_to(_left_center) <= l_rad + 28.0:
					_left_mouse_active = true
					_update_left_stick(mb.position)
					get_viewport().set_input_as_handled()
				elif mb.position.distance_to(_right_center) <= r_rad + 28.0:
					_right_mouse_active = true
					_update_right_stick(mb.position)
					if local_player != null and is_instance_valid(local_player):
						var snap_norm_m: Vector2 = _right_knob_offset / maxf(1.0, r_rad)
						local_player.virtual_aim = snap_norm_m
						if local_player.has_method("snap_virtual_aim"):
							local_player.snap_virtual_aim(snap_norm_m)
					get_viewport().set_input_as_handled()
			else:
				if _left_mouse_active:
					_left_mouse_active = false
					_left_knob_offset = Vector2.ZERO
					_stick_canvas.queue_redraw()
				if _right_mouse_active:
					_right_mouse_active = false
					_right_knob_offset = Vector2.ZERO
					_stick_canvas.queue_redraw()

	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _left_mouse_active:
			_update_left_stick(mm.position)
		if _right_mouse_active:
			_update_right_stick(mm.position)


func _is_over_control(screen_pos: Vector2) -> bool:
	if is_instance_valid(_layout_overlay) and _layout_overlay.visible:
		return true
	if is_instance_valid(_drawer_panel) and _drawer_panel.visible:
		if _drawer_panel.get_global_rect().has_point(screen_pos):
			return true
	if is_instance_valid(_preset_overlay) and _preset_overlay.visible:
		if _preset_overlay.get_global_rect().has_point(screen_pos):
			return true
	if is_instance_valid(_live_kda_overlay) and _live_kda_overlay.visible:
		return true
	if is_instance_valid(_btn_interact) and _btn_interact.visible:
		if _btn_interact.get_global_rect().has_point(screen_pos):
			return true
	var hovered: Control = get_viewport().gui_get_hovered_control()
	if hovered != null and hovered is BaseButton:
		return hovered.get_global_rect().has_point(screen_pos)
	return false


func _update_left_stick(pos: Vector2) -> void:
	var l_rad: float = STICK_RADIUS * SettingsManager.get_touch_element_scale("left_stick")
	var delta_v: Vector2 = pos - _left_center
	if delta_v.length() > l_rad:
		delta_v = delta_v.normalized() * l_rad
	_left_knob_offset = delta_v
	_stick_canvas.queue_redraw()


func _update_right_stick(pos: Vector2) -> void:
	var r_rad: float = STICK_RADIUS * SettingsManager.get_touch_element_scale("right_stick")
	var delta_v: Vector2 = pos - _right_center
	if delta_v.length() > r_rad:
		delta_v = delta_v.normalized() * r_rad
	_right_knob_offset = delta_v
	_stick_canvas.queue_redraw()


func _push_input_to_player() -> void:
	if local_player == null or not is_instance_valid(local_player):
		return
	var ui_blocking: bool = (
		(is_instance_valid(_layout_overlay) and _layout_overlay.visible)
		or (is_instance_valid(_preset_overlay) and _preset_overlay.visible)
		or (is_instance_valid(_drawer_panel) and _drawer_panel.visible)
		or (is_instance_valid(_live_kda_overlay) and _live_kda_overlay.visible)
	)
	if ui_blocking:
		local_player.virtual_move = Vector2.ZERO
		local_player.virtual_jetpack = false
		local_player.virtual_aim = Vector2.ZERO
		local_player.virtual_fire = false
		local_player.pointer_over_ui = true
		return
	var l_rad: float = maxf(1.0, STICK_RADIUS * SettingsManager.get_touch_element_scale("left_stick"))
	var left_norm: Vector2 = _left_knob_offset / l_rad
	var r_rad: float = maxf(1.0, STICK_RADIUS * SettingsManager.get_touch_element_scale("right_stick"))
	var right_norm: Vector2 = _right_knob_offset / r_rad
	local_player.virtual_move = left_norm
	local_player.virtual_jetpack = (left_norm.y < -0.16)
	var r_held: bool = (_right_touch_idx != -1) or _right_mouse_active
	local_player.virtual_aim = right_norm if r_held else Vector2.ZERO
	local_player.virtual_fire = r_held and (right_norm.length() > AIM_FIRE_THRESHOLD)

	var hovered: Control = get_viewport().gui_get_hovered_control()
	local_player.pointer_over_ui = (hovered != null and hovered != _stick_canvas) or _left_mouse_active or _right_mouse_active or (_left_touch_idx != -1) or (_right_touch_idx != -1)


func _on_stick_canvas_draw() -> void:
	var l_sc: float = SettingsManager.get_touch_element_scale("left_stick")
	var l_rot: float = deg_to_rad(SettingsManager.get_touch_element_rot("left_stick"))
	var r_sc: float = SettingsManager.get_touch_element_scale("right_stick")
	var r_rot: float = deg_to_rad(SettingsManager.get_touch_element_rot("right_stick"))

	# Left Stick: High-res forged tactical circular dial ring + beveled metallic knob
	_stick_canvas.draw_set_transform(_left_center, l_rot, Vector2(l_sc, l_sc))
	var ring_rect := Rect2(-STICK_RADIUS, -STICK_RADIUS, STICK_RADIUS * 2.0, STICK_RADIUS * 2.0)
	_stick_canvas.draw_texture_rect(TEX_JOY_MOVE_RING, ring_rect, false, Color(1.0, 1.0, 1.0, 0.75))
	_stick_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var l_knob_sz := Vector2(KNOB_RADIUS * 2.15 * l_sc, KNOB_RADIUS * 2.15 * l_sc)
	var l_knob_pos := _left_center + _left_knob_offset
	var l_active: bool = (_left_knob_offset.length() > 4.0)
	_stick_canvas.draw_texture_rect(TEX_JOY_MOVE_KNOB, Rect2(l_knob_pos - l_knob_sz * 0.5, l_knob_sz), false, Color(1.08, 1.08, 1.08, 0.85) if l_active else Color(1.0, 1.0, 1.0, 0.75))

	# Right Stick: High-res forged tactical firing reticle dial ring + crimson-amber knob
	_stick_canvas.draw_set_transform(_right_center, r_rot, Vector2(r_sc, r_sc))
	var r_held: bool = (_right_touch_idx != -1) or _right_mouse_active
	var is_firing_zone: bool = r_held and (_right_knob_offset.length() > STICK_RADIUS * r_sc * AIM_FIRE_THRESHOLD)
	_stick_canvas.draw_texture_rect(TEX_JOY_AIM_RING, ring_rect, false, Color(1.12, 1.02, 1.02, 0.85) if is_firing_zone else Color(1.0, 1.0, 1.0, 0.75))
	if r_held and not is_firing_zone:
		_stick_canvas.draw_arc(Vector2.ZERO, STICK_RADIUS * AIM_FIRE_THRESHOLD, 0.0, TAU, 48, Color(1.0, 0.86, 0.42, 0.32), 1.8, true)
	if is_firing_zone:
		_stick_canvas.draw_arc(Vector2.ZERO, STICK_RADIUS - 3.0, 0.0, TAU, 64, Color(1.0, 0.34, 0.24, 0.75), 3.0, true)
	_stick_canvas.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var r_knob_sz := Vector2(KNOB_RADIUS * 2.15 * r_sc, KNOB_RADIUS * 2.15 * r_sc)
	var r_knob_pos := _right_center + _right_knob_offset
	_stick_canvas.draw_texture_rect(TEX_JOY_AIM_KNOB, Rect2(r_knob_pos - r_knob_sz * 0.5, r_knob_sz), false, Color(1.16, 1.05, 1.05, 0.85) if is_firing_zone else Color(1.0, 1.0, 1.0, 0.75))


func _on_indicator_overlay_draw() -> void:
	if local_player == null or not is_instance_valid(local_player):
		return
	if NetworkManager.is_chase_mode() and not bool(local_player.get("is_chase_soul")):
		return
	if local_player.has_method("is_alive") and not local_player.is_alive():
		return
	var vp: Viewport = get_viewport()
	if vp == null:
		return
	var vp_size: Vector2 = vp.get_visible_rect().size
	var screen_center: Vector2 = vp_size * 0.5
	var c_xform: Transform2D = vp.get_canvas_transform()
	var half_bounds: Vector2 = Vector2(maxf(20.0, screen_center.x - INDICATOR_EDGE_MARGIN), maxf(20.0, screen_center.y - INDICATOR_EDGE_MARGIN))

	for p in NetworkManager.get_players_cached():
		if p == local_player or not is_instance_valid(p):
			continue
		if p.has_method("is_alive") and not p.is_alive():
			continue
		var world_dist: float = local_player.global_position.distance_to(p.global_position)
		if world_dist > INDICATOR_MAX_RANGE:
			continue
		var sp: Vector2 = c_xform * p.global_position
		if sp.x >= 0.0 and sp.x <= vp_size.x and sp.y >= 0.0 and sp.y <= vp_size.y:
			continue

		var dir: Vector2 = sp - screen_center
		if dir.length_squared() < 0.01:
			continue
		var sx: float = half_bounds.x / maxf(0.001, absf(dir.x))
		var sy: float = half_bounds.y / maxf(0.001, absf(dir.y))
		var edge_pos: Vector2 = screen_center + dir * minf(sx, sy)
		var ang: float = dir.angle()

		var base_col: Color = NetworkManager.get_team_color(int(p.get("color_index")))
		if NetworkManager.is_team_mode() and int(p.get("team_id")) == int(local_player.get("team_id")):
			base_col = Color(0.28, 0.90, 0.52)
		var alpha: float = lerpf(0.95, 0.45, clampf(world_dist / INDICATOR_MAX_RANGE, 0.0, 1.0))
		var col := Color(base_col.r, base_col.g, base_col.b, alpha)

		_indicator_overlay.draw_circle(edge_pos, 14.0, Color(0.05, 0.08, 0.12, alpha * 0.65))
		_indicator_overlay.draw_set_transform(edge_pos, ang, Vector2.ONE)
		var arrow_pts := PackedVector2Array([
			Vector2(14.0, 0.0),
			Vector2(-7.0, -9.0),
			Vector2(-3.0, 0.0),
			Vector2(-7.0, 9.0)
		])
		_indicator_overlay.draw_colored_polygon(arrow_pts, col)
		_indicator_overlay.draw_polyline(PackedVector2Array([
			Vector2(14.0, 0.0), Vector2(-7.0, -9.0), Vector2(-7.0, 9.0), Vector2(14.0, 0.0)
		]), Color(1.0, 1.0, 1.0, alpha * 0.8), 1.5)
		_indicator_overlay.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _variant_for_color(col: Color) -> String:
	if col.r > 0.82 and col.g < 0.45 and col.b < 0.45:
		return "red"
	if col.r > 0.82 and col.g > 0.72 and col.b < 0.45:
		return "gold"
	if col.r > 0.82 and col.g > 0.40:
		return "orange"
	if col.g > 0.75 and col.r < 0.50:
		return "green"
	if col.b > 0.82 and col.r > 0.60:
		return "purple"
	if col.b > 0.85 and col.g > 0.80:
		return "sky"
	return "blue"


func _make_panel_style(bg: Color, border: Color) -> StyleBox:
	var variant: String = _variant_for_color(border)
	return UIStyle.make_card_stylebox(variant, Color(1.0, 1.0, 1.0, clampf(bg.a, 0.92, 1.0)), 18, 13)


func _on_scope_overlay_draw() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var center: Vector2 = vp_size * 0.5
	var radius: float = minf(vp_size.x, vp_size.y) * 0.44
	var vig_col := Color(0.02, 0.04, 0.03, 0.42)
	var line_col := Color(0.18, 0.92, 0.48, 0.52)

	# Peripheral scope bars (leave clean center aperture visible for 2D combat)
	var bar_w: float = maxf(0.0, center.x - radius)
	var bar_h: float = maxf(0.0, center.y - radius)
	if bar_w > 0.0:
		_scope_overlay.draw_rect(Rect2(0.0, 0.0, bar_w, vp_size.y), vig_col)
		_scope_overlay.draw_rect(Rect2(vp_size.x - bar_w, 0.0, bar_w, vp_size.y), vig_col)
	if bar_h > 0.0:
		_scope_overlay.draw_rect(Rect2(bar_w, 0.0, vp_size.x - bar_w * 2.0, bar_h), vig_col)
		_scope_overlay.draw_rect(Rect2(bar_w, vp_size.y - bar_h, vp_size.x - bar_w * 2.0, bar_h), vig_col)

	_scope_overlay.draw_arc(center, radius, 0.0, TAU, 72, Color(0.05, 0.12, 0.08, 0.85), 6.0)
	_scope_overlay.draw_arc(center, radius - 3.0, 0.0, TAU, 72, line_col, 1.5)

	# Subtle tactical reticle lines & mil-dot ticks
	_scope_overlay.draw_line(Vector2(center.x - radius, center.y), Vector2(center.x - 42.0, center.y), line_col, 1.5)
	_scope_overlay.draw_line(Vector2(center.x + 42.0, center.y), Vector2(center.x + radius, center.y), line_col, 1.5)
	_scope_overlay.draw_line(Vector2(center.x, center.y - radius), Vector2(center.x, center.y - 42.0), line_col, 1.5)
	_scope_overlay.draw_line(Vector2(center.x, center.y + 42.0), Vector2(center.x, center.y + radius), line_col, 1.5)
	for tick in range(-3, 4):
		if tick == 0:
			continue
		var d: float = float(tick) * 48.0
		_scope_overlay.draw_line(Vector2(center.x + d, center.y - 5.0), Vector2(center.x + d, center.y + 5.0), line_col, 1.5)
		_scope_overlay.draw_line(Vector2(center.x - 5.0, center.y + d), Vector2(center.x + 5.0, center.y + d), line_col, 1.5)


func _make_hud_btn_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	return sb


func _style_action_button(btn: Button, _bg: Color, border: Color, font_sz: int = 15) -> void:
	UIStyle.style_layer_button(btn, _variant_for_color(border), "", 12, 8)
	btn.add_theme_font_size_override("font_size", font_sz)


func _touch_variant_for_color(border: Color, bg: Color) -> String:
	if border.r > 0.85 and border.g > 0.85 and border.b > 0.85:
		if bg.g > bg.r + 0.10 and bg.g > bg.b + 0.05:
			return "green"
		if bg.b > bg.r + 0.10 and bg.g > bg.r + 0.04:
			return "sky"
		return "steel"
	if border.r > 0.80 and border.g < 0.45 and border.b < 0.45:
		return "red"
	if border.g > 0.75 and border.r < 0.55:
		return "green"
	if border.b > 0.80 and border.r > 0.58 and border.g < 0.65:
		return "purple"
	if border.r > 0.78 and border.g > 0.45:
		return "gold"
	if border.b > 0.75 and border.g > 0.58:
		return "sky"
	return "steel"


func _style_circle_btn(btn: Button, bg: Color, border: Color, diameter: int, font_sz: int = 12) -> void:
	var variant: String = _touch_variant_for_color(border, bg)
	UIStyle.style_touch_circle_button(btn, variant, diameter, font_sz)
	btn.size = Vector2(diameter, diameter)


func _make_compact_glass_style() -> StyleBox:
	var sb := UIStyle.make_panel_stylebox("topbar", 28, 10)
	sb.modulate_color = Color(1.0, 1.0, 1.0, 0.95)
	return sb


func _build_ui() -> void:
	_scope_overlay = Control.new()
	_scope_overlay.name = "SniperScopeOverlay"
	_scope_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scope_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scope_overlay.visible = false
	_scope_overlay.draw.connect(_on_scope_overlay_draw)
	add_child(_scope_overlay)

	_stick_canvas = Control.new()
	_stick_canvas.name = "VirtualStickOverlay"
	_stick_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stick_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stick_canvas.draw.connect(_on_stick_canvas_draw)
	add_child(_stick_canvas)

	_indicator_overlay = Control.new()
	_indicator_overlay.name = "OffscreenIndicatorOverlay"
	_indicator_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_indicator_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_indicator_overlay.draw.connect(_on_indicator_overlay_draw)
	add_child(_indicator_overlay)

	# Full-Width Responsive Top Bar (positioned via SettingsManager.touch_layout["top_bar_hud"])
	var top_bar := HBoxContainer.new()
	top_bar.anchor_left = 0.0
	top_bar.anchor_right = 1.0
	top_bar.offset_left = 10
	top_bar.offset_right = -10
	top_bar.offset_top = 8
	top_bar.offset_bottom = 86
	top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_theme_constant_override("separation", 8)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_bar)
	_top_bar_node = top_bar

	_btn_zoom = Button.new()
	_btn_zoom.text = ""
	_btn_zoom.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(_btn_zoom, Color(0.10, 0.16, 0.24, 0.85), Color(0.42, 0.86, 1.0, 0.95), 76, 16)
	_attach_btn_icon(_btn_zoom, "zoom", Color(0.45, 0.88, 1.0))
	_btn_zoom.pressed.connect(func():
		if local_player != null and local_player.has_method("cycle_zoom"):
			local_player.cycle_zoom()
	)
	add_child(_btn_zoom)

	_btn_presets = Button.new()
	_btn_presets.text = "KIT"
	_btn_presets.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(_btn_presets, Color(0.14, 0.16, 0.22, 0.65), Color(1.0, 1.0, 1.0, 0.85), 74, 16)
	_btn_presets.pressed.connect(func():
		SettingsManager.play_ui_click()
		_open_preset_selector(PRESET_SELECT_DURATION)
	)
	add_child(_btn_presets)

	var left_spacer := Control.new()
	left_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(left_spacer)

	# Unified Top HUD Box: HP/Gas + Menu | Weapon/Agent + Ammo | K/A/D | Timer | Chat
	var hud_box := PanelContainer.new()
	hud_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hud_box.add_theme_stylebox_override("panel", _make_compact_glass_style())
	top_bar.add_child(hud_box)
	_top_hud_box = hud_box
	hud_box.resized.connect(func(): call_deferred("_update_stick_and_button_positions"))

	var hud_h := HBoxContainer.new()
	hud_h.add_theme_constant_override("separation", 14)
	hud_box.add_child(hud_h)

	var lv := VBoxContainer.new()
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	lv.add_theme_constant_override("separation", 4)
	hud_h.add_child(lv)

	var hp_row := HBoxContainer.new()
	hp_row.add_theme_constant_override("separation", 6)
	lv.add_child(hp_row)
	_hp_label = Label.new()
	_hp_label.z_index = 2
	_hp_label.text = "HP"
	_hp_label.custom_minimum_size = Vector2(56, 0)
	_hp_label.add_theme_font_size_override("font_size", 14)
	_hp_label.modulate = Color(1.0, 0.45, 0.82)
	hp_row.add_child(_hp_label)

	_hp_bar = ProgressBar.new()
	_hp_bar.max_value = 100
	_hp_bar.value = 100
	_hp_bar.show_percentage = false
	_hp_bar.custom_minimum_size = Vector2(148, 20)
	_hp_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIStyle.style_hud_progress_bar(_hp_bar, Color(0.95, 0.28, 0.44))
	hp_row.add_child(_hp_bar)

	var fuel_row := HBoxContainer.new()
	fuel_row.add_theme_constant_override("separation", 6)
	lv.add_child(fuel_row)
	_fuel_label = Label.new()
	_fuel_label.z_index = 2
	_fuel_label.text = "GAS"
	_fuel_label.custom_minimum_size = Vector2(56, 0)
	_fuel_label.add_theme_font_size_override("font_size", 13)
	_fuel_label.modulate = Color(0.42, 0.78, 1.0)
	fuel_row.add_child(_fuel_label)

	_fuel_bar = ProgressBar.new()
	_fuel_bar.max_value = 100
	_fuel_bar.value = 100
	_fuel_bar.show_percentage = false
	_fuel_bar.custom_minimum_size = Vector2(148, 20)
	_fuel_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIStyle.style_hud_progress_bar(_fuel_bar, Color(0.24, 0.78, 1.0))
	fuel_row.add_child(_fuel_bar)

	var drawer_btn := Button.new()
	drawer_btn.text = "MENU"
	drawer_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	drawer_btn.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(drawer_btn, Color(0.12, 0.16, 0.24, 0.72), Color(1.0, 1.0, 1.0, 0.78), 46, 13)
	hud_h.add_child(drawer_btn)

	_test_bot_btn = Button.new()
	_test_bot_btn.custom_minimum_size = Vector2(96, 40)
	_test_bot_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_test_bot_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(_test_bot_btn, Color(0.08, 0.24, 0.26, 0.94), Color(0.24, 0.86, 0.82), 13)
	_test_bot_btn.visible = NetworkManager.is_test_mode()
	_test_bot_btn.pressed.connect(func():
		NetworkManager.test_bot_behavior = (NetworkManager.test_bot_behavior + 1) % 3
		_refresh_test_bot_btn()
	)
	hud_h.add_child(_test_bot_btn)

	_test_chase_role_btn = Button.new()
	_test_chase_role_btn.custom_minimum_size = Vector2(114, 40)
	_test_chase_role_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_test_chase_role_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(_test_chase_role_btn, Color(0.28, 0.12, 0.14, 0.94), Color(1.0, 0.38, 0.30), 12)
	_test_chase_role_btn.visible = NetworkManager.is_test_mode() and NetworkManager.is_chase_mode()
	_test_chase_role_btn.pressed.connect(func():
		var cur_chaser: bool = local_player != null and is_instance_valid(local_player) and bool(local_player.get("is_chase_chaser"))
		var arena_nd: Node = get_tree().current_scene
		if arena_nd != null and arena_nd.has_method("set_chase_practice_role"):
			arena_nd.call("set_chase_practice_role", not cur_chaser)
		_refresh_test_bot_btn()
	)
	hud_h.add_child(_test_chase_role_btn)

	_test_timer_btn = Button.new()
	_test_timer_btn.custom_minimum_size = Vector2(96, 40)
	_test_timer_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_test_timer_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(_test_timer_btn, Color(0.14, 0.18, 0.28, 0.94), Color(0.45, 0.85, 1.0), 12)
	_test_timer_btn.visible = NetworkManager.is_test_mode()
	_test_timer_btn.pressed.connect(func():
		NetworkManager.test_timer_enabled = not NetworkManager.test_timer_enabled
		if NetworkManager.test_timer_enabled and NetworkManager.match_time_left <= 0.0:
			NetworkManager.match_time_left = float(NetworkManager.snap_match_minutes(NetworkManager.match_duration_minutes) * 60)
		_on_match_timer_updated(NetworkManager.match_time_left)
		_refresh_test_bot_btn()
	)
	hud_h.add_child(_test_timer_btn)

	_agent_swap_row = HBoxContainer.new()
	_agent_swap_row.add_theme_constant_override("separation", 4)
	_agent_swap_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_agent_swap_row.visible = NetworkManager.is_test_mode() and NetworkManager.is_agent_clash_mode()
	hud_h.add_child(_agent_swap_row)

	var prev_ag_btn := Button.new()
	prev_ag_btn.text = "<"
	prev_ag_btn.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(prev_ag_btn, Color(0.18, 0.12, 0.28, 0.85), Color(0.78, 0.48, 1.0, 0.9), 40, 16)
	prev_ag_btn.pressed.connect(func():
		if local_player != null and local_player.has_method("switch_agent_in_game"):
			local_player.switch_agent_in_game(int(local_player.get("archetype_id")) - 1)
	)
	_agent_swap_row.add_child(prev_ag_btn)

	var next_ag_btn := Button.new()
	next_ag_btn.text = ">"
	next_ag_btn.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(next_ag_btn, Color(0.18, 0.12, 0.28, 0.85), Color(0.78, 0.48, 1.0, 0.9), 40, 16)
	next_ag_btn.pressed.connect(func():
		if local_player != null and local_player.has_method("switch_agent_in_game"):
			local_player.switch_agent_in_game(int(local_player.get("archetype_id")) + 1)
	)
	_agent_swap_row.add_child(next_ag_btn)

	var sep1 := ColorRect.new()
	sep1.custom_minimum_size = Vector2(2, 36)
	sep1.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sep1.color = Color(1.0, 1.0, 1.0, 0.20)
	hud_h.add_child(sep1)

	var w_row := HBoxContainer.new()
	w_row.add_theme_constant_override("separation", 8)
	w_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hud_h.add_child(w_row)

	var atlas := AtlasTexture.new()
	atlas.atlas = WeaponData.TEX_SELECTION_SHEET
	atlas.region = Rect2(0, 0, 256, 128)
	_weapon_icon = TextureRect.new()
	_weapon_icon.texture = atlas
	_weapon_icon.custom_minimum_size = Vector2(76, 40)
	_weapon_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_weapon_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_weapon_icon.mouse_filter = Control.MOUSE_FILTER_STOP
	_weapon_icon.gui_input.connect(func(ev: InputEvent):
		var pressed: bool = (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed) or (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
		if pressed and local_player != null and local_player.has_method("drop_picked_up_gun"):
			local_player.drop_picked_up_gun()
	)
	w_row.add_child(_weapon_icon)

	var p_atlas := AtlasTexture.new()
	p_atlas.region = Rect2(0, 0, 128, 128)
	_agent_portrait = TextureRect.new()
	_agent_portrait.texture = p_atlas
	_agent_portrait.custom_minimum_size = Vector2(54, 54)
	_agent_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_agent_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_agent_portrait.clip_contents = true
	_agent_portrait.visible = false
	var hat_atlas := AtlasTexture.new()
	hat_atlas.region = Rect2(0, 0, 128, 128)
	_agent_hat_overlay = TextureRect.new()
	_agent_hat_overlay.texture = hat_atlas
	_agent_hat_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_agent_hat_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_agent_hat_overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_agent_portrait.add_child(_agent_hat_overlay)
	w_row.add_child(_agent_portrait)

	var w_info := VBoxContainer.new()
	w_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w_info.alignment = BoxContainer.ALIGNMENT_CENTER
	w_info.add_theme_constant_override("separation", 1)
	w_row.add_child(w_info)

	_weapon_name_label = Label.new()
	_weapon_name_label.z_index = 2
	_weapon_name_label.text = "AK47"
	_weapon_name_label.clip_text = true
	_weapon_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_weapon_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_weapon_name_label.custom_minimum_size = Vector2(114, 0)
	_weapon_name_label.add_theme_font_size_override("font_size", 14)
	w_info.add_child(_weapon_name_label)

	_ammo_label = Label.new()
	_ammo_label.z_index = 2
	_ammo_label.text = "30 / 30"
	_ammo_label.clip_text = true
	_ammo_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_ammo_label.add_theme_font_size_override("font_size", 15)
	_ammo_label.modulate = Color(1.0, 0.88, 0.4)
	w_info.add_child(_ammo_label)

	var sec_atlas := AtlasTexture.new()
	sec_atlas.atlas = WeaponData.TEX_SELECTION_SHEET
	sec_atlas.region = Rect2(0, 0, 256, 128)
	_secondary_weapon_icon = TextureRect.new()
	_secondary_weapon_icon.texture = sec_atlas
	_secondary_weapon_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_secondary_weapon_icon.custom_minimum_size = Vector2(72, 40)
	_secondary_weapon_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_secondary_weapon_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_secondary_weapon_icon.modulate = Color(0.85, 0.90, 0.96, 0.82)
	_secondary_weapon_icon.visible = false
	_secondary_weapon_icon.mouse_filter = Control.MOUSE_FILTER_STOP
	_secondary_weapon_icon.gui_input.connect(func(ev: InputEvent):
		var pressed: bool = (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed) or (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
		if pressed and local_player != null and local_player.has_method("cycle_weapon"):
			local_player.cycle_weapon()
	)
	w_row.add_child(_secondary_weapon_icon)

	_bomb_hud_icon = BombHudIcon.new()
	_bomb_hud_icon.custom_minimum_size = Vector2(40, 40)
	_bomb_hud_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_bomb_hud_icon.mouse_filter = Control.MOUSE_FILTER_STOP
	_bomb_hud_icon.gui_input.connect(func(ev: InputEvent):
		var pressed: bool = (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed) or (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT)
		if pressed and local_player != null and local_player.has_method("cycle_bomb_type"):
			local_player.cycle_bomb_type()
	)
	_bomb_hud_icon.visible = false
	w_row.add_child(_bomb_hud_icon)

	_bomb_hud_label = Label.new()
	_bomb_hud_label.text = "3"
	_bomb_hud_label.add_theme_font_size_override("font_size", 14)
	_bomb_hud_label.modulate = Color(1.0, 0.72, 0.35)
	_bomb_hud_label.visible = false
	w_row.add_child(_bomb_hud_label)

	_econ_hud_cash_lbl = Label.new()
	_econ_hud_cash_lbl.text = "$850"
	_econ_hud_cash_lbl.add_theme_font_size_override("font_size", 16)
	_econ_hud_cash_lbl.modulate = Color(0.45, 0.96, 0.62)
	_econ_hud_cash_lbl.visible = false
	w_row.add_child(_econ_hud_cash_lbl)

	var tp_atlas := AtlasTexture.new()
	tp_atlas.region = Rect2(0, 0, 128, 128)
	_target_portrait = TextureRect.new()
	_target_portrait.texture = tp_atlas
	_target_portrait.custom_minimum_size = Vector2(50, 50)
	_target_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_target_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_target_portrait.clip_contents = true
	_target_portrait.visible = false
	var th_atlas := AtlasTexture.new()
	th_atlas.region = Rect2(0, 0, 128, 128)
	_target_hat_overlay = TextureRect.new()
	_target_hat_overlay.texture = th_atlas
	_target_hat_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_target_hat_overlay.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_target_hat_overlay.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_target_portrait.add_child(_target_hat_overlay)
	w_row.add_child(_target_portrait)

	var kad_sep := ColorRect.new()
	kad_sep.custom_minimum_size = Vector2(2, 36)
	kad_sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	kad_sep.color = Color(1.0, 1.0, 1.0, 0.20)
	hud_h.add_child(kad_sep)

	_kad_label = Label.new()
	_kad_label.text = "K:0  A:0  D:0"
	_kad_label.add_theme_font_size_override("font_size", 15)
	_kad_label.modulate = Color(1.0, 0.90, 0.45)
	_kad_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_kad_label.visible = NetworkManager.is_chase_mode()
	hud_h.add_child(_kad_label)

	_kad_btn = Button.new()
	_kad_btn.text = "K:0  A:0  D:0"
	_kad_btn.custom_minimum_size = Vector2(0, 36)
	_kad_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_kad_btn.focus_mode = Control.FOCUS_NONE
	_kad_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_kad_btn.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_kad_btn.add_theme_font_size_override("font_size", 15)
	_kad_btn.add_theme_color_override("font_color", Color(1.0, 0.90, 0.45))
	_kad_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.65))
	_kad_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.82, 0.25))
	var kad_sb := StyleBoxFlat.new()
	kad_sb.bg_color = Color(0.08, 0.12, 0.18, 0.72)
	kad_sb.border_width_left = 1
	kad_sb.border_width_right = 1
	kad_sb.border_width_top = 1
	kad_sb.border_width_bottom = 1
	kad_sb.border_color = Color(1.0, 0.86, 0.34, 0.48)
	kad_sb.corner_radius_top_left = 6
	kad_sb.corner_radius_top_right = 6
	kad_sb.corner_radius_bottom_left = 6
	kad_sb.corner_radius_bottom_right = 6
	kad_sb.content_margin_left = 10
	kad_sb.content_margin_right = 10
	kad_sb.content_margin_top = 4
	kad_sb.content_margin_bottom = 4
	var kad_sb_hover := kad_sb.duplicate() as StyleBoxFlat
	kad_sb_hover.bg_color = Color(0.14, 0.20, 0.30, 0.90)
	kad_sb_hover.border_color = Color(1.0, 0.90, 0.45, 0.92)
	var kad_sb_press := kad_sb.duplicate() as StyleBoxFlat
	kad_sb_press.bg_color = Color(0.20, 0.16, 0.06, 0.92)
	kad_sb_press.border_color = Color(1.0, 0.86, 0.26, 1.0)
	_kad_btn.add_theme_stylebox_override("normal", kad_sb)
	_kad_btn.add_theme_stylebox_override("hover", kad_sb_hover)
	_kad_btn.add_theme_stylebox_override("pressed", kad_sb_press)
	_kad_btn.visible = not NetworkManager.is_chase_mode()
	_kad_btn.pressed.connect(_toggle_live_kda_table)
	hud_h.add_child(_kad_btn)
	_kad_score_rich = RichTextLabel.new()
	_kad_score_rich.bbcode_enabled = true
	_kad_score_rich.fit_content = false
	_kad_score_rich.scroll_active = false
	_kad_score_rich.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kad_score_rich.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_kad_score_rich.add_theme_font_override("normal_font", UIStyle.FONT_MAIN)
	_kad_score_rich.add_theme_font_override("bold_font", UIStyle.FONT_MAIN)
	_kad_score_rich.add_theme_font_size_override("normal_font_size", 14)
	_kad_score_rich.add_theme_font_size_override("bold_font_size", 14)
	_kad_score_rich.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_kad_score_rich.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_kad_btn.add_child(_kad_score_rich)

	_timer_sep = ColorRect.new()
	_timer_sep.custom_minimum_size = Vector2(2, 36)
	_timer_sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_timer_sep.color = Color(1.0, 1.0, 1.0, 0.20)
	_timer_sep.visible = (not NetworkManager.is_test_mode()) or NetworkManager.test_timer_enabled
	hud_h.add_child(_timer_sep)

	_match_timer_pill = PanelContainer.new()
	_match_timer_pill.custom_minimum_size = Vector2(66, 0)
	_match_timer_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var empty_sb := StyleBoxEmpty.new()
	_match_timer_pill.add_theme_stylebox_override("panel", empty_sb)
	_match_timer_pill.visible = (not NetworkManager.is_test_mode()) or NetworkManager.test_timer_enabled
	hud_h.add_child(_match_timer_pill)

	_match_timer_label = Label.new()
	_match_timer_label.z_index = 2
	_match_timer_label.custom_minimum_size = Vector2(66, 0)
	_match_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var init_mins: int = NetworkManager.snap_match_minutes(NetworkManager.match_duration_minutes)
	_match_timer_label.text = "%02d:00" % init_mins
	_match_timer_label.add_theme_font_size_override("font_size", 17)
	_match_timer_label.modulate = Color(0.95, 0.96, 1.0)
	_match_timer_pill.add_child(_match_timer_label)

	_chat_toggle_btn = Button.new()
	_chat_toggle_btn.text = "CHAT"
	_chat_toggle_btn.custom_minimum_size = Vector2(88, 40)
	_chat_toggle_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_chat_toggle_btn.focus_mode = Control.FOCUS_NONE
	UIStyle.style_layer_button(_chat_toggle_btn, "blue", "", 10, 4)
	_chat_toggle_btn.add_theme_font_size_override("font_size", 15)
	hud_h.add_child(_chat_toggle_btn)

	var right_spacer := Control.new()
	right_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(right_spacer)

	# Circular Translucent Touch Action Buttons (positioned via SettingsManager.touch_layout)
	_btn_reload = Button.new()
	_btn_reload.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(_btn_reload, Color(0.10, 0.16, 0.26, 0.85), Color(0.38, 0.86, 1.0, 0.95), 70, 14)
	_attach_btn_icon(_btn_reload, "reload", Color(0.35, 0.85, 1.0))
	_btn_reload.pressed.connect(func():
		if local_player != null:
			local_player.start_reload()
	)
	add_child(_btn_reload)

	_btn_switch = Button.new()
	_btn_switch.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(_btn_switch, Color(0.20, 0.16, 0.08, 0.85), Color(1.0, 0.80, 0.28, 0.95), 70, 14)
	_attach_btn_icon(_btn_switch, "swap", Color(0.95, 0.78, 0.35))
	_btn_switch.pressed.connect(func():
		if local_player != null:
			local_player.cycle_weapon()
	)
	add_child(_btn_switch)

	_btn_bomb = Button.new()
	_btn_bomb.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(_btn_bomb, Color(0.22, 0.14, 0.08, 0.85), Color(1.0, 0.72, 0.24, 0.95), 78, 14)
	_attach_btn_icon(_btn_bomb, "bomb", Color(1.0, 0.62, 0.28))
	_btn_bomb.pressed.connect(func():
		if local_player != null and local_player.has_method("throw_bomb"):
			local_player.throw_bomb()
	)
	add_child(_btn_bomb)

	_btn_knife = Button.new()
	_btn_knife.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(_btn_knife, Color(0.18, 0.12, 0.16, 0.88), Color(0.96, 0.36, 0.38, 0.95), 72, 14)
	_attach_btn_icon(_btn_knife, "knife", Color(0.96, 0.36, 0.38))
	_btn_knife.pressed.connect(func():
		if local_player != null and local_player.has_method("try_knife_attack"):
			local_player.try_knife_attack()
	)
	add_child(_btn_knife)

	_btn_shoe = Button.new()
	_btn_shoe.offset_left = 14
	_btn_shoe.offset_top = 96
	_btn_shoe.offset_right = 94
	_btn_shoe.offset_bottom = 176
	_btn_shoe.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(_btn_shoe, Color(0.10, 0.22, 0.16, 0.85), Color(0.35, 0.95, 0.68, 0.95), 80, 16)
	_attach_btn_icon(_btn_shoe, "throw", Color(0.35, 0.95, 0.68))
	_btn_shoe.pressed.connect(func():
		if local_player != null and local_player.has_method("throw_held_item"):
			local_player.throw_held_item()
			_refresh_throw_button()
			_refresh_pick_button()
	)
	add_child(_btn_shoe)

	_btn_pickup = Button.new()
	_btn_pickup.focus_mode = Control.FOCUS_NONE
	_btn_pickup.visible = false
	_style_circle_btn(_btn_pickup, Color(0.10, 0.36, 0.22, 0.88), Color(0.45, 1.0, 0.65, 0.95), 78, 15)
	_attach_btn_icon(_btn_pickup, "pick", Color(0.45, 1.0, 0.65))
	_btn_pickup.pressed.connect(func():
		if local_player != null and is_instance_valid(local_player) and local_player.has_method("find_pickup_time_bomb"):
			var tb: Node2D = local_player.find_pickup_time_bomb()
			if tb != null and local_player.has_method("pickup_time_bomb") and local_player.pickup_time_bomb(tb):
				_refresh_pick_button()
				_refresh_throw_button()
				return
		if not NetworkManager.is_agent_clash_mode() and _nearby_crate_idx >= 0:
			pickup_weapon_requested.emit(_nearby_crate_idx)
			return
		if local_player != null and is_instance_valid(local_player) and local_player.has_method("find_grabbable_player"):
			var tgt: Node2D = local_player.find_grabbable_player()
			if tgt != null and local_player.has_method("grab_player"):
				local_player.grab_player(tgt)
				_refresh_pick_button()
				_refresh_throw_button()
				return
		if _nearby_pick_inter_idx >= 0:
			interact_requested.emit(_nearby_pick_inter_idx)
			_refresh_pick_button()
			_refresh_throw_button()
	)
	add_child(_btn_pickup)

	_btn_interact = Button.new()
	_btn_interact.focus_mode = Control.FOCUS_NONE
	_btn_interact.visible = false
	_style_circle_btn(_btn_interact, Color(0.14, 0.28, 0.44, 0.90), Color(0.42, 0.85, 1.0, 0.95), 78, 13)
	_attach_btn_icon(_btn_interact, "use", Color(0.42, 0.85, 1.0))
	_btn_interact.pressed.connect(func():
		if _nearby_inter_idx >= 0:
			interact_requested.emit(_nearby_inter_idx)
	)
	add_child(_btn_interact)

	_btn_throw_prop = Button.new()
	_btn_throw_prop.offset_left = 14
	_btn_throw_prop.offset_top = 190
	_btn_throw_prop.offset_right = 102
	_btn_throw_prop.offset_bottom = 278
	_btn_throw_prop.focus_mode = Control.FOCUS_NONE
	_btn_throw_prop.visible = false
	_style_circle_btn(_btn_throw_prop, Color(0.45, 0.24, 0.10, 0.90), Color(1.0, 0.78, 0.36, 0.95), 88, 15)
	_attach_btn_icon(_btn_throw_prop, "prop", Color(1.0, 0.78, 0.36))
	_btn_throw_prop.pressed.connect(func():
		if local_player != null and local_player.has_method("throw_held_prop"):
			local_player.throw_held_prop()
	)
	add_child(_btn_throw_prop)

	# Individually draggable circular Agent Ability Buttons
	_btn_ability_1 = _create_agent_btn("ABIL 1", Color(0.24, 0.20, 0.06, 0.94), Color(1.0, 0.84, 0.24), 0)
	_btn_ability_2 = _create_agent_btn("ABIL 2", Color(0.10, 0.18, 0.30, 0.94), Color(0.45, 0.95, 0.65), 1)
	_btn_ability_3 = _create_agent_btn("ABIL 3", Color(0.18, 0.14, 0.30, 0.94), Color(0.76, 0.50, 1.0), 2)
	_btn_ult = _create_agent_btn("ULTIMATE", Color(0.32, 0.08, 0.10, 0.96), Color(1.0, 0.28, 0.28), 3)
	add_child(_btn_ability_1)
	add_child(_btn_ability_2)
	add_child(_btn_ability_3)
	add_child(_btn_ult)

	_stun_banner = PanelContainer.new()
	_stun_banner.anchor_left = 0.5
	_stun_banner.anchor_right = 0.5
	_stun_banner.offset_left = -130
	_stun_banner.offset_right = 130
	_stun_banner.offset_top = 18
	_stun_banner.offset_bottom = 60
	_stun_banner.visible = false
	_stun_banner.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.20, 0.32, 0.94), Color(0.38, 0.94, 1.0, 0.98)))
	add_child(_stun_banner)

	_stun_label = Label.new()
	_stun_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stun_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stun_label.add_theme_font_size_override("font_size", 18)
	_stun_label.modulate = Color(0.55, 0.96, 1.0)
	_stun_label.text = "STUNNED!"
	_stun_banner.add_child(_stun_label)

	_sync_mode_hud_visibility()

	# Top-Right WiFi Chat Panel (toggled by _chat_toggle_btn in top_bar)
	_chat_panel = PanelContainer.new()
	_chat_panel.anchor_left = 1.0
	_chat_panel.anchor_right = 1.0
	_chat_panel.offset_left = -232
	_chat_panel.offset_right = -12
	_chat_panel.offset_top = 64
	_chat_panel.offset_bottom = 318
	_chat_panel.visible = false
	_chat_panel.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("blue", Color(1.0, 1.0, 1.0, 0.94), 16, 13))
	add_child(_chat_panel)

	var chat_vbox := VBoxContainer.new()
	chat_vbox.add_theme_constant_override("separation", 6)
	_chat_panel.add_child(chat_vbox)

	_chat_log = RichTextLabel.new()
	_chat_log.bbcode_enabled = true
	_chat_log.scroll_following = true
	_chat_log.custom_minimum_size = Vector2(190, 120)
	_chat_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_chat_log.add_theme_font_size_override("normal_font_size", 13)
	chat_vbox.add_child(_chat_log)

	var emoji_row := GridContainer.new()
	emoji_row.columns = 4
	emoji_row.add_theme_constant_override("h_separation", 4)
	emoji_row.add_theme_constant_override("v_separation", 4)
	chat_vbox.add_child(emoji_row)
	for em in ["HAHA", "GG", "NICE", "OUCH", "WHAT?!", "BOOM", "RIP"]:
		var eb := Button.new()
		eb.text = em
		eb.focus_mode = Control.FOCUS_NONE
		eb.custom_minimum_size = Vector2(0, 26)
		eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UIStyle.style_layer_button(eb, "blue", "", 8, 3)
		eb.add_theme_font_size_override("font_size", 10)
		eb.pressed.connect(_send_tease_emoji.bind(em))
		emoji_row.add_child(eb)

	var input_row := HBoxContainer.new()
	input_row.add_theme_constant_override("separation", 6)
	chat_vbox.add_child(input_row)
	_chat_input = LineEdit.new()
	_chat_input.placeholder_text = "WiFi Chat..."
	_chat_input.custom_minimum_size = Vector2(0, 34)
	_chat_input.add_theme_font_size_override("font_size", 13)
	_chat_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chat_input.max_length = 80
	_chat_input.text_submitted.connect(func(_t: String): _send_chat_text())
	input_row.add_child(_chat_input)
	var send_btn := Button.new()
	send_btn.text = "SEND"
	send_btn.custom_minimum_size = Vector2(56, 34)
	send_btn.focus_mode = Control.FOCUS_NONE
	UIStyle.style_layer_button(send_btn, "green", "", 10, 4)
	send_btn.add_theme_font_size_override("font_size", 12)
	send_btn.pressed.connect(_send_chat_text)
	input_row.add_child(send_btn)

	_chat_toggle_btn.pressed.connect(func():
		SettingsManager.play_ui_click()
		_chat_panel.visible = not _chat_panel.visible
		if _chat_panel.visible:
			_chat_toggle_btn.text = "CHAT"
		if is_instance_valid(_chat_toast_label):
			_chat_toast_label.visible = (not _chat_panel.visible) and (not _chat_toast_items.is_empty())
		_update_killfeed_offset()
	)

	# Floating borderless chat lines under CHAT button (no box, fades away)
	_chat_toast_label = RichTextLabel.new()
	_chat_toast_label.bbcode_enabled = true
	_chat_toast_label.fit_content = true
	_chat_toast_label.scroll_active = false
	_chat_toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chat_toast_label.anchor_left = 1.0
	_chat_toast_label.anchor_right = 1.0
	_chat_toast_label.offset_left = -360
	_chat_toast_label.offset_right = -12
	_chat_toast_label.offset_top = 64
	_chat_toast_label.offset_bottom = 152
	_chat_toast_label.add_theme_font_size_override("normal_font_size", 14)
	_chat_toast_label.add_theme_constant_override("outline_size", 3)
	_chat_toast_label.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.10, 0.95))
	_chat_toast_label.visible = false
	add_child(_chat_toast_label)

	# Floating Killfeed (top-right, below chat bar, visual tactical kill banners)
	_killfeed_box = VBoxContainer.new()
	_killfeed_box.name = "KillfeedBox"
	_killfeed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_killfeed_box.anchor_left = 1.0
	_killfeed_box.anchor_right = 1.0
	_killfeed_box.offset_left = -480
	_killfeed_box.offset_right = -12
	_killfeed_box.offset_top = 82
	_killfeed_box.offset_bottom = 290
	_killfeed_box.add_theme_constant_override("separation", 6)
	add_child(_killfeed_box)

	_diag_label = Label.new()
	_diag_label.anchor_top = 1.0
	_diag_label.anchor_bottom = 1.0
	_diag_label.offset_left = 12
	_diag_label.offset_right = 220
	_diag_label.offset_top = -28
	_diag_label.offset_bottom = -6
	_diag_label.add_theme_font_size_override("font_size", 12)
	_diag_label.modulate = Color(0.45, 0.95, 0.62, 0.85)
	_diag_label.visible = SettingsManager.show_diagnostics
	add_child(_diag_label)

	# Full-Screen Pause Menu Overlay (opened via MENU button)
	var pause_overlay := ColorRect.new()
	_drawer_panel = pause_overlay
	pause_overlay.z_index = 40
	pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.color = Color(0.02, 0.03, 0.06, 0.82)
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	pause_overlay.visible = false
	add_child(pause_overlay)
	drawer_btn.pressed.connect(func():
		SettingsManager.play_ui_click()
		pause_overlay.visible = not pause_overlay.visible
		if pause_overlay.visible:
			if is_instance_valid(_respawn_panel):
				_respawn_panel.visible = false
			_refresh_scoreboard()
		_sync_offline_pause_state()
	)

	var pause_center := CenterContainer.new()
	pause_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(pause_center)

	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size = Vector2(520, 0)
	right_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 22, 18))
	pause_center.add_child(right_panel)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 14)
	right_panel.add_child(rv)

	var hdr_box := PanelContainer.new()
	hdr_box.custom_minimum_size = Vector2(0, 48)
	hdr_box.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("topbar", 30, 12))
	rv.add_child(hdr_box)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 10)
	hdr_box.add_child(hdr_row)

	var hdr_left_spacer := Control.new()
	hdr_left_spacer.custom_minimum_size = Vector2(44, 40)
	hdr_row.add_child(hdr_left_spacer)

	var pause_title := Label.new()
	pause_title.text = "GAME MENU"
	pause_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pause_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pause_title.add_theme_font_size_override("font_size", 26)
	pause_title.modulate = Color(1.0, 0.84, 0.24)
	hdr_row.add_child(pause_title)

	var close_x_btn := Button.new()
	close_x_btn.text = "X"
	close_x_btn.custom_minimum_size = Vector2(44, 40)
	close_x_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(close_x_btn, Color(0.28, 0.10, 0.12, 0.96), Color(0.95, 0.38, 0.36), 16)
	close_x_btn.pressed.connect(func():
		pause_overlay.visible = false
		_sync_offline_pause_state()
	)
	hdr_row.add_child(close_x_btn)

	_net_status_label = null
	_map_mode_label = null
	_scoreboard_label = null

	# 1. RESUME (Top big button)
	var resume_btn := Button.new()
	resume_btn.text = "RESUME"
	resume_btn.custom_minimum_size = Vector2(0, 52)
	resume_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(resume_btn, Color(0.10, 0.30, 0.16, 0.96), Color(0.32, 0.92, 0.48), 18)
	resume_btn.pressed.connect(func():
		pause_overlay.visible = false
		_sync_offline_pause_state()
	)
	rv.add_child(resume_btn)

	# 1b. RESTART MATCH (All offline games: Gun Game, Agent Clash, Chase, Practice)
	if not NetworkManager.is_network_active():
		var restart_btn := Button.new()
		restart_btn.text = "RESTART MATCH"
		restart_btn.custom_minimum_size = Vector2(0, 48)
		restart_btn.focus_mode = Control.FOCUS_NONE
		_style_action_button(restart_btn, Color(0.28, 0.18, 0.06, 0.96), Color(1.0, 0.78, 0.24), 17)
		restart_btn.pressed.connect(func():
			SettingsManager.play_ui_click()
			get_tree().paused = false
			NetworkManager.go_to_arena()
		)
		rv.add_child(restart_btn)

	# 2. TOUCH LAYOUT & SENSITIVITY (Side by side)
	var tools_row := HBoxContainer.new()
	tools_row.add_theme_constant_override("separation", 10)
	rv.add_child(tools_row)

	var layout_btn := Button.new()
	layout_btn.text = "TOUCH LAYOUT"
	layout_btn.custom_minimum_size = Vector2(0, 50)
	layout_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(layout_btn, Color(0.24, 0.18, 0.06, 0.94), Color(1.0, 0.78, 0.24), 15)
	layout_btn.pressed.connect(_open_hud_layout_editor)
	tools_row.add_child(layout_btn)

	var sense_btn := Button.new()
	sense_btn.text = "SENSITIVITY"
	sense_btn.custom_minimum_size = Vector2(0, 50)
	sense_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sense_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(sense_btn, Color(0.08, 0.20, 0.30, 0.94), Color(0.42, 0.88, 1.0), 15)
	tools_row.add_child(sense_btn)

	var sense_panel := PanelContainer.new()
	sense_panel.visible = false
	sense_panel.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("blue", Color.WHITE, 14, 10))
	rv.add_child(sense_panel)

	var sense_vb := VBoxContainer.new()
	sense_vb.add_theme_constant_override("separation", 6)
	sense_panel.add_child(sense_vb)

	var sense_hdr := HBoxContainer.new()
	sense_vb.add_child(sense_hdr)
	var sense_lbl := Label.new()
	sense_lbl.text = "AIM SENSITIVITY"
	sense_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sense_lbl.add_theme_font_size_override("font_size", 14)
	sense_lbl.modulate = Color(0.75, 0.90, 1.0)
	sense_hdr.add_child(sense_lbl)
	var sense_val_lbl := Label.new()
	sense_val_lbl.text = "%.2fx" % SettingsManager.aim_stick_sensitivity
	sense_val_lbl.add_theme_font_size_override("font_size", 15)
	sense_val_lbl.modulate = Color(1.0, 0.88, 0.36)
	sense_hdr.add_child(sense_val_lbl)

	var sense_slider := HSlider.new()
	sense_slider.min_value = SettingsManager.AIM_SENS_MIN
	sense_slider.max_value = SettingsManager.AIM_SENS_MAX
	sense_slider.step = 0.05
	sense_slider.value = clampf(SettingsManager.aim_stick_sensitivity, SettingsManager.AIM_SENS_MIN, SettingsManager.AIM_SENS_MAX)
	sense_slider.custom_minimum_size = Vector2(0, 34)
	UIStyle.style_tactical_slider(sense_slider)
	sense_slider.value_changed.connect(func(v: float):
		SettingsManager.aim_stick_sensitivity = clampf(v, SettingsManager.AIM_SENS_MIN, SettingsManager.AIM_SENS_MAX)
		sense_val_lbl.text = "%.2fx" % SettingsManager.aim_stick_sensitivity
		SettingsManager.save_settings()
	)
	sense_vb.add_child(sense_slider)

	sense_btn.pressed.connect(func():
		sense_slider.set_value_no_signal(clampf(SettingsManager.aim_stick_sensitivity, SettingsManager.AIM_SENS_MIN, SettingsManager.AIM_SENS_MAX))
		sense_val_lbl.text = "%.2fx" % SettingsManager.aim_stick_sensitivity
		sense_panel.visible = not sense_panel.visible
	)

	# 3. BOTS (- BOT | Current Count | + BOT) — hidden in Multiplayer, Chase, Gun Master & Team Mode
	var show_bot_row: bool = (not NetworkManager.is_chase_mode()) and (not NetworkManager.is_gun_master_mode()) and (not NetworkManager.is_team_mode()) and NetworkManager.active_server_region.is_empty() and (not NetworkManager.is_network_active() or NetworkManager.is_host_active())
	var nav_row := HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 10)
	nav_row.visible = show_bot_row
	rv.add_child(nav_row)

	_rem_bot_btn = Button.new()
	_rem_bot_btn.text = "- BOT"
	_rem_bot_btn.custom_minimum_size = Vector2(0, 44)
	_rem_bot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rem_bot_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(_rem_bot_btn, Color(0.26, 0.14, 0.14, 0.94), Color(0.95, 0.42, 0.36), 14)
	_rem_bot_btn.visible = not NetworkManager.is_network_active() or NetworkManager.is_host_active()
	_rem_bot_btn.pressed.connect(func(): remove_bot_requested.emit())
	nav_row.add_child(_rem_bot_btn)

	_bot_count_label = Label.new()
	_bot_count_label.custom_minimum_size = Vector2(110, 44)
	_bot_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bot_count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_bot_count_label.add_theme_font_size_override("font_size", 15)
	_bot_count_label.modulate = Color(1.0, 0.88, 0.36)
	_bot_count_label.visible = not NetworkManager.is_network_active() or NetworkManager.is_host_active()
	nav_row.add_child(_bot_count_label)

	_add_bot_btn = Button.new()
	_add_bot_btn.text = "+ BOT"
	_add_bot_btn.custom_minimum_size = Vector2(0, 44)
	_add_bot_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_add_bot_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(_add_bot_btn, Color(0.10, 0.26, 0.16, 0.94), Color(0.32, 0.92, 0.48), 14)
	_add_bot_btn.visible = not NetworkManager.is_network_active() or NetworkManager.is_host_active()
	_add_bot_btn.pressed.connect(func(): add_bot_requested.emit())
	nav_row.add_child(_add_bot_btn)
	_refresh_test_bot_btn()

	# 4. MUSIC & SFX (2 buttons in single row)
	var audio_row := HBoxContainer.new()
	audio_row.add_theme_constant_override("separation", 10)
	rv.add_child(audio_row)

	var music_btn := Button.new()
	music_btn.custom_minimum_size = Vector2(0, 44)
	music_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	music_btn.focus_mode = Control.FOCUS_NONE
	var sync_music_btn := func():
		var on: bool = SettingsManager.music_enabled and not SettingsManager.master_muted
		music_btn.text = "MUSIC: ON" if on else "MUSIC: MUTED"
		_style_action_button(music_btn, Color(0.10, 0.24, 0.34, 0.94), Color(0.35, 0.85, 1.0) if on else Color(0.65, 0.35, 0.35), 14)
	sync_music_btn.call()
	music_btn.pressed.connect(func():
		var turn_on: bool = not (SettingsManager.music_enabled and not SettingsManager.master_muted)
		SettingsManager.music_enabled = turn_on
		if turn_on:
			SettingsManager.master_muted = false
			if SettingsManager.master_volume <= 0.005:
				SettingsManager.master_volume = 0.85
			if SettingsManager.music_volume <= 0.005:
				SettingsManager.music_volume = 0.45
		SettingsManager.apply_and_save()
		sync_music_btn.call()
	)
	audio_row.add_child(music_btn)

	var sfx_btn := Button.new()
	sfx_btn.custom_minimum_size = Vector2(0, 44)
	sfx_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sfx_btn.focus_mode = Control.FOCUS_NONE
	var sync_sfx_btn := func():
		var on: bool = SettingsManager.sfx_enabled and not SettingsManager.master_muted
		sfx_btn.text = "SFX: ON" if on else "SFX: MUTED"
		_style_action_button(sfx_btn, Color(0.10, 0.26, 0.18, 0.94), Color(0.35, 0.92, 0.55) if on else Color(0.65, 0.35, 0.35), 14)
	sync_sfx_btn.call()
	sfx_btn.pressed.connect(func():
		var turn_on: bool = not (SettingsManager.sfx_enabled and not SettingsManager.master_muted)
		SettingsManager.sfx_enabled = turn_on
		if turn_on:
			SettingsManager.master_muted = false
			if SettingsManager.master_volume <= 0.005:
				SettingsManager.master_volume = 0.85
			if SettingsManager.sfx_volume <= 0.005:
				SettingsManager.sfx_volume = 0.85
		SettingsManager.apply_and_save()
		sync_sfx_btn.call()
	)
	audio_row.add_child(sfx_btn)

	# 5. LEAVE MATCH (Very last — asks confirmation popup)
	var menu_btn := Button.new()
	menu_btn.text = "LEAVE MATCH"
	menu_btn.custom_minimum_size = Vector2(0, 46)
	menu_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(menu_btn, Color(0.26, 0.10, 0.12, 0.94), Color(0.95, 0.42, 0.36), 15)
	menu_btn.pressed.connect(func():
		_show_leave_match_confirm()
	)
	rv.add_child(menu_btn)

	# Respawn Bottom-Center Banner
	_respawn_panel = PanelContainer.new()
	_respawn_panel.anchor_left = 0.5
	_respawn_panel.anchor_right = 0.5
	_respawn_panel.anchor_top = 1.0
	_respawn_panel.anchor_bottom = 1.0
	_respawn_panel.offset_left = -190
	_respawn_panel.offset_right = 190
	_respawn_panel.offset_top = -84
	_respawn_panel.offset_bottom = -22
	_respawn_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_respawn_panel.visible = false
	var resp_sb: StyleBox = _make_panel_style(Color(0.14, 0.04, 0.05, 0.68), Color(1.0, 0.3, 0.25, 0.85))
	if resp_sb is StyleBoxTexture:
		(resp_sb as StyleBoxTexture).modulate_color = Color(1.0, 1.0, 1.0, 0.66)
	elif resp_sb is StyleBoxFlat:
		(resp_sb as StyleBoxFlat).bg_color.a = 0.66
	_respawn_panel.add_theme_stylebox_override("panel", resp_sb)
	add_child(_respawn_panel)

	_respawn_label = Label.new()
	_respawn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_respawn_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_respawn_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_respawn_label.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_respawn_label.add_theme_font_size_override("font_size", 15)
	_respawn_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.86, 0.95))
	_respawn_label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.95))
	_respawn_label.add_theme_constant_override("outline_size", 3)
	_respawn_label.text = "KIA - RESPAWNING IN 3.0s"
	_respawn_panel.add_child(_respawn_label)
	_build_preset_overlay()
	_build_hud_layout_overlay()
	_build_live_kda_overlay()
	_build_match_end_overlay()
	if OS.has_feature("editor"):
		_build_cull_debug_overlay()

	_combo_banner_label = Label.new()
	_combo_banner_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_combo_banner_label.position = Vector2(0, 84)
	_combo_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_banner_label.add_theme_font_size_override("font_size", 32)
	_combo_banner_label.modulate = Color(1.0, 0.78, 0.18)
	_combo_banner_label.visible = false
	_combo_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_combo_banner_label)


func _on_health_changed(current: int, maximum: int) -> void:
	_hp_bar.max_value = maximum
	_hp_bar.value = current
	_hp_label.text = "HP %d" % current


func _on_fuel_changed(current: float, maximum: float) -> void:
	_fuel_bar.max_value = maximum
	if NetworkManager.unlimited_jetpack:
		_fuel_bar.value = maximum
		_fuel_label.text = "GAS INF"
	else:
		_fuel_bar.value = current
		_fuel_label.text = "▲%d" % int(round(current))


func _on_ammo_changed(current: int, mag_size: int, is_reloading: bool) -> void:
	if NetworkManager.is_agent_clash_mode():
		_refresh_top_info_pill()
		return
	if is_reloading:
		if _active_weapon != null and _active_weapon.single_shell_reload:
			_ammo_label.text = "LOADING SHELL (%d/%d)" % [current, mag_size]
		else:
			_ammo_label.text = "RELOADING..."
		_ammo_label.modulate = Color(1.0, 0.45, 0.25)
	else:
		var res_ammo: int = int(local_player.get_active_reserve_ammo()) if (local_player != null and local_player.has_method("get_active_reserve_ammo")) else -1
		if res_ammo >= 0:
			_ammo_label.text = "%d / %d" % [current, res_ammo]
			if current <= 0 and res_ammo <= 0:
				_ammo_label.modulate = Color(1.0, 0.35, 0.30)
			else:
				_ammo_label.modulate = Color(1.0, 0.88, 0.4)
		elif _active_weapon != null and _active_weapon.unlimited_reserve:
			_ammo_label.text = "%d / ∞" % current
			_ammo_label.modulate = Color(1.0, 0.88, 0.4)
		else:
			_ammo_label.text = "%d / %d" % [current, mag_size]
			_ammo_label.modulate = Color(1.0, 0.88, 0.4)


func _on_weapon_changed(weapon_data: WeaponData) -> void:
	_active_weapon = weapon_data
	if NetworkManager.is_agent_clash_mode() and local_player != null:
		_refresh_top_info_pill()
		return
	_weapon_name_label.text = weapon_data.display_name
	var skin_row: int = local_player.weapon_skin_id if local_player != null else 0
	_set_weapon_icon_texture(_weapon_icon, weapon_data, skin_row)
	_refresh_top_info_pill()


func _set_weapon_icon_texture(icon_rect: TextureRect, w_data: WeaponData, _skin_row: int) -> void:
	if not is_instance_valid(icon_rect) or w_data == null:
		return
	var eq_key: String = ProfileManager.get_equipped_gun_skin(w_data.id)
	var eq_row: int = ProfileManager.get_equipped_gun_skin_row(w_data.id)
	icon_rect.texture = WeaponData.get_weapon_atlas_texture(w_data.id, eq_row)
	icon_rect.modulate = ProfileManager.get_gun_skin_tint(w_data.id, eq_key)


func _set_portrait_frame(rect: TextureRect, tex_path: String) -> void:
	if not is_instance_valid(rect):
		return
	var at: AtlasTexture = rect.texture as AtlasTexture
	if tex_path.is_empty() or not ResourceLoader.exists(tex_path):
		if at != null:
			at.atlas = null
		rect.visible = false
		return
	var tex: Texture2D = load(tex_path) as Texture2D
	if at == null or tex == null:
		rect.visible = false
		return
	rect.visible = true
	at.atlas = tex
	var frames: float = float(ModularCharacter.SHEET_FRAMES) if tex.get_width() >= tex.get_height() * 4 else 1.0
	var fw: float = maxf(1.0, float(tex.get_width()) / frames)
	var fh: float = maxf(1.0, float(tex.get_height()))
	if tex_path.ends_with("jackson_sheet.png"):
		at.region = Rect2(fw * 0.14, 0.0, fw * 0.72, fh * 0.58)
	else:
		at.region = Rect2(fw * 0.16, fh * 0.06, fw * 0.68, fh * 0.68)


func _refresh_top_info_pill() -> void:
	var is_agent: bool = NetworkManager.is_agent_clash_mode()
	var is_chase: bool = NetworkManager.is_chase_mode()
	var hide_guns: bool = is_agent or is_chase
	if is_instance_valid(_weapon_icon):
		_weapon_icon.visible = not hide_guns
	if is_instance_valid(_agent_portrait):
		_agent_portrait.visible = is_agent or is_chase
	var single_gun: bool = local_player != null and bool(local_player.get("single_gun_only"))
	if is_instance_valid(_secondary_weapon_icon):
		_secondary_weapon_icon.visible = (not hide_guns) and (not single_gun)
	if is_instance_valid(_econ_hud_cash_lbl):
		_econ_hud_cash_lbl.visible = (not hide_guns) and (not NetworkManager.is_gun_master_mode()) and NetworkManager.economy_mode
		if _econ_hud_cash_lbl.visible:
			var my_id: int = multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1
			_econ_hud_cash_lbl.text = "$%d" % NetworkManager.get_economy_money(my_id)
	if is_instance_valid(_bomb_hud_icon):
		_bomb_hud_icon.visible = (not hide_guns) and NetworkManager.allow_explosives
	if is_instance_valid(_bomb_hud_label):
		_bomb_hud_label.visible = (not hide_guns) and NetworkManager.allow_explosives

	if local_player == null:
		return

	if is_chase:
		var c_arch_id: int = int(local_player.get("archetype_id"))
		var c_part_id: int = ProfileManager.get_archetype_part_id(c_arch_id)
		_set_portrait_frame(_agent_portrait, ModularCharacter.get_part_texture_path("skin", c_part_id))
		_set_portrait_frame(_agent_hat_overlay, ModularCharacter.get_part_texture_path("head", c_part_id))
		if is_instance_valid(_agent_hat_overlay):
			_agent_hat_overlay.visible = true
		if is_instance_valid(_target_portrait):
			_target_portrait.visible = false
		if is_instance_valid(_target_hat_overlay):
			_target_hat_overlay.visible = false
		_update_chase_top_score_label()
		return

	if is_agent:
		var arch_id: int = int(local_player.get("archetype_id"))
		var ag: Dictionary = AgentData.get_agent(arch_id)
		var part_id: int = ProfileManager.get_archetype_part_id(arch_id)
		_set_portrait_frame(_agent_portrait, ModularCharacter.get_part_texture_path("skin", part_id))
		_set_portrait_frame(_agent_hat_overlay, ModularCharacter.get_part_texture_path("head", part_id))
		if is_instance_valid(_agent_hat_overlay):
			_agent_hat_overlay.visible = true
		if is_instance_valid(_weapon_name_label):
			_weapon_name_label.text = str(ag["agent_name"]).to_upper()
		if is_instance_valid(_ammo_label):
			var best_enemy: Node2D = null
			var best_dist: float = 1e9
			var my_id: int = int(local_player.get("peer_id"))
			var my_team: int = int(local_player.get("team_id"))
			for p in NetworkManager.get_players_cached():
				if not is_instance_valid(p) or int(p.get("peer_id")) == my_id:
					continue
				if p.has_method("is_alive") and not p.is_alive():
					continue
				if NetworkManager.is_team_mode() and int(p.get("team_id")) == my_team:
					continue
				if float(p.get("invis_timer")) > 0.0:
					continue
				var d: float = (local_player as Node2D).global_position.distance_to((p as Node2D).global_position)
				if d < best_dist:
					best_dist = d
					best_enemy = p as Node2D
			if best_enemy != null:
				var t_name: String = str(best_enemy.get("player_name"))
				_ammo_label.text = "LOCK: %s (%dm)" % [t_name, int(round(best_dist / 16.0))]
				_ammo_label.modulate = Color(1.0, 0.72, 0.35) if best_dist <= 460.0 else Color(0.45, 0.96, 1.0)
				if is_instance_valid(_target_portrait):
					var e_arch: int = int(best_enemy.get("archetype_id"))
					var e_part: int = ProfileManager.get_archetype_part_id(e_arch)
					_target_portrait.visible = true
					_set_portrait_frame(_target_portrait, ModularCharacter.get_part_texture_path("skin", e_part))
					_set_portrait_frame(_target_hat_overlay, ModularCharacter.get_part_texture_path("head", e_part))
					if is_instance_valid(_target_hat_overlay):
						_target_hat_overlay.visible = true
			else:
				_ammo_label.text = "NO TARGET"
				_ammo_label.modulate = Color(0.65, 0.75, 0.85)
				if is_instance_valid(_target_portrait):
					_target_portrait.visible = false
	else:
		if is_instance_valid(_target_portrait):
			_target_portrait.visible = false
		var cur_id: int = int(local_player.get("current_weapon_id"))
		var sec_id: int = int(local_player.get("secondary_weapon_id"))
		var prim_id: int = int(local_player.get("_equipped_primary_id"))
		var other_id: int = sec_id if cur_id != sec_id else prim_id
		var skin_row: int = int(local_player.get("weapon_skin_id"))
		if is_instance_valid(_secondary_weapon_icon):
			var other_w: WeaponData = WeaponData.get_weapon(other_id, skin_row, 0)
			_set_weapon_icon_texture(_secondary_weapon_icon, other_w, skin_row)
		if is_instance_valid(_bomb_hud_icon):
			_bomb_hud_icon.bomb_type = str(local_player.get("bomb_type"))
			_bomb_hud_icon.queue_redraw()
		if is_instance_valid(_bomb_hud_label):
			_bomb_hud_label.text = "%d" % maxi(0, int(local_player.get("bomb_count")))


func _on_player_died(seconds_left: float) -> void:
	var menu_open: bool = (is_instance_valid(_drawer_panel) and _drawer_panel.visible) or (is_instance_valid(_layout_overlay) and _layout_overlay.visible)
	_respawn_panel.visible = not menu_open
	_respawn_label.text = "ELIMINATED - RESPAWNING IN %.1fs" % seconds_left


func _on_player_respawned() -> void:
	_respawn_panel.visible = false
	if not NetworkManager.is_agent_clash_mode() and not NetworkManager.is_chase_mode() and not NetworkManager.is_gun_master_mode() and not NetworkManager.are_all_guns_blocked() and (NetworkManager.economy_mode or not NetworkManager.random_guns_mode):
		if not NetworkManager.economy_mode:
			if _chosen_preset_idx >= 0 and local_player != null and local_player.has_method("apply_gun_preset"):
				local_player.apply_gun_preset(_chosen_preset_idx)
			if not _chosen_bomb_type.is_empty() and local_player != null and local_player.has_method("set_bomb_type"):
				local_player.set_bomb_type(_chosen_bomb_type)
		_open_preset_selector(8.0 if NetworkManager.economy_mode else PRESET_SELECT_DURATION)


func _refresh_throw_button() -> void:
	if not is_instance_valid(_btn_shoe):
		return
	if NetworkManager.match_over or local_player == null or not is_instance_valid(local_player):
		_btn_shoe.visible = false
		return
	var held_prop: String = str(local_player.get("held_prop_kind")) if "held_prop_kind" in local_player else ""
	var has_held_tb: bool = ("held_time_bomb" in local_player) and is_instance_valid(local_player.get("held_time_bomb"))
	var held_list: Variant = local_player.get("held_throwables") if "held_throwables" in local_player else []
	var has_throwable: bool = (held_list is Array and not (held_list as Array).is_empty())
	var grabbed_id: int = int(local_player.get("grabbed_player_id")) if "grabbed_player_id" in local_player else 0
	_btn_shoe.visible = has_held_tb or (not held_prop.is_empty()) or has_throwable or (grabbed_id != 0)
	var ic: HudBtnIcon = _btn_shoe.get_meta("hud_icon") as HudBtnIcon if _btn_shoe.has_meta("hud_icon") else null
	if ic != null:
		if grabbed_id != 0:
			ic.kind = "throw_enemy"
		elif not held_prop.is_empty():
			ic.kind = "prop"
			ic.prop_kind = held_prop
		else:
			ic.kind = "throw"
		ic.queue_redraw()


func _refresh_pick_button() -> void:
	if not is_instance_valid(_btn_pickup):
		return
	if NetworkManager.match_over:
		_btn_pickup.visible = false
		return
	var is_agent: bool = NetworkManager.is_agent_clash_mode()
	var has_gun: bool = (not is_agent) and (_nearby_crate_idx >= 0)
	var has_prop: bool = (_nearby_pick_inter_idx >= 0)
	var has_enemy_grab: bool = false
	var has_time_bomb: bool = false
	if local_player != null and is_instance_valid(local_player):
		if local_player.has_method("find_grabbable_player"):
			has_enemy_grab = local_player.find_grabbable_player() != null
		if local_player.has_method("find_pickup_time_bomb"):
			has_time_bomb = local_player.find_pickup_time_bomb() != null
	var was_vis: bool = _btn_pickup.visible
	_btn_pickup.text = ""
	_btn_pickup.visible = has_gun or has_prop or has_enemy_grab or has_time_bomb
	if _btn_pickup.visible and not was_vis:
		_update_stick_and_button_positions()


func _on_nearby_weapon_changed(crate_idx: int, w_id: int) -> void:
	_nearby_crate_idx = crate_idx if w_id >= 0 else -1
	_refresh_pick_button()


func _on_nearby_interactable_changed(inter_idx: int, label_text: String) -> void:
	_nearby_inter_idx = inter_idx
	_nearby_pick_inter_idx = inter_idx if (inter_idx >= 0 and label_text == "PICK") else -1
	if is_instance_valid(_btn_interact):
		_btn_interact.visible = (inter_idx >= 0 and label_text != "PICK")
		if _btn_interact.visible:
			_update_stick_and_button_positions()
	_refresh_pick_button()


func _on_held_prop_changed(_prop_kind: String) -> void:
	if is_instance_valid(_btn_throw_prop):
		_btn_throw_prop.visible = false
	_refresh_throw_button()


func _taunt_id_for_chat(txt: String) -> int:
	var low: String = txt.to_lower()
	if txt.contains("😜") or low.contains("ezz") or low == "ez" or low.contains(" ez"):
		return 0
	if txt.contains("😂") or low.contains("haha") or low.contains("lmao") or low.contains("lol"):
		return 9
	if low == "gg" or low.contains(" gg"):
		return 1
	if low == "nice" or low.contains("nice"):
		return 22
	if low == "ouch" or txt.contains("💨"):
		return 12
	if txt.contains("🖕"):
		return 3
	if txt.contains("❓") or low.contains("what") or low == "huh" or low == "??":
		return 11
	if txt.contains("🔥") or low == "boom" or low.contains("boom"):
		return 21
	if txt.contains("💀") or low == "rip" or low.contains("rip"):
		return 13
	if txt.contains("🤢"):
		return 20
	return -1


func _send_chat_text() -> void:
	if not is_instance_valid(_chat_input):
		return
	var txt: String = _chat_input.text.strip_edges()
	if txt.is_empty():
		return
	_chat_input.text = ""
	_chat_input.release_focus()
	if is_instance_valid(_chat_panel):
		_chat_panel.visible = false
	NetworkManager.send_chat_message(txt)
	_render_chat_toasts()
	var mapped_id: int = _taunt_id_for_chat(txt)
	if mapped_id >= 0 and local_player != null and local_player.has_method("trigger_taunt"):
		local_player.trigger_taunt(mapped_id)


func _send_tease_emoji(em: String) -> void:
	if is_instance_valid(_chat_panel):
		_chat_panel.visible = false
	NetworkManager.send_chat_message(em)
	_render_chat_toasts()
	if local_player != null and local_player.has_method("trigger_taunt"):
		local_player.trigger_taunt(_taunt_id_for_chat(em))


func _on_chat_message_received(sender_name: String, message: String) -> void:
	var s_esc: String = sender_name.replace("[", "(").replace("]", ")")
	var m_esc: String = message.replace("[", "(").replace("]", ")")
	_chat_lines.append("[color=#70d0ff]%s:[/color] %s" % [s_esc, m_esc])
	if _chat_lines.size() > 16:
		_chat_lines.remove_at(0)
	if is_instance_valid(_chat_log):
		_chat_log.text = "\n".join(_chat_lines)
	_chat_toast_items.append({"text": "[right][color=#70d0ff]%s:[/color] [color=#ffffff]%s[/color][/right]" % [s_esc, m_esc], "ttl": 4.5})
	if _chat_toast_items.size() > 4:
		_chat_toast_items.remove_at(0)
	_render_chat_toasts()


func _tick_chat_toasts(delta: float) -> void:
	if _chat_toast_items.is_empty():
		return
	var changed: bool = false
	for i in range(_chat_toast_items.size() - 1, -1, -1):
		_chat_toast_items[i]["ttl"] = float(_chat_toast_items[i]["ttl"]) - delta
		if float(_chat_toast_items[i]["ttl"]) <= 0.0:
			_chat_toast_items.remove_at(i)
			changed = true
	if changed:
		_render_chat_toasts()
	elif is_instance_valid(_chat_toast_label) and not _chat_toast_items.is_empty():
		var max_ttl: float = 0.0
		for it in _chat_toast_items:
			max_ttl = maxf(max_ttl, float(it["ttl"]))
		_chat_toast_label.modulate.a = clampf(max_ttl, 0.0, 1.0) if max_ttl < 1.0 else 1.0


func _render_chat_toasts() -> void:
	if not is_instance_valid(_chat_toast_label):
		return
	var lines: PackedStringArray = PackedStringArray()
	for it in _chat_toast_items:
		lines.append(str(it["text"]))
	_chat_toast_label.text = "\n".join(lines)
	_chat_toast_label.modulate.a = 1.0
	var show_toasts: bool = (not _chat_toast_items.is_empty()) and (not is_instance_valid(_chat_panel) or not _chat_panel.visible)
	_chat_toast_label.visible = show_toasts
	_update_killfeed_offset()


func _update_killfeed_offset() -> void:
	if not is_instance_valid(_killfeed_box):
		return
	var top_y: float = 82.0
	if is_instance_valid(_top_bar_node):
		var tb_bottom: float = _top_bar_node.position.y + _top_bar_node.size.y * _top_bar_node.scale.y
		top_y = maxf(top_y, tb_bottom + 8.0)
	if is_instance_valid(_perf_bar) and _perf_bar.visible and _perf_bar.offset_top > 12.0:
		top_y = maxf(top_y, _perf_bar.offset_bottom + 6.0)
	if is_instance_valid(_chat_panel) and _chat_panel.visible:
		top_y = maxf(top_y, 324.0)
	elif is_instance_valid(_chat_toast_label) and _chat_toast_label.visible:
		top_y = maxf(top_y, 156.0)
	_killfeed_box.offset_top = top_y
	_killfeed_box.offset_bottom = top_y + 210.0


func _bomb_type_for_killfeed(weapon_name: String) -> String:
	var low: String = weapon_name.to_lower()
	if low.contains("cluster"):
		return "cluster"
	if low.contains("sticky") or low.contains("c4"):
		return "sticky"
	if low.contains("mine"):
		return "mine"
	if low.contains("time"):
		return "time"
	if low.contains("frag") or low.contains("grenade") or low.contains("bomb"):
		return "frag"
	return ""


func _on_killfeed_event(killer_name: String, victim_name: String, weapon_name: String, weapon_id: int = -1, skin_key: String = "default") -> void:
	if not is_instance_valid(_killfeed_box):
		return
	var banner := _build_killfeed_banner(killer_name, victim_name, weapon_name, weapon_id, skin_key)
	_killfeed_box.add_child(banner)
	banner.modulate.a = 0.0
	var tw := banner.create_tween()
	tw.tween_property(banner, "modulate:a", 1.0, 0.15)
	_killfeed_lines.append({"node": banner, "ttl": 3.8})
	while _killfeed_lines.size() > 4:
		var old_entry: Dictionary = _killfeed_lines[0]
		_killfeed_lines.remove_at(0)
		var old_node: Node = old_entry.get("node", null) as Node
		if is_instance_valid(old_node):
			old_node.queue_free()


func _build_killfeed_banner(killer_name: String, victim_name: String, weapon_name: String, weapon_id: int, skin_key: String) -> PanelContainer:
	var local_name: String = str(local_player.get("player_name")) if (local_player != null and is_instance_valid(local_player)) else NetworkManager.local_player_name
	var is_local_killer: bool = (killer_name == local_name)
	var is_local_victim: bool = (victim_name == local_name)
	var is_hs: bool = weapon_name.contains("(HS)")
	var has_gun: bool = weapon_id >= 0
	var has_custom_skin: bool = has_gun and not skin_key.is_empty() and skin_key != "default"
	var skin_badge: Color = ProfileManager.get_gun_skin_badge(weapon_id, skin_key) if has_custom_skin else Color(0.38, 0.78, 1.0)
	var skin_row: int = int(ProfileManager.get_gun_skin_def(skin_key).get("sheet_row", 0)) if has_gun else 0
	var skin_tint: Color = ProfileManager.get_gun_skin_tint(weapon_id, skin_key) if has_gun else Color.WHITE

	var stripe_col: Color = Color(0.35, 0.98, 0.56) if is_local_killer else (Color(1.0, 0.36, 0.36) if is_local_victim else Color(0.38, 0.78, 1.0))
	var banner_bg := Color(0.06, 0.14, 0.26, 0.94)
	var banner_border := Color(0.38, 0.78, 1.0)
	if is_local_killer:
		banner_bg = Color(0.06, 0.24, 0.12, 0.94)
		banner_border = Color(0.35, 0.98, 0.56)
	elif is_local_victim:
		banner_bg = Color(0.26, 0.06, 0.08, 0.94)
		banner_border = Color(1.0, 0.36, 0.36)

	var sb := StyleBoxFlat.new()
	sb.bg_color = banner_bg
	sb.border_color = banner_border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(7)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0

	var banner := PanelContainer.new()
	banner.size_flags_horizontal = Control.SIZE_SHRINK_END
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_theme_stylebox_override("panel", sb)

	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 7)
	banner.add_child(hb)

	var stripe := ColorRect.new()
	stripe.custom_minimum_size = Vector2(3, 26)
	stripe.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	stripe.color = stripe_col
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.add_child(stripe)

	var killer_lbl := Label.new()
	killer_lbl.text = killer_name
	killer_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	killer_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	killer_lbl.add_theme_font_size_override("font_size", 13)
	killer_lbl.add_theme_color_override("font_color", Color(0.48, 1.0, 0.64) if is_local_killer else Color(0.94, 0.97, 1.0))
	killer_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	killer_lbl.add_theme_constant_override("outline_size", 3)
	hb.add_child(killer_lbl)

	var slot_sb := StyleBoxFlat.new()
	if is_local_killer:
		slot_sb.bg_color = Color(0.08, 0.28, 0.15, 0.94)
		slot_sb.border_color = Color(0.35, 0.98, 0.56, 0.88)
	elif is_local_victim:
		slot_sb.bg_color = Color(0.30, 0.08, 0.10, 0.94)
		slot_sb.border_color = Color(1.0, 0.36, 0.36, 0.88)
	else:
		slot_sb.bg_color = Color(0.08, 0.18, 0.32, 0.94)
		slot_sb.border_color = Color(0.38, 0.78, 1.0, 0.88)
	slot_sb.set_border_width_all(1)
	slot_sb.set_corner_radius_all(5)
	slot_sb.content_margin_left = 7.0
	slot_sb.content_margin_right = 7.0
	slot_sb.content_margin_top = 2.0
	slot_sb.content_margin_bottom = 2.0

	var wep_slot := PanelContainer.new()
	wep_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wep_slot.add_theme_stylebox_override("panel", slot_sb)
	hb.add_child(wep_slot)

	var wep_hb := HBoxContainer.new()
	wep_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wep_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	wep_hb.add_theme_constant_override("separation", 5)
	wep_slot.add_child(wep_hb)

	if has_gun:
		var gun_tr := TextureRect.new()
		gun_tr.texture = WeaponData.get_weapon_atlas_texture(weapon_id, skin_row)
		gun_tr.modulate = skin_tint
		gun_tr.custom_minimum_size = Vector2(66, 26)
		gun_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gun_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gun_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wep_hb.add_child(gun_tr)
		if has_custom_skin:
			var skin_lbl := Label.new()
			skin_lbl.text = ProfileManager.get_gun_skin_name(weapon_id, skin_key)
			skin_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			skin_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			skin_lbl.add_theme_font_size_override("font_size", 10)
			skin_lbl.add_theme_color_override("font_color", skin_badge.lightened(0.18))
			skin_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.95))
			skin_lbl.add_theme_constant_override("outline_size", 2)
			wep_hb.add_child(skin_lbl)
	else:
		var clean_wep: String = weapon_name.replace(" (HS)", "").strip_edges()
		var bomb_kind: String = _bomb_type_for_killfeed(clean_wep)
		if not bomb_kind.is_empty():
			var bomb_tr := TextureRect.new()
			bomb_tr.texture = WeaponData.get_bomb_atlas_texture(bomb_kind)
			bomb_tr.custom_minimum_size = Vector2(22, 22)
			bomb_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			bomb_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			bomb_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			wep_hb.add_child(bomb_tr)
		var wep_lbl := Label.new()
		wep_lbl.text = clean_wep if not clean_wep.is_empty() else "KO"
		wep_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wep_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		wep_lbl.add_theme_font_size_override("font_size", 11)
		wep_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.38))
		wep_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.95))
		wep_lbl.add_theme_constant_override("outline_size", 2)
		wep_hb.add_child(wep_lbl)

	if is_hs:
		var hs_lbl := Label.new()
		hs_lbl.text = "HS"
		hs_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hs_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		hs_lbl.add_theme_font_size_override("font_size", 10)
		hs_lbl.add_theme_color_override("font_color", Color(1.0, 0.36, 0.24))
		hs_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.95))
		hs_lbl.add_theme_constant_override("outline_size", 2)
		wep_hb.add_child(hs_lbl)

	var arrow_lbl := Label.new()
	arrow_lbl.text = "▸"
	arrow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow_lbl.add_theme_font_size_override("font_size", 12)
	arrow_lbl.modulate = Color(1.0, 0.48, 0.48, 0.85)
	hb.add_child(arrow_lbl)

	var victim_lbl := Label.new()
	victim_lbl.text = victim_name
	victim_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	victim_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	victim_lbl.add_theme_font_size_override("font_size", 13)
	victim_lbl.add_theme_color_override("font_color", Color(1.0, 0.46, 0.46) if is_local_victim else Color(0.98, 0.72, 0.72))
	victim_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	victim_lbl.add_theme_constant_override("outline_size", 3)
	hb.add_child(victim_lbl)

	return banner


func _tick_killfeed(delta: float) -> void:
	if _killfeed_lines.is_empty():
		return
	for i in range(_killfeed_lines.size() - 1, -1, -1):
		var item: Dictionary = _killfeed_lines[i]
		var ttl: float = float(item["ttl"]) - delta
		item["ttl"] = ttl
		var node: Control = item.get("node", null) as Control
		if ttl <= 0.0:
			if is_instance_valid(node):
				node.queue_free()
			_killfeed_lines.remove_at(i)
		elif ttl < 0.6 and is_instance_valid(node):
			node.modulate.a = clampf(ttl / 0.6, 0.0, 1.0)


func _refresh_scoreboard() -> void:
	_refresh_team_score_banner()
	if is_instance_valid(_kad_label) or is_instance_valid(_kad_btn):
		if NetworkManager.is_chase_mode():
			if is_instance_valid(_kad_label):
				_kad_label.visible = true
			if is_instance_valid(_kad_btn):
				_kad_btn.visible = false
			_update_chase_top_score_label()
		else:
			if is_instance_valid(_kad_label):
				_kad_label.visible = false
			if is_instance_valid(_kad_btn):
				_kad_btn.visible = true
			var local_pid: int = local_player.peer_id if (local_player != null and is_instance_valid(local_player)) else NetworkManager.get_local_peer_id()
			var kad_str: String = ""
			if NetworkManager.is_team_mode():
				var active_ts: Array[int] = NetworkManager.get_active_team_ids()
				var my_t: int = clampi(int(NetworkManager.players.get(local_pid, {}).get("team", NetworkManager.local_team)), 0, maxi(1, NetworkManager.team_count) - 1)
				var totals: Array[int] = NetworkManager.get_team_kill_totals()
				var our_k: int = totals[my_t] if my_t < totals.size() else 0
				var leading_t: int = -1
				for ti in active_ts:
					if ti != my_t and ti < totals.size() and (leading_t < 0 or totals[ti] > totals[leading_t]):
						leading_t = ti
				if leading_t >= 0:
					var our_name: String = NetworkManager.TEAM_NAMES[my_t] if my_t < NetworkManager.TEAM_NAMES.size() else "Team %d" % (my_t + 1)
					var lead_name: String = NetworkManager.TEAM_NAMES[leading_t] if leading_t < NetworkManager.TEAM_NAMES.size() else "Team %d" % (leading_t + 1)
					our_name = our_name.replace(" Team", "")
					lead_name = lead_name.replace(" Team", "")
					var our_hex: String = NetworkManager.get_team_color(my_t).to_html(false)
					var lead_hex: String = NetworkManager.get_team_color(leading_t).to_html(false)
					kad_str = "%s %d  |  %s %d" % [our_name, our_k, lead_name, totals[leading_t]]
					if is_instance_valid(_kad_score_rich):
						_kad_score_rich.text = "[center][b][color=#%s]%s %d[/color]  [color=#9AA8BA]•[/color]  [color=#%s]%s %d[/color][/b][/center]" % [our_hex, our_name, our_k, lead_hex, lead_name, totals[leading_t]]
			elif NetworkManager.players.has(local_pid):
				var lp: Dictionary = NetworkManager.players[local_pid]
				kad_str = "K:%d  A:%d  D:%d" % [int(lp.get("kills", 0)), int(lp.get("assists", 0)), int(lp.get("deaths", 0))]
			if not kad_str.is_empty():
				if is_instance_valid(_kad_label):
					_kad_label.text = kad_str
				if is_instance_valid(_kad_btn):
					_kad_btn.text = kad_str
					_kad_btn.add_theme_color_override("font_color", Color(0, 0, 0, 0) if NetworkManager.is_team_mode() else Color(1.0, 0.90, 0.45))
					_kad_btn.add_theme_color_override("font_hover_color", Color(0, 0, 0, 0) if NetworkManager.is_team_mode() else Color(1.0, 0.96, 0.65))
					_kad_btn.add_theme_color_override("font_pressed_color", Color(0, 0, 0, 0) if NetworkManager.is_team_mode() else Color(1.0, 0.82, 0.25))
				if is_instance_valid(_kad_score_rich):
					_kad_score_rich.visible = NetworkManager.is_team_mode()
	if is_instance_valid(_live_kda_overlay) and _live_kda_overlay.visible:
		_refresh_live_kda_table()

	if is_instance_valid(_net_status_label) and is_instance_valid(_map_mode_label) and is_instance_valid(_scoreboard_label):
		if NetworkManager.is_host_active():
			_net_status_label.text = "HOSTING LAN (%d players)" % NetworkManager.players.size()
		elif NetworkManager.is_network_active():
			_net_status_label.text = "LAN CLIENT (%d players)" % NetworkManager.players.size()
		else:
			_net_status_label.text = "LOCAL ARENA (%d Bots)" % NetworkManager.bot_count

		_map_mode_label.text = "%s • %s" % [
			NetworkManager.MAP_NAMES[NetworkManager.selected_map_id],
			NetworkManager.MODE_NAMES[NetworkManager.match_mode]
		]

		var rows: PackedStringArray = PackedStringArray()
		var ids: Array = NetworkManager.players.keys()
		ids.sort()
		for pid in ids:
			var p: Dictionary = NetworkManager.players[pid]
			var team_tag: String = ""
			if NetworkManager.is_team_mode():
				var tid: int = clampi(int(p.get("team", 0)), 0, NetworkManager.TEAM_NAMES.size() - 1)
				team_tag = "[%s] " % NetworkManager.TEAM_NAMES[tid].replace(" Team", "").to_upper()
			rows.append("%s%s  |  K:%d  A:%d  D:%d" % [team_tag, str(p.get("name", "Trooper")), int(p.get("kills", 0)), int(p.get("assists", 0)), int(p.get("deaths", 0))])
		_scoreboard_label.text = "\n".join(rows)

	var cur_bots: int = NetworkManager.test_bot_count if NetworkManager.is_test_mode() else NetworkManager.bot_count
	var human_cnt: int = 0
	for p_node in NetworkManager.get_players_cached():
		if is_instance_valid(p_node) and not bool(p_node.get("is_bot")):
			human_cnt += 1
	var max_bots: int = maxi(0, NetworkManager.MAX_TOTAL_PLAYERS - maxi(1, human_cnt))
	var min_bots: int = 1 if NetworkManager.is_test_mode() else 0
	var can_edit_bots: bool = (not NetworkManager.is_chase_mode()) and (not NetworkManager.is_network_active() or NetworkManager.is_host_active())
	if is_instance_valid(_rem_bot_btn):
		_rem_bot_btn.visible = can_edit_bots
		_rem_bot_btn.disabled = cur_bots <= min_bots
	if is_instance_valid(_bot_count_label):
		_bot_count_label.visible = can_edit_bots
		_bot_count_label.text = "BOTS: %d / %d" % [cur_bots, max_bots]
	if is_instance_valid(_add_bot_btn):
		_add_bot_btn.visible = can_edit_bots
		var at_cap: bool = cur_bots >= max_bots
		_add_bot_btn.disabled = at_cap
		_add_bot_btn.text = "MAX" if at_cap else "+ BOT"
	_refresh_test_bot_btn()


func _refresh_test_bot_btn() -> void:
	if not is_instance_valid(_test_bot_btn):
		return
	_test_bot_btn.visible = NetworkManager.is_test_mode()
	var idx: int = clampi(NetworkManager.test_bot_behavior, 0, NetworkManager.TEST_BOT_BEHAVIORS.size() - 1)
	_test_bot_btn.text = "BOT: %s" % NetworkManager.TEST_BOT_BEHAVIORS[idx].to_upper()
	if is_instance_valid(_test_chase_role_btn):
		_test_chase_role_btn.visible = NetworkManager.is_test_mode() and NetworkManager.is_chase_mode()
		var is_c: bool = local_player != null and is_instance_valid(local_player) and bool(local_player.get("is_chase_chaser"))
		_test_chase_role_btn.text = "ROLE: CHASER" if is_c else "ROLE: RUNNER"
	if is_instance_valid(_test_timer_btn):
		_test_timer_btn.visible = NetworkManager.is_test_mode()
		_test_timer_btn.text = "TIMER: ON" if NetworkManager.test_timer_enabled else "TIMER: OFF"
	var show_t: bool = (not NetworkManager.is_test_mode()) or NetworkManager.test_timer_enabled
	if is_instance_valid(_timer_sep):
		_timer_sep.visible = show_t
	if is_instance_valid(_match_timer_pill):
		_match_timer_pill.visible = show_t


func _create_agent_btn(title: String, bg: Color, border: Color, slot_idx: int) -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.focus_mode = Control.FOCUS_NONE
	_style_circle_btn(btn, bg, border, 74, 11)

	var ready_fx := Control.new()
	ready_fx.name = "ReadyFx"
	ready_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	ready_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ready_fx.visible = false
	var is_ult_slot: bool = (slot_idx == 3)
	ready_fx.draw.connect(func():
		var sz: Vector2 = ready_fx.size
		if sz.x <= 2.0 or sz.y <= 2.0:
			return
		var ctr: Vector2 = sz * 0.5
		var r: float = minf(sz.x, sz.y) * 0.5
		var pulse: float = 0.5 + 0.5 * sin(_ready_fx_time * (5.6 if is_ult_slot else 4.2) + float(slot_idx) * 1.1)
		var ac: Color = border
		var halo_alpha: float = (0.34 + 0.22 * pulse) if is_ult_slot else (0.28 + 0.18 * pulse)
		ready_fx.draw_circle(ctr, r + (9.0 if is_ult_slot else 7.0) + 3.5 * pulse, Color(ac.r, ac.g, ac.b, halo_alpha))
		ready_fx.draw_circle(ctr, r * 0.76, Color(ac.r, ac.g, ac.b, 0.20 + 0.12 * pulse))
		ready_fx.draw_arc(ctr, r - 1.0, 0.0, TAU, 32, Color(ac.r, ac.g, ac.b, 0.84 + 0.16 * pulse), 3.2, true)
		var ang: float = _ready_fx_time * (3.6 if is_ult_slot else 2.6) + float(slot_idx) * 1.4
		ready_fx.draw_arc(ctr, r + 2.5, ang, ang + PI * 0.55, 18, Color(1.0, 1.0, 1.0, 0.85), 2.5, true)
		if is_ult_slot:
			ready_fx.draw_arc(ctr, r + 2.5, ang + PI, ang + PI * 1.55, 18, Color(1.0, 0.90, 0.32, 0.88), 2.5, true)
	)
	btn.add_child(ready_fx)

	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 1)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(vb)

	var icon_rect := TextureRect.new()
	icon_rect.custom_minimum_size = Vector2(32, 32)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(icon_rect)

	var status_lbl := Label.new()
	status_lbl.text = title
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 10)
	status_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.07, 0.96))
	status_lbl.add_theme_constant_override("outline_size", 3)
	status_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(status_lbl)

	btn.set_meta("ready_fx", ready_fx)
	btn.set_meta("accent_col", border)
	btn.set_meta("icon_rect", icon_rect)
	btn.set_meta("status_lbl", status_lbl)
	btn.pressed.connect(func():
		if local_player != null:
			if NetworkManager.is_chase_mode():
				if slot_idx == 0 and local_player.has_method("use_chase_dash"):
					local_player.use_chase_dash()
				elif slot_idx == 1 and local_player.has_method("use_chase_second_ability"):
					local_player.use_chase_second_ability()
			elif NetworkManager.is_gun_master_mode():
				if slot_idx == 0 and local_player.has_method("use_gun_master_knife_dash"):
					local_player.use_gun_master_knife_dash()
			else:
				local_player.use_agent_ability(slot_idx)
	)
	return btn


var _chase_banner: PanelContainer = null
var _gun_master_banner: PanelContainer = null
var _gun_master_cur_icon: TextureRect = null
var _gun_master_arrow_lbl: Label = null
var _gun_master_next_icon: TextureRect = null
var _team_score_banner: PanelContainer = null
var _team_score_lbl: Label = null
var _chase_banner_lbl: Label = null
var _chase_feed_box: VBoxContainer = null
var _chase_alert_popup: PanelContainer = null


func _ensure_chase_hud_banner() -> void:
	if is_instance_valid(_chase_banner):
		_chase_banner.visible = false
	if is_instance_valid(_chase_feed_box):
		return
	_chase_feed_box = VBoxContainer.new()
	_chase_feed_box.anchor_left = 0.0
	_chase_feed_box.anchor_right = 0.0
	_chase_feed_box.anchor_top = 0.0
	_chase_feed_box.anchor_bottom = 0.0
	_chase_feed_box.offset_left = 14
	_chase_feed_box.offset_top = 66
	_chase_feed_box.offset_right = 430
	_chase_feed_box.offset_bottom = 260
	_chase_feed_box.add_theme_constant_override("separation", 5)
	_chase_feed_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_chase_feed_box)


func _on_chase_event(msg: String, col: Color, subject_pid: int = -1, actor_pid: int = -1) -> void:
	if not NetworkManager.is_chase_mode():
		return
	var head_tex: Texture2D = _get_player_head_texture(subject_pid) if subject_pid != -1 else null
	var actor_tex: Texture2D = _get_player_head_texture(actor_pid) if actor_pid != -1 else null
	var up: String = msg.to_upper()
	if up.contains("TIME'S UP") or up.contains("WINS") or up.contains("REVEALING") or up.contains("CHASER DIED") or up.contains("IS THE CHASER"):
		show_chase_center_alert(msg, col, head_tex)
		_refresh_chase_banner()
		return
	_ensure_chase_hud_banner()
	if is_instance_valid(_chase_feed_box):
		while _chase_feed_box.get_child_count() >= 4:
			var old := _chase_feed_box.get_child(0)
			_chase_feed_box.remove_child(old)
			old.queue_free()

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.09, 0.16, 0.92)
		sb.border_width_left = 2
		sb.border_width_right = 2
		sb.border_width_top = 2
		sb.border_width_bottom = 2
		sb.border_color = Color(col.r, col.g, col.b, 0.85)
		sb.corner_radius_top_left = 7
		sb.corner_radius_top_right = 7
		sb.corner_radius_bottom_left = 7
		sb.corner_radius_bottom_right = 7
		sb.content_margin_left = 8
		sb.content_margin_right = 12
		sb.content_margin_top = 5
		sb.content_margin_bottom = 5
		card.add_theme_stylebox_override("panel", sb)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)

		var accent := ColorRect.new()
		accent.custom_minimum_size = Vector2(3, 24)
		accent.color = col
		accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(accent)

		var make_head := func(tex: Texture2D) -> TextureRect:
			var r := TextureRect.new()
			r.texture = tex
			r.custom_minimum_size = Vector2(28, 28)
			r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			return r

		var make_lbl := func(txt: String) -> Label:
			var l := Label.new()
			l.text = txt
			l.add_theme_font_override("font", UIStyle.FONT_MAIN)
			l.add_theme_font_size_override("font_size", 14)
			l.add_theme_color_override("font_color", col)
			l.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			l.add_theme_constant_override("outline_size", 3)
			l.mouse_filter = Control.MOUSE_FILTER_IGNORE
			return l

		if actor_tex != null and head_tex != null and msg.contains("|"):
			var parts: PackedStringArray = msg.split("|", false, 1)
			row.add_child(make_head.call(actor_tex))
			row.add_child(make_lbl.call(parts[0]))
			row.add_child(make_head.call(head_tex))
			if parts.size() > 1 and not parts[1].is_empty():
				row.add_child(make_lbl.call(parts[1]))
		else:
			if head_tex != null:
				row.add_child(make_head.call(head_tex))
			row.add_child(make_lbl.call(msg))

		_chase_feed_box.add_child(card)
		var tw := create_tween()
		tw.tween_interval(3.0)
		tw.tween_property(card, "modulate:a", 0.0, 0.45)
		tw.tween_callback(func():
			if is_instance_valid(card):
				card.queue_free()
		)
	_refresh_chase_banner()


func _update_chase_top_score_label() -> void:
	if not NetworkManager.is_chase_mode():
		return
	var is_chaser: bool = local_player != null and is_instance_valid(local_player) and bool(local_player.get("is_chase_chaser"))
	var is_soul: bool = local_player != null and is_instance_valid(local_player) and bool(local_player.get("is_chase_soul"))
	if is_instance_valid(_weapon_name_label):
		_weapon_name_label.text = "SOUL" if is_soul else ("CHASER" if is_chaser else "RUNNER")
		_weapon_name_label.modulate = Color(0.45, 0.94, 1.0) if is_soul else (Color(1.0, 0.34, 0.26) if is_chaser else Color(0.38, 0.96, 0.58))
	if is_instance_valid(_ammo_label) and local_player != null and is_instance_valid(local_player):
		var tp_arm: float = float(local_player.get("touch_teleport_timer"))
		if tp_arm > 0.0:
			_ammo_label.text = "TAP MAP TO TELEPORT!"
			_ammo_label.modulate = Color(0.38, 0.96, 1.0)
		else:
			var orbs_n: int = int(local_player.get("chase_orb_charges"))
			_ammo_label.text = "RED ORBS: x%d" % orbs_n
			_ammo_label.modulate = Color(1.0, 0.36, 0.30) if orbs_n > 0 else Color(0.62, 0.68, 0.78)
	if not is_instance_valid(_kad_label):
		return
	if NetworkManager.chase_elimination:
		var alive_runners: int = 0
		for p in NetworkManager.get_players_cached():
			if is_instance_valid(p) and not bool(p.get("is_dead")) and not bool(p.get("is_chase_chaser")) and not bool(p.get("is_chase_soul")):
				alive_runners += 1
		if is_chaser:
			_kad_label.text = "REMAINING LEFT: %d" % alive_runners
			_kad_label.modulate = Color(1.0, 0.44, 0.30)
		else:
			var my_pid_e: int = int(local_player.get("peer_id")) if (local_player != null and is_instance_valid(local_player)) else (multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1)
			var my_score_e: int = NetworkManager.get_chase_score(my_pid_e)
			_kad_label.text = "SCORE: %d  |  REMAINING: %d" % [my_score_e, alive_runners]
			_kad_label.modulate = Color(1.0, 0.90, 0.45)
		return
	var my_pid: int = int(local_player.get("peer_id")) if (local_player != null and is_instance_valid(local_player)) else (multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1)
	var my_score: int = NetworkManager.get_chase_score(my_pid)
	var top_name: String = "-"
	var top_score: int = -1
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p):
			continue
		var pid: int = int(p.get("peer_id"))
		var sc: int = NetworkManager.get_chase_score(pid)
		if sc > top_score:
			top_score = sc
			top_name = str(p.get("player_name"))
	if top_score < 0:
		top_score = 0
	_kad_label.text = "SCORE: %d  |  TOP: %s (%d)" % [my_score, top_name, top_score]
	_kad_label.modulate = Color(1.0, 0.90, 0.45)


func _refresh_chase_banner() -> void:
	if is_instance_valid(_chase_banner):
		_chase_banner.visible = false
	_update_chase_top_score_label()


func _get_player_head_texture(peer_id: int) -> Texture2D:
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p):
			continue
		if int(p.get("peer_id")) == peer_id:
			var entry: Dictionary = {
				"skin_id": int(p.get("skin_id")),
				"torso_id": int(p.get("torso_id")),
				"head_id": int(p.get("head_id"))
			}
			return _make_chase_roulette_head(entry)
	return null


func show_chase_startup_popup(chaser_name: String, is_local_chaser: bool, chaser_pid: int = -1) -> void:
	var txt: String = "YOU ARE THE CHASER!  •  CATCH EVERYONE!" if is_local_chaser else ("%s IS THE CHASER!  •  RUN!" % chaser_name.to_upper())
	var col: Color = Color(1.0, 0.88, 0.34) if is_local_chaser else Color(1.0, 0.42, 0.32)
	var target_pid: int = chaser_pid if chaser_pid != -1 else NetworkManager.chase_chaser_id
	var head_tex: Texture2D = _get_player_head_texture(target_pid)
	show_chase_center_alert(txt, col, head_tex)


func show_chase_center_alert(msg: String, col: Color, icon_tex: Texture2D = null) -> void:
	if is_instance_valid(_chase_alert_popup):
		_chase_alert_popup.queue_free()
		_chase_alert_popup = null
	var pop := PanelContainer.new()
	_chase_alert_popup = pop
	pop.anchor_left = 0.5
	pop.anchor_right = 0.5
	pop.anchor_top = 1.0
	pop.anchor_bottom = 1.0
	pop.offset_left = -310
	pop.offset_right = 310
	pop.offset_top = -100
	pop.offset_bottom = -24
	pop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pop.z_index = 80
	var psb: StyleBox = _make_panel_style(Color(0.14, 0.05, 0.06, 0.68), Color(col.r, col.g, col.b, 0.88))
	if psb is StyleBoxTexture:
		(psb as StyleBoxTexture).modulate_color = Color(1.0, 1.0, 1.0, 0.72)
	elif psb is StyleBoxFlat:
		(psb as StyleBoxFlat).bg_color.a = 0.72
	pop.add_theme_stylebox_override("panel", psb)
	add_child(pop)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pop.add_child(row)

	if icon_tex != null:
		var icon_rect := TextureRect.new()
		icon_rect.texture = icon_tex
		icon_rect.custom_minimum_size = Vector2(52, 52)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon_rect)

	var lbl := Label.new()
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	lbl.add_theme_font_size_override("font_size", 18)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	lbl.add_theme_constant_override("outline_size", 3)
	lbl.text = msg
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(lbl)

	pop.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(pop, "modulate:a", 1.0, 0.20)
	tw.tween_interval(2.8)
	tw.tween_property(pop, "modulate:a", 0.0, 0.45)
	tw.tween_callback(func():
		if is_instance_valid(pop):
			pop.queue_free()
		if _chase_alert_popup == pop:
			_chase_alert_popup = null
	)


func _on_chase_abilities_changed(dash_cd: float, orb_charges: int, speed_boost_left: float, is_chaser: bool, is_soul: bool) -> void:
	if not NetworkManager.is_chase_mode():
		return
	_ensure_chase_hud_banner()
	_refresh_chase_banner()
	_refresh_test_bot_btn()
	if is_instance_valid(_ammo_label):
		_ammo_label.text = "RED ORBS: x%d" % orb_charges
		_ammo_label.modulate = Color(1.0, 0.36, 0.30) if orb_charges > 0 else Color(0.62, 0.68, 0.78)
	if is_instance_valid(_btn_zoom):
		_btn_zoom.visible = is_soul
	if is_instance_valid(_btn_ability_1):
		_btn_ability_1.visible = not is_soul
		var ic1: TextureRect = _btn_ability_1.get_meta("icon_rect") as TextureRect if _btn_ability_1.has_meta("icon_rect") else null
		if is_instance_valid(ic1) and ic1.texture == null:
			ic1.texture = AgentData.get_ability_icon_texture("dash_speed")
			ic1.custom_minimum_size = Vector2(36, 36)
		var lbl1: Label = _btn_ability_1.get_meta("status_lbl") as Label if _btn_ability_1.has_meta("status_lbl") else null
		if lbl1 != null:
			lbl1.text = "" if dash_cd <= 0.0 else "%.0fs" % ceilf(dash_cd)
			lbl1.visible = dash_cd > 0.0
			lbl1.modulate = Color(1.0, 0.92, 0.45)
		_btn_ability_1.modulate = Color(1, 1, 1, 1) if dash_cd <= 0.0 else Color(0.52, 0.56, 0.64, 0.85)
	if is_instance_valid(_btn_ability_2):
		_btn_ability_2.visible = not is_soul
		var tp_arm: float = float(local_player.get("touch_teleport_timer")) if (local_player != null and is_instance_valid(local_player)) else 0.0
		var ic2: TextureRect = _btn_ability_2.get_meta("icon_rect") as TextureRect if _btn_ability_2.has_meta("icon_rect") else null
		if is_instance_valid(ic2):
			var want_kind: String = "speed" if is_chaser else "touch_teleport"
			if str(ic2.get_meta("chase_icon_kind", "")) != want_kind:
				ic2.set_meta("chase_icon_kind", want_kind)
				ic2.texture = AgentData.get_ability_icon_texture(want_kind)
				ic2.custom_minimum_size = Vector2(36, 36)
			ic2.modulate = Color(0.35, 0.96, 1.0) if (not is_chaser and tp_arm > 0.0) else (Color(1.0, 0.88, 0.24) if (is_chaser and speed_boost_left > 0.0) else Color.WHITE)
		var lbl2: Label = _btn_ability_2.get_meta("status_lbl") as Label if _btn_ability_2.has_meta("status_lbl") else null
		if lbl2 != null:
			lbl2.visible = true
			if is_chaser and speed_boost_left > 0.0:
				lbl2.text = "%.1fs" % speed_boost_left
				lbl2.modulate = Color(1.0, 0.88, 0.24)
			else:
				lbl2.text = "x%d" % orb_charges
				lbl2.modulate = Color(1.0, 0.72, 0.28) if (is_chaser and orb_charges > 0) else (Color(0.38, 0.96, 1.0) if orb_charges > 0 else Color(0.60, 0.66, 0.76))
		var ready2: bool = (speed_boost_left > 0.0 or orb_charges > 0) if is_chaser else (tp_arm > 0.0 or orb_charges > 0)
		_btn_ability_2.modulate = Color(1, 1, 1, 1) if ready2 else Color(0.50, 0.54, 0.62, 0.84)


var _chase_roulette_overlay: ColorRect = null
var _chase_roulette_head_cache: Dictionary = {}


func _make_chase_roulette_head(entry: Dictionary) -> Texture2D:
	var s_id: int = ModularCharacter.clamp_skin_id(int(entry.get("skin_id", 0)))
	var t_id: int = clampi(int(entry.get("torso_id", 0)), 0, ModularCharacter.MAX_PART_INDEX)
	var raw_h: int = int(entry.get("head_id", -1))
	var h_id: int = ModularCharacter.clamp_head_id(raw_h) if raw_h >= 0 else -1
	var face_acc_id: int = ModularCharacter.clamp_face_acc_id(int(entry.get("face_acc_id", -1)))
	var mask_id: int = ModularCharacter.clamp_mask_id(int(entry.get("mask_id", -1)))
	var key: String = "%d_%d_%d_%d_%d" % [s_id, t_id, h_id, face_acc_id, mask_id]
	if _chase_roulette_head_cache.has(key):
		return _chase_roulette_head_cache[key] as Texture2D

	var skin_path: String = ModularCharacter.get_part_texture_path("skin", s_id)
	var head_path: String = ModularCharacter.get_part_texture_path("head", h_id) if h_id >= 0 else ""
	var skin_tex: Texture2D = (load(skin_path) as Texture2D) if ResourceLoader.exists(skin_path) else null
	var head_tex: Texture2D = (load(head_path) as Texture2D) if (not head_path.is_empty() and ResourceLoader.exists(head_path)) else null
	if skin_tex == null and head_tex == null:
		return null
	var canvas := Image.create(192, 192, false, Image.FORMAT_RGBA8)
	canvas.fill(Color(0, 0, 0, 0))
	var blit_part := func(tex: Texture2D, base_pos: Vector2, piv: Vector2, sc: Vector2, fl: Vector2i):
		if tex == null:
			return
		var n_frames: int = ModularCharacter.SHEET_FRAMES if tex.get_width() >= tex.get_height() * 4 else 1
		var fw: int = maxi(1, tex.get_width() / n_frames)
		var fh: int = maxi(1, tex.get_height())
		var src_img: Image = tex.get_image()
		if src_img == null:
			return
		if src_img.is_compressed():
			src_img.decompress()
		var img: Image = src_img.get_region(Rect2i(0, 0, fw, fh))
		if img.get_format() != Image.FORMAT_RGBA8:
			img.convert(Image.FORMAT_RGBA8)
		if fl.x != 0:
			img.flip_x()
		if fl.y != 0:
			img.flip_y()
		var base_s: float = float(ModularCharacter.FRAME_SIZE.y) / float(fh)
		var sx: float = base_s * sc.x * 1.6
		var sy: float = base_s * sc.y * 1.6
		var dst_w: int = maxi(1, int(round(float(fw) * sx)))
		var dst_h: int = maxi(1, int(round(float(fh) * sy)))
		img.resize(dst_w, dst_h, Image.INTERPOLATE_LANCZOS)
		var cpos := base_pos + Vector2(piv.x * sx, piv.y * sy)
		var tl := Vector2i(int(round(cpos.x - float(dst_w) * 0.5)), int(round(cpos.y - float(dst_h) * 0.5)))
		canvas.blend_rect(img, Rect2i(0, 0, dst_w, dst_h), tl)

	var skin_piv: Vector2 = ModularCharacter.get_asset_pivot("skin", s_id, t_id)
	var skin_sc: Vector2 = ModularCharacter.get_asset_scale("skin", s_id, t_id)
	var skin_fl: Vector2i = ModularCharacter.get_asset_flip("skin", s_id, t_id)
	var skin_z: int = ModularCharacter.get_asset_z_offset("skin", s_id, t_id)
	var center := Vector2(96.0, 96.0)
	var h_piv := ModularCharacter.get_asset_pivot("head", h_id, s_id) if h_id >= 0 else Vector2.ZERO
	var h_sc := (ModularCharacter.get_asset_scale("head", h_id, s_id) * skin_sc) if h_id >= 0 else Vector2.ONE
	var h_fl := ModularCharacter.get_asset_flip("head", h_id, s_id) if h_id >= 0 else Vector2i.ZERO
	var h_z := ModularCharacter.get_asset_z_offset("head", h_id, s_id) if h_id >= 0 else 0
	if head_tex != null and (skin_tex == null or h_z < skin_z):
		blit_part.call(head_tex, center, h_piv, h_sc, h_fl)
		if skin_tex != null:
			blit_part.call(skin_tex, center, skin_piv, skin_sc, skin_fl)
	else:
		if skin_tex != null:
			blit_part.call(skin_tex, center, skin_piv, skin_sc, skin_fl)
		if head_tex != null:
			blit_part.call(head_tex, center, h_piv, h_sc, h_fl)

	if mask_id >= 0:
		var m_path: String = ModularCharacter.get_mask_texture_path(mask_id)
		if not m_path.is_empty() and ResourceLoader.exists(m_path):
			var m_tex: Texture2D = load(m_path) as Texture2D
			var m_piv := ModularCharacter.get_asset_pivot("mask", mask_id, s_id)
			var m_sc := ModularCharacter.get_asset_scale("mask", mask_id, s_id) * skin_sc
			var m_fl := ModularCharacter.get_asset_flip("mask", mask_id, s_id)
			blit_part.call(m_tex, center, m_piv, m_sc, m_fl)

	if face_acc_id >= 0:
		var f_path: String = ModularCharacter.get_face_acc_texture_path(face_acc_id)
		if not f_path.is_empty() and ResourceLoader.exists(f_path):
			var f_tex: Texture2D = load(f_path) as Texture2D
			var f_piv := ModularCharacter.get_asset_pivot("face_acc", face_acc_id, s_id)
			var f_sc := ModularCharacter.get_asset_scale("face_acc", face_acc_id, s_id) * skin_sc
			var f_fl := ModularCharacter.get_asset_flip("face_acc", face_acc_id, s_id)
			blit_part.call(f_tex, center, f_piv, f_sc, f_fl)

	var used: Rect2i = canvas.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return null
	var trimmed: Image = canvas.get_region(used)
	var sf: float = 56.0 / float(maxi(used.size.x, used.size.y))
	var tw: int = maxi(1, int(round(float(used.size.x) * sf)))
	var th: int = maxi(1, int(round(float(used.size.y) * sf)))
	trimmed.resize(tw, th, Image.INTERPOLATE_LANCZOS)
	var sq := Image.create(60, 60, false, Image.FORMAT_RGBA8)
	sq.fill(Color(0, 0, 0, 0))
	sq.blit_rect(trimmed, Rect2i(0, 0, tw, th), Vector2i((60 - tw) / 2, (60 - th) / 2))
	var out_tex := ImageTexture.create_from_image(sq)
	_chase_roulette_head_cache[key] = out_tex
	return out_tex


func start_chase_roulette(entries: Array, chaser_id: int, on_done: Callable) -> void:
	if is_instance_valid(_chase_roulette_overlay):
		_chase_roulette_overlay.queue_free()
	if entries.is_empty():
		if on_done.is_valid():
			on_done.call()
		return

	_chase_roulette_overlay = ColorRect.new()
	_chase_roulette_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chase_roulette_overlay.color = Color(0.02, 0.04, 0.08, 0.78)
	_chase_roulette_overlay.z_index = 95
	add_child(_chase_roulette_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_chase_roulette_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 320)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 22, 18))
	center.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	var title_lbl := Label.new()
	title_lbl.text = "SELECTING CHASER..."
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	title_lbl.add_theme_font_size_override("font_size", 24)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.84, 0.28))
	title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	title_lbl.add_theme_constant_override("outline_size", 4)
	v.add_child(title_lbl)

	var cols: int = clampi(entries.size(), 2, 5)
	var grid := GridContainer.new()
	grid.columns = cols
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	v.add_child(grid)

	var sb_idle := StyleBoxFlat.new()
	sb_idle.bg_color = Color(0.09, 0.13, 0.20, 0.94)
	sb_idle.border_width_left = 2
	sb_idle.border_width_right = 2
	sb_idle.border_width_top = 2
	sb_idle.border_width_bottom = 2
	sb_idle.border_color = Color(0.26, 0.40, 0.56, 0.72)
	sb_idle.corner_radius_top_left = 8
	sb_idle.corner_radius_top_right = 8
	sb_idle.corner_radius_bottom_left = 8
	sb_idle.corner_radius_bottom_right = 8
	sb_idle.content_margin_left = 8
	sb_idle.content_margin_right = 8
	sb_idle.content_margin_top = 8
	sb_idle.content_margin_bottom = 8

	var sb_hover := sb_idle.duplicate()
	sb_hover.bg_color = Color(0.24, 0.20, 0.08, 0.98)
	sb_hover.border_color = Color(1.0, 0.86, 0.28, 1.0)

	var sb_win := sb_idle.duplicate()
	sb_win.bg_color = Color(0.36, 0.09, 0.08, 1.0)
	sb_win.border_color = Color(1.0, 0.32, 0.22, 1.0)

	var slot_cards: Array[PanelContainer] = []
	var slot_badges: Array[Label] = []
	var chaser_idx: int = 0
	var chaser_name: String = "Player"

	for i in range(entries.size()):
		var e: Dictionary = entries[i] as Dictionary
		if int(e.get("peer_id", -1)) == chaser_id:
			chaser_idx = i
			chaser_name = str(e.get("name", "Player"))

		var sc := PanelContainer.new()
		sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.custom_minimum_size = Vector2(110, 96)
		sc.add_theme_stylebox_override("panel", sb_idle)
		grid.add_child(sc)
		slot_cards.append(sc)

		var sv := VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sv.add_theme_constant_override("separation", 3)
		sc.add_child(sv)

		var htr := TextureRect.new()
		htr.texture = _make_chase_roulette_head(e)
		htr.custom_minimum_size = Vector2(46, 46)
		htr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		htr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		htr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		sv.add_child(htr)

		var nl := Label.new()
		var nm_str: String = str(e.get("name", "Player"))
		nl.text = nm_str + (" (YOU)" if bool(e.get("is_local", false)) else "")
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		nl.add_theme_font_size_override("font_size", 12)
		nl.modulate = Color(0.45, 0.92, 1.0) if bool(e.get("is_local", false)) else Color(0.96, 0.98, 1.0)
		sv.add_child(nl)

		var bl := Label.new()
		bl.text = "RUNNER"
		bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		bl.add_theme_font_size_override("font_size", 10)
		bl.modulate = Color(0.45, 0.65, 0.80)
		sv.add_child(bl)
		slot_badges.append(bl)

	var sub_lbl := Label.new()
	sub_lbl.text = "ROLLING RANDOM CHASER..."
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	sub_lbl.add_theme_font_size_override("font_size", 16)
	sub_lbl.modulate = Color(0.45, 0.92, 1.0)
	v.add_child(sub_lbl)

	# Build roulette step indices ending cleanly on chaser_idx
	var n: int = slot_cards.size()
	var total_steps: int = maxi(16, n * 3 + chaser_idx + 1)
	var start_offset: int = (chaser_idx - (total_steps - 1)) % n
	if start_offset < 0:
		start_offset += n

	var run_roulette := func():
		for step in range(total_steps):
			if not is_instance_valid(_chase_roulette_overlay):
				return
			var idx: int = (start_offset + step) % n
			var is_last: bool = (step == total_steps - 1)
			for j in range(n):
				if j == idx:
					slot_cards[j].add_theme_stylebox_override("panel", sb_win if is_last else sb_hover)
					slot_cards[j].modulate = Color(1.0, 1.0, 1.0, 1.0)
					slot_badges[j].text = "★ CHASER ★" if is_last else "▶ ..."
					slot_badges[j].modulate = Color(1.0, 0.34, 0.24) if is_last else Color(1.0, 0.88, 0.30)
				else:
					slot_cards[j].add_theme_stylebox_override("panel", sb_idle)
					slot_cards[j].modulate = Color(0.62, 0.68, 0.78, 0.90)
					slot_badges[j].text = "RUNNER"
					slot_badges[j].modulate = Color(0.45, 0.65, 0.80)
			if DisplayServer.get_name() != "headless":
				SettingsManager.play_ui_click()
			var t_norm: float = float(step) / float(maxi(1, total_steps - 1))
			var delay_sec: float = lerpf(0.055, 0.26, t_norm * t_norm)
			if is_last:
				title_lbl.text = "★ CHASER SELECTED! ★"
				title_lbl.add_theme_color_override("font_color", Color(1.0, 0.34, 0.24))
				sub_lbl.text = "%s IS THE CHASER! RUN!" % chaser_name.to_upper()
				sub_lbl.modulate = Color(1.0, 0.86, 0.30)
				var win_card: PanelContainer = slot_cards[chaser_idx]
				win_card.pivot_offset = win_card.size * 0.5
				var pop := create_tween()
				pop.tween_property(win_card, "scale", Vector2(1.10, 1.10), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				pop.tween_property(win_card, "scale", Vector2(1.02, 1.02), 0.12)
				await get_tree().create_timer(1.10).timeout
			else:
				await get_tree().create_timer(delay_sec).timeout

		if is_instance_valid(_chase_roulette_overlay):
			var fade := create_tween()
			fade.tween_property(_chase_roulette_overlay, "modulate:a", 0.0, 0.25)
			await fade.finished
			if is_instance_valid(_chase_roulette_overlay):
				_chase_roulette_overlay.queue_free()
				_chase_roulette_overlay = null
		if on_done.is_valid():
			on_done.call()

	run_roulette.call()


func _on_agent_state_changed(cooldowns: Array, max_cooldowns: Array, held_throwable: int, stun_left: float) -> void:
	_refresh_agent_hud(cooldowns, max_cooldowns, held_throwable, stun_left)
	_refresh_throw_button()


func _refresh_agent_hud(cooldowns: Array, max_cooldowns: Array, held_throwable: int, stun_left: float) -> void:
	if not NetworkManager.is_agent_clash_mode():
		return
	var arch_id: int = int(local_player.get("archetype_id")) if local_player != null else ProfileManager.archetype_id
	_refresh_top_info_pill()
	var btns: Array[Button] = [_btn_ability_1, _btn_ability_2, _btn_ability_3, _btn_ult]
	var kill_prog: int = int(local_player.get("ability_kill_progress")) if local_player != null else 0
	var ult_pts: int = int(local_player.get("ult_points")) if local_player != null else 0
	var ab_lock: float = float(local_player.get("ability_lock_timer")) if local_player != null else 0.0
	var frz_t: float = float(local_player.get("freeze_timer")) if local_player != null else 0.0
	for i in range(4):
		var btn: Button = btns[i]
		if not is_instance_valid(btn):
			continue
		var ab: Dictionary = local_player.get_active_ability_slot(i) if (local_player != null and local_player.has_method("get_active_ability_slot")) else AgentData.get_ability_slot(arch_id, i)
		var ab_kind: String = str(ab.get("kind", ""))
		var icon_rect: TextureRect = btn.get_meta("icon_rect") as TextureRect if btn.has_meta("icon_rect") else null
		var status_lbl: Label = btn.get_meta("status_lbl") as Label if btn.has_meta("status_lbl") else null
		if is_instance_valid(icon_rect):
			icon_rect.texture = AgentData.get_ability_icon_texture(ab_kind)
		var cd: float = float(cooldowns[i]) if i < cooldowns.size() else 0.0
		var max_cd: float = float(max_cooldowns[i]) if i < max_cooldowns.size() else 1.0
		var _unused := max_cd
		var st_txt: String = "READY"
		var is_ready: bool = false
		if frz_t > 0.0:
			st_txt = "FRZ"
			btn.modulate = Color(0.45, 0.85, 1.0, 0.80)
		elif ab_lock > 0.0:
			st_txt = "LOCK"
			btn.modulate = Color(0.42, 0.44, 0.52, 0.65)
		elif stun_left > 0.0:
			st_txt = "STUN"
			btn.modulate = Color(0.50, 0.58, 0.72, 0.72)
		elif i == 3:
			if ult_pts < 4:
				st_txt = "%d/4 ULT" % ult_pts
				btn.modulate = Color(0.45, 0.48, 0.56, 0.62)
			else:
				st_txt = "ULT!"
				is_ready = true
				btn.modulate = Color(1.30, 1.15, 1.15, 1.0)
		elif cd > 0.05:
			st_txt = "%d/2" % kill_prog
			btn.modulate = Color(0.45, 0.48, 0.56, 0.62)
		else:
			st_txt = "READY"
			is_ready = true
			btn.modulate = Color(1.22, 1.22, 1.22, 1.0)
		var ready_fx: Control = btn.get_meta("ready_fx") as Control if btn.has_meta("ready_fx") else null
		if is_instance_valid(ready_fx):
			ready_fx.visible = is_ready
			if is_ready:
				ready_fx.queue_redraw()
		if is_instance_valid(icon_rect):
			icon_rect.modulate = Color(1.18, 1.18, 1.18, 1.0) if is_ready else Color(0.70, 0.74, 0.82, 0.80)
		if is_instance_valid(status_lbl):
			status_lbl.text = st_txt
			if is_ready:
				status_lbl.modulate = Color(1.0, 0.90, 0.24) if i == 3 else Color(1.0, 0.96, 0.54)
			else:
				status_lbl.modulate = Color(0.75, 0.80, 0.88)

	_refresh_pick_button()

	if is_instance_valid(_stun_banner) and is_instance_valid(_stun_label):
		_stun_banner.visible = stun_left > 0.0
		if stun_left > 0.0:
			_stun_label.text = "STUNNED! %.1fs" % stun_left


func _on_bombs_changed(count: int, bomb_type: String) -> void:
	if not is_instance_valid(_btn_bomb):
		return
	var ic: HudBtnIcon = _btn_bomb.get_meta("hud_icon") as HudBtnIcon if _btn_bomb.has_meta("hud_icon") else null
	if ic != null:
		ic.bomb_type = "frag" if bomb_type.is_empty() else bomb_type
		ic.count = maxi(0, count)
		ic.queue_redraw()
	_btn_bomb.text = ""
	_btn_bomb.visible = (not NetworkManager.is_agent_clash_mode()) and (not NetworkManager.is_chase_mode()) and (not NetworkManager.is_gun_master_mode()) and NetworkManager.allow_explosives
	if is_instance_valid(_bomb_hud_icon):
		_bomb_hud_icon.bomb_type = bomb_type
		_bomb_hud_icon.queue_redraw()
	if is_instance_valid(_bomb_hud_label):
		_bomb_hud_label.text = "%d" % maxi(0, count)
	_btn_bomb.modulate = Color.WHITE if count > 0 else Color(0.55, 0.58, 0.65)


func _on_zoom_changed(zoom_level: int, max_zoom: int) -> void:
	if not is_instance_valid(_btn_zoom):
		return
	var ic: HudBtnIcon = _btn_zoom.get_meta("hud_icon") as HudBtnIcon if _btn_zoom.has_meta("hud_icon") else null
	if ic != null:
		ic.zoom_level = zoom_level
		ic.max_zoom = max_zoom
		ic.queue_redraw()
	_btn_zoom.text = ""
	var soul_zoom: bool = NetworkManager.is_chase_mode() and local_player != null and is_instance_valid(local_player) and bool(local_player.get("is_chase_soul"))
	_btn_zoom.visible = soul_zoom or ((not NetworkManager.is_agent_clash_mode()) and (not NetworkManager.is_chase_mode()))
	_btn_zoom.modulate = Color(0.45, 0.92, 1.0) if zoom_level > 1 else Color.WHITE


func _build_preset_overlay() -> void:
	_preset_backdrop = ColorRect.new()
	_preset_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_preset_backdrop.color = Color(0.02, 0.04, 0.08, 0.58)
	_preset_backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	_preset_backdrop.z_index = 40
	_preset_backdrop.visible = false
	add_child(_preset_backdrop)

	_preset_overlay = PanelContainer.new()
	_preset_overlay.anchor_left = 0.5
	_preset_overlay.anchor_right = 0.5
	_preset_overlay.anchor_top = 0.5
	_preset_overlay.anchor_bottom = 0.5
	_preset_overlay.offset_left = -430
	_preset_overlay.offset_right = 430
	_preset_overlay.offset_top = -255
	_preset_overlay.offset_bottom = 255
	_preset_overlay.visible = false
	_preset_overlay.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("blue", Color(0.16, 0.22, 0.34, 0.98), 16, 14))
	_preset_overlay.visibility_changed.connect(func():
		if is_instance_valid(_preset_backdrop):
			_preset_backdrop.visible = _preset_overlay.visible
	)
	_preset_backdrop.add_child(_preset_overlay)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 8)
	_preset_overlay.add_child(pv)

	var hdr := HBoxContainer.new()
	pv.add_child(hdr)

	_preset_timer_label = Label.new()
	_preset_timer_label.text = "CHOOSE GUNS PRESET"
	_preset_timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_preset_timer_label.add_theme_font_size_override("font_size", 18)
	_preset_timer_label.modulate = Color(1.0, 0.86, 0.28)
	_preset_timer_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(_preset_timer_label)

	# Economy Armor Bar (Cash + Tappable Shield & Helmet Buy Buttons)
	_econ_top_bar = HBoxContainer.new()
	_econ_top_bar.add_theme_constant_override("separation", 10)
	_econ_top_bar.visible = false
	pv.add_child(_econ_top_bar)

	_econ_menu_cash_lbl = Label.new()
	_econ_menu_cash_lbl.text = "CASH: $850"
	_econ_menu_cash_lbl.add_theme_font_size_override("font_size", 20)
	_econ_menu_cash_lbl.modulate = Color(0.42, 0.96, 0.58)
	_econ_menu_cash_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_econ_menu_cash_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_econ_top_bar.add_child(_econ_menu_cash_lbl)

	_econ_buy_shield_btn = Button.new()
	_econ_buy_shield_btn.text = "BUY SHIELD ($%d)" % NetworkManager.ECON_SHIELD_COST
	_econ_buy_shield_btn.icon = _make_armor_icon("shield", Color(0.32, 0.86, 1.0))
	_econ_buy_shield_btn.custom_minimum_size = Vector2(220, 40)
	_econ_buy_shield_btn.focus_mode = Control.FOCUS_NONE
	_econ_buy_shield_btn.add_theme_font_size_override("font_size", 14)
	_econ_buy_shield_btn.pressed.connect(_on_buy_shield_pressed)
	_econ_top_bar.add_child(_econ_buy_shield_btn)

	_econ_buy_helmet_btn = Button.new()
	_econ_buy_helmet_btn.text = "BUY HELMET ($%d)" % NetworkManager.ECON_HELMET_COST
	_econ_buy_helmet_btn.icon = _make_armor_icon("helmet", Color(1.0, 0.86, 0.32))
	_econ_buy_helmet_btn.custom_minimum_size = Vector2(220, 40)
	_econ_buy_helmet_btn.focus_mode = Control.FOCUS_NONE
	_econ_buy_helmet_btn.add_theme_font_size_override("font_size", 14)
	_econ_buy_helmet_btn.pressed.connect(_on_buy_helmet_pressed)
	_econ_top_bar.add_child(_econ_buy_helmet_btn)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pv.add_child(scroll)

	var list_v := VBoxContainer.new()
	list_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_v.add_theme_constant_override("separation", 8)
	scroll.add_child(list_v)

	_preset_cards.clear()
	var last_cat: String = ""
	for i in range(WeaponData.GUN_PRESETS.size()):
		var pri_id: int = int(WeaponData.GUN_PRESETS[i].get("primary", 0))
		var cat_lbl: String = WeaponData.get_weapon_category_label(pri_id)
		if cat_lbl != last_cat:
			var hdr_lbl := Label.new()
			hdr_lbl.text = cat_lbl
			hdr_lbl.add_theme_font_size_override("font_size", 12)
			hdr_lbl.modulate = WeaponData.get_weapon_category_color(pri_id)
			if not last_cat.is_empty():
				var pad := MarginContainer.new()
				pad.add_theme_constant_override("margin_top", 6)
				pad.add_child(hdr_lbl)
				list_v.add_child(pad)
			else:
				list_v.add_child(hdr_lbl)
			last_cat = cat_lbl
		var card := Button.new()
		card.custom_minimum_size = Vector2(0, 82)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.focus_mode = Control.FOCUS_NONE
		var accent: String = str(WeaponData.GUN_PRESETS[i].get("accent", "blue"))
		UIStyle.style_layer_button(card, accent, "", 10, 8)
		card.pressed.connect(_confirm_preset.bind(i))
		list_v.add_child(card)
		_preset_cards.append(card)

		var row_margin := MarginContainer.new()
		row_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		row_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_margin.add_theme_constant_override("margin_left", 20)
		row_margin.add_theme_constant_override("margin_right", 20)
		row_margin.add_theme_constant_override("margin_top", 12)
		row_margin.add_theme_constant_override("margin_bottom", 12)
		card.add_child(row_margin)

		var row_h := HBoxContainer.new()
		row_h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row_h.add_theme_constant_override("separation", 10)
		row_margin.add_child(row_h)

		var title_lbl := Label.new()
		title_lbl.name = "TitleLbl"
		title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		title_lbl.custom_minimum_size = Vector2(145, 0)
		title_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title_lbl.add_theme_font_size_override("font_size", 13)
		row_h.add_child(title_lbl)

		var pri_icon := TextureRect.new()
		pri_icon.name = "PriIcon"
		pri_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pri_icon.custom_minimum_size = Vector2(92, 48)
		pri_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pri_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row_h.add_child(pri_icon)

		var pri_lbl := Label.new()
		pri_lbl.name = "PriLbl"
		pri_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pri_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pri_lbl.clip_text = true
		pri_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pri_lbl.add_theme_font_size_override("font_size", 13)
		row_h.add_child(pri_lbl)

		var sec_icon := TextureRect.new()
		sec_icon.name = "SecIcon"
		sec_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sec_icon.custom_minimum_size = Vector2(80, 44)
		sec_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		sec_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row_h.add_child(sec_icon)

		var sec_lbl := Label.new()
		sec_lbl.name = "SecLbl"
		sec_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sec_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sec_lbl.clip_text = true
		sec_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		sec_lbl.add_theme_font_size_override("font_size", 13)
		row_h.add_child(sec_lbl)

		var bomb_icon := TextureRect.new()
		bomb_icon.name = "BombIcon"
		bomb_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bomb_icon.custom_minimum_size = Vector2(36, 36)
		bomb_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bomb_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row_h.add_child(bomb_icon)

		var cost_lbl := Label.new()
		cost_lbl.name = "CostLbl"
		cost_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cost_lbl.custom_minimum_size = Vector2(96, 0)
		cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		cost_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cost_lbl.add_theme_font_size_override("font_size", 18)
		cost_lbl.visible = false
		row_h.add_child(cost_lbl)

	var footer := HBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.add_theme_constant_override("separation", 12)
	pv.add_child(footer)

	var leave_btn := Button.new()
	leave_btn.text = "LEAVE MATCH"
	leave_btn.custom_minimum_size = Vector2(140, 40)
	leave_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	leave_btn.focus_mode = Control.FOCUS_NONE
	UIStyle.style_layer_button(leave_btn, "red", "", 13, 6)
	leave_btn.pressed.connect(func():
		_show_leave_match_confirm()
	)
	footer.add_child(leave_btn)

	_preset_rand_btn = Button.new()
	_preset_rand_btn.text = "RANDOM"
	_preset_rand_btn.custom_minimum_size = Vector2(140, 40)
	_preset_rand_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_rand_btn.focus_mode = Control.FOCUS_NONE
	UIStyle.style_layer_button(_preset_rand_btn, "purple", "", 13, 6)
	_preset_rand_btn.pressed.connect(func():
		var r_idx: int = randi() % WeaponData.GUN_PRESETS.size()
		_confirm_preset(r_idx)
	)
	footer.add_child(_preset_rand_btn)

	_preset_keep_btn = Button.new()
	_preset_keep_btn.text = "KEEP DEFAULT"
	_preset_keep_btn.custom_minimum_size = Vector2(160, 40)
	_preset_keep_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preset_keep_btn.focus_mode = Control.FOCUS_NONE
	UIStyle.style_layer_button(_preset_keep_btn, "sky", "close", 13, 6)
	_preset_keep_btn.pressed.connect(func():
		if NetworkManager.economy_mode:
			_confirm_eco_save()
		else:
			_confirm_preset(_chosen_preset_idx if _chosen_preset_idx >= 0 else 0)
	)
	footer.add_child(_preset_keep_btn)

	_refresh_preset_cards()


func _refresh_preset_cards() -> void:
	var econ_on: bool = NetworkManager.economy_mode
	var my_id: int = multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1
	var cash: int = NetworkManager.get_economy_money(my_id)
	if is_instance_valid(_preset_timer_label):
		_preset_timer_label.text = "BUY MENU — TAP PRESET OR SAVE (GLOCK)" if econ_on else "CHOOSE GUNS PRESET"
	if is_instance_valid(_preset_rand_btn):
		_preset_rand_btn.visible = not econ_on
	if is_instance_valid(_preset_keep_btn):
		_preset_keep_btn.text = "SAVE (GLOCK)" if econ_on else "KEEP DEFAULT"
	if is_instance_valid(_econ_top_bar):
		_econ_top_bar.visible = econ_on
	if econ_on:
		if is_instance_valid(_econ_menu_cash_lbl):
			_econ_menu_cash_lbl.text = "CASH: $%d" % cash
		var cur_sh: int = int(local_player.get("preset_shield_hp")) if local_player != null else 0
		var cur_hm: int = int(local_player.get("preset_helmet_hp")) if local_player != null else 0
		if is_instance_valid(_econ_buy_shield_btn):
			var sh_owned: bool = cur_sh >= NetworkManager.ECON_SHIELD_HP
			var sh_can: bool = (not sh_owned) and cash >= NetworkManager.ECON_SHIELD_COST
			_econ_buy_shield_btn.text = ("SELL SHIELD (+$%d)" % NetworkManager.ECON_SHIELD_COST) if sh_owned else ("BUY SHIELD ($%d)" % NetworkManager.ECON_SHIELD_COST)
			_econ_buy_shield_btn.disabled = (not sh_owned) and (not sh_can)
			UIStyle.style_layer_button(_econ_buy_shield_btn, "green" if sh_owned else ("sky" if sh_can else "dark"), "", 10, 6)
			_econ_buy_shield_btn.modulate = Color.WHITE if (sh_owned or sh_can) else Color(0.55, 0.55, 0.60, 0.8)
		if is_instance_valid(_econ_buy_helmet_btn):
			var hm_owned: bool = cur_hm >= NetworkManager.ECON_HELMET_HP
			var hm_can: bool = (not hm_owned) and cash >= NetworkManager.ECON_HELMET_COST
			_econ_buy_helmet_btn.text = ("SELL HELMET (+$%d)" % NetworkManager.ECON_HELMET_COST) if hm_owned else ("BUY HELMET ($%d)" % NetworkManager.ECON_HELMET_COST)
			_econ_buy_helmet_btn.disabled = (not hm_owned) and (not hm_can)
			UIStyle.style_layer_button(_econ_buy_helmet_btn, "green" if hm_owned else ("gold" if hm_can else "dark"), "", 10, 6)
			_econ_buy_helmet_btn.modulate = Color.WHITE if (hm_owned or hm_can) else Color(0.55, 0.55, 0.60, 0.8)

	for i in range(mini(_preset_cards.size(), WeaponData.GUN_PRESETS.size())):
		var card: Button = _preset_cards[i]
		var eff: Dictionary = WeaponData.get_effective_preset(i)
		var p_id: int = int(eff["primary"])
		var s_id: int = int(eff["secondary"])
		var w_pri: WeaponData = WeaponData.get_weapon(p_id, 0, 0)
		var w_sec: WeaponData = WeaponData.get_weapon(s_id, 0, 0)
		var p_name: String = w_pri.display_name
		var s_name: String = w_sec.display_name
		var bombs_n: int = int(eff.get("bombs", 0))
		var b_type: String = str(eff.get("bomb_type", "frag"))
		var bomb_txt: String = ("%dx %s" % [bombs_n, b_type.capitalize()]) if bombs_n > 0 else "No Bombs"
		var cost: int = int(eff.get("cost", 0))
		var can_buy: bool = (not econ_on) or (cash >= cost)
		card.disabled = not can_buy
		card.modulate = Color.WHITE if can_buy else Color(0.55, 0.52, 0.55, 0.72)

		var row_h := card.get_node_or_null("MarginContainer/HBoxContainer")
		if row_h == null and card.get_child_count() > 0:
			row_h = card.get_child(0).get_child(0)
		if row_h != null:
			(row_h.get_node("TitleLbl") as Label).text = "%s\n(%s)" % [str(eff["name"]), bomb_txt]
			(row_h.get_node("PriLbl") as Label).text = p_name
			(row_h.get_node("SecLbl") as Label).text = s_name
			(row_h.get_node("PriIcon") as TextureRect).texture = _get_weapon_icon_tex(p_id, w_pri)
			(row_h.get_node("SecIcon") as TextureRect).texture = _get_weapon_icon_tex(s_id, w_sec)
			var b_icon := row_h.get_node("BombIcon") as TextureRect
			b_icon.visible = bombs_n > 0
			b_icon.texture = WeaponData.get_bomb_atlas_texture(b_type)
			var cost_lbl := row_h.get_node("CostLbl") as Label
			cost_lbl.visible = econ_on
			if econ_on:
				cost_lbl.text = "$%d" % cost
				cost_lbl.modulate = Color(0.45, 0.96, 0.58) if can_buy else Color(1.0, 0.36, 0.34)


func _get_weapon_icon_tex(w_id: int, _wd: WeaponData) -> Texture2D:
	return WeaponData.get_weapon_atlas_texture(w_id, ProfileManager.get_equipped_gun_skin_row(w_id))


func _make_armor_icon(kind: String, col: Color) -> Texture2D:
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ink := Color(0.06, 0.08, 0.12, 1.0)
	var hi := col.lightened(0.35)
	for py in range(24):
		for px in range(24):
			var dx: float = absf(float(px) - 11.5)
			if kind == "shield":
				if py >= 3 and py <= 20:
					var half_w: float = 8.0 if py <= 11 else lerpf(8.0, 0.5, float(py - 11) / 9.0)
					if dx <= half_w + 1.2 and dx >= half_w - 0.8:
						img.set_pixel(px, py, ink)
					elif py == 3 and dx <= half_w + 1.0:
						img.set_pixel(px, py, ink)
					elif dx < half_w - 0.8:
						img.set_pixel(px, py, hi if (px < 11 and py < 12) else col)
			else:
				# Tactical combat helmet dome + visor brim
				var dy: float = float(py) - 13.5
				var r_sq: float = dx * dx + dy * dy
				if py <= 15 and r_sq <= 82.0 and r_sq >= 56.0:
					img.set_pixel(px, py, ink)
				elif py <= 14 and r_sq < 56.0:
					img.set_pixel(px, py, hi if (px < 11 and py < 10) else col)
				elif py >= 15 and py <= 17 and dx <= 9.5:
					img.set_pixel(px, py, ink if (py == 17 or dx >= 8.2) else Color(0.18, 0.22, 0.28))
	return ImageTexture.create_from_image(img)


func _make_bomb_icon(b_type: String) -> Texture2D:
	var img := Image.create(24, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var col: Color
	match b_type:
		"sticky":
			col = Color(0.28, 0.72, 1.0)
		"time":
			col = Color(1.0, 0.28, 0.22)
		"mine":
			col = Color(1.0, 0.62, 0.18)
		"cluster":
			col = Color(1.0, 0.42, 0.15)
		_:
			col = Color(0.28, 0.92, 0.42)
	for py in range(24):
		for px in range(24):
			var dx: float = float(px) - 12.0
			var dy: float = float(py) - 13.0
			if b_type == "mine":
				if absf(dx) <= 9.0 and dy >= -2.0 and dy <= 5.0:
					img.set_pixel(px, py, col)
				elif dx * dx + (dy + 4.0) * (dy + 4.0) <= 6.0:
					img.set_pixel(px, py, Color(1.0, 0.2, 0.15))
			elif b_type == "time":
				if absf(dx) <= 7.0 and absf(dy) <= 6.0:
					img.set_pixel(px, py, col if (absf(dx) > 5.0 or absf(dy) > 4.0) else Color(0.14, 0.16, 0.20))
				if dx * dx + dy * dy <= 4.0:
					img.set_pixel(px, py, Color(1.0, 0.25, 0.2))
			else:
				if dx * dx + dy * dy <= 49.0:
					img.set_pixel(px, py, col if dx * dx + dy * dy >= 30.0 else Color(0.18, 0.22, 0.20))
				elif absf(dx) <= 2.5 and py >= 3 and py <= 6:
					img.set_pixel(px, py, Color(0.85, 0.85, 0.90))
	return ImageTexture.create_from_image(img)


func _sync_offline_pause_state() -> void:
	var preset_open: bool = is_instance_valid(_preset_overlay) and _preset_overlay.visible
	var menu_vis: bool = (is_instance_valid(_drawer_panel) and _drawer_panel.visible) or (is_instance_valid(_layout_overlay) and _layout_overlay.visible)
	if menu_vis and is_instance_valid(_respawn_panel):
		_respawn_panel.visible = false
	var offline_only: bool = not NetworkManager.is_network_active()
	var drawer_open: bool = offline_only and is_instance_valid(_drawer_panel) and _drawer_panel.visible
	var layout_open: bool = offline_only and is_instance_valid(_layout_overlay) and _layout_overlay.visible
	_set_preset_pause(preset_open or drawer_open or layout_open)


func _set_preset_pause(paused: bool) -> void:
	if paused:
		_left_touch_idx = -1
		_left_mouse_active = false
		_left_knob_offset = Vector2.ZERO
		_right_touch_idx = -1
		_right_mouse_active = false
		_right_knob_offset = Vector2.ZERO
		if is_instance_valid(_stick_canvas):
			_stick_canvas.queue_redraw()
		if local_player != null and is_instance_valid(local_player):
			local_player.virtual_move = Vector2.ZERO
			local_player.virtual_jetpack = false
			local_player.virtual_aim = Vector2.ZERO
			local_player.virtual_fire = false
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = paused


func _open_preset_selector(duration_s: float = PRESET_SELECT_DURATION) -> void:
	if not is_instance_valid(_preset_overlay):
		return
	if NetworkManager.is_agent_clash_mode() or NetworkManager.is_chase_mode() or NetworkManager.is_gun_master_mode() or NetworkManager.are_all_guns_blocked() or (NetworkManager.random_guns_mode and not NetworkManager.economy_mode):
		_preset_overlay.visible = false
		_set_preset_pause(false)
		return
	if is_instance_valid(_mode_intro_banner) and _mode_intro_banner.is_playing():
		_pending_preset_open_after_intro = true
		_pending_preset_duration = duration_s
		_preset_overlay.visible = false
		_set_preset_pause(false)
		return
	_preset_time_left = 10.0 if NetworkManager.economy_mode else duration_s
	_refresh_preset_cards()
	_preset_overlay.visible = true
	_set_preset_pause(true)


var _leave_confirm_overlay: Control = null


func _show_leave_match_confirm() -> void:
	SettingsManager.play_ui_click()
	if not is_instance_valid(_leave_confirm_overlay):
		var ov := ColorRect.new()
		ov.z_index = 160
		ov.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ov.color = Color(0.02, 0.03, 0.06, 0.78)
		ov.mouse_filter = Control.MOUSE_FILTER_STOP
		ov.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(ov)
		_leave_confirm_overlay = ov

		var cc := CenterContainer.new()
		cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ov.add_child(cc)

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(460, 210)
		card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("red", 24, 18))
		cc.add_child(card)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 16)
		card.add_child(vb)

		var title_lbl := Label.new()
		title_lbl.text = "LEAVE MATCH?"
		title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		title_lbl.add_theme_font_size_override("font_size", 24)
		title_lbl.modulate = Color(1.0, 0.84, 0.30)
		vb.add_child(title_lbl)

		var msg_lbl := Label.new()
		msg_lbl.text = "Are you sure you want to leave and return to the Main Menu?"
		msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		msg_lbl.add_theme_font_size_override("font_size", 15)
		msg_lbl.modulate = Color(0.88, 0.92, 0.98)
		vb.add_child(msg_lbl)

		var btn_row := HBoxContainer.new()
		btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
		btn_row.add_theme_constant_override("separation", 14)
		vb.add_child(btn_row)

		var cancel_btn := Button.new()
		cancel_btn.text = "CANCEL"
		cancel_btn.custom_minimum_size = Vector2(170, 46)
		cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cancel_btn.focus_mode = Control.FOCUS_NONE
		UIStyle.style_layer_button(cancel_btn, "sky", "", 15, 8)
		cancel_btn.pressed.connect(func():
			SettingsManager.play_ui_click()
			if is_instance_valid(_leave_confirm_overlay):
				_leave_confirm_overlay.visible = false
		)
		btn_row.add_child(cancel_btn)

		var yes_btn := Button.new()
		yes_btn.text = "LEAVE"
		yes_btn.custom_minimum_size = Vector2(170, 46)
		yes_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		yes_btn.focus_mode = Control.FOCUS_NONE
		UIStyle.style_layer_button(yes_btn, "red", "", 15, 8)
		yes_btn.pressed.connect(func():
			SettingsManager.play_ui_click()
			if is_instance_valid(_leave_confirm_overlay):
				_leave_confirm_overlay.visible = false
			if is_instance_valid(_preset_overlay):
				_preset_overlay.visible = false
			_set_preset_pause(false)
			get_tree().paused = false
			NetworkManager.disconnect_network()
			NetworkManager.go_to_main_menu()
		)
		btn_row.add_child(yes_btn)

	_leave_confirm_overlay.visible = true


func _confirm_preset(preset_idx: int) -> void:
	var idx: int = clampi(preset_idx, 0, WeaponData.GUN_PRESETS.size() - 1)
	if NetworkManager.economy_mode:
		var cost: int = int(WeaponData.GUN_PRESETS[idx].get("cost", 0))
		var my_id: int = multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1
		if not NetworkManager.spend_economy_money(my_id, cost):
			_refresh_preset_cards()
			return
	_chosen_preset_idx = idx
	_preset_selection_done = true
	if is_instance_valid(_preset_overlay):
		_preset_overlay.visible = false
	_set_preset_pause(false)
	if local_player != null and local_player.has_method("apply_gun_preset"):
		local_player.apply_gun_preset(_chosen_preset_idx)
	if not _chosen_bomb_type.is_empty() and local_player != null and local_player.has_method("set_bomb_type"):
		local_player.set_bomb_type(_chosen_bomb_type)
	_refresh_top_info_pill()


func _confirm_eco_save() -> void:
	_preset_selection_done = true
	if is_instance_valid(_preset_overlay):
		_preset_overlay.visible = false
	_set_preset_pause(false)
	if local_player != null and local_player.has_method("apply_eco_glock_only"):
		local_player.apply_eco_glock_only()
	_refresh_top_info_pill()


func _on_buy_shield_pressed() -> void:
	if not NetworkManager.economy_mode or local_player == null:
		return
	var my_id: int = multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1
	if int(local_player.get("preset_shield_hp")) >= NetworkManager.ECON_SHIELD_HP:
		if local_player.has_method("unequip_purchased_shield"):
			local_player.unequip_purchased_shield()
		NetworkManager.add_economy_money(my_id, NetworkManager.ECON_SHIELD_COST, "SELL")
		_refresh_preset_cards()
		return
	if NetworkManager.spend_economy_money(my_id, NetworkManager.ECON_SHIELD_COST):
		if local_player.has_method("equip_purchased_shield"):
			local_player.equip_purchased_shield()
		_refresh_preset_cards()


func _on_buy_helmet_pressed() -> void:
	if not NetworkManager.economy_mode or local_player == null:
		return
	var my_id: int = multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1
	if int(local_player.get("preset_helmet_hp")) >= NetworkManager.ECON_HELMET_HP:
		if local_player.has_method("unequip_purchased_helmet"):
			local_player.unequip_purchased_helmet()
		NetworkManager.add_economy_money(my_id, NetworkManager.ECON_HELMET_COST, "SELL")
		_refresh_preset_cards()
		return
	if NetworkManager.spend_economy_money(my_id, NetworkManager.ECON_HELMET_COST):
		if local_player.has_method("equip_purchased_helmet"):
			local_player.equip_purchased_helmet()
		_refresh_preset_cards()


func _on_economy_money_changed(peer_id: int, new_money: int, delta: int, reason: String) -> void:
	var my_id: int = multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1
	if peer_id != my_id:
		return
	if is_instance_valid(_econ_hud_cash_lbl):
		_econ_hud_cash_lbl.text = "$%d" % new_money
		if delta > 0 and not reason.is_empty():
			_econ_hud_cash_lbl.pivot_offset = _econ_hud_cash_lbl.size * 0.5
			_econ_hud_cash_lbl.scale = Vector2(1.25, 1.25)
			create_tween().tween_property(_econ_hud_cash_lbl, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_preset_overlay) and _preset_overlay.visible:
		_refresh_preset_cards()


func _build_live_kda_overlay() -> void:
	_live_kda_overlay = ColorRect.new()
	_live_kda_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_live_kda_overlay.color = Color(0.02, 0.03, 0.06, 0.78)
	_live_kda_overlay.visible = false
	_live_kda_overlay.z_index = 85
	_live_kda_overlay.gui_input.connect(func(ev: InputEvent):
		if (ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed):
			_set_live_kda_visible(false)
	)
	add_child(_live_kda_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_PASS
	_live_kda_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 0)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 22, 18))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	vb.add_child(top_row)

	var left_pad := Control.new()
	left_pad.custom_minimum_size = Vector2(44, 0)
	top_row.add_child(left_pad)

	var title_lbl := Label.new()
	title_lbl.text = "SCOREBOARD"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	title_lbl.add_theme_font_size_override("font_size", 26)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.26))
	title_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	title_lbl.add_theme_constant_override("outline_size", 4)
	top_row.add_child(title_lbl)

	var close_x_btn := Button.new()
	close_x_btn.text = "✕"
	close_x_btn.custom_minimum_size = Vector2(44, 38)
	close_x_btn.focus_mode = Control.FOCUS_NONE
	close_x_btn.add_theme_font_size_override("font_size", 18)
	UIStyle.style_layer_button(close_x_btn, "red", "", 8, 4)
	close_x_btn.pressed.connect(func():
		SettingsManager.play_ui_click()
		_set_live_kda_visible(false)
	)
	top_row.add_child(close_x_btn)

	var hdr_panel := PanelContainer.new()
	hdr_panel.custom_minimum_size = Vector2(0, 48)
	hdr_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("topbar", 32, 12))
	vb.add_child(hdr_panel)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 6)
	hdr_panel.add_child(hdr_row)
	var col_specs: Array = [
		["RANK", 62, Color(1.0, 0.86, 0.34), HORIZONTAL_ALIGNMENT_CENTER],
		["PLAYER", 0, Color(0.92, 0.94, 0.98), HORIZONTAL_ALIGNMENT_LEFT],
		["PING", 66, Color(0.45, 0.92, 0.78), HORIZONTAL_ALIGNMENT_CENTER],
		["KILLS", 68, Color(0.45, 0.96, 0.56), HORIZONTAL_ALIGNMENT_CENTER],
		["ASSISTS", 74, Color(0.42, 0.86, 1.0), HORIZONTAL_ALIGNMENT_CENTER],
		["DEATHS", 70, Color(1.0, 0.48, 0.46), HORIZONTAL_ALIGNMENT_CENTER],
		["COMBOS", 78, Color(1.0, 0.84, 0.35), HORIZONTAL_ALIGNMENT_CENTER]
	]
	for spec in col_specs:
		var h_lbl := Label.new()
		h_lbl.text = str(spec[0])
		if int(spec[1]) > 0:
			h_lbl.custom_minimum_size = Vector2(float(spec[1]), 0)
		else:
			h_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h_lbl.horizontal_alignment = spec[3]
		h_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		h_lbl.add_theme_font_size_override("font_size", 14)
		h_lbl.add_theme_color_override("font_color", spec[2])
		h_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		h_lbl.add_theme_constant_override("outline_size", 3)
		hdr_row.add_child(h_lbl)

	var rows_scroll := ScrollContainer.new()
	rows_scroll.custom_minimum_size = Vector2(600, 270)
	rows_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(rows_scroll)

	_live_kda_table = VBoxContainer.new()
	_live_kda_table.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_live_kda_table.add_theme_constant_override("separation", 6)
	rows_scroll.add_child(_live_kda_table)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(200, 44)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 16)
	UIStyle.style_layer_button(close_btn, "blue", "", 10, 6)
	close_btn.pressed.connect(func():
		SettingsManager.play_ui_click()
		_set_live_kda_visible(false)
	)
	vb.add_child(close_btn)


func _toggle_live_kda_table() -> void:
	if NetworkManager.is_chase_mode() or not is_instance_valid(_live_kda_overlay):
		return
	SettingsManager.play_ui_click()
	_set_live_kda_visible(not _live_kda_overlay.visible)


func _set_live_kda_visible(show_tbl: bool) -> void:
	if not is_instance_valid(_live_kda_overlay):
		return
	if show_tbl:
		_refresh_live_kda_table()
		_live_kda_overlay.visible = true
		_left_touch_idx = -1
		_right_touch_idx = -1
		_left_mouse_active = false
		_right_mouse_active = false
		_left_knob_offset = Vector2.ZERO
		_right_knob_offset = Vector2.ZERO
		if is_instance_valid(_stick_canvas):
			_stick_canvas.queue_redraw()
	else:
		_live_kda_overlay.visible = false


func _on_peer_pings_updated() -> void:
	if is_instance_valid(_live_kda_overlay) and _live_kda_overlay.visible:
		_refresh_live_kda_table()


func _refresh_live_kda_table() -> void:
	if not is_instance_valid(_live_kda_table):
		return
	for ch in _live_kda_table.get_children():
		ch.queue_free()

	var rankings: Array = NetworkManager.get_sorted_rankings()
	var local_name: String = str(local_player.get("player_name")) if (local_player != null and is_instance_valid(local_player)) else NetworkManager.local_player_name

	var add_player_row := func(r: Dictionary, idx_in_list: int, accent_style: String):
		var p_name: String = str(r.get("name", "Player"))
		var is_local: bool = (p_name == local_name)
		var is_first: bool = (idx_in_list == 0)
		var player_id: int = int(r.get("peer_id", -1))
		var is_bot: bool = bool(r.get("is_bot", false))
		var ping_text: String = "BOT" if is_bot else "—"
		var ping_color: Color = Color(0.68, 0.76, 0.86)
		if not is_bot:
			if not NetworkManager.is_network_active():
				ping_text = "LOCAL"
			else:
				if player_id == 1:
					ping_text = "HOST"
				else:
					var ping_ms: int = NetworkManager.get_peer_ping_ms(player_id)
					ping_text = "%d ms" % ping_ms if ping_ms >= 0 else "…"
					if ping_ms >= 0:
						ping_color = Color(0.45, 0.96, 0.58) if ping_ms <= 80 else (Color(1.0, 0.82, 0.34) if ping_ms <= 150 else Color(1.0, 0.48, 0.46))

		var row_panel := PanelContainer.new()
		row_panel.custom_minimum_size = Vector2(0, 56 if is_local else 50)
		if is_local:
			var me_sb := StyleBoxFlat.new()
			me_sb.bg_color = Color(0.28, 0.22, 0.06, 0.98) if is_first else Color(0.08, 0.28, 0.42, 0.98)
			me_sb.border_width_left = 4
			me_sb.border_width_right = 4
			me_sb.border_width_top = 3
			me_sb.border_width_bottom = 3
			me_sb.border_color = Color(1.0, 0.86, 0.24, 1.0) if is_first else Color(0.30, 0.94, 1.0, 1.0)
			me_sb.corner_radius_top_left = 8
			me_sb.corner_radius_top_right = 8
			me_sb.corner_radius_bottom_left = 8
			me_sb.corner_radius_bottom_right = 8
			me_sb.content_margin_left = 18
			me_sb.content_margin_right = 18
			me_sb.content_margin_top = 10
			me_sb.content_margin_bottom = 10
			me_sb.shadow_color = Color(1.0, 0.82, 0.20, 0.45) if is_first else Color(0.24, 0.88, 1.0, 0.45)
			me_sb.shadow_size = 6
			row_panel.add_theme_stylebox_override("panel", me_sb)
		else:
			row_panel.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox(accent_style, 20, 12))
		_live_kda_table.add_child(row_panel)

		var row_hb := HBoxContainer.new()
		row_hb.add_theme_constant_override("separation", 6)
		row_panel.add_child(row_hb)

		var rank_col: Color = Color(1.0, 0.86, 0.28) if idx_in_list == 0 else (Color(0.84, 0.88, 0.96) if idx_in_list == 1 else (Color(0.88, 0.62, 0.38) if idx_in_list == 2 else Color(0.68, 0.74, 0.86)))
		var rank_txt: String = ("🏆 #1" if idx_in_list == 0 else "#%d" % [idx_in_list + 1])
		var disp_name: String = ("▶ %s (YOU)" % p_name) if is_local else p_name
		var name_col: Color = Color(1.0, 0.94, 0.42) if (is_local and is_first) else (Color(0.42, 0.98, 1.0) if is_local else Color(0.94, 0.96, 1.0))
		var cells: Array = [
			[rank_txt, 62, rank_col, HORIZONTAL_ALIGNMENT_CENTER],
			[disp_name, 0, name_col, HORIZONTAL_ALIGNMENT_LEFT],
			[ping_text, 66, ping_color, HORIZONTAL_ALIGNMENT_CENTER],
			[str(int(r.get("kills", 0))), 68, Color(0.48, 0.98, 0.58), HORIZONTAL_ALIGNMENT_CENTER],
			[str(int(r.get("assists", 0))), 74, Color(0.46, 0.88, 1.0), HORIZONTAL_ALIGNMENT_CENTER],
			[str(int(r.get("deaths", 0))), 70, Color(1.0, 0.50, 0.48), HORIZONTAL_ALIGNMENT_CENTER],
			[str(int(r.get("combos", 0))), 78, Color(1.0, 0.86, 0.38), HORIZONTAL_ALIGNMENT_CENTER]
		]
		for cell in cells:
			var c_lbl := Label.new()
			c_lbl.text = str(cell[0])
			if int(cell[1]) > 0:
				c_lbl.custom_minimum_size = Vector2(float(cell[1]), 0)
			else:
				c_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				c_lbl.clip_text = true
			c_lbl.horizontal_alignment = cell[3]
			c_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			c_lbl.add_theme_font_size_override("font_size", 18 if is_local else 16)
			c_lbl.add_theme_color_override("font_color", cell[2])
			c_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			c_lbl.add_theme_constant_override("outline_size", 3)
			row_hb.add_child(c_lbl)

	if NetworkManager.is_team_mode():
		var local_pid: int = local_player.peer_id if (local_player != null and is_instance_valid(local_player)) else NetworkManager.get_local_peer_id()
		var max_t: int = maxi(2, NetworkManager.team_count)
		var my_t: int = clampi(int(NetworkManager.players.get(local_pid, {}).get("team", NetworkManager.local_team)), 0, max_t - 1)
		var totals: Array[int] = NetworkManager.get_team_kill_totals()
		var active_ts: Array[int] = NetworkManager.get_active_team_ids()
		var team_order: Array[int] = []
		if active_ts.has(my_t):
			team_order.append(my_t)
		for ti in active_ts:
			if ti != my_t:
				team_order.append(ti)
		for tid in team_order:
			var t_col: Color = NetworkManager.get_team_color(tid)
			var is_our_t: bool = (tid == my_t)
			var t_name: String = (NetworkManager.TEAM_NAMES[tid] if tid < NetworkManager.TEAM_NAMES.size() else ("Team %d" % (tid + 1))).to_upper()
			var t_kills: int = totals[tid] if tid < totals.size() else 0

			var hdr_panel := PanelContainer.new()
			var hsb := StyleBoxFlat.new()
			hsb.bg_color = Color(t_col.r * 0.24, t_col.g * 0.26, t_col.b * 0.34, 0.96)
			hsb.border_width_left = 4
			hsb.border_width_right = 2
			hsb.border_width_top = 2
			hsb.border_width_bottom = 2
			hsb.border_color = t_col
			hsb.corner_radius_top_left = 6
			hsb.corner_radius_top_right = 6
			hsb.corner_radius_bottom_left = 6
			hsb.corner_radius_bottom_right = 6
			hsb.content_margin_left = 14
			hsb.content_margin_right = 14
			hsb.content_margin_top = 6
			hsb.content_margin_bottom = 6
			hdr_panel.add_theme_stylebox_override("panel", hsb)
			_live_kda_table.add_child(hdr_panel)

			var h_row := HBoxContainer.new()
			hdr_panel.add_child(h_row)
			var hl := Label.new()
			hl.text = "%s (%s)" % ["YOUR TEAM" if is_our_t else "ENEMY TEAM", t_name]
			hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			hl.add_theme_font_size_override("font_size", 16)
			hl.add_theme_color_override("font_color", t_col.lightened(0.25))
			hl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			hl.add_theme_constant_override("outline_size", 3)
			h_row.add_child(hl)

			var hr := Label.new()
			hr.text = "TOTAL KILLS: %d / %d" % [t_kills, NetworkManager.TEAM_KILL_TARGET]
			hr.add_theme_font_override("font", UIStyle.FONT_MAIN)
			hr.add_theme_font_size_override("font_size", 16)
			hr.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
			hr.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			hr.add_theme_constant_override("outline_size", 3)
			h_row.add_child(hr)

			var idx_in_team: int = 0
			for r in rankings:
				if r is Dictionary and clampi(int((r as Dictionary).get("team", 0)), 0, max_t - 1) == tid:
					add_player_row.call(r as Dictionary, idx_in_team, "blue" if is_our_t else "red")
					idx_in_team += 1
	else:
		for i in range(rankings.size()):
			var r: Dictionary = rankings[i] as Dictionary
			add_player_row.call(r, i, "gold" if i == 0 else "blue")


func _build_cull_debug_overlay() -> void:
	_cull_debug_overlay = Control.new()
	_cull_debug_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cull_debug_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cull_debug_overlay.z_index = 95
	_cull_debug_overlay.visible = NetworkManager.debug_cull_visual
	_cull_debug_overlay.draw.connect(func():
		var sz: Vector2 = _cull_debug_overlay.size
		var r := Rect2(sz * 0.24, sz * 0.52)
		_cull_debug_overlay.draw_rect(Rect2(0.0, 0.0, sz.x, r.position.y), Color(1.0, 0.15, 0.15, 0.12), true)
		_cull_debug_overlay.draw_rect(Rect2(0.0, r.end.y, sz.x, sz.y - r.end.y), Color(1.0, 0.15, 0.15, 0.12), true)
		_cull_debug_overlay.draw_rect(Rect2(0.0, r.position.y, r.position.x, r.size.y), Color(1.0, 0.15, 0.15, 0.12), true)
		_cull_debug_overlay.draw_rect(Rect2(r.end.x, r.position.y, sz.x - r.end.x, r.size.y), Color(1.0, 0.15, 0.15, 0.12), true)
		_cull_debug_overlay.draw_rect(r, Color(1.0, 0.22, 0.22, 0.95), false, 3.0)
	)
	add_child(_cull_debug_overlay)

	_cull_debug_label = Label.new()
	_cull_debug_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_cull_debug_label.offset_top = 84.0
	_cull_debug_label.offset_bottom = 136.0
	_cull_debug_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cull_debug_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cull_debug_label.z_index = 96
	_cull_debug_label.visible = false
	_cull_debug_label.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_cull_debug_label.add_theme_font_size_override("font_size", 15)
	_cull_debug_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.36))
	_cull_debug_label.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	_cull_debug_label.add_theme_constant_override("outline_size", 4)
	_cull_debug_label.text = "PERF"
	add_child(_cull_debug_label)

	var perf_bar := HBoxContainer.new()
	perf_bar.anchor_left = 1.0
	perf_bar.anchor_right = 1.0
	perf_bar.anchor_top = 0.0
	perf_bar.anchor_bottom = 0.0
	perf_bar.offset_left = -310.0
	perf_bar.offset_right = -10.0
	perf_bar.offset_top = 8.0
	perf_bar.offset_bottom = 36.0
	perf_bar.alignment = BoxContainer.ALIGNMENT_END
	perf_bar.add_theme_constant_override("separation", 6)
	perf_bar.z_index = 97
	add_child(perf_bar)
	_perf_bar = perf_bar

	_perf_box_btn = Button.new()
	_perf_box_btn.text = "BOX: OFF"
	_perf_box_btn.custom_minimum_size = Vector2(78, 28)
	_perf_box_btn.focus_mode = Control.FOCUS_NONE
	_perf_box_btn.add_theme_font_size_override("font_size", 11)
	_perf_box_btn.visible = false
	_perf_box_btn.pressed.connect(func():
		NetworkManager.debug_cull_visual = not NetworkManager.debug_cull_visual
		_sync_perf_debug_buttons()
	)
	perf_bar.add_child(_perf_box_btn)

	_perf_cull_btn = Button.new()
	_perf_cull_btn.text = "CULL: ON"
	_perf_cull_btn.custom_minimum_size = Vector2(82, 28)
	_perf_cull_btn.focus_mode = Control.FOCUS_NONE
	_perf_cull_btn.add_theme_font_size_override("font_size", 11)
	_perf_cull_btn.visible = false
	_perf_cull_btn.pressed.connect(func():
		NetworkManager.culling_enabled = not NetworkManager.culling_enabled
		_sync_perf_debug_buttons()
	)
	perf_bar.add_child(_perf_cull_btn)

	_perf_toggle_btn = Button.new()
	_perf_toggle_btn.text = "PERF"
	_perf_toggle_btn.custom_minimum_size = Vector2(62, 28)
	_perf_toggle_btn.focus_mode = Control.FOCUS_NONE
	_perf_toggle_btn.add_theme_font_size_override("font_size", 11)
	_perf_toggle_btn.pressed.connect(func():
		_perf_stats_visible = not _perf_stats_visible
		if not _perf_stats_visible:
			NetworkManager.debug_cull_visual = false
		_sync_perf_debug_buttons()
	)
	perf_bar.add_child(_perf_toggle_btn)
	_sync_perf_debug_buttons()


func _sync_perf_debug_buttons() -> void:
	var show_sub: bool = _perf_stats_visible
	if is_instance_valid(_perf_toggle_btn):
		_perf_toggle_btn.text = "PERF ✕" if _perf_stats_visible else "PERF"
		UIStyle.style_layer_button(_perf_toggle_btn, "gold" if _perf_stats_visible else "blue", "", 6, 2)
	if is_instance_valid(_perf_cull_btn):
		_perf_cull_btn.visible = show_sub
		_perf_cull_btn.text = "CULL: ON" if NetworkManager.culling_enabled else "CULL: OFF"
		UIStyle.style_layer_button(_perf_cull_btn, "green" if NetworkManager.culling_enabled else "red", "", 6, 2)
	if is_instance_valid(_perf_box_btn):
		_perf_box_btn.visible = show_sub and NetworkManager.culling_enabled
		_perf_box_btn.text = "BOX: ON" if NetworkManager.debug_cull_visual else "BOX: OFF"
		UIStyle.style_layer_button(_perf_box_btn, "red" if NetworkManager.debug_cull_visual else "blue", "", 6, 2)
	if is_instance_valid(_cull_debug_overlay):
		_cull_debug_overlay.visible = NetworkManager.debug_cull_visual and NetworkManager.culling_enabled
		_cull_debug_overlay.queue_redraw()
	if is_instance_valid(_cull_debug_label):
		_cull_debug_label.visible = _perf_stats_visible or NetworkManager.debug_cull_visual
	if is_inside_tree():
		call_deferred("_update_stick_and_button_positions")


func _build_match_end_overlay() -> void:
	_match_end_overlay = ColorRect.new()
	_match_end_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_match_end_overlay.color = Color(0.02, 0.03, 0.06, 0.88)
	_match_end_overlay.z_index = 200
	_match_end_overlay.visible = false
	add_child(_match_end_overlay)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_match_end_overlay.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 0)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 22, 18))
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	card.add_child(vb)

	_match_end_title = Label.new()
	_match_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_match_end_title.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_match_end_title.add_theme_font_size_override("font_size", 30)
	_match_end_title.add_theme_color_override("font_color", Color(1.0, 0.86, 0.26))
	_match_end_title.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	_match_end_title.add_theme_constant_override("outline_size", 4)
	vb.add_child(_match_end_title)

	var hdr_panel := PanelContainer.new()
	hdr_panel.custom_minimum_size = Vector2(0, 48)
	hdr_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("topbar", 32, 12))
	vb.add_child(hdr_panel)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 6)
	hdr_panel.add_child(hdr_row)
	var col_specs: Array = [
		["RANK", 62, Color(1.0, 0.86, 0.34), HORIZONTAL_ALIGNMENT_CENTER],
		["PLAYER", 0, Color(0.92, 0.94, 0.98), HORIZONTAL_ALIGNMENT_LEFT],
		["ROLE", 96, Color(0.45, 0.96, 0.62), HORIZONTAL_ALIGNMENT_CENTER],
		["SCORE", 110, Color(1.0, 0.86, 0.34), HORIZONTAL_ALIGNMENT_CENTER]
	] if NetworkManager.is_chase_mode() else [
		["RANK", 62, Color(1.0, 0.86, 0.34), HORIZONTAL_ALIGNMENT_CENTER],
		["PLAYER", 0, Color(0.92, 0.94, 0.98), HORIZONTAL_ALIGNMENT_LEFT],
		["KILLS", 68, Color(0.45, 0.96, 0.56), HORIZONTAL_ALIGNMENT_CENTER],
		["ASSISTS", 74, Color(0.42, 0.86, 1.0), HORIZONTAL_ALIGNMENT_CENTER],
		["DEATHS", 70, Color(1.0, 0.48, 0.46), HORIZONTAL_ALIGNMENT_CENTER],
		["COMBOS", 78, Color(1.0, 0.84, 0.35), HORIZONTAL_ALIGNMENT_CENTER]
	]
	for spec in col_specs:
		var h_lbl := Label.new()
		h_lbl.text = str(spec[0])
		if int(spec[1]) > 0:
			h_lbl.custom_minimum_size = Vector2(float(spec[1]), 0)
		else:
			h_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h_lbl.horizontal_alignment = spec[3]
		h_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		h_lbl.add_theme_font_size_override("font_size", 14)
		h_lbl.add_theme_color_override("font_color", spec[2])
		h_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		h_lbl.add_theme_constant_override("outline_size", 3)
		hdr_row.add_child(h_lbl)

	var rows_scroll := ScrollContainer.new()
	rows_scroll.custom_minimum_size = Vector2(600, 240)
	rows_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rows_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vb.add_child(rows_scroll)

	_match_end_table = VBoxContainer.new()
	_match_end_table.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_match_end_table.add_theme_constant_override("separation", 6)
	rows_scroll.add_child(_match_end_table)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vb.add_child(btn_row)

	_match_end_again_btn = Button.new()
	_match_end_again_btn.text = "PLAY AGAIN"
	_match_end_again_btn.custom_minimum_size = Vector2(0, 50)
	_match_end_again_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_match_end_again_btn.add_theme_font_size_override("font_size", 18)
	UIStyle.style_layer_button(_match_end_again_btn, "green", "", 10, 6)
	_match_end_again_btn.pressed.connect(func():
		if NetworkManager.is_chase_mode():
			NetworkManager.chase_use_rematch_roster = true
		if NetworkManager.is_network_active():
			if NetworkManager.is_host_active() or NetworkManager.is_local_leader():
				NetworkManager.request_start_match()
		else:
			NetworkManager.go_to_arena()
	)
	btn_row.add_child(_match_end_again_btn)

	_match_end_lobby_btn = Button.new()
	_match_end_lobby_btn.text = "LOBBY"
	_match_end_lobby_btn.custom_minimum_size = Vector2(0, 50)
	_match_end_lobby_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_match_end_lobby_btn.add_theme_font_size_override("font_size", 18)
	UIStyle.style_layer_button(_match_end_lobby_btn, "green", "", 10, 6)
	_match_end_lobby_btn.pressed.connect(func():
		if NetworkManager.is_network_active() and not NetworkManager.is_local_leader():
			NetworkManager.set_local_ready(true)
		NetworkManager.go_to_lobby()
	)
	btn_row.add_child(_match_end_lobby_btn)

	var menu_btn := Button.new()
	menu_btn.text = "MAIN MENU"
	menu_btn.custom_minimum_size = Vector2(0, 50)
	menu_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	menu_btn.add_theme_font_size_override("font_size", 18)
	UIStyle.style_layer_button(menu_btn, "blue", "", 10, 6)
	menu_btn.pressed.connect(func():
		NetworkManager.disconnect_network()
		NetworkManager.go_to_main_menu()
	)
	btn_row.add_child(menu_btn)


func _on_match_timer_updated(t_left: float) -> void:
	var show_t: bool = (not NetworkManager.is_test_mode()) or NetworkManager.test_timer_enabled
	if is_instance_valid(_timer_sep):
		_timer_sep.visible = show_t
	if is_instance_valid(_match_timer_pill):
		_match_timer_pill.visible = show_t
	if not is_instance_valid(_match_timer_label):
		return
	var secs: int = maxi(0, int(ceil(t_left)))
	var mm: int = secs / 60
	var ss: int = secs % 60
	_match_timer_label.text = "%02d:%02d" % [mm, ss]
	if secs <= 10:
		_match_timer_label.modulate = Color(1.0, 0.32, 0.28)
	elif secs <= 30:
		_match_timer_label.modulate = Color(1.0, 0.78, 0.24)
	else:
		_match_timer_label.modulate = Color(0.95, 0.96, 1.0)


func _on_achievement_unlocked(_ach_id: String, title: String) -> void:
	var toast := PanelContainer.new()
	toast.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast.offset_left = -210.0
	toast.offset_right = 210.0
	toast.offset_top = 128.0
	toast.offset_bottom = 186.0
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("gold", Color.WHITE, 20, 14))
	var lbl := Label.new()
	lbl.text = "★ ACHIEVEMENT UNLOCKED: %s" % title
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	lbl.add_theme_font_size_override("font_size", 15)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.34))
	lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	lbl.add_theme_constant_override("outline_size", 3)
	toast.add_child(lbl)
	add_child(toast)
	var tw := toast.create_tween()
	tw.tween_interval(2.4)
	tw.tween_property(toast, "modulate:a", 0.0, 0.6)
	tw.tween_callback(toast.queue_free)


func _on_combo_achieved(killer_id: int, killer_name: String, combo_count: int) -> void:
	var local_pid: int = local_player.peer_id if (local_player != null and is_instance_valid(local_player)) else NetworkManager.get_local_peer_id()
	if killer_id != local_pid or not is_instance_valid(_combo_banner_label):
		return
	_combo_banner_label.text = "%dx COMBO! (%s)" % [combo_count, killer_name]
	_combo_banner_label.visible = true
	_combo_banner_label.modulate.a = 1.0
	_combo_banner_label.scale = Vector2(1.2, 1.2)
	var tw := create_tween()
	tw.tween_property(_combo_banner_label, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.5)
	tw.tween_property(_combo_banner_label, "modulate:a", 0.0, 0.4)
	tw.finished.connect(func():
		if is_instance_valid(_combo_banner_label):
			_combo_banner_label.visible = false
	)


func _on_match_ended(winner_text: String, rankings: Array) -> void:
	_set_live_kda_visible(false)
	_hide_all_gameplay_controls()
	if not is_instance_valid(_match_end_overlay) or not is_instance_valid(_match_end_table):
		return
	var is_net_client: bool = NetworkManager.is_network_active() and not NetworkManager.is_local_leader()
	if is_instance_valid(_match_end_again_btn):
		_match_end_again_btn.visible = not is_net_client
	if is_instance_valid(_match_end_lobby_btn):
		_match_end_lobby_btn.visible = NetworkManager.is_network_active()
	_match_end_title.text = winner_text
	for ch in _match_end_table.get_children():
		ch.queue_free()

	var local_name: String = str(local_player.get("player_name")) if (local_player != null and is_instance_valid(local_player)) else NetworkManager.local_player_name
	var my_pid: int = multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1
	var local_won: bool = false
	if NetworkManager.is_chase_mode() and NetworkManager.chase_elimination:
		if NetworkManager.chase_chaser_won:
			local_won = (my_pid == NetworkManager.chase_winner_chaser_id)
		else:
			local_won = (my_pid != NetworkManager.chase_chaser_id) and (not (my_pid in NetworkManager.chase_caught_order))
	elif NetworkManager.is_team_mode():
		var my_team: int = int(local_player.get("team_id")) if (local_player != null and is_instance_valid(local_player)) else NetworkManager.local_team
		var my_tname: String = NetworkManager.TEAM_NAMES[my_team] if (my_team >= 0 and my_team < NetworkManager.TEAM_NAMES.size()) else ("Team %d" % (my_team + 1))
		local_won = winner_text.to_upper().contains(my_tname.to_upper())
	elif not rankings.is_empty():
		var top_r: Dictionary = rankings[0] as Dictionary
		local_won = (int(top_r.get("peer_id", -999)) == my_pid) or (str(top_r.get("name", "")) == local_name)
	_play_match_end_sfx(local_won)
	var can_pick_next: bool = false
	if NetworkManager.is_chase_mode() and NetworkManager.chase_elimination and not rankings.is_empty():
		if NetworkManager.is_network_active():
			can_pick_next = NetworkManager.is_host_active()
		else:
			var winner_pid: int = NetworkManager.chase_winner_chaser_id if NetworkManager.chase_chaser_won else int((rankings[0] as Dictionary).get("peer_id", -1))
			can_pick_next = (my_pid == winner_pid)
	var pick_btns: Array[Button] = []
	var refresh_picks := func(sel_id: int):
		NetworkManager.set_next_chase_chaser(sel_id)
		for pb in pick_btns:
			var bpid: int = int(pb.get_meta("pick_pid"))
			var is_sel: bool = (bpid == sel_id)
			if bpid == 0:
				pb.text = "✓ RANDOM" if is_sel else "🎲 RANDOM"
				UIStyle.style_layer_button(pb, "gold" if is_sel else "blue", "", 10, 4)
			else:
				pb.text = "★ CHASER" if is_sel else "MAKE CHASER"
				UIStyle.style_layer_button(pb, "gold" if is_sel else "red", "", 10, 4)

	for i in range(rankings.size()):
		var r: Dictionary = rankings[i] as Dictionary
		var r_pid: int = int(r.get("peer_id", -1))
		var p_name: String = str(r.get("name", "Player"))
		var is_local: bool = (p_name == local_name)
		var is_first: bool = (i == 0)

		var row_panel := PanelContainer.new()
		row_panel.custom_minimum_size = Vector2(0, 56 if is_local else 50)
		if is_local:
			var me_sb := StyleBoxFlat.new()
			me_sb.bg_color = Color(0.28, 0.22, 0.06, 0.98) if is_first else Color(0.08, 0.28, 0.42, 0.98)
			me_sb.border_width_left = 4
			me_sb.border_width_right = 4
			me_sb.border_width_top = 3
			me_sb.border_width_bottom = 3
			me_sb.border_color = Color(1.0, 0.86, 0.24, 1.0) if is_first else Color(0.30, 0.94, 1.0, 1.0)
			me_sb.corner_radius_top_left = 8
			me_sb.corner_radius_top_right = 8
			me_sb.corner_radius_bottom_left = 8
			me_sb.corner_radius_bottom_right = 8
			me_sb.content_margin_left = 18
			me_sb.content_margin_right = 18
			me_sb.content_margin_top = 10
			me_sb.content_margin_bottom = 10
			me_sb.shadow_color = Color(1.0, 0.82, 0.20, 0.45) if is_first else Color(0.24, 0.88, 1.0, 0.45)
			me_sb.shadow_size = 6
			row_panel.add_theme_stylebox_override("panel", me_sb)
		else:
			row_panel.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox("gold" if is_first else "blue", 20, 12))
		_match_end_table.add_child(row_panel)

		var row_hb := HBoxContainer.new()
		row_hb.add_theme_constant_override("separation", 6)
		row_panel.add_child(row_hb)

		var rank_col: Color = Color(1.0, 0.86, 0.28) if i == 0 else (Color(0.84, 0.88, 0.96) if i == 1 else (Color(0.88, 0.62, 0.38) if i == 2 else Color(0.68, 0.74, 0.86)))
		var rank_txt: String = ("🏆 #1" if i == 0 else "#%d" % [i + 1])
		var disp_name: String = ("▶ %s (YOU)" % p_name) if is_local else p_name
		var name_col: Color = Color(1.0, 0.94, 0.42) if (is_local and is_first) else (Color(0.42, 0.98, 1.0) if is_local else Color(0.94, 0.96, 1.0))
		var cells: Array = []
		if NetworkManager.is_chase_mode():
			var role_tag: String = "CHASER" if bool(r.get("is_chaser", false)) else "RUNNER"
			var role_c: Color = Color(1.0, 0.38, 0.28) if bool(r.get("is_chaser", false)) else Color(0.42, 0.96, 0.62)
			cells = [
				[rank_txt, 62, rank_col, HORIZONTAL_ALIGNMENT_CENTER],
				[disp_name, 0, name_col, HORIZONTAL_ALIGNMENT_LEFT],
				[role_tag, 96, role_c, HORIZONTAL_ALIGNMENT_CENTER],
				["%d PTS" % int(r.get("score", 0)), 110, Color(1.0, 0.86, 0.34), HORIZONTAL_ALIGNMENT_CENTER]
			]
		else:
			cells = [
				[rank_txt, 62, rank_col, HORIZONTAL_ALIGNMENT_CENTER],
				[disp_name, 0, name_col, HORIZONTAL_ALIGNMENT_LEFT],
				[str(int(r.get("kills", 0))), 68, Color(0.48, 0.98, 0.58), HORIZONTAL_ALIGNMENT_CENTER],
				[str(int(r.get("assists", 0))), 74, Color(0.46, 0.88, 1.0), HORIZONTAL_ALIGNMENT_CENTER],
				[str(int(r.get("deaths", 0))), 70, Color(1.0, 0.50, 0.48), HORIZONTAL_ALIGNMENT_CENTER],
				[str(int(r.get("combos", 0))), 78, Color(1.0, 0.86, 0.38), HORIZONTAL_ALIGNMENT_CENTER]
			]
		for cell in cells:
			var c_lbl := Label.new()
			c_lbl.text = str(cell[0])
			if int(cell[1]) > 0:
				c_lbl.custom_minimum_size = Vector2(float(cell[1]), 0)
			else:
				c_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				c_lbl.clip_text = true
			c_lbl.horizontal_alignment = cell[3]
			c_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			c_lbl.add_theme_font_size_override("font_size", 18 if is_local else 16)
			c_lbl.add_theme_color_override("font_color", cell[2])
			c_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			c_lbl.add_theme_constant_override("outline_size", 3)
			row_hb.add_child(c_lbl)

		if can_pick_next:
			var act_pid: int = 0 if is_local else r_pid
			var pb := Button.new()
			pb.custom_minimum_size = Vector2(124, 34)
			pb.focus_mode = Control.FOCUS_NONE
			pb.set_meta("pick_pid", act_pid)
			pb.add_theme_font_size_override("font_size", 12)
			row_hb.add_child(pb)
			pick_btns.append(pb)
			pb.pressed.connect(func():
				SettingsManager.play_ui_click()
				refresh_picks.call(act_pid)
			)

	if can_pick_next:
		refresh_picks.call(0)

	_match_end_overlay.visible = true


func _play_match_end_sfx(player_won: bool) -> void:
	var sfx := AudioStreamPlayer.new()
	sfx.bus = "SFX"
	if player_won:
		sfx.stream = load("res://assets/audio/Unlocked.ogg")
		sfx.volume_db = 0.0
		sfx.pitch_scale = 1.0
	else:
		# Descending defeat sting (G3 -> E3 -> C3)
		var rate: int = 22050
		var dur: float = 0.72
		var samples: int = int(float(rate) * dur)
		var buf := PackedByteArray()
		buf.resize(samples * 2)
		var notes: Array[float] = [196.0, 164.8, 130.8]
		var phase: float = 0.0
		for i in range(samples):
			var t: float = float(i) / float(rate)
			var ni: int = clampi(int(t / 0.24), 0, notes.size() - 1)
			var local_t: float = fmod(t, 0.24)
			var freq: float = notes[ni] * (1.0 - 0.04 * (local_t / 0.24))
			phase += TAU * freq / float(rate)
			var env: float = clampf(local_t / 0.015, 0.0, 1.0) * pow(maxf(0.0, 1.0 - local_t / 0.24), 1.35)
			if ni == 2:
				env = clampf(local_t / 0.015, 0.0, 1.0) * pow(maxf(0.0, 1.0 - local_t / 0.28), 1.1)
			var wave: float = (sin(phase) * 0.65 + sin(phase * 2.0) * 0.22 + sin(phase * 0.5) * 0.18) * env * 0.55
			var s16: int = clampi(int(round(wave * 32767.0)), -32768, 32767)
			buf[i * 2] = s16 & 0xFF
			buf[i * 2 + 1] = (s16 >> 8) & 0xFF
		var wav := AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate = rate
		wav.stereo = false
		wav.data = buf
		sfx.stream = wav
		sfx.volume_db = -1.0
	add_child(sfx)
	sfx.play()
	sfx.finished.connect(sfx.queue_free)


func _build_hud_layout_overlay() -> void:
	_layout_overlay = ColorRect.new()
	_layout_overlay.z_index = 60
	_layout_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layout_overlay.color = Color(0.02, 0.04, 0.07, 0.72)
	_layout_overlay.visible = false
	add_child(_layout_overlay)

	var top_bar := PanelContainer.new()
	top_bar.anchor_left = 0.5
	top_bar.anchor_right = 0.5
	top_bar.offset_left = -430
	top_bar.offset_right = 430
	top_bar.offset_top = 12
	top_bar.offset_bottom = 68
	top_bar.add_theme_stylebox_override("panel", _make_panel_style(Color(0.06, 0.09, 0.14, 0.96), Color(1.0, 0.78, 0.24)))
	_layout_overlay.add_child(top_bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	top_bar.add_child(row)

	_layout_sel_lbl = Label.new()
	_layout_sel_lbl.text = "MOVE STICK • 100%"
	_layout_sel_lbl.add_theme_font_size_override("font_size", 14)
	_layout_sel_lbl.modulate = Color(1.0, 0.90, 0.45)
	_layout_sel_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_layout_sel_lbl)

	var minus_btn := Button.new()
	minus_btn.text = "-"
	minus_btn.custom_minimum_size = Vector2(36, 36)
	minus_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(minus_btn, Color(0.14, 0.20, 0.30), Color(0.50, 0.78, 1.0), 18)
	minus_btn.pressed.connect(func():
		_set_selected_layout_scale(SettingsManager.get_touch_element_scale(_selected_layout_key) - 0.10)
	)
	row.add_child(minus_btn)

	_layout_size_slider = HSlider.new()
	_layout_size_slider.min_value = 0.50
	_layout_size_slider.max_value = 2.00
	_layout_size_slider.step = 0.05
	_layout_size_slider.value = 1.0
	_layout_size_slider.custom_minimum_size = Vector2(160, 34)
	_layout_size_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_layout_size_slider.focus_mode = Control.FOCUS_NONE
	UIStyle.style_tactical_slider(_layout_size_slider)
	_layout_size_slider.value_changed.connect(func(v: float):
		if _layout_overlay.visible:
			_set_selected_layout_scale(v)
	)
	row.add_child(_layout_size_slider)

	var plus_btn := Button.new()
	plus_btn.text = "+"
	plus_btn.custom_minimum_size = Vector2(36, 36)
	plus_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(plus_btn, Color(0.14, 0.20, 0.30), Color(0.50, 0.78, 1.0), 18)
	plus_btn.pressed.connect(func():
		_set_selected_layout_scale(SettingsManager.get_touch_element_scale(_selected_layout_key) + 0.10)
	)
	row.add_child(plus_btn)

	var reset_btn := Button.new()
	reset_btn.text = "RESET"
	reset_btn.custom_minimum_size = Vector2(94, 38)
	reset_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(reset_btn, Color(0.24, 0.14, 0.14), Color(0.95, 0.42, 0.35), 14)
	reset_btn.pressed.connect(func():
		SettingsManager.reset_touch_layout()
		_position_hud_layout_handles()
		_sync_layout_resize_ui()
	)
	row.add_child(reset_btn)

	var done_btn := Button.new()
	done_btn.text = "DONE"
	done_btn.custom_minimum_size = Vector2(102, 38)
	done_btn.focus_mode = Control.FOCUS_NONE
	_style_action_button(done_btn, Color(0.09, 0.32, 0.16), Color(0.28, 0.92, 0.45), 14)
	done_btn.pressed.connect(func():
		_dragging_key = ""
		_layout_overlay.visible = false
		_sync_offline_pause_state()
	)
	row.add_child(done_btn)

	var handle_specs: Array[Dictionary] = [
		{"key": "left_stick", "label": "DRAG\nMOVE STICK", "size": Vector2(188, 188), "col": Color(0.25, 0.68, 1.0)},
		{"key": "right_stick", "label": "DRAG\nAIM & FIRE", "size": Vector2(188, 188), "col": Color(1.0, 0.48, 0.22)},
		{"key": "btn_reload", "label": "RLD", "size": Vector2(70, 70), "col": Color(0.68, 0.80, 0.98)},
		{"key": "btn_switch", "label": "SWAP", "size": Vector2(70, 70), "col": Color(0.95, 0.78, 0.35)},
		{"key": "btn_bomb", "label": "BOMB", "size": Vector2(78, 78), "col": Color(1.0, 0.56, 0.16)},
		{"key": "btn_knife", "label": "KNIFE", "size": Vector2(72, 72), "col": Color(0.96, 0.36, 0.38)},
		{"key": "btn_zoom", "label": "ZOOM", "size": Vector2(76, 76), "col": Color(0.45, 0.82, 1.0)},
		{"key": "btn_pickup", "label": "PICK", "size": Vector2(78, 78), "col": Color(0.45, 1.0, 0.65)},
		{"key": "btn_interact", "label": "USE", "size": Vector2(78, 78), "col": Color(0.42, 0.85, 1.0)},
		{"key": "btn_shoe", "label": "THROW", "size": Vector2(80, 80), "col": Color(0.35, 0.95, 0.68)},
		{"key": "btn_throw_prop", "label": "PROP", "size": Vector2(88, 88), "col": Color(1.0, 0.78, 0.36)},
		{"key": "ability_0", "label": "AB1", "size": Vector2(74, 74), "col": Color(1.0, 0.84, 0.24)},
		{"key": "ability_1", "label": "AB2", "size": Vector2(74, 74), "col": Color(0.45, 0.95, 0.65)},
		{"key": "ability_2", "label": "AB3", "size": Vector2(74, 74), "col": Color(0.76, 0.50, 1.0)},
		{"key": "ability_3", "label": "ULT", "size": Vector2(74, 74), "col": Color(1.0, 0.28, 0.28)}
	]

	_layout_handles.clear()
	for spec in handle_specs:
		var key: String = str(spec["key"])
		var col: Color = spec["col"] as Color
		var sz: Vector2 = spec["size"] as Vector2
		var btn := Button.new()
		btn.text = str(spec["label"])
		btn.focus_mode = Control.FOCUS_NONE
		_style_circle_btn(btn, col.darkened(0.58), col, int(sz.x), 13)
		btn.pivot_offset = sz * 0.5
		btn.modulate = Color(1.0, 1.0, 1.0, 0.86)
		btn.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.button_index == MOUSE_BUTTON_LEFT:
					if mb.pressed:
						_dragging_key = key
						_selected_layout_key = key
						_sync_layout_resize_ui()
						_position_hud_layout_handles()
						_drag_center_offset = (mb.position - btn.size * 0.5) * btn.scale
					else:
						_dragging_key = ""
			elif ev is InputEventScreenTouch:
				var st := ev as InputEventScreenTouch
				if st.pressed:
					_dragging_key = key
					_selected_layout_key = key
					_sync_layout_resize_ui()
					_position_hud_layout_handles()
					_drag_center_offset = (st.position - btn.size * 0.5) * btn.scale
				else:
					_dragging_key = ""
		)
		_layout_overlay.add_child(btn)
		_layout_handles[key] = btn


func _set_selected_layout_scale(new_sc: float) -> void:
	var key: String = _selected_layout_key if not _selected_layout_key.is_empty() else "left_stick"
	var clamped_sc: float = clampf(new_sc, 0.50, 2.00)
	var cur_norm: Vector2 = SettingsManager.touch_layout.get(key, Vector2(0.5, 0.5))
	var cur_rot: float = SettingsManager.get_touch_element_rot(key)
	SettingsManager.set_touch_element_transform(key, cur_norm, clamped_sc, cur_rot)
	_position_hud_layout_handles()
	_sync_layout_resize_ui()


func _sync_layout_resize_ui() -> void:
	var key: String = _selected_layout_key if not _selected_layout_key.is_empty() else "left_stick"
	var sc: float = SettingsManager.get_touch_element_scale(key)
	var nice_name: String = key.to_upper().replace("_", " ")
	if key == "left_stick":
		nice_name = "MOVE STICK"
	elif key == "right_stick":
		nice_name = "AIM STICK"
	if is_instance_valid(_layout_sel_lbl):
		_layout_sel_lbl.text = "%s • %d%%" % [nice_name, int(round(sc * 100.0))]
	if is_instance_valid(_layout_size_slider) and not is_equal_approx(_layout_size_slider.value, sc):
		_layout_size_slider.set_value_no_signal(sc)


func _open_hud_layout_editor() -> void:
	if not is_instance_valid(_layout_overlay):
		return
	if is_instance_valid(_drawer_panel):
		_drawer_panel.visible = false
	_dragging_key = ""
	if _selected_layout_key.is_empty():
		_selected_layout_key = "left_stick"
	_layout_overlay.visible = true
	_position_hud_layout_handles()
	_sync_layout_resize_ui()
	_sync_offline_pause_state()


func _position_hud_layout_handles() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	for key in _layout_handles.keys():
		var ctrl: Control = _layout_handles[key] as Control
		if is_instance_valid(ctrl):
			var sc: float = SettingsManager.get_touch_element_scale(key)
			ctrl.pivot_offset = ctrl.size * 0.5
			ctrl.scale = Vector2(sc, sc)
			ctrl.position = _clamp_control_pos(SettingsManager.get_touch_element_px(key, vp_size), ctrl.size, vp_size)
			ctrl.modulate = Color(1.0, 0.96, 0.55, 0.98) if key == _selected_layout_key else Color(1.0, 1.0, 1.0, 0.80)


func _move_hud_layout_handle(key: String, center_screen_pos: Vector2) -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var ctrl: Control = _layout_handles.get(key) as Control
	var sc: float = SettingsManager.get_touch_element_scale(key)
	var half_sz: Vector2 = (ctrl.size * 0.5 * sc) if is_instance_valid(ctrl) else Vector2(58.0, 24.0)
	var clamped_center := Vector2(
		clampf(center_screen_pos.x, half_sz.x + 10.0, maxf(half_sz.x + 10.0, vp_size.x - half_sz.x - 10.0)),
		clampf(center_screen_pos.y, half_sz.y + 10.0, maxf(half_sz.y + 10.0, vp_size.y - half_sz.y - 10.0))
	)
	var norm := Vector2(clamped_center.x / maxf(1.0, vp_size.x), clamped_center.y / maxf(1.0, vp_size.y))
	SettingsManager.set_touch_element_pos(key, norm)
	if is_instance_valid(ctrl):
		ctrl.position = _clamp_control_pos(SettingsManager.get_touch_element_px(key, vp_size), ctrl.size, vp_size)


func _on_gun_master_stage_changed(pid: int, stage_idx: int) -> void:
	var my_id: int = NetworkManager.get_local_peer_id()
	if pid == my_id:
		_sync_mode_hud_visibility()
		_refresh_gun_master_banner()
		if is_instance_valid(_gun_master_banner):
			var tw := create_tween()
			_gun_master_banner.scale = Vector2(1.16, 1.16)
			tw.tween_property(_gun_master_banner, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if NetworkManager.get_gun_master_weapon_for_stage(stage_idx) == NetworkManager.GUN_MASTER_KNIFE:
		var pname: String = "PLAYER"
		if NetworkManager.players.has(pid):
			pname = str((NetworkManager.players[pid] as Dictionary).get("name", pname))
		elif NetworkManager.bot_stats.has(pid):
			pname = str((NetworkManager.bot_stats[pid] as Dictionary).get("name", pname))
		else:
			for p in NetworkManager.get_players_cached():
				if is_instance_valid(p) and int(p.get("peer_id")) == pid:
					pname = str(p.get("player_name"))
					break
		var alert_lbl := Label.new()
		alert_lbl.text = "%s REACHED FINAL KNIFE!" % pname.to_upper()
		alert_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		alert_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
		alert_lbl.offset_top = 122.0
		alert_lbl.offset_bottom = 164.0
		alert_lbl.z_index = 180
		alert_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		alert_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		alert_lbl.add_theme_font_size_override("font_size", 26)
		alert_lbl.add_theme_color_override("font_color", Color(1.0, 0.32, 0.30))
		alert_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.98))
		alert_lbl.add_theme_constant_override("outline_size", 6)
		add_child(alert_lbl)
		var atw := create_tween()
		atw.tween_interval(2.4)
		atw.tween_property(alert_lbl, "modulate:a", 0.0, 0.55)
		atw.tween_callback(func():
			if is_instance_valid(alert_lbl):
				alert_lbl.queue_free()
		)
		var sfx := AudioStreamPlayer.new()
		sfx.bus = "SFX"
		sfx.stream = load("res://assets/audio/Unlocked.ogg")
		sfx.volume_db = -2.0
		sfx.pitch_scale = 1.12
		add_child(sfx)
		sfx.play()
		sfx.finished.connect(sfx.queue_free)


func _get_gun_master_stage_icon(stage_idx: int) -> Texture2D:
	var wid: int = NetworkManager.get_gun_master_weapon_for_stage(stage_idx)
	if wid == NetworkManager.GUN_MASTER_THROWABLES:
		return WeaponData.get_bomb_atlas_texture("frag")
	if wid == NetworkManager.GUN_MASTER_KNIFE:
		var at := AtlasTexture.new()
		at.atlas = WeaponData.TEX_AGENT_SHEET
		at.region = WeaponData.get_agent_weapon_region("warlord_knife")
		return at
	return WeaponData.get_weapon_atlas_texture(wid, ProfileManager.get_equipped_gun_skin_row(wid))


func _refresh_gun_master_banner() -> void:
	var is_gm: bool = NetworkManager.is_gun_master_mode()
	if not is_gm:
		if is_instance_valid(_gun_master_banner):
			_gun_master_banner.visible = false
		return
	if not is_instance_valid(_gun_master_banner):
		_gun_master_banner = PanelContainer.new()
		_gun_master_banner.z_index = 40
		_gun_master_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gun_master_banner.anchor_left = 0.5
		_gun_master_banner.anchor_right = 0.5
		_gun_master_banner.anchor_top = 0.0
		_gun_master_banner.anchor_bottom = 0.0
		_gun_master_banner.offset_left = -96.0
		_gun_master_banner.offset_right = 96.0
		_gun_master_banner.offset_top = 64.0
		_gun_master_banner.offset_bottom = 112.0
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.08, 0.14, 0.86)
		sb.border_width_left = 2
		sb.border_width_right = 2
		sb.border_width_top = 2
		sb.border_width_bottom = 2
		sb.border_color = Color(1.0, 0.76, 0.22, 0.92)
		sb.corner_radius_top_left = 10
		sb.corner_radius_top_right = 10
		sb.corner_radius_bottom_left = 10
		sb.corner_radius_bottom_right = 10
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 5
		sb.content_margin_bottom = 5
		_gun_master_banner.add_theme_stylebox_override("panel", sb)
		add_child(_gun_master_banner)

		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gun_master_banner.add_child(row)

		_gun_master_cur_icon = TextureRect.new()
		_gun_master_cur_icon.custom_minimum_size = Vector2(68, 34)
		_gun_master_cur_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_gun_master_cur_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_gun_master_cur_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(_gun_master_cur_icon)

		_gun_master_arrow_lbl = Label.new()
		_gun_master_arrow_lbl.text = "▶"
		_gun_master_arrow_lbl.add_theme_font_size_override("font_size", 14)
		_gun_master_arrow_lbl.modulate = Color(1.0, 0.82, 0.30, 0.95)
		_gun_master_arrow_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(_gun_master_arrow_lbl)

		_gun_master_next_icon = TextureRect.new()
		_gun_master_next_icon.custom_minimum_size = Vector2(52, 28)
		_gun_master_next_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_gun_master_next_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_gun_master_next_icon.modulate = Color(0.85, 0.90, 0.96, 0.62)
		_gun_master_next_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(_gun_master_next_icon)

	_gun_master_banner.visible = true
	var my_id: int = NetworkManager.get_local_peer_id()
	var st: int = NetworkManager.get_gun_master_stage(my_id)
	var total: int = NetworkManager.get_gun_master_ladder().size()
	if is_instance_valid(_gun_master_cur_icon):
		_gun_master_cur_icon.texture = _get_gun_master_stage_icon(st)
	var has_next: bool = (st + 1) < total
	if is_instance_valid(_gun_master_arrow_lbl):
		_gun_master_arrow_lbl.visible = has_next
	if is_instance_valid(_gun_master_next_icon):
		_gun_master_next_icon.visible = has_next
		if has_next:
			_gun_master_next_icon.texture = _get_gun_master_stage_icon(st + 1)


func _refresh_team_score_banner() -> void:
	if is_instance_valid(_team_score_banner):
		_team_score_banner.visible = false


class BombHudIcon extends Control:
	var bomb_type: String = "frag"

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, size.y * 0.52)
		var r := Rect2(c - Vector2(14.0, 14.0), Vector2(28.0, 28.0))
		draw_texture_rect_region(WeaponData.TEX_BOMBS_SHEET, r, WeaponData.get_bomb_region(bomb_type))
