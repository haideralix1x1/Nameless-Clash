class_name WeaponData
extends Resource

@export var id: int = 0
@export var code_name: String = "ak47"
@export var display_name: String = "AK-47"
@export var category: String = "Assault Rifle"
@export var description: String = ""
@export var damage: int = 24
@export var fire_interval: float = 0.135
@export var burst_count: int = 1
@export var burst_interval: float = 0.058
@export var mag_size: int = 30
@export var initial_reserve: int = -1
@export var reload_time: float = 1.5
@export var single_shell_reload: bool = false
@export var gravity_scale: float = 0.0
@export var is_suppressed: bool = false
@export var recoil_impulse: float = 55.0
@export var vertical_recoil_bias: float = 0.035
@export var bullet_speed: float = 1280.0
@export var spread_deg: float = 2.8
@export var pellet_count: int = 1
@export var bullet_range: float = 0.0
@export var damage_falloff_start: float = 9999.0

const WEAPON_RANGES_PATH: String = "res://assets/data/weapon_ranges.json"
const USER_WEAPON_RANGES_PATH: String = "user://weapon_ranges.json"
const WEAPON_STATS_PATH: String = "res://assets/data/weapon_stats.json"
const USER_WEAPON_STATS_PATH: String = "user://weapon_stats.json"
const WEAPON_MUZZLES_PATH: String = "res://assets/data/weapon_muzzles.json"
const USER_WEAPON_MUZZLES_PATH: String = "user://weapon_muzzles.json"
const TEX_SELECTION_SHEET: Texture2D = preload("res://assets/sprites/weapons_selection_sheet.png")
const TEX_FLOOR_SHEET: Texture2D = preload("res://assets/sprites/weapons_floor_sheet.png")
const TEX_AGENT_SHEET: Texture2D = preload("res://assets/sprites/weapons_agent_sheet.png")
const TEX_BOMBS_SHEET: Texture2D = preload("res://assets/sprites/bombs_sheet.png")
const SELECTION_COLS: int = 15
const SELECTION_ROWS: int = 10
const FLOOR_COLS: int = 8
const AGENT_COLS: int = 14
const BOMB_COLS: int = 5

const BOMB_COL_BY_TYPE: Dictionary = {
	"frag": 0,
	"sticky": 1,
	"time": 2,
	"mine": 3,
	"cluster": 4
}

const SELECTION_COL_BY_ID: Dictionary = {
	0: 0, 1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, 7: 7, 8: 8, 9: 9, 10: 10,
	14: 2,
	18: 11, 20: 13, 23: 14, 24: 12
}
const FLOOR_COL_BY_ID: Dictionary = {
	11: 0, 13: 1, 15: 2, 16: 3, 17: 4, 22: 5, 12: 6, 19: 7
}
const AGENT_COL_BY_STYLE: Dictionary = {
	"scythe": 0,
	"magma_hammer": 1,
	"bow": 2,
	"orc_axe": 3,
	"boxing_glove": 4,
	"yagami_katana": 5,
	"rook_frost_blade": 6,
	"afera_spear": 7,
	"bruski_revolver": 8,
	"stone_hammer": 9,
	"gun": 10,
	"viper_staff": 11,
	"soulless_sword": 12,
	"bone_gun": 13
}
const TEX_GRIMHARE_CLAW: Texture2D = preload("res://assets/sprites/grimhare_claw.png")
static var _akuza_spear_tex: Texture2D = null

static func get_akuza_spear_tex() -> Texture2D:
	if _akuza_spear_tex != null:
		return _akuza_spear_tex
	var p := "res://assets/sprites/akuza_dragon_spear.png"
	if ResourceLoader.exists(p):
		_akuza_spear_tex = load(p) as Texture2D
	if _akuza_spear_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img != null and not img.is_empty():
			_akuza_spear_tex = ImageTexture.create_from_image(img)
	return _akuza_spear_tex

static var _micky_boomerang_tex: Texture2D = null

static func get_micky_boomerang_tex() -> Texture2D:
	if _micky_boomerang_tex != null:
		return _micky_boomerang_tex
	var p := "res://assets/sprites/micky_boomerang.png"
	if ResourceLoader.exists(p):
		_micky_boomerang_tex = load(p) as Texture2D
	if _micky_boomerang_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img != null and not img.is_empty():
			_micky_boomerang_tex = ImageTexture.create_from_image(img)
	return _micky_boomerang_tex


static var _warlord_knife_tex: Texture2D = null

static func get_warlord_knife_tex() -> Texture2D:
	if _warlord_knife_tex != null:
		return _warlord_knife_tex
	var p := "res://assets/sprites/warlord_knife.png"
	if ResourceLoader.exists(p):
		_warlord_knife_tex = load(p) as Texture2D
	if _warlord_knife_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img != null and not img.is_empty():
			_warlord_knife_tex = ImageTexture.create_from_image(img)
	return _warlord_knife_tex


static var _zombie_claw_tex: Texture2D = null

static func get_zombie_claw_tex() -> Texture2D:
	if _zombie_claw_tex != null:
		return _zombie_claw_tex
	var p := "res://assets/sprites/zombie_claw.png"
	if ResourceLoader.exists(p):
		_zombie_claw_tex = load(p) as Texture2D
	if _zombie_claw_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img != null and not img.is_empty():
			_zombie_claw_tex = ImageTexture.create_from_image(img)
	return _zombie_claw_tex


static var _draken_staff_tex: Texture2D = null

static func get_draken_staff_tex() -> Texture2D:
	if _draken_staff_tex != null:
		return _draken_staff_tex
	var p := "res://assets/sprites/draken_staff.png"
	if ResourceLoader.exists(p):
		_draken_staff_tex = load(p) as Texture2D
	if _draken_staff_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img != null and not img.is_empty():
			_draken_staff_tex = ImageTexture.create_from_image(img)
	return _draken_staff_tex


static var _pharaoh_khopesh_tex: Texture2D = null

static func get_pharaoh_khopesh_tex() -> Texture2D:
	if _pharaoh_khopesh_tex != null:
		return _pharaoh_khopesh_tex
	var p := "res://assets/sprites/pharaoh_khopesh.png"
	if ResourceLoader.exists(p):
		_pharaoh_khopesh_tex = load(p) as Texture2D
	if _pharaoh_khopesh_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img != null and not img.is_empty():
			_pharaoh_khopesh_tex = ImageTexture.create_from_image(img)
	return _pharaoh_khopesh_tex


static var _nyx_spiked_bat_tex: Texture2D = null

static func get_nyx_spiked_bat_tex() -> Texture2D:
	if _nyx_spiked_bat_tex != null:
		return _nyx_spiked_bat_tex
	var p := "res://assets/sprites/nyx_spiked_bat.png"
	if ResourceLoader.exists(p):
		_nyx_spiked_bat_tex = load(p) as Texture2D
	if _nyx_spiked_bat_tex == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(p))
		if img != null and not img.is_empty():
			_nyx_spiked_bat_tex = ImageTexture.create_from_image(img)
	return _nyx_spiked_bat_tex


## Fist-type melee styles: hidden until a punch, then jab forward.
static func is_fist_style(style_name: String) -> bool:
	return style_name == "boxing_glove" or style_name == "grimhare_hand" or style_name == "zombie_claw"


static func get_weapon_sprite_spec(weapon_id: int, skin_id: int = 0) -> Dictionary:
	if FLOOR_COL_BY_ID.has(weapon_id):
		var fc: int = int(FLOOR_COL_BY_ID[weapon_id])
		return {
			"tex": TEX_FLOOR_SHEET,
			"hframes": FLOOR_COLS,
			"vframes": 1,
			"frame": fc,
			"region": Rect2(fc * 256.0, 0.0, 256.0, 128.0)
		}
	var sc: int = int(SELECTION_COL_BY_ID.get(weapon_id, clampi(weapon_id, 0, SELECTION_COLS - 1)))
	var row: int = clampi(skin_id, 0, SELECTION_ROWS - 1)
	return {
		"tex": TEX_SELECTION_SHEET,
		"hframes": SELECTION_COLS,
		"vframes": SELECTION_ROWS,
		"frame": row * SELECTION_COLS + sc,
		"region": Rect2(sc * 256.0, row * 128.0, 256.0, 128.0)
	}


static func get_weapon_atlas_texture(weapon_id: int, skin_id: int = 0) -> AtlasTexture:
	var spec: Dictionary = get_weapon_sprite_spec(weapon_id, skin_id)
	var at := AtlasTexture.new()
	at.atlas = spec["tex"] as Texture2D
	at.region = spec["region"] as Rect2
	return at


static func get_agent_weapon_region(style_name: String) -> Rect2:
	var col: int = int(AGENT_COL_BY_STYLE.get(style_name, -1))
	if col < 0:
		return Rect2()
	return Rect2(col * 256.0, 0.0, 256.0, 128.0)


static func get_bomb_region(bomb_type: String) -> Rect2:
	var col: int = clampi(int(BOMB_COL_BY_TYPE.get(bomb_type, 0)), 0, BOMB_COLS - 1)
	return Rect2(float(col) * 128.0, 0.0, 128.0, 128.0)


static func get_bomb_atlas_texture(bomb_type: String) -> AtlasTexture:
	var at := AtlasTexture.new()
	at.atlas = TEX_BOMBS_SHEET
	at.region = get_bomb_region(bomb_type)
	return at
static var _range_cache_loaded: bool = false
static var _range_cache: Dictionary = {}
static var _stats_cache_loaded: bool = false
static var _stats_cache: Dictionary = {}
static var _muzzle_cache_loaded: bool = false
static var _muzzle_cache: Dictionary = {}


static func load_weapon_muzzles() -> Dictionary:
	if _muzzle_cache_loaded:
		return _muzzle_cache
	_muzzle_cache_loaded = true
	_muzzle_cache = {}
	var muzzle_paths: Array[String] = [WEAPON_MUZZLES_PATH]
	if OS.has_feature("editor"):
		muzzle_paths.append(USER_WEAPON_MUZZLES_PATH)
	for path in muzzle_paths:
		if not FileAccess.file_exists(path):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			var d: Dictionary = parsed as Dictionary
			for k in d.keys():
				if d[k] is Dictionary:
					var entry: Dictionary = d[k] as Dictionary
					if entry.has("x") and entry.has("y"):
						_muzzle_cache[str(k)] = {"x": float(entry["x"]), "y": float(entry["y"])}
	return _muzzle_cache


static func reload_weapon_muzzles() -> void:
	_muzzle_cache_loaded = false
	load_weapon_muzzles()


static func get_weapon_muzzle_override(weapon_id: int) -> Dictionary:
	var cache: Dictionary = load_weapon_muzzles()
	var k := str(weapon_id)
	if cache.has(k) and cache[k] is Dictionary:
		return cache[k] as Dictionary
	return {}


static func save_weapon_muzzles(data: Dictionary, save_to_project: bool = true) -> bool:
	if not OS.has_feature("editor"):
		return false
	var clean: Dictionary = {}
	for k in data.keys():
		if data[k] is Dictionary:
			var entry: Dictionary = data[k] as Dictionary
			if entry.has("x") and entry.has("y"):
				clean[str(k)] = {
					"x": snappedf(float(entry["x"]), 0.1),
					"y": snappedf(float(entry["y"]), 0.1)
				}
	_muzzle_cache = clean.duplicate(true)
	_muzzle_cache_loaded = true
	var txt: String = JSON.stringify(clean, "\t")
	var ok_any: bool = false
	var uf := FileAccess.open(USER_WEAPON_MUZZLES_PATH, FileAccess.WRITE)
	if uf != null:
		uf.store_string(txt)
		uf.close()
		ok_any = true
	if save_to_project:
		var abs_path: String = ProjectSettings.globalize_path(WEAPON_MUZZLES_PATH)
		var pf := FileAccess.open(abs_path, FileAccess.WRITE)
		if pf != null:
			pf.store_string(txt)
			pf.close()
			ok_any = true
	return ok_any
@export var min_damage_ratio: float = 1.0
@export var move_speed_multiplier: float = 1.0
@export var scope_zoom: float = 1.05
@export var max_zoom_level: int = 2
@export var has_backblast: bool = false
@export var has_accessory_rail: bool = false
@export var unlimited_reserve: bool = false
@export var supports_dual_wield: bool = false
@export var is_laser: bool = false
@export var is_explosive: bool = false
@export var is_homing: bool = false
@export var custom_visual_style: String = "bullet"
@export var custom_lifetime: float = 1.6
@export var stun_duration: float = 0.0
@export var explosion_radius: float = 0.0
@export var muzzle_flash_scale: float = 1.0
@export var bullet_color: Color = Color(1.0, 0.85, 0.25)
@export var sound_path: String = "res://assets/audio/shoot_ak47.wav"
@export var reload_sound_path: String = ""
@export var sprite_frame: int = 0

const RESOURCE_PATHS: Array[String] = [
	"res://assets/weapons/weapon_0_ak47.tres",
	"res://assets/weapons/weapon_1_m4a1.tres",
	"res://assets/weapons/weapon_2_scarh.tres",
	"res://assets/weapons/weapon_3_mp5.tres",
	"res://assets/weapons/weapon_4_vector.tres",
	"res://assets/weapons/weapon_5_spas12.tres",
	"res://assets/weapons/weapon_6_remington870.tres",
	"res://assets/weapons/weapon_7_awm.tres",
	"res://assets/weapons/weapon_8_svd.tres",
	"res://assets/weapons/weapon_9_glock17.tres",
	"res://assets/weapons/weapon_10_rpg7.tres"
]

const WEAPON_CATEGORY_GROUPS: Array[Dictionary] = [
	{"key": "rifles",     "label": "RIFLES",          "color": Color(0.45, 0.90, 0.56), "ids": [0, 1, 2, 23, 24, 22]},
	{"key": "smgs",       "label": "SMGS",            "color": Color(0.95, 0.72, 0.32), "ids": [3, 4]},
	{"key": "shotguns",   "label": "SHOTGUNS",        "color": Color(0.84, 0.54, 1.00), "ids": [5, 6]},
	{"key": "snipers",    "label": "SNIPERS",         "color": Color(0.42, 0.84, 1.00), "ids": [7, 8]},
	{"key": "pistols",    "label": "PISTOLS",         "color": Color(0.76, 0.86, 0.96), "ids": [9, 20]},
	{"key": "explosives", "label": "EXPLOSIVES",      "color": Color(1.00, 0.48, 0.42), "ids": [10, 18, 12]},
	{"key": "special",    "label": "SPECIAL / FLOOR", "color": Color(0.98, 0.84, 0.36), "ids": [17, 11, 13, 15, 16, 19, 14]}
]


static func get_weapon_category_groups(filter_ids: Array = []) -> Array[Dictionary]:
	var use_filter: bool = not filter_ids.is_empty()
	var seen: Dictionary = {}
	var out: Array[Dictionary] = []
	for grp in WEAPON_CATEGORY_GROUPS:
		var kept: Array[int] = []
		for wid_v in (grp["ids"] as Array):
			var wid: int = int(wid_v)
			if is_weapon_removed(wid):
				continue
			if use_filter and not filter_ids.has(wid):
				continue
			kept.append(wid)
			seen[wid] = true
		if not kept.is_empty():
			out.append({
				"key": str(grp["key"]),
				"label": str(grp["label"]),
				"color": grp["color"],
				"ids": kept
			})
	var extra: Array[int] = []
	var pool: Array = []
	if use_filter:
		pool = filter_ids
	else:
		pool = range(get_total_weapon_count())
	for wid_v in pool:
		var wid: int = int(wid_v)
		if is_weapon_removed(wid) or seen.has(wid):
			continue
		seen[wid] = true
		extra.append(wid)
	if not extra.is_empty():
		out.append({
			"key": "other",
			"label": "OTHER",
			"color": Color(0.75, 0.82, 0.90),
			"ids": extra
		})
	return out


static func get_weapon_category_label(weapon_id: int) -> String:
	for grp in WEAPON_CATEGORY_GROUPS:
		if (grp["ids"] as Array).has(weapon_id):
			return str(grp["label"])
	return "OTHER"


static func get_weapon_category_color(weapon_id: int) -> Color:
	for grp in WEAPON_CATEGORY_GROUPS:
		if (grp["ids"] as Array).has(weapon_id):
			return grp["color"] as Color
	return Color(0.75, 0.82, 0.90)


const GUN_PRESETS: Array[Dictionary] = [
	{
		"name": "Assault Specialist",
		"primary": 0,
		"secondary": 9,
		"bombs": 3,
		"bomb_type": "frag",
		"shield_tier": "medium",
		"shield_hp": 50,
		"helmet_tier": "medium",
		"helmet_hp": 30,
		"helmet_reduce": 0.25,
		"desc": "AK47 + Glock 21 + 3 Frag • Med Shield & Helmet",
		"accent": "green"
	},
	{
		"name": "Tactical Burst",
		"primary": 1,
		"secondary": 20,
		"bombs": 3,
		"bomb_type": "time",
		"shield_tier": "light",
		"shield_hp": 35,
		"helmet_tier": "medium",
		"helmet_hp": 30,
		"helmet_reduce": 0.25,
		"desc": "M16A4 (4-Burst) + Suppressed Pistol + 3 Time • Light Shield / Med Helmet",
		"accent": "blue"
	},
	{
		"name": "Heavy Striker",
		"primary": 2,
		"secondary": 4,
		"bombs": 3,
		"bomb_type": "cluster",
		"shield_tier": "medium",
		"shield_hp": 50,
		"helmet_tier": "light",
		"helmet_hp": 20,
		"helmet_reduce": 0.15,
		"desc": "SCAR-L + Uzi + 3 Cluster • Med Shield / Light Helmet",
		"accent": "orange"
	},
	{
		"name": "M416 Commando",
		"primary": 23,
		"secondary": 20,
		"bombs": 3,
		"bomb_type": "frag",
		"shield_tier": "light",
		"shield_hp": 35,
		"helmet_tier": "medium",
		"helmet_hp": 30,
		"helmet_reduce": 0.25,
		"desc": "M416 + Suppressed Pistol + 3 Frag • Light Shield / Med Helmet",
		"accent": "blue"
	},
	{
		"name": "G3 Vanguard",
		"primary": 24,
		"secondary": 9,
		"bombs": 3,
		"bomb_type": "frag",
		"shield_tier": "medium",
		"shield_hp": 50,
		"helmet_tier": "medium",
		"helmet_hp": 30,
		"helmet_reduce": 0.25,
		"desc": "G3 + Glock 21 + 3 Frag • Med Shield & Helmet",
		"accent": "green"
	},
	{
		"name": "Breacher CQB",
		"primary": 3,
		"secondary": 4,
		"bombs": 3,
		"bomb_type": "sticky",
		"shield_tier": "heavy",
		"shield_hp": 80,
		"helmet_tier": "heavy",
		"helmet_hp": 50,
		"helmet_reduce": 0.35,
		"desc": "SMG + Uzi + 3 Sticky • Heavy Shield & Helmet",
		"accent": "purple"
	},
	{
		"name": "Shotgun Rusher",
		"primary": 5,
		"secondary": 9,
		"bombs": 3,
		"bomb_type": "frag",
		"shield_tier": "heavy",
		"shield_hp": 70,
		"helmet_tier": "medium",
		"helmet_hp": 30,
		"helmet_reduce": 0.25,
		"desc": "Shotgun + Glock 21 + 3 Frag • Heavy Shield / Med Helmet",
		"accent": "purple"
	},
	{
		"name": "Pump Action",
		"primary": 6,
		"secondary": 4,
		"bombs": 3,
		"bomb_type": "sticky",
		"shield_tier": "heavy",
		"shield_hp": 75,
		"helmet_tier": "medium",
		"helmet_hp": 35,
		"helmet_reduce": 0.25,
		"desc": "Pump Shotgun + Uzi + 3 Sticky • Heavy Shield / Med Helmet",
		"accent": "orange"
	},
	{
		"name": "Sniper Recon",
		"primary": 7,
		"secondary": 8,
		"bombs": 3,
		"bomb_type": "mine",
		"shield_tier": "light",
		"shield_hp": 25,
		"helmet_tier": "light",
		"helmet_hp": 20,
		"helmet_reduce": 0.15,
		"desc": "Sniper + Auto Sniper + 3 Mine • Light Shield & Helmet",
		"accent": "sky"
	},
	{
		"name": "Demolitionist",
		"primary": 10,
		"secondary": 9,
		"bombs": 4,
		"bomb_type": "cluster",
		"shield_tier": "heavy",
		"shield_hp": 70,
		"helmet_tier": "light",
		"helmet_hp": 20,
		"helmet_reduce": 0.15,
		"desc": "RPG 7 + Glock 21 + 4 Cluster • Heavy Shield / Light Helmet",
		"accent": "red"
	},
	{
		"name": "Tactical Disruptor",
		"primary": 18,
		"secondary": 20,
		"bombs": 2,
		"bomb_type": "frag",
		"shield_tier": "medium",
		"shield_hp": 50,
		"helmet_tier": "medium",
		"helmet_hp": 30,
		"helmet_reduce": 0.25,
		"desc": "Nade Gun (3/3) + Suppressed Pistol + 2 Frag • Med Shield & Helmet",
		"accent": "sky"
	}
]


static func _get_network_manager() -> Node:
	var ml: MainLoop = Engine.get_main_loop()
	if ml is SceneTree:
		return (ml as SceneTree).root.get_node_or_null("NetworkManager")
	return null


## Weapons fully removed from the game (Black Shotgun = 21). Old saves are remapped via sanitize_weapon_id().
const REMOVED_WEAPON_IDS: Array[int] = [21]


static func is_weapon_removed(weapon_id: int) -> bool:
	return REMOVED_WEAPON_IDS.has(weapon_id)


static func is_weapon_allowed(weapon_id: int) -> bool:
	if weapon_id == 14 or is_weapon_removed(weapon_id):
		return false
	var nm: Node = _get_network_manager()
	if nm == null:
		return true
	if bool(nm.get("only_pistols")):
		return weapon_id == 9
	var rw = nm.get("restricted_weapons")
	if rw is Array and rw.has(weapon_id):
		return false
	if not bool(nm.get("allow_shotguns")) and (weapon_id == 5 or weapon_id == 6):
		return false
	if not bool(nm.get("allow_snipers")) and (weapon_id == 7 or weapon_id == 8):
		return false
	if not bool(nm.get("allow_explosives")) and weapon_id == 10:
		return false
	return true


static func get_allowed_weapon_ids() -> Array[int]:
	var out: Array[int] = []
	for i in range(RESOURCE_PATHS.size()):
		if is_weapon_allowed(i):
			out.append(i)
	if out.is_empty():
		out.append(9)
	return out


static func sanitize_weapon_id(weapon_id: int) -> int:
	if weapon_id == 14:
		return 11
	if weapon_id == 21:
		return 5 if is_weapon_allowed(5) else 9
	if weapon_id >= 11 and weapon_id <= 24:
		var nm: Node = _get_network_manager()
		if (weapon_id == 12 or weapon_id == 18) and nm != null and not bool(nm.get("allow_explosives")):
			return 11
		return weapon_id
	var idx: int = wrapi(weapon_id, 0, RESOURCE_PATHS.size())
	if is_weapon_allowed(idx):
		return idx
	var allowed: Array[int] = get_allowed_weapon_ids()
	return allowed[0]


static func get_pickup_weapon_ids() -> Array[int]:
	return [11, 13, 15, 16, 19]


static func get_effective_preset(preset_idx: int) -> Dictionary:
	var idx: int = clampi(preset_idx, 0, GUN_PRESETS.size() - 1)
	var d: Dictionary = GUN_PRESETS[idx].duplicate(true)
	var orig_pri: int = int(d["primary"])
	var orig_sec: int = int(d["secondary"])
	var pri: int = sanitize_weapon_id(orig_pri)
	var sec: int = orig_sec
	if not is_weapon_allowed(sec):
		sec = 9 if is_weapon_allowed(9) else sanitize_weapon_id(orig_sec)
	d["primary"] = pri
	d["secondary"] = sec

	var nm: Node = _get_network_manager()
	var bombs_allowed: bool = true if nm == null else bool(nm.get("allow_explosives"))
	if not bombs_allowed:
		d["bombs"] = 0

	var w_pri: WeaponData = get_weapon(pri, 0, 0)
	var w_sec: WeaponData = get_weapon(sec, 0, 0)
	var b_count: int = int(d["bombs"])
	var b_label: String = "NO BOMBS" if b_count <= 0 else ("%d %s Bombs" % [b_count, str(d["bomb_type"]).capitalize()])
	var rule_tag: String = " [FILTERED]" if (pri != orig_pri or sec != orig_sec or not bombs_allowed) else ""
	d["effective_desc"] = "%s + %s + %s%s" % [w_pri.display_name, w_sec.display_name, b_label, rule_tag]
	return d


static func get_builtin_default_ranges() -> Dictionary:
	return {
		"0": 860.0, "1": 940.0, "2": 960.0, "3": 560.0, "4": 500.0,
		"5": 340.0, "6": 360.0, "7": 1500.0, "8": 1350.0, "9": 620.0,
		"10": 1100.0, "11": 280.0, "12": 1250.0, "13": 1050.0,
		"14": 820.0, "15": 950.0, "16": 750.0, "17": 860.0,
		"18": 820.0, "19": 580.0, "20": 680.0, "21": 380.0, "22": 920.0, "23": 950.0, "24": 1120.0,
	}


static func load_weapon_ranges_dict() -> Dictionary:
	if _range_cache_loaded and not _range_cache.is_empty():
		return _range_cache.duplicate()
	var out: Dictionary = get_builtin_default_ranges()
	var range_paths: Array[String] = [WEAPON_RANGES_PATH]
	if OS.has_feature("editor"):
		range_paths.append(USER_WEAPON_RANGES_PATH)
	for path in range_paths:
		if FileAccess.file_exists(path):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if parsed is Dictionary:
				for k in (parsed as Dictionary).keys():
					out[str(k)] = clampf(float((parsed as Dictionary)[k]), 80.0, 4000.0)
	_range_cache = out.duplicate()
	_range_cache_loaded = true
	return out


static func reload_weapon_ranges() -> void:
	_range_cache_loaded = false
	_range_cache.clear()
	load_weapon_ranges_dict()


static func load_weapon_stats_dict() -> Dictionary:
	if _stats_cache_loaded:
		return _stats_cache.duplicate(true)
	var out: Dictionary = {}
	var stats_paths: Array[String] = [WEAPON_STATS_PATH]
	if OS.has_feature("editor"):
		stats_paths.append(USER_WEAPON_STATS_PATH)
	for path in stats_paths:
		if FileAccess.file_exists(path):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if parsed is Dictionary:
				for k in (parsed as Dictionary).keys():
					var v: Variant = (parsed as Dictionary)[k]
					if v is Dictionary:
						out[str(k)] = (v as Dictionary).duplicate(true)
	_stats_cache = out.duplicate(true)
	_stats_cache_loaded = true
	return out


static func reload_weapon_stats() -> void:
	_stats_cache_loaded = false
	_stats_cache.clear()
	load_weapon_stats_dict()
	reload_weapon_ranges()


static func get_total_weapon_count() -> int:
	return 25


static func get_base_weapon(weapon_id: int) -> WeaponData:
	var ranges: Dictionary = get_builtin_default_ranges()
	if weapon_id >= 11 and weapon_id <= 24:
		var sw: WeaponData = _get_special_weapon(weapon_id)
		sw.bullet_range = float(ranges.get(str(weapon_id), sw.bullet_range if sw.bullet_range > 0.0 else 800.0))
		return sw
	var idx: int = clampi(weapon_id, 0, RESOURCE_PATHS.size() - 1)
	var base: WeaponData = load(RESOURCE_PATHS[idx]) as WeaponData
	var w: WeaponData = (base.duplicate() as WeaponData) if base != null else _fallback_weapon(idx)
	w.bullet_range = float(ranges.get(str(idx), w.bullet_range if w.bullet_range > 0.0 else 860.0))
	return w


static func _apply_stat_overrides(w: WeaponData, key: String, ranges: Dictionary, stats: Dictionary) -> void:
	w.bullet_range = float(ranges.get(key, w.bullet_range if w.bullet_range > 0.0 else 860.0))
	if stats.has(key) and stats[key] is Dictionary:
		var sd: Dictionary = stats[key] as Dictionary
		if sd.has("bullet_range"): w.bullet_range = maxf(float(sd["bullet_range"]), 40.0)
		if sd.has("damage"): w.damage = maxi(1, int(sd["damage"]))
		if sd.has("fire_interval"): w.fire_interval = maxf(float(sd["fire_interval"]), 0.01)
		if sd.has("spread_deg"): w.spread_deg = maxf(float(sd["spread_deg"]), 0.0)
		if sd.has("bullet_speed"): w.bullet_speed = maxf(float(sd["bullet_speed"]), 50.0)
		if sd.has("mag_size"): w.mag_size = maxi(1, int(sd["mag_size"]))
		if sd.has("reload_time"): w.reload_time = maxf(float(sd["reload_time"]), 0.05)
		if sd.has("recoil_impulse"): w.recoil_impulse = maxf(float(sd["recoil_impulse"]), 0.0)
		if sd.has("pellet_count"): w.pellet_count = maxi(1, int(sd["pellet_count"]))


static func get_weapon(weapon_id: int, skin_id: int = 0, rail_mod: int = 0) -> WeaponData:
	var ranges: Dictionary = load_weapon_ranges_dict()
	var stats: Dictionary = load_weapon_stats_dict()
	if weapon_id >= 11 and weapon_id <= 24:
		var sw: WeaponData = _get_special_weapon(weapon_id)
		_apply_stat_overrides(sw, str(weapon_id), ranges, stats)
		return sw
	var idx: int = clampi(weapon_id, 0, RESOURCE_PATHS.size() - 1)
	var base: WeaponData = load(RESOURCE_PATHS[idx]) as WeaponData
	var w: WeaponData = (base.duplicate() as WeaponData) if base != null else _fallback_weapon(idx)
	_apply_stat_overrides(w, str(idx), ranges, stats)

	if w.has_accessory_rail:
		if rail_mod == 1:
			# Suppressor attachment: tighter spread, smaller muzzle flash, quieter tone
			w.spread_deg *= 0.72
			w.muzzle_flash_scale = 0.35
			w.display_name = "M16A4 (Suppressed)"
		elif rail_mod == 2:
			# Tactical Scope attachment: extended zoom & precision
			w.scope_zoom = 0.90
			w.spread_deg *= 0.65
			w.bullet_range += 120.0
			w.display_name = "M16A4 (Scoped)"

	if skin_id == 2:
		w.bullet_color = Color(0.15, 0.96, 1.0) if (w.id % 2 == 0) else Color(1.0, 0.32, 0.85)
	return w


static func get_weapon_count() -> int:
	return RESOURCE_PATHS.size()


static func _fallback_weapon(idx: int) -> WeaponData:
	var w := WeaponData.new()
	w.id = idx
	return w


static func _get_special_weapon(w_id: int) -> WeaponData:
	var w := WeaponData.new()
	w.id = w_id
	w.category = "Special"
	match w_id:
		11:
			w.code_name = "flamethrower"
			w.display_name = "Flamethrower"
			w.description = "Rapid fire stream! Pickup only."
			w.damage = 14
			w.fire_interval = 0.06
			w.mag_size = 60
			w.reload_time = 2.0
			w.recoil_impulse = 30.0
			w.bullet_speed = 620.0
			w.spread_deg = 8.0
			w.max_zoom_level = 2
			w.bullet_color = Color(1.0, 0.44, 0.12)
			w.custom_visual_style = "fireball"
			w.custom_lifetime = 0.44
			w.sound_path = "res://assets/audio/shoot_shotgun.wav"
			w.sprite_frame = 10
		12:
			w.code_name = "homing_rpg"
			w.display_name = "Follow Rocket"
			w.description = "Homing missile that tracks enemies! Treasure Box exclusive."
			w.damage = 78
			w.fire_interval = 1.25
			w.mag_size = 1
			w.reload_time = 2.2
			w.recoil_impulse = 175.0
			w.bullet_speed = 460.0
			w.spread_deg = 1.5
			w.max_zoom_level = 4
			w.is_explosive = true
			w.is_homing = true
			w.has_backblast = true
			w.muzzle_flash_scale = 1.6
			w.explosion_radius = 145.0
			w.bullet_color = Color(1.0, 0.30, 0.22)
			w.custom_visual_style = "homing_rocket"
			w.custom_lifetime = 2.8
			w.sound_path = "res://assets/audio/RPG Launch.ogg"
			w.sprite_frame = 10
		13:
			w.code_name = "plasma_cannon"
			w.display_name = "Plasma Cannon"
			w.description = "High-energy plasma bolt! 50% damage + 0.5s stun. Pickup only."
			w.damage = 50
			w.stun_duration = 0.5
			w.damage_falloff_start = 9999.0
			w.min_damage_ratio = 1.0
			w.fire_interval = 0.36
			w.mag_size = 12
			w.reload_time = 1.6
			w.recoil_impulse = 95.0
			w.bullet_speed = 920.0
			w.spread_deg = 1.0
			w.max_zoom_level = 4
			w.is_laser = false
			w.bullet_color = Color(0.18, 0.72, 1.0)
			w.custom_visual_style = "plasma_ball"
			w.custom_lifetime = 1.4
			w.sound_path = "res://assets/audio/shoot_sniper.wav"
			w.sprite_frame = 2
		14:
			w.code_name = "minigun"
			w.display_name = "Minigun"
			w.description = "Extreme fire-rate rotary cannon! Pickup only."
			w.damage = 13
			w.fire_interval = 0.055
			w.mag_size = 100
			w.reload_time = 2.4
			w.recoil_impulse = 45.0
			w.bullet_speed = 1350.0
			w.spread_deg = 4.5
			w.max_zoom_level = 3
			w.move_speed_multiplier = 0.88
			w.bullet_color = Color(1.0, 0.88, 0.25)
			w.sound_path = "res://assets/audio/shoot_ak47.wav"
			w.sprite_frame = 2
		15:
			w.code_name = "hook_gun"
			w.display_name = "Hook Gun"
			w.description = "Grapple walls to zip there or hook enemies to drag them! Pickup only."
			w.damage = 10
			w.fire_interval = 0.85
			w.mag_size = 6
			w.reload_time = 1.6
			w.recoil_impulse = 40.0
			w.bullet_speed = 1180.0
			w.spread_deg = 0.5
			w.max_zoom_level = 3
			w.bullet_color = Color(0.95, 0.72, 0.24)
			w.custom_visual_style = "hook_gun_claw"
			w.custom_lifetime = 0.95
			w.sound_path = "res://assets/audio/jump.wav"
			w.sprite_frame = 2
		16:
			w.code_name = "bubble_gun"
			w.display_name = "Bubble Gun"
			w.description = "Trap enemies in a floating bubble for 10s until popped! Pickup only."
			w.damage = 5
			w.fire_interval = 0.90
			w.mag_size = 5
			w.reload_time = 1.8
			w.recoil_impulse = 55.0
			w.bullet_speed = 680.0
			w.spread_deg = 1.5
			w.max_zoom_level = 3
			w.bullet_color = Color(0.35, 0.92, 1.0)
			w.custom_visual_style = "bubble_trap_orb"
			w.custom_lifetime = 1.4
			w.sound_path = "res://assets/audio/pickup.wav"
			w.sprite_frame = 2
		17:
			w.code_name = "machine_gun"
			w.display_name = "Machine Gun"
			w.description = "100-round rapid-fire Machine Gun (100/100)! Treasure Box exclusive."
			w.damage = 14
			w.fire_interval = 0.055
			w.mag_size = 100
			w.reload_time = 2.2
			w.recoil_impulse = 42.0
			w.bullet_speed = 1280.0
			w.spread_deg = 4.0
			w.max_zoom_level = 3
			w.move_speed_multiplier = 0.90
			w.bullet_color = Color(1.0, 0.86, 0.30)
			w.sound_path = "res://assets/audio/shoot_ak47.wav"
			w.sprite_frame = 2
		18:
			w.code_name = "nade_gun"
			w.display_name = "Nade Gun"
			w.category = "Explosive"
			w.description = "Tactical grenade launcher carrying 3/3 lobbed explosive grenades."
			w.damage = 68
			w.fire_interval = 0.72
			w.mag_size = 3
			w.initial_reserve = -1
			w.reload_time = 1.85
			w.recoil_impulse = 110.0
			w.bullet_speed = 680.0
			w.spread_deg = 2.0
			w.gravity_scale = 0.65
			w.is_explosive = true
			w.explosion_radius = 128.0
			w.muzzle_flash_scale = 1.25
			w.max_zoom_level = 3
			w.bullet_color = Color(1.0, 0.50, 0.16)
			w.custom_visual_style = "nade_round"
			w.custom_lifetime = 2.2
			w.sound_path = "res://assets/audio/shoot_rpg.wav"
			w.sprite_frame = 10
		19:
			w.code_name = "stun_gun"
			w.display_name = "Stun Gun"
			w.category = "Tactical"
			w.description = "Electric taser pistol that stuns hit players for 4 seconds. Pickup only."
			w.damage = 12
			w.stun_duration = 4.0
			w.fire_interval = 0.65
			w.mag_size = 6
			w.reload_time = 1.35
			w.recoil_impulse = 20.0
			w.bullet_speed = 1180.0
			w.spread_deg = 1.2
			w.max_zoom_level = 2
			w.bullet_color = Color(0.24, 0.94, 1.0)
			w.custom_visual_style = "stun_bolt"
			w.custom_lifetime = 0.9
			w.sound_path = "res://assets/audio/pickup.wav"
			w.sprite_frame = 9
		20:
			w.code_name = "suppressed_pistol"
			w.display_name = "Suppressed Pistol"
			w.category = "Pistol"
			w.description = "Stealth silenced tactical pistol with tight precision and low recoil."
			w.damage = 22
			w.fire_interval = 0.17
			w.mag_size = 15
			w.reload_time = 1.15
			w.recoil_impulse = 18.0
			w.bullet_speed = 1360.0
			w.spread_deg = 1.0
			w.max_zoom_level = 2
			w.is_suppressed = true
			w.muzzle_flash_scale = 0.22
			w.bullet_color = Color(0.85, 0.94, 1.0)
			w.sound_path = "res://assets/audio/shoot_m4a1.wav"
			w.sprite_frame = 9
		22:
			w.code_name = "groza"
			w.display_name = "OTs-14 Groza"
			w.category = "Special"
			w.description = "Treasure Box exclusive! Uzi fire rate + AK47 damage with low recoil."
			w.damage = 28
			w.fire_interval = 0.068
			w.mag_size = 30
			w.initial_reserve = 120
			w.reload_time = 1.45
			w.recoil_impulse = 22.0
			w.vertical_recoil_bias = 0.012
			w.bullet_speed = 1420.0
			w.spread_deg = 1.8
			w.max_zoom_level = 4
			w.move_speed_multiplier = 1.02
			w.bullet_color = Color(1.0, 0.72, 0.22)
			w.sound_path = "res://assets/audio/shoot_ak47.wav"
			w.reload_sound_path = "res://assets/audio/reload_ak47.ogg"
			w.sprite_frame = 0
		23:
			w.code_name = "m416"
			w.display_name = "M416"
			w.category = "Assault Rifle"
			w.description = "Versatile full-auto 5.56 assault rifle with fast fire rate and ultra-stable recoil."
			w.damage = 21
			w.fire_interval = 0.086
			w.mag_size = 30
			w.initial_reserve = -1
			w.reload_time = 1.35
			w.recoil_impulse = 24.0
			w.vertical_recoil_bias = 0.012
			w.bullet_speed = 1440.0
			w.spread_deg = 1.5
			w.max_zoom_level = 4
			w.move_speed_multiplier = 1.02
			w.muzzle_flash_scale = 0.92
			w.bullet_color = Color(1.0, 0.88, 0.36)
			w.sound_path = "res://assets/audio/ARShot.ogg"
			w.reload_sound_path = "res://assets/audio/reload_ak47.ogg"
			w.sprite_frame = 1
		24:
			w.code_name = "g3"
			w.display_name = "G3"
			w.category = "Battle Rifle"
			w.description = "Hard-hitting 7.62 battle rifle with long reach, crisp accuracy, and punchy recoil."
			w.damage = 31
			w.fire_interval = 0.125
			w.mag_size = 20
			w.initial_reserve = -1
			w.reload_time = 1.65
			w.recoil_impulse = 56.0
			w.vertical_recoil_bias = 0.018
			w.bullet_speed = 1680.0
			w.spread_deg = 1.4
			w.max_zoom_level = 4
			w.move_speed_multiplier = 0.99
			w.muzzle_flash_scale = 1.05
			w.bullet_color = Color(1.0, 0.80, 0.28)
			w.sound_path = "res://assets/audio/shoot_ak47.ogg"
			w.reload_sound_path = "res://assets/audio/reload_ak47.ogg"
			w.sprite_frame = 2
	return w
