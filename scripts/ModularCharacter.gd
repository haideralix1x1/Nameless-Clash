class_name ModularCharacter
extends Node2D
## Runtime modular 2D Chibi-Vector character assembler.
## Manages layered Sprite2D / AnimatedSprite2D parts, RGB/Hex tinting,
## and synchronized multi-layer animation playback across LAN peers.

const FRAME_SIZE := Vector2i(96, 96)
const SHEET_FRAMES := 8
const MAX_PART_INDEX := 35
const SHOP_HAT_ID_BASE := 100
const SHOP_HAT_COUNT := 45
const SHOP_HAIR_ID_BASE := 200
const SHOP_HAIR_COUNT := 90
const SHOP_GLASSES_ID_BASE := 100
const SHOP_GLASSES_COUNT := 41
const SHOP_BEARD_ID_BASE := 200
const SHOP_BEARD_COUNT := 26
const SHOP_MASK_ID_BASE := 300
const SHOP_MASK_COUNT := 0
const SHOP_SKIN_ID_BASE := 100
const SHOP_SKIN_COUNT := 62
const FULL_MASK_IDS: Array[int] = []
const FRAME_DY_HEAD: Array[float] = [0.0, -4.0, -6.0, 3.0, -6.0, -10.0, 14.0, 48.0]
const FRAME_DY_TORSO: Array[float] = [0.0, -3.0, -5.0, 3.0, -5.0, -9.0, 12.0, 41.0]
const FRAME_DY_HANDS: Array[float] = [0.0, -3.0, -5.0, 3.0, -5.0, -9.0, 11.0, 38.0]


static func _sheet_frame_count(tex: Texture2D) -> int:
	if tex != null and tex.get_width() >= tex.get_height() * 4:
		return SHEET_FRAMES
	return 1


static func _is_anim_single_frame(anim_node: AnimatedSprite2D) -> bool:
	if anim_node == null or anim_node.sprite_frames == null:
		return false
	if anim_node.sprite_frames.has_animation("idle"):
		var tex := anim_node.sprite_frames.get_frame_texture("idle", 0)
		if tex is AtlasTexture:
			return _sheet_frame_count((tex as AtlasTexture).atlas) == 1
	return false

const PART_OWNER_NAMES: Array[String] = [
	"contra", "mike_jones", "bruski", "commando", "rook_frost",
	"spartan", "centurion", "warlord", "crusader", "king",
	"pirate", "yagami", "dead_buddy", "nothing", "wraith",
	"mummy", "jack_47", "viper_x", "nyx", "akuza",
	"mirror_ogre", "ignis", "prism", "afera", "raven",
	"ray_lina", "draken", "soulless", "bramble", "jackson",
	"dummy_urban", "dummy_cyber", "dummy_desert", "dummy_stealth", "dummy_shadow", "dummy_rose"
]

const PRESET_OWNER_NAMES: Array[String] = [
	"commando", "spartan", "centurion", "crusader", "king",
	"pirate", "dummy_urban", "dummy_cyber", "dummy_desert", "dummy_stealth", "dummy_shadow", "dummy_rose"
]

const FACE_ACC_FILES: Array[String] = []

const FACE_ACC_FOLDERS: Array[String] = []


static func get_part_owner_name(part_id: int) -> String:
	var idx: int = clampi(part_id, 0, PART_OWNER_NAMES.size() - 1)
	return PART_OWNER_NAMES[idx]


static func clamp_head_id(raw_id: int) -> int:
	if raw_id >= SHOP_HAIR_ID_BASE and raw_id < SHOP_HAIR_ID_BASE + SHOP_HAIR_COUNT:
		return raw_id
	if raw_id >= SHOP_HAT_ID_BASE and raw_id < SHOP_HAT_ID_BASE + SHOP_HAT_COUNT:
		return raw_id
	return clampi(raw_id, 0, MAX_PART_INDEX)


static func clamp_skin_id(raw_id: int) -> int:
	if raw_id >= SHOP_SKIN_ID_BASE and raw_id < SHOP_SKIN_ID_BASE + SHOP_SKIN_COUNT:
		return raw_id
	return clampi(raw_id, 0, MAX_PART_INDEX)


static func _resolve_modular_ext(base_path: String) -> String:
	var dir_p: String = base_path.get_base_dir()
	var fname: String = base_path.get_file()
	var hd_wp: String = "%s/hd/%s.webp" % [dir_p, fname]
	if ResourceLoader.exists(hd_wp) or FileAccess.file_exists(ProjectSettings.globalize_path(hd_wp)):
		return hd_wp
	var wp := base_path + ".webp"
	if ResourceLoader.exists(wp) or FileAccess.file_exists(ProjectSettings.globalize_path(wp)):
		return wp
	return base_path + ".png"


static func get_part_texture_path(part_kind: String, part_id: int) -> String:
	if part_kind == "skin" and part_id >= SHOP_SKIN_ID_BASE and part_id < SHOP_SKIN_ID_BASE + SHOP_SKIN_COUNT:
		return _resolve_modular_ext("res://assets/sprites/modular/faces/face_%d" % (part_id - SHOP_SKIN_ID_BASE))
	if part_kind == "head":
		if part_id >= SHOP_HAIR_ID_BASE and part_id < SHOP_HAIR_ID_BASE + SHOP_HAIR_COUNT:
			return _resolve_modular_ext("res://assets/sprites/modular/hairs/shop_hair_%d" % (part_id - SHOP_HAIR_ID_BASE))
		if part_id >= SHOP_HAT_ID_BASE and part_id < SHOP_HAT_ID_BASE + SHOP_HAT_COUNT:
			return _resolve_modular_ext("res://assets/sprites/modular/hats/shop_hat_%d" % (part_id - SHOP_HAT_ID_BASE))
	var owner_name: String = get_part_owner_name(part_id)
	var folder: String = "presets" if owner_name in PRESET_OWNER_NAMES else "agents"
	return _resolve_modular_ext("res://assets/sprites/modular/%s/%s_%s" % [folder, owner_name, part_kind])


static func is_valid_face_acc_id(raw_id: int) -> bool:
	if raw_id >= 0 and raw_id < FACE_ACC_FILES.size():
		return true
	if raw_id >= SHOP_GLASSES_ID_BASE and raw_id < SHOP_GLASSES_ID_BASE + SHOP_GLASSES_COUNT:
		return true
	return false


static func clamp_face_acc_id(raw_id: int) -> int:
	return raw_id if is_valid_face_acc_id(raw_id) else -1


static func is_valid_mask_id(raw_id: int) -> bool:
	if raw_id >= SHOP_BEARD_ID_BASE and raw_id < SHOP_BEARD_ID_BASE + SHOP_BEARD_COUNT:
		return true
	if raw_id >= SHOP_MASK_ID_BASE and raw_id < SHOP_MASK_ID_BASE + SHOP_MASK_COUNT:
		return true
	return false


static func clamp_mask_id(raw_id: int) -> int:
	return raw_id if is_valid_mask_id(raw_id) else -1


static func is_full_mask(mask_id: int) -> bool:
	return mask_id in FULL_MASK_IDS


static func get_mask_texture_path(mask_id: int) -> String:
	if mask_id >= SHOP_MASK_ID_BASE and mask_id < SHOP_MASK_ID_BASE + SHOP_MASK_COUNT:
		return "res://assets/sprites/modular/masks/shop_mask_%d.png" % (mask_id - SHOP_MASK_ID_BASE)
	if mask_id >= SHOP_BEARD_ID_BASE and mask_id < SHOP_BEARD_ID_BASE + SHOP_BEARD_COUNT:
		return _resolve_modular_ext("res://assets/sprites/modular/beards/shop_beard_%d" % (mask_id - SHOP_BEARD_ID_BASE))
	return ""


static func get_face_acc_texture_path(face_acc_id: int) -> String:
	if is_valid_mask_id(face_acc_id):
		return get_mask_texture_path(face_acc_id)
	if face_acc_id >= SHOP_GLASSES_ID_BASE and face_acc_id < SHOP_GLASSES_ID_BASE + SHOP_GLASSES_COUNT:
		return _resolve_modular_ext("res://assets/sprites/modular/glasses/shop_glasses_%d" % (face_acc_id - SHOP_GLASSES_ID_BASE))
	if face_acc_id >= 0 and face_acc_id < FACE_ACC_FILES.size():
		return "res://assets/sprites/modular/%s/%s.png" % [FACE_ACC_FOLDERS[face_acc_id], FACE_ACC_FILES[face_acc_id]]
	return ""


const ANIM_DEFS: Dictionary = {
	"idle": {"frames": [0, 1], "fps": 3.5, "loop": true},
	"run": {"frames": [2, 3, 4, 3], "fps": 10.5, "loop": true},
	"jetpack": {"frames": [5], "fps": 6.0, "loop": true},
	"firing": {"frames": [6], "fps": 8.0, "loop": false},
	"crouch": {"frames": [6], "fps": 4.0, "loop": false},
	"dead": {"frames": [7], "fps": 1.0, "loop": false},
}

const JETPACK_TEX_PATH: String = "res://assets/sprites/jetpack.webp"
const JETPACK_FLAME_TEX_PATH: String = "res://assets/sprites/jetpack_flame.webp"

var show_jetpack: bool = false
var is_jetpacking_fx: bool = false
var _jetpack_flame_t: float = 0.0
var _sprite_back: Sprite2D
var _sprite_jetpack: Sprite2D
var _sprite_flame_l: Sprite2D
var _sprite_flame_r: Sprite2D
var _anim_legs: AnimatedSprite2D
var _anim_torso: AnimatedSprite2D
var _anim_head: AnimatedSprite2D
var _sprite_mask: Sprite2D
var _sprite_face_acc: Sprite2D
var _sprite_gear: Sprite2D
var _sprite_hands: Sprite2D
var _sprite_hand_far: Sprite2D
var _sprite_shoe_throw: Sprite2D

var _current_anim: String = "idle"
var _manual_sync_mode: bool = false
var _manual_frame: int = 0
var _flip_h: bool = false
var _custom_full_sheet: bool = false
var _has_headgear: bool = true
var _has_back_acc: bool = true
var _has_face_acc: bool = false
var _has_mask: bool = false
var _is_raven_wing: bool = false
var _is_wraith_cape: bool = false
var _is_nyx_tail: bool = false
var _is_ignis_head_fire: bool = false
var _is_ignis_hands_fire: bool = false
var _is_soulless_smoke: bool = false
var _wing_flap_t: float = 0.0
var _fire_anim_t: float = 0.0
var _jet_bob_t: float = 0.0
var freeze_procedural_anim: bool = false
var current_weapon_id: int = -1
var hands_z_over_weapon: int = 0
var _enemy_outline_enabled: bool = false
var _enemy_outline_color: Color = Color(1.0, 0.16, 0.22, 0.96)
var _enemy_outline_width: float = 1.15
var _enemy_outline_node: _EnemyOutlineUnderlay = null
static var _enemy_outline_mat: ShaderMaterial = null

var _base_colors: Dictionary = {
	"shirt": Color.WHITE,
	"pants": Color.WHITE,
	"skin": Color.WHITE,
	"helmet": Color.WHITE,
	"gear": Color.WHITE,
}

var _tex_cache: Dictionary = {}
var _frames_cache: Dictionary = {}
var _current_part_id: int = 0
var _current_skin_id: int = 0
var _current_head_id: int = 0
var _current_torso_id: int = 0
var _current_legs_id: int = 0
var _current_acc_id: int = 0
var _current_hands_id: int = 0
var _current_face_acc_id: int = -1
var _current_mask_id: int = -1
var _last_sheet_frame: int = -1
var _last_sheet_flip: bool = false
var _last_outline_frame: int = -1
var _last_outline_flip: bool = false
var _outline_accum: float = 0.0
var _last_layer_tint: Color = Color(-1.0, -1.0, -1.0, -1.0)
var _last_layer_blend: float = -1.0
var _is_offscreen: bool = false

# Pre-baked per-loadout part transforms (avoids ~40 dict/meta lookups per character per frame)
var _baked_pivot_version: int = -1
var _piv_skin: Vector2 = Vector2.ZERO
var _sc_skin: Vector2 = Vector2.ONE
var _rot_skin: float = 0.0
var _z_skin: int = 0
var _flip_skin: Vector2i = Vector2i.ZERO
var _single_head: bool = false

var _piv_mask: Vector2 = Vector2.ZERO
var _sc_mask: Vector2 = Vector2.ONE
var _rot_mask: float = 0.0
var _z_mask: int = 0
var _flip_mask: Vector2i = Vector2i.ZERO

var _piv_face_acc: Vector2 = Vector2.ZERO
var _sc_face_acc: Vector2 = Vector2.ONE
var _rot_face_acc: float = 0.0
var _z_face_acc: int = 0
var _flip_face_acc: Vector2i = Vector2i.ZERO

var _piv_gear: Vector2 = Vector2.ZERO
var _sc_gear: Vector2 = Vector2.ONE
var _rot_gear: float = 0.0
var _z_gear: int = 0
var _flip_gear: Vector2i = Vector2i.ZERO

var _piv_torso: Vector2 = Vector2.ZERO
var _sc_torso: Vector2 = Vector2.ONE
var _rot_torso: float = 0.0
var _z_torso: int = 0
var _flip_torso: Vector2i = Vector2i.ZERO
var _single_torso: bool = false

var _piv_legs: Vector2 = Vector2.ZERO
var _sc_legs: Vector2 = Vector2.ONE
var _rot_legs: float = 0.0
var _z_legs: int = 0
var _flip_legs: Vector2i = Vector2i.ZERO

var _piv_back: Vector2 = Vector2.ZERO
var _sc_back: Vector2 = Vector2.ONE
var _rot_back: float = 0.0
var _z_back: int = 0
var _flip_back: Vector2i = Vector2i.ZERO

var _piv_hn: Vector2 = Vector2.ZERO
var _sc_hn: Vector2 = Vector2.ONE
var _rot_hn: float = 0.0
var _z_hn: int = 0
var _flip_hn: Vector2i = Vector2i.ZERO
var _single_hands: bool = false

var _piv_hf: Vector2 = Vector2.ZERO
var _sc_hf: Vector2 = Vector2.ONE
var _rot_hf: float = 0.0
var _z_hf: int = 0
var _flip_hf: Vector2i = Vector2i.ZERO

var _bs_head: Vector2 = Vector2.ONE
var _bs_mask: Vector2 = Vector2.ONE
var _bs_face_acc: Vector2 = Vector2.ONE
var _bs_gear: Vector2 = Vector2.ONE
var _bs_torso: Vector2 = Vector2.ONE
var _bs_legs: Vector2 = Vector2.ONE
var _bs_back: Vector2 = Vector2.ONE
var _bs_hn: Vector2 = Vector2.ONE
var _bs_hf: Vector2 = Vector2.ONE

const _ATTACH_ORDER: Array[String] = ["legs", "torso", "head", "back", "hand_near", "hand_far", "gear"]
var _att_base_pos: Dictionary = {}
var _att_base_rot: Dictionary = {}

# Runtime head-layer baking (#4A): merges static face + mask + glasses + headgear into 1 ImageTexture in RAM
const BAKE_HEAD_SIZE: int = 320
const BAKE_HEAD_PPU: float = 2.0
var enable_head_bake: bool = false
var _head_baked: bool = false
var _head_bake_gen: int = 0
var _sprite_baked_head: Sprite2D = null
static var _baked_head_cache: Dictionary = {}

const ASSET_PIVOTS_BAKED_PATH := "res://assets/data/baked/asset_pivots.res"
const ASSET_PIVOTS_PATH := "res://assets/data/asset_pivots.json"
static var _asset_pivots: Dictionary = {}
static var _asset_pivots_loaded: bool = false
static var _pose_overrides: Dictionary = {}
static var _pose_overrides_loaded: bool = false
static var _pose_override_cache: Dictionary = {}
static var _pivot_lookup_cache: Dictionary = {}
static var _pivot_cache_version: int = 0


static func invalidate_pivot_cache() -> void:
	_pivot_lookup_cache.clear()
	_baked_head_cache.clear()
	_pivot_cache_version += 1


static func clear_baked_head_cache() -> void:
	_baked_head_cache.clear()


static func load_asset_pivots(force_reload: bool = false) -> Dictionary:
	if _asset_pivots_loaded and not force_reload:
		return _asset_pivots
	_asset_pivots = {}
	_asset_pivots_loaded = true
	invalidate_pivot_cache()
	var baked_d: Dictionary = BakedData.load_dict(ASSET_PIVOTS_BAKED_PATH)
	if not baked_d.is_empty():
		for k in baked_d.keys():
			if baked_d[k] is Dictionary:
				_asset_pivots[str(k)] = (baked_d[k] as Dictionary).duplicate(true)
	if OS.has_feature("editor"):
		var usr_baked: Dictionary = BakedData.load_dict("user://asset_pivots.res")
		for k in usr_baked.keys():
			if usr_baked[k] is Dictionary:
				_asset_pivots[str(k)] = (usr_baked[k] as Dictionary).duplicate(true)
	if _asset_pivots.is_empty():
		var paths: Array[String] = [ASSET_PIVOTS_PATH]
		if FileAccess.file_exists("user://asset_pivots.json"):
			paths.append("user://asset_pivots.json")
		for path in paths:
			if FileAccess.file_exists(path):
				var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
				if parsed is Dictionary:
					for k in (parsed as Dictionary).keys():
						if parsed[k] is Dictionary:
							_asset_pivots[str(k)] = (parsed[k] as Dictionary).duplicate(true)
	return _asset_pivots


static func _get_asset_pivot_dict(slot: String, part_id: int, ref_skin_id: int = -1) -> Dictionary:
	if part_id < 0:
		return {}
	if not _asset_pivots_loaded:
		load_asset_pivots()
	if _asset_pivots.is_empty():
		return {}
	var ckey: int = (slot.hash() * 1000003) ^ (part_id * 1009) ^ (ref_skin_id + 2)
	if _pivot_lookup_cache.has(ckey):
		return _pivot_lookup_cache[ckey] as Dictionary
	var res: Dictionary = {}
	if ref_skin_id >= 0:
		var per_head_key := "%s_%d@%d" % [slot, part_id, ref_skin_id]
		if _asset_pivots.has(per_head_key) and _asset_pivots[per_head_key] is Dictionary:
			res = _asset_pivots[per_head_key] as Dictionary
	if res.is_empty():
		var key := "%s_%d" % [slot, part_id]
		if _asset_pivots.has(key) and _asset_pivots[key] is Dictionary:
			res = _asset_pivots[key] as Dictionary
	_pivot_lookup_cache[ckey] = res
	return res


static func get_asset_pivot(slot: String, part_id: int, ref_skin_id: int = -1) -> Vector2:
	var d := _get_asset_pivot_dict(slot, part_id, ref_skin_id)
	if not d.is_empty():
		return Vector2(float(d.get("ox", 0.0)), float(d.get("oy", 0.0)))
	return Vector2.ZERO


static func get_asset_scale(slot: String, part_id: int, ref_skin_id: int = -1) -> Vector2:
	var d := _get_asset_pivot_dict(slot, part_id, ref_skin_id)
	if not d.is_empty():
		var s: float = float(d.get("s", 1.0))
		return Vector2(float(d.get("sx", s)), float(d.get("sy", s)))
	return Vector2.ONE


static func get_asset_rot(slot: String, part_id: int, dir: float = 1.0, ref_skin_id: int = -1) -> float:
	var d := _get_asset_pivot_dict(slot, part_id, ref_skin_id)
	if not d.is_empty():
		return dir * deg_to_rad(float(d.get("rot", 0.0)))
	return 0.0


static func get_asset_z_offset(slot: String, part_id: int, ref_skin_id: int = -1) -> int:
	var d := _get_asset_pivot_dict(slot, part_id, ref_skin_id)
	if not d.is_empty():
		return int(d.get("z", 0))
	return 0


static func get_asset_flip(slot: String, part_id: int, ref_skin_id: int = -1) -> Vector2i:
	var d := _get_asset_pivot_dict(slot, part_id, ref_skin_id)
	if not d.is_empty():
		return Vector2i(1 if bool(d.get("fh", false)) else 0, 1 if bool(d.get("fv", false)) else 0)
	return Vector2i.ZERO


static func reload_pose_overrides() -> void:
	_pose_overrides = {"stances": {}, "agents": {}}
	_pose_overrides_loaded = true
	_pose_override_cache.clear()
	var baked_d: Dictionary = BakedData.load_dict("res://assets/data/baked/pose_overrides.res")
	if not baked_d.is_empty():
		if baked_d.has("stances") and baked_d["stances"] is Dictionary:
			for k in baked_d["stances"]:
				_pose_overrides["stances"][k] = baked_d["stances"][k]
		if baked_d.has("agents") and baked_d["agents"] is Dictionary:
			for ak in baked_d["agents"]:
				_pose_overrides["agents"][str(ak)] = baked_d["agents"][ak]
		return
	var res_path := "res://assets/data/pose_overrides.json"
	var pose_paths: Array[String] = [res_path]
	if OS.has_feature("editor"):
		var usr_path := "user://pose_overrides.json"
		if FileAccess.file_exists(usr_path) and (not FileAccess.file_exists(res_path) or FileAccess.get_modified_time(usr_path) > FileAccess.get_modified_time(res_path)):
			pose_paths.append(usr_path)
	for path in pose_paths:
		if FileAccess.file_exists(path):
			var txt := FileAccess.get_file_as_string(path)
			var parsed: Variant = JSON.parse_string(txt)
			if parsed is Dictionary:
				var d := parsed as Dictionary
				if d.has("stances") and d["stances"] is Dictionary:
					for k in d["stances"]:
						_pose_overrides["stances"][k] = d["stances"][k]
				if d.has("agents") and d["agents"] is Dictionary:
					for ak in d["agents"]:
						_pose_overrides["agents"][str(ak)] = d["agents"][ak]


static func _merge_pose_bucket(dst: Dictionary, bucket: Variant) -> void:
	if not (bucket is Dictionary):
		return
	var b := bucket as Dictionary
	for pk in b:
		if b[pk] is Dictionary:
			dst[pk] = b[pk]


static func get_pose_override(part_id: int, stance: String, anim_name: String = "", frame_idx: int = -1, weapon_id: int = -1) -> Dictionary:
	if not _pose_overrides_loaded:
		reload_pose_overrides()
	var ckey: int = (part_id * 1000003) ^ (stance.hash() * 1009) ^ (anim_name.hash() * 31) ^ (frame_idx * 7) ^ (weapon_id * 131)
	if _pose_override_cache.has(ckey):
		return _pose_override_cache[ckey] as Dictionary
	var merged: Dictionary = {}
	var anim_key: String = (stance + "@" + anim_name) if anim_name != "" else ""
	var frame_key: String = (anim_key + "#f" + str(frame_idx)) if (anim_key != "" and frame_idx >= 0) else ""
	var stances: Dictionary = _pose_overrides.get("stances", {})
	if stances.has(stance):
		_merge_pose_bucket(merged, stances[stance])
	if anim_key != "" and stances.has(anim_key):
		_merge_pose_bucket(merged, stances[anim_key])
	if frame_key != "" and stances.has(frame_key):
		_merge_pose_bucket(merged, stances[frame_key])
	var agents: Dictionary = _pose_overrides.get("agents", {})
	var ak := str(part_id)
	if agents.has(ak) and agents[ak] is Dictionary:
		var ast: Dictionary = agents[ak]
		if ast.has(stance):
			_merge_pose_bucket(merged, ast[stance])
		if anim_key != "" and ast.has(anim_key):
			_merge_pose_bucket(merged, ast[anim_key])
		if frame_key != "" and ast.has(frame_key):
			_merge_pose_bucket(merged, ast[frame_key])
	if weapon_id >= 0 and stance != "none" and stance != "throw_bomb":
		var ws: String = "w" + str(weapon_id)
		var w_anim: String = (ws + "@" + anim_name) if anim_name != "" else ""
		var w_frame: String = (w_anim + "#f" + str(frame_idx)) if (w_anim != "" and frame_idx >= 0) else ""
		if stances.has(ws):
			_merge_pose_bucket(merged, stances[ws])
		if w_anim != "" and stances.has(w_anim):
			_merge_pose_bucket(merged, stances[w_anim])
		if w_frame != "" and stances.has(w_frame):
			_merge_pose_bucket(merged, stances[w_frame])
		if agents.has(ak) and agents[ak] is Dictionary:
			var ast_w: Dictionary = agents[ak]
			if ast_w.has(ws):
				_merge_pose_bucket(merged, ast_w[ws])
			if w_anim != "" and ast_w.has(w_anim):
				_merge_pose_bucket(merged, ast_w[w_anim])
			if w_frame != "" and ast_w.has(w_frame):
				_merge_pose_bucket(merged, ast_w[w_frame])
	_pose_override_cache[ckey] = merged
	return merged


func _ready() -> void:
	_ensure_layers()
	set_process(true)


func _process(delta: float) -> void:
	if _is_offscreen:
		return
	if _current_anim == "jetpack" and not freeze_procedural_anim:
		_jet_bob_t += delta * 9.0
		var dir_lean: float = -1.0 if _flip_h else 1.0
		var target_rot: float = dir_lean * (0.11 + sin(_jet_bob_t * 0.75) * 0.04)
		rotation = lerpf(rotation, target_rot, clampf(delta * 10.0, 0.0, 1.0))
	else:
		_jet_bob_t = 0.0
		if freeze_procedural_anim:
			rotation = 0.0
		else:
			rotation = lerpf(rotation, 0.0, clampf(delta * 12.0, 0.0, 1.0))
	if not freeze_procedural_anim and (_is_raven_wing or _is_wraith_cape or _is_nyx_tail) and _sprite_back != null and is_instance_valid(_sprite_back) and _sprite_back.texture != null:
		var base_s: float = float(FRAME_SIZE.y) / float(maxi(_sprite_back.texture.get_height(), 1))
		if _current_anim == "jetpack":
			var dir_sign: float = -1.0 if _flip_h else 1.0
			if _is_raven_wing:
				_wing_flap_t += delta * 18.0
				var flap: float = sin(_wing_flap_t)
				_sprite_back.rotation = dir_sign * (-0.18 + flap * 0.38)
				_sprite_back.position = Vector2(0.0, flap * 4.5 - 2.0)
				_sprite_back.scale = Vector2(base_s * (1.0 + flap * 0.08), base_s * (1.0 - flap * 0.14))
			elif _is_nyx_tail:
				_wing_flap_t += delta * 8.0
				var wag: float = sin(_wing_flap_t)
				var wag2: float = cos(_wing_flap_t * 1.3)
				_sprite_back.rotation = dir_sign * (wag * 0.08)
				_sprite_back.position = Vector2(dir_sign * 1.5, wag * 0.8)
				_sprite_back.scale = Vector2(base_s * (1.0 + wag * 0.02), base_s * (1.0 - wag2 * 0.03))
			else:
				_wing_flap_t += delta * 14.0
				var wave: float = sin(_wing_flap_t)
				var wave2: float = cos(_wing_flap_t * 1.4)
				_sprite_back.rotation = dir_sign * (0.14 + wave * 0.16)
				_sprite_back.position = Vector2(-dir_sign * (2.0 + wave2 * 2.0), wave * 3.0 - 1.0)
				_sprite_back.scale = Vector2(base_s * (1.06 + wave * 0.09), base_s * (0.94 - wave2 * 0.08))
		else:
			_wing_flap_t = 0.0
			_sprite_back.rotation = lerpf(_sprite_back.rotation, 0.0, clampf(delta * 14.0, 0.0, 1.0))
			_sprite_back.position = _sprite_back.position.lerp(Vector2.ZERO, clampf(delta * 14.0, 0.0, 1.0))
			_sprite_back.scale = Vector2.ONE * base_s
	if _is_ignis_head_fire or _is_ignis_hands_fire or _is_soulless_smoke:
		_fire_anim_t += delta * 14.0
		queue_redraw()
	if _sprite_jetpack != null and is_instance_valid(_sprite_jetpack):
		var show_f: bool = show_jetpack and is_jetpacking_fx and _sprite_jetpack.visible
		if show_f:
			_jetpack_flame_t += delta * 18.0
			var f_idx: int = int(floor(_jetpack_flame_t)) % 2
			var sy: float = 0.92 + 0.16 * sin(_jetpack_flame_t * 2.5)
			if _sprite_flame_l != null:
				_sprite_flame_l.visible = true
				_sprite_flame_l.frame = f_idx
				_sprite_flame_l.scale = Vector2(1.85, 2.25 * sy)
			if _sprite_flame_r != null:
				_sprite_flame_r.visible = true
				_sprite_flame_r.frame = 1 - f_idx
				_sprite_flame_r.scale = Vector2(1.85, 2.25 * sy)
		else:
			if _sprite_flame_l != null:
				_sprite_flame_l.visible = false
			if _sprite_flame_r != null:
				_sprite_flame_r.visible = false
	if _enemy_outline_node != null and _enemy_outline_node.visible:
		var outline_frame_now: int = _manual_frame if _manual_sync_mode else (_get_sheet_frame_for_anim(_current_anim, _anim_legs.frame) if _anim_legs != null else 0)
		var needs_proc_outline: bool = (not freeze_procedural_anim) and _current_anim == "jetpack" and (_is_raven_wing or _is_wraith_cape or _is_nyx_tail)
		if needs_proc_outline:
			_outline_accum += delta
		if outline_frame_now != _last_outline_frame or _flip_h != _last_outline_flip or (needs_proc_outline and _outline_accum >= 0.066):
			_last_outline_frame = outline_frame_now
			_last_outline_flip = _flip_h
			_outline_accum = 0.0
			_enemy_outline_node.queue_redraw()
	if _manual_sync_mode or _anim_legs == null:
		return
	var mapped_frame := _get_sheet_frame_for_anim(_current_anim, _anim_legs.frame)
	if mapped_frame != _last_sheet_frame or _flip_h != _last_sheet_flip:
		_last_sheet_frame = mapped_frame
		_last_sheet_flip = _flip_h
		_apply_sheet_frame_to_sprites(mapped_frame)


func _ensure_layers() -> void:
	if _sprite_back != null and is_instance_valid(_sprite_back):
		return

	_sprite_back = _get_or_create_sprite("Sprite2D_Back")
	_sprite_jetpack = get_node_or_null("Sprite2D_Jetpack") as Sprite2D
	if _sprite_jetpack == null:
		_sprite_jetpack = Sprite2D.new()
		_sprite_jetpack.name = "Sprite2D_Jetpack"
		_sprite_jetpack.centered = true
		_sprite_jetpack.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		if ResourceLoader.exists(JETPACK_TEX_PATH):
			_sprite_jetpack.texture = load(JETPACK_TEX_PATH) as Texture2D
		elif FileAccess.file_exists(JETPACK_TEX_PATH):
			var j_img := Image.load_from_file(ProjectSettings.globalize_path(JETPACK_TEX_PATH))
			if j_img != null:
				_sprite_jetpack.texture = ImageTexture.create_from_image(j_img)
		add_child(_sprite_jetpack)
		move_child(_sprite_jetpack, 0)
		_sprite_jetpack.visible = show_jetpack and _sprite_jetpack.texture != null
		var flame_tex: Texture2D = null
		if ResourceLoader.exists(JETPACK_FLAME_TEX_PATH):
			flame_tex = load(JETPACK_FLAME_TEX_PATH) as Texture2D
		elif FileAccess.file_exists(JETPACK_FLAME_TEX_PATH):
			var f_img := Image.load_from_file(ProjectSettings.globalize_path(JETPACK_FLAME_TEX_PATH))
			if f_img != null:
				flame_tex = ImageTexture.create_from_image(f_img)
		if flame_tex != null:
			for fi in range(2):
				var fs := Sprite2D.new()
				fs.name = "FlameL" if fi == 0 else "FlameR"
				fs.texture = flame_tex
				fs.hframes = 2
				fs.centered = false
				fs.offset = Vector2(-32.0, 0.0)
				fs.position = Vector2(-68.0 if fi == 0 else 68.0, 58.0)
				fs.show_behind_parent = true
				fs.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				fs.visible = false
				_sprite_jetpack.add_child(fs)
				if fi == 0:
					_sprite_flame_l = fs
				else:
					_sprite_flame_r = fs
	_anim_legs = _get_or_create_animated("AnimatedSprite2D_Legs")
	_anim_torso = _get_or_create_animated("AnimatedSprite2D_Torso")
	_anim_head = _get_or_create_animated("AnimatedSprite2D_Head")
	_sprite_mask = _get_or_create_sprite("Sprite2D_Mask")
	_sprite_face_acc = _get_or_create_sprite("Sprite2D_FaceAcc")
	_sprite_gear = _get_or_create_sprite("Sprite2D_Gear")
	_sprite_hand_far = _get_or_create_sprite("Sprite2D_HandFar")
	_sprite_hand_far.hframes = 1
	_sprite_hand_far.region_enabled = true
	_sprite_hands = _get_or_create_sprite("Sprite2D_Hands")
	_sprite_hands.hframes = 1
	_sprite_hands.region_enabled = true
	if _sprite_hand_far.get_index() > _anim_torso.get_index():
		move_child(_sprite_hand_far, _anim_torso.get_index())
	_sprite_shoe_throw = _get_or_create_sprite("Sprite2D_ShoeThrow")
	_sprite_shoe_throw.visible = false


func _get_or_create_sprite(node_name: String) -> Sprite2D:
	var existing := get_node_or_null(node_name) as Sprite2D
	if existing != null:
		existing.hframes = SHEET_FRAMES
		existing.centered = true
		existing.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		return existing
	var spr := Sprite2D.new()
	spr.name = node_name
	spr.hframes = SHEET_FRAMES
	spr.centered = true
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(spr)
	return spr


func _get_or_create_animated(node_name: String) -> AnimatedSprite2D:
	var existing := get_node_or_null(node_name) as AnimatedSprite2D
	if existing != null:
		existing.centered = true
		existing.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		return existing
	var anim := AnimatedSprite2D.new()
	anim.name = node_name
	anim.centered = true
	anim.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(anim)
	return anim


func apply_loadout(config: Dictionary) -> void:
	_ensure_layers()

	var arch_idx := clampi(int(config.get("archetype", config.get("archetype_id", 0))), 0, MAX_PART_INDEX)
	var def_part := arch_idx
	var skin_id := clamp_skin_id(int(config.get("skin_id", def_part)))
	var raw_head_id := int(config.get("head_id", def_part))
	var has_explicit_gear_tex := config.has("gear_texture") or config.has("helmet_texture")
	_has_headgear = (raw_head_id >= 0) or has_explicit_gear_tex
	var head_id := clamp_head_id(raw_head_id) if raw_head_id >= 0 else def_part
	_current_part_id = skin_id
	var torso_id := clampi(int(config.get("torso_id", def_part)), 0, MAX_PART_INDEX)
	var legs_id := clampi(int(config.get("legs_id", def_part)), 0, MAX_PART_INDEX)
	var raw_acc_id := int(config.get("accessories_id", def_part))
	var has_explicit_back_tex := config.has("back_texture") or config.has("accessories_texture")
	_has_back_acc = (raw_acc_id >= 0) or has_explicit_back_tex
	var acc_id := clampi(raw_acc_id, 0, MAX_PART_INDEX) if raw_acc_id >= 0 else def_part
	var hands_id := clampi(int(config.get("hands_id", def_part)), 0, MAX_PART_INDEX)
	var raw_face_acc_id := int(config.get("face_acc_id", -1))
	var raw_mask_id := int(config.get("mask_id", -1))
	if raw_mask_id < 0 and is_valid_mask_id(raw_face_acc_id):
		raw_mask_id = raw_face_acc_id
		raw_face_acc_id = -1
	_has_face_acc = is_valid_face_acc_id(raw_face_acc_id)
	_has_mask = is_valid_mask_id(raw_mask_id)
	_current_skin_id = skin_id
	_current_head_id = head_id if _has_headgear else -1
	_current_torso_id = torso_id
	_current_legs_id = legs_id
	_current_acc_id = acc_id if _has_back_acc else -1
	_current_hands_id = hands_id
	_current_face_acc_id = raw_face_acc_id if _has_face_acc else -1
	_current_mask_id = raw_mask_id if _has_mask else -1

	var head_path := str(config.get("head_texture", config.get("skin_texture",
		get_part_texture_path("skin", skin_id))))
	var gear_path := str(config.get("gear_texture", config.get("helmet_texture",
		get_part_texture_path("head", head_id))))
	var torso_path := str(config.get("torso_texture",
		get_part_texture_path("torso", torso_id)))
	var legs_path := str(config.get("legs_texture",
		get_part_texture_path("legs", legs_id)))
	var back_path := str(config.get("back_texture", config.get("accessories_texture",
		get_part_texture_path("accessories", acc_id))))
	var hands_path := str(config.get("hands_texture",
		get_part_texture_path("hands", hands_id)))

	_custom_full_sheet = false
	_anim_head.visible = true
	if _sprite_mask != null:
		_sprite_mask.visible = _has_mask
	if _sprite_face_acc != null:
		_sprite_face_acc.visible = _has_face_acc
	_sprite_gear.visible = _has_headgear
	_sprite_back.visible = _has_back_acc
	if _sprite_jetpack != null:
		_sprite_jetpack.visible = show_jetpack and _sprite_jetpack.texture != null
	_sprite_hands.visible = true
	if _sprite_hand_far != null:
		_sprite_hand_far.visible = true
	_anim_legs.visible = true
	_anim_torso.visible = true
	_anim_torso.scale = Vector2.ONE

	_apply_animated_strip(_anim_head, head_path)
	_apply_animated_strip(_anim_torso, torso_path)
	_apply_animated_strip(_anim_legs, legs_path)
	if _has_mask and _sprite_mask != null:
		_apply_sprite_strip(_sprite_mask, get_mask_texture_path(raw_mask_id))
	if _has_face_acc and _sprite_face_acc != null:
		_apply_sprite_strip(_sprite_face_acc, get_face_acc_texture_path(raw_face_acc_id))
	if _has_headgear:
		_apply_sprite_strip(_sprite_gear, gear_path)
	if _has_back_acc:
		_apply_sprite_strip(_sprite_back, back_path)
	_is_raven_wing = _has_back_acc and ((acc_id == 24) or back_path.ends_with("raven_accessories.png"))
	_is_wraith_cape = _has_back_acc and ((acc_id == 14) or (acc_id == 21) or (acc_id == 26) or (acc_id == 27) or back_path.ends_with("wraith_accessories.png") or back_path.ends_with("ignis_accessories.png") or back_path.ends_with("draken_accessories.png") or back_path.ends_with("soulless_accessories.png"))
	_is_nyx_tail = _has_back_acc and ((acc_id == 18) or back_path.ends_with("nyx_accessories.png"))
	_is_ignis_head_fire = _has_headgear and ((head_id == 21) or gear_path.ends_with("ignis_head.png"))
	_is_ignis_hands_fire = (hands_id == 21) or hands_path.ends_with("ignis_hands.png")
	_is_soulless_smoke = _has_headgear and ((head_id == 27) or gear_path.ends_with("soulless_head.png"))
	_apply_sprite_strip(_sprite_hands, hands_path)
	_sprite_hands.hframes = 1
	_sprite_hands.region_enabled = true
	if _sprite_hand_far != null:
		_sprite_hand_far.texture = _sprite_hands.texture
		var hands_bs: Vector2 = _sprite_hands.get_meta("base_scale", _sprite_hands.scale)
		_sprite_hand_far.scale = hands_bs
		_sprite_hand_far.set_meta("base_scale", hands_bs)
		_sprite_hand_far.hframes = 1
		_sprite_hand_far.region_enabled = true

	_base_colors["shirt"] = _parse_color(config.get("shirt_color", Color.WHITE), Color.WHITE)
	_base_colors["pants"] = _parse_color(config.get("pants_color", Color.WHITE), Color.WHITE)
	_base_colors["skin"] = _parse_color(config.get("skin_color", Color.WHITE), Color.WHITE)
	_base_colors["helmet"] = _parse_color(config.get("helmet_color", Color.WHITE), Color.WHITE)
	_base_colors["gear"] = _parse_color(config.get("gear_color", _base_colors["helmet"]), Color.WHITE)

	if config.has("team_tint"):
		var team_tint := _parse_color(config.get("team_tint"), Color.WHITE)
		apply_layer_colors(team_tint, float(config.get("team_blend", 0.25)))
	else:
		apply_layer_colors(Color.WHITE, 0.0)

	if _manual_sync_mode:
		_last_sheet_frame = -1
		_last_outline_frame = -1
		set_sync_frame(_manual_frame, _flip_h)
	else:
		_last_sheet_frame = -1
		_last_outline_frame = -1
		play_state(_current_anim, _flip_h)
	_bake_loadout_pivots()
	_reset_head_bake()
	if enable_head_bake:
		call_deferred("_request_head_bake")
	queue_redraw()


func _reset_head_bake() -> void:
	_head_bake_gen += 1
	_head_baked = false
	if _sprite_baked_head != null and is_instance_valid(_sprite_baked_head):
		_sprite_baked_head.visible = false
		_sprite_baked_head.texture = null


func _can_bake_head() -> bool:
	if not enable_head_bake or _custom_full_sheet or freeze_procedural_anim or _is_soulless_smoke:
		return false
	if not _single_head or _anim_head == null or _anim_head.sprite_frames == null:
		return false
	var extra_layers: int = 0
	if _has_headgear and _sprite_gear != null and _sprite_gear.texture != null:
		if _sprite_gear.hframes != 1:
			return false
		extra_layers += 1
	if _has_mask and _sprite_mask != null and _sprite_mask.texture != null:
		if _sprite_mask.hframes != 1:
			return false
		extra_layers += 1
	if _has_face_acc and _sprite_face_acc != null and _sprite_face_acc.texture != null:
		if _sprite_face_acc.hframes != 1:
			return false
		extra_layers += 1
	return extra_layers > 0


func _compute_head_bake_key() -> int:
	var c_skin: Color = _anim_head.modulate if _anim_head != null else Color.WHITE
	var c_gear: Color = _sprite_gear.modulate if _sprite_gear != null else Color.WHITE
	var c_facc: Color = _sprite_face_acc.modulate if _sprite_face_acc != null else Color.WHITE
	var h: int = (_current_skin_id * 1000003) ^ (_current_head_id * 1009) ^ (_current_mask_id * 131) ^ (_current_face_acc_id * 37) ^ (_current_torso_id * 17)
	h = h ^ (_pivot_cache_version * 997) ^ (c_skin.to_rgba32() * 7) ^ (c_gear.to_rgba32() * 13) ^ (c_facc.to_rgba32() * 29)
	return h


func _apply_baked_head_texture(tex: Texture2D) -> void:
	if tex == null or not is_instance_valid(self):
		return
	if _sprite_baked_head == null or not is_instance_valid(_sprite_baked_head):
		_sprite_baked_head = Sprite2D.new()
		_sprite_baked_head.name = "Sprite2D_BakedHead"
		_sprite_baked_head.centered = true
		_sprite_baked_head.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(_sprite_baked_head)
		if _anim_head != null and is_instance_valid(_anim_head):
			move_child(_sprite_baked_head, _anim_head.get_index())
	_sprite_baked_head.texture = tex
	_sprite_baked_head.scale = Vector2.ONE / BAKE_HEAD_PPU
	_sprite_baked_head.position = _anim_head.position if _anim_head != null else Vector2.ZERO
	_sprite_baked_head.rotation = _anim_head.rotation if _anim_head != null else 0.0
	_sprite_baked_head.z_index = _anim_head.z_index if _anim_head != null else 0
	_sprite_baked_head.flip_h = _flip_h
	_sprite_baked_head.modulate = Color.WHITE
	_sprite_baked_head.visible = (_anim_head != null and _anim_head.visible)
	_head_baked = true
	if _anim_head != null:
		_anim_head.visible = false
	if _sprite_mask != null:
		_sprite_mask.visible = false
	if _sprite_face_acc != null:
		_sprite_face_acc.visible = false
	if _sprite_gear != null:
		_sprite_gear.visible = false
	_last_outline_frame = -1


func _request_head_bake() -> void:
	if not is_inside_tree() or not _can_bake_head():
		return
	var bkey: int = _compute_head_bake_key()
	if _baked_head_cache.has(bkey):
		_apply_baked_head_texture(_baked_head_cache[bkey] as Texture2D)
		return
	_head_bake_gen += 1
	_bake_head_async(_head_bake_gen, bkey)


func _bake_head_async(gen: int, bkey: int) -> void:
	if not is_inside_tree() or gen != _head_bake_gen or not _can_bake_head():
		return
	var head_tex: Texture2D = _anim_head.sprite_frames.get_frame_texture("idle", 0)
	if head_tex == null:
		return
	var vp := SubViewport.new()
	vp.size = Vector2i(BAKE_HEAD_SIZE, BAKE_HEAD_SIZE)
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.render_target_clear_mode = SubViewport.CLEAR_MODE_ALWAYS
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR
	var root_n := Node2D.new()
	root_n.position = Vector2(float(BAKE_HEAD_SIZE) * 0.5, float(BAKE_HEAD_SIZE) * 0.5)
	root_n.scale = Vector2.ONE * BAKE_HEAD_PPU
	vp.add_child(root_n)

	# 1. Head base (facing right, local 0,0)
	var s_head := Sprite2D.new()
	s_head.texture = head_tex
	s_head.centered = true
	s_head.scale = Vector2(_bs_head.x * _sc_skin.x, _bs_head.y * _sc_skin.y)
	s_head.flip_h = (_flip_skin.x != 0)
	s_head.flip_v = (_flip_skin.y != 0)
	s_head.z_index = 0
	s_head.modulate = _anim_head.modulate
	root_n.add_child(s_head)

	# 2. Mask / beard
	var mask_z: int = 0
	if _has_mask and _sprite_mask != null and _sprite_mask.texture != null:
		mask_z = _z_mask
		var s_mask := Sprite2D.new()
		s_mask.texture = _sprite_mask.texture
		s_mask.centered = true
		s_mask.rotation = _rot_mask
		s_mask.z_index = mask_z
		s_mask.scale = Vector2(_bs_mask.x * _sc_mask.x, _bs_mask.y * _sc_mask.y)
		s_mask.offset = _piv_mask
		s_mask.flip_h = (_flip_mask.x != 0)
		s_mask.flip_v = (_flip_mask.y != 0)
		s_mask.modulate = _sprite_mask.modulate
		root_n.add_child(s_mask)

	# 3. Glasses / face accessory
	if _has_face_acc and _sprite_face_acc != null and _sprite_face_acc.texture != null:
		var s_facc := Sprite2D.new()
		s_facc.texture = _sprite_face_acc.texture
		s_facc.centered = true
		s_facc.rotation = _rot_face_acc
		s_facc.z_index = maxi(0, (mask_z + 1) if _has_mask else 0) + _z_face_acc
		s_facc.scale = Vector2(_bs_face_acc.x * _sc_face_acc.x, _bs_face_acc.y * _sc_face_acc.y)
		s_facc.offset = _piv_face_acc
		s_facc.flip_h = (_flip_face_acc.x != 0)
		s_facc.flip_v = (_flip_face_acc.y != 0)
		s_facc.modulate = _sprite_face_acc.modulate
		root_n.add_child(s_facc)

	# 4. Hat / hair / helmet (attached to head)
	if _has_headgear and _sprite_gear != null and _sprite_gear.texture != null:
		var s_gear := Sprite2D.new()
		s_gear.texture = _sprite_gear.texture
		s_gear.centered = true
		s_gear.rotation = _rot_gear
		s_gear.z_index = _z_gear
		s_gear.scale = Vector2(_bs_gear.x * _sc_gear.x, _bs_gear.y * _sc_gear.y)
		s_gear.offset = _piv_gear
		s_gear.flip_h = (_flip_gear.x != 0)
		s_gear.flip_v = (_flip_gear.y != 0)
		s_gear.modulate = _sprite_gear.modulate
		root_n.add_child(s_gear)

	get_tree().root.add_child(vp)
	await RenderingServer.frame_post_draw
	if not is_instance_valid(vp):
		return
	var img: Image = vp.get_texture().get_image()
	vp.queue_free()
	if img == null or img.is_empty():
		return
	var baked_tex := ImageTexture.create_from_image(img)
	_baked_head_cache[bkey] = baked_tex
	if is_instance_valid(self) and is_inside_tree() and gen == _head_bake_gen and _can_bake_head():
		_apply_baked_head_texture(baked_tex)


func _bake_loadout_pivots() -> void:
	_baked_pivot_version = _pivot_cache_version
	_piv_skin = get_asset_pivot("skin", _current_skin_id, _current_torso_id)
	_sc_skin = get_asset_scale("skin", _current_skin_id, _current_torso_id)
	_rot_skin = get_asset_rot("skin", _current_skin_id, 1.0, _current_torso_id)
	_z_skin = get_asset_z_offset("skin", _current_skin_id, _current_torso_id)
	_flip_skin = get_asset_flip("skin", _current_skin_id, _current_torso_id)
	_single_head = _is_anim_single_frame(_anim_head)

	_piv_mask = get_asset_pivot("face_acc", _current_mask_id, _current_skin_id)
	_sc_mask = get_asset_scale("face_acc", _current_mask_id, _current_skin_id) * _sc_skin
	_rot_mask = get_asset_rot("face_acc", _current_mask_id, 1.0, _current_skin_id)
	_z_mask = get_asset_z_offset("face_acc", _current_mask_id, _current_skin_id)
	if is_full_mask(_current_mask_id) and _z_mask == 0:
		_z_mask = 1
	_flip_mask = get_asset_flip("face_acc", _current_mask_id, _current_skin_id)

	_piv_face_acc = get_asset_pivot("face_acc", _current_face_acc_id, _current_skin_id)
	_sc_face_acc = get_asset_scale("face_acc", _current_face_acc_id, _current_skin_id) * _sc_skin
	_rot_face_acc = get_asset_rot("face_acc", _current_face_acc_id, 1.0, _current_skin_id)
	_z_face_acc = get_asset_z_offset("face_acc", _current_face_acc_id, _current_skin_id)
	_flip_face_acc = get_asset_flip("face_acc", _current_face_acc_id, _current_skin_id)

	_piv_gear = get_asset_pivot("head", _current_head_id, _current_skin_id)
	_sc_gear = get_asset_scale("head", _current_head_id, _current_skin_id) * _sc_skin
	_rot_gear = get_asset_rot("head", _current_head_id, 1.0, _current_skin_id)
	_z_gear = get_asset_z_offset("head", _current_head_id, _current_skin_id)
	_flip_gear = get_asset_flip("head", _current_head_id, _current_skin_id)

	_piv_torso = get_asset_pivot("torso", _current_torso_id)
	_sc_torso = get_asset_scale("torso", _current_torso_id)
	_rot_torso = get_asset_rot("torso", _current_torso_id, 1.0)
	_z_torso = get_asset_z_offset("torso", _current_torso_id)
	_flip_torso = get_asset_flip("torso", _current_torso_id)
	_single_torso = _is_anim_single_frame(_anim_torso)

	_piv_legs = get_asset_pivot("legs", _current_legs_id, _current_torso_id)
	_sc_legs = get_asset_scale("legs", _current_legs_id, _current_torso_id)
	_rot_legs = get_asset_rot("legs", _current_legs_id, 1.0, _current_torso_id)
	_z_legs = get_asset_z_offset("legs", _current_legs_id, _current_torso_id)
	_flip_legs = get_asset_flip("legs", _current_legs_id, _current_torso_id)

	_piv_back = get_asset_pivot("back", _current_acc_id)
	_sc_back = get_asset_scale("back", _current_acc_id)
	_rot_back = get_asset_rot("back", _current_acc_id, 1.0)
	_z_back = get_asset_z_offset("back", _current_acc_id)
	_flip_back = get_asset_flip("back", _current_acc_id)

	_piv_hn = get_asset_pivot("hand_near", _current_hands_id, _current_torso_id)
	_sc_hn = get_asset_scale("hand_near", _current_hands_id, _current_torso_id)
	_rot_hn = get_asset_rot("hand_near", _current_hands_id, 1.0, _current_torso_id)
	_z_hn = get_asset_z_offset("hand_near", _current_hands_id, _current_torso_id)
	_flip_hn = get_asset_flip("hand_near", _current_hands_id, _current_torso_id)
	_single_hands = (_sprite_hands != null and _sheet_frame_count(_sprite_hands.texture) == 1)

	_piv_hf = get_asset_pivot("hand_far", _current_hands_id, _current_torso_id)
	_sc_hf = get_asset_scale("hand_far", _current_hands_id, _current_torso_id)
	_rot_hf = get_asset_rot("hand_far", _current_hands_id, 1.0, _current_torso_id)
	_z_hf = get_asset_z_offset("hand_far", _current_hands_id, _current_torso_id)
	_flip_hf = get_asset_flip("hand_far", _current_hands_id, _current_torso_id)

	_bs_head = _anim_head.get_meta("base_scale", Vector2.ONE) if (_anim_head != null and _anim_head.has_meta("base_scale")) else Vector2.ONE
	_bs_mask = _sprite_mask.get_meta("base_scale", Vector2.ONE) if (_sprite_mask != null and _sprite_mask.has_meta("base_scale")) else Vector2.ONE
	_bs_face_acc = _sprite_face_acc.get_meta("base_scale", Vector2.ONE) if (_sprite_face_acc != null and _sprite_face_acc.has_meta("base_scale")) else Vector2.ONE
	_bs_gear = _sprite_gear.get_meta("base_scale", Vector2.ONE) if (_sprite_gear != null and _sprite_gear.has_meta("base_scale")) else Vector2.ONE
	_bs_torso = _anim_torso.get_meta("base_scale", Vector2.ONE) if (_anim_torso != null and _anim_torso.has_meta("base_scale")) else Vector2.ONE
	_bs_legs = _anim_legs.get_meta("base_scale", Vector2.ONE) if (_anim_legs != null and _anim_legs.has_meta("base_scale")) else Vector2.ONE
	_bs_back = _sprite_back.get_meta("base_scale", Vector2.ONE) if (_sprite_back != null and _sprite_back.has_meta("base_scale")) else Vector2.ONE
	_bs_hn = _sprite_hands.get_meta("base_scale", Vector2.ONE) if (_sprite_hands != null and _sprite_hands.has_meta("base_scale")) else Vector2.ONE
	_bs_hf = _sprite_hand_far.get_meta("base_scale", Vector2.ONE) if (_sprite_hand_far != null and _sprite_hand_far.has_meta("base_scale")) else Vector2.ONE


func apply_layer_colors(team_tint: Color = Color.WHITE, team_blend: float = 0.0) -> void:
	_ensure_layers()
	var blend := clampf(team_blend, 0.0, 1.0)
	if not freeze_procedural_anim and _last_layer_blend == blend and _last_layer_tint.is_equal_approx(team_tint):
		return
	_last_layer_blend = blend
	_last_layer_tint = team_tint
	var shirt: Color = _base_colors["shirt"]
	var pants: Color = _base_colors["pants"]
	var skin: Color = _base_colors["skin"]
	var helmet: Color = _base_colors["helmet"]
	var gear: Color = _base_colors["gear"]

	if blend > 0.0:
		shirt = shirt.lerp(team_tint, blend)
		pants = pants.lerp(team_tint, blend * 0.72)
		helmet = helmet.lerp(team_tint, blend)
		gear = gear.lerp(team_tint, blend * 0.65)

	if _custom_full_sheet:
		_anim_torso.modulate = Color.WHITE.lerp(team_tint, blend * 0.45) if blend > 0.0 else Color.WHITE
		_anim_legs.modulate = Color(1.0, 1.0, 1.0, 0.0)
		return
	_anim_torso.modulate = shirt
	_anim_legs.modulate = pants
	_anim_head.modulate = skin
	_sprite_hands.modulate = skin
	if _sprite_hand_far != null:
		_sprite_hand_far.modulate = skin
	_sprite_gear.modulate = helmet
	_sprite_back.modulate = gear
	if _sprite_face_acc != null:
		_sprite_face_acc.modulate = Color.WHITE.lerp(team_tint, blend * 0.20) if blend > 0.0 else Color.WHITE
	if _head_baked and enable_head_bake:
		call_deferred("_request_head_bake")


func set_headless(headless: bool) -> void:
	_ensure_layers()
	if _custom_full_sheet:
		return
	if _head_baked and _sprite_baked_head != null:
		_sprite_baked_head.visible = not headless
		return
	_anim_head.visible = not headless
	if _sprite_face_acc != null:
		_sprite_face_acc.visible = (not headless) and _has_face_acc
	_sprite_gear.visible = (not headless) and _has_headgear


func play_state(anim_name: String, flip_h: bool = false) -> void:
	_ensure_layers()
	_manual_sync_mode = false
	_flip_h = flip_h

	var target_anim := anim_name if ANIM_DEFS.has(anim_name) else "idle"
	var restart := (_current_anim != target_anim)
	_current_anim = target_anim

	for anim_node in [_anim_legs, _anim_torso, _anim_head]:
		anim_node.flip_h = flip_h
		if anim_node.sprite_frames != null and anim_node.sprite_frames.has_animation(target_anim):
			if restart or anim_node.animation != target_anim or not anim_node.is_playing():
				anim_node.play(target_anim)

	var mapped_frame := _get_sheet_frame_for_anim(target_anim, _anim_legs.frame)
	_apply_sheet_frame_to_sprites(mapped_frame)
	_apply_flip_to_sprites(flip_h)


func set_sync_frame(frame_idx: int, flip_h: bool = false) -> void:
	_ensure_layers()
	var clamped_f: int = clampi(frame_idx, 0, SHEET_FRAMES - 1)
	if not freeze_procedural_anim and _manual_sync_mode and _last_sheet_frame == clamped_f and _last_sheet_flip == flip_h:
		return
	_manual_sync_mode = true
	_manual_frame = clamped_f
	_flip_h = flip_h
	_last_sheet_frame = clamped_f
	_last_sheet_flip = flip_h

	var target_anim := _anim_name_for_sheet_frame(_manual_frame)
	var sub_frame := _sub_frame_for_sheet_frame(target_anim, _manual_frame)
	_current_anim = target_anim

	for anim_node in [_anim_legs, _anim_torso, _anim_head]:
		anim_node.flip_h = flip_h
		if anim_node.sprite_frames != null and anim_node.sprite_frames.has_animation(target_anim):
			anim_node.stop()
			anim_node.animation = target_anim
			anim_node.frame = sub_frame

	_apply_sheet_frame_to_sprites(_manual_frame)
	_apply_flip_to_sprites(flip_h)


func get_active_frame() -> int:
	if _sprite_gear != null:
		return _sprite_gear.frame
	return _manual_frame


func _apply_sprite_strip(spr: Sprite2D, path: String) -> void:
	if path.is_empty() or not ResourceLoader.exists(path):
		spr.texture = null
		spr.visible = false
		return
	var tex := _load_texture(path)
	if tex != null:
		spr.texture = tex
		var fh := maxi(tex.get_height(), 1)
		var bs := Vector2.ONE * (float(FRAME_SIZE.y) / float(fh))
		spr.scale = bs
		spr.set_meta("base_scale", bs)
		spr.hframes = _sheet_frame_count(tex)
	else:
		spr.visible = false
		spr.hframes = 1


func _apply_animated_strip(anim_node: AnimatedSprite2D, path: String) -> void:
	if path.is_empty() or not ResourceLoader.exists(path):
		anim_node.sprite_frames = null
		anim_node.visible = false
		return
	var sf := _get_or_build_sprite_frames(path)
	if sf != null:
		anim_node.sprite_frames = sf
		var tex := _load_texture(path)
		if tex != null:
			var fh := maxi(tex.get_height(), 1)
			var bs := Vector2.ONE * (float(FRAME_SIZE.y) / float(fh))
			anim_node.scale = bs
			anim_node.set_meta("base_scale", bs)


func _apply_part_scale_baked(node: Node2D, ov_part: Dictionary, base_scale: Vector2, asset_scale: Vector2) -> void:
	if node == null:
		return
	node.scale = Vector2(base_scale.x * asset_scale.x * float(ov_part.get("sx", 1.0)), base_scale.y * asset_scale.y * float(ov_part.get("sy", 1.0)))


func _apply_part_scale(node: Node2D, ov_part: Dictionary, asset_scale: Vector2 = Vector2.ONE) -> void:
	if node == null:
		return
	var bs: Vector2 = node.get_meta("base_scale", Vector2.ONE) if node.has_meta("base_scale") else node.scale
	node.scale = Vector2(bs.x * asset_scale.x * float(ov_part.get("sx", 1.0)), bs.y * asset_scale.y * float(ov_part.get("sy", 1.0)))


func _apply_part_origin(node: Node2D, ov_part: Dictionary, base_offset: Vector2, dir: float, asset_pivot: Vector2 = Vector2.ZERO) -> void:
	if node == null:
		return
	var off := Vector2((base_offset.x + asset_pivot.x + float(ov_part.get("ox", 0.0))) * dir, base_offset.y + asset_pivot.y + float(ov_part.get("oy", 0.0)))
	if node is Sprite2D:
		(node as Sprite2D).offset = off
	elif node is AnimatedSprite2D:
		(node as AnimatedSprite2D).offset = off


func _apply_part_flip(node: Node2D, facing_flip: bool, asset_flip: Vector2i) -> void:
	if node == null:
		return
	var fh: bool = facing_flip != (asset_flip.x != 0)
	var fv: bool = asset_flip.y != 0
	if node is Sprite2D:
		(node as Sprite2D).flip_h = fh
		(node as Sprite2D).flip_v = fv
	elif node is AnimatedSprite2D:
		(node as AnimatedSprite2D).flip_h = fh
		(node as AnimatedSprite2D).flip_v = fv


static func get_default_part_attach(pname: String) -> String:
	return "head" if pname == "gear" else "none"


func _get_part_node(pname: String) -> Node2D:
	match pname:
		"head": return _anim_head
		"gear": return _sprite_gear
		"torso": return _anim_torso
		"legs": return _anim_legs
		"back": return _sprite_back
		"hand_near": return _sprite_hands
		"hand_far": return _sprite_hand_far
	return null


func _apply_attachments(ov: Dictionary) -> void:
	# Fast path: check if any part specifies a custom attach override
	var has_custom_att := false
	for k in ov:
		var pov: Variant = ov[k]
		if pov is Dictionary and (pov as Dictionary).has("attach"):
			has_custom_att = true
			break
	if not has_custom_att:
		if not _head_baked and _sprite_gear != null and _anim_head != null:
			_sprite_gear.position = _anim_head.position + _sprite_gear.position.rotated(_anim_head.rotation)
			_sprite_gear.rotation = _anim_head.rotation + _sprite_gear.rotation
		return
	# General 2-pass chained attachment using pre-allocated dictionaries
	_att_base_pos.clear()
	_att_base_rot.clear()
	for p in _ATTACH_ORDER:
		var nd := _get_part_node(p)
		if nd != null:
			_att_base_pos[p] = nd.position
			_att_base_rot[p] = nd.rotation
	for _pass in range(2):
		for p in _ATTACH_ORDER:
			var nd := _get_part_node(p)
			if nd == null:
				continue
			var pov: Dictionary = ov.get(p, {})
			var att: String = str(pov.get("attach", get_default_part_attach(p)))
			if att.is_empty() or att == "none" or att == p:
				continue
			var parent_nd := _get_part_node(att)
			if parent_nd == null:
				continue
			var lp: Vector2 = _att_base_pos[p] as Vector2
			var lr: float = float(_att_base_rot[p])
			nd.position = parent_nd.position + lp.rotated(parent_nd.rotation)
			nd.rotation = parent_nd.rotation + lr


func _load_texture(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	else:
		var abs_p: String = ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_p):
			var img := Image.new()
			if img.load(abs_p) == OK:
				tex = ImageTexture.create_from_image(img)
	if tex != null:
		_tex_cache[path] = tex
	return tex


func _get_or_build_sprite_frames(path: String) -> SpriteFrames:
	if _frames_cache.has(path):
		return _frames_cache[path] as SpriteFrames

	var sheet := _load_texture(path)
	if sheet == null:
		return null

	var sf := SpriteFrames.new()
	if sf.has_animation("default"):
		sf.remove_animation("default")

	var count: int = _sheet_frame_count(sheet)
	var frame_w := maxi(1, int(sheet.get_width() / float(count)))
	var frame_h := maxi(1, sheet.get_height())

	var atlases: Array[AtlasTexture] = []
	for i in range(count):
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2(i * frame_w, 0, frame_w, frame_h)
		atlases.append(atlas)

	for anim_name in ANIM_DEFS.keys():
		var def: Dictionary = ANIM_DEFS[anim_name]
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, float(def["fps"]))
		sf.set_animation_loop(anim_name, bool(def["loop"]))
		var frames: Array = def["frames"]
		for raw_idx in frames:
			var idx := clampi(int(raw_idx), 0, count - 1)
			sf.add_frame(anim_name, atlases[idx])

	_frames_cache[path] = sf
	return sf


func _get_sheet_frame_for_anim(anim_name: String, sub_frame: int) -> int:
	if not ANIM_DEFS.has(anim_name):
		return 0
	var frames: Array = ANIM_DEFS[anim_name]["frames"]
	if frames.is_empty():
		return 0
	return clampi(int(frames[clampi(sub_frame, 0, frames.size() - 1)]), 0, SHEET_FRAMES - 1)


func _anim_name_for_sheet_frame(sheet_frame: int) -> String:
	match sheet_frame:
		0, 1:
			return "idle"
		2, 3, 4:
			return "run"
		5:
			return "jetpack"
		6:
			return "firing"
		7:
			return "dead"
		_:
			return "idle"


func _sub_frame_for_sheet_frame(anim_name: String, sheet_frame: int) -> int:
	if not ANIM_DEFS.has(anim_name):
		return 0
	var frames: Array = ANIM_DEFS[anim_name]["frames"]
	var found := frames.find(sheet_frame)
	return found if found >= 0 else 0


func _apply_sheet_frame_to_sprites(sheet_frame: int) -> void:
	var safe := clampi(sheet_frame, 0, SHEET_FRAMES - 1)
	for spr in [_sprite_back, _sprite_face_acc, _sprite_gear]:
		if spr != null and spr.texture != null:
			spr.frame = clampi(safe, 0, maxi(0, spr.hframes - 1))
	if _sprite_hands != null and _sprite_hands.texture != null:
		var hcount: int = _sheet_frame_count(_sprite_hands.texture)
		var hsafe: int = clampi(safe, 0, hcount - 1)
		var fw: float = float(_sprite_hands.texture.get_width()) / float(hcount)
		var fh: float = float(_sprite_hands.texture.get_height())
		var half_w: float = fw * 0.5
		_sprite_hands.region_rect = Rect2(float(hsafe) * fw, 0.0, half_w, fh)
		if _sprite_hand_far != null:
			_sprite_hand_far.region_rect = Rect2(float(hsafe) * fw + half_w, 0.0, half_w, fh)


func _apply_flip_to_sprites(flip_h: bool) -> void:
	for spr in [_sprite_back, _sprite_face_acc, _sprite_gear, _sprite_hands, _sprite_hand_far]:
		if spr != null:
			spr.flip_h = flip_h
	var sign_x: float = -1.0 if flip_h else 1.0
	if _sprite_hands != null:
		_sprite_hands.offset = Vector2(-6.0 * sign_x, -6.0)
	if _sprite_hand_far != null:
		_sprite_hand_far.offset = Vector2(9.0 * sign_x, -6.0)


func _draw() -> void:
	if _is_soulless_smoke and is_instance_valid(_sprite_gear) and _sprite_gear.visible:
		_draw_soulless_head_smoke(_sprite_gear.position + Vector2(0.0, -32.0))


func _draw_soulless_head_smoke(origin: Vector2) -> void:
	var t: float = _fire_anim_t * 0.11
	for i in range(6):
		var phase: float = fmod(t + float(i) / 6.0, 1.0)
		var drift_x: float = sin((t + float(i)) * 4.2) * (6.0 + phase * 8.0) + (float(i % 3) - 1.0) * 5.0
		var rise_y: float = -phase * 28.0
		var r: float = lerpf(4.0, 10.5, phase)
		var a: float = sin(phase * PI) * 0.52
		var p: Vector2 = origin + Vector2(drift_x, rise_y)
		draw_circle(p, r, Color(0.06, 0.07, 0.10, a))
		draw_circle(p + Vector2(-1.5, -1.5), r * 0.55, Color(0.20, 0.22, 0.28, a * 0.65))


func _draw_animated_flame_cluster(origin: Vector2, sc: float, phase: float) -> void:
	var t: float = _fire_anim_t + phase
	for i in range(4):
		var fi: float = float(i)
		var ox: float = (fi - 1.5) * 4.5 * sc
		var sway: float = sin(t * 1.1 + fi * 1.8) * 3.2 * sc
		var h: float = (13.0 + sin(t * 1.4 + fi * 2.3) * 4.5) * sc
		var w: float = 4.2 * sc
		var base := origin + Vector2(ox, 0.0)
		var tip := base + Vector2(sway, -h)
		var pts := PackedVector2Array([
			base + Vector2(-w, 0.0),
			base + Vector2(-w * 0.55 + sway * 0.4, -h * 0.55),
			tip,
			base + Vector2(w * 0.55 + sway * 0.4, -h * 0.55),
			base + Vector2(w, 0.0),
		])
		draw_colored_polygon(pts, Color(1.0, 0.34, 0.05, 0.85))
		var core_pts := PackedVector2Array([
			base + Vector2(-w * 0.5, 0.0),
			base + Vector2(sway * 0.45, -h * 0.72),
			base + Vector2(w * 0.5, 0.0),
		])
		draw_colored_polygon(core_pts, Color(1.0, 0.82, 0.24, 0.90))
	for ei in range(2):
		var ep: float = fmod(t * 0.14 + float(ei) * 0.5, 1.0)
		var ex: float = sin(t * 0.8 + float(ei) * 3.1) * 7.0 * sc
		var ey: float = -ep * 20.0 * sc - 4.0 * sc
		draw_circle(origin + Vector2(ex, ey), 1.6 * sc, Color(1.0, 0.88, 0.35, 1.0 - ep))


func _parse_color(value: Variant, fallback: Color) -> Color:
	if value is Color:
		return value
	if value is String:
		var text := (value as String).strip_edges()
		if Color.html_is_valid(text):
			return Color.html(text)
	return fallback


func apply_taunt_pose(_anim_name: String, _p: float, _facing_right: bool) -> void:
	pass


func reset_taunt_pose() -> void:
	pass


func play_shoe_throw_frame(progress_0_to_1: float, flip_h: bool) -> void:
	_ensure_layers()
	var vis_nodes: Array = [_anim_legs, _anim_torso] if _custom_full_sheet else [_sprite_back, _anim_legs, _anim_torso, _anim_head, _sprite_face_acc, _sprite_gear, _sprite_hands, _sprite_hand_far]
	for n in vis_nodes:
		if n != null:
			n.visible = true
	if _sprite_back != null:
		_sprite_back.visible = (not _custom_full_sheet) and _has_back_acc
	if _sprite_face_acc != null:
		_sprite_face_acc.visible = (not _custom_full_sheet) and _has_face_acc
	if _sprite_gear != null:
		_sprite_gear.visible = (not _custom_full_sheet) and _has_headgear and (not _head_baked)
	if _head_baked:
		if _anim_head != null:
			_anim_head.visible = false
		if _sprite_mask != null:
			_sprite_mask.visible = false
		if _sprite_face_acc != null:
			_sprite_face_acc.visible = false
		if _sprite_baked_head != null:
			_sprite_baked_head.visible = not _custom_full_sheet
			_sprite_baked_head.position = Vector2.ZERO
			_sprite_baked_head.rotation = 0.0

	var dir: float = -1.0 if flip_h else 1.0
	var p: float = clampf(progress_0_to_1, 0.0, 1.0)
	if p <= 0.62:
		# Phase 1: Bend down toward lifted foot and pull shoe off
		var bend: float = sin((p / 0.62) * PI * 0.85)
		var upper_pos := Vector2(dir * 5.5 * bend, 5.0 * bend)
		var upper_rot: float = dir * 0.36 * bend
		for u in [_sprite_back, _anim_torso, _anim_head, _sprite_face_acc, _sprite_gear, _sprite_baked_head]:
			if u != null:
				u.position = upper_pos
				u.rotation = upper_rot
		if _sprite_hands != null:
			_sprite_hands.position = Vector2(dir * (-26.0 + 7.5 * bend), 6.0 + 11.0 * bend)
			_sprite_hands.rotation = dir * 0.55 * bend
		if _sprite_hand_far != null:
			_sprite_hand_far.position = Vector2(dir * (23.0 + 7.5 * bend), 6.0 + 11.0 * bend)
			_sprite_hand_far.rotation = dir * 0.55 * bend
		if _anim_legs != null:
			_anim_legs.position = Vector2(dir * 2.0 * bend, -2.5 * bend)
			_anim_legs.rotation = -dir * 0.12 * bend
	else:
		# Phase 2: Wind up overhead and hurl the shoe forward
		var throw_t: float = (p - 0.62) / 0.38
		var lean: float = lerpf(-0.28, 0.22, throw_t)
		var upper_pos := Vector2(dir * lean * 8.0, -1.5 * sin(throw_t * PI))
		var upper_rot: float = dir * lean
		for u in [_sprite_back, _anim_torso, _anim_head, _sprite_face_acc, _sprite_gear, _sprite_baked_head]:
			if u != null:
				u.position = upper_pos
				u.rotation = upper_rot
		if _sprite_hands != null:
			_sprite_hands.position = upper_pos + Vector2(dir * (-26.0 + 4.0), 6.0 - 6.0 * (1.0 - throw_t))
			_sprite_hands.rotation = dir * lerpf(-0.65, 0.35, throw_t)
		if _sprite_hand_far != null:
			_sprite_hand_far.position = upper_pos + Vector2(dir * (23.0 + 4.0), 6.0 - 6.0 * (1.0 - throw_t))
			_sprite_hand_far.rotation = dir * lerpf(-0.65, 0.35, throw_t)
		if _anim_legs != null:
			_anim_legs.position = Vector2.ZERO
			_anim_legs.rotation = 0.0

	if _sprite_shoe_throw != null:
		_sprite_shoe_throw.visible = true
		_sprite_shoe_throw.flip_h = flip_h
		_sprite_shoe_throw.frame = clampi(int(p * float(SHEET_FRAMES)), 0, SHEET_FRAMES - 1)


func stop_shoe_throw() -> void:
	_ensure_layers()
	if _sprite_shoe_throw != null:
		_sprite_shoe_throw.visible = false
	var vis_nodes: Array = [_anim_legs, _anim_torso] if _custom_full_sheet else [_sprite_back, _anim_legs, _anim_torso, _anim_head, _sprite_face_acc, _sprite_gear, _sprite_hands, _sprite_hand_far]
	for n in [_sprite_back, _anim_legs, _anim_torso, _anim_head, _sprite_face_acc, _sprite_gear, _sprite_hands, _sprite_hand_far]:
		if n != null:
			n.visible = (n in vis_nodes)
			n.position = Vector2.ZERO
			n.rotation = 0.0
	if _sprite_back != null:
		_sprite_back.visible = (not _custom_full_sheet) and _has_back_acc
	if _sprite_face_acc != null:
		_sprite_face_acc.visible = (not _custom_full_sheet) and _has_face_acc
	if _sprite_gear != null:
		_sprite_gear.visible = (not _custom_full_sheet) and _has_headgear and (not _head_baked)
	if _head_baked:
		if _anim_head != null:
			_anim_head.visible = false
		if _sprite_mask != null:
			_sprite_mask.visible = false
		if _sprite_face_acc != null:
			_sprite_face_acc.visible = false
		if _sprite_baked_head != null:
			_sprite_baked_head.visible = not _custom_full_sheet
			_sprite_baked_head.position = Vector2.ZERO
			_sprite_baked_head.rotation = 0.0
	var sign_x: float = -1.0 if _flip_h else 1.0
	if _sprite_hands != null:
		_sprite_hands.position = Vector2(-26.0 * sign_x, 6.0)
	if _sprite_hand_far != null:
		_sprite_hand_far.position = Vector2(23.0 * sign_x, 6.0)


static func get_weapon_stance(w_id: int) -> String:
	if w_id in [3, 4, 9, 19, 20]:
		return "pistol"
	if w_id in [10, 11, 12]:
		return "bazooka"
	return "rifle"


func apply_weapon_arm_pose(stance: String, aim_ang: float, facing_r: bool, fire_kick: float = 0.0, throw_prog: float = -1.0) -> void:
	if _sprite_hands == null or _custom_full_sheet:
		return
	if _baked_pivot_version != _pivot_cache_version:
		_bake_loadout_pivots()
	var dir: float = 1.0 if facing_r else -1.0
	var active_stance: String = "throw_bomb" if (stance == "throw_bomb" or throw_prog >= 0.0) else stance
	var active_frame: int = _manual_frame if _manual_sync_mode else (_get_sheet_frame_for_anim(_current_anim, _anim_legs.frame) if _anim_legs != null else 0)
	var pose_id: int = _current_torso_id if _current_torso_id >= 0 else _current_part_id
	var ov: Dictionary = get_pose_override(pose_id, active_stance, _current_anim, active_frame, current_weapon_id)

	var head_ov: Dictionary = ov.get("head", {})
	var jet_bob_y: float = sin(_jet_bob_t) * 3.0 if (_current_anim == "jetpack" and not freeze_procedural_anim) else 0.0
	var dy_head: float = FRAME_DY_HEAD[clampi(active_frame, 0, SHEET_FRAMES - 1)] * (float(FRAME_SIZE.y) / 256.0)

	var head_pos := Vector2((float(head_ov.get("x", 0.0)) + _piv_skin.x) * dir, float(head_ov.get("y", 0.0)) + _piv_skin.y + jet_bob_y + (dy_head if _single_head else 0.0))
	var head_aim_tilt: float = 0.0
	if stance != "none" and _current_anim != "dead" and not _manual_sync_mode and not freeze_procedural_anim:
		head_aim_tilt = clampf(angle_difference(0.0 if facing_r else PI, aim_ang) * 0.32, -0.34, 0.34)
	var head_rot: float = dir * deg_to_rad(float(head_ov.get("rot", 0.0))) + head_aim_tilt
	var head_z: int = int(head_ov.get("z", 0))
	var facing_flip: bool = not facing_r
	if _head_baked and _sprite_baked_head != null:
		_sprite_baked_head.position = head_pos
		_sprite_baked_head.rotation = head_rot
		_sprite_baked_head.z_index = head_z + _z_skin
		var inv_ppu: float = 1.0 / BAKE_HEAD_PPU
		_sprite_baked_head.scale = Vector2(inv_ppu * float(head_ov.get("sx", 1.0)), inv_ppu * float(head_ov.get("sy", 1.0)))
		_sprite_baked_head.offset = Vector2(float(head_ov.get("ox", 0.0)) * dir, float(head_ov.get("oy", 0.0))) * BAKE_HEAD_PPU
		_sprite_baked_head.flip_h = facing_flip
	else:
		if _anim_head != null:
			_anim_head.position = head_pos
			_anim_head.rotation = head_rot + _rot_skin * dir
			_anim_head.z_index = head_z + _z_skin
			_apply_part_scale_baked(_anim_head, head_ov, _bs_head, _sc_skin)
			_apply_part_origin(_anim_head, head_ov, Vector2.ZERO, dir, Vector2.ZERO)
			_apply_part_flip(_anim_head, facing_flip, _flip_skin)
		var eff_head_pos: Vector2 = _anim_head.position if _anim_head != null else head_pos
		var eff_head_rot: float = _anim_head.rotation if _anim_head != null else (head_rot + _rot_skin * dir)
		var eff_head_z: int = _anim_head.z_index if _anim_head != null else (head_z + _z_skin)
		var mask_z: int = eff_head_z
		if _sprite_mask != null and _has_mask:
			mask_z = eff_head_z + _z_mask
			_sprite_mask.position = eff_head_pos
			_sprite_mask.rotation = eff_head_rot + _rot_mask * dir
			_sprite_mask.z_index = mask_z
			_apply_part_scale_baked(_sprite_mask, head_ov, _bs_mask, _sc_mask)
			_apply_part_origin(_sprite_mask, head_ov, Vector2.ZERO, dir, _piv_mask)
			_apply_part_flip(_sprite_mask, facing_flip, _flip_mask)
		if _sprite_face_acc != null and _has_face_acc:
			var base_glasses_z: int = maxi(eff_head_z, (mask_z + 1) if _has_mask else eff_head_z)
			_sprite_face_acc.position = eff_head_pos
			_sprite_face_acc.rotation = eff_head_rot + _rot_face_acc * dir
			_sprite_face_acc.z_index = base_glasses_z + _z_face_acc
			_apply_part_scale_baked(_sprite_face_acc, head_ov, _bs_face_acc, _sc_face_acc)
			_apply_part_origin(_sprite_face_acc, head_ov, Vector2.ZERO, dir, _piv_face_acc)
			_apply_part_flip(_sprite_face_acc, facing_flip, _flip_face_acc)
		var gear_ov: Dictionary = ov.get("gear", {})
		if _sprite_gear != null and _has_headgear:
			var gear_att: String = str(gear_ov.get("attach", "head"))
			var gear_dy: float = dy_head if (_sprite_gear.hframes == 1 and gear_att != "head") else 0.0
			_sprite_gear.position = Vector2(float(gear_ov.get("x", 0.0)) * dir, float(gear_ov.get("y", 0.0)) + gear_dy)
			_sprite_gear.rotation = dir * deg_to_rad(float(gear_ov.get("rot", 0.0))) + _rot_gear * dir
			_sprite_gear.z_index = int(gear_ov.get("z", eff_head_z)) + _z_gear
			_apply_part_scale_baked(_sprite_gear, head_ov if gear_ov.is_empty() else gear_ov, _bs_gear, _sc_gear)
			_apply_part_origin(_sprite_gear, gear_ov, Vector2.ZERO, dir, _piv_gear)
			_apply_part_flip(_sprite_gear, facing_flip, _flip_gear)
	var torso_ov: Dictionary = ov.get("torso", {})
	if _anim_torso != null:
		var dy_torso: float = FRAME_DY_TORSO[clampi(active_frame, 0, SHEET_FRAMES - 1)] * (float(FRAME_SIZE.y) / 256.0)
		var torso_dy: float = dy_torso if _single_torso else 0.0
		_anim_torso.position = Vector2(float(torso_ov.get("x", 0.0)) * dir, float(torso_ov.get("y", 0.0)) + jet_bob_y + torso_dy)
		_anim_torso.rotation = dir * deg_to_rad(float(torso_ov.get("rot", 0.0))) + _rot_torso * dir
		_anim_torso.z_index = int(torso_ov.get("z", 0)) + _z_torso
		_apply_part_scale_baked(_anim_torso, torso_ov, _bs_torso, _sc_torso)
		_apply_part_origin(_anim_torso, torso_ov, Vector2.ZERO, dir, _piv_torso)
		_apply_part_flip(_anim_torso, facing_flip, _flip_torso)
	var legs_ov: Dictionary = ov.get("legs", {})
	if _current_legs_id >= 0 and _current_legs_id != pose_id:
		var l_ov_full: Dictionary = get_pose_override(_current_legs_id, active_stance, _current_anim, active_frame, current_weapon_id)
		if l_ov_full.has("legs"):
			legs_ov = l_ov_full.get("legs", {})
	if _anim_legs != null:
		_anim_legs.position = Vector2(float(legs_ov.get("x", 0.0)) * dir, float(legs_ov.get("y", 0.0)) + jet_bob_y)
		_anim_legs.rotation = dir * deg_to_rad(float(legs_ov.get("rot", 0.0))) + _rot_legs * dir
		_anim_legs.z_index = int(legs_ov.get("z", 0)) + _z_legs
		_apply_part_scale_baked(_anim_legs, legs_ov, _bs_legs, _sc_legs)
		_apply_part_origin(_anim_legs, legs_ov, Vector2.ZERO, dir, _piv_legs)
		_apply_part_flip(_anim_legs, facing_flip, _flip_legs)
	if _sprite_jetpack != null and _sprite_jetpack.texture != null:
		_sprite_jetpack.visible = show_jetpack and (_current_anim != "dead") and (_anim_legs == null or _anim_legs.visible)
		var t_pos: Vector2 = _anim_torso.position if _anim_torso != null else Vector2(0.0, jet_bob_y)
		_sprite_jetpack.position = t_pos + Vector2(-dir * 2.0, 11.0)
		_sprite_jetpack.rotation = _anim_torso.rotation if _anim_torso != null else 0.0
		_sprite_jetpack.z_index = mini(_anim_torso.z_index if _anim_torso != null else 0, _anim_legs.z_index if _anim_legs != null else 0) - 1
		_sprite_jetpack.scale = Vector2(0.175, 0.15)
		_sprite_jetpack.flip_h = facing_flip
	var back_ov: Dictionary = ov.get("back", {})
	if _sprite_back != null and _has_back_acc and not ((_is_raven_wing or _is_wraith_cape or _is_nyx_tail) and _current_anim == "jetpack"):
		_sprite_back.position = Vector2(float(back_ov.get("x", 0.0)) * dir, float(back_ov.get("y", 0.0)) + jet_bob_y)
		_sprite_back.rotation = dir * deg_to_rad(float(back_ov.get("rot", 0.0))) + _rot_back * dir
		_sprite_back.z_index = int(back_ov.get("z", 0)) + _z_back
		_apply_part_scale_baked(_sprite_back, back_ov, _bs_back, _sc_back)
		_apply_part_origin(_sprite_back, back_ov, Vector2.ZERO, dir, _piv_back)
		_apply_part_flip(_sprite_back, facing_flip, _flip_back)

	var hands_dy: float = (FRAME_DY_HANDS[clampi(active_frame, 0, SHEET_FRAMES - 1)] * (float(FRAME_SIZE.y) / 256.0)) if _single_hands else 0.0
	if _current_anim == "dead" or stance == "none":
		var hn_ov: Dictionary = ov.get("hand_near", {})
		var hf_ov: Dictionary = ov.get("hand_far", {})
		_sprite_hands.z_index = int(hn_ov.get("z", 1)) + _z_hn
		_sprite_hands.position = Vector2(float(hn_ov.get("x", -9.5)) * dir, float(hn_ov.get("y", 12.5)) + jet_bob_y + hands_dy)
		_sprite_hands.rotation = dir * deg_to_rad(float(hn_ov.get("rot", 10.0))) + _rot_hn * dir
		_apply_part_scale_baked(_sprite_hands, hn_ov, _bs_hn, _sc_hn)
		_apply_part_origin(_sprite_hands, hn_ov, Vector2(-6.0, -6.0), dir, _piv_hn)
		_apply_part_flip(_sprite_hands, facing_flip, _flip_hn)
		if _sprite_hand_far != null:
			_sprite_hand_far.z_index = int(hf_ov.get("z", 0)) + _z_hf
			_sprite_hand_far.position = Vector2(float(hf_ov.get("x", 10.5)) * dir, float(hf_ov.get("y", 12.5)) + jet_bob_y + hands_dy)
			_sprite_hand_far.rotation = dir * deg_to_rad(float(hf_ov.get("rot", -15.0))) + _rot_hf * dir
			_apply_part_scale_baked(_sprite_hand_far, hf_ov, _bs_hf, _sc_hf)
			_apply_part_origin(_sprite_hand_far, hf_ov, Vector2(9.0, -6.0), dir, _piv_hf)
			_apply_part_flip(_sprite_hand_far, facing_flip, _flip_hf)
		_apply_attachments(ov)
		return

	var base_ang: float = 0.0 if facing_r else PI
	var rel_tilt: float = clampf(angle_difference(base_ang, aim_ang), -0.65, 0.65)

	if stance == "throw_bomb" or throw_prog >= 0.0:
		_sprite_hands.z_index = hands_z_over_weapon
		var p: float = clampf(throw_prog, 0.0, 1.0)
		if p <= 0.25:
			var wind_t: float = p / 0.25
			_sprite_hands.position = Vector2(-24.0 * dir, lerpf(6.0, 2.0, wind_t))
			_sprite_hands.rotation = dir * lerpf(0.0, 2.35, wind_t)
			if _sprite_hand_far != null:
				_sprite_hand_far.position = Vector2(20.0 * dir, 5.0)
				_sprite_hand_far.rotation = -dir * 0.90 * wind_t
		else:
			var swing_t: float = (p - 0.25) / 0.75
			_sprite_hands.position = Vector2(lerpf(-24.0, -12.0, swing_t) * dir, lerpf(2.0, 5.0, swing_t))
			_sprite_hands.rotation = dir * lerpf(2.35, 4.65, swing_t) + rel_tilt * 0.5 * swing_t
			if _sprite_hand_far != null:
				_sprite_hand_far.position = Vector2(20.0 * dir, 6.0)
				_sprite_hand_far.rotation = -dir * lerpf(0.90, 0.30, swing_t)
		return

	# Keep the near arm anchored at the real shoulder socket, resting over the gun grip
	var defs: Dictionary = get_default_hand_pose(stance)
	var hn_def: Vector2 = defs["hn_pos"]
	var hn_rot_def: float = float(defs["hn_rot"])
	var hf_def: Vector2 = defs["hf_pos"]
	var hf_rot_def: float = float(defs["hf_rot"])
	var tilt_mul: float = float(defs["tilt_mul"])
	var far_tilt_mul: float = float(defs["far_tilt_mul"])
	var hn_w: Dictionary = ov.get("hand_near", {})
	var hf_w: Dictionary = ov.get("hand_far", {})
	var kick_px: float = 0.0
	if fire_kick > 0.0:
		kick_px = fire_kick if fire_kick > 0.5 else (fire_kick / 0.15) * 3.5
	var kick_vec: Vector2 = Vector2.from_angle(aim_ang) * kick_px
	var kick_rot: float = dir * deg_to_rad(kick_px * 1.8)
	_sprite_hands.z_index = int(hn_w.get("z", maxi(1, hands_z_over_weapon)))
	_sprite_hands.position = Vector2(float(hn_w.get("x", hn_def.x)) * dir, float(hn_w.get("y", hn_def.y)) + jet_bob_y + hands_dy) - kick_vec
	var hn_rot_rad: float = deg_to_rad(float(hn_w["rot"])) if hn_w.has("rot") else hn_rot_def
	_sprite_hands.rotation = dir * hn_rot_rad + rel_tilt * tilt_mul - kick_rot
	_apply_part_scale_baked(_sprite_hands, hn_w, _bs_hn, _sc_hn)
	_apply_part_origin(_sprite_hands, hn_w, Vector2(-6.0, -6.0), dir, _piv_hn)
	_apply_part_flip(_sprite_hands, facing_flip, _flip_hn)
	if _sprite_hand_far != null:
		var default_hf_z: int = maxi(1, hands_z_over_weapon) if stance == "ult_laser" else 0
		_sprite_hand_far.z_index = int(hf_w.get("z", default_hf_z))
		_apply_part_scale_baked(_sprite_hand_far, hf_w, _bs_hf, _sc_hf)
		_apply_part_origin(_sprite_hand_far, hf_w, Vector2(9.0, -6.0), dir, _piv_hf)
		_apply_part_flip(_sprite_hand_far, facing_flip, _flip_hf)
		var far_kick: Vector2 = kick_vec * 0.65 if stance == "dual" else Vector2.ZERO
		_sprite_hand_far.position = Vector2(float(hf_w.get("x", hf_def.x)) * dir, float(hf_w.get("y", hf_def.y)) + jet_bob_y + hands_dy) - far_kick
		var hf_rot_rad: float = deg_to_rad(float(hf_w["rot"])) if hf_w.has("rot") else hf_rot_def
		_sprite_hand_far.rotation = dir * hf_rot_rad + rel_tilt * far_tilt_mul
	_apply_attachments(ov)


static func get_default_hand_pose(stance: String) -> Dictionary:
	var hn_def := Vector2(-18.0, 6.0)
	var hn_rot_def: float = -1.18
	var hf_def := Vector2(20.0, 6.0)
	var hf_rot_def: float = -0.22
	var tilt_mul: float = 0.25
	var far_tilt_mul: float = 0.0
	match stance:
		"pistol":
			hn_def = Vector2(-17.0, 6.0); hn_rot_def = -1.20; tilt_mul = 0.28
			hf_def = Vector2(21.0, 6.0); hf_rot_def = -0.15
		"bazooka":
			hn_def = Vector2(-18.0, 3.0); hn_rot_def = -1.28; tilt_mul = 0.25
			hf_def = Vector2(18.0, 5.0); hf_rot_def = -0.35
		"dual":
			hn_def = Vector2(-17.0, 6.0); hn_rot_def = -1.18; tilt_mul = 0.28
			hf_def = Vector2(17.0, 5.0); hf_rot_def = -0.90; far_tilt_mul = 0.28
		"ult_laser":
			hn_def = Vector2(14.0, -4.0); hn_rot_def = -1.35; tilt_mul = 0.85
			hf_def = Vector2(15.0, 14.5); hf_rot_def = -1.75; far_tilt_mul = 0.85
	return {
		"hn_pos": hn_def,
		"hn_rot": hn_rot_def,
		"hf_pos": hf_def,
		"hf_rot": hf_rot_def,
		"tilt_mul": tilt_mul,
		"far_tilt_mul": far_tilt_mul,
	}


func get_weapon_socket_transform(stance: String, facing_r: bool, w_ov: Dictionary = {}, default_wy: float = 9.0) -> Dictionary:
	var dir: float = 1.0 if facing_r else -1.0
	var defs: Dictionary = get_default_hand_pose(stance)
	var hn_def: Vector2 = defs["hn_pos"]
	var hn_rot_def: float = float(defs["hn_rot"])

	var active_stance: String = "throw_bomb" if stance == "throw_bomb" else stance
	var active_frame: int = _manual_frame if _manual_sync_mode else (_get_sheet_frame_for_anim(_current_anim, _anim_legs.frame) if _anim_legs != null else 0)
	var pose_id: int = _current_torso_id if _current_torso_id >= 0 else _current_part_id
	var ov: Dictionary = get_pose_override(pose_id, active_stance, _current_anim, active_frame, current_weapon_id)
	var hn_w: Dictionary = ov.get("hand_near", {})
	var pose_hn_pos := Vector2(float(hn_w.get("x", hn_def.x)) * dir, float(hn_w.get("y", hn_def.y)))
	var hn_pose_rot_rad: float = deg_to_rad(float(hn_w["rot"])) if hn_w.has("rot") else hn_rot_def
	var pose_hn_rot: float = dir * hn_pose_rot_rad

	var cur_hn_pos: Vector2 = _sprite_hands.position if _sprite_hands != null else pose_hn_pos
	var cur_hn_rot: float = _sprite_hands.rotation if _sprite_hands != null else pose_hn_rot
	var runtime_delta_rot: float = cur_hn_rot - pose_hn_rot

	var wx: float = float(w_ov.get("x", 2.0))
	var wy: float = float(w_ov.get("y", default_wy))
	var wrot: float = dir * deg_to_rad(float(w_ov.get("rot", 0.0)))
	var wz: int = int(w_ov.get("z", 0))

	# Socket grip offset from the posed Near Hand pivot to the Weapon pivot
	var grip_offset: Vector2 = Vector2(wx * dir, wy) - pose_hn_pos
	var socket_pos: Vector2 = cur_hn_pos + grip_offset.rotated(runtime_delta_rot)
	var socket_rot: float = wrot + runtime_delta_rot

	# Off-hand socket for Dual Stance secondary gun attached to Far Hand
	var hf_def: Vector2 = defs["hf_pos"]
	var hf_rot_def: float = float(defs["hf_rot"])
	var hf_w: Dictionary = ov.get("hand_far", {})
	var pose_hf_pos := Vector2(float(hf_w.get("x", hf_def.x)) * dir, float(hf_w.get("y", hf_def.y)))
	var hf_pose_rot_rad: float = deg_to_rad(float(hf_w["rot"])) if hf_w.has("rot") else hf_rot_def
	var pose_hf_rot: float = dir * hf_pose_rot_rad
	var cur_hf_pos: Vector2 = _sprite_hand_far.position if _sprite_hand_far != null else pose_hf_pos
	var cur_hf_rot: float = _sprite_hand_far.rotation if _sprite_hand_far != null else pose_hf_rot
	var far_runtime_rot: float = cur_hf_rot - pose_hf_rot
	var far_grip_offset: Vector2 = Vector2((wx + 12.0) * dir, wy + 4.0) - pose_hf_pos
	var far_socket_pos: Vector2 = cur_hf_pos + far_grip_offset.rotated(far_runtime_rot)
	var far_socket_rot: float = wrot + far_runtime_rot

	return {
		"pos": socket_pos,
		"rot": socket_rot,
		"pose_rot": wrot,
		"hand_delta_rot": runtime_delta_rot,
		"z": wz,
		"origin": Vector2(float(w_ov.get("ox", 0.0)) * dir, float(w_ov.get("oy", 0.0))),
		"far_pos": far_socket_pos,
		"far_rot": far_socket_rot,
	}


static func _get_enemy_outline_material() -> ShaderMaterial:
	if _enemy_outline_mat == null:
		var sh := Shader.new()
		sh.code = """shader_type canvas_item;
varying vec4 v_mod;
void vertex() {
	v_mod = COLOR;
}
void fragment() {
	float a = texture(TEXTURE, UV).a;
	COLOR = vec4(v_mod.rgb, smoothstep(0.20, 0.55, a) * v_mod.a);
}
"""
		_enemy_outline_mat = ShaderMaterial.new()
		_enemy_outline_mat.shader = sh
	return _enemy_outline_mat


func set_legs_visible(show_legs: bool) -> void:
	if _anim_legs != null and is_instance_valid(_anim_legs):
		if _anim_legs.visible != show_legs:
			_anim_legs.visible = show_legs
			if _enemy_outline_node != null and _enemy_outline_node.visible:
				_enemy_outline_node.queue_redraw()


func set_enemy_outline(enabled: bool, col: Color = Color(1.0, 0.16, 0.22, 0.96), width_px: float = 1.15) -> void:
	_enemy_outline_enabled = enabled
	_enemy_outline_color = col
	_enemy_outline_width = clampf(width_px, 0.5, 5.0)
	if enabled and _enemy_outline_node == null:
		_enemy_outline_node = _EnemyOutlineUnderlay.new(self)
		_enemy_outline_node.z_index = -15
		_enemy_outline_node.material = _get_enemy_outline_material()
		add_child(_enemy_outline_node)
	if _enemy_outline_node != null:
		_enemy_outline_node.visible = enabled
		if enabled:
			_enemy_outline_node.queue_redraw()


class _EnemyOutlineUnderlay extends Node2D:
	const DIRS: Array[Vector2] = [
		Vector2(1.0, 0.0),
		Vector2(0.7071, 0.7071),
		Vector2(0.0, 1.0),
		Vector2(-0.7071, 0.7071),
		Vector2(-1.0, 0.0),
		Vector2(-0.7071, -0.7071),
		Vector2(0.0, -1.0),
		Vector2(0.7071, -0.7071)
	]

	const CARDINAL_DIRS: Array[Vector2] = [
		Vector2(1.0, 0.0),
		Vector2(0.0, 1.0),
		Vector2(-1.0, 0.0),
		Vector2(0.0, -1.0)
	]

	var _rig: ModularCharacter = null

	func _init(rig: ModularCharacter = null) -> void:
		_rig = rig

	func _draw() -> void:
		if _rig == null or not is_instance_valid(_rig) or not _rig._enemy_outline_enabled or _rig._is_offscreen:
			return
		var col: Color = _rig._enemy_outline_color
		var w_px: float = _rig._enemy_outline_width
		var use_dirs: Array[Vector2] = CARDINAL_DIRS if (OS.has_feature("mobile") or OS.get_name() == "Android") else DIRS
		# Draw all directions of each part back-to-back so Godot batches the same texture into 1 draw call
		_draw_anim_part_batched(_rig._anim_legs, use_dirs, w_px, col)
		_draw_anim_part_batched(_rig._anim_torso, use_dirs, w_px, col)
		if _rig._head_baked and _rig._sprite_baked_head != null:
			_draw_sprite_part_batched(_rig._sprite_baked_head, use_dirs, w_px, col)
		else:
			_draw_anim_part_batched(_rig._anim_head, use_dirs, w_px, col)
			_draw_sprite_part_batched(_rig._sprite_gear, use_dirs, w_px, col)
			_draw_sprite_part_batched(_rig._sprite_face_acc, use_dirs, w_px, col)
		_draw_sprite_part_batched(_rig._sprite_back, use_dirs, w_px, col)
		_draw_sprite_part_batched(_rig._sprite_hands, use_dirs, w_px, col)
		_draw_sprite_part_batched(_rig._sprite_hand_far, use_dirs, w_px, col)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	func _draw_anim_part_batched(anim: AnimatedSprite2D, dirs: Array[Vector2], w_px: float, col: Color) -> void:
		if anim == null or not is_instance_valid(anim) or not anim.visible or anim.sprite_frames == null:
			return
		var tex: Texture2D = anim.sprite_frames.get_frame_texture(anim.animation, anim.frame)
		if tex == null:
			return
		var sz: Vector2 = tex.get_size()
		var rect := Rect2(-sz * 0.5, sz)
		var rot: float = anim.rotation
		var base_center: Vector2 = anim.position + (anim.offset * anim.scale).rotated(rot)
		var sc := Vector2(-anim.scale.x if anim.flip_h else anim.scale.x, -anim.scale.y if anim.flip_v else anim.scale.y)
		for d in dirs:
			draw_set_transform(base_center + d * w_px, rot, sc)
			draw_texture_rect(tex, rect, false, col)

	func _draw_sprite_part_batched(spr: Sprite2D, dirs: Array[Vector2], w_px: float, col: Color) -> void:
		if spr == null or not is_instance_valid(spr) or not spr.visible or spr.texture == null:
			return
		var tex: Texture2D = spr.texture
		var src_rect: Rect2
		if spr.region_enabled:
			src_rect = spr.region_rect
		elif spr.hframes > 1 or spr.vframes > 1:
			var hf: int = maxi(spr.hframes, 1)
			var vf: int = maxi(spr.vframes, 1)
			var fw: float = float(tex.get_width()) / float(hf)
			var fh: float = float(tex.get_height()) / float(vf)
			var fx: int = spr.frame % hf
			var fy: int = int(spr.frame / hf)
			src_rect = Rect2(float(fx) * fw, float(fy) * fh, fw, fh)
		else:
			src_rect = Rect2(Vector2.ZERO, tex.get_size())
		var sz: Vector2 = src_rect.size
		if sz.x <= 0.0 or sz.y <= 0.0:
			return
		var dst_rect := Rect2(-sz * 0.5, sz)
		var rot: float = spr.rotation
		var base_center: Vector2 = spr.position + (spr.offset * spr.scale).rotated(rot)
		var sc := Vector2(-spr.scale.x if spr.flip_h else spr.scale.x, -spr.scale.y if spr.flip_v else spr.scale.y)
		for d in dirs:
			draw_set_transform(base_center + d * w_px, rot, sc)
			draw_texture_rect_region(tex, dst_rect, src_rect, col)
