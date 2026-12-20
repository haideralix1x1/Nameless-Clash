extends Control

const UIStyle = preload("res://scripts/UIStyle.gd")
const TEX_BG: Texture2D = preload("res://assets/tilemaps/bgs/bg_main_menu_hd.webp")
const TEX_PANEL_GOLD: Texture2D = preload("res://assets/ui/tactical_ui/panel_tac_gold.png")
const TEX_PANEL_CYAN: Texture2D = preload("res://assets/ui/tactical_ui/panel_tac_cyan.png")

const HD_CARD_TEXTURES: Dictionary = {
	"gold": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_gold_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_gold_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_gold_pressed.png")
	},
	"blue": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_blue_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_blue_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_blue_pressed.png")
	},
	"red": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_red_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_red_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_red_pressed.png")
	}
}

const TAB_NAMES: Array[String] = ["CHARACTERS", "OUTFIT", "COLORS"]
const GEAR_SPECS: Array[Dictionary] = [
	{"label": "Helmet / Hat", "short": "Helmet", "prop": "head_id", "removable": true},
	{"label": "Back Accessory", "short": "Back", "prop": "accessories_id", "removable": true},
	{"label": "Glasses", "short": "Glasses", "prop": "face_acc_id", "removable": true},
	{"label": "Mask / Beard", "short": "Mask/Beard", "prop": "mask_id", "removable": true},
	{"label": "Armor / Shirt", "short": "Armor", "prop": "torso_id", "removable": false},
	{"label": "Pants / Boots", "short": "Pants", "prop": "legs_id", "removable": false},
	{"label": "Gloves", "short": "Gloves", "prop": "hands_id", "removable": false},
	{"label": "Face / Head", "short": "Face", "prop": "skin_id", "removable": false}
]
const COLOR_CHANNELS: Array[Dictionary] = [
	{"label": "SHIRT", "prop": "shirt_color"},
	{"label": "PANTS", "prop": "pants_color"},
	{"label": "HELMET", "prop": "helmet_color"},
	{"label": "GEAR", "prop": "gear_color"},
	{"label": "SKIN", "prop": "skin_color"}
]

var _preview: SoldierPreview
var _name_input: LineEdit
var _dummy_name_label: Label
var _dummy_role_label: Label

var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab: int = 0

var _pose_buttons: Array[Button] = []
var _dummy_cards: Array[Button] = []
var _active_outfit_slot: String = "head_id"
var _slot_buttons: Dictionary = {}
var _slot_icon_rects: Dictionary = {}
var _slot_name_labels: Dictionary = {}
var _outfit_header_icon: TextureRect
var _outfit_header_label: Label
var _outfit_count_label: Label
var _outfit_grid: GridContainer
var _outfit_scroll: ScrollContainer
var _outfit_empty_hint: Label
var _outfit_item_tiles: Array[Button] = []
var _part_icon_cache: Dictionary = {}
var _none_icon_tex: Texture2D = null
var _empty_part_icon_tex: Texture2D = null
var _rendered_outfit_slot: String = ""
var _rendered_outfit_ids: Array[int] = []
var _last_equipped_parts: Dictionary = {"head_id": 3, "accessories_id": 3, "face_acc_id": -1, "mask_id": -1}

var _active_color_prop: String = "shirt_color"
var _channel_buttons: Dictionary = {}
var _custom_color_btn: ColorPickerButton


func _ready() -> void:
	SettingsManager.play_bgm("menu")
	if not ProfileManager.is_using_custom_dummy():
		ProfileManager.restore_custom_dummy(true)
	var cur_dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[clampi(ProfileManager.dummy_id, 0, ProfileManager.CUSTOM_DUMMIES.size() - 1)]
	var def_pid: int = int(cur_dm.get("part_id", 3))
	_last_equipped_parts["head_id"] = ProfileManager.head_id if ProfileManager.head_id >= 0 else int(cur_dm.get("head_id", def_pid))
	_last_equipped_parts["accessories_id"] = ProfileManager.accessories_id if ProfileManager.accessories_id >= 0 else int(cur_dm.get("accessories_id", def_pid))
	_last_equipped_parts["face_acc_id"] = ProfileManager.face_acc_id if ProfileManager.face_acc_id >= 0 else -1
	_last_equipped_parts["mask_id"] = ProfileManager.mask_id if ProfileManager.mask_id >= 0 else -1
	_build_ui()
	_select_tab(0)
	_select_color_channel("shirt_color")
	_refresh_ui()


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
	return UIStyle.make_card_stylebox(variant, Color(1.0, 1.0, 1.0, maxf(bg.a, 0.95)), margin_h, margin_v)


func _style_button(btn: Button, base_bg: Color, accent: Color, _corner: int = 10) -> void:
	if btn.text.is_empty():
		var tex: Texture2D = UIStyle.BTN_TEXTURES["gray"] as Texture2D
		btn.add_theme_stylebox_override("normal", UIStyle.make_button_stylebox(tex, base_bg, 10, 8))
		btn.add_theme_stylebox_override("hover", UIStyle.make_button_stylebox(tex, base_bg.lightened(0.14), 10, 8))
		btn.add_theme_stylebox_override("pressed", UIStyle.make_button_stylebox(tex, base_bg.darkened(0.22), 10, 8))
		return
	var icon_name: String = "" if btn.icon != null else UIStyle.infer_icon_for_text(btn.text)
	UIStyle.style_layer_button(btn, _variant_for_color(accent), icon_name, 12, 8)


func _style_hd_card_button(btn: Button, variant: String, margin_h: int = 16, margin_v: int = 14, add_sheen: bool = true) -> void:
	if btn == null:
		return
	var mh: int = maxi(margin_h, 16)
	var mv: int = maxi(margin_v, 14)
	var tex_set: Dictionary = HD_CARD_TEXTURES.get(variant, HD_CARD_TEXTURES["blue"]) as Dictionary
	var t_norm: Texture2D = tex_set.get("normal", null) as Texture2D
	var t_hov: Texture2D = tex_set.get("hover", t_norm) as Texture2D
	var t_prs: Texture2D = tex_set.get("pressed", t_norm) as Texture2D
	if t_norm != null:
		btn.add_theme_stylebox_override("normal", UIStyle.make_hd_texture_stylebox(t_norm, mh, mv, 18.0, 18.0, 18.0, 18.0, Color.WHITE))
		btn.add_theme_stylebox_override("hover", UIStyle.make_hd_texture_stylebox(t_hov, mh, mv, 18.0, 18.0, 18.0, 18.0, Color.WHITE))
		btn.add_theme_stylebox_override("pressed", UIStyle.make_hd_texture_stylebox(t_prs, mh, mv, 18.0, 18.0, 18.0, 18.0, Color.WHITE))
		btn.add_theme_stylebox_override("focus", UIStyle.make_hd_texture_stylebox(t_hov, mh, mv, 18.0, 18.0, 18.0, 18.0, Color.WHITE))
		btn.add_theme_stylebox_override("disabled", UIStyle.make_hd_texture_stylebox(t_norm, mh, mv, 18.0, 18.0, 18.0, 18.0, Color(0.55, 0.58, 0.65, 0.75)))
	UIStyle.attach_button_motion(btn, 1.018, 0.955, add_sheen)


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

	# Top Navigation Bar
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 10)
	root_v.add_child(top_bar)

	var menu_btn := Button.new()
	menu_btn.text = "< MENU"
	menu_btn.custom_minimum_size = Vector2(158, 50)
	menu_btn.add_theme_font_size_override("font_size", 18)
	_style_button(menu_btn, Color(0.14, 0.18, 0.26, 0.95), Color(0.55, 0.72, 0.95))
	menu_btn.pressed.connect(func(): NetworkManager.go_to_main_menu())
	top_bar.add_child(menu_btn)

	var title := Label.new()
	title.text = "CHARACTER CUSTOMIZATION"
	title.add_theme_font_size_override("font_size", 25)
	title.modulate = Color(1.0, 0.84, 0.28)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(title)

	var name_wrap := PanelContainer.new()
	name_wrap.custom_minimum_size = Vector2(248, 48)
	name_wrap.add_theme_stylebox_override("panel", UIStyle.make_card_stylebox("sky", Color(1.0, 1.0, 1.0, 0.96), 10, 4))
	top_bar.add_child(name_wrap)

	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	name_row.alignment = BoxContainer.ALIGNMENT_CENTER
	name_wrap.add_child(name_row)

	var name_lbl := Label.new()
	name_lbl.text = "NAME"
	name_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.modulate = Color(1.0, 0.86, 0.32)
	name_row.add_child(name_lbl)

	_name_input = LineEdit.new()
	_name_input.text = ProfileManager.player_name
	_name_input.max_length = 16
	_name_input.placeholder_text = "Your Name"
	_name_input.custom_minimum_size = Vector2(172, 36)
	_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_input.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_name_input.add_theme_font_size_override("font_size", 16)
	_name_input.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	_name_input.add_theme_color_override("font_placeholder_color", Color(0.52, 0.64, 0.78))
	_name_input.add_theme_color_override("caret_color", Color(1.0, 0.86, 0.30))
	var le_norm := StyleBoxFlat.new()
	le_norm.bg_color = Color(0.05, 0.08, 0.14, 0.96)
	le_norm.border_width_left = 2
	le_norm.border_width_right = 2
	le_norm.border_width_top = 2
	le_norm.border_width_bottom = 2
	le_norm.border_color = Color(0.28, 0.68, 0.96, 0.78)
	le_norm.corner_radius_top_left = 7
	le_norm.corner_radius_top_right = 7
	le_norm.corner_radius_bottom_left = 7
	le_norm.corner_radius_bottom_right = 7
	le_norm.content_margin_left = 10
	le_norm.content_margin_right = 10
	le_norm.content_margin_top = 4
	le_norm.content_margin_bottom = 4
	var le_focus := le_norm.duplicate() as StyleBoxFlat
	le_focus.bg_color = Color(0.07, 0.12, 0.20, 1.0)
	le_focus.border_color = Color(1.0, 0.84, 0.26, 0.98)
	_name_input.add_theme_stylebox_override("normal", le_norm)
	_name_input.add_theme_stylebox_override("focus", le_focus)
	_name_input.text_changed.connect(_on_name_changed)
	name_row.add_child(_name_input)

	var lobby_btn := Button.new()
	lobby_btn.text = "WIFI LOBBY"
	lobby_btn.custom_minimum_size = Vector2(182, 50)
	lobby_btn.add_theme_font_size_override("font_size", 17)
	_style_button(lobby_btn, Color(0.10, 0.22, 0.36, 0.95), Color(0.28, 0.72, 1.0))
	lobby_btn.pressed.connect(func(): NetworkManager.go_to_lobby())
	top_bar.add_child(lobby_btn)

	var play_btn := Button.new()
	play_btn.text = "GUN GAME"
	play_btn.custom_minimum_size = Vector2(184, 50)
	play_btn.add_theme_font_size_override("font_size", 17)
	_style_button(play_btn, Color(0.10, 0.34, 0.18, 0.98), Color(0.28, 0.92, 0.45))
	play_btn.pressed.connect(func():
		NetworkManager.disconnect_network()
		NetworkManager.test_mode_enabled = false
		NetworkManager.practice_shooting_range = false
		NetworkManager.match_mode = 0
		NetworkManager.pending_menu_overlay = "gun_game_settings"
		NetworkManager.go_to_main_menu()
	)
	top_bar.add_child(play_btn)

	# Main 2-Pane Split: Character Stage (Left) + Tabbed Customization Deck (Right)
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 16)
	root_v.add_child(split)

	_build_character_stage(split)
	_build_customization_deck(split)


func _build_character_stage(parent: HBoxContainer) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(280, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 0.62
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("gold", 28, 24))
	parent.add_child(panel)

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	panel.add_child(v)

	_dummy_name_label = Label.new()
	_dummy_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dummy_name_label.add_theme_font_size_override("font_size", 22)
	_dummy_name_label.modulate = Color(1.0, 0.85, 0.30)
	v.add_child(_dummy_name_label)

	_dummy_role_label = Label.new()
	_dummy_role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_dummy_role_label.add_theme_font_size_override("font_size", 14)
	_dummy_role_label.modulate = Color(0.68, 0.88, 1.0)
	v.add_child(_dummy_role_label)

	var stage := PanelContainer.new()
	stage.custom_minimum_size = Vector2(0, 165)
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.add_theme_stylebox_override("panel", _make_style(Color(0.03, 0.05, 0.09, 0.96), Color(0.22, 0.36, 0.56, 0.7), 12, 4, 4))
	v.add_child(stage)

	var anchor_wrap := Control.new()
	stage.add_child(anchor_wrap)

	var anchor := Control.new()
	anchor.set_anchors_preset(Control.PRESET_CENTER)
	anchor_wrap.add_child(anchor)

	_preview = SoldierPreview.new()
	_preview.hide_weapons = true
	_preview.anim_mode = 0
	_preview.scale = Vector2(4.6, 4.6)
	anchor.add_child(_preview)
	_pose_buttons.clear()

	var rand_btn := Button.new()
	rand_btn.text = "RANDOMIZE LOOK"
	rand_btn.custom_minimum_size = Vector2(0, 48)
	rand_btn.add_theme_font_size_override("font_size", 17)
	_style_button(rand_btn, Color(0.24, 0.14, 0.38, 0.96), Color(0.82, 0.48, 1.0))
	rand_btn.pressed.connect(_on_randomize_pressed)
	v.add_child(rand_btn)


func _build_customization_deck(parent: HBoxContainer) -> void:
	var panel := PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio = 1.0
	panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("cyan", 28, 24))
	parent.add_child(panel)

	var deck_v := VBoxContainer.new()
	deck_v.add_theme_constant_override("separation", 12)
	panel.add_child(deck_v)

	# 3 Category Tabs: CHARACTERS | OUTFIT | COLORS
	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 8)
	deck_v.add_child(tab_bar)

	_tab_buttons.clear()
	for i in range(TAB_NAMES.size()):
		var tb := Button.new()
		tb.text = TAB_NAMES[i]
		tb.custom_minimum_size = Vector2(0, 50)
		tb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tb.add_theme_font_size_override("font_size", 18)
		tb.pressed.connect(_select_tab.bind(i))
		tab_bar.add_child(tb)
		_tab_buttons.append(tb)

	_tab_pages.clear()
	_tab_pages.append(_build_characters_tab(deck_v))
	_tab_pages.append(_build_outfit_tab(deck_v))
	_tab_pages.append(_build_colors_tab(deck_v))


func _build_characters_tab(parent: VBoxContainer) -> Control:
	var root_v := VBoxContainer.new()
	root_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_v.add_theme_constant_override("separation", 10)
	parent.add_child(root_v)

	var vis_dummies: Array[int] = ProfileManager.get_visible_dummy_indices()
	var hint := Label.new()
	hint.text = "Select one of %d customizable characters. Modify accessories, outfit & colors in the tabs above." % vis_dummies.size()
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.modulate = Color(0.72, 0.88, 1.0)
	hint.add_theme_font_size_override("font_size", 15)
	root_v.add_child(hint)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(scroll)

	var grid_margin := MarginContainer.new()
	grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_margin.add_theme_constant_override("margin_right", 8)
	scroll.add_child(grid_margin)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	grid_margin.add_child(grid)

	_dummy_cards.clear()
	for i in vis_dummies:
		var dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[i]
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(0, 76)
		cb.clip_text = true
		cb.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		cb.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		cb.expand_icon = true
		cb.add_theme_constant_override("icon_max_width", 56)
		cb.icon = _make_dummy_icon(i)
		cb.add_theme_font_size_override("font_size", 14)
		cb.set_meta("dummy_idx", i)
		cb.text = " %s\n %s" % [str(dm["name"]), str(dm["role"])]
		cb.pressed.connect(_on_dummy_card_pressed.bind(i))
		grid.add_child(cb)
		_dummy_cards.append(cb)

	var footer := Label.new()
	footer.text = "More customizable characters will be added here."
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.modulate = Color(0.62, 0.74, 0.88)
	footer.add_theme_font_size_override("font_size", 14)
	root_v.add_child(footer)

	return root_v


func _build_outfit_tab(parent: VBoxContainer) -> Control:
	var root_v := VBoxContainer.new()
	root_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_v.add_theme_constant_override("separation", 8)
	parent.add_child(root_v)

	# Row 1: Visual Category Selector Bar (7 slots showing currently equipped part icon)
	var slot_bar := HBoxContainer.new()
	slot_bar.add_theme_constant_override("separation", 6)
	root_v.add_child(slot_bar)

	_slot_buttons.clear()
	_slot_icon_rects.clear()
	_slot_name_labels.clear()
	for spec in GEAR_SPECS:
		var prop: String = str(spec["prop"])
		var btn := Button.new()
		btn.text = ""
		btn.custom_minimum_size = Vector2(0, 86)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.tooltip_text = str(spec["label"])
		btn.pressed.connect(_select_outfit_slot.bind(prop))
		if ProfileManager.BETA_RELEASE_MODE and (prop == "accessories_id" or prop == "face_acc_id" or prop == "mask_id"):
			btn.disabled = true
			btn.modulate = Color(0.45, 0.45, 0.50, 0.55)
		slot_bar.add_child(btn)
		_slot_buttons[prop] = btn

		var m := MarginContainer.new()
		m.set_anchors_preset(Control.PRESET_FULL_RECT)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_theme_constant_override("margin_left", 12)
		m.add_theme_constant_override("margin_right", 12)
		m.add_theme_constant_override("margin_top", 12)
		m.add_theme_constant_override("margin_bottom", 12)
		btn.add_child(m)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 2)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_child(vb)

		var ic_rect := TextureRect.new()
		ic_rect.custom_minimum_size = Vector2(36, 36)
		ic_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(ic_rect)
		_slot_icon_rects[prop] = ic_rect

		var s_lbl := Label.new()
		s_lbl.text = str(spec.get("short", spec["label"])).to_upper()
		s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		s_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		s_lbl.clip_text = true
		s_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		s_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		s_lbl.add_theme_font_size_override("font_size", 12)
		s_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.08, 0.96))
		s_lbl.add_theme_constant_override("outline_size", 3)
		s_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(s_lbl)
		_slot_name_labels[prop] = s_lbl

	# Row 2: Active Slot Header Strip with < / > quick step buttons
	var hdr_panel := PanelContainer.new()
	hdr_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("topbar", 10, 6))
	root_v.add_child(hdr_panel)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 8)
	hdr_panel.add_child(hdr_row)

	_outfit_header_icon = TextureRect.new()
	_outfit_header_icon.custom_minimum_size = Vector2(32, 32)
	_outfit_header_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_outfit_header_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_outfit_header_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr_row.add_child(_outfit_header_icon)

	_outfit_header_label = Label.new()
	_outfit_header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_outfit_header_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_outfit_header_label.clip_text = true
	_outfit_header_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_outfit_header_label.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_outfit_header_label.add_theme_font_size_override("font_size", 16)
	_outfit_header_label.add_theme_color_override("font_color", Color(1.0, 0.90, 0.45))
	_outfit_header_label.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.08, 0.96))
	_outfit_header_label.add_theme_constant_override("outline_size", 3)
	hdr_row.add_child(_outfit_header_label)

	_outfit_count_label = Label.new()
	_outfit_count_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_outfit_count_label.add_theme_font_size_override("font_size", 13)
	_outfit_count_label.modulate = Color(0.66, 0.84, 1.0)
	hdr_row.add_child(_outfit_count_label)

	var prev_btn := Button.new()
	prev_btn.text = "<"
	prev_btn.custom_minimum_size = Vector2(44, 38)
	prev_btn.add_theme_font_size_override("font_size", 16)
	_style_button(prev_btn, Color(0.14, 0.20, 0.30), Color(0.45, 0.72, 0.98))
	prev_btn.pressed.connect(func(): _step_layer(_active_outfit_slot, -1))
	hdr_row.add_child(prev_btn)

	var next_btn := Button.new()
	next_btn.text = ">"
	next_btn.custom_minimum_size = Vector2(44, 38)
	next_btn.add_theme_font_size_override("font_size", 16)
	_style_button(next_btn, Color(0.14, 0.20, 0.30), Color(0.45, 0.72, 0.98))
	next_btn.pressed.connect(func(): _step_layer(_active_outfit_slot, 1))
	hdr_row.add_child(next_btn)

	# Row 3: Scrollable Visual Item Icon Grid
	_outfit_scroll = ScrollContainer.new()
	_outfit_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_outfit_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_outfit_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_v.add_child(_outfit_scroll)

	var scroll_body := VBoxContainer.new()
	scroll_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_body.add_theme_constant_override("separation", 8)
	_outfit_scroll.add_child(scroll_body)

	_outfit_grid = GridContainer.new()
	_outfit_grid.columns = 4
	_outfit_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_outfit_grid.add_theme_constant_override("h_separation", 10)
	_outfit_grid.add_theme_constant_override("v_separation", 10)
	scroll_body.add_child(_outfit_grid)

	_outfit_empty_hint = Label.new()
	_outfit_empty_hint.visible = false
	_outfit_empty_hint.text = "Open Crates in the Main Menu to unlock Facial Accessories!"
	_outfit_empty_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_outfit_empty_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_outfit_empty_hint.modulate = Color(0.68, 0.82, 0.96)
	_outfit_empty_hint.add_theme_font_size_override("font_size", 14)
	scroll_body.add_child(_outfit_empty_hint)

	# Row 4: Quick Action Buttons
	var quick_row := HBoxContainer.new()
	quick_row.add_theme_constant_override("separation", 10)
	root_v.add_child(quick_row)

	var strip_btn := Button.new()
	strip_btn.text = "REMOVE ALL ACCESSORIES"
	strip_btn.custom_minimum_size = Vector2(0, 46)
	strip_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip_btn.add_theme_font_size_override("font_size", 15)
	_style_button(strip_btn, Color(0.28, 0.12, 0.12), Color(0.95, 0.42, 0.36), 8)
	strip_btn.pressed.connect(_on_remove_all_accessories)
	quick_row.add_child(strip_btn)

	var reset_btn := Button.new()
	reset_btn.text = "RESET CHARACTER"
	reset_btn.custom_minimum_size = Vector2(0, 46)
	reset_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset_btn.add_theme_font_size_override("font_size", 15)
	_style_button(reset_btn, Color(0.12, 0.24, 0.34), Color(0.35, 0.78, 1.0), 8)
	reset_btn.pressed.connect(_on_reset_dummy_pressed)
	quick_row.add_child(reset_btn)

	return root_v


func _get_slot_spec(prop_name: String) -> Dictionary:
	for spec in GEAR_SPECS:
		if str(spec["prop"]) == prop_name:
			return spec
	return GEAR_SPECS[0]


func _is_slot_removable(prop_name: String) -> bool:
	return bool(_get_slot_spec(prop_name).get("removable", false))


func _select_outfit_slot(prop_name: String) -> void:
	if ProfileManager.BETA_RELEASE_MODE and (prop_name == "accessories_id" or prop_name == "face_acc_id" or prop_name == "mask_id"):
		return
	_active_outfit_slot = prop_name
	ProfileManager.mark_slot_parts_used(prop_name)
	if is_instance_valid(_outfit_scroll):
		_outfit_scroll.scroll_vertical = 0
	_rebuild_outfit_item_grid(true)
	_refresh_outfit_ui()
	if _tab_buttons.size() >= 2:
		UIStyle.set_new_badge_visible(_tab_buttons[1], ProfileManager.has_any_new_cosmetic(), "NewBadge", -6.0, 4.0, 10)


func _equip_outfit_part(prop_name: String, part_id: int) -> void:
	if part_id >= 0 and _is_slot_removable(prop_name):
		_last_equipped_parts[prop_name] = part_id
	ProfileManager.set(prop_name, part_id)
	if part_id >= 0:
		ProfileManager.mark_dummy_part_used(prop_name, part_id)
	_on_avatar_updated()


func _rebuild_outfit_item_grid(force: bool = false) -> void:
	if not is_instance_valid(_outfit_grid):
		return
	var unlocked: Array[int] = ProfileManager.get_unlocked_dummy_part_ids_for_slot(_active_outfit_slot)
	var ids: Array[int] = []
	if _is_slot_removable(_active_outfit_slot):
		ids.append(-1)
	for pid in unlocked:
		ids.append(pid)

	if not force and _rendered_outfit_slot == _active_outfit_slot and _rendered_outfit_ids == ids:
		return

	_rendered_outfit_slot = _active_outfit_slot
	_rendered_outfit_ids = ids.duplicate()

	for ch in _outfit_grid.get_children():
		_outfit_grid.remove_child(ch)
		ch.queue_free()
	_outfit_item_tiles.clear()

	for pid in ids:
		var item_name: String = _get_part_display_name(_active_outfit_slot, pid)
		var short_name: String = "None" if pid < 0 else item_name
		var tile := Button.new()
		tile.text = ""
		tile.custom_minimum_size = Vector2(0, 124)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.tooltip_text = item_name
		tile.set_meta("part_id", pid)
		tile.set_meta("prop_name", _active_outfit_slot)
		tile.pressed.connect(_equip_outfit_part.bind(_active_outfit_slot, pid))
		_outfit_grid.add_child(tile)
		_outfit_item_tiles.append(tile)

		var m := MarginContainer.new()
		m.set_anchors_preset(Control.PRESET_FULL_RECT)
		m.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_theme_constant_override("margin_left", 14)
		m.add_theme_constant_override("margin_right", 14)
		m.add_theme_constant_override("margin_top", 14)
		m.add_theme_constant_override("margin_bottom", 14)
		tile.add_child(m)

		var vb := VBoxContainer.new()
		vb.alignment = BoxContainer.ALIGNMENT_CENTER
		vb.add_theme_constant_override("separation", 4)
		vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m.add_child(vb)

		var ic_rect := TextureRect.new()
		ic_rect.name = "PartIcon"
		ic_rect.custom_minimum_size = Vector2(56, 56)
		ic_rect.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ic_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic_rect.texture = _get_part_icon(_active_outfit_slot, pid)
		ic_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(ic_rect)

		var lbl := Label.new()
		lbl.name = "PartLabel"
		lbl.text = short_name
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.clip_text = true
		lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.08, 0.96))
		lbl.add_theme_constant_override("outline_size", 3)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vb.add_child(lbl)

		var eq_tag := Label.new()
		eq_tag.name = "EquippedTag"
		eq_tag.text = "EQUIPPED"
		eq_tag.visible = false
		eq_tag.anchor_left = 0.0
		eq_tag.anchor_top = 0.0
		eq_tag.offset_left = 7.0
		eq_tag.offset_top = 4.0
		eq_tag.add_theme_font_override("font", UIStyle.FONT_MAIN)
		eq_tag.add_theme_font_size_override("font_size", 9)
		eq_tag.add_theme_color_override("font_color", Color(1.0, 0.90, 0.36))
		eq_tag.add_theme_color_override("font_outline_color", Color(0.04, 0.03, 0.01, 0.96))
		eq_tag.add_theme_constant_override("outline_size", 2)
		eq_tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(eq_tag)

	if is_instance_valid(_outfit_empty_hint):
		_outfit_empty_hint.visible = ((_active_outfit_slot == "face_acc_id" or _active_outfit_slot == "mask_id") and unlocked.is_empty())


func _refresh_outfit_ui() -> void:
	_rebuild_outfit_item_grid(false)

	for spec in GEAR_SPECS:
		var prop: String = str(spec["prop"])
		var cur_part: int = int(ProfileManager.get(prop))
		var btn: Button = _slot_buttons.get(prop) as Button
		if is_instance_valid(btn):
			var is_sel: bool = (prop == _active_outfit_slot)
			_style_hd_card_button(btn, "gold" if is_sel else "blue", 4, 4, true)
			UIStyle.set_new_badge_visible(btn, ProfileManager.has_new_cosmetic_for_slot(prop), "NewBadge", -4.0, 4.0, 9)
		var ic_rect: TextureRect = _slot_icon_rects.get(prop) as TextureRect
		if is_instance_valid(ic_rect):
			ic_rect.texture = _get_part_icon(prop, cur_part)
		var s_lbl: Label = _slot_name_labels.get(prop) as Label
		if is_instance_valid(s_lbl):
			var is_sel_lbl: bool = (prop == _active_outfit_slot)
			s_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.48) if is_sel_lbl else Color(0.90, 0.95, 1.0))

	var active_spec: Dictionary = _get_slot_spec(_active_outfit_slot)
	var cur_val: int = int(ProfileManager.get(_active_outfit_slot))
	var unlocked_for_slot: Array[int] = ProfileManager.get_unlocked_dummy_part_ids_for_slot(_active_outfit_slot)
	var active_item_name: String = "None (Removed)"
	if cur_val >= 0:
		active_item_name = _get_part_display_name(_active_outfit_slot, cur_val)
	elif (_active_outfit_slot == "face_acc_id" or _active_outfit_slot == "mask_id") and unlocked_for_slot.is_empty():
		active_item_name = "Locked (Open Crates)"

	if is_instance_valid(_outfit_header_icon):
		_outfit_header_icon.texture = _get_part_icon(_active_outfit_slot, cur_val)
	if is_instance_valid(_outfit_header_label):
		_outfit_header_label.text = "%s  •  %s" % [str(active_spec["label"]).to_upper(), active_item_name]
	if is_instance_valid(_outfit_count_label):
		_outfit_count_label.text = "%d unlocked" % unlocked_for_slot.size()

	for tile in _outfit_item_tiles:
		if not is_instance_valid(tile):
			continue
		var pid: int = int(tile.get_meta("part_id", -1))
		var t_prop: String = str(tile.get_meta("prop_name", _active_outfit_slot))
		var is_equipped: bool = (pid == cur_val)
		var variant: String = "gold" if is_equipped else ("red" if pid < 0 else "blue")
		_style_hd_card_button(tile, variant, 6, 6, true)

		var p_lbl: Label = tile.get_node_or_null("MarginContainer/VBoxContainer/PartLabel") as Label
		if p_lbl == null:
			for c in tile.get_children():
				var found: Label = c.find_child("PartLabel", true, false) as Label
				if found != null:
					p_lbl = found
					break
		if p_lbl != null:
			p_lbl.add_theme_color_override("font_color", Color(1.0, 0.92, 0.50) if is_equipped else Color(0.95, 0.97, 1.0))

		var eq_tag: Label = tile.get_node_or_null("EquippedTag") as Label
		if eq_tag != null:
			eq_tag.visible = is_equipped

		UIStyle.set_new_badge_visible(tile, pid >= 0 and ProfileManager.is_dummy_part_new(t_prop, pid), "NewBadge", -4.0, 4.0, 9)


func _build_colors_tab(parent: VBoxContainer) -> Control:
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)

	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	scroll.add_child(v)

	var theme_hdr := Label.new()
	theme_hdr.text = "QUICK UNIFORM THEMES"
	theme_hdr.modulate = Color(1.0, 0.82, 0.32)
	theme_hdr.add_theme_font_size_override("font_size", 15)
	v.add_child(theme_hdr)

	var pal_grid := GridContainer.new()
	pal_grid.columns = 3
	pal_grid.add_theme_constant_override("h_separation", 8)
	pal_grid.add_theme_constant_override("v_separation", 8)
	v.add_child(pal_grid)

	for i in range(ProfileManager.MILITARY_PALETTES.size()):
		var pal: Dictionary = ProfileManager.MILITARY_PALETTES[i]
		var pb := Button.new()
		pb.text = str(pal["name"])
		pb.custom_minimum_size = Vector2(0, 44)
		pb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pb.add_theme_font_size_override("font_size", 15)
		var base_c: Color = pal["shirt"] as Color
		_style_button(pb, base_c.darkened(0.35), base_c.lightened(0.35), 8)
		pb.pressed.connect(_on_palette_pressed.bind(i))
		pal_grid.add_child(pb)

	v.add_child(HSeparator.new())

	var ch_hdr := Label.new()
	ch_hdr.text = "TAP WHAT TO PAINT"
	ch_hdr.modulate = Color(0.62, 0.90, 1.0)
	ch_hdr.add_theme_font_size_override("font_size", 15)
	v.add_child(ch_hdr)

	var ch_row := HBoxContainer.new()
	ch_row.add_theme_constant_override("separation", 8)
	v.add_child(ch_row)

	_channel_buttons.clear()
	for ch in COLOR_CHANNELS:
		var prop: String = str(ch["prop"])
		var cb := Button.new()
		cb.text = str(ch["label"])
		cb.custom_minimum_size = Vector2(0, 46)
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.add_theme_font_size_override("font_size", 15)
		cb.pressed.connect(_select_color_channel.bind(prop))
		ch_row.add_child(cb)
		_channel_buttons[prop] = cb

	var swatch_hdr := Label.new()
	swatch_hdr.text = "TAP A COLOR SWATCH"
	swatch_hdr.modulate = Color(0.62, 0.90, 1.0)
	swatch_hdr.add_theme_font_size_override("font_size", 15)
	v.add_child(swatch_hdr)

	var swatch_grid := GridContainer.new()
	swatch_grid.columns = 4
	swatch_grid.add_theme_constant_override("h_separation", 8)
	swatch_grid.add_theme_constant_override("v_separation", 8)
	v.add_child(swatch_grid)

	for sw_col in ProfileManager.COLOR_SWATCHES:
		var sb := Button.new()
		sb.text = ""
		sb.custom_minimum_size = Vector2(0, 48)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(sb, sw_col, sw_col.lightened(0.45), 10)
		sb.pressed.connect(_on_swatch_pressed.bind(sw_col))
		swatch_grid.add_child(sb)

	var custom_row := HBoxContainer.new()
	custom_row.visible = false
	custom_row.add_theme_constant_override("separation", 10)
	v.add_child(custom_row)

	var cust_lbl := Label.new()
	cust_lbl.text = "CUSTOM PICKER:"
	cust_lbl.add_theme_font_size_override("font_size", 15)
	custom_row.add_child(cust_lbl)

	_custom_color_btn = ColorPickerButton.new()
	_custom_color_btn.disabled = true
	_custom_color_btn.text = "PICK ANY COLOR"
	_custom_color_btn.custom_minimum_size = Vector2(0, 46)
	_custom_color_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_custom_color_btn.edit_alpha = false
	_custom_color_btn.color_changed.connect(_on_custom_color_picked)
	custom_row.add_child(_custom_color_btn)

	return scroll


func _select_tab(tab_idx: int) -> void:
	_active_tab = clampi(tab_idx, 0, _tab_pages.size() - 1)
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab)
		var is_cur: bool = (i == _active_tab)
		var bg_c: Color = Color(0.28, 0.18, 0.06, 0.98) if is_cur else Color(0.11, 0.15, 0.22, 0.9)
		var bd_c: Color = Color(1.0, 0.72, 0.22) if is_cur else Color(0.32, 0.45, 0.65)
		_style_button(_tab_buttons[i], bg_c, bd_c, 10)


func _select_color_channel(prop_name: String) -> void:
	_active_color_prop = prop_name
	_refresh_ui()


func _on_name_changed(txt: String) -> void:
	var clean := txt.strip_edges().left(16)
	if clean.is_empty():
		return
	ProfileManager.player_name = clean
	ProfileManager.name_confirmed = true
	ProfileManager.notify_changed()


func _on_pose_pressed(pose_idx: int) -> void:
	_preview.anim_mode = pose_idx
	_refresh_pose_buttons()


func _on_dummy_card_pressed(dummy_idx: int) -> void:
	ProfileManager.apply_dummy_preset(dummy_idx, true)
	ProfileManager.mark_dummy_used(dummy_idx)
	var dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[clampi(dummy_idx, 0, ProfileManager.CUSTOM_DUMMIES.size() - 1)]
	var def_pid: int = int(dm.get("part_id", 3))
	_last_equipped_parts["head_id"] = int(dm.get("head_id", def_pid))
	_last_equipped_parts["accessories_id"] = int(dm.get("accessories_id", def_pid))
	if ProfileManager.face_acc_id >= 0:
		_last_equipped_parts["face_acc_id"] = ProfileManager.face_acc_id
	if ProfileManager.mask_id >= 0:
		_last_equipped_parts["mask_id"] = ProfileManager.mask_id
	_on_avatar_updated()


func _step_layer(prop_name: String, delta_step: int) -> void:
	var allowed: Array[int] = []
	var unlocked: Array[int] = ProfileManager.get_unlocked_dummy_part_ids_for_slot(prop_name)
	if prop_name == "head_id" or prop_name == "accessories_id" or prop_name == "face_acc_id" or prop_name == "mask_id":
		allowed.append(-1)
	for pid in unlocked:
		allowed.append(pid)
	if (prop_name == "face_acc_id" or prop_name == "mask_id") and allowed.size() <= 1:
		return
	if allowed.is_empty():
		return
	var cur: int = int(ProfileManager.get(prop_name))
	var pos: int = allowed.find(cur)
	if pos < 0:
		pos = 0
	var next_id: int = allowed[wrapi(pos + delta_step, 0, allowed.size())]
	if next_id >= 0 and (prop_name == "head_id" or prop_name == "accessories_id" or prop_name == "face_acc_id" or prop_name == "mask_id"):
		_last_equipped_parts[prop_name] = next_id
	ProfileManager.set(prop_name, next_id)
	if next_id >= 0:
		ProfileManager.mark_dummy_part_used(prop_name, next_id)
	_on_avatar_updated()


func _on_toggle_accessory(prop_name: String) -> void:
	var cur: int = int(ProfileManager.get(prop_name))
	if cur >= 0:
		_last_equipped_parts[prop_name] = cur
		ProfileManager.set(prop_name, -1)
	else:
		var dm_idx: int = clampi(ProfileManager.dummy_id, 0, ProfileManager.CUSTOM_DUMMIES.size() - 1)
		var def_part: int = int(ProfileManager.CUSTOM_DUMMIES[dm_idx].get("part_id", 3))
		var allowed: Array[int] = ProfileManager.get_unlocked_dummy_part_ids_for_slot(prop_name)
		if allowed.is_empty():
			return
		var fallback_id: int = allowed[0] if (prop_name == "face_acc_id" or prop_name == "mask_id") else (def_part if allowed.has(def_part) else allowed[0])
		var restore_id: int = int(_last_equipped_parts.get(prop_name, fallback_id))
		if not allowed.has(restore_id):
			restore_id = fallback_id
		ProfileManager.set(prop_name, restore_id)
		ProfileManager.mark_dummy_part_used(prop_name, restore_id)
	_on_avatar_updated()


func _on_remove_all_accessories() -> void:
	if ProfileManager.head_id >= 0:
		_last_equipped_parts["head_id"] = ProfileManager.head_id
	if ProfileManager.accessories_id >= 0:
		_last_equipped_parts["accessories_id"] = ProfileManager.accessories_id
	if ProfileManager.mask_id >= 0:
		_last_equipped_parts["mask_id"] = ProfileManager.mask_id
	ProfileManager.head_id = -1
	ProfileManager.accessories_id = -1
	ProfileManager.face_acc_id = -1
	ProfileManager.mask_id = -1
	_on_avatar_updated()


func _on_reset_dummy_pressed() -> void:
	ProfileManager.apply_dummy_preset(ProfileManager.dummy_id, true)
	var dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[clampi(ProfileManager.dummy_id, 0, ProfileManager.CUSTOM_DUMMIES.size() - 1)]
	var def_pid: int = int(dm.get("part_id", 3))
	_last_equipped_parts["head_id"] = int(dm.get("head_id", def_pid))
	_last_equipped_parts["accessories_id"] = int(dm.get("accessories_id", def_pid))
	if ProfileManager.face_acc_id >= 0:
		_last_equipped_parts["face_acc_id"] = ProfileManager.face_acc_id
	if ProfileManager.mask_id >= 0:
		_last_equipped_parts["mask_id"] = ProfileManager.mask_id
	_on_avatar_updated()


func _on_palette_pressed(pal_idx: int) -> void:
	ProfileManager.apply_palette(pal_idx)
	_on_avatar_updated()


func _on_swatch_pressed(col: Color) -> void:
	ProfileManager.set(_active_color_prop, col)
	_on_avatar_updated()


func _on_custom_color_picked(col: Color) -> void:
	ProfileManager.set(_active_color_prop, col)
	_on_avatar_updated()


func _on_randomize_pressed() -> void:
	var base_parts: Array[int] = ProfileManager.get_dummy_part_ids()
	var head_pool: Array[int] = [-1]
	for pid in ProfileManager.get_unlocked_dummy_part_ids_for_slot("head_id"):
		head_pool.append(pid)
	var acc_pool: Array[int] = [-1]
	for pid in ProfileManager.get_unlocked_dummy_part_ids_for_slot("accessories_id"):
		acc_pool.append(pid)
	var mask_pool: Array[int] = [-1]
	for pid in ProfileManager.get_unlocked_dummy_part_ids_for_slot("mask_id"):
		mask_pool.append(pid)
	var torso_pool: Array[int] = ProfileManager.get_unlocked_dummy_part_ids_for_slot("torso_id")
	if torso_pool.is_empty():
		torso_pool = base_parts
	var legs_pool: Array[int] = ProfileManager.get_unlocked_dummy_part_ids_for_slot("legs_id")
	if legs_pool.is_empty():
		legs_pool = base_parts
	var hands_pool: Array[int] = ProfileManager.get_unlocked_dummy_part_ids_for_slot("hands_id")
	if hands_pool.is_empty():
		hands_pool = base_parts
	var skin_pool: Array[int] = ProfileManager.get_unlocked_dummy_part_ids_for_slot("skin_id")
	if skin_pool.is_empty():
		skin_pool = base_parts

	var vis_dummies: Array[int] = ProfileManager.get_visible_dummy_indices()
	ProfileManager.dummy_id = vis_dummies[randi() % vis_dummies.size()]
	ProfileManager.head_id = head_pool[randi() % head_pool.size()]
	ProfileManager.accessories_id = -1 if ProfileManager.BETA_RELEASE_MODE else acc_pool[randi() % acc_pool.size()]
	ProfileManager.face_acc_id = -1
	ProfileManager.mask_id = -1 if ProfileManager.BETA_RELEASE_MODE else mask_pool[randi() % mask_pool.size()]
	ProfileManager.torso_id = torso_pool[randi() % torso_pool.size()]
	ProfileManager.legs_id = legs_pool[randi() % legs_pool.size()]
	ProfileManager.hands_id = hands_pool[randi() % hands_pool.size()]
	ProfileManager.skin_id = skin_pool[randi() % skin_pool.size()]
	if ProfileManager.head_id >= 0:
		_last_equipped_parts["head_id"] = ProfileManager.head_id
	if ProfileManager.accessories_id >= 0:
		_last_equipped_parts["accessories_id"] = ProfileManager.accessories_id
	if ProfileManager.mask_id >= 0:
		_last_equipped_parts["mask_id"] = ProfileManager.mask_id
	ProfileManager.mark_dummy_used(ProfileManager.dummy_id)
	for slot_prop in ["head_id", "accessories_id", "face_acc_id", "mask_id", "torso_id", "legs_id", "hands_id", "skin_id"]:
		var eq_pid: int = int(ProfileManager.get(slot_prop))
		if eq_pid >= 0:
			ProfileManager.mark_dummy_part_used(slot_prop, eq_pid)
	var swatches := ProfileManager.COLOR_SWATCHES
	ProfileManager.shirt_color = swatches[randi() % swatches.size()]
	ProfileManager.pants_color = swatches[randi() % swatches.size()]
	ProfileManager.helmet_color = swatches[randi() % swatches.size()]
	ProfileManager.gear_color = swatches[randi() % swatches.size()]
	_on_avatar_updated()


func _on_avatar_updated() -> void:
	ProfileManager.notify_changed()
	_preview.refresh_from_profile()
	_refresh_ui()


func _refresh_pose_buttons() -> void:
	for i in range(_pose_buttons.size()):
		var cur: bool = (_preview.anim_mode == i)
		var bg_c: Color = Color(0.24, 0.16, 0.06) if cur else Color(0.11, 0.15, 0.22)
		var bd_c: Color = Color(1.0, 0.72, 0.22) if cur else Color(0.32, 0.45, 0.65)
		_style_button(_pose_buttons[i], bg_c, bd_c, 8)


func _get_part_names(prop_name: String) -> Array[String]:
	match prop_name:
		"head_id":
			return ProfileManager.HEAD_NAMES
		"torso_id":
			return ProfileManager.TORSO_NAMES
		"legs_id":
			return ProfileManager.LEGS_NAMES
		"hands_id":
			return ProfileManager.HANDS_NAMES
		"accessories_id":
			return ProfileManager.ACC_NAMES
		"face_acc_id":
			return ProfileManager.SHOP_GLASSES_NAMES
		"mask_id":
			return ProfileManager.SHOP_BEARD_NAMES
		_:
			return ProfileManager.SKIN_NAMES


func _refresh_ui() -> void:
	var dm_idx: int = clampi(ProfileManager.dummy_id, 0, ProfileManager.CUSTOM_DUMMIES.size() - 1)
	var cur_dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[dm_idx]
	_dummy_name_label.text = str(cur_dm.get("name", "FIGHTER")).to_upper()
	_dummy_role_label.text = str(cur_dm.get("role", "Customizable Fighter"))
	_refresh_pose_buttons()

	if _tab_buttons.size() >= 1:
		UIStyle.set_new_badge_visible(_tab_buttons[0], ProfileManager.has_any_new_dummy(), "NewBadge", -6.0, 4.0, 10)
	if _tab_buttons.size() >= 2:
		UIStyle.set_new_badge_visible(_tab_buttons[1], ProfileManager.has_any_new_cosmetic(), "NewBadge", -6.0, 4.0, 10)

	for card in _dummy_cards:
		var c_idx: int = int(card.get_meta("dummy_idx")) if card.has_meta("dummy_idx") else -1
		if c_idx < 0 or c_idx >= ProfileManager.CUSTOM_DUMMIES.size():
			continue
		var sel: bool = (c_idx == dm_idx)
		UIStyle.style_card_button(card, "gold" if sel else "blue", 10, 8, true)
		UIStyle.set_new_badge_visible(card, ProfileManager.is_dummy_new(c_idx), "NewBadge", -6.0, 6.0, 10)

	# Gear & accessory visual icon grid
	_refresh_outfit_ui()

	# Color channels
	for prop in _channel_buttons.keys():
		var cb: Button = _channel_buttons[prop] as Button
		var col_val: Color = ProfileManager.get(prop) as Color
		var active: bool = (prop == _active_color_prop)
		var bg_c: Color = col_val.darkened(0.25) if active else Color(0.10, 0.14, 0.22)
		var bd_c: Color = Color(1.0, 0.85, 0.28) if active else col_val.lightened(0.25)
		_style_button(cb, bg_c, bd_c, 8)
	if is_instance_valid(_custom_color_btn):
		_custom_color_btn.color = ProfileManager.get(_active_color_prop) as Color


func _get_none_icon() -> Texture2D:
	if _none_icon_tex != null:
		return _none_icon_tex
	var size: int = 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(31.5, 31.5)
	for y in range(size):
		for x in range(size):
			var p := Vector2(float(x), float(y))
			var d: float = p.distance_to(center)
			var col := Color(0, 0, 0, 0)
			if d <= 25.0:
				col = Color(0.14, 0.08, 0.10, 0.72)
			var ring_dist: float = absf(d - 22.0)
			var diag_dist: float = absf((p.x - center.x) - (p.y - center.y)) * 0.7071
			var on_slash: bool = d <= 22.5 and diag_dist <= 2.6
			if ring_dist <= 2.6 or on_slash:
				col = Color(0.96, 0.32, 0.34, 0.98)
			elif d > 24.0 and d < 25.5:
				col.a *= clampf(25.5 - d, 0.0, 1.0)
			img.set_pixel(x, y, col)
	_none_icon_tex = ImageTexture.create_from_image(img)
	return _none_icon_tex


func _get_empty_part_icon() -> Texture2D:
	if _empty_part_icon_tex != null:
		return _empty_part_icon_tex
	var size: int = 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(31.5, 31.5)
	for y in range(size):
		for x in range(size):
			var p := Vector2(float(x), float(y))
			var d: float = p.distance_to(center)
			var col := Color(0, 0, 0, 0)
			if d <= 22.0:
				col = Color(0.10, 0.15, 0.24, 0.55)
			if absf(d - 20.0) <= 1.6:
				var ang: float = atan2(p.y - center.y, p.x - center.x)
				if int(floor((ang + PI) * 4.0)) % 2 == 0:
					col = Color(0.48, 0.66, 0.88, 0.85)
			elif absf(p.x - center.x) <= 7.0 and absf(p.y - center.y) <= 1.6:
				col = Color(0.56, 0.74, 0.94, 0.82)
			img.set_pixel(x, y, col)
	_empty_part_icon_tex = ImageTexture.create_from_image(img)
	return _empty_part_icon_tex


func _get_part_display_name(prop_name: String, pid: int) -> String:
	if pid < 0:
		return "None (Remove)"
	if prop_name == "head_id":
		if pid >= ModularCharacter.SHOP_HAIR_ID_BASE:
			var hi: int = pid - ModularCharacter.SHOP_HAIR_ID_BASE
			return ProfileManager.SHOP_HAIR_NAMES[hi] if hi < ProfileManager.SHOP_HAIR_NAMES.size() else ("Hair %d" % hi)
		if pid >= ModularCharacter.SHOP_HAT_ID_BASE:
			var hti: int = pid - ModularCharacter.SHOP_HAT_ID_BASE
			return ProfileManager.SHOP_HAT_NAMES[hti] if hti < ProfileManager.SHOP_HAT_NAMES.size() else ("Hat %d" % hti)
	elif prop_name == "skin_id" and pid >= ModularCharacter.SHOP_SKIN_ID_BASE:
		var si: int = pid - ModularCharacter.SHOP_SKIN_ID_BASE
		return ProfileManager.SHOP_SKIN_NAMES[si] if si < ProfileManager.SHOP_SKIN_NAMES.size() else ("Head %d" % si)
	elif prop_name == "face_acc_id" and pid >= ModularCharacter.SHOP_GLASSES_ID_BASE:
		var gi: int = pid - ModularCharacter.SHOP_GLASSES_ID_BASE
		return ProfileManager.SHOP_GLASSES_NAMES[gi] if gi < ProfileManager.SHOP_GLASSES_NAMES.size() else ("Glasses %d" % gi)
	elif prop_name == "mask_id" and pid >= ModularCharacter.SHOP_BEARD_ID_BASE:
		var bi: int = pid - ModularCharacter.SHOP_BEARD_ID_BASE
		return ProfileManager.SHOP_BEARD_NAMES[bi] if bi < ProfileManager.SHOP_BEARD_NAMES.size() else ("Beard %d" % bi)
	var names_list: Array[String] = _get_part_names(prop_name)
	return names_list[pid] if pid >= 0 and pid < names_list.size() else ("Part %d" % pid)


func _get_part_texture_path(prop_name: String, part_id: int) -> String:
	match prop_name:
		"head_id":
			return ModularCharacter.get_part_texture_path("head", part_id)
		"accessories_id":
			return ModularCharacter.get_part_texture_path("accessories", clampi(part_id, 0, ModularCharacter.MAX_PART_INDEX))
		"face_acc_id":
			return ModularCharacter.get_face_acc_texture_path(part_id)
		"mask_id":
			return ModularCharacter.get_mask_texture_path(part_id)
		"torso_id":
			return ModularCharacter.get_part_texture_path("torso", clampi(part_id, 0, ModularCharacter.MAX_PART_INDEX))
		"legs_id":
			return ModularCharacter.get_part_texture_path("legs", clampi(part_id, 0, ModularCharacter.MAX_PART_INDEX))
		"hands_id":
			return ModularCharacter.get_part_texture_path("hands", clampi(part_id, 0, ModularCharacter.MAX_PART_INDEX))
		_:
			return ModularCharacter.get_part_texture_path("skin", ModularCharacter.clamp_skin_id(part_id))


func _get_part_icon(prop_name: String, part_id: int) -> Texture2D:
	if part_id < 0:
		return _get_none_icon()
	var key: String = "%s:%d" % [prop_name, part_id]
	if _part_icon_cache.has(key):
		return _part_icon_cache[key] as Texture2D

	var path: String = _get_part_texture_path(prop_name, part_id)
	var tex: Texture2D = load(path) as Texture2D if not path.is_empty() else null
	if tex == null:
		var fallback_empty := _get_empty_part_icon()
		_part_icon_cache[key] = fallback_empty
		return fallback_empty

	var sheet_img: Image = tex.get_image()
	if sheet_img == null:
		var fallback_null := _get_empty_part_icon()
		_part_icon_cache[key] = fallback_null
		return fallback_null
	if sheet_img.get_format() != Image.FORMAT_RGBA8:
		sheet_img.convert(Image.FORMAT_RGBA8)

	var frames: int = ModularCharacter.SHEET_FRAMES if sheet_img.get_width() >= sheet_img.get_height() * 4 else 1
	var fw: int = maxi(1, sheet_img.get_width() / frames)
	var fh: int = sheet_img.get_height()

	var cropped: Image = null
	var used := Rect2i()
	if prop_name == "hands_id":
		var half_w: int = maxi(1, fw / 2)
		var left_hand: Image = sheet_img.get_region(Rect2i(0, 0, half_w, fh))
		var left_used: Rect2i = left_hand.get_used_rect()
		if left_used.size.x > 0 and left_used.size.y > 0:
			cropped = left_hand
			used = left_used

	if cropped == null:
		for f in range(frames):
			var frame_img: Image = sheet_img.get_region(Rect2i(f * fw, 0, fw, fh))
			var f_used: Rect2i = frame_img.get_used_rect()
			if f_used.size.x > 0 and f_used.size.y > 0:
				cropped = frame_img
				used = f_used
				break

	if cropped == null or used.size.x <= 0 or used.size.y <= 0:
		var empty_tex := _get_empty_part_icon()
		_part_icon_cache[key] = empty_tex
		return empty_tex

	var trimmed: Image = cropped.get_region(used)
	var scale_f: float = 54.0 / float(maxi(used.size.x, used.size.y))
	var tw: int = maxi(1, int(round(float(used.size.x) * scale_f)))
	var th: int = maxi(1, int(round(float(used.size.y) * scale_f)))
	trimmed.resize(tw, th, Image.INTERPOLATE_LANCZOS)

	var sq := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	sq.fill(Color(0, 0, 0, 0))
	sq.blit_rect(trimmed, Rect2i(0, 0, tw, th), Vector2i((64 - tw) / 2, (64 - th) / 2))
	var out_tex := ImageTexture.create_from_image(sq)
	_part_icon_cache[key] = out_tex
	return out_tex


func _make_dummy_icon(dummy_idx: int) -> Texture2D:
	var dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[clampi(dummy_idx, 0, ProfileManager.CUSTOM_DUMMIES.size() - 1)]
	var def_part: int = int(dm.get("part_id", 3))
	var s_idx: int = clampi(int(dm.get("skin_id", def_part)), 0, ModularCharacter.MAX_PART_INDEX)
	var t_idx: int = clampi(int(dm.get("torso_id", def_part)), 0, ModularCharacter.MAX_PART_INDEX)
	var h_idx: int = int(dm.get("head_id", def_part))
	var skin_tex: Texture2D = load(ModularCharacter.get_part_texture_path("skin", s_idx)) as Texture2D
	if skin_tex == null:
		return null

	var canvas := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	canvas.fill(Color(0, 0, 0, 0))

	var blit_part := func(tex: Texture2D, base_pos: Vector2, piv: Vector2, sc: Vector2, fl: Vector2i):
		if tex == null:
			return
		var n_frames: int = ModularCharacter.SHEET_FRAMES if tex.get_width() >= tex.get_height() * 4 else 1
		var fw: int = maxi(1, tex.get_width() / n_frames)
		var fh: int = maxi(1, tex.get_height())
		var img: Image = tex.get_image().get_region(Rect2i(0, 0, fw, fh))
		if img.is_compressed():
			img.decompress()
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

	var skin_piv: Vector2 = ModularCharacter.get_asset_pivot("skin", s_idx, t_idx)
	var skin_sc: Vector2 = ModularCharacter.get_asset_scale("skin", s_idx, t_idx)
	var skin_fl: Vector2i = ModularCharacter.get_asset_flip("skin", s_idx, t_idx)
	var skin_z: int = ModularCharacter.get_asset_z_offset("skin", s_idx, t_idx)
	var origin_center := Vector2(128.0, 128.0)

	var head_tex: Texture2D = null
	if h_idx >= 0:
		head_tex = load(ModularCharacter.get_part_texture_path("head", clampi(h_idx, 0, ModularCharacter.MAX_PART_INDEX))) as Texture2D
	var h_piv := ModularCharacter.get_asset_pivot("head", h_idx, s_idx) if h_idx >= 0 else Vector2.ZERO
	var h_sc := (ModularCharacter.get_asset_scale("head", h_idx, s_idx) * skin_sc) if h_idx >= 0 else Vector2.ONE
	var h_fl := ModularCharacter.get_asset_flip("head", h_idx, s_idx) if h_idx >= 0 else Vector2i.ZERO
	var h_z := ModularCharacter.get_asset_z_offset("head", h_idx, s_idx) if h_idx >= 0 else 0

	if head_tex != null and h_z < skin_z:
		blit_part.call(head_tex, origin_center, h_piv, h_sc, h_fl)
		blit_part.call(skin_tex, origin_center, skin_piv, skin_sc, skin_fl)
	else:
		blit_part.call(skin_tex, origin_center, skin_piv, skin_sc, skin_fl)
		if head_tex != null:
			blit_part.call(head_tex, origin_center, h_piv, h_sc, h_fl)

	var used: Rect2i = canvas.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return null
	var trimmed: Image = canvas.get_region(used)
	var scale_f: float = 112.0 / float(maxi(used.size.x, used.size.y))
	var tw: int = maxi(1, int(round(float(used.size.x) * scale_f)))
	var th: int = maxi(1, int(round(float(used.size.y) * scale_f)))
	trimmed.resize(tw, th, Image.INTERPOLATE_LANCZOS)
	var sq := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	sq.fill(Color(0, 0, 0, 0))
	sq.blit_rect(trimmed, Rect2i(0, 0, tw, th), Vector2i((128 - tw) / 2, (128 - th) / 2))
	return ImageTexture.create_from_image(sq)
