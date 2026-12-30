extends Node

signal player_list_updated
signal match_settings_updated
signal game_rules_updated
signal lan_servers_updated(servers: Array)
signal connection_succeeded
signal connection_failed(reason: String)
signal server_disconnected
signal match_started
signal killfeed_event(killer_name: String, victim_name: String, weapon_name: String, weapon_id: int, skin_key: String)
signal kill_scored(killer_id: int, victim_id: int)
signal chat_message_received(sender_name: String, message: String)
signal interactable_toggled(inter_idx: int, new_state: bool)
signal barrel_detonated(inter_idx: int, attacker_id: int, attacker_name: String, attacker_team: int)
signal crate_consumed(crate_idx: int, next_val: int)
signal ult_pickup_relocated(ult_idx: int, new_pos: Vector2)
signal mine_event(action: String, mine_id: int, pos: Vector2)
signal match_timer_updated(time_left: float)
signal match_ended(winner_text: String, rankings: Array)
signal combo_achieved(killer_id: int, killer_name: String, combo_count: int)
signal agent_draft_started
signal agent_draft_updated
signal gun_master_stage_changed(peer_id: int, stage_idx: int)
signal peer_pings_updated
signal initial_pickups_updated(sync_data: Array[Dictionary])

const GAME_PORT: int = 44334
const DISCOVERY_PORT: int = 44335
const MAX_CLIENTS: int = 10
const MAX_TOTAL_PLAYERS: int = 10
const MAX_BOTS: int = 9
const MIN_MATCH_MINUTES: int = 2
const MAX_MATCH_MINUTES: int = 20
const DEFAULT_MATCH_MINUTES: int = 5
const MATCH_TIMER_OPTIONS: Array[int] = [2, 5, 10, 15]
const CHASE_ELIM_TIMER_OPTIONS: Array[int] = [2, 5]
const COMBO_WINDOW_SEC: float = 5.0
const ECON_START_MONEY: int = 850
const TEAM_KILL_TARGET: int = 100
const GUN_MASTER_THROWABLES: int = -2
const GUN_MASTER_KNIFE: int = -3
# Set 1: Target Launcher -> Groza -> AK -> M416 -> M16A4 -> SMG -> Auto Sniper -> Sniper -> Shotgun -> Hook Gun -> Suppressed Pistol -> Stun Gun -> Nade Gun -> Knife (w/ Dash)
const GUN_MASTER_SET_1: Array[int] = [
	12, 22, 0, 23, 1, 3, 8, 7, 5, 15, 20, 19, 18, GUN_MASTER_KNIFE
]
# Set 2: RPG-7 -> Machine Gun -> SCAR-L -> G3 -> M16A4 -> Uzi -> Auto Sniper -> Sniper -> Pump Shotgun -> Flamethrower -> Plasma Gun -> Glock -> Suppressed Pistol -> Knife (w/ Dash)
const GUN_MASTER_SET_2: Array[int] = [
	10, 17, 2, 24, 1, 4, 8, 7, 6, 11, 13, 9, 20, GUN_MASTER_KNIFE
]
const ECON_KILL_REWARD: int = 200
const ECON_ASSIST_REWARD: int = 0
const ECON_DEATH_REWARD: int = 1800
const ECON_MAX_MONEY: int = 8000
const ECON_SHIELD_COST: int = 400
const ECON_SHIELD_HP: int = 50
const ECON_HELMET_COST: int = 350
const ECON_HELMET_HP: int = 35
const ECON_HELMET_REDUCE: float = 0.30

signal economy_money_changed(peer_id: int, new_money: int, delta: int, reason: String)
signal chase_state_updated()
signal chase_event(text: String, col: Color, subject_pid: int, actor_pid: int)
signal chase_reveal_started(reason: String)

var match_duration_minutes: int = DEFAULT_MATCH_MINUTES
var match_time_left: float = float(DEFAULT_MATCH_MINUTES * 60)
var match_over: bool = false
var match_in_progress: bool = false
var _timer_sync_accum: float = 0.0
var _chase_zone_last_phase: int = 0
const CHASE_ZONE_SHRINK_SEC: float = 18.0

const BASE_MAP_NAMES: Array[String] = [
	"Emerald Sanctuary",
	"Catacomb Vaults",
	"Vampire Sanctum",
	"Galaxy Rift",
	"Frost Outpost",
	"Black Hole",
	"Sandstone Caverns",
	"Gothic Caverns"
]
var MAP_NAMES: Array[String] = []

const MODE_NAMES: Array[String] = [
	"Free-For-All",
	"Team Match",
	"Agent Clash (FFA)",
	"Agent Clash (Teams)",
	"Chase",
	"Weapon Master"
]

const TEAM_COLORS: Array[Color] = [
	Color(0.24, 0.65, 1.0, 1.0),   # 0: Blue Team
	Color(1.0, 0.28, 0.28, 1.0),   # 1: Red Team
	Color(0.22, 0.88, 0.48, 1.0),  # 2: Emerald
	Color(1.0, 0.78, 0.16, 1.0),   # 3: Gold
	Color(0.75, 0.36, 1.0, 1.0),   # 4: Violet
	Color(1.0, 0.48, 0.14, 1.0),   # 5: Blaze Orange
	Color(0.20, 0.90, 0.90, 1.0),  # 6: Cyan
	Color(0.98, 0.42, 0.76, 1.0),  # 7: Pink
	Color(0.68, 0.96, 0.24, 1.0),  # 8: Lime
	Color(0.92, 0.92, 0.96, 1.0)   # 9: Silver
]

const TEAM_NAMES: Array[String] = [
	"Blue Team",
	"Red Team",
	"Emerald Team",
	"Gold Team",
	"Violet Team",
	"Orange Team",
	"Cyan Team",
	"Pink Team",
	"Lime Team",
	"Silver Team"
]

const BOT_DIFFICULTY_NAMES: Array[String] = [
	"Easy",
	"Mid",
	"Hard"
]

const TEST_BOT_BEHAVIORS: Array[String] = [
	"Still",
	"Move",
	"Fight"
]

var local_player_name: String = "Trooper"
var local_color_index: int = 0
var local_team: int = 0
var local_room_name: String = ""
var room_password: String = ""
var join_room_password: String = ""
var bot_count: int = 3
var bot_difficulty: int = 1      # 0 = Easy, 1 = Mid, 2 = Hard
var match_mode: int = 0         # 0 = Free-For-All, 1 = Red vs Blue
var selected_map_id: int = 0    # 0 = Emerald Sanctuary, 1 = Catacomb Vaults
var test_mode_enabled: bool = false
var test_bot_behavior: int = 0   # 0 = Still, 1 = Move, 2 = Fight
var test_timer_enabled: bool = false
var test_bot_count: int = 6      # 1..MAX_BOTS in Test/Practice Mode
var unique_agents: bool = true      # When true, all bots spawn as distinct agents (no duplicates, including local player)
var practice_shooting_range: bool = false

# Custom Game Rules / Mutators
var unlimited_jetpack: bool = false
var unlimited_abilities_practice: bool = true
var chase_elimination: bool = true
var chase_next_chaser_id: int = 0   # 0 = Random, otherwise chosen peer_id for next Chase round
var chase_chaser_id: int = 0
var chase_scores: Dictionary = {}
var chase_caught_order: Array[int] = []
var chase_chaser_won: bool = false
var chase_winner_chaser_id: int = 0
var chase_reveal_active: bool = false
var chase_use_rematch_roster: bool = false
var chase_rematch_roster: Array[Dictionary] = []
var chase_rematch_local_agent: int = -1
var gravity_scale: float = 1.0
var jet_speed_scale: float = 0.5
var random_guns_mode: bool = false
var economy_mode: bool = false
var gun_master_mode: bool = false
var gun_master_set_idx: int = 0
var gun_master_stages: Dictionary = {}
var gun_master_winner_id: int = 0
var gun_master_winner_name: String = ""
var only_pistols: bool = false
var allow_snipers: bool = true
var allow_shotguns: bool = true
var allow_explosives: bool = true
var restricted_weapons: Array = []
var max_room_players: int = 10
var team_count: int = 2
var single_ally_bots: int = 1
var bot_team_assignments: Array[int] = []
var lobby_bot_roster: Array[Dictionary] = []
var leader_peer_id: int = 1

var players: Dictionary = {}
var peer_ping_ms: Dictionary = {}
var initial_pickup_sync_data: Array[Dictionary] = []
var bot_stats: Dictionary = {}
var local_killed_counts: Dictionary = {}
var killed_local_counts: Dictionary = {}
var discovered_servers: Dictionary = {}

var _udp_broadcaster: PacketPeerUDP = null
var _udp_listener: PacketPeerUDP = null
var _broadcast_timer: float = 0.0
var _peer_ping_broadcast_timer: float = 0.0
var _is_listening_lan: bool = false
var agent_draft_active: bool = false
var agent_draft_locks: Dictionary = {}
var agent_draft_timer: float = 0.0
const AGENT_DRAFT_DURATION: float = 25.0
var pending_menu_overlay: String = ""
var active_server_region: String = ""
var pending_mock_bot_names: Array[String] = []
var _regional_names_cache: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	randomize()
	reload_custom_maps()
	_ensure_input_map()
	local_player_name = ProfileManager.player_name
	apply_rules_dict(SettingsManager.get_rules_dict())
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	ensure_offline_player()


func reload_custom_maps() -> void:
	MAP_NAMES = BASE_MAP_NAMES.duplicate()
	var custom_by_id: Dictionary = {}
	for dir_p in ["res://scenes/levels", "user://levels"]:
		var da := DirAccess.open(dir_p)
		if da == null:
			continue
		da.list_dir_begin()
		var fn: String = da.get_next()
		while not fn.is_empty():
			if fn.begins_with("level_") and fn.ends_with(".tscn"):
				var id_str: String = fn.trim_prefix("level_").trim_suffix(".tscn")
				if id_str.is_valid_int():
					var mid: int = int(id_str)
					if mid >= BASE_MAP_NAMES.size():
						var mname: String = "Custom Map %d" % (mid + 1)
						var packed := ResourceLoader.load(dir_p.path_join(fn)) as PackedScene
						if packed != null:
							var st: SceneState = packed.get_state()
							for pi in range(st.get_node_property_count(0)):
								if st.get_node_property_name(0, pi) == &"metadata/map_name":
									var cand: String = str(st.get_node_property_value(0, pi)).strip_edges()
									if not cand.is_empty():
										mname = cand
									break
						custom_by_id[mid] = mname
			fn = da.get_next()
		da.list_dir_end()
	if not custom_by_id.is_empty():
		var max_id: int = BASE_MAP_NAMES.size() - 1
		for k in custom_by_id.keys():
			max_id = maxi(max_id, int(k))
		for idx in range(BASE_MAP_NAMES.size(), max_id + 1):
			MAP_NAMES.append(str(custom_by_id.get(idx, "Custom Map %d" % (idx + 1))))


func _process(delta: float) -> void:
	_tick_scene_loading(delta)
	if is_host_active():
		_broadcast_timer += delta
		_peer_ping_broadcast_timer += delta
		if _broadcast_timer >= 1.0:
			_broadcast_timer = 0.0
			_broadcast_lan_presence()
		if _peer_ping_broadcast_timer >= 1.0:
			_peer_ping_broadcast_timer = 0.0
			_broadcast_peer_pings()

	if _is_listening_lan and _udp_listener != null:
		_poll_lan_packets()

	if agent_draft_active:
		agent_draft_timer = maxf(0.0, agent_draft_timer - delta)
		if is_host_active() and agent_draft_timer <= 0.0:
			_auto_fill_and_launch_draft()


func _exit_tree() -> void:
	stop_lan_discovery()
	_stop_broadcaster()


func _ensure_input_map() -> void:
	var key_bindings: Dictionary = {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"jump": [KEY_W, KEY_UP],
		"crouch": [KEY_S, KEY_DOWN],
		"jetpack": [KEY_SPACE],
		"reload": [KEY_R],
		"switch_weapon": [KEY_Q],
		"open_lobby": [KEY_L],
		"ability_1": [KEY_Q, KEY_1],
		"ability_2": [KEY_E, KEY_2],
		"ability_3": [KEY_C, KEY_3],
		"ability_ult": [KEY_X, KEY_4],
		"throw_item": [KEY_F, KEY_G],
		"loadout_menu": [KEY_B],
		"taunt": [KEY_T]
	}
	for action_name in key_bindings.keys():
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		if InputMap.action_get_events(action_name).is_empty():
			for kc in key_bindings[action_name]:
				var ev := InputEventKey.new()
				ev.physical_keycode = kc
				InputMap.action_add_event(action_name, ev)

	if not InputMap.has_action("fire"):
		InputMap.add_action("fire")
	if InputMap.action_get_events("fire").is_empty():
		var mb := InputEventMouseButton.new()
		mb.button_index = MOUSE_BUTTON_LEFT
		InputMap.action_add_event("fire", mb)


func is_network_active() -> bool:
	return multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer)


func is_host_active() -> bool:
	return is_network_active() and multiplayer.is_server()


func is_agent_clash_mode() -> bool:
	return match_mode == 2 or match_mode == 3


func is_chase_mode() -> bool:
	return match_mode == 4


func reset_chase_state() -> void:
	chase_chaser_id = 0
	chase_scores.clear()
	chase_caught_order.clear()
	chase_chaser_won = false
	chase_winner_chaser_id = 0
	chase_reveal_active = false


func start_chase_reveal(reason: String) -> void:
	if chase_reveal_active or match_over:
		return
	chase_reveal_active = true
	if is_network_active():
		_sync_chase_reveal_rpc.rpc(reason)
	else:
		chase_reveal_started.emit(reason)


@rpc("authority", "call_local", "reliable")
func _sync_chase_reveal_rpc(reason: String) -> void:
	chase_reveal_active = true
	chase_reveal_started.emit(reason)


func add_chase_score(pid: int, pts: int) -> void:
	chase_scores[pid] = int(chase_scores.get(pid, 0)) + pts
	chase_state_updated.emit()


func get_chase_score(pid: int) -> int:
	return int(chase_scores.get(pid, 0))


func set_next_chase_chaser(pid: int) -> void:
	chase_next_chaser_id = pid
	if is_network_active():
		sync_next_chase_chaser_rpc.rpc(pid)


@rpc("any_peer", "call_local", "reliable")
func sync_next_chase_chaser_rpc(pid: int) -> void:
	chase_next_chaser_id = pid


func is_unlimited_abilities_active() -> bool:
	return test_mode_enabled and unlimited_abilities_practice


func get_team_kill_totals() -> Array[int]:
	var max_t: int = maxi(2, team_count)
	var totals: Array[int] = []
	totals.resize(max_t)
	totals.fill(0)
	for p in players.values():
		if p is Dictionary:
			var tid: int = clampi(int((p as Dictionary).get("team", 0)), 0, max_t - 1)
			totals[tid] += int((p as Dictionary).get("kills", 0))
	for b in bot_stats.values():
		if b is Dictionary:
			var btid: int = clampi(int((b as Dictionary).get("team", 0)), 0, max_t - 1)
			totals[btid] += int((b as Dictionary).get("kills", 0))
	return totals


func get_active_team_ids() -> Array[int]:
	var max_t: int = maxi(2, team_count)
	var counts: Array[int] = []
	counts.resize(max_t)
	counts.fill(0)
	for p in players.values():
		if p is Dictionary:
			counts[clampi(int((p as Dictionary).get("team", 0)), 0, max_t - 1)] += 1
	if not bot_stats.is_empty():
		for b in bot_stats.values():
			if b is Dictionary:
				counts[clampi(int((b as Dictionary).get("team", 0)), 0, max_t - 1)] += 1
	else:
		for bt in bot_team_assignments:
			counts[clampi(int(bt), 0, max_t - 1)] += 1
	var active: Array[int] = []
	for t in range(max_t):
		if counts[t] > 0:
			active.append(t)
	if active.is_empty():
		active.append(0)
	return active


func is_team_mode() -> bool:
	return match_mode == 1 or match_mode == 3


func is_gun_master_mode() -> bool:
	return (match_mode == 5 or gun_master_mode) and (not is_agent_clash_mode()) and (not is_chase_mode()) and (not is_test_mode())


const ALL_RESTRICTIBLE_GUN_IDS: Array[int] = [0, 1, 2, 23, 24, 3, 4, 5, 6, 7, 8, 9, 20, 10, 18]


func are_all_guns_blocked() -> bool:
	if is_agent_clash_mode() or is_chase_mode() or is_gun_master_mode() or restricted_weapons.is_empty():
		return false
	for wid in ALL_RESTRICTIBLE_GUN_IDS:
		if not restricted_weapons.has(wid):
			return false
	return true


func get_gun_master_ladder() -> Array[int]:
	return GUN_MASTER_SET_2 if gun_master_set_idx == 1 else GUN_MASTER_SET_1


func reset_gun_master_state() -> void:
	gun_master_stages.clear()
	gun_master_winner_id = 0
	gun_master_winner_name = ""
	if is_gun_master_mode():
		economy_mode = false
		random_guns_mode = false
	if (not is_network_active()) or is_host_active():
		gun_master_set_idx = randi() % 2


func get_gun_master_stage(pid: int) -> int:
	var ladder: Array[int] = get_gun_master_ladder()
	return clampi(int(gun_master_stages.get(pid, 0)), 0, ladder.size() - 1)


func get_gun_master_weapon_for_stage(stage_idx: int) -> int:
	var ladder: Array[int] = get_gun_master_ladder()
	return ladder[clampi(stage_idx, 0, ladder.size() - 1)]


func get_gun_master_stage_label(stage_idx: int) -> String:
	var wid: int = get_gun_master_weapon_for_stage(stage_idx)
	if wid == GUN_MASTER_THROWABLES:
		return "GRENADES ONLY"
	if wid == GUN_MASTER_KNIFE:
		return "COMBAT KNIFE (FINAL)"
	return WeaponData.get_base_weapon(wid).display_name


func is_test_mode() -> bool:
	return test_mode_enabled


func is_shooting_range_mode() -> bool:
	return test_mode_enabled and practice_shooting_range


func get_team_color(color_index: int) -> Color:
	var idx: int = wrapi(color_index, 0, TEAM_COLORS.size())
	return TEAM_COLORS[idx]


func get_local_ips() -> PackedStringArray:
	var ips := PackedStringArray()
	for addr in IP.get_local_addresses():
		if addr.contains(":") or addr.begins_with("127.") or addr.begins_with("169.254."):
			continue
		if addr.is_valid_ip_address() and not ips.has(addr):
			ips.append(addr)
	if ips.is_empty():
		ips.append("127.0.0.1")
	return ips


func get_primary_local_ip() -> String:
	var ips := get_local_ips()
	for addr in ips:
		if addr.begins_with("192.168.") or addr.begins_with("10.") or addr.begins_with("172."):
			return addr
	return ips[0]


func _build_local_player_dict(existing: Dictionary = {}) -> Dictionary:
	local_player_name = ProfileManager.player_name
	return {
		"name": local_player_name,
		"color_index": local_team if is_team_mode() else local_color_index,
		"team": local_team,
		"kills": int(existing.get("kills", 0)),
		"assists": int(existing.get("assists", 0)),
		"deaths": int(existing.get("deaths", 0)),
		"combos": int(existing.get("combos", 0)),
		"max_combo": int(existing.get("max_combo", 0)),
		"combo_streak": int(existing.get("combo_streak", 0)),
		"combo_timer": float(existing.get("combo_timer", 0.0)),
		"ready": true,
		"room_password": join_room_password,
		"avatar": ProfileManager.to_dict()
	}


func get_regional_bot_names(region: String) -> Array[String]:
	if _regional_names_cache.is_empty():
		var baked_n: Dictionary = BakedData.load_dict("res://assets/data/baked/regional_bot_names.res")
		if not baked_n.is_empty():
			_regional_names_cache = baked_n
		elif FileAccess.file_exists("res://assets/data/regional_bot_names.json"):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://assets/data/regional_bot_names.json"))
			if parsed is Dictionary:
				_regional_names_cache = parsed as Dictionary
	var key: String = "global"
	var r: String = region.to_lower()
	if r.contains("-in") or r.contains("india") or r.contains("mumbai"):
		key = "india"
	elif r.contains("-pk") or r.contains("pak") or r.contains("karachi"):
		key = "pakistan"
	elif r.contains("-tr") or r.contains("turkey") or r.contains("istanbul"):
		key = "turkey"
	elif r.begins_with("me-") or r.contains("dubai") or r.contains("riyadh") or r.contains("saudi"):
		key = "me_gulf"
	elif r.begins_with("na-"):
		key = "na"
	elif r == "eu-west":
		key = "eu_west"
	elif r.begins_with("eu-"):
		key = "eu_central"
	elif r.contains("tokyo") or r.contains("jp"):
		key = "japan"
	elif r.contains("seoul") or r.contains("kr"):
		key = "korea"
	elif r.begins_with("asia-"):
		key = "sea"
	elif r.begins_with("sa-"):
		key = "sa_brazil"
	var out: Array[String] = []
	var raw_arr: Variant = _regional_names_cache.get(key, _regional_names_cache.get("global", []))
	if raw_arr is Array:
		for item in (raw_arr as Array):
			out.append(str(item))
	return out


func ensure_offline_player() -> void:
	if not is_network_active() and players.is_empty():
		players[1] = _build_local_player_dict()


func get_local_peer_id() -> int:
	if is_network_active() and multiplayer != null:
		return multiplayer.get_unique_id()
	return 1


func sync_local_profile() -> void:
	var my_id: int = get_local_peer_id()
	var info: Dictionary = _build_local_player_dict(players.get(my_id, {}))
	if is_network_active():
		register_player.rpc(info)
	else:
		players[1] = info
		player_list_updated.emit()


func update_local_profile(player_name: String, color_idx: int) -> void:
	ProfileManager.player_name = player_name.strip_edges().left(16)
	if ProfileManager.player_name.is_empty():
		ProfileManager.player_name = ProfileManager.random_player_name()
	ProfileManager.name_confirmed = true
	ProfileManager.save_profile()
	local_player_name = ProfileManager.player_name
	local_color_index = wrapi(color_idx, 0, TEAM_COLORS.size())
	sync_local_profile()


func set_local_team(team_idx: int) -> void:
	var max_t: int = maxi(1, team_count) - 1
	local_team = clampi(team_idx, 0, max_t)
	if is_network_active():
		set_player_team_rpc.rpc(local_team)
	else:
		if players.has(1):
			players[1]["team"] = local_team
			players[1]["color_index"] = local_team if is_team_mode() else local_color_index
		player_list_updated.emit()


@rpc("any_peer", "call_local", "reliable")
func set_player_team_rpc(team_idx: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = 1
	var max_t: int = maxi(1, team_count) - 1
	if players.has(sender_id):
		players[sender_id]["team"] = clampi(team_idx, 0, max_t)
		if is_team_mode():
			players[sender_id]["color_index"] = clampi(team_idx, 0, max_t)
		sync_all_players.rpc(players)


func host_set_player_team(target_peer_id: int, team_idx: int) -> void:
	var max_t: int = maxi(1, team_count) - 1
	var clamped_t: int = clampi(team_idx, 0, max_t)
	if is_network_active():
		if is_host_active():
			if players.has(target_peer_id):
				players[target_peer_id]["team"] = clamped_t
				if is_team_mode():
					players[target_peer_id]["color_index"] = clamped_t
				if target_peer_id == get_local_peer_id():
					local_team = clamped_t
				sync_all_players.rpc(players)
		elif target_peer_id == get_local_peer_id():
			set_local_team(clamped_t)
	else:
		if players.has(target_peer_id):
			players[target_peer_id]["team"] = clamped_t
			if is_team_mode():
				players[target_peer_id]["color_index"] = clamped_t
			if target_peer_id == 1:
				local_team = clamped_t
			player_list_updated.emit()


func ensure_bot_team_assignments() -> void:
	var max_teams: int = maxi(2, team_count)
	var target: int = maxi(0, bot_count)
	if bot_team_assignments.size() > target:
		bot_team_assignments.resize(target)
	for i in range(bot_team_assignments.size()):
		bot_team_assignments[i] = clampi(int(bot_team_assignments[i]), 0, max_teams - 1)
	if bot_team_assignments.size() < target:
		var counts: Array[int] = []
		counts.resize(max_teams)
		counts.fill(0)
		for pid in players.keys():
			var pt: int = clampi(int(players[pid].get("team", 0)), 0, max_teams - 1)
			counts[pt] += 1
		for bt in bot_team_assignments:
			counts[clampi(bt, 0, max_teams - 1)] += 1
		while bot_team_assignments.size() < target:
			var best_t: int = 0
			var best_c: int = counts[0]
			for t in range(1, max_teams):
				if counts[t] < best_c:
					best_c = counts[t]
					best_t = t
			bot_team_assignments.append(best_t)
			counts[best_t] += 1


func ensure_lobby_bot_roster() -> void:
	var target: int = clampi(bot_count, 0, get_max_bots_allowed())
	if lobby_bot_roster.size() > target:
		lobby_bot_roster.resize(target)
	if is_network_active() and not is_host_active():
		return
	if lobby_bot_roster.size() >= target:
		return
	var used_names: Dictionary = {}
	var used_archs: Dictionary = {}
	for pid in players.keys():
		var pinfo: Dictionary = players[pid] as Dictionary
		used_names[str(pinfo.get("name", ""))] = true
		var av: Dictionary = pinfo.get("avatar", {}) as Dictionary
		if av.has("archetype_id"):
			used_archs[int(av["archetype_id"])] = true
	for binfo in lobby_bot_roster:
		used_names[str(binfo.get("name", ""))] = true
		used_archs[int(binfo.get("archetype_id", 0))] = true

	var name_pool: Array[String] = []
	var reg_pool: Array[String] = get_regional_bot_names(active_server_region)
	for rn in reg_pool:
		name_pool.append(rn)
	for fn in ["Viper", "Ghost", "Nova", "Rex", "Kage", "Apex", "Zero", "Jinx", "Blitz", "Echo", "Sable", "Talon", "Rogue", "Nyx"]:
		if not name_pool.has(fn):
			name_pool.append(fn)

	var arch_count: int = maxi(1, ProfileManager.ARCHETYPES.size())
	while lobby_bot_roster.size() < target:
		var slot_idx: int = lobby_bot_roster.size()
		var chosen_name: String = ""
		var avail_names: Array[String] = []
		for cand in name_pool:
			if not used_names.has(cand):
				avail_names.append(cand)
		if not avail_names.is_empty():
			chosen_name = avail_names[randi() % avail_names.size()]
		else:
			chosen_name = "Bot %d" % (slot_idx + 1)
		used_names[chosen_name] = true

		var avail_archs: Array[int] = []
		for ai in range(arch_count):
			if not used_archs.has(ai):
				avail_archs.append(ai)
		var chosen_arch: int = avail_archs[randi() % avail_archs.size()] if not avail_archs.is_empty() else (randi() % arch_count)
		used_archs[chosen_arch] = true

		lobby_bot_roster.append({
			"peer_id": -(slot_idx + 1),
			"name": chosen_name,
			"archetype_id": chosen_arch
		})


func host_set_bot_team(bot_slot: int, team_idx: int) -> void:
	if is_network_active() and not is_host_active():
		return
	ensure_bot_team_assignments()
	if bot_slot < 0 or bot_slot >= bot_team_assignments.size():
		return
	var max_t: int = maxi(1, team_count) - 1
	bot_team_assignments[bot_slot] = clampi(team_idx, 0, max_t)
	host_update_game_rules(get_rules_dict())
	player_list_updated.emit()


func rebuild_balanced_teams() -> void:
	if is_network_active() and not is_host_active():
		return
	var max_teams: int = maxi(2, team_count)
	var pids: Array = players.keys()
	pids.sort()
	for i in range(pids.size()):
		var pid: int = int(pids[i])
		var t: int = i % max_teams
		players[pid]["team"] = t
		if is_team_mode():
			players[pid]["color_index"] = t
		if pid == get_local_peer_id():
			local_team = t
	bot_team_assignments.clear()
	ensure_bot_team_assignments()
	if is_host_active():
		sync_all_players.rpc(players)
		sync_game_rules_rpc.rpc(get_rules_dict())
	else:
		player_list_updated.emit()
		game_rules_updated.emit()


func set_local_ready(is_ready: bool) -> void:
	if is_network_active():
		set_player_ready_rpc.rpc_id(1, is_ready)
	elif players.has(1):
		players[1]["ready"] = is_ready
		player_list_updated.emit()


@rpc("any_peer", "call_local", "reliable")
func set_player_ready_rpc(is_ready: bool) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = 1
	if players.has(sender_id):
		players[sender_id]["ready"] = is_ready
		sync_all_players.rpc(players)


func is_local_leader() -> bool:
	return get_local_peer_id() == leader_peer_id


func transfer_leadership(target_pid: int) -> void:
	if not is_host_active() or not players.has(target_pid):
		return
	sync_leader_rpc.rpc(target_pid)


@rpc("authority", "call_local", "reliable")
func sync_leader_rpc(new_leader_id: int) -> void:
	leader_peer_id = new_leader_id
	player_list_updated.emit()


func are_all_players_ready() -> bool:
	if not is_network_active():
		return true
	for pid in players.keys():
		if int(pid) == leader_peer_id:
			continue
		var info: Dictionary = players[pid] as Dictionary
		if not bool(info.get("ready", true)):
			return false
	return true


func request_start_match() -> void:
	if not are_all_players_ready():
		return
	if is_host_active():
		host_start_match()
	elif is_network_active() and is_local_leader():
		request_start_match_rpc.rpc_id(1)


@rpc("any_peer", "call_local", "reliable")
func request_start_match_rpc() -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = 1
	if sender_id == leader_peer_id or sender_id == 1:
		host_start_match()


func get_max_bots_allowed() -> int:
	var humans: int = maxi(1, players.size()) if is_network_active() else 1
	var cap: int = clampi(max_room_players, 2, MAX_TOTAL_PLAYERS) if is_network_active() else MAX_TOTAL_PLAYERS
	return maxi(0, mini(MAX_TOTAL_PLAYERS, cap) - humans)


func host_update_match_settings(new_mode: int, new_map_id: int, new_bots: int, new_bot_diff: int = -1) -> void:
	match_mode = clampi(new_mode, 0, MODE_NAMES.size() - 1)
	selected_map_id = clampi(new_map_id, 0, MAP_NAMES.size() - 1)
	bot_count = clampi(new_bots, 0, get_max_bots_allowed())
	if new_bot_diff >= 0:
		bot_difficulty = clampi(new_bot_diff, 0, 2)
	if is_host_active():
		sync_match_settings_rpc.rpc(match_mode, selected_map_id, bot_count, bot_difficulty)
	else:
		match_settings_updated.emit()


@rpc("authority", "call_local", "reliable")
func sync_match_settings_rpc(new_mode: int, new_map_id: int, new_bots: int, new_bot_diff: int = 1) -> void:
	match_mode = clampi(new_mode, 0, MODE_NAMES.size() - 1)
	selected_map_id = clampi(new_map_id, 0, MAP_NAMES.size() - 1)
	bot_count = clampi(new_bots, 0, get_max_bots_allowed())
	bot_difficulty = clampi(new_bot_diff, 0, 2)
	match_settings_updated.emit()


func get_rules_dict() -> Dictionary:
	return {
		"unlimited_jetpack": unlimited_jetpack,
		"gravity_scale": clampf(gravity_scale, 0.0, 1.0),
		"jet_speed_scale": clampf(jet_speed_scale, 0.1, 1.0),
		"random_guns_mode": random_guns_mode,
		"economy_mode": economy_mode,
		"gun_master_mode": gun_master_mode,
		"gun_master_set_idx": gun_master_set_idx,
		"only_pistols": only_pistols,
		"allow_snipers": allow_snipers,
		"allow_shotguns": allow_shotguns,
		"allow_explosives": allow_explosives,
		"restricted_weapons": restricted_weapons.duplicate(),
		"max_room_players": clampi(max_room_players, 2, MAX_TOTAL_PLAYERS),
		"team_count": clampi(team_count, 2, mini(5, maxi(2, max_room_players / 2))),
		"bot_team_assignments": bot_team_assignments.duplicate(),
		"lobby_bot_roster": lobby_bot_roster.duplicate(true),
		"match_duration_minutes": snap_match_minutes(match_duration_minutes),
		"chase_elimination": chase_elimination,
		"chase_next_chaser_id": chase_next_chaser_id
	}


func apply_rules_dict(rules: Dictionary) -> void:
	unlimited_jetpack = bool(rules.get("unlimited_jetpack", unlimited_jetpack))
	gravity_scale = clampf(float(rules.get("gravity_scale", gravity_scale)), 0.0, 1.0)
	jet_speed_scale = clampf(float(rules.get("jet_speed_scale", jet_speed_scale)), 0.1, 1.0)
	random_guns_mode = bool(rules.get("random_guns_mode", random_guns_mode))
	economy_mode = bool(rules.get("economy_mode", economy_mode))
	gun_master_mode = bool(rules.get("gun_master_mode", gun_master_mode))
	gun_master_set_idx = clampi(int(rules.get("gun_master_set_idx", gun_master_set_idx)), 0, 1)
	only_pistols = bool(rules.get("only_pistols", only_pistols))
	allow_snipers = bool(rules.get("allow_snipers", allow_snipers))
	allow_shotguns = bool(rules.get("allow_shotguns", allow_shotguns))
	allow_explosives = bool(rules.get("allow_explosives", allow_explosives))
	if rules.has("restricted_weapons") and rules["restricted_weapons"] is Array:
		restricted_weapons = (rules["restricted_weapons"] as Array).duplicate()
	max_room_players = clampi(int(rules.get("max_room_players", max_room_players)), 2, MAX_TOTAL_PLAYERS)
	team_count = clampi(int(rules.get("team_count", team_count)), 2, mini(5, maxi(2, max_room_players / 2)))
	bot_count = clampi(bot_count, 0, get_max_bots_allowed())
	if rules.has("bot_team_assignments") and rules["bot_team_assignments"] is Array:
		bot_team_assignments.clear()
		var max_t_idx: int = maxi(1, team_count) - 1
		for bt in (rules["bot_team_assignments"] as Array):
			bot_team_assignments.append(clampi(int(bt), 0, max_t_idx))
	if rules.has("lobby_bot_roster") and rules["lobby_bot_roster"] is Array:
		lobby_bot_roster.clear()
		for bi in (rules["lobby_bot_roster"] as Array):
			if bi is Dictionary:
				lobby_bot_roster.append((bi as Dictionary).duplicate(true))
	match_duration_minutes = snap_match_minutes(int(rules.get("match_duration_minutes", match_duration_minutes)))
	chase_elimination = bool(rules.get("chase_elimination", chase_elimination))
	chase_next_chaser_id = int(rules.get("chase_next_chaser_id", chase_next_chaser_id))
	game_rules_updated.emit()


func host_update_game_rules(rules: Dictionary) -> void:
	apply_rules_dict(rules)
	if is_host_active():
		sync_game_rules_rpc.rpc(get_rules_dict())


@rpc("authority", "call_local", "reliable")
func sync_game_rules_rpc(rules: Dictionary) -> void:
	apply_rules_dict(rules)


func get_default_room_name() -> String:
	var pn: String = ProfileManager.player_name.strip_edges()
	if pn.is_empty():
		pn = "Trooper"
	return ("%s_Arena" % pn).left(24)


func host_game(room_name: String = "", password: String = "") -> Error:
	disconnect_network()
	test_mode_enabled = false
	practice_shooting_range = false
	bot_count = 0
	leader_peer_id = 1
	match_in_progress = false
	var clean_room: String = room_name.strip_edges()
	local_room_name = clean_room.left(24) if not clean_room.is_empty() else get_default_room_name()
	room_password = password.strip_edges().left(24)

	var peer := ENetMultiplayerPeer.new()
	var err: Error = peer.create_server(GAME_PORT, clampi(max_room_players, 2, MAX_CLIENTS))
	if err != OK:
		connection_failed.emit("Failed to bind port %d (error %d)" % [GAME_PORT, err])
		return err

	multiplayer.multiplayer_peer = peer
	players.clear()
	players[1] = _build_local_player_dict()
	stop_lan_discovery()
	_start_broadcaster()
	player_list_updated.emit()
	connection_succeeded.emit()
	return OK


func join_game(ip_address: String) -> Error:
	disconnect_network()
	test_mode_enabled = false
	practice_shooting_range = false
	var target_ip: String = ip_address.strip_edges()
	if target_ip.is_empty():
		target_ip = "127.0.0.1"

	var peer := ENetMultiplayerPeer.new()
	var err: Error = peer.create_client(target_ip, GAME_PORT)
	if err != OK:
		connection_failed.emit("Could not connect to %s:%d (error %d)" % [target_ip, GAME_PORT, err])
		return err

	multiplayer.multiplayer_peer = peer
	players.clear()
	player_list_updated.emit()
	return OK


func disconnect_network() -> void:
	match_in_progress = false
	agent_draft_active = false
	agent_draft_locks.clear()
	agent_draft_timer = 0.0
	_stop_broadcaster()
	if multiplayer.multiplayer_peer != null and not (multiplayer.multiplayer_peer is OfflineMultiplayerPeer):
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	players.clear()
	peer_ping_ms.clear()
	ensure_offline_player()
	player_list_updated.emit()


func start_lan_discovery() -> void:
	stop_lan_discovery()
	if is_host_active():
		return
	for offset in range(4):
		var sock := PacketPeerUDP.new()
		sock.set_broadcast_enabled(true)
		if sock.bind(DISCOVERY_PORT + offset, "*") == OK:
			_udp_listener = sock
			_is_listening_lan = true
			return
		sock.close()
	_udp_listener = null
	_is_listening_lan = false


func stop_lan_discovery() -> void:
	_is_listening_lan = false
	if _udp_listener != null:
		_udp_listener.close()
		_udp_listener = null
	discovered_servers.clear()


func _start_broadcaster() -> void:
	_stop_broadcaster()
	_udp_broadcaster = PacketPeerUDP.new()
	_udp_broadcaster.set_broadcast_enabled(true)
	_broadcast_timer = 0.8


func _stop_broadcaster() -> void:
	if _udp_broadcaster != null:
		_udp_broadcaster.close()
		_udp_broadcaster = null


func _broadcast_lan_presence() -> void:
	if _udp_broadcaster == null:
		return
	var host_ip: String = get_primary_local_ip()
	var room_cap: int = clampi(max_room_players, 2, MAX_TOTAL_PLAYERS)
	var payload := JSON.stringify({
		"app": "NamelessClash",
		"room": local_room_name,
		"host_ip": host_ip,
		"players": mini(room_cap, players.size() + bot_count),
		"max": room_cap,
		"map": MAP_NAMES[selected_map_id],
		"mode": MODE_NAMES[match_mode],
		"has_pw": not room_password.is_empty(),
		"port": GAME_PORT
	}).to_utf8_buffer()

	var targets: Array[String] = ["127.0.0.1", "255.255.255.255"]
	for ip in get_local_ips():
		var parts := ip.split(".")
		if parts.size() == 4:
			var bcast: String = "%s.%s.%s.255" % [parts[0], parts[1], parts[2]]
			if not targets.has(bcast):
				targets.append(bcast)

	for dest in targets:
		for offset in range(4):
			_udp_broadcaster.set_dest_address(dest, DISCOVERY_PORT + offset)
			_udp_broadcaster.put_packet(payload)


func _poll_lan_packets() -> void:
	var changed: bool = false
	var now_sec: float = Time.get_ticks_msec() / 1000.0
	while _udp_listener.get_available_packet_count() > 0:
		var pkt: PackedByteArray = _udp_listener.get_packet()
		var sender_ip: String = _udp_listener.get_packet_ip()
		var parsed: Variant = JSON.parse_string(pkt.get_string_from_utf8())
		if parsed is Dictionary and parsed.get("app", "") == "NamelessClash":
			var payload_ip: String = str(parsed.get("host_ip", ""))
			var ip: String = payload_ip if (sender_ip.is_empty() or (sender_ip == "127.0.0.1" and not payload_ip.is_empty())) else sender_ip
			if not ip.is_empty():
				discovered_servers[ip] = {
					"ip": ip,
					"room": str(parsed.get("room", "Hotspot Arena")),
					"players": int(parsed.get("players", 1)),
					"max": int(parsed.get("max", MAX_CLIENTS)),
					"map": str(parsed.get("map", MAP_NAMES[0])),
					"mode": str(parsed.get("mode", MODE_NAMES[0])),
					"has_pw": bool(parsed.get("has_pw", false)),
					"last_seen": now_sec
				}
				changed = true

	var stale_keys: Array[String] = []
	for key in discovered_servers.keys():
		if now_sec - float(discovered_servers[key]["last_seen"]) > 4.0:
			stale_keys.append(key)
	for key in stale_keys:
		discovered_servers.erase(key)
		changed = true

	if changed:
		lan_servers_updated.emit(discovered_servers.values())


func _on_peer_connected(peer_id: int) -> void:
	if multiplayer.is_server():
		sync_all_players.rpc_id(peer_id, players)
		sync_match_settings_rpc.rpc_id(peer_id, match_mode, selected_map_id, bot_count, bot_difficulty)
		sync_game_rules_rpc.rpc_id(peer_id, get_rules_dict())
		sync_leader_rpc.rpc_id(peer_id, leader_peer_id)


func _on_peer_disconnected(peer_id: int) -> void:
	players.erase(peer_id)
	peer_ping_ms.erase(peer_id)
	if peer_id == leader_peer_id:
		leader_peer_id = 1
	player_list_updated.emit()
	if multiplayer.is_server():
		sync_all_players.rpc(players)
		sync_leader_rpc.rpc(leader_peer_id)
		_broadcast_peer_pings()


func _broadcast_peer_pings() -> void:
	if not is_host_active():
		return
	var ping_data: Dictionary = {1: 0}
	var enet_peer := multiplayer.multiplayer_peer as ENetMultiplayerPeer
	if enet_peer != null:
		for peer_id_variant in players.keys():
			var peer_id: int = int(peer_id_variant)
			if peer_id <= 1:
				continue
			var enet_packet_peer: ENetPacketPeer = enet_peer.get_peer(peer_id)
			if enet_packet_peer != null and enet_packet_peer.is_active():
				ping_data[peer_id] = maxi(0, int(round(enet_packet_peer.get_statistic(ENetPacketPeer.PEER_ROUND_TRIP_TIME))))
	peer_ping_ms = ping_data
	peer_pings_updated.emit()
	if is_network_active():
		sync_peer_pings_rpc.rpc(ping_data)


@rpc("authority", "call_remote", "unreliable")
func sync_peer_pings_rpc(ping_data: Dictionary) -> void:
	peer_ping_ms = ping_data.duplicate()
	peer_pings_updated.emit()


func get_peer_ping_ms(peer_id: int) -> int:
	if peer_id == 1:
		return 0
	return int(peer_ping_ms.get(peer_id, -1))


@rpc("authority", "call_local", "reliable")
func sync_initial_pickups_rpc(sync_data: Array[Dictionary]) -> void:
	initial_pickup_sync_data = sync_data.duplicate(true)
	initial_pickups_updated.emit(initial_pickup_sync_data)


func _on_connected_to_server() -> void:
	register_player.rpc_id(1, _build_local_player_dict())
	connection_succeeded.emit()


func _on_connection_failed() -> void:
	disconnect_network()
	connection_failed.emit("Connection timed out or refused by host.")


func _on_server_disconnected() -> void:
	disconnect_network()
	server_disconnected.emit()
	if get_tree() != null and get_tree().current_scene != null and get_tree().current_scene.scene_file_path != "res://scenes/MainMenu.tscn":
		call_deferred("go_to_main_menu")


@rpc("any_peer", "call_local", "reliable")
func register_player(info: Dictionary) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = 1
	var existing: Dictionary = players.get(sender_id, {})
	if existing.is_empty() and sender_id != 1 and not room_password.is_empty():
		if str(info.get("room_password", "")) != room_password:
			reject_join_rpc.rpc_id(sender_id, "Incorrect room password!")
			return
	var room_cap: int = clampi(max_room_players, 2, MAX_TOTAL_PLAYERS)
	if existing.is_empty() and sender_id != 1 and (players.size() + bot_count) >= room_cap:
		reject_join_rpc.rpc_id(sender_id, "Room is full (%d/%d)!" % [room_cap, room_cap])
		return
	var default_team: int = (players.size() % maxi(2, team_count)) if not existing.has("team") else int(existing["team"])
	var avatar_dict: Dictionary = ProfileManager.sanitize_avatar(info.get("avatar", {}))
	players[sender_id] = {
		"name": str(info.get("name", "Trooper")).left(16),
		"color_index": int(info.get("color_index", sender_id % TEAM_COLORS.size())),
		"team": clampi(int(info.get("team", default_team)), 0, maxi(1, team_count) - 1),
		"kills": int(existing.get("kills", 0)),
		"assists": int(existing.get("assists", 0)),
		"deaths": int(existing.get("deaths", 0)),
		"combos": int(existing.get("combos", 0)),
		"max_combo": int(existing.get("max_combo", 0)),
		"combo_streak": int(existing.get("combo_streak", 0)),
		"combo_timer": float(existing.get("combo_timer", 0.0)),
		"ready": bool(info.get("ready", true)),
		"avatar": avatar_dict
	}
	sync_all_players.rpc(players)
	if match_in_progress and sender_id != 1:
		start_match_rpc.rpc_id(sender_id, bot_count, match_mode, selected_map_id, bot_difficulty, get_rules_dict())


@rpc("authority", "call_remote", "reliable")
func reject_join_rpc(reason: String) -> void:
	disconnect_network()
	connection_failed.emit(reason)


@rpc("authority", "call_local", "reliable")
func sync_all_players(all_players: Dictionary) -> void:
	players = all_players.duplicate(true)
	player_list_updated.emit()


func host_start_match() -> void:
	if is_host_active():
		if not are_all_players_ready():
			return
		if is_agent_clash_mode() and not agent_draft_active:
			begin_agent_draft_rpc.rpc(bot_count, match_mode, selected_map_id, bot_difficulty, get_rules_dict())
			return
		start_match_rpc.rpc(bot_count, match_mode, selected_map_id, bot_difficulty, get_rules_dict())
	else:
		go_to_arena()


@rpc("authority", "call_local", "reliable")
func begin_agent_draft_rpc(synced_bot_count: int, synced_mode: int, synced_map_id: int, synced_bot_diff: int = 1, synced_rules: Dictionary = {}) -> void:
	bot_count = synced_bot_count
	match_mode = clampi(synced_mode, 0, MODE_NAMES.size() - 1)
	selected_map_id = clampi(synced_map_id, 0, MAP_NAMES.size() - 1)
	bot_difficulty = clampi(synced_bot_diff, 0, 2)
	if not synced_rules.is_empty():
		apply_rules_dict(synced_rules)
	agent_draft_active = true
	agent_draft_locks.clear()
	agent_draft_timer = AGENT_DRAFT_DURATION
	agent_draft_started.emit()


func request_lock_agent(arch_id: int) -> void:
	if not agent_draft_active:
		return
	var safe_arch: int = clampi(arch_id, 0, AgentData.AGENTS.size() - 1)
	if is_host_active():
		_server_lock_agent(1, safe_arch)
	elif is_network_active():
		request_lock_agent_rpc.rpc_id(1, safe_arch)


@rpc("any_peer", "call_local", "reliable")
func request_lock_agent_rpc(arch_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender_id: int = multiplayer.get_remote_sender_id()
	if sender_id == 0:
		sender_id = 1
	_server_lock_agent(sender_id, clampi(arch_id, 0, AgentData.AGENTS.size() - 1))


func _server_lock_agent(peer_id: int, arch_id: int) -> void:
	if not agent_draft_active or not players.has(peer_id):
		return
	if agent_draft_locks.has(peer_id):
		return
	for pid in agent_draft_locks.keys():
		if int(pid) != peer_id and int(agent_draft_locks[pid]) == arch_id:
			return
	agent_draft_locks[peer_id] = arch_id
	players[peer_id]["avatar"] = ProfileManager.build_archetype_avatar_dict(arch_id)
	sync_agent_draft_rpc.rpc(agent_draft_locks)
	var all_locked: bool = true
	for pid in players.keys():
		if not agent_draft_locks.has(int(pid)):
			all_locked = false
			break
	if all_locked:
		_launch_match_from_draft()


@rpc("authority", "call_local", "reliable")
func sync_agent_draft_rpc(locks: Dictionary) -> void:
	agent_draft_locks = locks.duplicate()
	var my_id: int = get_local_peer_id()
	if agent_draft_locks.has(my_id):
		ProfileManager.apply_archetype_preset(int(agent_draft_locks[my_id]), false)
	agent_draft_updated.emit()


func _auto_fill_and_launch_draft() -> void:
	if not is_host_active() or not agent_draft_active:
		return
	var taken: Array[int] = []
	for pid in agent_draft_locks.keys():
		taken.append(int(agent_draft_locks[pid]))
	var avail: Array[int] = []
	for i in range(AgentData.AGENTS.size()):
		if not taken.has(i):
			avail.append(i)
	avail.shuffle()
	for pid in players.keys():
		var p_int: int = int(pid)
		if not agent_draft_locks.has(p_int):
			var pick: int = avail.pop_back() if not avail.is_empty() else (p_int % AgentData.AGENTS.size())
			agent_draft_locks[p_int] = pick
			players[p_int]["avatar"] = ProfileManager.build_archetype_avatar_dict(pick)
	sync_agent_draft_rpc.rpc(agent_draft_locks)
	_launch_match_from_draft()


func _launch_match_from_draft() -> void:
	if not is_host_active():
		return
	agent_draft_active = false
	sync_all_players.rpc(players)
	start_match_rpc.rpc(bot_count, match_mode, selected_map_id, bot_difficulty, get_rules_dict())


@rpc("authority", "call_local", "reliable")
func start_match_rpc(synced_bot_count: int, synced_mode: int, synced_map_id: int, synced_bot_diff: int = 1, synced_rules: Dictionary = {}) -> void:
	agent_draft_active = false
	agent_draft_locks.clear()
	match_in_progress = true
	bot_count = synced_bot_count
	match_mode = clampi(synced_mode, 0, MODE_NAMES.size() - 1)
	selected_map_id = clampi(synced_map_id, 0, MAP_NAMES.size() - 1)
	bot_difficulty = clampi(synced_bot_diff, 0, 2)
	if not synced_rules.is_empty():
		apply_rules_dict(synced_rules)
	match_started.emit()
	go_to_arena()


func report_kill(killer_id: int, victim_id: int, weapon_name: String, killer_label: String, victim_label: String, assist_ids: Array = [], weapon_id: int = -1, skin_key: String = "default") -> void:
	if is_network_active():
		record_kill_rpc.rpc(killer_id, victim_id, weapon_name, killer_label, victim_label, assist_ids, weapon_id, skin_key)
	else:
		_apply_kill(killer_id, victim_id, weapon_name, killer_label, victim_label, assist_ids, weapon_id, skin_key)


@rpc("any_peer", "call_local", "reliable")
func record_kill_rpc(killer_id: int, victim_id: int, weapon_name: String, killer_label: String, victim_label: String, assist_ids: Array = [], weapon_id: int = -1, skin_key: String = "default") -> void:
	_apply_kill(killer_id, victim_id, weapon_name, killer_label, victim_label, assist_ids, weapon_id, skin_key)


func clear_bot_stats() -> void:
	bot_stats.clear()


func register_bot_stat(bot_id: int, bot_name: String, bot_team: int) -> void:
	bot_stats[bot_id] = {
		"name": bot_name,
		"team": bot_team,
		"is_bot": true,
		"kills": 0,
		"assists": 0,
		"deaths": 0,
		"combos": 0,
		"max_combo": 0,
		"combo_streak": 0,
		"combo_timer": 0.0
	}


func unregister_bot_stat(bot_id: int) -> void:
	bot_stats.erase(bot_id)


func _get_participant_stats(pid: int) -> Dictionary:
	if players.has(pid):
		return players[pid]
	if bot_stats.has(pid):
		return bot_stats[pid]
	return {}


func _apply_kill(killer_id: int, victim_id: int, weapon_name: String, killer_label: String, victim_label: String, assist_ids: Array = [], weapon_id: int = -1, skin_key: String = "default") -> void:
	var kp: Dictionary = _get_participant_stats(killer_id)
	if killer_id != victim_id and not kp.is_empty():
		kp["kills"] = int(kp.get("kills", 0)) + 1
		kp["round_kills"] = int(kp.get("round_kills", 0)) + 1
		var c_timer: float = float(kp.get("combo_timer", 0.0))
		var streak: int = (int(kp.get("combo_streak", 0)) + 1) if c_timer > 0.0 else 1
		kp["combo_streak"] = streak
		kp["combo_timer"] = COMBO_WINDOW_SEC
		if streak >= 2:
			kp["max_combo"] = maxi(int(kp.get("max_combo", 0)), streak)
			kp["combos"] = int(kp["max_combo"])
			combo_achieved.emit(killer_id, killer_label, streak)
	for raw_aid in assist_ids:
		var aid: int = int(raw_aid)
		var ap: Dictionary = _get_participant_stats(aid)
		if aid != killer_id and aid != victim_id and not ap.is_empty():
			ap["assists"] = int(ap.get("assists", 0)) + 1
	var vp: Dictionary = _get_participant_stats(victim_id)
	if not vp.is_empty():
		vp["deaths"] = int(vp.get("deaths", 0)) + 1
		vp["combo_streak"] = 0
		vp["combo_timer"] = 0.0
	if economy_mode and not is_agent_clash_mode():
		if not vp.is_empty():
			var rk: int = int(vp.get("round_kills", 0))
			var round_reward: int = ECON_DEATH_REWARD + int(rk / 2) * ECON_KILL_REWARD
			add_economy_money(victim_id, round_reward, "ROUND")
	if not vp.is_empty():
		vp["round_kills"] = 0
	player_list_updated.emit()
	killfeed_event.emit(killer_label, victim_label, weapon_name, weapon_id, skin_key)
	kill_scored.emit(killer_id, victim_id)
	if is_team_mode() and killer_id != victim_id and not match_over:
		var t_totals: Array[int] = get_team_kill_totals()
		for tk in t_totals:
			if tk >= TEAM_KILL_TARGET:
				if (not is_network_active()) or is_host_active():
					call_deferred("finish_match")
				break
	if is_gun_master_mode() and killer_id != victim_id and not match_over:
		var ladder_sz: int = get_gun_master_ladder().size()
		var next_stage: int = int(gun_master_stages.get(killer_id, 0)) + 1
		if next_stage >= ladder_sz:
			gun_master_stages[killer_id] = ladder_sz
			gun_master_winner_id = killer_id
			gun_master_winner_name = killer_label if not killer_label.is_empty() else str(_get_participant_stats(killer_id).get("name", "Player"))
			if (not is_network_active()) or is_host_active():
				call_deferred("finish_match")
		else:
			gun_master_stages[killer_id] = next_stage
			gun_master_stage_changed.emit(killer_id, next_stage)
	var my_id: int = multiplayer.get_unique_id() if is_network_active() else 1
	if killer_id == my_id and victim_id != my_id:
		var v_name: String = victim_label if not victim_label.is_empty() else str(_get_participant_stats(victim_id).get("name", "Player"))
		local_killed_counts[v_name] = int(local_killed_counts.get(v_name, 0)) + 1
	elif victim_id == my_id and killer_id != my_id:
		var k_name: String = killer_label if not killer_label.is_empty() else str(_get_participant_stats(killer_id).get("name", "Player"))
		killed_local_counts[k_name] = int(killed_local_counts.get(k_name, 0)) + 1
	if killer_id == my_id and killer_id != victim_id and has_node("/root/AchievementManager"):
		var wid_match: int = -1
		var wn_clean: String = weapon_name.replace(" (HS)", "").strip_edges().to_lower()
		for tw in range(WeaponData.get_total_weapon_count()):
			if not WeaponData.is_weapon_removed(tw):
				var wd := WeaponData.get_base_weapon(tw)
				if wd.display_name.to_lower() == wn_clean:
					wid_match = tw
					break
		var k_kills: int = int(kp.get("kills", 0)) if not kp.is_empty() else 1
		var k_streak: int = int(kp.get("combo_streak", 1)) if not kp.is_empty() else 1
		var is_hs: bool = weapon_name.contains("(HS)") or weapon_name.to_lower().contains("headshot")
		get_node("/root/AchievementManager").record_kill(wid_match, weapon_name, is_agent_clash_mode(), is_hs, k_streak, k_kills)


func get_active_timer_options(for_chase_override: int = -1) -> Array[int]:
	var in_chase: bool = (for_chase_override == 1) if for_chase_override >= 0 else is_chase_mode()
	if in_chase and chase_elimination:
		return CHASE_ELIM_TIMER_OPTIONS
	return MATCH_TIMER_OPTIONS


func snap_match_minutes(mins: int, for_chase_override: int = -1) -> int:
	var opts: Array[int] = get_active_timer_options(for_chase_override)
	var best: int = opts[0]
	var best_diff: int = absi(mins - best)
	for opt in opts:
		var d: int = absi(mins - opt)
		if d < best_diff:
			best_diff = d
			best = opt
	return best


func reset_match_state() -> void:
	var mins: int = snap_match_minutes(match_duration_minutes)
	match_duration_minutes = mins
	match_time_left = float(mins * 60)
	match_over = false
	test_timer_enabled = false
	_timer_sync_accum = 0.0
	_chase_zone_last_phase = 0
	match_timer_updated.emit(match_time_left)
	local_killed_counts.clear()
	killed_local_counts.clear()
	for pid in players.keys():
		players[pid]["kills"] = 0
		players[pid]["assists"] = 0
		players[pid]["deaths"] = 0
		players[pid]["combos"] = 0
		players[pid]["max_combo"] = 0
		players[pid]["combo_streak"] = 0
		players[pid]["combo_timer"] = 0.0
		players[pid]["round_kills"] = 0
		players[pid]["money"] = ECON_START_MONEY
	for bid in bot_stats.keys():
		bot_stats[bid]["kills"] = 0
		bot_stats[bid]["assists"] = 0
		bot_stats[bid]["deaths"] = 0
		bot_stats[bid]["combos"] = 0
		bot_stats[bid]["max_combo"] = 0
		bot_stats[bid]["combo_streak"] = 0
		bot_stats[bid]["combo_timer"] = 0.0
		bot_stats[bid]["round_kills"] = 0
		bot_stats[bid]["money"] = ECON_START_MONEY


func get_economy_money(id: int) -> int:
	var st: Dictionary = _get_participant_stats(id)
	if st.is_empty():
		return ECON_START_MONEY
	return int(st.get("money", ECON_START_MONEY))


func add_economy_money(id: int, delta: int, reason: String = "") -> int:
	var st: Dictionary = _get_participant_stats(id)
	if st.is_empty():
		return ECON_START_MONEY
	var cur: int = int(st.get("money", ECON_START_MONEY))
	if delta > 0 and cur >= ECON_MAX_MONEY:
		return cur
	var nxt: int = clampi(cur + delta, 0, ECON_MAX_MONEY)
	st["money"] = nxt
	economy_money_changed.emit(id, nxt, nxt - cur, reason)
	return nxt


func spend_economy_money(id: int, cost: int, sync_net: bool = true) -> bool:
	var st: Dictionary = _get_participant_stats(id)
	if st.is_empty():
		return false
	var cur: int = int(st.get("money", ECON_START_MONEY))
	if cur < cost:
		return false
	var nxt: int = cur - cost
	st["money"] = nxt
	economy_money_changed.emit(id, nxt, -cost, "BUY")
	if sync_net and is_network_active():
		sync_economy_money_rpc.rpc(id, nxt)
	return true


@rpc("any_peer", "call_remote", "reliable")
func sync_economy_money_rpc(id: int, amount: int) -> void:
	var st: Dictionary = _get_participant_stats(id)
	if not st.is_empty():
		var cur: int = int(st.get("money", ECON_START_MONEY))
		st["money"] = clampi(amount, 0, ECON_MAX_MONEY)
		economy_money_changed.emit(id, int(st["money"]), int(st["money"]) - cur, "")
	player_list_updated.emit()
	match_timer_updated.emit(match_time_left)


func tick_match_timer(delta: float) -> void:
	if match_over or (is_test_mode() and not test_timer_enabled):
		return
	for pid in players.keys():
		var ct: float = float(players[pid].get("combo_timer", 0.0))
		if ct > 0.0:
			ct = maxf(0.0, ct - delta)
			players[pid]["combo_timer"] = ct
			if ct <= 0.0:
				players[pid]["combo_streak"] = 0
	for bid in bot_stats.keys():
		var bct: float = float(bot_stats[bid].get("combo_timer", 0.0))
		if bct > 0.0:
			bct = maxf(0.0, bct - delta)
			bot_stats[bid]["combo_timer"] = bct
			if bct <= 0.0:
				bot_stats[bid]["combo_streak"] = 0
	if is_network_active() and not is_host_active():
		return
	match_time_left = maxf(0.0, match_time_left - delta)
	if is_chase_mode():
		var z_phase: int = get_chase_zone_phase()
		if z_phase > _chase_zone_last_phase:
			_chase_zone_last_phase = z_phase
			chase_event.emit("⚡ LIGHTNING ZONE SHRINKING!", Color(0.32, 0.86, 1.0), 0, -1)
	match_timer_updated.emit(match_time_left)
	_timer_sync_accum += delta
	if is_network_active() and is_host_active() and _timer_sync_accum >= 0.5:
		_timer_sync_accum = 0.0
		sync_match_timer_rpc.rpc(match_time_left)
	if match_time_left <= 0.0:
		if is_chase_mode() and chase_elimination and not chase_chaser_won:
			if not chase_reveal_active:
				start_chase_reveal("TIME'S UP! REVEALING ALL PLAYERS...")
		else:
			finish_match()


@rpc("authority", "call_remote", "unreliable")
func sync_match_timer_rpc(t_left: float) -> void:
	match_time_left = t_left
	if is_chase_mode():
		var z_phase: int = get_chase_zone_phase()
		if z_phase > _chase_zone_last_phase:
			_chase_zone_last_phase = z_phase
			chase_event.emit("⚡ LIGHTNING ZONE SHRINKING!", Color(0.32, 0.86, 1.0), 0, -1)
	match_timer_updated.emit(match_time_left)


func _get_chase_zone_schedule() -> Vector3:
	var total_mins: int = maxi(2, match_duration_minutes)
	var total_sec: float = float(total_mins) * 60.0
	var interval_sec: float = 60.0
	if total_mins <= 2:
		interval_sec = 30.0
	elif total_mins <= 5:
		interval_sec = 60.0
	elif total_mins <= 10:
		interval_sec = 120.0
	else:
		interval_sec = 300.0
	var num_phases: int = maxi(1, int(floor(total_sec / interval_sec)) - 1)
	return Vector3(total_sec, interval_sec, float(num_phases))


func get_chase_zone_phase() -> int:
	if not is_chase_mode():
		return 0
	var sched: Vector3 = _get_chase_zone_schedule()
	var total_sec: float = sched.x
	var interval_sec: float = sched.y
	var num_phases: int = int(sched.z)
	var phase: int = 0
	for k in range(1, num_phases + 1):
		if match_time_left <= total_sec - float(k) * interval_sec:
			phase = k
	return phase


func get_chase_zone_rect(arena_size: Vector2) -> Rect2:
	var w: float = arena_size.x
	var h: float = arena_size.y
	if not is_chase_mode():
		return Rect2(-w * 0.25, -h * 0.25, w * 1.5, h * 1.5)
	var sched: Vector3 = _get_chase_zone_schedule()
	var total_sec: float = sched.x
	var interval_sec: float = sched.y
	var num_phases: int = int(sched.z)
	var progress: float = 0.0
	for k in range(1, num_phases + 1):
		var t_trig: float = total_sec - float(k) * interval_sec
		if match_time_left <= t_trig:
			var pt: float = clampf((t_trig - match_time_left) / CHASE_ZONE_SHRINK_SEC, 0.0, 1.0)
			var smooth_t: float = pt * pt * (3.0 - 2.0 * pt)
			progress = (float(k - 1) + smooth_t) / float(num_phases)
	var inset_x: float = lerpf(-0.25, 0.25, progress) * w
	var inset_y: float = lerpf(-0.25, 0.25, progress) * h
	return Rect2(inset_x, inset_y, w - inset_x * 2.0, h - inset_y * 2.0)


func get_sorted_rankings() -> Array:
	var rows: Array = []
	for pid in players.keys():
		var d: Dictionary = players[pid].duplicate()
		d["peer_id"] = pid
		d["is_bot"] = false
		if is_chase_mode():
			d["score"] = get_chase_score(pid)
			d["is_chaser"] = (pid == chase_chaser_id)
		rows.append(d)
	for bid in bot_stats.keys():
		var bd: Dictionary = bot_stats[bid].duplicate()
		bd["peer_id"] = bid
		bd["is_bot"] = true
		if is_chase_mode():
			bd["score"] = get_chase_score(bid)
			bd["is_chaser"] = (bid == chase_chaser_id)
		rows.append(bd)
	if is_chase_mode():
		rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var pa: int = int(a.get("peer_id", -1))
			var pb: int = int(b.get("peer_id", -1))
			if chase_elimination:
				if chase_chaser_won:
					if pa == chase_chaser_id:
						return true
					if pb == chase_chaser_id:
						return false
					var ia: int = chase_caught_order.find(pa)
					var ib: int = chase_caught_order.find(pb)
					if ia != ib:
						return ia > ib  # Last caught = 2nd place, etc.
				else:
					# Time expired: chaser is the loser (always last)
					if pa == chase_chaser_id:
						return false
					if pb == chase_chaser_id:
						return true
			var sa: int = int(a.get("score", 0))
			var sb: int = int(b.get("score", 0))
			if sa != sb:
				return sa > sb
			return int(a.get("kills", 0)) > int(b.get("kills", 0))
		)
		return rows
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ka: int = int(a.get("kills", 0))
		var kb: int = int(b.get("kills", 0))
		if ka != kb:
			return ka > kb
		var aa: int = int(a.get("assists", 0))
		var ab: int = int(b.get("assists", 0))
		if aa != ab:
			return aa > ab
		var da: int = int(a.get("deaths", 0))
		var db: int = int(b.get("deaths", 0))
		if da != db:
			return da < db
		var ca: int = int(a.get("combos", 0))
		var cb: int = int(b.get("combos", 0))
		if ca != cb:
			return ca > cb
		return int(a.get("max_combo", 0)) > int(b.get("max_combo", 0))
	)
	return rows


func finish_match() -> void:
	if match_over:
		return
	var rankings: Array = get_sorted_rankings()
	if is_chase_mode() and chase_elimination and not chase_chaser_won and not rankings.is_empty():
		var survivors: Array[int] = []
		for r in rankings:
			var pid: int = int((r as Dictionary).get("peer_id", -1))
			if pid != chase_chaser_id and not (pid in chase_caught_order):
				survivors.append(pid)
		# Only award +5000 if literally 1 runner survived (the last remaining!)
		if survivors.size() == 1:
			add_chase_score(survivors[0], 5000)
			rankings = get_sorted_rankings()
	var winner_text: String = "MATCH COMPLETE!"
	if not rankings.is_empty():
		var top: Dictionary = rankings[0]
		if is_gun_master_mode() and gun_master_winner_id != 0:
			winner_text = "%s IS THE WEAPON MASTER!" % gun_master_winner_name.to_upper()
		elif is_chase_mode():
			if chase_elimination and chase_chaser_won:
				winner_text = "CHASER %s WINS!" % str(top.get("name", "Player")).to_upper()
			elif chase_elimination:
				winner_text = "%s WINS! (CHASER FAILED)" % str(top.get("name", "Player")).to_upper()
			else:
				winner_text = "%s WINS! (%d PTS)" % [str(top.get("name", "Player")).to_upper(), int(top.get("score", 0))]
		elif is_team_mode():
			var max_teams: int = maxi(2, team_count)
			var team_kills: Array[int] = []
			var team_assists: Array[int] = []
			var team_deaths: Array[int] = []
			team_kills.resize(max_teams)
			team_assists.resize(max_teams)
			team_deaths.resize(max_teams)
			team_kills.fill(0)
			team_assists.fill(0)
			team_deaths.fill(0)
			for r in rankings:
				if r is Dictionary:
					var rd: Dictionary = r as Dictionary
					var tid: int = clampi(int(rd.get("team", 0)), 0, max_teams - 1)
					team_kills[tid] += int(rd.get("kills", 0))
					team_assists[tid] += int(rd.get("assists", 0))
					team_deaths[tid] += int(rd.get("deaths", 0))
			var active_teams: Array[int] = get_active_team_ids()
			var best_t: int = active_teams[0]
			var tied_t: bool = false
			for ti in range(1, active_teams.size()):
				var t: int = active_teams[ti]
				if team_kills[t] > team_kills[best_t]:
					best_t = t
					tied_t = false
				elif team_kills[t] == team_kills[best_t]:
					if team_assists[t] > team_assists[best_t]:
						best_t = t
						tied_t = false
					elif team_assists[t] == team_assists[best_t]:
						if team_deaths[t] < team_deaths[best_t]:
							best_t = t
							tied_t = false
						elif team_deaths[t] == team_deaths[best_t]:
							tied_t = true
			if tied_t:
				winner_text = "DRAW!"
			else:
				var t_name: String = TEAM_NAMES[best_t] if best_t < TEAM_NAMES.size() else ("TEAM %d" % (best_t + 1))
				if active_teams.size() == 2:
					var other_t: int = active_teams[1] if active_teams[0] == best_t else active_teams[0]
					winner_text = "%s WINS! (%d - %d)" % [t_name.to_upper(), team_kills[best_t], team_kills[other_t]]
				else:
					winner_text = "%s WINS! (%d KILLS)" % [t_name.to_upper(), team_kills[best_t]]
		else:
			var tied: bool = false
			if rankings.size() > 1:
				var s: Dictionary = rankings[1]
				if int(top.get("kills", 0)) == int(s.get("kills", 0)) and int(top.get("assists", 0)) == int(s.get("assists", 0)) and int(top.get("deaths", 0)) == int(s.get("deaths", 0)) and int(top.get("combos", 0)) == int(s.get("combos", 0)):
					tied = true
			winner_text = "DRAW!" if tied else ("%s WINS!" % str(top.get("name", "Player")).to_upper())
	if is_network_active():
		end_match_rpc.rpc(winner_text, rankings)
	else:
		_apply_match_end(winner_text, rankings)


@rpc("authority", "call_local", "reliable")
func end_match_rpc(winner_text: String, rankings: Array) -> void:
	_apply_match_end(winner_text, rankings)


func _apply_match_end(winner_text: String, rankings: Array) -> void:
	if match_over:
		return
	match_over = true
	match_in_progress = false
	match_time_left = 0.0
	match_timer_updated.emit(0.0)
	if not is_test_mode():
		var my_id: int = multiplayer.get_unique_id() if is_network_active() else 1
		var local_won: bool = (not rankings.is_empty()) and int((rankings[0] as Dictionary).get("peer_id", (rankings[0] as Dictionary).get("id", -1))) == my_id
		if is_team_mode() and not rankings.is_empty():
			var my_team: int = int(players.get(my_id, {}).get("team", local_team))
			var my_t_name: String = (TEAM_NAMES[my_team] if my_team >= 0 and my_team < TEAM_NAMES.size() else ("TEAM %d" % (my_team + 1))).to_upper()
			local_won = winner_text.begins_with(my_t_name + " WINS")
		ProfileManager.add_coins(ProfileManager.get_win_reward() if local_won else ProfileManager.get_match_reward())
		if has_node("/root/AchievementManager"):
			get_node("/root/AchievementManager").record_match_end(local_won)
		var compact_rows: Array = []
		var my_kills: int = 0
		var my_deaths: int = 0
		var my_assists: int = 0
		var my_combo: int = 0
		for r in rankings:
			if not (r is Dictionary):
				continue
			var rd: Dictionary = r as Dictionary
			var pid_val: int = int(rd.get("peer_id", rd.get("id", -1)))
			var is_me: bool = (pid_val == my_id) and not bool(rd.get("is_bot", false))
			var rk: int = int(rd.get("kills", 0))
			var ra: int = int(rd.get("assists", 0))
			var rde: int = int(rd.get("deaths", 0))
			var rc: int = int(rd.get("max_combo", rd.get("combos", 0)))
			var rscore: int = maxi(0, rk * 100 + ra * 25 - rde * 10)
			if is_me:
				my_kills = rk
				my_deaths = rde
				my_assists = ra
				my_combo = rc
			compact_rows.append({
				"name": str(rd.get("name", "Player")),
				"kills": rk,
				"assists": ra,
				"deaths": rde,
				"max_combo": rc,
				"score": rscore,
				"is_bot": bool(rd.get("is_bot", false)),
				"is_me": is_me,
				"team": int(rd.get("team", 0))
			})
		var my_score: int = maxi(0, my_kills * 100 + my_assists * 25 - my_deaths * 10 + (150 if local_won else 0))
		var mode_str: String = "Chase" if is_chase_mode() else (("Agent Clash" if is_agent_clash_mode() else "Gun Game") + (" (Teams)" if is_team_mode() else ""))
		var map_str: String = MAP_NAMES[clampi(selected_map_id, 0, MAP_NAMES.size() - 1)]
		ProfileManager.record_match_result({
			"category": "local" if is_network_active() else "solo",
			"timestamp": Time.get_datetime_string_from_system(false, true),
			"unix_time": int(Time.get_unix_time_from_system()),
			"mode": mode_str,
			"map_name": map_str,
			"winner": winner_text,
			"local_won": local_won,
			"local_name": local_player_name,
			"score": my_score,
			"kills": my_kills,
			"deaths": my_deaths,
			"assists": my_assists,
			"max_combo": my_combo,
			"rankings": compact_rows,
			"killed_by_me": local_killed_counts.duplicate(true),
			"killed_me": killed_local_counts.duplicate(true)
		})
	match_ended.emit(winner_text, rankings)


func send_chat_message(msg: String) -> void:
	var clean: String = msg.strip_edges().substr(0, 80)
	if clean.is_empty():
		return
	var sender: String = local_player_name
	if is_network_active():
		send_chat_rpc.rpc(sender, clean)
	else:
		chat_message_received.emit(sender, clean)


@rpc("any_peer", "call_local", "reliable")
func send_chat_rpc(sender_name: String, message: String) -> void:
	chat_message_received.emit(sender_name, message)


func toggle_interactable(inter_idx: int, new_state: bool) -> void:
	if is_network_active():
		toggle_interactable_rpc.rpc(inter_idx, new_state)
	else:
		interactable_toggled.emit(inter_idx, new_state)


@rpc("any_peer", "call_local", "reliable")
func toggle_interactable_rpc(inter_idx: int, new_state: bool) -> void:
	interactable_toggled.emit(inter_idx, new_state)


func detonate_barrel(inter_idx: int, attacker_id: int, attacker_name: String, attacker_team: int) -> void:
	if is_network_active():
		detonate_barrel_rpc.rpc(inter_idx, attacker_id, attacker_name, attacker_team)
	else:
		barrel_detonated.emit(inter_idx, attacker_id, attacker_name, attacker_team)


@rpc("any_peer", "call_local", "reliable")
func detonate_barrel_rpc(inter_idx: int, attacker_id: int, attacker_name: String, attacker_team: int) -> void:
	barrel_detonated.emit(inter_idx, attacker_id, attacker_name, attacker_team)


func consume_crate(crate_idx: int, next_val: int) -> void:
	if is_network_active():
		consume_crate_rpc.rpc(crate_idx, next_val)
	else:
		crate_consumed.emit(crate_idx, next_val)


@rpc("any_peer", "call_local", "reliable")
func consume_crate_rpc(crate_idx: int, next_val: int) -> void:
	crate_consumed.emit(crate_idx, next_val)


func relocate_ult_pickup(ult_idx: int, new_pos: Vector2) -> void:
	if is_network_active():
		relocate_ult_pickup_rpc.rpc(ult_idx, new_pos)
	else:
		ult_pickup_relocated.emit(ult_idx, new_pos)


@rpc("any_peer", "call_local", "reliable")
func relocate_ult_pickup_rpc(ult_idx: int, new_pos: Vector2) -> void:
	ult_pickup_relocated.emit(ult_idx, new_pos)


func sync_mine_event(action: String, mine_id: int, pos: Vector2) -> void:
	if is_network_active():
		if is_host_active():
			sync_mine_event_rpc.rpc(action, mine_id, pos)
	else:
		mine_event.emit(action, mine_id, pos)


@rpc("authority", "call_local", "reliable")
func sync_mine_event_rpc(action: String, mine_id: int, pos: Vector2) -> void:
	mine_event.emit(action, mine_id, pos)


var _loading_layer: CanvasLayer = null
var _loading_bg: ColorRect = null
var _loading_title_lbl: Label = null
var _loading_bar: ProgressBar = null
var _loading_pct_lbl: Label = null
var _loading_scene_path: String = ""
var _loading_display_pct: float = 0.0
var _loading_reveal_frames: int = 0
var _loading_waiting_packed: bool = false


func _ensure_loading_overlay() -> void:
	if is_instance_valid(_loading_layer):
		return
	_loading_layer = CanvasLayer.new()
	_loading_layer.layer = 128
	_loading_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	_loading_layer.visible = false
	add_child(_loading_layer)

	_loading_bg = ColorRect.new()
	_loading_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_bg.color = Color(0.05, 0.08, 0.14, 1.0)
	_loading_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	_loading_layer.add_child(_loading_bg)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_layer.add_child(center)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(460, 128)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.20, 0.96)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 2
	sb.border_color = Color(0.28, 0.78, 0.98, 0.85)
	sb.corner_radius_top_left = 14
	sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_right = 14
	sb.corner_radius_bottom_left = 14
	sb.content_margin_left = 26
	sb.content_margin_right = 26
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	card.add_theme_stylebox_override("panel", sb)
	center.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	_loading_title_lbl = Label.new()
	_loading_title_lbl.text = "LOADING..."
	_loading_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_title_lbl.add_theme_font_size_override("font_size", 20)
	_loading_title_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	vb.add_child(_loading_title_lbl)

	_loading_bar = ProgressBar.new()
	_loading_bar.min_value = 0.0
	_loading_bar.max_value = 100.0
	_loading_bar.value = 0.0
	_loading_bar.show_percentage = false
	_loading_bar.custom_minimum_size = Vector2(0, 22)
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.04, 0.06, 0.10, 1.0)
	bar_bg.border_width_left = 1
	bar_bg.border_width_top = 1
	bar_bg.border_width_right = 1
	bar_bg.border_width_bottom = 1
	bar_bg.border_color = Color(0.22, 0.36, 0.52, 0.9)
	bar_bg.corner_radius_top_left = 8
	bar_bg.corner_radius_top_right = 8
	bar_bg.corner_radius_bottom_right = 8
	bar_bg.corner_radius_bottom_left = 8
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.22, 0.82, 1.0, 1.0)
	bar_fill.corner_radius_top_left = 7
	bar_fill.corner_radius_top_right = 7
	bar_fill.corner_radius_bottom_right = 7
	bar_fill.corner_radius_bottom_left = 7
	_loading_bar.add_theme_stylebox_override("background", bar_bg)
	_loading_bar.add_theme_stylebox_override("fill", bar_fill)
	vb.add_child(_loading_bar)

	_loading_pct_lbl = Label.new()
	_loading_pct_lbl.text = "0%"
	_loading_pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_pct_lbl.add_theme_font_size_override("font_size", 14)
	_loading_pct_lbl.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
	vb.add_child(_loading_pct_lbl)


func is_scene_loading() -> bool:
	return _loading_waiting_packed or _loading_reveal_frames > 0


func _load_scene_with_bar(scene_path: String, title_text: String) -> void:
	invalidate_players_cache()
	if _loading_scene_path == scene_path and (_loading_waiting_packed or _loading_reveal_frames > 0):
		return
	if get_tree() != null:
		get_tree().paused = false
	_ensure_loading_overlay()
	_loading_scene_path = scene_path
	_loading_display_pct = 8.0
	_loading_reveal_frames = 0
	_loading_waiting_packed = true
	_loading_title_lbl.text = title_text
	_loading_bar.value = _loading_display_pct
	_loading_pct_lbl.text = "%d%%" % int(_loading_display_pct)
	_loading_layer.visible = true
	var err: Error = ResourceLoader.load_threaded_request(scene_path, "", true)
	if err != OK:
		_loading_waiting_packed = false
		_loading_scene_path = ""
		_loading_layer.visible = false
		get_tree().change_scene_to_file(scene_path)


func _tick_scene_loading(delta: float) -> void:
	if _loading_reveal_frames > 0:
		_loading_reveal_frames -= 1
		if _loading_reveal_frames == 1:
			_loading_display_pct = 100.0
			if is_instance_valid(_loading_bar):
				_loading_bar.value = 100.0
			if is_instance_valid(_loading_pct_lbl):
				_loading_pct_lbl.text = "100%"
		elif _loading_reveal_frames <= 0 and is_instance_valid(_loading_layer):
			_loading_layer.visible = false
			_loading_scene_path = ""
		return
	if not _loading_waiting_packed or _loading_scene_path.is_empty():
		return
	var prog: Array = []
	var st: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(_loading_scene_path, prog)
	if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		var target_pct: float = 12.0
		if not prog.is_empty():
			target_pct = maxf(target_pct, float(prog[0]) * 85.0)
		_loading_display_pct = clampf(maxf(_loading_display_pct + delta * 45.0, target_pct), 0.0, 85.0)
		_loading_bar.value = _loading_display_pct
		_loading_pct_lbl.text = "%d%%" % int(round(_loading_display_pct))
	elif st == ResourceLoader.THREAD_LOAD_LOADED:
		_loading_display_pct = 90.0
		_loading_bar.value = 90.0
		_loading_pct_lbl.text = "90%"
		_loading_waiting_packed = false
		var packed := ResourceLoader.load_threaded_get(_loading_scene_path) as PackedScene
		if packed != null:
			get_tree().change_scene_to_packed(packed)
			_loading_reveal_frames = 2
		else:
			_loading_layer.visible = false
			get_tree().change_scene_to_file(_loading_scene_path)
			_loading_scene_path = ""
	else:
		_loading_waiting_packed = false
		_loading_layer.visible = false
		var fallback_path: String = _loading_scene_path
		_loading_scene_path = ""
		get_tree().change_scene_to_file(fallback_path)


func go_to_arena() -> void:
	match_over = false
	reset_gun_master_state()
	if not is_test_mode() and not ProfileManager.is_agent_unlocked(ProfileManager.archetype_id, false):
		ProfileManager.apply_archetype_preset(0, false)
	stop_lan_discovery()
	_load_scene_with_bar("res://scenes/Arena.tscn", "LOADING ARENA...")


func go_to_lobby() -> void:
	_load_scene_with_bar("res://scenes/Lobby.tscn", "LOADING LOBBY...")


func go_to_main_menu() -> void:
	if get_tree() != null:
		get_tree().paused = false
	stop_lan_discovery()
	_load_scene_with_bar("res://scenes/MainMenu.tscn", "LOADING MAIN MENU...")


func go_to_avatar_garage() -> void:
	stop_lan_discovery()
	_load_scene_with_bar("res://scenes/AvatarGarage.tscn", "LOADING CUSTOMIZATION...")


func go_to_settings() -> void:
	stop_lan_discovery()
	_load_scene_with_bar("res://scenes/SettingsMenu.tscn", "LOADING SETTINGS...")


var _cam_rect_frame: int = -1
var _cam_rect_cache: Dictionary = {}
var culling_enabled: bool = true
var debug_cull_visual: bool = false


func get_camera_view_rect(node: Node, margin: float = 280.0) -> Rect2:
	if not culling_enabled or node == null or not node.is_inside_tree():
		return Rect2(-100000.0, -100000.0, 200000.0, 200000.0)
	var vp: Viewport = node.get_viewport()
	if vp == null:
		return Rect2(-100000.0, -100000.0, 200000.0, 200000.0)
	var frame: int = Engine.get_process_frames()
	if frame != _cam_rect_frame:
		_cam_rect_frame = frame
		_cam_rect_cache.clear()
	var vp_id: int = vp.get_instance_id()
	var base_r: Rect2
	if _cam_rect_cache.has(vp_id):
		base_r = _cam_rect_cache[vp_id]
	else:
		var cam: Camera2D = vp.get_camera_2d()
		if cam == null:
			base_r = Rect2(-100000.0, -100000.0, 200000.0, 200000.0)
		else:
			var vsz: Vector2 = vp.get_visible_rect().size / Vector2(maxf(cam.zoom.x, 0.08), maxf(cam.zoom.y, 0.08))
			var center: Vector2 = cam.get_screen_center_position()
			base_r = Rect2(center - vsz * 0.5, vsz)
		_cam_rect_cache[vp_id] = base_r
	if debug_cull_visual and base_r.size.x < 50000.0:
		return base_r.grow_individual(-base_r.size.x * 0.24, -base_r.size.y * 0.24, -base_r.size.x * 0.24, -base_r.size.y * 0.24)
	return base_r.grow(margin)


func is_pos_in_camera_view(node: Node2D, margin: float = 280.0) -> bool:
	if node == null or not node.is_inside_tree():
		return true
	return get_camera_view_rect(node, margin).has_point(node.global_position)


var _players_cache_frame: int = -1
var _players_cache_phys: int = -1
var _players_cache: Array[Node] = []


func invalidate_players_cache() -> void:
	_players_cache_frame = -1
	_players_cache_phys = -1
	_players_cache = []


func get_players_cached() -> Array[Node]:
	var tree: SceneTree = get_tree()
	if tree == null:
		return []
	var pf: int = Engine.get_process_frames()
	var phf: int = Engine.get_physics_frames()
	if pf != _players_cache_frame or phf != _players_cache_phys:
		_players_cache_frame = pf
		_players_cache_phys = phf
		_players_cache = tree.get_nodes_in_group("players")
	return _players_cache


var _shared_ray_query: PhysicsRayQueryParameters2D = null
var _empty_ray_excl: Array[RID] = []


func make_ray_query(from_pos: Vector2, to_pos: Vector2, mask: int = 1, excl: Array[RID] = _empty_ray_excl, collide_areas: bool = false, hit_inside: bool = false) -> PhysicsRayQueryParameters2D:
	if _shared_ray_query == null:
		_shared_ray_query = PhysicsRayQueryParameters2D.new()
	_shared_ray_query.from = from_pos
	_shared_ray_query.to = to_pos
	_shared_ray_query.collision_mask = mask
	_shared_ray_query.exclude = excl
	_shared_ray_query.collide_with_areas = collide_areas
	_shared_ray_query.collide_with_bodies = true
	_shared_ray_query.hit_from_inside = hit_inside
	return _shared_ray_query
