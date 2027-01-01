extends Control

const UIStyle = preload("res://scripts/UIStyle.gd")
const TEX_BG: Texture2D = preload("res://assets/tilemaps/bgs/bg_main_menu_hd.webp")
const TEX_ICON: Texture2D = preload("res://icon.png")
const TEX_PANEL_GOLD: Texture2D = preload("res://assets/ui/tactical_ui/panel_tac_gold.png")
const TEX_PANEL_CYAN: Texture2D = preload("res://assets/ui/tactical_ui/panel_tac_cyan.png")
const TEX_PANEL_TOPBAR: Texture2D = preload("res://assets/ui/tactical_ui/panel_tac_topbar.png")
const TEX_CRATE_SUPPLY_LID: Texture2D = preload("res://assets/ui/crates/crate_supply_lid.png")
const TEX_CRATE_SUPPLY_BASE: Texture2D = preload("res://assets/ui/crates/crate_supply_base.png")
const TEX_CRATE_PREMIUM_LID: Texture2D = preload("res://assets/ui/crates/crate_premium_lid.png")
const TEX_CRATE_PREMIUM_BASE: Texture2D = preload("res://assets/ui/crates/crate_premium_base.png")
const HD_CARD_TEXTURES: Dictionary = {
	"gold": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_gold_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_gold_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_gold_pressed.png")
	},
	"green": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_green_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_green_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_green_pressed.png")
	},
	"purple": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_purple_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_purple_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_purple_pressed.png")
	},
	"red": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_red_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_red_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_red_pressed.png")
	},
	"blue": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_blue_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_blue_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_blue_pressed.png")
	},
	"sky": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_sky_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_sky_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_sky_pressed.png")
	}
}

var _bg_tex: TextureRect
var _bg_fx: Control
var _roam_layer: Control
var _roam_bots: Array[Dictionary] = []
var _roam_spawn_timer: float = 0.9
var _hero_stage_wrap: Control
var _menu_fx_time: float = 0.0
var _bg_parallax: Vector2 = Vector2.ZERO
var _menu_particles: Array[Dictionary] = []
var _econ_panel: PanelContainer
var _left_rail_panel: PanelContainer
var _preview_panel: PanelContainer
var _nav_panel: PanelContainer
var _coin_pill_panel: PanelContainer
var _brand_glint_fx: Control
var _panel_shimmer_fx: Array[Control] = []
var _mode_card_btns: Array[Button] = []
var _hero_switch_flash: float = 0.0
var _crate_was_pulsing: bool = false

var _hub_container: Control
var _credits_overlay: Control
var _preview: SoldierPreview
var _callsign_label: Label
var _loadout_label: Label
var _coin_pill_lbl: Label
var _coin_icon_cache: Texture2D = null
var _mute_top_btn: Button
var _play_games_btn: Button
var _sound_on_icon_cache: Texture2D = null
var _sound_off_icon_cache: Texture2D = null
var _shop_overlay: Control
var _shop_card: PanelContainer
var _shop_prev_panel: PanelContainer
var _shop_coin_lbl: Label
var _shop_gun_preview: TextureRect
var _shop_gun_title: Label
var _shop_gun_desc_lbl: Label
var _shop_stats_box: VBoxContainer
var _shop_skin_grid: GridContainer
var _shop_status_lbl: Label
var _shop_gun_btns: Dictionary = {}
var _shop_selected_weapon_id: int = 0
var _shop_preview_skin_key: String = ""
var _shop_active_tab: String = "hats"
var _shop_tab_btns: Dictionary = {}
var _shop_weapons_body: Control
var _shop_gear_body: Control
var _shop_gear_grid: GridContainer
var _shop_gear_rig: ModularCharacter
var _shop_gear_preview_lbl: Label
var _shop_gear_action_btn: Button
var _shop_gear_status_lbl: Label
var _shop_gear_empty_lbl: Label
var _shop_gear_preview_item: Dictionary = {}
var _shop_gear_original_slots: Dictionary = {}
var _shop_gear_icon_cache: Dictionary = {}
var _crate_overlay: Control
var _crate_top_btn: Button
var _crate_coin_lbl: Label
var _daily_claim_btn: Button
var _crate_active_is_premium: bool = false
var _crate_tab_supply_btn: Button
var _crate_tab_premium_btn: Button
var _crate_supply_page: Control
var _crate_premium_page: Control
var _crate_supply_ui: Dictionary = {}
var _crate_premium_ui: Dictionary = {}
var _crate_spinning: bool = false
var _crate_last_win: Dictionary = {}
var _crate_reveal_overlay: Control
var _crate_reveal_title: Label
var _crate_reveal_coin_lbl: Label
var _crate_reveal_sub: Label
var _crate_reveal_body: Control
var _crate_reveal_skip_btn: Button
var _crate_reveal_close_btn: Button
var _crate_reveal_equip_btn: Button
var _crate_reveal_equip_item: Dictionary = {}
var _crate_reveal_skip_requested: bool = false
var _crate_reveal_in_progress: bool = false
var _crate_bigwin_overlay: Control
var _crate_bigwin_rays: Control
var _crate_bigwin_flash: ColorRect
var _crate_bigwin_title: Label
var _crate_bigwin_sub: Label
var _crate_bigwin_cards_row: HBoxContainer
var _crate_bigwin_equip_btn: Button
var _crate_bigwin_best_item: Dictionary = {}
var _crate_bigwin_angle: float = 0.0
var _crate_bigwin_accent: Color = Color(1.0, 0.84, 0.22)
var _ach_overlay: Control
var _ach_top_btn: Button
var _ach_header_lbl: Label
var _ach_coin_lbl: Label
var _ach_list_box: VBoxContainer
var _ach_filter: String = "All"
var _ach_filter_btns: Dictionary = {}
var _ach_collapsed_parents: Dictionary = {}
var _lb_overlay: Control
var _lb_category: String = "solo"
var _lb_selected_idx: int = 0
var _lb_solo_tab_btn: Button
var _lb_local_tab_btn: Button
var _lb_top_tab_btn: Button
var _lb_summary_lbl: Label
var _lb_match_list_box: VBoxContainer
var _lb_detail_box: VBoxContainer
var _transitioning: bool = false
var defer_enter_animation: bool = false
var _diff_buttons: Array[Button] = []
var _agent_select_overlay: Control
var _agent_preview_arena: Node2D
var _agent_kit_title: Label
var _agent_kit_body: Label
var _agent_preview_btns: Array[Button] = []
var _agent_cards: Array[Button] = []
var _agent_select_for_practice: bool = false
var _agent_select_browse_only: bool = false
var _agent_preview_idx: int = 0
var _agent_play_btn: Button
var _top_shop_btn: Button
var _customize_btn: Button
var _agents_btn: Button
var _agent_mode_btn: Button
var _coin_shop_top_btn: Button
var _coin_shop_overlay: Control
var _coin_shop_grid: GridContainer
var _coin_shop_coin_lbl: Label
var _coin_shop_return_overlay: Control = null
var _coin_purchase_popup: Control
var _settings_overlay: Control
var _coin_purchase_card: PanelContainer
var _coin_purchase_body: VBoxContainer
var _practice_agent_bot_row: HBoxContainer
var _practice_unique_agents_cb: CheckBox
var _test_mode_overlay: Control
var _test_mode_type_buttons: Array[Button] = []
var _test_bot_beh_buttons: Array[Button] = []
var _test_mode_choice: int = 2
var _test_bot_choice: int = 1
var _test_unique_agents_cb: CheckBox
var _test_grav_slider: HSlider
var _test_grav_val_lbl: Label
var _map_opt: OptionButton
var _map_select_overlay: Control
var _map_preview_tex: TextureRect
var _map_title_label: Label
var _map_preview_cache: Dictionary = {}
var _pending_map_launch: Callable
var _match_settings_overlay: Control
var _ms_adv_overlay: Control
var _ms_adv_title_lbl: Label
var _ms_for_agent: bool = false
var _ms_team_mode: bool = false
var _ms_gun_master: bool = false
var _ms_title_lbl: Label
var _ms_mode_row: HBoxContainer
var _ms_ffa_btn: Button
var _ms_team_btn: Button
var _ms_gm_btn: Button
var _ms_ally_row: HBoxContainer
var _ms_ally_val_lbl: Label
var _ms_ally_minus_btn: Button
var _ms_ally_plus_btn: Button
var _ms_teams_row: HBoxContainer
var _ms_teams_val_lbl: Label
var _ms_teams_minus_btn: Button
var _ms_teams_plus_btn: Button
var _ms_bot_val_lbl: Label
var _ms_bot_minus_btn: Button
var _ms_bot_plus_btn: Button
var _test_bot_minus_btn: Button
var _test_bot_plus_btn: Button
var _lh_bot_minus_btn: Button
var _lh_bot_plus_btn: Button
var _ms_grav_slider: HSlider
var _ms_grav_val_lbl: Label
var _ms_jet_slider: HSlider
var _ms_jet_val_lbl: Label
var _ms_timer_slider: HSlider
var _ms_timer_val_lbl: Label
var _ms_gas_chk: CheckBox
var _ms_wep_mode_row: HBoxContainer
var _ms_loadout_btn: Button
var _ms_random_guns_btn: Button
var _ms_economy_btn: Button
var _ms_map_btn: Button
var _ms_guns_row: Control
var _ms_guns_menu: Button
var _rg_overlay: Control
var _rg_count_lbl: Label
var _rg_toggle_all_btn: Button
var _rg_pending: Array = []
var _rg_tiles: Dictionary = {}
var _rg_cat_btns: Array = []
var _test_jet_slider: HSlider
var _test_jet_val_lbl: Label
var _test_economy_chk: CheckBox
var _test_unlim_jet_chk: CheckBox
var _local_mode_overlay: Control
var _local_mode_demo_preview: Control
var _local_host_overlay: Control
var _lh_adv_overlay: Control
var _local_join_overlay: Control
var _gun_mode_overlay: Control
var _gun_mode_demo_vp: SubViewport
var _gun_mode_demo_arena: Node
var _gun_mode_demo_title: Label
var _gun_mode_zoom_level: int = 5
var _gun_mode_zoom_btns: Array[Button] = []
var _gun_mp_overlay: Control
var _gun_mp_list_v: VBoxContainer
var _gun_mp_browse_box: Control
var _gun_mp_loading_box: Control
var _gun_mp_status_lbl: Label
var _gun_mp_detail_lbl: Label
var _gun_mp_prog: ProgressBar
var _gun_mp_cancel_token: int = 0
var _gun_mp_servers: Array[Dictionary] = []
var _gun_mp_live_timer: Timer
var _gun_mp_sub_lbl: Label
var _mp_choice_is_agent: bool = false
var _mp_choice_is_chase: bool = false
var _ms_for_chase: bool = false
var _ms_chase_mode_row: HBoxContainer
var _ms_chase_elim_btn: Button
var _ms_chase_tag_btn: Button
var _lh_chase_mode_row: HBoxContainer
var _lh_chase_elim_btn: Button
var _lh_chase_tag_btn: Button
var _gun_mode_title_lbl: Label
var _gun_mode_off_btn: Button
var _mp_draft_overlay: Control
var _mp_draft_timer_lbl: Label
var _mp_draft_count_lbl: Label
var _mp_draft_prog: ProgressBar
var _mp_draft_roster_v: VBoxContainer
var _mp_draft_agent_btns: Array[Button] = []
var _mp_draft_lock_btn: Button
var _mp_draft_selected: int = 0
var _mp_draft_locked: bool = false
var _mp_draft_time_left: float = 10.0
var _mp_draft_map_id: int = 0
var _mp_draft_bots: int = 8
var _mp_draft_taken: Dictionary = {}
var _mp_draft_bot_names: Array[String] = []
var _mp_draft_timer: Timer
var _lh_room_input: LineEdit
var _lh_pw_input: LineEdit
var _lj_pw_input: LineEdit
var _lh_max_lbl: Label
var _lh_mode_btn: Button
var _lh_team_row: Control
var _lh_team_lbl: Label
var _lh_bot_lbl: Label
var _lh_map_btn: Button
var _lh_grav_slider: HSlider
var _lh_grav_lbl: Label
var _lh_jet_slider: HSlider
var _lh_jet_lbl: Label
var _lh_guns_row: Control
var _lh_guns_menu: Button
var _lh_timer_slider: HSlider
var _lh_timer_lbl: Label
var _lh_gas_chk: CheckBox
var _lh_wep_mode_row: HBoxContainer
var _lh_loadout_btn: Button
var _lh_random_guns_btn: Button
var _lh_economy_btn: Button
var _lj_list_box: VBoxContainer
var _lj_status_lbl: Label
var _is_joining_lan: bool = false


func _ready() -> void:
	SettingsManager.set_main_menu_fps_lock(true)
	_build_ui()
	if defer_enter_animation:
		_hide_enter_panels()
	else:
		SettingsManager.play_bgm("menu")
		_play_enter_animation()


func _exit_tree() -> void:
	SettingsManager.set_main_menu_fps_lock(false)
	if not ProfileManager.name_confirmed:
		call_deferred("_show_first_launch_name_prompt")


var _back_exit_armed_ms: int = 0
var _back_exit_toast: Label = null


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_handle_android_back()


func _handle_android_back() -> void:
	# Close nested/sub-overlays first
	if is_instance_valid(_rg_overlay) and _rg_overlay.visible:
		_rg_overlay.visible = false
		return
	if is_instance_valid(_map_select_overlay) and _map_select_overlay.visible:
		_map_select_overlay.visible = false
		return
	if is_instance_valid(_ms_adv_overlay) and _ms_adv_overlay.visible:
		_ms_adv_overlay.visible = false
		return
	if is_instance_valid(_match_settings_overlay) and _match_settings_overlay.visible:
		_match_settings_overlay.visible = false
		return
	if is_instance_valid(_lh_adv_overlay) and _lh_adv_overlay.visible:
		_lh_adv_overlay.visible = false
		return
	if is_instance_valid(_local_host_overlay) and _local_host_overlay.visible:
		_local_host_overlay.visible = false
		if is_instance_valid(_local_mode_overlay):
			_local_mode_overlay.visible = true
		return
	if is_instance_valid(_local_join_overlay) and _local_join_overlay.visible:
		_local_join_overlay.visible = false
		if is_instance_valid(_local_mode_overlay):
			_local_mode_overlay.visible = true
		return
	if is_instance_valid(_crate_bigwin_overlay) and _crate_bigwin_overlay.visible:
		_crate_bigwin_overlay.visible = false
		return
	if is_instance_valid(_crate_reveal_overlay) and _crate_reveal_overlay.visible:
		_crate_reveal_overlay.visible = false
		return
	if is_instance_valid(_coin_shop_overlay) and _coin_shop_overlay.visible:
		_coin_shop_overlay.visible = false
		if is_instance_valid(_coin_shop_return_overlay):
			_coin_shop_return_overlay.visible = true
			_coin_shop_return_overlay = null
		elif is_instance_valid(_hub_container):
			_hub_container.visible = true
		return
	# Close top-level overlays and return to hub
	var top_overlays: Array[Control] = [
		_settings_overlay, _credits_overlay, _ach_overlay, _lb_overlay,
		_shop_overlay, _crate_overlay, _agent_select_overlay, _test_mode_overlay,
		_local_mode_overlay, _gun_mode_overlay, _gun_mp_overlay, _mp_draft_overlay
	]
	for ov in top_overlays:
		if is_instance_valid(ov) and ov.visible:
			ov.visible = false
			if is_instance_valid(_hub_container):
				_hub_container.visible = true
			return
	# Main Hub: double-press Back within 2.2s to exit
	var now_ms: int = Time.get_ticks_msec()
	if _back_exit_armed_ms > 0 and (now_ms - _back_exit_armed_ms) <= 2200:
		get_tree().quit()
		return
	_back_exit_armed_ms = now_ms
	_show_back_exit_toast()


func _show_back_exit_toast() -> void:
	if is_instance_valid(_back_exit_toast):
		_back_exit_toast.queue_free()
	_back_exit_toast = Label.new()
	_back_exit_toast.text = "Press Back again to exit"
	_back_exit_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_back_exit_toast.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_back_exit_toast.offset_top = -64.0
	_back_exit_toast.offset_bottom = -28.0
	_back_exit_toast.z_index = 4500
	_back_exit_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back_exit_toast.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_back_exit_toast.add_theme_font_size_override("font_size", 16)
	_back_exit_toast.add_theme_color_override("font_color", Color(1.0, 0.92, 0.45))
	_back_exit_toast.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	_back_exit_toast.add_theme_constant_override("outline_size", 4)
	add_child(_back_exit_toast)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_property(_back_exit_toast, "modulate:a", 0.0, 0.45)
	tw.tween_callback(func():
		if is_instance_valid(_back_exit_toast):
			_back_exit_toast.queue_free()
	)


func _show_first_launch_name_prompt() -> void:
	if ProfileManager.name_confirmed or not is_inside_tree():
		return
	_show_name_prompt(false)


func _show_name_prompt(allow_cancel: bool = false) -> void:
	if not is_inside_tree():
		return
	if has_node("NamePromptOverlay"):
		return
	var overlay := ColorRect.new()
	overlay.name = "NamePromptOverlay"
	overlay.color = Color(0.02, 0.04, 0.08, 0.90)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 4000
	add_child(overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(520, 0)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 16, 18))
	cc.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	card.add_child(v)

	var title := Label.new()
	title.text = "RENAME FIGHTER" if allow_cancel else "WELCOME, FIGHTER!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UIStyle.FONT_MAIN)
	title.add_theme_font_size_override("font_size", 28)
	title.modulate = Color(1.0, 0.84, 0.24)
	v.add_child(title)

	var sub := Label.new()
	sub.text = "Choose your name (max 16 characters)"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_size_override("font_size", 15)
	sub.modulate = Color(0.78, 0.86, 0.96)
	v.add_child(sub)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)

	var edit := LineEdit.new()
	edit.text = ProfileManager.player_name
	edit.max_length = 16
	edit.placeholder_text = "Your name"
	edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	edit.custom_minimum_size = Vector2(0, 48)
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.add_theme_font_override("font", UIStyle.FONT_MAIN)
	edit.add_theme_font_size_override("font_size", 20)
	edit.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	edit.add_theme_color_override("font_placeholder_color", Color(0.52, 0.64, 0.78))
	edit.add_theme_color_override("caret_color", Color(1.0, 0.86, 0.30))
	var ed_sb := StyleBoxFlat.new()
	ed_sb.bg_color = Color(0.05, 0.08, 0.14, 0.98)
	ed_sb.border_width_left = 2
	ed_sb.border_width_right = 2
	ed_sb.border_width_top = 2
	ed_sb.border_width_bottom = 2
	ed_sb.border_color = Color(0.32, 0.74, 1.0, 0.85)
	ed_sb.corner_radius_top_left = 8
	ed_sb.corner_radius_top_right = 8
	ed_sb.corner_radius_bottom_left = 8
	ed_sb.corner_radius_bottom_right = 8
	ed_sb.content_margin_left = 12
	ed_sb.content_margin_right = 12
	var ed_focus := ed_sb.duplicate() as StyleBoxFlat
	ed_focus.border_color = Color(1.0, 0.84, 0.26, 1.0)
	edit.add_theme_stylebox_override("normal", ed_sb)
	edit.add_theme_stylebox_override("focus", ed_focus)
	row.add_child(edit)

	var dice_btn := _make_arcade_button("RANDOM", Color(0.45, 0.78, 1.0), 48.0, 14, Color(0.10, 0.16, 0.24, 0.98))
	dice_btn.custom_minimum_size = Vector2(118, 48)
	dice_btn.pressed.connect(func():
		edit.text = ProfileManager.random_player_name()
	)
	row.add_child(dice_btn)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	v.add_child(btn_row)

	if allow_cancel:
		var cancel_btn := _make_arcade_button("CANCEL", Color(0.95, 0.38, 0.34), 54.0, 16, Color(0.24, 0.10, 0.12, 0.98))
		cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cancel_btn.pressed.connect(func(): overlay.queue_free())
		btn_row.add_child(cancel_btn)

	var ok_btn := _make_arcade_button("CONFIRM", Color(0.30, 0.92, 0.48), 54.0, 18, Color(0.08, 0.24, 0.12, 0.98))
	ok_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var confirm := func():
		var clean: String = edit.text.strip_edges().left(16)
		if clean.is_empty():
			clean = ProfileManager.random_player_name()
		ProfileManager.player_name = clean
		ProfileManager.name_confirmed = true
		ProfileManager.save_profile()
		NetworkManager.local_player_name = clean
		if is_instance_valid(_callsign_label):
			_callsign_label.text = clean.to_upper()
		ProfileManager.notify_changed()
		overlay.queue_free()
	ok_btn.pressed.connect(confirm)
	edit.text_submitted.connect(func(_t: String): confirm.call())
	btn_row.add_child(ok_btn)
	edit.grab_focus()
	edit.select_all()


func _process(delta: float) -> void:
	_menu_fx_time += delta
	_hero_switch_flash = maxf(0.0, _hero_switch_flash - delta * 3.2)
	if is_instance_valid(_crate_bigwin_overlay) and _crate_bigwin_overlay.visible and is_instance_valid(_crate_bigwin_rays):
		_crate_bigwin_angle += delta * 0.65
		_crate_bigwin_rays.queue_redraw()
	if is_instance_valid(_hub_container) and _hub_container.visible:
		if is_instance_valid(_bg_tex):
			var vp_sz: Vector2 = get_viewport_rect().size
			if vp_sz.x > 1.0 and vp_sz.y > 1.0:
				var mpos: Vector2 = get_viewport().get_mouse_position()
				var norm: Vector2 = (mpos / vp_sz) - Vector2(0.5, 0.5)
				var target_p := Vector2(clampf(norm.x, -0.5, 0.5) * -18.0, clampf(norm.y, -0.5, 0.5) * -10.0)
				_bg_parallax = _bg_parallax.lerp(target_p, clampf(delta * 5.0, 0.0, 1.0))
				_bg_tex.offset_left = -22.0 + _bg_parallax.x
				_bg_tex.offset_top = -16.0 + _bg_parallax.y
				_bg_tex.offset_right = 22.0 + _bg_parallax.x
				_bg_tex.offset_bottom = 16.0 + _bg_parallax.y
		if is_instance_valid(_preview) and _hero_switch_flash <= 0.05:
			_preview.position.y = _get_hero_preview_base_y()
			_preview.scale = Vector2.ONE * _get_hero_preview_scale()
		if is_instance_valid(_crate_top_btn):
			var free_avail: bool = ProfileManager.can_claim_daily_bonus() or ProfileManager.can_open_free_daily_crate()
			if free_avail and not _crate_top_btn.is_hovered() and not _crate_top_btn.button_pressed:
				_crate_top_btn.pivot_offset = _crate_top_btn.size * 0.5
				var ps: float = 1.0 + 0.026 * (0.5 + 0.5 * sin(_menu_fx_time * 4.2))
				_crate_top_btn.scale = Vector2(ps, ps)
				_crate_was_pulsing = true
			elif _crate_was_pulsing and not _crate_top_btn.is_hovered() and not _crate_top_btn.button_pressed:
				_crate_top_btn.scale = Vector2.ONE
				_crate_was_pulsing = false
		if is_instance_valid(_bg_fx):
			_bg_fx.queue_redraw()
		_update_roaming_menu_bots(delta)
		if is_instance_valid(_hero_stage_wrap):
			_hero_stage_wrap.queue_redraw()
		if is_instance_valid(_brand_glint_fx):
			_brand_glint_fx.queue_redraw()
		for sh_fx in _panel_shimmer_fx:
			if is_instance_valid(sh_fx):
				sh_fx.queue_redraw()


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


func _make_style(bg: Color, border: Color, corner: int = 12) -> StyleBox:
	var variant: String = _variant_for_color(border)
	if corner >= 14:
		return UIStyle.make_panel_stylebox("gold" if (variant == "yellow" or variant == "orange") else "cyan", 16, 14)
	var mh: int = 12 if corner <= 8 else 16
	var mv: int = 8 if corner <= 8 else 14
	return UIStyle.make_card_stylebox(variant, Color(1.0, 1.0, 1.0, maxf(bg.a, 0.95)), mh, mv)


func _apply_coin_button_icon(btn: Button, max_w: int = 18) -> void:
	btn.icon = _get_coin_icon()
	btn.expand_icon = true
	btn.add_theme_constant_override("icon_max_width", max_w)
	btn.remove_theme_color_override("icon_normal_color")
	btn.remove_theme_color_override("icon_hover_color")
	btn.remove_theme_color_override("icon_pressed_color")


func _make_arcade_button(text_str: String, accent: Color, min_h: float = 54.0, font_sz: int = 18, _fill_bg: Color = Color(0.11, 0.15, 0.22, 0.95)) -> Button:
	var btn := Button.new()
	btn.text = text_str
	btn.custom_minimum_size = Vector2(0, min_h)
	var upper := text_str.strip_edges().to_upper()
	var icon_name: String = UIStyle.infer_icon_for_text(text_str)
	UIStyle.style_layer_button(btn, _variant_for_color(accent), icon_name, 14, 10)
	if upper == "+ NC":
		_apply_coin_button_icon(btn, 18)
	elif upper.begins_with("BUY "):
		_apply_coin_button_icon(btn, 20)
	btn.add_theme_font_size_override("font_size", font_sz)
	return btn


func _make_icon_card_button(title: String, icon_path: String, accent: Color, min_h: float = 132.0, font_sz: int = 20, _fill_bg: Color = Color(0.11, 0.15, 0.22, 0.95), icon_sz: int = 72, subtitle: String = "") -> Button:
	var btn := Button.new()
	btn.text = ""
	btn.custom_minimum_size = Vector2(0, min_h)
	btn.clip_contents = true
	var is_compact: bool = min_h < 100.0
	var var_key: String = _variant_for_color(accent)
	var card_key: String = "gold" if (var_key == "yellow" or var_key == "orange") else var_key
	if not HD_CARD_TEXTURES.has(card_key):
		card_key = "blue"
	UIStyle.style_card_button(btn, card_key, 16 if is_compact else 20, 12 if is_compact else 16, false)

	var pad := MarginContainer.new()
	pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_theme_constant_override("margin_left", 10 if is_compact else 10)
	pad.add_theme_constant_override("margin_right", 10 if is_compact else 10)
	pad.add_theme_constant_override("margin_top", 12 if is_compact else 14)
	pad.add_theme_constant_override("margin_bottom", 12 if is_compact else 14)
	btn.add_child(pad)

	var vb := VBoxContainer.new()
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2 if is_compact else 4)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pad.add_child(vb)

	var eff_icon_sz: int = mini(icon_sz, int(maxf(26.0, min_h - 42.0))) if is_compact else mini(icon_sz, 72)
	var eff_font_sz: int = mini(font_sz, 12) if is_compact else mini(font_sz, 16)

	var tex: Texture2D = null
	if ResourceLoader.exists(icon_path):
		tex = load(icon_path) as Texture2D
	elif icon_path.ends_with("icon_coin.png"):
		tex = _get_coin_icon()
	var icon_rect_ref: TextureRect = null
	if tex != null:
		var icon_rect := TextureRect.new()
		icon_rect.texture = tex
		icon_rect.custom_minimum_size = Vector2(eff_icon_sz, eff_icon_sz)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(icon_rect)
		btn.set_meta("card_icon", icon_rect)
		icon_rect_ref = icon_rect
	var lbl := Label.new()
	lbl.text = title
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	lbl.add_theme_font_size_override("font_size", eff_font_sz)
	lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.08, 0.95))
	lbl.add_theme_constant_override("outline_size", 2)
	lbl.modulate = Color(0.98, 0.99, 1.0)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(lbl)
	btn.set_meta("card_label", lbl)
	if not subtitle.is_empty():
		var sub_lbl := Label.new()
		sub_lbl.text = subtitle
		sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sub_lbl.clip_text = true
		sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		sub_lbl.add_theme_font_size_override("font_size", 11)
		sub_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.08, 0.90))
		sub_lbl.add_theme_constant_override("outline_size", 1)
		sub_lbl.modulate = Color(0.82, 0.90, 0.98, 0.86)
		sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(sub_lbl)
	if icon_rect_ref != null:
		icon_rect_ref.resized.connect(func():
			if is_instance_valid(icon_rect_ref):
				icon_rect_ref.pivot_offset = icon_rect_ref.size * 0.5
		)
		btn.mouse_entered.connect(func():
			if is_instance_valid(icon_rect_ref) and not btn.disabled:
				icon_rect_ref.pivot_offset = icon_rect_ref.size * 0.5
				icon_rect_ref.modulate = Color(1.16, 1.16, 1.16, 1.0)
				if icon_rect_ref.is_inside_tree():
					var itw := icon_rect_ref.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					itw.tween_property(icon_rect_ref, "scale", Vector2(1.045, 1.045), 0.16)
		)
		btn.mouse_exited.connect(func():
			if is_instance_valid(icon_rect_ref):
				icon_rect_ref.modulate = Color.WHITE
				if icon_rect_ref.is_inside_tree():
					var itw := icon_rect_ref.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
					itw.tween_property(icon_rect_ref, "scale", Vector2.ONE, 0.14)
		)
	var motion_hover: float = 1.018 if min_h >= 100.0 else 1.014
	UIStyle.attach_button_motion(btn, motion_hover, 0.955, true)
	return btn


func _init_menu_particles() -> void:
	_menu_particles.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261204
	var palette: Array[Color] = [
		Color(1.0, 0.80, 0.34),
		Color(0.38, 0.88, 1.0),
		Color(0.74, 0.62, 1.0),
	]
	for i in range(36):
		_menu_particles.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"speed": rng.randf_range(0.018, 0.048),
			"drift": rng.randf_range(0.004, 0.016),
			"phase": rng.randf_range(0.0, TAU),
			"radius": rng.randf_range(1.4, 3.6),
			"color": palette[i % palette.size()],
			"alpha": rng.randf_range(0.26, 0.64),
		})


func _draw_menu_bg_fx() -> void:
	if not is_instance_valid(_bg_fx):
		return
	var sz: Vector2 = _bg_fx.size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return

	# Subtle top & bottom dark-indigo readability gradients
	for b in range(5):
		var t_a: float = 0.24 * (1.0 - float(b) / 5.0)
		var bh: float = sz.y * 0.042
		_bg_fx.draw_rect(Rect2(0.0, float(b) * bh, sz.x, bh + 1.0), Color(0.02, 0.04, 0.09, t_a), true)
		var by: float = sz.y - float(b + 1) * bh
		_bg_fx.draw_rect(Rect2(0.0, by, sz.x, bh + 1.0), Color(0.02, 0.03, 0.08, t_a * 1.15), true)

	# 3 soft breathing diagonal volumetric light shafts behind center hub
	var shafts: Array[Array] = [
		[0.18, 0.14, Color(0.34, 0.86, 1.0), 0.045],
		[0.44, 0.16, Color(1.0, 0.80, 0.32), 0.040],
		[0.72, 0.12, Color(0.46, 0.82, 1.0), 0.035],
	]
	for s_idx in range(shafts.size()):
		var sh: Array = shafts[s_idx]
		var x0: float = sz.x * float(sh[0])
		var bw: float = sz.x * float(sh[1])
		var sc: Color = sh[2] as Color
		var base_a: float = float(sh[3])
		var breath: float = 0.72 + 0.28 * sin(_menu_fx_time * 0.8 + float(s_idx) * 1.7)
		var pts := PackedVector2Array([
			Vector2(x0 - bw * 0.35, 0.0),
			Vector2(x0 + bw * 0.55, 0.0),
			Vector2(x0 + bw * 1.15, sz.y),
			Vector2(x0 + bw * 0.05, sz.y),
		])
		_bg_fx.draw_colored_polygon(pts, Color(sc.r, sc.g, sc.b, base_a * breath))

	# Rising glowing embers & aurora dust motes
	for p in _menu_particles:
		var px_norm: float = float(p["x"]) + sin(_menu_fx_time * 0.9 + float(p["phase"])) * float(p["drift"])
		var py_norm: float = fposmod(float(p["y"]) - _menu_fx_time * float(p["speed"]), 1.04) - 0.02
		var pos := Vector2(px_norm * sz.x, py_norm * sz.y)
		var r: float = float(p["radius"])
		var col: Color = p["color"] as Color
		var pulse: float = 0.65 + 0.35 * sin(_menu_fx_time * 2.2 + float(p["phase"]))
		var a: float = float(p["alpha"]) * pulse
		_bg_fx.draw_circle(pos, r * 2.4, Color(col.r, col.g, col.b, a * 0.24))
		_bg_fx.draw_circle(pos, r, Color(minf(col.r + 0.2, 1.0), minf(col.g + 0.2, 1.0), minf(col.b + 0.2, 1.0), a))


func _spawn_roaming_bot_wave() -> void:
	if not is_instance_valid(_roam_layer):
		return
	var vp_sz: Vector2 = get_viewport_rect().size
	if vp_sz.x < 100.0 or vp_sz.y < 100.0:
		return
	var edge: int = randi() % 4  # 0=Left->Right, 1=Right->Left, 2=Top->Bottom, 3=Bottom->Top
	var pack_size: int = randi_range(1, 3)
	var base_spd: float = randf_range(215.0, 295.0)
	var start_pt := Vector2.ZERO
	var target_pt := Vector2.ZERO
	match edge:
		0:  # Left -> Right
			start_pt = Vector2(-95.0, randf_range(vp_sz.y * 0.14, vp_sz.y * 0.84))
			target_pt = Vector2(vp_sz.x + 120.0, randf_range(vp_sz.y * 0.14, vp_sz.y * 0.84))
		1:  # Right -> Left
			start_pt = Vector2(vp_sz.x + 95.0, randf_range(vp_sz.y * 0.14, vp_sz.y * 0.84))
			target_pt = Vector2(-120.0, randf_range(vp_sz.y * 0.14, vp_sz.y * 0.84))
		2:  # Top -> Bottom (diagonal swoop)
			start_pt = Vector2(randf_range(vp_sz.x * 0.12, vp_sz.x * 0.88), -95.0)
			target_pt = Vector2(randf_range(vp_sz.x * 0.12, vp_sz.x * 0.88), vp_sz.y + 120.0)
		_:  # Bottom -> Top (diagonal climb)
			start_pt = Vector2(randf_range(vp_sz.x * 0.12, vp_sz.x * 0.88), vp_sz.y + 95.0)
			target_pt = Vector2(randf_range(vp_sz.x * 0.12, vp_sz.x * 0.88), -120.0)
	var flight_dir: Vector2 = (target_pt - start_pt).normalized()
	var dir: float = 1.0 if flight_dir.x >= 0.0 else -1.0
	var perp_dir: Vector2 = Vector2(-flight_dir.y, flight_dir.x)

	for i in range(pack_size):
		var rig := ModularCharacter.new()
		rig.enable_head_bake = false
		var use_agent: bool = (randi() % 2 == 0) or ProfileManager.CUSTOM_DUMMIES.is_empty()
		var loadout: Dictionary = {}
		if use_agent and not ProfileManager.ARCHETYPES.is_empty():
			var a_idx: int = randi() % ProfileManager.ARCHETYPES.size()
			var part: int = ProfileManager.get_archetype_part_id(a_idx)
			var ad: Dictionary = ProfileManager.ARCHETYPES[a_idx]
			loadout = {
				"archetype": a_idx,
				"skin_id": part, "head_id": part, "torso_id": part,
				"legs_id": part, "hands_id": part, "accessories_id": part,
				"face_acc_id": -1, "mask_id": -1,
				"shirt_color": ad.get("shirt", Color.WHITE),
				"pants_color": ad.get("pants", Color.WHITE),
				"skin_color": ad.get("skin", Color.WHITE),
				"helmet_color": ad.get("helmet", Color.WHITE),
				"gear_color": ad.get("gear", Color.WHITE)
			}
		else:
			var d_idx: int = randi() % ProfileManager.CUSTOM_DUMMIES.size()
			var dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[d_idx]
			var dp: int = int(dm.get("part_id", 3))
			loadout = {
				"archetype": 0,
				"skin_id": int(dm.get("skin_id", dp)),
				"head_id": int(dm.get("head_id", dp)),
				"torso_id": int(dm.get("torso_id", dp)),
				"legs_id": int(dm.get("legs_id", dp)),
				"hands_id": int(dm.get("hands_id", dp)),
				"accessories_id": int(dm.get("accessories_id", -1)),
				"face_acc_id": -1, "mask_id": -1,
				"shirt_color": dm.get("shirt", Color.WHITE),
				"pants_color": dm.get("pants", Color.WHITE),
				"skin_color": dm.get("skin", Color.WHITE),
				"helmet_color": dm.get("helmet", Color.WHITE),
				"gear_color": dm.get("gear", Color.WHITE)
			}
		var sc: float = randf_range(0.68, 0.86)
		rig.scale = Vector2(sc, sc)
		rig.modulate = Color(0.92, 0.96, 1.0, 0.88)
		_roam_layer.add_child(rig)
		rig.apply_loadout(loadout)
		rig.play_state("jetpack", dir < 0.0)
		rig.apply_weapon_arm_pose("none", 0.0, dir > 0.0, 0.0, -1.0)
		var lag_dist: float = float(i) * randf_range(190.0, 340.0)
		var side_off: float = randf_range(-95.0, 95.0)
		var origin_p: Vector2 = start_pt - flight_dir * lag_dist + perp_dir * side_off
		rig.position = origin_p
		rig.rotation = dir * 0.22
		_roam_bots.append({
			"rig": rig,
			"dir": dir,
			"flight_dir": flight_dir,
			"perp_dir": perp_dir,
			"origin": origin_p,
			"dist": 0.0,
			"lag": lag_dist,
			"speed": base_spd + randf_range(-14.0, 18.0),
			"amp": randf_range(18.0, 40.0),
			"freq": randf_range(2.0, 3.2),
			"phase": randf_range(0.0, TAU),
			"scale": sc,
			"age": 0.0,
			"trail": PackedVector2Array()
		})


func _update_roaming_menu_bots(delta: float) -> void:
	if not is_instance_valid(_roam_layer):
		return
	var vp_sz: Vector2 = get_viewport_rect().size
	var idx: int = _roam_bots.size() - 1
	while idx >= 0:
		var b: Dictionary = _roam_bots[idx]
		var rig: ModularCharacter = b["rig"] as ModularCharacter
		if not is_instance_valid(rig):
			_roam_bots.remove_at(idx)
			idx -= 1
			continue
		var dir: float = float(b["dir"])
		var fdir: Vector2 = b["flight_dir"] as Vector2
		var pdir: Vector2 = b["perp_dir"] as Vector2
		var orig: Vector2 = b["origin"] as Vector2
		var spd: float = float(b["speed"])
		var age: float = float(b["age"]) + delta
		var dist: float = float(b["dist"]) + spd * delta
		b["age"] = age
		b["dist"] = dist
		var wave: float = sin(age * float(b["freq"]) + float(b["phase"])) * float(b["amp"])
		var npos: Vector2 = orig + fdir * dist + pdir * wave
		rig.position = npos
		rig.rotation = dir * 0.22 + clampf(fdir.y * 0.35, -0.30, 0.30)
		var trail: PackedVector2Array = b["trail"] as PackedVector2Array
		var jet_pt := rig.position - fdir * (18.0 * float(b["scale"])) + Vector2(0.0, 14.0 * float(b["scale"]))
		trail.append(jet_pt)
		if trail.size() > 14:
			trail.remove_at(0)
		b["trail"] = trail
		var done: bool = dist > float(b.get("lag", 0.0)) + 180.0 and (npos.x > vp_sz.x + 160.0 or npos.x < -160.0 or npos.y > vp_sz.y + 160.0 or npos.y < -160.0)
		if done:
			rig.queue_free()
			_roam_bots.remove_at(idx)
		idx -= 1
	if _roam_bots.is_empty():
		_roam_spawn_timer -= delta
		if _roam_spawn_timer <= 0.0:
			_spawn_roaming_bot_wave()
			_roam_spawn_timer = randf_range(2.2, 4.2)
	_roam_layer.queue_redraw()


func _draw_roam_trails() -> void:
	if not is_instance_valid(_roam_layer):
		return
	for b in _roam_bots:
		var rig: ModularCharacter = b["rig"] as ModularCharacter
		if not is_instance_valid(rig):
			continue
		var fdir: Vector2 = b["flight_dir"] as Vector2
		var sc: float = float(b["scale"])
		var trail: PackedVector2Array = b["trail"] as PackedVector2Array
		for ti in range(trail.size() - 1):
			var frac: float = float(ti + 1) / float(trail.size())
			var w: float = (2.0 + frac * 6.5) * sc
			_roam_layer.draw_line(trail[ti], trail[ti + 1], Color(0.55, 0.85, 1.0, frac * 0.28), w, true)
		var flame_orig: Vector2 = rig.position - fdir * (14.0 * sc) + Vector2(0.0, 14.0 * sc)
		var flick: float = 0.78 + 0.32 * sin(_menu_fx_time * 38.0 + float(b["phase"]))
		var flame_tip: Vector2 = flame_orig - fdir * (22.0 * sc * flick) + Vector2(0.0, 8.0 * sc * flick)
		_roam_layer.draw_line(flame_orig, flame_tip, Color(1.0, 0.56, 0.14, 0.82), 9.0 * sc, true)
		_roam_layer.draw_line(flame_orig, flame_orig.lerp(flame_tip, 0.55), Color(1.0, 0.96, 0.72, 0.95), 4.5 * sc, true)


func _get_hero_pedestal_y() -> float:
	if not is_instance_valid(_hero_stage_wrap):
		return 0.0
	var sz: Vector2 = _hero_stage_wrap.size
	var ped_rx: float = minf(sz.x * 0.36, 108.0)
	var ped_ry: float = ped_rx * 0.26 * 1.15
	return maxf(sz.y * 0.68, sz.y - ped_ry - 10.0)


func _get_hero_preview_scale() -> float:
	if not is_instance_valid(_hero_stage_wrap):
		return 3.4
	var ped_y: float = _get_hero_pedestal_y()
	if ped_y <= 20.0:
		return 3.4
	return clampf((ped_y - 18.0) / 68.0, 2.2, 3.8)


func _get_hero_preview_base_y() -> float:
	if not is_instance_valid(_hero_stage_wrap):
		return 0.0
	var sz: Vector2 = _hero_stage_wrap.size
	var ped_y: float = _get_hero_pedestal_y()
	var sc: float = _get_hero_preview_scale()
	# ModularCharacter (96x96 centered, scaled 0.75 in SoldierPreview) has boot soles at ~+33.4 local Y.
	return (ped_y - sz.y * 0.5) - (33.4 * sc)


func _draw_hero_stage_pedestal() -> void:
	if not is_instance_valid(_hero_stage_wrap):
		return
	var sz: Vector2 = _hero_stage_wrap.size
	if sz.x <= 2.0 or sz.y <= 2.0:
		return
	var cx: float = sz.x * 0.5
	var cy_glow: float = sz.y * 0.44
	var ped_y: float = _get_hero_pedestal_y()
	var pulse: float = 0.5 + 0.5 * sin(_menu_fx_time * 2.2)
	var is_custom: bool = ProfileManager.is_using_custom_dummy()

	# Soft vertical beam & radial spotlight behind the fighter
	var beam_w: float = minf(sz.x * 0.54, 175.0)
	var beam_col := Color(0.98, 0.28, 0.24) if is_custom else Color(0.24, 0.64, 0.98)
	var spot_col := Color(1.0, 0.26, 0.22) if is_custom else Color(0.22, 0.68, 1.0)
	_hero_stage_wrap.draw_rect(Rect2(cx - beam_w * 0.5, 0.0, beam_w, ped_y), Color(beam_col.r, beam_col.g, beam_col.b, 0.045 + 0.02 * pulse + 0.05 * _hero_switch_flash), true)
	_hero_stage_wrap.draw_circle(Vector2(cx, cy_glow), 112.0 + 18.0 * _hero_switch_flash, Color(spot_col.r, spot_col.g, spot_col.b, 0.08 + 0.03 * pulse + 0.10 * _hero_switch_flash))
	_hero_stage_wrap.draw_circle(Vector2(cx, cy_glow + 8.0), 68.0 + 16.0 * _hero_switch_flash, Color(1.0, 0.78, 0.26, 0.07 + 0.04 * pulse + 0.16 * _hero_switch_flash))

	# Elliptical holographic pedestal platform beneath boots (breathing rings)
	var ped_rx: float = minf(sz.x * 0.36, 108.0)
	var breath_outer: float = 0.5 + 0.5 * sin(_menu_fx_time * 1.85)
	var breath_inner: float = 0.5 + 0.5 * sin(_menu_fx_time * 1.85 - 0.75)
	var r_outer_scale: float = 1.0 + 0.055 * (breath_outer - 0.5) * 2.0
	var r_inner_scale: float = 1.0 + 0.075 * (breath_inner - 0.5) * 2.0
	var halo_col := Color(0.96, 0.22, 0.20) if is_custom else Color(0.18, 0.62, 0.96)
	var base_col := Color(0.18, 0.06, 0.08, 0.90) if is_custom else Color(0.06, 0.10, 0.18, 0.90)
	var inner_ring_col := Color(1.0, 0.36, 0.32) if is_custom else Color(0.38, 0.86, 1.0)
	_hero_stage_wrap.draw_set_transform(Vector2(cx, ped_y), 0.0, Vector2(1.0, 0.26))
	_hero_stage_wrap.draw_circle(Vector2.ZERO, ped_rx * (1.10 + 0.09 * breath_outer), Color(halo_col.r, halo_col.g, halo_col.b, 0.12 + 0.12 * breath_outer + 0.14 * _hero_switch_flash))
	_hero_stage_wrap.draw_circle(Vector2.ZERO, ped_rx * 0.88 * r_outer_scale, base_col)
	_hero_stage_wrap.draw_arc(Vector2.ZERO, ped_rx * 0.94 * r_outer_scale, 0.0, TAU, 40, Color(1.0, 0.84, 0.32, 0.20 + 0.18 * breath_outer), 6.5, true)
	_hero_stage_wrap.draw_arc(Vector2.ZERO, ped_rx * 0.92 * r_outer_scale, 0.0, TAU, 40, Color(1.0, 0.82, 0.30, minf(1.0, 0.68 + 0.28 * breath_outer + 0.22 * _hero_switch_flash)), 2.6 + 0.8 * breath_outer, true)
	_hero_stage_wrap.draw_arc(Vector2.ZERO, ped_rx * 0.62 * r_inner_scale, 0.0, TAU, 32, Color(inner_ring_col.r, inner_ring_col.g, inner_ring_col.b, minf(1.0, 0.34 + 0.42 * breath_inner + 0.35 * _hero_switch_flash)), 1.8 + 0.8 * breath_inner, true)
	_hero_stage_wrap.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Subtle 4 corner reticle ticks
	var tc := Color(1.0, 0.36, 0.34, 0.42) if is_custom else Color(0.40, 0.86, 1.0, 0.42)
	var m: float = 10.0
	var tl: float = 12.0
	_hero_stage_wrap.draw_line(Vector2(m, m), Vector2(m + tl, m), tc, 1.5)
	_hero_stage_wrap.draw_line(Vector2(m, m), Vector2(m, m + tl), tc, 1.5)
	_hero_stage_wrap.draw_line(Vector2(sz.x - m, m), Vector2(sz.x - m - tl, m), tc, 1.5)
	_hero_stage_wrap.draw_line(Vector2(sz.x - m, m), Vector2(sz.x - m, m + tl), tc, 1.5)
	_hero_stage_wrap.draw_line(Vector2(m, sz.y - m), Vector2(m + tl, sz.y - m), tc, 1.5)
	_hero_stage_wrap.draw_line(Vector2(m, sz.y - m), Vector2(m, sz.y - m - tl), tc, 1.5)
	_hero_stage_wrap.draw_line(Vector2(sz.x - m, sz.y - m), Vector2(sz.x - m - tl, sz.y - m), tc, 1.5)
	_hero_stage_wrap.draw_line(Vector2(sz.x - m, sz.y - m), Vector2(sz.x - m, sz.y - m - tl), tc, 1.5)


func _draw_brand_glint() -> void:
	if not is_instance_valid(_brand_glint_fx):
		return
	var cyc: float = fmod(_menu_fx_time, 4.5)
	if cyc > 0.90:
		return
	var sz: Vector2 = _brand_glint_fx.size
	if sz.x <= 2.0 or sz.y <= 2.0:
		return
	var t: float = cyc / 0.90
	var x_pos: float = lerpf(-sz.x * 0.2, sz.x * 1.15, t)
	var w: float = maxf(44.0, sz.x * 0.14)
	var skew: float = sz.y * 0.45
	var a: float = sin(t * PI) * 0.14
	var pts := PackedVector2Array([
		Vector2(x_pos, 0.0),
		Vector2(x_pos + w, 0.0),
		Vector2(x_pos + w - skew, sz.y),
		Vector2(x_pos - skew, sz.y),
	])
	_brand_glint_fx.draw_colored_polygon(pts, Color(1.0, 0.92, 0.68, a))


func _attach_rim_shimmer(_panel: Control, _col: Color, _phase_off: float) -> void:
	return


static func _get_overlay_card(ov: Control) -> Control:
	if ov == null:
		return null
	for ch in ov.get_children():
		if ch is PanelContainer:
			return ch as Control
		for gch in ch.get_children():
			if gch is PanelContainer:
				return gch as Control
	return null


func _build_ui() -> void:
	_panel_shimmer_fx.clear()
	_mode_card_btns.clear()
	_bg_tex = TextureRect.new()
	_bg_tex.texture = TEX_BG
	_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_tex.offset_left = -22.0
	_bg_tex.offset_top = -16.0
	_bg_tex.offset_right = 22.0
	_bg_tex.offset_bottom = 16.0
	_bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_tex.z_index = -600
	add_child(_bg_tex)

	_init_menu_particles()
	_bg_fx = Control.new()
	_bg_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_fx.z_index = -550
	_bg_fx.draw.connect(_draw_menu_bg_fx)
	add_child(_bg_fx)

	_roam_layer = Control.new()
	_roam_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_roam_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_roam_layer.clip_contents = true
	_roam_layer.z_index = -500
	_roam_layer.draw.connect(_draw_roam_trails)
	add_child(_roam_layer)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.z_index = 10
	add_child(center)
	UIStyle.apply_safe_area_to_control(center)

	_hub_container = VBoxContainer.new()
	_hub_container.custom_minimum_size = Vector2(960, 560)
	_hub_container.add_theme_constant_override("separation", 10)
	center.add_child(_hub_container)

	# Top Economy Bar: Forged HD Cyan Frame
	_econ_panel = PanelContainer.new()
	_econ_panel.clip_contents = true
	var ep_sb := UIStyle.make_panel_stylebox("topbar", 34, 14)
	_econ_panel.add_theme_stylebox_override("panel", ep_sb)
	_hub_container.add_child(_econ_panel)

	_brand_glint_fx = Control.new()
	_brand_glint_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_brand_glint_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_brand_glint_fx.clip_contents = true
	_brand_glint_fx.draw.connect(_draw_brand_glint)
	_econ_panel.add_child(_brand_glint_fx)

	var econ_bar := HBoxContainer.new()
	econ_bar.add_theme_constant_override("separation", 10)
	_econ_panel.add_child(econ_bar)

	var brand_box := HBoxContainer.new()
	brand_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brand_box.add_theme_constant_override("separation", 10)
	brand_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	econ_bar.add_child(brand_box)

	var brand_accent := ColorRect.new()
	brand_accent.color = Color(1.0, 0.84, 0.28)
	brand_accent.custom_minimum_size = Vector2(4, 28)
	brand_accent.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	brand_box.add_child(brand_accent)

	var brand_lbl := Label.new()
	brand_lbl.text = "NAMELESS CLASH"
	brand_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	brand_lbl.add_theme_font_size_override("font_size", 26)
	brand_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.10, 0.96))
	brand_lbl.add_theme_constant_override("outline_size", 4)
	brand_lbl.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.72))
	brand_lbl.add_theme_constant_override("shadow_offset_x", 0)
	brand_lbl.add_theme_constant_override("shadow_offset_y", 2)
	brand_lbl.modulate = Color(1.0, 0.89, 0.36)
	brand_box.add_child(brand_lbl)

	_play_games_btn = Button.new()
	_play_games_btn.custom_minimum_size = Vector2(156, 40)
	_play_games_btn.focus_mode = Control.FOCUS_NONE
	_play_games_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_play_games_btn.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_play_games_btn.add_theme_font_size_override("font_size", 13)
	_play_games_btn.pressed.connect(func():
		SettingsManager.play_ui_click()
		if PlayGamesManager.is_signed_in:
			PlayGamesManager.check_sign_in()
		else:
			PlayGamesManager.sign_in()
	)
	_play_games_btn.visible = (OS.get_name() == "Android")
	econ_bar.add_child(_play_games_btn)
	PlayGamesManager.sign_in_changed.connect(func(signed_in: bool, d_name: String, _pid: String):
		_refresh_play_games_btn()
		if signed_in and not d_name.is_empty() and is_instance_valid(_callsign_label):
			_callsign_label.text = ProfileManager.player_name.to_upper()
	)
	PlayGamesManager.sign_in_failed.connect(func(_reason: String):
		if is_instance_valid(_play_games_btn):
			_play_games_btn.text = "SIGN IN FAILED"
			UIStyle.style_layer_button(_play_games_btn, "red", "", 10, 4)
			_play_games_btn.add_theme_font_size_override("font_size", 13)
			get_tree().create_timer(2.5).timeout.connect(_refresh_play_games_btn)
	)
	_refresh_play_games_btn()

	_coin_pill_panel = PanelContainer.new()
	var coin_pill: PanelContainer = _coin_pill_panel
	coin_pill.add_theme_stylebox_override("panel", UIStyle.make_hd_texture_stylebox(UIStyle.HD_ROW_TEXTURES["gold"] as Texture2D, 16, 7, 18.0, 18.0, 10.0, 10.0, Color.WHITE))
	coin_pill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	coin_pill.resized.connect(func():
		if is_instance_valid(_coin_pill_panel):
			_coin_pill_panel.pivot_offset = _coin_pill_panel.size * 0.5
	)
	coin_pill.gui_input.connect(func(ev: InputEvent):
		if ProfileManager.BETA_RELEASE_MODE:
			return
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			_open_coin_shop()
	)
	econ_bar.add_child(coin_pill)

	var coin_pill_hb := HBoxContainer.new()
	coin_pill_hb.add_theme_constant_override("separation", 6)
	coin_pill_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	coin_pill_hb.mouse_filter = Control.MOUSE_FILTER_PASS
	coin_pill.add_child(coin_pill_hb)

	_coin_pill_lbl = _add_coin_icon_label(coin_pill_hb, ProfileManager.format_coins(ProfileManager.coins), 22, 17, Color(1.0, 0.88, 0.30), true)

	var coin_plus_btn := _make_arcade_button("+", Color(0.36, 0.98, 0.56), 24.0, 15, Color(0.08, 0.32, 0.16, 0.98))
	coin_plus_btn.custom_minimum_size = Vector2(26, 24)
	coin_plus_btn.tooltip_text = "Open NC Shop"
	coin_plus_btn.pressed.connect(func(): _open_coin_shop())
	coin_pill_hb.add_child(coin_plus_btn)

	ProfileManager.coins_changed.connect(func(new_c: int):
		var c_str: String = ProfileManager.format_coins(new_c)
		if is_instance_valid(_coin_pill_lbl):
			_coin_pill_lbl.text = c_str
		if is_instance_valid(_coin_pill_panel) and _coin_pill_panel.is_inside_tree():
			_coin_pill_panel.pivot_offset = _coin_pill_panel.size * 0.5
			_coin_pill_panel.scale = Vector2(1.10, 1.10)
			var ctw := _coin_pill_panel.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			ctw.tween_property(_coin_pill_panel, "scale", Vector2.ONE, 0.22)
		if is_instance_valid(_shop_coin_lbl):
			_shop_coin_lbl.text = c_str
		if is_instance_valid(_crate_coin_lbl) and not _crate_spinning:
			_crate_coin_lbl.text = c_str
		if is_instance_valid(_ach_coin_lbl):
			_ach_coin_lbl.text = c_str
		if is_instance_valid(_coin_shop_coin_lbl):
			_coin_shop_coin_lbl.text = c_str
	)

	_crate_top_btn = _make_arcade_button("CRATES & DAILY", Color(0.35, 0.96, 0.56), 40.0, 14, Color(0.08, 0.24, 0.14, 0.98))
	_crate_top_btn.custom_minimum_size = Vector2(194, 40)
	_crate_top_btn.pressed.connect(_open_crate_overlay)
	econ_bar.add_child(_crate_top_btn)

	_mute_top_btn = Button.new()
	_mute_top_btn.custom_minimum_size = Vector2(114, 40)
	_mute_top_btn.focus_mode = Control.FOCUS_NONE
	_mute_top_btn.expand_icon = true
	_mute_top_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_mute_top_btn.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_mute_top_btn.add_theme_font_size_override("font_size", 14)
	_mute_top_btn.add_theme_constant_override("icon_max_width", 22)
	_mute_top_btn.add_theme_constant_override("h_separation", 7)
	_mute_top_btn.pressed.connect(func(): SettingsManager.toggle_master_mute())
	_refresh_mute_button()
	econ_bar.add_child(_mute_top_btn)

	# Main Split: Left Side Rail + Your Soldier Showcase + Right Big Touch Battle Modes
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	_hub_container.add_child(split)

	var win_panel_sb := UIStyle.make_panel_stylebox("gold", 36, 30)

	# Left Side Rail: Mobile-Friendly Big-Icon Tiles (Achievements, Leaderboards, NC Shop, Weapons, Credits)
	_left_rail_panel = PanelContainer.new()
	var left_rail_panel: PanelContainer = _left_rail_panel
	left_rail_panel.custom_minimum_size = Vector2(216, 0)
	var lr_sb := UIStyle.make_hd_texture_stylebox(TEX_PANEL_CYAN, 26, 26, 36.0, 36.0, 34.0, 34.0)
	lr_sb.content_margin_top = 34.0
	left_rail_panel.add_theme_stylebox_override("panel", lr_sb)
	split.add_child(left_rail_panel)

	var left_rail := VBoxContainer.new()
	left_rail.add_theme_constant_override("separation", 10)
	left_rail_panel.add_child(left_rail)

	_ach_top_btn = _make_icon_card_button("ACHIEVEMENTS", "res://assets/ui/icons/icon_achievements.png", Color(0.76, 0.56, 1.0), 74.0, 14, Color(0.16, 0.10, 0.28, 0.98), 52)
	_ach_top_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ach_top_btn.pressed.connect(_open_achievements_overlay)
	left_rail.add_child(_ach_top_btn)

	var btn_leaderboards := _make_icon_card_button("LEADERBOARDS", "res://assets/ui/icons/icon_leaderboards.png", Color(0.32, 0.88, 1.0), 74.0, 14, Color(0.08, 0.20, 0.30, 0.98), 52)
	btn_leaderboards.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn_leaderboards.pressed.connect(_open_leaderboard_overlay)
	left_rail.add_child(btn_leaderboards)

	_coin_shop_top_btn = _make_icon_card_button("NC SHOP", "res://assets/ui/icons/icon_coin.png", Color(0.38, 0.98, 0.58), 74.0, 14, Color(0.08, 0.28, 0.14, 0.98), 52)
	_coin_shop_top_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_coin_shop_top_btn.pressed.connect(func(): _open_coin_shop())
	left_rail.add_child(_coin_shop_top_btn)

	_top_shop_btn = _make_icon_card_button("SHOP", "res://assets/ui/icons/icon_weapons.png", Color(1.0, 0.82, 0.24), 74.0, 14, Color(0.24, 0.17, 0.05, 0.98), 52)
	_top_shop_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_top_shop_btn.pressed.connect(_open_gun_shop)
	left_rail.add_child(_top_shop_btn)

	var btn_credits := _make_icon_card_button("CREDITS", "res://assets/ui/icons/icon_credits.png", Color(0.95, 0.78, 0.25), 74.0, 14, Color(0.11, 0.15, 0.22, 0.95), 52)
	btn_credits.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn_credits.pressed.connect(_open_credits)
	left_rail.add_child(btn_credits)

	# Center-Left Card: Your Soldier Showcase
	_preview_panel = PanelContainer.new()
	var preview_panel: PanelContainer = _preview_panel
	preview_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_panel.size_flags_stretch_ratio = 0.88
	preview_panel.add_theme_stylebox_override("panel", win_panel_sb)
	split.add_child(preview_panel)
	_attach_rim_shimmer(preview_panel, Color(0.42, 0.86, 1.0), 0.0)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 8)
	preview_panel.add_child(pv)

	_callsign_label = Label.new()
	_callsign_label.text = ProfileManager.player_name.to_upper()
	_callsign_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_callsign_label.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_callsign_label.add_theme_font_size_override("font_size", 28)
	_callsign_label.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.09, 0.95))
	_callsign_label.add_theme_constant_override("outline_size", 3)
	_callsign_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.65))
	_callsign_label.add_theme_constant_override("shadow_offset_x", 0)
	_callsign_label.add_theme_constant_override("shadow_offset_y", 2)
	_callsign_label.modulate = Color(1.0, 0.86, 0.28)
	_callsign_label.mouse_filter = Control.MOUSE_FILTER_STOP
	_callsign_label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_callsign_label.tooltip_text = "Tap to rename"
	_callsign_label.gui_input.connect(func(ev: InputEvent):
		if (ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (ev as InputEventMouseButton).pressed) or (ev is InputEventScreenTouch and (ev as InputEventScreenTouch).pressed):
			_show_name_prompt(true)
	)
	pv.add_child(_callsign_label)

	var p_div := ColorRect.new()
	p_div.color = Color(0.38, 0.78, 1.0, 0.36)
	p_div.custom_minimum_size = Vector2(0, 2)
	pv.add_child(p_div)

	var stage := PanelContainer.new()
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.custom_minimum_size = Vector2(210, 168)
	stage.clip_contents = true
	stage.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("sky", Color.WHITE, 6, 6))
	pv.add_child(stage)

	_hero_stage_wrap = Control.new()
	_hero_stage_wrap.draw.connect(_draw_hero_stage_pedestal)
	stage.add_child(_hero_stage_wrap)

	var anchor := Control.new()
	anchor.set_anchors_preset(Control.PRESET_CENTER)
	anchor.z_index = 4
	_hero_stage_wrap.add_child(anchor)

	_preview = SoldierPreview.new()
	_preview.shuffle_guns = false
	_preview.hide_weapons = true
	_preview.scale = Vector2(3.4, 3.4)
	anchor.add_child(_preview)
	_hero_stage_wrap.resized.connect(func():
		if is_instance_valid(_preview):
			_preview.position.y = _get_hero_preview_base_y()
			_preview.scale = Vector2.ONE * _get_hero_preview_scale()
	)

	var prev_agent_btn := _make_arcade_button("<", Color(0.28, 0.56, 0.96), 60.0, 26, Color(0.10, 0.15, 0.26, 0.92))
	prev_agent_btn.z_index = 25
	prev_agent_btn.custom_minimum_size = Vector2(46, 60)
	prev_agent_btn.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	prev_agent_btn.offset_left = 12.0
	prev_agent_btn.offset_top = -30.0
	prev_agent_btn.offset_right = 58.0
	prev_agent_btn.offset_bottom = 30.0
	prev_agent_btn.pressed.connect(func(): _cycle_main_agent(-1))
	_hero_stage_wrap.add_child(prev_agent_btn)

	var next_agent_btn := _make_arcade_button(">", Color(0.28, 0.56, 0.96), 60.0, 26, Color(0.10, 0.15, 0.26, 0.92))
	next_agent_btn.z_index = 25
	next_agent_btn.custom_minimum_size = Vector2(46, 60)
	next_agent_btn.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	next_agent_btn.offset_left = -58.0
	next_agent_btn.offset_top = -30.0
	next_agent_btn.offset_right = -12.0
	next_agent_btn.offset_bottom = 30.0
	next_agent_btn.pressed.connect(func(): _cycle_main_agent(1))
	_hero_stage_wrap.add_child(next_agent_btn)

	_loadout_label = Label.new()
	_loadout_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loadout_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_loadout_label.add_theme_font_size_override("font_size", 17)
	_loadout_label.modulate = Color(0.76, 0.82, 0.88)
	_update_loadout_label()
	pv.add_child(_loadout_label)

	var hero_btn_row := HBoxContainer.new()
	hero_btn_row.add_theme_constant_override("separation", 8)
	pv.add_child(hero_btn_row)

	_agents_btn = _make_arcade_button("AGENTS", Color(0.92, 0.24, 0.28), 48.0, 13, Color(0.24, 0.08, 0.10, 0.96))
	_agents_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_layer_button(_agents_btn, "red", UIStyle.infer_icon_for_text("SELECT AGENT"), 13, 8)
	_agents_btn.pressed.connect(func():
		_open_agent_select(false, true)
	)
	hero_btn_row.add_child(_agents_btn)

	_customize_btn = _make_arcade_button("CUSTOMIZATION", Color(0.86, 0.62, 0.24), 48.0, 13, Color(0.18, 0.14, 0.10, 0.96))
	_customize_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_layer_button(_customize_btn, "gold", UIStyle.infer_icon_for_text("CUSTOMIZE"), 13, 8)
	_customize_btn.pressed.connect(func():
		_select_custom_character()
		_transition_to(NetworkManager.go_to_avatar_garage)
	)
	hero_btn_row.add_child(_customize_btn)
	_update_customize_button_state()

	var btn_practice_mini := _make_arcade_button("PRACTICE MODE", Color(0.78, 0.48, 1.0), 38.0, 13, Color(0.20, 0.10, 0.34, 0.96))
	btn_practice_mini.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_practice_mini.pressed.connect(_open_test_mode_overlay)
	pv.add_child(btn_practice_mini)

	# Right Card: Big Mobile Battle Mode Buttons
	_nav_panel = PanelContainer.new()
	var nav_panel: PanelContainer = _nav_panel
	nav_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav_panel.size_flags_stretch_ratio = 1.08
	nav_panel.add_theme_stylebox_override("panel", win_panel_sb.duplicate())
	split.add_child(nav_panel)
	_attach_rim_shimmer(nav_panel, Color(1.0, 0.86, 0.34), 2.3)

	var nav_v := VBoxContainer.new()
	nav_v.add_theme_constant_override("separation", 10)
	nav_v.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_panel.add_child(nav_v)

	var nav_hdr := Label.new()
	nav_hdr.text = "CHOOSE MODE"
	nav_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nav_hdr.add_theme_font_override("font", UIStyle.FONT_MAIN)
	nav_hdr.add_theme_font_size_override("font_size", 18)
	nav_hdr.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.09, 0.94))
	nav_hdr.add_theme_constant_override("outline_size", 2)
	nav_hdr.modulate = Color(1.0, 0.86, 0.28)
	nav_v.add_child(nav_hdr)

	var n_div := ColorRect.new()
	n_div.color = Color(1.0, 0.82, 0.28, 0.36)
	n_div.custom_minimum_size = Vector2(0, 2)
	nav_v.add_child(n_div)

	var mode_grid := GridContainer.new()
	mode_grid.columns = 2
	mode_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mode_grid.add_theme_constant_override("h_separation", 14)
	mode_grid.add_theme_constant_override("v_separation", 14)
	nav_v.add_child(mode_grid)

	var btn_solo := _make_icon_card_button("GUN GAME", "res://assets/ui/icons/icon_gun_game.png", Color(0.98, 0.78, 0.22), 132.0, 17, Color(0.24, 0.18, 0.06, 0.98), 82)
	btn_solo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_solo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn_solo.pressed.connect(_open_gun_mode_overlay.bind(false))
	mode_grid.add_child(btn_solo)

	_agent_mode_btn = _make_icon_card_button("AGENT CLASH", "res://assets/ui/icons/icon_agent_clash.png", Color(0.30, 0.92, 0.48), 132.0, 17, Color(0.09, 0.28, 0.16, 0.98), 82)
	_agent_mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_agent_mode_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_agent_mode_btn.pressed.connect(_open_gun_mode_overlay.bind(true))
	mode_grid.add_child(_agent_mode_btn)

	var btn_chase := _make_icon_card_button("CHASE GAME", "res://assets/ui/icons/icon_practice.png", Color(1.0, 0.44, 0.22), 132.0, 17, Color(0.32, 0.11, 0.08, 0.98), 82)
	btn_chase.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_chase.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn_chase.pressed.connect(_open_gun_mode_overlay.bind(false, true))
	mode_grid.add_child(btn_chase)

	var btn_local := _make_icon_card_button("LOCAL MODE", "res://assets/ui/icons/icon_local_mode.png", Color(0.95, 0.36, 0.34), 132.0, 17, Color(0.28, 0.09, 0.11, 0.98), 82)
	btn_local.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_local.size_flags_vertical = Control.SIZE_EXPAND_FILL
	btn_local.pressed.connect(_open_local_mode_overlay)
	mode_grid.add_child(btn_local)

	_mode_card_btns.append_array([btn_solo, _agent_mode_btn, btn_chase, btn_local])

	var bottom_row := HBoxContainer.new()
	bottom_row.add_theme_constant_override("separation", 10)
	nav_v.add_child(bottom_row)

	var btn_settings := _make_arcade_button("SETTINGS", Color(0.75, 0.84, 0.96), 50.0, 17)
	btn_settings.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_settings.pressed.connect(_open_settings_popup)
	bottom_row.add_child(btn_settings)

	var btn_quit := _make_arcade_button("QUIT", Color(0.92, 0.30, 0.30), 50.0, 17)
	btn_quit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_quit.pressed.connect(func(): get_tree().quit())
	bottom_row.add_child(btn_quit)

	_build_credits_overlay()
	_build_agent_select_overlay()
	_build_test_mode_overlay()
	_build_map_select_overlay()
	_build_match_settings_overlay()
	_build_gun_mode_overlays()
	_build_local_mode_overlays()
	_build_gun_shop_overlay()
	_build_crate_overlay()
	_build_achievements_overlay()
	_build_leaderboard_overlay()
	_build_coin_shop_overlay()
	_build_coin_purchase_popup()
	_build_settings_overlay()
	_update_crate_badge()
	_update_ach_badge()
	_update_new_item_badges()
	if not ProfileManager.new_badges_changed.is_connected(_update_new_item_badges):
		ProfileManager.new_badges_changed.connect(_update_new_item_badges)
	if not SettingsManager.settings_changed.is_connected(_refresh_mute_button):
		SettingsManager.settings_changed.connect(_refresh_mute_button)
	if NetworkManager.pending_menu_overlay == "gun_game_settings":
		NetworkManager.pending_menu_overlay = ""
		_open_match_settings(false)


func _get_sound_icon(muted: bool) -> Texture2D:
	if not muted and _sound_on_icon_cache != null:
		return _sound_on_icon_cache
	if muted and _sound_off_icon_cache != null:
		return _sound_off_icon_cache

	var sz: int = 28
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var cy: float = 13.5
	var spk_col := Color(0.95, 0.72, 0.72) if muted else Color(0.88, 0.98, 1.0)
	var wave_col := Color(0.62, 0.94, 1.0)
	var x_col := Color(1.0, 0.42, 0.42)
	var wave_center := Vector2(14.0, cy)

	for y in range(sz):
		for x in range(sz):
			var fx := float(x)
			var fy := float(y)
			var px_col := Color(0.0, 0.0, 0.0, 0.0)

			# Speaker body (x: 4..8) + flared cone (x: 8..15)
			if fx >= 3.5 and fx <= 15.5:
				var half_h: float = 3.5 if fx <= 8.0 else lerpf(3.5, 8.2, clampf((fx - 8.0) / 6.5, 0.0, 1.0))
				var dy: float = absf(fy - cy)
				var dx_edge: float = minf(fx - 3.5, 15.5 - fx)
				var a_spk: float = clampf(minf(half_h + 0.6 - dy, dx_edge + 0.4), 0.0, 1.0)
				if a_spk > 0.0:
					px_col = Color(spk_col.r, spk_col.g, spk_col.b, a_spk)

			if muted:
				var pt := Vector2(fx, fy)
				var d1: float = pt.distance_to(Geometry2D.get_closest_point_to_segment(pt, Vector2(18.0, 9.0), Vector2(25.0, 18.0)))
				var d2: float = pt.distance_to(Geometry2D.get_closest_point_to_segment(pt, Vector2(25.0, 9.0), Vector2(18.0, 18.0)))
				var d_min: float = minf(d1, d2)
				var a_x: float = clampf(1.65 - d_min, 0.0, 1.0)
				if a_x > px_col.a:
					px_col = Color(x_col.r, x_col.g, x_col.b, a_x)
			else:
				var dx: float = fx - wave_center.x
				if dx >= 1.2 and absf(fy - cy) <= dx * 1.12:
					var dist: float = Vector2(fx, fy).distance_to(wave_center)
					var a_arc1: float = clampf(1.35 - absf(dist - 5.2), 0.0, 1.0)
					var a_arc2: float = clampf(1.35 - absf(dist - 9.0), 0.0, 1.0)
					var a_arc: float = maxf(a_arc1, a_arc2)
					if a_arc > px_col.a:
						px_col = Color(wave_col.r, wave_col.g, wave_col.b, a_arc)

			img.set_pixel(x, y, px_col)

	var tex := ImageTexture.create_from_image(img)
	if muted:
		_sound_off_icon_cache = tex
	else:
		_sound_on_icon_cache = tex
	return tex


func _refresh_play_games_btn() -> void:
	if not is_instance_valid(_play_games_btn):
		return
	if PlayGamesManager.is_signed_in:
		var gname: String = PlayGamesManager.display_name if not PlayGamesManager.display_name.is_empty() else "PLAY GAMES"
		_play_games_btn.text = "✓ %s" % gname.substr(0, 12).to_upper()
		UIStyle.style_layer_button(_play_games_btn, "green", "", 10, 4)
	else:
		_play_games_btn.text = "PLAY SIGN IN"
		UIStyle.style_layer_button(_play_games_btn, "blue", "", 10, 4)
	_play_games_btn.add_theme_font_size_override("font_size", 13)


func _refresh_mute_button() -> void:
	if not is_instance_valid(_mute_top_btn):
		return
	var muted: bool = SettingsManager.is_game_muted()
	_mute_top_btn.text = "MUTED" if muted else "SOUND"
	_mute_top_btn.tooltip_text = "Unmute full game sound" if muted else "Mute full game sound"
	UIStyle.style_layer_button(_mute_top_btn, "red" if muted else "sky", "", 10, 4)
	_mute_top_btn.add_theme_font_size_override("font_size", 14)
	_mute_top_btn.icon = _get_sound_icon(muted)
	_mute_top_btn.add_theme_color_override("icon_normal_color", Color.WHITE)
	_mute_top_btn.add_theme_color_override("icon_hover_color", Color(1.08, 1.08, 1.08))
	_mute_top_btn.add_theme_color_override("icon_pressed_color", Color(0.86, 0.86, 0.90))
	if muted:
		_mute_top_btn.add_theme_color_override("font_color", Color(1.0, 0.82, 0.82))
		_mute_top_btn.add_theme_color_override("font_hover_color", Color.WHITE)
		_mute_top_btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.88, 0.88))
	else:
		_mute_top_btn.add_theme_color_override("font_color", Color(0.90, 0.97, 1.0))
		_mute_top_btn.add_theme_color_override("font_hover_color", Color.WHITE)
		_mute_top_btn.add_theme_color_override("font_pressed_color", Color(0.80, 0.92, 1.0))


func _build_settings_overlay() -> void:
	var packed := load("res://scenes/SettingsMenu.tscn") as PackedScene
	if packed == null:
		return
	var inst := packed.instantiate() as Control
	if inst == null:
		return
	_settings_overlay = inst
	_settings_overlay.set("is_embedded_popup", true)
	_settings_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_settings_overlay.z_index = 274
	_settings_overlay.visible = false
	add_child(_settings_overlay)


func _open_settings_popup() -> void:
	if _settings_overlay != null:
		_settings_overlay.call("open_popup")


func _build_credits_overlay() -> void:
	_credits_overlay = ColorRect.new()
	_credits_overlay.z_index = 250
	_credits_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_overlay.color = Color(0.02, 0.03, 0.06, 0.84)
	_credits_overlay.visible = false
	add_child(_credits_overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_credits_overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 440)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 22, 18))
	cc.add_child(card)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 10)
	card.add_child(cv)

	var c_title := Label.new()
	c_title.text = "NAMELESS CLASH"
	c_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c_title.add_theme_font_size_override("font_size", 26)
	c_title.modulate = Color(1.0, 0.82, 0.28)
	cv.add_child(c_title)

	const COMPANY_LOGO_PATH: String = "res://assets/company_logo.png"
	var logo_tex: Texture2D = null
	if ResourceLoader.exists(COMPANY_LOGO_PATH):
		logo_tex = load(COMPANY_LOGO_PATH) as Texture2D
	if logo_tex == null:
		var logo_abs: String = ProjectSettings.globalize_path(COMPANY_LOGO_PATH)
		if FileAccess.file_exists(logo_abs):
			var logo_img := Image.load_from_file(logo_abs)
			if logo_img != null and not logo_img.is_empty():
				logo_tex = ImageTexture.create_from_image(logo_img)
	if logo_tex != null:
		var logo_rect := TextureRect.new()
		logo_rect.texture = logo_tex
		logo_rect.custom_minimum_size = Vector2(220, 220)
		logo_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		logo_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		cv.add_child(logo_rect)

	var c_body := Label.new()
	c_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c_body.autowrap_mode = TextServer.AUTOWRAP_WORD
	c_body.add_theme_font_size_override("font_size", 15)
	c_body.text = (
		"Developed by Nameless Forge\n\n"
		+ "Fast-Paced 2D Multiplayer Arena Combat!\n"
		+ "Play Solo against AI Bots or battle friends over Local Wi-Fi / Hotspot.\n"
		+ "Visit Character Customization & Weapons to unlock skins and gear."
	)
	cv.add_child(c_body)

	var close_btn := _make_arcade_button("CLOSE", Color(0.98, 0.56, 0.14), 48.0, 18)
	close_btn.pressed.connect(_close_credits)
	cv.add_child(close_btn)


func _hide_enter_panels() -> void:
	var panels: Array[Control] = [_econ_panel, _left_rail_panel, _preview_panel, _nav_panel]
	for p in panels:
		if is_instance_valid(p):
			p.modulate.a = 0.0
	for mb in _mode_card_btns:
		if is_instance_valid(mb):
			mb.modulate.a = 0.0


func trigger_intro_reveal() -> void:
	defer_enter_animation = false
	SettingsManager.play_bgm("menu")
	_play_enter_animation()


func _play_enter_animation() -> void:
	_hub_container.modulate.a = 1.0
	var panels: Array[Control] = [_econ_panel, _left_rail_panel, _preview_panel, _nav_panel]
	for p in panels:
		if is_instance_valid(p):
			p.modulate.a = 0.0
	for mb in _mode_card_btns:
		if is_instance_valid(mb):
			mb.modulate.a = 0.0

	var start_stagger := func() -> void:
		for i in range(panels.size()):
			var p: Control = panels[i]
			if not is_instance_valid(p) or not p.is_inside_tree():
				continue
			p.pivot_offset = p.size * 0.5
			p.scale = Vector2(0.95, 0.95)
			var tw := create_tween().set_parallel(true)
			var d: float = float(i) * 0.05
			tw.tween_property(p, "modulate:a", 1.0, 0.26).set_delay(d).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(p, "scale", Vector2.ONE, 0.28).set_delay(d).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		for j in range(_mode_card_btns.size()):
			var mb: Button = _mode_card_btns[j]
			if not is_instance_valid(mb) or not mb.is_inside_tree():
				continue
			mb.pivot_offset = mb.size * 0.5
			mb.scale = Vector2(0.92, 0.92)
			var mtw := create_tween().set_parallel(true)
			var md: float = 0.18 + float(j) * 0.04
			mtw.tween_property(mb, "modulate:a", 1.0, 0.24).set_delay(md).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			mtw.tween_property(mb, "scale", Vector2.ONE, 0.26).set_delay(md).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	start_stagger.call_deferred()


func _transition_to(target_fn: Callable) -> void:
	if _transitioning:
		return
	_transitioning = true
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(_hub_container, "modulate:a", 0.0, 0.16)
	tw.finished.connect(target_fn)


func _select_bot_difficulty(level: int) -> void:
	NetworkManager.bot_difficulty = clampi(level, 0, 2)
	_refresh_diff_buttons()


func _refresh_diff_buttons() -> void:
	var active_variants: Array[String] = ["green", "gold", "red"]
	for i in range(_diff_buttons.size()):
		var db: Button = _diff_buttons[i]
		var is_active: bool = (i == NetworkManager.bot_difficulty)
		UIStyle.style_layer_button(db, active_variants[i] if is_active else "dark", "", 12, 8)
		db.modulate = Color.WHITE if is_active else Color(0.78, 0.84, 0.92)


func _on_quick_host_pressed() -> void:
	var err: Error = NetworkManager.host_game(NetworkManager.local_room_name)
	if err == OK:
		_transition_to(NetworkManager.go_to_lobby)


func _open_credits() -> void:
	UIStyle.animate_overlay_pop_in(_credits_overlay, _get_overlay_card(_credits_overlay))


func _close_credits() -> void:
	var tw := create_tween()
	tw.tween_property(_credits_overlay, "modulate:a", 0.0, 0.14)
	tw.finished.connect(func(): _credits_overlay.visible = false)


func _build_agent_select_overlay() -> void:
	_agent_select_overlay = ColorRect.new()
	_agent_select_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_agent_select_overlay.color = Color(0.02, 0.03, 0.06, 0.90)
	_agent_select_overlay.z_index = 250
	_agent_select_overlay.visible = false
	add_child(_agent_select_overlay)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	_agent_select_overlay.add_child(margin)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 18, 16))
	margin.add_child(panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	panel.add_child(root_v)

	# Top Header: Close (Left) | "Agent Clash" (Center) | Continue (Right)
	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 12)
	root_v.add_child(top_row)

	var close_btn := _make_arcade_button("CLOSE", Color(0.95, 0.42, 0.36), 42.0, 15, Color(0.24, 0.10, 0.12))
	close_btn.custom_minimum_size = Vector2(140, 42)
	close_btn.pressed.connect(_close_agent_select)
	top_row.add_child(close_btn)

	_agent_kit_title = Label.new()
	_agent_kit_title.text = "Agent Clash"
	_agent_kit_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_agent_kit_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_agent_kit_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_agent_kit_title.add_theme_font_size_override("font_size", 22)
	_agent_kit_title.modulate = Color(1.0, 0.88, 0.36)
	top_row.add_child(_agent_kit_title)

	_agent_play_btn = _make_arcade_button("CONTINUE", Color(0.30, 0.92, 0.48), 42.0, 15, Color(0.09, 0.30, 0.16))
	_agent_play_btn.custom_minimum_size = Vector2(210, 42)
	_agent_play_btn.pressed.connect(func():
		if not _agent_select_for_practice and not ProfileManager.is_agent_unlocked(_agent_preview_idx, false):
			if ProfileManager.buy_agent(_agent_preview_idx):
				ProfileManager.apply_archetype_preset(_agent_preview_idx, true)
				SettingsManager.play_unlocked()
				if is_instance_valid(_coin_pill_lbl):
					_coin_pill_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
				if is_instance_valid(_preview):
					_preview.refresh_from_profile()
				_update_loadout_label()
				_refresh_agent_select_ui()
				var ag: Dictionary = AgentData.get_agent(_agent_preview_idx)
				var ag_name: String = str(ag.get("agent_name", "Agent"))
				var ag_title: String = str(ag.get("title", ""))
				_show_big_win_spotlight([{
					"kind": "agent_unlock",
					"agent_id": _agent_preview_idx,
					"agent_name": ag_name,
					"agent_title": ag_title,
					"is_duplicate": false,
					"coins_won": 0,
					"item_value": ProfileManager.get_agent_unlock_price(),
					"label": "%s (%s)" % [ag_name, ag_title] if not ag_title.is_empty() else ag_name,
					"short_label": ag_name,
					"color": Color(0.86, 0.48, 1.0),
				}])
			return
		if _agent_select_for_practice:
			ProfileManager.apply_archetype_preset(_agent_preview_idx, false)
		else:
			ProfileManager.apply_archetype_preset(_agent_preview_idx, true)
		_preview_saved_match_mode = -1
		NetworkManager.disconnect_network()
		NetworkManager.active_server_region = ""
		NetworkManager.pending_mock_bot_names.clear()
		NetworkManager.practice_shooting_range = false
		NetworkManager.match_mode = 2
		if _agent_select_for_practice:
			NetworkManager.test_mode_enabled = true
			NetworkManager.test_bot_behavior = _test_bot_choice
			_open_map_select(func():
				if is_instance_valid(_agent_select_overlay) and _agent_select_overlay.visible:
					_close_agent_select()
				_transition_to(NetworkManager.go_to_arena)
			)
		else:
			NetworkManager.test_mode_enabled = false
			_open_match_settings(true)
	)
	top_row.add_child(_agent_play_btn)

	# Main Split Content: Left = Full Preview Screen + Abilities | Right = All Agents (2 per row)
	var main_split := HBoxContainer.new()
	main_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_split.add_theme_constant_override("separation", 12)
	root_v.add_child(main_split)

	# Left Column: Full Preview Stage + Ability Buttons below it
	var left_card := PanelContainer.new()
	left_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_card.size_flags_stretch_ratio = 1.15
	left_card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 16, 14))
	main_split.add_child(left_card)

	var lv := VBoxContainer.new()
	lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 10)
	left_card.add_child(lv)

	_agent_kit_body = null

	var stage := PanelContainer.new()
	stage.custom_minimum_size = Vector2(0, 270)
	stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.clip_contents = true
	stage.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("blue", Color.WHITE, 14, 14))
	lv.add_child(stage)

	var stage_view := TextureRect.new()
	stage_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stage_view.stretch_mode = TextureRect.STRETCH_SCALE
	stage_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage_view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	stage.add_child(stage_view)

	var sv := SubViewport.new()
	sv.world_2d = World2D.new()
	sv.size = Vector2i(1320, 580)
	sv.size_2d_override = Vector2i(660, 290)
	sv.size_2d_override_stretch = true
	sv.msaa_2d = Viewport.MSAA_2X
	sv.render_target_update_mode = SubViewport.UPDATE_DISABLED
	stage_view.add_child(sv)
	stage_view.texture = sv.get_texture()

	stage_view.resized.connect(func():
		var w: int = maxi(64, int(round(stage_view.size.x)))
		var h: int = maxi(64, int(round(stage_view.size.y)))
		if is_instance_valid(sv):
			sv.size_2d_override = Vector2i(w, h)
			sv.size = Vector2i(w * 2, h * 2)
	)
	stage_view.visibility_changed.connect(func():
		if is_instance_valid(sv):
			sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS if stage_view.is_visible_in_tree() else SubViewport.UPDATE_DISABLED
	)

	_agent_preview_arena = Node2D.new()
	_agent_preview_arena.set_script(load("res://scripts/AgentPreviewArena.gd"))
	sv.add_child(_agent_preview_arena)

	var ab_grid := GridContainer.new()
	ab_grid.columns = 2
	ab_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ab_grid.add_theme_constant_override("h_separation", 10)
	ab_grid.add_theme_constant_override("v_separation", 10)
	lv.add_child(ab_grid)

	_agent_preview_btns.clear()
	for slot_i in range(4):
		var is_ult: bool = (slot_i == 3)
		var b_col: Color = Color(1.0, 0.78, 0.24) if is_ult else Color(0.32, 0.78, 1.0)
		var b_bg: Color = Color(0.24, 0.16, 0.06, 0.95) if is_ult else Color(0.08, 0.16, 0.26, 0.95)
		var ab_btn := _make_arcade_button("Ability", b_col, 64.0, 14, b_bg)
		UIStyle.style_layer_button(ab_btn, "gold" if is_ult else "green", "", 18, 14)
		ab_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		ab_btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		ab_btn.expand_icon = true
		ab_btn.add_theme_constant_override("icon_max_width", 28)
		ab_btn.add_theme_constant_override("h_separation", 8)
		ab_btn.clip_text = true
		ab_btn.pressed.connect(_trigger_preview_ability.bind(slot_i))
		ab_grid.add_child(ab_btn)
		_agent_preview_btns.append(ab_btn)

	_practice_agent_bot_row = HBoxContainer.new()
	_practice_agent_bot_row.add_theme_constant_override("separation", 8)
	_practice_agent_bot_row.visible = false
	lv.add_child(_practice_agent_bot_row)

	_practice_unique_agents_cb = CheckBox.new()
	_practice_unique_agents_cb.text = "  Unique Agents (No Duplicates — Including You)"
	_practice_unique_agents_cb.button_pressed = NetworkManager.unique_agents
	_practice_unique_agents_cb.add_theme_font_size_override("font_size", 13)
	_practice_unique_agents_cb.modulate = Color(0.75, 0.92, 1.0)
	_practice_unique_agents_cb.toggled.connect(func(on: bool):
		NetworkManager.unique_agents = on
		_sync_unique_agents_checkboxes()
	)
	_practice_agent_bot_row.add_child(_practice_unique_agents_cb)

	# Right Column: All Agents Scrollable Grid (2 per row)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.0
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	main_split.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	scroll.add_child(grid)

	_agent_cards.clear()
	for i in _get_sorted_agent_indices():
		var ag: Dictionary = AgentData.AGENTS[i]
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(0, 108)
		cb.clip_text = true
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cb.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		cb.icon = _make_agent_icon(i)
		cb.add_theme_font_size_override("font_size", 15)
		cb.text = "  %s\n  (%s)" % [str(ag["agent_name"]), str(ag["title"])]
		cb.set_meta("agent_idx", i)
		cb.pressed.connect(_select_agent.bind(i))
		var lock_tr := TextureRect.new()
		lock_tr.name = "LockIcon"
		lock_tr.texture = load("res://assets/ui/icons/icon_lock.png") as Texture2D
		lock_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lock_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lock_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lock_tr.anchor_left = 1.0
		lock_tr.anchor_right = 1.0
		lock_tr.anchor_top = 0.0
		lock_tr.anchor_bottom = 0.0
		lock_tr.offset_left = -40.0
		lock_tr.offset_top = 12.0
		lock_tr.offset_right = -14.0
		lock_tr.offset_bottom = 38.0
		lock_tr.visible = false
		cb.add_child(lock_tr)
		grid.add_child(cb)
		_agent_cards.append(cb)

	_refresh_agent_select_ui()


const REWORKED_PART_PRIORITY: Array[int] = [
	14, 21, 24, 26, 7, 15, 27, 1, 13, 16, 17, 18, 20, 25, 28, 29, 30, 0
]


func _get_sorted_agent_indices() -> Array[int]:
	var total: int = mini(AgentData.AGENTS.size(), ProfileManager.ARCHETYPES.size())
	var indices: Array[int] = []
	for i in range(total):
		indices.append(i)
	indices.sort_custom(func(a: int, b: int) -> bool:
		var a_unl: bool = ProfileManager.is_agent_unlocked(a, false)
		var b_unl: bool = ProfileManager.is_agent_unlocked(b, false)
		if a_unl != b_unl:
			return a_unl
		var a_name: String = str(AgentData.AGENTS[a].get("agent_name", "")).to_lower()
		var b_name: String = str(AgentData.AGENTS[b].get("agent_name", "")).to_lower()
		return a_name < b_name
	)
	return indices


const CUSTOM_CHARACTER_CYCLE_ID: int = -1


func _update_customize_button_state() -> void:
	if is_instance_valid(_agents_btn):
		_agents_btn.text = "AGENTS"
	if is_instance_valid(_customize_btn):
		_customize_btn.text = "CUSTOMIZATION"


func _update_loadout_label() -> void:
	_update_customize_button_state()
	if not is_instance_valid(_loadout_label):
		return
	if ProfileManager.is_using_custom_dummy():
		_loadout_label.text = "Custom Character"
		return
	var arch_d: Dictionary = ProfileManager.ARCHETYPES[clampi(ProfileManager.archetype_id, 0, ProfileManager.ARCHETYPES.size() - 1)]
	var full_name: String = str(arch_d.get("name", "Hero"))
	var callsign: String = str(arch_d.get("callsign", full_name))
	_loadout_label.text = "Agent - %s" % callsign


func _cycle_main_agent(step: int) -> void:
	var order: Array[int] = []
	for i in _get_sorted_agent_indices():
		if ProfileManager.is_agent_unlocked(i, false):
			order.append(i)
	order.append(CUSTOM_CHARACTER_CYCLE_ID)
	if order.is_empty():
		return
	var cur_id: int = CUSTOM_CHARACTER_CYCLE_ID if ProfileManager.is_using_custom_dummy() else ProfileManager.archetype_id
	var cur_pos: int = order.find(cur_id)
	if cur_pos < 0:
		cur_pos = 0
	var next_id: int = order[posmod(cur_pos + step, order.size())]
	if next_id == CUSTOM_CHARACTER_CYCLE_ID:
		_select_custom_character()
	else:
		_select_agent(next_id)
	_hero_switch_flash = 1.0
	if is_instance_valid(_preview) and _preview.is_inside_tree():
		var base_y: float = _get_hero_preview_base_y()
		var target_sc: float = _get_hero_preview_scale()
		_preview.position = Vector2(float(step) * 28.0, base_y)
		_preview.scale = Vector2.ONE * (target_sc * 0.87)
		var ptw := _preview.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ptw.tween_property(_preview, "position:x", 0.0, 0.22)
		ptw.tween_property(_preview, "scale", Vector2.ONE * target_sc, 0.22)
	if is_instance_valid(_callsign_label) and _callsign_label.is_inside_tree():
		_callsign_label.pivot_offset = _callsign_label.size * 0.5
		_callsign_label.scale = Vector2(1.08, 1.08)
		_callsign_label.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(_callsign_label, "scale", Vector2.ONE, 0.20)


func _select_custom_character() -> void:
	ProfileManager.restore_custom_dummy(true)
	ProfileManager.mark_dummy_used(ProfileManager.dummy_id)
	if is_instance_valid(_preview):
		_preview.refresh_from_profile()
	_update_loadout_label()


func _select_agent(idx: int) -> void:
	_agent_preview_idx = clampi(idx, 0, AgentData.AGENTS.size() - 1)
	if ProfileManager.is_agent_unlocked(_agent_preview_idx, false):
		ProfileManager.apply_archetype_preset(_agent_preview_idx, true)
		ProfileManager.mark_agent_played(_agent_preview_idx)
		if is_instance_valid(_preview):
			_preview.refresh_from_profile()
		_update_loadout_label()
	_refresh_agent_select_ui()


func _refresh_agent_select_ui() -> void:
	var idx: int = clampi(_agent_preview_idx, 0, AgentData.AGENTS.size() - 1)
	var ag: Dictionary = AgentData.get_agent(idx)
	var bw: Dictionary = ag["base_weapon"]
	var abils: Array = ag["abilities"]
	var ult: Dictionary = ag["ultimate"]
	var is_sel_unlocked: bool = ProfileManager.is_agent_unlocked(idx, _agent_select_for_practice)
	var unlock_price: int = ProfileManager.get_agent_unlock_price()
	if is_instance_valid(_agent_kit_title):
		var lock_tag: String = ""
		if not ProfileManager.is_agent_unlocked(idx, false):
			lock_tag = "  (FREE IN PRACTICE)" if _agent_select_for_practice else ("  (ACHIEVEMENT ONLY)" if ProfileManager.is_agent_achievement_only(idx) else ("  (%s NC)" % ProfileManager.format_coins(unlock_price)))
		_agent_kit_title.text = "Agent Clash  —  %s (%s)%s" % [str(ag["agent_name"]).to_upper(), str(ag["role"]), lock_tag]
	if is_instance_valid(_agent_preview_arena) and _agent_preview_arena.has_method("set_agent"):
		_agent_preview_arena.set_agent(idx)
	if is_instance_valid(_agent_kit_body):
		_agent_kit_body.text = "BASE WEAPON: %s (%d DMG) — Tap an ability below to preview!" % [str(bw["name"]), int(bw["damage"])]
	for si in range(_agent_preview_btns.size()):
		var btn: Button = _agent_preview_btns[si]
		if not is_instance_valid(btn):
			continue
		var ab_slot: Dictionary = ult if si == 3 else (abils[si] as Dictionary)
		var ab_kind: String = str(ab_slot.get("kind", ""))
		btn.icon = AgentData.get_ability_icon_texture(ab_kind)
		if si == 3:
			btn.text = " ULT: %s" % str(ult["name"])
		else:
			btn.text = " %d: %s" % [si + 1, str(abils[si]["name"])]
	if is_instance_valid(_agent_play_btn):
		if _agent_select_browse_only and is_sel_unlocked:
			_agent_play_btn.visible = false
		elif _agent_select_for_practice:
			_agent_play_btn.visible = true
			_agent_play_btn.text = "START PRACTICE (AGENT)"
			_agent_play_btn.icon = UIStyle.get_icon("play")
			_agent_play_btn.expand_icon = true
			_agent_play_btn.add_theme_constant_override("icon_max_width", 30)
			_agent_play_btn.disabled = false
			_agent_play_btn.modulate = Color.WHITE
		elif is_sel_unlocked:
			_agent_play_btn.visible = true
			_agent_play_btn.text = "CONTINUE"
			_agent_play_btn.icon = UIStyle.get_icon("play")
			_agent_play_btn.expand_icon = true
			_agent_play_btn.add_theme_constant_override("icon_max_width", 30)
			_agent_play_btn.disabled = false
			_agent_play_btn.modulate = Color.WHITE
		else:
			_agent_play_btn.visible = true
			if ProfileManager.is_agent_achievement_only(idx):
				_agent_play_btn.text = "ACHIEVEMENT REQUIRED"
				_agent_play_btn.icon = UIStyle.get_icon("lock")
				_agent_play_btn.disabled = true
				_agent_play_btn.modulate = Color(0.60, 0.58, 0.64)
			else:
				var can_afford: bool = ProfileManager.coins >= unlock_price
				_agent_play_btn.text = "UNLOCK (%s NC)" % ProfileManager.format_coins(unlock_price)
				_apply_coin_button_icon(_agent_play_btn, 20)
				_agent_play_btn.disabled = not can_afford
				_agent_play_btn.modulate = Color(1.0, 0.88, 0.30) if can_afford else Color(0.60, 0.58, 0.64)
	var sorted_order: Array[int] = _get_sorted_agent_indices()
	var card_by_idx: Dictionary = {}
	for card in _agent_cards:
		var c_idx: int = int(card.get_meta("agent_idx")) if card.has_meta("agent_idx") else -1
		if c_idx >= 0:
			card_by_idx[c_idx] = card
	for pos in range(sorted_order.size()):
		var cid: int = sorted_order[pos]
		if card_by_idx.has(cid):
			var c_node: Button = card_by_idx[cid] as Button
			if is_instance_valid(c_node) and c_node.get_parent() != null:
				c_node.get_parent().move_child(c_node, pos)
	for card in _agent_cards:
		var c_idx: int = int(card.get_meta("agent_idx")) if card.has_meta("agent_idx") else -1
		if c_idx < 0 or c_idx >= AgentData.AGENTS.size():
			continue
		var c_ag: Dictionary = AgentData.AGENTS[c_idx]
		var is_sel: bool = (c_idx == idx)
		var owned_perm: bool = ProfileManager.is_agent_unlocked(c_idx, false)
		var playable_now: bool = ProfileManager.is_agent_unlocked(c_idx, _agent_select_for_practice)
		if owned_perm:
			card.text = "  %s\n  (%s)" % [str(c_ag["agent_name"]), str(c_ag["title"])]
		elif _agent_select_for_practice:
			card.text = "  %s\n  (FREE IN PRACTICE)" % str(c_ag["agent_name"])
		else:
			card.text = "  %s\n  %s" % [str(c_ag["agent_name"]), "ACHIEVEMENT ONLY" if ProfileManager.is_agent_achievement_only(c_idx) else ("%s NC" % ProfileManager.format_coins(unlock_price))]
		var lock_node: Node = card.get_node_or_null("LockIcon")
		if lock_node is Control:
			(lock_node as Control).visible = not playable_now
		UIStyle.set_new_badge_visible(card, ProfileManager.is_agent_new(c_idx), "NewBadge", -8.0, 8.0, 11)
		var ac: Color = c_ag["accent"] as Color
		var card_var: String = "gold" if is_sel else ("blue" if playable_now else "red")
		if is_sel and playable_now:
			var ac_var: String = _variant_for_color(ac)
			card_var = "gold" if (ac_var == "yellow" or ac_var == "orange") else "gold"
		card.modulate = Color.WHITE if (playable_now or is_sel) else Color(0.76, 0.76, 0.82)
		UIStyle.style_card_button(card, card_var, 10, 8, true)


func _trigger_preview_ability(slot_i: int) -> void:
	var idx: int = clampi(_agent_preview_idx, 0, AgentData.AGENTS.size() - 1)
	var ab: Dictionary = AgentData.get_ability_slot(idx, slot_i)
	if is_instance_valid(_agent_kit_body):
		var prefix: String = "ULT" if slot_i == 3 else ("ABIL %d" % (slot_i + 1))
		_agent_kit_body.text = "%s — %s: %s" % [prefix, str(ab["name"]), str(ab["desc"])]
	if is_instance_valid(_agent_preview_arena) and _agent_preview_arena.has_method("cast_slot"):
		_agent_preview_arena.cast_slot(slot_i)


func _make_agent_icon(arch_idx: int) -> Texture2D:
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
	var scale_f: float = 68.0 / float(maxi(used.size.x, used.size.y))
	var tw: int = maxi(1, int(round(float(used.size.x) * scale_f)))
	var th: int = maxi(1, int(round(float(used.size.y) * scale_f)))
	trimmed.resize(tw, th, Image.INTERPOLATE_BILINEAR)
	var sq := Image.create(76, 76, false, Image.FORMAT_RGBA8)
	sq.fill(Color(0, 0, 0, 0))
	sq.blit_rect(trimmed, Rect2i(0, 0, tw, th), Vector2i((76 - tw) / 2, (76 - th) / 2))
	return ImageTexture.create_from_image(sq)


var _preview_saved_match_mode: int = -1


func _sync_unique_agents_checkboxes() -> void:
	for cb in [_test_unique_agents_cb, _practice_unique_agents_cb]:
		if is_instance_valid(cb):
			cb.set_pressed_no_signal(NetworkManager.unique_agents)


func _open_agent_select(for_practice: bool = false, browse_only: bool = false) -> void:
	_preview_saved_match_mode = NetworkManager.match_mode
	NetworkManager.match_mode = 2
	_agent_select_for_practice = for_practice
	_agent_select_browse_only = browse_only
	_agent_preview_idx = clampi(ProfileManager.archetype_id, 0, AgentData.AGENTS.size() - 1)
	if not for_practice and not ProfileManager.is_agent_unlocked(_agent_preview_idx, false):
		_agent_preview_idx = 0
		ProfileManager.apply_archetype_preset(0, false)
	if is_instance_valid(_practice_agent_bot_row):
		_practice_agent_bot_row.visible = for_practice
	_sync_unique_agents_checkboxes()
	_refresh_agent_select_ui()
	if is_instance_valid(_preview):
		_preview.visible = false
	_agent_select_overlay.visible = true
	_agent_select_overlay.modulate.a = 0.0
	create_tween().tween_property(_agent_select_overlay, "modulate:a", 1.0, 0.16)


func _close_agent_select() -> void:
	if _preview_saved_match_mode >= 0:
		NetworkManager.match_mode = _preview_saved_match_mode
		_preview_saved_match_mode = -1
	if is_instance_valid(_preview):
		_preview.visible = true
	if is_instance_valid(_agent_select_overlay):
		_agent_select_overlay.visible = false
	_update_new_item_badges()


func _build_test_mode_overlay() -> void:
	_test_mode_overlay = ColorRect.new()
	_test_mode_overlay.z_index = 220
	_test_mode_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_test_mode_overlay.color = Color(0.02, 0.03, 0.06, 0.86)
	_test_mode_overlay.visible = false
	add_child(_test_mode_overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_test_mode_overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(720, 380)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 20, 18))
	cc.add_child(card)

	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 12)
	card.add_child(cv)

	var top_row := HBoxContainer.new()
	cv.add_child(top_row)

	var title := Label.new()
	title.text = "PRACTICE MODE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 22)
	title.modulate = Color(0.38, 0.92, 0.88)
	top_row.add_child(title)

	var close_btn := _make_arcade_button("CLOSE", Color(0.95, 0.42, 0.36), 38.0, 14)
	close_btn.custom_minimum_size = Vector2(96, 38)
	close_btn.pressed.connect(_close_test_mode_overlay)
	top_row.add_child(close_btn)

	var boxes_row := HBoxContainer.new()
	boxes_row.add_theme_constant_override("separation", 12)
	cv.add_child(boxes_row)

	# Box 1: Gameplay Mode (Gun Mode, Agent Mode)
	var mode_box := PanelContainer.new()
	mode_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mode_box.size_flags_stretch_ratio = 0.85
	mode_box.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("sky", Color.WHITE, 18, 14))
	boxes_row.add_child(mode_box)

	var mode_vb := VBoxContainer.new()
	mode_vb.add_theme_constant_override("separation", 7)
	mode_box.add_child(mode_vb)

	var mode_lbl := Label.new()
	mode_lbl.text = "GAMEPLAY MODE"
	mode_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode_lbl.add_theme_font_size_override("font_size", 14)
	mode_lbl.modulate = Color(0.75, 0.85, 0.95)
	mode_vb.add_child(mode_lbl)

	_test_mode_type_buttons.clear()
	var mode_specs: Array[Dictionary] = [
		{"mode": 0, "label": "GUN MODE"},
		{"mode": 2, "label": "AGENT MODE"},
		{"mode": 5, "label": "CHASE MODE"},
		{"mode": 4, "label": "SHOOTING RANGE"}
	]
	for ms in mode_specs:
		var mb := Button.new()
		mb.text = str(ms["label"])
		mb.custom_minimum_size = Vector2(0, 38)
		mb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mb.add_theme_font_size_override("font_size", 14)
		mb.pressed.connect(func():
			_test_mode_choice = int(ms["mode"])
			_refresh_test_mode_ui()
		)
		mode_vb.add_child(mb)
		_test_mode_type_buttons.append(mb)

	# Box 2: Bot Behavior (Still, Move Only, Attack) + Bot Count (- / +)
	var bot_box := PanelContainer.new()
	bot_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot_box.size_flags_stretch_ratio = 1.45
	bot_box.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("blue", Color.WHITE, 18, 14))
	boxes_row.add_child(bot_box)

	var bot_vb := VBoxContainer.new()
	bot_vb.add_theme_constant_override("separation", 10)
	bot_box.add_child(bot_vb)

	var beh_lbl := Label.new()
	beh_lbl.text = "BOT BEHAVIOR"
	beh_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	beh_lbl.add_theme_font_size_override("font_size", 14)
	beh_lbl.modulate = Color(0.75, 0.85, 0.95)
	bot_vb.add_child(beh_lbl)

	var beh_row := HBoxContainer.new()
	beh_row.add_theme_constant_override("separation", 8)
	bot_vb.add_child(beh_row)

	_test_bot_beh_buttons.clear()
	var beh_labels: Array[String] = ["STILL", "MOVE ONLY", "ATTACK"]
	for i in range(beh_labels.size()):
		var bb := Button.new()
		bb.text = beh_labels[i]
		bb.custom_minimum_size = Vector2(0, 44)
		bb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bb.add_theme_font_size_override("font_size", 14)
		bb.pressed.connect(func():
			_test_bot_choice = i
			_refresh_test_mode_ui()
		)
		beh_row.add_child(bb)
		_test_bot_beh_buttons.append(bb)

	var t_bot_row := HBoxContainer.new()
	t_bot_row.add_theme_constant_override("separation", 8)
	bot_vb.add_child(t_bot_row)

	var t_bot_lbl := Label.new()
	t_bot_lbl.text = "BOT COUNT:"
	t_bot_lbl.add_theme_font_size_override("font_size", 14)
	t_bot_lbl.modulate = Color(0.75, 0.85, 0.95)
	t_bot_row.add_child(t_bot_lbl)

	var t_bot_val := Label.new()
	t_bot_val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_bot_val.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_bot_val.add_theme_font_size_override("font_size", 16)
	t_bot_val.modulate = Color(1.0, 0.88, 0.35)
	t_bot_val.text = str(clampi(NetworkManager.test_bot_count, 1, NetworkManager.MAX_BOTS))

	_test_bot_minus_btn = _make_arcade_button("-", Color(0.95, 0.42, 0.36), 40.0, 16)
	_test_bot_minus_btn.custom_minimum_size = Vector2(54, 40)
	_test_bot_minus_btn.pressed.connect(func():
		NetworkManager.test_bot_count = maxi(1, NetworkManager.test_bot_count - 1)
		t_bot_val.text = str(NetworkManager.test_bot_count)
		_refresh_bot_stepper_buttons()
	)
	t_bot_row.add_child(_test_bot_minus_btn)
	t_bot_row.add_child(t_bot_val)

	_test_bot_plus_btn = _make_arcade_button("+", Color(0.32, 0.92, 0.48), 40.0, 16)
	_test_bot_plus_btn.custom_minimum_size = Vector2(54, 40)
	_test_bot_plus_btn.pressed.connect(func():
		NetworkManager.test_bot_count = mini(NetworkManager.MAX_BOTS, NetworkManager.test_bot_count + 1)
		t_bot_val.text = str(NetworkManager.test_bot_count)
		_refresh_bot_stepper_buttons()
	)
	t_bot_row.add_child(_test_bot_plus_btn)

	_test_unique_agents_cb = CheckBox.new()
	_test_unique_agents_cb.text = "  Unique Agents (No Duplicates — Including You)"
	_test_unique_agents_cb.button_pressed = NetworkManager.unique_agents
	_test_unique_agents_cb.add_theme_font_size_override("font_size", 14)
	_test_unique_agents_cb.modulate = Color(0.75, 0.92, 1.0)
	_test_unique_agents_cb.toggled.connect(func(on: bool):
		NetworkManager.unique_agents = on
		_sync_unique_agents_checkboxes()
	)
	bot_vb.add_child(_test_unique_agents_cb)

	# Bottom section: Gravity & Jet Speed (1 horizontal line)
	var grav_jet_row := HBoxContainer.new()
	grav_jet_row.add_theme_constant_override("separation", 16)
	cv.add_child(grav_jet_row)

	var grav_row := HBoxContainer.new()
	grav_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grav_row.add_theme_constant_override("separation", 8)
	grav_jet_row.add_child(grav_row)

	var grav_lbl := Label.new()
	grav_lbl.text = "GRAVITY:"
	grav_lbl.custom_minimum_size = Vector2(78, 0)
	grav_lbl.add_theme_font_size_override("font_size", 14)
	grav_lbl.modulate = Color(0.75, 0.88, 1.0)
	grav_row.add_child(grav_lbl)

	_test_grav_slider = HSlider.new()
	_test_grav_slider.min_value = 0.0
	_test_grav_slider.max_value = 1.0
	_test_grav_slider.step = 0.05
	_test_grav_slider.value = NetworkManager.gravity_scale
	_test_grav_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_test_grav_slider.custom_minimum_size = Vector2(0, 28)
	UIStyle.style_tactical_slider(_test_grav_slider)
	_test_grav_slider.value_changed.connect(func(v: float):
		NetworkManager.gravity_scale = v
		SettingsManager.gravity_scale = v
		if is_instance_valid(_test_grav_val_lbl):
			_test_grav_val_lbl.text = "%.2fx" % v
	)
	grav_row.add_child(_test_grav_slider)

	_test_grav_val_lbl = Label.new()
	_test_grav_val_lbl.custom_minimum_size = Vector2(48, 0)
	_test_grav_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_test_grav_val_lbl.add_theme_font_size_override("font_size", 15)
	_test_grav_val_lbl.modulate = Color(1.0, 0.88, 0.35)
	_test_grav_val_lbl.text = "%.2fx" % NetworkManager.gravity_scale
	grav_row.add_child(_test_grav_val_lbl)

	var jet_row := HBoxContainer.new()
	jet_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	jet_row.add_theme_constant_override("separation", 8)
	grav_jet_row.add_child(jet_row)

	var jet_lbl := Label.new()
	jet_lbl.text = "JET SPEED:"
	jet_lbl.custom_minimum_size = Vector2(88, 0)
	jet_lbl.add_theme_font_size_override("font_size", 14)
	jet_lbl.modulate = Color(0.75, 0.88, 1.0)
	jet_row.add_child(jet_lbl)

	_test_jet_slider = HSlider.new()
	_test_jet_slider.min_value = 0.1
	_test_jet_slider.max_value = 1.0
	_test_jet_slider.step = 0.05
	_test_jet_slider.value = NetworkManager.jet_speed_scale
	_test_jet_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_test_jet_slider.custom_minimum_size = Vector2(0, 28)
	UIStyle.style_tactical_slider(_test_jet_slider)
	_test_jet_slider.value_changed.connect(func(v: float):
		NetworkManager.jet_speed_scale = clampf(v, 0.1, 1.0)
		SettingsManager.jet_speed_scale = NetworkManager.jet_speed_scale
		SettingsManager.save_settings()
		if is_instance_valid(_test_jet_val_lbl):
			_test_jet_val_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	)
	jet_row.add_child(_test_jet_slider)

	_test_jet_val_lbl = Label.new()
	_test_jet_val_lbl.custom_minimum_size = Vector2(48, 0)
	_test_jet_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_test_jet_val_lbl.add_theme_font_size_override("font_size", 15)
	_test_jet_val_lbl.modulate = Color(1.0, 0.88, 0.35)
	_test_jet_val_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	jet_row.add_child(_test_jet_val_lbl)

	var unlim_ab_cb := CheckBox.new()
	unlim_ab_cb.text = "  Unlimited Abilities & Ultimate (No Kills Required)"
	unlim_ab_cb.button_pressed = NetworkManager.unlimited_abilities_practice
	unlim_ab_cb.add_theme_font_size_override("font_size", 14)
	unlim_ab_cb.modulate = Color(0.95, 0.88, 0.45)
	unlim_ab_cb.toggled.connect(func(on: bool):
		NetworkManager.unlimited_abilities_practice = on
	)
	cv.add_child(unlim_ab_cb)

	_test_unlim_jet_chk = CheckBox.new()
	_test_unlim_jet_chk.text = "  Unlimited Jetpack"
	_test_unlim_jet_chk.button_pressed = NetworkManager.unlimited_jetpack
	_test_unlim_jet_chk.add_theme_font_size_override("font_size", 14)
	_test_unlim_jet_chk.modulate = Color(0.45, 0.90, 1.0)
	_test_unlim_jet_chk.toggled.connect(func(on: bool):
		NetworkManager.unlimited_jetpack = on
		SettingsManager.unlimited_jetpack = on
		SettingsManager.save_settings()
	)
	grav_jet_row.add_child(_test_unlim_jet_chk)

	_test_economy_chk = CheckBox.new()
	_test_economy_chk.text = "  In-Game Money System"
	_test_economy_chk.button_pressed = NetworkManager.economy_mode
	_test_economy_chk.add_theme_font_size_override("font_size", 14)
	_test_economy_chk.modulate = Color(0.45, 0.96, 0.65)
	_test_economy_chk.toggled.connect(func(on: bool):
		NetworkManager.economy_mode = on
		SettingsManager.economy_mode = on
		if on and NetworkManager.random_guns_mode:
			NetworkManager.random_guns_mode = false
			SettingsManager.random_guns_mode = false
		SettingsManager.save_settings()
	)
	cv.add_child(_test_economy_chk)

	var start_btn := _make_arcade_button("START PRACTICE", Color(0.30, 0.92, 0.56), 50.0, 18)
	start_btn.pressed.connect(func():
		if _test_mode_choice == 2:
			_close_test_mode_overlay()
			_open_agent_select(true)
			return
		NetworkManager.disconnect_network()
		NetworkManager.active_server_region = ""
		NetworkManager.pending_mock_bot_names.clear()
		NetworkManager.test_mode_enabled = true
		NetworkManager.practice_shooting_range = (_test_mode_choice == 4)
		NetworkManager.match_mode = 4 if _test_mode_choice == 5 else (0 if _test_mode_choice == 4 else _test_mode_choice)
		NetworkManager.test_bot_behavior = _test_bot_choice
		_close_test_mode_overlay()
		_open_map_select(func(): _transition_to(NetworkManager.go_to_arena))
	)
	cv.add_child(start_btn)
	_refresh_test_mode_ui()


func _refresh_test_mode_ui() -> void:
	var mode_vals: Array[int] = [0, 2, 5, 4]
	for i in range(_test_mode_type_buttons.size()):
		var btn: Button = _test_mode_type_buttons[i]
		var active: bool = (_test_mode_choice == mode_vals[i])
		UIStyle.style_layer_button(btn, "sky" if active else "dark", "", 12, 8)
		btn.modulate = Color.WHITE if active else Color(0.78, 0.84, 0.92)

	var beh_vars: Array[String] = ["sky", "gold", "red"]
	for i in range(_test_bot_beh_buttons.size()):
		var btn: Button = _test_bot_beh_buttons[i]
		var active: bool = (_test_bot_choice == i)
		UIStyle.style_layer_button(btn, beh_vars[i] if active else "dark", "", 12, 8)
		btn.modulate = Color.WHITE if active else Color(0.78, 0.84, 0.92)


func _open_test_mode_overlay() -> void:
	_test_mode_choice = 4 if NetworkManager.is_shooting_range_mode() else (5 if NetworkManager.is_chase_mode() else (2 if NetworkManager.is_agent_clash_mode() else 0))
	_test_bot_choice = clampi(NetworkManager.test_bot_behavior, 0, 2)
	if is_instance_valid(_test_grav_slider):
		_test_grav_slider.value = NetworkManager.gravity_scale
	if is_instance_valid(_test_grav_val_lbl):
		_test_grav_val_lbl.text = "%.2fx" % NetworkManager.gravity_scale
	if is_instance_valid(_test_economy_chk):
		_test_economy_chk.button_pressed = NetworkManager.economy_mode
	if is_instance_valid(_test_unlim_jet_chk):
		_test_unlim_jet_chk.button_pressed = NetworkManager.unlimited_jetpack
	_sync_unique_agents_checkboxes()
	_refresh_test_mode_ui()
	_refresh_bot_stepper_buttons()
	UIStyle.animate_overlay_pop_in(_test_mode_overlay, _get_overlay_card(_test_mode_overlay))


func _close_test_mode_overlay() -> void:
	if is_instance_valid(_test_mode_overlay):
		_test_mode_overlay.visible = false


func _build_map_select_overlay() -> void:
	_map_select_overlay = ColorRect.new()
	_map_select_overlay.z_index = 270
	_map_select_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map_select_overlay.color = Color(0.02, 0.03, 0.06, 0.90)
	_map_select_overlay.visible = false
	add_child(_map_select_overlay)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	_map_select_overlay.add_child(margin)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 20, 18))
	margin.add_child(card)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 12)
	card.add_child(mv)

	_map_title_label = Label.new()
	_map_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_map_title_label.add_theme_font_size_override("font_size", 24)
	_map_title_label.modulate = Color(0.45, 0.90, 1.0)
	mv.add_child(_map_title_label)

	var mid_row := HBoxContainer.new()
	mid_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_row.add_theme_constant_override("separation", 14)
	mv.add_child(mid_row)

	var prev_btn := _make_arcade_button("<", Color(0.36, 0.78, 1.0), 80.0, 28)
	prev_btn.custom_minimum_size = Vector2(76, 0)
	prev_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	prev_btn.pressed.connect(func():
		NetworkManager.selected_map_id = wrapi(NetworkManager.selected_map_id - 1, 0, NetworkManager.MAP_NAMES.size())
		_refresh_map_select_ui()
	)
	mid_row.add_child(prev_btn)

	var preview_frame := PanelContainer.new()
	preview_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_frame.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("blue", Color.WHITE, 14, 14))
	mid_row.add_child(preview_frame)

	_map_preview_tex = TextureRect.new()
	_map_preview_tex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_preview_tex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_map_preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_map_preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_frame.add_child(_map_preview_tex)

	var next_btn := _make_arcade_button(">", Color(0.36, 0.78, 1.0), 80.0, 28)
	next_btn.custom_minimum_size = Vector2(76, 0)
	next_btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
	next_btn.pressed.connect(func():
		NetworkManager.selected_map_id = wrapi(NetworkManager.selected_map_id + 1, 0, NetworkManager.MAP_NAMES.size())
		_refresh_map_select_ui()
	)
	mid_row.add_child(next_btn)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	mv.add_child(btn_row)

	var back_btn := _make_arcade_button("BACK", Color(0.95, 0.38, 0.36), 56.0, 20, Color(0.26, 0.10, 0.10, 0.96))
	back_btn.custom_minimum_size = Vector2(180, 56)
	back_btn.pressed.connect(func():
		_map_select_overlay.visible = false
		_pending_map_launch = Callable()
	)
	btn_row.add_child(back_btn)

	var select_btn := _make_arcade_button("SELECT MAP", Color(0.30, 0.92, 0.54), 56.0, 20)
	select_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if select_btn.icon != null:
		var pin_tr := TextureRect.new()
		pin_tr.texture = select_btn.icon
		pin_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pin_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pin_tr.custom_minimum_size = Vector2(30, 30)
		pin_tr.set_anchors_preset(Control.PRESET_CENTER_LEFT)
		pin_tr.offset_left = 14.0
		pin_tr.offset_right = 44.0
		pin_tr.offset_top = -15.0
		pin_tr.offset_bottom = 15.0
		pin_tr.modulate = Color(0.88, 0.91, 0.95, 0.92)
		pin_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		select_btn.add_child(pin_tr)
		select_btn.icon = null
	select_btn.pressed.connect(func():
		if is_instance_valid(_map_opt):
			_map_opt.selected = NetworkManager.selected_map_id
		_map_select_overlay.visible = false
		if _pending_map_launch.is_valid():
			_pending_map_launch.call()
	)
	btn_row.add_child(select_btn)


func _refresh_map_select_ui() -> void:
	var idx: int = clampi(NetworkManager.selected_map_id, 0, NetworkManager.MAP_NAMES.size() - 1)
	if is_instance_valid(_map_title_label):
		_map_title_label.text = "%s  (%d / %d)" % [NetworkManager.MAP_NAMES[idx].to_upper(), idx + 1, NetworkManager.MAP_NAMES.size()]
	if is_instance_valid(_map_preview_tex):
		_map_preview_tex.texture = _get_map_preview_texture(idx)
	if is_instance_valid(_map_opt):
		_map_opt.selected = idx


func _get_map_preview_texture(map_id: int) -> Texture2D:
	if _map_preview_cache.has(map_id):
		return _map_preview_cache[map_id] as Texture2D
	var res_p: String = "res://assets/tilemaps/preview_map_%d.webp" % map_id
	if not ResourceLoader.exists(res_p) and not FileAccess.file_exists(res_p):
		res_p = "res://assets/tilemaps/preview_map_%d.png" % map_id
	var tex: Texture2D = null
	if ResourceLoader.exists(res_p):
		tex = load(res_p) as Texture2D
	if tex == null:
		var img := Image.new()
		if img.load(ProjectSettings.globalize_path(res_p)) == OK:
			tex = ImageTexture.create_from_image(img)
	if tex == null:
		for lp in ["res://scenes/levels/level_%d.tscn" % map_id, "user://levels/level_%d.tscn" % map_id]:
			if ResourceLoader.exists(lp):
				var packed := ResourceLoader.load(lp) as PackedScene
				if packed != null:
					var st: SceneState = packed.get_state()
					var bgp: String = ""
					for pi in range(st.get_node_property_count(0)):
						if st.get_node_property_name(0, pi) == &"metadata/bg_path":
							bgp = str(st.get_node_property_value(0, pi))
							break
					if not bgp.is_empty():
						if ResourceLoader.exists(bgp):
							tex = load(bgp) as Texture2D
						elif FileAccess.file_exists(bgp):
							var bimg := Image.load_from_file(bgp)
							if bimg != null and not bimg.is_empty():
								tex = ImageTexture.create_from_image(bimg)
						if tex != null:
							break
	if tex != null:
		_map_preview_cache[map_id] = tex
	return tex


func _open_map_select(on_confirm: Callable) -> void:
	_pending_map_launch = on_confirm
	_refresh_map_select_ui()
	move_child(_map_select_overlay, get_child_count() - 1)
	_map_select_overlay.visible = true
	_map_select_overlay.modulate.a = 0.0
	create_tween().tween_property(_map_select_overlay, "modulate:a", 1.0, 0.14)


func _build_match_settings_overlay() -> void:
	_match_settings_overlay = ColorRect.new()
	_match_settings_overlay.z_index = 260
	_match_settings_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_match_settings_overlay.color = Color(0.02, 0.03, 0.06, 0.88)
	_match_settings_overlay.visible = false
	add_child(_match_settings_overlay)

	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 44)
	mc.add_theme_constant_override("margin_right", 44)
	mc.add_theme_constant_override("margin_top", 20)
	mc.add_theme_constant_override("margin_bottom", 20)
	_match_settings_overlay.add_child(mc)

	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 24, 16))
	mc.add_child(card)

	var outer_v := VBoxContainer.new()
	outer_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_v.add_theme_constant_override("separation", 10)
	card.add_child(outer_v)

	_ms_title_lbl = Label.new()
	_ms_title_lbl.text = "GUN GAME — MATCH SETTINGS"
	_ms_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ms_title_lbl.add_theme_font_size_override("font_size", 24)
	_ms_title_lbl.modulate = Color(0.35, 0.94, 0.56)
	outer_v.add_child(_ms_title_lbl)

	var ms_scroll := ScrollContainer.new()
	ms_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ms_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ms_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer_v.add_child(ms_scroll)

	var ms_pad := MarginContainer.new()
	ms_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ms_pad.add_theme_constant_override("margin_left", 4)
	ms_pad.add_theme_constant_override("margin_right", 14)
	ms_pad.add_theme_constant_override("margin_top", 4)
	ms_pad.add_theme_constant_override("margin_bottom", 4)
	ms_scroll.add_child(ms_pad)

	var mv := VBoxContainer.new()
	mv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mv.add_theme_constant_override("separation", 9)
	ms_pad.add_child(mv)

	var add_ms_section := func(title: String, col: Color) -> void:
		var sh := HBoxContainer.new()
		sh.add_theme_constant_override("separation", 10)
		mv.add_child(sh)
		var sl := Label.new()
		sl.text = title
		sl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		sl.add_theme_font_size_override("font_size", 14)
		sl.add_theme_color_override("font_color", col)
		sl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		sl.add_theme_constant_override("outline_size", 2)
		sh.add_child(sl)
		var line := ColorRect.new()
		line.custom_minimum_size = Vector2(0, 2)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.color = Color(col.r, col.g, col.b, 0.35)
		sh.add_child(line)

	# --- GAME CONFIGURATIONS (Main Match Settings: Bot Count, Gravity, Timer, Map + Advanced Settings) ---
	add_ms_section.call("GAME CONFIGURATIONS", Color(1.0, 0.84, 0.34))
	var b_row := HBoxContainer.new()
	b_row.add_theme_constant_override("separation", 10)
	mv.add_child(b_row)
	var b_lbl := Label.new()
	b_lbl.text = "TOTAL BOTS:"
	b_lbl.custom_minimum_size = Vector2(160, 0)
	b_lbl.add_theme_font_size_override("font_size", 16)
	b_lbl.modulate = Color(0.75, 0.88, 1.0)
	b_row.add_child(b_lbl)
	_ms_bot_minus_btn = _make_arcade_button("-", Color(0.95, 0.42, 0.36), 44.0, 20)
	_ms_bot_minus_btn.custom_minimum_size = Vector2(68, 44)
	_ms_bot_minus_btn.pressed.connect(func():
		NetworkManager.bot_count = maxi(1, NetworkManager.bot_count - 1)
		_ms_bot_val_lbl.text = str(NetworkManager.bot_count)
		_refresh_bot_stepper_buttons()
		_refresh_ms_team_ui()
	)
	b_row.add_child(_ms_bot_minus_btn)
	_ms_bot_val_lbl = Label.new()
	_ms_bot_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ms_bot_val_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_bot_val_lbl.add_theme_font_size_override("font_size", 20)
	_ms_bot_val_lbl.modulate = Color(1.0, 0.88, 0.35)
	_ms_bot_val_lbl.text = str(maxi(1, NetworkManager.bot_count))
	b_row.add_child(_ms_bot_val_lbl)
	_ms_bot_plus_btn = _make_arcade_button("+", Color(0.32, 0.92, 0.48), 44.0, 20)
	_ms_bot_plus_btn.custom_minimum_size = Vector2(68, 44)
	_ms_bot_plus_btn.pressed.connect(func():
		NetworkManager.bot_count = mini(NetworkManager.MAX_BOTS, NetworkManager.bot_count + 1)
		_ms_bot_val_lbl.text = str(NetworkManager.bot_count)
		_refresh_bot_stepper_buttons()
		_refresh_ms_team_ui()
	)
	b_row.add_child(_ms_bot_plus_btn)

	# Gravity & Timer sliders on 1 clean horizontal line
	NetworkManager.match_duration_minutes = NetworkManager.snap_match_minutes(NetworkManager.match_duration_minutes)
	var sliders_row := HBoxContainer.new()
	sliders_row.add_theme_constant_override("separation", 20)
	mv.add_child(sliders_row)

	var g_row := HBoxContainer.new()
	g_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	g_row.add_theme_constant_override("separation", 8)
	sliders_row.add_child(g_row)
	var g_lbl := Label.new()
	g_lbl.text = "GRAVITY:"
	g_lbl.custom_minimum_size = Vector2(82, 0)
	g_lbl.add_theme_font_size_override("font_size", 16)
	g_lbl.modulate = Color(0.75, 0.88, 1.0)
	g_row.add_child(g_lbl)
	_ms_grav_slider = HSlider.new()
	_ms_grav_slider.min_value = 0.0
	_ms_grav_slider.max_value = 1.0
	_ms_grav_slider.step = 0.05
	_ms_grav_slider.value = NetworkManager.gravity_scale
	_ms_grav_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_grav_slider.custom_minimum_size = Vector2(0, 36)
	UIStyle.style_tactical_slider(_ms_grav_slider)
	_ms_grav_slider.value_changed.connect(func(v: float):
		NetworkManager.gravity_scale = v
		SettingsManager.gravity_scale = v
		if is_instance_valid(_ms_grav_val_lbl):
			_ms_grav_val_lbl.text = "%.2fx" % v
	)
	g_row.add_child(_ms_grav_slider)
	_ms_grav_val_lbl = Label.new()
	_ms_grav_val_lbl.custom_minimum_size = Vector2(52, 0)
	_ms_grav_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ms_grav_val_lbl.add_theme_font_size_override("font_size", 16)
	_ms_grav_val_lbl.modulate = Color(1.0, 0.88, 0.35)
	_ms_grav_val_lbl.text = "%.2fx" % NetworkManager.gravity_scale
	g_row.add_child(_ms_grav_val_lbl)

	var t_row := HBoxContainer.new()
	t_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t_row.add_theme_constant_override("separation", 8)
	sliders_row.add_child(t_row)
	var t_lbl := Label.new()
	t_lbl.text = "TIMER:"
	t_lbl.custom_minimum_size = Vector2(64, 0)
	t_lbl.add_theme_font_size_override("font_size", 16)
	t_lbl.modulate = Color(0.75, 0.88, 1.0)
	t_row.add_child(t_lbl)
	_ms_timer_slider = HSlider.new()
	_ms_timer_slider.min_value = 0
	_ms_timer_slider.max_value = NetworkManager.MATCH_TIMER_OPTIONS.size() - 1
	_ms_timer_slider.step = 1
	_ms_timer_slider.value = maxi(0, NetworkManager.MATCH_TIMER_OPTIONS.find(NetworkManager.match_duration_minutes))
	_ms_timer_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_timer_slider.custom_minimum_size = Vector2(0, 36)
	UIStyle.style_tactical_slider(_ms_timer_slider)
	_ms_timer_slider.value_changed.connect(func(v: float):
		var opts: Array[int] = NetworkManager.get_active_timer_options(1 if _ms_for_chase else 0)
		var idx: int = clampi(int(round(v)), 0, opts.size() - 1)
		NetworkManager.match_duration_minutes = opts[idx]
		if is_instance_valid(_ms_timer_val_lbl):
			_ms_timer_val_lbl.text = "%d MIN" % NetworkManager.match_duration_minutes
	)
	t_row.add_child(_ms_timer_slider)
	_ms_timer_val_lbl = Label.new()
	_ms_timer_val_lbl.custom_minimum_size = Vector2(58, 0)
	_ms_timer_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ms_timer_val_lbl.add_theme_font_size_override("font_size", 16)
	_ms_timer_val_lbl.modulate = Color(1.0, 0.88, 0.35)
	_ms_timer_val_lbl.text = "%d MIN" % NetworkManager.match_duration_minutes
	t_row.add_child(_ms_timer_val_lbl)

	# Map selector row
	var m_row := HBoxContainer.new()
	m_row.add_theme_constant_override("separation", 10)
	mv.add_child(m_row)
	var m_lbl := Label.new()
	m_lbl.text = "MAP:"
	m_lbl.custom_minimum_size = Vector2(160, 0)
	m_lbl.add_theme_font_size_override("font_size", 16)
	m_lbl.modulate = Color(0.75, 0.88, 1.0)
	m_row.add_child(m_lbl)
	_ms_map_btn = _make_arcade_button("SELECT MAP", Color(0.36, 0.78, 1.0), 48.0, 17)
	_ms_map_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_map_btn.clip_text = true
	_ms_map_btn.pressed.connect(func():
		_open_map_select(func():
			if is_instance_valid(_ms_map_btn):
				_ms_map_btn.text = "MAP: %s" % NetworkManager.MAP_NAMES[clampi(NetworkManager.selected_map_id, 0, NetworkManager.MAP_NAMES.size() - 1)]
		)
	)
	m_row.add_child(_ms_map_btn)

	# Advanced Settings trigger button (opens all remaining options in a dedicated modal)
	var adv_btn := _make_arcade_button("ADVANCED SETTINGS", Color(1.0, 0.80, 0.28), 48.0, 17, Color(0.18, 0.14, 0.06, 0.96))
	adv_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_layer_button(adv_btn, "blue", "settings", 16, 10)
	adv_btn.pressed.connect(func():
		_refresh_ms_team_ui()
		_refresh_restricted_guns_label()
		UIStyle.animate_overlay_pop_in(_ms_adv_overlay, _get_overlay_card(_ms_adv_overlay))
	)
	mv.add_child(adv_btn)

	# --- ADVANCED SETTINGS MODAL (Jet Speed, Unlimited Jetpack, Match Type, Teams, Weapon Mode, Restrict Guns, Chase Variant) ---
	_ms_adv_overlay = ColorRect.new()
	_ms_adv_overlay.z_index = 268
	_ms_adv_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ms_adv_overlay.color = Color(0.02, 0.03, 0.06, 0.90)
	_ms_adv_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_ms_adv_overlay.visible = false
	add_child(_ms_adv_overlay)

	var adv_mc := MarginContainer.new()
	adv_mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	adv_mc.add_theme_constant_override("margin_left", 44)
	adv_mc.add_theme_constant_override("margin_right", 44)
	adv_mc.add_theme_constant_override("margin_top", 20)
	adv_mc.add_theme_constant_override("margin_bottom", 20)
	_ms_adv_overlay.add_child(adv_mc)

	var adv_card := PanelContainer.new()
	adv_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adv_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	adv_card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 24, 16))
	adv_mc.add_child(adv_card)

	var adv_outer := VBoxContainer.new()
	adv_outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adv_outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	adv_outer.add_theme_constant_override("separation", 10)
	adv_card.add_child(adv_outer)

	_ms_adv_title_lbl = Label.new()
	_ms_adv_title_lbl.text = "ADVANCED SETTINGS"
	_ms_adv_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ms_adv_title_lbl.add_theme_font_size_override("font_size", 24)
	_ms_adv_title_lbl.modulate = Color(0.42, 0.88, 1.0)
	adv_outer.add_child(_ms_adv_title_lbl)

	var adv_scroll := ScrollContainer.new()
	adv_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	adv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	adv_outer.add_child(adv_scroll)

	var adv_pad := MarginContainer.new()
	adv_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adv_pad.add_theme_constant_override("margin_left", 4)
	adv_pad.add_theme_constant_override("margin_right", 14)
	adv_pad.add_theme_constant_override("margin_top", 4)
	adv_pad.add_theme_constant_override("margin_bottom", 4)
	adv_scroll.add_child(adv_pad)

	var av := VBoxContainer.new()
	av.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	av.add_theme_constant_override("separation", 10)
	adv_pad.add_child(av)

	var add_adv_section := func(title: String, col: Color) -> void:
		var sh := HBoxContainer.new()
		sh.add_theme_constant_override("separation", 10)
		av.add_child(sh)
		var sl := Label.new()
		sl.text = title
		sl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		sl.add_theme_font_size_override("font_size", 14)
		sl.add_theme_color_override("font_color", col)
		sl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		sl.add_theme_constant_override("outline_size", 2)
		sh.add_child(sl)
		var line := ColorRect.new()
		line.custom_minimum_size = Vector2(0, 2)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.color = Color(col.r, col.g, col.b, 0.35)
		sh.add_child(line)

	# Jetpack Options (Jet Speed + Unlimited Jetpack on 1 line)
	add_adv_section.call("JETPACK & MOVEMENT", Color(1.0, 0.84, 0.34))
	var jet_opt_row := HBoxContainer.new()
	jet_opt_row.add_theme_constant_override("separation", 18)
	av.add_child(jet_opt_row)

	var j_row := HBoxContainer.new()
	j_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	j_row.add_theme_constant_override("separation", 8)
	jet_opt_row.add_child(j_row)
	var j_lbl := Label.new()
	j_lbl.text = "JET SPEED:"
	j_lbl.custom_minimum_size = Vector2(96, 0)
	j_lbl.add_theme_font_size_override("font_size", 16)
	j_lbl.modulate = Color(0.75, 0.88, 1.0)
	j_row.add_child(j_lbl)
	_ms_jet_slider = HSlider.new()
	_ms_jet_slider.min_value = 0.1
	_ms_jet_slider.max_value = 1.0
	_ms_jet_slider.step = 0.05
	_ms_jet_slider.value = NetworkManager.jet_speed_scale
	_ms_jet_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_jet_slider.custom_minimum_size = Vector2(0, 34)
	UIStyle.style_tactical_slider(_ms_jet_slider)
	_ms_jet_slider.value_changed.connect(func(v: float):
		NetworkManager.jet_speed_scale = clampf(v, 0.1, 1.0)
		SettingsManager.jet_speed_scale = NetworkManager.jet_speed_scale
		SettingsManager.save_settings()
		if is_instance_valid(_ms_jet_val_lbl):
			_ms_jet_val_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	)
	j_row.add_child(_ms_jet_slider)
	_ms_jet_val_lbl = Label.new()
	_ms_jet_val_lbl.custom_minimum_size = Vector2(52, 0)
	_ms_jet_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ms_jet_val_lbl.add_theme_font_size_override("font_size", 16)
	_ms_jet_val_lbl.modulate = Color(1.0, 0.88, 0.35)
	_ms_jet_val_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	j_row.add_child(_ms_jet_val_lbl)

	_ms_gas_chk = CheckBox.new()
	_ms_gas_chk.text = "  Unlimited Jetpack"
	_ms_gas_chk.button_pressed = NetworkManager.unlimited_jetpack
	_ms_gas_chk.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_ms_gas_chk.add_theme_font_size_override("font_size", 16)
	_ms_gas_chk.add_theme_color_override("font_color", Color(0.94, 0.98, 1.0))
	_ms_gas_chk.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	_ms_gas_chk.add_theme_constant_override("outline_size", 2)
	_ms_gas_chk.toggled.connect(func(on: bool):
		NetworkManager.unlimited_jetpack = on
		SettingsManager.unlimited_jetpack = on
		SettingsManager.save_settings()
	)
	jet_opt_row.add_child(_ms_gas_chk)

	# --- MATCH SETTINGS (inside Advanced Settings) ---
	add_adv_section.call("MATCH SETTINGS", Color(0.42, 0.88, 1.0))
	_ms_mode_row = HBoxContainer.new()
	_ms_mode_row.add_theme_constant_override("separation", 10)
	av.add_child(_ms_mode_row)
	var mt_lbl := Label.new()
	mt_lbl.text = "MATCH TYPE:"
	mt_lbl.custom_minimum_size = Vector2(160, 0)
	mt_lbl.add_theme_font_size_override("font_size", 16)
	mt_lbl.modulate = Color(0.75, 0.88, 1.0)
	_ms_mode_row.add_child(mt_lbl)
	_ms_ffa_btn = Button.new()
	_ms_ffa_btn.text = "FREE-FOR-ALL"
	_ms_ffa_btn.custom_minimum_size = Vector2(0, 42)
	_ms_ffa_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_ffa_btn.add_theme_font_size_override("font_size", 16)
	_ms_ffa_btn.pressed.connect(func():
		_ms_team_mode = false
		_ms_gun_master = false
		_refresh_ms_team_ui()
	)
	_ms_mode_row.add_child(_ms_ffa_btn)
	_ms_team_btn = Button.new()
	_ms_team_btn.text = "TEAM BATTLE"
	_ms_team_btn.custom_minimum_size = Vector2(0, 42)
	_ms_team_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_team_btn.add_theme_font_size_override("font_size", 16)
	_ms_team_btn.pressed.connect(func():
		_ms_team_mode = true
		_ms_gun_master = false
		if NetworkManager.bot_count >= 2 and NetworkManager.single_ally_bots <= 0:
			NetworkManager.single_ally_bots = clampi(NetworkManager.bot_count / 2, 1, maxi(1, NetworkManager.bot_count - 1))
		_refresh_ms_team_ui()
	)
	_ms_mode_row.add_child(_ms_team_btn)
	_ms_gm_btn = Button.new()
	_ms_gm_btn.text = "WEAPON MASTER"
	_ms_gm_btn.custom_minimum_size = Vector2(0, 42)
	_ms_gm_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_gm_btn.add_theme_font_size_override("font_size", 16)
	_ms_gm_btn.pressed.connect(func():
		_ms_team_mode = false
		_ms_gun_master = true
		_refresh_ms_team_ui()
	)
	_ms_mode_row.add_child(_ms_gm_btn)
	_diff_buttons.clear()
	NetworkManager.bot_difficulty = 1

	# Teams Count & Your Team Bots (1 horizontal line when Team Battle is active)
	var teams_ally_row := HBoxContainer.new()
	teams_ally_row.add_theme_constant_override("separation", 24)
	av.add_child(teams_ally_row)

	_ms_teams_row = HBoxContainer.new()
	_ms_teams_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_teams_row.add_theme_constant_override("separation", 10)
	_ms_teams_row.visible = false
	teams_ally_row.add_child(_ms_teams_row)
	var mtm_lbl := Label.new()
	mtm_lbl.text = "TEAMS:"
	mtm_lbl.custom_minimum_size = Vector2(90, 0)
	mtm_lbl.add_theme_font_size_override("font_size", 16)
	mtm_lbl.modulate = Color(0.75, 0.88, 1.0)
	_ms_teams_row.add_child(mtm_lbl)
	_ms_teams_minus_btn = _make_arcade_button("-", Color(0.95, 0.42, 0.36), 42.0, 18)
	_ms_teams_minus_btn.custom_minimum_size = Vector2(68, 42)
	_ms_teams_minus_btn.pressed.connect(func():
		NetworkManager.team_count = maxi(2, NetworkManager.team_count - 1)
		_refresh_ms_team_ui()
	)
	_ms_teams_row.add_child(_ms_teams_minus_btn)
	_ms_teams_val_lbl = Label.new()
	_ms_teams_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ms_teams_val_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_teams_val_lbl.add_theme_font_size_override("font_size", 18)
	_ms_teams_val_lbl.modulate = Color(0.45, 0.90, 1.0)
	_ms_teams_row.add_child(_ms_teams_val_lbl)
	_ms_teams_plus_btn = _make_arcade_button("+", Color(0.32, 0.92, 0.48), 42.0, 18)
	_ms_teams_plus_btn.custom_minimum_size = Vector2(68, 42)
	_ms_teams_plus_btn.pressed.connect(func():
		var max_t: int = mini(5, maxi(2, 1 + NetworkManager.bot_count - NetworkManager.single_ally_bots))
		NetworkManager.team_count = mini(max_t, NetworkManager.team_count + 1)
		_refresh_ms_team_ui()
	)
	_ms_teams_row.add_child(_ms_teams_plus_btn)

	_ms_ally_row = HBoxContainer.new()
	_ms_ally_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_ally_row.add_theme_constant_override("separation", 10)
	_ms_ally_row.visible = false
	teams_ally_row.add_child(_ms_ally_row)
	var al_lbl := Label.new()
	al_lbl.text = "YOUR TEAM:"
	al_lbl.custom_minimum_size = Vector2(115, 0)
	al_lbl.add_theme_font_size_override("font_size", 16)
	al_lbl.modulate = Color(0.45, 0.86, 1.0)
	_ms_ally_row.add_child(al_lbl)
	_ms_ally_minus_btn = _make_arcade_button("-", Color(0.95, 0.42, 0.36), 44.0, 18)
	_ms_ally_minus_btn.custom_minimum_size = Vector2(68, 44)
	_ms_ally_minus_btn.pressed.connect(func():
		NetworkManager.single_ally_bots = maxi(0, NetworkManager.single_ally_bots - 1)
		_refresh_ms_team_ui()
	)
	_ms_ally_row.add_child(_ms_ally_minus_btn)
	_ms_ally_val_lbl = Label.new()
	_ms_ally_val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ms_ally_val_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_ally_val_lbl.add_theme_font_size_override("font_size", 16)
	_ms_ally_val_lbl.modulate = Color(0.45, 0.90, 1.0)
	_ms_ally_row.add_child(_ms_ally_val_lbl)
	_ms_ally_plus_btn = _make_arcade_button("+", Color(0.28, 0.72, 1.0), 44.0, 18)
	_ms_ally_plus_btn.custom_minimum_size = Vector2(68, 44)
	_ms_ally_plus_btn.pressed.connect(func():
		var max_allies: int = maxi(0, NetworkManager.bot_count - 1)
		NetworkManager.single_ally_bots = mini(max_allies, NetworkManager.single_ally_bots + 1)
		_refresh_ms_team_ui()
	)
	_ms_ally_row.add_child(_ms_ally_plus_btn)

	# Weapon Mode: Loadout / Random Guns / Money System
	_ms_wep_mode_row = HBoxContainer.new()
	_ms_wep_mode_row.add_theme_constant_override("separation", 10)
	av.add_child(_ms_wep_mode_row)
	var wm_lbl := Label.new()
	wm_lbl.text = "WEAPON MODE:"
	wm_lbl.custom_minimum_size = Vector2(160, 0)
	wm_lbl.add_theme_font_size_override("font_size", 16)
	wm_lbl.modulate = Color(0.75, 0.88, 1.0)
	_ms_wep_mode_row.add_child(wm_lbl)

	_ms_loadout_btn = Button.new()
	_ms_loadout_btn.text = "LOADOUT"
	_ms_loadout_btn.custom_minimum_size = Vector2(0, 42)
	_ms_loadout_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_loadout_btn.add_theme_font_size_override("font_size", 16)
	_ms_loadout_btn.pressed.connect(func():
		NetworkManager.random_guns_mode = false
		SettingsManager.random_guns_mode = false
		NetworkManager.economy_mode = false
		SettingsManager.economy_mode = false
		SettingsManager.save_settings()
		_refresh_ms_team_ui()
	)
	_ms_wep_mode_row.add_child(_ms_loadout_btn)

	_ms_random_guns_btn = Button.new()
	_ms_random_guns_btn.text = "RANDOM GUNS"
	_ms_random_guns_btn.custom_minimum_size = Vector2(0, 42)
	_ms_random_guns_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_random_guns_btn.add_theme_font_size_override("font_size", 16)
	_ms_random_guns_btn.pressed.connect(func():
		NetworkManager.random_guns_mode = true
		SettingsManager.random_guns_mode = true
		NetworkManager.economy_mode = false
		SettingsManager.economy_mode = false
		SettingsManager.save_settings()
		_refresh_ms_team_ui()
	)
	_ms_wep_mode_row.add_child(_ms_random_guns_btn)

	_ms_economy_btn = Button.new()
	_ms_economy_btn.text = "MONEY SYSTEM"
	_ms_economy_btn.custom_minimum_size = Vector2(0, 42)
	_ms_economy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_economy_btn.add_theme_font_size_override("font_size", 16)
	_ms_economy_btn.pressed.connect(func():
		NetworkManager.economy_mode = true
		SettingsManager.economy_mode = true
		NetworkManager.random_guns_mode = false
		SettingsManager.random_guns_mode = false
		SettingsManager.save_settings()
		_refresh_ms_team_ui()
	)
	_ms_wep_mode_row.add_child(_ms_economy_btn)

	# Restricted Guns Dropdown (Gun Game only)
	_ms_guns_row = HBoxContainer.new()
	_ms_guns_row.add_theme_constant_override("separation", 10)
	av.add_child(_ms_guns_row)
	var rg_lbl := Label.new()
	rg_lbl.text = "RESTRICT GUNS:"
	rg_lbl.custom_minimum_size = Vector2(160, 0)
	rg_lbl.add_theme_font_size_override("font_size", 16)
	rg_lbl.modulate = Color(0.75, 0.88, 1.0)
	_ms_guns_row.add_child(rg_lbl)
	_ms_guns_menu = Button.new()
	_ms_guns_menu.text = "Restricted Guns: None"
	_ms_guns_menu.custom_minimum_size = Vector2(0, 44)
	_ms_guns_menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ms_guns_menu.clip_text = true
	_ms_guns_menu.add_theme_font_size_override("font_size", 16)
	UIStyle.style_layer_button(_ms_guns_menu, "dark", "", 14, 8)
	_ms_guns_menu.pressed.connect(_open_restrict_guns_grid)
	_ms_guns_row.add_child(_ms_guns_menu)

	# Chase Mode Variant Selector
	_ms_chase_mode_row = HBoxContainer.new()
	_ms_chase_mode_row.add_theme_constant_override("separation", 10)
	_ms_chase_mode_row.visible = false
	av.add_child(_ms_chase_mode_row)
	var ms_chase_pair: Array[Button] = _populate_chase_variant_row(_ms_chase_mode_row)
	_ms_chase_elim_btn = ms_chase_pair[0]
	_ms_chase_tag_btn = ms_chase_pair[1]

	var adv_done_btn := _make_arcade_button("DONE", Color(0.30, 0.92, 0.48), 52.0, 19, Color(0.09, 0.28, 0.16, 0.98))
	adv_done_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	adv_done_btn.pressed.connect(func():
		_ms_adv_overlay.visible = false
	)
	adv_outer.add_child(adv_done_btn)

	# Bottom Actions (pinned so BACK & START BATTLE are always visible)
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 12)
	outer_v.add_child(act_row)
	var back_btn := _make_arcade_button("BACK", Color(0.95, 0.38, 0.36), 54.0, 19, Color(0.26, 0.10, 0.10, 0.96))
	back_btn.custom_minimum_size = Vector2(160, 54)
	back_btn.pressed.connect(func():
		_match_settings_overlay.visible = false
	)
	act_row.add_child(back_btn)
	var start_btn := _make_arcade_button("START BATTLE", Color(0.30, 0.92, 0.48), 54.0, 20, Color(0.09, 0.28, 0.16, 0.98))
	start_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_btn.pressed.connect(func():
		_match_settings_overlay.visible = false
		if is_instance_valid(_agent_select_overlay) and _agent_select_overlay.visible:
			_close_agent_select()
		if _ms_for_chase:
			NetworkManager.match_mode = 4
			NetworkManager.gun_master_mode = false
			NetworkManager.bot_team_assignments.clear()
		elif _ms_for_agent:
			NetworkManager.match_mode = 3 if _ms_team_mode else 2
			NetworkManager.gun_master_mode = false
		elif _ms_gun_master:
			NetworkManager.match_mode = 5
			NetworkManager.gun_master_mode = true
			NetworkManager.random_guns_mode = false
			NetworkManager.economy_mode = false
		else:
			NetworkManager.match_mode = 1 if _ms_team_mode else 0
			NetworkManager.gun_master_mode = false
		if NetworkManager.is_team_mode() and not _ms_for_chase:
			var max_t: int = mini(5, maxi(2, 1 + NetworkManager.bot_count))
			NetworkManager.team_count = clampi(NetworkManager.team_count, 2, max_t)
			NetworkManager.local_team = 0
			if NetworkManager.players.has(1):
				NetworkManager.players[1]["team"] = 0
				NetworkManager.players[1]["color_index"] = 0
			var ally_n: int = clampi(NetworkManager.single_ally_bots, 0, maxi(0, NetworkManager.bot_count - 1))
			NetworkManager.single_ally_bots = ally_n
			NetworkManager.bot_team_assignments.clear()
			var enemy_teams: int = maxi(1, NetworkManager.team_count - 1)
			for bi in range(NetworkManager.bot_count):
				if bi < ally_n:
					NetworkManager.bot_team_assignments.append(0)
				else:
					NetworkManager.bot_team_assignments.append(1 + ((bi - ally_n) % enemy_teams))
		else:
			NetworkManager.bot_team_assignments.clear()
		_transition_to(NetworkManager.go_to_arena)
	)
	act_row.add_child(start_btn)


func _refresh_restricted_guns_label() -> void:
	var cnt: int = NetworkManager.restricted_weapons.size()
	var txt: String = "Restricted Guns: None"
	if NetworkManager.are_all_guns_blocked():
		txt = "Restricted Guns: All Blocked (Knife & Throwables Only)"
	elif cnt > 0:
		txt = "Restricted Guns: %d blocked" % cnt
	if is_instance_valid(_ms_guns_menu):
		_ms_guns_menu.text = txt
	if is_instance_valid(_lh_guns_menu):
		_lh_guns_menu.text = txt


const RESTRICT_GRID_WEAPON_IDS: Array = [0, 1, 2, 23, 24, 3, 4, 5, 6, 7, 8, 9, 20, 10, 18]


func _build_restrict_guns_overlay() -> void:
	_rg_overlay = ColorRect.new()
	_rg_overlay.z_index = 275
	_rg_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	(_rg_overlay as ColorRect).color = Color(0.02, 0.03, 0.06, 0.90)
	_rg_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_rg_overlay.visible = false
	add_child(_rg_overlay)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	_rg_overlay.add_child(margin)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 22, 16))
	margin.add_child(card)

	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 10)
	card.add_child(mv)

	# Header: title + blocked count + allow all
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	mv.add_child(head)
	var title := Label.new()
	title.text = "RESTRICT GUNS"
	title.add_theme_font_size_override("font_size", 24)
	title.modulate = Color(0.35, 0.94, 0.56)
	head.add_child(title)
	_rg_count_lbl = Label.new()
	_rg_count_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rg_count_lbl.add_theme_font_size_override("font_size", 16)
	_rg_count_lbl.modulate = Color(1.0, 0.88, 0.35)
	_rg_count_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(_rg_count_lbl)
	_rg_toggle_all_btn = Button.new()
	_rg_toggle_all_btn.text = "BLOCK ALL"
	_rg_toggle_all_btn.custom_minimum_size = Vector2(165, 42)
	_rg_toggle_all_btn.focus_mode = Control.FOCUS_NONE
	_rg_toggle_all_btn.add_theme_font_size_override("font_size", 15)
	_rg_toggle_all_btn.pressed.connect(func():
		var all_blk: bool = true
		for wid_v in RESTRICT_GRID_WEAPON_IDS:
			if not _rg_pending.has(int(wid_v)):
				all_blk = false
				break
		if all_blk:
			_rg_pending.clear()
		else:
			_rg_pending.clear()
			for wid_v in RESTRICT_GRID_WEAPON_IDS:
				_rg_pending.append(int(wid_v))
		_play_ui_pickup_sfx(1.0, -6.0)
		_refresh_restrict_grid_tiles()
	)
	head.add_child(_rg_toggle_all_btn)

	var hint := Label.new()
	hint.text = "Tap a gun to block / allow it in Gun Game."
	hint.add_theme_font_size_override("font_size", 14)
	hint.modulate = Color(0.70, 0.80, 0.92)
	mv.add_child(hint)

	# Scrollable grid of gun tiles grouped by category
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	mv.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)

	_rg_tiles.clear()
	_rg_cat_btns.clear()
	for grp in WeaponData.get_weapon_category_groups(RESTRICT_GRID_WEAPON_IDS):
		var cat_ids: Array = []
		for wid_v in (grp["ids"] as Array):
			cat_ids.append(int(wid_v))
		var cat_name: String = str(grp["label"]).to_upper()
		var cat_row := HBoxContainer.new()
		cat_row.add_theme_constant_override("separation", 10)
		list.add_child(cat_row)
		var cat_lbl := Label.new()
		cat_lbl.text = cat_name
		cat_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cat_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cat_lbl.add_theme_font_size_override("font_size", 16)
		cat_lbl.modulate = Color(0.55, 0.85, 1.0)
		cat_row.add_child(cat_lbl)
		var cat_btn := Button.new()
		cat_btn.custom_minimum_size = Vector2(230, 38)
		cat_btn.focus_mode = Control.FOCUS_NONE
		cat_btn.add_theme_font_size_override("font_size", 14)
		cat_btn.pressed.connect(func():
			var all_blocked: bool = true
			for cid in cat_ids:
				if not _rg_pending.has(cid):
					all_blocked = false
					break
			for cid in cat_ids:
				if all_blocked:
					_rg_pending.erase(cid)
				elif not _rg_pending.has(cid):
					_rg_pending.append(cid)
			_play_ui_pickup_sfx(1.0, -6.0)
			_refresh_restrict_grid_tiles()
		)
		cat_row.add_child(cat_btn)
		_rg_cat_btns.append({"btn": cat_btn, "ids": cat_ids, "name": cat_name})
		var grid := GridContainer.new()
		grid.columns = 5
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_theme_constant_override("h_separation", 10)
		grid.add_theme_constant_override("v_separation", 10)
		list.add_child(grid)
		for wid_v in (grp["ids"] as Array):
			_make_restrict_gun_tile(int(wid_v), grid)

	# Bottom actions: BACK (discard) / DONE (apply)
	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 12)
	mv.add_child(act)
	var back_btn := _make_arcade_button("BACK", Color(0.95, 0.38, 0.36), 52.0, 19, Color(0.26, 0.10, 0.10, 0.96))
	back_btn.custom_minimum_size = Vector2(170, 52)
	back_btn.pressed.connect(_close_restrict_guns_grid.bind(false))
	act.add_child(back_btn)
	var done_btn := _make_arcade_button("DONE", Color(0.30, 0.92, 0.48), 52.0, 20, Color(0.09, 0.28, 0.16, 0.98))
	done_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	done_btn.pressed.connect(_close_restrict_guns_grid.bind(true))
	act.add_child(done_btn)


func _make_restrict_gun_tile(wid: int, grid: GridContainer) -> void:
	var wd: WeaponData = WeaponData.get_weapon(wid)
	var tile := Button.new()
	tile.custom_minimum_size = Vector2(0, 104)
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.focus_mode = Control.FOCUS_NONE
	tile.clip_contents = true
	grid.add_child(tile)

	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 8.0
	vb.offset_right = -8.0
	vb.offset_top = 6.0
	vb.offset_bottom = -6.0
	vb.add_theme_constant_override("separation", 2)
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(vb)

	var icon := TextureRect.new()
	icon.texture = WeaponData.get_weapon_atlas_texture(wid, ProfileManager.get_equipped_gun_skin_row(wid))
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(icon)

	var name_lbl := Label.new()
	name_lbl.text = wd.display_name
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.clip_text = true
	name_lbl.add_theme_font_size_override("font_size", 14)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(name_lbl)

	var stamp := Label.new()
	stamp.text = "BLOCKED"
	stamp.set_anchors_preset(Control.PRESET_CENTER)
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamp.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	stamp.grow_horizontal = Control.GROW_DIRECTION_BOTH
	stamp.grow_vertical = Control.GROW_DIRECTION_BOTH
	stamp.add_theme_font_size_override("font_size", 18)
	stamp.add_theme_color_override("font_color", Color(1.0, 0.32, 0.30))
	stamp.add_theme_color_override("font_outline_color", Color(0.06, 0.01, 0.01, 0.95))
	stamp.add_theme_constant_override("outline_size", 5)
	stamp.rotation = -0.18
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.add_child(stamp)
	stamp.resized.connect(func(): stamp.pivot_offset = stamp.size * 0.5)

	tile.pressed.connect(func():
		if _rg_pending.has(wid):
			_rg_pending.erase(wid)
		else:
			_rg_pending.append(wid)
		_play_ui_pickup_sfx(1.1, -8.0)
		_refresh_restrict_grid_tiles()
		tile.pivot_offset = tile.size * 0.5
		tile.scale = Vector2(0.93, 0.93)
		create_tween().tween_property(tile, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)
	_rg_tiles[wid] = {"btn": tile, "icon": icon, "name": name_lbl, "stamp": stamp}


func _refresh_restrict_grid_tiles() -> void:
	for wid_v in _rg_tiles.keys():
		var wid: int = int(wid_v)
		var t: Dictionary = _rg_tiles[wid_v] as Dictionary
		var blocked: bool = _rg_pending.has(wid)
		var tile: Button = t["btn"] as Button
		if not is_instance_valid(tile):
			continue
		var sb: StyleBox = UIStyle.make_card_stylebox("red" if blocked else "blue", Color.WHITE, 8, 6)
		for st in ["normal", "hover", "pressed", "focus"]:
			tile.add_theme_stylebox_override(st, sb)
		(t["icon"] as TextureRect).modulate = Color(0.45, 0.40, 0.40, 0.75) if blocked else Color.WHITE
		(t["name"] as Label).modulate = Color(1.0, 0.55, 0.52) if blocked else Color(0.94, 0.98, 1.0)
		(t["stamp"] as Label).visible = blocked
	for cb_v in _rg_cat_btns:
		var cb: Dictionary = cb_v as Dictionary
		var cbtn: Button = cb["btn"] as Button
		if not is_instance_valid(cbtn):
			continue
		var all_blk: bool = true
		for cid in (cb["ids"] as Array):
			if not _rg_pending.has(int(cid)):
				all_blk = false
				break
		cbtn.text = ("ALLOW ALL %s" % str(cb["name"])) if all_blk else ("BLOCK ALL %s" % str(cb["name"]))
		UIStyle.style_layer_button(cbtn, "green" if all_blk else "red", "", 12, 6)
	var all_guns_blk: bool = true
	for wid_v in RESTRICT_GRID_WEAPON_IDS:
		if not _rg_pending.has(int(wid_v)):
			all_guns_blk = false
			break
	if is_instance_valid(_rg_toggle_all_btn):
		_rg_toggle_all_btn.text = "ALLOW ALL" if all_guns_blk else "BLOCK ALL"
		UIStyle.style_layer_button(_rg_toggle_all_btn, "green" if all_guns_blk else "red", "", 12, 8)
	if is_instance_valid(_rg_count_lbl):
		var cnt: int = _rg_pending.size()
		if cnt == 0:
			_rg_count_lbl.text = "All guns allowed"
		elif all_guns_blk:
			_rg_count_lbl.text = "All guns blocked (Knife & Throwables only)"
		else:
			_rg_count_lbl.text = "%d blocked" % cnt


func _open_restrict_guns_grid() -> void:
	if not is_instance_valid(_rg_overlay):
		_build_restrict_guns_overlay()
	_rg_pending = NetworkManager.restricted_weapons.duplicate()
	_refresh_restrict_grid_tiles()
	move_child(_rg_overlay, get_child_count() - 1)
	UIStyle.animate_overlay_pop_in(_rg_overlay, _get_overlay_card(_rg_overlay))


func _close_restrict_guns_grid(apply: bool) -> void:
	if apply:
		NetworkManager.restricted_weapons = _rg_pending.duplicate()
		_refresh_restricted_guns_label()
	if is_instance_valid(_rg_overlay):
		_rg_overlay.visible = false


func _refresh_ms_team_ui() -> void:
	var allow_teams: bool = not _ms_for_chase
	var allow_gm: bool = (not _ms_for_chase) and (not _ms_for_agent)
	if not allow_gm:
		_ms_gun_master = false
	if is_instance_valid(_ms_mode_row):
		_ms_mode_row.visible = allow_teams
	if is_instance_valid(_ms_ffa_btn):
		var ffa_on: bool = (not _ms_team_mode) and (not _ms_gun_master)
		UIStyle.style_layer_button(_ms_ffa_btn, "gold" if ffa_on else "dark", "", 12, 8)
		_ms_ffa_btn.modulate = Color(1.0, 0.96, 0.85) if ffa_on else Color(0.75, 0.82, 0.90)
	if is_instance_valid(_ms_team_btn):
		UIStyle.style_layer_button(_ms_team_btn, "blue" if _ms_team_mode else "dark", "", 12, 8)
		_ms_team_btn.modulate = Color(0.88, 0.98, 1.0) if _ms_team_mode else Color(0.75, 0.82, 0.90)
	if is_instance_valid(_ms_gm_btn):
		_ms_gm_btn.visible = allow_gm
		UIStyle.style_layer_button(_ms_gm_btn, "red" if _ms_gun_master else "dark", "", 12, 8)
		_ms_gm_btn.modulate = Color(1.0, 0.92, 0.82) if _ms_gun_master else Color(0.75, 0.82, 0.90)
	if is_instance_valid(_ms_guns_row):
		_ms_guns_row.visible = allow_gm and (not _ms_gun_master)
	if is_instance_valid(_ms_wep_mode_row):
		_ms_wep_mode_row.visible = allow_gm and (not _ms_gun_master)
	if is_instance_valid(_ms_loadout_btn):
		var lo_on: bool = (not NetworkManager.random_guns_mode) and (not NetworkManager.economy_mode)
		UIStyle.style_layer_button(_ms_loadout_btn, "blue" if lo_on else "dark", "", 12, 8)
		_ms_loadout_btn.modulate = Color(0.88, 0.98, 1.0) if lo_on else Color(0.75, 0.82, 0.90)
	if is_instance_valid(_ms_random_guns_btn):
		var rg_on: bool = NetworkManager.random_guns_mode
		UIStyle.style_layer_button(_ms_random_guns_btn, "gold" if rg_on else "dark", "", 12, 8)
		_ms_random_guns_btn.modulate = Color(1.0, 0.96, 0.85) if rg_on else Color(0.75, 0.82, 0.90)
	if is_instance_valid(_ms_economy_btn):
		var ec_on: bool = NetworkManager.economy_mode
		UIStyle.style_layer_button(_ms_economy_btn, "green" if ec_on else "dark", "", 12, 8)
		_ms_economy_btn.modulate = Color(0.88, 1.0, 0.92) if ec_on else Color(0.75, 0.82, 0.90)
	var max_allies: int = maxi(0, NetworkManager.bot_count - 1)
	NetworkManager.single_ally_bots = clampi(NetworkManager.single_ally_bots, 0, max_allies)
	var max_t: int = mini(5, maxi(2, 1 + NetworkManager.bot_count - NetworkManager.single_ally_bots))
	NetworkManager.team_count = clampi(NetworkManager.team_count, 2, max_t)
	if is_instance_valid(_ms_teams_row):
		_ms_teams_row.visible = allow_teams and _ms_team_mode
	if is_instance_valid(_ms_teams_val_lbl):
		_ms_teams_val_lbl.text = "%d Teams" % NetworkManager.team_count
	if is_instance_valid(_ms_teams_minus_btn):
		_ms_teams_minus_btn.disabled = (NetworkManager.team_count <= 2)
	if is_instance_valid(_ms_teams_plus_btn):
		_ms_teams_plus_btn.disabled = (NetworkManager.team_count >= max_t)
	if is_instance_valid(_ms_ally_row):
		_ms_ally_row.visible = allow_teams and _ms_team_mode
	if is_instance_valid(_ms_ally_val_lbl):
		_ms_ally_val_lbl.text = "Solo (You)" if NetworkManager.single_ally_bots <= 0 else ("You + %d" % NetworkManager.single_ally_bots)
	if is_instance_valid(_ms_ally_minus_btn):
		_ms_ally_minus_btn.disabled = (NetworkManager.single_ally_bots <= 0)
	if is_instance_valid(_ms_ally_plus_btn):
		_ms_ally_plus_btn.disabled = (NetworkManager.single_ally_bots >= max_allies)


func _open_match_settings(for_agent_clash: bool, for_chase: bool = false) -> void:
	_ms_for_agent = for_agent_clash
	_ms_for_chase = for_chase
	_ms_gun_master = (not for_chase) and (not for_agent_clash) and NetworkManager.is_gun_master_mode()
	_ms_team_mode = (not for_chase) and (not _ms_gun_master) and NetworkManager.is_team_mode()
	if is_instance_valid(_ms_adv_overlay):
		_ms_adv_overlay.visible = false
	if is_instance_valid(_ms_title_lbl):
		_ms_title_lbl.text = "CHASE GAME — MATCH SETTINGS" if for_chase else ("AGENT CLASH — MATCH SETTINGS" if for_agent_clash else "GUN GAME — MATCH SETTINGS")
		_ms_title_lbl.modulate = Color(1.0, 0.48, 0.24) if for_chase else (Color(0.78, 0.48, 1.0) if for_agent_clash else Color(0.35, 0.94, 0.56))
	if is_instance_valid(_ms_adv_title_lbl):
		_ms_adv_title_lbl.text = "CHASE GAME — ADVANCED SETTINGS" if for_chase else ("AGENT CLASH — ADVANCED SETTINGS" if for_agent_clash else "GUN GAME — ADVANCED SETTINGS")
		_ms_adv_title_lbl.modulate = Color(1.0, 0.48, 0.24) if for_chase else (Color(0.78, 0.48, 1.0) if for_agent_clash else Color(0.42, 0.88, 1.0))
	if is_instance_valid(_ms_guns_row):
		_ms_guns_row.visible = (not for_agent_clash) and (not for_chase) and (not _ms_gun_master)
	if is_instance_valid(_ms_wep_mode_row):
		_ms_wep_mode_row.visible = (not for_agent_clash) and (not for_chase) and (not _ms_gun_master)
	if is_instance_valid(_ms_chase_mode_row):
		_ms_chase_mode_row.visible = for_chase
		_refresh_chase_variant_buttons()
	NetworkManager.bot_count = clampi(NetworkManager.bot_count, 1, NetworkManager.MAX_BOTS)
	if is_instance_valid(_ms_bot_val_lbl):
		_ms_bot_val_lbl.text = str(NetworkManager.bot_count)
	_refresh_bot_stepper_buttons()
	_refresh_ms_team_ui()
	if is_instance_valid(_ms_grav_slider):
		_ms_grav_slider.value = NetworkManager.gravity_scale
	if is_instance_valid(_ms_grav_val_lbl):
		_ms_grav_val_lbl.text = "%.2fx" % NetworkManager.gravity_scale
	if is_instance_valid(_ms_jet_slider):
		_ms_jet_slider.value = NetworkManager.jet_speed_scale
	if is_instance_valid(_ms_jet_val_lbl):
		_ms_jet_val_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	NetworkManager.match_duration_minutes = NetworkManager.snap_match_minutes(NetworkManager.match_duration_minutes, 1 if for_chase else 0)
	_sync_match_timer_sliders()
	if is_instance_valid(_ms_gas_chk):
		_ms_gas_chk.visible = true
		_ms_gas_chk.button_pressed = NetworkManager.unlimited_jetpack
	if is_instance_valid(_ms_map_btn):
		_ms_map_btn.text = "MAP: %s" % NetworkManager.MAP_NAMES[clampi(NetworkManager.selected_map_id, 0, NetworkManager.MAP_NAMES.size() - 1)]
	_refresh_diff_buttons()
	_refresh_restricted_guns_label()
	UIStyle.animate_overlay_pop_in(_match_settings_overlay, _get_overlay_card(_match_settings_overlay))


func _build_gun_mode_overlays() -> void:
	# 1. Gun Game Choice (OFFLINE / MULTIPLAYER)
	_gun_mode_overlay = ColorRect.new()
	_gun_mode_overlay.z_index = 250
	_gun_mode_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gun_mode_overlay.color = Color(0.02, 0.03, 0.06, 0.88)
	_gun_mode_overlay.visible = false
	add_child(_gun_mode_overlay)

	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 24)
	mc.add_theme_constant_override("margin_right", 24)
	mc.add_theme_constant_override("margin_top", 20)
	mc.add_theme_constant_override("margin_bottom", 20)
	_gun_mode_overlay.add_child(mc)

	var parent_card := PanelContainer.new()
	parent_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent_card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 20, 16))
	mc.add_child(parent_card)

	var outer_row := HBoxContainer.new()
	outer_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_row.add_theme_constant_override("separation", 18)
	parent_card.add_child(outer_row)

	var lv := VBoxContainer.new()
	lv.custom_minimum_size = Vector2(300, 0)
	lv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 14)
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	outer_row.add_child(lv)

	_gun_mode_title_lbl = Label.new()
	_gun_mode_title_lbl.text = "GUN GAME"
	_gun_mode_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gun_mode_title_lbl.add_theme_font_size_override("font_size", 26)
	_gun_mode_title_lbl.modulate = Color(1.0, 0.82, 0.28)
	lv.add_child(_gun_mode_title_lbl)

	var off_big := _make_icon_card_button("OFFLINE", "res://assets/ui/icons/icon_gun_game.png", Color(0.98, 0.78, 0.22), 130.0, 20, Color(0.24, 0.18, 0.06, 0.98), 72)
	_gun_mode_off_btn = off_big
	off_big.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	off_big.size_flags_vertical = Control.SIZE_EXPAND_FILL
	off_big.pressed.connect(func():
		_close_gun_mode_overlay()
		if _mp_choice_is_agent:
			_open_agent_select(false)
		elif _mp_choice_is_chase:
			NetworkManager.disconnect_network()
			NetworkManager.active_server_region = ""
			NetworkManager.pending_mock_bot_names.clear()
			NetworkManager.test_mode_enabled = false
			NetworkManager.practice_shooting_range = false
			NetworkManager.match_mode = 4
			_open_match_settings(false, true)
		else:
			NetworkManager.disconnect_network()
			NetworkManager.active_server_region = ""
			NetworkManager.pending_mock_bot_names.clear()
			NetworkManager.test_mode_enabled = false
			NetworkManager.practice_shooting_range = false
			if NetworkManager.is_agent_clash_mode() or NetworkManager.is_chase_mode():
				NetworkManager.match_mode = 0
			_open_match_settings(false, false)
	)
	lv.add_child(off_big)

	var mp_big := _make_icon_card_button("MULTIPLAYER", "res://assets/ui/icons/icon_local_mode.png", Color(0.30, 0.86, 1.0), 130.0, 20, Color(0.08, 0.20, 0.34, 0.98), 72)
	mp_big.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mp_big.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mp_big.pressed.connect(func():
		_close_gun_mode_overlay()
		_open_gun_multiplayer(_mp_choice_is_agent, _mp_choice_is_chase)
	)
	lv.add_child(mp_big)

	var close_gm := _make_arcade_button("BACK", Color(0.95, 0.38, 0.36), 54.0, 18)
	close_gm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_gm.pressed.connect(_close_gun_mode_overlay)
	lv.add_child(close_gm)

	var v_div := ColorRect.new()
	v_div.custom_minimum_size = Vector2(2, 0)
	v_div.color = Color(0.38, 0.78, 1.0, 0.28)
	outer_row.add_child(v_div)

	# Integrated Live Bot Gameplay Viewport Column (5 bots fighting live, 1x..5x zoom out)
	var demo_v := VBoxContainer.new()
	demo_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	demo_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	demo_v.add_theme_constant_override("separation", 8)
	outer_row.add_child(demo_v)

	var demo_hdr := HBoxContainer.new()
	demo_hdr.add_theme_constant_override("separation", 5)
	demo_v.add_child(demo_hdr)

	_gun_mode_demo_title = Label.new()
	_gun_mode_demo_title.text = "LIVE PREVIEW • 5 BOTS"
	_gun_mode_demo_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gun_mode_demo_title.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_gun_mode_demo_title.add_theme_font_size_override("font_size", 14)
	_gun_mode_demo_title.modulate = Color(0.45, 0.92, 1.0)
	demo_hdr.add_child(_gun_mode_demo_title)

	_gun_mode_zoom_btns.clear()

	var vp_frame := PanelContainer.new()
	vp_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vp_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var vp_sb := StyleBoxFlat.new()
	vp_sb.bg_color = Color(0.03, 0.05, 0.09, 1.0)
	vp_sb.border_width_left = 2
	vp_sb.border_width_right = 2
	vp_sb.border_width_top = 2
	vp_sb.border_width_bottom = 2
	vp_sb.border_color = Color(0.32, 0.78, 1.0, 0.55)
	vp_sb.corner_radius_top_left = 8
	vp_sb.corner_radius_top_right = 8
	vp_sb.corner_radius_bottom_left = 8
	vp_sb.corner_radius_bottom_right = 8
	vp_frame.add_theme_stylebox_override("panel", vp_sb)
	demo_v.add_child(vp_frame)

	var vpc := SubViewportContainer.new()
	vpc.stretch = true
	vpc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vpc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vpc.custom_minimum_size = Vector2(490, 296)
	vp_frame.add_child(vpc)

	_gun_mode_demo_vp = SubViewport.new()
	_gun_mode_demo_vp.world_2d = World2D.new()
	_gun_mode_demo_vp.size = Vector2i(490, 296)
	_gun_mode_demo_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	vpc.add_child(_gun_mode_demo_vp)
	_refresh_gun_mode_zoom_buttons()

	# 2. Mock Online Matchmaking & Hosted Servers Browser
	_gun_mp_overlay = ColorRect.new()
	_gun_mp_overlay.z_index = 255
	_gun_mp_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gun_mp_overlay.color = Color(0.02, 0.03, 0.06, 0.92)
	_gun_mp_overlay.visible = false
	add_child(_gun_mp_overlay)

	var mp_margin := MarginContainer.new()
	mp_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	mp_margin.add_theme_constant_override("margin_left", 34)
	mp_margin.add_theme_constant_override("margin_right", 34)
	mp_margin.add_theme_constant_override("margin_top", 22)
	mp_margin.add_theme_constant_override("margin_bottom", 22)
	_gun_mp_overlay.add_child(mp_margin)

	var mp_card := PanelContainer.new()
	mp_card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 22, 18))
	mp_margin.add_child(mp_card)

	var mp_v := VBoxContainer.new()
	mp_v.add_theme_constant_override("separation", 12)
	mp_card.add_child(mp_v)

	# Server Browser View
	_gun_mp_browse_box = VBoxContainer.new()
	_gun_mp_browse_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	(_gun_mp_browse_box as VBoxContainer).add_theme_constant_override("separation", 10)
	mp_v.add_child(_gun_mp_browse_box)

	var mp_hdr := HBoxContainer.new()
	mp_hdr.add_theme_constant_override("separation", 10)
	_gun_mp_browse_box.add_child(mp_hdr)
	var mp_title := Label.new()
	mp_title.text = "MATCHMAKING — ONLINE SERVERS"
	mp_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mp_title.add_theme_font_size_override("font_size", 22)
	mp_title.modulate = Color(0.38, 0.88, 1.0)
	mp_hdr.add_child(mp_title)

	var ref_btn := _make_arcade_button("REFRESH", Color(0.36, 0.78, 1.0), 42.0, 15)
	ref_btn.custom_minimum_size = Vector2(130, 42)
	ref_btn.pressed.connect(_populate_mock_gun_servers)
	mp_hdr.add_child(ref_btn)

	_gun_mp_sub_lbl = Label.new()
	_gun_mp_sub_lbl.text = "Select a hosted server to join (up to 20 players per lobby)."
	_gun_mp_sub_lbl.add_theme_font_size_override("font_size", 14)
	_gun_mp_sub_lbl.modulate = Color(0.72, 0.82, 0.94)
	_gun_mp_browse_box.add_child(_gun_mp_sub_lbl)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_gun_mp_browse_box.add_child(scroll)

	_gun_mp_list_v = VBoxContainer.new()
	_gun_mp_list_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gun_mp_list_v.add_theme_constant_override("separation", 8)
	scroll.add_child(_gun_mp_list_v)

	var mp_foot := HBoxContainer.new()
	mp_foot.add_theme_constant_override("separation", 12)
	_gun_mp_browse_box.add_child(mp_foot)
	var mp_back := _make_arcade_button("BACK", Color(0.95, 0.38, 0.36), 48.0, 17)
	mp_back.custom_minimum_size = Vector2(160, 48)
	mp_back.pressed.connect(func():
		_gun_mp_cancel_token += 1
		if is_instance_valid(_gun_mp_live_timer):
			_gun_mp_live_timer.stop()
		_gun_mp_overlay.visible = false
	)
	mp_foot.add_child(mp_back)

	_gun_mp_live_timer = Timer.new()
	_gun_mp_live_timer.wait_time = 1.6
	_gun_mp_live_timer.one_shot = false
	_gun_mp_live_timer.timeout.connect(_tick_mock_gun_servers)
	_gun_mp_overlay.add_child(_gun_mp_live_timer)

	# Matchmaking Loading View (shown after tapping a server)
	var load_cc := CenterContainer.new()
	load_cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	load_cc.visible = false
	mp_v.add_child(load_cc)
	_gun_mp_loading_box = load_cc

	var lv_box := VBoxContainer.new()
	lv_box.custom_minimum_size = Vector2(480, 0)
	lv_box.add_theme_constant_override("separation", 14)
	load_cc.add_child(lv_box)

	_gun_mp_status_lbl = Label.new()
	_gun_mp_status_lbl.text = "MATCHMAKING..."
	_gun_mp_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gun_mp_status_lbl.add_theme_font_size_override("font_size", 26)
	_gun_mp_status_lbl.modulate = Color(0.40, 0.94, 1.0)
	lv_box.add_child(_gun_mp_status_lbl)

	_gun_mp_detail_lbl = Label.new()
	_gun_mp_detail_lbl.text = "Connecting to server..."
	_gun_mp_detail_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_gun_mp_detail_lbl.add_theme_font_size_override("font_size", 16)
	_gun_mp_detail_lbl.modulate = Color(0.88, 0.94, 1.0)
	lv_box.add_child(_gun_mp_detail_lbl)

	_gun_mp_prog = ProgressBar.new()
	_gun_mp_prog.min_value = 0.0
	_gun_mp_prog.max_value = 100.0
	_gun_mp_prog.value = 0.0
	_gun_mp_prog.show_percentage = false
	_gun_mp_prog.custom_minimum_size = Vector2(0, 22)
	UIStyle.style_hud_progress_bar(_gun_mp_prog, Color(0.28, 0.86, 1.0))
	lv_box.add_child(_gun_mp_prog)

	var cancel_mm := _make_arcade_button("CANCEL", Color(0.95, 0.38, 0.36), 48.0, 17)
	cancel_mm.pressed.connect(func():
		_gun_mp_cancel_token += 1
		_gun_mp_loading_box.visible = false
		_gun_mp_browse_box.visible = true
		if is_instance_valid(_gun_mp_live_timer):
			_gun_mp_live_timer.start()
	)
	lv_box.add_child(cancel_mm)


func _close_gun_mode_overlay() -> void:
	if is_instance_valid(_gun_mode_demo_arena):
		var p := _gun_mode_demo_arena.get_parent()
		if p != null:
			p.remove_child(_gun_mode_demo_arena)
		_gun_mode_demo_arena.queue_free()
		_gun_mode_demo_arena = null
	if is_instance_valid(_gun_mode_overlay):
		_gun_mode_overlay.visible = false


func _set_gun_mode_demo_zoom(lvl: int) -> void:
	_gun_mode_zoom_level = clampi(lvl, 1, 5)
	if is_instance_valid(_gun_mode_demo_arena) and _gun_mode_demo_arena.has_method("set_zoom_level"):
		_gun_mode_demo_arena.call("set_zoom_level", _gun_mode_zoom_level)
	_refresh_gun_mode_zoom_buttons()


func _refresh_gun_mode_zoom_buttons() -> void:
	for i in range(_gun_mode_zoom_btns.size()):
		var b: Button = _gun_mode_zoom_btns[i]
		if not is_instance_valid(b):
			continue
		var is_sel: bool = (i + 1 == _gun_mode_zoom_level)
		UIStyle.style_layer_button(b, "gold" if is_sel else "blue", "", 11, 5)
		b.modulate = Color.WHITE if is_sel else Color(0.76, 0.84, 0.94)


func _open_gun_mode_overlay(for_agent: bool = false, for_chase: bool = false) -> void:
	_mp_choice_is_agent = for_agent
	_mp_choice_is_chase = for_chase
	if is_instance_valid(_gun_mode_title_lbl):
		_gun_mode_title_lbl.text = "CHASE GAME" if for_chase else ("AGENT CLASH" if for_agent else "GUN GAME")
		_gun_mode_title_lbl.modulate = Color(1.0, 0.48, 0.24) if for_chase else (Color(0.36, 0.94, 0.56) if for_agent else Color(1.0, 0.82, 0.28))
	if is_instance_valid(_gun_mode_demo_title):
		_gun_mode_demo_title.text = "CHASE LIVE • 5 BOTS" if for_chase else ("AGENT CLASH LIVE • 5 BOTS" if for_agent else "GUN GAME LIVE • 5 BOTS")
		_gun_mode_demo_title.modulate = Color(1.0, 0.54, 0.26) if for_chase else (Color(0.36, 0.94, 0.56) if for_agent else Color(0.45, 0.92, 1.0))
	if is_instance_valid(_gun_mode_off_btn):
		var icon_path: String = "res://assets/ui/icons/icon_practice.png" if for_chase else ("res://assets/ui/icons/icon_agent_clash.png" if for_agent else "res://assets/ui/icons/icon_gun_game.png")
		var icon_tex := load(icon_path) as Texture2D
		if icon_tex != null:
			for tr in _gun_mode_off_btn.find_children("", "TextureRect", true, false):
				(tr as TextureRect).texture = icon_tex
	if is_instance_valid(_gun_mode_demo_arena):
		_gun_mode_demo_arena.queue_free()
		_gun_mode_demo_arena = null
	if is_instance_valid(_gun_mode_demo_vp):
		var demo_script = load("res://scripts/ModeDemoArena.gd")
		if demo_script != null:
			_gun_mode_demo_arena = demo_script.new()
			_gun_mode_demo_arena.set("demo_is_agent", for_agent)
			_gun_mode_demo_arena.set("demo_is_chase", for_chase)
			_gun_mode_demo_arena.set("zoom_level", _gun_mode_zoom_level)
			_gun_mode_demo_vp.add_child(_gun_mode_demo_arena)
	_refresh_gun_mode_zoom_buttons()
	if is_instance_valid(_gun_mode_overlay):
		UIStyle.animate_overlay_pop_in(_gun_mode_overlay, _get_overlay_card(_gun_mode_overlay))


func _open_gun_multiplayer(for_agent: bool = false, for_chase: bool = false) -> void:
	_mp_choice_is_agent = for_agent
	_mp_choice_is_chase = for_chase
	if not is_instance_valid(_gun_mp_overlay):
		return
	if is_instance_valid(_gun_mp_sub_lbl):
		_gun_mp_sub_lbl.text = "Select a hosted server to join (up to %d players per lobby)." % (10 if (for_agent or for_chase) else 20)
	_gun_mp_cancel_token += 1
	_gun_mp_loading_box.visible = false
	_gun_mp_browse_box.visible = true
	_populate_mock_gun_servers()
	if is_instance_valid(_gun_mp_live_timer):
		_gun_mp_live_timer.start()
	UIStyle.animate_overlay_pop_in(_gun_mp_overlay, _get_overlay_card(_gun_mp_overlay))


const MOCK_GUN_SERVER_POOL: Array[Dictionary] = [
	{"name": "Mumbai Frag #03", "region": "Asia-IN", "map": 0, "players": 8, "ping": 24},
	{"name": "Karachi Clash #02", "region": "Asia-PK", "map": 2, "players": 11, "ping": 29},
	{"name": "Istanbul Clash #01", "region": "EU-TR", "map": 1, "players": 9, "ping": 33},
	{"name": "Emerald Arena #1", "region": "NA-East", "map": 0, "players": 8, "ping": 28},
	{"name": "Catacomb Brawl 24/7", "region": "EU-West", "map": 1, "players": 14, "ping": 42},
	{"name": "Sanctum Bloodbath", "region": "Asia-SG", "map": 2, "players": 11, "ping": 55},
	{"name": "Galaxy Chaos Lobby", "region": "ME-Dubai", "map": 3, "players": 18, "ping": 34},
	{"name": "Frost Outpost FFA", "region": "EU-North", "map": 4, "players": 6, "ping": 49},
	{"name": "Black Hole Mayhem", "region": "NA-West", "map": 5, "players": 19, "ping": 68},
	{"name": "Sandstone TDM", "region": "Asia-Tokyo", "map": 6, "players": 9, "ping": 74},
	{"name": "Pro Gun Game #08", "region": "EU-Central", "map": 0, "players": 15, "ping": 31},
	{"name": "Midnight Snipers #12", "region": "NA-Central", "map": 1, "players": 7, "ping": 39},
	{"name": "Zero-G Vaults", "region": "EU-South", "map": 3, "players": 12, "ping": 52},
	{"name": "Neon Outpost Rush", "region": "Asia-Seoul", "map": 4, "players": 16, "ping": 63},
	{"name": "Desert Storm FFA", "region": "ME-Riyadh", "map": 6, "players": 5, "ping": 44},
	{"name": "Rapid Fire #07", "region": "SA-Brazil", "map": 2, "players": 13, "ping": 82}
]


func _populate_mock_gun_servers() -> void:
	if not is_instance_valid(_gun_mp_list_v):
		return
	for c in _gun_mp_list_v.get_children():
		c.queue_free()
	_gun_mp_servers.clear()
	var pool: Array[Dictionary] = MOCK_GUN_SERVER_POOL.duplicate(true)
	pool.shuffle()
	var initial_count: int = randi_range(6, 9)
	var max_bots_cap: int = 9
	for i in range(mini(initial_count, pool.size())):
		var sv: Dictionary = pool[i]
		sv["players"] = clampi(int(sv["players"]) + randi_range(-3, 2), 2, max_bots_cap)
		sv["ping"] = clampi(int(sv["ping"]) + randi_range(-8, 16), 18, 140)
		_add_mock_gun_server_row(sv, false)


func _add_mock_gun_server_row(sv: Dictionary, fade_in: bool = true) -> void:
	var max_p: int = 10
	var max_bots_cap: int = max_p - 1
	var map_id: int = clampi(int(sv["map"]), 0, NetworkManager.MAP_NAMES.size() - 1)
	var p_cnt: int = clampi(int(sv["players"]), 2, max_bots_cap)
	var ping_ms: int = clampi(int(sv["ping"]), 18, 145)
	var s_name: String = str(sv["name"])
	var region: String = str(sv["region"])
	var map_name: String = NetworkManager.MAP_NAMES[map_id]
	sv["map"] = map_id
	sv["map_name"] = map_name
	sv["players"] = p_cnt
	sv["ping"] = ping_ms

	var row_card := PanelContainer.new()
	row_card.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox("blue", 14, 10))
	_gun_mp_list_v.add_child(row_card)

	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 12)
	row_card.add_child(rh)

	var info_v := VBoxContainer.new()
	info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_v.add_theme_constant_override("separation", 2)
	rh.add_child(info_v)

	var nm_lbl := Label.new()
	nm_lbl.text = "%s   [%s]" % [s_name, region]
	nm_lbl.add_theme_font_size_override("font_size", 16)
	nm_lbl.modulate = Color(0.95, 0.98, 1.0)
	info_v.add_child(nm_lbl)

	var dt_lbl := Label.new()
	var mode_tag: String = "Chase Mode" if _mp_choice_is_chase else ("Agent Clash FFA" if _mp_choice_is_agent else "Gun Game FFA")
	dt_lbl.text = "Map: %s   •   %s" % [map_name, mode_tag]
	dt_lbl.add_theme_font_size_override("font_size", 13)
	dt_lbl.modulate = Color(0.68, 0.80, 0.94)
	info_v.add_child(dt_lbl)

	var cnt_lbl := Label.new()
	cnt_lbl.text = "%d / %d" % [p_cnt, max_p]
	cnt_lbl.custom_minimum_size = Vector2(78, 0)
	cnt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cnt_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cnt_lbl.add_theme_font_size_override("font_size", 16)
	cnt_lbl.modulate = Color(1.0, 0.86, 0.34)
	rh.add_child(cnt_lbl)

	var ping_lbl := Label.new()
	ping_lbl.text = "%d ms" % ping_ms
	ping_lbl.custom_minimum_size = Vector2(70, 0)
	ping_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ping_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ping_lbl.add_theme_font_size_override("font_size", 14)
	ping_lbl.modulate = Color(0.36, 0.94, 0.54) if ping_ms < 60 else Color(1.0, 0.76, 0.28)
	rh.add_child(ping_lbl)

	var join_btn := _make_arcade_button("JOIN", Color(0.30, 0.92, 0.48), 42.0, 15)
	join_btn.custom_minimum_size = Vector2(105, 42)
	join_btn.pressed.connect(func():
		_start_mock_gun_matchmaking(str(sv["name"]), str(sv["region"]), int(sv["map"]), str(sv["map_name"]), int(sv["players"]))
	)
	rh.add_child(join_btn)

	sv["row"] = row_card
	sv["cnt_lbl"] = cnt_lbl
	sv["ping_lbl"] = ping_lbl
	_gun_mp_servers.append(sv)
	if fade_in:
		row_card.modulate.a = 0.0
		row_card.create_tween().tween_property(row_card, "modulate:a", 1.0, 0.25)


func _tick_mock_gun_servers() -> void:
	if not is_instance_valid(_gun_mp_overlay) or not _gun_mp_overlay.visible:
		return
	if not is_instance_valid(_gun_mp_browse_box) or not _gun_mp_browse_box.visible:
		return
	# 1. Update live player counts & ping jitter on active servers
	var max_p: int = 10
	var max_bots_cap: int = max_p - 1
	for sv in _gun_mp_servers:
		if randf() < 0.65:
			var np: int = clampi(int(sv["players"]) + randi_range(-2, 2), 2, max_bots_cap)
			sv["players"] = np
			var cl: Label = sv.get("cnt_lbl") as Label
			if is_instance_valid(cl):
				cl.text = "%d / %d" % [np, max_p]
		if randf() < 0.75:
			var nping: int = clampi(int(sv["ping"]) + randi_range(-6, 7), 18, 145)
			sv["ping"] = nping
			var pl: Label = sv.get("ping_lbl") as Label
			if is_instance_valid(pl):
				pl.text = "%d ms" % nping
				pl.modulate = Color(0.36, 0.94, 0.54) if nping < 60 else Color(1.0, 0.76, 0.28)
	# 2. Randomly drop a server that went offline
	if _gun_mp_servers.size() > 5 and randf() < 0.45:
		var rem_idx: int = randi() % _gun_mp_servers.size()
		var rem_sv: Dictionary = _gun_mp_servers[rem_idx]
		_gun_mp_servers.remove_at(rem_idx)
		var rem_row: Control = rem_sv.get("row") as Control
		if is_instance_valid(rem_row):
			var tw := rem_row.create_tween()
			tw.tween_property(rem_row, "modulate:a", 0.0, 0.22)
			tw.tween_callback(rem_row.queue_free)
	# 3. Randomly bring a new server online
	if _gun_mp_servers.size() < 10 and randf() < 0.55:
		var used_names: Dictionary = {}
		for sv in _gun_mp_servers:
			used_names[str(sv["name"])] = true
		var candidates: Array[Dictionary] = []
		for p in MOCK_GUN_SERVER_POOL:
			if not used_names.has(str(p["name"])):
				candidates.append(p.duplicate(true))
		if not candidates.is_empty():
			var pick: Dictionary = candidates[randi() % candidates.size()]
			pick["players"] = clampi(int(pick["players"]) + randi_range(-3, 2), 2, max_bots_cap)
			pick["ping"] = clampi(int(pick["ping"]) + randi_range(-8, 16), 18, 140)
			_add_mock_gun_server_row(pick, true)


func _start_mock_gun_matchmaking(server_name: String, server_region: String, map_id: int, map_name: String, server_players: int) -> void:
	_gun_mp_cancel_token += 1
	if is_instance_valid(_gun_mp_live_timer):
		_gun_mp_live_timer.stop()
	var max_p: int = 10 if _mp_choice_is_agent else 20
	var bots_to_spawn: int = clampi(server_players, 1, max_p - 1)
	if _mp_choice_is_agent:
		_gun_mp_overlay.visible = false
		NetworkManager.active_server_region = server_region
		NetworkManager.pending_mock_bot_names.clear()
		_open_mock_agent_draft(map_id, bots_to_spawn)
		return
	var token: int = _gun_mp_cancel_token
	_gun_mp_browse_box.visible = false
	_gun_mp_loading_box.visible = true
	var total_after_join: int = mini(max_p, bots_to_spawn + 1)
	_gun_mp_status_lbl.text = "MATCHMAKING..."
	_gun_mp_detail_lbl.text = "%s [%s]  •  %s  (%d / %d Players)" % [server_name, server_region, map_name, total_after_join, max_p]
	_gun_mp_prog.value = 0.0

	var wait_sec: float = randf_range(2.0, 10.0)
	var tw := create_tween()
	tw.tween_property(_gun_mp_prog, "value", 100.0, wait_sec)
	await tw.finished
	if not is_inside_tree() or token != _gun_mp_cancel_token:
		return

	_gun_mp_overlay.visible = false
	NetworkManager.active_server_region = server_region
	NetworkManager.pending_mock_bot_names.clear()
	NetworkManager.disconnect_network()
	NetworkManager.test_mode_enabled = false
	NetworkManager.practice_shooting_range = false
	NetworkManager.match_mode = 4 if _mp_choice_is_chase else 0
	NetworkManager.selected_map_id = map_id
	NetworkManager.bot_count = bots_to_spawn
	NetworkManager.bot_difficulty = 1
	_transition_to(NetworkManager.go_to_arena)


func _make_mp_draft_agent_icon(arch_idx: int) -> Texture2D:
	var arch: Dictionary = ProfileManager.ARCHETYPES[clampi(arch_idx, 0, ProfileManager.ARCHETYPES.size() - 1)]
	var parts: Dictionary = arch.get("parts", {})
	var def_part: int = ProfileManager.get_archetype_part_id(arch_idx)
	var s_idx: int = clampi(int(parts.get("head", def_part)), 0, ModularCharacter.MAX_PART_INDEX)
	var skin_tex: Texture2D = load(ModularCharacter.get_part_texture_path("skin", s_idx)) as Texture2D
	var head_tex: Texture2D = load(ModularCharacter.get_part_texture_path("head", s_idx)) as Texture2D
	if skin_tex == null:
		return null
	var fw: int = maxi(1, skin_tex.get_width() / 8)
	var fh: int = mini(skin_tex.get_height(), int(float(skin_tex.get_height()) * 0.72))
	var base_img: Image = skin_tex.get_image().get_region(Rect2i(0, 0, fw, fh))
	if base_img.get_format() != Image.FORMAT_RGBA8:
		base_img.convert(Image.FORMAT_RGBA8)
	var skin_col: Color = arch.get("skin", Color.WHITE)
	var helm_col: Color = arch.get("helmet", Color.WHITE)
	if skin_col != Color.WHITE:
		for y in range(fh):
			for x in range(fw):
				var p: Color = base_img.get_pixel(x, y)
				if p.a > 0.01:
					base_img.set_pixel(x, y, Color(p.r * skin_col.r, p.g * skin_col.g, p.b * skin_col.b, p.a))
	if head_tex != null:
		var h_fw: int = maxi(1, head_tex.get_width() / 8)
		var h_fh: int = mini(head_tex.get_height(), int(float(head_tex.get_height()) * 0.72))
		var head_img: Image = head_tex.get_image().get_region(Rect2i(0, 0, h_fw, h_fh))
		if head_img.get_format() != Image.FORMAT_RGBA8:
			head_img.convert(Image.FORMAT_RGBA8)
		if helm_col != Color.WHITE:
			for y in range(h_fh):
				for x in range(h_fw):
					var p: Color = head_img.get_pixel(x, y)
					if p.a > 0.01:
						head_img.set_pixel(x, y, Color(p.r * helm_col.r, p.g * helm_col.g, p.b * helm_col.b, p.a))
		if h_fw != fw or h_fh != fh:
			head_img.resize(fw, fh, Image.INTERPOLATE_LANCZOS)
		base_img.blend_rect(head_img, Rect2i(0, 0, fw, fh), Vector2i.ZERO)
	return ImageTexture.create_from_image(base_img)


func _build_mock_agent_draft_overlay() -> void:
	_mp_draft_overlay = ColorRect.new()
	_mp_draft_overlay.z_index = 262
	_mp_draft_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_mp_draft_overlay.color = Color(0.02, 0.03, 0.06, 0.93)
	_mp_draft_overlay.visible = false
	add_child(_mp_draft_overlay)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	_mp_draft_overlay.add_child(margin)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 22, 16))
	margin.add_child(card)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	card.add_child(vb)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	vb.add_child(hdr)
	var title := Label.new()
	title.text = "AGENT DRAFT — UNIQUE LOCK"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.modulate = Color(0.38, 0.94, 0.56)
	hdr.add_child(title)
	_mp_draft_count_lbl = Label.new()
	_mp_draft_count_lbl.text = "AVAILABLE: 24"
	_mp_draft_count_lbl.add_theme_font_size_override("font_size", 15)
	_mp_draft_count_lbl.modulate = Color(0.72, 0.88, 1.0)
	hdr.add_child(_mp_draft_count_lbl)
	_mp_draft_timer_lbl = Label.new()
	_mp_draft_timer_lbl.text = "SELECT IN: 10s"
	_mp_draft_timer_lbl.custom_minimum_size = Vector2(150, 0)
	_mp_draft_timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_mp_draft_timer_lbl.add_theme_font_size_override("font_size", 22)
	_mp_draft_timer_lbl.modulate = Color(1.0, 0.86, 0.30)
	hdr.add_child(_mp_draft_timer_lbl)

	_mp_draft_prog = ProgressBar.new()
	_mp_draft_prog.min_value = 0.0
	_mp_draft_prog.max_value = 10.0
	_mp_draft_prog.value = 10.0
	_mp_draft_prog.show_percentage = false
	_mp_draft_prog.custom_minimum_size = Vector2(0, 10)
	UIStyle.style_hud_progress_bar(_mp_draft_prog, Color(0.32, 0.92, 0.54))
	vb.add_child(_mp_draft_prog)

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 14)
	vb.add_child(split)

	var roster_panel := PanelContainer.new()
	roster_panel.custom_minimum_size = Vector2(240, 0)
	roster_panel.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox("blue", 12, 10))
	split.add_child(roster_panel)
	_mp_draft_roster_v = VBoxContainer.new()
	_mp_draft_roster_v.add_theme_constant_override("separation", 6)
	roster_panel.add_child(_mp_draft_roster_v)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	scroll.add_child(grid)

	_mp_draft_agent_btns.clear()
	for i in range(AgentData.AGENTS.size()):
		var ag: Dictionary = AgentData.AGENTS[i]
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 68)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = ""
		var idx: int = i
		btn.pressed.connect(func():
			if not _mp_draft_locked and not _mp_draft_taken.has(idx):
				_mp_draft_selected = idx
				_refresh_mock_agent_draft_ui()
		)
		var hb := HBoxContainer.new()
		hb.set_anchors_preset(Control.PRESET_FULL_RECT)
		hb.offset_left = 12.0
		hb.offset_right = -10.0
		hb.offset_top = 6.0
		hb.offset_bottom = -6.0
		hb.add_theme_constant_override("separation", 10)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn.add_child(hb)

		var pic := TextureRect.new()
		pic.name = "Pic"
		pic.texture = _make_mp_draft_agent_icon(i)
		pic.custom_minimum_size = Vector2(46, 46)
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(pic)

		var lbl := Label.new()
		lbl.name = "Lbl"
		lbl.text = str(ag["agent_name"])
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 14)
		lbl.clip_text = true
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(lbl)

		grid.add_child(btn)
		_mp_draft_agent_btns.append(btn)

	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 12)
	vb.add_child(foot)
	var cancel_btn := _make_arcade_button("LEAVE", Color(0.95, 0.38, 0.36), 50.0, 17)
	cancel_btn.custom_minimum_size = Vector2(150, 50)
	cancel_btn.pressed.connect(func():
		if is_instance_valid(_mp_draft_timer):
			_mp_draft_timer.stop()
		_mp_draft_overlay.visible = false
	)
	foot.add_child(cancel_btn)

	_mp_draft_lock_btn = _make_arcade_button("LOCK IN AGENT", Color(0.30, 0.92, 0.48), 50.0, 19)
	_mp_draft_lock_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_mp_draft_lock_btn.pressed.connect(func():
		if _mp_draft_locked or _mp_draft_taken.has(_mp_draft_selected):
			return
		_mp_draft_locked = true
		_launch_mock_agent_clash(_mp_draft_selected)
	)
	foot.add_child(_mp_draft_lock_btn)

	_mp_draft_timer = Timer.new()
	_mp_draft_timer.wait_time = 0.1
	_mp_draft_timer.one_shot = false
	_mp_draft_timer.timeout.connect(_tick_mock_agent_draft)
	_mp_draft_overlay.add_child(_mp_draft_timer)


func _open_mock_agent_draft(map_id: int, bots_to_spawn: int) -> void:
	if not is_instance_valid(_mp_draft_overlay):
		_build_mock_agent_draft_overlay()
	_mp_draft_map_id = map_id
	_mp_draft_bots = clampi(bots_to_spawn, 1, 9)
	_mp_draft_time_left = 10.0
	_mp_draft_locked = false
	_mp_draft_taken.clear()
	_mp_draft_bot_names.clear()
	var pool_names: Array[String] = NetworkManager.get_regional_bot_names(NetworkManager.active_server_region)
	if pool_names.is_empty():
		pool_names = ["Vortex", "Shadow", "Nova", "Blaze", "Titan", "Echo", "Frost", "Kestrel", "Cipher"]
	pool_names.shuffle()
	for i in range(_mp_draft_bots):
		_mp_draft_bot_names.append(pool_names[i % pool_names.size()])
	# All players already in the match have locked their unique agents
	for i in range(_mp_draft_bots):
		_mock_bot_lock_next(i)
	_mp_draft_selected = clampi(ProfileManager.archetype_id, 0, AgentData.AGENTS.size() - 1)
	if _mp_draft_taken.has(_mp_draft_selected) or not ProfileManager.is_agent_unlocked(_mp_draft_selected, false):
		_mp_draft_selected = _pick_free_agent_idx(true)
	_refresh_mock_agent_draft_ui()
	_mp_draft_timer.start()
	UIStyle.animate_overlay_pop_in(_mp_draft_overlay, _get_overlay_card(_mp_draft_overlay))


func _mock_bot_lock_next(bot_slot: int) -> void:
	var free_ids: Array[int] = []
	for i in range(AgentData.AGENTS.size()):
		if not _mp_draft_taken.has(i):
			free_ids.append(i)
	if free_ids.is_empty():
		return
	var pick: int = free_ids[randi() % free_ids.size()]
	_mp_draft_taken[pick] = _mp_draft_bot_names[bot_slot]


func _pick_free_agent_idx(prefer_unlocked: bool) -> int:
	var pool: Array[int] = []
	for i in range(AgentData.AGENTS.size()):
		if not _mp_draft_taken.has(i) and (not prefer_unlocked or ProfileManager.is_agent_unlocked(i, false)):
			pool.append(i)
	if pool.is_empty() and prefer_unlocked:
		return _pick_free_agent_idx(false)
	if pool.is_empty():
		return 0
	return pool[randi() % pool.size()]


func _tick_mock_agent_draft() -> void:
	if not is_instance_valid(_mp_draft_overlay) or not _mp_draft_overlay.visible:
		return
	_mp_draft_time_left = maxf(0.0, _mp_draft_time_left - 0.1)
	_refresh_mock_agent_draft_ui()
	if _mp_draft_time_left <= 0.01 and not _mp_draft_locked:
		_mp_draft_locked = true
		var auto_pick: int = _pick_free_agent_idx(true)
		_launch_mock_agent_clash(auto_pick)


func _refresh_mock_agent_draft_ui() -> void:
	if is_instance_valid(_mp_draft_timer_lbl):
		var s: int = maxi(0, int(ceilf(_mp_draft_time_left)))
		_mp_draft_timer_lbl.text = "SELECT IN: %ds" % s
		_mp_draft_timer_lbl.modulate = Color(1.0, 0.34, 0.34) if s <= 3 else Color(1.0, 0.86, 0.30)
	if is_instance_valid(_mp_draft_prog):
		_mp_draft_prog.value = _mp_draft_time_left
	if is_instance_valid(_mp_draft_count_lbl):
		var free_avail: int = 0
		for i in range(AgentData.AGENTS.size()):
			if not _mp_draft_taken.has(i) and ProfileManager.is_agent_unlocked(i, false):
				free_avail += 1
		_mp_draft_count_lbl.text = "AVAILABLE: %d / %d" % [free_avail, AgentData.AGENTS.size()]
	if _mp_draft_taken.has(_mp_draft_selected):
		_mp_draft_selected = _pick_free_agent_idx(true)
	for c in _mp_draft_roster_v.get_children():
		c.queue_free()
	var you_lbl := Label.new()
	var sel_name: String = str(AgentData.get_agent(_mp_draft_selected)["agent_name"])
	you_lbl.text = "YOU: %s" % (sel_name if _mp_draft_locked else ("Picking (%s)" % sel_name))
	you_lbl.add_theme_font_size_override("font_size", 14)
	you_lbl.modulate = Color(0.45, 0.96, 0.56) if _mp_draft_locked else Color(0.42, 0.88, 1.0)
	_mp_draft_roster_v.add_child(you_lbl)

	var by_bot: Dictionary = {}
	for ag_id in _mp_draft_taken.keys():
		by_bot[str(_mp_draft_taken[ag_id])] = int(ag_id)
	for bname in _mp_draft_bot_names:
		var bl := Label.new()
		bl.add_theme_font_size_override("font_size", 13)
		if by_bot.has(bname):
			bl.text = "%s: %s" % [bname, str(AgentData.get_agent(int(by_bot[bname]))["agent_name"])]
			bl.modulate = Color(0.85, 0.92, 1.0)
		else:
			bl.text = "%s: Picking..." % bname
			bl.modulate = Color(1.0, 0.84, 0.35)
		_mp_draft_roster_v.add_child(bl)

	for i in range(_mp_draft_agent_btns.size()):
		var btn: Button = _mp_draft_agent_btns[i]
		var ag: Dictionary = AgentData.AGENTS[i]
		var aname: String = str(ag["agent_name"])
		var unlocked: bool = ProfileManager.is_agent_unlocked(i, false)
		btn.text = ""
		var lbl: Label = btn.get_child(0).get_node("Lbl") as Label
		var pic: TextureRect = btn.get_child(0).get_node("Pic") as TextureRect
		if _mp_draft_taken.has(i):
			btn.disabled = true
			if is_instance_valid(lbl):
				lbl.text = "%s\n[TAKEN]" % aname
			if is_instance_valid(pic):
				pic.modulate = Color(0.65, 0.45, 0.45, 0.75)
			UIStyle.style_layer_button(btn, "red", "", 8, 6)
			btn.modulate = Color(0.75, 0.45, 0.45, 0.72)
		elif not unlocked:
			btn.disabled = true
			if is_instance_valid(lbl):
				lbl.text = "%s\n[LOCKED]" % aname
			if is_instance_valid(pic):
				pic.modulate = Color(0.45, 0.45, 0.50, 0.65)
			UIStyle.style_layer_button(btn, "dark", "", 8, 6)
			btn.modulate = Color(0.55, 0.55, 0.60, 0.65)
		elif i == _mp_draft_selected:
			btn.disabled = false
			if is_instance_valid(lbl):
				lbl.text = "> %s <" % aname
			if is_instance_valid(pic):
				pic.modulate = Color.WHITE
			UIStyle.style_layer_button(btn, "green", "", 8, 6)
			btn.modulate = Color.WHITE
		else:
			btn.disabled = false
			if is_instance_valid(lbl):
				lbl.text = aname
			if is_instance_valid(pic):
				pic.modulate = Color.WHITE
			UIStyle.style_layer_button(btn, "blue", "", 8, 6)
			btn.modulate = Color.WHITE


func _launch_mock_agent_clash(agent_idx: int) -> void:
	if is_instance_valid(_mp_draft_timer):
		_mp_draft_timer.stop()
	_mp_draft_overlay.visible = false
	ProfileManager.apply_archetype_preset(agent_idx, false)
	NetworkManager.disconnect_network()
	NetworkManager.test_mode_enabled = false
	NetworkManager.practice_shooting_range = false
	NetworkManager.unique_agents = true
	NetworkManager.pending_mock_bot_names = _mp_draft_bot_names.duplicate()
	NetworkManager.match_mode = 2
	NetworkManager.selected_map_id = _mp_draft_map_id
	NetworkManager.bot_count = _mp_draft_bots
	NetworkManager.bot_difficulty = 1
	_transition_to(NetworkManager.go_to_arena)


func _build_local_mode_overlays() -> void:
	# 1. Local Mode choice (HOST / JOIN)
	_local_mode_overlay = ColorRect.new()
	_local_mode_overlay.z_index = 250
	_local_mode_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_local_mode_overlay.color = Color(0.02, 0.03, 0.06, 0.88)
	_local_mode_overlay.visible = false
	add_child(_local_mode_overlay)

	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 24)
	mc.add_theme_constant_override("margin_right", 24)
	mc.add_theme_constant_override("margin_top", 20)
	mc.add_theme_constant_override("margin_bottom", 20)
	_local_mode_overlay.add_child(mc)

	var parent_card := PanelContainer.new()
	parent_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent_card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 20, 16))
	mc.add_child(parent_card)

	var outer_row := HBoxContainer.new()
	outer_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	outer_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer_row.add_theme_constant_override("separation", 18)
	parent_card.add_child(outer_row)

	var lv := VBoxContainer.new()
	lv.custom_minimum_size = Vector2(300, 0)
	lv.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_theme_constant_override("separation", 14)
	lv.alignment = BoxContainer.ALIGNMENT_CENTER
	outer_row.add_child(lv)

	var l_hdr := Label.new()
	l_hdr.text = "LOCAL WI-FI MODE"
	l_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l_hdr.add_theme_font_size_override("font_size", 26)
	l_hdr.modulate = Color(0.38, 0.85, 1.0)
	lv.add_child(l_hdr)

	var host_big := _make_icon_card_button("HOST ROOM", "res://assets/ui/icons/icon_host_room.png", Color(0.98, 0.62, 0.20), 130.0, 21, Color(0.24, 0.14, 0.06, 0.98), 72)
	host_big.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	host_big.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host_big.pressed.connect(func():
		_close_local_mode_overlay()
		_open_local_host()
	)
	lv.add_child(host_big)

	var join_big := _make_icon_card_button("JOIN ROOM", "res://assets/ui/icons/icon_join_room.png", Color(0.30, 0.82, 1.0), 130.0, 21, Color(0.09, 0.20, 0.34, 0.98), 72)
	join_big.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	join_big.size_flags_vertical = Control.SIZE_EXPAND_FILL
	join_big.pressed.connect(func():
		_close_local_mode_overlay()
		_open_local_join()
	)
	lv.add_child(join_big)

	var close_lm := _make_arcade_button("BACK", Color(0.95, 0.38, 0.36), 54.0, 18)
	close_lm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_lm.pressed.connect(_close_local_mode_overlay)
	lv.add_child(close_lm)

	var lv_div := ColorRect.new()
	lv_div.custom_minimum_size = Vector2(2, 0)
	lv_div.color = Color(0.38, 0.78, 1.0, 0.28)
	outer_row.add_child(lv_div)

	# Integrated Local Wi-Fi Lobby -> Spawn Looping Preview Column
	var ldemo_v := VBoxContainer.new()
	ldemo_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ldemo_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	ldemo_v.add_theme_constant_override("separation", 8)
	outer_row.add_child(ldemo_v)

	var ldemo_hdr := Label.new()
	ldemo_hdr.text = "HOW LOCAL WI-FI WORKS • LIVE PREVIEW"
	ldemo_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ldemo_hdr.add_theme_font_override("font", UIStyle.FONT_MAIN)
	ldemo_hdr.add_theme_font_size_override("font_size", 14)
	ldemo_hdr.modulate = Color(0.45, 0.92, 1.0)
	ldemo_v.add_child(ldemo_hdr)

	var local_demo_script = load("res://scripts/LocalWifiDemoPreview.gd")
	if local_demo_script != null:
		_local_mode_demo_preview = local_demo_script.new()
		_local_mode_demo_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_local_mode_demo_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
		ldemo_v.add_child(_local_mode_demo_preview)

	# 2. Local Host Setup Overlay
	_local_host_overlay = ColorRect.new()
	_local_host_overlay.z_index = 250
	_local_host_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_local_host_overlay.color = Color(0.02, 0.03, 0.06, 0.88)
	_local_host_overlay.visible = false
	add_child(_local_host_overlay)

	var hmc := MarginContainer.new()
	hmc.set_anchors_preset(Control.PRESET_FULL_RECT)
	hmc.add_theme_constant_override("margin_left", 44)
	hmc.add_theme_constant_override("margin_right", 44)
	hmc.add_theme_constant_override("margin_top", 20)
	hmc.add_theme_constant_override("margin_bottom", 20)
	_local_host_overlay.add_child(hmc)

	var hcard := PanelContainer.new()
	hcard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hcard.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hcard.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 24, 16))
	hmc.add_child(hcard)

	var h_outer := VBoxContainer.new()
	h_outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h_outer.add_theme_constant_override("separation", 10)
	hcard.add_child(h_outer)

	var h_title := Label.new()
	h_title.text = "CREATE LOCAL ROOM"
	h_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h_title.add_theme_font_size_override("font_size", 24)
	h_title.modulate = Color(1.0, 0.78, 0.28)
	h_outer.add_child(h_title)

	var h_scroll := ScrollContainer.new()
	h_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	h_outer.add_child(h_scroll)

	var h_pad := MarginContainer.new()
	h_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_pad.add_theme_constant_override("margin_left", 4)
	h_pad.add_theme_constant_override("margin_right", 14)
	h_pad.add_theme_constant_override("margin_top", 4)
	h_pad.add_theme_constant_override("margin_bottom", 4)
	h_scroll.add_child(h_pad)

	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.add_theme_constant_override("separation", 9)
	h_pad.add_child(hv)

	var rn_pw_row := HBoxContainer.new()
	rn_pw_row.add_theme_constant_override("separation", 12)
	hv.add_child(rn_pw_row)
	var rn_lbl := Label.new()
	rn_lbl.text = "ROOM NAME:"
	rn_lbl.custom_minimum_size = Vector2(160, 0)
	rn_lbl.add_theme_font_size_override("font_size", 16)
	rn_pw_row.add_child(rn_lbl)
	_lh_room_input = LineEdit.new()
	_lh_room_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_room_input.custom_minimum_size = Vector2(0, 42)
	_lh_room_input.add_theme_font_size_override("font_size", 17)
	rn_pw_row.add_child(_lh_room_input)
	var pw_lbl := Label.new()
	pw_lbl.text = "PASSWORD:"
	pw_lbl.custom_minimum_size = Vector2(115, 0)
	pw_lbl.add_theme_font_size_override("font_size", 16)
	rn_pw_row.add_child(pw_lbl)
	_lh_pw_input = LineEdit.new()
	_lh_pw_input.placeholder_text = "Optional"
	_lh_pw_input.secret = true
	_lh_pw_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_pw_input.custom_minimum_size = Vector2(0, 42)
	_lh_pw_input.add_theme_font_size_override("font_size", 16)
	rn_pw_row.add_child(_lh_pw_input)

	var add_lh_section := func(title: String, col: Color) -> void:
		var sh := HBoxContainer.new()
		sh.add_theme_constant_override("separation", 10)
		hv.add_child(sh)
		var sl := Label.new()
		sl.text = title
		sl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		sl.add_theme_font_size_override("font_size", 14)
		sl.add_theme_color_override("font_color", col)
		sl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		sl.add_theme_constant_override("outline_size", 2)
		sh.add_child(sl)
		var line := ColorRect.new()
		line.custom_minimum_size = Vector2(0, 2)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.color = Color(col.r, col.g, col.b, 0.35)
		sh.add_child(line)

	add_lh_section.call("GAME CONFIGURATIONS", Color(1.0, 0.84, 0.34))
	var mp_row := HBoxContainer.new()
	mp_row.add_theme_constant_override("separation", 10)
	hv.add_child(mp_row)
	var mp_lbl := Label.new()
	mp_lbl.text = "MAX PLAYERS:"
	mp_lbl.custom_minimum_size = Vector2(160, 0)
	mp_lbl.add_theme_font_size_override("font_size", 16)
	mp_row.add_child(mp_lbl)
	var mp_min := _make_arcade_button("-", Color(0.95, 0.42, 0.36), 40.0, 18)
	mp_min.custom_minimum_size = Vector2(60, 40)
	mp_min.pressed.connect(func():
		NetworkManager.max_room_players = maxi(2, NetworkManager.max_room_players - 1)
		NetworkManager.team_count = clampi(NetworkManager.team_count, 2, mini(5, maxi(2, NetworkManager.max_room_players / 2)))
		NetworkManager.bot_count = mini(NetworkManager.bot_count, maxi(0, NetworkManager.max_room_players - 1))
		_refresh_local_host_labels()
	)
	mp_row.add_child(mp_min)
	_lh_max_lbl = Label.new()
	_lh_max_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_max_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lh_max_lbl.add_theme_font_size_override("font_size", 18)
	mp_row.add_child(_lh_max_lbl)
	var mp_pls := _make_arcade_button("+", Color(0.32, 0.92, 0.48), 40.0, 18)
	mp_pls.custom_minimum_size = Vector2(60, 40)
	mp_pls.pressed.connect(func():
		NetworkManager.max_room_players = mini(NetworkManager.MAX_TOTAL_PLAYERS, NetworkManager.max_room_players + 1)
		_refresh_local_host_labels()
	)
	mp_row.add_child(mp_pls)

	# --- COMMON SETTINGS (above Match Type) ---
	var lb_row := HBoxContainer.new()
	lb_row.add_theme_constant_override("separation", 10)
	hv.add_child(lb_row)
	var lb_lbl := Label.new()
	lb_lbl.text = "BOTS:"
	lb_lbl.custom_minimum_size = Vector2(160, 0)
	lb_lbl.add_theme_font_size_override("font_size", 16)
	lb_row.add_child(lb_lbl)
	_lh_bot_minus_btn = _make_arcade_button("-", Color(0.95, 0.42, 0.36), 40.0, 18)
	_lh_bot_minus_btn.custom_minimum_size = Vector2(60, 40)
	_lh_bot_minus_btn.pressed.connect(func():
		NetworkManager.bot_count = maxi(0, NetworkManager.bot_count - 1)
		_refresh_local_host_labels()
	)
	lb_row.add_child(_lh_bot_minus_btn)
	_lh_bot_lbl = Label.new()
	_lh_bot_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_bot_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lh_bot_lbl.add_theme_font_size_override("font_size", 18)
	lb_row.add_child(_lh_bot_lbl)
	_lh_bot_plus_btn = _make_arcade_button("+", Color(0.32, 0.92, 0.48), 40.0, 18)
	_lh_bot_plus_btn.custom_minimum_size = Vector2(60, 40)
	_lh_bot_plus_btn.pressed.connect(func():
		var lh_cap: int = maxi(0, mini(NetworkManager.MAX_TOTAL_PLAYERS, NetworkManager.max_room_players) - 1)
		NetworkManager.bot_count = mini(lh_cap, NetworkManager.bot_count + 1)
		_refresh_local_host_labels()
	)
	lb_row.add_child(_lh_bot_plus_btn)

	# Gravity & Timer sliders on 1 clean horizontal line
	NetworkManager.match_duration_minutes = NetworkManager.snap_match_minutes(NetworkManager.match_duration_minutes)
	var l_sliders_row := HBoxContainer.new()
	l_sliders_row.add_theme_constant_override("separation", 20)
	hv.add_child(l_sliders_row)

	var lg_row := HBoxContainer.new()
	lg_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lg_row.add_theme_constant_override("separation", 8)
	l_sliders_row.add_child(lg_row)
	var lg_lbl := Label.new()
	lg_lbl.text = "GRAVITY:"
	lg_lbl.custom_minimum_size = Vector2(82, 0)
	lg_lbl.add_theme_font_size_override("font_size", 16)
	lg_row.add_child(lg_lbl)
	_lh_grav_slider = HSlider.new()
	_lh_grav_slider.min_value = 0.0
	_lh_grav_slider.max_value = 1.0
	_lh_grav_slider.step = 0.05
	_lh_grav_slider.value = NetworkManager.gravity_scale
	_lh_grav_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_grav_slider.custom_minimum_size = Vector2(0, 34)
	UIStyle.style_tactical_slider(_lh_grav_slider)
	_lh_grav_slider.value_changed.connect(func(v: float):
		NetworkManager.gravity_scale = v
		SettingsManager.gravity_scale = v
		SettingsManager.save_settings()
		if is_instance_valid(_lh_grav_lbl):
			_lh_grav_lbl.text = "%.2fx" % v
	)
	lg_row.add_child(_lh_grav_slider)
	_lh_grav_lbl = Label.new()
	_lh_grav_lbl.custom_minimum_size = Vector2(52, 0)
	_lh_grav_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lh_grav_lbl.add_theme_font_size_override("font_size", 16)
	_lh_grav_lbl.modulate = Color(1.0, 0.88, 0.35)
	_lh_grav_lbl.text = "%.2fx" % NetworkManager.gravity_scale
	lg_row.add_child(_lh_grav_lbl)

	var lt_row := HBoxContainer.new()
	lt_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lt_row.add_theme_constant_override("separation", 8)
	l_sliders_row.add_child(lt_row)
	var lt_lbl := Label.new()
	lt_lbl.text = "TIMER:"
	lt_lbl.custom_minimum_size = Vector2(64, 0)
	lt_lbl.add_theme_font_size_override("font_size", 16)
	lt_row.add_child(lt_lbl)
	_lh_timer_slider = HSlider.new()
	_lh_timer_slider.min_value = 0
	_lh_timer_slider.max_value = NetworkManager.MATCH_TIMER_OPTIONS.size() - 1
	_lh_timer_slider.step = 1
	_lh_timer_slider.value = maxi(0, NetworkManager.MATCH_TIMER_OPTIONS.find(NetworkManager.match_duration_minutes))
	_lh_timer_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_timer_slider.custom_minimum_size = Vector2(0, 34)
	UIStyle.style_tactical_slider(_lh_timer_slider)
	_lh_timer_slider.value_changed.connect(func(v: float):
		var opts: Array[int] = NetworkManager.get_active_timer_options()
		var idx: int = clampi(int(round(v)), 0, opts.size() - 1)
		NetworkManager.match_duration_minutes = opts[idx]
		if is_instance_valid(_lh_timer_lbl):
			_lh_timer_lbl.text = "%d MIN" % NetworkManager.match_duration_minutes
	)
	lt_row.add_child(_lh_timer_slider)
	_lh_timer_lbl = Label.new()
	_lh_timer_lbl.custom_minimum_size = Vector2(58, 0)
	_lh_timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lh_timer_lbl.add_theme_font_size_override("font_size", 16)
	_lh_timer_lbl.modulate = Color(1.0, 0.88, 0.35)
	_lh_timer_lbl.text = "%d MIN" % NetworkManager.match_duration_minutes
	lt_row.add_child(_lh_timer_lbl)

	# Map selector row
	var lm_row := HBoxContainer.new()
	lm_row.add_theme_constant_override("separation", 10)
	hv.add_child(lm_row)
	var lm_lbl := Label.new()
	lm_lbl.text = "MAP:"
	lm_lbl.custom_minimum_size = Vector2(160, 0)
	lm_lbl.add_theme_font_size_override("font_size", 16)
	lm_row.add_child(lm_lbl)
	_lh_map_btn = _make_arcade_button("SELECT MAP", Color(0.36, 0.78, 1.0), 46.0, 17)
	_lh_map_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_map_btn.clip_text = true
	_lh_map_btn.pressed.connect(func():
		_open_map_select(func(): _refresh_local_host_labels())
	)
	lm_row.add_child(_lh_map_btn)

	# Advanced Settings trigger button (opens all remaining options in a dedicated modal)
	var lh_adv_btn := _make_arcade_button("ADVANCED SETTINGS", Color(1.0, 0.80, 0.28), 46.0, 17, Color(0.18, 0.14, 0.06, 0.96))
	lh_adv_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UIStyle.style_layer_button(lh_adv_btn, "blue", "settings", 16, 10)
	lh_adv_btn.pressed.connect(func():
		_refresh_local_host_labels()
		_refresh_restricted_guns_label()
		UIStyle.animate_overlay_pop_in(_lh_adv_overlay, _get_overlay_card(_lh_adv_overlay))
	)
	hv.add_child(lh_adv_btn)

	# --- LOCAL ROOM ADVANCED SETTINGS MODAL (Jet Speed, Unlimited Jetpack, Mode, Teams, Weapon Mode, Restrict Guns, Chase Variant) ---
	_lh_adv_overlay = ColorRect.new()
	_lh_adv_overlay.z_index = 268
	_lh_adv_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lh_adv_overlay.color = Color(0.02, 0.03, 0.06, 0.90)
	_lh_adv_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_lh_adv_overlay.visible = false
	add_child(_lh_adv_overlay)

	var lh_adv_mc := MarginContainer.new()
	lh_adv_mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	lh_adv_mc.add_theme_constant_override("margin_left", 44)
	lh_adv_mc.add_theme_constant_override("margin_right", 44)
	lh_adv_mc.add_theme_constant_override("margin_top", 20)
	lh_adv_mc.add_theme_constant_override("margin_bottom", 20)
	_lh_adv_overlay.add_child(lh_adv_mc)

	var lh_adv_card := PanelContainer.new()
	lh_adv_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lh_adv_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lh_adv_card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 24, 16))
	lh_adv_mc.add_child(lh_adv_card)

	var lh_adv_outer := VBoxContainer.new()
	lh_adv_outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lh_adv_outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lh_adv_outer.add_theme_constant_override("separation", 10)
	lh_adv_card.add_child(lh_adv_outer)

	var lh_adv_title := Label.new()
	lh_adv_title.text = "LOCAL ROOM — ADVANCED SETTINGS"
	lh_adv_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lh_adv_title.add_theme_font_size_override("font_size", 24)
	lh_adv_title.modulate = Color(1.0, 0.78, 0.28)
	lh_adv_outer.add_child(lh_adv_title)

	var lh_adv_scroll := ScrollContainer.new()
	lh_adv_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lh_adv_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lh_adv_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lh_adv_outer.add_child(lh_adv_scroll)

	var lh_adv_pad := MarginContainer.new()
	lh_adv_pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lh_adv_pad.add_theme_constant_override("margin_left", 4)
	lh_adv_pad.add_theme_constant_override("margin_right", 14)
	lh_adv_pad.add_theme_constant_override("margin_top", 4)
	lh_adv_pad.add_theme_constant_override("margin_bottom", 4)
	lh_adv_scroll.add_child(lh_adv_pad)

	var lav := VBoxContainer.new()
	lav.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lav.add_theme_constant_override("separation", 10)
	lh_adv_pad.add_child(lav)

	var add_lh_adv_section := func(title: String, col: Color) -> void:
		var sh := HBoxContainer.new()
		sh.add_theme_constant_override("separation", 10)
		lav.add_child(sh)
		var sl := Label.new()
		sl.text = title
		sl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		sl.add_theme_font_size_override("font_size", 14)
		sl.add_theme_color_override("font_color", col)
		sl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		sl.add_theme_constant_override("outline_size", 2)
		sh.add_child(sl)
		var line := ColorRect.new()
		line.custom_minimum_size = Vector2(0, 2)
		line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		line.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.color = Color(col.r, col.g, col.b, 0.35)
		sh.add_child(line)

	add_lh_adv_section.call("JETPACK & MOVEMENT", Color(1.0, 0.84, 0.34))
	var l_jet_opt_row := HBoxContainer.new()
	l_jet_opt_row.add_theme_constant_override("separation", 18)
	lav.add_child(l_jet_opt_row)

	var lj_row := HBoxContainer.new()
	lj_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lj_row.add_theme_constant_override("separation", 8)
	l_jet_opt_row.add_child(lj_row)
	var lj_lbl := Label.new()
	lj_lbl.text = "JET SPEED:"
	lj_lbl.custom_minimum_size = Vector2(96, 0)
	lj_lbl.add_theme_font_size_override("font_size", 16)
	lj_row.add_child(lj_lbl)
	_lh_jet_slider = HSlider.new()
	_lh_jet_slider.min_value = 0.1
	_lh_jet_slider.max_value = 1.0
	_lh_jet_slider.step = 0.05
	_lh_jet_slider.value = NetworkManager.jet_speed_scale
	_lh_jet_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_jet_slider.custom_minimum_size = Vector2(0, 34)
	UIStyle.style_tactical_slider(_lh_jet_slider)
	_lh_jet_slider.value_changed.connect(func(v: float):
		NetworkManager.jet_speed_scale = clampf(v, 0.1, 1.0)
		SettingsManager.jet_speed_scale = NetworkManager.jet_speed_scale
		SettingsManager.save_settings()
		if is_instance_valid(_lh_jet_lbl):
			_lh_jet_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	)
	lj_row.add_child(_lh_jet_slider)
	_lh_jet_lbl = Label.new()
	_lh_jet_lbl.custom_minimum_size = Vector2(52, 0)
	_lh_jet_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_lh_jet_lbl.add_theme_font_size_override("font_size", 16)
	_lh_jet_lbl.modulate = Color(1.0, 0.88, 0.35)
	_lh_jet_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	lj_row.add_child(_lh_jet_lbl)

	_lh_gas_chk = CheckBox.new()
	_lh_gas_chk.text = "  Unlimited Jetpack"
	_lh_gas_chk.button_pressed = NetworkManager.unlimited_jetpack
	_lh_gas_chk.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_lh_gas_chk.add_theme_font_size_override("font_size", 16)
	_lh_gas_chk.add_theme_color_override("font_color", Color(0.94, 0.98, 1.0))
	_lh_gas_chk.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	_lh_gas_chk.add_theme_constant_override("outline_size", 2)
	_lh_gas_chk.toggled.connect(func(on: bool):
		NetworkManager.unlimited_jetpack = on
		SettingsManager.unlimited_jetpack = on
		SettingsManager.save_settings()
	)
	l_jet_opt_row.add_child(_lh_gas_chk)

	# --- MATCH SETTINGS (inside Local Room Advanced Settings) ---
	add_lh_adv_section.call("MATCH SETTINGS", Color(0.42, 0.88, 1.0))
	var md_row := HBoxContainer.new()
	md_row.add_theme_constant_override("separation", 10)
	lav.add_child(md_row)
	var md_lbl := Label.new()
	md_lbl.text = "MODE:"
	md_lbl.custom_minimum_size = Vector2(160, 0)
	md_lbl.add_theme_font_size_override("font_size", 16)
	md_row.add_child(md_lbl)
	_lh_mode_btn = _make_arcade_button("Free-For-All", Color(0.36, 0.78, 1.0), 42.0, 16)
	_lh_mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_mode_btn.pressed.connect(func():
		NetworkManager.match_mode = (NetworkManager.match_mode + 1) % NetworkManager.MODE_NAMES.size()
		_refresh_local_host_labels()
	)
	md_row.add_child(_lh_mode_btn)

	_lh_team_row = HBoxContainer.new()
	_lh_team_row.add_theme_constant_override("separation", 10)
	lav.add_child(_lh_team_row)
	var tm_lbl := Label.new()
	tm_lbl.text = "TEAMS:"
	tm_lbl.custom_minimum_size = Vector2(160, 0)
	tm_lbl.add_theme_font_size_override("font_size", 16)
	_lh_team_row.add_child(tm_lbl)
	var tm_min := _make_arcade_button("-", Color(0.95, 0.42, 0.36), 40.0, 18)
	tm_min.custom_minimum_size = Vector2(60, 40)
	tm_min.pressed.connect(func():
		NetworkManager.team_count = maxi(2, NetworkManager.team_count - 1)
		_refresh_local_host_labels()
	)
	_lh_team_row.add_child(tm_min)
	_lh_team_lbl = Label.new()
	_lh_team_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_team_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lh_team_lbl.add_theme_font_size_override("font_size", 18)
	_lh_team_row.add_child(_lh_team_lbl)
	var tm_pls := _make_arcade_button("+", Color(0.32, 0.92, 0.48), 40.0, 18)
	tm_pls.custom_minimum_size = Vector2(60, 40)
	tm_pls.pressed.connect(func():
		NetworkManager.team_count = mini(5, mini(maxi(2, NetworkManager.max_room_players / 2), NetworkManager.team_count + 1))
		_refresh_local_host_labels()
	)
	_lh_team_row.add_child(tm_pls)

	_lh_wep_mode_row = HBoxContainer.new()
	_lh_wep_mode_row.add_theme_constant_override("separation", 10)
	lav.add_child(_lh_wep_mode_row)
	var lwm_lbl := Label.new()
	lwm_lbl.text = "WEAPON MODE:"
	lwm_lbl.custom_minimum_size = Vector2(160, 0)
	lwm_lbl.add_theme_font_size_override("font_size", 16)
	lwm_lbl.modulate = Color(0.75, 0.88, 1.0)
	_lh_wep_mode_row.add_child(lwm_lbl)

	_lh_loadout_btn = Button.new()
	_lh_loadout_btn.text = "LOADOUT"
	_lh_loadout_btn.custom_minimum_size = Vector2(0, 42)
	_lh_loadout_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_loadout_btn.add_theme_font_size_override("font_size", 15)
	_lh_loadout_btn.pressed.connect(func():
		NetworkManager.random_guns_mode = false
		SettingsManager.random_guns_mode = false
		NetworkManager.economy_mode = false
		SettingsManager.economy_mode = false
		SettingsManager.save_settings()
		_refresh_local_host_labels()
	)
	_lh_wep_mode_row.add_child(_lh_loadout_btn)

	_lh_random_guns_btn = Button.new()
	_lh_random_guns_btn.text = "RANDOM GUNS"
	_lh_random_guns_btn.custom_minimum_size = Vector2(0, 42)
	_lh_random_guns_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_random_guns_btn.add_theme_font_size_override("font_size", 15)
	_lh_random_guns_btn.pressed.connect(func():
		NetworkManager.random_guns_mode = true
		SettingsManager.random_guns_mode = true
		NetworkManager.economy_mode = false
		SettingsManager.economy_mode = false
		SettingsManager.save_settings()
		_refresh_local_host_labels()
	)
	_lh_wep_mode_row.add_child(_lh_random_guns_btn)

	_lh_economy_btn = Button.new()
	_lh_economy_btn.text = "MONEY SYSTEM"
	_lh_economy_btn.custom_minimum_size = Vector2(0, 42)
	_lh_economy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_economy_btn.add_theme_font_size_override("font_size", 15)
	_lh_economy_btn.pressed.connect(func():
		NetworkManager.economy_mode = true
		SettingsManager.economy_mode = true
		NetworkManager.random_guns_mode = false
		SettingsManager.random_guns_mode = false
		SettingsManager.save_settings()
		_refresh_local_host_labels()
	)
	_lh_wep_mode_row.add_child(_lh_economy_btn)

	_lh_guns_row = HBoxContainer.new()
	_lh_guns_row.add_theme_constant_override("separation", 10)
	lav.add_child(_lh_guns_row)
	var lrg_lbl := Label.new()
	lrg_lbl.text = "RESTRICT GUNS:"
	lrg_lbl.custom_minimum_size = Vector2(160, 0)
	lrg_lbl.add_theme_font_size_override("font_size", 16)
	_lh_guns_row.add_child(lrg_lbl)
	_lh_guns_menu = Button.new()
	_lh_guns_menu.text = "Restricted Guns: None"
	_lh_guns_menu.custom_minimum_size = Vector2(0, 42)
	_lh_guns_menu.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lh_guns_menu.clip_text = true
	_lh_guns_menu.add_theme_font_size_override("font_size", 16)
	UIStyle.style_layer_button(_lh_guns_menu, "dark", "", 14, 8)
	_lh_guns_menu.pressed.connect(_open_restrict_guns_grid)
	_lh_guns_row.add_child(_lh_guns_menu)

	_lh_chase_mode_row = HBoxContainer.new()
	_lh_chase_mode_row.add_theme_constant_override("separation", 10)
	_lh_chase_mode_row.visible = NetworkManager.is_chase_mode()
	lav.add_child(_lh_chase_mode_row)
	var lh_chase_pair: Array[Button] = _populate_chase_variant_row(_lh_chase_mode_row)
	_lh_chase_elim_btn = lh_chase_pair[0]
	_lh_chase_tag_btn = lh_chase_pair[1]

	var lh_adv_done := _make_arcade_button("DONE", Color(0.30, 0.92, 0.48), 52.0, 19, Color(0.09, 0.28, 0.16, 0.98))
	lh_adv_done.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lh_adv_done.pressed.connect(func():
		_lh_adv_overlay.visible = false
	)
	lh_adv_outer.add_child(lh_adv_done)

	var l_act := HBoxContainer.new()
	l_act.add_theme_constant_override("separation", 12)
	h_outer.add_child(l_act)
	var l_back := _make_arcade_button("BACK", Color(0.95, 0.38, 0.36), 52.0, 18)
	l_back.custom_minimum_size = Vector2(150, 52)
	l_back.pressed.connect(func():
		_local_host_overlay.visible = false
		_open_local_mode_overlay()
	)
	l_act.add_child(l_back)
	var create_btn := _make_arcade_button("CREATE ROOM", Color(0.30, 0.92, 0.48), 52.0, 19, Color(0.09, 0.28, 0.16, 0.98))
	create_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create_btn.pressed.connect(func():
		var saved_bots: int = NetworkManager.bot_count
		var pw_txt: String = _lh_pw_input.text if is_instance_valid(_lh_pw_input) else ""
		var err: Error = NetworkManager.host_game(_lh_room_input.text, pw_txt)
		NetworkManager.bot_count = saved_bots
		NetworkManager.bot_team_assignments.clear()
		if NetworkManager.is_team_mode():
			NetworkManager.ensure_bot_team_assignments()
		if err == OK:
			_local_host_overlay.visible = false
			_transition_to(NetworkManager.go_to_lobby)
	)
	l_act.add_child(create_btn)

	# 3. Local Join Server List Overlay
	_local_join_overlay = ColorRect.new()
	_local_join_overlay.z_index = 250
	_local_join_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_local_join_overlay.color = Color(0.02, 0.03, 0.06, 0.88)
	_local_join_overlay.visible = false
	add_child(_local_join_overlay)

	var jcc := CenterContainer.new()
	jcc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_local_join_overlay.add_child(jcc)

	var jcard := PanelContainer.new()
	jcard.custom_minimum_size = Vector2(620, 420)
	jcard.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 22, 18))
	jcc.add_child(jcard)

	var jv := VBoxContainer.new()
	jv.add_theme_constant_override("separation", 12)
	jcard.add_child(jv)

	var j_title := Label.new()
	j_title.text = "NEARBY LOCAL SERVERS"
	j_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	j_title.add_theme_font_size_override("font_size", 24)
	j_title.modulate = Color(0.38, 0.85, 1.0)
	jv.add_child(j_title)

	_lj_status_lbl = Label.new()
	_lj_status_lbl.text = "Searching for nearby Wi-Fi rooms..."
	_lj_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lj_status_lbl.add_theme_font_size_override("font_size", 15)
	_lj_status_lbl.modulate = Color(0.75, 0.88, 1.0)
	jv.add_child(_lj_status_lbl)

	var jpw_row := HBoxContainer.new()
	jpw_row.add_theme_constant_override("separation", 10)
	jv.add_child(jpw_row)
	var jpw_lbl := Label.new()
	jpw_lbl.text = "PASSWORD:"
	jpw_lbl.custom_minimum_size = Vector2(120, 0)
	jpw_lbl.add_theme_font_size_override("font_size", 15)
	jpw_row.add_child(jpw_lbl)
	_lj_pw_input = LineEdit.new()
	_lj_pw_input.placeholder_text = "Enter password (if room is locked)"
	_lj_pw_input.secret = true
	_lj_pw_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lj_pw_input.custom_minimum_size = Vector2(0, 40)
	_lj_pw_input.add_theme_font_size_override("font_size", 15)
	jpw_row.add_child(_lj_pw_input)

	var jscroll := ScrollContainer.new()
	jscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	jscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	jv.add_child(jscroll)

	_lj_list_box = VBoxContainer.new()
	_lj_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lj_list_box.add_theme_constant_override("separation", 10)
	jscroll.add_child(_lj_list_box)

	var j_back := _make_arcade_button("BACK", Color(0.95, 0.38, 0.36), 50.0, 18)
	j_back.pressed.connect(func():
		_is_joining_lan = false
		NetworkManager.stop_lan_discovery()
		_local_join_overlay.visible = false
		_open_local_mode_overlay()
	)
	jv.add_child(j_back)

	NetworkManager.lan_servers_updated.connect(_refresh_local_join_list)
	NetworkManager.connection_succeeded.connect(func():
		if _is_joining_lan:
			_is_joining_lan = false
			NetworkManager.stop_lan_discovery()
			_local_join_overlay.visible = false
			_transition_to(NetworkManager.go_to_lobby)
	)
	NetworkManager.connection_failed.connect(func(reason: String):
		if _is_joining_lan and is_instance_valid(_lj_status_lbl):
			_is_joining_lan = false
			_lj_status_lbl.text = "Failed: " + reason
	)


func _close_local_mode_overlay() -> void:
	if is_instance_valid(_local_mode_demo_preview) and _local_mode_demo_preview.has_method("stop_demo"):
		_local_mode_demo_preview.call("stop_demo")
	if is_instance_valid(_local_mode_overlay):
		_local_mode_overlay.visible = false


func _open_local_mode_overlay() -> void:
	if is_instance_valid(_local_mode_demo_preview) and _local_mode_demo_preview.has_method("start_demo"):
		_local_mode_demo_preview.call("start_demo")
	UIStyle.animate_overlay_pop_in(_local_mode_overlay, _get_overlay_card(_local_mode_overlay))


func _refresh_bot_stepper_buttons() -> void:
	var max_b: int = NetworkManager.MAX_BOTS
	if is_instance_valid(_ms_bot_minus_btn):
		var dis_m: bool = NetworkManager.bot_count <= 1
		_ms_bot_minus_btn.disabled = dis_m
		_ms_bot_minus_btn.modulate.a = 0.42 if dis_m else 1.0
	if is_instance_valid(_ms_bot_plus_btn):
		var dis_p: bool = NetworkManager.bot_count >= max_b
		_ms_bot_plus_btn.disabled = dis_p
		_ms_bot_plus_btn.modulate.a = 0.42 if dis_p else 1.0
	if is_instance_valid(_test_bot_minus_btn):
		var dis_tm: bool = NetworkManager.test_bot_count <= 1
		_test_bot_minus_btn.disabled = dis_tm
		_test_bot_minus_btn.modulate.a = 0.42 if dis_tm else 1.0
	if is_instance_valid(_test_bot_plus_btn):
		var dis_tp: bool = NetworkManager.test_bot_count >= max_b
		_test_bot_plus_btn.disabled = dis_tp
		_test_bot_plus_btn.modulate.a = 0.42 if dis_tp else 1.0
	var max_lh: int = NetworkManager.get_max_bots_allowed()
	if is_instance_valid(_lh_bot_minus_btn):
		var dis_lm: bool = NetworkManager.bot_count <= 0
		_lh_bot_minus_btn.disabled = dis_lm
		_lh_bot_minus_btn.modulate.a = 0.42 if dis_lm else 1.0
	if is_instance_valid(_lh_bot_plus_btn):
		var dis_lp: bool = NetworkManager.bot_count >= max_lh
		_lh_bot_plus_btn.disabled = dis_lp
		_lh_bot_plus_btn.modulate.a = 0.42 if dis_lp else 1.0


func _open_local_host() -> void:
	NetworkManager.bot_count = 0
	if is_instance_valid(_lh_room_input):
		if NetworkManager.local_room_name.strip_edges().is_empty() or NetworkManager.local_room_name == "Hotspot Arena":
			NetworkManager.local_room_name = NetworkManager.get_default_room_name()
		_lh_room_input.text = NetworkManager.local_room_name
	if is_instance_valid(_lh_pw_input):
		_lh_pw_input.text = NetworkManager.room_password
	if is_instance_valid(_lh_adv_overlay):
		_lh_adv_overlay.visible = false
	_refresh_local_host_labels()
	_local_host_overlay.visible = true


func _refresh_local_host_labels() -> void:
	if is_instance_valid(_lh_max_lbl):
		NetworkManager.max_room_players = clampi(NetworkManager.max_room_players, 2, NetworkManager.MAX_TOTAL_PLAYERS)
		_lh_max_lbl.text = "%d Players" % NetworkManager.max_room_players
	if is_instance_valid(_lh_mode_btn):
		_lh_mode_btn.text = NetworkManager.MODE_NAMES[clampi(NetworkManager.match_mode, 0, NetworkManager.MODE_NAMES.size() - 1)]
	if is_instance_valid(_lh_team_row):
		_lh_team_row.visible = NetworkManager.is_team_mode()
	if is_instance_valid(_lh_team_lbl):
		_lh_team_lbl.text = "%d Teams" % NetworkManager.team_count
	if is_instance_valid(_lh_bot_lbl):
		NetworkManager.bot_count = clampi(NetworkManager.bot_count, 0, maxi(0, NetworkManager.max_room_players - 1))
		_lh_bot_lbl.text = "%d Bots" % NetworkManager.bot_count
	_refresh_bot_stepper_buttons()
	if is_instance_valid(_lh_bot_plus_btn):
		_lh_bot_plus_btn.disabled = (NetworkManager.bot_count >= maxi(0, NetworkManager.max_room_players - 1))
	NetworkManager.match_duration_minutes = NetworkManager.snap_match_minutes(NetworkManager.match_duration_minutes)
	_sync_match_timer_sliders()
	if is_instance_valid(_lh_timer_lbl):
		_lh_timer_lbl.text = "%d MIN" % NetworkManager.match_duration_minutes
	if is_instance_valid(_lh_jet_slider):
		_lh_jet_slider.value = NetworkManager.jet_speed_scale
	if is_instance_valid(_lh_jet_lbl):
		_lh_jet_lbl.text = "%.2fx" % NetworkManager.jet_speed_scale
	if is_instance_valid(_lh_grav_slider):
		_lh_grav_slider.value = NetworkManager.gravity_scale
	if is_instance_valid(_lh_grav_lbl):
		_lh_grav_lbl.text = "%.2fx" % NetworkManager.gravity_scale
	if is_instance_valid(_lh_guns_row):
		_lh_guns_row.visible = (not NetworkManager.is_agent_clash_mode()) and (not NetworkManager.is_chase_mode()) and (not NetworkManager.is_gun_master_mode())
	_refresh_restricted_guns_label()
	if is_instance_valid(_lh_map_btn):
		_lh_map_btn.text = "MAP: %s" % NetworkManager.MAP_NAMES[clampi(NetworkManager.selected_map_id, 0, NetworkManager.MAP_NAMES.size() - 1)]
	if is_instance_valid(_lh_gas_chk):
		_lh_gas_chk.visible = true
		_lh_gas_chk.button_pressed = NetworkManager.unlimited_jetpack
	if is_instance_valid(_lh_wep_mode_row):
		_lh_wep_mode_row.visible = (not NetworkManager.is_agent_clash_mode()) and (not NetworkManager.is_chase_mode()) and (not NetworkManager.is_gun_master_mode())
	if is_instance_valid(_lh_loadout_btn):
		var lo_on: bool = (not NetworkManager.random_guns_mode) and (not NetworkManager.economy_mode)
		UIStyle.style_layer_button(_lh_loadout_btn, "blue" if lo_on else "dark", "", 12, 8)
		_lh_loadout_btn.modulate = Color(0.88, 0.98, 1.0) if lo_on else Color(0.75, 0.82, 0.90)
	if is_instance_valid(_lh_random_guns_btn):
		var rg_on: bool = NetworkManager.random_guns_mode
		UIStyle.style_layer_button(_lh_random_guns_btn, "gold" if rg_on else "dark", "", 12, 8)
		_lh_random_guns_btn.modulate = Color(1.0, 0.96, 0.85) if rg_on else Color(0.75, 0.82, 0.90)
	if is_instance_valid(_lh_economy_btn):
		var ec_on: bool = NetworkManager.economy_mode
		UIStyle.style_layer_button(_lh_economy_btn, "green" if ec_on else "dark", "", 12, 8)
		_lh_economy_btn.modulate = Color(0.88, 1.0, 0.92) if ec_on else Color(0.75, 0.82, 0.90)
	if is_instance_valid(_lh_chase_mode_row):
		_lh_chase_mode_row.visible = NetworkManager.is_chase_mode()
		_refresh_chase_variant_buttons()


func _populate_chase_variant_row(row: HBoxContainer) -> Array[Button]:
	var make_card := func(title: String, is_elim_btn: bool) -> Button:
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 48)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.focus_mode = Control.FOCUS_NONE
		var vb := VBoxContainer.new()
		vb.set_anchors_preset(Control.PRESET_FULL_RECT)
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(vb)

		var tl := Label.new()
		tl.text = title
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		tl.add_theme_font_size_override("font_size", 16)
		tl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		tl.add_theme_constant_override("outline_size", 3)
		vb.add_child(tl)

		b.set_meta("title_lbl", tl)
		b.pressed.connect(func():
			SettingsManager.play_ui_click()
			NetworkManager.chase_elimination = is_elim_btn
			_refresh_chase_variant_buttons()
		)
		row.add_child(b)
		return b

	var elim_b: Button = make_card.call("ELIMINATION CHASE", true)
	var tag_b: Button = make_card.call("TAG MATCH", false)
	return [elim_b, tag_b]


func _sync_match_timer_sliders() -> void:
	var ms_opts: Array[int] = NetworkManager.get_active_timer_options(1 if _ms_for_chase else 0)
	var ms_mins: int = NetworkManager.snap_match_minutes(NetworkManager.match_duration_minutes, 1 if _ms_for_chase else 0)
	if is_instance_valid(_match_settings_overlay) and _match_settings_overlay.visible:
		NetworkManager.match_duration_minutes = ms_mins
	if is_instance_valid(_ms_timer_slider):
		_ms_timer_slider.min_value = 0
		_ms_timer_slider.max_value = ms_opts.size() - 1
		_ms_timer_slider.step = 1
		_ms_timer_slider.set_value_no_signal(maxi(0, ms_opts.find(ms_mins)))
	if is_instance_valid(_ms_timer_val_lbl):
		_ms_timer_val_lbl.text = "%d MIN" % ms_mins

	var lh_opts: Array[int] = NetworkManager.get_active_timer_options()
	var lh_mins: int = NetworkManager.snap_match_minutes(NetworkManager.match_duration_minutes)
	if is_instance_valid(_local_host_overlay) and _local_host_overlay.visible:
		NetworkManager.match_duration_minutes = lh_mins
	if is_instance_valid(_lh_timer_slider):
		_lh_timer_slider.min_value = 0
		_lh_timer_slider.max_value = lh_opts.size() - 1
		_lh_timer_slider.step = 1
		_lh_timer_slider.set_value_no_signal(maxi(0, lh_opts.find(lh_mins)))
	if is_instance_valid(_lh_timer_lbl):
		_lh_timer_lbl.text = "%d MIN" % lh_mins


func _refresh_chase_variant_buttons() -> void:
	_sync_match_timer_sliders()
	var is_elim: bool = NetworkManager.chase_elimination
	var pairs := [
		[_ms_chase_elim_btn, _ms_chase_tag_btn],
		[_lh_chase_elim_btn, _lh_chase_tag_btn]
	]
	for pair in pairs:
		var eb: Button = pair[0] as Button
		var tb: Button = pair[1] as Button
		if is_instance_valid(eb):
			UIStyle.style_card_button(eb, "gold" if is_elim else "dark", 12, 6, true)
			eb.modulate = Color.WHITE if is_elim else Color(0.66, 0.72, 0.80, 0.90)
			var etl: Label = eb.get_meta("title_lbl") as Label
			if is_instance_valid(etl):
				etl.modulate = Color(1.0, 0.86, 0.30) if is_elim else Color(0.75, 0.80, 0.88)
		if is_instance_valid(tb):
			UIStyle.style_card_button(tb, "sky" if not is_elim else "dark", 12, 6, true)
			tb.modulate = Color.WHITE if not is_elim else Color(0.66, 0.72, 0.80, 0.90)
			var ttl: Label = tb.get_meta("title_lbl") as Label
			if is_instance_valid(ttl):
				ttl.modulate = Color(0.38, 0.96, 1.0) if not is_elim else Color(0.75, 0.80, 0.88)
	if is_instance_valid(_lh_map_btn):
		_lh_map_btn.text = "MAP: %s" % NetworkManager.MAP_NAMES[clampi(NetworkManager.selected_map_id, 0, NetworkManager.MAP_NAMES.size() - 1)]


func _open_local_join() -> void:
	_is_joining_lan = false
	if is_instance_valid(_lj_status_lbl):
		_lj_status_lbl.text = "Searching for nearby Wi-Fi rooms..."
	NetworkManager.start_lan_discovery()
	_refresh_local_join_list(NetworkManager.discovered_servers.values())
	_local_join_overlay.visible = true


func _refresh_local_join_list(servers: Array) -> void:
	if not is_instance_valid(_lj_list_box):
		return
	for c in _lj_list_box.get_children():
		c.queue_free()
	if servers.is_empty():
		var empty_lbl := Label.new()
		empty_lbl.text = "No local servers found yet..."
		empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_lbl.add_theme_font_size_override("font_size", 16)
		empty_lbl.modulate = Color(0.7, 0.78, 0.88)
		_lj_list_box.add_child(empty_lbl)
		return
	for srv in servers:
		var ip: String = str(srv.get("ip", ""))
		var room: String = str(srv.get("room", "Hotspot Arena"))
		var count: int = int(srv.get("players", 1))
		var max_p: int = int(srv.get("max", NetworkManager.max_room_players))
		var map_n: String = str(srv.get("map", "Bunker Base"))
		var mode_n: String = str(srv.get("mode", "Free-For-All"))
		var has_pw: bool = bool(srv.get("has_pw", false))
		var lock_tag: String = "🔒 " if has_pw else ""
		var btn := _make_arcade_button("JOIN  %s%s  •  %s [%s]  (%d/%d)" % [lock_tag, room, map_n, mode_n, count, max_p], Color(0.30, 0.82, 1.0), 54.0, 17, Color(0.10, 0.22, 0.36, 0.96))
		btn.pressed.connect(func():
			NetworkManager.join_room_password = _lj_pw_input.text.strip_edges() if is_instance_valid(_lj_pw_input) else ""
			if has_pw and NetworkManager.join_room_password.is_empty():
				if is_instance_valid(_lj_status_lbl):
					_lj_status_lbl.text = "Room '%s' requires a password! Enter it above first." % room
				return
			_is_joining_lan = true
			if is_instance_valid(_lj_status_lbl):
				_lj_status_lbl.text = "Joining %s..." % room
			NetworkManager.join_game(ip)
		)
		_lj_list_box.add_child(btn)


# --- COIN SYSTEM & GUN SKIN SHOP ---

func _build_gun_shop_overlay() -> void:
	_shop_overlay = ColorRect.new()
	_shop_overlay.color = Color(0.02, 0.04, 0.08, 0.86)
	_shop_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shop_overlay.visible = false
	add_child(_shop_overlay)

	var mc := MarginContainer.new()
	mc.set_anchors_preset(Control.PRESET_FULL_RECT)
	mc.add_theme_constant_override("margin_left", 36)
	mc.add_theme_constant_override("margin_right", 36)
	mc.add_theme_constant_override("margin_top", 24)
	mc.add_theme_constant_override("margin_bottom", 24)
	_shop_overlay.add_child(mc)

	_shop_card = PanelContainer.new()
	_shop_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shop_card.clip_contents = true
	_shop_card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 16, 14))
	mc.add_child(_shop_card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	_shop_card.add_child(root_v)

	# Header Row
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_v.add_child(hdr)

	var title := Label.new()
	title.text = "SHOP  •  HAIR, HATS, FACES, GLASSES & WEAPONS"
	title.add_theme_font_size_override("font_size", 18)
	title.modulate = Color(1.0, 0.86, 0.28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title)

	_shop_coin_lbl = _add_coin_icon_label(hdr, ProfileManager.format_coins(ProfileManager.coins), 22, 19, Color(1.0, 0.90, 0.30), false)

	var shop_get_coins := _make_arcade_button("+ NC", Color(0.36, 0.98, 0.56), 34.0, 14, Color(0.09, 0.30, 0.16, 0.96))
	shop_get_coins.custom_minimum_size = Vector2(104, 34)
	shop_get_coins.pressed.connect(func(): _open_coin_shop(_shop_overlay))
	hdr.add_child(shop_get_coins)

	var close_btn := _make_arcade_button("CLOSE", Color(0.92, 0.34, 0.34), 38.0, 15, Color(0.26, 0.08, 0.10, 0.96))
	close_btn.custom_minimum_size = Vector2(105, 38)
	close_btn.pressed.connect(func():
		_shop_overlay.visible = false
		_hub_container.visible = true
		_update_new_item_badges()
	)
	hdr.add_child(close_btn)

	# Category Tab Bar inside Shop (Hats | Hair | Glasses & Masks | Weapons)
	var cat_bar := HBoxContainer.new()
	cat_bar.add_theme_constant_override("separation", 8)
	root_v.add_child(cat_bar)
	_shop_tab_btns.clear()
	var hat_cnt: int = ProfileManager.get_gear_shop_items("hats").size()
	var hair_cnt: int = ProfileManager.get_gear_shop_items("hairs").size()
	var face_cnt: int = ProfileManager.get_gear_shop_items("faces").size()
	for tdef in [
		{"key": "hairs",    "label": "HAIR (%d)" % hair_cnt,  "col": Color(0.45, 0.92, 1.0)},
		{"key": "hats",     "label": "HATS (%d)" % hat_cnt,   "col": Color(1.0, 0.82, 0.25)},
		{"key": "faces",    "label": "FACES (%d)" % face_cnt, "col": Color(0.45, 0.96, 0.58)},
		{"key": "face_acc", "label": "GLASSES & MASKS",       "col": Color(0.76, 0.56, 1.0)},
		{"key": "weapons",  "label": "WEAPONS",               "col": Color(1.0, 0.58, 0.28)},
	]:
		var tk: String = str(tdef["key"])
		var tbtn := _make_arcade_button(str(tdef["label"]), tdef["col"] as Color, 34.0, 14, Color(0.08, 0.11, 0.18, 0.96))
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.pressed.connect(func(): _switch_shop_tab(tk))
		cat_bar.add_child(tbtn)
		_shop_tab_btns[tk] = tbtn

	# Body Split A: Weapons (existing)
	var body_h := HBoxContainer.new()
	_shop_weapons_body = body_h
	body_h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body_h.add_theme_constant_override("separation", 14)
	root_v.add_child(body_h)

	var left_scroll := ScrollContainer.new()
	left_scroll.custom_minimum_size = Vector2(250, 0)
	left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_h.add_child(left_scroll)

	var left_vb := VBoxContainer.new()
	left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_vb.add_theme_constant_override("separation", 6)
	left_scroll.add_child(left_vb)

	_shop_gun_btns.clear()
	var shop_groups: Array[Dictionary] = WeaponData.get_weapon_category_groups(ProfileManager.SHOP_WEAPON_IDS)
	for g_idx in range(shop_groups.size()):
		var grp: Dictionary = shop_groups[g_idx]
		var cat_lbl := Label.new()
		cat_lbl.text = str(grp["label"])
		cat_lbl.add_theme_font_size_override("font_size", 11)
		cat_lbl.modulate = grp["color"] as Color
		if g_idx > 0:
			var pad := MarginContainer.new()
			pad.add_theme_constant_override("margin_top", 6)
			pad.add_child(cat_lbl)
			left_vb.add_child(pad)
		else:
			left_vb.add_child(cat_lbl)
		for wid_v in (grp["ids"] as Array):
			var wid: int = int(wid_v)
			var wd := WeaponData.get_weapon(wid, 0, 0)
			var gbtn := Button.new()
			gbtn.custom_minimum_size = Vector2(0, 44)
			gbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			gbtn.alignment = HORIZONTAL_ALIGNMENT_LEFT
			gbtn.text = "  %s" % wd.display_name
			gbtn.icon = WeaponData.get_weapon_atlas_texture(wid, ProfileManager.get_equipped_gun_skin_row(wid))
			gbtn.expand_icon = true
			gbtn.add_theme_font_size_override("font_size", 15)
			gbtn.pressed.connect(func(): _select_shop_weapon(wid))
			left_vb.add_child(gbtn)
			_shop_gun_btns[wid] = gbtn

	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 10)
	body_h.add_child(right_v)

	# Preview & Weapon Stats Box
	_shop_prev_panel = PanelContainer.new()
	_shop_prev_panel.custom_minimum_size = Vector2(0, 172)
	_shop_prev_panel.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("sky", Color.WHITE, 12, 10))
	right_v.add_child(_shop_prev_panel)

	var prev_split := HBoxContainer.new()
	prev_split.add_theme_constant_override("separation", 14)
	_shop_prev_panel.add_child(prev_split)

	var prev_vb := VBoxContainer.new()
	prev_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prev_vb.size_flags_stretch_ratio = 1.05
	prev_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	prev_vb.add_theme_constant_override("separation", 4)
	prev_split.add_child(prev_vb)

	_shop_gun_title = Label.new()
	_shop_gun_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_gun_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_gun_title.clip_text = true
	_shop_gun_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_shop_gun_title.add_theme_font_size_override("font_size", 16)
	_shop_gun_title.modulate = Color(1.0, 0.92, 0.42)
	prev_vb.add_child(_shop_gun_title)

	_shop_gun_preview = TextureRect.new()
	_shop_gun_preview.custom_minimum_size = Vector2(220, 82)
	_shop_gun_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shop_gun_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	prev_vb.add_child(_shop_gun_preview)

	_shop_gun_desc_lbl = Label.new()
	_shop_gun_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_gun_desc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_gun_desc_lbl.custom_minimum_size = Vector2(0, 32)
	_shop_gun_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_gun_desc_lbl.max_lines_visible = 2
	_shop_gun_desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_shop_gun_desc_lbl.add_theme_font_size_override("font_size", 11)
	_shop_gun_desc_lbl.modulate = Color(0.72, 0.84, 0.96)
	prev_vb.add_child(_shop_gun_desc_lbl)

	var vsep := VSeparator.new()
	vsep.modulate = Color(0.35, 0.55, 0.85, 0.45)
	prev_split.add_child(vsep)

	_shop_stats_box = VBoxContainer.new()
	_shop_stats_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_stats_box.size_flags_stretch_ratio = 0.95
	_shop_stats_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_shop_stats_box.add_theme_constant_override("separation", 6)
	prev_split.add_child(_shop_stats_box)

	# Skin Cards Grid
	var skin_scroll := ScrollContainer.new()
	skin_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skin_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	skin_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_v.add_child(skin_scroll)

	_shop_skin_grid = GridContainer.new()
	_shop_skin_grid.columns = 2
	_shop_skin_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_skin_grid.add_theme_constant_override("h_separation", 10)
	_shop_skin_grid.add_theme_constant_override("v_separation", 10)
	skin_scroll.add_child(_shop_skin_grid)

	_shop_status_lbl = Label.new()
	_shop_status_lbl.text = "Select a weapon on the left and buy or equip skins!"
	_shop_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_status_lbl.add_theme_font_size_override("font_size", 14)
	_shop_status_lbl.modulate = Color(0.75, 0.86, 0.98)
	right_v.add_child(_shop_status_lbl)

	# Body Split B: Hats / Hair / Glasses & Masks
	var gear_body := HBoxContainer.new()
	gear_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gear_body.add_theme_constant_override("separation", 14)
	gear_body.visible = false
	root_v.add_child(gear_body)
	_shop_gear_body = gear_body

	var gear_left := PanelContainer.new()
	gear_left.custom_minimum_size = Vector2(260, 0)
	gear_left.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("sky", Color.WHITE, 14, 12))
	gear_body.add_child(gear_left)

	var gear_lvb := VBoxContainer.new()
	gear_lvb.add_theme_constant_override("separation", 8)
	gear_left.add_child(gear_lvb)

	_shop_gear_preview_lbl = Label.new()
	_shop_gear_preview_lbl.text = "TRY-ON PREVIEW"
	_shop_gear_preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_gear_preview_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_shop_gear_preview_lbl.add_theme_font_size_override("font_size", 15)
	_shop_gear_preview_lbl.modulate = Color(1.0, 0.90, 0.35)
	gear_lvb.add_child(_shop_gear_preview_lbl)

	var prev_stage := Control.new()
	prev_stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	prev_stage.clip_contents = true
	gear_lvb.add_child(prev_stage)

	var rig_holder := Control.new()
	rig_holder.set_anchors_preset(Control.PRESET_CENTER)
	prev_stage.add_child(rig_holder)

	_shop_gear_rig = ModularCharacter.new()
	_shop_gear_rig.z_index = 10
	_shop_gear_rig.scale = Vector2(2.6, 2.6)
	_shop_gear_rig.position = Vector2(0, 12)
	rig_holder.add_child(_shop_gear_rig)

	var action_slot := Control.new()
	action_slot.custom_minimum_size = Vector2(0, 38)
	action_slot.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gear_lvb.add_child(action_slot)

	_shop_gear_action_btn = Button.new()
	_shop_gear_action_btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shop_gear_action_btn.add_theme_font_size_override("font_size", 14)
	_shop_gear_action_btn.visible = false
	_shop_gear_action_btn.pressed.connect(func():
		if not _shop_gear_preview_item.is_empty():
			_on_gear_shop_item_action(_shop_gear_preview_item.duplicate())
	)
	action_slot.add_child(_shop_gear_action_btn)

	var unequip_btn := _make_arcade_button("UNEQUIP SLOT", Color(0.95, 0.45, 0.40), 34.0, 13, Color(0.24, 0.08, 0.10, 0.95))
	unequip_btn.pressed.connect(func():
		if _shop_active_tab == "face_acc":
			ProfileManager.unequip_gear_shop_slot("face_acc_id")
			ProfileManager.unequip_gear_shop_slot("mask_id")
		elif _shop_active_tab == "faces":
			ProfileManager.unequip_gear_shop_slot("skin_id")
		else:
			ProfileManager.unequip_gear_shop_slot("head_id")
		_shop_gear_preview_item = {}
		_refresh_gear_shop()
		if is_instance_valid(_preview):
			_preview.refresh_from_profile()
		_update_loadout_label()
		if is_instance_valid(_shop_gear_status_lbl):
			_shop_gear_status_lbl.text = "Unequipped %s." % ("Glasses & Masks" if _shop_active_tab == "face_acc" else ("Face (Default Restored)" if _shop_active_tab == "faces" else "Hat/Hair"))
			_shop_gear_status_lbl.modulate = Color(1.0, 0.85, 0.40)
	)
	gear_lvb.add_child(unequip_btn)

	var gear_right := VBoxContainer.new()
	gear_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gear_right.add_theme_constant_override("separation", 8)
	gear_body.add_child(gear_right)

	var gear_scroll := ScrollContainer.new()
	gear_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gear_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gear_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	gear_right.add_child(gear_scroll)

	_shop_gear_grid = GridContainer.new()
	_shop_gear_grid.columns = 3
	_shop_gear_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_gear_grid.add_theme_constant_override("h_separation", 10)
	_shop_gear_grid.add_theme_constant_override("v_separation", 10)
	gear_scroll.add_child(_shop_gear_grid)

	_shop_gear_empty_lbl = Label.new()
	_shop_gear_empty_lbl.text = "NO ITEMS"
	_shop_gear_empty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_gear_empty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_shop_gear_empty_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_gear_empty_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shop_gear_empty_lbl.add_theme_font_size_override("font_size", 24)
	_shop_gear_empty_lbl.modulate = Color(0.65, 0.72, 0.82, 0.85)
	_shop_gear_empty_lbl.visible = false
	gear_right.add_child(_shop_gear_empty_lbl)

	_shop_gear_status_lbl = Label.new()
	_shop_gear_status_lbl.text = "Click an item to preview on your character, or Buy / Equip!"
	_shop_gear_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_gear_status_lbl.add_theme_font_size_override("font_size", 14)
	_shop_gear_status_lbl.modulate = Color(0.75, 0.86, 0.98)
	gear_right.add_child(_shop_gear_status_lbl)


func _open_gun_shop() -> void:
	_hub_container.visible = false
	_shop_overlay.visible = true
	_shop_active_tab = "hairs"
	_shop_gear_original_slots = {
		"head_id": ProfileManager.head_id,
		"face_acc_id": ProfileManager.face_acc_id,
		"mask_id": ProfileManager.mask_id
	}
	if is_instance_valid(_shop_coin_lbl):
		_shop_coin_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
	_switch_shop_tab(_shop_active_tab)


func _switch_shop_tab(tab_key: String) -> void:
	_shop_active_tab = tab_key
	_shop_gear_preview_item = {}
	for k in _shop_tab_btns.keys():
		var b: Button = _shop_tab_btns[k] as Button
		if is_instance_valid(b):
			UIStyle.style_card_button(b, "gold" if str(k) == tab_key else "blue", 10, 6, true)
	var is_weapons := (tab_key == "weapons")
	if is_instance_valid(_shop_weapons_body):
		_shop_weapons_body.visible = is_weapons
	if is_instance_valid(_shop_gear_body):
		_shop_gear_body.visible = not is_weapons
	if is_weapons:
		_select_shop_weapon(_shop_selected_weapon_id, false)
	else:
		_refresh_gear_shop()


func _get_gear_shop_icon(slot: String, part_id: int) -> Texture2D:
	var cache_key := "%s_%d" % [slot, part_id]
	if _shop_gear_icon_cache.has(cache_key):
		return _shop_gear_icon_cache[cache_key] as Texture2D
	var path := ModularCharacter.get_face_acc_texture_path(part_id) if (slot == "face_acc_id" or slot == "mask_id") else (ModularCharacter.get_part_texture_path("skin", part_id) if slot == "skin_id" else ModularCharacter.get_part_texture_path("head", part_id))
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return tex
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var fw: int = img.get_width() / ModularCharacter.SHEET_FRAMES if img.get_width() >= img.get_height() * 4 else img.get_width()
	var f0 := img.get_region(Rect2i(0, 0, maxi(1, fw), img.get_height()))
	var used := f0.get_used_rect()
	var out_tex: Texture2D = ImageTexture.create_from_image(f0.get_region(used)) if (used.size.x > 0 and used.size.y > 0) else tex
	_shop_gear_icon_cache[cache_key] = out_tex
	return out_tex


func _refresh_gear_shop() -> void:
	if is_instance_valid(_shop_coin_lbl):
		_shop_coin_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
	if is_instance_valid(_coin_pill_lbl):
		_coin_pill_lbl.text = ProfileManager.format_coins(ProfileManager.coins)

	if is_instance_valid(_shop_gear_rig):
		var cfg: Dictionary = ProfileManager.to_dict()
		if not ProfileManager.is_using_custom_dummy():
			var dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[clampi(ProfileManager.dummy_id, 0, ProfileManager.CUSTOM_DUMMIES.size() - 1)]
			var saved: Dictionary = ProfileManager.custom_dummy_appearance
			var base_part: int = int(dm.get("part_id", 3))
			cfg["skin_id"] = int(saved.get("skin_id", dm.get("skin_id", base_part)))
			cfg["head_id"] = int(saved.get("head_id", dm.get("head_id", base_part)))
			cfg["torso_id"] = int(saved.get("torso_id", dm.get("torso_id", base_part)))
			cfg["legs_id"] = int(saved.get("legs_id", dm.get("legs_id", base_part)))
			cfg["hands_id"] = int(saved.get("hands_id", dm.get("hands_id", base_part)))
			cfg["accessories_id"] = int(saved.get("accessories_id", dm.get("accessories_id", base_part)))
			cfg["face_acc_id"] = int(saved.get("face_acc_id", -1))
			cfg["mask_id"] = int(saved.get("mask_id", -1))
			cfg["shirt_color"] = saved.get("shirt_color", dm.get("shirt", Color.WHITE))
			cfg["pants_color"] = saved.get("pants_color", dm.get("pants", Color.WHITE))
			cfg["skin_color"] = saved.get("skin_color", dm.get("skin", Color.WHITE))
			cfg["helmet_color"] = saved.get("helmet_color", dm.get("helmet", Color.WHITE))
			cfg["gear_color"] = saved.get("gear_color", dm.get("gear", Color.WHITE))
		if not _shop_gear_preview_item.is_empty():
			cfg[str(_shop_gear_preview_item["slot"])] = int(_shop_gear_preview_item["part_id"])
		_shop_gear_rig.apply_loadout(cfg)
		_shop_gear_rig.set_sync_frame(0, false)
		_shop_gear_rig.apply_weapon_arm_pose("none", 0.0, true, 0.0, -1.0)
	if is_instance_valid(_shop_gear_preview_lbl):
		_shop_gear_preview_lbl.text = str(_shop_gear_preview_item.get("name", "CURRENT CHARACTER")) if not _shop_gear_preview_item.is_empty() else "CURRENT CHARACTER"
	if is_instance_valid(_shop_gear_action_btn):
		if _shop_gear_preview_item.is_empty():
			_shop_gear_action_btn.visible = false
		else:
			_shop_gear_action_btn.visible = true
			_configure_gear_shop_action_button(_shop_gear_action_btn, _shop_gear_preview_item)

	if not is_instance_valid(_shop_gear_grid):
		return
	for ch in _shop_gear_grid.get_children():
		ch.queue_free()

	var items := ProfileManager.get_gear_shop_items(_shop_active_tab)
	var is_empty: bool = items.is_empty()
	if is_instance_valid(_shop_gear_empty_lbl):
		_shop_gear_empty_lbl.visible = is_empty
	if _shop_gear_grid.get_parent() is Control:
		(_shop_gear_grid.get_parent() as Control).visible = not is_empty
	for item in items:
		var ckey: String = str(item["key"])
		var slot: String = str(item["slot"])
		var pid: int = int(item["part_id"])
		var price: int = int(item["price"])
		var badge_col: Color = item["color"] as Color
		var owned: bool = ProfileManager.owns_cosmetic(ckey)
		var equipped: bool = owned and (int(ProfileManager.get(slot)) == pid)

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.custom_minimum_size = Vector2(0, 128)
		card.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox("green" if equipped else _variant_for_color(badge_col), 14, 10))
		var item_copy: Dictionary = item.duplicate()
		card.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				var item_slot: String = str(item_copy["slot"])
				var item_part_id: int = int(item_copy["part_id"])
				var already_equipped: bool = ProfileManager.owns_cosmetic(str(item_copy["key"])) and int(ProfileManager.get(item_slot)) == item_part_id
				var original_part_id: int = int(_shop_gear_original_slots.get(item_slot, item_part_id))
				if already_equipped and item_part_id != original_part_id:
					_on_gear_shop_item_action(item_copy)
				elif str(_shop_gear_preview_item.get("key", "")) == str(item_copy["key"]):
					_shop_gear_preview_item = {}
					_refresh_gear_shop()
				else:
					_shop_gear_preview_item = item_copy
					_refresh_gear_shop()
		)
		_shop_gear_grid.add_child(card)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 4)
		vb.mouse_filter = Control.MOUSE_FILTER_PASS
		card.add_child(vb)

		var ico := TextureRect.new()
		ico.mouse_filter = Control.MOUSE_FILTER_PASS
		ico.texture = _get_gear_shop_icon(slot, pid)
		ico.custom_minimum_size = Vector2(0, 54)
		ico.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ico.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vb.add_child(ico)

		var nm := Label.new()
		nm.mouse_filter = Control.MOUSE_FILTER_PASS
		nm.text = str(item["name"])
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.clip_text = true
		nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nm.add_theme_font_size_override("font_size", 12)
		vb.add_child(nm)

		var act_btn := Button.new()
		act_btn.custom_minimum_size = Vector2(0, 30)
		act_btn.add_theme_font_size_override("font_size", 12)
		_configure_gear_shop_action_button(act_btn, item_copy)
		act_btn.pressed.connect(func():
			_on_gear_shop_item_action(item_copy)
		)
		vb.add_child(act_btn)


func _configure_gear_shop_action_button(btn: Button, item: Dictionary) -> void:
	var ckey: String = str(item["key"])
	var slot: String = str(item["slot"])
	var pid: int = int(item["part_id"])
	var price: int = int(item["price"])
	var owned: bool = ProfileManager.owns_cosmetic(ckey)
	var equipped: bool = owned and (int(ProfileManager.get(slot)) == pid)
	if equipped:
		var original_id: int = int(_shop_gear_original_slots.get(slot, pid))
		if pid != original_id:
			btn.text = "RESTORE"
			btn.disabled = false
			UIStyle.style_card_button(btn, "blue", 10, 6, true)
			btn.modulate = Color.WHITE
		else:
			btn.text = "EQUIPPED"
			btn.disabled = true
			UIStyle.style_card_button(btn, "green", 10, 6, true)
			btn.modulate = Color(0.70, 1.0, 0.80)
	elif owned:
		btn.text = "EQUIP"
		btn.disabled = false
		UIStyle.style_card_button(btn, "blue", 10, 6, true)
		btn.modulate = Color.WHITE
	else:
		btn.text = "BUY  %d NC" % price
		btn.disabled = false
		UIStyle.style_card_button(btn, "gold", 10, 6, true)
		btn.modulate = Color.WHITE


func _on_gear_shop_item_action(item_copy: Dictionary) -> void:
	var ckey: String = str(item_copy["key"])
	var slot: String = str(item_copy["slot"])
	var pid: int = int(item_copy["part_id"])
	var price: int = int(item_copy["price"])
	var owned: bool = ProfileManager.owns_cosmetic(ckey)
	var equipped: bool = owned and (int(ProfileManager.get(slot)) == pid)
	if equipped:
		var original_id: int = int(_shop_gear_original_slots.get(slot, pid))
		if pid == original_id:
			return
		ProfileManager.unequip_gear_shop_slot(slot, original_id)
		_shop_gear_preview_item = {}
		_refresh_gear_shop()
		if is_instance_valid(_preview):
			_preview.refresh_from_profile()
		_update_loadout_label()
		if is_instance_valid(_shop_gear_status_lbl):
			_shop_gear_status_lbl.text = "Restored your original equipment."
			_shop_gear_status_lbl.modulate = Color(0.45, 1.0, 0.65)
		return
	if owned:
		ProfileManager.equip_gear_shop_item(item_copy)
		_shop_gear_preview_item = item_copy
		_refresh_gear_shop()
		if is_instance_valid(_preview):
			_preview.refresh_from_profile()
		_update_loadout_label()
		if is_instance_valid(_shop_gear_status_lbl):
			_shop_gear_status_lbl.text = "Equipped %s!" % str(item_copy["name"])
			_shop_gear_status_lbl.modulate = Color(0.45, 1.0, 0.65)
	elif ProfileManager.buy_gear_shop_item(item_copy):
		_shop_gear_preview_item = item_copy
		_refresh_gear_shop()
		if is_instance_valid(_preview):
			_preview.refresh_from_profile()
		_update_loadout_label()
		if is_instance_valid(_shop_gear_status_lbl):
			_shop_gear_status_lbl.text = "Purchased & equipped %s!" % str(item_copy["name"])
			_shop_gear_status_lbl.modulate = Color(0.45, 1.0, 0.65)
	else:
		if is_instance_valid(_shop_gear_status_lbl):
			_shop_gear_status_lbl.text = "Need %d NC to buy %s!" % [price, str(item_copy["name"])]
			_shop_gear_status_lbl.modulate = Color(1.0, 0.42, 0.38)


func _select_shop_weapon(wid: int, mark_seen: bool = true) -> void:
	_shop_selected_weapon_id = wid
	_shop_preview_skin_key = ProfileManager.get_equipped_gun_skin(wid)
	if mark_seen:
		ProfileManager.mark_weapon_skins_seen(wid)
	for k in _shop_gun_btns:
		var b: Button = _shop_gun_btns[k] as Button
		var is_cur_w: bool = (int(k) == wid)
		UIStyle.style_card_button(b, "gold" if is_cur_w else "blue", 10, 6, true)
		b.modulate = Color.WHITE
	_refresh_shop_skins()


func _refresh_shop_weapon_stats(wd: WeaponData) -> void:
	if not is_instance_valid(_shop_stats_box):
		return
	for c in _shop_stats_box.get_children():
		c.queue_free()
	var total_dmg: float = float(wd.damage * maxi(1, wd.pellet_count))
	var dmg_txt: String = ("%d x%d" % [wd.damage, wd.pellet_count]) if wd.pellet_count > 1 else ("%d" % wd.damage)
	var rof_rps: float = 1.0 / maxf(0.04, wd.fire_interval)
	var rof_txt: String = ("%d-Burst (%.1f/s)" % [wd.burst_count, rof_rps]) if wd.burst_count > 1 else ("%.1f /s" % rof_rps)
	var range_px: float = wd.bullet_range if wd.bullet_range > 0.0 else 1800.0
	var range_txt: String = ("%d px" % int(round(wd.bullet_range))) if wd.bullet_range > 0.0 else "Long"
	var mag_txt: String = "%d  •  %.2fs" % [wd.mag_size, wd.reload_time]
	var acc_ratio: float = clampf(1.0 - (wd.spread_deg / 12.0), 0.12, 1.0)
	var acc_txt: String = "%.1f° spread" % wd.spread_deg

	var rows: Array[Dictionary] = [
		{"lbl": "DAMAGE",     "val": dmg_txt,   "ratio": clampf(total_dmg / 115.0, 0.08, 1.0), "col": Color(1.0, 0.42, 0.32)},
		{"lbl": "FIRE RATE",  "val": rof_txt,   "ratio": clampf(rof_rps / 14.0, 0.08, 1.0),    "col": Color(1.0, 0.80, 0.24)},
		{"lbl": "RANGE",      "val": range_txt, "ratio": clampf(range_px / 2200.0, 0.08, 1.0), "col": Color(0.35, 0.86, 1.0)},
		{"lbl": "MAG / RLD",  "val": mag_txt,   "ratio": clampf(float(wd.mag_size) / 60.0, 0.08, 1.0), "col": Color(0.45, 0.96, 0.58)},
		{"lbl": "ACCURACY",   "val": acc_txt,   "ratio": acc_ratio,                            "col": Color(0.76, 0.56, 1.0)}
	]
	for r in rows:
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		_shop_stats_box.add_child(hb)

		var l := Label.new()
		l.text = str(r["lbl"])
		l.custom_minimum_size = Vector2(76, 0)
		l.add_theme_font_size_override("font_size", 11)
		l.modulate = Color(0.76, 0.84, 0.95)
		hb.add_child(l)

		var pb := ProgressBar.new()
		pb.min_value = 0.0
		pb.max_value = 1.0
		pb.value = float(r["ratio"])
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(0, 10)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var bg_sb := StyleBoxFlat.new()
		bg_sb.bg_color = Color(0.05, 0.07, 0.12, 0.95)
		bg_sb.set_corner_radius_all(4)
		var fill_sb := StyleBoxFlat.new()
		fill_sb.bg_color = r["col"] as Color
		fill_sb.set_corner_radius_all(4)
		pb.add_theme_stylebox_override("background", bg_sb)
		pb.add_theme_stylebox_override("fill", fill_sb)
		hb.add_child(pb)

		var v := Label.new()
		v.text = str(r["val"])
		v.custom_minimum_size = Vector2(96, 0)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.add_theme_font_size_override("font_size", 11)
		v.modulate = (r["col"] as Color).lightened(0.2)
		hb.add_child(v)


func _refresh_shop_skins() -> void:
	if not is_instance_valid(_shop_skin_grid):
		return
	var wid: int = _shop_selected_weapon_id
	var wd := WeaponData.get_weapon(wid, 0, 0)
	var eq_key: String = ProfileManager.get_equipped_gun_skin(wid)
	var prev_key: String = _shop_preview_skin_key if not _shop_preview_skin_key.is_empty() else eq_key
	var prev_def: Dictionary = ProfileManager.get_gun_skin_def(prev_key)
	var state_tag: String = "Equipped" if prev_key == eq_key else "Preview"
	_shop_gun_title.text = "%s  —  %s: %s" % [wd.display_name, state_tag, ProfileManager.get_gun_skin_name(wid, prev_key)]
	_shop_gun_preview.texture = WeaponData.get_weapon_atlas_texture(wid, int(prev_def.get("sheet_row", 0)))
	_shop_gun_preview.modulate = ProfileManager.get_gun_skin_tint(wid, prev_key)
	if _shop_gun_btns.has(wid):
		var sb_btn: Button = _shop_gun_btns[wid] as Button
		if is_instance_valid(sb_btn):
			sb_btn.icon = WeaponData.get_weapon_atlas_texture(wid, ProfileManager.get_equipped_gun_skin_row(wid))
	for gk in _shop_gun_btns:
		var gb: Button = _shop_gun_btns[gk] as Button
		if is_instance_valid(gb):
			UIStyle.set_new_badge_visible(gb, ProfileManager.has_any_new_skin_for_weapon(int(str(gk))), "NewBadge", -6.0, 4.0, 10)
	if is_instance_valid(_shop_gun_desc_lbl):
		var cat_str: String = wd.category if not wd.category.is_empty() else "Weapon"
		_shop_gun_desc_lbl.text = "%s  •  %s" % [cat_str, wd.description] if not wd.description.is_empty() else cat_str
	_refresh_shop_weapon_stats(wd)
	if is_instance_valid(_shop_coin_lbl):
		_shop_coin_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
	if is_instance_valid(_coin_pill_lbl):
		_coin_pill_lbl.text = ProfileManager.format_coins(ProfileManager.coins)

	for c in _shop_skin_grid.get_children():
		c.queue_free()

	var no_skins: bool = ProfileManager.NO_SKIN_WEAPONS.has(wid)
	for sdef in ProfileManager.GUN_SKIN_CATALOG:
		var skey: String = str(sdef["key"])
		if no_skins and skey != "default":
			continue
		var sname: String = ProfileManager.get_gun_skin_name(wid, skey)
		var price: int = ProfileManager.get_gun_skin_price(wid, skey)
		var tint: Color = ProfileManager.get_gun_skin_tint(wid, skey)
		var badge: Color = ProfileManager.get_gun_skin_badge(wid, skey)
		var owned: bool = ProfileManager.owns_gun_skin(wid, skey)
		var equipped: bool = (eq_key == skey)
		var is_previewed: bool = (prev_key == skey)

		var scard := PanelContainer.new()
		scard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scard.custom_minimum_size = Vector2(0, 68)
		scard.clip_contents = true
		scard.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var sk_var: String = "green" if equipped else ("gold" if is_previewed else _variant_for_color(badge))
		scard.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox(sk_var, 18, 12))
		var act_btn_ref: Array = [null]
		scard.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				var ab: Button = act_btn_ref[0] as Button
				if is_instance_valid(ab) and ab.get_global_rect().has_point((ev as InputEventMouseButton).global_position):
					return
				_shop_preview_skin_key = skey
				ProfileManager.mark_gun_skin_used(wid, skey)
				_refresh_shop_skins()
		)
		_shop_skin_grid.add_child(scard)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		scard.add_child(row)

		var icon_tr := TextureRect.new()
		icon_tr.custom_minimum_size = Vector2(68, 36)
		icon_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_tr.mouse_filter = Control.MOUSE_FILTER_PASS
		icon_tr.texture = WeaponData.get_weapon_atlas_texture(wid, int(sdef.get("sheet_row", 0)))
		icon_tr.modulate = tint
		row.add_child(icon_tr)

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.clip_contents = true
		info_v.alignment = BoxContainer.ALIGNMENT_CENTER
		info_v.add_theme_constant_override("separation", 3)
		info_v.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(info_v)

		var nl := Label.new()
		nl.text = sname
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		nl.add_theme_font_size_override("font_size", 13)
		nl.modulate = badge.lightened(0.25)
		nl.mouse_filter = Control.MOUSE_FILTER_PASS
		info_v.add_child(nl)

		var sub_row := HBoxContainer.new()
		sub_row.add_theme_constant_override("separation", 6)
		sub_row.alignment = BoxContainer.ALIGNMENT_BEGIN
		sub_row.mouse_filter = Control.MOUSE_FILTER_PASS
		info_v.add_child(sub_row)

		var is_ach_excl: bool = AchievementManager.is_skin_achievement_exclusive(wid, skey)
		if equipped:
			var pl := Label.new()
			pl.text = "EQUIPPED"
			pl.modulate = Color(0.35, 0.96, 0.55)
			pl.add_theme_font_size_override("font_size", 11)
			pl.mouse_filter = Control.MOUSE_FILTER_PASS
			sub_row.add_child(pl)
		elif owned:
			var pl := Label.new()
			pl.text = "OWNED"
			pl.modulate = Color(0.75, 0.85, 0.96)
			pl.add_theme_font_size_override("font_size", 11)
			pl.mouse_filter = Control.MOUSE_FILTER_PASS
			sub_row.add_child(pl)
		elif is_ach_excl:
			var pl := Label.new()
			pl.text = "ACHIEVEMENT ONLY"
			pl.modulate = Color(1.0, 0.62, 0.98)
			pl.add_theme_font_size_override("font_size", 11)
			pl.mouse_filter = Control.MOUSE_FILTER_PASS
			sub_row.add_child(pl)
		else:
			_add_coin_icon_label(sub_row, ProfileManager.format_coins(price), 14, 11, Color(1.0, 0.84, 0.28), false)

		if skey != "default":
			var tk: String = ProfileManager.get_gun_skin_tier(wid, skey)
			var tc: Color = ProfileManager.get_skin_tier_color(tk)
			var tpill := PanelContainer.new()
			tpill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			tpill.mouse_filter = Control.MOUSE_FILTER_PASS
			var tsb := StyleBoxFlat.new()
			tsb.bg_color = tc.darkened(0.74)
			tsb.border_color = tc
			tsb.set_border_width_all(1)
			tsb.set_corner_radius_all(5)
			tsb.content_margin_left = 6.0
			tsb.content_margin_right = 6.0
			tsb.content_margin_top = 1.0
			tsb.content_margin_bottom = 1.0
			tpill.add_theme_stylebox_override("panel", tsb)
			var tlbl := Label.new()
			tlbl.text = ProfileManager.get_skin_tier_label(tk)
			tlbl.add_theme_font_size_override("font_size", 9)
			tlbl.modulate = tc.lightened(0.18)
			tlbl.mouse_filter = Control.MOUSE_FILTER_PASS
			tpill.add_child(tlbl)
			sub_row.add_child(tpill)

		if ProfileManager.is_gun_skin_new(wid, skey):
			sub_row.add_child(UIStyle.make_inline_new_badge("NEW", 10))

		var act_btn := Button.new()
		act_btn_ref[0] = act_btn
		act_btn.custom_minimum_size = Vector2(102, 42)
		act_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		act_btn.focus_mode = Control.FOCUS_NONE
		if equipped:
			act_btn.text = "ACTIVE"
			act_btn.disabled = true
			UIStyle.style_layer_button(act_btn, "green", "", 10, 6)
			act_btn.add_theme_font_size_override("font_size", 13)
		elif owned:
			act_btn.text = "EQUIP"
			UIStyle.style_layer_button(act_btn, "blue", "", 10, 6)
			act_btn.add_theme_font_size_override("font_size", 13)
			act_btn.pressed.connect(func():
				_shop_preview_skin_key = skey
				ProfileManager.equip_gun_skin(wid, skey)
				if is_instance_valid(_preview):
					_preview.refresh_from_profile()
				_shop_status_lbl.text = "Equipped %s on %s!" % [sname, wd.display_name]
				_shop_status_lbl.modulate = Color(0.45, 1.0, 0.65)
				_refresh_shop_skins()
			)
		elif is_ach_excl:
			act_btn.text = "LOCKED"
			act_btn.disabled = true
			UIStyle.style_layer_button(act_btn, "purple", "", 10, 6)
			act_btn.add_theme_font_size_override("font_size", 13)
			act_btn.tooltip_text = "Unlock via Achievement: %s" % AchievementManager.get_exclusive_skin_achievement_title(wid, skey)
		else:
			act_btn.text = "BUY"
			act_btn.disabled = ProfileManager.coins < price
			UIStyle.style_layer_button(act_btn, "gold" if ProfileManager.coins >= price else "dark", "", 10, 6)
			act_btn.add_theme_font_size_override("font_size", 13)
			act_btn.pressed.connect(func():
				if ProfileManager.buy_gun_skin(wid, skey):
					_shop_preview_skin_key = skey
					if is_instance_valid(_preview):
						_preview.refresh_from_profile()
					_shop_status_lbl.text = "Purchased & equipped %s for %s NC!" % [sname, ProfileManager.format_coins(price)]
					_shop_status_lbl.modulate = Color(0.45, 1.0, 0.65)
					SettingsManager.play_unlocked()
					_refresh_shop_skins()
					var tier_key: String = ProfileManager.get_gun_skin_tier(wid, skey)
					var out_kind: String = "premium_skin" if tier_key == "premium" else ("rare_skin" if tier_key == "rare" else "basic_skin")
					_show_big_win_spotlight([{
						"kind": out_kind,
						"weapon_id": wid,
						"weapon_name": wd.display_name,
						"skin_key": skey,
						"skin_name": sname,
						"skin_tier": tier_key,
						"is_duplicate": false,
						"coins_won": 0,
						"item_value": price,
						"label": "%s — %s" % [wd.display_name, sname],
						"short_label": sname,
						"color": ProfileManager.get_skin_tier_color(tier_key),
					}])
				else:
					_shop_status_lbl.text = "Not enough NC! Need %s NC." % ProfileManager.format_coins(price)
					_shop_status_lbl.modulate = Color(1.0, 0.42, 0.35)
			)
		row.add_child(act_btn)


# ==============================================================================
# DAILY BONUS (+100 COINS) & CRATE OPENING OVERLAY
# ==============================================================================

func _update_crate_badge() -> void:
	if not is_instance_valid(_crate_top_btn):
		return
	var has_free: bool = false if ProfileManager.BETA_RELEASE_MODE else (ProfileManager.can_claim_daily_bonus() or ProfileManager.can_open_free_daily_crate())
	_crate_top_btn.text = "CRATES & DAILY (!)" if has_free else "CRATES & DAILY"
	_crate_top_btn.modulate = Color(1.0, 0.96, 0.68) if has_free else Color.WHITE


func _update_new_item_badges() -> void:
	UIStyle.set_new_badge_visible(_agent_mode_btn, ProfileManager.has_any_new_agent(), "NewBadge", -10.0, 10.0, 12)
	UIStyle.set_new_badge_visible(_top_shop_btn, false if ProfileManager.BETA_RELEASE_MODE else ProfileManager.has_any_new_gun_skin(), "NewBadge", -5.0, 3.0, 10)
	UIStyle.set_new_badge_visible(_customize_btn, ProfileManager.has_any_new_customization(), "NewBadge", -6.0, 4.0, 10)


func _build_crate_overlay() -> void:
	_crate_overlay = ColorRect.new()
	_crate_overlay.z_index = 262
	_crate_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_overlay.color = Color(0.02, 0.03, 0.06, 0.92)
	_crate_overlay.visible = false
	add_child(_crate_overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(960, 560)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 16, 14))
	cc.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	card.add_child(root_v)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_v.add_child(hdr)

	var title := Label.new()
	title.text = "CRATES & DAILY BONUS"
	title.add_theme_font_size_override("font_size", 20)
	title.modulate = Color(1.0, 0.88, 0.30)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title)

	_crate_coin_lbl = _add_coin_icon_label(hdr, ProfileManager.format_coins(ProfileManager.coins), 22, 19, Color(1.0, 0.90, 0.30), false)

	var crate_get_coins := _make_arcade_button("+ NC", Color(0.36, 0.98, 0.56), 34.0, 14, Color(0.09, 0.30, 0.16, 0.96))
	crate_get_coins.custom_minimum_size = Vector2(104, 34)
	crate_get_coins.pressed.connect(func(): _open_coin_shop(_crate_overlay))
	hdr.add_child(crate_get_coins)

	var close_btn := _make_arcade_button("CLOSE", Color(0.92, 0.34, 0.34), 38.0, 15, Color(0.26, 0.08, 0.10, 0.96))
	close_btn.custom_minimum_size = Vector2(105, 38)
	close_btn.pressed.connect(func():
		if _crate_spinning:
			return
		_crate_overlay.visible = false
		_hub_container.visible = true
		_update_crate_badge()
	)
	hdr.add_child(close_btn)

	# Daily Bonus Bar (+100 coins daily)
	var daily_panel := PanelContainer.new()
	daily_panel.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("green", Color.WHITE, 12, 8))
	root_v.add_child(daily_panel)

	var dh := HBoxContainer.new()
	dh.add_theme_constant_override("separation", 12)
	daily_panel.add_child(dh)

	var daily_txt: String = ProfileManager.format_coins(ProfileManager.DAILY_BONUS_COINS)
	var dl := Label.new()
	dl.text = "DAILY LOGIN BONUS  •  Collect +%s FREE NC every day!" % daily_txt
	dl.add_theme_font_size_override("font_size", 16)
	dl.modulate = Color(0.76, 1.0, 0.82)
	dl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dh.add_child(dl)

	_daily_claim_btn = _make_arcade_button("COLLECT +%s" % daily_txt, Color(0.35, 0.98, 0.54), 38.0, 15, Color(0.10, 0.34, 0.18, 0.98))
	_daily_claim_btn.icon = _get_coin_icon()
	_daily_claim_btn.expand_icon = true
	_daily_claim_btn.add_theme_constant_override("icon_max_width", 22)
	_daily_claim_btn.custom_minimum_size = Vector2(226, 38)
	_daily_claim_btn.pressed.connect(func():
		if ProfileManager.claim_daily_bonus():
			SettingsManager.play_ui_purchase()
			var act_ui: Dictionary = _crate_premium_ui if _crate_active_is_premium else _crate_supply_ui
			var sl: Label = act_ui.get("status_lbl") as Label
			if is_instance_valid(sl):
				sl.text = "Collected +%s Daily Bonus NC!" % ProfileManager.format_coins(ProfileManager.DAILY_BONUS_COINS)
				sl.modulate = Color(0.45, 1.0, 0.62)
			_refresh_crate_ui()
	)
	dh.add_child(_daily_claim_btn)

	# Separate Crate Screen Switcher Bar (SUPPLY CRATE | PREMIUM CRATE)
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 12)
	root_v.add_child(tab_row)

	_crate_tab_supply_btn = _make_arcade_button("SUPPLY CRATE", Color(0.36, 0.82, 1.0), 46.0, 17, Color(0.08, 0.18, 0.30, 0.98))
	_crate_tab_supply_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crate_tab_supply_btn.pressed.connect(func():
		if not _crate_spinning:
			_select_crate_screen(false)
	)
	tab_row.add_child(_crate_tab_supply_btn)

	_crate_tab_premium_btn = _make_arcade_button("PREMIUM CRATE", Color(1.0, 0.82, 0.24), 46.0, 17, Color(0.24, 0.12, 0.32, 0.98))
	_crate_tab_premium_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crate_tab_premium_btn.pressed.connect(func():
		if not _crate_spinning:
			_select_crate_screen(true)
	)
	tab_row.add_child(_crate_tab_premium_btn)

	# Two Separate Crate Screens
	var pages_host := Control.new()
	pages_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(pages_host)

	_crate_supply_ui = _build_crate_screen_page(false, pages_host)
	_crate_supply_page = _crate_supply_ui["page"] as Control
	_crate_premium_ui = _build_crate_screen_page(true, pages_host)
	_crate_premium_page = _crate_premium_ui["page"] as Control

	if ProfileManager.BETA_RELEASE_MODE:
		_crate_supply_page.visible = false
		_crate_premium_page.visible = false
		_crate_tab_supply_btn.disabled = true
		_crate_tab_premium_btn.disabled = true
		var cs_panel := PanelContainer.new()
		cs_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		cs_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 14, 12))
		pages_host.add_child(cs_panel)
		var cs_cc := CenterContainer.new()
		cs_cc.set_anchors_preset(Control.PRESET_FULL_RECT)
		cs_panel.add_child(cs_cc)
		var cs_lbl := Label.new()
		cs_lbl.text = "COMING SOON"
		cs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cs_lbl.add_theme_font_size_override("font_size", 36)
		cs_lbl.modulate = Color(1.0, 0.86, 0.32)
		cs_cc.add_child(cs_lbl)

	_build_crate_reveal_overlay()
	_build_crate_bigwin_overlay()
	if not ProfileManager.BETA_RELEASE_MODE:
		_select_crate_screen(false)


func _build_crate_screen_page(is_premium: bool, host: Control) -> Dictionary:
	var page := PanelContainer.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	var accent_c: Color = Color(1.0, 0.80, 0.22) if is_premium else Color(0.34, 0.84, 1.0)
	page.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold" if is_premium else "cyan", 14, 12))
	host.add_child(page)

	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 12)
	page.add_child(pv)

	var banner_row := HBoxContainer.new()
	banner_row.add_theme_constant_override("separation", 10)
	pv.add_child(banner_row)

	var title_lbl := Label.new()
	title_lbl.text = "PREMIUM VAULT CRATE" if is_premium else "TACTICAL SUPPLY CRATE"
	title_lbl.add_theme_font_size_override("font_size", 20)
	title_lbl.modulate = accent_c
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	banner_row.add_child(title_lbl)

	var tag_lbl := Label.new()
	tag_lbl.text = "SKINS  •  AGENTS  •  JACKPOT NC" if is_premium else "GUN SKINS  •  NC  •  MYSTERY DROPS"
	tag_lbl.add_theme_font_size_override("font_size", 13)
	tag_lbl.modulate = Color(0.95, 0.86, 0.62) if is_premium else Color(0.72, 0.90, 1.0)
	banner_row.add_child(tag_lbl)

	# Sealed Mystery Strip Viewport (values hidden until opened; arrows above & below center)
	var spin_panel := PanelContainer.new()
	spin_panel.custom_minimum_size = Vector2(0, 184)
	spin_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spin_panel.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("gold" if is_premium else "sky", Color.WHITE, 8, 8))
	pv.add_child(spin_panel)

	var clip := Control.new()
	clip.clip_contents = true
	clip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clip.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spin_panel.add_child(clip)

	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 10)
	strip.position = Vector2(12.0, 22.0)
	clip.add_child(strip)

	# Top & bottom pointer arrows (replaces crossing yellow line border)
	var arrow_ctrl := Control.new()
	arrow_ctrl.set_anchors_preset(Control.PRESET_FULL_RECT)
	arrow_ctrl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	arrow_ctrl.draw.connect(func():
		var cx: float = arrow_ctrl.size.x * 0.5
		var h: float = arrow_ctrl.size.y
		var top_tri := PackedVector2Array([
			Vector2(cx - 14.0, 1.0),
			Vector2(cx + 14.0, 1.0),
			Vector2(cx, 18.0)
		])
		var bot_tri := PackedVector2Array([
			Vector2(cx - 14.0, h - 1.0),
			Vector2(cx + 14.0, h - 1.0),
			Vector2(cx, h - 18.0)
		])
		arrow_ctrl.draw_colored_polygon(top_tri, accent_c)
		arrow_ctrl.draw_polyline(PackedVector2Array([top_tri[0], top_tri[1], top_tri[2], top_tri[0]]), Color(0.04, 0.05, 0.08), 2.0)
		arrow_ctrl.draw_colored_polygon(bot_tri, accent_c)
		arrow_ctrl.draw_polyline(PackedVector2Array([bot_tri[0], bot_tri[1], bot_tri[2], bot_tri[0]]), Color(0.04, 0.05, 0.08), 2.0)
	)
	clip.add_child(arrow_ctrl)

	var status_lbl := Label.new()
	status_lbl.text = "Tap below to open a sealed %s and discover your reward!" % ("Premium Crate" if is_premium else "Supply Crate")
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_size_override("font_size", 15)
	status_lbl.modulate = Color(0.84, 0.92, 1.0)
	pv.add_child(status_lbl)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	pv.add_child(btn_row)

	var free_btn: Button = null
	if not is_premium:
		free_btn = _make_arcade_button("OPEN FREE (1/DAY)", Color(0.35, 0.98, 0.56), 50.0, 15, Color(0.09, 0.30, 0.16, 0.98))
		free_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		free_btn.pressed.connect(func(): _start_single_crate_open(false, true))
		btn_row.add_child(free_btn)

	var unit_cost: int = ProfileManager.PREMIUM_CRATE_PRICE if is_premium else ProfileManager.STANDARD_CRATE_PRICE
	var open1_text: String = "OPEN 1x  %s" % ProfileManager.format_coins(unit_cost)
	var open1_btn := _make_arcade_button(open1_text, accent_c, 50.0, 16, Color(0.28, 0.18, 0.06, 0.98) if is_premium else Color(0.10, 0.22, 0.36, 0.98))
	open1_btn.icon = _get_coin_icon()
	open1_btn.expand_icon = true
	open1_btn.add_theme_constant_override("icon_max_width", 24)
	open1_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	open1_btn.pressed.connect(func(): _start_single_crate_open(is_premium, false))
	btn_row.add_child(open1_btn)

	var open10_text: String = "OPEN 10x  %s" % ProfileManager.format_coins(unit_cost * 10)
	var open10_btn := _make_arcade_button(open10_text, Color(0.88, 0.46, 1.0) if is_premium else Color(1.0, 0.72, 0.24), 50.0, 16, Color(0.24, 0.10, 0.34, 0.98) if is_premium else Color(0.28, 0.16, 0.05, 0.98))
	open10_btn.icon = _get_coin_icon()
	open10_btn.expand_icon = true
	open10_btn.add_theme_constant_override("icon_max_width", 24)
	open10_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	open10_btn.pressed.connect(func(): _start_batch_crate_open(is_premium, 10))
	btn_row.add_child(open10_btn)

	return {
		"page": page,
		"clip": clip,
		"strip": strip,
		"status_lbl": status_lbl,
		"free_btn": free_btn,
		"open1_btn": open1_btn,
		"open10_btn": open10_btn
	}


func _select_crate_screen(is_premium: bool) -> void:
	_crate_active_is_premium = is_premium
	if is_instance_valid(_crate_supply_page):
		_crate_supply_page.visible = not is_premium
	if is_instance_valid(_crate_premium_page):
		_crate_premium_page.visible = is_premium
	if is_instance_valid(_crate_tab_supply_btn):
		_crate_tab_supply_btn.modulate = Color(1.0, 1.0, 1.0) if not is_premium else Color(0.62, 0.68, 0.78)
		_crate_tab_supply_btn.scale = Vector2(1.02, 1.02) if not is_premium else Vector2.ONE
	if is_instance_valid(_crate_tab_premium_btn):
		_crate_tab_premium_btn.modulate = Color(1.0, 1.0, 1.0) if is_premium else Color(0.68, 0.66, 0.78)
		_crate_tab_premium_btn.scale = Vector2(1.02, 1.02) if is_premium else Vector2.ONE
	_refresh_crate_ui()


func _open_crate_overlay() -> void:
	_hub_container.visible = false
	_crate_overlay.visible = true
	if not ProfileManager.BETA_RELEASE_MODE:
		_populate_idle_crate_strip(_crate_supply_ui, false)
		_populate_idle_crate_strip(_crate_premium_ui, true)
		_select_crate_screen(_crate_active_is_premium)
	_refresh_crate_ui()


func _refresh_crate_ui() -> void:
	var c_str: String = ProfileManager.format_coins(ProfileManager.coins)
	if is_instance_valid(_crate_coin_lbl) and not _crate_spinning:
		_crate_coin_lbl.text = c_str
	if is_instance_valid(_coin_pill_lbl):
		_coin_pill_lbl.text = c_str
	if is_instance_valid(_daily_claim_btn):
		var can_d: bool = ProfileManager.can_claim_daily_bonus()
		_daily_claim_btn.disabled = not can_d
		_daily_claim_btn.text = ("COLLECT +%s" % ProfileManager.format_coins(ProfileManager.DAILY_BONUS_COINS)) if can_d else "CLAIMED TODAY ✓"
		_daily_claim_btn.icon = _get_coin_icon() if can_d else null

	if is_instance_valid(_crate_tab_supply_btn):
		_crate_tab_supply_btn.disabled = _crate_spinning or ProfileManager.BETA_RELEASE_MODE
	if is_instance_valid(_crate_tab_premium_btn):
		_crate_tab_premium_btn.disabled = _crate_spinning or ProfileManager.BETA_RELEASE_MODE

	if not _crate_supply_ui.is_empty():
		var fb: Button = _crate_supply_ui.get("free_btn") as Button
		if is_instance_valid(fb):
			var can_f: bool = ProfileManager.can_open_free_daily_crate() and not _crate_spinning
			fb.disabled = not can_f
			fb.text = "OPEN FREE (1/DAY)" if ProfileManager.can_open_free_daily_crate() else "FREE USED TODAY"
		var b1: Button = _crate_supply_ui.get("open1_btn") as Button
		if is_instance_valid(b1):
			b1.disabled = _crate_spinning or ProfileManager.coins < ProfileManager.STANDARD_CRATE_PRICE
		var b10: Button = _crate_supply_ui.get("open10_btn") as Button
		if is_instance_valid(b10):
			b10.disabled = _crate_spinning or ProfileManager.coins < (ProfileManager.STANDARD_CRATE_PRICE * 10)

	if not _crate_premium_ui.is_empty():
		var p1: Button = _crate_premium_ui.get("open1_btn") as Button
		if is_instance_valid(p1):
			p1.disabled = _crate_spinning or ProfileManager.coins < ProfileManager.PREMIUM_CRATE_PRICE
		var p10: Button = _crate_premium_ui.get("open10_btn") as Button
		if is_instance_valid(p10):
			p10.disabled = _crate_spinning or ProfileManager.coins < (ProfileManager.PREMIUM_CRATE_PRICE * 10)

	_update_crate_badge()


func _make_mystery_crate_card(is_premium: bool, card_size: Vector2 = Vector2(138, 128), label_txt: String = "MYSTERY CRATE") -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = card_size
	card.pivot_offset = card_size * 0.5
	var accent_c: Color = Color(1.0, 0.82, 0.28) if is_premium else Color(0.42, 0.88, 1.0)
	card.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("gold" if is_premium else "sky", Color.WHITE, 14, 12))

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 4)
	card.add_child(vb)

	var icon_sz: float = clampf(minf(card_size.x - 36.0, card_size.y * 0.54), 48.0, 96.0)
	var box_gfx := Control.new()
	box_gfx.custom_minimum_size = Vector2(icon_sz + 14.0, icon_sz + 6.0)
	box_gfx.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box_gfx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_gfx.draw.connect(func():
		var ctr := box_gfx.size * 0.5
		box_gfx.draw_circle(ctr, icon_sz * 0.56, Color(accent_c.r, accent_c.g, accent_c.b, 0.14))
		box_gfx.draw_circle(ctr, icon_sz * 0.38, Color(accent_c.r, accent_c.g, accent_c.b, 0.22))
	)
	vb.add_child(box_gfx)

	var crate_tr := TextureRect.new()
	crate_tr.texture = UIStyle.get_icon("crate")
	crate_tr.set_anchors_preset(Control.PRESET_CENTER)
	crate_tr.offset_left = -icon_sz * 0.44
	crate_tr.offset_right = icon_sz * 0.44
	crate_tr.offset_top = -icon_sz * 0.44
	crate_tr.offset_bottom = icon_sz * 0.44
	crate_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crate_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crate_tr.modulate = Color(1.0, 0.94, 0.78) if is_premium else Color(0.88, 0.96, 1.0)
	crate_tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_gfx.add_child(crate_tr)

	var q_lbl := Label.new()
	q_lbl.text = "?"
	q_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	q_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	q_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	q_lbl.add_theme_font_size_override("font_size", int(clampf(icon_sz * 0.42, 20.0, 42.0)))
	q_lbl.add_theme_color_override("font_color", accent_c)
	q_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.10, 0.98))
	q_lbl.add_theme_constant_override("outline_size", 4)
	box_gfx.add_child(q_lbl)

	if not label_txt.is_empty():
		var lbl := Label.new()
		lbl.text = label_txt
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
		lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.10, 0.96))
		lbl.add_theme_constant_override("outline_size", 2)
		vb.add_child(lbl)

	return card


func _get_coin_icon() -> Texture2D:
	if _coin_icon_cache != null:
		return _coin_icon_cache
	var path: String = "res://assets/ui/icons/icon_coin.png"
	if ResourceLoader.exists(path):
		_coin_icon_cache = load(path) as Texture2D
	if _coin_icon_cache == null:
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			_coin_icon_cache = ImageTexture.create_from_image(img)
	return _coin_icon_cache


func _add_coin_icon_label(parent: Control, initial_text: String, icon_sz: int = 22, font_sz: int = 18, txt_col: Color = Color(1.0, 0.90, 0.30), center_align: bool = false, box_align: int = BoxContainer.ALIGNMENT_BEGIN) -> Label:
	var hb := HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_PASS
	hb.add_theme_constant_override("separation", 5)
	if center_align:
		hb.alignment = BoxContainer.ALIGNMENT_CENTER
		hb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	elif box_align == BoxContainer.ALIGNMENT_END:
		hb.alignment = BoxContainer.ALIGNMENT_END
		hb.size_flags_horizontal = Control.SIZE_SHRINK_END
	parent.add_child(hb)

	var tr := TextureRect.new()
	tr.texture = _get_coin_icon()
	tr.custom_minimum_size = Vector2(int(round(float(icon_sz) * 0.78)), int(round(float(icon_sz) * 1.24)))
	tr.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hb.add_child(tr)

	var lbl := Label.new()
	lbl.text = initial_text
	lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.modulate = txt_col
	hb.add_child(lbl)
	return lbl


func _make_cosmetic_icon(slot: String, part_id: int) -> Texture2D:
	var path: String = ""
	if slot == "face_acc_id" or slot == "mask_id":
		path = ModularCharacter.get_face_acc_texture_path(part_id)
	else:
		var pkind: String = slot.trim_suffix("_id")
		path = ModularCharacter.get_part_texture_path(pkind, part_id)
	if path.is_empty():
		return _get_coin_icon()
	var src_img: Image = null
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			src_img = tex.get_image()
	if src_img == null:
		src_img = Image.load_from_file(ProjectSettings.globalize_path(path))
	if src_img == null or src_img.is_empty():
		return _get_coin_icon()
	var fh: int = mini(src_img.get_height(), src_img.get_width())
	if fh <= 0:
		return _get_coin_icon()
	var frame_img: Image = src_img.get_region(Rect2i(0, 0, fh, fh))
	frame_img.convert(Image.FORMAT_RGBA8)
	var used: Rect2i = frame_img.get_used_rect()
	if not used.has_area():
		used = Rect2i(0, 0, fh, fh)
	var side: int = maxi(used.size.x, used.size.y)
	var pad: int = maxi(6, int(float(side) * 0.22))
	var sq: int = maxi(24, side + pad * 2)
	var icon_img := Image.create_empty(sq, sq, false, Image.FORMAT_RGBA8)
	var dst_x: int = int((sq - used.size.x) / 2)
	var dst_y: int = int((sq - used.size.y) / 2)
	icon_img.blit_rect(frame_img, used, Vector2i(dst_x, dst_y))
	icon_img.resize(76, 76, Image.INTERPOLATE_BILINEAR)
	return ImageTexture.create_from_image(icon_img)


func _populate_revealed_card_contents(card: PanelContainer, item: Dictionary, large: bool = false) -> void:
	for c in card.get_children():
		c.queue_free()

	var kind: String = str(item.get("kind", "coins"))
	var is_dup: bool = bool(item.get("is_duplicate", false))
	var border_c: Color = Color(0.92, 0.78, 0.32)
	var bg_c: Color = Color(0.10, 0.13, 0.20, 0.98)
	var bw: int = 2
	var tag_txt: String = "NC"

	if kind == "premium_skin":
		border_c = Color(1.0, 0.80, 0.16)
		bg_c = Color(0.24, 0.12, 0.05, 0.98)
		bw = 4
		tag_txt = "★ PREMIUM SKIN ★"
	elif kind == "rare_skin":
		border_c = Color(0.76, 0.48, 1.0)
		bg_c = Color(0.16, 0.08, 0.26, 0.98)
		bw = 3
		tag_txt = "◆ RARE SKIN ◆"
	elif kind == "agent_unlock":
		border_c = Color(0.86, 0.46, 1.0)
		bg_c = Color(0.18, 0.08, 0.28, 0.98)
		bw = 4
		tag_txt = "★ AGENT BONUS ★" if is_dup else "★ AGENT UNLOCK ★"
	elif kind == "double_coins":
		border_c = Color(0.28, 1.0, 0.56)
		bg_c = Color(0.06, 0.22, 0.14, 0.98)
		bw = 4
		tag_txt = "★ 2x NC! ★"
	elif kind == "dummy_gear":
		border_c = Color(0.98, 0.56, 0.92)
		bg_c = Color(0.20, 0.08, 0.24, 0.98)
		bw = 3
		tag_txt = "★ CHARACTER GEAR ★"
	elif kind == "basic_skin":
		border_c = Color(0.45, 0.86, 1.0)
		bg_c = Color(0.06, 0.16, 0.26, 0.98)
		bw = 3
		tag_txt = "● COMMON SKIN ●"

	card.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox(_variant_for_color(border_c), Color.WHITE, 10 if large else 8, 10 if large else 8))

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6 if large else 3)
	card.add_child(vb)

	var tag := Label.new()
	tag.text = tag_txt
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 13 if large else 10)
	tag.modulate = border_c
	vb.add_child(tag)

	if kind == "double_coins":
		var big_2x := Label.new()
		big_2x.text = "2x"
		big_2x.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		big_2x.add_theme_font_size_override("font_size", 46 if large else 30)
		big_2x.modulate = Color(0.34, 1.0, 0.62)
		vb.add_child(big_2x)
		_add_coin_icon_label(vb, "+%s" % ProfileManager.format_coins(int(item.get("coins_won", 0))), 20 if large else 14, 16 if large else 12, Color(0.95, 1.0, 0.85), true)
	elif kind == "agent_unlock":
		var ag_id: int = int(item.get("agent_id", -1))
		if ag_id >= 0:
			var tr_ag := TextureRect.new()
			tr_ag.texture = _make_agent_icon(ag_id)
			tr_ag.custom_minimum_size = Vector2(96, 96) if large else Vector2(60, 60)
			tr_ag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			tr_ag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr_ag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			vb.add_child(tr_ag)
		else:
			_add_coin_icon_label(vb, "+%s" % ProfileManager.format_coins(int(item.get("coins_won", 2500))), 24 if large else 16, 26 if large else 18, Color(0.90, 0.65, 1.0), true)
		var ag_lbl := Label.new()
		ag_lbl.text = str(item.get("short_label", item.get("label", "Agent")))
		ag_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ag_lbl.clip_text = true
		ag_lbl.add_theme_font_size_override("font_size", 15 if large else 12)
		ag_lbl.modulate = Color(0.96, 0.92, 1.0)
		vb.add_child(ag_lbl)
	elif kind == "dummy_gear":
		var cslot: String = str(item.get("cosmetic_slot", "face_acc_id"))
		var cpid: int = int(item.get("cosmetic_part_id", 0))
		var tr_cg := TextureRect.new()
		tr_cg.texture = _make_cosmetic_icon(cslot, cpid)
		tr_cg.custom_minimum_size = Vector2(92, 92) if large else Vector2(58, 58)
		tr_cg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tr_cg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr_cg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		vb.add_child(tr_cg)

		var cg_name := Label.new()
		cg_name.text = str(item.get("label", "Character Gear")) if large else str(item.get("short_label", "Character Gear"))
		cg_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cg_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if large else TextServer.AUTOWRAP_OFF
		cg_name.clip_text = true
		cg_name.add_theme_font_size_override("font_size", 14 if large else 11)
		cg_name.modulate = Color(0.98, 0.90, 1.0)
		vb.add_child(cg_name)

		if is_dup:
			_add_coin_icon_label(vb, "DUPLICATE +%s" % ProfileManager.format_coins(int(item.get("coins_won", 25))), 14 if large else 11, 12 if large else 10, Color(1.0, 0.86, 0.36), true)
	elif kind == "premium_skin" or kind == "rare_skin" or kind == "basic_skin":
		var wid: int = int(item.get("weapon_id", 0))
		var skey: String = str(item.get("skin_key", "default"))
		var sdef: Dictionary = ProfileManager.get_gun_skin_def(skey)
		var tr := TextureRect.new()
		tr.custom_minimum_size = Vector2(180, 78) if large else Vector2(120, 52)
		tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.texture = WeaponData.get_weapon_atlas_texture(wid, int(sdef.get("sheet_row", 0)))
		tr.modulate = ProfileManager.get_gun_skin_tint(wid, skey)
		vb.add_child(tr)

		var name_lbl := Label.new()
		name_lbl.text = str(item.get("label", "Gun Skin")) if large else ("%s\n%s" % [str(item.get("weapon_name", "")), str(item.get("skin_name", ""))])
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if large else TextServer.AUTOWRAP_OFF
		name_lbl.clip_text = true
		name_lbl.add_theme_font_size_override("font_size", 14 if large else 11)
		name_lbl.modulate = Color(0.95, 0.97, 1.0)
		vb.add_child(name_lbl)

		if is_dup:
			_add_coin_icon_label(vb, "DUPLICATE +%s" % ProfileManager.format_coins(int(item.get("coins_won", 50))), 14 if large else 11, 12 if large else 10, Color(1.0, 0.86, 0.36), true)
	else:
		var cw: int = int(item.get("coins_won", 15))
		_add_coin_icon_label(vb, "+%s" % ProfileManager.format_coins(cw), 30 if large else 20, 32 if large else 22, Color(1.0, 0.88, 0.30), true)
		var lbl := Label.new()
		lbl.text = "NC"
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 13 if large else 10)
		lbl.modulate = Color(0.92, 0.95, 1.0)
		vb.add_child(lbl)


func _populate_converted_coins_card(card: PanelContainer, item: Dictionary, large: bool = true) -> void:
	for c in card.get_children():
		c.queue_free()

	card.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("gold", Color.WHITE, 10 if large else 8, 10 if large else 8))

	var vb := VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 6 if large else 4)
	card.add_child(vb)

	var tag := Label.new()
	tag.text = "DUPLICATE CONVERTED"
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.add_theme_font_size_override("font_size", 13 if large else 10)
	tag.modulate = Color(1.0, 0.88, 0.32)
	vb.add_child(tag)

	var refund_c: int = int(item.get("coins_won", 0))
	_add_coin_icon_label(vb, "+%s" % ProfileManager.format_coins(refund_c), 40 if large else 28, 32 if large else 22, Color(1.0, 0.92, 0.36), true)

	var sub_lbl := Label.new()
	sub_lbl.text = "CONVERTED TO NC (50%)"
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 12 if large else 10)
	sub_lbl.modulate = Color(0.45, 1.0, 0.65)
	vb.add_child(sub_lbl)

	var src_lbl := Label.new()
	src_lbl.text = str(item.get("short_label", item.get("label", "")))
	src_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	src_lbl.clip_text = true
	src_lbl.add_theme_font_size_override("font_size", 11 if large else 9)
	src_lbl.modulate = Color(0.76, 0.82, 0.92)
	vb.add_child(src_lbl)


func _populate_idle_crate_strip(ui_dict: Dictionary, is_premium: bool) -> void:
	if ui_dict.is_empty():
		return
	var strip: HBoxContainer = ui_dict.get("strip") as HBoxContainer
	if not is_instance_valid(strip):
		return
	for c in strip.get_children():
		c.queue_free()
	for _i in range(12):
		strip.add_child(_make_mystery_crate_card(is_premium, Vector2(138, 128), "MYSTERY CRATE"))
	strip.position = Vector2(12.0, 22.0)


func _play_ui_pickup_sfx(pitch: float = 1.0, vol_db: float = 0.0) -> void:
	var sfx := AudioStreamPlayer.new()
	sfx.stream = load("res://assets/audio/pickup.wav") as AudioStream
	sfx.bus = &"SFX"
	sfx.pitch_scale = pitch
	sfx.volume_db = vol_db
	sfx.finished.connect(sfx.queue_free)
	add_child(sfx)
	sfx.play()


func _play_crate_chime_sfx() -> void:
	_play_ui_pickup_sfx(1.05, 0.0)
	_play_ui_pickup_sfx(1.42, -3.0)
	var pop := AudioStreamPlayer.new()
	pop.stream = load("res://assets/audio/explosion.wav") as AudioStream
	pop.bus = &"SFX"
	pop.pitch_scale = 1.25
	pop.volume_db = -14.0
	pop.finished.connect(pop.queue_free)
	add_child(pop)
	pop.play()


func _start_single_crate_open(is_premium_crate: bool, use_free_daily: bool) -> void:
	if _crate_spinning:
		return
	_crate_spinning = true
	var res: Dictionary = ProfileManager.open_crate(is_premium_crate, use_free_daily)
	var act_ui: Dictionary = _crate_premium_ui if is_premium_crate else _crate_supply_ui
	var status_lbl: Label = act_ui.get("status_lbl") as Label
	if not bool(res.get("ok", false)):
		_crate_spinning = false
		if is_instance_valid(status_lbl):
			status_lbl.text = str(res.get("error", "Cannot open crate."))
			status_lbl.modulate = Color(1.0, 0.42, 0.36)
		_refresh_crate_ui()
		return

	_crate_last_win = res
	SettingsManager.play_ui_purchase()
	if is_instance_valid(_crate_coin_lbl):
		_crate_coin_lbl.text = ProfileManager.format_coins(int(res.get("coins_before_reward", ProfileManager.coins)))
	if is_instance_valid(status_lbl):
		status_lbl.text = "Opening sealed %s..." % ("Premium Crate" if is_premium_crate else "Supply Crate")
		status_lbl.modulate = Color(1.0, 0.88, 0.35)
	_refresh_crate_ui()

	var strip: HBoxContainer = act_ui.get("strip") as HBoxContainer
	var clip: Control = act_ui.get("clip") as Control
	for c in strip.get_children():
		c.queue_free()

	var total_cards: int = 30
	var win_idx: int = 22
	for _i in range(total_cards):
		strip.add_child(_make_mystery_crate_card(is_premium_crate, Vector2(138, 128), "MYSTERY CRATE"))

	var card_stride: float = 148.0 # 138px card + 10px separation
	var clip_w: float = maxf(640.0, clip.size.x)
	var target_x: float = (clip_w * 0.5) - (float(win_idx) * card_stride + 69.0)
	strip.position = Vector2(12.0, 22.0)

	var tw := create_tween()
	tw.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
	tw.tween_property(strip, "position:x", target_x, 1.55)
	tw.tween_callback(func():
		if is_inside_tree():
			_show_single_box_flip_reveal(res, is_premium_crate)
	)


func _build_crate_reveal_overlay() -> void:
	_crate_reveal_overlay = ColorRect.new()
	_crate_reveal_overlay.z_index = 266
	_crate_reveal_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_reveal_overlay.color = Color(0.01, 0.02, 0.05, 0.94)
	_crate_reveal_overlay.visible = false
	add_child(_crate_reveal_overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_reveal_overlay.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(920, 540)
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 18, 16))
	cc.add_child(panel)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	panel.add_child(root_v)

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_v.add_child(hdr)

	_crate_reveal_title = Label.new()
	_crate_reveal_title.text = "OPENING CRATE"
	_crate_reveal_title.add_theme_font_size_override("font_size", 22)
	_crate_reveal_title.modulate = Color(1.0, 0.88, 0.30)
	_crate_reveal_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(_crate_reveal_title)

	_crate_reveal_coin_lbl = _add_coin_icon_label(hdr, ProfileManager.format_coins(ProfileManager.coins), 22, 18, Color(1.0, 0.90, 0.30), false)

	_crate_reveal_sub = Label.new()
	_crate_reveal_sub.text = ""
	_crate_reveal_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_crate_reveal_sub.add_theme_font_size_override("font_size", 15)
	_crate_reveal_sub.modulate = Color(0.80, 0.92, 1.0)
	root_v.add_child(_crate_reveal_sub)

	_crate_reveal_body = Control.new()
	_crate_reveal_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crate_reveal_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.add_child(_crate_reveal_body)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 14)
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	root_v.add_child(btn_row)

	_crate_reveal_skip_btn = _make_arcade_button("SKIP ANIMATION", Color(0.45, 0.78, 1.0), 44.0, 15, Color(0.10, 0.20, 0.32, 0.98))
	_crate_reveal_skip_btn.custom_minimum_size = Vector2(200, 44)
	_crate_reveal_skip_btn.visible = false
	_crate_reveal_skip_btn.pressed.connect(func(): _crate_reveal_skip_requested = true)
	btn_row.add_child(_crate_reveal_skip_btn)

	_crate_reveal_equip_btn = _make_arcade_button("EQUIP SKIN", Color(0.32, 0.96, 0.55), 44.0, 15, Color(0.09, 0.30, 0.16, 0.98))
	_crate_reveal_equip_btn.custom_minimum_size = Vector2(200, 44)
	_crate_reveal_equip_btn.visible = false
	_crate_reveal_equip_btn.pressed.connect(func():
		_apply_crate_equip_action(_crate_reveal_equip_item, _crate_reveal_equip_btn)
	)
	btn_row.add_child(_crate_reveal_equip_btn)

	_crate_reveal_close_btn = _make_arcade_button("COLLECT", Color(1.0, 0.82, 0.24), 44.0, 16, Color(0.28, 0.18, 0.05, 0.98))
	_crate_reveal_close_btn.custom_minimum_size = Vector2(220, 44)
	_crate_reveal_close_btn.visible = false
	_crate_reveal_close_btn.pressed.connect(func():
		if _crate_reveal_in_progress:
			return
		_crate_reveal_overlay.visible = false
		_crate_spinning = false
		_refresh_crate_ui()
	)
	btn_row.add_child(_crate_reveal_close_btn)


func _build_crate_bigwin_overlay() -> void:
	_crate_bigwin_overlay = ColorRect.new()
	_crate_bigwin_overlay.z_index = 270
	_crate_bigwin_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_bigwin_overlay.color = Color(0.01, 0.02, 0.05, 0.92)
	_crate_bigwin_overlay.visible = false
	add_child(_crate_bigwin_overlay)

	_crate_bigwin_rays = Control.new()
	_crate_bigwin_rays.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_bigwin_rays.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crate_bigwin_rays.draw.connect(func():
		var center: Vector2 = _crate_bigwin_rays.size * 0.5
		var rad: float = maxf(_crate_bigwin_rays.size.x, _crate_bigwin_rays.size.y) * 0.75
		var ac: Color = _crate_bigwin_accent
		for i in range(16):
			var a0: float = _crate_bigwin_angle + float(i) * (TAU / 16.0)
			var a1: float = a0 + (TAU / 32.0) * 0.65
			var pts := PackedVector2Array([
				center,
				center + Vector2(cos(a0), sin(a0)) * rad,
				center + Vector2(cos(a1), sin(a1)) * rad
			])
			_crate_bigwin_rays.draw_colored_polygon(pts, Color(ac.r, ac.g, ac.b, 0.11))
		_crate_bigwin_rays.draw_circle(center, 180.0, Color(ac.r, ac.g, ac.b, 0.12))
	)
	_crate_bigwin_overlay.add_child(_crate_bigwin_rays)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_bigwin_overlay.add_child(cc)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(880, 470)
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 18, 16))
	cc.add_child(panel)

	var bv := VBoxContainer.new()
	bv.alignment = BoxContainer.ALIGNMENT_CENTER
	bv.add_theme_constant_override("separation", 14)
	panel.add_child(bv)

	_crate_bigwin_title = Label.new()
	_crate_bigwin_title.text = "★ BIG DROP! ★"
	_crate_bigwin_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_crate_bigwin_title.add_theme_font_size_override("font_size", 30)
	_crate_bigwin_title.modulate = Color(1.0, 0.88, 0.28)
	bv.add_child(_crate_bigwin_title)

	_crate_bigwin_sub = Label.new()
	_crate_bigwin_sub.text = ""
	_crate_bigwin_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_crate_bigwin_sub.add_theme_font_size_override("font_size", 16)
	_crate_bigwin_sub.modulate = Color(0.86, 0.94, 1.0)
	bv.add_child(_crate_bigwin_sub)

	_crate_bigwin_cards_row = HBoxContainer.new()
	_crate_bigwin_cards_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_crate_bigwin_cards_row.add_theme_constant_override("separation", 14)
	bv.add_child(_crate_bigwin_cards_row)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_row.add_theme_constant_override("separation", 16)
	bv.add_child(btn_row)

	_crate_bigwin_equip_btn = _make_arcade_button("EQUIP NOW", Color(0.32, 0.96, 0.55), 48.0, 17, Color(0.09, 0.30, 0.16, 0.98))
	_crate_bigwin_equip_btn.custom_minimum_size = Vector2(210, 48)
	_crate_bigwin_equip_btn.visible = false
	_crate_bigwin_equip_btn.pressed.connect(func():
		_apply_crate_equip_action(_crate_bigwin_best_item, _crate_bigwin_equip_btn)
	)
	btn_row.add_child(_crate_bigwin_equip_btn)

	var ok_btn := _make_arcade_button("AWESOME!", Color(1.0, 0.84, 0.24), 48.0, 18, Color(0.30, 0.19, 0.04, 0.98))
	ok_btn.custom_minimum_size = Vector2(220, 48)
	ok_btn.pressed.connect(func():
		_crate_bigwin_overlay.visible = false
	)
	btn_row.add_child(ok_btn)

	_crate_bigwin_flash = ColorRect.new()
	_crate_bigwin_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_bigwin_flash.color = Color(1.0, 0.94, 0.65, 0.0)
	_crate_bigwin_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crate_bigwin_overlay.add_child(_crate_bigwin_flash)


func _is_crate_equipable_item(item: Dictionary) -> bool:
	var k: String = str(item.get("kind", "coins"))
	if (k == "premium_skin" or k == "rare_skin" or k == "basic_skin") and not bool(item.get("is_duplicate", false)) and int(item.get("weapon_id", -1)) >= 0:
		return true
	if k == "agent_unlock" and not bool(item.get("is_duplicate", false)) and int(item.get("agent_id", -1)) >= 0:
		return true
	if k == "dummy_gear" and not bool(item.get("is_duplicate", false)) and not str(item.get("cosmetic_key", "")).is_empty():
		return true
	return false


func _configure_equip_button(btn: Button, item: Dictionary) -> void:
	if not is_instance_valid(btn):
		return
	if not _is_crate_equipable_item(item):
		btn.visible = false
		return
	var k: String = str(item.get("kind", ""))
	if k == "agent_unlock":
		btn.text = "SELECT AGENT"
	elif k == "dummy_gear":
		btn.text = "EQUIP ACCESSORY"
	else:
		btn.text = "EQUIP SKIN"
	btn.disabled = false
	btn.visible = true


func _apply_crate_equip_action(item: Dictionary, btn: Button) -> void:
	var k: String = str(item.get("kind", ""))
	if k == "agent_unlock":
		var ag_id: int = int(item.get("agent_id", -1))
		if ag_id >= 0:
			ProfileManager.apply_archetype_preset(ag_id, true)
			_agent_preview_idx = ag_id
			if is_instance_valid(_preview):
				_preview.refresh_from_profile()
			_update_loadout_label()
			_refresh_agent_select_ui()
			btn.text = "SELECTED ✓"
			btn.disabled = true
	elif k == "dummy_gear" and not str(item.get("cosmetic_key", "")).is_empty():
		if ProfileManager.equip_cosmetic(str(item["cosmetic_key"])):
			if is_instance_valid(_preview):
				_preview.refresh_from_profile()
			_update_loadout_label()
			btn.text = "EQUIPPED ✓"
			btn.disabled = true
	elif int(item.get("weapon_id", -1)) >= 0 and not str(item.get("skin_key", "")).is_empty():
		ProfileManager.equip_gun_skin(int(item["weapon_id"]), str(item["skin_key"]))
		if is_instance_valid(_preview):
			_preview.refresh_from_profile()
		btn.text = "EQUIPPED ✓"
		btn.disabled = true


func _show_single_box_flip_reveal(res: Dictionary, is_premium: bool) -> void:
	_crate_reveal_in_progress = true
	_crate_reveal_skip_requested = false
	_crate_reveal_title.text = "OPENING %s" % ("PREMIUM CRATE" if is_premium else "SUPPLY CRATE")
	_crate_reveal_sub.text = "Unsealing crate..."
	_crate_reveal_coin_lbl.text = ProfileManager.format_coins(int(res.get("coins_before_reward", ProfileManager.coins)))
	_crate_reveal_skip_btn.visible = false
	_crate_reveal_close_btn.visible = false
	_crate_reveal_equip_btn.visible = false
	_crate_reveal_equip_item = res
	for c in _crate_reveal_body.get_children():
		c.queue_free()
	_crate_reveal_overlay.visible = true

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_reveal_body.add_child(cc)

	var stage := Control.new()
	stage.custom_minimum_size = Vector2(320, 310)
	cc.add_child(stage)

	var accent_c: Color = Color(1.0, 0.80, 0.22) if is_premium else Color(0.36, 0.84, 1.0)
	var glow_c: Color = Color(1.0, 0.90, 0.45) if is_premium else Color(0.55, 0.94, 1.0)
	var lid_tex: Texture2D = TEX_CRATE_PREMIUM_LID if is_premium else TEX_CRATE_SUPPLY_LID
	var base_tex: Texture2D = TEX_CRATE_PREMIUM_BASE if is_premium else TEX_CRATE_SUPPLY_BASE

	var box_w: float = 240.0
	var tex_w: float = maxf(1.0, float(base_tex.get_width()))
	var total_tex_h: float = maxf(1.0, float(lid_tex.get_height() + base_tex.get_height()))
	var box_h: float = roundf(box_w * total_tex_h / tex_w)
	var box_x: float = roundf((320.0 - box_w) * 0.5)
	var box_y: float = 248.0 - box_h
	var lid_h: float = roundf(box_h * float(lid_tex.get_height()) / total_tex_h)
	var base_h: float = box_h - lid_h

	# Soft elliptical floor shadow grounded under the chest
	var box_shadow := Control.new()
	box_shadow.position = Vector2(box_x, 232.0)
	box_shadow.size = Vector2(box_w, 32.0)
	box_shadow.pivot_offset = Vector2(box_w * 0.5, 16.0)
	box_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_shadow.draw.connect(func():
		var c := Vector2(box_w * 0.5, 16.0)
		for i in range(4):
			var r_sc: float = 1.0 - float(i) * 0.20
			var rx: float = box_w * 0.46 * r_sc
			var ry: float = 13.0 * r_sc
			var pts := PackedVector2Array()
			for step in range(24):
				var ang: float = float(step) / 24.0 * TAU
				pts.append(c + Vector2(cos(ang) * rx, sin(ang) * ry))
			box_shadow.draw_colored_polygon(pts, Color(0.0, 0.01, 0.04, 0.14 + float(i) * 0.08))
	)
	stage.add_child(box_shadow)

	# HD Split Tactical Loot Chest Container (Cavity + Glow + Base + Animated Lid)
	var box_node := Control.new()
	box_node.position = Vector2(box_x, box_y)
	box_node.size = Vector2(box_w, box_h)
	box_node.pivot_offset = Vector2(box_w * 0.5, box_h * 0.85)
	stage.add_child(box_node)

	var cavity_bg := Control.new()
	cavity_bg.position = Vector2.ZERO
	cavity_bg.size = Vector2(box_w, box_h)
	cavity_bg.modulate.a = 0.0
	cavity_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cavity_bg.draw.connect(func():
		var cav_r := Rect2(14.0, lid_h - 14.0, box_w - 28.0, 26.0)
		cavity_bg.draw_rect(cav_r, Color(0.02, 0.03, 0.06, 0.98), true)
		cavity_bg.draw_rect(cav_r, accent_c, false, 2.0)
	)
	box_node.add_child(cavity_bg)

	var cavity_glow := Control.new()
	cavity_glow.position = Vector2.ZERO
	cavity_glow.size = Vector2(box_w, box_h)
	cavity_glow.pivot_offset = Vector2(box_w * 0.5, lid_h)
	cavity_glow.scale = Vector2(0.7, 0.2)
	cavity_glow.modulate.a = 0.0
	cavity_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glow_mat := CanvasItemMaterial.new()
	glow_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	cavity_glow.material = glow_mat
	cavity_glow.draw.connect(func():
		var cx_g: float = box_w * 0.5
		var cone_outer := PackedVector2Array([
			Vector2(cx_g - box_w * 0.34, lid_h + 4.0),
			Vector2(cx_g + box_w * 0.34, lid_h + 4.0),
			Vector2(cx_g + box_w * 0.62, lid_h - 135.0),
			Vector2(cx_g - box_w * 0.62, lid_h - 135.0)
		])
		cavity_glow.draw_colored_polygon(cone_outer, Color(accent_c.r, accent_c.g, accent_c.b, 0.28))
		var cone_mid := PackedVector2Array([
			Vector2(cx_g - box_w * 0.24, lid_h + 2.0),
			Vector2(cx_g + box_w * 0.24, lid_h + 2.0),
			Vector2(cx_g + box_w * 0.44, lid_h - 105.0),
			Vector2(cx_g - box_w * 0.44, lid_h - 105.0)
		])
		cavity_glow.draw_colored_polygon(cone_mid, Color(glow_c.r, glow_c.g, glow_c.b, 0.42))
		var core_pts := PackedVector2Array()
		for step in range(20):
			var ang: float = float(step) / 20.0 * TAU
			core_pts.append(Vector2(cx_g + cos(ang) * (box_w * 0.30), lid_h + sin(ang) * 18.0))
		cavity_glow.draw_colored_polygon(core_pts, Color(1.0, 0.98, 0.90, 0.72))
	)
	box_node.add_child(cavity_glow)

	var box_base := TextureRect.new()
	box_base.texture = base_tex
	box_base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box_base.stretch_mode = TextureRect.STRETCH_SCALE
	box_base.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	box_base.position = Vector2(0.0, lid_h)
	box_base.size = Vector2(box_w, base_h)
	box_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_node.add_child(box_base)

	var box_lid := TextureRect.new()
	box_lid.texture = lid_tex
	box_lid.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	box_lid.stretch_mode = TextureRect.STRETCH_SCALE
	box_lid.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	box_lid.position = Vector2.ZERO
	box_lid.size = Vector2(box_w, lid_h)
	box_lid.pivot_offset = Vector2(box_w * 0.5, lid_h * 0.5)
	box_lid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box_node.add_child(box_lid)

	# Face-down Mystery Card (hidden inside box, pops out & flips)
	var card := _make_mystery_crate_card(is_premium, Vector2(226, 214), "TAP REWARD")
	card.position = Vector2(47, 78)
	card.scale = Vector2.ZERO
	card.visible = false
	stage.add_child(card)

	box_node.scale = Vector2(0.25, 0.25)
	box_shadow.scale = Vector2(0.25, 0.25)
	var pop_tw := create_tween()
	pop_tw.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop_tw.tween_property(box_node, "scale", Vector2(1.04, 0.96), 0.18)
	pop_tw.parallel().tween_property(box_shadow, "scale", Vector2.ONE, 0.18)
	pop_tw.tween_property(box_node, "scale", Vector2.ONE, 0.07)
	await pop_tw.finished
	if not is_inside_tree():
		return

	var shake_tw := create_tween()
	shake_tw.tween_property(box_node, "rotation", -0.06, 0.055)
	shake_tw.tween_property(box_node, "rotation", 0.07, 0.065)
	shake_tw.tween_property(box_node, "rotation", -0.05, 0.055)
	shake_tw.tween_property(box_node, "rotation", 0.04, 0.045)
	shake_tw.tween_property(box_node, "rotation", 0.0, 0.04)
	shake_tw.parallel().tween_property(box_node, "scale", Vector2(1.06, 0.92), 0.06)
	await shake_tw.finished
	if not is_inside_tree():
		return

	# Lid launches upward with energy burst while card pops up!
	card.visible = true
	_crate_reveal_sub.text = "Card emerging..."
	_play_ui_pickup_sfx(0.85, -4.0)
	var open_tw := create_tween().set_parallel(true)
	open_tw.tween_property(box_node, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open_tw.tween_property(box_node, "position:y", 142.0, 0.28)
	open_tw.tween_property(box_shadow, "position:y", 232.0 + (142.0 - box_y), 0.28)
	open_tw.tween_property(cavity_bg, "modulate:a", 1.0, 0.08)
	open_tw.tween_property(cavity_glow, "modulate:a", 0.95, 0.14).set_ease(Tween.EASE_OUT)
	open_tw.tween_property(cavity_glow, "scale", Vector2(1.15, 1.15), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open_tw.tween_property(box_lid, "position:y", -68.0, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	open_tw.tween_property(box_lid, "rotation", -0.20, 0.26)
	open_tw.tween_property(box_lid, "modulate:a", 0.0, 0.26)
	open_tw.tween_property(card, "scale", Vector2(1.04, 1.04), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	open_tw.tween_property(card, "position:y", 36.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await open_tw.finished
	if not is_inside_tree():
		return

	var fade_box := create_tween().set_parallel(true)
	fade_box.tween_property(box_node, "modulate:a", 0.0, 0.16)
	fade_box.tween_property(box_shadow, "modulate:a", 0.0, 0.16)
	fade_box.tween_property(cavity_glow, "modulate:a", 0.0, 0.16)
	await get_tree().create_timer(0.14).timeout
	if not is_inside_tree():
		return

	# Flip the card to reveal reward!
	_crate_reveal_sub.text = "Flipping card..."
	var flip1 := create_tween()
	flip1.tween_property(card, "scale:x", 0.0, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await flip1.finished
	if not is_inside_tree():
		return

	_populate_revealed_card_contents(card, res, true)
	var k: String = str(res.get("kind", "coins"))
	var is_big: bool = (k == "premium_skin" or k == "rare_skin" or k == "basic_skin" or k == "double_coins" or k == "dummy_gear" or k == "agent_unlock")
	if is_big:
		_play_crate_chime_sfx()
	else:
		_play_ui_pickup_sfx(1.0, 0.0)

	var flip2 := create_tween()
	flip2.tween_property(card, "scale", Vector2(1.06, 1.06), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	flip2.tween_property(card, "scale", Vector2.ONE, 0.08)
	await flip2.finished
	if not is_inside_tree():
		return

	_crate_reveal_in_progress = false
	_crate_spinning = false
	_crate_reveal_coin_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
	_crate_coin_lbl.text = _crate_reveal_coin_lbl.text
	_crate_reveal_title.text = "CRATE OPENED!"
	_crate_reveal_sub.text = str(res.get("label", "Reward Unlocked!"))
	_crate_reveal_sub.modulate = res.get("color", Color.WHITE) as Color
	_crate_reveal_close_btn.text = "COLLECT"
	_crate_reveal_close_btn.visible = true
	_configure_equip_button(_crate_reveal_equip_btn, res)

	var act_ui: Dictionary = _crate_premium_ui if is_premium else _crate_supply_ui
	var sl: Label = act_ui.get("status_lbl") as Label
	if is_instance_valid(sl):
		sl.text = "Latest Drop: %s" % str(res.get("label", "Reward"))
		sl.modulate = res.get("color", Color.WHITE) as Color
	_refresh_crate_ui()
	_update_ach_badge()
	_refresh_agent_select_ui()

	if is_big:
		await get_tree().create_timer(0.24).timeout
		if is_inside_tree() and _crate_reveal_overlay.visible:
			_show_big_win_spotlight([res])


func _start_batch_crate_open(is_premium_crate: bool, count: int = 10) -> void:
	if _crate_spinning:
		return
	_crate_spinning = true
	var res: Dictionary = ProfileManager.open_crates_batch(is_premium_crate, count)
	var act_ui: Dictionary = _crate_premium_ui if is_premium_crate else _crate_supply_ui
	var status_lbl: Label = act_ui.get("status_lbl") as Label
	if not bool(res.get("ok", false)):
		_crate_spinning = false
		if is_instance_valid(status_lbl):
			status_lbl.text = str(res.get("error", "Cannot open crates."))
			status_lbl.modulate = Color(1.0, 0.42, 0.36)
		_refresh_crate_ui()
		return

	var items: Array = res.get("items", []) as Array
	SettingsManager.play_ui_purchase()
	var running_coins: int = int(res.get("coins_before_rewards", ProfileManager.coins))
	if is_instance_valid(_crate_coin_lbl):
		_crate_coin_lbl.text = ProfileManager.format_coins(running_coins)
	_refresh_crate_ui()

	_crate_reveal_in_progress = true
	_crate_reveal_skip_requested = false
	_crate_reveal_title.text = "OPENING %dx %s" % [items.size(), "PREMIUM CRATES" if is_premium_crate else "SUPPLY CRATES"]
	_crate_reveal_sub.text = "Sealed crates ready — opening 1 by 1..."
	_crate_reveal_sub.modulate = Color(0.84, 0.94, 1.0)
	_crate_reveal_coin_lbl.text = ProfileManager.format_coins(running_coins)
	_crate_reveal_skip_btn.visible = true
	_crate_reveal_skip_btn.disabled = false
	_crate_reveal_close_btn.visible = false
	_crate_reveal_equip_btn.visible = false
	_crate_reveal_equip_item = {}
	for c in _crate_reveal_body.get_children():
		c.queue_free()
	_crate_reveal_overlay.visible = true

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_crate_reveal_body.add_child(cc)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 10)
	cc.add_child(grid)

	var cards: Array[PanelContainer] = []
	for i in range(items.size()):
		var mc: PanelContainer = _make_mystery_crate_card(is_premium_crate, Vector2(156, 144), "#%d" % (i + 1))
		mc.scale = Vector2.ZERO
		grid.add_child(mc)
		cards.append(mc)

	# Stagger all 10 sealed mystery boxes onto screen simultaneously
	for i in range(cards.size()):
		var c_node: PanelContainer = cards[i]
		var stw := create_tween()
		stw.tween_interval(float(i) * 0.032)
		stw.tween_property(c_node, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	await get_tree().create_timer(float(cards.size()) * 0.032 + 0.24).timeout
	if not is_inside_tree():
		return

	await _run_batch_auto_reveal(cards, items, running_coins, is_premium_crate)


func _run_batch_auto_reveal(cards: Array[PanelContainer], items: Array, start_coins: int, is_premium_crate: bool) -> void:
	var running_coins: int = start_coins
	var revealed: Array[bool] = []
	for _r in range(cards.size()):
		revealed.append(false)

	for i in range(cards.size()):
		if not is_inside_tree():
			return
		if _crate_reveal_skip_requested:
			break
		var card: PanelContainer = cards[i]
		var item: Dictionary = items[i] as Dictionary
		var k: String = str(item.get("kind", "coins"))
		var is_big: bool = (k == "premium_skin" or k == "rare_skin" or k == "basic_skin" or k == "double_coins" or k == "dummy_gear" or k == "agent_unlock")

		var f1 := create_tween()
		f1.tween_property(card, "scale", Vector2(1.06, 1.06), 0.05)
		f1.tween_property(card, "scale:x", 0.0, 0.09).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await f1.finished
		if not is_inside_tree():
			return

		_populate_revealed_card_contents(card, item, false)
		revealed[i] = true
		if is_big:
			_play_crate_chime_sfx()
		else:
			_play_ui_pickup_sfx(0.95 + float(i) * 0.035, -3.0)

		var f2 := create_tween()
		f2.tween_property(card, "scale", Vector2(1.08 if is_big else 1.03, 1.08 if is_big else 1.03), 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		f2.tween_property(card, "scale", Vector2.ONE, 0.06)
		await f2.finished
		if not is_inside_tree():
			return

		running_coins += int(item.get("coins_won", 0))
		_crate_reveal_coin_lbl.text = ProfileManager.format_coins(running_coins)
		_crate_reveal_sub.text = "Opened %d / %d" % [i + 1, items.size()]

		if _crate_reveal_skip_requested:
			break
		await get_tree().create_timer(0.28 if is_big else 0.11).timeout

	if not is_inside_tree():
		return

	# Flip any remaining cards immediately if user pressed SKIP
	for i in range(cards.size()):
		if not revealed[i]:
			_populate_revealed_card_contents(cards[i], items[i] as Dictionary, false)
			cards[i].scale = Vector2.ONE

	_crate_reveal_in_progress = false
	_crate_spinning = false
	_crate_reveal_skip_btn.visible = false
	_crate_reveal_coin_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
	_crate_coin_lbl.text = _crate_reveal_coin_lbl.text
	_crate_reveal_title.text = "ALL %d CRATES OPENED!" % items.size()

	# Gather Big Wins (skins, dummy gear, agent unlocks, 2x coins — duplicates convert on spotlight)
	var big_wins: Array[Dictionary] = []
	for raw_it in items:
		var it: Dictionary = raw_it as Dictionary
		var kk: String = str(it.get("kind", "coins"))
		if kk == "premium_skin" or kk == "rare_skin" or kk == "basic_skin" or kk == "double_coins" or kk == "dummy_gear" or kk == "agent_unlock":
			big_wins.append(it)

	big_wins.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var pa: int = _crate_bigwin_rank(a)
		var pb: int = _crate_bigwin_rank(b)
		if pa != pb:
			return pa < pb
		return (not bool(a.get("is_duplicate", false))) and bool(b.get("is_duplicate", false))
	)

	var best_eq: Dictionary = {}
	for bw in big_wins:
		if _is_crate_equipable_item(bw):
			best_eq = bw
			break
	_crate_reveal_equip_item = best_eq
	_configure_equip_button(_crate_reveal_equip_btn, best_eq)
	_crate_reveal_close_btn.text = "COLLECT ALL"
	_crate_reveal_close_btn.visible = true

	var act_ui: Dictionary = _crate_premium_ui if is_premium_crate else _crate_supply_ui
	var sl: Label = act_ui.get("status_lbl") as Label
	if not big_wins.is_empty():
		_crate_reveal_sub.text = "JACKPOT! Pulled %d Special Drop(s)!" % big_wins.size()
		_crate_reveal_sub.modulate = Color(1.0, 0.88, 0.28)
		if is_instance_valid(sl):
			sl.text = "10x Pull: %s" % str(big_wins[0].get("label", "Big Drop!"))
			sl.modulate = big_wins[0].get("color", Color(1.0, 0.84, 0.24)) as Color
	else:
		var total_c: int = 0
		for raw_c in items:
			total_c += int((raw_c as Dictionary).get("coins_won", 0))
		_crate_reveal_sub.text = "Total NC Gained: +%s NC" % ProfileManager.format_coins(total_c)
		_crate_reveal_sub.modulate = Color(0.55, 1.0, 0.72)
		if is_instance_valid(sl):
			sl.text = "10x Supply Bonus: +%s NC" % ProfileManager.format_coins(total_c)
			sl.modulate = Color(0.55, 1.0, 0.72)

	_refresh_crate_ui()
	_update_ach_badge()
	_refresh_agent_select_ui()

	if not big_wins.is_empty():
		await get_tree().create_timer(0.32).timeout
		if is_inside_tree() and _crate_reveal_overlay.visible:
			_show_big_win_spotlight(big_wins)


func _crate_bigwin_rank(item: Dictionary) -> int:
	match str(item.get("kind", "coins")):
		"agent_unlock":
			return 0
		"premium_skin":
			return 1
		"rare_skin":
			return 2
		"double_coins":
			return 3
		"basic_skin":
			return 4
		"dummy_gear":
			return 5
		_:
			return 6


func _show_big_win_spotlight(big_wins: Array) -> void:
	if big_wins.is_empty():
		return
	var top_it: Dictionary = big_wins[0] as Dictionary
	var k: String = str(top_it.get("kind", "basic_skin"))
	var accent: Color = top_it.get("color", Color(1.0, 0.84, 0.22)) as Color
	_crate_bigwin_accent = accent

	if big_wins.size() > 1:
		_crate_bigwin_title.text = "★ MEGA JACKPOT! (%d BIG DROPS) ★" % big_wins.size()
	elif k == "agent_unlock":
		_crate_bigwin_title.text = "★ ALL AGENTS OWNED! ★" if bool(top_it.get("is_duplicate", false)) else "★ NEW AGENT UNLOCKED! ★"
	elif k == "premium_skin":
		_crate_bigwin_title.text = "★ LEGENDARY PREMIUM SKIN! ★"
	elif k == "rare_skin":
		_crate_bigwin_title.text = "◆ RARE GUN SKIN UNLOCKED! ◆"
	elif k == "double_coins":
		_crate_bigwin_title.text = "★ 2x NC JACKPOT! ★"
	elif k == "dummy_gear":
		_crate_bigwin_title.text = "★ NEW COSMETIC UNLOCKED! ★"
	else:
		_crate_bigwin_title.text = "● COMMON GUN SKIN UNLOCKED! ●"
	_crate_bigwin_title.modulate = accent

	var names: PackedStringArray = PackedStringArray()
	for raw_bw in big_wins:
		var bw: Dictionary = raw_bw as Dictionary
		names.append(str(bw.get("label", "Reward")))
	_crate_bigwin_sub.text = "  •  ".join(names)

	for c in _crate_bigwin_cards_row.get_children():
		c.queue_free()

	var show_n: int = mini(big_wins.size(), 4)
	var cw: float = 220.0 if show_n <= 2 else (196.0 if show_n == 3 else 178.0)
	var use_large: bool = (show_n <= 3)
	for i in range(show_n):
		var c := PanelContainer.new()
		c.custom_minimum_size = Vector2(cw, 214)
		c.pivot_offset = Vector2(cw * 0.5, 107.0)
		c.scale = Vector2(0.2, 0.2)
		var bw_item: Dictionary = big_wins[i] as Dictionary
		_populate_revealed_card_contents(c, bw_item, use_large)
		_crate_bigwin_cards_row.add_child(c)
		var ctw := create_tween()
		ctw.tween_interval(float(i) * 0.08)
		ctw.tween_property(c, "scale", Vector2(1.06, 1.06), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ctw.tween_property(c, "scale", Vector2.ONE, 0.10)

		if bool(bw_item.get("is_duplicate", false)):
			var conv_tw := c.create_tween()
			conv_tw.tween_interval(0.72 + float(i) * 0.14)
			conv_tw.tween_property(c, "scale", Vector2(1.09, 1.09), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			conv_tw.tween_property(c, "scale:x", 0.0, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			conv_tw.tween_callback(func():
				if not is_instance_valid(c):
					return
				_populate_converted_coins_card(c, bw_item, use_large)
				_play_ui_pickup_sfx(1.18, 2.0)
				if big_wins.size() == 1 and is_instance_valid(_crate_bigwin_title):
					_crate_bigwin_title.text = "★ DUPLICATE → NC! ★"
					_crate_bigwin_title.modulate = Color(1.0, 0.86, 0.24)
			)
			conv_tw.tween_property(c, "scale", Vector2(1.10, 1.10), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			conv_tw.tween_property(c, "scale", Vector2.ONE, 0.08)

	_crate_bigwin_best_item = {}
	for raw_bw2 in big_wins:
		var bw2: Dictionary = raw_bw2 as Dictionary
		if _is_crate_equipable_item(bw2):
			_crate_bigwin_best_item = bw2
			break
	_configure_equip_button(_crate_bigwin_equip_btn, _crate_bigwin_best_item)

	_crate_bigwin_overlay.visible = true
	_crate_bigwin_angle = 0.0
	_play_crate_chime_sfx()

	_crate_bigwin_flash.color = Color(1.0, 0.96, 0.72, 0.78)
	var fl_tw := create_tween()
	fl_tw.tween_property(_crate_bigwin_flash, "color:a", 0.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


# ==============================================================================
# 100 ACHIEVEMENTS OVERLAY (MAIN + SUB-ACHIEVEMENTS)
# ==============================================================================

func _update_ach_badge() -> void:
	if not is_instance_valid(_ach_top_btn):
		return
	var unclaimed: int = AchievementManager.get_unclaimed_count()
	var lbl_txt: String = ("ACHIEVEMENTS (%d)" % unclaimed) if unclaimed > 0 else "ACHIEVEMENTS"
	if _ach_top_btn.has_meta("card_label"):
		var cl: Label = _ach_top_btn.get_meta("card_label") as Label
		if is_instance_valid(cl):
			cl.text = lbl_txt
	else:
		_ach_top_btn.text = lbl_txt
	_ach_top_btn.modulate = Color(1.0, 0.92, 0.55) if unclaimed > 0 else Color.WHITE


func _build_achievements_overlay() -> void:
	_ach_overlay = ColorRect.new()
	_ach_overlay.z_index = 264
	_ach_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ach_overlay.color = Color(0.02, 0.03, 0.06, 0.92)
	_ach_overlay.visible = false
	add_child(_ach_overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ach_overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(980, 590)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 16, 14))
	cc.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	card.add_child(root_v)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 12)
	root_v.add_child(hdr)

	_ach_header_lbl = Label.new()
	_ach_header_lbl.text = "ACHIEVEMENTS (0 / 100)"
	_ach_header_lbl.add_theme_font_size_override("font_size", 20)
	_ach_header_lbl.modulate = Color(0.86, 0.70, 1.0)
	_ach_header_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(_ach_header_lbl)

	_ach_coin_lbl = _add_coin_icon_label(hdr, ProfileManager.format_coins(ProfileManager.coins), 22, 18, Color(1.0, 0.90, 0.30), false)

	var close_btn := _make_arcade_button("CLOSE", Color(0.92, 0.34, 0.34), 38.0, 15, Color(0.26, 0.08, 0.10, 0.96))
	close_btn.custom_minimum_size = Vector2(105, 38)
	close_btn.pressed.connect(func():
		_ach_overlay.visible = false
		_hub_container.visible = true
		_update_ach_badge()
	)
	hdr.add_child(close_btn)

	# Category Filter Bar
	var f_row := HBoxContainer.new()
	f_row.add_theme_constant_override("separation", 6)
	root_v.add_child(f_row)

	_ach_filter_btns.clear()
	for cat in ["All", "Blast 500", "GunMaster", "Agents", "Combat", "Pickups", "Economy"]:
		var fb := Button.new()
		fb.text = cat
		fb.custom_minimum_size = Vector2(0, 32)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.pressed.connect(func():
			_ach_filter = cat
			_refresh_achievements_list()
		)
		f_row.add_child(fb)
		_ach_filter_btns[cat] = fb

	# Scrollable Achievements List
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.mouse_filter = Control.MOUSE_FILTER_PASS
	root_v.add_child(sc)

	_ach_list_box = VBoxContainer.new()
	_ach_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ach_list_box.add_theme_constant_override("separation", 7)
	_ach_list_box.mouse_filter = Control.MOUSE_FILTER_PASS
	sc.add_child(_ach_list_box)


func _open_achievements_overlay() -> void:
	_ach_collapsed_parents.clear()
	_hub_container.visible = false
	_ach_overlay.visible = true
	AchievementManager.record_agent_or_skin_change()
	_refresh_achievements_list()


func _refresh_achievements_list() -> void:
	if not is_instance_valid(_ach_list_box):
		return
	var done_c: int = AchievementManager.get_completed_count()
	var tot_c: int = AchievementManager.definitions.size()
	if is_instance_valid(_ach_header_lbl):
		_ach_header_lbl.text = "ACHIEVEMENTS  —  %d / %d COMPLETED" % [done_c, tot_c]
	if is_instance_valid(_ach_coin_lbl):
		_ach_coin_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
	for cat in _ach_filter_btns.keys():
		var b: Button = _ach_filter_btns[cat] as Button
		UIStyle.style_layer_button(b, "gold" if str(cat) == _ach_filter else "dark", "", 10, 4)
		b.add_theme_font_size_override("font_size", 13)
		b.modulate = Color.WHITE

	for c in _ach_list_box.get_children():
		c.queue_free()

	var parent_child_counts: Dictionary = {}
	for d in AchievementManager.definitions:
		var pid_str: String = str(d.get("parent", ""))
		if not pid_str.is_empty():
			parent_child_counts[pid_str] = int(parent_child_counts.get(pid_str, 0)) + 1

	for d in AchievementManager.definitions:
		if _ach_filter != "All" and str(d["category"]) != _ach_filter:
			continue
		var aid: String = str(d["id"])
		var parent_id: String = str(d.get("parent", ""))
		var is_sub: bool = not parent_id.is_empty()
		if _ach_filter == "All" and is_sub and bool(_ach_collapsed_parents.get(parent_id, true)):
			continue
		var has_children: bool = (not is_sub) and int(parent_child_counts.get(aid, 0)) > 0
		var is_collapsed: bool = bool(_ach_collapsed_parents.get(aid, true))
		var has_skin: bool = not str(d.get("reward_skin", "")).is_empty()
		var has_agent: bool = int(d.get("reward_agent", -1)) >= 0
		var has_face: bool = not str(d.get("reward_face", "")).is_empty()
		var prog: int = AchievementManager.get_progress(aid)
		var target: int = maxi(1, int(d["target"]))
		var completed: bool = AchievementManager.is_completed(aid)
		var claimed_b: bool = AchievementManager.is_claimed(aid)

		var outer := HBoxContainer.new()
		outer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		outer.mouse_filter = Control.MOUSE_FILTER_PASS
		_ach_list_box.add_child(outer)
		if is_sub:
			var indent := Control.new()
			indent.custom_minimum_size = Vector2(28, 0)
			indent.mouse_filter = Control.MOUSE_FILTER_IGNORE
			outer.add_child(indent)

		var pcard := PanelContainer.new()
		pcard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pcard.custom_minimum_size = Vector2(0, 68)
		pcard.mouse_filter = Control.MOUSE_FILTER_PASS
		var ach_var: String = "green" if claimed_b else ("gold" if completed else ("sky" if (has_skin or has_agent) else "blue"))
		pcard.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox(ach_var, 20, 12))
		outer.add_child(pcard)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		pcard.add_child(row)

		if _ach_filter == "All" and has_children:
			var toggle_btn := Button.new()
			toggle_btn.text = ("▶ %d" % int(parent_child_counts[aid])) if is_collapsed else ("▼ %d" % int(parent_child_counts[aid]))
			toggle_btn.custom_minimum_size = Vector2(54, 34)
			toggle_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			toggle_btn.mouse_filter = Control.MOUSE_FILTER_PASS
			UIStyle.style_layer_button(toggle_btn, "purple", "", 8, 4)
			toggle_btn.add_theme_font_size_override("font_size", 12)
			var cap_aid: String = aid
			toggle_btn.pressed.connect(func():
				_ach_collapsed_parents[cap_aid] = not bool(_ach_collapsed_parents.get(cap_aid, true))
				_refresh_achievements_list()
			)
			row.add_child(toggle_btn)

		var info_v := VBoxContainer.new()
		info_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_v.add_theme_constant_override("separation", 3)
		info_v.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(info_v)

		var title_l := Label.new()
		var prefix: String = "↳ " if is_sub else ("★ MAIN: " if has_skin else "")
		title_l.text = "%s%s" % [prefix, str(d["title"])]
		title_l.add_theme_font_size_override("font_size", 14 if is_sub else 15)
		title_l.modulate = Color(1.0, 0.88, 0.34) if (completed or has_skin) else Color(0.94, 0.96, 1.0)
		title_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_v.add_child(title_l)

		var desc_l := Label.new()
		desc_l.text = str(d["desc"])
		desc_l.add_theme_font_size_override("font_size", 11)
		desc_l.modulate = Color(0.74, 0.82, 0.92)
		desc_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info_v.add_child(desc_l)

		var pb := ProgressBar.new()
		pb.min_value = 0.0
		pb.max_value = float(target)
		pb.value = float(mini(prog, target))
		pb.show_percentage = false
		pb.custom_minimum_size = Vector2(0, 8)
		pb.mouse_filter = Control.MOUSE_FILTER_PASS
		var pb_bg := StyleBoxFlat.new()
		pb_bg.bg_color = Color(0.04, 0.06, 0.10, 0.95)
		pb_bg.set_corner_radius_all(4)
		var pb_fg := StyleBoxFlat.new()
		pb_fg.bg_color = Color(0.32, 0.96, 0.54) if completed else Color(0.38, 0.78, 1.0)
		pb_fg.set_corner_radius_all(4)
		pb.add_theme_stylebox_override("background", pb_bg)
		pb.add_theme_stylebox_override("fill", pb_fg)
		info_v.add_child(pb)

		var rew_v := VBoxContainer.new()
		rew_v.custom_minimum_size = Vector2(185, 0)
		rew_v.alignment = BoxContainer.ALIGNMENT_CENTER
		rew_v.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(rew_v)

		_add_coin_icon_label(rew_v, "+%s" % ProfileManager.format_coins(int(d["reward_coins"])), 16, 13, Color(1.0, 0.86, 0.28), false, BoxContainer.ALIGNMENT_END)

		if has_skin:
			var sk_pair: String = str(d["reward_skin"])
			var parts: PackedStringArray = sk_pair.split(":")
			if parts.size() == 2:
				var swid: int = int(parts[0])
				var sskey: String = parts[1]
				var sk_lbl := Label.new()
				sk_lbl.text = "★ %s (%s)" % [WeaponData.get_weapon(swid, 0, 0).display_name, ProfileManager.get_gun_skin_name(swid, sskey)]
				sk_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				sk_lbl.add_theme_font_size_override("font_size", 11)
				sk_lbl.modulate = Color(1.0, 0.62, 0.98)
				rew_v.add_child(sk_lbl)
		if has_agent:
			var agent_lbl := Label.new()
			agent_lbl.text = "UNLOCK: %s" % str(AgentData.get_agent(int(d["reward_agent"])).get("agent_name", "Agent"))
			agent_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			agent_lbl.add_theme_font_size_override("font_size", 11)
			agent_lbl.modulate = Color(0.38, 0.92, 0.66)
			rew_v.add_child(agent_lbl)
		if has_face:
			var face_lbl := Label.new()
			face_lbl.text = "HEAD: %s" % ProfileManager.get_shop_face_name(str(d["reward_face"]))
			face_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			face_lbl.add_theme_font_size_override("font_size", 11)
			face_lbl.modulate = Color(0.45, 0.92, 1.0)
			rew_v.add_child(face_lbl)

		var act := Button.new()
		act.custom_minimum_size = Vector2(118, 42)
		act.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if claimed_b:
			act.text = "CLAIMED ✓"
			act.disabled = true
			UIStyle.style_layer_button(act, "green", "", 10, 6)
			act.add_theme_font_size_override("font_size", 13)
		elif completed:
			act.text = "CLAIM"
			UIStyle.style_layer_button(act, "gold", "", 10, 6)
			act.add_theme_font_size_override("font_size", 13)
			act.pressed.connect(func():
				var cr: Dictionary = AchievementManager.claim_achievement(aid)
				if bool(cr.get("ok", false)):
					SettingsManager.play_ui_purchase()
					_refresh_achievements_list()
					_update_ach_badge()
			)
		else:
			act.text = "%d / %d" % [mini(prog, target), target]
			act.disabled = true
			UIStyle.style_layer_button(act, "dark", "", 10, 6)
			act.add_theme_font_size_override("font_size", 13)
		row.add_child(act)


# ==============================================================================
# COIN SHOP OVERLAY (PLAY STORE PACKS DESIGN & PURCHASE POPUP)
# ==============================================================================

func _build_coin_shop_overlay() -> void:
	_coin_shop_overlay = ColorRect.new()
	_coin_shop_overlay.z_index = 268
	_coin_shop_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_coin_shop_overlay.color = Color(0.02, 0.03, 0.06, 0.92)
	_coin_shop_overlay.visible = false
	add_child(_coin_shop_overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_coin_shop_overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(960, 565)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 16, 14))
	cc.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	card.add_child(root_v)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_v.add_child(hdr)

	var hdr_icon := TextureRect.new()
	hdr_icon.texture = _get_coin_icon()
	hdr_icon.custom_minimum_size = Vector2(22, 34)
	hdr_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hdr_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr.add_child(hdr_icon)

	var title := Label.new()
	title.text = "NC SHOP"
	title.add_theme_font_size_override("font_size", 22)
	title.modulate = Color(1.0, 0.88, 0.30)
	hdr.add_child(title)

	var store_pill := PanelContainer.new()
	store_pill.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("green", Color.WHITE, 12, 6))
	store_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hdr.add_child(store_pill)

	var sp_lbl := Label.new()
	sp_lbl.text = "NAMELESS CLASH CASH (NC)  •  PLAY STORE PREVIEW"
	sp_lbl.add_theme_font_size_override("font_size", 11)
	sp_lbl.modulate = Color(0.56, 1.0, 0.72)
	store_pill.add_child(sp_lbl)

	var hdr_spacer := Control.new()
	hdr_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(hdr_spacer)

	_coin_shop_coin_lbl = _add_coin_icon_label(hdr, ProfileManager.format_coins(ProfileManager.coins), 22, 19, Color(1.0, 0.90, 0.30), false)

	var close_btn := _make_arcade_button("CLOSE", Color(0.92, 0.34, 0.34), 38.0, 15, Color(0.26, 0.08, 0.10, 0.96))
	close_btn.custom_minimum_size = Vector2(105, 38)
	close_btn.pressed.connect(func():
		_coin_shop_overlay.visible = false
		if is_instance_valid(_coin_shop_return_overlay):
			_coin_shop_return_overlay.visible = true
			if _coin_shop_return_overlay == _shop_overlay:
				_refresh_shop_skins()
			elif _coin_shop_return_overlay == _crate_overlay:
				_refresh_crate_ui()
		else:
			_hub_container.visible = true
		_coin_shop_return_overlay = null
	)
	hdr.add_child(close_btn)

	if ProfileManager.BETA_RELEASE_MODE:
		var cs_cc := CenterContainer.new()
		cs_cc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cs_cc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		root_v.add_child(cs_cc)
		var cs_lbl := Label.new()
		cs_lbl.text = "COMING SOON"
		cs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cs_lbl.add_theme_font_size_override("font_size", 40)
		cs_lbl.modulate = Color(1.0, 0.86, 0.32)
		cs_cc.add_child(cs_lbl)
	else:
		# 3x2 Pack Grid
		_coin_shop_grid = GridContainer.new()
		_coin_shop_grid.columns = 3
		_coin_shop_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_coin_shop_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_coin_shop_grid.add_theme_constant_override("h_separation", 14)
		_coin_shop_grid.add_theme_constant_override("v_separation", 12)
		root_v.add_child(_coin_shop_grid)

		_refresh_coin_shop_grid()

		var foot := Label.new()
		foot.text = "Play Store Preview Mode — No real payment API connected yet. Purchases grant Nameless Clash Cash (NC) immediately for testing."
		foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		foot.add_theme_font_size_override("font_size", 12)
		foot.modulate = Color(0.68, 0.78, 0.92)
		root_v.add_child(foot)


func _refresh_coin_shop_grid() -> void:
	if not is_instance_valid(_coin_shop_grid):
		return
	for c in _coin_shop_grid.get_children():
		c.queue_free()

	for p in ProfileManager.get_coin_shop_packs():
		var sku: String = str(p["sku"])
		var pname: String = str(p["name"])
		var base_c: int = int(p["coins"])
		var bonus_c: int = int(p["bonus_coins"])
		var total_c: int = base_c + bonus_c
		var price_usd: String = str(p["price_usd"])
		var tag_txt: String = str(p.get("tag", ""))
		var tier: int = int(p.get("tier", 0))
		var accent: Color = p.get("accent", Color(1.0, 0.84, 0.24)) as Color

		var pcard := PanelContainer.new()
		pcard.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pcard.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pcard.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox(_variant_for_color(accent), Color.WHITE, 12, 10))
		_coin_shop_grid.add_child(pcard)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		pcard.add_child(vb)

		var top_r := HBoxContainer.new()
		top_r.add_theme_constant_override("separation", 6)
		vb.add_child(top_r)

		var nl := Label.new()
		nl.text = pname.to_upper()
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.add_theme_font_size_override("font_size", 14)
		nl.modulate = accent.lightened(0.25)
		top_r.add_child(nl)

		if not tag_txt.is_empty():
			var tpill := PanelContainer.new()
			tpill.size_flags_horizontal = Control.SIZE_SHRINK_END
			tpill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var tsb := StyleBoxFlat.new()
			tsb.bg_color = accent.darkened(0.55)
			tsb.border_color = accent
			tsb.set_border_width_all(1)
			tsb.set_corner_radius_all(6)
			tsb.content_margin_left = 7.0
			tsb.content_margin_right = 7.0
			tsb.content_margin_top = 1.5
			tsb.content_margin_bottom = 1.5
			tpill.add_theme_stylebox_override("panel", tsb)
			var tlbl := Label.new()
			tlbl.text = tag_txt
			tlbl.add_theme_font_size_override("font_size", 10)
			tlbl.modulate = Color(1.0, 0.96, 0.80)
			tpill.add_child(tlbl)
			top_r.add_child(tpill)

		var gfx := Control.new()
		gfx.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gfx.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gfx.custom_minimum_size = Vector2(0, 74)
		gfx.draw.connect(func(): _draw_coin_pack_graphic(gfx, tier, accent))
		vb.add_child(gfx)

		var amt_lbl: Label = _add_coin_icon_label(vb, ProfileManager.format_coins(total_c), 24, 22, Color(1.0, 0.90, 0.34), true)
		amt_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.02, 0.95))
		amt_lbl.add_theme_constant_override("outline_size", 2)

		var sub_lbl := Label.new()
		sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub_lbl.add_theme_font_size_override("font_size", 11)
		if bonus_c > 0:
			sub_lbl.text = "%s + %s BONUS NC" % [ProfileManager.format_coins(base_c), ProfileManager.format_coins(bonus_c)]
			sub_lbl.modulate = Color(0.52, 1.0, 0.68)
		else:
			sub_lbl.text = "INSTANT DELIVERY"
			sub_lbl.modulate = Color(0.72, 0.84, 0.96)
		vb.add_child(sub_lbl)

		var buy_btn := _make_arcade_button("BUY  %s" % price_usd, Color(0.38, 1.0, 0.58), 40.0, 16, Color(0.09, 0.34, 0.17, 0.98))
		buy_btn.custom_minimum_size = Vector2(0, 40)
		buy_btn.pressed.connect(_on_buy_coin_pack.bind(sku))
		vb.add_child(buy_btn)


func _draw_coin_pack_graphic(ctrl: Control, tier: int, accent: Color) -> void:
	var w: float = ctrl.size.x
	var h: float = ctrl.size.y
	if w <= 4.0 or h <= 4.0:
		return
	var center := Vector2(w * 0.5, h * 0.53)
	var r: float = minf(w, h) * 0.42
	ctrl.draw_circle(center, r, Color(accent.r, accent.g, accent.b, 0.14))
	ctrl.draw_circle(center, r * 0.65, Color(accent.r, accent.g, accent.b, 0.22))

	var coin_tex: Texture2D = _get_coin_icon()
	if coin_tex == null:
		return

	var tex_sz: Vector2 = coin_tex.get_size()
	var aspect: float = (tex_sz.x / tex_sz.y) if tex_sz.y > 0.0 else 0.60
	var scale_f: float = clampf(h / 74.0, 0.85, 1.35)

	# Each entry is Vector4(offset_x, offset_y, bill_height, rotation_radians)
	var bills: Array = []
	match tier:
		0:
			bills = [
				Vector4(-10.0, 2.0, 48.0, -0.18),
				Vector4(10.0, -2.0, 52.0, 0.14)
			]
		1:
			bills = [
				Vector4(-22.0, 5.0, 46.0, -0.28),
				Vector4(22.0, 5.0, 46.0, 0.28),
				Vector4(0.0, -3.0, 54.0, 0.0)
			]
		2:
			bills = [
				Vector4(-32.0, 8.0, 44.0, -0.36),
				Vector4(32.0, 8.0, 44.0, 0.36),
				Vector4(-16.0, 2.0, 48.0, -0.16),
				Vector4(16.0, 2.0, 48.0, 0.16),
				Vector4(0.0, -5.0, 56.0, 0.0)
			]
		3:
			bills = [
				Vector4(-42.0, 10.0, 42.0, -0.44),
				Vector4(42.0, 10.0, 42.0, 0.44),
				Vector4(-26.0, 6.0, 46.0, -0.28),
				Vector4(26.0, 6.0, 46.0, 0.28),
				Vector4(-13.0, 0.0, 50.0, -0.12),
				Vector4(13.0, 0.0, 50.0, 0.12),
				Vector4(0.0, -6.0, 58.0, 0.0)
			]
		4:
			bills = [
				Vector4(-46.0, 10.0, 42.0, -0.46),
				Vector4(46.0, 10.0, 42.0, 0.46),
				Vector4(-20.0, 8.0, 46.0, -0.20),
				Vector4(20.0, 8.0, 46.0, 0.20),
				Vector4(-32.0, 0.0, 48.0, -0.30),
				Vector4(32.0, 0.0, 48.0, 0.30),
				Vector4(-11.0, -3.0, 52.0, -0.10),
				Vector4(11.0, -3.0, 52.0, 0.10),
				Vector4(0.0, -7.0, 58.0, 0.0)
			]
		_:
			bills = [
				Vector4(-54.0, 12.0, 40.0, -0.52),
				Vector4(54.0, 12.0, 40.0, 0.52),
				Vector4(-34.0, 9.0, 44.0, -0.34),
				Vector4(34.0, 9.0, 44.0, 0.34),
				Vector4(0.0, 8.0, 48.0, 0.0),
				Vector4(-40.0, 1.0, 46.0, -0.38),
				Vector4(40.0, 1.0, 46.0, 0.38),
				Vector4(-18.0, -2.0, 52.0, -0.16),
				Vector4(18.0, -2.0, 52.0, 0.16),
				Vector4(-8.0, -5.0, 56.0, -0.06),
				Vector4(6.0, -7.0, 60.0, 0.05)
			]

	for raw_v in bills:
		var v: Vector4 = raw_v as Vector4
		var bh: float = v.z * scale_f
		var bw: float = bh * aspect
		var bill_pos: Vector2 = center + Vector2(v.x * scale_f, v.y * scale_f)
		ctrl.draw_set_transform(bill_pos, v.w)
		ctrl.draw_texture_rect(coin_tex, Rect2(Vector2(-bw * 0.5, -bh * 0.5), Vector2(bw, bh)), false)
	ctrl.draw_set_transform(Vector2.ZERO, 0.0)

	var spark_pts: Array = [Vector2(-r * 0.85, -r * 0.55), Vector2(r * 0.85, -r * 0.45), Vector2(0.0, -r * 0.92)]
	for raw_sp in spark_pts:
		var sp: Vector2 = raw_sp as Vector2
		var p: Vector2 = center + sp
		var sc: Color = Color(1.0, 0.96, 0.65, 0.88)
		ctrl.draw_line(p + Vector2(-4.0, 0.0), p + Vector2(4.0, 0.0), sc, 1.8)
		ctrl.draw_line(p + Vector2(0.0, -4.0), p + Vector2(0.0, 4.0), sc, 1.8)


func _build_coin_purchase_popup() -> void:
	_coin_purchase_popup = ColorRect.new()
	_coin_purchase_popup.z_index = 72
	_coin_purchase_popup.set_anchors_preset(Control.PRESET_FULL_RECT)
	_coin_purchase_popup.color = Color(0.01, 0.02, 0.05, 0.84)
	_coin_purchase_popup.visible = false
	add_child(_coin_purchase_popup)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_coin_purchase_popup.add_child(cc)

	_coin_purchase_card = PanelContainer.new()
	_coin_purchase_card.custom_minimum_size = Vector2(470, 380)
	_coin_purchase_card.pivot_offset = Vector2(235.0, 190.0)
	_coin_purchase_card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 18, 16))
	cc.add_child(_coin_purchase_card)

	_coin_purchase_body = VBoxContainer.new()
	_coin_purchase_body.alignment = BoxContainer.ALIGNMENT_CENTER
	_coin_purchase_body.add_theme_constant_override("separation", 10)
	_coin_purchase_card.add_child(_coin_purchase_body)


func _open_coin_shop(return_overlay: Control = null) -> void:
	if _crate_spinning:
		return
	_coin_shop_return_overlay = return_overlay
	_hub_container.visible = false
	if is_instance_valid(_shop_overlay):
		_shop_overlay.visible = false
	if is_instance_valid(_crate_overlay):
		_crate_overlay.visible = false
	if is_instance_valid(_coin_shop_coin_lbl):
		_coin_shop_coin_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
	_refresh_coin_shop_grid()
	_coin_shop_overlay.visible = true


func _on_buy_coin_pack(sku: String) -> void:
	var receipt: Dictionary = ProfileManager.purchase_coin_pack(sku)
	if not bool(receipt.get("ok", false)):
		return
	SettingsManager.play_ui_purchase()
	if is_instance_valid(_coin_shop_coin_lbl):
		_coin_shop_coin_lbl.text = ProfileManager.format_coins(ProfileManager.coins)
	_refresh_crate_ui()
	if is_instance_valid(_shop_overlay) and _coin_shop_return_overlay == _shop_overlay:
		_refresh_shop_skins()
	_show_coin_purchase_popup(receipt)


func _show_coin_purchase_popup(receipt: Dictionary) -> void:
	if not is_instance_valid(_coin_purchase_popup) or not is_instance_valid(_coin_purchase_body):
		return
	for c in _coin_purchase_body.get_children():
		c.queue_free()

	var accent: Color = receipt.get("accent", Color(1.0, 0.86, 0.28)) as Color
	var title := Label.new()
	title.text = "★ PURCHASE SUCCESSFUL! ★"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 24)
	title.modulate = Color(0.45, 1.0, 0.62)
	_coin_purchase_body.add_child(title)

	var pname_lbl := Label.new()
	pname_lbl.text = str(receipt.get("name", "NC Pack")).to_upper()
	pname_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pname_lbl.add_theme_font_size_override("font_size", 16)
	pname_lbl.modulate = accent.lightened(0.20)
	_coin_purchase_body.add_child(pname_lbl)

	var gfx := Control.new()
	gfx.custom_minimum_size = Vector2(280, 92)
	gfx.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var tier: int = int(receipt.get("tier", 0))
	gfx.draw.connect(func(): _draw_coin_pack_graphic(gfx, tier, accent))
	_coin_purchase_body.add_child(gfx)

	var total_c: int = int(receipt.get("total_coins", 0))
	var base_c: int = int(receipt.get("base_coins", 0))
	var bonus_c: int = int(receipt.get("bonus_coins", 0))
	var big_c_lbl: Label = _add_coin_icon_label(_coin_purchase_body, "+%s NC" % ProfileManager.format_coins(total_c), 34, 28, Color(1.0, 0.90, 0.32), true)
	big_c_lbl.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.02, 0.95))
	big_c_lbl.add_theme_constant_override("outline_size", 2)

	if bonus_c > 0:
		var bonus_lbl := Label.new()
		bonus_lbl.text = "Includes %s Base + %s Bonus NC!" % [ProfileManager.format_coins(base_c), ProfileManager.format_coins(bonus_c)]
		bonus_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bonus_lbl.add_theme_font_size_override("font_size", 13)
		bonus_lbl.modulate = Color(0.55, 1.0, 0.72)
		_coin_purchase_body.add_child(bonus_lbl)

	var rec_panel := PanelContainer.new()
	rec_panel.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("blue", Color.WHITE, 10, 8))
	_coin_purchase_body.add_child(rec_panel)

	var rec_lbl := Label.new()
	rec_lbl.text = "Google Play (Preview)  •  Paid %s\nOrder #%s" % [str(receipt.get("price_usd", "$0.99")), str(receipt.get("order_id", "GPA.DEMO"))]
	rec_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rec_lbl.add_theme_font_size_override("font_size", 12)
	rec_lbl.modulate = Color(0.78, 0.88, 0.98)
	rec_panel.add_child(rec_lbl)

	var bal_row := HBoxContainer.new()
	bal_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bal_row.add_theme_constant_override("separation", 6)
	_coin_purchase_body.add_child(bal_row)

	var b_pre := Label.new()
	b_pre.text = "New Balance:"
	b_pre.add_theme_font_size_override("font_size", 14)
	b_pre.modulate = Color(0.84, 0.92, 1.0)
	bal_row.add_child(b_pre)

	_add_coin_icon_label(bal_row, ProfileManager.format_coins(int(receipt.get("new_balance", ProfileManager.coins))), 20, 16, Color(1.0, 0.90, 0.34), true)

	var ok_btn := _make_arcade_button("COLLECT", Color(0.38, 1.0, 0.58), 44.0, 17, Color(0.09, 0.34, 0.17, 0.98))
	ok_btn.custom_minimum_size = Vector2(210, 44)
	ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok_btn.pressed.connect(func(): _coin_purchase_popup.visible = false)
	_coin_purchase_body.add_child(ok_btn)

	_coin_purchase_card.scale = Vector2(0.72, 0.72)
	_coin_purchase_popup.visible = true
	var tw := create_tween()
	tw.tween_property(_coin_purchase_card, "scale", Vector2(1.04, 1.04), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_coin_purchase_card, "scale", Vector2.ONE, 0.08)


func _build_leaderboard_overlay() -> void:
	_lb_overlay = ColorRect.new()
	_lb_overlay.z_index = 264
	_lb_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lb_overlay.color = Color(0.02, 0.03, 0.06, 0.92)
	_lb_overlay.visible = false
	add_child(_lb_overlay)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lb_overlay.add_child(cc)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1040, 610)
	card.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 16, 14))
	cc.add_child(card)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 10)
	card.add_child(root_v)

	# Header
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	root_v.add_child(hdr)

	var title_lbl := Label.new()
	title_lbl.text = "🏆 CAREER & TOP 10 LEADERBOARDS"
	title_lbl.add_theme_font_size_override("font_size", 22)
	title_lbl.modulate = Color(1.0, 0.84, 0.24)
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(title_lbl)

	_lb_solo_tab_btn = _make_arcade_button("SOLO CAREER", Color(1.0, 0.84, 0.24), 38.0, 13, Color(0.24, 0.18, 0.05, 0.98))
	_lb_solo_tab_btn.custom_minimum_size = Vector2(166, 38)
	_lb_solo_tab_btn.pressed.connect(func():
		_lb_category = "solo"
		_lb_selected_idx = 0
		_refresh_leaderboard_ui()
	)
	hdr.add_child(_lb_solo_tab_btn)

	_lb_local_tab_btn = _make_arcade_button("MULTIPLAYER", Color(1.0, 0.72, 0.22), 38.0, 13, Color(0.24, 0.14, 0.05, 0.98))
	_lb_local_tab_btn.custom_minimum_size = Vector2(166, 38)
	_lb_local_tab_btn.pressed.connect(func():
		_lb_category = "local"
		_lb_selected_idx = 0
		_refresh_leaderboard_ui()
	)
	hdr.add_child(_lb_local_tab_btn)

	var close_btn := _make_arcade_button("CLOSE", Color(0.92, 0.34, 0.34), 38.0, 14, Color(0.26, 0.08, 0.10, 0.96))
	close_btn.custom_minimum_size = Vector2(116, 38)
	close_btn.pressed.connect(func():
		_lb_overlay.visible = false
		_hub_container.visible = true
	)
	hdr.add_child(close_btn)

	# Career Summary Bar (gold-trimmed like Win Screen)
	var sum_panel := PanelContainer.new()
	sum_panel.custom_minimum_size = Vector2(0, 48)
	sum_panel.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox("gold", 20, 12))
	root_v.add_child(sum_panel)

	_lb_summary_lbl = Label.new()
	_lb_summary_lbl.add_theme_font_size_override("font_size", 14)
	_lb_summary_lbl.modulate = Color(1.0, 0.90, 0.45)
	_lb_summary_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sum_panel.add_child(_lb_summary_lbl)

	# Split: Left (10 Matches) + Right (Selected Match Details)
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 12)
	root_v.add_child(split)

	var lp_sb := UIStyle.make_panel_stylebox("cyan", 12, 10)

	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 0.42
	left_panel.add_theme_stylebox_override("panel", lp_sb)
	split.add_child(left_panel)

	var left_v := VBoxContainer.new()
	left_v.add_theme_constant_override("separation", 6)
	left_panel.add_child(left_v)

	var l_hdr := Label.new()
	l_hdr.text = "MATCH HISTORY (LATEST 10)"
	l_hdr.add_theme_font_size_override("font_size", 14)
	l_hdr.modulate = Color(1.0, 0.84, 0.24)
	left_v.add_child(l_hdr)

	var l_sc := ScrollContainer.new()
	l_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	l_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_v.add_child(l_sc)

	_lb_match_list_box = VBoxContainer.new()
	_lb_match_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lb_match_list_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lb_match_list_box.add_theme_constant_override("separation", 6)
	l_sc.add_child(_lb_match_list_box)

	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.size_flags_stretch_ratio = 0.58
	right_panel.add_theme_stylebox_override("panel", lp_sb)
	split.add_child(right_panel)

	var r_sc := ScrollContainer.new()
	r_sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_panel.add_child(r_sc)

	_lb_detail_box = VBoxContainer.new()
	_lb_detail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lb_detail_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_lb_detail_box.add_theme_constant_override("separation", 8)
	r_sc.add_child(_lb_detail_box)


func _open_leaderboard_overlay() -> void:
	_hub_container.visible = false
	_lb_overlay.visible = true
	_lb_selected_idx = 0
	_refresh_leaderboard_ui()


func _refresh_leaderboard_ui() -> void:
	if not is_instance_valid(_lb_match_list_box) or not is_instance_valid(_lb_detail_box):
		return
	if _lb_category == "top_kills":
		_lb_category = "solo"
	_lb_solo_tab_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if _lb_category == "solo" else Color(0.58, 0.56, 0.50, 0.78)
	_lb_local_tab_btn.modulate = Color(1.0, 1.0, 1.0, 1.0) if _lb_category == "local" else Color(0.58, 0.56, 0.50, 0.78)

	var matches: Array = []
	if _lb_category == "top_kills":
		matches = ProfileManager.get_top_kills_records()
		var solo_c: Dictionary = ProfileManager.get_career_data("solo").get("career", {}) as Dictionary
		var local_c: Dictionary = ProfileManager.get_career_data("local").get("career", {}) as Dictionary
		var tot_m: int = int(solo_c.get("matches", 0)) + int(local_c.get("matches", 0))
		var tot_w: int = int(solo_c.get("wins", 0)) + int(local_c.get("wins", 0))
		var tot_k: int = int(solo_c.get("kills", 0)) + int(local_c.get("kills", 0))
		var best_k: int = maxi(int(solo_c.get("best_kills", 0)), int(local_c.get("best_kills", 0)))
		var best_s: int = maxi(int(solo_c.get("best_score", 0)), int(local_c.get("best_score", 0)))
		_lb_summary_lbl.text = "MY TOP 10 KILLS (SOLO & MULTIPLAYER)   •   Total Matches: %d   |   Total Wins: %d   |   Total Kills: %d   |   Best Match Kills: %d   |   Best Score: %d" % [
			tot_m, tot_w, tot_k, best_k, best_s
		]
	else:
		var data: Dictionary = ProfileManager.get_career_data(_lb_category)
		var c: Dictionary = data.get("career", {}) as Dictionary
		matches = data.get("recent_matches", []) as Array
		var m_cnt: int = int(c.get("matches", 0))
		var wins: int = int(c.get("wins", 0))
		var kills: int = int(c.get("kills", 0))
		var deaths: int = int(c.get("deaths", 0))
		var assists: int = int(c.get("assists", 0))
		var win_pct: int = int(round((float(wins) / float(maxi(1, m_cnt))) * 100.0)) if m_cnt > 0 else 0
		var kd: float = float(kills) / float(maxi(1, deaths))
		_lb_summary_lbl.text = "Matches: %d   |   Wins: %d   |   Kills: %d   |   Deaths: %d   |   K/D: %.2f" % [
			m_cnt, wins, kills, deaths, kd
		]

	for ch in _lb_match_list_box.get_children():
		ch.queue_free()
	for ch in _lb_detail_box.get_children():
		ch.queue_free()

	if matches.is_empty():
		var cc_l := CenterContainer.new()
		cc_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cc_l.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var empty_l := Label.new()
		empty_l.text = "Play a match to see the results"
		empty_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_l.add_theme_font_size_override("font_size", 16)
		empty_l.modulate = Color(0.78, 0.76, 0.66, 0.78)
		cc_l.add_child(empty_l)
		_lb_match_list_box.add_child(cc_l)

		var cc_r := CenterContainer.new()
		cc_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cc_r.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var empty_r := Label.new()
		empty_r.text = "No match selected"
		empty_r.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty_r.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		empty_r.add_theme_font_size_override("font_size", 16)
		empty_r.modulate = Color(0.72, 0.74, 0.78, 0.68)
		cc_r.add_child(empty_r)
		_lb_detail_box.add_child(cc_r)
		return

	_lb_selected_idx = clampi(_lb_selected_idx, 0, matches.size() - 1)
	for i in range(matches.size()):
		var m: Dictionary = matches[i] as Dictionary
		var is_sel: bool = (i == _lb_selected_idx)
		var won: bool = bool(m.get("local_won", false))
		var cat_lbl: String = "MULTIPLAYER" if str(m.get("category", "solo")) == "local" else "SOLO"
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 74)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		UIStyle.style_card_button(btn, "gold" if is_sel else "blue", 16, 12, true)
		btn.add_theme_color_override("font_color", Color(1.0, 0.90, 0.42) if is_sel else (Color(0.84, 0.96, 0.72) if won else Color(0.88, 0.90, 0.96)))
		if _lb_category == "top_kills":
			var rank_prefix: String = "🏆 #1" if i == 0 else ("#%d" % [i + 1])
			btn.text = "%s  [%s]  %d KILLS  •  Score: %d  (%s)\n%s  •  %s  •  %s" % [
				rank_prefix,
				cat_lbl,
				int(m.get("kills", 0)),
				int(m.get("score", 0)),
				"WIN" if won else "LOSS",
				str(m.get("mode", "Match")),
				str(m.get("map_name", "Arena")),
				str(m.get("timestamp", ""))
			]
		else:
			btn.text = "%s  •  %s\n%s  •  %d Kills  •  %d Deaths" % [
				"VICTORY" if won else "DEFEAT",
				str(m.get("mode", "Match")),
				str(m.get("map_name", "Arena")),
				int(m.get("kills", 0)),
				int(m.get("deaths", 0))
			]
		var cap_i: int = i
		btn.pressed.connect(func():
			_lb_selected_idx = cap_i
			_refresh_leaderboard_ui()
		)
		_lb_match_list_box.add_child(btn)

	# Selected Match Details — Win Screen Table Style
	var sel: Dictionary = matches[_lb_selected_idx] as Dictionary
	var sel_won: bool = bool(sel.get("local_won", false))

	var win_banner := PanelContainer.new()
	win_banner.custom_minimum_size = Vector2(0, 66)
	win_banner.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("gold" if sel_won else "red", Color.WHITE, 18, 12))
	_lb_detail_box.add_child(win_banner)

	var wb_v := VBoxContainer.new()
	wb_v.add_theme_constant_override("separation", 2)
	win_banner.add_child(wb_v)

	var wb_title := Label.new()
	wb_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wb_title.text = str(sel.get("winner", "MATCH COMPLETE"))
	wb_title.add_theme_font_size_override("font_size", 19)
	wb_title.modulate = Color(1.0, 0.88, 0.30) if sel_won else Color(1.0, 0.58, 0.54)
	wb_v.add_child(wb_title)

	var wb_sub := Label.new()
	wb_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wb_sub.text = "%s  •  %s" % [str(sel.get("mode", "Match")), str(sel.get("map_name", "Arena"))]
	wb_sub.add_theme_font_size_override("font_size", 13)
	wb_sub.modulate = Color(0.84, 0.88, 0.94, 0.90)
	wb_v.add_child(wb_sub)

	# Scoreboard Table Header (exact Win Screen columns + SCORE)
	var hdr_panel := PanelContainer.new()
	hdr_panel.custom_minimum_size = Vector2(0, 48)
	hdr_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("topbar", 32, 12))
	_lb_detail_box.add_child(hdr_panel)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 6)
	hdr_panel.add_child(hdr_row)
	var col_specs: Array = [
		["RANK", 54, Color(1.0, 0.86, 0.34), HORIZONTAL_ALIGNMENT_CENTER],
		["PLAYER", 0, Color(0.92, 0.94, 0.98), HORIZONTAL_ALIGNMENT_LEFT],
		["KILLS", 54, Color(0.45, 0.96, 0.56), HORIZONTAL_ALIGNMENT_CENTER],
		["ASSISTS", 62, Color(0.42, 0.86, 1.0), HORIZONTAL_ALIGNMENT_CENTER],
		["DEATHS", 58, Color(1.0, 0.48, 0.46), HORIZONTAL_ALIGNMENT_CENTER],
		["COMBO", 58, Color(1.0, 0.84, 0.35), HORIZONTAL_ALIGNMENT_CENTER],
		["SCORE", 64, Color(1.0, 0.88, 0.28), HORIZONTAL_ALIGNMENT_CENTER]
	]
	for spec in col_specs:
		var h_lbl := Label.new()
		h_lbl.text = str(spec[0])
		if int(spec[1]) > 0:
			h_lbl.custom_minimum_size = Vector2(float(spec[1]), 0)
		else:
			h_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h_lbl.horizontal_alignment = spec[3]
		h_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		h_lbl.add_theme_font_size_override("font_size", 13)
		h_lbl.add_theme_color_override("font_color", spec[2])
		h_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		h_lbl.add_theme_constant_override("outline_size", 3)
		hdr_row.add_child(h_lbl)

	var rows: Array = sel.get("rankings", []) as Array
	if rows.is_empty():
		var no_r := Label.new()
		no_r.text = "No player scoreboard data."
		no_r.modulate = Color(0.70, 0.76, 0.86)
		_lb_detail_box.add_child(no_r)
	else:
		for ri in range(rows.size()):
			var rd: Dictionary = rows[ri] as Dictionary
			var is_me: bool = bool(rd.get("is_me", false))
			var is_bot: bool = bool(rd.get("is_bot", false))
			var is_first: bool = (ri == 0)

			var row_p := PanelContainer.new()
			row_p.custom_minimum_size = Vector2(0, 50)
			row_p.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox("gold" if is_first else ("sky" if is_me else "blue"), 20, 12))
			_lb_detail_box.add_child(row_p)

			var row_hb := HBoxContainer.new()
			row_hb.add_theme_constant_override("separation", 6)
			row_p.add_child(row_hb)

			var rank_col: Color = Color(1.0, 0.86, 0.28) if is_first else (Color(0.84, 0.88, 0.96) if ri == 1 else (Color(0.88, 0.62, 0.38) if ri == 2 else Color(0.68, 0.74, 0.86)))
			var rank_txt: String = "🏆 #1" if is_first else ("#%d" % [ri + 1])
			var p_tag: String = " (YOU)" if is_me else (" [BOT]" if is_bot else "")
			var cells: Array = [
				[rank_txt, 54, rank_col, HORIZONTAL_ALIGNMENT_CENTER],
				[str(rd.get("name", "Player")) + p_tag, 0, Color(0.45, 0.90, 1.0) if is_me else Color(0.94, 0.96, 1.0), HORIZONTAL_ALIGNMENT_LEFT],
				[str(int(rd.get("kills", 0))), 54, Color(0.48, 0.98, 0.58), HORIZONTAL_ALIGNMENT_CENTER],
				[str(int(rd.get("assists", 0))), 62, Color(0.46, 0.88, 1.0), HORIZONTAL_ALIGNMENT_CENTER],
				[str(int(rd.get("deaths", 0))), 58, Color(1.0, 0.50, 0.48), HORIZONTAL_ALIGNMENT_CENTER],
				[str(int(rd.get("max_combo", 0))), 58, Color(1.0, 0.86, 0.38), HORIZONTAL_ALIGNMENT_CENTER],
				[str(int(rd.get("score", 0))), 64, Color(1.0, 0.90, 0.36), HORIZONTAL_ALIGNMENT_CENTER]
			]
			for cell in cells:
				var c_lbl := Label.new()
				c_lbl.text = str(cell[0])
				if int(cell[1]) > 0:
					c_lbl.custom_minimum_size = Vector2(float(cell[1]), 0)
				else:
					c_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					c_lbl.clip_text = true
				c_lbl.horizontal_alignment = cell[3]
				c_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
				c_lbl.add_theme_font_size_override("font_size", 15)
				c_lbl.add_theme_color_override("font_color", cell[2])
				c_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
				c_lbl.add_theme_constant_override("outline_size", 3)
				row_hb.add_child(c_lbl)

	# Head-to-head breakdown tables: Whom I Killed vs Who Killed Me
	var h2h_row := HBoxContainer.new()
	h2h_row.add_theme_constant_override("separation", 10)
	_lb_detail_box.add_child(h2h_row)

	_add_h2h_card(h2h_row, "WHOM I KILLED", "KILLS", sel.get("killed_by_me", {}) as Dictionary, Color(0.45, 0.96, 0.56))
	_add_h2h_card(h2h_row, "WHO KILLED ME", "DEATHS", sel.get("killed_me", {}) as Dictionary, Color(1.0, 0.48, 0.46))


func _add_h2h_card(parent_row: HBoxContainer, title_txt: String, count_col_txt: String, counts_dict: Dictionary, accent: Color) -> void:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.custom_minimum_size = Vector2(0, 120)
	card.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("gold", Color.WHITE, 20, 15))
	parent_row.add_child(card)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	card.add_child(v)

	var hdr_p := PanelContainer.new()
	hdr_p.custom_minimum_size = Vector2(0, 34)
	var h_sb := StyleBoxFlat.new()
	h_sb.bg_color = Color(0.14, 0.12, 0.07, 0.95)
	h_sb.set_corner_radius_all(6)
	h_sb.content_margin_left = 10.0
	h_sb.content_margin_right = 10.0
	h_sb.content_margin_top = 6.0
	h_sb.content_margin_bottom = 6.0
	hdr_p.add_theme_stylebox_override("panel", h_sb)
	v.add_child(hdr_p)

	var hdr_hb := HBoxContainer.new()
	hdr_p.add_child(hdr_hb)

	var hdr := Label.new()
	hdr.text = title_txt
	hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_theme_font_override("font", UIStyle.FONT_MAIN)
	hdr.add_theme_font_size_override("font_size", 13)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.86, 0.34))
	hdr.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	hdr.add_theme_constant_override("outline_size", 2)
	hdr_hb.add_child(hdr)

	var cnt_hdr := Label.new()
	cnt_hdr.text = count_col_txt
	cnt_hdr.custom_minimum_size = Vector2(56, 0)
	cnt_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cnt_hdr.add_theme_font_override("font", UIStyle.FONT_MAIN)
	cnt_hdr.add_theme_font_size_override("font_size", 13)
	cnt_hdr.add_theme_color_override("font_color", accent)
	cnt_hdr.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	cnt_hdr.add_theme_constant_override("outline_size", 2)
	hdr_hb.add_child(cnt_hdr)

	if counts_dict.is_empty():
		var none_pad := MarginContainer.new()
		none_pad.add_theme_constant_override("margin_left", 10)
		none_pad.add_theme_constant_override("margin_top", 4)
		none_pad.add_theme_constant_override("margin_bottom", 4)
		v.add_child(none_pad)
		var none_l := Label.new()
		none_l.text = "None"
		none_l.add_theme_font_override("font", UIStyle.FONT_MAIN)
		none_l.add_theme_font_size_override("font_size", 14)
		none_l.add_theme_color_override("font_color", Color(0.76, 0.82, 0.92))
		none_l.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		none_l.add_theme_constant_override("outline_size", 2)
		none_pad.add_child(none_l)
		return

	var pairs: Array = []
	for k in counts_dict.keys():
		pairs.append({"name": str(k), "count": int(counts_dict[k])})
	pairs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["count"]) > int(b["count"])
	)
	for pi in range(pairs.size()):
		var p: Dictionary = pairs[pi] as Dictionary
		var row_p := PanelContainer.new()
		row_p.custom_minimum_size = Vector2(0, 34)
		var r_sb := StyleBoxFlat.new()
		r_sb.bg_color = Color(0.09, 0.13, 0.21, 0.90) if (pi % 2 == 0) else Color(0.07, 0.10, 0.17, 0.90)
		r_sb.set_corner_radius_all(5)
		r_sb.content_margin_left = 10.0
		r_sb.content_margin_right = 10.0
		r_sb.content_margin_top = 6.0
		r_sb.content_margin_bottom = 6.0
		row_p.add_theme_stylebox_override("panel", r_sb)
		v.add_child(row_p)

		var row_hb := HBoxContainer.new()
		row_p.add_child(row_hb)

		var n_lbl := Label.new()
		n_lbl.text = str(p["name"])
		n_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		n_lbl.clip_text = true
		n_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		n_lbl.add_theme_font_size_override("font_size", 14)
		n_lbl.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0))
		n_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		n_lbl.add_theme_constant_override("outline_size", 2)
		row_hb.add_child(n_lbl)

		var c_lbl := Label.new()
		c_lbl.text = str(int(p["count"]))
		c_lbl.custom_minimum_size = Vector2(56, 0)
		c_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		c_lbl.add_theme_font_size_override("font_size", 14)
		c_lbl.add_theme_color_override("font_color", accent)
		c_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
		c_lbl.add_theme_constant_override("outline_size", 2)
		row_hb.add_child(c_lbl)
