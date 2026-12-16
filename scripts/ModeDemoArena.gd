extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/Player.tscn")

var arena_width: float = 2160.0
var arena_height: float = 1240.0
var demo_is_agent: bool = false
var demo_is_chase: bool = false
var zoom_level: int = 5

const ZOOM_STEPS: Array[float] = [1.05, 0.84, 0.68, 0.56, 0.46]

var _cam: Camera2D = null
var _bots: Array[Node] = []
var _platforms: Array[Rect2] = []
var _spawn_points: Array[Vector2] = []
var _prev_match_mode: int = 0
var _prev_unlimited_jet: bool = false
var _prev_time_left: float = 0.0
var _cam_focus_bot: Node2D = null
var _cam_switch_timer: float = 0.0
var _fx_time: float = 0.0
var _next_bot_uid: int = 0
var _dead_swap_timers: Dictionary = {}
const DEMO_NAMES: Array[String] = ["NovaFox", "CyberWolf", "BlazeKing", "ShadowViper", "IronHawk"]
const DEMO_GUNS: Array[int] = [0, 1, 4, 7, 13]


func _ready() -> void:
	_prev_match_mode = NetworkManager.match_mode
	_prev_unlimited_jet = NetworkManager.unlimited_jetpack
	_prev_time_left = NetworkManager.match_time_left
	NetworkManager.match_mode = 4 if demo_is_chase else (2 if demo_is_agent else 0)
	NetworkManager.unlimited_jetpack = true
	NetworkManager.match_time_left = float(maxi(5, NetworkManager.match_duration_minutes) * 60)

	_build_arena()
	_cam = Camera2D.new()
	_cam.position = Vector2(arena_width * 0.5, arena_height * 0.5)
	var z: float = ZOOM_STEPS[clampi(zoom_level - 1, 0, ZOOM_STEPS.size() - 1)]
	_cam.zoom = Vector2(z, z)
	_cam.enabled = true
	add_child(_cam)
	_spawn_demo_bots()


func _exit_tree() -> void:
	NetworkManager.match_mode = _prev_match_mode
	NetworkManager.unlimited_jetpack = _prev_unlimited_jet
	NetworkManager.match_time_left = _prev_time_left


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
		# Lower tier
		Rect2(140.0, 950.0, 340.0, 22.0),
		Rect2(890.0, 920.0, 380.0, 22.0),
		Rect2(1680.0, 950.0, 340.0, 22.0),
		# Mid tier
		Rect2(440.0, 660.0, 360.0, 22.0),
		Rect2(1360.0, 660.0, 360.0, 22.0),
		# Upper tier
		Rect2(160.0, 390.0, 320.0, 22.0),
		Rect2(890.0, 350.0, 380.0, 22.0),
		Rect2(1680.0, 390.0, 320.0, 22.0)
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
		Vector2(310.0, 900.0),
		Vector2(1850.0, 900.0),
		Vector2(1080.0, 870.0),
		Vector2(620.0, 610.0),
		Vector2(1540.0, 610.0),
		Vector2(320.0, 340.0),
		Vector2(1840.0, 340.0),
		Vector2(1080.0, 300.0),
		Vector2(1080.0, 1140.0)
	]
	queue_redraw()


func _pick_random_agent_id(exclude_ids: Array[int]) -> int:
	var pool: Array[int] = []
	for i in range(AgentData.AGENTS.size()):
		if i not in exclude_ids:
			pool.append(i)
	if pool.is_empty():
		return randi() % maxi(1, AgentData.AGENTS.size())
	return pool[randi() % pool.size()]


func _pick_safe_spawn_point(slot_idx: int) -> Vector2:
	if _spawn_points.is_empty():
		return Vector2(arena_width * 0.5, arena_height * 0.5)
	var alive_pos: Array[Vector2] = []
	for b in _bots:
		if is_instance_valid(b) and b is Node2D and not bool(b.get("is_dead")):
			alive_pos.append((b as Node2D).global_position)
	if alive_pos.is_empty():
		return _spawn_points[slot_idx % _spawn_points.size()]
	var best_sp: Vector2 = _spawn_points[0]
	var best_d: float = -1.0
	for sp in _spawn_points:
		var min_d: float = 1e9
		for ap in alive_pos:
			min_d = minf(min_d, sp.distance_to(ap))
		if min_d > best_d:
			best_d = min_d
			best_sp = sp
	return best_sp


func _create_demo_bot(slot_idx: int, arch_id: int, start_p: Vector2, initial_ability_cd: float) -> Node:
	_next_bot_uid += 1
	var bot := PLAYER_SCENE.instantiate()
	bot.is_bot = true
	bot.is_demo_bot = true
	var av: Dictionary = ProfileManager.build_archetype_avatar_dict(arch_id) if demo_is_agent else {
		"archetype": slot_idx % ProfileManager.ARCHETYPES.size(),
		"primary_weapon_id": DEMO_GUNS[slot_idx % DEMO_GUNS.size()],
		"secondary_weapon_id": 2
	}
	var sp_list: Array[Vector2] = _spawn_points.duplicate()
	sp_list.push_front(start_p)
	var disp_name: String = DEMO_NAMES[slot_idx % DEMO_NAMES.size()]
	if demo_is_agent:
		disp_name = String(AgentData.get_agent(arch_id).get("name", disp_name))
	bot.name = "DemoBot_%d_%d" % [slot_idx, _next_bot_uid]
	bot.setup_player(-700 - _next_bot_uid, disp_name, slot_idx, true, sp_list, -1, av)
	if demo_is_agent:
		bot.archetype_id = arch_id
		bot.demo_ability_cd = initial_ability_cd
	bot.spawn_invuln_timer = 0.0
	bot.global_position = start_p
	add_child(bot)
	if demo_is_chase:
		if bot.has_method("set_chase_role"):
			bot.call("set_chase_role", slot_idx == 0, false)
	elif not demo_is_agent and bot.has_method("set_weapon"):
		bot.set_weapon(DEMO_GUNS[slot_idx % DEMO_GUNS.size()])
	return bot


func _spawn_demo_bots() -> void:
	var used_agents: Array[int] = []
	for i in range(5):
		var arch_id: int = _pick_random_agent_id(used_agents)
		used_agents.append(arch_id)
		var start_p: Vector2 = _spawn_points[i % _spawn_points.size()]
		var bot := _create_demo_bot(i, arch_id, start_p, 0.8 + float(i) * 0.95)
		_bots.append(bot)


func _process(delta: float) -> void:
	_fx_time += delta
	# Chase live preview: live Tag-Swap catching between the 5 demo bots
	if demo_is_chase:
		var chaser: Node2D = null
		var runners: Array[Node2D] = []
		for b in _bots:
			if is_instance_valid(b) and b is Node2D and not bool(b.get("is_dead")):
				if float(b.get("stun_timer")) > 0.0:
					b.set("stun_timer", 0.0)
				if bool(b.get("is_chase_chaser")):
					chaser = b as Node2D
				else:
					runners.append(b as Node2D)
		if chaser != null and float(chaser.get("chase_catch_grace")) <= 0.0:
			for r in runners:
				if chaser.global_position.distance_to(r.global_position) <= 52.0:
					if chaser.has_method("set_chase_role"):
						chaser.call("set_chase_role", false, false)
					if r.has_method("set_chase_role"):
						r.call("set_chase_role", true, false)
					r.set("chase_catch_grace", 1.1)
					# Teleport old chaser to farthest spawn point
					var best_sp: Vector2 = _spawn_points[0]
					var best_d: float = -1.0
					for sp in _spawn_points:
						var sd: float = sp.distance_to(r.global_position)
						if sd > best_d:
							best_d = sd
							best_sp = sp
					if chaser.has_method("_execute_touch_teleport_local"):
						chaser.call("_execute_touch_teleport_local", best_sp)
					else:
						chaser.global_position = best_sp
					break
	# Agent Clash preview: 5s ability cooldown recharge + swap to a random agent whenever one dies
	elif demo_is_agent:
		for i in range(_bots.size()):
			var b: Node = _bots[i]
			if not is_instance_valid(b):
				continue
			if bool(b.get("is_dead")):
				# Hold built-in self-respawn so we can replace with a brand new random agent
				b.set("respawn_timer", 99.0)
				var rem: float = float(_dead_swap_timers.get(i, 1.35)) - delta
				if rem <= 0.0:
					_dead_swap_timers.erase(i)
					var exclude_ids: Array[int] = [int(b.get("archetype_id"))]
					for j in range(_bots.size()):
						if j != i and is_instance_valid(_bots[j]):
							exclude_ids.append(int(_bots[j].get("archetype_id")))
					if _cam_focus_bot == b:
						_cam_focus_bot = null
					if b.has_method("_clear_owned_world_abilities"):
						b.call("_clear_owned_world_abilities")
					b.queue_free()
					var new_arch: int = _pick_random_agent_id(exclude_ids)
					var sp: Vector2 = _pick_safe_spawn_point(i)
					_bots[i] = _create_demo_bot(i, new_arch, sp, 1.5)
				else:
					_dead_swap_timers[i] = rem
			else:
				_dead_swap_timers.erase(i)
				var cds: Variant = b.get("ability_cooldowns")
				if cds is Array:
					for ci in range(mini(3, (cds as Array).size())):
						if float(cds[ci]) > 0.0:
							cds[ci] = maxf(0.0, float(cds[ci]) - delta * 0.2)

	# Smooth camera zoom (1x..5x) + dynamic focus on live action when zoomed in
	if is_instance_valid(_cam):
		var target_z: float = ZOOM_STEPS[clampi(zoom_level - 1, 0, ZOOM_STEPS.size() - 1)]
		var cur_z: float = lerpf(_cam.zoom.x, target_z, clampf(delta * 7.0, 0.0, 1.0))
		_cam.zoom = Vector2(cur_z, cur_z)

		var target_pos := Vector2(arena_width * 0.5, arena_height * 0.5)
		if zoom_level <= 4:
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
				var blend: float = clampf(float(5 - zoom_level) / 3.0, 0.30, 1.0)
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
	var bg_top := Color(0.14, 0.07, 0.05) if demo_is_chase else (Color(0.06, 0.12, 0.10) if demo_is_agent else Color(0.05, 0.09, 0.16))
	var bg_bot := Color(0.02, 0.04, 0.08)
	draw_rect(Rect2(0.0, 0.0, arena_width, arena_height), bg_top)
	draw_rect(Rect2(0.0, arena_height * 0.55, arena_width, arena_height * 0.45), bg_bot)

	var grid_col := Color(1.0, 0.48, 0.22, 0.07) if demo_is_chase else (Color(0.25, 0.95, 0.55, 0.07) if demo_is_agent else Color(0.25, 0.62, 0.95, 0.07))
	for gx in range(0, int(arena_width) + 1, 64):
		draw_line(Vector2(gx, 0.0), Vector2(gx, arena_height), grid_col, 1.0)
	for gy in range(0, int(arena_height) + 1, 64):
		draw_line(Vector2(0.0, gy), Vector2(arena_width, gy), grid_col, 1.0)

	var accent := Color(1.0, 0.44, 0.20) if demo_is_chase else (Color(0.30, 0.94, 0.52) if demo_is_agent else Color(1.0, 0.78, 0.24))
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
