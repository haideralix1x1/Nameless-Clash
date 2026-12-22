extends Area2D

var summon_kind: String = "bat"
var owner_peer_id: int = 0
var owner_team: int = -1
var owner_name: String = "Agent"
var weapon_name: String = "Summon"
var can_deal: bool = false
var time_left: float = 5.0
var damage: int = 25
var move_dir_x: float = 1.0
var flight_dir: Vector2 = Vector2.ZERO
var vel: Vector2 = Vector2.ZERO
var hp: int = 40
var linked_target: Node2D = null
var clone_arch_id: int = 3
var _modular_clone: ModularCharacter = null
var _attack_cd: float = 0.0
var _phase: float = 0.0
var _wall_gap: float = 165.0
var _wall_top: float = -76.0
var _wall_bottom: float = 76.0
var _wall_close_speed: float = 190.0
var _wall_bounds_snapped: bool = false
var _attack_anim_timer: float = 0.0
var _attack_dir: Vector2 = Vector2.RIGHT
var _barb_attacking: bool = false
var _barb_attack_elapsed: float = 0.0
var _barb_target: Node = null
var _barb_hit_done: bool = false
var _turret_aim_angle: float = 0.0
var _turret_recoil: float = 0.0
const TEX_BARBARIAN_ATTACK: Texture2D = preload("res://assets/sprites/summons/barbarian_attack_sheet.webp")
const TEX_TURRET_BODY: Texture2D = preload("res://assets/sprites/summons/turret_body.webp")
const TEX_TURRET_BARREL: Texture2D = preload("res://assets/sprites/summons/turret_barrel.webp")

const SUMMON_TEXTURES: Dictionary = {
	"winged_lion": preload("res://assets/sprites/summons/winged_lion_sheet.webp"),
	"flash_bird": preload("res://assets/sprites/summons/bird.webp"),
	"bat": preload("res://assets/sprites/summons/bat.webp"),
	"barbarian": preload("res://assets/sprites/summons/barbarian_sheet.webp"),
	"zombie_dog": preload("res://assets/sprites/summons/zombie_dog.webp"),
	"bomb_eagle": preload("res://assets/sprites/summons/eagle.webp"),
	"shadow_mummy": preload("res://assets/sprites/summons/mummy.webp"),
	"small_snake": preload("res://assets/sprites/summons/snake.webp"),
	"giant_snake": preload("res://assets/sprites/summons/snake.webp"),
	"bee": preload("res://assets/sprites/summons/bee.webp"),
	"dragon_strike": preload("res://assets/sprites/summons/dragon.webp")
}

const SUMMON_SCALES: Dictionary = {
	"winged_lion": 0.44,
	"flash_bird": 0.44,
	"bat": 0.44,
	"barbarian": 0.42,
	"zombie_dog": 0.52,
	"bomb_eagle": 0.58,
	"shadow_mummy": 0.54,
	"small_snake": 0.38,
	"giant_snake": 0.68,
	"bee": 0.36,
	"dragon_strike": 0.92
}

const INDESTRUCTIBLE_ULT_SUMMONS: Array[String] = [
	"winged_lion", "giant_snake", "dragon_strike", "tornado", "crush_walls", "mirror_clone"
]

var _col_shape: CollisionShape2D = null
var _hit_body: StaticBody2D = null
var _sprite: Sprite2D = null
var _base_scale: float = 0.5
var world_scale: float = 1.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	add_to_group("agent_summons")
	_col_shape = CollisionShape2D.new()
	var sh := CircleShape2D.new()
	sh.radius = 22.0 if summon_kind in ["winged_lion", "giant_snake", "ghost_clone", "mirror_clone", "turret"] else 15.0
	_col_shape.shape = sh
	add_child(_col_shape)
	if not (summon_kind in INDESTRUCTIBLE_ULT_SUMMONS):
		if summon_kind == "blood_bubble":
			hp = 1
		elif summon_kind == "turret":
			hp = 5
		else:
			hp = 3
		_hit_body = StaticBody2D.new()
		_hit_body.collision_layer = 2
		_hit_body.collision_mask = 0
		_hit_body.add_to_group("destructible_bombs")
		_hit_body.set_meta("prop_node", self)
		var hcs := CollisionShape2D.new()
		var hsh := CircleShape2D.new()
		hsh.radius = 24.0 if summon_kind in ["turret", "ghost_clone", "barbarian", "shadow_mummy", "bomb_eagle"] else 18.0
		hcs.shape = hsh
		_hit_body.add_child(hcs)
		add_child(_hit_body)
	if summon_kind == "turret":
		_turret_aim_angle = 0.0 if move_dir_x >= 0.0 else PI
	if summon_kind == "ghost_clone" or summon_kind == "mirror_clone":
		add_to_group("decoy_targets")
	if summon_kind == "ghost_clone" or summon_kind == "mirror_clone":
		var c_arch: int = int(linked_target.get("archetype_id")) if (summon_kind == "mirror_clone" and is_instance_valid(linked_target)) else clone_arch_id
		var part: int = ProfileManager.get_archetype_part_id(c_arch)
		var arch_d: Dictionary = ProfileManager.ARCHETYPES[clampi(c_arch, 0, ProfileManager.ARCHETYPES.size() - 1)]
		_modular_clone = ModularCharacter.new()
		_modular_clone.scale = Vector2(0.75, 0.75)
		add_child(_modular_clone)
		_modular_clone.apply_loadout({
			"archetype": c_arch,
			"skin_id": part, "head_id": part, "torso_id": part,
			"legs_id": part, "hands_id": part, "accessories_id": part,
			"shirt_color": arch_d.get("shirt", Color.WHITE),
			"pants_color": arch_d.get("pants", Color.WHITE),
			"skin_color": arch_d.get("skin", Color.WHITE),
			"helmet_color": arch_d.get("helmet", Color.WHITE),
			"gear_color": arch_d.get("gear", Color.WHITE)
		})
		_modular_clone.play_state("run", move_dir_x < 0.0)
	body_entered.connect(_on_body_entered)
	if SUMMON_TEXTURES.has(summon_kind):
		_base_scale = float(SUMMON_SCALES.get(summon_kind, 0.5))
		_sprite = Sprite2D.new()
		_sprite.texture = SUMMON_TEXTURES[summon_kind]
		if summon_kind == "barbarian":
			_sprite.hframes = 10
		elif summon_kind == "winged_lion":
			_sprite.hframes = 16
		_sprite.scale = Vector2(_base_scale, _base_scale)
		_sprite.flip_h = move_dir_x < 0.0
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(_sprite)
	queue_redraw()


func is_alive() -> bool:
	return time_left > 0.0


func apply_fan_wind(dir_n: Vector2, push_force: float, delta: float) -> void:
	vel += dir_n * push_force * world_scale * delta
	if dir_n.y < -0.5:
		vel.y = clampf(vel.y, -780.0 * world_scale, 420.0 * world_scale)
	else:
		vel.x = clampf(vel.x, -820.0 * world_scale, 820.0 * world_scale)
	var step: Vector2 = dir_n * 420.0 * world_scale * delta
	var space := get_world_2d().direct_space_state
	if space != null:
		var hit := space.intersect_ray(NetworkManager.make_ray_query(global_position, global_position + step + dir_n * (18.0 * world_scale), 1))
		if hit.is_empty():
			global_position += step
	else:
		global_position += step


func on_shot_hit(_dmg: int, attacker_id: int, is_base_attack: bool = false) -> void:
	if summon_kind in INDESTRUCTIBLE_ULT_SUMMONS:
		return
	if attacker_id == owner_peer_id:
		return
	var hit_pts: int = 1
	if summon_kind == "turret" or summon_kind == "blood_bubble":
		hit_pts = 1
	else:
		hit_pts = 3 if is_base_attack else 1
	hp -= hit_pts
	if hp > 0:
		modulate = Color(2.0, 2.0, 2.0, 1.0)
		var tw := create_tween()
		tw.tween_property(self, "modulate", Color.WHITE, 0.10)
		return
	if summon_kind == "ghost_clone":
		_blast_ghost_clone()
		queue_free()
		return
	if summon_kind == "bomb_eagle":
		_blast_bomb_eagle()
		queue_free()
		return
	if summon_kind == "flash_bird":
		_flash_nearby_on_destroy()
		queue_free()
		return
	queue_free()


func _flash_nearby_on_destroy() -> void:
	if not is_inside_tree():
		return
	var flash_r: float = 260.0 * world_scale
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p):
			continue
		if p.has_method("is_alive") and not p.is_alive():
			continue
		if (p as Node2D).global_position.distance_to(global_position) <= flash_r:
			if p.has_method("apply_status"):
				p.apply_status("flashbang", 2.5)
	var parent_node: Node = get_parent()
	if parent_node != null:
		var exp := preload("res://scenes/Explosion.tscn").instantiate()
		exp.global_position = global_position
		exp.explosion_radius = flash_r * 0.65
		exp.max_damage = 0
		exp.shooter_peer_id = owner_peer_id
		exp.shooter_team = owner_team
		exp.shooter_name = owner_name
		exp.weapon_name = weapon_name
		exp.ring_color = Color(1.0, 0.98, 0.82)
		exp.can_deal_damage = false
		exp.allow_self_damage = false
		parent_node.add_child(exp)


func _physics_process(delta: float) -> void:
	if summon_kind == "barbarian" and _barb_attacking:
		_barb_attack_elapsed += delta
		var atk_frame: int = int(_barb_attack_elapsed * 13.5)
		if atk_frame >= 5 and not _barb_hit_done:
			_barb_hit_done = true
			if can_deal and is_instance_valid(_barb_target) and _barb_target.has_method("apply_hit"):
				_barb_target.apply_hit(damage, owner_peer_id, weapon_name, owner_name, Vector2(move_dir_x * 220.0, -120.0))
		if atk_frame >= 12:
			queue_free()
			return
		if is_instance_valid(_sprite):
			_sprite.frame = atk_frame
		return
	if _attack_anim_timer > 0.0:
		_attack_anim_timer = maxf(0.0, _attack_anim_timer - delta)
		global_position += _attack_dir * 260.0 * world_scale * delta
		if is_instance_valid(_sprite):
			var p_t: float = _attack_anim_timer / 0.35
			_sprite.scale = Vector2(0.96, 0.88).lerp(Vector2(0.72, 0.72), 1.0 - p_t)
			_sprite.rotation = (0.28 if not _sprite.flip_h else -0.28) * p_t
		modulate.a = clampf(_attack_anim_timer / 0.25, 0.0, 1.0)
		queue_redraw()
		if _attack_anim_timer <= 0.0:
			queue_free()
		return

	time_left -= delta
	_phase += delta * 6.0
	if _attack_cd > 0.0:
		_attack_cd = maxf(0.0, _attack_cd - delta)
	if summon_kind in ["winged_lion", "dragon_strike"] and time_left < 0.5:
		modulate.a = clampf(time_left / 0.5, 0.0, 1.0)
	if time_left <= 0.0:
		if summon_kind == "bomb_eagle":
			_drop_eagle_bomb()
		queue_free()
		return

	match summon_kind:
		"dragon_strike":
			var detect_r: float = 185.0 * world_scale
			var d_space := get_world_2d().direct_space_state
			if not is_instance_valid(linked_target) or (linked_target.has_method("is_alive") and not linked_target.is_alive()):
				linked_target = null
				var cand: Node2D = _find_nearest_enemy(detect_r)
				if cand != null:
					var los_hit := d_space.intersect_ray(NetworkManager.make_ray_query(global_position, cand.global_position, 1))
					if los_hit.is_empty():
						linked_target = cand
			var d_dir: Vector2 = flight_dir.normalized() if flight_dir.length() > 0.01 else Vector2(move_dir_x, 0.0)
			var spd_d: float = 540.0 * world_scale
			if is_instance_valid(linked_target):
				d_dir = (linked_target.global_position - global_position).normalized()
				flight_dir = d_dir
				spd_d = 660.0 * world_scale
			global_position += d_dir * spd_d * delta
			if is_instance_valid(_sprite):
				_sprite.flip_h = d_dir.x < 0.0
				_sprite.position.y = sin(_phase * 2.2) * 8.0
				var d_flap: float = sin(_phase * 3.0)
				_sprite.scale = Vector2(_base_scale + d_flap * 0.06, _base_scale - d_flap * 0.07)
			queue_redraw()
			var blast_target: Node2D = linked_target if (is_instance_valid(linked_target) and global_position.distance_to(linked_target.global_position) <= 58.0 * world_scale) else _find_nearest_enemy(58.0 * world_scale)
			if blast_target != null:
				var blast_pos: Vector2 = blast_target.global_position
				if can_deal:
					for p in NetworkManager.get_players_cached():
						if is_instance_valid(p) and int(p.get("peer_id")) != owner_peer_id:
							if p.has_method("is_alive") and not p.is_alive():
								continue
							if NetworkManager.is_team_mode() and int(p.get("team_id")) == owner_team:
								continue
							if (p as Node2D).global_position.distance_to(blast_pos) <= 155.0 * world_scale and p.has_method("apply_hit"):
								var kb: Vector2 = ((p as Node2D).global_position - blast_pos).normalized() * 320.0
								p.apply_hit(damage, owner_peer_id, weapon_name, owner_name, kb)
				var exp_scene: PackedScene = load("res://scenes/Explosion.tscn") as PackedScene
				if exp_scene != null and get_parent() != null:
					var exp := exp_scene.instantiate()
					exp.global_position = blast_pos
					exp.explosion_radius = 155.0 * world_scale
					exp.max_damage = 0
					exp.can_deal_damage = false
					exp.play_blast_sfx = true
					get_parent().add_child(exp)
				queue_free()
				return
		"flash_bird", "winged_lion", "bat", "shadow_mummy", "giant_snake", "mini_prism":
			var spd: float = (340.0 if summon_kind == "winged_lion" else (320.0 if summon_kind == "giant_snake" else (300.0 if summon_kind == "flash_bird" else 260.0))) * world_scale
			var detect_r: float = (280.0 if summon_kind == "winged_lion" else (4000.0 if summon_kind == "bat" else 950.0)) * world_scale
			var target: Node2D = null
			if summon_kind == "bat" and is_instance_valid(linked_target) and (not linked_target.has_method("is_alive") or linked_target.is_alive()):
				target = linked_target
			else:
				target = _find_nearest_enemy(detect_r)
			if target != null:
				var dir: Vector2 = (target.global_position - global_position).normalized()
				if summon_kind == "giant_snake":
					var g_space := get_world_2d().direct_space_state
					var g_step: Vector2 = dir * spd * delta
					var g_hit := g_space.intersect_ray(NetworkManager.make_ray_query(global_position, global_position + g_step + dir * (18.0 * world_scale), 1))
					if g_hit.is_empty():
						global_position += g_step
					else:
						global_position = (g_hit["position"] as Vector2) - dir * (18.0 * world_scale)
				else:
					global_position += dir * spd * delta
				if is_instance_valid(_sprite):
					_sprite.flip_h = dir.x < 0.0
					if summon_kind == "winged_lion" and _sprite.hframes == 16:
						_sprite.frame = int(_phase * 1.32) % 16
						_sprite.position.y = sin(_phase * 1.8) * 5.0
						_sprite.scale = Vector2(_base_scale, _base_scale)
						_sprite.rotation = clampf(dir.y * 0.35, -0.30, 0.30) * (-1.0 if _sprite.flip_h else 1.0)
					elif summon_kind in ["flash_bird", "winged_lion", "bat"]:
						_sprite.position.y = sin(_phase * 1.8) * 6.5
						var flap: float = sin(_phase * 2.6)
						_sprite.scale = Vector2(_base_scale + flap * 0.04, _base_scale - flap * 0.05)
						_sprite.rotation = clampf(dir.y * 0.35, -0.30, 0.30) * (-1.0 if _sprite.flip_h else 1.0)
					else:
						_sprite.position.y = -absf(sin(_phase * 2.4)) * 5.0
						_sprite.rotation = sin(_phase * 2.4) * 0.08
				if summon_kind == "shadow_mummy" and global_position.distance_to(target.global_position) <= 34.0 * world_scale and _attack_cd <= 0.0:
					_attack_cd = 0.75
					if can_deal and target.has_method("apply_hit"):
						target.apply_hit(damage, owner_peer_id, weapon_name, owner_name, dir * 180.0)
			else:
				var fwd: Vector2 = flight_dir.normalized() if flight_dir.length_squared() > 0.01 else Vector2(move_dir_x, 0.0)
				if summon_kind == "giant_snake":
					var g_space2 := get_world_2d().direct_space_state
					var g_step2: Vector2 = fwd * spd * delta
					var g_hit2 := g_space2.intersect_ray(NetworkManager.make_ray_query(global_position, global_position + g_step2 + fwd * (18.0 * world_scale), 1))
					if g_hit2.is_empty():
						global_position += g_step2
					else:
						global_position = (g_hit2["position"] as Vector2) - fwd * (18.0 * world_scale)
				else:
					global_position += fwd * spd * delta
				if is_instance_valid(_sprite):
					_sprite.flip_h = fwd.x < 0.0
					if summon_kind == "winged_lion" and _sprite.hframes == 16:
						_sprite.frame = int(_phase * 1.32) % 16
						_sprite.position.y = sin(_phase * 1.8) * 5.0
						_sprite.scale = Vector2(_base_scale, _base_scale)
					else:
						_sprite.position.y = sin(_phase * 1.8) * 5.5
						var flap2: float = sin(_phase * 2.6)
						_sprite.scale = Vector2(_base_scale + flap2 * 0.04, _base_scale - flap2 * 0.05)
					_sprite.rotation = clampf(fwd.y * 0.35, -0.30, 0.30) * (-1.0 if _sprite.flip_h else 1.0)
		"bee":
			var b_target: Node2D = _find_nearest_enemy(420.0 * world_scale)
			if b_target != null:
				var b_dir: Vector2 = (b_target.global_position - global_position).normalized()
				global_position += b_dir * 250.0 * world_scale * delta
				if is_instance_valid(_sprite):
					_sprite.flip_h = b_dir.x < 0.0
			else:
				var vx: float = cos(_phase * 0.7) * 140.0 * world_scale
				global_position += Vector2(vx, sin(_phase * 1.1) * 90.0 * world_scale) * delta
				if is_instance_valid(_sprite):
					_sprite.flip_h = vx < 0.0
			if is_instance_valid(_sprite):
				_sprite.position.y = sin(_phase * 4.0) * 4.0
				var bf: float = sin(_phase * 5.5)
				_sprite.scale = Vector2(_base_scale + bf * 0.04, _base_scale - bf * 0.05)
		"blood_bubble":
			global_position += vel * delta + Vector2(0.0, sin(_phase * 1.5) * 18.0 * world_scale) * delta
		"barbarian", "zombie_dog", "small_snake":
			var g_spd: float = (240.0 if summon_kind == "zombie_dog" else 195.0) * world_scale
			var foot_off: float = (34.0 if summon_kind == "barbarian" else 16.0) * world_scale
			vel.x = move_dir_x * g_spd
			vel.y = minf(vel.y + 920.0 * world_scale * delta, 650.0 * world_scale)
			var space := get_world_2d().direct_space_state
			var ray := NetworkManager.make_ray_query(global_position, global_position + Vector2(0.0, foot_off + maxf(6.0 * world_scale, vel.y * delta)), 1)
			var hit := space.intersect_ray(ray)
			if not hit.is_empty() and vel.y >= 0.0:
				global_position.y = (hit["position"] as Vector2).y - foot_off
				vel.y = 0.0
			if summon_kind in ["barbarian", "small_snake"]:
				var h_ray := NetworkManager.make_ray_query(global_position, global_position + Vector2(move_dir_x * (20.0 * world_scale), 0.0), 1)
				var h_hit := space.intersect_ray(h_ray)
				if not h_hit.is_empty():
					global_position.x = (h_hit["position"] as Vector2).x - move_dir_x * (16.0 * world_scale)
					vel.x = 0.0
			global_position += vel * delta
			if is_instance_valid(_sprite):
				_sprite.flip_h = move_dir_x < 0.0
				if summon_kind == "barbarian" and _sprite.hframes == 10:
					_sprite.frame = int(_phase * 2.25) % 10
					_sprite.position.y = 0.0
					_sprite.rotation = 0.0
				else:
					_sprite.position.y = -absf(sin(_phase * 2.5)) * 5.5
					_sprite.rotation = sin(_phase * 2.5) * 0.09
		"bomb_eagle":
			var e_target: Node2D = _find_nearest_enemy(900.0 * world_scale)
			if e_target != null:
				var above := e_target.global_position + Vector2(0.0, -78.0 * world_scale)
				var to_above := above - global_position
				global_position += to_above.normalized() * 290.0 * world_scale * delta
				if is_instance_valid(_sprite):
					_sprite.flip_h = to_above.x < 0.0
				if absf(global_position.x - e_target.global_position.x) < 24.0 * world_scale:
					_drop_eagle_bomb()
					queue_free()
					return
			else:
				global_position.x += move_dir_x * 230.0 * world_scale * delta
				if is_instance_valid(_sprite):
					_sprite.flip_h = move_dir_x < 0.0
			if is_instance_valid(_sprite):
				_sprite.position.y = sin(_phase * 2.0) * 6.0
				var ef: float = sin(_phase * 2.8)
				_sprite.scale = Vector2(_base_scale + ef * 0.04, _base_scale - ef * 0.05)
		"turret":
			_turret_recoil = maxf(0.0, _turret_recoil - delta * 26.0)
			var t_target: Node2D = _find_nearest_enemy(520.0 * world_scale)
			var barrel_pivot: Vector2 = global_position + Vector2(0.0, -2.0 * world_scale)
			if t_target != null:
				var desired_ang: float = (t_target.global_position - barrel_pivot).angle()
				_turret_aim_angle = lerp_angle(_turret_aim_angle, desired_ang, clampf(delta * 12.0, 0.0, 1.0))
				if _attack_cd <= 0.0:
					_attack_cd = 1.0
					_turret_recoil = 6.5
					if can_deal:
						var aim_dir: Vector2 = Vector2.from_angle(_turret_aim_angle)
						var b := preload("res://scenes/Bullet.tscn").instantiate()
						b.global_position = barrel_pivot + aim_dir * (26.0 * world_scale)
						b.velocity = (t_target.global_position - b.global_position).normalized() * (980.0 * world_scale)
						b.damage = damage
						b.shooter_peer_id = owner_peer_id
						b.shooter_team = owner_team
						b.shooter_name = owner_name
						b.weapon_name = weapon_name
						b.bullet_color = Color(0.35, 0.92, 1.0)
						b.world_scale = world_scale
						b.can_deal_damage = true
						b.max_lifetime = 1.2
						get_parent().add_child(b)
		"ghost_clone":
			vel.x = move_dir_x * 165.0 * world_scale
			vel.y = minf(vel.y + 920.0 * world_scale * delta, 650.0 * world_scale)
			var g_space := get_world_2d().direct_space_state
			var g_ray := NetworkManager.make_ray_query(global_position, global_position + Vector2(0.0, 26.0 * world_scale), 1)
			var g_hit := g_space.intersect_ray(g_ray)
			if not g_hit.is_empty() and vel.y > 0.0:
				global_position.y = (g_hit["position"] as Vector2).y - 22.0 * world_scale
				vel.y = 0.0
			global_position += vel * delta
			if is_instance_valid(_modular_clone):
				if _attack_cd <= 0.0:
					_attack_cd = 0.65
					_modular_clone.play_state("firing", move_dir_x < 0.0)
				elif _attack_cd < 0.45:
					_modular_clone.play_state("run", move_dir_x < 0.0)
		"mirror_clone":
			if is_instance_valid(linked_target):
				global_position = global_position.lerp(linked_target.global_position + Vector2(48.0 * world_scale * move_dir_x, 0.0), clampf(delta * 4.0, 0.0, 1.0))
		"tornado":
			var t_tgt: Node2D = _find_nearest_enemy(780.0 * world_scale)
			if t_tgt != null:
				var to_t: Vector2 = t_tgt.global_position - global_position
				if to_t.length() > 8.0 * world_scale:
					global_position += to_t.normalized() * 255.0 * world_scale * delta
			else:
				global_position.x += move_dir_x * 235.0 * world_scale * delta
			_attack_cd -= delta
			if _attack_cd <= 0.0:
				_attack_cd = 0.10
				if can_deal:
					for p in NetworkManager.get_players_cached():
						if is_instance_valid(p) and int(p.get("peer_id")) != owner_peer_id:
							if p.has_method("is_alive") and not p.is_alive():
								continue
							if NetworkManager.is_team_mode() and int(p.get("team_id")) == owner_team:
								continue
							if (p as Node2D).global_position.distance_to(global_position) <= 68.0 * world_scale and p.has_method("apply_hit"):
								var pull_dir: Vector2 = (global_position - (p as Node2D).global_position).normalized()
								p.apply_hit(10, owner_peer_id, weapon_name, owner_name, pull_dir * 95.0 + Vector2(0.0, -70.0))
			queue_redraw()
		"crush_walls":
			if not _wall_bounds_snapped:
				_wall_bounds_snapped = true
				var max_half: float = 190.0 # 2.5x of original 76.0 half-height (380.0 total)
				var space_st := get_world_2d().direct_space_state
				if space_st != null:
					var r_up := NetworkManager.make_ray_query(global_position, global_position + Vector2(0.0, -max_half * world_scale), 1)
					var hit_up: Dictionary = space_st.intersect_ray(r_up)
					if not hit_up.is_empty():
						_wall_top = minf(-40.0, ((hit_up["position"] as Vector2).y - global_position.y) / maxf(world_scale, 0.1) - 8.0)
					else:
						_wall_top = -max_half
					var r_dn := NetworkManager.make_ray_query(global_position, global_position + Vector2(0.0, max_half * world_scale), 1)
					var hit_dn: Dictionary = space_st.intersect_ray(r_dn)
					if not hit_dn.is_empty():
						_wall_bottom = maxf(40.0, ((hit_dn["position"] as Vector2).y - global_position.y) / maxf(world_scale, 0.1) + 8.0)
					else:
						_wall_bottom = max_half
				else:
					_wall_top = -max_half
					_wall_bottom = max_half
			_wall_gap = maxf(0.0, _wall_gap - _wall_close_speed * delta)
			# Push trapped enemies inward so they cannot slip past the closing crystal walls
			var wall_in_x: float = _wall_gap * world_scale
			var wall_out_x: float = (_wall_gap + 38.0) * world_scale
			var top_w: float = (_wall_top - 10.0) * world_scale
			var bot_w: float = (_wall_bottom + 10.0) * world_scale
			for p in NetworkManager.get_players_cached():
				if not is_instance_valid(p) or int(p.get("peer_id")) == owner_peer_id:
					continue
				if p.has_method("is_alive") and not p.is_alive():
					continue
				if NetworkManager.is_team_mode() and int(p.get("team_id")) == owner_team:
					continue
				var pn := p as Node2D
				var dy: float = pn.global_position.y - global_position.y
				if dy < top_w or dy > bot_w:
					continue
				var dx: float = pn.global_position.x - global_position.x
				if absf(dx) >= maxf(0.0, wall_in_x - 14.0 * world_scale) and absf(dx) <= wall_out_x:
					var push_sign: float = -1.0 if dx >= 0.0 else 1.0
					pn.global_position.x = global_position.x - push_sign * maxf(0.0, wall_in_x - 16.0 * world_scale)
					if p is CharacterBody2D:
						(p as CharacterBody2D).velocity.x = push_sign * _wall_close_speed * 0.65
			if _wall_gap <= 8.0:
				if can_deal:
					for p in NetworkManager.get_players_cached():
						if is_instance_valid(p) and int(p.get("peer_id")) != owner_peer_id:
							if p.has_method("is_alive") and not p.is_alive():
								continue
							if NetworkManager.is_team_mode() and int(p.get("team_id")) == owner_team:
								continue
							var pn := p as Node2D
							var dx: float = absf(pn.global_position.x - global_position.x)
							var dy: float = pn.global_position.y - global_position.y
							if dx <= 78.0 * world_scale and dy >= top_w and dy <= bot_w:
								p.apply_hit(damage, owner_peer_id, weapon_name, owner_name, Vector2.ZERO)
				queue_free()
				return
	var on_screen: bool = NetworkManager.is_pos_in_camera_view(self, 340.0)
	if visible != on_screen:
		visible = on_screen
	if on_screen:
		queue_redraw()


func _drop_eagle_bomb() -> void:
	if not can_deal:
		return
	for p in NetworkManager.get_players_cached():
		if is_instance_valid(p) and int(p.get("peer_id")) != owner_peer_id:
			if p.has_method("is_alive") and not p.is_alive():
				continue
			if NetworkManager.is_team_mode() and int(p.get("team_id")) == owner_team:
				continue
			if (p as Node2D).global_position.distance_to(global_position) <= 135.0 * world_scale and p.has_method("apply_hit"):
				p.apply_hit(damage, owner_peer_id, weapon_name, owner_name, Vector2(0.0, -180.0))


func _blast_ghost_clone() -> void:
	var parent_node: Node = get_parent()
	if parent_node == null:
		return
	var exp := preload("res://scenes/Explosion.tscn").instantiate()
	exp.global_position = global_position
	exp.explosion_radius = 125.0 * world_scale
	exp.max_damage = damage if damage > 0 else 100
	exp.shooter_peer_id = owner_peer_id
	exp.shooter_team = owner_team
	exp.shooter_name = owner_name
	exp.weapon_name = "Ghost Clone Blast"
	exp.ring_color = Color(0.65, 0.94, 1.0)
	exp.can_deal_damage = can_deal
	exp.allow_self_damage = false
	parent_node.add_child(exp)


func _blast_bomb_eagle() -> void:
	var parent_node: Node = get_parent()
	if parent_node == null:
		return
	var exp := preload("res://scenes/Explosion.tscn").instantiate()
	exp.global_position = global_position
	exp.explosion_radius = 135.0 * world_scale
	exp.max_damage = damage
	exp.shooter_peer_id = owner_peer_id
	exp.shooter_team = owner_team
	exp.shooter_name = owner_name
	exp.weapon_name = weapon_name
	exp.ring_color = Color(0.95, 0.78, 0.35)
	exp.can_deal_damage = can_deal
	exp.allow_self_damage = false
	parent_node.add_child(exp)


func _on_body_entered(body: Node) -> void:
	if body == null or not body.is_in_group("players"):
		return
	if body.has_method("is_alive") and not body.is_alive():
		return
	if int(body.get("peer_id")) == owner_peer_id:
		return
	if NetworkManager.is_team_mode() and int(body.get("team_id")) == owner_team:
		return
	if summon_kind == "ghost_clone":
		if can_deal and body.has_method("apply_hit"):
			body.apply_hit(damage if damage > 0 else 100, owner_peer_id, "Ghost Clone", owner_name, Vector2.ZERO)
		_blast_ghost_clone()
		queue_free()
		return
	if summon_kind == "bomb_eagle":
		_blast_bomb_eagle()
		queue_free()
		return
	if summon_kind in ["shadow_mummy", "turret", "mirror_clone", "crush_walls", "dragon_strike", "tornado"]:
		return
	if summon_kind == "barbarian":
		if _barb_attacking:
			return
		_barb_attacking = true
		_barb_attack_elapsed = 0.0
		_barb_target = body
		_barb_hit_done = false
		set_deferred("monitoring", false)
		if is_instance_valid(_sprite):
			_sprite.texture = TEX_BARBARIAN_ATTACK
			_sprite.hframes = 12
			_sprite.frame = 0
			_sprite.scale = Vector2(_base_scale * 1.57, _base_scale * 1.57)
			_sprite.flip_h = (body as Node2D).global_position.x < global_position.x
		return
	if can_deal and body.has_method("apply_hit"):
		body.apply_hit(damage, owner_peer_id, weapon_name, owner_name, Vector2(move_dir_x * 220.0, -120.0))
		if summon_kind == "flash_bird" and body.has_method("apply_status"):
			body.apply_status("flashbang", 3.0)
	if summon_kind == "winged_lion":
		_attack_anim_timer = 0.35
		_attack_dir = ((body as Node2D).global_position - global_position).normalized()
		if _attack_dir.length_squared() < 0.01:
			_attack_dir = Vector2(move_dir_x, 0.0)
		set_deferred("monitoring", false)
		return
	queue_free()


func _find_nearest_enemy(max_range: float) -> Node2D:
	var best: Node2D = null
	var best_sq: float = max_range * max_range
	for p in NetworkManager.get_players_cached():
		if not is_instance_valid(p):
			continue
		if p.has_method("is_alive") and not p.is_alive():
			continue
		if float(p.get("invis_timer")) > 0.0:
			continue
		if int(p.get("peer_id")) == owner_peer_id:
			continue
		if NetworkManager.is_team_mode() and int(p.get("team_id")) == owner_team:
			continue
		var d_sq: float = global_position.distance_squared_to((p as Node2D).global_position)
		if d_sq < best_sq:
			best_sq = d_sq
			best = p as Node2D
	return best


func _draw() -> void:
	match summon_kind:
		"flash_bird", "bat", "barbarian", "zombie_dog", "bomb_eagle", "shadow_mummy", "small_snake", "giant_snake", "bee":
			pass
		"dragon_strike":
			var pulse_d: float = 0.72 + 0.28 * sin(_phase * 2.5)
			var lock_col: Color = Color(1.0, 0.36, 0.14) if is_instance_valid(linked_target) else Color(0.28, 1.0, 0.62)
			draw_circle(Vector2.ZERO, 185.0, Color(lock_col.r, lock_col.g, lock_col.b, 0.08 * pulse_d))
			draw_arc(Vector2.ZERO, 185.0, 0.0, TAU, 40, Color(lock_col.r, lock_col.g, lock_col.b, 0.55 * pulse_d), 2.5)
		"blood_bubble":
			draw_circle(Vector2.ZERO, 10.0, Color(0.88, 0.12, 0.22, 0.65))
			draw_arc(Vector2.ZERO, 10.0, 0.0, TAU, 18, Color(1.0, 0.35, 0.45, 0.92), 2.0)
			draw_circle(Vector2(-3.0, -3.0), 3.0, Color(1.0, 0.85, 0.88, 0.75))
		"winged_lion":
			if _attack_anim_timer > 0.0:
				var slash_a: float = clampf(_attack_anim_timer / 0.35, 0.0, 1.0)
				draw_arc(Vector2(_attack_dir.x * 26.0, 0.0), 34.0, -0.9, 0.9, 14, Color(1.0, 0.88, 0.25, slash_a), 4.5)
				draw_arc(Vector2(_attack_dir.x * 32.0, -6.0), 28.0, -0.7, 0.7, 12, Color(1.0, 1.0, 1.0, slash_a * 0.9), 3.0)
		"bat":
			draw_circle(Vector2.ZERO, 9.0, Color(0.55, 0.10, 0.25))
			draw_line(Vector2(-14, -4), Vector2(14, -4), Color(0.88, 0.18, 0.35), 3.0)
		"barbarian":
			draw_rect(Rect2(-12, -16, 24, 32), Color(0.92, 0.45, 0.18))
			draw_circle(Vector2(0, -18), 10.0, Color(0.95, 0.78, 0.62))
		"zombie_dog":
			draw_rect(Rect2(-16, -10, 32, 20), Color(0.42, 0.86, 0.30))
			draw_circle(Vector2(14 * move_dir_x, -6), 8.0, Color(0.55, 0.95, 0.35))
		"bomb_eagle":
			draw_circle(Vector2.ZERO, 13.0, Color(0.65, 0.48, 0.28))
			draw_circle(Vector2(0, 12), 7.0, Color(0.18, 0.18, 0.22))
		"shadow_mummy":
			draw_rect(Rect2(-13, -20, 26, 40), Color(0.85, 0.72, 0.42, 0.85))
			draw_circle(Vector2(0, -14), 5.0, Color(1.0, 0.82, 0.22))
		"turret":
			var bob_y: float = sin(_phase * 3.0) * 2.2
			var aim_right: bool = cos(_turret_aim_angle) >= 0.0
			# Armored turret dome body (flipped horizontally when aiming right so front armor faces target)
			var body_size := Vector2(46.0, 52.0)
			draw_set_transform(Vector2(0.0, -2.0 + bob_y), 0.0, Vector2(-1.0 if aim_right else 1.0, 1.0))
			draw_texture_rect(TEX_TURRET_BODY, Rect2(-body_size * 0.5, body_size), false)
			# Rotating cannon barrel with recoil kickback
			var barrel_size := Vector2(34.0, 14.0)
			var recoil_offset: float = 4.0 - _turret_recoil
			draw_set_transform(Vector2(0.0, -2.0 + bob_y), _turret_aim_angle, Vector2(1.0, 1.0 if aim_right else -1.0))
			draw_texture_rect(TEX_TURRET_BARREL, Rect2(recoil_offset, -barrel_size.y * 0.5, barrel_size.x, barrel_size.y), false)
			if _turret_recoil > 2.8:
				draw_circle(Vector2(recoil_offset + barrel_size.x + 2.0, 0.0), 6.0, Color(0.55, 0.96, 1.0, 0.85))
				draw_circle(Vector2(recoil_offset + barrel_size.x + 2.0, 0.0), 3.0, Color(1.0, 1.0, 1.0, 0.95))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"small_snake", "giant_snake":
			var r: float = 20.0 if summon_kind == "giant_snake" else 10.0
			draw_circle(Vector2.ZERO, r, Color(0.28, 0.95, 0.36))
			draw_circle(Vector2(-r * 0.9 * move_dir_x, 0), r * 0.7, Color(0.22, 0.82, 0.30))
		"mini_prism":
			draw_circle(Vector2.ZERO, 11.0, Color(1.0, 0.48, 0.86))
			draw_arc(Vector2.ZERO, 13.0, 0.0, TAU, 6, Color.WHITE, 2.0)
		"bee":
			draw_circle(Vector2.ZERO, 7.0, Color(1.0, 0.85, 0.16))
			draw_line(Vector2(-4, -5), Vector2(4, -5), Color.BLACK, 2.0)
		"ghost_clone":
			if _attack_cd > 0.48:
				var slash_x: float = 28.0 * move_dir_x
				draw_arc(Vector2(slash_x, -4.0), 22.0, -0.8 if move_dir_x > 0 else (PI - 0.8), 0.8 if move_dir_x > 0 else (PI + 0.8), 10, Color(0.75, 0.96, 1.0, 0.85), 3.0)
		"mirror_clone":
			draw_arc(Vector2.ZERO, 28.0, 0.0, TAU, 20, Color(0.95, 0.75, 1.0, 0.65), 2.5)
		"tornado":
			# Huge swirling tornado funnel
			for i in range(9):
				var frac: float = float(i) / 8.0
				var ry: float = lerpf(58.0, -96.0, frac)
				var rx_w: float = lerpf(16.0, 68.0, frac)
				var sway: float = sin(_phase * 4.5 + frac * 4.0) * (10.0 + frac * 8.0)
				var col_ring: Color = Color(0.76, 0.64, 1.0, 0.55 + frac * 0.25) if i % 2 == 0 else Color(0.88, 0.94, 1.0, 0.52)
				draw_set_transform(Vector2(sway, ry), 0.0, Vector2(1.0, 0.34))
				draw_circle(Vector2.ZERO, rx_w, Color(0.62, 0.50, 0.88, 0.22))
				draw_arc(Vector2.ZERO, rx_w, 0.0, TAU, 24, col_ring, 5.0)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"crush_walls":
			var wh: float = _wall_bottom - _wall_top
			var wt: float = 40.0
			var magma_pulse: float = 0.78 + 0.22 * sin(_phase * 7.5)
			var col_ink := Color(0.05, 0.05, 0.06, 0.98)
			var col_base := Color(0.42, 0.39, 0.37, 0.98)
			var col_dark := Color(0.24, 0.22, 0.21, 0.98)
			var col_lit := Color(0.62, 0.58, 0.55, 0.98)
			var col_lava := Color(1.0, 0.44, 0.10, 0.95 * magma_pulse)
			var col_lava_core := Color(1.0, 0.84, 0.28, 0.92 * magma_pulse)
			var segs: int = maxi(4, int(round(wh / 34.0)))
			var seg_h: float = wh / float(segs)
			for side in [-1, 1]:
				var is_left: bool = (side == -1)
				var inner_x: float = -_wall_gap if is_left else _wall_gap
				var outer_x: float = (-_wall_gap - wt) if is_left else (_wall_gap + wt)
				var dir_out: float = -1.0 if is_left else 1.0
				# Build jagged rocky slab polygon
				var pts := PackedVector2Array()
				pts.append(Vector2(outer_x - dir_out * 4.0, _wall_top + 4.0))
				pts.append(Vector2(inner_x + dir_out * 6.0, _wall_top))
				for si in range(segs):
					var y0: float = _wall_top + float(si) * seg_h
					var y_mid: float = y0 + seg_h * 0.52
					var jag_in: float = 4.5 if (si % 2 == 0) else -2.5
					pts.append(Vector2(inner_x - dir_out * jag_in, y_mid))
					pts.append(Vector2(inner_x + dir_out * (2.0 if si % 2 == 0 else 4.0), y0 + seg_h))
				pts.append(Vector2(outer_x - dir_out * 4.0, _wall_bottom - 3.0))
				for si in range(segs - 1, -1, -1):
					var y_mid_o: float = _wall_top + (float(si) + 0.48) * seg_h
					var jag_out: float = 6.0 if (si % 2 == 1) else 1.5
					pts.append(Vector2(outer_x + dir_out * jag_out, y_mid_o))
				draw_colored_polygon(pts, col_base)
				# Shadow bevel along outer rock edge
				var sh_x: float = outer_x if is_left else (outer_x - wt * 0.34)
				draw_rect(Rect2(sh_x, _wall_top + 4.0, wt * 0.34, maxf(4.0, wh - 8.0)), col_dark)
				# Highlight stone facet along inner crushing edge
				var hl_x: float = (inner_x - 8.0) if is_left else (inner_x + 1.0)
				draw_rect(Rect2(hl_x, _wall_top + 4.0, 7.0, maxf(4.0, wh - 8.0)), col_lit)
				# Stacked rock block seams + glowing magma cracks
				for si in range(1, segs):
					var sy: float = _wall_top + float(si) * seg_h
					var x_a: float = outer_x - dir_out * 2.0
					var x_m: float = lerpf(outer_x, inner_x, 0.52)
					var x_b: float = inner_x + dir_out * 2.0
					var kink: float = 5.0 if (si % 2 == 0) else -5.0
					draw_line(Vector2(x_a, sy), Vector2(x_m, sy + kink), col_ink, 3.0, true)
					draw_line(Vector2(x_m, sy + kink), Vector2(x_b, sy - kink * 0.4), col_ink, 3.0, true)
					if si % 2 == 1:
						draw_line(Vector2(x_m - dir_out * 5.0, sy + kink * 0.5), Vector2(x_b - dir_out * 2.0, sy - kink * 0.4), col_lava, 2.8, true)
						draw_line(Vector2(x_m - dir_out * 2.0, sy + kink * 0.3), Vector2(x_b - dir_out * 3.0, sy - kink * 0.3), col_lava_core, 1.3, true)
				# Bold comic ink outline around the jagged rock pillar
				var closed := PackedVector2Array(pts)
				closed.append(pts[0])
				draw_polyline(closed, col_ink, 3.2, true)
