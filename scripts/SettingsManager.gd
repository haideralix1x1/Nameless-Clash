extends Node

signal settings_changed
signal touch_layout_changed

const SETTINGS_PATH: String = "user://settings.cfg"

const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(960, 540),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080)
]

const FPS_VALUES: Array[int] = [60, 90, 120, 0]
const FPS_LABELS: Array[String] = ["60 FPS", "90 FPS", "120 FPS", "Unlimited"]

const REBINDABLE_ACTIONS: Array[Dictionary] = [
	{"action": "move_left", "label": "Move Left", "default": KEY_A},
	{"action": "move_right", "label": "Move Right", "default": KEY_D},
	{"action": "jump", "label": "Jump / Wall-Jump", "default": KEY_W},
	{"action": "crouch", "label": "Crouch", "default": KEY_S},
	{"action": "jetpack", "label": "Jetpack Thrust", "default": KEY_SPACE},
	{"action": "reload", "label": "Reload Weapon", "default": KEY_R},
	{"action": "switch_weapon", "label": "Switch Weapon", "default": KEY_Q},
	{"action": "open_lobby", "label": "Open LAN Lobby", "default": KEY_L}
]

# Controls & Input
const AIM_SENS_MIN: float = 0.05
const AIM_SENS_MAX: float = 1.00
var move_stick_sensitivity: float = 1.0
var aim_stick_sensitivity: float = 0.65
var invert_y_axis: bool = false
var auto_aim_assist: bool = true

const DEFAULT_UI_LAYOUT_BAKED_PATH := "res://assets/data/baked/default_ui_layout.res"
const DEFAULT_UI_LAYOUT_PATH := "res://assets/data/default_ui_layout.json"
const USER_DEFAULT_UI_LAYOUT_PATH := "user://default_ui_layout.json"

var touch_layout: Dictionary = {}
var touch_layout_transforms: Dictionary = {}
var touch_layout_version: int = 5

# Audio
var master_volume: float = 0.85
var sfx_volume: float = 0.85
var music_volume: float = 0.45
var music_enabled: bool = true
var sfx_enabled: bool = true
var master_muted: bool = false

# Graphics & Performance
var resolution_index: int = 3
var fullscreen: bool = true
var vsync_enabled: bool = true
var fps_limit_mode: int = 0
var main_menu_fps_lock: bool = false
var particle_intensity: float = 1.0
var screen_shake_intensity: float = 1.0
var show_callsigns: bool = true
var sight_laser: bool = true
var show_blood: bool = true
var damage_display: bool = false
var enhanced_visuals: bool = true
var show_diagnostics: bool = false

const ENEMY_HIGHLIGHT_OPTIONS: Array[Dictionary] = [
	{"id": "red", "label": "RED", "color": Color(1.0, 0.16, 0.22, 0.96)},
	{"id": "cyan", "label": "CYAN", "color": Color(0.16, 0.95, 1.0, 0.96)},
	{"id": "green", "label": "GREEN", "color": Color(0.24, 1.0, 0.42, 0.96)},
	{"id": "purple", "label": "PURPLE", "color": Color(0.80, 0.50, 1.0, 0.96)},
	{"id": "yellow", "label": "YELLOW", "color": Color(1.0, 0.90, 0.18, 0.96)},
	{"id": "off", "label": "OFF", "color": Color(0.0, 0.0, 0.0, 0.0)}
]
var enemy_highlight_color_id: String = "red"

# Match Game Rules / Mutators (synced with NetworkManager)
var unlimited_jetpack: bool = false
var gravity_scale: float = 1.0
var jet_speed_scale: float = 0.5
var random_guns_mode: bool = false
var economy_mode: bool = false
var gun_master_mode: bool = false
var only_pistols: bool = false
var allow_snipers: bool = true
var allow_shotguns: bool = true
var allow_explosives: bool = true

const BGM_MENU_PATH: String = "res://assets/audio/menu_music.ogg"
const BGM_ARENA_PATH: String = "res://assets/audio/Stage Music.ogg"
const UI_CLICK_SFX_PATH: String = "res://assets/audio/Click 1.ogg"
const UI_PURCHASE_SFX_PATH: String = "res://assets/audio/click 2.ogg"
const UI_UNLOCKED_SFX_PATH: String = "res://assets/audio/Unlocked.ogg"

var _bgm_player: AudioStreamPlayer
var _bgm_track_key: String = ""
var _bgm_tween: Tween = null
var _bgm_target_db: float = -6.0
var _ui_click_player: AudioStreamPlayer
var _ui_purchase_player: AudioStreamPlayer
var _ui_unlocked_player: AudioStreamPlayer
var _last_ui_click_msec: int = 0
var _last_ui_purchase_msec: int = 0
var _last_ui_unlocked_msec: int = 0
var _drag_scroll: ScrollContainer = null
var _drag_touch_idx: int = -2
var _drag_start_pos: Vector2 = Vector2.ZERO
var _drag_last_pos: Vector2 = Vector2.ZERO
var _drag_active: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_reset_default_touch_layout(false)
	_ensure_audio_buses()
	load_settings()
	_apply_audio_settings()
	_apply_graphics_settings()
	call_deferred("_enforce_fullscreen")
	_setup_bgm()
	_setup_ui_click_sfx()
	if get_tree() != null:
		get_tree().set_quit_on_go_back(false)
	if OS.has_feature("editor"):
		_setup_testing_fps_counter()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		_enforce_fullscreen()


func _exit_tree() -> void:
	if is_instance_valid(_bgm_tween):
		_bgm_tween.kill()
		_bgm_tween = null
	if is_instance_valid(_bgm_player) and _bgm_player.playing:
		_bgm_player.stop()
		_bgm_player.stream = null
	if is_instance_valid(_ui_click_player):
		_ui_click_player.stop()
		_ui_click_player.stream = null
	if is_instance_valid(_ui_purchase_player):
		_ui_purchase_player.stop()
		_ui_purchase_player.stream = null


static func get_builtin_default_ui_layout() -> Dictionary:
	return {
		"left_stick": {"x": 0.12, "y": 0.76, "scale": 1.0, "rot": 0.0},
		"right_stick": {"x": 0.88, "y": 0.76, "scale": 1.0, "rot": 0.0},
		"btn_reload": {"x": 0.75, "y": 0.85, "scale": 1.0, "rot": 0.0},
		"btn_switch": {"x": 0.76, "y": 0.66, "scale": 1.0, "rot": 0.0},
		"btn_bomb": {"x": 0.90, "y": 0.50, "scale": 1.0, "rot": 0.0},
		"btn_knife": {"x": 0.825, "y": 0.57, "scale": 1.0, "rot": 0.0},
		"btn_shoe": {"x": 0.042, "y": 0.189, "scale": 1.0, "rot": 0.0},
		"btn_zoom": {"x": 0.045, "y": 0.065, "scale": 1.0, "rot": 0.0},
		"btn_presets": {"x": 0.105, "y": 0.065, "scale": 1.0, "rot": 0.0},
		"btn_pickup": {"x": 0.88, "y": 0.558, "scale": 1.0, "rot": 0.0},
		"btn_interact": {"x": 0.68, "y": 0.85, "scale": 1.0, "rot": 0.0},
		"btn_throw_prop": {"x": 0.045, "y": 0.325, "scale": 1.0, "rot": 0.0},
		"ability_0": {"x": 0.36, "y": 0.86, "scale": 1.0, "rot": 0.0},
		"ability_1": {"x": 0.45, "y": 0.86, "scale": 1.0, "rot": 0.0},
		"ability_2": {"x": 0.54, "y": 0.86, "scale": 1.0, "rot": 0.0},
		"ability_3": {"x": 0.63, "y": 0.86, "scale": 1.0, "rot": 0.0},
		"top_bar_hud": {"x": 0.50, "y": 0.055, "scale": 1.0, "rot": 0.0},
	}


static func load_default_ui_layout_dict() -> Dictionary:
	var out: Dictionary = get_builtin_default_ui_layout()
	var baked_u: Dictionary = BakedData.load_dict(DEFAULT_UI_LAYOUT_BAKED_PATH)
	if not baked_u.is_empty():
		var elems: Variant = baked_u.get("elements", baked_u)
		if elems is Dictionary:
			for k in (elems as Dictionary):
				var v: Variant = (elems as Dictionary)[k]
				if v is Dictionary:
					var vd := v as Dictionary
					out[k] = {
						"x": clampf(float(vd.get("x", 0.5)), 0.02, 0.98),
						"y": clampf(float(vd.get("y", 0.5)), 0.02, 0.98),
						"scale": clampf(float(vd.get("scale", 1.0)), 0.35, 2.5),
						"rot": clampf(float(vd.get("rot", 0.0)), -180.0, 180.0),
					}
		return out
	var layout_paths: Array[String] = [DEFAULT_UI_LAYOUT_PATH]
	if OS.has_feature("editor"):
		layout_paths.append(USER_DEFAULT_UI_LAYOUT_PATH)
	for path in layout_paths:
		if FileAccess.file_exists(path):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if parsed is Dictionary:
				var d := parsed as Dictionary
				var elems: Variant = d.get("elements", d)
				if elems is Dictionary:
					for k in (elems as Dictionary):
						var v: Variant = (elems as Dictionary)[k]
						if v is Dictionary:
							var vd := v as Dictionary
							out[k] = {
								"x": clampf(float(vd.get("x", 0.5)), 0.02, 0.98),
								"y": clampf(float(vd.get("y", 0.5)), 0.02, 0.98),
								"scale": clampf(float(vd.get("scale", 1.0)), 0.35, 2.5),
								"rot": clampf(float(vd.get("rot", 0.0)), -180.0, 180.0),
							}
	return out


func _reset_default_touch_layout(emit_save: bool = true) -> void:
	var def_map: Dictionary = load_default_ui_layout_dict()
	touch_layout.clear()
	touch_layout_transforms.clear()
	for k in def_map.keys():
		var item: Dictionary = def_map[k]
		touch_layout[k] = Vector2(float(item["x"]), float(item["y"]))
		touch_layout_transforms[k] = {
			"scale": float(item.get("scale", 1.0)),
			"rot": float(item.get("rot", 0.0)),
		}
	touch_layout_version = 6
	if emit_save:
		save_settings()
		touch_layout_changed.emit()


func reset_touch_layout() -> void:
	_reset_default_touch_layout(true)


func restore_touch_layout(saved_layout: Dictionary) -> void:
	touch_layout = saved_layout.duplicate(true)
	save_settings()
	touch_layout_changed.emit()


func set_touch_element_pos(key: String, norm_pos: Vector2) -> void:
	touch_layout[key] = Vector2(clampf(norm_pos.x, 0.02, 0.98), clampf(norm_pos.y, 0.02, 0.98))
	save_settings()
	touch_layout_changed.emit()


func set_touch_element_transform(key: String, norm_pos: Vector2, sc: float, rot_deg: float) -> void:
	touch_layout[key] = Vector2(clampf(norm_pos.x, 0.02, 0.98), clampf(norm_pos.y, 0.02, 0.98))
	touch_layout_transforms[key] = {
		"scale": clampf(sc, 0.35, 2.5),
		"rot": clampf(rot_deg, -180.0, 180.0),
	}
	save_settings()
	touch_layout_changed.emit()


func get_touch_element_px(key: String, viewport_size: Vector2) -> Vector2:
	var norm: Vector2 = touch_layout.get(key, Vector2(0.5, 0.5))
	return Vector2(norm.x * viewport_size.x, norm.y * viewport_size.y)


func get_touch_element_scale(key: String) -> float:
	if touch_layout_transforms.has(key):
		return clampf(float((touch_layout_transforms[key] as Dictionary).get("scale", 1.0)), 0.35, 2.5)
	return 1.0


func get_touch_element_rot(key: String) -> float:
	if touch_layout_transforms.has(key):
		return clampf(float((touch_layout_transforms[key] as Dictionary).get("rot", 0.0)), -180.0, 180.0)
	return 0.0


func _ensure_audio_buses() -> void:
	if AudioServer.get_bus_index("SFX") == -1:
		var idx: int = AudioServer.bus_count
		AudioServer.add_bus(idx)
		AudioServer.set_bus_name(idx, "SFX")
		AudioServer.set_bus_send(idx, "Master")
	if AudioServer.get_bus_index("Music") == -1:
		var idx2: int = AudioServer.bus_count
		AudioServer.add_bus(idx2)
		AudioServer.set_bus_name(idx2, "Music")
		AudioServer.set_bus_send(idx2, "Master")


func _setup_bgm() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = "Music"
	_bgm_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player.volume_db = _bgm_target_db
	add_child(_bgm_player)
	call_deferred("_start_initial_bgm")


func _start_initial_bgm() -> void:
	if not is_instance_valid(_bgm_player) or _bgm_player.playing or not _bgm_track_key.is_empty():
		return
	var cur_path: String = ""
	if get_tree() != null and get_tree().current_scene != null:
		cur_path = str(get_tree().current_scene.scene_file_path)
	if cur_path.contains("PoseEditor") or cur_path.contains("SplashScreen") or cur_path.contains("TitleIntro"):
		return
	elif cur_path.contains("Arena"):
		play_bgm("arena", false)
	else:
		play_bgm("menu", false)


func _load_bgm_stream(track_key: String) -> AudioStream:
	var path: String = BGM_ARENA_PATH if track_key == "arena" else BGM_MENU_PATH
	var stream: AudioStream = (load(path) as AudioStream) if ResourceLoader.exists(path) else null
	if stream == null and path.ends_with(".ogg") and FileAccess.file_exists(path):
		stream = AudioStreamOggVorbis.load_from_file(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	return stream


func play_bgm(track_key: String, fade: bool = true) -> void:
	if not is_instance_valid(_bgm_player):
		return
	var target_path: String = BGM_ARENA_PATH if track_key == "arena" else BGM_MENU_PATH
	var target_db: float = -6.0
	if _bgm_player.stream != null and (_bgm_track_key == track_key or _bgm_player.stream.resource_path == target_path):
		_bgm_track_key = track_key
		_bgm_target_db = target_db
		if DisplayServer.get_name() != "headless" and not _bgm_player.playing:
			_bgm_player.volume_db = _bgm_target_db
			_bgm_player.play()
		return
	var stream: AudioStream = _load_bgm_stream(track_key)
	if stream == null:
		return
	_bgm_track_key = track_key
	_bgm_target_db = target_db
	if is_instance_valid(_bgm_tween):
		_bgm_tween.kill()
		_bgm_tween = null
	if DisplayServer.get_name() == "headless":
		_bgm_player.stream = stream
		_bgm_player.volume_db = _bgm_target_db
		return
	if fade and _bgm_player.playing:
		_bgm_tween = create_tween()
		_bgm_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		_bgm_tween.tween_property(_bgm_player, "volume_db", -32.0, 0.25)
		_bgm_tween.tween_callback(func():
			if is_instance_valid(_bgm_player):
				_bgm_player.stream = stream
				_bgm_player.play()
		)
		_bgm_tween.tween_property(_bgm_player, "volume_db", _bgm_target_db, 0.35)
	else:
		_bgm_player.stream = stream
		_bgm_player.volume_db = _bgm_target_db
		_bgm_player.play()


func stop_bgm(_fade: bool = false) -> void:
	_bgm_track_key = ""
	if is_instance_valid(_bgm_tween):
		_bgm_tween.kill()
		_bgm_tween = null
	if is_instance_valid(_bgm_player) and _bgm_player.playing:
		_bgm_player.stop()


func _load_sfx_stream(path: String) -> AudioStream:
	var stream: AudioStream = (load(path) as AudioStream) if ResourceLoader.exists(path) else null
	if stream == null and path.ends_with(".ogg") and FileAccess.file_exists(path):
		stream = AudioStreamOggVorbis.load_from_file(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	return stream


func _setup_ui_click_sfx() -> void:
	_ui_click_player = AudioStreamPlayer.new()
	_ui_click_player.name = "UIClickPlayer"
	_ui_click_player.bus = "SFX"
	_ui_click_player.max_polyphony = 4
	_ui_click_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_ui_click_player.volume_db = -2.0
	_ui_click_player.stream = _load_sfx_stream(UI_CLICK_SFX_PATH)
	add_child(_ui_click_player)

	_ui_purchase_player = AudioStreamPlayer.new()
	_ui_purchase_player.name = "UIPurchasePlayer"
	_ui_purchase_player.bus = "SFX"
	_ui_purchase_player.max_polyphony = 4
	_ui_purchase_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_ui_purchase_player.volume_db = 0.0
	_ui_purchase_player.stream = _load_sfx_stream(UI_PURCHASE_SFX_PATH)
	add_child(_ui_purchase_player)

	_ui_unlocked_player = AudioStreamPlayer.new()
	_ui_unlocked_player.name = "UIUnlockedPlayer"
	_ui_unlocked_player.bus = "SFX"
	_ui_unlocked_player.max_polyphony = 4
	_ui_unlocked_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_ui_unlocked_player.volume_db = 0.0
	_ui_unlocked_player.stream = _load_sfx_stream(UI_UNLOCKED_SFX_PATH)
	add_child(_ui_unlocked_player)


func play_ui_click() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not is_instance_valid(_ui_click_player) or _ui_click_player.stream == null:
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_ui_click_msec < 65:
		return
	_last_ui_click_msec = now
	_ui_click_player.pitch_scale = randf_range(0.96, 1.04)
	_ui_click_player.play()


func play_ui_purchase() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not is_instance_valid(_ui_purchase_player) or _ui_purchase_player.stream == null:
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_ui_purchase_msec < 65:
		return
	_last_ui_purchase_msec = now
	_ui_purchase_player.pitch_scale = randf_range(0.98, 1.03)
	_ui_purchase_player.play()


func play_unlocked() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if not is_instance_valid(_ui_unlocked_player) or _ui_unlocked_player.stream == null:
		return
	var now: int = Time.get_ticks_msec()
	if now - _last_ui_unlocked_msec < 65:
		return
	_last_ui_unlocked_msec = now
	_ui_unlocked_player.pitch_scale = 1.0
	_ui_unlocked_player.play()


func _input(event: InputEvent) -> void:
	if _handle_scroll_drag(event):
		return
	var click_pos: Vector2 = Vector2.ZERO
	var is_touch_or_click: bool = false
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		is_touch_or_click = st.pressed
		click_pos = st.position
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		is_touch_or_click = mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION
		click_pos = mb.position
	if not is_touch_or_click:
		return
	var tree := get_tree()
	if tree == null:
		return
	var cur_scene: Node = tree.current_scene
	if cur_scene == null:
		return
	var cur_path: String = str(cur_scene.scene_file_path)
	if cur_path.contains("PoseEditor") or cur_path.contains("SplashScreen") or cur_path.contains("TitleIntro"):
		return
	if cur_path.contains("Arena"):
		if not tree.paused and not _is_arena_ui_open(cur_scene):
			return
	if _is_button_at(click_pos):
		play_ui_click()


func _is_button_at(pos: Vector2) -> bool:
	var vp := get_viewport()
	if vp != null:
		var hovered: Control = vp.gui_get_hovered_control()
		var cur: Node = hovered
		for _i in range(4):
			if cur == null:
				break
			if cur is BaseButton:
				var bb := cur as BaseButton
				return bb.is_visible_in_tree() and not bb.disabled and bb.get_global_rect().has_point(pos)
			if cur is TabBar:
				var tb := cur as TabBar
				return tb.is_visible_in_tree() and tb.get_global_rect().has_point(pos)
			cur = cur.get_parent()
	var tree := get_tree()
	if tree == null or tree.root == null:
		return false
	return _find_clickable_button_at(tree.root, pos) != null


func _find_clickable_button_at(node: Node, pos: Vector2) -> Control:
	if node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
		return null
	var children := node.get_children()
	for i in range(children.size() - 1, -1, -1):
		var hit := _find_clickable_button_at(children[i], pos)
		if hit != null:
			return hit
	if node is BaseButton:
		var bb := node as BaseButton
		if not bb.disabled and bb.mouse_filter != Control.MOUSE_FILTER_IGNORE and bb.get_global_rect().has_point(pos):
			return bb
	elif node is TabBar:
		var tb := node as TabBar
		if tb.mouse_filter != Control.MOUSE_FILTER_IGNORE and tb.get_global_rect().has_point(pos):
			return tb
	return null


func _handle_scroll_drag(event: InputEvent) -> bool:
	if event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			var sc := _find_scrollable_under(st.position)
			if sc != null:
				_drag_scroll = sc
				_drag_touch_idx = st.index
				_drag_start_pos = st.position
				_drag_last_pos = st.position
				_drag_active = false
		elif st.index == _drag_touch_idx:
			var was_active := _drag_active
			_drag_scroll = null
			_drag_touch_idx = -2
			_drag_active = false
			if was_active:
				get_viewport().set_input_as_handled()
				return true
		return false

	if event is InputEventScreenDrag:
		var sd := event as InputEventScreenDrag
		if sd.index == _drag_touch_idx and is_instance_valid(_drag_scroll):
			return _process_scroll_drag_move(sd.position)
		return false

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.device != InputEvent.DEVICE_ID_EMULATION:
			if mb.pressed:
				var sc := _find_scrollable_under(mb.position)
				if sc != null:
					_drag_scroll = sc
					_drag_touch_idx = -1
					_drag_start_pos = mb.position
					_drag_last_pos = mb.position
					_drag_active = false
			elif _drag_touch_idx == -1:
				var was_active := _drag_active
				_drag_scroll = null
				_drag_touch_idx = -2
				_drag_active = false
				if was_active:
					get_viewport().set_input_as_handled()
					return true
		return false

	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _drag_touch_idx == -1 and mm.device != InputEvent.DEVICE_ID_EMULATION and is_instance_valid(_drag_scroll):
			if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
				return _process_scroll_drag_move(mm.position)
			else:
				_drag_scroll = null
				_drag_touch_idx = -2
				_drag_active = false
		return false

	return false


func _process_scroll_drag_move(pos: Vector2) -> bool:
	if not is_instance_valid(_drag_scroll) or not _drag_scroll.is_visible_in_tree():
		_drag_scroll = null
		_drag_touch_idx = -2
		_drag_active = false
		return false
	if not _drag_active:
		var hovered_btn: Control = get_viewport().gui_get_hovered_control()
		var deadzone: float = 18.0 if hovered_btn is BaseButton else 10.0
		if pos.distance_to(_drag_start_pos) < deadzone:
			return false
		_drag_active = true
		_cancel_pressed_buttons(_drag_scroll)
	var delta := pos - _drag_last_pos
	_drag_last_pos = pos
	if _drag_scroll.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_drag_scroll.scroll_horizontal -= int(round(delta.x))
	if _drag_scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
		_drag_scroll.scroll_vertical -= int(round(delta.y))
	get_viewport().set_input_as_handled()
	return true


func _cancel_pressed_buttons(node: Node) -> void:
	if node is BaseButton:
		var btn := node as BaseButton
		if not btn.disabled:
			btn.disabled = true
			btn.disabled = false
	for ch in node.get_children():
		_cancel_pressed_buttons(ch)


func _find_scrollable_under(pos: Vector2) -> ScrollContainer:
	var tree := get_tree()
	if tree == null or tree.root == null:
		return null
	var hovered: Control = get_viewport().gui_get_hovered_control()
	if hovered != null and (hovered is Slider or hovered is ScrollBar or hovered is LineEdit or hovered is TextEdit):
		return null
	var hits: Array[ScrollContainer] = []
	_collect_scrollables_at(tree.root, pos, hits)
	if hits.is_empty():
		return null
	return hits[hits.size() - 1]


func _collect_scrollables_at(node: Node, pos: Vector2, out: Array[ScrollContainer]) -> void:
	if node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
		return
	if node is ScrollContainer:
		var sc := node as ScrollContainer
		if sc.get_global_rect().has_point(pos) and _can_scroll_container(sc):
			out.append(sc)
	for ch in node.get_children():
		_collect_scrollables_at(ch, pos, out)


func _can_scroll_container(sc: ScrollContainer) -> bool:
	for ch in sc.get_children():
		if ch is Control and not (ch is ScrollBar):
			var c := ch as Control
			var can_v := sc.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED and c.size.y > sc.size.y + 1.0
			var can_h := sc.horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED and c.size.x > sc.size.x + 1.0
			if can_v or can_h:
				return true
	return false


func _is_arena_ui_open(arena_scene: Node) -> bool:
	var hud: Node = arena_scene.get_node_or_null("HUD")
	if hud == null:
		return false
	for prop in ["_drawer_panel", "_preset_overlay", "_layout_overlay", "_match_end_overlay", "_chat_panel"]:
		var panel: Variant = hud.get(prop)
		if panel is Control and is_instance_valid(panel) and (panel as Control).visible:
			return true
	return false


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		save_settings()
		return

	move_stick_sensitivity = clampf(float(cfg.get_value("controls", "move_stick_sensitivity", 1.0)), 0.4, 2.0)
	aim_stick_sensitivity = clampf(float(cfg.get_value("controls", "aim_stick_sensitivity", 0.65)), AIM_SENS_MIN, AIM_SENS_MAX)
	invert_y_axis = bool(cfg.get_value("controls", "invert_y_axis", false))
	auto_aim_assist = true

	var saved_layout_ver: int = int(cfg.get_value("touch", "layout_version", 1))
	var migrate_touch: bool = saved_layout_ver < 5
	if not migrate_touch:
		for k in touch_layout.keys():
			var saved_v: Variant = cfg.get_value("touch_layout", k, touch_layout[k])
			if saved_v is Vector2:
				touch_layout[k] = saved_v
			var saved_sc: float = float(cfg.get_value("touch_layout_xform", "%s_scale" % k, get_touch_element_scale(k)))
			var saved_rot: float = float(cfg.get_value("touch_layout_xform", "%s_rot" % k, get_touch_element_rot(k)))
			touch_layout_transforms[k] = {
				"scale": clampf(saved_sc, 0.35, 2.5),
				"rot": clampf(saved_rot, -180.0, 180.0),
			}

	for item in REBINDABLE_ACTIONS:
		var act: String = str(item["action"])
		var def_kc: int = int(item["default"])
		var kc: int = int(cfg.get_value("keybinds", act, def_kc))
		_apply_action_keycode(act, kc)

	master_volume = clampf(float(cfg.get_value("audio", "master_volume", 0.85)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 0.85)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("audio", "music_volume", 0.45)), 0.0, 1.0)
	music_enabled = bool(cfg.get_value("audio", "music_enabled", true))
	sfx_enabled = bool(cfg.get_value("audio", "sfx_enabled", true))
	master_muted = bool(cfg.get_value("audio", "master_muted", false))

	var saved_res_ver: int = int(cfg.get_value("graphics", "res_ver", 1))
	var migrate_res: bool = saved_res_ver < 2
	resolution_index = clampi(int(cfg.get_value("graphics", "resolution_index", 3)), 0, RESOLUTIONS.size() - 1)
	if migrate_res and resolution_index == 1:
		resolution_index = 3
	var migrate_fs: bool = not bool(cfg.get_value("graphics", "fullscreen", false))
	fullscreen = true
	vsync_enabled = bool(cfg.get_value("graphics", "vsync_enabled", true))
	fps_limit_mode = clampi(int(cfg.get_value("graphics", "fps_limit_mode", 0)), 0, FPS_VALUES.size() - 1)
	particle_intensity = clampf(float(cfg.get_value("graphics", "particle_intensity", 1.0)), 0.0, 1.5)
	screen_shake_intensity = clampf(float(cfg.get_value("graphics", "screen_shake_intensity", 1.0)), 0.0, 1.5)
	show_callsigns = bool(cfg.get_value("graphics", "show_callsigns", true))
	sight_laser = bool(cfg.get_value("graphics", "sight_laser", true))
	show_blood = bool(cfg.get_value("graphics", "show_blood", true))
	damage_display = bool(cfg.get_value("graphics", "damage_display", false))
	enhanced_visuals = bool(cfg.get_value("graphics", "enhanced_visuals", true))
	show_diagnostics = bool(cfg.get_value("graphics", "show_diagnostics", false))
	var eh_id: String = str(cfg.get_value("graphics", "enemy_highlight_color_id", "red")).to_lower()
	enemy_highlight_color_id = "red"
	for opt in ENEMY_HIGHLIGHT_OPTIONS:
		if str(opt["id"]) == eh_id:
			enemy_highlight_color_id = eh_id
			break

	unlimited_jetpack = bool(cfg.get_value("game_rules", "unlimited_jetpack", false))
	gravity_scale = clampf(float(cfg.get_value("game_rules", "gravity_scale", 1.0)), 0.0, 1.0)
	jet_speed_scale = clampf(float(cfg.get_value("game_rules", "jet_speed_scale", 0.5)), 0.1, 1.0)
	random_guns_mode = bool(cfg.get_value("game_rules", "random_guns_mode", false))
	economy_mode = bool(cfg.get_value("game_rules", "economy_mode", false))
	gun_master_mode = bool(cfg.get_value("game_rules", "gun_master_mode", false))
	only_pistols = bool(cfg.get_value("game_rules", "only_pistols", false))
	allow_snipers = bool(cfg.get_value("game_rules", "allow_snipers", true))
	allow_shotguns = bool(cfg.get_value("game_rules", "allow_shotguns", true))
	allow_explosives = bool(cfg.get_value("game_rules", "allow_explosives", true))
	sync_rules_to_network()
	if migrate_touch or migrate_res or migrate_fs:
		save_settings()


func get_aim_turn_rate(sens_override: float = -1.0) -> float:
	var s: float = clampf(aim_stick_sensitivity if sens_override < 0.0 else sens_override, AIM_SENS_MIN, AIM_SENS_MAX)
	if s <= 0.50:
		return lerpf(0.36, 1.80, (s - AIM_SENS_MIN) / (0.50 - AIM_SENS_MIN))
	return lerpf(1.80, 9.00, (s - 0.50) / (AIM_SENS_MAX - 0.50))


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("controls", "move_stick_sensitivity", move_stick_sensitivity)
	cfg.set_value("controls", "aim_stick_sensitivity", aim_stick_sensitivity)
	cfg.set_value("controls", "invert_y_axis", invert_y_axis)
	cfg.set_value("controls", "auto_aim_assist", auto_aim_assist)

	cfg.set_value("touch", "layout_version", touch_layout_version)
	for k in touch_layout.keys():
		cfg.set_value("touch_layout", k, touch_layout[k])
		cfg.set_value("touch_layout_xform", "%s_scale" % k, get_touch_element_scale(k))
		cfg.set_value("touch_layout_xform", "%s_rot" % k, get_touch_element_rot(k))

	for item in REBINDABLE_ACTIONS:
		var act: String = str(item["action"])
		cfg.set_value("keybinds", act, get_action_keycode(act))

	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "music_enabled", music_enabled)
	cfg.set_value("audio", "sfx_enabled", sfx_enabled)
	cfg.set_value("audio", "master_muted", master_muted)

	cfg.set_value("graphics", "resolution_index", resolution_index)
	cfg.set_value("graphics", "res_ver", 2)
	cfg.set_value("graphics", "fullscreen", fullscreen)
	cfg.set_value("graphics", "vsync_enabled", vsync_enabled)
	cfg.set_value("graphics", "fps_limit_mode", fps_limit_mode)
	cfg.set_value("graphics", "particle_intensity", particle_intensity)
	cfg.set_value("graphics", "screen_shake_intensity", screen_shake_intensity)
	cfg.set_value("graphics", "show_callsigns", show_callsigns)
	cfg.set_value("graphics", "sight_laser", sight_laser)
	cfg.set_value("graphics", "show_blood", show_blood)
	cfg.set_value("graphics", "damage_display", damage_display)
	cfg.set_value("graphics", "enhanced_visuals", enhanced_visuals)
	cfg.set_value("graphics", "show_diagnostics", show_diagnostics)
	cfg.set_value("graphics", "enemy_highlight_color_id", enemy_highlight_color_id)

	cfg.set_value("game_rules", "unlimited_jetpack", unlimited_jetpack)
	cfg.set_value("game_rules", "gravity_scale", clampf(gravity_scale, 0.0, 1.0))
	cfg.set_value("game_rules", "jet_speed_scale", clampf(jet_speed_scale, 0.1, 1.0))
	cfg.set_value("game_rules", "random_guns_mode", random_guns_mode)
	cfg.set_value("game_rules", "economy_mode", economy_mode)
	cfg.set_value("game_rules", "gun_master_mode", gun_master_mode)
	cfg.set_value("game_rules", "only_pistols", only_pistols)
	cfg.set_value("game_rules", "allow_snipers", allow_snipers)
	cfg.set_value("game_rules", "allow_shotguns", allow_shotguns)
	cfg.set_value("game_rules", "allow_explosives", allow_explosives)

	cfg.save(SETTINGS_PATH)


func get_rules_dict() -> Dictionary:
	return {
		"unlimited_jetpack": unlimited_jetpack,
		"gravity_scale": clampf(gravity_scale, 0.0, 1.0),
		"jet_speed_scale": clampf(jet_speed_scale, 0.1, 1.0),
		"random_guns_mode": random_guns_mode,
		"economy_mode": economy_mode,
		"gun_master_mode": gun_master_mode,
		"only_pistols": only_pistols,
		"allow_snipers": allow_snipers,
		"allow_shotguns": allow_shotguns,
		"allow_explosives": allow_explosives
	}


func sync_rules_to_network() -> void:
	var nm := get_node_or_null("/root/NetworkManager")
	if nm != null and nm.has_method("host_update_game_rules"):
		nm.host_update_game_rules(get_rules_dict())


func apply_and_save() -> void:
	_apply_audio_settings()
	_apply_graphics_settings()
	sync_rules_to_network()
	save_settings()
	settings_changed.emit()


func _apply_audio_settings() -> void:
	var all_muted: bool = is_game_muted()
	_set_bus_linear("Master", 0.0 if all_muted else master_volume)
	_set_bus_linear("SFX", 0.0 if (all_muted or not sfx_enabled) else sfx_volume)
	_set_bus_linear("Music", 0.0 if (all_muted or not music_enabled) else music_volume)


func is_enemy_highlight_enabled() -> bool:
	return enemy_highlight_color_id != "off"


func get_enemy_highlight_color() -> Color:
	for opt in ENEMY_HIGHLIGHT_OPTIONS:
		if str(opt["id"]) == enemy_highlight_color_id:
			return opt["color"] as Color
	return Color(1.0, 0.16, 0.22, 0.96)


func get_enemy_highlight_label() -> String:
	for opt in ENEMY_HIGHLIGHT_OPTIONS:
		if str(opt["id"]) == enemy_highlight_color_id:
			return str(opt["label"])
	return "RED"


func is_game_muted() -> bool:
	var no_music: bool = (not music_enabled) or (music_volume <= 0.005)
	var no_sfx: bool = (not sfx_enabled) or (sfx_volume <= 0.005)
	return master_muted or master_volume <= 0.005 or (no_music and no_sfx)


func toggle_master_mute() -> bool:
	if is_game_muted():
		master_muted = false
		music_enabled = true
		sfx_enabled = true
		if master_volume <= 0.005:
			master_volume = 0.85
		if sfx_volume <= 0.005:
			sfx_volume = 0.85
		if music_volume <= 0.005:
			music_volume = 0.45
		apply_and_save()
		if DisplayServer.get_name() != "headless" and is_instance_valid(_bgm_player) and _bgm_player.stream != null and not _bgm_player.playing and not _bgm_track_key.is_empty():
			_bgm_player.volume_db = _bgm_target_db
			_bgm_player.play()
		return false
	master_muted = true
	music_enabled = false
	sfx_enabled = false
	apply_and_save()
	return true


func _set_bus_linear(bus_name: String, linear_val: float) -> void:
	var idx: int = AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	if linear_val <= 0.005:
		AudioServer.set_bus_mute(idx, true)
		AudioServer.set_bus_volume_db(idx, -60.0)
	else:
		AudioServer.set_bus_mute(idx, false)
		AudioServer.set_bus_volume_db(idx, linear_to_db(linear_val))


func _enforce_fullscreen() -> void:
	if DisplayServer.get_name() == "headless" or Engine.is_editor_hint() or OS.has_feature("editor"):
		return
	if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func get_max_supported_mobile_fps() -> int:
	if DisplayServer.get_name() == "headless":
		return 60
	var hz: float = DisplayServer.screen_get_refresh_rate()
	if hz >= 115.0:
		return 120
	if hz >= 85.0:
		return 90
	return 60


func get_max_supported_fps_mode() -> int:
	var max_hz: int = get_max_supported_mobile_fps()
	if max_hz >= 120:
		return 2
	if max_hz >= 90:
		return 1
	return 0


func set_main_menu_fps_lock(enabled: bool) -> void:
	main_menu_fps_lock = enabled
	_apply_graphics_settings()


func _apply_graphics_settings() -> void:
	var is_mobile: bool = OS.has_feature("mobile") or OS.get_name() == "Android"
	if is_mobile:
		fps_limit_mode = clampi(fps_limit_mode, 0, get_max_supported_fps_mode())
	var target_fps: int = FPS_VALUES[clampi(fps_limit_mode, 0, FPS_VALUES.size() - 1)]
	if main_menu_fps_lock:
		Engine.max_fps = 30
	elif not is_mobile:
		Engine.max_fps = 0
	else:
		Engine.max_fps = target_fps
	fullscreen = true

	if DisplayServer.get_name() == "headless":
		return

	_enforce_fullscreen()
	if is_mobile:
		return

	var vsync_mode := DisplayServer.VSYNC_DISABLED if (not is_mobile or target_fps == 0 or target_fps > 60 or not vsync_enabled) else DisplayServer.VSYNC_ENABLED
	DisplayServer.window_set_vsync_mode(vsync_mode)


func _apply_action_keycode(action_name: String, physical_kc: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var old_events := InputMap.action_get_events(action_name)
	for ev in old_events:
		if ev is InputEventKey:
			InputMap.action_erase_event(action_name, ev)
	var new_ev := InputEventKey.new()
	new_ev.physical_keycode = physical_kc as Key
	InputMap.action_add_event(action_name, new_ev)


func set_keybind(action_name: String, physical_kc: int) -> void:
	_apply_action_keycode(action_name, physical_kc)
	save_settings()
	settings_changed.emit()


func get_action_keycode(action_name: String) -> int:
	if InputMap.has_action(action_name):
		for ev in InputMap.action_get_events(action_name):
			if ev is InputEventKey:
				var kev := ev as InputEventKey
				return int(kev.physical_keycode if kev.physical_keycode != KEY_NONE else kev.keycode)
	for item in REBINDABLE_ACTIONS:
		if str(item["action"]) == action_name:
			return int(item["default"])
	return KEY_NONE


func get_action_key_label(action_name: String) -> String:
	var kc: int = get_action_keycode(action_name)
	return OS.get_keycode_string(kc as Key)


var _fps_lbl: Label = null
var _fps_accum: float = 0.0


func _setup_testing_fps_counter() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TestingFPSLayer"
	layer.layer = 128
	add_child(layer)

	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.position = Vector2(8, 6)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.10, 0.68)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8
	sb.content_margin_right = 8
	sb.content_margin_top = 3
	sb.content_margin_bottom = 3
	panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(panel)

	_fps_lbl = Label.new()
	_fps_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fps_lbl.text = "FPS: --"
	_fps_lbl.add_theme_font_size_override("font_size", 15)
	_fps_lbl.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_fps_lbl.add_theme_constant_override("outline_size", 3)
	panel.add_child(_fps_lbl)


func _process(delta: float) -> void:
	if not is_instance_valid(_fps_lbl):
		return
	_fps_accum += delta
	if _fps_accum < 0.2:
		return
	_fps_accum = 0.0
	var fps: int = int(Engine.get_frames_per_second())
	_fps_lbl.text = "FPS: %d" % fps
	if fps >= 55:
		_fps_lbl.modulate = Color(0.45, 1.0, 0.55)
	elif fps >= 30:
		_fps_lbl.modulate = Color(1.0, 0.85, 0.30)
	else:
		_fps_lbl.modulate = Color(1.0, 0.35, 0.35)
