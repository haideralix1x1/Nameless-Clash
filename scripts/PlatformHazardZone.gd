extends Node2D

var zone_kind: String = "" # "ice_platform", "lava_platform", "frost_gas", "poison_gas", "earth_quake_zone", "inferno_ring"
var shooter_id: int = 0
var shooter_team: int = -1
var shooter_name: String = ""
var weapon_name: String = "Hazard"
var can_deal: bool = false
var time_left: float = 5.0
var radius: float = 120.0
var dps: int = 20
var follow_target: Node2D = null
var _tick_accum: float = 0.0
var _left_span: float = 120.0
var _right_span: float = 120.0
var _eq_cracks: Array[PackedVector2Array] = []
var _eq_branches: Array[PackedVector2Array] = []
var _eq_pebbles: Array[Dictionary] = []


func _ready() -> void:
	z_index = 8
	if has_meta("is_lava"):
		zone_kind = "lava_platform" if bool(get_meta("is_lava")) else "ice_platform"
		shooter_id = int(get_meta("shooter_id"))
		shooter_team = int(get_meta("shooter_team"))
		shooter_name = str(get_meta("shooter_name"))
		weapon_name = str(get_meta("weapon_name"))
		can_deal = bool(get_meta("can_deal"))
		time_left = float(get_meta("time_left"))
		radius = 135.0
		dps = 34 if zone_kind == "lava_platform" else 0
	if zone_kind in ["ice_platform", "lava_platform"]:
		_snap_to_platform_bounds()
	if zone_kind == "earth_quake_zone":
		_build_earthquake_cracks()
	queue_redraw()


func _build_earthquake_cracks() -> void:
	_eq_cracks.clear()
	_eq_branches.clear()
	_eq_pebbles.clear()
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var ray_count: int = 9
	var base_rot: float = rng.randf_range(0.0, TAU)
	for i in range(ray_count):
		var ang: float = base_rot + (float(i) / float(ray_count)) * TAU + rng.randf_range(-0.22, 0.22)
		var dir: Vector2 = Vector2.from_angle(ang)
		var perp: Vector2 = Vector2(-dir.y, dir.x)
		var pts := PackedVector2Array()
		var start_r: float = rng.randf_range(4.0, 14.0)
		var end_r: float = radius * rng.randf_range(0.84, 0.96)
		var segs: int = 5
		pts.append(dir * start_r)
		for s in range(1, segs + 1):
			var frac: float = float(s) / float(segs)
			var dist: float = lerpf(start_r, end_r, frac)
			var jag: float = rng.randf_range(-16.0, 16.0) * (1.0 - absf(frac - 0.5) * 0.6)
			if s == segs:
				jag *= 0.35
			var pt: Vector2 = dir * dist + perp * jag
			pts.append(pt)
			# Forked secondary crack branches on mid-segments
			if s == 2 or (s == 3 and rng.randf() < 0.65):
				var side_sign: float = -1.0 if rng.randf() < 0.5 else 1.0
				var b_ang: float = ang + side_sign * rng.randf_range(0.45, 0.95)
				var b_dir: Vector2 = Vector2.from_angle(b_ang)
				var b_perp: Vector2 = Vector2(-b_dir.y, b_dir.x)
				var b_len: float = radius * rng.randf_range(0.22, 0.38)
				var mid_pt: Vector2 = pt + b_dir * (b_len * 0.52) + b_perp * rng.randf_range(-8.0, 8.0)
				var tip_pt: Vector2 = pt + b_dir * b_len + b_perp * rng.randf_range(-6.0, 6.0)
				if tip_pt.length() > radius * 0.95:
					tip_pt = tip_pt.normalized() * (radius * 0.95)
				var b_pts := PackedVector2Array([pt, mid_pt, tip_pt])
				_eq_branches.append(b_pts)
		_eq_cracks.append(pts)
	# Cross-cracks connecting neighboring radial faults
	for i in range(0, ray_count, 2):
		var a_pts: PackedVector2Array = _eq_cracks[i]
		var b_pts: PackedVector2Array = _eq_cracks[(i + 1) % ray_count]
		if a_pts.size() >= 4 and b_pts.size() >= 4:
			var p1: Vector2 = a_pts[2]
			var p2: Vector2 = b_pts[2]
			var mid: Vector2 = (p1 + p2) * 0.5 + ((p2 - p1).orthogonal().normalized() * rng.randf_range(-10.0, 10.0))
			_eq_branches.append(PackedVector2Array([p1, mid, p2]))
	# Scattered rock chunks inside the quake circle
	for _k in range(14):
		var pa: float = rng.randf_range(0.0, TAU)
		var pr: float = radius * rng.randf_range(0.18, 0.86)
		_eq_pebbles.append({
			"pos": Vector2.from_angle(pa) * pr,
			"sz": rng.randf_range(2.8, 6.2),
			"phase": rng.randf_range(0.0, TAU)
		})


func _snap_to_platform_bounds() -> void:
	var space := get_world_2d().direct_space_state
	if space == null:
		return
	var center_ray := PhysicsRayQueryParameters2D.create(global_position + Vector2(0.0, -24.0), global_position + Vector2(0.0, 36.0), 1)
	var center_hit := space.intersect_ray(center_ray)
	if not center_hit.is_empty():
		global_position.y = (center_hit["position"] as Vector2).y
	_left_span = 0.0
	_right_span = 0.0
	for step in range(1, 10):
		var dx: float = float(step) * 16.0
		if dx > radius:
			break
		var lr := PhysicsRayQueryParameters2D.create(global_position + Vector2(-dx, -14.0), global_position + Vector2(-dx, 18.0), 1)
		if space.intersect_ray(lr).is_empty():
			break
		_left_span = dx
	for step in range(1, 10):
		var dx: float = float(step) * 16.0
		if dx > radius:
			break
		var rr := PhysicsRayQueryParameters2D.create(global_position + Vector2(dx, -14.0), global_position + Vector2(dx, 18.0), 1)
		if space.intersect_ray(rr).is_empty():
			break
		_right_span = dx
	_left_span = maxf(24.0, _left_span)
	_right_span = maxf(24.0, _right_span)


func _process(delta: float) -> void:
	if follow_target != null:
		if not is_instance_valid(follow_target) or (follow_target.has_method("is_alive") and not follow_target.is_alive()):
			queue_free()
			return
		global_position = follow_target.global_position
	time_left -= delta
	if time_left <= 0.0:
		queue_free()
		return
	_tick_accum += delta
	queue_redraw()
	var interval: float = 0.08 if zone_kind == "ice_platform" else 0.25
	if _tick_accum < interval:
		return
	_tick_accum = 0.0
	if not can_deal:
		return
	for p in get_tree().get_nodes_in_group("players"):
		if not is_instance_valid(p):
			continue
		if p.has_method("is_alive") and not p.is_alive():
			continue
		if int(p.get("peer_id")) == shooter_id:
			continue
		if NetworkManager.is_team_mode() and int(p.get("team_id")) == shooter_team:
			continue
		var px: float = (p as Node2D).global_position.x
		var py: float = (p as Node2D).global_position.y
		var dist: float = (p as Node2D).global_position.distance_to(global_position)
		if zone_kind == "ice_platform":
			if px >= global_position.x - _left_span - 12.0 and px <= global_position.x + _right_span + 12.0 and absf(py - global_position.y) <= 58.0:
				if p.has_method("apply_status"):
					p.apply_status("slippery", 0.35)
		elif zone_kind == "lava_platform":
			if px >= global_position.x - _left_span - 12.0 and px <= global_position.x + _right_span + 12.0 and absf(py - global_position.y) <= 58.0:
				if p.has_method("apply_hit"):
					var max_hp: float = float(p.get("max_health")) if "max_health" in p else 100.0
					var lava_tick: int = maxi(1, int(ceil(max_hp / 12.0)))
					p.apply_hit(lava_tick, shooter_id, weapon_name, shooter_name, Vector2.ZERO)
		elif dist <= radius:
			if zone_kind == "earth_quake_zone" and p.has_method("apply_status"):
				p.apply_status("earth_shake", 0.45)
			elif zone_kind == "jelly_slowmo" and p.has_method("apply_status"):
				p.apply_status("slow_mo", 1.5)
			if dps > 0 and p.has_method("apply_hit"):
				p.apply_hit(maxi(1, int(round(float(dps) * 0.25))), shooter_id, weapon_name, shooter_name, Vector2.ZERO)


func _draw() -> void:
	var alpha: float = clampf(time_left, 0.25, 1.0)
	match zone_kind:
		"ice_platform":
			var w: float = _left_span + _right_span
			draw_rect(Rect2(-_left_span, -10.0, w, 18.0), Color(0.32, 0.82, 1.0, 0.58 * alpha))
			draw_rect(Rect2(-_left_span, -10.0, w, 18.0), Color(0.85, 0.98, 1.0, 0.92 * alpha), false, 2.5)
			var x_cur: float = -_left_span + 10.0
			while x_cur < _right_span - 14.0:
				draw_line(Vector2(x_cur, -7.0), Vector2(x_cur + 10.0, 5.0), Color(1.0, 1.0, 1.0, 0.65 * alpha), 2.5)
				x_cur += 26.0
		"lava_platform":
			var lw: float = _left_span + _right_span
			draw_rect(Rect2(-_left_span, -6.0, lw, 14.0), Color(1.0, 0.36, 0.08, 0.80 * alpha))
			draw_rect(Rect2(-_left_span, -6.0, lw, 14.0), Color(1.0, 0.82, 0.20, 0.92 * alpha), false, 2.0)
		"frost_gas":
			draw_circle(Vector2.ZERO, radius, Color(0.84, 0.96, 1.0, 0.30 * alpha))
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 28, Color(0.75, 0.95, 1.0, 0.75 * alpha), 3.0)
		"poison_gas":
			draw_circle(Vector2.ZERO, radius, Color(0.32, 0.92, 0.35, 0.32 * alpha))
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 28, Color(0.45, 1.0, 0.38, 0.78 * alpha), 3.0)
		"earth_quake_zone":
			var eq_off := Vector2(randf_range(-5.5, 5.5), randf_range(-5.5, 5.5))
			var eq_rad: float = radius + randf_range(-3.0, 3.0)
			draw_circle(eq_off, eq_rad, Color(0.58, 0.36, 0.16, 0.30 * alpha))
			# Inner epicenter pit glow
			draw_circle(eq_off, eq_rad * 0.22, Color(0.22, 0.12, 0.05, 0.45 * alpha))
			draw_set_transform(eq_off, 0.0, Vector2.ONE)
			var glow_col := Color(1.0, 0.62, 0.18, 0.65 * alpha)
			var crack_col := Color(0.14, 0.07, 0.03, 0.92 * alpha)
			var branch_col := Color(0.18, 0.09, 0.04, 0.82 * alpha)
			for b_pts in _eq_branches:
				draw_polyline(b_pts, glow_col, 3.2, true)
				draw_polyline(b_pts, branch_col, 1.6, true)
			for c_pts in _eq_cracks:
				draw_polyline(c_pts, glow_col, 5.2, true)
				draw_polyline(c_pts, crack_col, 2.7, true)
			# Center impact crater
			draw_circle(Vector2.ZERO, 9.0, Color(0.14, 0.07, 0.03, 0.88 * alpha))
			draw_arc(Vector2.ZERO, 10.5, 0.0, TAU, 16, glow_col, 2.0)
			# Vibrating rock debris
			var t_sec: float = float(Time.get_ticks_msec()) * 0.015
			for pb in _eq_pebbles:
				var ppos: Vector2 = pb["pos"]
				var psz: float = float(pb["sz"])
				var ph: float = float(pb["phase"])
				var jitter := Vector2(sin(t_sec * 1.9 + ph) * 2.5, cos(t_sec * 2.3 + ph) * 2.5)
				draw_rect(Rect2(ppos + jitter - Vector2(psz * 0.5, psz * 0.5), Vector2(psz, psz * 0.8)), Color(0.32, 0.20, 0.10, 0.85 * alpha))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			draw_arc(eq_off, eq_rad, 0.0, TAU, 36, Color(0.95, 0.65, 0.28, 0.88 * alpha), 4.0)
			draw_arc(eq_off, eq_rad * 0.96, 0.0, TAU, 36, Color(0.24, 0.13, 0.05, 0.60 * alpha), 2.0)
		"inferno_ring":
			draw_circle(Vector2.ZERO, radius, Color(1.0, 0.32, 0.08, 0.35 * alpha))
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color(1.0, 0.75, 0.18, 0.92 * alpha), 5.0)
