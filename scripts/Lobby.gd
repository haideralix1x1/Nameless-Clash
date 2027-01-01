extends Control

const UIStyle = preload("res://scripts/UIStyle.gd")
const TEX_BG: Texture2D = preload("res://assets/tilemaps/bgs/bg_main_menu_hd.webp")

var _name_input: LineEdit
var _room_input: LineEdit
var _ip_input: LineEdit
var _status_label: Label
var _room_ip_banner: Label
var _players_box: GridContainer
var _lan_list_box: VBoxContainer
var _start_btn: Button
var _make_leader_btn: Button
var _ready_btn: Button
var _selected_peer_id: int = -1
var _local_ready: bool = true
var _wait_host_label: Label
var _host_btn: Button
var _join_btn: Button
var _join_row: HBoxContainer
var _disconnect_btn: Button
var _mode_opt: OptionButton
var _map_opt: OptionButton
var _team_toggle_btn: Button
var _team_bar_row: HBoxContainer
var _lobby_team_btn: Button
var _lobby_balance_btn: Button
var _lobby_team_hint: Label
var _bot_minus_btn: Button
var _bot_plus_btn: Button
var _bot_count_label: Label
var _bot_diff_opt: OptionButton
var _local_bot_count: int = 3

var _chk_unlimited_jetpack: CheckBox
var _chk_random_guns: CheckBox
var _chk_gun_master: CheckBox
var _chk_chase_elim: CheckBox
var _chk_only_pistols: CheckBox
var _chk_allow_snipers: CheckBox
var _chk_allow_shotguns: CheckBox
var _chk_allow_explosives: CheckBox
var _gravity_slider: HSlider
var _gravity_val_lbl: Label
var _jet_speed_slider: HSlider
var _jet_speed_val_lbl: Label
var _syncing_rules_ui: bool = false
var _left_panel: PanelContainer
var _lan_sep: HSeparator
var _lan_hdr: Label
var _lan_scroll: ScrollContainer

var _draft_overlay: ColorRect
var _draft_timer_lbl: Label
var _draft_roster_box: VBoxContainer
var _draft_agent_btns: Array[Button] = []
var _draft_info_lbl: Label
var _draft_lock_btn: Button
var _draft_selected_arch: int = 0
var _head_icon_cache: Dictionary = {}


func _ready() -> void:
	SettingsManager.play_bgm("menu")
	if not NetworkManager.is_network_active():
		NetworkManager.bot_count = 0
	_local_bot_count = NetworkManager.bot_count
	_build_ui()
	_build_draft_overlay()
	NetworkManager.player_list_updated.connect(_refresh_players)
	NetworkManager.match_settings_updated.connect(_refresh_match_settings_ui)
	NetworkManager.game_rules_updated.connect(func():
		_refresh_rules_ui()
		_refresh_players()
	)
	NetworkManager.lan_servers_updated.connect(_refresh_lan_servers)
	NetworkManager.connection_succeeded.connect(_on_connected)
	NetworkManager.connection_failed.connect(_on_conn_failed)
	NetworkManager.server_disconnected.connect(_on_server_disconnected)
	NetworkManager.agent_draft_started.connect(_on_agent_draft_started)
	NetworkManager.agent_draft_updated.connect(_refresh_agent_draft_ui)

	NetworkManager.start_lan_discovery()
	_refresh_players()
	_refresh_match_settings_ui()
	_refresh_controls_state()


func _exit_tree() -> void:
	NetworkManager.stop_lan_discovery()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		NetworkManager.go_to_main_menu()


func _variant_for_color(col: Color) -> String:
	if col.r > 0.80 and col.g < 0.45 and col.b < 0.45:
		return "red"
	if col.r > 0.80 and col.g > 0.72 and col.b < 0.45:
		return "yellow"
	if col.r > 0.80 and col.g > 0.40:
		return "orange"
	if col.g > 0.75 and col.r < 0.52:
		return "green"
	if col.b > 0.80 and col.r > 0.58 and col.g < 0.65:
		return "purple"
	if col.b > 0.82 and col.g > 0.68:
		return "sky"
	return "blue"


func _make_style(bg: Color, border: Color, _corner: int = 12, margin_h: int = 14, margin_v: int = 10) -> StyleBox:
	var variant: String = _variant_for_color(border)
	if margin_h >= 14:
		return UIStyle.make_panel_stylebox("gold" if (variant == "yellow" or variant == "orange") else "cyan", margin_h, margin_v)
	return UIStyle.make_card_stylebox(variant, Color(1.0, 1.0, 1.0, maxf(bg.a, 0.95)), margin_h, margin_v)


func _style_button(btn: Button, _bg: Color, border: Color, _corner: int = 10) -> void:
	var icon_name: String = "" if btn.icon != null else UIStyle.infer_icon_for_text(btn.text)
	UIStyle.style_layer_button(btn, _variant_for_color(border), icon_name, 14, 10)


func _build_ui() -> void:
	var bg := TextureRect.new()
	bg.texture = TEX_BG
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var vignette := ColorRect.new()
	vignette.color = Color(0.02, 0.04, 0.09, 0.44)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(vignette)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)
	UIStyle.apply_safe_area_to_margin(margin, 18, 10, 18, 10)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	margin.add_child(root_v)

	# Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root_v.add_child(header)

	var menu_btn := Button.new()
	menu_btn.text = "< MENU"
	menu_btn.custom_minimum_size = Vector2(158, 50)
	menu_btn.add_theme_font_size_override("font_size", 18)
	_style_button(menu_btn, Color(0.14, 0.18, 0.26, 0.95), Color(0.55, 0.72, 0.95))
	menu_btn.pressed.connect(func(): NetworkManager.go_to_main_menu())
	header.add_child(menu_btn)

	var title := Label.new()
	title.text = "WIFI MULTIPLAYER"
	title.add_theme_font_size_override("font_size", 26)
	title.modulate = Color(1.0, 0.84, 0.28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var garage_btn := Button.new()
	garage_btn.text = "CUSTOMIZE HERO"
	garage_btn.custom_minimum_size = Vector2(228, 50)
	garage_btn.add_theme_font_size_override("font_size", 17)
	_style_button(garage_btn, Color(0.20, 0.12, 0.30, 0.95), Color(0.82, 0.48, 1.0))
	garage_btn.pressed.connect(func(): NetworkManager.go_to_avatar_garage())
	header.add_child(garage_btn)

	# Room Status Bar
	var status_panel := PanelContainer.new()
	status_panel.add_theme_stylebox_override("panel", _make_style(Color(0.06, 0.09, 0.14, 0.92), Color(0.28, 0.65, 0.95, 0.85)))
	root_v.add_child(status_panel)

	var sr_row := HBoxContainer.new()
	status_panel.add_child(sr_row)

	_status_label = Label.new()
	_status_label.text = "Host a room or tap a nearby Wi-Fi game to join!"
	_status_label.modulate = Color(0.75, 0.92, 1.0)
	_status_label.add_theme_font_size_override("font_size", 16)
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sr_row.add_child(_status_label)

	_room_ip_banner = Label.new()
	_room_ip_banner.text = "Room IP: " + NetworkManager.get_primary_local_ip()
	_room_ip_banner.modulate = Color(0.55, 0.98, 0.72)
	_room_ip_banner.add_theme_font_size_override("font_size", 16)
	sr_row.add_child(_room_ip_banner)

	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 16)
	root_v.add_child(cols)

	# Left Column: Match Setup & Connect
	_left_panel = PanelContainer.new()
	_left_panel.custom_minimum_size = Vector2(310, 0)
	_left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_panel.add_theme_stylebox_override("panel", _make_style(Color(0.07, 0.1, 0.16, 0.94), Color(0.26, 0.58, 0.9, 0.88)))
	cols.add_child(_left_panel)

	var left_scroll := ScrollContainer.new()
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_left_panel.add_child(left_scroll)

	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 10)
	left_scroll.add_child(lv)

	var name_row := HBoxContainer.new()
	lv.add_child(name_row)
	var name_lbl := Label.new()
	name_lbl.text = "Your Name:"
	name_lbl.custom_minimum_size = Vector2(115, 0)
	name_lbl.add_theme_font_size_override("font_size", 16)
	name_row.add_child(name_lbl)
	_name_input = LineEdit.new()
	_name_input.text = ProfileManager.player_name
	_name_input.custom_minimum_size = Vector2(0, 42)
	_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_input.text_changed.connect(func(new_t: String):
		NetworkManager.update_local_profile(new_t, NetworkManager.local_color_index)
	)
	name_row.add_child(_name_input)

	var room_row := HBoxContainer.new()
	lv.add_child(room_row)
	var room_lbl := Label.new()
	room_lbl.text = "Room Name:"
	room_lbl.custom_minimum_size = Vector2(115, 0)
	room_lbl.add_theme_font_size_override("font_size", 16)
	room_row.add_child(room_lbl)
	_room_input = LineEdit.new()
	_room_input.text = NetworkManager.local_room_name
	_room_input.custom_minimum_size = Vector2(0, 42)
	_room_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room_row.add_child(_room_input)

	lv.add_child(HSeparator.new())

	var match_hdr := Label.new()
	match_hdr.text = "MATCH SETTINGS"
	match_hdr.add_theme_font_size_override("font_size", 16)
	match_hdr.modulate = Color(1.0, 0.80, 0.28)
	lv.add_child(match_hdr)

	var mode_row := HBoxContainer.new()
	lv.add_child(mode_row)
	var mode_lbl := Label.new()
	mode_lbl.text = "Game Mode:"
	mode_lbl.custom_minimum_size = Vector2(115, 0)
	mode_lbl.add_theme_font_size_override("font_size", 15)
	mode_row.add_child(mode_lbl)
	_mode_opt = OptionButton.new()
	_mode_opt.custom_minimum_size = Vector2(0, 42)
	for m_name in NetworkManager.MODE_NAMES:
		_mode_opt.add_item(m_name)
	_mode_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_layer_button(_mode_opt, "dark", "", 12, 6)
	_mode_opt.item_selected.connect(_on_match_config_changed)
	mode_row.add_child(_mode_opt)

	var team_row := HBoxContainer.new()
	lv.add_child(team_row)
	var team_lbl := Label.new()
	team_lbl.text = "Your Team:"
	team_lbl.custom_minimum_size = Vector2(115, 0)
	team_lbl.add_theme_font_size_override("font_size", 15)
	team_row.add_child(team_lbl)
	_team_toggle_btn = Button.new()
	_team_toggle_btn.custom_minimum_size = Vector2(0, 44)
	_team_toggle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_team_toggle_btn.add_theme_font_size_override("font_size", 16)
	_team_toggle_btn.pressed.connect(_on_toggle_team_pressed)
	team_row.add_child(_team_toggle_btn)

	var map_row := HBoxContainer.new()
	lv.add_child(map_row)
	var map_lbl := Label.new()
	map_lbl.text = "Battle Map:"
	map_lbl.custom_minimum_size = Vector2(115, 0)
	map_lbl.add_theme_font_size_override("font_size", 15)
	map_row.add_child(map_lbl)
	_map_opt = OptionButton.new()
	_map_opt.custom_minimum_size = Vector2(0, 42)
	for map_name in NetworkManager.MAP_NAMES:
		_map_opt.add_item(map_name)
	_map_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_layer_button(_map_opt, "dark", "", 12, 6)
	_map_opt.item_selected.connect(_on_match_config_changed)
	map_row.add_child(_map_opt)

	var bot_row := HBoxContainer.new()
	bot_row.add_theme_constant_override("separation", 8)
	lv.add_child(bot_row)
	var bot_lbl := Label.new()
	bot_lbl.text = "AI Bots:"
	bot_lbl.custom_minimum_size = Vector2(115, 0)
	bot_lbl.add_theme_font_size_override("font_size", 15)
	bot_row.add_child(bot_lbl)

	_bot_minus_btn = Button.new()
	_bot_minus_btn.text = "-"
	_bot_minus_btn.custom_minimum_size = Vector2(48, 44)
	_bot_minus_btn.add_theme_font_size_override("font_size", 20)
	_style_button(_bot_minus_btn, Color(0.14, 0.20, 0.30), Color(0.45, 0.72, 0.98))
	_bot_minus_btn.pressed.connect(_step_bot_count.bind(-1))
	bot_row.add_child(_bot_minus_btn)

	_bot_count_label = Label.new()
	_bot_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bot_count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bot_count_label.add_theme_font_size_override("font_size", 17)
	_bot_count_label.modulate = Color(1.0, 0.88, 0.42)
	bot_row.add_child(_bot_count_label)

	_bot_plus_btn = Button.new()
	_bot_plus_btn.text = "+"
	_bot_plus_btn.custom_minimum_size = Vector2(48, 44)
	_bot_plus_btn.add_theme_font_size_override("font_size", 20)
	_style_button(_bot_plus_btn, Color(0.14, 0.20, 0.30), Color(0.45, 0.72, 0.98))
	_bot_plus_btn.pressed.connect(_step_bot_count.bind(1))
	bot_row.add_child(_bot_plus_btn)
	NetworkManager.bot_difficulty = 1

	lv.add_child(HSeparator.new())

	var rules_hdr := Label.new()
	rules_hdr.text = "MATCH RULES & WEAPON LIMITS"
	rules_hdr.add_theme_font_size_override("font_size", 14)
	rules_hdr.modulate = Color(0.68, 0.90, 1.0)
	lv.add_child(rules_hdr)

	var grav_row := HBoxContainer.new()
	grav_row.add_theme_constant_override("separation", 8)
	lv.add_child(grav_row)
	var grav_lbl := Label.new()
	grav_lbl.text = "Gravity (0-1):"
	grav_lbl.custom_minimum_size = Vector2(115, 0)
	grav_lbl.add_theme_font_size_override("font_size", 14)
	grav_row.add_child(grav_lbl)
	_gravity_slider = HSlider.new()
	_gravity_slider.min_value = 0.0
	_gravity_slider.max_value = 1.0
	_gravity_slider.step = 0.05
	_gravity_slider.value = NetworkManager.gravity_scale
	_gravity_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_tactical_slider(_gravity_slider)
	_gravity_slider.value_changed.connect(func(v: float):
		if is_instance_valid(_gravity_val_lbl):
			_gravity_val_lbl.text = "%.2fx" % v
		_on_rules_ui_changed()
	)
	grav_row.add_child(_gravity_slider)
	_gravity_val_lbl = Label.new()
	_gravity_val_lbl.text = "%.2fx" % NetworkManager.gravity_scale
	_gravity_val_lbl.custom_minimum_size = Vector2(52, 0)
	_gravity_val_lbl.add_theme_font_size_override("font_size", 14)
	grav_row.add_child(_gravity_val_lbl)

	var jet_row := HBoxContainer.new()
	jet_row.add_theme_constant_override("separation", 8)
	lv.add_child(jet_row)
	var jet_lbl := Label.new()
	jet_lbl.text = "Jet Speed (0.1-1):"
	jet_lbl.custom_minimum_size = Vector2(115, 0)
	jet_lbl.add_theme_font_size_override("font_size", 14)
	jet_row.add_child(jet_lbl)
	_jet_speed_slider = HSlider.new()
	_jet_speed_slider.min_value = 0.1
	_jet_speed_slider.max_value = 1.0
	_jet_speed_slider.step = 0.05
	_jet_speed_slider.value = NetworkManager.jet_speed_scale
	_jet_speed_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_tactical_slider(_jet_speed_slider)
	_jet_speed_slider.value_changed.connect(func(v: float):
		if is_instance_valid(_jet_speed_val_lbl):
			_jet_speed_val_lbl.text = "%.2fx" % v
		_on_rules_ui_changed()
	)
	jet_row.add_child(_jet_speed_slider)
	_jet_speed_val_lbl = Label.new()
	_jet_speed_val_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	_jet_speed_val_lbl.custom_minimum_size = Vector2(52, 0)
	_jet_speed_val_lbl.add_theme_font_size_override("font_size", 14)
	jet_row.add_child(_jet_speed_val_lbl)

	var rules_grid := GridContainer.new()
	rules_grid.columns = 2
	rules_grid.add_theme_constant_override("h_separation", 8)
	rules_grid.add_theme_constant_override("v_separation", 4)
	lv.add_child(rules_grid)

	_chk_unlimited_jetpack = _make_rule_checkbox("Unlimited Jetpack", NetworkManager.unlimited_jetpack)
	rules_grid.add_child(_chk_unlimited_jetpack)
	_chk_random_guns = _make_rule_checkbox("Random Guns", NetworkManager.random_guns_mode)
	rules_grid.add_child(_chk_random_guns)
	_chk_chase_elim = _make_rule_checkbox("Elimination Chase", NetworkManager.chase_elimination)
	rules_grid.add_child(_chk_chase_elim)
	_chk_only_pistols = _make_rule_checkbox("Pistols Only", NetworkManager.only_pistols)
	rules_grid.add_child(_chk_only_pistols)
	_chk_allow_snipers = _make_rule_checkbox("Allow Snipers", NetworkManager.allow_snipers)
	rules_grid.add_child(_chk_allow_snipers)
	_chk_allow_shotguns = _make_rule_checkbox("Allow Shotguns", NetworkManager.allow_shotguns)
	rules_grid.add_child(_chk_allow_shotguns)
	_chk_allow_explosives = _make_rule_checkbox("Allow Explosives", NetworkManager.allow_explosives)
	rules_grid.add_child(_chk_allow_explosives)

	lv.add_child(HSeparator.new())

	_host_btn = Button.new()
	_host_btn.text = "CREATE WIFI ROOM"
	_host_btn.custom_minimum_size = Vector2(0, 52)
	_host_btn.add_theme_font_size_override("font_size", 18)
	_style_button(_host_btn, Color(0.26, 0.15, 0.06, 0.96), Color(0.98, 0.58, 0.16))
	_host_btn.pressed.connect(_on_host_pressed)
	lv.add_child(_host_btn)

	_join_row = HBoxContainer.new()
	_join_row.add_theme_constant_override("separation", 8)
	lv.add_child(_join_row)
	_ip_input = LineEdit.new()
	_ip_input.placeholder_text = "Enter Friend's IP"
	_ip_input.text = NetworkManager.get_primary_local_ip()
	_ip_input.custom_minimum_size = Vector2(0, 48)
	_ip_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_join_row.add_child(_ip_input)
	_join_btn = Button.new()
	_join_btn.text = "JOIN GAME"
	_join_btn.custom_minimum_size = Vector2(130, 48)
	_join_btn.add_theme_font_size_override("font_size", 16)
	_style_button(_join_btn, Color(0.10, 0.22, 0.36, 0.95), Color(0.28, 0.74, 1.0))
	_join_btn.pressed.connect(_on_join_pressed)
	_join_row.add_child(_join_btn)

	_disconnect_btn = Button.new()
	_disconnect_btn.text = "LEAVE ROOM"
	_disconnect_btn.custom_minimum_size = Vector2(0, 46)
	_disconnect_btn.add_theme_font_size_override("font_size", 16)
	_style_button(_disconnect_btn, Color(0.26, 0.10, 0.12, 0.94), Color(0.92, 0.32, 0.32))
	_disconnect_btn.pressed.connect(_on_disconnect_pressed)
	lv.add_child(_disconnect_btn)

	# Right Column: Player Slots + Nearby Rooms + Big Start Battle Button
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", _make_style(Color(0.07, 0.1, 0.16, 0.94), Color(0.95, 0.56, 0.16, 0.88)))
	cols.add_child(right_panel)

	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 8)
	right_panel.add_child(rv)

	var slots_hdr := Label.new()
	slots_hdr.text = "SQUAD SLOTS"
	slots_hdr.add_theme_font_size_override("font_size", 16)
	slots_hdr.modulate = Color(1.0, 0.82, 0.35)
	rv.add_child(slots_hdr)

	_team_bar_row = HBoxContainer.new()
	_team_bar_row.add_theme_constant_override("separation", 8)
	_team_bar_row.visible = false
	rv.add_child(_team_bar_row)

	_lobby_team_btn = Button.new()
	_lobby_team_btn.text = "YOUR TEAM: BLUE TEAM (SWITCH)"
	_lobby_team_btn.custom_minimum_size = Vector2(0, 42)
	_lobby_team_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lobby_team_btn.add_theme_font_size_override("font_size", 14)
	_lobby_team_btn.pressed.connect(_on_toggle_team_pressed)
	_team_bar_row.add_child(_lobby_team_btn)

	_lobby_balance_btn = Button.new()
	_lobby_balance_btn.text = "AUTO-BALANCE"
	_lobby_balance_btn.custom_minimum_size = Vector2(150, 42)
	_lobby_balance_btn.add_theme_font_size_override("font_size", 13)
	_style_button(_lobby_balance_btn, Color(0.14, 0.22, 0.34, 0.96), Color(0.45, 0.86, 1.0))
	_lobby_balance_btn.pressed.connect(func():
		NetworkManager.rebuild_balanced_teams()
		_refresh_team_button()
		_refresh_players()
	)
	_team_bar_row.add_child(_lobby_balance_btn)

	_lobby_team_hint = Label.new()
	_lobby_team_hint.text = "Tap any player or bot card below to switch their team"
	_lobby_team_hint.add_theme_font_size_override("font_size", 12)
	_lobby_team_hint.modulate = Color(0.58, 0.86, 1.0, 0.92)
	_lobby_team_hint.visible = false
	rv.add_child(_lobby_team_hint)

	var slots_scroll := ScrollContainer.new()
	slots_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slots_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	slots_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rv.add_child(slots_scroll)

	_players_box = GridContainer.new()
	_players_box.columns = 5
	_players_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_players_box.add_theme_constant_override("h_separation", 8)
	_players_box.add_theme_constant_override("v_separation", 8)
	slots_scroll.add_child(_players_box)

	_lan_sep = HSeparator.new()
	rv.add_child(_lan_sep)

	_lan_hdr = Label.new()
	_lan_hdr.text = "NEARBY WI-FI GAMES"
	_lan_hdr.add_theme_font_size_override("font_size", 16)
	_lan_hdr.modulate = Color(0.55, 0.90, 1.0)
	rv.add_child(_lan_hdr)

	_lan_scroll = ScrollContainer.new()
	_lan_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rv.add_child(_lan_scroll)

	_lan_list_box = VBoxContainer.new()
	_lan_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lan_scroll.add_child(_lan_list_box)

	var empty_lan := Label.new()
	empty_lan.text = "Searching for nearby Wi-Fi rooms..."
	empty_lan.modulate = Color(0.7, 0.78, 0.88)
	_lan_list_box.add_child(empty_lan)

	_wait_host_label = Label.new()
	_wait_host_label.text = "Waiting for Leader to start battle..."
	_wait_host_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wait_host_label.add_theme_font_size_override("font_size", 17)
	_wait_host_label.modulate = Color(1.0, 0.82, 0.35)
	_wait_host_label.visible = false
	rv.add_child(_wait_host_label)

	var r_act_row := HBoxContainer.new()
	r_act_row.add_theme_constant_override("separation", 10)
	rv.add_child(r_act_row)

	_make_leader_btn = Button.new()
	_make_leader_btn.text = "MAKE LEADER"
	_make_leader_btn.custom_minimum_size = Vector2(0, 52)
	_make_leader_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_make_leader_btn.add_theme_font_size_override("font_size", 17)
	_style_button(_make_leader_btn, Color(0.24, 0.18, 0.06, 0.96), Color(1.0, 0.78, 0.22))
	_make_leader_btn.pressed.connect(func():
		if _selected_peer_id > 0:
			NetworkManager.transfer_leadership(_selected_peer_id)
	)
	r_act_row.add_child(_make_leader_btn)

	_ready_btn = Button.new()
	_ready_btn.text = "READY"
	_ready_btn.custom_minimum_size = Vector2(0, 56)
	_ready_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ready_btn.add_theme_font_size_override("font_size", 19)
	_style_button(_ready_btn, Color(0.09, 0.30, 0.16, 0.96), Color(0.30, 0.92, 0.48))
	_ready_btn.pressed.connect(func():
		_local_ready = not _local_ready
		NetworkManager.set_local_ready(_local_ready)
		_refresh_controls_state()
	)
	r_act_row.add_child(_ready_btn)

	_start_btn = Button.new()
	_start_btn.text = "START BATTLE"
	_start_btn.custom_minimum_size = Vector2(0, 56)
	_start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_start_btn.add_theme_font_size_override("font_size", 20)
	_style_button(_start_btn, Color(0.09, 0.32, 0.16, 0.98), Color(0.28, 0.92, 0.45))
	_start_btn.pressed.connect(_on_start_pressed)
	r_act_row.add_child(_start_btn)


func _step_bot_count(delta_step: int) -> void:
	if NetworkManager.is_network_active() and not NetworkManager.is_host_active():
		return
	_local_bot_count = clampi(_local_bot_count + delta_step, 0, NetworkManager.get_max_bots_allowed())
	_on_match_config_changed(0)


func _on_match_config_changed(_idx: int) -> void:
	if NetworkManager.is_network_active() and not NetworkManager.is_host_active():
		return
	var diff_idx: int = _bot_diff_opt.selected if is_instance_valid(_bot_diff_opt) else NetworkManager.bot_difficulty
	NetworkManager.host_update_match_settings(
		_mode_opt.selected,
		_map_opt.selected,
		_local_bot_count,
		diff_idx
	)
	_refresh_bot_label()
	_refresh_players()


func _refresh_bot_label() -> void:
	if is_instance_valid(_bot_count_label):
		_bot_count_label.text = "%d / %d Bots" % [_local_bot_count, NetworkManager.get_max_bots_allowed()]


func _on_toggle_team_pressed() -> void:
	var max_teams: int = maxi(2, NetworkManager.team_count)
	var next_team: int = (NetworkManager.local_team + 1) % max_teams
	NetworkManager.set_local_team(next_team)
	_refresh_team_button()


func _refresh_team_button() -> void:
	var max_teams: int = maxi(2, NetworkManager.team_count)
	var my_pid: int = NetworkManager.get_local_peer_id()
	var my_team: int = int(NetworkManager.players.get(my_pid, {}).get("team", NetworkManager.local_team))
	var t_idx: int = clampi(my_team, 0, max_teams - 1)
	NetworkManager.local_team = t_idx
	var t_name: String = NetworkManager.TEAM_NAMES[t_idx] if t_idx < NetworkManager.TEAM_NAMES.size() else "Team %d" % (t_idx + 1)
	var t_col: Color = NetworkManager.get_team_color(t_idx)
	if is_instance_valid(_team_toggle_btn):
		_team_toggle_btn.text = "%s (Tap to Switch)" % t_name.to_upper()
		_team_toggle_btn.modulate = t_col
	var is_team: bool = NetworkManager.is_team_mode()
	var can_manage: bool = (not NetworkManager.is_network_active()) or NetworkManager.is_host_active()
	if is_instance_valid(_team_bar_row):
		_team_bar_row.visible = is_team
	if is_instance_valid(_lobby_team_btn):
		_lobby_team_btn.text = "YOUR TEAM: %s (SWITCH)" % t_name.to_upper()
		_style_button(_lobby_team_btn, Color(t_col.r * 0.25, t_col.g * 0.25, t_col.b * 0.28, 0.96), t_col)
	if is_instance_valid(_lobby_balance_btn):
		_lobby_balance_btn.visible = is_team and can_manage
	if is_instance_valid(_lobby_team_hint):
		_lobby_team_hint.visible = is_team and can_manage


func _on_host_pressed() -> void:
	NetworkManager.update_local_profile(_name_input.text, NetworkManager.local_color_index)
	var err: Error = NetworkManager.host_game(_room_input.text)
	if err == OK:
		_status_label.text = "Room '%s' is LIVE! Friends can join %s" % [NetworkManager.local_room_name, NetworkManager.get_primary_local_ip()]
	_refresh_controls_state()


func _on_join_pressed() -> void:
	NetworkManager.update_local_profile(_name_input.text, NetworkManager.local_color_index)
	var target_ip: String = _ip_input.text.strip_edges()
	_status_label.text = "Joining %s..." % target_ip
	NetworkManager.join_game(target_ip)
	_refresh_controls_state()


func _on_disconnect_pressed() -> void:
	NetworkManager.disconnect_network()
	NetworkManager.go_to_main_menu()


func _on_start_pressed() -> void:
	if NetworkManager.is_network_active() and not NetworkManager.are_all_players_ready():
		if is_instance_valid(_status_label):
			_status_label.text = "All players must be READY before starting!"
		return
	NetworkManager.request_start_match()


func _on_connected() -> void:
	if NetworkManager.is_host_active():
		_status_label.text = "Hosting LIVE! Share Room IP: " + NetworkManager.get_primary_local_ip()
	else:
		_status_label.text = "Connected to Host! Ready to fight."
	_refresh_controls_state()


func _on_conn_failed(reason: String) -> void:
	_status_label.text = "Could not connect: " + reason
	_refresh_controls_state()


func _on_server_disconnected() -> void:
	_status_label.text = "Host closed the room."
	_refresh_controls_state()


func _refresh_match_settings_ui() -> void:
	_mode_opt.selected = NetworkManager.match_mode
	_map_opt.selected = NetworkManager.selected_map_id
	_local_bot_count = NetworkManager.bot_count
	if is_instance_valid(_bot_diff_opt):
		_bot_diff_opt.selected = clampi(NetworkManager.bot_difficulty, 0, 2)
	_refresh_bot_label()
	_refresh_rules_ui()
	_refresh_team_button()
	_refresh_controls_state()


func _make_rule_checkbox(title_txt: String, initial: bool) -> CheckBox:
	var chk := CheckBox.new()
	chk.text = title_txt
	chk.button_pressed = initial
	chk.add_theme_font_size_override("font_size", 13)
	chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chk.toggled.connect(func(_on: bool): _on_rules_ui_changed())
	return chk


func _on_rules_ui_changed() -> void:
	if _syncing_rules_ui:
		return
	if NetworkManager.is_network_active() and not NetworkManager.is_host_active():
		return
	SettingsManager.unlimited_jetpack = _chk_unlimited_jetpack.button_pressed
	if is_instance_valid(_chk_random_guns):
		SettingsManager.random_guns_mode = _chk_random_guns.button_pressed
	if is_instance_valid(_chk_chase_elim):
		NetworkManager.chase_elimination = _chk_chase_elim.button_pressed
		if NetworkManager.is_network_active() and NetworkManager.is_host_active():
			NetworkManager.host_update_game_rules(NetworkManager.get_rules_dict())
	SettingsManager.only_pistols = _chk_only_pistols.button_pressed
	SettingsManager.allow_snipers = _chk_allow_snipers.button_pressed
	SettingsManager.allow_shotguns = _chk_allow_shotguns.button_pressed
	SettingsManager.allow_explosives = _chk_allow_explosives.button_pressed
	SettingsManager.gravity_scale = clampf(float(_gravity_slider.value), 0.0, 1.0)
	if is_instance_valid(_jet_speed_slider):
		SettingsManager.jet_speed_scale = clampf(float(_jet_speed_slider.value), 0.1, 1.0)
	SettingsManager.apply_and_save()


func _refresh_rules_ui() -> void:
	if not is_instance_valid(_chk_unlimited_jetpack):
		return
	_syncing_rules_ui = true
	_chk_unlimited_jetpack.button_pressed = NetworkManager.unlimited_jetpack
	if is_instance_valid(_chk_random_guns):
		_chk_random_guns.button_pressed = NetworkManager.random_guns_mode
	if is_instance_valid(_chk_gun_master):
		_chk_gun_master.button_pressed = NetworkManager.gun_master_mode
	if is_instance_valid(_chk_chase_elim):
		_chk_chase_elim.button_pressed = NetworkManager.chase_elimination
		_chk_chase_elim.visible = NetworkManager.is_chase_mode()
	_chk_only_pistols.button_pressed = NetworkManager.only_pistols
	_chk_allow_snipers.button_pressed = NetworkManager.allow_snipers
	_chk_allow_shotguns.button_pressed = NetworkManager.allow_shotguns
	_chk_allow_explosives.button_pressed = NetworkManager.allow_explosives
	_gravity_slider.value = clampf(NetworkManager.gravity_scale, 0.0, 1.0)
	if is_instance_valid(_gravity_val_lbl):
		_gravity_val_lbl.text = "%.2fx" % _gravity_slider.value
	if is_instance_valid(_jet_speed_slider):
		_jet_speed_slider.value = clampf(NetworkManager.jet_speed_scale, 0.1, 1.0)
	if is_instance_valid(_jet_speed_val_lbl) and is_instance_valid(_jet_speed_slider):
		_jet_speed_val_lbl.text = "%.2fx" % _jet_speed_slider.value
	_syncing_rules_ui = false


func _refresh_controls_state() -> void:
	var net_active: bool = NetworkManager.is_network_active()
	var is_host: bool = NetworkManager.is_host_active()
	var is_leader: bool = NetworkManager.is_local_leader()
	var can_edit_match: bool = (not net_active) or is_leader

	if is_instance_valid(_host_btn):
		_host_btn.visible = not net_active
	if is_instance_valid(_join_row):
		_join_row.visible = not net_active

	if is_instance_valid(_left_panel):
		_left_panel.visible = not net_active
	if is_instance_valid(_lan_sep):
		_lan_sep.visible = not net_active
	if is_instance_valid(_lan_hdr):
		_lan_hdr.visible = not net_active
	if is_instance_valid(_lan_scroll):
		_lan_scroll.visible = not net_active

	var all_ready: bool = NetworkManager.are_all_players_ready()
	_start_btn.visible = (not net_active) or is_leader
	_start_btn.disabled = net_active and not all_ready
	_wait_host_label.visible = false
	if is_leader:
		var room_cap: int = clampi(NetworkManager.max_room_players, 2, NetworkManager.MAX_TOTAL_PLAYERS)
		var filled_slots: int = mini(room_cap, NetworkManager.players.size() + NetworkManager.bot_count)
		_start_btn.text = ("START BATTLE (%d/%d)" % [filled_slots, room_cap]) if all_ready else "WAITING FOR READY..."
	else:
		_start_btn.text = "START BATTLE"

	if is_instance_valid(_make_leader_btn):
		_make_leader_btn.visible = false
	if is_instance_valid(_ready_btn):
		_ready_btn.visible = net_active and not is_leader
		_ready_btn.text = "NOT READY" if _local_ready else "READY"
		if _local_ready:
			_style_button(_ready_btn, Color(0.26, 0.14, 0.08, 0.96), Color(0.98, 0.56, 0.22))
		else:
			_style_button(_ready_btn, Color(0.09, 0.30, 0.16, 0.96), Color(0.30, 0.92, 0.48))

	_mode_opt.disabled = not can_edit_match
	_map_opt.disabled = not can_edit_match
	_bot_minus_btn.disabled = not can_edit_match
	_bot_plus_btn.disabled = not can_edit_match
	if is_instance_valid(_bot_diff_opt):
		_bot_diff_opt.disabled = not can_edit_match
	if is_instance_valid(_chk_unlimited_jetpack):
		_chk_unlimited_jetpack.disabled = not can_edit_match
		if is_instance_valid(_chk_random_guns):
			_chk_random_guns.disabled = not can_edit_match
		if is_instance_valid(_chk_gun_master):
			_chk_gun_master.disabled = not can_edit_match
		if is_instance_valid(_chk_chase_elim):
			_chk_chase_elim.disabled = not can_edit_match
			_chk_chase_elim.visible = NetworkManager.is_chase_mode()
		_chk_only_pistols.disabled = not can_edit_match
		_chk_allow_snipers.disabled = not can_edit_match
		_chk_allow_shotguns.disabled = not can_edit_match
		_chk_allow_explosives.disabled = not can_edit_match
		_gravity_slider.editable = can_edit_match
		if is_instance_valid(_jet_speed_slider):
			_jet_speed_slider.editable = can_edit_match
	_room_ip_banner.text = "Room IP: " + NetworkManager.get_primary_local_ip()
	_refresh_team_button()


func _make_player_head_icon(av: Dictionary, arch_id: int) -> Texture2D:
	var safe_arch: int = clampi(arch_id, 0, ProfileManager.ARCHETYPES.size() - 1)
	var arch: Dictionary = ProfileManager.ARCHETYPES[safe_arch]
	var parts: Dictionary = arch.get("parts", {})
	var def_part: int = ProfileManager.get_archetype_part_id(safe_arch)
	var skin_id: int = ModularCharacter.clamp_skin_id(int(av.get("skin_id", parts.get("skin", def_part))))
	var torso_id: int = clampi(int(av.get("torso_id", parts.get("torso", def_part))), 0, ModularCharacter.MAX_PART_INDEX)
	var raw_head: int = int(av.get("head_id", parts.get("head", def_part)))
	var head_id: int = ModularCharacter.clamp_head_id(raw_head) if raw_head >= 0 else -1
	var face_acc_id: int = ModularCharacter.clamp_face_acc_id(int(av.get("face_acc_id", -1)))
	var mask_id: int = ModularCharacter.clamp_mask_id(int(av.get("mask_id", -1)))
	var cache_key: String = "%d_%d_%d_%d_%d_%d" % [safe_arch, skin_id, torso_id, head_id, face_acc_id, mask_id]
	if _head_icon_cache.has(cache_key):
		return _head_icon_cache[cache_key] as Texture2D

	var skin_path: String = ModularCharacter.get_part_texture_path("skin", skin_id)
	var skin_tex: Texture2D = (load(skin_path) as Texture2D) if ResourceLoader.exists(skin_path) else null
	var head_tex: Texture2D = null
	if head_id >= 0:
		var head_path: String = ModularCharacter.get_part_texture_path("head", head_id)
		if ResourceLoader.exists(head_path):
			head_tex = load(head_path) as Texture2D
	if skin_tex == null and head_tex == null:
		return null
	var canvas := Image.create(256, 256, false, Image.FORMAT_RGBA8)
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
		var sx: float = base_s * sc.x * 2.0
		var sy: float = base_s * sc.y * 2.0
		var dst_w: int = maxi(1, int(round(float(fw) * sx)))
		var dst_h: int = maxi(1, int(round(float(fh) * sy)))
		img.resize(dst_w, dst_h, Image.INTERPOLATE_LANCZOS)
		var cpos := base_pos + Vector2(piv.x * sx, piv.y * sy)
		var tl := Vector2i(int(round(cpos.x - float(dst_w) * 0.5)), int(round(cpos.y - float(dst_h) * 0.5)))
		canvas.blend_rect(img, Rect2i(0, 0, dst_w, dst_h), tl)

	var skin_piv: Vector2 = ModularCharacter.get_asset_pivot("skin", skin_id, torso_id)
	var skin_sc: Vector2 = ModularCharacter.get_asset_scale("skin", skin_id, torso_id)
	var skin_fl: Vector2i = ModularCharacter.get_asset_flip("skin", skin_id, torso_id)
	var skin_z: int = ModularCharacter.get_asset_z_offset("skin", skin_id, torso_id)
	var origin_center := Vector2(128.0, 128.0)

	var h_piv := ModularCharacter.get_asset_pivot("head", head_id, skin_id) if head_id >= 0 else Vector2.ZERO
	var h_sc := (ModularCharacter.get_asset_scale("head", head_id, skin_id) * skin_sc) if head_id >= 0 else Vector2.ONE
	var h_fl := ModularCharacter.get_asset_flip("head", head_id, skin_id) if head_id >= 0 else Vector2i.ZERO
	var h_z := ModularCharacter.get_asset_z_offset("head", head_id, skin_id) if head_id >= 0 else 0

	if head_tex != null and h_z < skin_z:
		blit_part.call(head_tex, origin_center, h_piv, h_sc, h_fl)
		blit_part.call(skin_tex, origin_center, skin_piv, skin_sc, skin_fl)
	else:
		blit_part.call(skin_tex, origin_center, skin_piv, skin_sc, skin_fl)
		if head_tex != null:
			blit_part.call(head_tex, origin_center, h_piv, h_sc, h_fl)

	if mask_id >= 0:
		var m_path: String = ModularCharacter.get_mask_texture_path(mask_id)
		if not m_path.is_empty() and ResourceLoader.exists(m_path):
			var m_tex: Texture2D = load(m_path) as Texture2D
			var m_piv := ModularCharacter.get_asset_pivot("mask", mask_id, skin_id)
			var m_sc := ModularCharacter.get_asset_scale("mask", mask_id, skin_id) * skin_sc
			var m_fl := ModularCharacter.get_asset_flip("mask", mask_id, skin_id)
			blit_part.call(m_tex, origin_center, m_piv, m_sc, m_fl)

	if face_acc_id >= 0:
		var f_path: String = ModularCharacter.get_face_acc_texture_path(face_acc_id)
		if not f_path.is_empty() and ResourceLoader.exists(f_path):
			var f_tex: Texture2D = load(f_path) as Texture2D
			var f_piv := ModularCharacter.get_asset_pivot("face_acc", face_acc_id, skin_id)
			var f_sc := ModularCharacter.get_asset_scale("face_acc", face_acc_id, skin_id) * skin_sc
			var f_fl := ModularCharacter.get_asset_flip("face_acc", face_acc_id, skin_id)
			blit_part.call(f_tex, origin_center, f_piv, f_sc, f_fl)

	var used: Rect2i = canvas.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return null
	var trimmed: Image = canvas.get_region(used)
	var scale_f: float = 68.0 / float(maxi(used.size.x, used.size.y))
	var tw: int = maxi(1, int(round(float(used.size.x) * scale_f)))
	var th: int = maxi(1, int(round(float(used.size.y) * scale_f)))
	trimmed.resize(tw, th, Image.INTERPOLATE_LANCZOS)
	var sq := Image.create(76, 76, false, Image.FORMAT_RGBA8)
	sq.fill(Color(0, 0, 0, 0))
	sq.blit_rect(trimmed, Rect2i(0, 0, tw, th), Vector2i((76 - tw) / 2, (76 - th) / 2))
	var out_tex: ImageTexture = ImageTexture.create_from_image(sq)
	_head_icon_cache[cache_key] = out_tex
	return out_tex


func _refresh_players() -> void:
	for child in _players_box.get_children():
		child.queue_free()

	var ids: Array = NetworkManager.players.keys()
	ids.sort()

	var is_team: bool = NetworkManager.is_team_mode()
	var max_teams: int = maxi(2, NetworkManager.team_count)
	var can_manage_teams: bool = (not NetworkManager.is_network_active()) or NetworkManager.is_host_active()
	var my_pid: int = NetworkManager.get_local_peer_id()
	if is_team and NetworkManager.bot_count > 0:
		NetworkManager.ensure_bot_team_assignments()
	var show_bots: int = NetworkManager.bot_count
	if show_bots > 0:
		NetworkManager.ensure_lobby_bot_roster()

	var max_slots: int = clampi(NetworkManager.max_room_players, 2, NetworkManager.MAX_TOTAL_PLAYERS)
	max_slots = maxi(max_slots, mini(NetworkManager.MAX_TOTAL_PLAYERS, ids.size() + show_bots))
	for slot_idx in range(max_slots):
		var box_btn := Button.new()
		box_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		box_btn.custom_minimum_size = Vector2(124, 134)
		box_btn.clip_contents = true
		var border_col := Color(0.28, 0.36, 0.48, 0.6)

		if slot_idx < ids.size():
			var pid: int = int(ids[slot_idx])
			var info: Dictionary = NetworkManager.players[pid]
			var t_id: int = clampi(int(info.get("team", 0)), 0, max_teams - 1)
			var is_ldr: bool = (pid == NetworkManager.leader_peer_id)
			var is_rdy: bool = bool(info.get("ready", true))
			var role: String = "★ LEADER" if is_ldr else ("✓ READY" if is_rdy else "WAITING")
			var role_col: Color = Color(1.0, 0.86, 0.30) if is_ldr else (Color(0.35, 0.96, 0.55) if is_rdy else Color(1.0, 0.48, 0.34))
			border_col = NetworkManager.get_team_color(t_id if is_team else int(info.get("color_index", 0)))
			if pid == _selected_peer_id and not is_team:
				border_col = Color(1.0, 0.84, 0.22)

			var av: Dictionary = info.get("avatar", {}) as Dictionary
			var arch_id: int = int(av.get("archetype_id", ProfileManager.archetype_id))

			var pad := MarginContainer.new()
			pad.set_anchors_preset(Control.PRESET_FULL_RECT)
			pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
			pad.add_theme_constant_override("margin_left", 12)
			pad.add_theme_constant_override("margin_right", 12)
			pad.add_theme_constant_override("margin_top", 10)
			pad.add_theme_constant_override("margin_bottom", 10)
			box_btn.add_child(pad)

			var cv := VBoxContainer.new()
			cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.alignment = BoxContainer.ALIGNMENT_CENTER
			cv.add_theme_constant_override("separation", 3)
			pad.add_child(cv)

			var head_tr := TextureRect.new()
			head_tr.name = "HeadPortrait"
			head_tr.texture = _make_player_head_icon(av, arch_id)
			head_tr.custom_minimum_size = Vector2(54, 54)
			head_tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			head_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			head_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			head_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.add_child(head_tr)

			var name_lbl := Label.new()
			name_lbl.text = str(info.get("name", "Trooper"))
			name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			name_lbl.clip_text = true
			name_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			name_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			name_lbl.add_theme_font_size_override("font_size", 14)
			name_lbl.add_theme_color_override("font_color", Color(0.97, 0.99, 1.0))
			name_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			name_lbl.add_theme_constant_override("outline_size", 3)
			name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.add_child(name_lbl)

			if is_team:
				var t_lbl := Label.new()
				var t_name: String = NetworkManager.TEAM_NAMES[t_id] if t_id < NetworkManager.TEAM_NAMES.size() else ("TEAM %d" % (t_id + 1))
				t_lbl.text = t_name.to_upper()
				t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				t_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
				t_lbl.add_theme_font_size_override("font_size", 11)
				t_lbl.add_theme_color_override("font_color", NetworkManager.get_team_color(t_id))
				t_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
				t_lbl.add_theme_constant_override("outline_size", 2)
				t_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cv.add_child(t_lbl)

			var st_lbl := Label.new()
			st_lbl.text = role
			st_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			st_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			st_lbl.add_theme_font_size_override("font_size", 10)
			st_lbl.add_theme_color_override("font_color", role_col)
			st_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			st_lbl.add_theme_constant_override("outline_size", 2)
			st_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cv.add_child(st_lbl)

			box_btn.pressed.connect(func():
				_selected_peer_id = pid
				if is_team:
					var next_t: int = (t_id + 1) % max_teams
					if can_manage_teams:
						NetworkManager.host_set_player_team(pid, next_t)
					elif pid == my_pid:
						NetworkManager.set_local_team(next_t)
				else:
					_refresh_players()
			)
		elif slot_idx < ids.size() + show_bots:
			var bot_slot: int = slot_idx - ids.size()
			var bt: int = clampi(int(NetworkManager.bot_team_assignments[bot_slot]), 0, max_teams - 1) if (is_team and bot_slot < NetworkManager.bot_team_assignments.size()) else (bot_slot % max_teams)
			var b_col: Color = NetworkManager.get_team_color(bt) if is_team else Color(0.45, 0.72, 0.92)
			var b_tname: String = (NetworkManager.TEAM_NAMES[bt] if bt < NetworkManager.TEAM_NAMES.size() else ("TEAM %d" % (bt + 1))) if is_team else "AI BOT"
			border_col = b_col
			box_btn.disabled = (not is_team) or (not can_manage_teams)

			var b_info: Dictionary = NetworkManager.lobby_bot_roster[bot_slot] if bot_slot < NetworkManager.lobby_bot_roster.size() else {}
			var b_arch_id: int = int(b_info.get("archetype_id", bot_slot % maxi(1, ProfileManager.ARCHETYPES.size())))
			var b_part_idx: int = ProfileManager.get_archetype_part_id(b_arch_id)
			var b_av: Dictionary = {
				"archetype_id": b_arch_id,
				"skin_id": b_part_idx,
				"head_id": b_part_idx,
				"torso_id": b_part_idx,
				"legs_id": b_part_idx
			}
			var b_name: String = str(b_info.get("name", "AI BOT %d" % (bot_slot + 1)))

			var bpad := MarginContainer.new()
			bpad.set_anchors_preset(Control.PRESET_FULL_RECT)
			bpad.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bpad.add_theme_constant_override("margin_left", 10)
			bpad.add_theme_constant_override("margin_right", 10)
			bpad.add_theme_constant_override("margin_top", 8)
			bpad.add_theme_constant_override("margin_bottom", 8)
			box_btn.add_child(bpad)

			var bv := VBoxContainer.new()
			bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bv.alignment = BoxContainer.ALIGNMENT_CENTER
			bv.add_theme_constant_override("separation", 3)
			bpad.add_child(bv)

			var b_head_tr := TextureRect.new()
			b_head_tr.name = "BotHeadPortrait"
			b_head_tr.texture = _make_player_head_icon(b_av, b_arch_id)
			b_head_tr.custom_minimum_size = Vector2(54, 54)
			b_head_tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			b_head_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			b_head_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			b_head_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bv.add_child(b_head_tr)

			var b_ico := Label.new()
			b_ico.text = b_name
			b_ico.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			b_ico.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b_ico.clip_text = true
			b_ico.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			b_ico.add_theme_font_override("font", UIStyle.FONT_MAIN)
			b_ico.add_theme_font_size_override("font_size", 14)
			b_ico.add_theme_color_override("font_color", Color(0.95, 0.97, 1.0))
			b_ico.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			b_ico.add_theme_constant_override("outline_size", 3)
			b_ico.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bv.add_child(b_ico)

			var bt_lbl := Label.new()
			bt_lbl.text = b_tname.to_upper()
			bt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			bt_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			bt_lbl.add_theme_font_size_override("font_size", 11)
			bt_lbl.add_theme_color_override("font_color", b_col)
			bt_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
			bt_lbl.add_theme_constant_override("outline_size", 2)
			bt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bv.add_child(bt_lbl)

			if is_team and can_manage_teams:
				var bh_lbl := Label.new()
				bh_lbl.text = "Tap to Switch"
				bh_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				bh_lbl.add_theme_font_size_override("font_size", 10)
				bh_lbl.modulate = Color(0.70, 0.80, 0.92, 0.85)
				bh_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				bv.add_child(bh_lbl)
				box_btn.pressed.connect(func():
					NetworkManager.host_set_bot_team(bot_slot, (bt + 1) % max_teams)
				)
		else:
			box_btn.disabled = true
			box_btn.add_theme_font_override("font", UIStyle.FONT_MAIN)
			box_btn.add_theme_font_size_override("font_size", 13)
			box_btn.text = "Slot %d\nOpen" % (slot_idx + 1)

		UIStyle.style_card_button(box_btn, _variant_for_color(border_col), 12, 10, true)
		_players_box.add_child(box_btn)

	_refresh_controls_state()


func _refresh_lan_servers(servers: Array) -> void:
	for child in _lan_list_box.get_children():
		child.queue_free()

	if servers.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "Searching for nearby Wi-Fi rooms..."
		empty_lbl.modulate = Color(0.7, 0.78, 0.88)
		_lan_list_box.add_child(empty_lbl)
		return

	for srv in servers:
		var ip: String = str(srv.get("ip", ""))
		var room: String = str(srv.get("room", "Hotspot Arena"))
		var count: int = int(srv.get("players", 1))
		var max_p: int = int(srv.get("max", NetworkManager.MAX_CLIENTS))
		var map_n: String = str(srv.get("map", "Crimson Citadel"))
		var mode_n: String = str(srv.get("mode", "Free-For-All"))

		var btn := Button.new()
		btn.text = "JOIN  %s  •  %s [%s]  (%d/%d)" % [room, map_n, mode_n, count, max_p]
		btn.custom_minimum_size = Vector2(0, 48)
		btn.add_theme_font_size_override("font_size", 16)
		_style_button(btn, Color(0.10, 0.22, 0.36, 0.95), Color(0.28, 0.74, 1.0), 8)
		btn.pressed.connect(func():
			_ip_input.text = ip
			_on_join_pressed()
		)
		_lan_list_box.add_child(btn)


func _process(_delta: float) -> void:
	if is_instance_valid(_draft_overlay) and _draft_overlay.visible and is_instance_valid(_draft_timer_lbl):
		var secs: int = maxi(0, int(ceil(NetworkManager.agent_draft_timer)))
		_draft_timer_lbl.text = "TIME LEFT: %ds" % secs


func _make_draft_agent_icon(arch_idx: int) -> Texture2D:
	var arch: Dictionary = ProfileManager.ARCHETYPES[clampi(arch_idx, 0, ProfileManager.ARCHETYPES.size() - 1)]
	var parts: Dictionary = arch.get("parts", {})
	var def_part: int = ProfileManager.get_archetype_part_id(arch_idx)
	var s_idx: int = clampi(int(parts.get("head", def_part)), 0, ModularCharacter.MAX_PART_INDEX)
	var skin_path: String = ModularCharacter.get_part_texture_path("skin", s_idx)
	var head_path: String = ModularCharacter.get_part_texture_path("head", s_idx)
	var skin_tex: Texture2D = load(skin_path) as Texture2D if ResourceLoader.exists(skin_path) else null
	var head_tex: Texture2D = load(head_path) as Texture2D if ResourceLoader.exists(head_path) else null
	if skin_tex == null and head_tex == null:
		return null
	var base_img: Image
	if skin_tex != null:
		var s_frames: int = ModularCharacter.SHEET_FRAMES if skin_tex.get_width() >= skin_tex.get_height() * 4 else 1
		var fw: int = maxi(1, skin_tex.get_width() / s_frames)
		var fh: int = mini(skin_tex.get_height(), int(float(skin_tex.get_height()) * 0.72))
		base_img = skin_tex.get_image().get_region(Rect2i(0, 0, fw, fh))
		if base_img.get_format() != Image.FORMAT_RGBA8:
			base_img.convert(Image.FORMAT_RGBA8)
		if head_tex != null:
			var h_frames: int = ModularCharacter.SHEET_FRAMES if head_tex.get_width() >= head_tex.get_height() * 4 else 1
			var h_fw: int = maxi(1, head_tex.get_width() / h_frames)
			var h_fh: int = mini(head_tex.get_height(), int(float(head_tex.get_height()) * 0.72))
			var head_img: Image = head_tex.get_image().get_region(Rect2i(0, 0, h_fw, h_fh))
			if head_img.get_format() != Image.FORMAT_RGBA8:
				head_img.convert(Image.FORMAT_RGBA8)
			if h_fw != fw or h_fh != fh:
				head_img.resize(fw, fh, Image.INTERPOLATE_BILINEAR)
			base_img.blend_rect(head_img, Rect2i(0, 0, fw, fh), Vector2i.ZERO)
	else:
		var h_frames: int = ModularCharacter.SHEET_FRAMES if head_tex.get_width() >= head_tex.get_height() * 4 else 1
		var h_fw: int = maxi(1, head_tex.get_width() / h_frames)
		var h_fh: int = mini(head_tex.get_height(), int(float(head_tex.get_height()) * 0.72))
		base_img = head_tex.get_image().get_region(Rect2i(0, 0, h_fw, h_fh))
		if base_img.get_format() != Image.FORMAT_RGBA8:
			base_img.convert(Image.FORMAT_RGBA8)
	var used: Rect2i = base_img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return null
	var trimmed: Image = base_img.get_region(used)
	var scale_f: float = 44.0 / float(maxi(used.size.x, used.size.y))
	var tw: int = maxi(1, int(round(float(used.size.x) * scale_f)))
	var th: int = maxi(1, int(round(float(used.size.y) * scale_f)))
	trimmed.resize(tw, th, Image.INTERPOLATE_BILINEAR)
	var sq := Image.create(48, 48, false, Image.FORMAT_RGBA8)
	sq.fill(Color(0, 0, 0, 0))
	sq.blit_rect(trimmed, Rect2i(0, 0, tw, th), Vector2i((48 - tw) / 2, (48 - th) / 2))
	return ImageTexture.create_from_image(sq)


func _build_draft_overlay() -> void:
	_draft_overlay = ColorRect.new()
	_draft_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_draft_overlay.color = Color(0.02, 0.03, 0.06, 0.90)
	_draft_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_draft_overlay.visible = false
	add_child(_draft_overlay)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	_draft_overlay.add_child(margin)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 16, 14))
	margin.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	card.add_child(vb)

	var hdr := HBoxContainer.new()
	vb.add_child(hdr)
	var title := Label.new()
	title.text = "SELECT & LOCK YOUR AGENT  (UNIQUE PER PLAYER)"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 24)
	title.modulate = Color(1.0, 0.84, 0.24)
	hdr.add_child(title)

	_draft_timer_lbl = Label.new()
	_draft_timer_lbl.text = "TIME LEFT: 25s"
	_draft_timer_lbl.add_theme_font_size_override("font_size", 20)
	_draft_timer_lbl.modulate = Color(0.45, 0.96, 1.0)
	hdr.add_child(_draft_timer_lbl)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	vb.add_child(split)

	var left_panel := PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(270, 0)
	left_panel.add_theme_stylebox_override("panel", _make_style(Color(0.08, 0.12, 0.20, 0.96), Color(0.28, 0.45, 0.70, 0.85)))
	split.add_child(left_panel)

	var l_scroll := ScrollContainer.new()
	l_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	l_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_panel.add_child(l_scroll)

	_draft_roster_box = VBoxContainer.new()
	_draft_roster_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_draft_roster_box.add_theme_constant_override("separation", 6)
	l_scroll.add_child(_draft_roster_box)

	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", _make_style(Color(0.08, 0.12, 0.20, 0.96), Color(0.28, 0.45, 0.70, 0.85)))
	split.add_child(right_panel)

	var r_scroll := ScrollContainer.new()
	r_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_panel.add_child(r_scroll)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	r_scroll.add_child(grid)

	_draft_agent_btns.clear()
	for i in range(AgentData.AGENTS.size()):
		var ag: Dictionary = AgentData.AGENTS[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 60)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.expand_icon = true
		btn.add_theme_constant_override("icon_max_width", 44)
		btn.add_theme_constant_override("h_separation", 10)
		btn.add_theme_font_size_override("font_size", 14)
		btn.icon = _make_draft_agent_icon(i)
		btn.text = "%s\n(%s)" % [str(ag["agent_name"]), str(ag["title"])]
		var idx: int = i
		btn.pressed.connect(func():
			_draft_selected_arch = idx
			_refresh_agent_draft_ui()
		)
		grid.add_child(btn)
		_draft_agent_btns.append(btn)

	var bot_row := HBoxContainer.new()
	bot_row.add_theme_constant_override("separation", 12)
	vb.add_child(bot_row)

	_draft_info_lbl = Label.new()
	_draft_info_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_draft_info_lbl.add_theme_font_size_override("font_size", 16)
	_draft_info_lbl.modulate = Color(0.86, 0.92, 1.0)
	bot_row.add_child(_draft_info_lbl)

	_draft_lock_btn = Button.new()
	_draft_lock_btn.text = "LOCK IN AGENT"
	_draft_lock_btn.custom_minimum_size = Vector2(240, 52)
	_draft_lock_btn.add_theme_font_size_override("font_size", 18)
	_style_button(_draft_lock_btn, Color(0.09, 0.32, 0.16, 0.98), Color(0.32, 0.94, 0.50))
	_draft_lock_btn.pressed.connect(func():
		NetworkManager.request_lock_agent(_draft_selected_arch)
	)
	bot_row.add_child(_draft_lock_btn)


func _on_agent_draft_started() -> void:
	_draft_selected_arch = clampi(ProfileManager.archetype_id, 0, AgentData.AGENTS.size() - 1)
	if is_instance_valid(_draft_overlay):
		_draft_overlay.visible = true
	_refresh_agent_draft_ui()


func _refresh_agent_draft_ui() -> void:
	if not is_instance_valid(_draft_overlay) or not _draft_overlay.visible:
		return
	var locks: Dictionary = NetworkManager.agent_draft_locks
	var my_id: int = NetworkManager.get_local_peer_id()
	var my_locked: bool = locks.has(my_id)
	var my_locked_arch: int = int(locks.get(my_id, -1))

	var taken_by: Dictionary = {}
	for pid in locks.keys():
		taken_by[int(locks[pid])] = int(pid)

	if not my_locked and (taken_by.has(_draft_selected_arch) or not ProfileManager.is_agent_unlocked(_draft_selected_arch, false)):
		for i in range(AgentData.AGENTS.size()):
			if not taken_by.has(i) and ProfileManager.is_agent_unlocked(i, false):
				_draft_selected_arch = i
				break

	for child in _draft_roster_box.get_children():
		child.queue_free()
	var p_keys: Array = NetworkManager.players.keys()
	p_keys.sort()
	for pid in p_keys:
		var p_int: int = int(pid)
		var p_name: String = str(NetworkManager.players[pid].get("name", "Player"))
		var lbl := Label.new()
		lbl.add_theme_font_size_override("font_size", 14)
		if locks.has(p_int):
			var a_name: String = str(AgentData.get_agent(int(locks[p_int]))["agent_name"])
			lbl.text = "%s: LOCKED [%s]" % [p_name, a_name]
			lbl.modulate = Color(0.45, 0.96, 0.56)
		else:
			lbl.text = "%s: Picking..." % p_name
			lbl.modulate = Color(1.0, 0.84, 0.35)
		_draft_roster_box.add_child(lbl)

	for i in range(_draft_agent_btns.size()):
		var btn: Button = _draft_agent_btns[i]
		var ag: Dictionary = AgentData.AGENTS[i]
		if taken_by.has(i):
			var owner_id: int = int(taken_by[i])
			var owner_name: String = str(NetworkManager.players.get(owner_id, {}).get("name", "Player"))
			if owner_id == my_id:
				btn.disabled = true
				btn.text = "%s\n[LOCKED BY YOU]" % str(ag["agent_name"])
				_style_button(btn, Color(0.10, 0.34, 0.18, 0.98), Color(0.35, 0.98, 0.52))
			else:
				btn.disabled = true
				btn.text = "%s\n[TAKEN: %s]" % [str(ag["agent_name"]), owner_name]
				_style_button(btn, Color(0.14, 0.14, 0.18, 0.70), Color(0.35, 0.38, 0.45))
		else:
			var is_unl: bool = ProfileManager.is_agent_unlocked(i, false)
			var lock_node: Node = btn.get_node_or_null("LockIcon")
			if lock_node == null:
				var lock_tr := TextureRect.new()
				lock_tr.name = "LockIcon"
				lock_tr.texture = load("res://assets/ui/icons/icon_lock.png") as Texture2D
				lock_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				lock_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				lock_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				lock_tr.anchor_left = 1.0
				lock_tr.anchor_right = 1.0
				lock_tr.offset_left = -26.0
				lock_tr.offset_top = 6.0
				lock_tr.offset_right = -6.0
				lock_tr.offset_bottom = 26.0
				btn.add_child(lock_tr)
				lock_node = lock_tr
			(lock_node as Control).visible = not is_unl
			if not is_unl:
				btn.disabled = true
				btn.text = "%s\n%d NC" % [str(ag["agent_name"]), ProfileManager.get_agent_unlock_price()]
				_style_button(btn, Color(0.09, 0.09, 0.12, 0.78), Color(0.42, 0.34, 0.22))
			else:
				btn.disabled = my_locked
				btn.text = "%s\n(%s)" % [str(ag["agent_name"]), str(ag["title"])]
				if i == _draft_selected_arch and not my_locked:
					_style_button(btn, Color(0.28, 0.22, 0.06, 0.98), Color(1.0, 0.84, 0.24))
				else:
					_style_button(btn, Color(0.10, 0.15, 0.24, 0.95), Color(0.30, 0.48, 0.72))

	if my_locked:
		var l_name: String = str(AgentData.get_agent(my_locked_arch)["agent_name"])
		_draft_info_lbl.text = "Locked %s! Waiting for other players to lock..." % l_name
		_draft_lock_btn.disabled = true
		_draft_lock_btn.text = "LOCKED (%s)" % l_name
	else:
		var sel_ag: Dictionary = AgentData.get_agent(_draft_selected_arch)
		_draft_info_lbl.text = "Selected: %s — %s" % [str(sel_ag["agent_name"]), str(sel_ag["title"])]
		_draft_lock_btn.disabled = taken_by.has(_draft_selected_arch)
		_draft_lock_btn.text = "LOCK IN"
