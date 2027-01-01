extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/Player.tscn")
const _AssetManagerPanel := preload("res://scripts/AssetManagerPanel.gd")
const TEX_BG_BUNKER: Texture2D = preload("res://assets/tilemaps/bunker_bg.png")
const TEX_TILES: Texture2D = preload("res://assets/tilemaps/bunker_tileset.png")
const FLOOR_BOMB_TYPES: Array[String] = ["frag", "sticky", "time", "mine", "cluster"]
const MATCH_START_SFX_PATH: String = "res://assets/audio/reload_shotgun.ogg"

const DEFAULT_ARENA_WIDTH: float = 2240.0
const DEFAULT_ARENA_HEIGHT: float = 1248.0
const DOUBLE_MAP_IDS: Array[int] = [3, 5, 7, 11, 12]

var arena_width: float = DEFAULT_ARENA_WIDTH
var arena_height: float = DEFAULT_ARENA_HEIGHT
var entity_scale: float = 1.0
var camera_zoom_mult: float = 1.0

var _spawn_points: Array[Vector2] = [
	Vector2(220.0, 1020.0),
	Vector2(2020.0, 1020.0),
	Vector2(480.0, 350.0),
	Vector2(1760.0, 350.0),
	Vector2(1120.0, 230.0),
	Vector2(1120.0, 660.0)
]

var _crate_nodes: Array[Dictionary] = []
var _static_platform_rects: Array[Rect2] = []
var _is_organic_map: bool = false
var _is_custom_level: bool = false
var _solid_polygons: Array[PackedVector2Array] = []
var _oneway_segments: Array[Dictionary] = []
var _organic_walkable_spots: Array[Vector2] = []
var _interactables: Array[Node2D] = []
var _static_map_visuals: Array[Dictionary] = []
var _ult_pickups: Array[Node2D] = []
var _mine_mgr: Node2D = null
var _bot_counter: int = 0
var _tile_textures: Array[Texture2D] = []
var _scenery_movers: Array[Dictionary] = []
var _shooting_targets: Array[Node2D] = []
var _shooting_hits: int = 0
var _shooting_score: int = 0
var _shooting_hud_lbl: Label = null
var _export_capture_mode: bool = false
var _captured_platforms: Array = []
var _custom_treasure_spawns: Array[Vector2] = []
var _custom_weapon_spawns: Array[Vector2] = []
var _custom_throwable_spawns: Array[Vector2] = []
var _custom_bomb_spawns: Array[Vector2] = []
var _custom_health_spawns: Array[Vector2] = []
var _custom_heal_stations: Array[Vector2] = []
var _custom_fan_spawns: Array[Vector2] = []
var _custom_fan_toggles: Array[Vector2] = []
var _custom_rocket_spawns: Array[Vector2] = []
var _custom_rocket_toggles: Array[Vector2] = []
var _custom_jump_pads: Array[Vector2] = []
var _custom_portal_spawns: Array[Vector2] = []
var _has_custom_treasure_spawns: bool = false
var _has_custom_weapon_spawns: bool = false
var _has_custom_throwable_spawns: bool = false
var _has_custom_bomb_spawns: bool = false
var _has_custom_health_spawns: bool = false
var _has_custom_heal_stations: bool = false
var _has_custom_fans: bool = false
var _has_custom_rockets: bool = false
var _has_custom_jump_pads: bool = false
var _has_custom_portals: bool = false
var _nav_grid: AStarGrid2D = null
var _nav_grid_ready: bool = false
var _nav_cell_size: float = 56.0
var _nav_cols: int = 0
var _nav_rows: int = 0
var _start_countdown: float = 0.0

@onready var _world_geometry: Node2D = $WorldGeometry
@onready var _pickups_container: Node2D = $Pickups
@onready var _players_container: Node2D = $Players
@onready var _hud: CanvasLayer = $HUD


func _ready() -> void:
	if _players_container != null:
		_players_container.z_index = 200
	if _pickups_container != null:
		_pickups_container.z_index = 150
	NetworkManager.initial_pickups_updated.connect(_on_initial_pickups_updated)
	SettingsManager.play_bgm("arena")
	_play_match_start_sfx()
	NetworkManager.ensure_offline_player()
	entity_scale = 1.0
	camera_zoom_mult = 1.0
	_is_organic_map = false
	_is_custom_level = false
	_custom_treasure_spawns.clear()
	_custom_weapon_spawns.clear()
	_custom_throwable_spawns.clear()
	_custom_bomb_spawns.clear()
	_custom_health_spawns.clear()
	_custom_heal_stations.clear()
	_custom_fan_spawns.clear()
	_custom_fan_toggles.clear()
	_custom_rocket_spawns.clear()
	_custom_rocket_toggles.clear()
	_custom_jump_pads.clear()
	_custom_portal_spawns.clear()
	_has_custom_treasure_spawns = false
	_has_custom_weapon_spawns = false
	_has_custom_throwable_spawns = false
	_has_custom_bomb_spawns = false
	_has_custom_health_spawns = false
	_has_custom_heal_stations = false
	_has_custom_fans = false
	_has_custom_rockets = false
	_has_custom_jump_pads = false
	_has_custom_portals = false
	if NetworkManager.selected_map_id in DOUBLE_MAP_IDS:
		arena_width = DEFAULT_ARENA_WIDTH * 2.0
		arena_height = DEFAULT_ARENA_HEIGHT * 2.0
	else:
		arena_width = DEFAULT_ARENA_WIDTH
		arena_height = DEFAULT_ARENA_HEIGHT
	var baked_scene: PackedScene = _load_baked_level_scene(NetworkManager.selected_map_id)
	var baked_root: Node2D = null
	var custom_lvl: Dictionary = {}
	var organic_lvl: Dictionary = {}
	if baked_scene != null:
		baked_root = baked_scene.instantiate() as Node2D
	if baked_root != null:
		arena_width = float(baked_root.get_meta("width", arena_width))
		arena_height = float(baked_root.get_meta("height", arena_height))
		entity_scale = clampf(float(baked_root.get_meta("entity_scale", 1.0)), 0.25, 1.50)
		camera_zoom_mult = clampf(float(baked_root.get_meta("camera_zoom_mult", 1.0)), 0.50, 4.00)
	else:
		organic_lvl = _load_organic_map_data(NetworkManager.selected_map_id)
		if not organic_lvl.is_empty():
			arena_width = float(organic_lvl.get("width", arena_width))
			arena_height = float(organic_lvl.get("height", arena_height))
			entity_scale = clampf(float(organic_lvl.get("entity_scale", 1.0)), 0.25, 1.50)
			camera_zoom_mult = clampf(float(organic_lvl.get("camera_zoom_mult", 1.0)), 0.50, 4.00)
	_prepare_tile_textures()
	if baked_root != null:
		_register_baked_level_scene(baked_root)
	elif not organic_lvl.is_empty():
		_build_organic_map(organic_lvl)
	else:
		_build_map_background()
		_build_map_scenery()
		_build_map_geometry()
	_build_lightning_zone()
	_build_interactables()
	if not NetworkManager.is_chase_mode():
		_build_pickup_crates()
		if NetworkManager.is_network_active():
			if multiplayer.is_server():
				NetworkManager.sync_initial_pickups_rpc.rpc(_get_initial_pickup_sync_data())
			elif not NetworkManager.initial_pickup_sync_data.is_empty():
				_apply_initial_pickup_sync_data(NetworkManager.initial_pickup_sync_data)
	_spawn_all_participants()
	NetworkManager.reset_match_state()
	_start_countdown = 0.0 if NetworkManager.is_shooting_range_mode() else (4.6 if NetworkManager.is_chase_mode() else 3.0)
	if _hud != null and _hud.has_method("play_mode_intro_announcement"):
		_hud.play_mode_intro_announcement()
	if NetworkManager.is_chase_mode():
		_init_chase_match()
	elif _hud != null and _hud.has_method("update_start_countdown"):
		_hud.update_start_countdown(_start_countdown)
	_hud.add_bot_requested.connect(_on_add_bot_requested)
	_hud.remove_bot_requested.connect(_on_remove_bot_requested)
	_hud.pickup_weapon_requested.connect(_on_pickup_weapon_requested)
	_hud.interact_requested.connect(_on_interact_requested)
	NetworkManager.interactable_toggled.connect(_on_interactable_toggled)
	NetworkManager.barrel_detonated.connect(_on_barrel_detonated)
	NetworkManager.crate_consumed.connect(_on_crate_consumed)
	NetworkManager.ult_pickup_relocated.connect(_on_ult_pickup_relocated)
	NetworkManager.mine_event.connect(_on_mine_event)
	NetworkManager.player_list_updated.connect(_on_network_players_updated)
	NetworkManager.chase_reveal_started.connect(_on_chase_reveal_started)


func _exit_tree() -> void:
	ModularCharacter.clear_baked_head_cache()


func _play_match_start_sfx() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var stream: AudioStream = (load(MATCH_START_SFX_PATH) as AudioStream) if ResourceLoader.exists(MATCH_START_SFX_PATH) else null
	if stream == null and FileAccess.file_exists(MATCH_START_SFX_PATH):
		stream = AudioStreamOggVorbis.load_from_file(MATCH_START_SFX_PATH)
	if stream == null:
		return
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	var sfx := AudioStreamPlayer.new()
	sfx.stream = stream
	sfx.bus = &"SFX"
	sfx.volume_db = 0.0
	sfx.finished.connect(sfx.queue_free)
	add_child(sfx)
	sfx.play()


func _unhandled_input(event: InputEvent) -> void:
	var tap_pos: Vector2 = Vector2.ZERO
	var is_tap: bool = false
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		tap_pos = (event as InputEventScreenTouch).position
		is_tap = true
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (event as InputEventMouseButton).device != InputEvent.DEVICE_ID_EMULATION:
		tap_pos = (event as InputEventMouseButton).position
		is_tap = true
	if not is_tap or get_tree().paused:
		return
	var local_p: Node2D = null
	for p in NetworkManager.get_players_cached():
		if is_instance_valid(p) and p.get("is_local_human") == true and p.has_method("is_alive") and p.is_alive():
			local_p = p as Node2D
			break
	if local_p == null or bool(local_p.get("is_chase_soul")):
		return
	var world_pos: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * tap_pos
	if float(local_p.get("touch_teleport_timer")) > 0.0 and local_p.has_method("execute_touch_teleport"):
		local_p.execute_touch_teleport(world_pos)
		get_viewport().set_input_as_handled()
		return
	if float(local_p.get("touch_fire_timer")) > 0.0 and local_p.has_method("execute_touch_fire"):
		if local_p.execute_touch_fire(world_pos):
			get_viewport().set_input_as_handled()
			return
	if float(local_p.get("touch_banish_timer")) > 0.0 and local_p.has_method("execute_touch_banish"):
		if local_p.execute_touch_banish(world_pos):
			get_viewport().set_input_as_handled()
			return
	for i in range(_interactables.size()):
		var node: Node2D = _interactables[i]
		if not is_instance_valid(node) or node is InteractableProp:
			continue
		var inter_pos: Vector2 = node.global_position
		if "btn_pos" in node:
			inter_pos = node.global_position + (node.get("btn_pos") as Vector2)
		elif "button_pos" in node:
			inter_pos = node.global_position + (node.get("button_pos") as Vector2)
		var is_remote_button: bool = (node is InteractableFan or node is InteractableMissileLauncher or node is InteractableDoor or node is InteractableSpikeTrap or node is InteractableSwitchHazard)
		var es: float = entity_scale
		if world_pos.distance_to(inter_pos) <= 78.0 * es and (is_remote_button or local_p.global_position.distance_to(inter_pos) <= 135.0 * es):
			_on_interact_requested(i)
			get_viewport().set_input_as_handled()
			return


func is_match_countdown_active() -> bool:
	return _start_countdown > 0.0 or NetworkManager.chase_reveal_active


func _physics_process(_delta: float) -> void:
	if not _nav_grid_ready:
		_build_nav_grid()


func _process(delta: float) -> void:
	if _chase_reveal_timer > 0.0:
		_chase_reveal_timer = maxf(0.0, _chase_reveal_timer - delta)
		if is_instance_valid(_chase_reveal_overlay):
			_chase_reveal_overlay.queue_redraw()
		if _chase_reveal_timer <= 0.0:
			if not NetworkManager.is_network_active() or multiplayer.is_server():
				NetworkManager.finish_match()
	elif _start_countdown > 0.0:
		var intro_playing: bool = (not NetworkManager.is_chase_mode()) and _hud != null and _hud.has_method("is_mode_intro_playing") and _hud.is_mode_intro_playing()
		if not intro_playing:
			_start_countdown = maxf(0.0, _start_countdown - delta)
		if not NetworkManager.is_chase_mode() and _hud != null and _hud.has_method("update_start_countdown"):
			_hud.update_start_countdown(_start_countdown)
	else:
		NetworkManager.tick_match_timer(delta)
		if NetworkManager.is_chase_mode() and not NetworkManager.match_over:
			_tick_chase_mode(delta)
	var t: float = Time.get_ticks_msec() / 1000.0
	for m in _scenery_movers:
		var nd: Node2D = m["node"] as Node2D
		if not is_instance_valid(nd):
			continue
		nd.position += (m["vel"] as Vector2) * delta
		nd.rotation += float(m["spin"]) * delta
		if nd.position.x > arena_width + 90.0:
			nd.position.x = -90.0
		elif nd.position.x < -90.0:
			nd.position.x = arena_width + 90.0
		if nd.position.y > arena_height + 90.0:
			nd.position.y = -90.0
		elif nd.position.y < -90.0:
			nd.position.y = arena_height + 90.0
	for c in _crate_nodes:
		var area: Area2D = c["area"] as Area2D
		if not is_instance_valid(area):
			continue
		if not bool(c["active"]):
			if bool(c.get("one_shot", false)):
				continue
			c["timer"] = float(c["timer"]) - delta
			if float(c["timer"]) <= 0.0:
				var blocked_by_player: bool = false
				if str(c.get("type", "")) == "weapon":
					var block_r: float = 85.0 * entity_scale
					for p in NetworkManager.get_players_cached():
						if is_instance_valid(p) and (not p.has_method("is_alive") or p.is_alive()):
							if (p as Node2D).global_position.distance_to(area.global_position) < block_r:
								blocked_by_player = true
								break
				if blocked_by_player:
					c["timer"] = 0.5
				else:
					c["active"] = true
					area.visible = true
					area.monitoring = true
					area.modulate.a = 1.0
					if str(c.get("type", "")) == "weapon" and not bool(c.get("one_shot", false)):
						c["life_timer"] = 15.0
		else:
			if c.has("despawn_timer"):
				var dt: float = float(c["despawn_timer"]) - delta
				c["despawn_timer"] = dt
				if dt <= 1.0:
					area.modulate.a = clampf(dt, 0.0, 1.0)
				if dt <= 0.0:
					c["active"] = false
					c["timer"] = 9999999.0
					area.visible = false
					area.monitoring = false
					continue
			elif c.has("life_timer"):
				var lt: float = float(c["life_timer"]) - delta
				c["life_timer"] = lt
				if lt <= 5.0 and lt > 0.0:
					var blink_a: float = 0.25 if (int(floor(lt * 8.0)) % 2 == 0) else 1.0
					if lt <= 1.0:
						blink_a *= clampf(lt, 0.0, 1.0)
					area.modulate.a = blink_a
				elif lt > 5.0:
					area.modulate.a = 1.0
				if lt <= 0.0:
					c["active"] = false
					c["timer"] = 9.0
					area.visible = false
					area.monitoring = false
					area.modulate.a = 1.0
					var allowed_ws: Array[int] = WeaponData.get_pickup_weapon_ids()
					var next_w: int = allowed_ws[randi() % allowed_ws.size()]
					c["val"] = next_w
					var w_spr := c["sprite"] as Sprite2D
					if w_spr != null:
						_apply_pickup_weapon_sprite(w_spr, next_w)
					continue
			var visual_node: Node2D = c["sprite"] as Node2D
			if is_instance_valid(visual_node):
				visual_node.position.y = 0.0
	_cull_arena_world_objects()
	if NetworkManager.is_shooting_range_mode():
		_tick_shooting_range(delta)


func _cull_arena_world_objects() -> void:
	var cam_r: Rect2 = NetworkManager.get_camera_view_rect(self, 240.0)
	for c in _crate_nodes:
		if not bool(c["active"]):
			continue
		var area: Area2D = c["area"] as Area2D
		if is_instance_valid(area):
			var show_c: bool = cam_r.has_point(area.global_position)
			if area.visible != show_c:
				area.visible = show_c
	for inter in _interactables:
		if not is_instance_valid(inter):
			continue
		var in_v: bool = cam_r.has_point(inter.global_position)
		if not in_v:
			if inter.visible:
				inter.visible = false
				inter.set_meta("_cull_hid", true)
		elif inter.get_meta("_cull_hid", false):
			inter.set_meta("_cull_hid", false)
			inter.visible = true
	for orb in _chase_orbs:
		var nd: Node2D = orb.get("node", null) as Node2D
		if is_instance_valid(nd) and bool(orb.get("active", false)):
			var show_o: bool = cam_r.has_point(nd.global_position)
			if nd.visible != show_o:
				nd.visible = show_o
	for m in _scenery_movers:
		var mnd: Node2D = m.get("node", null) as Node2D
		if is_instance_valid(mnd):
			var show_m: bool = cam_r.has_point(mnd.global_position)
			if mnd.visible != show_m:
				mnd.visible = show_m
	for sv in _static_map_visuals:
		var snd: CanvasItem = sv["node"] as CanvasItem
		if is_instance_valid(snd):
			var show_s: bool = cam_r.intersects(sv["rect"] as Rect2)
			if snd.visible != show_s:
				snd.visible = show_s


func _get_map_theme(map_id: int) -> int:
	match map_id:
		1, 4, 8, 11:
			return 1
		2, 3, 6, 9:
			return 2
		_:
			return 0


func _load_tex_safe(res_path: String) -> Texture2D:
	if _AssetManagerPanel.runtime_replaced_paths.has(res_path):
		var abs_rep: String = ProjectSettings.globalize_path(res_path)
		if FileAccess.file_exists(abs_rep):
			var r_img := Image.new()
			if r_img.load(abs_rep) == OK and not r_img.is_empty():
				return ImageTexture.create_from_image(r_img)
	if ResourceLoader.exists(res_path):
		var res := load(res_path) as Texture2D
		if res != null:
			return res
	var img := Image.new()
	if img.load(ProjectSettings.globalize_path(res_path)) == OK:
		return ImageTexture.create_from_image(img)
	return null


func _prepare_tile_textures() -> void:
	var map_id: int = NetworkManager.selected_map_id
	var src_img: Image = null
	var row_y: int = 0
	if map_id >= 3 and map_id <= 12:
		var t_tex := _load_tex_safe("res://assets/tilemaps/tiles_map_%d.png" % map_id)
		if t_tex != null:
			src_img = t_tex.get_image()
	else:
		row_y = clampi(map_id, 0, 2) * 32
		src_img = TEX_TILES.get_image()
	_tile_textures.clear()
	for idx in range(4):
		if src_img != null:
			var sub_img: Image = src_img.get_region(Rect2i(idx * 32, row_y, 32, 32))
			_tile_textures.append(ImageTexture.create_from_image(sub_img))
		else:
			_tile_textures.append(TEX_TILES)


func _load_organic_map_data(map_id: int) -> Dictionary:
	var p: String = "res://assets/data/organic_map_%d.json" % map_id
	if FileAccess.file_exists(p):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
		if parsed is Dictionary:
			var d := parsed as Dictionary
			if d.has("polygons") and (d["polygons"] is Array) and not (d["polygons"] as Array).is_empty():
				return d
	return {}


func _make_bg_edge_fade_material(fade_u: float = 0.085, corner_strength: float = 0.50) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform float fade_u = 0.085;
uniform float fade_v = 0.14;
uniform float corner_strength = 0.50;
uniform float edge_power = 1.35;
uniform vec3 void_color = vec3(0.0, 0.0, 0.0);

void fragment() {
	float edge_x = min(UV.x, 1.0 - UV.x);
	float edge_y = min(UV.y, 1.0 - UV.y);
	float fx = 1.0 - smoothstep(0.008, max(0.012, fade_u), edge_x);
	float fy = 1.0 - smoothstep(0.008, max(0.012, fade_v), edge_y);
	float edge_rect = 1.0 - (1.0 - fx) * (1.0 - fy);
	float edge_curve = pow(clamp(edge_rect, 0.0, 1.0), edge_power);

	vec2 d = (UV - vec2(0.5)) * 2.0;
	float rad = length(d);
	float radial_vig = smoothstep(0.76, 1.28, rad) * corner_strength;

	float alpha = clamp(1.0 - (1.0 - edge_curve) * (1.0 - radial_vig), 0.0, 1.0);
	COLOR = vec4(void_color, alpha);
}
"""
	var fade_v: float = clampf(fade_u * (arena_width / maxf(1.0, arena_height)), 0.06, 0.22)
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("fade_u", fade_u)
	mat.set_shader_parameter("fade_v", fade_v)
	mat.set_shader_parameter("corner_strength", corner_strength)
	return mat


func _add_void_backdrop() -> void:
	if _world_geometry.get_node_or_null("ArenaVoidBackdrop") != null:
		return
	var pad_x: float = maxf(2600.0, arena_width * 1.35)
	var pad_y: float = maxf(2000.0, arena_height * 1.35)
	var bg_col := ColorRect.new()
	bg_col.name = "ArenaVoidBackdrop"
	bg_col.color = Color(0.0, 0.0, 0.0, 1.0)
	bg_col.position = Vector2(-pad_x, -pad_y)
	bg_col.size = Vector2(arena_width + pad_x * 2.0, arena_height + pad_y * 2.0)
	bg_col.z_index = -20
	bg_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_world_geometry.add_child(bg_col)


func _add_background_edge_fade(z_idx: int, fade_u: float = 0.085, corner_strength: float = 0.50) -> void:
	if _world_geometry.get_node_or_null("ArenaBackgroundEdgeFade") != null:
		return
	var fade_rect := ColorRect.new()
	fade_rect.name = "ArenaBackgroundEdgeFade"
	fade_rect.color = Color.WHITE
	fade_rect.position = Vector2(-4.0, -4.0)
	fade_rect.size = Vector2(arena_width + 8.0, arena_height + 8.0)
	fade_rect.z_index = z_idx
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.material = _make_bg_edge_fade_material(fade_u, corner_strength)
	_world_geometry.add_child(fade_rect)


func _build_organic_map(data: Dictionary) -> void:
	_is_organic_map = true
	_solid_polygons.clear()
	_oneway_segments.clear()
	_organic_walkable_spots.clear()
	_static_platform_rects.clear()
	_scenery_movers.clear()

	# Deep cavern overscan backdrop
	_add_void_backdrop()

	# 2x sharpened HD hand-drawn map visual with rock-grain & ink-crispening shader
	var bg_tex := _load_tex_safe(str(data.get("bg_path", "")))
	if bg_tex != null:
		var map_sp := Sprite2D.new()
		map_sp.name = "OrganicMapArt"
		map_sp.texture = bg_tex
		map_sp.centered = false
		map_sp.position = Vector2.ZERO
		var t_sz: Vector2 = bg_tex.get_size()
		map_sp.scale = Vector2(arena_width / maxf(1.0, t_sz.x), arena_height / maxf(1.0, t_sz.y))
		map_sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		map_sp.z_index = -8
		_world_geometry.add_child(map_sp)
		_add_background_edge_fade(-7, 0.065, 0.42)

	# Open map perimeter: players flying/falling half the map size past any border trigger the blast-zone KO in PlayerController.gd
	# Solid curved concave polygon geometry
	var poly_body := StaticBody2D.new()
	poly_body.name = "OrganicSolidPolygons"
	poly_body.collision_layer = 1
	poly_body.collision_mask = 0
	_world_geometry.add_child(poly_body)

	var raw_polys: Array = data.get("polygons", []) as Array
	for rp in raw_polys:
		var pts_arr: Array = rp as Array
		if pts_arr.size() < 3:
			continue
		var poly := PackedVector2Array()
		for pt in pts_arr:
			if pt is Array and (pt as Array).size() >= 2:
				poly.append(Vector2(float(pt[0]), float(pt[1])))
		if poly.size() >= 3:
			var cpoly := CollisionPolygon2D.new()
			cpoly.build_mode = CollisionPolygon2D.BUILD_SOLIDS
			cpoly.polygon = poly
			poly_body.add_child(cpoly)

	var raw_outlines: Array = data.get("outline_polygons", raw_polys) as Array
	for ro in raw_outlines:
		var oarr: Array = ro as Array
		if oarr.size() < 3:
			continue
		var opoly := PackedVector2Array()
		for pt in oarr:
			if pt is Array and (pt as Array).size() >= 2:
				opoly.append(Vector2(float(pt[0]), float(pt[1])))
		if opoly.size() >= 3:
			_solid_polygons.append(opoly)

	# Crisp native vector ink contours over rock ledges (skipping outer screen borders & seam strip)
	var ink := OrganicInkOutline.new()
	ink.polygons = _solid_polygons
	ink.arena_size = Vector2(arena_width, arena_height)
	ink.theme_name = str(data.get("theme", "crimson"))
	ink.z_index = -2
	_world_geometry.add_child(ink)

	# One-way pass-through bridges & dragon citadel beams
	for raw_ow in (data.get("oneway_platforms", []) as Array):
		var ow := raw_ow as Dictionary
		var x0: float = float(ow.get("x0", 0.0))
		var x1: float = float(ow.get("x1", 0.0))
		var oy: float = float(ow.get("y", 0.0))
		if x1 <= x0 + 8.0:
			continue
		_oneway_segments.append({"x0": x0, "x1": x1, "y": oy})
		var ow_body := StaticBody2D.new()
		ow_body.collision_layer = 1
		ow_body.collision_mask = 0
		ow_body.add_to_group("oneway_platforms")
		ow_body.position = Vector2((x0 + x1) * 0.5, oy + 9.0)
		var ow_cs := CollisionShape2D.new()
		var ow_sh := RectangleShape2D.new()
		ow_sh.size = Vector2(x1 - x0, 18.0)
		ow_cs.shape = ow_sh
		ow_cs.one_way_collision = true
		ow_cs.one_way_collision_margin = 10.0
		ow_body.add_child(ow_cs)
		_world_geometry.add_child(ow_body)

	# Ladder zones (Crimson Citadel steel towers)
	for raw_ld in (data.get("ladders", []) as Array):
		var ld := raw_ld as Dictionary
		var lrect := Rect2(float(ld.get("x", 0.0)), float(ld.get("y", 0.0)), float(ld.get("w", 80.0)), float(ld.get("h", 200.0)))
		var lz := LadderZone.new()
		lz.setup_ladder(lrect)
		_world_geometry.add_child(lz)

	# Interactive underground water pool (Moss Catacombs)
	for raw_wp in (data.get("water_pools", []) as Array):
		var wp := raw_wp as Dictionary
		var wrect := Rect2(float(wp.get("x", 0.0)), float(wp.get("y", 0.0)), float(wp.get("w", 400.0)), float(wp.get("h", 200.0)))
		var wz := WaterPoolZone.new()
		wz.setup_pool(wrect, true)
		wz.z_index = 1
		_world_geometry.add_child(wz)

	# Atmospheric crystals, flickering dragon eyes, floating cavern embers & swaying vines
	var atm := OrganicMapAtmosphere.new()
	atm.setup_atmosphere(data)
	atm.z_index = 4
	_world_geometry.add_child(atm)

	# Spawns & verified walkable spots
	_spawn_points.clear()
	for sp_raw in (data.get("spawn_points", []) as Array):
		if sp_raw is Array and (sp_raw as Array).size() >= 2:
			_spawn_points.append(Vector2(float(sp_raw[0]), float(sp_raw[1])))
	if _spawn_points.is_empty():
		_spawn_points = [Vector2(arena_width * 0.5, arena_height * 0.5)]

	for wk_raw in (data.get("walkable_spots", []) as Array):
		if wk_raw is Array and (wk_raw as Array).size() >= 2:
			_organic_walkable_spots.append(Vector2(float(wk_raw[0]), float(wk_raw[1])))


func _load_baked_level_scene(map_id: int) -> PackedScene:
	var paths: Array[String] = []
	if OS.has_feature("editor"):
		paths.append("user://levels/level_%d.tscn" % map_id)
	paths.append("res://scenes/levels/level_%d.tscn" % map_id)
	for p in paths:
		if ResourceLoader.exists(p):
			var packed := ResourceLoader.load(p) as PackedScene
			if packed != null:
				return packed
	return null


func _register_baked_level_scene(lvl_root: Node2D) -> void:
	_is_custom_level = true
	_solid_polygons.clear()
	_oneway_segments.clear()
	_organic_walkable_spots.clear()
	_static_platform_rects.clear()
	_scenery_movers.clear()
	_static_map_visuals.clear()

	_add_void_backdrop()
	_world_geometry.add_child(lvl_root)

	if lvl_root.get_node_or_null("Background") != null:
		_add_background_edge_fade(-9, 0.085, 0.50)
	else:
		_build_map_background()

	if not bool(lvl_root.get_meta("skip_border_tiles", false)):
		_add_platform(Rect2(0, 0, arena_width, 32), 0)
		_add_platform(Rect2(0, arena_height - 48, arena_width, 48), 0)
		_add_platform(Rect2(0, 32, 32, arena_height - 80), 0)
		_add_platform(Rect2(arena_width - 32, 32, 32, arena_height - 80), 0)

	var has_water_sprite: bool = false
	var items_grp := lvl_root.get_node_or_null("Items")
	if items_grp != null:
		for ch in items_grp.get_children():
			var ld_meta: Dictionary = ch.get_meta("ld_item", {}) as Dictionary if ch.has_meta("ld_item") else {}
			var raw_p_str: String = str(ld_meta.get("path", "")).to_lower()
			var raw_n_str: String = str(ld_meta.get("name", ch.name)).to_lower()
			var is_water_item: bool = raw_p_str.contains("water") or raw_n_str.contains("water") or raw_p_str.contains("ember_pool") or raw_n_str.contains("ember_pool")
			var is_actual_water: bool = raw_p_str.contains("water") or raw_n_str.contains("water")
			if is_water_item:
				has_water_sprite = true
			if ch is Sprite2D:
				var sp := ch as Sprite2D
				var sp_sz: Vector2 = (sp.region_rect.size if sp.region_enabled else (sp.texture.get_size() if sp.texture != null else Vector2(64, 64))) * sp.scale.abs()
				var sp_ext: Vector2 = sp_sz * 0.5 if is_zero_approx(sp.rotation) else Vector2(sp_sz.length() * 0.5, sp_sz.length() * 0.5)
				var sp_world_r := Rect2(sp.position - sp_ext, sp_ext * 2.0)
				_static_map_visuals.append({"node": sp, "rect": sp_world_r})
				if is_actual_water:
					var wov := AnimatedWaterOverlay.new()
					wov.setup_overlay(Rect2(-sp_sz * 0.5, sp_sz))
					wov.position = sp.position
					wov.rotation = sp.rotation
					wov.z_index = sp.z_index
					_world_geometry.add_child(wov)
					_static_map_visuals.append({"node": wov, "rect": sp_world_r})
			elif ch is TextureRect:
				var tr := ch as TextureRect
				var tsz: Vector2 = tr.size
				var pos: Vector2 = tr.position + tsz * 0.5
				var tr_ext: Vector2 = tsz * 0.5 if is_zero_approx(tr.rotation) else Vector2(tsz.length() * 0.5, tsz.length() * 0.5)
				var tr_world_r := Rect2(pos - tr_ext, tr_ext * 2.0)
				_static_map_visuals.append({"node": tr, "rect": tr_world_r})
				if is_actual_water:
					var wov := AnimatedWaterOverlay.new()
					wov.setup_overlay(Rect2(Vector2.ZERO, tsz))
					wov.position = tr.position
					wov.rotation = tr.rotation
					wov.z_index = tr.z_index
					_world_geometry.add_child(wov)
					_static_map_visuals.append({"node": wov, "rect": tr_world_r})
			elif ch is Node2D and not bool(ld_meta.get("is_collider_only", false)):
				var grp := ch as Node2D
				var max_ext: float = 120.0
				for p_ch in grp.get_children():
					if p_ch is Sprite2D:
						var psp := p_ch as Sprite2D
						if psp.texture != null:
							var p_sz: Vector2 = psp.texture.get_size() * psp.scale.abs()
							max_ext = maxf(max_ext, (psp.position.length() + p_sz.length() * 0.5) * maxf(absf(grp.scale.x), absf(grp.scale.y)))
				_static_map_visuals.append({"node": grp, "rect": Rect2(grp.position - Vector2(max_ext, max_ext), Vector2(max_ext * 2.0, max_ext * 2.0))})

	var cols_grp := lvl_root.get_node_or_null("Colliders")
	if cols_grp != null:
		for c_ch in cols_grp.get_children():
			if c_ch is StaticBody2D:
				var body := c_ch as StaticBody2D
				var is_ow: bool = body.is_in_group("oneway_platforms")
				if body.is_in_group("slippery_ramps"):
					body.physics_material_override = _get_slippery_ramp_material()
				var recorded_poly: bool = false
				for s_ch in body.get_children():
					if s_ch is CollisionShape2D and (s_ch as CollisionShape2D).shape is RectangleShape2D:
						var rshape := (s_ch as CollisionShape2D).shape as RectangleShape2D
						var c_rect := Rect2(body.position - rshape.size * 0.5, rshape.size)
						if is_ow:
							_oneway_segments.append({"x0": c_rect.position.x, "x1": c_rect.end.x, "y": c_rect.position.y})
						else:
							_static_platform_rects.append(c_rect)
					elif s_ch is CollisionPolygon2D and not recorded_poly:
						recorded_poly = true
						var world_poly: PackedVector2Array = body.get_meta("world_poly", (s_ch as CollisionPolygon2D).polygon) as PackedVector2Array
						if is_ow:
							var min_x: float = INF
							var max_x: float = -INF
							var min_y: float = INF
							for wp in world_poly:
								min_x = minf(min_x, wp.x)
								max_x = maxf(max_x, wp.x)
								min_y = minf(min_y, wp.y)
							if max_x > min_x + 8.0 * entity_scale:
								_oneway_segments.append({"x0": min_x, "x1": max_x, "y": min_y})
						else:
							_solid_polygons.append(world_poly)

	var markers_grp := lvl_root.get_node_or_null("Markers")
	var marker_dict: Dictionary = {}
	if markers_grp != null:
		for sub in markers_grp.get_children():
			var pts: Array = []
			for m in sub.get_children():
				if m is Node2D:
					var mp := (m as Node2D).position
					pts.append([mp.x, mp.y])
			marker_dict[sub.name] = pts

	var custom_spawns: Array = marker_dict.get("spawn_points", []) as Array
	if not custom_spawns.is_empty():
		_spawn_points.clear()
		for sp_raw in custom_spawns:
			if sp_raw is Array and (sp_raw as Array).size() >= 2:
				_spawn_points.append(Vector2(float(sp_raw[0]), float(sp_raw[1])))
	else:
		_spawn_points = [
			Vector2(arena_width * 0.14, arena_height * 0.65),
			Vector2(arena_width * 0.86, arena_height * 0.65),
			Vector2(arena_width * 0.32, arena_height * 0.45),
			Vector2(arena_width * 0.68, arena_height * 0.45),
			Vector2(arena_width * 0.50, arena_height * 0.55),
			Vector2(arena_width * 0.22, arena_height * 0.30),
			Vector2(arena_width * 0.78, arena_height * 0.30),
			Vector2(arena_width * 0.50, arena_height * 0.25),
		]
	_build_custom_marker_arrays(marker_dict)

	for wk_raw in (marker_dict.get("walkable_spots", []) as Array):
		if wk_raw is Array and (wk_raw as Array).size() >= 2:
			_organic_walkable_spots.append(Vector2(float(wk_raw[0]), float(wk_raw[1])))

	for raw_wp in (lvl_root.get_meta("water_pools", []) as Array):
		var wp := raw_wp as Dictionary
		var wrect := Rect2(float(wp.get("x", 0.0)), float(wp.get("y", 0.0)), float(wp.get("w", 400.0)), float(wp.get("h", 200.0)))
		var wz := WaterPoolZone.new()
		wz.setup_pool(wrect, not has_water_sprite)
		wz.z_index = 1
		_world_geometry.add_child(wz)


func _load_custom_level_data(map_id: int) -> Dictionary:
	var paths: Array[String] = []
	if OS.has_feature("editor"):
		paths.append("user://levels/level_%d.json" % map_id)
	paths.append("res://assets/data/levels/level_%d.json" % map_id)
	var out: Dictionary = {}
	for p in paths:
		if FileAccess.file_exists(p):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			if parsed is Dictionary:
				var d := parsed as Dictionary
				var items: Array = d.get("items", []) as Array
				if not items.is_empty() or not str(d.get("bg_path", "")).is_empty():
					out = d
	return out


static func export_builtin_level_data(map_id: int) -> Dictionary:
	var script_res: GDScript = load("res://scripts/Arena.gd") as GDScript
	if script_res == null:
		return {}
	var temp: Node = script_res.new() as Node
	if temp == null:
		return {}
	var is_2x: bool = map_id in DOUBLE_MAP_IDS
	var w: float = DEFAULT_ARENA_WIDTH * 2.0 if is_2x else DEFAULT_ARENA_WIDTH
	var h: float = DEFAULT_ARENA_HEIGHT * 2.0 if is_2x else DEFAULT_ARENA_HEIGHT
	temp.set("_export_capture_mode", true)
	temp.set("arena_width", w)
	temp.set("arena_height", h)
	var prev_id: int = NetworkManager.selected_map_id
	NetworkManager.selected_map_id = map_id
	temp.call("_build_map_geometry")
	NetworkManager.selected_map_id = prev_id
	var raw_plats: Array = temp.get("_captured_platforms") as Array
	temp.free()

	var tile_path: String = ("res://assets/tilemaps/tiles_map_%d.png" % map_id) if (map_id >= 3 and map_id <= 12) else "res://assets/tilemaps/bunker_tileset.png"
	var row_y: int = 0 if (map_id >= 3 and map_id <= 12) else clampi(map_id, 0, 2) * 32
	var items: Array = []
	for idx in range(4, raw_plats.size()):
		var entry: Dictionary = raw_plats[idx] as Dictionary
		var rect: Rect2 = entry.get("rect", Rect2()) as Rect2
		var t_idx: int = clampi(int(entry.get("tile_idx", 0)), 0, 3)
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		items.append({
			"path": tile_path,
			"region": [t_idx * 32, row_y, 32, 32],
			"tiled": true,
			"x": rect.position.x + rect.size.x * 0.5,
			"y": rect.position.y + rect.size.y * 0.5,
			"sx": rect.size.x / 32.0,
			"sy": rect.size.y / 32.0,
			"rot": 0.0,
			"z": 0,
			"flip_h": false,
			"flip_v": false,
			"has_col": true,
			"col_ox": 0.0,
			"col_oy": 0.0,
			"col_w": rect.size.x,
			"col_h": rect.size.y,
		})

	var bg_path: String = ""
	if map_id >= 3 and map_id <= 12:
		var cand: String = "res://assets/tilemaps/bg_map_%d.png" % map_id
		if FileAccess.file_exists(cand):
			bg_path = cand
	elif map_id == 0:
		bg_path = "res://assets/tilemaps/bunker_bg.png"

	var map_name: String = NetworkManager.MAP_NAMES[map_id] if (map_id >= 0 and map_id < NetworkManager.MAP_NAMES.size()) else ("Map %d" % map_id)
	return {
		"map_id": map_id,
		"name": map_name,
		"width": w,
		"height": h,
		"bg_path": bg_path,
		"items": items,
	}


var _ramp_phys_mat: PhysicsMaterial = null


func _get_slippery_ramp_material() -> PhysicsMaterial:
	if _ramp_phys_mat == null:
		_ramp_phys_mat = PhysicsMaterial.new()
		_ramp_phys_mat.friction = 0.04
		_ramp_phys_mat.rough = false
		_ramp_phys_mat.bounce = 0.0
	return _ramp_phys_mat


func _is_ramp_item(raw_p_str: String, raw_n_str: String, rot_rad: float) -> bool:
	if absf(rot_rad) >= deg_to_rad(10.0):
		return true
	for kw in ["ramp", "slope", "diag", "wedge", "slide", "drift", "glacier_arch", "vine_arch", "thorn_arch"]:
		if raw_p_str.contains(kw) or raw_n_str.contains(kw):
			return true
	return false


static func _parse_marker_vec2_array(data: Dictionary, key: String, out_arr: Array[Vector2]) -> bool:
	out_arr.clear()
	if not data.has(key):
		return false
	for raw in (data.get(key, []) as Array):
		if raw is Array and (raw as Array).size() >= 2:
			out_arr.append(Vector2(float(raw[0]), float(raw[1])))
	return true


func _build_custom_marker_arrays(data: Dictionary) -> void:
	_has_custom_treasure_spawns = _parse_marker_vec2_array(data, "treasure_spawns", _custom_treasure_spawns)
	_has_custom_weapon_spawns = _parse_marker_vec2_array(data, "weapon_spawns", _custom_weapon_spawns)
	_has_custom_throwable_spawns = _parse_marker_vec2_array(data, "throwable_spawns", _custom_throwable_spawns)
	_has_custom_bomb_spawns = _parse_marker_vec2_array(data, "bomb_spawns", _custom_bomb_spawns)
	_has_custom_health_spawns = _parse_marker_vec2_array(data, "health_spawns", _custom_health_spawns)
	_has_custom_heal_stations = _parse_marker_vec2_array(data, "heal_stations", _custom_heal_stations)
	_has_custom_fans = _parse_marker_vec2_array(data, "fan_spawns", _custom_fan_spawns)
	_parse_marker_vec2_array(data, "fan_toggles", _custom_fan_toggles)
	_has_custom_rockets = _parse_marker_vec2_array(data, "rocket_spawns", _custom_rocket_spawns)
	_parse_marker_vec2_array(data, "rocket_toggles", _custom_rocket_toggles)
	_has_custom_jump_pads = _parse_marker_vec2_array(data, "jump_pads", _custom_jump_pads)
	_has_custom_portals = _parse_marker_vec2_array(data, "portal_spawns", _custom_portal_spawns)


func _build_custom_level(data: Dictionary) -> void:
	_is_custom_level = true
	_solid_polygons.clear()
	_oneway_segments.clear()
	_organic_walkable_spots.clear()
	_static_platform_rects.clear()
	_scenery_movers.clear()

	# Deep overscan backdrop
	_add_void_backdrop()

	var bg_path: String = str(data.get("bg_path", ""))
	if not bg_path.is_empty():
		var bg_tex := _load_tex_safe(bg_path)
		if bg_tex != null:
			var bg_sp := Sprite2D.new()
			bg_sp.texture = bg_tex
			bg_sp.centered = false
			var t_sz: Vector2 = bg_tex.get_size()
			bg_sp.scale = Vector2(arena_width / maxf(1.0, t_sz.x), arena_height / maxf(1.0, t_sz.y))
			bg_sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			bg_sp.z_index = -10
			_world_geometry.add_child(bg_sp)
			_add_background_edge_fade(-9, 0.085, 0.50)
		else:
			_build_map_background()
	else:
		_build_map_background()

	_static_platform_rects.clear()
	if bool(data.get("skip_border_tiles", false)):
		# Open map perimeter: players travelling half the map size past any edge trigger the half-map blast-zone KO.
		pass
	else:
		_add_platform(Rect2(0, 0, arena_width, 32), 0)
		_add_platform(Rect2(0, arena_height - 48, arena_width, 48), 0)
		_add_platform(Rect2(0, 32, 32, arena_height - 80), 0)
		_add_platform(Rect2(arena_width - 32, 32, 32, arena_height - 80), 0)

	_static_map_visuals.clear()
	var has_water_sprite: bool = false
	var items: Array = data.get("items", []) as Array
	for raw_it in items:
		var it := raw_it as Dictionary
		var pos := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
		var sc := Vector2(float(it.get("sx", 1.0)), float(it.get("sy", 1.0)))
		var rot_rad: float = deg_to_rad(float(it.get("rot", 0.0)))
		var raw_p_str: String = str(it.get("path", "")).to_lower()
		var raw_n_str: String = str(it.get("name", "")).to_lower()
		var is_water_item: bool = raw_p_str.contains("water") or raw_n_str.contains("water") or raw_p_str.contains("ember_pool") or raw_n_str.contains("ember_pool")
		var is_actual_water: bool = raw_p_str.contains("water") or raw_n_str.contains("water")
		if is_water_item:
			has_water_sprite = true
		var is_ramp_item: bool = _is_ramp_item(raw_p_str, raw_n_str, rot_rad)
		var z_val: int = clampi(int(it.get("z", 0)), -50, 50)
		if it.has("parts") and it["parts"] is Array:
			var grp := Node2D.new()
			grp.position = pos
			grp.scale = sc
			grp.rotation = rot_rad
			grp.z_index = z_val
			var max_ext: float = 120.0
			for raw_p in (it["parts"] as Array):
				var pt := raw_p as Dictionary
				var ptex := _load_tex_safe(str(pt.get("path", "")))
				if ptex != null:
					var sp := Sprite2D.new()
					sp.texture = ptex
					sp.position = Vector2(float(pt.get("dx", 0.0)), float(pt.get("dy", 0.0)))
					sp.scale = Vector2(float(pt.get("sx", 1.0)), float(pt.get("sy", 1.0)))
					sp.rotation = deg_to_rad(float(pt.get("rot", 0.0)))
					sp.flip_h = bool(pt.get("flip_h", false))
					sp.flip_v = bool(pt.get("flip_v", false))
					grp.add_child(sp)
					var p_sz: Vector2 = ptex.get_size() * sp.scale.abs()
					max_ext = maxf(max_ext, (sp.position.length() + p_sz.length() * 0.5) * maxf(absf(sc.x), absf(sc.y)))
			_world_geometry.add_child(grp)
			_static_map_visuals.append({"node": grp, "rect": Rect2(pos - Vector2(max_ext, max_ext), Vector2(max_ext * 2.0, max_ext * 2.0))})
		elif not bool(it.get("is_collider_only", false)):
			var p: String = str(it.get("path", ""))
			if not p.is_empty():
				var tex := _load_tex_safe(p)
				var has_reg: bool = tex != null and it.has("region") and it["region"] is Array and (it["region"] as Array).size() >= 4
				var reg_rect := Rect2()
				if has_reg:
					var reg: Array = it["region"] as Array
					reg_rect = Rect2(float(reg[0]), float(reg[1]), float(reg[2]), float(reg[3]))
				if tex != null:
					if bool(it.get("tiled", false)):
						var tiled_tex: Texture2D = tex
						if has_reg:
							var simg: Image = tex.get_image()
							if simg != null:
								var sub: Image = simg.get_region(Rect2i(int(reg_rect.position.x), int(reg_rect.position.y), int(reg_rect.size.x), int(reg_rect.size.y)))
								tiled_tex = ImageTexture.create_from_image(sub)
						var tsz: Vector2 = tiled_tex.get_size() * sc.abs()
						var tr := TextureRect.new()
						tr.texture = tiled_tex
						tr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
						tr.stretch_mode = TextureRect.STRETCH_TILE
						tr.size = tsz
						tr.position = pos - tsz * 0.5
						tr.rotation = rot_rad
						tr.flip_h = bool(it.get("flip_h", false))
						tr.flip_v = bool(it.get("flip_v", false))
						tr.z_index = z_val
						tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
						_world_geometry.add_child(tr)
						var tr_ext: Vector2 = tsz * 0.5 if is_zero_approx(rot_rad) else Vector2(tsz.length() * 0.5, tsz.length() * 0.5)
						var tr_world_r := Rect2(pos - tr_ext, tr_ext * 2.0)
						_static_map_visuals.append({"node": tr, "rect": tr_world_r})
						if is_actual_water:
							var wov := AnimatedWaterOverlay.new()
							wov.setup_overlay(Rect2(Vector2.ZERO, tsz))
							wov.position = pos - tsz * 0.5
							wov.rotation = rot_rad
							wov.z_index = z_val
							_world_geometry.add_child(wov)
							_static_map_visuals.append({"node": wov, "rect": tr_world_r})
					else:
						var sp := Sprite2D.new()
						sp.texture = tex
						if has_reg:
							sp.region_enabled = true
							sp.region_rect = reg_rect
						sp.position = pos
						sp.scale = sc
						sp.rotation = rot_rad
						sp.flip_h = bool(it.get("flip_h", false))
						sp.flip_v = bool(it.get("flip_v", false))
						sp.z_index = z_val
						_world_geometry.add_child(sp)
						var sp_sz: Vector2 = (reg_rect.size if has_reg else tex.get_size()) * sc.abs()
						var sp_ext: Vector2 = sp_sz * 0.5 if is_zero_approx(rot_rad) else Vector2(sp_sz.length() * 0.5, sp_sz.length() * 0.5)
						var sp_world_r := Rect2(pos - sp_ext, sp_ext * 2.0)
						_static_map_visuals.append({"node": sp, "rect": sp_world_r})
						if is_actual_water:
							var wov := AnimatedWaterOverlay.new()
							wov.setup_overlay(Rect2(-sp_sz * 0.5, sp_sz))
							wov.position = pos
							wov.rotation = rot_rad
							wov.z_index = z_val
							_world_geometry.add_child(wov)
							_static_map_visuals.append({"node": wov, "rect": sp_world_r})

		if bool(it.get("has_col", true)):
			var is_ow: bool = bool(it.get("col_oneway", false))
			var ctype: String = str(it.get("col_type", "box"))
			var cradius: float = float(it.get("col_corner_radius", 0.0))
			if ctype == "curve" or cradius > 0.5 or not is_zero_approx(rot_rad):
				var world_poly: PackedVector2Array = LevelDesignerPanel.build_collider_polygon(it)
				var pieces: Array[PackedVector2Array] = LevelDesignerPanel.sanitize_solid_polygon(world_poly)
				if not pieces.is_empty():
					var pbody := StaticBody2D.new()
					pbody.collision_layer = 1
					pbody.collision_mask = 0
					if is_ow:
						pbody.add_to_group("oneway_platforms")
					elif is_ramp_item:
						pbody.physics_material_override = _get_slippery_ramp_material()
						pbody.add_to_group("slippery_ramps")
					for piece in pieces:
						var cpoly := CollisionPolygon2D.new()
						cpoly.build_mode = CollisionPolygon2D.BUILD_SOLIDS
						cpoly.polygon = piece
						if is_ow:
							cpoly.one_way_collision = true
							cpoly.one_way_collision_margin = maxf(4.0, 10.0 * entity_scale)
						pbody.add_child(cpoly)
					_world_geometry.add_child(pbody)
					if is_ow:
						var min_x: float = INF
						var max_x: float = -INF
						var min_y: float = INF
						for wp in world_poly:
							min_x = minf(min_x, wp.x)
							max_x = maxf(max_x, wp.x)
							min_y = minf(min_y, wp.y)
						if max_x > min_x + 8.0 * entity_scale:
							_oneway_segments.append({"x0": min_x, "x1": max_x, "y": min_y})
					else:
						_solid_polygons.append(world_poly)
			else:
				var cw: float = maxf(8.0, float(it.get("col_w", 64.0)))
				var ch: float = maxf(8.0, float(it.get("col_h", 64.0)))
				var c_ctr := pos + Vector2(float(it.get("col_ox", 0.0)), float(it.get("col_oy", 0.0)))
				var c_rect := Rect2(c_ctr - Vector2(cw, ch) * 0.5, Vector2(cw, ch))
				if is_ow:
					_oneway_segments.append({"x0": c_rect.position.x, "x1": c_rect.end.x, "y": c_rect.position.y})
				else:
					_static_platform_rects.append(c_rect)
				var body := StaticBody2D.new()
				body.position = c_ctr
				body.collision_layer = 1
				body.collision_mask = 0
				if is_ow:
					body.add_to_group("oneway_platforms")
				elif is_ramp_item:
					body.physics_material_override = _get_slippery_ramp_material()
					body.add_to_group("slippery_ramps")
				var col := CollisionShape2D.new()
				var shape := RectangleShape2D.new()
				shape.size = Vector2(cw, ch)
				col.shape = shape
				if is_ow:
					col.one_way_collision = true
					col.one_way_collision_margin = maxf(4.0, 10.0 * entity_scale)
				body.add_child(col)
				_world_geometry.add_child(body)

	var custom_spawns: Array = data.get("spawn_points", []) as Array
	if not custom_spawns.is_empty():
		_spawn_points.clear()
		for sp_raw in custom_spawns:
			if sp_raw is Array and (sp_raw as Array).size() >= 2:
				_spawn_points.append(Vector2(float(sp_raw[0]), float(sp_raw[1])))
	else:
		_spawn_points = [
			Vector2(arena_width * 0.14, arena_height * 0.65),
			Vector2(arena_width * 0.86, arena_height * 0.65),
			Vector2(arena_width * 0.32, arena_height * 0.45),
			Vector2(arena_width * 0.68, arena_height * 0.45),
			Vector2(arena_width * 0.50, arena_height * 0.55),
			Vector2(arena_width * 0.22, arena_height * 0.30),
			Vector2(arena_width * 0.78, arena_height * 0.30),
			Vector2(arena_width * 0.50, arena_height * 0.25),
		]
	_build_custom_marker_arrays(data)

	for wk_raw in (data.get("walkable_spots", []) as Array):
		if wk_raw is Array and (wk_raw as Array).size() >= 2:
			_organic_walkable_spots.append(Vector2(float(wk_raw[0]), float(wk_raw[1])))

	for raw_wp in (data.get("water_pools", []) as Array):
		var wp := raw_wp as Dictionary
		var wrect := Rect2(float(wp.get("x", 0.0)), float(wp.get("y", 0.0)), float(wp.get("w", 400.0)), float(wp.get("h", 200.0)))
		var wz := WaterPoolZone.new()
		wz.setup_pool(wrect, not has_water_sprite)
		wz.z_index = 1
		_world_geometry.add_child(wz)

	if (data.get("crystals", []) as Array).size() > 0 or bool(data.get("use_organic_shader", false)):
		var atm := OrganicMapAtmosphere.new()
		atm.setup_atmosphere(data)
		atm.z_index = 4
		_world_geometry.add_child(atm)


func _build_map_background() -> void:
	_add_void_backdrop()
	var bg_sprite := Sprite2D.new()
	bg_sprite.name = "ArenaBackground"
	var map_id: int = NetworkManager.selected_map_id
	var custom_bg := _load_tex_safe("res://assets/tilemaps/bg_map_%d.png" % map_id)
	bg_sprite.texture = custom_bg if custom_bg != null else TEX_BG_BUNKER
	bg_sprite.centered = false
	bg_sprite.region_enabled = true
	bg_sprite.region_rect = Rect2(0, 0, arena_width, arena_height)
	bg_sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	bg_sprite.z_index = -10
	_world_geometry.add_child(bg_sprite)
	_add_background_edge_fade(-9, 0.085, 0.50)


func _build_map_scenery() -> void:
	_scenery_movers.clear()
	var map_id: int = NetworkManager.selected_map_id
	if map_id == 11:
		# Lunar Station: ringed planet, moons, and roaming asteroid stones
		var p1 := MapSceneryProp.new()
		p1.kind = "planet_ringed"
		p1.position = Vector2(540, 280)
		p1.z_index = -6
		_world_geometry.add_child(p1)
		var p2 := MapSceneryProp.new()
		p2.kind = "planet_red"
		p2.position = Vector2(1740, 340)
		p2.z_index = -6
		_world_geometry.add_child(p2)
		for i in range(12):
			var ast := MapSceneryProp.new()
			ast.kind = "asteroid"
			ast.position = Vector2(randf_range(120, arena_width - 120), randf_range(120, arena_height - 120))
			ast.scale = Vector2.ONE * randf_range(0.65, 1.45)
			ast.z_index = -5
			_world_geometry.add_child(ast)
			_scenery_movers.append({"node": ast, "vel": Vector2(randf_range(-28, 28), randf_range(-16, 16)), "spin": randf_range(-0.6, 0.6)})
	elif map_id in [5, 12]:
		# Jungle Cliff & Soarin Islands: palm trees, bushes & drifting clouds
		var tree_spots: Array = [Vector2(520, 840), Vector2(3840, 840), Vector2(2240, 1720), Vector2(800, 1840)] if map_id == 12 else [Vector2(560, 1880), Vector2(3880, 1880), Vector2(1120, 1040), Vector2(3320, 1040)]
		for tp in tree_spots:
			var tree := MapSceneryProp.new()
			tree.kind = "palm_tree"
			tree.position = tp
			tree.z_index = -4
			_world_geometry.add_child(tree)
		if map_id == 5:
			for i in range(10):
				var cl := MapSceneryProp.new()
				cl.kind = "cloud"
				cl.position = Vector2(randf_range(150, arena_width - 150), randf_range(140, arena_height * 0.55))
				cl.z_index = -7
				_world_geometry.add_child(cl)
				_scenery_movers.append({"node": cl, "vel": Vector2(randf_range(12, 26), 0.0), "spin": 0.0})
	elif map_id == 7:
		# Snow Blind: snowy pines + falling snowflakes
		for tp in [Vector2(600, 960), Vector2(3840, 960), Vector2(1240, 1680), Vector2(3240, 1680)]:
			var pine := MapSceneryProp.new()
			pine.kind = "snow_pine"
			pine.position = tp
			pine.z_index = -4
			_world_geometry.add_child(pine)
		for i in range(36):
			var flk := MapSceneryProp.new()
			flk.kind = "snowflake"
			flk.position = Vector2(randf_range(60, arena_width - 60), randf_range(60, arena_height - 60))
			flk.z_index = -3
			_world_geometry.add_child(flk)
			_scenery_movers.append({"node": flk, "vel": Vector2(randf_range(-10, 14), randf_range(28, 52)), "spin": 0.4})
	elif map_id in [3, 6]:
		# Catacombs & Pharaoh Pyramid: glowing wall torches
		var sc: float = 2.0 if map_id == 3 else 1.0
		for tp in [Vector2(420, 420), Vector2(1820, 420), Vector2(1120, 520), Vector2(420, 900), Vector2(1820, 900)]:
			var torch := MapSceneryProp.new()
			torch.kind = "torch"
			torch.position = tp * sc
			torch.z_index = -4
			_world_geometry.add_child(torch)


func _build_map_geometry() -> void:
	# Shared Outer Perimeter
	_add_platform(Rect2(0, 0, arena_width, 48), 0)
	_add_platform(Rect2(0, arena_height - 64, arena_width, 64), 1)
	_add_platform(Rect2(0, 48, 48, arena_height - 112), 0)
	_add_platform(Rect2(arena_width - 48, 48, 48, arena_height - 112), 0)

	match NetworkManager.selected_map_id:
		1:
			# Map 1: Factory Ruins (tall industrial smokestacks + catwalks + smelter deck)
			_spawn_points = [
				Vector2(200, 1060), Vector2(2040, 1060),
				Vector2(420, 490), Vector2(1820, 490),
				Vector2(1120, 250), Vector2(1120, 810)
			]
			_add_platform(Rect2(140, 910, 280, 32), 2)
			_add_platform(Rect2(1820, 910, 280, 32), 2)
			_add_platform(Rect2(620, 680, 72, 504), 0)   # Left smokestack tower
			_add_platform(Rect2(1548, 680, 72, 504), 0)  # Right smokestack tower
			_add_platform(Rect2(840, 890, 560, 40), 1)   # Smelter deck
			_add_platform(Rect2(240, 560, 380, 34), 1)   # West catwalk
			_add_platform(Rect2(1620, 560, 380, 34), 1)  # East catwalk
			_add_platform(Rect2(860, 340, 520, 34), 2)   # Overhead crane bridge
			_add_platform(Rect2(960, 560, 320, 32), 3)   # Center platform
			_add_swinging_platform(Vector2(610, 48), 290.0, Vector2(180, 26), 0.34, 1.35, 0.0, true, 1)
			_add_swinging_platform(Vector2(1630, 48), 290.0, Vector2(180, 26), 0.34, 1.35, 1.8, true, 1)
		2:
			# Map 2: Desert Outpost (twin sandstone watchtowers + canyon bridge)
			_spawn_points = [
				Vector2(240, 1060), Vector2(2000, 1060),
				Vector2(360, 370), Vector2(1880, 370),
				Vector2(1120, 420), Vector2(1120, 920)
			]
			_add_platform(Rect2(280, 760, 56, 424), 0)   # West watchtower pillar
			_add_platform(Rect2(1904, 760, 56, 424), 0)  # East watchtower pillar
			_add_platform(Rect2(180, 440, 360, 36), 1)   # West turret roof
			_add_platform(Rect2(1700, 440, 360, 36), 1)  # East turret roof
			_add_platform(Rect2(440, 890, 340, 32), 2)
			_add_platform(Rect2(1460, 890, 340, 32), 2)
			_add_platform(Rect2(880, 980, 480, 48), 3)   # Canyon bunker cover
			_add_platform(Rect2(760, 510, 720, 36), 1)   # High canyon bridge
			_add_platform(Rect2(1070, 360, 100, 150), 0) # Bridge obelisk
		0:
			# Map 0: Bunker Base
			_add_platform(Rect2(120, 960, 320, 36), 1)
			_add_platform(Rect2(1800, 960, 320, 36), 1)
			_add_platform(Rect2(580, 960, 64, 224), 3)
			_add_platform(Rect2(1596, 960, 64, 224), 3)
			_add_platform(Rect2(960, 1020, 320, 48), 1)
			_add_platform(Rect2(800, 740, 640, 38), 1)
			_add_platform(Rect2(800, 635, 34, 105), 3)
			_add_platform(Rect2(1406, 635, 34, 105), 3)
			_add_platform(Rect2(340, 720, 280, 32), 2)
			_add_platform(Rect2(1620, 720, 280, 32), 2)
			_add_platform(Rect2(240, 440, 420, 34), 1)
			_add_platform(Rect2(1580, 440, 420, 34), 1)
			_add_platform(Rect2(880, 310, 480, 34), 1)
			_add_platform(Rect2(710, 210, 44, 260), 0)
			_add_platform(Rect2(1486, 210, 44, 260), 0)
			_add_swinging_platform(Vector2(480, 48), 260.0, Vector2(160, 24), 0.35, 1.4, 0.0, true, 1)
			_add_swinging_platform(Vector2(1760, 48), 260.0, Vector2(160, 24), 0.35, 1.4, 2.0, true, 1)
		3:
			# Map 3: Catacombs Maze (DOUBLE SIZE 4480x2496)
			_spawn_points = [
				Vector2(440, 1240), Vector2(4040, 1240),
				Vector2(840, 480), Vector2(3640, 480),
				Vector2(840, 2040), Vector2(3640, 2040)
			]
			_add_platform_2x(Rect2(240, 260, 720, 36), 0)
			_add_platform_2x(Rect2(1280, 260, 720, 36), 0)
			_add_platform_2x(Rect2(240, 960, 720, 36), 0)
			_add_platform_2x(Rect2(1280, 960, 720, 36), 0)
			_add_platform_2x(Rect2(440, 480, 420, 34), 1)
			_add_platform_2x(Rect2(1380, 480, 420, 34), 1)
			_add_platform_2x(Rect2(440, 740, 420, 34), 1)
			_add_platform_2x(Rect2(1380, 740, 420, 34), 1)
			_add_platform_2x(Rect2(980, 600, 280, 40), 3)
			_add_platform_2x(Rect2(820, 296, 36, 184), 2)
			_add_platform_2x(Rect2(1384, 296, 36, 184), 2)
			_add_platform_2x(Rect2(820, 774, 36, 186), 2)
			_add_platform_2x(Rect2(1384, 774, 36, 186), 2)
			_add_platform(Rect2(180, 1180, 420, 42), 1)
			_add_platform(Rect2(3880, 1180, 420, 42), 1)
			_add_platform(Rect2(1980, 560, 520, 42), 3)
			_add_platform(Rect2(1980, 1860, 520, 42), 3)
			_add_platform(Rect2(1280, 1220, 380, 40), 2)
			_add_platform(Rect2(2820, 1220, 380, 40), 2)
			_add_swinging_platform(Vector2(1120, 48), 360.0, Vector2(220, 28), 0.35, 1.35, 0.0, true, 1)
			_add_swinging_platform(Vector2(2240, 48), 640.0, Vector2(260, 30), 0.42, 1.2, 1.4, true, 3)
			_add_swinging_platform(Vector2(3360, 48), 360.0, Vector2(220, 28), 0.35, 1.35, 2.8, true, 1)
		4:
			# Map 4: Outpost Towers (3 top steel watchtowers + cavern tunnels)
			_spawn_points = [
				Vector2(220, 1040), Vector2(2020, 1040),
				Vector2(660, 360), Vector2(1580, 360),
				Vector2(1120, 260), Vector2(1120, 880)
			]
			_add_platform(Rect2(560, 420, 240, 36), 1)
			_add_platform(Rect2(1440, 420, 240, 36), 1)
			_add_platform(Rect2(980, 320, 280, 36), 1)
			_add_platform(Rect2(560, 456, 38, 220), 0)
			_add_platform(Rect2(1642, 456, 38, 220), 0)
			_add_platform(Rect2(240, 740, 440, 36), 2)
			_add_platform(Rect2(1560, 740, 440, 36), 2)
			_add_platform(Rect2(860, 660, 520, 40), 3)
			_add_platform(Rect2(740, 960, 760, 36), 1)
			# 20 extra open-access tactical cover walls & short barriers for Outpost Towers (never sealing any room)
			_add_platform(Rect2(140, 500, 160, 32), 1)
			_add_platform(Rect2(1940, 500, 160, 32), 1)
			_add_platform(Rect2(360, 860, 36, 72), 0)
			_add_platform(Rect2(1844, 860, 36, 72), 0)
			_add_platform(Rect2(580, 1110, 36, 68), 0)
			_add_platform(Rect2(1624, 1110, 36, 68), 0)
			_add_platform(Rect2(880, 1110, 36, 68), 0)
			_add_platform(Rect2(1324, 1110, 36, 68), 0)
			_add_platform(Rect2(320, 620, 36, 68), 0)
			_add_platform(Rect2(1884, 620, 36, 68), 0)
			_add_platform(Rect2(760, 520, 36, 72), 0)
			_add_platform(Rect2(1444, 520, 36, 72), 0)
			_add_platform(Rect2(900, 780, 36, 72), 0)
			_add_platform(Rect2(1304, 780, 36, 72), 0)
			_add_platform(Rect2(1010, 490, 220, 32), 2)
			_add_platform(Rect2(420, 240, 180, 32), 1)
			_add_platform(Rect2(1640, 240, 180, 32), 1)
			_add_platform(Rect2(760, 190, 36, 72), 0)
			_add_platform(Rect2(1444, 190, 36, 72), 0)
			_add_platform(Rect2(1102, 540, 36, 72), 0)
		5:
			# Map 5: Soarin Islands (DOUBLE SIZE 4480x2496)
			_spawn_points = [
				Vector2(520, 1760), Vector2(3960, 1760),
				Vector2(1120, 920), Vector2(3360, 920),
				Vector2(2240, 520), Vector2(2240, 1480)
			]
			_add_platform_2x(Rect2(140, 940, 320, 44), 2)
			_add_platform_2x(Rect2(1780, 940, 320, 44), 2)
			_add_platform_2x(Rect2(420, 520, 340, 40), 1)
			_add_platform_2x(Rect2(1480, 520, 340, 40), 1)
			_add_platform_2x(Rect2(920, 320, 400, 38), 1)
			_add_platform_2x(Rect2(880, 800, 480, 44), 3)
			_add_platform_2x(Rect2(620, 1020, 260, 34), 2)
			_add_platform_2x(Rect2(1360, 1020, 260, 34), 2)
			# Extra floating islands & sky bridges for 4480x2496 scale
			_add_platform(Rect2(240, 680, 460, 46), 2)
			_add_platform(Rect2(3780, 680, 460, 46), 2)
			_add_platform(Rect2(460, 1420, 480, 44), 1)
			_add_platform(Rect2(3540, 1420, 480, 44), 1)
			_add_platform(Rect2(1320, 1280, 380, 42), 3)
			_add_platform(Rect2(2780, 1280, 380, 42), 3)
			_add_platform(Rect2(1040, 520, 420, 40), 1)
			_add_platform(Rect2(3020, 520, 420, 40), 1)
			_add_platform(Rect2(1980, 2140, 520, 48), 2)
			_add_swinging_platform(Vector2(1400, 48), 390.0, Vector2(240, 28), 0.45, 1.25, 0.4, false, 2)
			_add_swinging_platform(Vector2(2240, 48), 960.0, Vector2(260, 30), 0.36, 1.05, 1.8, false, 1)
			_add_swinging_platform(Vector2(3080, 48), 390.0, Vector2(240, 28), 0.45, 1.25, 3.1, false, 2)
		6:
			# Map 6: Pharaoh Pyramid (stepped desert pyramid + inner chambers)
			_spawn_points = [
				Vector2(180, 1060), Vector2(2060, 1060),
				Vector2(520, 620), Vector2(1720, 620),
				Vector2(1120, 220), Vector2(1120, 880)
			]
			_add_platform(Rect2(340, 960, 1560, 40), 2)
			_add_platform(Rect2(520, 740, 1200, 38), 1)
			_add_platform(Rect2(720, 520, 800, 36), 1)
			_add_platform(Rect2(940, 300, 360, 36), 3)
			_add_platform(Rect2(1090, 556, 60, 184), 0)
			_add_platform(Rect2(680, 778, 44, 182), 0)
			_add_platform(Rect2(1516, 778, 44, 182), 0)
		7:
			# Map 7: Snow Blind (DOUBLE SIZE 4480x2496)
			_spawn_points = [
				Vector2(440, 2120), Vector2(4040, 2120),
				Vector2(720, 840), Vector2(3760, 840),
				Vector2(2240, 920), Vector2(2240, 1880)
			]
			_add_platform_2x(Rect2(160, 480, 420, 38), 1)
			_add_platform_2x(Rect2(1660, 480, 420, 38), 1)
			_add_platform_2x(Rect2(160, 320, 48, 160), 0)
			_add_platform_2x(Rect2(2032, 320, 48, 160), 0)
			_add_platform_2x(Rect2(760, 520, 720, 40), 2)
			_add_platform_2x(Rect2(440, 840, 440, 36), 3)
			_add_platform_2x(Rect2(1360, 840, 440, 36), 3)
			_add_platform_2x(Rect2(960, 1000, 320, 40), 1)
			_add_platform(Rect2(240, 1480, 480, 44), 2)
			_add_platform(Rect2(3760, 1480, 480, 44), 2)
			_add_platform(Rect2(1180, 1340, 460, 42), 1)
			_add_platform(Rect2(2840, 1340, 460, 42), 1)
			_add_platform(Rect2(1960, 560, 560, 44), 3)
			_add_platform(Rect2(1980, 1620, 520, 42), 2)
			_add_swinging_platform(Vector2(1500, 48), 540.0, Vector2(230, 28), 0.38, 1.3, 0.2, true, 1)
			_add_swinging_platform(Vector2(2980, 48), 540.0, Vector2(230, 28), 0.38, 1.3, 2.5, true, 1)
		8:
			# Map 8: Substructure (underground industrial shafts & steel walkways)
			_spawn_points = [
				Vector2(220, 1040), Vector2(2020, 1040),
				Vector2(420, 320), Vector2(1820, 320),
				Vector2(1120, 320), Vector2(1120, 820)
			]
			_add_platform(Rect2(220, 380, 560, 32), 1)
			_add_platform(Rect2(1460, 380, 560, 32), 1)
			_add_platform(Rect2(920, 380, 400, 32), 2)
			_add_platform(Rect2(740, 412, 40, 320), 0)
			_add_platform(Rect2(1460, 412, 40, 320), 0)
			_add_platform(Rect2(260, 732, 520, 34), 1)
			_add_platform(Rect2(1460, 732, 520, 34), 1)
			_add_platform(Rect2(900, 880, 440, 38), 3)
		9:
			# Map 9: High Tower (twin side fortresses + tall central spire)
			_spawn_points = [
				Vector2(220, 1040), Vector2(2020, 1040),
				Vector2(300, 360), Vector2(1940, 360),
				Vector2(1120, 220), Vector2(1120, 760)
			]
			_add_platform(Rect2(140, 420, 340, 36), 1)
			_add_platform(Rect2(1760, 420, 340, 36), 1)
			_add_platform(Rect2(440, 456, 44, 340), 0)
			_add_platform(Rect2(1756, 456, 44, 340), 0)
			_add_platform(Rect2(1070, 300, 100, 560), 0)
			_add_platform(Rect2(900, 280, 440, 34), 3)
			_add_platform(Rect2(680, 620, 280, 32), 2)
			_add_platform(Rect2(1280, 620, 280, 32), 2)
			_add_platform(Rect2(880, 960, 480, 38), 1)
		10:
			# Map 10: Ring Arena (circular outer frame + central floating hub)
			_spawn_points = [
				Vector2(260, 620), Vector2(1980, 620),
				Vector2(560, 280), Vector2(1680, 280),
				Vector2(560, 980), Vector2(1680, 980)
			]
			_add_platform(Rect2(480, 260, 1280, 36), 0)
			_add_platform(Rect2(480, 980, 1280, 36), 0)
			_add_platform(Rect2(240, 460, 38, 360), 0)
			_add_platform(Rect2(1962, 460, 38, 360), 0)
			_add_platform(Rect2(920, 600, 400, 44), 3)
			_add_platform(Rect2(560, 620, 220, 32), 2)
			_add_platform(Rect2(1460, 620, 220, 32), 2)
		11:
			# Map 11: Lunar Station (DOUBLE SIZE 4480x2496)
			_spawn_points = [
				Vector2(440, 1240), Vector2(4040, 1240),
				Vector2(2240, 440), Vector2(2240, 2040),
				Vector2(1240, 920), Vector2(3240, 1560)
			]
			_add_platform_2x(Rect2(340, 620, 1560, 36), 1)
			_add_platform_2x(Rect2(1096, 200, 48, 840), 0)
			_add_platform_2x(Rect2(580, 380, 320, 32), 2)
			_add_platform_2x(Rect2(1340, 380, 320, 32), 2)
			_add_platform_2x(Rect2(580, 860, 320, 32), 2)
			_add_platform_2x(Rect2(1340, 860, 320, 32), 2)
			_add_platform(Rect2(160, 740, 460, 42), 1)
			_add_platform(Rect2(3860, 740, 460, 42), 1)
			_add_platform(Rect2(160, 1740, 460, 42), 1)
			_add_platform(Rect2(3860, 1740, 460, 42), 1)
			_add_platform(Rect2(1940, 420, 600, 42), 3)
			_add_platform(Rect2(1940, 2060, 600, 42), 3)
			_add_swinging_platform(Vector2(1300, 48), 520.0, Vector2(240, 28), 0.34, 1.15, 0.0, true, 2)
			_add_swinging_platform(Vector2(3180, 48), 520.0, Vector2(240, 28), 0.34, 1.15, 2.2, true, 2)
		12:
			# Map 12: Jungle Cliff (DOUBLE SIZE 4480x2496)
			_spawn_points = [
				Vector2(440, 720), Vector2(4040, 720),
				Vector2(840, 1760), Vector2(3640, 1760),
				Vector2(2240, 960), Vector2(2240, 2080)
			]
			_add_platform_2x(Rect2(120, 420, 460, 44), 2)
			_add_platform_2x(Rect2(1660, 420, 460, 44), 2)
			_add_platform_2x(Rect2(540, 464, 44, 420), 0)
			_add_platform_2x(Rect2(1656, 464, 44, 420), 0)
			_add_platform_2x(Rect2(780, 540, 680, 34), 1)
			_add_platform_2x(Rect2(240, 920, 300, 36), 1)
			_add_platform_2x(Rect2(1700, 920, 300, 36), 1)
			_add_platform_2x(Rect2(880, 860, 480, 38), 3)
			_add_platform(Rect2(1260, 560, 520, 44), 2)
			_add_platform(Rect2(2700, 560, 520, 44), 2)
			_add_platform(Rect2(220, 1340, 480, 42), 1)
			_add_platform(Rect2(3780, 1340, 480, 42), 1)
			_add_platform(Rect2(1280, 1460, 480, 42), 3)
			_add_platform(Rect2(2720, 1460, 480, 42), 3)
			_add_platform(Rect2(1980, 2140, 520, 46), 1)
			_add_swinging_platform(Vector2(1500, 48), 400.0, Vector2(230, 28), 0.44, 1.3, 0.5, false, 2)
			_add_swinging_platform(Vector2(2240, 48), 640.0, Vector2(250, 30), 0.38, 1.15, 1.9, false, 3)
			_add_swinging_platform(Vector2(2980, 48), 400.0, Vector2(230, 28), 0.44, 1.3, 3.3, false, 2)


func _add_platform_2x(rect: Rect2, tile_idx: int) -> void:
	_add_platform(Rect2(rect.position * 2.0, rect.size * 2.0), tile_idx)


func _add_swinging_platform(anchor: Vector2, rope_len: float, plat_size: Vector2, amp: float, spd: float, phase: float, is_chain: bool, tile_idx: int) -> void:
	if _export_capture_mode:
		return
	var sw := SwingingPlatform.new()
	sw.anchor_pos = anchor
	sw.rope_length = rope_len
	sw.plat_size = plat_size
	sw.swing_amp = amp
	sw.swing_speed = spd
	sw.phase = phase
	sw.is_chain = is_chain
	sw.tile_tex = _tile_textures[clampi(tile_idx, 0, _tile_textures.size() - 1)]
	_world_geometry.add_child(sw)


func _add_platform(rect: Rect2, tile_idx: int) -> void:
	if _export_capture_mode:
		_captured_platforms.append({"rect": rect, "tile_idx": tile_idx})
		return
	_static_platform_rects.append(rect)
	var body := StaticBody2D.new()
	body.position = rect.position
	body.collision_layer = 1
	body.collision_mask = 0

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	col.position = rect.size * 0.5
	body.add_child(col)

	var tex_rect := TextureRect.new()
	tex_rect.texture = _tile_textures[clampi(tile_idx, 0, _tile_textures.size() - 1)]
	tex_rect.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	tex_rect.stretch_mode = TextureRect.STRETCH_TILE
	var cols: int = maxi(1, int(round(rect.size.x / 32.0)))
	var rows: int = maxi(1, int(round(rect.size.y / 32.0)))
	var snapped_sz := Vector2(float(cols) * 32.0, float(rows) * 32.0)
	tex_rect.size = snapped_sz
	tex_rect.scale = Vector2(rect.size.x / snapped_sz.x, rect.size.y / snapped_sz.y)
	tex_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(tex_rect)

	_world_geometry.add_child(body)


func _is_point_in_solid(pt: Vector2) -> bool:
	for poly in _solid_polygons:
		if Geometry2D.is_point_in_polygon(pt, poly):
			return true
	return false


func _snap_floor_y_at(clamped_x: float, raw_y: float) -> float:
	if _is_organic_map or not _solid_polygons.is_empty():
		var best_y: float = arena_height - 96.0 * entity_scale
		var found_y: bool = false
		var min_y: float = raw_y - 24.0 * entity_scale
		var probe_up: float = 14.0 * entity_scale
		var ow_pad: float = 14.0 * entity_scale
		for poly in _solid_polygons:
			var n: int = poly.size()
			for i in range(n):
				var a: Vector2 = poly[i]
				var b: Vector2 = poly[(i + 1) % n]
				var dx: float = b.x - a.x
				if absf(dx) <= 1.0:
					continue
				if (a.x <= clamped_x and b.x >= clamped_x) or (b.x <= clamped_x and a.x >= clamped_x):
					var hit_y: float = a.y + ((clamped_x - a.x) / dx) * (b.y - a.y)
					if hit_y >= min_y and (not found_y or hit_y < best_y):
						if not _is_point_in_solid(Vector2(clamped_x, hit_y - probe_up)):
							best_y = hit_y
							found_y = true
		for ow in _oneway_segments:
			var x0: float = float(ow["x0"])
			var x1: float = float(ow["x1"])
			var oy: float = float(ow["y"])
			if clamped_x >= x0 + ow_pad and clamped_x <= x1 - ow_pad and oy >= min_y:
				if not found_y or oy < best_y:
					if not _is_point_in_solid(Vector2(clamped_x, oy - probe_up)):
						best_y = oy
						found_y = true
		if found_y or _is_organic_map:
			return best_y if found_y else -1.0

	var best_y: float = arena_height - 64.0 * entity_scale
	for rect in _static_platform_rects:
		# Skip ceiling and vertical walls/pillars
		if rect.position.y <= 10.0 or rect.size.x <= 64.0:
			continue
		if rect.size.y > 120.0 and rect.position.y < arena_height - 160.0:
			continue
		if clamped_x >= rect.position.x + 22.0 * entity_scale and clamped_x <= rect.end.x - 22.0 * entity_scale:
			if rect.position.y >= raw_y - 24.0 * entity_scale and rect.position.y < best_y:
				best_y = rect.position.y
	return best_y


func _is_spot_clear(pos: Vector2, half_w: float, half_h: float, avoid_items: bool) -> bool:
	var item_rect := Rect2(pos.x - half_w, pos.y - half_h + 2.0 * entity_scale, half_w * 2.0, maxf(2.0, half_h * 2.0 - 4.0 * entity_scale))
	if _is_organic_map or not _solid_polygons.is_empty():
		var inner_y: float = maxf(2.0, half_h - 3.0 * entity_scale)
		for check_pt in [
			pos,
			pos + Vector2(-half_w, -inner_y),
			pos + Vector2(half_w, -inner_y),
			pos + Vector2(-half_w, inner_y),
			pos + Vector2(half_w, inner_y),
			pos + Vector2(0.0, -inner_y),
			pos + Vector2(0.0, inner_y),
			pos + Vector2(-half_w, 0.0),
			pos + Vector2(half_w, 0.0)
		]:
			if _is_point_in_solid(check_pt):
				return false
	for rect in _static_platform_rects:
		if rect.intersects(item_rect):
			return false
	if avoid_items:
		var es: float = entity_scale
		for inter in _interactables:
			if not is_instance_valid(inter):
				continue
			if "fan_pos" in inter:
				if (inter.get("fan_pos") as Vector2).distance_to(pos) < 95.0 * es:
					return false
				if "button_pos" in inter and (inter.get("button_pos") as Vector2).distance_to(pos) < 76.0 * es:
					return false
			elif "door_pos" in inter:
				if (inter.get("door_pos") as Vector2).distance_to(pos) < 90.0 * es:
					return false
				if "button_pos" in inter and (inter.get("button_pos") as Vector2).distance_to(pos) < 76.0 * es:
					return false
			elif "trap_pos" in inter:
				if (inter.get("trap_pos") as Vector2).distance_to(pos) < 90.0 * es:
					return false
				if "button_pos" in inter and (inter.get("button_pos") as Vector2).distance_to(pos) < 76.0 * es:
					return false
			elif inter.global_position.distance_to(pos) < 85.0 * es:
				return false
		for ce in _crate_nodes:
			var a: Node2D = ce.get("area") as Node2D
			if is_instance_valid(a) and a.global_position.distance_to(pos) < 88.0 * es:
				return false
		for up in _ult_pickups:
			if is_instance_valid(up) and up.position.distance_to(pos) < 62.0 * es:
				return false
		for sp in _spawn_points:
			if sp.distance_to(pos) < 100.0 * es:
				return false
		for p in NetworkManager.get_players_cached():
			if is_instance_valid(p) and (not p.has_method("is_alive") or p.is_alive()):
				if (p as Node2D).global_position.distance_to(pos) < 88.0 * es:
					return false
	return true


func _pick_organic_spot(preferred: Vector2, half_h: float, avoid_items: bool) -> Vector2:
	if _organic_walkable_spots.is_empty():
		return preferred
	var sorted_spots: Array[Vector2] = _organic_walkable_spots.duplicate()
	sorted_spots.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.distance_squared_to(preferred) < b.distance_squared_to(preferred))
	var hw: float = 28.0 * entity_scale
	var probe_off: float = 12.0 * entity_scale
	for sp in sorted_spots:
		var fy: float = _snap_floor_y_at(sp.x, sp.y - probe_off)
		if fy < 0.0:
			continue
		var cand := Vector2(sp.x, fy - half_h)
		if _is_spot_clear(cand, hw, half_h, avoid_items):
			return cand
	for sp in sorted_spots:
		var fy2: float = _snap_floor_y_at(sp.x, sp.y - probe_off)
		if fy2 >= 0.0:
			var cand2 := Vector2(sp.x, fy2 - half_h)
			if not _is_point_in_solid(cand2):
				return cand2
	return sorted_spots[0]


func _pick_random_organic_spot(half_h: float, avoid_items: bool = true) -> Vector2:
	if _organic_walkable_spots.is_empty():
		return _snap_to_floor(Vector2(arena_width * 0.5, arena_height * 0.5), half_h, avoid_items)
	var shuffled: Array[Vector2] = _organic_walkable_spots.duplicate()
	shuffled.shuffle()
	var hw: float = 24.0 * entity_scale
	var probe_off: float = 12.0 * entity_scale
	for sp in shuffled:
		var fy: float = _snap_floor_y_at(sp.x, sp.y - probe_off)
		if fy < 0.0:
			continue
		var cand := Vector2(sp.x, fy - half_h)
		if _is_spot_clear(cand, hw, half_h, avoid_items):
			return cand
	var fb: Vector2 = shuffled[0]
	var fby: float = _snap_floor_y_at(fb.x, fb.y - probe_off)
	return Vector2(fb.x, (fby - half_h) if fby >= 0.0 else fb.y)


func _snap_to_floor(raw_pos: Vector2, half_h: float = 14.0, avoid_items: bool = false) -> Vector2:
	var margin: float = 88.0 * entity_scale
	var hw: float = 28.0 * entity_scale
	var base_x: float = clampf(raw_pos.x, margin, arena_width - margin)
	for off_x in [0.0, 64.0, -64.0, 128.0, -128.0, 192.0, -192.0, 256.0, -256.0, 320.0, -320.0, 400.0, -400.0]:
		var cx: float = clampf(base_x + off_x * entity_scale, margin, arena_width - margin)
		var fy: float = _snap_floor_y_at(cx, raw_pos.y)
		if fy < 0.0:
			continue
		var cand := Vector2(cx, fy - half_h)
		if _is_spot_clear(cand, hw, half_h, avoid_items):
			return cand
	if _is_organic_map or not _organic_walkable_spots.is_empty():
		return _pick_organic_spot(raw_pos, half_h, avoid_items)
	return Vector2(base_x, _snap_floor_y_at(base_x, raw_pos.y) - half_h)


func _snap_to_open_floor(raw_pos: Vector2, half_h: float = 20.0, headroom_h: float = 56.0, avoid_items: bool = true) -> Vector2:
	if _is_organic_map or not _organic_walkable_spots.is_empty():
		return _pick_organic_spot(raw_pos, half_h, avoid_items)
	var base_x: float = clampf(raw_pos.x, 88.0, arena_width - 88.0)
	for off_x in [0.0, 96.0, -96.0, 192.0, -192.0, 288.0, -288.0, 384.0, -384.0, 480.0, -480.0]:
		var cx: float = clampf(base_x + off_x, 88.0, arena_width - 88.0)
		var fy: float = _snap_floor_y_at(cx, raw_pos.y)
		var cand := Vector2(cx, fy - half_h)
		if not _is_spot_clear(cand, 32.0, half_h, avoid_items):
			continue
		var headroom_rect := Rect2(cand.x - 36.0, fy - half_h * 2.0 - headroom_h, 72.0, headroom_h)
		var blocked_above: bool = false
		for rect in _static_platform_rects:
			if rect.intersects(headroom_rect):
				blocked_above = true
				break
		if not blocked_above:
			return cand
	return _snap_to_floor(raw_pos, half_h, avoid_items)


func _build_pickup_crates() -> void:
	var crate_specs: Array[Dictionary] = []
	var es: float = entity_scale
	var use_poly_spots: bool = _is_organic_map or not _organic_walkable_spots.is_empty()
	if NetworkManager.is_agent_clash_mode():
		if _has_custom_throwable_spawns:
			for ti in range(_custom_throwable_spawns.size()):
				crate_specs.append({"pos": _custom_throwable_spawns[ti], "type": "throwable", "val": ti % 7})
		elif use_poly_spots:
			crate_specs = [
				{"pos": Vector2(arena_width * 0.50, arena_height * 0.72), "type": "throwable", "val": 0},
				{"pos": Vector2(arena_width * 0.20, arena_height * 0.26), "type": "throwable", "val": 1},
				{"pos": Vector2(arena_width * 0.80, arena_height * 0.26), "type": "throwable", "val": 2},
				{"pos": Vector2(arena_width * 0.14, arena_height * 0.52), "type": "throwable", "val": 3},
				{"pos": Vector2(arena_width * 0.86, arena_height * 0.52), "type": "throwable", "val": 4},
				{"pos": Vector2(arena_width * 0.28, arena_height * 0.80), "type": "throwable", "val": 0},
				{"pos": Vector2(arena_width * 0.72, arena_height * 0.80), "type": "throwable", "val": 6},
			]
		else:
			crate_specs = [
				{"pos": Vector2(arena_width * 0.50, arena_height - 120.0 * es), "type": "throwable", "val": 0},
				{"pos": Vector2(arena_width * 0.14, arena_height * 0.72), "type": "throwable", "val": 1},
				{"pos": Vector2(arena_width * 0.86, arena_height * 0.72), "type": "throwable", "val": 2},
				{"pos": Vector2(arena_width * 0.22, arena_height * 0.30), "type": "throwable", "val": 3},
				{"pos": Vector2(arena_width * 0.78, arena_height * 0.30), "type": "throwable", "val": 4},
				{"pos": Vector2(arena_width * 0.38, arena_height * 0.52), "type": "throwable", "val": 0},
				{"pos": Vector2(arena_width * 0.62, arena_height * 0.52), "type": "throwable", "val": 6},
			]
		if _has_custom_health_spawns:
			for h_pos in _custom_health_spawns:
				crate_specs.append({"pos": h_pos, "type": "health", "val": 45})
		elif use_poly_spots:
			crate_specs.append({"pos": Vector2(arena_width * 0.50, arena_height * 0.50), "type": "health", "val": 45})
			crate_specs.append({"pos": Vector2(arena_width * 0.50, arena_height * 0.16), "type": "health", "val": 50})
		else:
			crate_specs.append({"pos": Vector2(arena_width * 0.50, arena_height * 0.52), "type": "health", "val": 45})
			crate_specs.append({"pos": Vector2(arena_width * 0.50, arena_height * 0.20), "type": "health", "val": 50})
	else:
		if not NetworkManager.is_gun_master_mode() and not NetworkManager.are_all_guns_blocked():
			var allowed_ws: Array[int] = WeaponData.get_pickup_weapon_ids()
			if _has_custom_weapon_spawns:
				for w_pos in _custom_weapon_spawns:
					var w_id: int = allowed_ws[randi() % allowed_ws.size()]
					crate_specs.append({"pos": w_pos, "type": "weapon", "val": w_id})
			else:
				var w_space := get_world_2d().direct_space_state
				for sp_idx in range(_spawn_points.size()):
					var w_id: int = allowed_ws[randi() % allowed_ws.size()]
					var sp: Vector2 = _spawn_points[sp_idx]
					var off_x: float = (180.0 if (sp_idx % 2 == 0) else -180.0) * es
					var w_pos: Vector2 = sp + Vector2(off_x, 0.0)
					var w_hit := w_space.intersect_ray(PhysicsRayQueryParameters2D.create(sp, w_pos + Vector2(signf(off_x) * 22.0 * es, 0.0), 1))
					if not w_hit.is_empty():
						var alt_pos: Vector2 = sp - Vector2(off_x, 0.0)
						var alt_hit := w_space.intersect_ray(PhysicsRayQueryParameters2D.create(sp, alt_pos - Vector2(signf(off_x) * 22.0 * es, 0.0), 1))
						w_pos = alt_pos if alt_hit.is_empty() else Vector2(arena_width * 0.50, sp.y)
					crate_specs.append({"pos": w_pos, "type": "weapon", "val": w_id})
		if _has_custom_health_spawns:
			for h_pos in _custom_health_spawns:
				crate_specs.append({"pos": h_pos, "type": "health", "val": 45})
		else:
			crate_specs.append({"pos": Vector2(arena_width * 0.50, arena_height * 0.52), "type": "health", "val": 45})
			crate_specs.append({"pos": Vector2(arena_width * 0.50, arena_height * 0.20), "type": "health", "val": 50})
		if NetworkManager.allow_explosives and not NetworkManager.is_gun_master_mode():
			if _has_custom_bomb_spawns:
				for b_pos in _custom_bomb_spawns:
					crate_specs.append({"pos": b_pos, "type": "bomb", "val": randi() % FLOOR_BOMB_TYPES.size()})
			else:
				for bx in [arena_width * 0.28, arena_width * 0.50, arena_width * 0.72]:
					crate_specs.append({"pos": Vector2(bx, arena_height * 0.72), "type": "bomb", "val": randi() % FLOOR_BOMB_TYPES.size()})

	for i in range(crate_specs.size()):
		var spec: Dictionary = crate_specs[i]
		var half_h: float = (12.0 if str(spec["type"]) == "weapon" else 15.0) * es
		var area := Area2D.new()
		area.position = _snap_to_floor(spec["pos"] as Vector2, half_h, true)
		area.scale = Vector2(es, es)
		area.collision_layer = 0
		area.collision_mask = 2

		var cs := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(56, 42) if str(spec["type"]) == "weapon" else (Vector2(34, 34) if str(spec["type"]) == "throwable" else Vector2(30, 30))
		cs.shape = box
		area.add_child(cs)

		var visual: Node2D
		if str(spec["type"]) == "throwable":
			area.add_to_group("throwable_pickups")
			var icon := GroundWeaponIcon.new()
			icon.item_id = int(spec["val"])
			visual = icon
		elif str(spec["type"]) == "weapon":
			var w_spr := Sprite2D.new()
			_apply_pickup_weapon_sprite(w_spr, int(spec["val"]))
			visual = w_spr
		elif str(spec["type"]) == "bomb":
			var b_icon := GroundBombIcon.new()
			b_icon.bomb_idx = int(spec["val"])
			visual = b_icon
		else:
			var spr := Sprite2D.new()
			spr.texture = AgentData.TEX_ARENA_PROPS_SHEET
			spr.region_enabled = true
			spr.region_rect = AgentData.get_arena_prop_region("weapon_crate")
			spr.scale = Vector2(0.16, 0.16)
			visual = spr
		area.add_child(visual)

		var entry: Dictionary = {
			"area": area,
			"sprite": visual,
			"type": spec["type"],
			"val": spec["val"],
			"active": true,
			"timer": 0.0,
			"phase": float(i) * 1.3
		}
		if str(spec["type"]) == "weapon":
			entry["life_timer"] = 15.0
		_crate_nodes.append(entry)
		area.body_entered.connect(_on_crate_body_entered.bind(i))
		area.body_exited.connect(_on_crate_body_exited.bind(i))
		_pickups_container.add_child(area)

	_ult_pickups.clear()
	if NetworkManager.is_agent_clash_mode():
		for _u in range(3):
			var orb := UltPointPickup.new()
			orb.arena_ref = self
			orb.ult_idx = _ult_pickups.size()
			orb.scale = Vector2(es, es)
			_pickups_container.add_child(orb)
			_ult_pickups.append(orb)
			orb.relocate_random()


func _get_initial_pickup_sync_data() -> Array[Dictionary]:
	var sync_data: Array[Dictionary] = []
	for entry in _crate_nodes:
		var area: Area2D = entry.get("area") as Area2D
		if not is_instance_valid(area):
			continue
		sync_data.append({"type": str(entry.get("type", "")), "val": int(entry.get("val", 0)), "pos": area.position})
	return sync_data


@rpc("authority", "call_remote", "reliable")
func _on_initial_pickups_updated(sync_data: Array[Dictionary]) -> void:
	if NetworkManager.is_network_active():
		_apply_initial_pickup_sync_data(sync_data)


func _apply_initial_pickup_sync_data(sync_data: Array[Dictionary]) -> void:
	var count: int = mini(_crate_nodes.size(), sync_data.size())
	for i in range(count):
		var entry: Dictionary = _crate_nodes[i]
		var data: Dictionary = sync_data[i]
		var area: Area2D = entry.get("area") as Area2D
		if not is_instance_valid(area) or str(entry.get("type", "")) != str(data.get("type", "")):
			continue
		var value: int = int(data.get("val", entry.get("val", 0)))
		entry["val"] = value
		var pickup_pos: Variant = data.get("pos", area.position)
		if pickup_pos is Vector2:
			area.position = pickup_pos
		match str(entry.get("type", "")):
			"weapon":
				_apply_pickup_weapon_sprite(entry.get("sprite") as Sprite2D, value)
			"throwable":
				var throwable_icon := entry.get("sprite") as GroundWeaponIcon
				if is_instance_valid(throwable_icon):
					throwable_icon.item_id = value
					throwable_icon.queue_redraw()
			"bomb":
				var bomb_icon := entry.get("sprite") as GroundBombIcon
				if is_instance_valid(bomb_icon):
					bomb_icon.bomb_idx = value
					bomb_icon.queue_redraw()


static func _get_map_pad_color(map_id: int) -> Color:
	match map_id:
		2: return Color(1.0, 0.26, 0.34)
		3: return Color(0.72, 0.34, 1.0)
		4: return Color(0.36, 0.90, 1.0)
		5: return Color(0.58, 0.36, 1.0)
		6: return Color(1.0, 0.72, 0.24)
		_: return Color(0.30, 0.96, 0.52)


static func _get_map_portal_color(map_id: int, pair_idx: int) -> Color:
	match map_id:
		1: return Color(0.35, 0.92, 1.0)
		2: return Color(1.0, 0.64, 0.22) if (pair_idx % 2 == 1) else Color(1.0, 0.22, 0.34)
		3: return Color(0.76, 0.40, 1.0)
		5: return Color(0.68, 0.44, 1.0)
		_: return Color(0.45, 0.88, 1.0) if (pair_idx % 2 == 0) else Color(0.84, 0.40, 1.0)


func _build_interactables() -> void:
	_interactables.clear()
	var map_id: int = NetworkManager.selected_map_id
	var es: float = entity_scale
	if _is_organic_map or _is_custom_level:
		var is_jungle_map: bool = (map_id == 0)
		var is_cata_map: bool = (map_id == 1)
		var is_vamp_map: bool = (map_id == 2)
		var is_galaxy_map: bool = (map_id == 3)
		var is_snow_map: bool = (map_id == 4)
		var is_blackhole_map: bool = (map_id == 5)
		var is_desert_map: bool = (map_id == 6)

		# 1. Fans + Toggles (Custom Level Designer or Map 0 defaults)
		if _has_custom_fans:
			for fi in range(_custom_fan_spawns.size()):
				var f_raw: Vector2 = _custom_fan_spawns[fi]
				var jfan := InteractableFan.new()
				jfan.inter_idx = _interactables.size()
				jfan.fan_pos = _snap_to_floor(f_raw, 12.0 * es, false)
				var t_raw: Vector2 = _custom_fan_toggles[fi] if fi < _custom_fan_toggles.size() else (f_raw + Vector2(-78.0 * es, -10.0 * es))
				jfan.button_pos = _snap_to_floor(t_raw, 22.0 * es, false)
				jfan.push_dir = Vector2.UP
				jfan.beam_length = 1280.0 * es
				jfan.beam_width = 140.0 * es
				jfan.push_force = 2250.0 * es
				jfan.wind_color = Color(0.50, 1.0, 0.78, 0.62)
				jfan.z_index = 30
				_world_geometry.add_child(jfan)
				_interactables.append(jfan)
		elif is_jungle_map:
			var jungle_fan_specs: Array[Array] = [
				[Vector2(arena_width * 0.143, arena_height * 0.95), Vector2(arena_width * 0.114, arena_height * 0.95)],
				[Vector2(arena_width * 0.799, arena_height * 0.95), Vector2(arena_width * 0.833, arena_height * 0.95)]
			]
			for fspec in jungle_fan_specs:
				var jfan := InteractableFan.new()
				jfan.inter_idx = _interactables.size()
				jfan.fan_pos = _snap_to_floor(fspec[0], 12.0 * es, false)
				jfan.button_pos = _snap_to_floor(fspec[1], 22.0 * es, false)
				jfan.push_dir = Vector2.UP
				jfan.beam_length = 1280.0 * es
				jfan.beam_width = 140.0 * es
				jfan.push_force = 2250.0 * es
				jfan.wind_color = Color(0.50, 1.0, 0.78, 0.62)
				jfan.z_index = 30
				_world_geometry.add_child(jfan)
				_interactables.append(jfan)

		if NetworkManager.is_chase_mode():
			return

		# 2. Rocket Launchers + Toggles (Custom Level Designer or Map 3 defaults)
		if _has_custom_rockets:
			for ri in range(_custom_rocket_spawns.size()):
				var r_raw: Vector2 = _custom_rocket_spawns[ri]
				var rt_raw: Vector2 = _custom_rocket_toggles[ri] if ri < _custom_rocket_toggles.size() else (r_raw + Vector2(-78.0 * es, 4.0 * es))
				var l_pos: Vector2 = _snap_to_floor(r_raw, 26.0 * es, false)
				var b_pos: Vector2 = _snap_to_floor(rt_raw, 22.0 * es, false)
				var ml := InteractableMissileLauncher.new()
				ml.inter_idx = _interactables.size()
				ml.launcher_pos = l_pos
				ml.button_pos = b_pos
				ml.shoot_dir = Vector2.LEFT if b_pos.x > l_pos.x else Vector2.RIGHT
				ml.z_index = 30
				_world_geometry.add_child(ml)
				_interactables.append(ml)
		elif is_galaxy_map:
			var gal_missiles: Array[Dictionary] = [
				{
					"l_pos": _snap_to_floor(Vector2(arena_width * 0.147, arena_height * 0.605), 26.0 * es, false),
					"b_pos": _snap_to_floor(Vector2(arena_width * 0.107, arena_height * 0.605), 22.0 * es, false),
					"dir": Vector2.RIGHT
				},
				{
					"l_pos": _snap_to_floor(Vector2(arena_width * 0.846, arena_height * 0.250), 26.0 * es, false),
					"b_pos": _snap_to_floor(Vector2(arena_width * 0.879, arena_height * 0.250), 22.0 * es, false),
					"dir": Vector2.LEFT
				}
			]
			for gm in gal_missiles:
				var ml := InteractableMissileLauncher.new()
				ml.inter_idx = _interactables.size()
				ml.launcher_pos = gm["l_pos"]
				ml.button_pos = gm["b_pos"]
				ml.shoot_dir = gm["dir"]
				ml.z_index = 30
				_world_geometry.add_child(ml)
				_interactables.append(ml)

		# 3. Jump Pads (Custom Level Designer or per-map defaults)
		if _has_custom_jump_pads:
			var jp_col: Color = _get_map_pad_color(map_id)
			var jp_vel: Vector2 = Vector2(0.0, (-1180.0 if is_blackhole_map else (-1140.0 if (is_snow_map or is_desert_map) else (-1120.0 if is_galaxy_map else -1080.0))) * es)
			for j_pos in _custom_jump_pads:
				var cpad := InteractableJumpPad.new()
				cpad.position = _snap_to_floor(j_pos, 14.0 * es, true)
				cpad.scale = Vector2(es, es)
				cpad.pad_color = jp_col
				cpad.launch_vel = jp_vel
				_world_geometry.add_child(cpad)
		elif is_vamp_map:
			for px_r in [0.24, 0.76]:
				var pad := InteractableJumpPad.new()
				var pad_pref := Vector2(arena_width * px_r, arena_height * 0.80)
				pad.position = _pick_organic_spot(pad_pref, 14.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(pad_pref, 14.0 * es, true)
				pad.scale = Vector2(es, es)
				pad.pad_color = Color(1.0, 0.26, 0.34)
				pad.launch_vel = Vector2(0.0, -1080.0 * es)
				_world_geometry.add_child(pad)
		elif is_galaxy_map:
			for px_r in [0.23, 0.77]:
				var gpad := InteractableJumpPad.new()
				var gp_pref := Vector2(arena_width * px_r, arena_height * 0.78)
				gpad.position = _pick_organic_spot(gp_pref, 14.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(gp_pref, 14.0 * es, true)
				gpad.scale = Vector2(es, es)
				gpad.pad_color = Color(0.72, 0.34, 1.0)
				gpad.launch_vel = Vector2(0.0, -1120.0 * es)
				_world_geometry.add_child(gpad)
		elif is_snow_map:
			for px_r in [0.22, 0.78]:
				var spad := InteractableJumpPad.new()
				var sp_pref := Vector2(arena_width * px_r, arena_height * 0.80)
				spad.position = _pick_organic_spot(sp_pref, 14.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(sp_pref, 14.0 * es, true)
				spad.scale = Vector2(es, es)
				spad.pad_color = Color(0.36, 0.90, 1.0)
				spad.launch_vel = Vector2(0.0, -1140.0 * es)
				_world_geometry.add_child(spad)
		elif is_blackhole_map:
			for px_r in [0.14, 0.86]:
				var bhpad := InteractableJumpPad.new()
				var bhp_pref := Vector2(arena_width * px_r, arena_height * 0.78)
				bhpad.position = _pick_organic_spot(bhp_pref, 14.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(bhp_pref, 14.0 * es, true)
				bhpad.scale = Vector2(es, es)
				bhpad.pad_color = Color(0.58, 0.36, 1.0)
				bhpad.launch_vel = Vector2(0.0, -1180.0 * es)
				_world_geometry.add_child(bhpad)
		elif is_desert_map:
			for px_r in [0.22, 0.78]:
				var dpad := InteractableJumpPad.new()
				var dp_pref := Vector2(arena_width * px_r, arena_height * 0.80)
				dpad.position = _pick_organic_spot(dp_pref, 14.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(dp_pref, 14.0 * es, true)
				dpad.scale = Vector2(es, es)
				dpad.pad_color = Color(1.0, 0.72, 0.24)
				dpad.launch_vel = Vector2(0.0, -1140.0 * es)
				_world_geometry.add_child(dpad)
		elif not is_jungle_map and not is_cata_map:
			for px_r in [0.24, 0.76]:
				var jpad := InteractableJumpPad.new()
				var jp_pref := Vector2(arena_width * px_r, arena_height * 0.78)
				jpad.position = _pick_organic_spot(jp_pref, 14.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(jp_pref, 14.0 * es, true)
				jpad.scale = Vector2(es, es)
				jpad.pad_color = Color(0.30, 0.96, 0.52)
				jpad.launch_vel = Vector2(0.0, -1080.0 * es)
				_world_geometry.add_child(jpad)

		# 4. Portals (Custom Level Designer pairs or per-map defaults)
		if _has_custom_portals:
			for pi in range(0, _custom_portal_spawns.size() - 1, 2):
				var pa: Vector2 = _snap_to_floor(_custom_portal_spawns[pi], 26.0 * es, false)
				var pb: Vector2 = _snap_to_floor(_custom_portal_spawns[pi + 1], 26.0 * es, false)
				var pcol: Color = _get_map_portal_color(map_id, pi / 2)
				for cpair in [[pa, pb], [pb, pa]]:
					var ctp := InteractableTeleporter.new()
					ctp.inter_idx = _interactables.size()
					ctp.position = cpair[0]
					ctp.scale = Vector2(es, es)
					ctp.target_pos = cpair[1]
					ctp.portal_color = pcol
					ctp.z_index = 30
					_world_geometry.add_child(ctp)
					_interactables.append(ctp)
		elif is_vamp_map:
			var vamp_portal_sets: Array[Dictionary] = [
				{
					"a": _snap_to_floor(Vector2(arena_width * 0.085, arena_height * 0.84), 26.0 * es, false),
					"b": _snap_to_floor(Vector2(arena_width * 0.915, arena_height * 0.84), 26.0 * es, false),
					"col": Color(1.0, 0.22, 0.34)
				},
				{
					"a": _snap_to_floor(Vector2(arena_width * 0.237, arena_height * 0.575), 26.0 * es, false),
					"b": _snap_to_floor(Vector2(arena_width * 0.763, arena_height * 0.575), 26.0 * es, false),
					"col": Color(1.0, 0.64, 0.22)
				}
			]
			for vps in vamp_portal_sets:
				var va: Vector2 = vps["a"]
				var vb: Vector2 = vps["b"]
				var vcol: Color = vps["col"]
				for vpair in [[va, vb], [vb, va]]:
					var vtp := InteractableTeleporter.new()
					vtp.inter_idx = _interactables.size()
					vtp.position = vpair[0]
					vtp.scale = Vector2(es, es)
					vtp.target_pos = vpair[1]
					vtp.portal_color = vcol
					vtp.z_index = 30
					_world_geometry.add_child(vtp)
					_interactables.append(vtp)
		elif is_galaxy_map:
			var gp_a: Vector2 = _pick_organic_spot(Vector2(arena_width * 0.08, arena_height * 0.36), 26.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(Vector2(arena_width * 0.08, arena_height * 0.36), 26.0 * es, true)
			var gp_b: Vector2 = _pick_organic_spot(Vector2(arena_width * 0.92, arena_height * 0.36), 26.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(Vector2(arena_width * 0.92, arena_height * 0.36), 26.0 * es, true)
			for gpair in [[gp_a, gp_b], [gp_b, gp_a]]:
				var gtp := InteractableTeleporter.new()
				gtp.inter_idx = _interactables.size()
				gtp.position = gpair[0]
				gtp.scale = Vector2(es, es)
				gtp.target_pos = gpair[1]
				gtp.portal_color = Color(0.76, 0.40, 1.0)
				_world_geometry.add_child(gtp)
				_interactables.append(gtp)
		elif is_blackhole_map:
			var bhp_a: Vector2 = _pick_organic_spot(Vector2(arena_width * 0.26, arena_height * 0.35), 26.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(Vector2(arena_width * 0.26, arena_height * 0.35), 26.0 * es, true)
			var bhp_b: Vector2 = _pick_organic_spot(Vector2(arena_width * 0.74, arena_height * 0.35), 26.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(Vector2(arena_width * 0.74, arena_height * 0.35), 26.0 * es, true)
			for bhpair in [[bhp_a, bhp_b], [bhp_b, bhp_a]]:
				var bhtp := InteractableTeleporter.new()
				bhtp.inter_idx = _interactables.size()
				bhtp.position = bhpair[0]
				bhtp.scale = Vector2(es, es)
				bhtp.target_pos = bhpair[1]
				bhtp.portal_color = Color(0.68, 0.44, 1.0)
				_world_geometry.add_child(bhtp)
				_interactables.append(bhtp)
		elif is_cata_map:
			var p_a: Vector2 = _pick_organic_spot(Vector2(arena_width * 0.12, arena_height * 0.46), 26.0 * es, true)
			var p_b: Vector2 = _pick_organic_spot(Vector2(arena_width * 0.88, arena_height * 0.46), 26.0 * es, true)
			for pair in [[p_a, p_b], [p_b, p_a]]:
				var tp := InteractableTeleporter.new()
				tp.inter_idx = _interactables.size()
				tp.position = pair[0]
				tp.scale = Vector2(es, es)
				tp.target_pos = pair[1]
				tp.portal_color = Color(0.35, 0.92, 1.0)
				_world_geometry.add_child(tp)
				_interactables.append(tp)

		# 5. Heal Stations (Custom Level Designer or per-map default)
		if _has_custom_heal_stations:
			for hpos in _custom_heal_stations:
				var heal := InteractableHealStation.new()
				heal.inter_idx = _interactables.size()
				heal.position = _snap_to_floor(hpos, 26.0 * es, true)
				heal.scale = Vector2(es, es)
				_world_geometry.add_child(heal)
				_interactables.append(heal)
		else:
			var heal := InteractableHealStation.new()
			heal.inter_idx = _interactables.size()
			var heal_pref: Vector2 = Vector2(arena_width * 0.50, arena_height * 0.52) if is_cata_map else (Vector2(arena_width * 0.50, arena_height * 0.78) if is_blackhole_map else (Vector2(arena_width * 0.54, arena_height * 0.48) if is_desert_map else (Vector2(arena_width * 0.50, arena_height * 0.86) if (is_galaxy_map or is_snow_map) else Vector2(arena_width * 0.50, arena_height * 0.76))))
			heal.position = _pick_organic_spot(heal_pref, 26.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(heal_pref, 26.0 * es, true)
			heal.scale = Vector2(es, es)
			_world_geometry.add_child(heal)
			_interactables.append(heal)

		# 6. Treasure Boxes (Custom Level Designer or default — disabled in Gun Master)
		if not NetworkManager.is_gun_master_mode():
			if _has_custom_treasure_spawns:
				for tpos in _custom_treasure_spawns:
					var tbox := InteractableTreasureBox.new()
					tbox.inter_idx = _interactables.size()
					tbox.position = _snap_to_floor(tpos, 20.0 * es, true)
					tbox.scale = Vector2(es, es)
					_world_geometry.add_child(tbox)
					_interactables.append(tbox)
			else:
				var tbox := InteractableTreasureBox.new()
				tbox.inter_idx = _interactables.size()
				var tb_pref: Vector2 = Vector2(arena_width * 0.50, arena_height * 0.11) if is_cata_map else Vector2(arena_width * 0.50, arena_height * 0.52)
				tbox.position = _pick_organic_spot(tb_pref, 20.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_open_floor(tb_pref, 20.0 * es, 56.0 * es, true)
				tbox.scale = Vector2(es, es)
				_world_geometry.add_child(tbox)
				_interactables.append(tbox)

		var org_props: Array[Vector2] = [
			Vector2(arena_width * 0.18, arena_height * 0.72),
			Vector2(arena_width * 0.36, arena_height * 0.62),
			Vector2(arena_width * 0.64, arena_height * 0.62),
			Vector2(arena_width * 0.82, arena_height * 0.72)
		]
		var org_kinds := ["stone", "pot"] if is_desert_map else (["stone"] if is_blackhole_map else (["stone", "wood"] if is_snow_map else (["stone", "wood", "pot", "coconut"] if (not is_cata_map and not is_vamp_map and not is_galaxy_map) else ["pot", "stone"])))
		for p_i in range(org_props.size()):
			var pr := InteractableProp.new()
			pr.inter_idx = _interactables.size()
			pr.prop_kind = str(org_kinds[p_i % org_kinds.size()])
			pr.position = _pick_organic_spot(org_props[p_i], 18.0 * es, true) if not _organic_walkable_spots.is_empty() else _snap_to_floor(org_props[p_i], 18.0 * es, true)
			pr.scale = Vector2(es, es)
			_world_geometry.add_child(pr)
			_interactables.append(pr)
		return

	if map_id == 0:
		# Map 0 (Bunker Base): Wind Fans + Red Switches (exclusive to Bunker Base)
		var fan_specs: Array[Dictionary] = [
			{
				"fan_pos": Vector2(490.0, arena_height - 76.0),
				"button_pos": Vector2(370.0, arena_height - 104.0),
				"push_dir": Vector2.UP,
				"beam_len": 420.0
			},
			{
				"fan_pos": Vector2(68.0, arena_height * 0.50),
				"button_pos": Vector2(76.0, arena_height * 0.50 + 78.0),
				"push_dir": Vector2.RIGHT,
				"beam_len": 440.0
			},
			{
				"fan_pos": Vector2(arena_width - 490.0, arena_height - 76.0),
				"button_pos": Vector2(arena_width - 370.0, arena_height - 104.0),
				"push_dir": Vector2.UP,
				"beam_len": 420.0
			}
		]
		for spec in fan_specs:
			var fan := InteractableFan.new()
			fan.inter_idx = _interactables.size()
			fan.fan_pos = spec["fan_pos"]
			fan.button_pos = spec["button_pos"]
			fan.push_dir = spec["push_dir"]
			fan.beam_length = float(spec["beam_len"])
			_world_geometry.add_child(fan)
			_interactables.append(fan)
		if NetworkManager.is_chase_mode():
			return
	elif NetworkManager.is_chase_mode():
		return
	elif map_id == 1:
		# Map 1 (Factory Ruins): Industrial Steam Jump Pads + Missile Launchers
		for px in [arena_width * 0.24, arena_width * 0.76]:
			var pad := InteractableJumpPad.new()
			pad.position = _snap_to_floor(Vector2(px, arena_height - 120.0), 14.0)
			pad.pad_color = Color(1.0, 0.52, 0.16)
			pad.launch_vel = Vector2(0.0, -1080.0)
			_world_geometry.add_child(pad)
		_spawn_missile_launcher_pair(0.14, 0.86, arena_height * 0.52)
	elif map_id == 2:
		# Map 2 (Desert Outpost): Paired Sand Teleporters
		var p_a := _snap_to_floor(Vector2(arena_width * 0.18, arena_height - 120.0), 26.0)
		var p_b := _snap_to_floor(Vector2(arena_width * 0.82, arena_height - 120.0), 26.0)
		for pair in [[p_a, p_b], [p_b, p_a]]:
			var tp := InteractableTeleporter.new()
			tp.inter_idx = _interactables.size()
			tp.position = pair[0]
			tp.target_pos = pair[1]
			tp.portal_color = Color(1.0, 0.78, 0.20)
			_world_geometry.add_child(tp)
			_interactables.append(tp)
	elif map_id == 3:
		# Map 3 (Dungeon): Toggleable Iron Dungeon Doors + Toggle-Activated Steel Spike Spawners
		for dx in [arena_width * 0.26, arena_width * 0.74]:
			var door := InteractableDoor.new()
			door.inter_idx = _interactables.size()
			door.door_pos = _snap_to_floor(Vector2(dx, arena_height - 140.0), 90.0)
			door.button_pos = door.door_pos + Vector2(-72.0 if dx < arena_width * 0.5 else 72.0, 56.0)
			_world_geometry.add_child(door)
			_interactables.append(door)
		for sx in [arena_width * 0.40, arena_width * 0.60]:
			var trap := InteractableSpikeTrap.new()
			trap.inter_idx = _interactables.size()
			trap.trap_pos = _snap_to_floor(Vector2(sx, arena_height - 120.0), 8.0)
			trap.button_pos = trap.trap_pos + Vector2(-104.0, -24.0)
			_world_geometry.add_child(trap)
			_interactables.append(trap)
	elif map_id == 4:
		# Map 4 (Outpost Towers): Switch-Activated Laser Gate + 3+ Auto-Respawning Proximity Mines
		var lg := InteractableSwitchHazard.new()
		lg.inter_idx = _interactables.size()
		lg.hazard_kind = "laser"
		lg.hazard_color = Color(1.0, 0.22, 0.45)
		lg.position = _snap_to_floor(Vector2(arena_width * 0.50, arena_height - 120.0), 18.0)
		_world_geometry.add_child(lg)
		_interactables.append(lg)
		var mine_mgr := ArenaAutoMineManager.new()
		mine_mgr.arena_ref = self
		mine_mgr.target_mines = 3
		_mine_mgr = mine_mgr
		_world_geometry.add_child(mine_mgr)
		_spawn_missile_launcher_pair(0.16, 0.84, arena_height * 0.48)
	elif map_id == 5:
		# Map 5 (Soarin Islands): Emerald Sky-Wind Launch Geysers
		for px in [arena_width * 0.26, arena_width * 0.74]:
			var gey := InteractableJumpPad.new()
			gey.position = _snap_to_floor(Vector2(px, arena_height - 140.0), 14.0)
			gey.pad_color = Color(0.24, 0.92, 0.45)
			gey.launch_vel = Vector2(0.0, -920.0)
			_world_geometry.add_child(gey)
	elif map_id == 6:
		# Map 6 (Pharaoh Pyramid): Solar Flare Shockwave Altar
		var sol := InteractableSwitchHazard.new()
		sol.inter_idx = _interactables.size()
		sol.hazard_kind = "solar_flare"
		sol.hazard_color = Color(1.0, 0.82, 0.22)
		sol.position = _snap_to_floor(Vector2(arena_width * 0.50, arena_height - 120.0), 22.0)
		_world_geometry.add_child(sol)
		_interactables.append(sol)
	elif map_id == 7:
		# Map 7 (Snow Blind): Cryo Freeze Vent Switch
		for cx in [arena_width * 0.28, arena_width * 0.72]:
			var cry := InteractableSwitchHazard.new()
			cry.inter_idx = _interactables.size()
			cry.hazard_kind = "cryo_vent"
			cry.hazard_color = Color(0.35, 0.90, 1.0)
			cry.position = _snap_to_floor(Vector2(cx, arena_height - 120.0), 18.0)
			_world_geometry.add_child(cry)
			_interactables.append(cry)
	elif map_id == 8:
		# Map 8 (Substructure): Automated Defense Sentry Switch
		var sen := InteractableSwitchHazard.new()
		sen.inter_idx = _interactables.size()
		sen.hazard_kind = "sentry"
		sen.hazard_color = Color(0.28, 0.82, 1.0)
		sen.position = _snap_to_floor(Vector2(arena_width * 0.50, arena_height - 120.0), 22.0)
		_world_geometry.add_child(sen)
		_interactables.append(sen)
		_spawn_missile_launcher_pair(0.16, 0.84, arena_height * 0.52)
	elif map_id == 9:
		# Map 9 (High Tower): Speed Boost Shrine
		for sx in [arena_width * 0.26, arena_width * 0.74]:
			var sh := InteractableBoostShrine.new()
			sh.inter_idx = _interactables.size()
			sh.position = _snap_to_floor(Vector2(sx, arena_height - 120.0), 24.0)
			sh.shrine_kind = "speed"
			sh.shrine_color = Color(0.74, 0.36, 1.0)
			_world_geometry.add_child(sh)
			_interactables.append(sh)
	elif map_id == 10:
		# Map 10 (Ring Arena): Ammo & Fuel Supply Dispenser
		for sx in [arena_width * 0.22, arena_width * 0.78]:
			var sup := InteractableBoostShrine.new()
			sup.inter_idx = _interactables.size()
			sup.position = _snap_to_floor(Vector2(sx, arena_height - 120.0), 24.0)
			sup.shrine_kind = "ammo"
			sup.shrine_color = Color(0.28, 0.88, 1.0)
			_world_geometry.add_child(sup)
			_interactables.append(sup)
	elif map_id == 11:
		# Map 11 (Lunar Station): Zero-G Pulse Core + Warp Portals
		var zg := InteractableSwitchHazard.new()
		zg.inter_idx = _interactables.size()
		zg.hazard_kind = "low_g"
		zg.hazard_color = Color(0.55, 0.78, 1.0)
		zg.position = _snap_to_floor(Vector2(arena_width * 0.50, arena_height - 140.0), 22.0)
		_world_geometry.add_child(zg)
		_interactables.append(zg)
		var lp_a := _snap_to_floor(Vector2(arena_width * 0.14, arena_height - 120.0), 26.0)
		var lp_b := _snap_to_floor(Vector2(arena_width * 0.86, arena_height - 120.0), 26.0)
		for pair in [[lp_a, lp_b], [lp_b, lp_a]]:
			var ltp := InteractableTeleporter.new()
			ltp.inter_idx = _interactables.size()
			ltp.position = pair[0]
			ltp.target_pos = pair[1]
			ltp.portal_color = Color(0.32, 0.84, 1.0)
			_world_geometry.add_child(ltp)
			_interactables.append(ltp)
	else:
		# Map 12 (Jungle Cliff): Venom Spore Pod Switch
		for jx in [arena_width * 0.25, arena_width * 0.75]:
			var pod := InteractableSwitchHazard.new()
			pod.inter_idx = _interactables.size()
			pod.hazard_kind = "spore_cloud"
			pod.hazard_color = Color(0.36, 0.96, 0.28)
			pod.position = _snap_to_floor(Vector2(jx, arena_height - 140.0), 20.0)
			_world_geometry.add_child(pod)
			_interactables.append(pod)

	var heal := InteractableHealStation.new()
	heal.inter_idx = _interactables.size()
	heal.position = Vector2(arena_width * 0.50, arena_height - 104.0)
	_world_geometry.add_child(heal)
	_interactables.append(heal)

	if not NetworkManager.is_gun_master_mode():
		var tbox := InteractableTreasureBox.new()
		tbox.inter_idx = _interactables.size()
		tbox.position = _snap_to_open_floor(Vector2(arena_width * 0.50, arena_height * 0.42), 20.0, 56.0, true)
		_world_geometry.add_child(tbox)
		_interactables.append(tbox)

	var prop_kinds: Array = _get_map_prop_kinds(NetworkManager.selected_map_id)
	var prop_spots: Array[Vector2] = [
		Vector2(arena_width * 0.16, arena_height - 84.0),
		Vector2(arena_width * 0.38, arena_height - 84.0),
		Vector2(arena_width * 0.62, arena_height - 84.0),
		Vector2(arena_width * 0.84, arena_height - 84.0)
	]
	for p_i in range(prop_spots.size()):
		var pr := InteractableProp.new()
		pr.inter_idx = _interactables.size()
		pr.prop_kind = str(prop_kinds[p_i % prop_kinds.size()])
		pr.position = prop_spots[p_i]
		_world_geometry.add_child(pr)
		_interactables.append(pr)


func _spawn_missile_launcher_pair(left_x_ratio: float, right_x_ratio: float, probe_y: float) -> void:
	var left_pos: Vector2 = _snap_to_floor(Vector2(arena_width * left_x_ratio, probe_y), 26.0, true)
	var right_pos: Vector2 = _snap_to_floor(Vector2(arena_width * right_x_ratio, probe_y), 26.0, true)
	var specs: Array[Dictionary] = [
		{"launcher_pos": left_pos, "button_pos": left_pos + Vector2(-78.0, -4.0), "shoot_dir": Vector2.RIGHT},
		{"launcher_pos": right_pos, "button_pos": right_pos + Vector2(78.0, -4.0), "shoot_dir": Vector2.LEFT}
	]
	for mspec in specs:
		var ml := InteractableMissileLauncher.new()
		ml.inter_idx = _interactables.size()
		ml.launcher_pos = mspec["launcher_pos"]
		ml.button_pos = mspec["button_pos"]
		ml.shoot_dir = mspec["shoot_dir"]
		_world_geometry.add_child(ml)
		_interactables.append(ml)


func _get_map_prop_kinds(map_id: int) -> Array:
	match map_id:
		5, 12:
			return ["wood", "coconut"]
		0, 1, 4, 8:
			return ["chair", "barrel"]
		2, 3, 6, 9:
			return ["pot", "stone"]
		_:
			return ["ice_block", "crate"]


func _on_interact_requested(inter_idx: int) -> void:
	if inter_idx < 0 or inter_idx >= _interactables.size():
		return
	for p in NetworkManager.get_players_cached():
		if is_instance_valid(p) and bool(p.get("is_local_human")) and bool(p.get("is_chase_soul")):
			return
	var node: Node2D = _interactables[inter_idx]
	if node is InteractableFan:
		var fan := node as InteractableFan
		NetworkManager.toggle_interactable(inter_idx, not fan.is_on)
	elif node is InteractableMissileLauncher:
		var ml := node as InteractableMissileLauncher
		if ml.cooldown_left <= 0.0:
			NetworkManager.toggle_interactable(inter_idx, true)
	elif node is InteractableHealStation:
		var heal := node as InteractableHealStation
		if heal.cooldown_left <= 0.0:
			for p in NetworkManager.get_players_cached():
				if is_instance_valid(p) and p.get("is_local_human") == true and p.has_method("is_alive") and p.is_alive():
					p.apply_pickup("health", 45)
					p.set("jetpack_fuel", minf(100.0, float(p.get("jetpack_fuel")) + 50.0))
					if p.has_method("set_nearby_interactable"):
						p.set_nearby_interactable(-1, "")
					break
			NetworkManager.toggle_interactable(inter_idx, true)
	elif node is InteractableProp:
		var pr := node as InteractableProp
		if pr.is_available:
			for p in NetworkManager.get_players_cached():
				if is_instance_valid(p) and p.get("is_local_human") == true and p.has_method("is_alive") and p.is_alive():
					if p.has_method("set_held_prop"):
						p.set_held_prop(pr.prop_kind)
					if p.has_method("set_nearby_interactable"):
						p.set_nearby_interactable(-1, "")
					break
			NetworkManager.toggle_interactable(inter_idx, true)
	elif node is InteractableTeleporter:
		var tp := node as InteractableTeleporter
		if tp.cooldown_left <= 0.0:
			for p in NetworkManager.get_players_cached():
				if is_instance_valid(p) and p.get("is_local_human") == true and p.has_method("is_alive") and p.is_alive():
					(p as Node2D).global_position = tp.target_pos + Vector2(0.0, -10.0)
					if p.has_method("set_nearby_interactable"):
						p.set_nearby_interactable(-1, "")
					break
			NetworkManager.toggle_interactable(inter_idx, true)
	elif node is InteractableBoostShrine:
		var sh := node as InteractableBoostShrine
		if sh.cooldown_left <= 0.0:
			for p in NetworkManager.get_players_cached():
				if is_instance_valid(p) and p.get("is_local_human") == true and p.has_method("is_alive") and p.is_alive():
					if sh.shrine_kind == "speed":
						p.set("speed_boost_timer", 5.0)
						p.set("speed_boost_mult", 1.45)
					else:
						p.set("jetpack_fuel", 100.0)
						p.apply_pickup("health", 25)
					if p.has_method("set_nearby_interactable"):
						p.set_nearby_interactable(-1, "")
					break
			NetworkManager.toggle_interactable(inter_idx, true)
	elif node is InteractableSwitchHazard:
		var hz := node as InteractableSwitchHazard
		if hz.cooldown_left <= 0.0 and not hz.is_active:
			NetworkManager.toggle_interactable(inter_idx, true)
	elif node is InteractableDoor:
		var dr := node as InteractableDoor
		NetworkManager.toggle_interactable(inter_idx, not dr.is_open)
	elif node is InteractableSpikeTrap:
		var st := node as InteractableSpikeTrap
		NetworkManager.toggle_interactable(inter_idx, not st.is_on)
	elif node is InteractableTreasureBox:
		var tb := node as InteractableTreasureBox
		if tb.cooldown_left <= 0.0:
			for p in NetworkManager.get_players_cached():
				if is_instance_valid(p) and p.get("is_local_human") == true and p.has_method("is_alive") and p.is_alive():
					ProfileManager.add_coins(ProfileManager.get_treasure_reward())
					if has_node("/root/AchievementManager"):
						get_node("/root/AchievementManager").record_treasure_open()
					if p.has_method("set_nearby_interactable"):
						p.set_nearby_interactable(-1, "")
					break
			NetworkManager.toggle_interactable(inter_idx, randi() % 2 == 0)


func _on_interactable_toggled(inter_idx: int, new_state: bool) -> void:
	if inter_idx < 0 or inter_idx >= _interactables.size():
		return
	var node: Node2D = _interactables[inter_idx]
	if node is InteractableFan:
		(node as InteractableFan).set_fan_state(new_state)
	elif node is InteractableMissileLauncher:
		(node as InteractableMissileLauncher).fire_missile()
	elif node is InteractableHealStation:
		(node as InteractableHealStation).trigger_cooldown()
	elif node is InteractableProp:
		(node as InteractableProp).pick_up_prop()
	elif node is InteractableTeleporter:
		(node as InteractableTeleporter).trigger_cooldown()
	elif node is InteractableBoostShrine:
		(node as InteractableBoostShrine).trigger_cooldown()
	elif node is InteractableSwitchHazard:
		(node as InteractableSwitchHazard).activate_hazard()
	elif node is InteractableDoor:
		(node as InteractableDoor).set_door_state(new_state)
	elif node is InteractableSpikeTrap:
		(node as InteractableSpikeTrap).set_trap_state(new_state)
	elif node is InteractableTreasureBox:
		(node as InteractableTreasureBox).trigger_opened()
		var origin_p: Vector2 = node.global_position
		var es: float = entity_scale
		if NetworkManager.is_agent_clash_mode():
			if new_state:
				_spawn_treasure_drop(origin_p, _snap_to_floor(origin_p, 16.0 * es, false), "ult_full", 3)
			else:
				var slots: Array[int] = [0, 1, 2]
				slots.shuffle()
				_spawn_treasure_drop(origin_p, _snap_to_floor(origin_p + Vector2(-42.0 * es, 0.0), 12.0 * es, false), "abil_orb", slots[0])
				_spawn_treasure_drop(origin_p, _snap_to_floor(origin_p + Vector2(42.0 * es, 0.0), 12.0 * es, false), "abil_orb", slots[1])
		else:
			_spawn_treasure_drop(origin_p, _snap_to_floor(origin_p + Vector2(-58.0 * es, 0.0), 15.0 * es, false), "health", 100)
			var tb_pool: Array[int] = [22, 17]
			if NetworkManager.allow_explosives:
				tb_pool.append(12)
			var tb_weapon_id: int = tb_pool[randi() % tb_pool.size()]
			_spawn_treasure_drop(origin_p, _snap_to_floor(origin_p + Vector2(58.0 * es, 0.0), 12.0 * es, false), "weapon", tb_weapon_id)
			if NetworkManager.allow_explosives:
				var b_type_str: String = "frag"
				var best_d: float = 1e9
				for p in NetworkManager.get_players_cached():
					if is_instance_valid(p) and (not p.has_method("is_alive") or p.is_alive()):
						var d: float = (p as Node2D).global_position.distance_to(origin_p)
						if d < best_d:
							best_d = d
							b_type_str = str(p.get("bomb_type"))
				var b_idx: int = maxi(0, FLOOR_BOMB_TYPES.find(b_type_str))
				for bx_off in [-36.0, 0.0, 36.0]:
					_spawn_treasure_drop(origin_p, _snap_to_floor(origin_p + Vector2(bx_off * es, 0.0), 14.0 * es, false), "bomb", b_idx)


func _on_barrel_detonated(inter_idx: int, attacker_id: int, attacker_name: String, attacker_team: int) -> void:
	if inter_idx < 0 or inter_idx >= _interactables.size():
		return
	var node: Node2D = _interactables[inter_idx]
	if node is InteractableProp:
		(node as InteractableProp).detonate_barrel_local(attacker_id, attacker_name, attacker_team)


func _on_crate_consumed(crate_idx: int, next_val: int) -> void:
	if crate_idx < 0 or crate_idx >= _crate_nodes.size():
		return
	var entry: Dictionary = _crate_nodes[crate_idx]
	var p_type: String = str(entry["type"])
	entry["active"] = false
	entry["timer"] = 9999999.0 if bool(entry.get("one_shot", false)) else (6.0 if p_type == "throwable" else 9.0)
	var area: Area2D = entry["area"] as Area2D
	area.visible = false
	area.set_deferred("monitoring", false)
	if p_type == "throwable":
		entry["val"] = next_val
		var icon := entry["sprite"] as GroundWeaponIcon
		if icon != null:
			icon.item_id = next_val
			icon.queue_redraw()
	elif p_type == "weapon":
		entry["val"] = next_val
		var w_spr := entry["sprite"] as Sprite2D
		if w_spr != null:
			_apply_pickup_weapon_sprite(w_spr, next_val)
	elif p_type == "bomb":
		entry["val"] = next_val
		var b_icon := entry["sprite"] as GroundBombIcon
		if b_icon != null:
			b_icon.bomb_idx = next_val
			b_icon.queue_redraw()


func _spawn_treasure_drop(origin_pos: Vector2, target_pos: Vector2, drop_type: String, drop_val: int) -> void:
	if not is_instance_valid(_pickups_container):
		return
	var es: float = entity_scale
	var idx: int = _crate_nodes.size()
	var area := Area2D.new()
	area.position = origin_pos + Vector2(0.0, -10.0 * es)
	area.scale = Vector2(es, es)
	area.collision_layer = 0
	area.collision_mask = 2
	area.monitoring = false

	var cs := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(56, 42) if drop_type == "weapon" else Vector2(30, 30)
	cs.shape = box
	area.add_child(cs)

	var visual: Node2D
	if drop_type == "weapon":
		var spr := Sprite2D.new()
		_apply_pickup_weapon_sprite(spr, drop_val)
		visual = spr
	elif drop_type == "bomb":
		var b_icon := GroundBombIcon.new()
		b_icon.bomb_idx = drop_val
		visual = b_icon
	elif drop_type == "ult_full" or drop_type == "abil_orb":
		var orb_vis := TreasurePointOrb.new()
		orb_vis.orb_kind = drop_type
		orb_vis.slot_idx = drop_val
		visual = orb_vis
	else:
		var spr := Sprite2D.new()
		spr.texture = AgentData.TEX_ARENA_PROPS_SHEET
		spr.region_enabled = true
		spr.region_rect = AgentData.get_arena_prop_region("weapon_crate")
		spr.scale = Vector2(0.16, 0.16)
		visual = spr
	area.add_child(visual)

	var entry: Dictionary = {
		"area": area,
		"sprite": visual,
		"type": drop_type,
		"val": drop_val,
		"active": true,
		"one_shot": true,
		"from_treasure": true,
		"target_pos": target_pos,
		"timer": 0.0,
		"phase": float(idx) * 1.3
	}
	_crate_nodes.append(entry)
	area.body_entered.connect(_on_crate_body_entered.bind(idx))
	area.body_exited.connect(_on_crate_body_exited.bind(idx))
	_pickups_container.add_child(area)

	var mid_pos: Vector2 = Vector2((origin_pos.x + target_pos.x) * 0.5, minf(origin_pos.y, target_pos.y) - 52.0 * es)
	var tw := area.create_tween()
	tw.tween_property(area, "position", mid_pos, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(area, "position", target_pos, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if is_instance_valid(area) and bool(entry.get("active", false)):
			area.monitoring = true
	)


func spawn_dropped_weapon_pickup(w_id: int, origin_pos: Vector2, angle: float, saved_mag: int, saved_res: int, stay_at_death_pos: bool = false) -> void:
	if NetworkManager.is_gun_master_mode() or NetworkManager.are_all_guns_blocked():
		return
	if not is_instance_valid(_pickups_container):
		return
	var es: float = entity_scale
	var idx: int = _crate_nodes.size()
	var area := Area2D.new()
	area.position = origin_pos + Vector2(0.0, -10.0 * es)
	area.scale = Vector2(es, es)
	area.collision_layer = 0
	area.collision_mask = 2
	area.monitoring = false

	var cs := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(56, 42)
	cs.shape = box
	area.add_child(cs)

	var spr := Sprite2D.new()
	_apply_pickup_weapon_sprite(spr, w_id)
	area.add_child(spr)

	var entry: Dictionary = {
		"area": area,
		"sprite": spr,
		"type": "weapon",
		"val": w_id,
		"active": true,
		"one_shot": true,
		"despawn_timer": 5.0,
		"saved_mag": saved_mag,
		"saved_res": saved_res,
		"timer": 0.0,
		"phase": float(idx) * 1.3
	}
	_crate_nodes.append(entry)
	area.body_entered.connect(_on_crate_body_entered.bind(idx))
	area.body_exited.connect(_on_crate_body_exited.bind(idx))
	_pickups_container.add_child(area)

	var dir_x: float = signf(cos(angle))
	if dir_x == 0.0:
		dir_x = 1.0
	if stay_at_death_pos:
		var death_pos: Vector2 = origin_pos + Vector2(0.0, -6.0 * es)
		var pop_pos: Vector2 = death_pos + Vector2(0.0, -16.0 * es)
		var rot_tw := spr.create_tween()
		rot_tw.tween_property(spr, "rotation", dir_x * TAU, 0.28)
		rot_tw.tween_property(spr, "rotation", 0.0, 0.05)
		var tw := area.create_tween()
		tw.tween_property(area, "position", pop_pos, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(area, "position", death_pos, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(func():
			if is_instance_valid(area) and bool(entry.get("active", false)):
				area.monitoring = true
		)
	else:
		var target_pos: Vector2 = _snap_to_floor(origin_pos + Vector2(dir_x * 84.0 * es, 26.0 * es), 12.0 * es, false)
		var mid_pos: Vector2 = Vector2((origin_pos.x + target_pos.x) * 0.5, minf(origin_pos.y, target_pos.y) - 38.0 * es)
		var rot_tw := spr.create_tween()
		rot_tw.tween_property(spr, "rotation", dir_x * TAU, 0.42)
		rot_tw.tween_property(spr, "rotation", 0.0, 0.05)
		var tw := area.create_tween()
		tw.tween_property(area, "position", mid_pos, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(area, "position", target_pos, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(func():
			if is_instance_valid(area) and bool(entry.get("active", false)):
				area.monitoring = true
		)


func _on_ult_pickup_relocated(ult_idx: int, new_pos: Vector2) -> void:
	if ult_idx < 0 or ult_idx >= _ult_pickups.size():
		return
	var u: Node2D = _ult_pickups[ult_idx]
	if is_instance_valid(u):
		u.position = new_pos


func _on_mine_event(action: String, mine_id: int, pos: Vector2) -> void:
	if is_instance_valid(_mine_mgr) and _mine_mgr.has_method("handle_network_mine_event"):
		_mine_mgr.handle_network_mine_event(action, mine_id, pos)


func _random_ground_throwable_id() -> int:
	var pool: Array[int] = []
	for idx in range(AgentData.THROWABLE_ITEMS.size()):
		if idx != 5:  # Heavy Combat Shoe is default throwable, no ground pickup needed
			pool.append(idx)
	return pool[randi() % pool.size()]


func _on_crate_body_entered(body: Node2D, crate_idx: int) -> void:
	var entry: Dictionary = _crate_nodes[crate_idx]
	if not bool(entry["active"]):
		return
	if body.is_in_group("players") and body.has_method("apply_pickup"):
		if body.has_method("is_alive") and not body.is_alive():
			return
		var is_local_actor: bool = (body.get("is_local_human") == true) or (body.get("is_bot") == true and (not NetworkManager.is_network_active() or NetworkManager.is_host_active()))
		if not is_local_actor:
			return
		var p_type: String = str(entry["type"])
		if p_type == "throwable":
			if not body.has_method("can_grab_throwable") or not body.can_grab_throwable():
				return
			var val: int = int(entry["val"])
			body.apply_pickup("throwable", val)
			var next_val: int = _random_ground_throwable_id()
			NetworkManager.consume_crate(crate_idx, next_val)
			return

		if p_type == "weapon":
			if body.get("is_local_human") == true and body.has_method("set_nearby_weapon"):
				body.set_nearby_weapon(crate_idx, int(entry["val"]))
			elif body.get("is_bot") == true and not NetworkManager.is_agent_clash_mode():
				_try_bot_pickup_weapon_crate(crate_idx, body)
			return

		if p_type == "bomb":
			if not NetworkManager.allow_explosives or NetworkManager.is_agent_clash_mode():
				return
			var b_idx: int = clampi(int(entry["val"]), 0, FLOOR_BOMB_TYPES.size() - 1)
			if body.has_method("add_bomb_pickup"):
				body.add_bomb_pickup(FLOOR_BOMB_TYPES[b_idx], 1)
			NetworkManager.consume_crate(crate_idx, randi() % FLOOR_BOMB_TYPES.size())
			return

		if p_type == "ult_full":
			if body.has_method("grant_full_ult"):
				body.grant_full_ult()
			NetworkManager.consume_crate(crate_idx, 0)
			return

		if p_type == "abil_orb":
			if body.has_method("ready_ability_slot"):
				body.ready_ability_slot(int(entry["val"]))
			NetworkManager.consume_crate(crate_idx, 0)
			return

		var val: int = int(entry["val"])
		body.apply_pickup(p_type, val)
		NetworkManager.consume_crate(crate_idx, val)


func _on_crate_body_exited(body: Node2D, crate_idx: int) -> void:
	if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_weapon"):
		if int(body.get("nearby_weapon_crate")) == crate_idx:
			body.set_nearby_weapon(-1, -1)


func _on_pickup_weapon_requested(crate_idx: int) -> void:
	if crate_idx < 0 or crate_idx >= _crate_nodes.size():
		return
	var entry: Dictionary = _crate_nodes[crate_idx]
	if not bool(entry["active"]) or str(entry["type"]) != "weapon":
		return
	for p in NetworkManager.get_players_cached():
		if is_instance_valid(p) and p.get("is_local_human") == true and p.has_method("is_alive") and p.is_alive():
			_consume_weapon_crate(crate_idx, p)
			if p.has_method("set_nearby_weapon"):
				p.set_nearby_weapon(-1, -1)
			break


func _consume_weapon_crate(crate_idx: int, body: Node2D) -> void:
	if NetworkManager.is_gun_master_mode() or NetworkManager.are_all_guns_blocked():
		return
	if crate_idx < 0 or crate_idx >= _crate_nodes.size():
		return
	var entry: Dictionary = _crate_nodes[crate_idx]
	if not bool(entry["active"]):
		return
	entry["active"] = false
	var area_c: Area2D = entry["area"] as Area2D
	if is_instance_valid(area_c):
		area_c.set_deferred("monitoring", false)
		area_c.visible = false
	var val: int = int(entry["val"])
	body.apply_pickup("weapon", val)
	if entry.has("saved_mag"):
		body.set("current_ammo", int(entry["saved_mag"]))
		if body.has_method("_set_active_reserve_ammo"):
			body.call("_set_active_reserve_ammo", int(entry["saved_res"]))
		if body.has_method("_emit_ammo"):
			body.call("_emit_ammo")
	var allowed_ws: Array[int] = WeaponData.get_pickup_weapon_ids()
	var next_w: int = allowed_ws[randi() % allowed_ws.size()]
	NetworkManager.consume_crate(crate_idx, next_w)


func _try_bot_pickup_weapon_crate(crate_idx: int, bot: Node2D) -> bool:
	if crate_idx < 0 or crate_idx >= _crate_nodes.size():
		return false
	var entry: Dictionary = _crate_nodes[crate_idx]
	if not bool(entry["active"]) or str(entry["type"]) != "weapon":
		return false
	if NetworkManager.is_agent_clash_mode():
		return false
	var val: int = int(entry["val"])
	var cur_w: int = int(bot.get("current_weapon_id")) if "current_weapon_id" in bot else -1
	if val == cur_w:
		return false
	var cd: float = float(bot.get("_bot_weapon_pickup_cd")) if "_bot_weapon_pickup_cd" in bot else 0.0
	var is_treasure_gun: bool = bool(entry.get("from_treasure", false)) or val == 17 or val == 22 or val == 12
	if is_treasure_gun:
		# Always pick up Treasure Box exclusive weapons (Groza / Machine Gun / Follow Rocket)
		pass
	else:
		# Regular floor guns are optional — only pick up occasionally when passing by
		if cd > 0.0:
			return false
		if randf() > 0.28:
			if "_bot_weapon_pickup_cd" in bot:
				bot.set("_bot_weapon_pickup_cd", 4.5)
			return false
	_consume_weapon_crate(crate_idx, bot)
	if "_bot_weapon_pickup_cd" in bot:
		bot.set("_bot_weapon_pickup_cd", 12.0 if not is_treasure_gun else 8.0)
	return true


func try_bot_interact_nearby(bot: Node2D) -> void:
	if not is_instance_valid(bot) or (bot.has_method("is_alive") and not bot.is_alive()):
		return
	if NetworkManager.is_network_active() and not NetworkManager.is_host_active():
		return
	var es: float = entity_scale
	var bpos: Vector2 = bot.global_position
	var b_hp: float = float(bot.get("health")) if "health" in bot else 100.0
	var b_max_hp: float = float(bot.get("max_health")) if "max_health" in bot else 100.0
	for i in range(_interactables.size()):
		var node: Node2D = _interactables[i]
		if not is_instance_valid(node):
			continue
		if node is InteractableTreasureBox:
			var tb := node as InteractableTreasureBox
			if tb.cooldown_left <= 0.0 and bpos.distance_to(tb.global_position) <= 95.0 * es:
				tb.cooldown_left = 1.0
				if "_bot_loot_focus_timer" in bot:
					bot.set("_bot_loot_focus_timer", 5.5)
					bot.set("_bot_loot_origin", tb.global_position)
				NetworkManager.toggle_interactable(i, randi() % 2 == 0)
				return
		elif node is InteractableHealStation:
			var hs := node as InteractableHealStation
			if hs.cooldown_left <= 0.0 and b_hp < b_max_hp * 0.65 and bpos.distance_to(hs.global_position) <= 95.0 * es:
				if bot.has_method("apply_pickup"):
					bot.apply_pickup("health", 45)
				NetworkManager.toggle_interactable(i, true)
				return
		elif node is InteractableBoostShrine:
			var bs := node as InteractableBoostShrine
			if bs.cooldown_left <= 0.0 and bpos.distance_to(bs.global_position) <= 95.0 * es:
				if bot.has_method("apply_pickup"):
					bot.apply_pickup("health", 25)
				NetworkManager.toggle_interactable(i, true)
				return
	for ci in range(_crate_nodes.size()):
		var c: Dictionary = _crate_nodes[ci]
		if not bool(c["active"]):
			continue
		var area: Area2D = c["area"] as Area2D
		if not is_instance_valid(area) or not area.monitoring:
			continue
		var p_type: String = str(c["type"])
		if p_type == "weapon":
			var w_pick_r: float = (82.0 if bool(c.get("from_treasure", false)) else 48.0) * es
			if not NetworkManager.is_agent_clash_mode() and bpos.distance_to(area.global_position) <= w_pick_r:
				_try_bot_pickup_weapon_crate(ci, bot)
		elif bool(c.get("from_treasure", false)) and bpos.distance_to(area.global_position) <= 48.0 * es:
			if p_type == "health" and b_hp >= b_max_hp * 0.95:
				continue
			_on_crate_body_entered(bot, ci)


func _build_nav_grid() -> void:
	_nav_cell_size = clampf(56.0 * entity_scale, 36.0, 72.0)
	_nav_cols = maxi(4, int(ceil(arena_width / _nav_cell_size)))
	_nav_rows = maxi(4, int(ceil(arena_height / _nav_cell_size)))
	_nav_grid = AStarGrid2D.new()
	_nav_grid.region = Rect2i(0, 0, _nav_cols, _nav_rows)
	_nav_grid.cell_size = Vector2(_nav_cell_size, _nav_cell_size)
	_nav_grid.offset = Vector2(_nav_cell_size * 0.5, _nav_cell_size * 0.5)
	_nav_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_nav_grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_nav_grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	_nav_grid.update()

	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	if space != null:
		var q_shape := RectangleShape2D.new()
		q_shape.size = Vector2(_nav_cell_size * 0.68, _nav_cell_size * 0.82)
		var q_params := PhysicsShapeQueryParameters2D.new()
		q_params.shape = q_shape
		q_params.collision_mask = 1
		for cy in range(_nav_rows):
			for cx in range(_nav_cols):
				var cell := Vector2i(cx, cy)
				var pos: Vector2 = _nav_grid.get_point_position(cell)
				q_params.transform = Transform2D(0.0, pos)
				if not space.intersect_shape(q_params, 1).is_empty():
					_nav_grid.set_point_solid(cell, true)

		# Encourage platform-hugging routes (weight 1.0) vs open-air flight (weight 1.28)
		for cy in range(_nav_rows):
			for cx in range(_nav_cols):
				var cell := Vector2i(cx, cy)
				if _nav_grid.is_point_solid(cell):
					continue
				var near_floor: bool = false
				for dy in [1, 2]:
					if cy + dy < _nav_rows and _nav_grid.is_point_solid(Vector2i(cx, cy + dy)):
						near_floor = true
						break
				_nav_grid.set_point_weight_scale(cell, 1.0 if near_floor else 1.28)
	_nav_grid_ready = true


func _world_to_nav_cell(world_pos: Vector2) -> Vector2i:
	var cx: int = clampi(int(floor(world_pos.x / _nav_cell_size)), 0, _nav_cols - 1)
	var cy: int = clampi(int(floor(world_pos.y / _nav_cell_size)), 0, _nav_rows - 1)
	return Vector2i(cx, cy)


func _has_clear_nav_corridor(space: PhysicsDirectSpaceState2D, a: Vector2, b: Vector2) -> bool:
	var diff: Vector2 = b - a
	var d_len: float = diff.length()
	if d_len <= 1.0:
		return true
	var perp: Vector2 = Vector2(-diff.y, diff.x) / d_len * (14.0 * entity_scale)
	for side in [-1.0, 1.0]:
		var off: Vector2 = perp * side
		var ray := PhysicsRayQueryParameters2D.create(a + off, b + off, 1)
		if not space.intersect_ray(ray).is_empty():
			return false
	return true


func _nearest_walkable_cell(world_pos: Vector2) -> Vector2i:
	if _nav_grid == null:
		return Vector2i(-1, -1)
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var base: Vector2i = _world_to_nav_cell(world_pos)
	if not _nav_grid.is_point_solid(base):
		if space == null or space.intersect_ray(PhysicsRayQueryParameters2D.create(world_pos, _nav_grid.get_point_position(base), 1)).is_empty():
			return base
	var best_los := Vector2i(-1, -1)
	var best_los_d: float = 1e12
	var best_any := Vector2i(-1, -1)
	var best_any_d: float = 1e12
	for cy in range(maxi(0, base.y - 5), mini(_nav_rows, base.y + 6)):
		for cx in range(maxi(0, base.x - 5), mini(_nav_cols, base.x + 6)):
			var c := Vector2i(cx, cy)
			if _nav_grid.is_point_solid(c):
				continue
			var p: Vector2 = _nav_grid.get_point_position(c)
			var d: float = world_pos.distance_squared_to(p)
			if d < best_any_d:
				best_any_d = d
				best_any = c
			if space == null or space.intersect_ray(PhysicsRayQueryParameters2D.create(world_pos, p, 1)).is_empty():
				if d < best_los_d:
					best_los_d = d
					best_los = c
	return best_los if best_los.x >= 0 else best_any


func find_nav_path(from_pos: Vector2, to_pos: Vector2) -> PackedVector2Array:
	if not _nav_grid_ready or _nav_grid == null:
		_build_nav_grid()
	if _nav_grid == null:
		return PackedVector2Array([to_pos])
	var start_cell: Vector2i = _nearest_walkable_cell(from_pos)
	var end_cell: Vector2i = _nearest_walkable_cell(to_pos)
	if start_cell.x < 0 or end_cell.x < 0 or start_cell == end_cell:
		return PackedVector2Array([to_pos])
	var raw: PackedVector2Array = _nav_grid.get_point_path(start_cell, end_cell)
	if raw.is_empty():
		return PackedVector2Array([to_pos])
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	if space == null or raw.size() <= 2:
		raw.append(to_pos)
		return raw
	# Greedy line-of-sight string-pulling for smooth obstacle-hugging routes
	var smoothed := PackedVector2Array()
	var anchor: Vector2 = from_pos
	var i: int = 0
	while i < raw.size():
		var farthest: int = i
		var j: int = mini(raw.size() - 1, i + 10)
		while j > i:
			if _has_clear_nav_corridor(space, anchor, raw[j]):
				farthest = j
				break
			j -= 1
		smoothed.append(raw[farthest])
		anchor = raw[farthest]
		i = farthest + 1
	if smoothed.is_empty() or smoothed[smoothed.size() - 1].distance_to(to_pos) > 8.0:
		smoothed.append(to_pos)
	return smoothed


func get_bot_pickup_target(bot: Node2D, max_dist: float = 520.0, in_combat: bool = false) -> Dictionary:
	var result: Dictionary = {"found": false, "pos": Vector2.ZERO, "score": -1.0}
	if not is_instance_valid(bot) or (bot.has_method("is_alive") and not bot.is_alive()):
		return result
	var es: float = entity_scale
	var bpos: Vector2 = bot.global_position
	var b_hp: float = float(bot.get("health")) if "health" in bot else 100.0
	var b_max_hp: float = float(bot.get("max_health")) if "max_health" in bot else 100.0
	var hp_ratio: float = b_hp / maxf(b_max_hp, 1.0)
	var agent_mode: bool = NetworkManager.is_agent_clash_mode()
	var can_ult: bool = bot.has_method("can_collect_ult_point") and bot.can_collect_ult_point()
	var can_throw: bool = bot.has_method("can_grab_throwable") and bot.can_grab_throwable()
	var cur_w: int = int(bot.get("current_weapon_id")) if "current_weapon_id" in bot else -1
	var w_cd: float = float(bot.get("_bot_weapon_pickup_cd")) if "_bot_weapon_pickup_cd" in bot else 0.0
	var loot_focus: float = float(bot.get("_bot_loot_focus_timer")) if "_bot_loot_focus_timer" in bot else 0.0
	var loot_origin: Vector2 = bot.get("_bot_loot_origin") as Vector2 if "_bot_loot_origin" in bot else bpos
	var best_score: float = -1.0
	var best_pos: Vector2 = Vector2.ZERO
	var inv_es: float = 1.0 / maxf(0.25, es)

	# 0. Immediately sweep up loot from a treasure box this bot just opened
	if loot_focus > 0.0:
		var found_loot: bool = false
		for c in _crate_nodes:
			if not bool(c["active"]) or not bool(c.get("from_treasure", false)):
				continue
			var area: Area2D = c["area"] as Area2D
			if not is_instance_valid(area):
				continue
			var p_type: String = str(c["type"])
			var val: int = int(c["val"])
			if p_type == "weapon" and (agent_mode or val == cur_w):
				continue
			if p_type == "bomb" and (agent_mode or not NetworkManager.allow_explosives):
				continue
			if p_type == "health" and hp_ratio >= 0.95:
				continue
			var land_pos: Vector2 = c.get("target_pos", area.global_position) as Vector2
			if land_pos.distance_to(loot_origin) <= 180.0 * es:
				var d: float = bpos.distance_to(land_pos) * inv_es
				var sc: float = (330.0 if p_type == "weapon" else 250.0) - d * 0.25
				if sc > best_score:
					best_score = sc
					best_pos = land_pos
					found_loot = true
		if found_loot:
			result["found"] = true
			result["pos"] = best_pos
			result["score"] = best_score
			return result
		elif loot_focus < 4.9:
			# All treasure drops already picked up
			bot.set("_bot_loot_focus_timer", 0.0)

	# 1. Ready Treasure Boxes & Heal/Boost Stations
	for node in _interactables:
		if not is_instance_valid(node):
			continue
		var d: float = bpos.distance_to(node.global_position)
		if d > max_dist:
			continue
		var dn: float = d * inv_es
		var base_pri: float = 0.0
		if node is InteractableTreasureBox and (node as InteractableTreasureBox).cooldown_left <= 0.0:
			base_pri = 132.0 if not in_combat else (122.0 if dn <= 220.0 else 0.0)
		elif node is InteractableHealStation and (node as InteractableHealStation).cooldown_left <= 0.0:
			if hp_ratio < 0.55 and not in_combat:
				base_pri = 135.0
			elif hp_ratio <= 0.30 and in_combat and dn <= 260.0:
				base_pri = 125.0
		elif node is InteractableBoostShrine and (node as InteractableBoostShrine).cooldown_left <= 0.0 and not in_combat:
			base_pri = 65.0
		if base_pri > 0.0:
			var sc: float = base_pri - dn * 0.14
			if sc > best_score:
				best_score = sc
				best_pos = node.global_position

	# 2. Floating Ult Orbs (Agent Clash)
	if can_ult:
		for up in _ult_pickups:
			if not is_instance_valid(up):
				continue
			var d: float = bpos.distance_to(up.global_position)
			var dn: float = d * inv_es
			if d <= max_dist and (not in_combat or dn <= 180.0):
				var sc: float = 115.0 - dn * 0.15
				if sc > best_score:
					best_score = sc
					best_pos = up.global_position

	# 3. Ground Crates & Treasure Drops (ability orbs, ult_full, floor weapons, health, bombs, throwables)
	for c in _crate_nodes:
		if not bool(c["active"]):
			continue
		var area: Area2D = c["area"] as Area2D
		if not is_instance_valid(area):
			continue
		var d: float = bpos.distance_to(area.global_position)
		if d > max_dist:
			continue
		var dn: float = d * inv_es
		var p_type: String = str(c["type"])
		var val: int = int(c["val"])
		var base_pri: float = 0.0
		match p_type:
			"ult_full":
				if agent_mode:
					base_pri = 150.0 if (not in_combat or dn <= 220.0) else 0.0
			"abil_orb":
				if agent_mode:
					base_pri = 130.0 if (not in_combat or dn <= 180.0) else 0.0
			"health":
				if hp_ratio < 0.55 and not in_combat:
					base_pri = 135.0
				elif hp_ratio <= 0.30 and in_combat and dn <= 260.0:
					base_pri = 125.0
				elif hp_ratio < 0.75 and dn <= 90.0:
					base_pri = 105.0
			"weapon":
				if not agent_mode and val != cur_w:
					var is_treasure_gun: bool = bool(c.get("from_treasure", false)) or val == 17 or val == 22 or val == 12
					if is_treasure_gun:
						if not in_combat or dn <= 220.0:
							base_pri = 138.0
					elif w_cd <= 0.0 and not in_combat and dn <= 155.0:
						# Floor guns are optional: only detour slightly if already passing close by
						base_pri = 36.0
			"bomb":
				if not agent_mode and NetworkManager.allow_explosives and not in_combat:
					base_pri = 92.0 if bool(c.get("from_treasure", false)) else 58.0
			"throwable":
				if agent_mode and can_throw and not in_combat:
					base_pri = 68.0
		if base_pri > 0.0:
			var sc: float = base_pri - dn * 0.14
			if sc > best_score:
				best_score = sc
				best_pos = area.global_position

	if best_score > 0.0:
		result["found"] = true
		result["pos"] = best_pos
		result["score"] = best_score
	return result


func _apply_pickup_weapon_sprite(w_spr: Sprite2D, w_id: int) -> void:
	var eq_key: String = ProfileManager.get_equipped_gun_skin(w_id)
	var spec: Dictionary = WeaponData.get_weapon_sprite_spec(w_id, ProfileManager.get_equipped_gun_skin_row(w_id))
	w_spr.texture = spec["tex"] as Texture2D
	w_spr.hframes = int(spec["hframes"])
	w_spr.vframes = int(spec["vframes"])
	w_spr.frame = int(spec["frame"])
	w_spr.modulate = ProfileManager.get_gun_skin_tint(w_id, eq_key)
	w_spr.scale = Vector2(0.313, 0.313) if w_id == 17 else (Vector2(0.295, 0.295) if w_id == 12 else Vector2(0.278, 0.278))
	var halo: Node2D = w_spr.get_node_or_null("PickupHalo") as Node2D
	if halo == null:
		halo = _PickupGunHalo.new()
		halo.name = "PickupHalo"
		halo.show_behind_parent = true
		w_spr.add_child(halo)
	var inv_s: float = 1.0 / maxf(0.1, w_spr.scale.x)
	halo.scale = Vector2(inv_s, inv_s)


func _pick_safest_spawn() -> Vector2:
	if _spawn_points.is_empty():
		return Vector2(640.0, 320.0)
	var es: float = entity_scale
	var occupied: Array[Vector2] = []
	if is_instance_valid(_players_container):
		for ch in _players_container.get_children():
			if ch is Node2D and (not ch.has_method("is_alive") or ch.is_alive()):
				occupied.append((ch as Node2D).global_position)
	if occupied.is_empty():
		return _spawn_points[randi() % _spawn_points.size()]

	var candidates: Array[Vector2] = []
	var space := get_world_2d().direct_space_state
	var margin: float = 90.0 * es
	for sp in _spawn_points:
		candidates.append(sp)
		for off_x in [140.0, -140.0, 280.0, -280.0]:
			var cand: Vector2 = sp + Vector2(off_x * es, 0.0)
			if cand.x < margin or cand.x > arena_width - margin:
				continue
			var wall_hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(sp, cand + Vector2(signf(off_x) * 24.0 * es, 0.0), 1))
			if not wall_hit.is_empty():
				continue
			var floor_hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(cand, cand + Vector2(0.0, 64.0 * es), 1))
			if floor_hit.is_empty():
				continue
			candidates.append(cand)

	if _is_organic_map or not _organic_walkable_spots.is_empty():
		for wk in _organic_walkable_spots:
			candidates.append(wk)
	else:
		# Also generate well-spaced points along walkable floors/platforms
		for r in _static_platform_rects:
			if r.size.x < 160.0 * es:
				continue
			if r.size.y > 120.0 * es and r.position.y < arena_height - 160.0 * es:
				continue
			var sy: float = r.position.y - 38.0 * es
			if sy < margin or sy > arena_height - 60.0 * es:
				continue
			var sx: float = maxf(96.0 * es, r.position.x + 64.0 * es)
			var ex: float = minf(arena_width - 96.0 * es, r.position.x + r.size.x - 64.0 * es)
			var x: float = sx
			while x <= ex:
				var pt := Vector2(x, sy)
				var clear_hit := space.intersect_ray(PhysicsRayQueryParameters2D.create(pt + Vector2(0.0, -28.0 * es), pt + Vector2(0.0, 12.0 * es), 1))
				if clear_hit.is_empty():
					candidates.append(pt)
				x += 180.0 * es

	var best_pos: Vector2 = _spawn_points[0]
	var best_min_d: float = -1.0
	var gun_near_d: float = 85.0 * es
	for cand in candidates:
		var near_gun: bool = false
		for ce in _crate_nodes:
			if bool(ce.get("active", false)) and str(ce.get("type", "")) == "weapon":
				var ca: Node2D = ce.get("area") as Node2D
				if is_instance_valid(ca) and cand.distance_to(ca.global_position) < gun_near_d:
					near_gun = true
					break
		if near_gun:
			continue
		var min_d: float = 1e9
		for occ in occupied:
			var d: float = cand.distance_to(occ)
			if d < min_d:
				min_d = d
		if min_d > best_min_d:
			best_min_d = min_d
			best_pos = cand
	return best_pos


const BOT_WORD_A: Array[String] = [
	"Shadow", "Neon", "Iron", "Turbo", "Frost", "Blaze",
	"Ghost", "Cyber", "Storm", "Pixel", "Venom", "Rogue",
	"Nova", "Apex", "Crimson", "Steel", "Lunar", "Solar",
	"Silent", "Hyper", "Rapid", "Cobalt", "Vortex", "Phantom"
]
const BOT_WORD_B: Array[String] = [
	"Fox", "Viper", "Wolf", "Hawk", "Byte", "King",
	"Rider", "Ninja", "Raven", "Titan", "Strike", "Falcon",
	"Knight", "Hunter", "Phoenix", "Spark", "Fang", "Drifter",
	"Sniper", "Blade", "Rex", "Flare", "Arrow", "Bolt"
]
var _used_bot_names: Dictionary = {}


func _generate_bot_username() -> String:
	while not NetworkManager.pending_mock_bot_names.is_empty():
		var forced: String = str(NetworkManager.pending_mock_bot_names.pop_front())
		if not _used_bot_names.has(forced):
			_used_bot_names[forced] = true
			return forced
	if not NetworkManager.active_server_region.is_empty():
		var reg_pool: Array[String] = NetworkManager.get_regional_bot_names(NetworkManager.active_server_region)
		if not reg_pool.is_empty():
			for _attempt in range(40):
				var rcand: String = reg_pool[randi() % reg_pool.size()]
				if not _used_bot_names.has(rcand):
					_used_bot_names[rcand] = true
					return rcand
	for _attempt in range(30):
		var cand: String = BOT_WORD_A[randi() % BOT_WORD_A.size()] + BOT_WORD_B[randi() % BOT_WORD_B.size()]
		if not _used_bot_names.has(cand):
			_used_bot_names[cand] = true
			return cand
	var fallback: String = "%s%s%d" % [BOT_WORD_A[randi() % BOT_WORD_A.size()], BOT_WORD_B[randi() % BOT_WORD_B.size()], randi() % 99]
	_used_bot_names[fallback] = true
	return fallback


var _chase_agent_pool: Array[int] = []
var _chase_orbs: Array[Dictionary] = []
var _chase_reveal_timer: float = 0.0
var _chase_reveal_cam: Camera2D = null
var _chase_reveal_overlay: Node2D = null


func _pop_unique_chase_agent() -> int:
	if _chase_agent_pool.is_empty():
		for ai in range(AgentData.AGENTS.size()):
			_chase_agent_pool.append(ai)
		_chase_agent_pool.shuffle()
	return int(_chase_agent_pool.pop_back())


func _spawn_all_participants() -> void:
	NetworkManager.clear_bot_stats()
	_used_bot_names.clear()
	_chase_agent_pool.clear()
	var reuse_chase_roster: bool = NetworkManager.is_chase_mode() and NetworkManager.chase_use_rematch_roster and not NetworkManager.chase_rematch_roster.is_empty()
	NetworkManager.chase_use_rematch_roster = false
	if NetworkManager.is_chase_mode():
		for ai in range(AgentData.AGENTS.size()):
			_chase_agent_pool.append(ai)
		_chase_agent_pool.shuffle()
	var peer_ids: Array = NetworkManager.players.keys()
	peer_ids.sort()

	for i in range(peer_ids.size()):
		var pid: int = int(peer_ids[i])
		var pinfo: Dictionary = NetworkManager.players[pid]
		var spawn_pos: Vector2 = _pick_safest_spawn()
		var player := PLAYER_SCENE.instantiate()
		player.name = "Player_%d" % pid
		var p_avatar: Dictionary = pinfo.get("avatar", {})
		if NetworkManager.is_chase_mode():
			var chase_aid: int = -1
			if reuse_chase_roster and not NetworkManager.is_network_active() and NetworkManager.chase_rematch_local_agent >= 0:
				chase_aid = NetworkManager.chase_rematch_local_agent
				_chase_agent_pool.erase(chase_aid)
			else:
				chase_aid = _pop_unique_chase_agent()
			if not NetworkManager.is_network_active():
				NetworkManager.chase_rematch_local_agent = chase_aid
			p_avatar = ProfileManager.build_archetype_avatar_dict(chase_aid)
		elif not NetworkManager.is_network_active():
			p_avatar = ProfileManager.to_dict()
		player.setup_player(
			pid,
			str(pinfo.get("name", "Trooper")),
			int(pinfo.get("color_index", i % NetworkManager.TEAM_COLORS.size())),
			false,
			_spawn_points,
			int(pinfo.get("team", i % 2)),
			p_avatar
		)
		player.global_position = spawn_pos
		if player.has_method("apply_world_scale"):
			player.apply_world_scale(entity_scale, camera_zoom_mult)
		_players_container.add_child(player)
		if player.is_local_human:
			var cam: Camera2D = player.get_node_or_null("Camera2D") as Camera2D
			if cam != null:
				cam.limit_left = -10000000
				cam.limit_top = -10000000
				cam.limit_right = 10000000
				cam.limit_bottom = 10000000
			_hud.bind_local_player(player)

	if NetworkManager.is_shooting_range_mode():
		_init_shooting_range()
		return

	var max_b: int = _get_max_bots_allowed()
	var target_bots: int = clampi(NetworkManager.test_bot_count, 1, max_b) if NetworkManager.is_test_mode() else clampi(NetworkManager.bot_count, 0, max_b)
	if NetworkManager.is_test_mode():
		NetworkManager.test_bot_count = target_bots
	else:
		NetworkManager.bot_count = target_bots
	if reuse_chase_roster:
		var saved_list: Array[Dictionary] = NetworkManager.chase_rematch_roster.duplicate(true)
		NetworkManager.chase_rematch_roster.clear()
		for bi in range(saved_list.size()):
			_spawn_bot(bi + 1, saved_list[bi])
	else:
		if NetworkManager.is_chase_mode():
			NetworkManager.chase_rematch_roster.clear()
		if NetworkManager.is_team_mode():
			NetworkManager.ensure_bot_team_assignments()
		if not NetworkManager.is_test_mode() and target_bots > 0:
			NetworkManager.ensure_lobby_bot_roster()
		for b in range(target_bots):
			var preset: Dictionary = NetworkManager.lobby_bot_roster[b] if (not NetworkManager.is_test_mode() and b < NetworkManager.lobby_bot_roster.size()) else {}
			_spawn_bot(b + 1, preset)
	if NetworkManager.is_team_mode():
		for ch in _players_container.get_children():
			if is_instance_valid(ch) and ch.has_method("_apply_team_visuals"):
				ch.call("_apply_team_visuals")


func _on_network_players_updated() -> void:
	_sync_late_network_players()
	if NetworkManager.is_chase_mode() and not NetworkManager.match_over and NetworkManager.chase_chaser_id == 0:
		_init_chase_match()


func _init_chase_match() -> void:
	NetworkManager.reset_chase_state()
	var parts: Array = NetworkManager.get_players_cached()
	if parts.is_empty():
		return
	for p in parts:
		if is_instance_valid(p):
			NetworkManager.chase_scores[int(p.get("peer_id"))] = 0
	if NetworkManager.is_network_active() and not multiplayer.is_server():
		return
	var chosen_id: int = 0
	var want_id: int = NetworkManager.chase_next_chaser_id
	NetworkManager.chase_next_chaser_id = 0
	if want_id != 0:
		for p in parts:
			if is_instance_valid(p) and int(p.get("peer_id")) == want_id:
				chosen_id = want_id
				break
	var preselected: bool = (chosen_id != 0) or NetworkManager.is_test_mode()
	if chosen_id == 0:
		if NetworkManager.is_test_mode():
			for p in parts:
				if is_instance_valid(p) and bool(p.get("is_local_human")):
					chosen_id = int(p.get("peer_id"))
					break
		if chosen_id == 0:
			var pick: Node = parts[randi() % parts.size()]
			chosen_id = int(pick.get("peer_id"))
	var orb_count: int = maxi(1, floori(float(parts.size()) / 2.0))
	var orb_positions: Array[Vector2] = _pick_chase_orb_positions(orb_count)
	if NetworkManager.is_network_active():
		_sync_chase_init_rpc.rpc(chosen_id, orb_positions, preselected)
	else:
		_apply_chase_init_local(chosen_id, orb_positions, preselected)


@rpc("authority", "call_local", "reliable")
func _sync_chase_init_rpc(chaser_id: int, orb_positions: Array, skip_roulette: bool = false) -> void:
	var typed_pos: Array[Vector2] = []
	for op in orb_positions:
		typed_pos.append(op as Vector2)
	_apply_chase_init_local(chaser_id, typed_pos, skip_roulette)


func set_chase_practice_role(make_chaser: bool) -> void:
	if not NetworkManager.is_chase_mode() or not NetworkManager.is_test_mode():
		return
	var local_pid: int = 1
	var bot_pid: int = 0
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p):
			continue
		p.set("is_dead", false)
		p.set("is_chase_soul", false)
		p.set("health", int(p.get("max_health")))
		var pid: int = int(p.get("peer_id"))
		if bool(p.get("is_local_human")):
			local_pid = pid
		elif bot_pid == 0:
			bot_pid = pid
	var target_id: int = local_pid if make_chaser else (bot_pid if bot_pid != 0 else local_pid)
	var orb_pts: Array[Vector2] = get_active_chase_orb_positions()
	_apply_chase_init_local(target_id, orb_pts, true)


func _apply_chase_init_local(chaser_id: int, orb_positions: Array[Vector2] = [], skip_roulette: bool = false) -> void:
	NetworkManager.chase_chaser_id = chaser_id
	_spawn_chase_orbs_from_positions(orb_positions)
	var chaser_name: String = "Player"
	var entries: Array[Dictionary] = []
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p):
			continue
		var pid: int = int(p.get("peer_id"))
		var pnm: String = str(p.get("player_name"))
		NetworkManager.chase_scores[pid] = int(NetworkManager.chase_scores.get(pid, 0))
		if p.has_method("set_chase_role"):
			p.call("set_chase_role", pid == chaser_id, false)
		if pid == chaser_id:
			chaser_name = pnm
		entries.append({
			"peer_id": pid,
			"name": pnm,
			"is_local": bool(p.get("is_local_human")),
			"archetype_id": int(p.get("archetype_id")),
			"skin_id": int(p.get("skin_id")),
			"torso_id": int(p.get("torso_id")),
			"head_id": int(p.get("head_id"))
		})
	NetworkManager.chase_state_updated.emit()
	var grant_start_grace := func():
		for p in NetworkManager.get_players_cached():
			if not is_instance_valid(p):
				continue
			if int(p.get("peer_id")) == chaser_id:
				p.set("chase_catch_grace", 3.0)
			else:
				p.set("invis_timer", 3.0)
				p.set("spawn_invuln_timer", 3.0)

	if not skip_roulette and _hud != null and _hud.has_method("start_chase_roulette") and not entries.is_empty():
		_start_countdown = 5.0
		var local_is_c: bool = (chaser_id == (multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1))
		_hud.call("start_chase_roulette", entries, chaser_id, func():
			_start_countdown = 0.0
			grant_start_grace.call()
			if _hud != null and _hud.has_method("show_chase_startup_popup"):
				_hud.call("show_chase_startup_popup", chaser_name, local_is_c, chaser_id)
		)
	else:
		_start_countdown = 0.0
		grant_start_grace.call()
		var local_is_c2: bool = (chaser_id == (multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1))
		if _hud != null and _hud.has_method("show_chase_startup_popup"):
			_hud.call("show_chase_startup_popup", chaser_name, local_is_c2, chaser_id)


func _tick_chase_mode(delta: float) -> void:
	if NetworkManager.is_network_active() and not multiplayer.is_server():
		return
	_tick_chase_orbs(delta)
	var players_list: Array = NetworkManager.get_players_cached()
	var chaser: Node2D = null
	var runners: Array[Node2D] = []
	for p in players_list:
		if not is_instance_valid(p) or bool(p.get("is_dead")):
			continue
		if bool(p.get("is_chase_soul")):
			continue
		if bool(p.get("is_chase_chaser")):
			chaser = p as Node2D
		else:
			runners.append(p as Node2D)
	if chaser == null:
		return
	var chaser_pid: int = int(chaser.get("peer_id"))
	if NetworkManager.chase_elimination and runners.is_empty():
		NetworkManager.add_chase_score(chaser_pid, 5000)
		NetworkManager.chase_chaser_won = true
		NetworkManager.chase_winner_chaser_id = chaser_pid
		if not NetworkManager.is_network_active() or multiplayer.is_server():
			NetworkManager.finish_match()
		return
	var catch_r: float = 66.0 * entity_scale
	var close_r: float = 175.0 * entity_scale
	var escape_r: float = 295.0 * entity_scale
	var can_catch: bool = float(chaser.get("chase_catch_grace")) <= 0.0

	for r in runners:
		if float(r.get("invis_timer")) > 0.0 or float(r.get("spawn_invuln_timer")) > 0.0:
			continue
		var r_pid: int = int(r.get("peer_id"))
		var d: float = chaser.global_position.distance_to(r.global_position)
		if can_catch and d <= catch_r:
			if NetworkManager.chase_elimination:
				var catch_num: int = NetworkManager.chase_caught_order.size() + 1
				var survive_bonus: int = 50 * int(pow(2.0, float(mini(catch_num - 1, 5))))
				var remaining_after: int = runners.size() - 1
				if NetworkManager.is_network_active():
					_sync_chase_catch_elim_rpc.rpc(chaser_pid, r_pid, survive_bonus, remaining_after <= 0)
				else:
					_apply_chase_catch_elim_local(chaser_pid, r_pid, survive_bonus, remaining_after <= 0)
			else:
				var far_pos: Vector2 = _pick_far_chase_spawn(r.global_position)
				if NetworkManager.is_network_active():
					_sync_chase_tag_swap_rpc.rpc(chaser_pid, r_pid, far_pos)
				else:
					_apply_chase_tag_swap_local(chaser_pid, r_pid, far_pos)
			return
		# Close-call escape score tracking
		if d <= close_r:
			r.set("_chase_close_threat", true)
		elif bool(r.get("_chase_close_threat")) and d >= escape_r:
			r.set("_chase_close_threat", false)
			if float(r.get("_chase_escape_cd")) <= 0.0:
				r.set("_chase_escape_cd", 6.0)
				var r_name: String = str(r.get("player_name"))
				if NetworkManager.is_network_active():
					_sync_chase_escape_rpc.rpc(r_pid, r_name, 40)
				else:
					_apply_chase_escape_local(r_pid, r_name, 40)


func _pick_far_chase_spawn(avoid_pos: Vector2) -> Vector2:
	if _spawn_points.is_empty():
		return Vector2(arena_width * 0.5, arena_height * 0.5)
	var far_cands: Array[Vector2] = []
	var best_sp: Vector2 = _spawn_points[0]
	var best_d: float = -1.0
	for sp in _spawn_points:
		var d: float = sp.distance_to(avoid_pos)
		if d > best_d:
			best_d = d
			best_sp = sp
		if d >= 380.0 * entity_scale:
			far_cands.append(sp)
	if not far_cands.is_empty():
		return far_cands[randi() % far_cands.size()]
	return best_sp


@rpc("authority", "call_local", "reliable")
func _sync_chase_catch_elim_rpc(chaser_pid: int, victim_pid: int, survive_bonus: int, all_caught: bool) -> void:
	_apply_chase_catch_elim_local(chaser_pid, victim_pid, survive_bonus, all_caught)


func _apply_chase_catch_elim_local(chaser_pid: int, victim_pid: int, survive_bonus: int, all_caught: bool) -> void:
	NetworkManager.add_chase_score(chaser_pid, 100)
	if victim_pid not in NetworkManager.chase_caught_order:
		NetworkManager.chase_caught_order.append(victim_pid)
	var chaser_name: String = "Chaser"
	var victim_name: String = "Runner"
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p):
			continue
		var pid: int = int(p.get("peer_id"))
		if pid == chaser_pid:
			chaser_name = str(p.get("player_name"))
		elif pid == victim_pid:
			victim_name = str(p.get("player_name"))
			if p.has_method("set_chase_role"):
				p.call("set_chase_role", false, true)
		elif not bool(p.get("is_chase_soul")) and not bool(p.get("is_dead")):
			NetworkManager.add_chase_score(pid, survive_bonus)
	NetworkManager.chase_state_updated.emit()
	if all_caught:
		NetworkManager.add_chase_score(chaser_pid, 5000)
		NetworkManager.chase_chaser_won = true
		NetworkManager.chase_winner_chaser_id = chaser_pid
		NetworkManager.chase_event.emit("ALL CAUGHT! CHASER %s WINS! (+5000)" % chaser_name.to_upper(), Color(1.0, 0.82, 0.25), chaser_pid, -1)
		if not NetworkManager.is_network_active() or multiplayer.is_server():
			NetworkManager.finish_match()
	else:
		NetworkManager.chase_event.emit("CAUGHT|Survivors +%d" % survive_bonus, Color(1.0, 0.44, 0.28), victim_pid, chaser_pid)


@rpc("authority", "call_local", "reliable")
func _sync_chase_tag_swap_rpc(old_chaser_pid: int, new_chaser_pid: int, far_pos: Vector2) -> void:
	_apply_chase_tag_swap_local(old_chaser_pid, new_chaser_pid, far_pos)


func _apply_chase_tag_swap_local(old_chaser_pid: int, new_chaser_pid: int, far_pos: Vector2) -> void:
	NetworkManager.add_chase_score(old_chaser_pid, 100)
	NetworkManager.chase_chaser_id = new_chaser_pid
	var old_name: String = "Chaser"
	var new_name: String = "Runner"
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p):
			continue
		var pid: int = int(p.get("peer_id"))
		if pid == old_chaser_pid:
			old_name = str(p.get("player_name"))
			if p.has_method("set_chase_role"):
				p.call("set_chase_role", false, false)
			p.set("_chase_close_threat", false)
			if p.has_method("_execute_touch_teleport_local"):
				p.call("_execute_touch_teleport_local", far_pos)
			else:
				(p as Node2D).global_position = far_pos
		elif pid == new_chaser_pid:
			new_name = str(p.get("player_name"))
			if p.has_method("set_chase_role"):
				p.call("set_chase_role", true, false)
			p.set("chase_catch_grace", 0.90)
			p.set("_chase_close_threat", false)
	NetworkManager.chase_state_updated.emit()
	NetworkManager.chase_event.emit("TAGGED|NEW CHASER!", Color(1.0, 0.56, 0.22), new_chaser_pid, old_chaser_pid)
	var local_pid: int = multiplayer.get_unique_id() if NetworkManager.is_network_active() else 1
	if _hud != null and _hud.has_method("show_chase_startup_popup"):
		_hud.call("show_chase_startup_popup", new_name, new_chaser_pid == local_pid, new_chaser_pid)


@rpc("authority", "call_local", "reliable")
func _sync_chase_escape_rpc(runner_pid: int, runner_name: String, pts: int) -> void:
	_apply_chase_escape_local(runner_pid, runner_name, pts)


func _apply_chase_escape_local(runner_pid: int, runner_name: String, pts: int) -> void:
	NetworkManager.add_chase_score(runner_pid, pts)
	NetworkManager.chase_event.emit("%s ESCAPED! +%d" % [runner_name, pts], Color(0.35, 0.96, 0.62), runner_pid, -1)


func on_chase_lightning_death(victim_pid: int) -> void:
	if not NetworkManager.is_chase_mode() or NetworkManager.match_over:
		return
	if NetworkManager.is_network_active():
		_sync_chase_lightning_death_rpc.rpc_id(1, victim_pid)
	else:
		_handle_chase_lightning_death_authority(victim_pid)


@rpc("any_peer", "call_local", "reliable")
func _sync_chase_lightning_death_rpc(victim_pid: int) -> void:
	if NetworkManager.is_network_active() and not multiplayer.is_server():
		return
	_handle_chase_lightning_death_authority(victim_pid)


func _handle_chase_lightning_death_authority(victim_pid: int) -> void:
	if NetworkManager.match_over:
		return
	var chaser_pid: int = NetworkManager.chase_chaser_id
	if victim_pid == chaser_pid:
		# Chaser died in Lightning Zone -> reveal all players on map, then Runners win by score!
		NetworkManager.chase_chaser_won = false
		NetworkManager.start_chase_reveal("CHASER DIED IN LIGHTNING! REVEALING ALL PLAYERS...")
		return

	# Runner died in Lightning Zone -> counts as caught!
	var alive_runners: int = 0
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p) or bool(p.get("is_dead")) or bool(p.get("is_chase_soul")):
			continue
		var pid: int = int(p.get("peer_id"))
		if pid == victim_pid:
			p.set("health", int(p.get("max_health")))
			(p as Node2D).global_position = Vector2(arena_width * 0.5, arena_height * 0.45)
		elif pid != chaser_pid:
			alive_runners += 1

	if NetworkManager.chase_elimination:
		var catch_num: int = NetworkManager.chase_caught_order.size() + 1
		var survive_bonus: int = 50 * int(pow(2.0, float(mini(catch_num - 1, 5))))
		if NetworkManager.is_network_active():
			_sync_chase_catch_elim_rpc.rpc(chaser_pid, victim_pid, survive_bonus, alive_runners <= 0)
		else:
			_apply_chase_catch_elim_local(chaser_pid, victim_pid, survive_bonus, alive_runners <= 0)
	else:
		var safe_pos: Vector2 = _pick_far_chase_spawn(Vector2(arena_width * 0.5, arena_height * 0.45))
		if NetworkManager.is_network_active():
			_sync_chase_tag_swap_rpc.rpc(chaser_pid, victim_pid, safe_pos)
		else:
			_apply_chase_tag_swap_local(chaser_pid, victim_pid, safe_pos)


@rpc("authority", "call_local", "reliable")
func _announce_chase_chaser_oob_rpc() -> void:
	_announce_chase_chaser_oob_local()


func _announce_chase_chaser_oob_local() -> void:
	NetworkManager.chase_chaser_won = false
	NetworkManager.chase_event.emit("CHASER DIED IN LIGHTNING! RUNNERS WIN!", Color(0.35, 0.96, 0.62), NetworkManager.chase_chaser_id, -1)


func _on_chase_reveal_started(reason: String) -> void:
	if not NetworkManager.is_chase_mode() or NetworkManager.match_over:
		return
	_chase_reveal_timer = 3.0
	NetworkManager.chase_event.emit(reason, Color(1.0, 0.86, 0.28), -1, -1)
	# Make all players (even souls) visible so everyone sees exact positions
	for p in NetworkManager.get_players_cached():
		if is_instance_valid(p):
			(p as Node2D).visible = true
	# Zoom camera out to full map overview
	if is_instance_valid(_chase_reveal_cam):
		_chase_reveal_cam.queue_free()
	_chase_reveal_cam = Camera2D.new()
	_chase_reveal_cam.position = Vector2(arena_width * 0.5, arena_height * 0.5)
	var vp_sz: Vector2 = get_viewport_rect().size
	var fit_z: float = minf(vp_sz.x / maxf(1.0, arena_width), vp_sz.y / maxf(1.0, arena_height)) * 0.92
	_chase_reveal_cam.zoom = Vector2(clampf(fit_z, 0.12, 1.0), clampf(fit_z, 0.12, 1.0))
	_chase_reveal_cam.enabled = true
	add_child(_chase_reveal_cam)
	_chase_reveal_cam.make_current()

	if is_instance_valid(_chase_reveal_overlay):
		_chase_reveal_overlay.queue_free()
	_chase_reveal_overlay = ChaseRevealMarkers.new()
	_chase_reveal_overlay.z_index = 200
	_chase_reveal_overlay.set("arena_ref", self)
	add_child(_chase_reveal_overlay)


class ChaseRevealMarkers extends Node2D:
	var arena_ref: Node = null
	var _t: float = 0.0
	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()
	func _draw() -> void:
		if not is_inside_tree():
			return
		var pulse: float = 0.85 + 0.15 * sin(_t * 8.0)
		var fnt: Font = ThemeDB.fallback_font
		for p in NetworkManager.get_players_cached():
			if not is_instance_valid(p):
				continue
			var pos: Vector2 = (p as Node2D).global_position
			var is_c: bool = bool(p.get("is_chase_chaser"))
			var is_s: bool = bool(p.get("is_chase_soul"))
			var col: Color = Color(1.0, 0.28, 0.22) if is_c else (Color(0.45, 0.90, 1.0) if is_s else Color(0.32, 0.98, 0.56))
			var tag: String = str(p.get("player_name")) + (" [CHASER]" if is_c else (" [SOUL]" if is_s else " [RUNNER]"))
			draw_circle(pos, 52.0 * pulse, Color(col.r, col.g, col.b, 0.24))
			draw_arc(pos, 48.0 * pulse, 0.0, TAU, 32, col, 5.0, true)
			draw_line(pos + Vector2(0.0, -52.0), pos + Vector2(0.0, -96.0), col, 4.0, true)
			if fnt != null:
				draw_string(fnt, pos + Vector2(-70.0, -104.0), tag, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 26, Color(0.02, 0.04, 0.08, 0.95))
				draw_string(fnt, pos + Vector2(-72.0, -106.0), tag, HORIZONTAL_ALIGNMENT_CENTER, 140.0, 26, col)


func _pick_chase_orb_positions(count: int, avoid: Array[Vector2] = []) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var cands: Array[Vector2] = _spawn_points.duplicate()
	cands.shuffle()
	for _i in range(count):
		var chosen: Vector2 = Vector2(randf_range(120.0, arena_width - 120.0), randf_range(120.0, arena_height - 140.0))
		var best_d: float = -1.0
		for sp in cands:
			var pt: Vector2 = sp + Vector2(randf_range(-42.0, 42.0), -26.0 * entity_scale)
			var min_d: float = 1e9
			for ex in result:
				min_d = minf(min_d, pt.distance_to(ex))
			for av in avoid:
				min_d = minf(min_d, pt.distance_to(av))
			if min_d > best_d:
				best_d = min_d
				chosen = pt
		result.append(chosen)
	return result


func _spawn_chase_orbs_from_positions(positions: Array[Vector2]) -> void:
	for o in _chase_orbs:
		var nd: Node = o.get("node") as Node
		if is_instance_valid(nd):
			nd.queue_free()
	_chase_orbs.clear()
	for i in range(positions.size()):
		var orb_nd := ChaseRedOrb.new()
		orb_nd.global_position = positions[i]
		orb_nd.scale = Vector2(entity_scale, entity_scale)
		orb_nd.z_index = 35
		_world_geometry.add_child(orb_nd)
		_chase_orbs.append({
			"idx": i,
			"pos": positions[i],
			"active": true,
			"respawn_timer": 0.0,
			"node": orb_nd
		})


func get_active_chase_orb_positions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for o in _chase_orbs:
		if bool(o.get("active", false)):
			out.append(o["pos"] as Vector2)
	return out


func _tick_chase_orbs(delta: float) -> void:
	var players_list: Array = NetworkManager.get_players_cached()
	var pick_r: float = 46.0 * entity_scale
	for o in _chase_orbs:
		var idx: int = int(o["idx"])
		if not bool(o["active"]):
			var rem: float = float(o["respawn_timer"]) - delta
			if rem <= 0.0:
				var active_pts: Array[Vector2] = get_active_chase_orb_positions()
				var new_pts: Array[Vector2] = _pick_chase_orb_positions(1, active_pts)
				var np: Vector2 = new_pts[0] if not new_pts.is_empty() else (o["pos"] as Vector2)
				if NetworkManager.is_network_active():
					_sync_chase_orb_respawn_rpc.rpc(idx, np)
				else:
					_apply_chase_orb_respawn_local(idx, np)
			else:
				o["respawn_timer"] = rem
			continue
		var opos: Vector2 = o["pos"] as Vector2
		for p in players_list:
			if not is_instance_valid(p) or bool(p.get("is_dead")) or bool(p.get("is_chase_soul")):
				continue
			if (p as Node2D).global_position.distance_to(opos) <= pick_r:
				var pid: int = int(p.get("peer_id"))
				if NetworkManager.is_network_active():
					_sync_chase_orb_collect_rpc.rpc(idx, pid)
				else:
					_apply_chase_orb_collect_local(idx, pid)
				break


@rpc("authority", "call_local", "reliable")
func _sync_chase_orb_collect_rpc(orb_idx: int, collector_pid: int) -> void:
	_apply_chase_orb_collect_local(orb_idx, collector_pid)


func _apply_chase_orb_collect_local(orb_idx: int, collector_pid: int) -> void:
	if orb_idx < 0 or orb_idx >= _chase_orbs.size():
		return
	var o: Dictionary = _chase_orbs[orb_idx]
	o["active"] = false
	o["respawn_timer"] = 20.0
	var nd: Node2D = o.get("node") as Node2D
	if is_instance_valid(nd):
		nd.visible = false
	for p in NetworkManager.get_players_cached():
		if is_instance_valid(p) and int(p.get("peer_id")) == collector_pid:
			if p.has_method("collect_chase_red_orb"):
				p.call("collect_chase_red_orb")
			break


@rpc("authority", "call_local", "reliable")
func _sync_chase_orb_respawn_rpc(orb_idx: int, new_pos: Vector2) -> void:
	_apply_chase_orb_respawn_local(orb_idx, new_pos)


func _apply_chase_orb_respawn_local(orb_idx: int, new_pos: Vector2) -> void:
	if orb_idx < 0 or orb_idx >= _chase_orbs.size():
		return
	var o: Dictionary = _chase_orbs[orb_idx]
	o["active"] = true
	o["respawn_timer"] = 0.0
	o["pos"] = new_pos
	var nd: Node2D = o.get("node") as Node2D
	if is_instance_valid(nd):
		nd.global_position = new_pos
		nd.visible = true


class _CamCull:
	static func get_rect(node: Node, margin: float = 280.0) -> Rect2:
		return NetworkManager.get_camera_view_rect(node, margin)

	static func is_visible(node: Node2D, margin: float = 280.0) -> bool:
		return NetworkManager.is_pos_in_camera_view(node, margin)


class ChaseRedOrb extends Node2D:
	var _t: float = 0.0
	func _process(delta: float) -> void:
		_t += delta
		if _CamCull.is_visible(self, 220.0):
			queue_redraw()
	func _draw() -> void:
		var bob_y: float = sin(_t * 4.2) * 5.0
		var pulse: float = 0.85 + 0.15 * sin(_t * 6.5)
		var c := Vector2(0.0, bob_y)
		draw_circle(c, 22.0 * pulse, Color(1.0, 0.14, 0.18, 0.22))
		draw_arc(c, 18.0 * pulse, 0.0, TAU, 24, Color(1.0, 0.28, 0.24, 0.85), 2.5, true)
		draw_circle(c, 12.5, Color(0.95, 0.12, 0.16, 0.96))
		draw_circle(c + Vector2(-3.5, -3.5), 4.8, Color(1.0, 0.72, 0.70, 0.92))
		for k in range(3):
			var ang: float = _t * 3.4 + float(k) * (TAU / 3.0)
			draw_circle(c + Vector2.from_angle(ang) * 20.0, 2.6, Color(1.0, 0.45, 0.32, 0.90))


func _sync_late_network_players() -> void:
	if not NetworkManager.is_network_active() or _players_container == null:
		return
	var peer_ids: Array = NetworkManager.players.keys()
	peer_ids.sort()
	for i in range(peer_ids.size()):
		var pid: int = int(peer_ids[i])
		var node_name: String = "Player_%d" % pid
		if _players_container.get_node_or_null(node_name) != null:
			continue
		var pinfo: Dictionary = NetworkManager.players[pid]
		var spawn_pos: Vector2 = _pick_safest_spawn()
		var player := PLAYER_SCENE.instantiate()
		player.name = node_name
		var p_avatar: Dictionary = pinfo.get("avatar", {})
		player.setup_player(
			pid,
			str(pinfo.get("name", "Trooper")),
			int(pinfo.get("color_index", i % NetworkManager.TEAM_COLORS.size())),
			false,
			_spawn_points,
			int(pinfo.get("team", i % 2)),
			p_avatar
		)
		player.global_position = spawn_pos
		if player.has_method("apply_world_scale"):
			player.apply_world_scale(entity_scale, camera_zoom_mult)
		_players_container.add_child(player)


func _pick_bot_archetype(bot_index: int) -> int:
	var count: int = ProfileManager.ARCHETYPES.size()
	var default_idx: int = (bot_index * 3 + 1) % count
	if not NetworkManager.unique_agents:
		return randi() % count
	# Unique agents: no duplicates among the player, peers, and all existing bots
	var used: Dictionary = {}
	if is_instance_valid(_players_container):
		for ch in _players_container.get_children():
			if is_instance_valid(ch) and not ch.is_queued_for_deletion() and "archetype_id" in ch:
				used[int(ch.get("archetype_id"))] = true
	for pid in NetworkManager.players:
		var pinfo: Dictionary = NetworkManager.players[pid] as Dictionary
		var av: Dictionary = pinfo.get("avatar", {}) as Dictionary
		if av.has("archetype_id"):
			used[int(av["archetype_id"])] = true
	used[ProfileManager.archetype_id] = true
	var available: Array[int] = []
	for i in range(count):
		if not used.has(i):
			available.append(i)
	if not available.is_empty():
		return available[randi() % available.size()]
	return default_idx


func _apply_random_custom_bot_avatar(av: Dictionary) -> void:
	var dummy_parts: Array[int] = ProfileManager.get_dummy_part_ids()
	if dummy_parts.is_empty():
		return
	var pick_dummy_part := func() -> int:
		return dummy_parts[randi() % dummy_parts.size()]
	av["skin_id"] = pick_dummy_part.call()
	av["torso_id"] = pick_dummy_part.call()
	av["legs_id"] = pick_dummy_part.call()
	av["hands_id"] = pick_dummy_part.call()

	var head_pool: Array[int] = [-1]
	for pid in dummy_parts:
		if ResourceLoader.exists(ModularCharacter.get_part_texture_path("head", pid)):
			head_pool.append(pid)
	for i in range(ProfileManager.SHOP_HAT_NAMES.size()):
		var hid: int = ModularCharacter.SHOP_HAT_ID_BASE + i
		var hp: String = ModularCharacter.get_part_texture_path("head", hid)
		if ResourceLoader.exists(hp) and (not ProfileManager.BETA_RELEASE_MODE or ProfileManager.is_hd_part_path(hp)):
			head_pool.append(hid)
	for i in range(ProfileManager.SHOP_HAIR_NAMES.size()):
		var hrid: int = ModularCharacter.SHOP_HAIR_ID_BASE + i
		var hrp: String = ModularCharacter.get_part_texture_path("head", hrid)
		if ResourceLoader.exists(hrp) and (not ProfileManager.BETA_RELEASE_MODE or ProfileManager.is_hd_part_path(hrp)):
			head_pool.append(hrid)
	av["head_id"] = head_pool[randi() % head_pool.size()]

	var acc_pool: Array[int] = [-1, -1]
	for pid in dummy_parts:
		if ResourceLoader.exists(ModularCharacter.get_part_texture_path("accessories", pid)):
			acc_pool.append(pid)
	av["accessories_id"] = acc_pool[randi() % acc_pool.size()]

	av["face_acc_id"] = -1
	if not ProfileManager.BETA_RELEASE_MODE and randf() < 0.30:
		var beard_pool: Array[int] = []
		for i in range(ProfileManager.SHOP_BEARD_NAMES.size()):
			var bid: int = ModularCharacter.SHOP_BEARD_ID_BASE + i
			if ResourceLoader.exists(ModularCharacter.get_mask_texture_path(bid)):
				beard_pool.append(bid)
		av["mask_id"] = beard_pool[randi() % beard_pool.size()] if not beard_pool.is_empty() else -1
	else:
		av["mask_id"] = -1

	if randf() < 0.45 and not ProfileManager.COLOR_SWATCHES.is_empty():
		var swatches := ProfileManager.COLOR_SWATCHES
		av["shirt_color"] = swatches[randi() % swatches.size()]
		av["pants_color"] = swatches[randi() % swatches.size()]
		av["helmet_color"] = swatches[randi() % swatches.size()]
		av["gear_color"] = swatches[randi() % swatches.size()]
	else:
		av["shirt_color"] = Color.WHITE
		av["pants_color"] = Color.WHITE
		av["helmet_color"] = Color.WHITE
		av["gear_color"] = Color.WHITE
	av["skin_color"] = Color.WHITE


func _spawn_bot(bot_index: int, preset_bot: Dictionary = {}) -> void:
	_bot_counter = maxi(_bot_counter, bot_index)
	var bot_id: int = int(preset_bot.get("peer_id", -bot_index)) if not preset_bot.is_empty() else -bot_index
	var max_teams: int = maxi(2, NetworkManager.team_count)
	var bot_team: int = bot_index % max_teams
	if preset_bot.has("team"):
		bot_team = clampi(int(preset_bot.get("team", bot_team)), 0, max_teams - 1)
	elif NetworkManager.is_team_mode():
		var slot_zero: int = bot_index - 1
		if slot_zero >= 0 and slot_zero < NetworkManager.bot_team_assignments.size():
			bot_team = clampi(int(NetworkManager.bot_team_assignments[slot_zero]), 0, max_teams - 1)
		elif not NetworkManager.is_network_active():
			var my_t: int = clampi(NetworkManager.local_team, 0, max_teams - 1)
			var ally_n: int = clampi(NetworkManager.single_ally_bots, 0, maxi(0, NetworkManager.bot_count - 1))
			if slot_zero < ally_n:
				bot_team = my_t
			else:
				bot_team = (my_t + 1 + ((slot_zero - ally_n) % maxi(1, max_teams - 1))) % max_teams
		else:
			bot_team = bot_index % max_teams
	var color_idx: int = int(preset_bot.get("color_index", bot_team if NetworkManager.is_team_mode() else (NetworkManager.local_color_index + bot_index) % NetworkManager.TEAM_COLORS.size())) if preset_bot.has("color_index") else (bot_team if NetworkManager.is_team_mode() else (NetworkManager.local_color_index + bot_index) % NetworkManager.TEAM_COLORS.size())
	var spawn_pos: Vector2 = _pick_safest_spawn()

	var arch_idx: int = int(preset_bot.get("archetype_id", 0)) if not preset_bot.is_empty() else (_pop_unique_chase_agent() if NetworkManager.is_chase_mode() else _pick_bot_archetype(bot_index))
	if not preset_bot.is_empty():
		_chase_agent_pool.erase(arch_idx)
	var arch: Dictionary = ProfileManager.ARCHETYPES[clampi(arch_idx, 0, ProfileManager.ARCHETYPES.size() - 1)]
	var raw_bot_w: int = int(arch["weapon"]) if (bot_index % 2 == 0) else (bot_index % maxi(1, WeaponData.get_weapon_count() - 1))
	if raw_bot_w == 10 or raw_bot_w == 12:
		raw_bot_w = 0
	var bot_weapon: int = NetworkManager.get_gun_master_weapon_for_stage(0) if NetworkManager.is_gun_master_mode() else WeaponData.sanitize_weapon_id(raw_bot_w)
	var sec_weapon: int = bot_weapon if NetworkManager.is_gun_master_mode() else (9 if WeaponData.is_weapon_allowed(9) else bot_weapon)
	var bot_name: String = str(preset_bot.get("name", _generate_bot_username())) if not preset_bot.is_empty() else _generate_bot_username()
	_used_bot_names[bot_name] = true
	if NetworkManager.is_chase_mode():
		NetworkManager.chase_rematch_roster.append({
			"peer_id": bot_id,
			"name": bot_name,
			"archetype_id": arch_idx,
			"team": bot_team,
			"color_index": color_idx
		})
	NetworkManager.register_bot_stat(bot_id, bot_name, bot_team)
	var part_idx: int = ProfileManager.get_archetype_part_id(arch_idx)
	var bot_avatar: Dictionary = {
		"archetype_id": arch_idx,
		"skin_id": part_idx,
		"head_id": part_idx,
		"torso_id": part_idx,
		"legs_id": part_idx,
		"hands_id": part_idx,
		"accessories_id": part_idx,
		"face_acc_id": -1,
		"mask_id": -1,
		"shirt_color": arch["shirt"],
		"pants_color": arch["pants"],
		"skin_color": arch["skin"],
		"helmet_color": arch["helmet"],
		"gear_color": arch["gear"],
		"primary_weapon_id": bot_weapon,
		"secondary_weapon_id": sec_weapon,
		"weapon_skin_id": 0 if ProfileManager.BETA_RELEASE_MODE else (bot_index % ProfileManager.WEAPON_SKIN_NAMES.size()),
		"m4a1_rail_mod": bot_index % ProfileManager.RAIL_MOD_NAMES.size()
	}
	if not NetworkManager.is_agent_clash_mode() and not NetworkManager.is_chase_mode() and randf() < 0.55:
		_apply_random_custom_bot_avatar(bot_avatar)

	var bot := PLAYER_SCENE.instantiate()
	bot.name = "Bot_%d" % bot_index
	bot.setup_player(
		bot_id,
		bot_name,
		color_idx,
		true,
		_spawn_points,
		bot_team,
		bot_avatar
	)
	bot.global_position = spawn_pos
	if bot.has_method("apply_world_scale"):
		bot.apply_world_scale(entity_scale, camera_zoom_mult)
	_players_container.add_child(bot)
	if NetworkManager.is_gun_master_mode():
		if bot.has_method("apply_gun_master_loadout"):
			bot.apply_gun_master_loadout()
	elif not NetworkManager.is_agent_clash_mode() and not NetworkManager.is_chase_mode():
		if NetworkManager.economy_mode and bot.has_method("apply_bot_economy_loadout"):
			bot.apply_bot_economy_loadout()
		elif not NetworkManager.random_guns_mode and bot.has_method("apply_gun_preset"):
			var bot_preset_pool: Array[int] = []
			for pi in range(WeaponData.GUN_PRESETS.size()):
				var p_pri: int = int(WeaponData.GUN_PRESETS[pi].get("primary", 0))
				if p_pri != 10 and p_pri != 12:
					bot_preset_pool.append(pi)
			var pick_p: int = bot_preset_pool[randi() % bot_preset_pool.size()] if not bot_preset_pool.is_empty() else 0
			bot.apply_gun_preset(pick_p)
		elif NetworkManager.random_guns_mode and bot.has_method("assign_random_loadout"):
			bot.assign_random_loadout()


func _get_active_bots() -> Array[Node]:
	var out: Array[Node] = []
	for child in _players_container.get_children():
		if is_instance_valid(child) and not child.is_queued_for_deletion() and child.get("is_bot") == true:
			out.append(child)
	return out


func _get_human_count() -> int:
	var humans: int = 0
	for p in NetworkManager.get_players_cached():
		if is_instance_valid(p) and not bool(p.get("is_bot")):
			humans += 1
	return maxi(1, humans)


func _get_max_bots_allowed() -> int:
	return maxi(0, NetworkManager.MAX_TOTAL_PLAYERS - _get_human_count())


func _on_add_bot_requested() -> void:
	if NetworkManager.is_network_active() and not NetworkManager.is_host_active():
		return
	var cur_bots: int = _get_active_bots().size()
	var max_b: int = _get_max_bots_allowed()
	if cur_bots >= max_b:
		return
	if NetworkManager.is_test_mode():
		NetworkManager.test_bot_count = mini(cur_bots + 1, max_b)
		_spawn_bot(_bot_counter + 1)
		NetworkManager.player_list_updated.emit()
		return
	if NetworkManager.is_network_active():
		spawn_extra_bot_rpc.rpc(_bot_counter + 1)
	else:
		NetworkManager.bot_count = mini(cur_bots + 1, max_b)
		_spawn_bot(_bot_counter + 1)
		NetworkManager.player_list_updated.emit()


func _on_remove_bot_requested() -> void:
	if NetworkManager.is_network_active() and not NetworkManager.is_host_active():
		return
	var bots: Array[Node] = _get_active_bots()
	var min_bots: int = 1 if NetworkManager.is_test_mode() else 0
	if bots.size() <= min_bots:
		return
	var victim: Node = bots.back()
	if NetworkManager.is_test_mode():
		NetworkManager.test_bot_count = maxi(min_bots, bots.size() - 1)
		if is_instance_valid(victim):
			victim.queue_free()
		NetworkManager.player_list_updated.emit()
		return
	if NetworkManager.is_network_active():
		remove_extra_bot_rpc.rpc(victim.name)
	else:
		NetworkManager.bot_count = maxi(0, bots.size() - 1)
		if is_instance_valid(victim):
			victim.queue_free()
		NetworkManager.player_list_updated.emit()


@rpc("authority", "call_local", "reliable")
func remove_extra_bot_rpc(bot_node_name: String) -> void:
	var victim: Node = _players_container.get_node_or_null(bot_node_name)
	if is_instance_valid(victim):
		victim.queue_free()
	NetworkManager.bot_count = maxi(0, _get_active_bots().size() - (1 if is_instance_valid(victim) else 0))
	NetworkManager.player_list_updated.emit()


@rpc("authority", "call_local", "reliable")
func spawn_extra_bot_rpc(bot_index: int) -> void:
	var max_b: int = _get_max_bots_allowed()
	if _get_active_bots().size() >= max_b:
		return
	NetworkManager.bot_count = clampi(maxi(NetworkManager.bot_count, _get_active_bots().size() + 1), 0, max_b)
	_spawn_bot(bot_index)
	NetworkManager.player_list_updated.emit()


class _PickupGunHalo extends Node2D:
	func _draw() -> void:
		draw_circle(Vector2.ZERO, 32.0, Color(1.0, 0.86, 0.34, 0.14))
		draw_circle(Vector2.ZERO, 22.0, Color(1.0, 0.94, 0.56, 0.18))


class GroundWeaponIcon extends Node2D:
	var item_id: int = 0

	func _draw() -> void:
		var item: Dictionary = AgentData.get_throwable(item_id)
		var col: Color = item["color"] as Color
		var style: String = str(item["style"])
		draw_circle(Vector2.ZERO, 22.0, Color(col.r, col.g, col.b, 0.22))
		draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 24, Color(1.0, 0.88, 0.35, 0.85), 2.2)
		if style == "thrown_spear":
			draw_texture_rect_region(WeaponData.TEX_AGENT_SHEET, Rect2(-28.0, -14.0, 56.0, 28.0), WeaponData.get_agent_weapon_region("afera_spear"))
			return
		var key: String = "sword"
		match style:
			"thrown_axe": key = "axe"
			"thrown_hammer": key = "hammer"
			"thrown_shoe": key = "shoe"
			"thrown_stone": key = "stone"
			_:
				key = "bomb_blade" if bool(item.get("explosive", false)) else "sword"
		var reg: Rect2 = AgentData.get_throwable_region(key)
		var sz := reg.size
		var max_s: float = 44.0 / maxf(1.0, maxf(sz.x, sz.y))
		var dw: float = sz.x * max_s
		var dh: float = sz.y * max_s
		draw_texture_rect_region(AgentData.TEX_THROWABLES_SHEET, Rect2(-dw * 0.5, -dh * 0.5, dw, dh), reg)


class MapSceneryProp extends Node2D:
	var kind: String = ""

	func _draw() -> void:
		match kind:
			"planet_ringed":
				draw_circle(Vector2.ZERO, 68.0, Color(0.32, 0.48, 0.88, 0.72))
				draw_circle(Vector2(-16, -14), 42.0, Color(0.50, 0.68, 0.98, 0.35))
				draw_set_transform(Vector2.ZERO, -0.35, Vector2(1.0, 0.32))
				draw_arc(Vector2.ZERO, 108.0, 0.0, TAU, 40, Color(0.86, 0.78, 0.56, 0.75), 10.0)
				draw_arc(Vector2.ZERO, 94.0, 0.0, TAU, 36, Color(0.68, 0.60, 0.44, 0.55), 5.0)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			"planet_red":
				draw_circle(Vector2.ZERO, 44.0, Color(0.78, 0.32, 0.24, 0.75))
				draw_circle(Vector2(-12, -10), 10.0, Color(0.52, 0.18, 0.14, 0.55))
				draw_circle(Vector2(14, 12), 7.0, Color(0.52, 0.18, 0.14, 0.55))
			"asteroid":
				draw_colored_polygon(PackedVector2Array([
					Vector2(-22, -8), Vector2(-8, -20), Vector2(14, -16), Vector2(24, 2), Vector2(10, 18), Vector2(-14, 15)
				]), Color(0.42, 0.44, 0.52, 0.85))
				draw_circle(Vector2(-5, -4), 5.0, Color(0.28, 0.30, 0.36, 0.8))
				draw_circle(Vector2(8, 6), 3.5, Color(0.28, 0.30, 0.36, 0.8))
			"palm_tree":
				draw_line(Vector2(0, 0), Vector2(-8, -96), Color(0.42, 0.26, 0.14), 11.0)
				for a in [-2.6, -2.1, -1.5, -0.9, -0.4]:
					var tip := Vector2(-8, -96) + Vector2.from_angle(a) * 48.0
					draw_line(Vector2(-8, -96), tip, Color(0.20, 0.62, 0.24), 10.0)
				draw_circle(Vector2(22, -6), 14.0, Color(0.18, 0.52, 0.20))
				draw_circle(Vector2(-24, -5), 12.0, Color(0.16, 0.46, 0.18))
			"cloud":
				draw_circle(Vector2.ZERO, 28.0, Color(1, 1, 1, 0.55))
				draw_circle(Vector2(-26, 6), 20.0, Color(1, 1, 1, 0.48))
				draw_circle(Vector2(26, 8), 22.0, Color(1, 1, 1, 0.48))
			"snow_pine":
				draw_line(Vector2(0, 0), Vector2(0, -24), Color(0.36, 0.24, 0.16), 8.0)
				draw_colored_polygon(PackedVector2Array([Vector2(-30, -20), Vector2(0, -76), Vector2(30, -20)]), Color(0.16, 0.42, 0.30))
				draw_colored_polygon(PackedVector2Array([Vector2(-22, -48), Vector2(0, -96), Vector2(22, -48)]), Color(0.20, 0.48, 0.36))
				draw_colored_polygon(PackedVector2Array([Vector2(-14, -74), Vector2(0, -104), Vector2(14, -74)]), Color(0.90, 0.96, 1.0))
			"snowflake":
				draw_circle(Vector2.ZERO, 3.2, Color(0.92, 0.98, 1.0, 0.8))
			"torch":
				draw_rect(Rect2(-4, -14, 8, 22), Color(0.36, 0.24, 0.14))
				draw_circle(Vector2(0, -18), 18.0, Color(1.0, 0.58, 0.16, 0.22))
				draw_circle(Vector2(0, -18), 7.5, Color(1.0, 0.52, 0.14, 0.90))
				draw_circle(Vector2(0, -20), 4.0, Color(1.0, 0.92, 0.45, 0.95))


class SwingingPlatform extends Node2D:
	var anchor_pos: Vector2 = Vector2.ZERO
	var rope_length: float = 320.0
	var plat_size: Vector2 = Vector2(180, 26)
	var swing_amp: float = 0.38
	var swing_speed: float = 1.35
	var phase: float = 0.0
	var is_chain: bool = true
	var tile_tex: Texture2D = null

	var _body: AnimatableBody2D
	var _time: float = 0.0

	func _ready() -> void:
		_body = AnimatableBody2D.new()
		_body.sync_to_physics = true
		_body.collision_layer = 1
		_body.collision_mask = 0
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = plat_size
		col.shape = shape
		_body.add_child(col)

		if tile_tex != null:
			var tr := TextureRect.new()
			tr.texture = tile_tex
			tr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
			tr.stretch_mode = TextureRect.STRETCH_TILE
			var cols: int = maxi(1, int(round(plat_size.x / 32.0)))
			var rows: int = maxi(1, int(round(plat_size.y / 32.0)))
			var snapped_sz := Vector2(float(cols) * 32.0, float(rows) * 32.0)
			tr.position = -plat_size * 0.5
			tr.size = snapped_sz
			tr.scale = Vector2(plat_size.x / snapped_sz.x, plat_size.y / snapped_sz.y)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_body.add_child(tr)
		add_child(_body)
		_update_pendulum(0.0)

	func _physics_process(delta: float) -> void:
		_time += delta
		_update_pendulum(_time)
		queue_redraw()

	func _update_pendulum(t: float) -> void:
		var angle: float = sin(t * swing_speed + phase) * swing_amp
		_body.position = anchor_pos + Vector2(sin(angle), cos(angle)) * rope_length

	func _draw() -> void:
		if _body == null:
			return
		# Roof hook bracket
		draw_rect(Rect2(anchor_pos.x - 14, anchor_pos.y - 6, 28, 12), Color(0.28, 0.30, 0.36))
		draw_circle(anchor_pos, 7.0, Color(0.55, 0.58, 0.65))
		var left_hook: Vector2 = _body.position + Vector2(-plat_size.x * 0.36, -plat_size.y * 0.5)
		var right_hook: Vector2 = _body.position + Vector2(plat_size.x * 0.36, -plat_size.y * 0.5)
		if is_chain:
			_draw_chain(anchor_pos, left_hook)
			_draw_chain(anchor_pos, right_hook)
		else:
			draw_line(anchor_pos, left_hook, Color(0.64, 0.48, 0.28), 5.0)
			draw_line(anchor_pos, right_hook, Color(0.64, 0.48, 0.28), 5.0)
			draw_circle(left_hook, 5.0, Color(0.45, 0.32, 0.18))
			draw_circle(right_hook, 5.0, Color(0.45, 0.32, 0.18))

	func _draw_chain(from_pt: Vector2, to_pt: Vector2) -> void:
		var dist: float = from_pt.distance_to(to_pt)
		var steps: int = maxi(4, int(dist / 16.0))
		var dir: Vector2 = (to_pt - from_pt) / float(steps)
		for i in range(steps):
			var p0: Vector2 = from_pt + dir * float(i)
			var p1: Vector2 = p0 + dir * 0.72
			var col: Color = Color(0.58, 0.62, 0.68) if (i % 2 == 0) else Color(0.36, 0.40, 0.46)
			draw_line(p0, p1, col, 4.5)


class InteractableMissileLauncher extends Node2D:
	const BULLET_SCENE: PackedScene = preload("res://scenes/Bullet.tscn")
	const RESET_COOLDOWN: float = 5.0

	var inter_idx: int = 0
	var launcher_pos: Vector2 = Vector2.ZERO
	var button_pos: Vector2 = Vector2.ZERO
	var shoot_dir: Vector2 = Vector2.RIGHT
	var cooldown_left: float = 0.0
	var _recoil: float = 0.0
	var _flash_t: float = 0.0
	var _anim_t: float = 0.0
	var _redraw_accum: float = 0.0
	var _btn_area: Area2D

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		_btn_area = Area2D.new()
		_btn_area.position = button_pos
		_btn_area.collision_layer = 0
		_btn_area.collision_mask = 2
		var bcol := CollisionShape2D.new()
		var bshape := CircleShape2D.new()
		bshape.radius = 64.0
		bcol.shape = bshape
		_btn_area.add_child(bcol)
		_btn_area.body_entered.connect(_on_btn_entered)
		_btn_area.body_exited.connect(_on_btn_exited)
		add_child(_btn_area)
		queue_redraw()

	func fire_missile() -> void:
		if cooldown_left > 0.0:
			return
		cooldown_left = RESET_COOLDOWN
		_recoil = 1.0
		_flash_t = 0.16
		var dir: Vector2 = shoot_dir.normalized() if shoot_dir.length() > 0.01 else Vector2.RIGHT
		var world_root: Node = get_parent().get_parent() if get_parent() != null else get_parent()
		if world_root != null:
			var b := BULLET_SCENE.instantiate()
			b.global_position = global_position + launcher_pos + dir * 34.0
			b.velocity = dir * 980.0
			b.damage = 110
			b.shooter_peer_id = 0
			b.shooter_team = -1
			b.shooter_name = "Defense"
			b.weapon_name = "Missile Launcher"
			b.bullet_color = Color(1.0, 0.42, 0.14)
			b.is_explosive = true
			b.explosion_radius = 155.0
			b.visual_style = "rocket"
			b.max_lifetime = 4.2
			b.can_deal_damage = (not NetworkManager.is_network_active()) or NetworkManager.is_host_active()
			world_root.add_child(b)
			var sfx := AudioStreamPlayer2D.new()
			sfx.global_position = global_position + launcher_pos
			var rpg_path: String = "res://assets/audio/RPG Launch.ogg"
			var rpg_stream: AudioStream = (load(rpg_path) as AudioStream) if ResourceLoader.exists(rpg_path) else null
			if rpg_stream == null and FileAccess.file_exists(rpg_path):
				rpg_stream = AudioStreamOggVorbis.load_from_file(rpg_path)
			if rpg_stream is AudioStreamOggVorbis:
				(rpg_stream as AudioStreamOggVorbis).loop = false
			sfx.stream = rpg_stream
			sfx.volume_db = -1.0
			sfx.max_distance = 1800.0
			sfx.bus = &"SFX"
			sfx.finished.connect(sfx.queue_free)
			world_root.add_child(sfx)
			sfx.play()
		for body in _btn_area.get_overlapping_bodies():
			if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
				body.set_nearby_interactable(-1, "")
		queue_redraw()

	func _process(delta: float) -> void:
		_anim_t += delta
		_redraw_accum += delta
		var dirty: bool = false
		if cooldown_left > 0.0:
			cooldown_left = maxf(0.0, cooldown_left - delta)
			dirty = true
			if cooldown_left <= 0.0:
				for body in _btn_area.get_overlapping_bodies():
					if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
						body.set_nearby_interactable(inter_idx, "USE\nFIRE MISSILE")
		if _recoil > 0.0:
			_recoil = maxf(0.0, _recoil - delta * 4.5)
			dirty = true
		if _flash_t > 0.0:
			_flash_t = maxf(0.0, _flash_t - delta)
			dirty = true
		if _redraw_accum >= 0.033:
			_redraw_accum = 0.0
			dirty = true
		if dirty and _CamCull.is_visible(self, 300.0):
			queue_redraw()

	func _on_btn_entered(body: Node2D) -> void:
		if cooldown_left <= 0.0 and body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(inter_idx, "USE\nFIRE MISSILE")

	func _on_btn_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			if int(body.get("nearby_interactable_idx")) == inter_idx:
				body.set_nearby_interactable(-1, "")

	func _draw() -> void:
		var dir: Vector2 = shoot_dir.normalized() if shoot_dir.length() > 0.01 else Vector2.RIGHT
		var ready: bool = cooldown_left <= 0.0
		var ink := Color(0.04, 0.06, 0.10, 0.96)
		var pulse: float = 0.5 + 0.5 * sin(_anim_t * 4.2)

		# Layered armored power conduit from toggle console to turret pedestal
		var p_start: Vector2 = button_pos + Vector2(0.0, 14.0)
		var p_end: Vector2 = launcher_pos + Vector2(0.0, 14.0)
		draw_line(p_start, p_end, ink, 7.0, true)
		draw_line(p_start, p_end, Color(0.24, 0.29, 0.36), 4.0, true)
		draw_line(p_start + Vector2(0.0, -1.0), p_end + Vector2(0.0, -1.0), Color(0.46, 0.54, 0.64, 0.55), 1.2, true)
		if ready:
			for k in range(3):
				var frac: float = fmod(_anim_t * 0.85 + float(k) / 3.0, 1.0)
				var pt: Vector2 = p_start.lerp(p_end, frac)
				draw_circle(pt, 4.2, Color(1.0, 0.42, 0.18, 0.35))
				draw_circle(pt, 2.1, Color(1.0, 0.78, 0.36, 0.95))

		# Tactical forged toggle console pedestal
		var led_center: Vector2 = button_pos + Vector2(0.0, -2.0)
		draw_texture_rect_region(AgentData.TEX_ARENA_PROPS_SHEET, Rect2(button_pos.x - 21.0, button_pos.y - 22.0, 42.0, 44.0), AgentData.get_arena_prop_region("toggle_console"))
		if ready:
			draw_circle(led_center, 11.5 + pulse * 2.5, Color(1.0, 0.28, 0.14, 0.22 + pulse * 0.16))
			draw_circle(led_center, 8.2, Color(0.98, 0.24, 0.16))
			draw_circle(led_center + Vector2(-2.2, -2.2), 2.8, Color(1.0, 0.84, 0.74, 0.92))
			draw_arc(led_center, 8.2, 0.0, TAU, 20, ink, 1.8, true)
		else:
			draw_circle(led_center, 8.0, Color(0.18, 0.22, 0.28))
			draw_arc(led_center, 8.0, 0.0, TAU, 20, ink, 1.8, true)
			var prog_arc: float = clampf(1.0 - (cooldown_left / RESET_COOLDOWN), 0.0, 1.0)
			draw_arc(led_center, 9.6, -PI * 0.5, -PI * 0.5 + TAU * prog_arc, 24, Color(1.0, 0.68, 0.20, 0.95), 2.2, true)

		# Heavy armored rocket launcher turret (mirrored cleanly when facing left so pedestal stays down)
		var lp: Vector2 = launcher_pos - dir * (_recoil * 9.0)
		var ang: float = dir.angle()
		var y_flip: float = -1.0 if dir.x < 0.0 else 1.0
		draw_set_transform(lp, ang, Vector2(1.0, y_flip))
		if ready:
			draw_circle(Vector2(42.0, -10.0), 11.0 + pulse * 2.5, Color(1.0, 0.34, 0.16, 0.18 + pulse * 0.12))
			draw_texture_rect_region(AgentData.TEX_ARENA_PROPS_SHEET, Rect2(20.0, -17.5, 36.0, 13.0), AgentData.get_arena_prop_region("rocket_missile"))
		draw_texture_rect_region(AgentData.TEX_ARENA_PROPS_SHEET, Rect2(-41.0, -25.0, 82.0, 51.0), AgentData.get_arena_prop_region("rocket_launcher"))
		if _flash_t > 0.0:
			var fa: float = clampf(_flash_t / 0.16, 0.0, 1.0)
			draw_circle(Vector2(44.0, -10.0), 22.0 * fa, Color(1.0, 0.56, 0.14, fa * 0.65))
			draw_circle(Vector2(42.0, -10.0), 13.0 * fa, Color(1.0, 0.88, 0.42, fa * 0.92))
			draw_circle(Vector2(40.0, -10.0), 6.5 * fa, Color(1.0, 0.98, 0.88, fa))
			draw_arc(Vector2(38.0, -10.0), 18.0 * (1.2 - fa), 0.0, TAU, 20, Color(0.85, 0.88, 0.94, fa * 0.45), 2.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Sleek beveled reload progress bar while resetting
		if not ready:
			var prog: float = clampf(1.0 - (cooldown_left / RESET_COOLDOWN), 0.0, 1.0)
			var bar_r := Rect2(launcher_pos.x - 26.0, launcher_pos.y - 34.0, 52.0, 8.0)
			draw_rect(bar_r, Color(0.05, 0.07, 0.11, 0.94))
			draw_rect(Rect2(bar_r.position.x + 1.5, bar_r.position.y + 1.5, 49.0 * prog, 5.0), Color(1.0, 0.68, 0.18))
			draw_rect(Rect2(bar_r.position.x + 1.5, bar_r.position.y + 1.5, 49.0 * prog, 1.8), Color(1.0, 0.92, 0.56, 0.7))
			draw_rect(bar_r, Color(0.42, 0.52, 0.64), false, 1.5)


class InteractableFan extends Node2D:
	var inter_idx: int = 0
	var fan_pos: Vector2 = Vector2.ZERO
	var button_pos: Vector2 = Vector2.ZERO
	var push_dir: Vector2 = Vector2.UP
	var push_force: float = 1950.0
	var beam_length: float = 420.0
	var beam_width: float = 96.0
	var wind_color: Color = Color(0.72, 0.94, 1.0, 0.55)
	var is_on: bool = false

	var _wind_area: Area2D
	var _btn_area: Area2D
	var _spin: float = 0.0
	var _wind_time: float = 0.0
	var _idle_t: float = 0.0
	var _redraw_accum: float = 0.0

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		# Wind push zone
		_wind_area = Area2D.new()
		_wind_area.position = fan_pos + push_dir.normalized() * (beam_length * 0.5)
		_wind_area.collision_layer = 0
		_wind_area.collision_mask = 2
		var w_cs := CollisionShape2D.new()
		var w_box := RectangleShape2D.new()
		if absf(push_dir.y) > absf(push_dir.x):
			w_box.size = Vector2(beam_width, beam_length)
		else:
			w_box.size = Vector2(beam_length, beam_width)
		w_cs.shape = w_box
		_wind_area.add_child(w_cs)
		add_child(_wind_area)

		# Wall switch trigger zone
		_btn_area = Area2D.new()
		_btn_area.position = button_pos
		_btn_area.collision_layer = 0
		_btn_area.collision_mask = 2
		var b_cs := CollisionShape2D.new()
		var b_box := RectangleShape2D.new()
		b_box.size = Vector2(76, 76)
		b_cs.shape = b_box
		_btn_area.add_child(b_cs)
		_btn_area.body_entered.connect(_on_btn_entered)
		_btn_area.body_exited.connect(_on_btn_exited)
		add_child(_btn_area)

	func set_fan_state(state: bool) -> void:
		is_on = state
		for b in _btn_area.get_overlapping_bodies():
			if b.is_in_group("players") and b.get("is_local_human") == true and b.has_method("set_nearby_interactable"):
				b.set_nearby_interactable(inter_idx, "USE\nFAN OFF" if is_on else "USE\nFAN ON")
		queue_redraw()

	func _on_btn_entered(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(inter_idx, "USE\nFAN OFF" if is_on else "USE\nFAN ON")

	func _on_btn_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			if int(body.get("nearby_interactable_idx")) == inter_idx:
				body.set_nearby_interactable(-1, "")

	func _physics_process(delta: float) -> void:
		_idle_t += delta
		if is_on:
			_spin += delta * 18.0
			_wind_time += delta
			var dir_n: Vector2 = push_dir.normalized()
			for b in _wind_area.get_overlapping_bodies():
				if b.is_in_group("players") and (not b.has_method("is_alive") or b.is_alive()):
					if b.has_method("apply_fan_wind"):
						b.apply_fan_wind(dir_n, push_force)
					elif b is CharacterBody2D:
						var cb := b as CharacterBody2D
						cb.velocity += dir_n * push_force * delta
						if dir_n.y < -0.5:
							cb.velocity.y = clampf(cb.velocity.y, -880.0, -260.0)
						else:
							cb.velocity.x = clampf(cb.velocity.x, -860.0, 860.0)
			var w_half: Vector2 = Vector2(beam_width * 0.5, beam_length * 0.5) if absf(push_dir.y) > absf(push_dir.x) else Vector2(beam_length * 0.5, beam_width * 0.5)
			var w_rect := Rect2(_wind_area.global_position - w_half, w_half * 2.0)
			for s in get_tree().get_nodes_in_group("agent_summons"):
				if is_instance_valid(s) and s is Node2D and w_rect.has_point((s as Node2D).global_position) and s.has_method("apply_fan_wind"):
					s.apply_fan_wind(dir_n, push_force, delta)
			for bm in get_tree().get_nodes_in_group("bombs"):
				if is_instance_valid(bm) and bm is Node2D and w_rect.has_point((bm as Node2D).global_position) and bm.has_method("apply_fan_wind"):
					bm.apply_fan_wind(dir_n, push_force, delta)
			if _CamCull.is_visible(self, maxf(320.0, beam_length + 120.0)):
				queue_redraw()
		else:
			_redraw_accum += delta
			if _redraw_accum >= 0.05:
				_redraw_accum = 0.0
				if _CamCull.is_visible(self, 280.0):
					queue_redraw()

	func _draw() -> void:
		var ink := Color(0.04, 0.06, 0.10, 0.96)
		var pulse: float = 0.5 + 0.5 * sin((_wind_time if is_on else _idle_t) * 4.5)
		var dir_n: Vector2 = push_dir.normalized() if push_dir.length() > 0.01 else Vector2.UP

		# Layered armored conduit wire connecting switch console to turbine fan
		var p_start: Vector2 = button_pos + Vector2(0.0, 14.0)
		var p_end: Vector2 = fan_pos + Vector2(0.0, 6.0)
		draw_line(p_start, p_end, ink, 7.0, true)
		draw_line(p_start, p_end, Color(0.14, 0.34, 0.28) if is_on else Color(0.22, 0.26, 0.34), 4.0, true)
		draw_line(p_start + Vector2(0.0, -1.0), p_end + Vector2(0.0, -1.0), Color(0.32, 0.94, 0.72, 0.65) if is_on else Color(0.45, 0.52, 0.62, 0.35), 1.4, true)
		if is_on:
			for k in range(3):
				var frac: float = fmod(_wind_time * 1.15 + float(k) / 3.0, 1.0)
				var pt: Vector2 = p_start.lerp(p_end, frac)
				draw_circle(pt, 4.4, Color(0.24, 1.0, 0.68, 0.36))
				draw_circle(pt, 2.2, Color(0.72, 1.0, 0.92, 0.95))

		# Tactical forged toggle console pedestal
		var led_center: Vector2 = button_pos + Vector2(0.0, -2.0)
		draw_texture_rect_region(AgentData.TEX_ARENA_PROPS_SHEET, Rect2(button_pos.x - 21.0, button_pos.y - 22.0, 42.0, 44.0), AgentData.get_arena_prop_region("toggle_console"))
		if is_on:
			draw_circle(led_center, 12.0 + pulse * 2.5, Color(0.20, 1.0, 0.55, 0.24 + pulse * 0.16))
			draw_circle(led_center, 8.2, Color(0.18, 0.96, 0.48))
			draw_circle(led_center + Vector2(-2.2, -2.2), 2.8, Color(0.82, 1.0, 0.88, 0.94))
		else:
			draw_circle(led_center, 9.5 + pulse * 1.5, Color(1.0, 0.24, 0.20, 0.14 + pulse * 0.10))
			draw_circle(led_center, 8.0, Color(0.88, 0.24, 0.22))
			draw_circle(led_center + Vector2(-2.0, -2.0), 2.4, Color(1.0, 0.76, 0.74, 0.82))
		draw_arc(led_center, 8.2, 0.0, TAU, 20, ink, 1.8, true)

		# Translucent updraft column aura & animated wind streaks behind/above housing when ON
		if is_on:
			var perp: Vector2 = Vector2(-dir_n.y, dir_n.x)
			var col_pts := PackedVector2Array([
				fan_pos - perp * (beam_width * 0.42),
				fan_pos + perp * (beam_width * 0.42),
				fan_pos + perp * (beam_width * 0.52) + dir_n * (beam_length * 0.92),
				fan_pos - perp * (beam_width * 0.52) + dir_n * (beam_length * 0.92),
			])
			var c_base := Color(wind_color.r, wind_color.g, wind_color.b, 0.09 + pulse * 0.03)
			var c_tip := Color(wind_color.r, wind_color.g, wind_color.b, 0.0)
			draw_polygon(col_pts, PackedColorArray([c_base, c_base, c_tip, c_tip]))
			for s in range(9):
				var lane: float = (float(s) - 4.0) * (beam_width * 0.10)
				var wobble: float = sin(_wind_time * 5.0 + float(s) * 1.3) * 4.5
				var frac: float = fmod(_wind_time * 2.2 + float(s) * 0.115, 1.0)
				var len_s: float = 34.0 + (s % 3) * 14.0
				var p0: Vector2 = fan_pos + perp * (lane + wobble) + dir_n * (frac * (beam_length - 54.0))
				var p1: Vector2 = p0 + dir_n * len_s
				var alpha_w: float = clampf(sin(frac * PI) * 0.85, 0.0, 0.85)
				draw_line(p0, p1, Color(wind_color.r, wind_color.g, wind_color.b, alpha_w * 0.55), 4.5, true)
				draw_line(p0 + dir_n * 4.0, p1 - dir_n * 4.0, Color(0.88, 1.0, 0.98, alpha_w * 0.85), 1.8, true)

		# Industrial Turbine Fan Housing + Rotating Blades inside Vent Aperture
		var housing_w: float = maxf(84.0, beam_width * 0.94)
		var rot: float = dir_n.angle() + PI * 0.5
		draw_set_transform(fan_pos, rot, Vector2.ONE)
		var vent_w: float = housing_w * 0.56
		if is_on:
			draw_rect(Rect2(-vent_w * 0.5, -24.0, vent_w, 12.0), Color(0.18, 0.92, 0.72, 0.28 + pulse * 0.18))
		draw_texture_rect_region(AgentData.TEX_ARENA_PROPS_SHEET, Rect2(-housing_w * 0.5, -26.0, housing_w, 38.0), AgentData.get_arena_prop_region("fan_housing"))
		# Animated spinning turbine rotor blades peeking across the top grille aperture
		for k in range(4):
			var phase: float = _spin + float(k) * (TAU * 0.25)
			var bx: float = sin(phase) * (vent_w * 0.42)
			var bw: float = clampf(absf(cos(phase)) * 7.5 + 3.0, 3.0, 10.5)
			var blade_col: Color = Color(0.68, 0.96, 0.90) if is_on else Color(0.56, 0.62, 0.70)
			draw_line(Vector2(bx - bw * 0.5, -22.5), Vector2(bx + bw * 0.5, -17.5), ink, 4.5, true)
			draw_line(Vector2(bx - bw * 0.5, -22.5), Vector2(bx + bw * 0.5, -17.5), blade_col, 2.4, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


class InteractableHealStation extends Node2D:
	var inter_idx: int = 0
	var cooldown_left: float = 0.0
	var _area: Area2D
	var _spr: Sprite2D
	var _pulse: float = 0.0

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		_area = Area2D.new()
		_area.collision_layer = 0
		_area.collision_mask = 2
		var cs := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(60, 60)
		cs.shape = box
		_area.add_child(cs)
		_area.body_entered.connect(_on_entered)
		_area.body_exited.connect(_on_exited)
		add_child(_area)

		_spr = Sprite2D.new()
		_spr.texture = AgentData.TEX_ARENA_PROPS_SHEET
		_spr.region_enabled = true
		_spr.region_rect = AgentData.get_arena_prop_region("heal_station")
		_spr.scale = Vector2(0.24, 0.24)
		_spr.position = Vector2(0.0, -4.0)
		add_child(_spr)

	func trigger_cooldown() -> void:
		cooldown_left = 12.0
		if _CamCull.is_visible(self, 260.0):
			_update_visuals()
			queue_redraw()

	func _process(delta: float) -> void:
		_pulse += delta * 3.5
		if cooldown_left > 0.0:
			cooldown_left = maxf(0.0, cooldown_left - delta)
		if _CamCull.is_visible(self, 260.0):
			_update_visuals()
			queue_redraw()

	func _update_visuals() -> void:
		if not is_instance_valid(_spr):
			return
		var ready: bool = cooldown_left <= 0.0
		_spr.modulate = Color.WHITE if ready else Color(0.45, 0.48, 0.54, 0.72)

	func _on_entered(body: Node2D) -> void:
		if cooldown_left <= 0.0 and body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(inter_idx, "USE\nHEAL")

	func _on_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			if int(body.get("nearby_interactable_idx")) == inter_idx:
				body.set_nearby_interactable(-1, "")

	func _draw() -> void:
		if cooldown_left <= 0.0:
			var glow: float = 0.5 + 0.5 * sin(_pulse)
			draw_circle(Vector2(0.0, -4.0), 26.0 + 4.0 * glow, Color(0.25, 1.0, 0.52, 0.12 + 0.08 * glow))


class InteractableTreasureBox extends Node2D:
	var inter_idx: int = 0
	var cooldown_left: float = 0.0
	var _pulse_t: float = 0.0
	var _lbl: Label
	var _base_spr: Sprite2D
	var _lid_spr: Sprite2D

	func _ready() -> void:
		z_index = 30
		_base_spr = Sprite2D.new()
		_base_spr.texture = AgentData.TEX_ARENA_PROPS_SHEET
		_base_spr.region_enabled = true
		_base_spr.region_rect = AgentData.get_arena_prop_region("treasure_box_base")
		_base_spr.scale = Vector2(0.13, 0.13)
		_base_spr.position = Vector2(0.0, 6.0)
		add_child(_base_spr)

		_lid_spr = Sprite2D.new()
		_lid_spr.texture = AgentData.TEX_ARENA_PROPS_SHEET
		_lid_spr.region_enabled = true
		_lid_spr.region_rect = AgentData.get_arena_prop_region("treasure_box_lid")
		_lid_spr.scale = Vector2(0.13, 0.13)
		_lid_spr.position = Vector2(0.0, -11.4)
		add_child(_lid_spr)

		_lbl = Label.new()
		_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lbl.position = Vector2(-36, -42)
		_lbl.custom_minimum_size = Vector2(72, 20)
		_lbl.add_theme_font_size_override("font_size", 12)
		_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		_lbl.add_theme_constant_override("outline_size", 3)
		add_child(_lbl)
		_update_label()
		if _CamCull.is_visible(self, 260.0):
			_update_box_visuals()
			queue_redraw()

	func trigger_opened() -> void:
		cooldown_left = 30.0
		_update_label()
		if _CamCull.is_visible(self, 260.0):
			_update_box_visuals()
			queue_redraw()

	func _process(delta: float) -> void:
		_pulse_t += delta
		if cooldown_left > 0.0:
			cooldown_left = maxf(0.0, cooldown_left - delta)
			_update_label()
		if _CamCull.is_visible(self, 260.0):
			_update_box_visuals()
			queue_redraw()

	func _update_box_visuals() -> void:
		if not is_instance_valid(_base_spr) or not is_instance_valid(_lid_spr):
			return
		var ready: bool = cooldown_left <= 0.0
		if ready:
			var breath: float = 0.5 + 0.5 * sin(_pulse_t * 3.2)
			_base_spr.modulate = Color.WHITE
			_lid_spr.modulate = Color.WHITE
			_lid_spr.position = Vector2(0.0, -11.4 - breath * 1.2)
			_lid_spr.rotation = 0.0
		else:
			_base_spr.modulate = Color(0.55, 0.55, 0.62, 0.80)
			_lid_spr.modulate = Color(0.55, 0.55, 0.62, 0.80)
			_lid_spr.position = Vector2(-5.0, -17.5)
			_lid_spr.rotation = -0.35

	func _update_label() -> void:
		if not is_instance_valid(_lbl):
			return
		if cooldown_left <= 0.0:
			_lbl.text = "TREASURE"
			_lbl.modulate = Color(1.0, 0.88, 0.30)
		else:
			_lbl.text = "%ds" % int(ceil(cooldown_left))
			_lbl.modulate = Color(0.65, 0.70, 0.78)

	func _draw() -> void:
		if cooldown_left <= 0.0:
			var breath: float = 0.5 + 0.5 * sin(_pulse_t * 3.2)
			var glow_r: float = 31.0 + breath * 10.0
			var glow_a: float = 0.12 + breath * 0.14
			draw_circle(Vector2(0, -2), glow_r, Color(1.0, 0.82, 0.22, glow_a))
			draw_arc(Vector2(0, -2), glow_r, 0.0, TAU, 36, Color(1.0, 0.88, 0.35, 0.28 + breath * 0.35), 2.0)


class InteractableProp extends Node2D:
	const EXPLOSION_SCENE: PackedScene = preload("res://scenes/Explosion.tscn")
	var inter_idx: int = 0
	var prop_kind: String = "chair"
	var is_available: bool = true
	var _respawn_timer: float = 0.0
	var _area: Area2D
	var _hit_body: StaticBody2D
	var _hit_col: CollisionShape2D

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		_area = Area2D.new()
		_area.collision_layer = 0
		_area.collision_mask = 2
		var cs := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(52, 52)
		cs.shape = box
		_area.add_child(cs)
		_area.body_entered.connect(_on_entered)
		_area.body_exited.connect(_on_exited)
		add_child(_area)

		if prop_kind == "barrel":
			_hit_body = StaticBody2D.new()
			_hit_body.collision_layer = 3
			_hit_body.collision_mask = 0
			_hit_body.add_to_group("destructible_bombs")
			_hit_body.set_meta("prop_node", self)
			_hit_col = CollisionShape2D.new()
			var h_box := RectangleShape2D.new()
			h_box.size = Vector2(44, 66)
			_hit_col.shape = h_box
			_hit_col.one_way_collision = true
			_hit_col.position = Vector2(0, -13)
			_hit_body.add_child(_hit_col)
			add_child(_hit_body)

	func detonate_barrel(attacker_id: int = 0, attacker_name: String = "", attacker_team: int = -1) -> void:
		if not is_available or prop_kind != "barrel":
			return
		if NetworkManager.is_network_active():
			var local_id: int = NetworkManager.get_local_peer_id()
			var is_auth_caller: bool = (attacker_id == local_id) or (attacker_id <= 0 and NetworkManager.is_host_active())
			if is_auth_caller:
				NetworkManager.detonate_barrel(inter_idx, attacker_id, attacker_name, attacker_team)
			return
		detonate_barrel_local(attacker_id, attacker_name, attacker_team)

	func detonate_barrel_local(attacker_id: int = 0, attacker_name: String = "", attacker_team: int = -1) -> void:
		if not is_available or prop_kind != "barrel":
			return
		is_available = false
		_respawn_timer = 12.0
		if _hit_col != null:
			_hit_col.set_deferred("disabled", true)
		queue_redraw()
		var world_node: Node = get_parent()
		if world_node != null:
			var exp := EXPLOSION_SCENE.instantiate()
			exp.global_position = global_position + Vector2(0, -14.0 * scale.y)
			exp.explosion_radius = 165.0 * scale.x
			exp.max_damage = 120
			exp.shooter_peer_id = attacker_id
			exp.shooter_name = attacker_name if not attacker_name.is_empty() else "Explosive Barrel"
			exp.shooter_team = attacker_team
			exp.weapon_name = "Explosive Barrel"
			exp.allow_self_damage = true
			exp.can_deal_damage = (not NetworkManager.is_network_active()) or (attacker_id == NetworkManager.get_local_peer_id()) or (attacker_id <= 0 and NetworkManager.is_host_active())
			world_node.add_child(exp)

	func pick_up_prop() -> void:
		is_available = false
		_respawn_timer = 10.0
		if _hit_col != null:
			_hit_col.set_deferred("disabled", true)
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_available:
			_respawn_timer -= delta
			if _respawn_timer <= 0.0:
				is_available = true
				if _hit_col != null:
					_hit_col.set_deferred("disabled", false)
				queue_redraw()

	func _on_entered(body: Node2D) -> void:
		if is_available and body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(inter_idx, "PICK")

	func _on_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			if int(body.get("nearby_interactable_idx")) == inter_idx:
				body.set_nearby_interactable(-1, "")

	func _draw() -> void:
		if not is_available:
			return
		match prop_kind:
			"chair":
				draw_line(Vector2(-16, -28), Vector2(-16, 20), Color(0.55, 0.60, 0.68), 6.0)
				draw_line(Vector2(-16, -2), Vector2(18, -2), Color(0.55, 0.60, 0.68), 6.0)
				draw_line(Vector2(15, -2), Vector2(15, 20), Color(0.55, 0.60, 0.68), 6.0)
				draw_rect(Rect2(-18, -28, 8, 24), Color(0.28, 0.45, 0.72))
				draw_rect(Rect2(-16, -6, 35, 8), Color(0.28, 0.45, 0.72))
			"wood":
				var reg_w := AgentData.get_arena_prop_region("prop_wood")
				var sz_w := reg_w.size
				var sc_w: float = 34.0 / maxf(1.0, maxf(sz_w.x, sz_w.y))
				draw_texture_rect_region(AgentData.TEX_ARENA_PROPS_SHEET, Rect2(-sz_w.x * sc_w * 0.5, -sz_w.y * sc_w * 0.5, sz_w.x * sc_w, sz_w.y * sc_w), reg_w)
			"coconut":
				var reg_c := AgentData.get_arena_prop_region("prop_coconut")
				var sz_c := reg_c.size
				var sc_c: float = 24.0 / maxf(1.0, maxf(sz_c.x, sz_c.y))
				draw_texture_rect_region(AgentData.TEX_ARENA_PROPS_SHEET, Rect2(-sz_c.x * sc_c * 0.5, -sz_c.y * sc_c * 0.5, sz_c.x * sc_c, sz_c.y * sc_c), reg_c)
			"barrel":
				draw_rect(Rect2(-22, -46, 44, 66), Color(0.82, 0.20, 0.16))
				draw_rect(Rect2(-22, -46, 44, 66), Color(0.20, 0.22, 0.26), false, 3.0)
				draw_line(Vector2(-22, -24), Vector2(22, -24), Color(0.95, 0.76, 0.20), 6.0)
				draw_line(Vector2(-22, -2), Vector2(22, -2), Color(0.30, 0.34, 0.40), 4.5)
			"pot":
				draw_circle(Vector2(0, 2), 12.0, Color(0.06, 0.08, 0.12))
				draw_circle(Vector2(0, 2), 10.0, Color(0.14, 0.56, 0.68))
				draw_circle(Vector2(-3, -1), 4.5, Color(0.32, 0.80, 0.90, 0.65))
				draw_rect(Rect2(-7, -12, 14, 7), Color(0.06, 0.08, 0.12))
				draw_rect(Rect2(-5.5, -10.5, 11, 5), Color(0.14, 0.56, 0.68))
				draw_rect(Rect2(-8, -13.5, 16, 4.5), Color(0.06, 0.08, 0.12))
				draw_rect(Rect2(-6.5, -12.5, 13, 2.5), Color(0.98, 0.80, 0.26))
			"stone":
				var reg_s := AgentData.get_throwable_region("stone")
				var sz_s := reg_s.size
				var sc_s: float = 28.0 / maxf(1.0, maxf(sz_s.x, sz_s.y))
				draw_texture_rect_region(AgentData.TEX_THROWABLES_SHEET, Rect2(-sz_s.x * sc_s * 0.5, -sz_s.y * sc_s * 0.5, sz_s.x * sc_s, sz_s.y * sc_s), reg_s)
			"ice_block":
				draw_rect(Rect2(-11, -11, 22, 22), Color(0.62, 0.88, 1.0, 0.88))
				draw_rect(Rect2(-11, -11, 22, 22), Color(0.92, 0.98, 1.0), false, 2.0)
			"crate":
				draw_rect(Rect2(-11, -11, 22, 22), Color(0.26, 0.34, 0.46))
				draw_rect(Rect2(-11, -11, 22, 22), Color(0.38, 0.86, 0.98), false, 2.0)


class UltPointPickup extends Area2D:
	var arena_ref: Node2D = null
	var ult_idx: int = -1
	var _pulse: float = 0.0

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var cs := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = 22.0
		cs.shape = circ
		add_child(cs)
		body_entered.connect(_on_body_entered)

	func relocate_random() -> void:
		if arena_ref == null:
			return
		var es: float = float(arena_ref.get("entity_scale")) if "entity_scale" in arena_ref else 1.0
		var wk_spots: Array = arena_ref.get("_organic_walkable_spots") as Array
		if bool(arena_ref.get("_is_organic_map")) or not wk_spots.is_empty():
			position = arena_ref.call("_pick_random_organic_spot", 18.0 * es, true)
			return
		var w: float = float(arena_ref.get("arena_width"))
		var h: float = float(arena_ref.get("arena_height"))
		var raw := Vector2(randf_range(120.0 * es, w - 120.0 * es), randf_range(120.0 * es, h - 100.0 * es))
		position = arena_ref.call("_snap_to_floor", raw, 18.0 * es, true)

	func _process(delta: float) -> void:
		_pulse += delta * 4.0
		if _CamCull.is_visible(self, 220.0):
			queue_redraw()

	func _on_body_entered(body: Node2D) -> void:
		if body.is_in_group("players") and body.has_method("can_collect_ult_point") and body.can_collect_ult_point():
			var is_local_actor: bool = (body.get("is_local_human") == true) or (body.get("is_bot") == true and (not NetworkManager.is_network_active() or NetworkManager.is_host_active()))
			if not is_local_actor:
				return
			body.collect_ult_point()
			if NetworkManager.is_network_active() and ult_idx >= 0 and arena_ref != null:
				var es: float = float(arena_ref.get("entity_scale")) if "entity_scale" in arena_ref else 1.0
				var wk_spots: Array = arena_ref.get("_organic_walkable_spots") as Array
				var snapped: Vector2
				if bool(arena_ref.get("_is_organic_map")) or not wk_spots.is_empty():
					snapped = arena_ref.call("_pick_random_organic_spot", 18.0 * es, true)
				else:
					var w: float = float(arena_ref.get("arena_width"))
					var h: float = float(arena_ref.get("arena_height"))
					var raw := Vector2(randf_range(120.0 * es, w - 120.0 * es), randf_range(120.0 * es, h - 100.0 * es))
					snapped = arena_ref.call("_snap_to_floor", raw, 18.0 * es, true)
				NetworkManager.relocate_ult_pickup(ult_idx, snapped)
			else:
				call_deferred("relocate_random")

	func _draw() -> void:
		var glow: float = 0.72 + 0.28 * sin(_pulse)
		draw_circle(Vector2.ZERO, 17.0, Color(0.95, 0.72, 0.18, 0.24 * glow))
		draw_arc(Vector2.ZERO, 15.0, 0.0, TAU, 24, Color(1.0, 0.84, 0.24, 0.92), 2.5)
		var pts := PackedVector2Array()
		for i in range(8):
			var ang: float = float(i) * PI * 0.25 - PI * 0.5
			var r: float = 11.0 if i % 2 == 0 else 5.0
			pts.append(Vector2.from_angle(ang) * r)
		draw_colored_polygon(pts, Color(1.0, 0.88, 0.30, 0.98))


class InteractableJumpPad extends Area2D:
	var pad_color: Color = Color(1.0, 0.52, 0.16)
	var launch_vel: Vector2 = Vector2(0.0, -860.0)
	var _pulse: float = 0.0
	var _cd_by_body: Dictionary = {}
	var _spr: Sprite2D

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		collision_layer = 0
		collision_mask = 2
		var cs := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(64, 24)
		cs.shape = box
		add_child(cs)
		_spr = Sprite2D.new()
		_spr.texture = AgentData.TEX_ARENA_PROPS_SHEET
		_spr.region_enabled = true
		_spr.region_rect = AgentData.get_arena_prop_region("jump_pad")
		_spr.scale = Vector2(0.28, 0.28)
		_spr.position = Vector2(0.0, -2.0)
		add_child(_spr)
		body_entered.connect(_on_body_entered)

	func _process(delta: float) -> void:
		_pulse += delta * 5.0
		for k in _cd_by_body.keys():
			_cd_by_body[k] = float(_cd_by_body[k]) - delta
			if float(_cd_by_body[k]) <= 0.0:
				_cd_by_body.erase(k)
		if _CamCull.is_visible(self, 260.0):
			if is_instance_valid(_spr):
				var glow: float = 0.5 + 0.5 * sin(_pulse)
				_spr.scale = Vector2(0.28, 0.28 + 0.02 * glow)
				_spr.modulate = Color.WHITE.lerp(pad_color, 0.12 + 0.10 * glow)
			queue_redraw()

	func _on_body_entered(body: Node2D) -> void:
		if not body.is_in_group("players") or (body.has_method("is_alive") and not body.is_alive()):
			return
		var id: int = body.get_instance_id()
		if _cd_by_body.has(id):
			return
		_cd_by_body[id] = 0.45
		if body is CharacterBody2D:
			(body as CharacterBody2D).velocity.y = launch_vel.y
			(body as CharacterBody2D).velocity.x += launch_vel.x
		_pulse = 0.0

	func _draw() -> void:
		var glow: float = 0.65 + 0.35 * sin(_pulse)
		draw_circle(Vector2(0, -4), 24.0 + 4.0 * glow, Color(pad_color.r, pad_color.g, pad_color.b, 0.14 * glow))
		draw_line(Vector2(-10, -18 - 4.0 * glow), Vector2(0, -25 - 4.0 * glow), Color(pad_color.r, pad_color.g, pad_color.b, 0.85), 2.5)
		draw_line(Vector2(10, -18 - 4.0 * glow), Vector2(0, -25 - 4.0 * glow), Color(pad_color.r, pad_color.g, pad_color.b, 0.85), 2.5)


class InteractableTeleporter extends Area2D:
	var inter_idx: int = 0
	var target_pos: Vector2 = Vector2.ZERO
	var portal_color: Color = Color(1.0, 0.78, 0.20)
	var cooldown_left: float = 0.0
	var _pulse: float = 0.0
	var _spr: Sprite2D

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		collision_layer = 0
		collision_mask = 2
		var cs := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = 48.0
		cs.shape = circ
		add_child(cs)
		_spr = Sprite2D.new()
		_spr.texture = AgentData.TEX_ARENA_PROPS_SHEET
		_spr.region_enabled = true
		var reg: Rect2 = AgentData.get_arena_prop_region("portal")
		_spr.region_rect = reg
		_spr.scale = Vector2(0.56, 0.56)
		var tex_sz: Vector2 = _spr.texture.get_size() if _spr.texture != null else Vector2(1024.0, 1024.0)
		var sh := Shader.new()
		sh.code = """
shader_type canvas_item;
uniform vec4 region_uv = vec4(0.0, 0.0, 1.0, 1.0);
void fragment() {
	vec2 local_uv = (UV - region_uv.xy) / max(region_uv.zw, vec2(0.0001));
	float d = distance(local_uv, vec2(0.5));
	float mask = 1.0 - smoothstep(0.17, 0.325, d);
	vec4 col = texture(TEXTURE, UV) * COLOR;
	col.a *= mask;
	COLOR = col;
}
"""
		var sm := ShaderMaterial.new()
		sm.shader = sh
		sm.set_shader_parameter("region_uv", Vector4(reg.position.x / tex_sz.x, reg.position.y / tex_sz.y, reg.size.x / tex_sz.x, reg.size.y / tex_sz.y))
		_spr.material = sm
		add_child(_spr)
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)

	func trigger_cooldown() -> void:
		cooldown_left = 3.0
		queue_redraw()

	func _process(delta: float) -> void:
		_pulse += delta * 4.5
		if cooldown_left > 0.0:
			cooldown_left = maxf(0.0, cooldown_left - delta)
		if _CamCull.is_visible(self, 260.0):
			if is_instance_valid(_spr):
				if cooldown_left <= 0.0:
					_spr.rotation = wrapf(_spr.rotation + delta * 1.4, -PI, PI)
					_spr.modulate = Color.WHITE.lerp(portal_color, 0.25)
				else:
					_spr.modulate = Color(0.45, 0.48, 0.56, 0.65)
			queue_redraw()

	func _on_body_entered(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(inter_idx, "USE\nTELEPORT" if cooldown_left <= 0.0 else "CHARGING...")

	func _on_body_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			if int(body.get("nearby_interactable_idx")) == inter_idx:
				body.set_nearby_interactable(-1, "")

	func _draw() -> void:
		var ready_col: Color = portal_color if cooldown_left <= 0.0 else Color(0.42, 0.46, 0.54)
		draw_circle(Vector2.ZERO, 46.0, Color(ready_col.r, ready_col.g, ready_col.b, 0.16 + 0.08 * sin(_pulse)))


class InteractableBoostShrine extends Area2D:
	var inter_idx: int = 0
	var shrine_kind: String = "speed"
	var shrine_color: Color = Color(0.74, 0.36, 1.0)
	var cooldown_left: float = 0.0
	var _pulse: float = 0.0

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		collision_layer = 0
		collision_mask = 2
		var cs := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = 30.0
		cs.shape = circ
		add_child(cs)
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)

	func trigger_cooldown() -> void:
		cooldown_left = 10.0
		queue_redraw()

	func _process(delta: float) -> void:
		_pulse += delta * 3.5
		if cooldown_left > 0.0:
			cooldown_left = maxf(0.0, cooldown_left - delta)
		if _CamCull.is_visible(self, 260.0):
			queue_redraw()

	func _on_body_entered(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			var lbl: String = "USE\nSPEED" if shrine_kind == "speed" else "USE\nSUPPLY"
			body.set_nearby_interactable(inter_idx, lbl if cooldown_left <= 0.0 else "CHARGING...")

	func _on_body_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(-1, "")

	func _draw() -> void:
		var c: Color = shrine_color if cooldown_left <= 0.0 else Color(0.40, 0.44, 0.50)
		draw_rect(Rect2(-16, -22, 32, 44), Color(0.12, 0.15, 0.22, 0.92))
		draw_rect(Rect2(-16, -22, 32, 44), c, false, 2.5)
		draw_circle(Vector2(0, -4), 9.0 + 1.5 * sin(_pulse), Color(c.r, c.g, c.b, 0.85))


class InteractableSwitchHazard extends Area2D:
	var inter_idx: int = 0
	var hazard_kind: String = "spikes"
	var hazard_color: Color = Color(0.95, 0.30, 0.28)
	var is_active: bool = false
	var active_left: float = 0.0
	var cooldown_left: float = 0.0
	var _pulse: float = 0.0
	var _tick_accum: float = 0.0

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		collision_layer = 0
		collision_mask = 2
		var cs := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = 44.0
		cs.shape = circ
		add_child(cs)
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)

	func activate_hazard() -> void:
		is_active = true
		active_left = 3.5
		cooldown_left = 8.0
		_tick_accum = 0.0
		_apply_hazard_pulse()
		queue_redraw()

	func _process(delta: float) -> void:
		_pulse += delta * 5.0
		if cooldown_left > 0.0:
			cooldown_left = maxf(0.0, cooldown_left - delta)
		if is_active:
			active_left -= delta
			_tick_accum += delta
			if _tick_accum >= 0.45:
				_tick_accum = 0.0
				_apply_hazard_pulse()
			if active_left <= 0.0:
				is_active = false
		if _CamCull.is_visible(self, 280.0):
			queue_redraw()

	func _apply_hazard_pulse() -> void:
		var rad: float = 190.0 if hazard_kind in ["solar_flare", "low_g", "sentry"] else 135.0
		for p in NetworkManager.get_players_cached():
			if not is_instance_valid(p) or (p.has_method("is_alive") and not p.is_alive()):
				continue
			var d: float = global_position.distance_to((p as Node2D).global_position)
			if d > rad:
				continue
			match hazard_kind:
				"spikes":
					if p.has_method("apply_hit"):
						p.apply_hit(22, 0, "Spike Trap", "Arena", Vector2(0.0, -240.0))
				"laser":
					if p.has_method("apply_hit"):
						p.apply_hit(26, 0, "Laser Gate", "Arena", Vector2(0.0, -140.0))
				"solar_flare":
					var push_d: Vector2 = ((p as Node2D).global_position - global_position).normalized()
					if p.has_method("apply_hit"):
						p.apply_hit(20, 0, "Solar Altar", "Arena", push_d * 420.0 + Vector2(0.0, -180.0))
				"cryo_vent":
					if p.has_method("apply_status"):
						p.apply_status("freeze", 2.0)
				"sentry":
					if p.has_method("apply_hit"):
						p.apply_hit(24, 0, "Sentry Turret", "Arena", Vector2(0.0, -120.0))
				"low_g":
					if p is CharacterBody2D:
						(p as CharacterBody2D).velocity.y = -520.0
				"spore_cloud":
					if p.has_method("apply_status"):
						p.apply_status("poison", 3.0)

	func _on_body_entered(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			var lbl: String = "USE\n" + hazard_kind.replace("_", " ").to_upper()
			body.set_nearby_interactable(inter_idx, lbl if (cooldown_left <= 0.0 and not is_active) else "CHARGING...")

	func _on_body_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(-1, "")

	func _draw() -> void:
		var c: Color = hazard_color if (is_active or cooldown_left <= 0.0) else Color(0.42, 0.46, 0.54)
		draw_rect(Rect2(-18, -14, 36, 28), Color(0.12, 0.14, 0.20, 0.92))
		draw_rect(Rect2(-18, -14, 36, 28), c, false, 2.5)
		draw_circle(Vector2(0, -4), 6.0, c if is_active else Color(0.95, 0.24, 0.24))
		if is_active:
			var rad: float = 190.0 if hazard_kind in ["solar_flare", "low_g", "sentry"] else 135.0
			draw_circle(Vector2.ZERO, rad, Color(c.r, c.g, c.b, 0.16 + 0.08 * sin(_pulse)))
			draw_arc(Vector2.ZERO, rad, 0.0, TAU, 32, Color(c.r, c.g, c.b, 0.85), 3.0)


class InteractableDoor extends Node2D:
	var inter_idx: int = 0
	var door_pos: Vector2 = Vector2.ZERO
	var button_pos: Vector2 = Vector2.ZERO
	var is_open: bool = false

	var _door_body: StaticBody2D
	var _door_shape: CollisionShape2D
	var _btn_area: Area2D
	var _open_anim: float = 0.0

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		_door_body = StaticBody2D.new()
		_door_body.position = door_pos
		_door_body.collision_layer = 1
		_door_body.collision_mask = 0
		_door_shape = CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = Vector2(36, 180)
		_door_shape.shape = box
		_door_body.add_child(_door_shape)
		add_child(_door_body)

		_btn_area = Area2D.new()
		_btn_area.position = button_pos
		_btn_area.collision_layer = 0
		_btn_area.collision_mask = 2
		var b_cs := CollisionShape2D.new()
		var b_box := RectangleShape2D.new()
		b_box.size = Vector2(54, 54)
		b_cs.shape = b_box
		_btn_area.add_child(b_cs)
		_btn_area.body_entered.connect(_on_btn_entered)
		_btn_area.body_exited.connect(_on_btn_exited)
		add_child(_btn_area)

	func set_door_state(open_state: bool) -> void:
		is_open = open_state
		if is_instance_valid(_door_shape):
			_door_shape.set_deferred("disabled", is_open)
		for b in _btn_area.get_overlapping_bodies():
			if b.is_in_group("players") and b.get("is_local_human") == true and b.has_method("set_nearby_interactable"):
				b.set_nearby_interactable(inter_idx, "USE\nCLOSE DOOR" if is_open else "USE\nOPEN DOOR")
		queue_redraw()

	func _process(delta: float) -> void:
		var target: float = 1.0 if is_open else 0.0
		if absf(_open_anim - target) > 0.01:
			_open_anim = move_toward(_open_anim, target, delta * 3.5)
			queue_redraw()

	func _on_btn_entered(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(inter_idx, "USE\nCLOSE DOOR" if is_open else "USE\nOPEN DOOR")

	func _on_btn_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			if int(body.get("nearby_interactable_idx")) == inter_idx:
				body.set_nearby_interactable(-1, "")

	func _draw() -> void:
		draw_line(button_pos, door_pos, Color(0.24, 0.28, 0.36, 0.85), 3.0)
		# Door frame
		draw_rect(Rect2(door_pos.x - 22, door_pos.y - 96, 44, 10), Color(0.22, 0.24, 0.30))
		# Sliding dungeon gate
		var gate_h: float = 180.0 * (1.0 - _open_anim * 0.88)
		var gate_rect := Rect2(door_pos.x - 18, door_pos.y - 90, 36, gate_h)
		draw_rect(gate_rect, Color(0.28, 0.20, 0.14))
		draw_rect(gate_rect, Color(0.55, 0.60, 0.68), false, 3.0)
		for bx in [-10.0, 0.0, 10.0]:
			draw_line(Vector2(door_pos.x + bx, door_pos.y - 90), Vector2(door_pos.x + bx, door_pos.y - 90 + gate_h), Color(0.62, 0.68, 0.76), 2.5)
		# Switch box
		draw_rect(Rect2(button_pos.x - 14, button_pos.y - 20, 28, 40), Color(0.18, 0.20, 0.26))
		draw_rect(Rect2(button_pos.x - 14, button_pos.y - 20, 28, 40), Color(0.65, 0.72, 0.85), false, 2.0)
		draw_circle(button_pos + Vector2(0, -6), 7.5, Color(0.22, 0.95, 0.42) if is_open else Color(0.95, 0.24, 0.24))


class InteractableSpikeTrap extends Node2D:
	var inter_idx: int = 0
	var trap_pos: Vector2 = Vector2.ZERO
	var button_pos: Vector2 = Vector2.ZERO
	var is_on: bool = false

	var _spike_area: Area2D
	var _btn_area: Area2D
	var _extend: float = 0.0
	var _hit_cd_by_body: Dictionary = {}

	func _ready() -> void:
		if z_index == 0:
			z_index = 30
		_spike_area = Area2D.new()
		_spike_area.position = trap_pos + Vector2(0, -14)
		_spike_area.collision_layer = 0
		_spike_area.collision_mask = 2
		var s_cs := CollisionShape2D.new()
		var s_box := RectangleShape2D.new()
		s_box.size = Vector2(144, 34)
		s_cs.shape = s_box
		_spike_area.add_child(s_cs)
		add_child(_spike_area)

		_btn_area = Area2D.new()
		_btn_area.position = button_pos
		_btn_area.collision_layer = 0
		_btn_area.collision_mask = 2
		var b_cs := CollisionShape2D.new()
		var b_box := RectangleShape2D.new()
		b_box.size = Vector2(54, 54)
		b_cs.shape = b_box
		_btn_area.add_child(b_cs)
		_btn_area.body_entered.connect(_on_btn_entered)
		_btn_area.body_exited.connect(_on_btn_exited)
		add_child(_btn_area)

	func set_trap_state(on_state: bool) -> void:
		is_on = on_state
		for b in _btn_area.get_overlapping_bodies():
			if b.is_in_group("players") and b.get("is_local_human") == true and b.has_method("set_nearby_interactable"):
				b.set_nearby_interactable(inter_idx, "USE\nSPIKES OFF" if is_on else "USE\nSPIKES ON")
		queue_redraw()

	func _physics_process(delta: float) -> void:
		var target: float = 1.0 if is_on else 0.0
		if absf(_extend - target) > 0.01:
			_extend = move_toward(_extend, target, delta * 5.0)
			queue_redraw()
		for k in _hit_cd_by_body.keys():
			_hit_cd_by_body[k] = float(_hit_cd_by_body[k]) - delta
			if float(_hit_cd_by_body[k]) <= 0.0:
				_hit_cd_by_body.erase(k)
		if not is_on or _extend < 0.35:
			return
		for body in _spike_area.get_overlapping_bodies():
			if not body.is_in_group("players") or (body.has_method("is_alive") and not body.is_alive()):
				continue
			var bid: int = body.get_instance_id()
			if _hit_cd_by_body.has(bid):
				continue
			_hit_cd_by_body[bid] = 0.55
			if body.has_method("apply_hit"):
				body.apply_hit(28, 0, "Dungeon Spikes", "Arena", Vector2(0.0, -340.0))

	func _on_btn_entered(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			body.set_nearby_interactable(inter_idx, "USE\nSPIKES OFF" if is_on else "USE\nSPIKES ON")

	func _on_btn_exited(body: Node2D) -> void:
		if body.is_in_group("players") and body.get("is_local_human") == true and body.has_method("set_nearby_interactable"):
			if int(body.get("nearby_interactable_idx")) == inter_idx:
				body.set_nearby_interactable(-1, "")

	func _draw() -> void:
		draw_line(button_pos, trap_pos, Color(0.24, 0.28, 0.36, 0.85), 3.0)
		# Floor spike base plate
		draw_rect(Rect2(trap_pos.x - 74, trap_pos.y - 4, 148, 10), Color(0.20, 0.22, 0.28))
		draw_rect(Rect2(trap_pos.x - 74, trap_pos.y - 4, 148, 10), Color(0.50, 0.54, 0.62), false, 2.0)
		# Actual sharp steel triangular spikes emerging when toggled ON
		var sp_h: float = 28.0 * _extend
		if sp_h > 1.0:
			for i in range(8):
				var cx: float = trap_pos.x - 63.0 + float(i) * 18.0
				var base_y: float = trap_pos.y - 4.0
				var tip_y: float = base_y - sp_h
				draw_colored_polygon(PackedVector2Array([
					Vector2(cx - 7.5, base_y), Vector2(cx, tip_y), Vector2(cx + 7.5, base_y)
				]), Color(0.76, 0.80, 0.88))
				draw_colored_polygon(PackedVector2Array([
					Vector2(cx - 2.5, lerpf(base_y, tip_y, 0.65)), Vector2(cx, tip_y), Vector2(cx + 2.5, lerpf(base_y, tip_y, 0.65))
				]), Color(0.92, 0.24, 0.24))
		# Switch box
		draw_rect(Rect2(button_pos.x - 14, button_pos.y - 20, 28, 40), Color(0.18, 0.20, 0.26))
		draw_rect(Rect2(button_pos.x - 14, button_pos.y - 20, 28, 40), Color(0.65, 0.72, 0.85), false, 2.0)
		draw_circle(button_pos + Vector2(0, -6), 7.5, Color(0.22, 0.95, 0.42) if is_on else Color(0.95, 0.24, 0.24))


class ArenaAutoMineManager extends Node2D:
	var arena_ref: Node = null
	var target_mines: int = 3
	var _mines: Dictionary = {}
	var _next_mine_id: int = 1
	var _check_accum: float = 0.2

	func _ready() -> void:
		if not NetworkManager.is_network_active() or NetworkManager.is_host_active():
			call_deferred("_ensure_mines")

	func _process(delta: float) -> void:
		if NetworkManager.is_network_active() and not NetworkManager.is_host_active():
			return
		_check_accum -= delta
		if _check_accum <= 0.0:
			_check_accum = 0.5
			_ensure_mines()

	func _ensure_mines() -> void:
		if arena_ref == null:
			return
		for mid in _mines.keys():
			if not is_instance_valid(_mines[mid]):
				_mines.erase(mid)
		while _mines.size() < target_mines:
			var w: float = float(arena_ref.get("arena_width"))
			var h: float = float(arena_ref.get("arena_height"))
			var raw := Vector2(randf_range(160.0, w - 160.0), randf_range(220.0, h - 120.0))
			var pos: Vector2 = arena_ref.call("_snap_to_floor", raw, 8.0, true)
			var mid: int = _next_mine_id
			_next_mine_id += 1
			NetworkManager.sync_mine_event("spawn", mid, pos)

	func handle_network_mine_event(action: String, mine_id: int, pos: Vector2) -> void:
		if action == "spawn":
			if _mines.has(mine_id) and is_instance_valid(_mines[mine_id]):
				return
			var m := ArenaAutoMine.new()
			m.mine_id = mine_id
			m.position = pos
			add_child(m)
			_mines[mine_id] = m
		elif action == "detonate":
			if _mines.has(mine_id):
				var m: Node = _mines[mine_id]
				_mines.erase(mine_id)
				if is_instance_valid(m) and m.has_method("_detonate_local"):
					m._detonate_local()


class ArenaAutoMine extends Area2D:
	const EXPLOSION_RES: PackedScene = preload("res://scenes/Explosion.tscn")
	var mine_id: int = 0
	var _arm_timer: float = 0.8
	var _pulse: float = 0.0
	var _detonated: bool = false

	func _ready() -> void:
		collision_layer = 0
		collision_mask = 2
		var cs := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = 28.0
		cs.shape = circ
		add_child(cs)

	func _physics_process(delta: float) -> void:
		if _detonated:
			return
		_pulse += delta * 8.0
		if _arm_timer > 0.0:
			_arm_timer = maxf(0.0, _arm_timer - delta)
			queue_redraw()
			return
		if NetworkManager.is_network_active() and not NetworkManager.is_host_active():
			queue_redraw()
			return
		for body in get_overlapping_bodies():
			if body.is_in_group("players") and (not body.has_method("is_alive") or body.is_alive()):
				NetworkManager.sync_mine_event("detonate", mine_id, global_position)
				return
		queue_redraw()

	func _detonate_local() -> void:
		if _detonated:
			return
		_detonated = true
		var parent_node: Node = get_parent()
		if parent_node != null:
			var exp := EXPLOSION_RES.instantiate()
			exp.global_position = global_position
			exp.explosion_radius = 125.0
			exp.max_damage = 68
			exp.shooter_peer_id = 0
			exp.shooter_name = "Outpost Mine"
			exp.weapon_name = "Proximity Mine"
			exp.can_deal_damage = (not NetworkManager.is_network_active()) or NetworkManager.is_host_active()
			exp.allow_self_damage = true
			parent_node.add_child(exp)
		queue_free()

	func _draw() -> void:
		draw_texture_rect_region(WeaponData.TEX_BOMBS_SHEET, Rect2(-13.0, -14.0, 26.0, 26.0), WeaponData.get_bomb_region("mine"))
		var led_on: bool = _arm_timer <= 0.0 and sin(_pulse) > 0.0
		if led_on:
			draw_circle(Vector2(0, -1), 3.0, Color(1.0, 0.25, 0.18, 0.85))


class GroundBombIcon extends Node2D:
	const BOMB_TYPE_BY_IDX: PackedStringArray = ["frag", "sticky", "time", "mine", "cluster"]
	var bomb_idx: int = 0

	func _draw() -> void:
		draw_circle(Vector2.ZERO, 26.0, Color(1.0, 0.86, 0.34, 0.14))
		draw_circle(Vector2.ZERO, 18.0, Color(1.0, 0.94, 0.56, 0.18))
		var r := Rect2(-15.0, -15.0, 30.0, 30.0)
		var b_key: String = BOMB_TYPE_BY_IDX[bomb_idx] if (bomb_idx >= 0 and bomb_idx < BOMB_TYPE_BY_IDX.size()) else "frag"
		draw_texture_rect_region(WeaponData.TEX_BOMBS_SHEET, r, WeaponData.get_bomb_region(b_key))


class TreasurePointOrb extends Node2D:
	var orb_kind: String = "abil_orb"
	var slot_idx: int = 0

	func _draw() -> void:
		if orb_kind == "ult_full":
			draw_circle(Vector2.ZERO, 20.0, Color(1.0, 0.28, 0.22, 0.28))
			draw_circle(Vector2.ZERO, 14.0, Color(1.0, 0.26, 0.24))
			draw_arc(Vector2.ZERO, 14.0, 0.0, TAU, 24, Color(1.0, 0.86, 0.30), 2.8)
			draw_circle(Vector2(-3.5, -3.5), 4.5, Color(1.0, 0.94, 0.78))
		else:
			var col: Color = Color(1.0, 0.84, 0.24) if slot_idx == 0 else (Color(0.32, 0.94, 0.56) if slot_idx == 1 else Color(0.76, 0.46, 1.0))
			draw_circle(Vector2.ZERO, 12.5, Color(col.r, col.g, col.b, 0.28))
			draw_circle(Vector2.ZERO, 8.5, col)
			draw_arc(Vector2.ZERO, 8.5, 0.0, TAU, 20, Color.WHITE, 1.8)
			draw_circle(Vector2(-2.0, -2.0), 2.5, Color(1.0, 1.0, 1.0, 0.9))


const SHOOTING_RANGE_TARGET_COUNT: int = 6


func _init_shooting_range() -> void:
	_shooting_targets.clear()
	_shooting_hits = 0
	_shooting_score = 0
	if _hud != null and not is_instance_valid(_shooting_hud_lbl):
		_shooting_hud_lbl = Label.new()
		_shooting_hud_lbl.anchor_left = 0.5
		_shooting_hud_lbl.anchor_right = 0.5
		_shooting_hud_lbl.offset_left = -160
		_shooting_hud_lbl.offset_right = 160
		_shooting_hud_lbl.offset_top = 86
		_shooting_hud_lbl.offset_bottom = 114
		_shooting_hud_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_shooting_hud_lbl.add_theme_font_size_override("font_size", 16)
		_shooting_hud_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.35))
		_shooting_hud_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		_shooting_hud_lbl.add_theme_constant_override("outline_size", 3)
		_shooting_hud_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hud.add_child(_shooting_hud_lbl)
	_update_shooting_hud()
	for _i in range(SHOOTING_RANGE_TARGET_COUNT):
		_spawn_shooting_target()


func _update_shooting_hud() -> void:
	if is_instance_valid(_shooting_hud_lbl):
		_shooting_hud_lbl.text = "SHOOTING RANGE  |  TARGETS: %d  |  SCORE: %d" % [_shooting_hits, _shooting_score]


func _tick_shooting_range(_delta: float) -> void:
	var alive: Array[Node2D] = []
	for t in _shooting_targets:
		if is_instance_valid(t):
			alive.append(t)
	_shooting_targets = alive
	while _shooting_targets.size() < SHOOTING_RANGE_TARGET_COUNT:
		_spawn_shooting_target()


func _spawn_shooting_target() -> void:
	var pos := _find_open_target_pos()
	var tgt := ShootingRangeTarget.new()
	var is_gold: bool = (randf() < 0.25)
	tgt.is_gold = is_gold
	tgt.max_hp = 35.0 if is_gold else 60.0
	tgt.points = 200 if is_gold else 100
	tgt.radius = 20.0 if is_gold else 25.0
	tgt.global_position = pos
	tgt.destroyed.connect(_on_shooting_target_destroyed)
	_world_geometry.add_child(tgt)
	_shooting_targets.append(tgt)


func _find_open_target_pos() -> Vector2:
	var space := get_world_2d().direct_space_state
	var pad_x: float = 130.0
	var pad_y: float = 110.0
	for _attempt in range(28):
		var cand := Vector2(
			randf_range(pad_x, maxf(pad_x + 40.0, arena_width - pad_x)),
			randf_range(pad_y, maxf(pad_y + 40.0, arena_height - pad_y))
		)
		var q := PhysicsPointQueryParameters2D.new()
		q.position = cand
		q.collision_mask = 1
		q.collide_with_bodies = true
		q.collide_with_areas = false
		if not space.intersect_point(q, 1).is_empty():
			continue
		var too_close := false
		for t in _shooting_targets:
			if is_instance_valid(t) and t.global_position.distance_to(cand) < 110.0:
				too_close = true
				break
		if not too_close:
			return cand
	return Vector2(arena_width * 0.5, arena_height * 0.5)


func _on_shooting_target_destroyed(pts: int, _hit_pos: Vector2) -> void:
	_shooting_hits += 1
	_shooting_score += pts
	_update_shooting_hud()


class ShootingRangeTarget extends StaticBody2D:
	signal destroyed(points: int, pos: Vector2)

	var max_hp: float = 60.0
	var hp: float = 60.0
	var points: int = 100
	var radius: float = 25.0
	var is_gold: bool = false
	var _flash_t: float = 0.0
	var _bob_t: float = 0.0
	var _base_y: float = 0.0

	func _ready() -> void:
		hp = max_hp
		_base_y = position.y
		_bob_t = randf() * TAU
		collision_layer = 2
		collision_mask = 0
		add_to_group("shooting_targets")
		var cs := CollisionShape2D.new()
		var circ := CircleShape2D.new()
		circ.radius = radius
		cs.shape = circ
		add_child(cs)

	func _process(delta: float) -> void:
		_bob_t += delta * 2.6
		position.y = _base_y + sin(_bob_t) * 7.0
		if _flash_t > 0.0:
			_flash_t = maxf(0.0, _flash_t - delta)
			queue_redraw()

	func on_target_hit(dmg: float, hit_pos: Vector2, _shooter_id: int) -> void:
		hp -= dmg
		_flash_t = 0.12
		_spawn_hit_popup(int(roundf(dmg)), hp <= 0.0)
		queue_redraw()
		if hp <= 0.0:
			destroyed.emit(points, hit_pos)
			queue_free()

	func _spawn_hit_popup(dmg_val: int, is_kill: bool) -> void:
		var p := get_parent()
		if p == null:
			return
		var lbl := Label.new()
		lbl.text = "+%d!" % points if is_kill else "-%d" % dmg_val
		lbl.global_position = global_position + Vector2(-18, -radius - 20)
		lbl.add_theme_font_size_override("font_size", 16 if is_kill else 13)
		lbl.add_theme_color_override("font_color", Color(1.0, 0.90, 0.28) if is_kill else Color.WHITE)
		lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		lbl.add_theme_constant_override("outline_size", 3)
		p.add_child(lbl)
		var tw := lbl.create_tween()
		tw.tween_property(lbl, "position:y", lbl.position.y - 28.0, 0.45)
		tw.parallel().tween_property(lbl, "modulate:a", 0.0, 0.45)
		tw.tween_callback(lbl.queue_free)

	func _draw() -> void:
		var outer_col := Color(0.95, 0.72, 0.18) if is_gold else Color(0.88, 0.22, 0.22)
		var mid_col := Color.WHITE
		if _flash_t > 0.0:
			outer_col = Color.WHITE
			mid_col = Color(1.0, 0.92, 0.45)
		draw_circle(Vector2.ZERO, radius + 3.0, Color(0.0, 0.0, 0.0, 0.45))
		draw_circle(Vector2.ZERO, radius, outer_col)
		draw_circle(Vector2.ZERO, radius * 0.68, mid_col)
		draw_circle(Vector2.ZERO, radius * 0.36, outer_col)
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 28, Color(0.12, 0.12, 0.14), 2.2)
		if hp < max_hp:
			var bw: float = radius * 1.8
			var ratio: float = clampf(hp / maxf(1.0, max_hp), 0.0, 1.0)
			draw_rect(Rect2(-bw * 0.5, -radius - 10.0, bw, 5.0), Color(0.1, 0.1, 0.1, 0.85), true)
			draw_rect(Rect2(-bw * 0.5, -radius - 10.0, bw * ratio, 5.0), Color(0.32, 0.96, 0.48), true)


class OrganicInkOutline extends Node2D:
	var polygons: Array[PackedVector2Array] = []
	var arena_size: Vector2 = Vector2(4506.0, 2856.0)
	var theme_name: String = "crimson"

	func _draw() -> void:
		var edge_col := Color(0.05, 0.02, 0.03, 0.58) if theme_name == "crimson" else Color(0.03, 0.05, 0.04, 0.58)
		var mid_x: float = arena_size.x * 0.5
		for poly in polygons:
			var n: int = poly.size()
			for i in range(n):
				var a: Vector2 = poly[i]
				var b: Vector2 = poly[(i + 1) % n]
				# Skip outer frame boundaries
				if (a.x <= 6.0 and b.x <= 6.0) or (a.x >= arena_size.x - 6.0 and b.x >= arena_size.x - 6.0):
					continue
				if (a.y <= 6.0 and b.y <= 6.0) or (a.y >= arena_size.y - 6.0 and b.y >= arena_size.y - 6.0):
					continue
				# Skip Moss Catacombs ceiling/floor seam strip overlap
				if theme_name == "catacombs" and absf(a.x - mid_x) < 76.0 and absf(b.x - mid_x) < 76.0 and (a.y < 145.0 or a.y > arena_size.y - 90.0):
					continue
				draw_line(a, b, edge_col, 2.8, true)


class LadderZone extends Area2D:
	var ladder_rect: Rect2 = Rect2()

	func setup_ladder(rect: Rect2) -> void:
		ladder_rect = rect
		position = rect.get_center()
		collision_layer = 0
		collision_mask = 2
		monitoring = true
		var cs := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = rect.size
		cs.shape = sh
		add_child(cs)
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)

	func _on_body_entered(body: Node) -> void:
		if body.is_in_group("players") and body.has_method("set_on_ladder"):
			body.set_on_ladder(true)

	func _on_body_exited(body: Node) -> void:
		if body.is_in_group("players") and body.has_method("set_on_ladder"):
			body.set_on_ladder(false)


class AnimatedWaterOverlay extends Node2D:
	var _rect: Rect2 = Rect2()
	var _t: float = 0.0
	var _bubbles: Array[Dictionary] = []

	func setup_overlay(local_rect: Rect2) -> void:
		_rect = local_rect
		_bubbles.clear()
		var count: int = clampi(int(_rect.size.x / 55.0), 8, 20)
		for i in range(count):
			var seed_v: float = float(i) * 1.6180339
			_bubbles.append({
				"xf": fmod(seed_v * 0.73 + 0.07, 0.90) + 0.05,
				"phase": seed_v * 3.1,
				"speed": 0.14 + fmod(seed_v * 0.37, 0.16),
				"rad": 2.0 + fmod(seed_v * 2.3, 2.6),
			})

	func _process(delta: float) -> void:
		_t += delta
		queue_redraw()

	func _draw() -> void:
		if _rect.size.x <= 4.0 or _rect.size.y <= 4.0:
			return
		var x0: float = _rect.position.x
		var y0: float = _rect.position.y
		var w: float = _rect.size.x
		var h: float = _rect.size.y
		var surf_y: float = y0 + h * 0.085

		# Swaying underwater light rays
		for ri in range(4):
			var rf: float = 0.16 + float(ri) * 0.22
			var sway: float = sin(_t * 0.75 + float(ri) * 1.5) * 16.0
			var rx_top: float = x0 + w * rf + sway
			var rx_bot: float = rx_top - h * 0.24
			var bw: float = 22.0 + 8.0 * cos(_t * 0.9 + float(ri))
			var ray_a: float = 0.035 + 0.03 * (0.5 + 0.5 * sin(_t * 1.15 + float(ri) * 1.9))
			var poly := PackedVector2Array([
				Vector2(rx_top - bw * 0.4, surf_y + 4.0),
				Vector2(rx_top + bw * 0.4, surf_y + 4.0),
				Vector2(rx_bot + bw, y0 + h * 0.92),
				Vector2(rx_bot - bw, y0 + h * 0.92),
			])
			draw_colored_polygon(poly, Color(0.68, 0.92, 1.0, ray_a))

		# Animated surface wave crest & secondary ripple
		var segs: int = 28
		var pts1 := PackedVector2Array()
		var pts2 := PackedVector2Array()
		pts1.resize(segs + 1)
		pts2.resize(segs + 1)
		for s in range(segs + 1):
			var frac: float = float(s) / float(segs)
			var wx: float = x0 + w * frac
			var w1: float = sin(_t * 2.5 + frac * 14.0) * 3.2 + cos(_t * 1.7 - frac * 9.0) * 1.6
			var w2: float = sin(_t * 2.1 - frac * 11.0 + 1.4) * 2.4
			pts1[s] = Vector2(wx, surf_y + w1)
			pts2[s] = Vector2(wx, surf_y + 7.0 + w2)
		draw_polyline(pts1, Color(0.78, 0.96, 1.0, 0.42), 2.5, true)
		draw_polyline(pts2, Color(0.56, 0.88, 0.98, 0.24), 1.8, true)

		# Subtle drifting horizontal current streaks
		for ci in range(4):
			var cy: float = y0 + h * (0.28 + float(ci) * 0.16)
			var cx_frac: float = fmod(_t * (0.045 + float(ci) * 0.012) + float(ci) * 0.27, 1.0)
			var cx: float = x0 + w * (0.08 + cx_frac * 0.84)
			var clen: float = minf(38.0, w * 0.12)
			var ca: float = 0.14 * sin(cx_frac * PI)
			draw_line(Vector2(cx - clen, cy), Vector2(cx + clen, cy), Color(0.65, 0.90, 1.0, ca), 1.5, true)

		# Rising underwater bubbles
		for b in _bubbles:
			var prog: float = fmod(_t * float(b["speed"]) + float(b["phase"]), 1.0)
			var by: float = lerpf(y0 + h * 0.92, surf_y + 4.0, prog)
			var bx: float = x0 + w * float(b["xf"]) + sin(_t * 2.6 + float(b["phase"]) * 4.0) * 5.5
			var rad: float = float(b["rad"])
			var alpha: float = sin(prog * PI) * 0.55
			if alpha > 0.02:
				draw_arc(Vector2(bx, by), rad, 0.0, TAU, 10, Color(0.76, 0.95, 1.0, alpha), 1.2, true)
				draw_circle(Vector2(bx - rad * 0.3, by - rad * 0.3), maxf(0.8, rad * 0.25), Color(0.95, 0.99, 1.0, alpha * 0.85))


class WaterPoolZone extends Area2D:
	var pool_rect: Rect2 = Rect2()
	var show_visuals: bool = true
	var _t: float = 0.0
	var _splashes: Array[Dictionary] = []

	func setup_pool(rect: Rect2, draw_vis: bool = true) -> void:
		pool_rect = rect
		show_visuals = draw_vis
		position = rect.get_center()
		collision_layer = 0
		collision_mask = 2
		monitoring = true
		var cs := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = Vector2(rect.size.x * 0.92, rect.size.y * 0.78)
		cs.shape = sh
		add_child(cs)
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)
		set_process(true)

	func _process(delta: float) -> void:
		if not show_visuals and _splashes.is_empty():
			return
		_t += delta
		for i in range(_splashes.size() - 1, -1, -1):
			_splashes[i]["age"] = float(_splashes[i]["age"]) + delta
			if float(_splashes[i]["age"]) >= float(_splashes[i]["dur"]):
				_splashes.remove_at(i)
		if _CamCull.get_rect(self, 220.0).intersects(pool_rect):
			queue_redraw()

	func _spawn_splash(world_x: float) -> void:
		var hw: float = pool_rect.size.x * 0.42
		var lx: float = clampf(world_x - global_position.x, -hw, hw)
		_splashes.append({
			"x": lx,
			"y": -pool_rect.size.y * 0.34,
			"age": 0.0,
			"dur": 0.48,
		})

	func _on_body_entered(body: Node) -> void:
		if body.is_in_group("players") and body.has_method("set_in_water"):
			body.set_in_water(true)
			if body is Node2D:
				_spawn_splash((body as Node2D).global_position.x)

	func _on_body_exited(body: Node) -> void:
		if body.is_in_group("players") and body.has_method("set_in_water"):
			body.set_in_water(false)
			if body is Node2D:
				_spawn_splash((body as Node2D).global_position.x)

	func _draw() -> void:
		if show_visuals:
			var hw: float = pool_rect.size.x * 0.44
			var hh: float = pool_rect.size.y * 0.36
			draw_rect(Rect2(-hw, -hh, hw * 2.0, hh * 2.0), Color(0.18, 0.44, 0.68, 0.22), true)
			var prev_p := Vector2(-hw, -hh + sin(_t * 2.6) * 5.0)
			for s in range(1, 25):
				var frac: float = float(s) / 24.0
				var wx: float = lerpf(-hw, hw, frac)
				var wy: float = -hh + sin(_t * 2.6 + frac * 11.0) * 5.0 + cos(_t * 1.9 - frac * 7.0) * 3.0
				var cur_p := Vector2(wx, wy)
				draw_line(prev_p, cur_p, Color(0.55, 0.86, 1.0, 0.52), 3.0, true)
				prev_p = cur_p
			for wi in range(5):
				var ry: float = lerpf(-hh * 0.35, hh * 0.65, float(wi) / 4.0)
				var rx_off: float = sin(_t * 1.4 + float(wi) * 1.7) * hw * 0.28
				var rlen: float = 46.0 + 18.0 * cos(_t * 1.8 + float(wi))
				draw_line(Vector2(rx_off - rlen, ry), Vector2(rx_off + rlen, ry), Color(0.62, 0.90, 1.0, 0.24), 2.0, true)
		for sp in _splashes:
			var p: float = clampf(float(sp["age"]) / float(sp["dur"]), 0.0, 1.0)
			var sx: float = float(sp["x"])
			var sy: float = float(sp["y"])
			var a: float = (1.0 - p) * 0.65
			var rw: float = 10.0 + p * 36.0
			draw_line(Vector2(sx - rw, sy), Vector2(sx + rw, sy), Color(0.78, 0.96, 1.0, a), 2.2, true)
			for di in range(-2, 3):
				if di == 0:
					continue
				var dx: float = float(di) * (8.0 + p * 18.0)
				var dy: float = -sin(p * PI) * (16.0 - absf(float(di)) * 3.0)
				draw_circle(Vector2(sx + dx, sy + dy), 2.2 * (1.0 - p * 0.5), Color(0.80, 0.96, 1.0, a))


class OrganicMapAtmosphere extends Node2D:
	var _theme: String = "crimson"
	var _entity_scale: float = 1.0
	var _crystals: Array[Vector2] = []
	var _dragon_eyes: Array[Vector2] = []
	var _motes: Array[Dictionary] = []
	var _arena_size: Vector2 = Vector2(4506.0, 2856.0)
	var _t: float = 0.0
	var _glow_layer: Node2D = null

	func setup_atmosphere(data: Dictionary) -> void:
		_theme = str(data.get("theme", "crimson"))
		_entity_scale = clampf(float(data.get("entity_scale", 1.0)), 0.25, 1.50)
		_arena_size = Vector2(float(data.get("width", 4506.0)), float(data.get("height", 2856.0)))
		_crystals.clear()
		for cr in (data.get("crystals", []) as Array):
			if cr is Array and (cr as Array).size() >= 2:
				_crystals.append(Vector2(float(cr[0]), float(cr[1])))
		_dragon_eyes.clear()
		for ey in (data.get("dragon_eyes", []) as Array):
			if ey is Array and (ey as Array).size() >= 2:
				_dragon_eyes.append(Vector2(float(ey[0]), float(ey[1])))

		var rng := RandomNumberGenerator.new()
		rng.seed = 91823 if _theme == "crimson" else 44217
		_motes.clear()
		var margin_x: float = minf(260.0 * _entity_scale, _arena_size.x * 0.15)
		for i in range(28):
			_motes.append({
				"x": rng.randf_range(margin_x, _arena_size.x - margin_x),
				"phase": rng.randf(),
				"speed": rng.randf_range(0.03, 0.08),
				"rad": rng.randf_range(3.0, 6.5) * _entity_scale,
				"sway": rng.randf_range(18.0, 46.0) * _entity_scale,
				"freq": rng.randf_range(1.2, 2.8)
			})

		_glow_layer = _AtmosphereGlowDraw.new()
		_glow_layer.owner_atm = self
		var add_mat := CanvasItemMaterial.new()
		add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_glow_layer.material = add_mat
		add_child(_glow_layer)

	var _glow_accum: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		_glow_accum += delta
		if _glow_accum >= 0.05 and is_instance_valid(_glow_layer):
			_glow_accum = 0.0
			_glow_layer.queue_redraw()


class _AtmosphereGlowDraw extends Node2D:
	var owner_atm: OrganicMapAtmosphere = null

	func _draw() -> void:
		if owner_atm == null:
			return
		var t: float = owner_atm._t
		var es: float = owner_atm._entity_scale
		var cam_r: Rect2 = _CamCull.get_rect(self, 280.0)
		var is_crimson: bool = (owner_atm._theme == "crimson")
		var cry_col := Color(1.0, 0.22, 0.34) if is_crimson else (Color(0.28, 1.0, 0.72) if owner_atm._theme == "moss" else (Color(0.76, 0.42, 1.0) if owner_atm._theme == "galaxy" else (Color(0.54, 0.92, 1.0) if owner_atm._theme == "snow" else (Color(0.56, 0.40, 1.0) if owner_atm._theme == "blackhole" else (Color(1.0, 0.74, 0.30) if owner_atm._theme == "desert" else Color(0.42, 0.92, 1.0))))))
		for i in range(owner_atm._crystals.size()):
			var cpos: Vector2 = owner_atm._crystals[i]
			if not cam_r.has_point(cpos):
				continue
			var pulse: float = 0.72 + 0.28 * sin(t * 2.4 + float(i) * 1.1)
			draw_circle(cpos, 82.0 * es * pulse, Color(cry_col.r, cry_col.g, cry_col.b, 0.14 * pulse))
			draw_circle(cpos, 34.0 * es * pulse, Color(cry_col.r, cry_col.g, cry_col.b, 0.28 * pulse))

		for j in range(owner_atm._dragon_eyes.size()):
			var epos: Vector2 = owner_atm._dragon_eyes[j]
			if not cam_r.has_point(epos):
				continue
			var flicker: float = 0.75 + 0.25 * sin(t * 5.2 + float(j) * 1.9)
			draw_circle(epos, 38.0 * es * flicker, Color(1.0, 0.18, 0.12, 0.20 * flicker))
			draw_circle(epos, 14.0 * es * flicker, Color(1.0, 0.45, 0.22, 0.42 * flicker))

		var h: float = owner_atm._arena_size.y
		for m in owner_atm._motes:
			var p: float = fmod(float(m["phase"]) + t * float(m["speed"]), 1.0)
			var my: float = lerpf(h * 0.92, h * 0.08, p)
			var mx: float = float(m["x"]) + sin(t * float(m["freq"]) + float(m["phase"]) * TAU) * float(m["sway"])
			if not cam_r.has_point(Vector2(mx, my)):
				continue
			var a: float = sin(p * PI) * 0.48
			draw_circle(Vector2(mx, my), float(m["rad"]), Color(cry_col.r, cry_col.g, cry_col.b, a))


func _build_lightning_zone() -> void:
	if _world_geometry.get_node_or_null("ArenaLightningZone") != null:
		return
	var lz := _LightningZoneFX.new()
	lz.name = "ArenaLightningZone"
	lz.z_index = 45
	lz.configure(Vector2(arena_width, arena_height), entity_scale)
	_world_geometry.add_child(lz)


class _LightningZoneFX extends Node2D:
	var _arena_size: Vector2 = Vector2(2240.0, 1280.0)
	var _es: float = 1.0
	var _t: float = 0.0
	var _bolt_seed: int = 1

	func configure(sz: Vector2, es: float) -> void:
		_arena_size = sz
		_es = es
		queue_redraw()

	var _redraw_accum: float = 0.0

	func _process(delta: float) -> void:
		_t += delta
		var new_seed: int = int(_t * 10.0)
		_redraw_accum += delta
		if new_seed != _bolt_seed or _redraw_accum >= 0.05:
			_bolt_seed = new_seed
			_redraw_accum = 0.0
			var cam_r: Rect2 = _CamCull.get_rect(self, 220.0)
			var zr: Rect2 = NetworkManager.get_chase_zone_rect(_arena_size)
			if not zr.encloses(cam_r):
				queue_redraw()

	func _draw() -> void:
		var w: float = _arena_size.x
		var h: float = _arena_size.y
		var zr: Rect2 = NetworkManager.get_chase_zone_rect(_arena_size)
		var cam_r: Rect2 = _CamCull.get_rect(self, 220.0)
		if zr.encloses(cam_r):
			return
		var x0: float = zr.position.x
		var y0: float = zr.position.y
		var x1: float = zr.end.x
		var y1: float = zr.end.y
		var zw: float = zr.size.x
		var zh: float = zr.size.y
		var ext: float = maxf(2400.0, maxf(w, h) * 1.1)
		var pulse: float = 0.85 + 0.15 * sin(_t * 5.2)

		# PUBG-style translucent electric blue zone starting 25% outside the map edges
		var zone_col := Color(0.06, 0.34, 0.96, 0.30 * pulse)
		draw_rect(Rect2(x0 - ext, y0 - ext, ext, zh + ext * 2.0), zone_col, true)
		draw_rect(Rect2(x1, y0 - ext, ext, zh + ext * 2.0), zone_col, true)
		draw_rect(Rect2(x0, y0 - ext, zw, ext), zone_col, true)
		draw_rect(Rect2(x0, y1, zw, ext), zone_col, true)

		# Glowing perimeter energy barrier (outer aura + cyan plasma core)
		var border_rect := Rect2(x0, y0, zw, zh)
		draw_rect(border_rect, Color(0.10, 0.52, 1.0, 0.32 * pulse), false, 18.0 * _es)
		draw_rect(border_rect, Color(0.28, 0.86, 1.0, 0.78 * pulse), false, 5.5 * _es)
		draw_rect(border_rect, Color(0.84, 0.96, 1.0, 0.92), false, 2.0 * _es)

		# Animated crackling lightning bolts along visible boundaries only
		var rng := RandomNumberGenerator.new()
		rng.seed = 4099 + _bolt_seed * 7919
		if cam_r.position.x <= x0 + 80.0 * _es:
			_draw_edge_lightning(rng, Vector2(x0, maxf(y0, cam_r.position.y)), Vector2(x0, minf(y1, cam_r.end.y)), Vector2(-1.0, 0.0))
		if cam_r.end.x >= x1 - 80.0 * _es:
			_draw_edge_lightning(rng, Vector2(x1, maxf(y0, cam_r.position.y)), Vector2(x1, minf(y1, cam_r.end.y)), Vector2(1.0, 0.0))
		if cam_r.position.y <= y0 + 80.0 * _es:
			_draw_edge_lightning(rng, Vector2(maxf(x0, cam_r.position.x), y0), Vector2(minf(x1, cam_r.end.x), y0), Vector2(0.0, -1.0))
		if cam_r.end.y >= y1 - 80.0 * _es:
			_draw_edge_lightning(rng, Vector2(maxf(x0, cam_r.position.x), y1), Vector2(minf(x1, cam_r.end.x), y1), Vector2(0.0, 1.0))

	func _draw_edge_lightning(rng: RandomNumberGenerator, p0: Vector2, p1: Vector2, out_n: Vector2) -> void:
		var seg_len: float = 110.0 * _es
		var total_len: float = p0.distance_to(p1)
		var steps: int = maxi(4, int(ceilf(total_len / seg_len)))
		var prev_pt: Vector2 = p0
		for i in range(1, steps + 1):
			var t: float = float(i) / float(steps)
			var base_pt: Vector2 = p0.lerp(p1, t)
			var jitter: float = 0.0 if i == steps else rng.randf_range(-16.0, 16.0) * _es
			var cur_pt: Vector2 = base_pt + out_n * jitter
			draw_line(prev_pt, cur_pt, Color(0.32, 0.88, 1.0, 0.55), 4.5 * _es, true)
			draw_line(prev_pt, cur_pt, Color(0.90, 0.98, 1.0, 0.92), 1.8 * _es, true)
			if i < steps and rng.randf() < 0.30:
				var fork_dir: Vector2 = (out_n + Vector2(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.6, 0.6))).normalized()
				var fork_mid: Vector2 = cur_pt + fork_dir * rng.randf_range(22.0, 48.0) * _es
				var fork_end: Vector2 = fork_mid + (out_n + Vector2(rng.randf_range(-0.7, 0.7), rng.randf_range(-0.7, 0.7))).normalized() * rng.randf_range(18.0, 42.0) * _es
				draw_line(cur_pt, fork_mid, Color(0.55, 0.92, 1.0, 0.85), 2.0 * _es, true)
				draw_line(fork_mid, fork_end, Color(0.85, 0.98, 1.0, 0.75), 1.3 * _es, true)
			prev_pt = cur_pt
