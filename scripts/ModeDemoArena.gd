extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/Player.tscn")

var arena_width: float = 1120.0
var arena_height: float = 640.0
var demo_is_agent: bool = false
var zoom_level: int = 1

const ZOOM_STEPS: Array[float] = [0.46, 0.72, 1.05, 1.48, 2.05]

var _cam: Camera2D = null
var _bots: Array[Node] = []
var _platforms: Array[Rect2] = []
var _spawn_points: Array[Vector2] = []
var _prev_match_mode: int = 0
var _prev_unlimited_jet: bool = false
var _cam_focus_bot: Node2D = null
var _cam_switch_timer: float = 0.0
var _fx_time: float = 0.0


func _ready() -> void:
	_prev_match_mode = NetworkManager.match_mode
	_prev_unlimited_jet = NetworkManager.unlimited_jetpack
	NetworkManager.match_mode = 2 if demo_is_agent else 0
	NetworkManager.unlimited_jetpack = true

	_build_arena()
	_cam = Camera2D.new()
	_cam.position = Vector2(arena_width * 0.5, arena_height * 0.52)
	var z: float = ZOOM_STEPS[clampi(zoom_level - 1, 0, ZOOM_STEPS.size() - 1)]
	_cam.zoom = Vector2(z, z)
	_cam.enabled = true
	add_child(_cam)
	_spawn_demo_bots()


func _exit_tree() -> void:
	NetworkManager.match_mode = _prev_match_mode
	NetworkManager.unlimited_jetpack = _prev_unlimited_jet


func set_zoom_level(lvl: int) -> void:
	zoom_level = clampi(lvl, 1, 5)


func _build_arena() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)

	var bounds_specs := [
		[Vector2(arena_width * 0.5, arena_height - 16.0), Vector2(arena_width, 32.0)],
		[Vector2(arena_width * 0.5, 12.0), Vector2(arena_width, 24.0)],
		[Vector2(14.0, arena_height * 0.5), Vector2(28.0, arena_height)],
		[Vector2(arena_width - 14.0, arena_height * 0.5), Vector2(28.0, arena_height)]
	]
	for sp in bounds_specs:
		var col := CollisionShape2D.new()
		var sh := RectangleShape2D.new()
		sh.size = sp[1]
		col.shape = sh
		col.position = sp[0]
		body.add_child(col)

	_platforms = [
		Rect2(110.0, 455.0, 230.0, 20.0),
		Rect2(780.0, 455.0, 230.0, 20.0),
		Rect2(435.0, 355.0, 250.0, 20.0),
		Rect2(165.0, 235.0, 210.0, 20.0),
		Rect2(745.0, 235.0, 210.0, 20.0)
	]
	for pr in _platforms:
		var pcol := CollisionShape2D.new()
		var psh := RectangleShape2D.new()
		psh.size = pr.size
		pcol.shape = psh
		pcol.position = pr.position + pr.size * 0.5
		pcol.one_way_collision = true
		body.add_child(pcol)

	_spawn_points = [
		Vector2(210.0, 410.0),
		Vector2(900.0, 410.0),
		Vector2(560.0, 305.0),
		Vector2(270.0, 185.0),
		Vector2(850.0, 185.0),
		Vector2(560.0, 560.0)
	]
	queue_redraw()


func _spawn_demo_bots() -> void:
	var demo_names: Array[String] = ["NovaFox", "CyberWolf", "BlazeKing", "ShadowViper", "IronHawk"]
	var demo_guns: Array[int] = [0, 1, 4, 7, 13]
	var agent_pool: Array[int] = []
	for i in range(AgentData.AGENTS.size()):
		agent_pool.append(i)
	agent_pool.shuffle()

	for i in range(5):
		var bot := PLAYER_SCENE.instantiate()
		bot.is_bot = true
		bot.is_demo_bot = true
		var arch_id: int = agent_pool[i % agent_pool.size()]
		var av: Dictionary = ProfileManager.build_archetype_avatar_dict(arch_id) if demo_is_agent else {
			"archetype": i % ProfileManager.ARCHETYPES.size(),
			"primary_weapon_id": demo_guns[i % demo_guns.size()],
			"secondary_weapon_id": 2
		}
		var sp_list: Array[Vector2] = _spawn_points.duplicate()
		var start_p: Vector2 = _spawn_points[i % _spawn_points.size()]
		sp_list.push_front(start_p)
		bot.name = "DemoBot_%d" % i
		bot.setup_player(-700 - i, demo_names[i], i, true, sp_list, -1, av)
		if demo_is_agent:
			bot.archetype_id = arch_id
		bot.spawn_invuln_timer = 0.0
		bot.global_position = start_p
		add_child(bot)
		if not demo_is_agent and bot.has_method("set_weapon"):
			bot.set_weapon(demo_guns[i % demo_guns.size()])
		_bots.append(bot)


func _process(delta: float) -> void:
	_fx_time += delta
	# Keep demo bots active & fast-charging abilities in Agent Clash preview
	if demo_is_agent:
		for b in _bots:
			if is_instance_valid(b) and not bool(b.get("is_dead")):
				var cds: Variant = b.get("ability_cooldowns")
				if cds is Array:
					for ci in range(mini(3, (cds as Array).size())):
						if float(cds[ci]) > 0.0:
							cds[ci] = maxf(0.0, float(cds[ci]) - delta * 0.45)

	# Smooth camera zoom (1x..5x) + dynamic focus on live action when zoomed in
	if is_instance_valid(_cam):
		var target_z: float = ZOOM_STEPS[clampi(zoom_level - 1, 0, ZOOM_STEPS.size() - 1)]
		var cur_z: float = lerpf(_cam.zoom.x, target_z, clampf(delta * 7.0, 0.0, 1.0))
		_cam.zoom = Vector2(cur_z, cur_z)

		var target_pos := Vector2(arena_width * 0.5, arena_height * 0.52)
		if zoom_level >= 2:
			_cam_switch_timer -= delta
			var focus_ok: bool = is_instance_valid(_cam_focus_bot) and (not _cam_focus_bot.has_method("is_alive") or _cam_focus_bot.is_alive())
			if not focus_ok or _cam_switch_timer <= 0.0:
				var alive_bots: Array[Node2D] = []
				for b in _bots:
					if is_instance_valid(b) and b is Node2D and (not b.has_method("is_alive") or b.is_alive()):
						alive_bots.append(b as Node2D)
				if not alive_bots.is_empty():
					_cam_focus_bot = alive_bots[randi() % alive_bots.size()]
					_cam_switch_timer = 3.2
			if is_instance_valid(_cam_focus_bot):
				var blend: float = clampf(float(zoom_level - 1) / 3.0, 0.35, 1.0)
				target_pos = target_pos.lerp(_cam_focus_bot.global_position, blend)
		# Clamp camera inside arena bounds
		var vp_sz: Vector2 = get_viewport_rect().size
		var half_w: float = (vp_sz.x * 0.5) / maxf(0.2, cur_z)
		var half_h: float = (vp_sz.y * 0.5) / maxf(0.2, cur_z)
		if half_w < arena_width * 0.5:
			target_pos.x = clampf(target_pos.x, half_w, arena_width - half_w)
		else:
			target_pos.x = arena_width * 0.5
		if half_h < arena_height * 0.5:
			target_pos.y = clampf(target_pos.y, half_h, arena_height - half_h)
		else:
			target_pos.y = arena_height * 0.5
		_cam.position = _cam.position.lerp(target_pos, clampf(delta * 5.5, 0.0, 1.0))


func _draw() -> void:
	# Rich tactical backdrop
	var bg_top := Color(0.05, 0.09, 0.16) if not demo_is_agent else Color(0.06, 0.12, 0.10)
	var bg_bot := Color(0.02, 0.04, 0.08)
	draw_rect(Rect2(0.0, 0.0, arena_width, arena_height), bg_top)
	draw_rect(Rect2(0.0, arena_height * 0.55, arena_width, arena_height * 0.45), bg_bot)

	var grid_col := Color(0.25, 0.62, 0.95, 0.07) if not demo_is_agent else Color(0.25, 0.95, 0.55, 0.07)
	for gx in range(0, int(arena_width) + 1, 64):
		draw_line(Vector2(gx, 0.0), Vector2(gx, arena_height), grid_col, 1.0)
	for gy in range(0, int(arena_height) + 1, 64):
		draw_line(Vector2(0.0, gy), Vector2(arena_width, gy), grid_col, 1.0)

	var accent := Color(1.0, 0.78, 0.24) if not demo_is_agent else Color(0.30, 0.94, 0.52)
	# Floor & walls
	draw_rect(Rect2(0.0, arena_height - 32.0, arena_width, 32.0), Color(0.11, 0.15, 0.22))
	draw_line(Vector2(0.0, arena_height - 32.0), Vector2(arena_width, arena_height - 32.0), accent, 3.0)
	draw_rect(Rect2(0.0, 0.0, 28.0, arena_height), Color(0.09, 0.12, 0.18))
	draw_rect(Rect2(arena_width - 28.0, 0.0, 28.0, arena_height), Color(0.09, 0.12, 0.18))

	# Platforms
	for pr in _platforms:
		draw_rect(pr, Color(0.14, 0.20, 0.30, 0.95))
		draw_rect(Rect2(pr.position, Vector2(pr.size.x, 4.0)), accent)
		draw_rect(pr, Color(0.45, 0.60, 0.80, 0.45), false, 1.5)
