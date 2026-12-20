extends Control

signal closed

const UIStyle = preload("res://scripts/UIStyle.gd")
const TEX_BG: Texture2D = preload("res://assets/tilemaps/bgs/bg_main_menu_hd.webp")
const SND_TEST_SFX: AudioStream = preload("res://assets/audio/shoot_ak47.wav")

const GOLD_BORDER := Color(1.0, 0.84, 0.24, 0.98)
const GOLD_TEXT := Color(1.0, 0.88, 0.34)
const CARD_BG := Color(0.06, 0.09, 0.15, 0.98)
const HDR_BG := Color(0.11, 0.16, 0.26, 0.96)
const COL1_WIDTH: float = 245.0
const COL3_WIDTH: float = 132.0

var is_embedded_popup: bool = false

var _popup_card: PanelContainer
var _popup_tween: Tween
var _tab_buttons: Array[Button] = []
var _tab_pages: Array[Control] = []
var _active_tab_idx: int = 0
var _slider_knob_tex: Texture2D
var _slider_knob_hl_tex: Texture2D

var _layout_overlay: Control
var _drag_handles: Dictionary = {}
var _dragging_key: String = ""
var _selected_layout_key: String = "left_stick"
var _layout_sel_lbl: Label
var _layout_size_slider: HSlider
var _drag_center_offset: Vector2 = Vector2.ZERO
var _layout_backup: Dictionary = {}
var _test_sfx_player: AudioStreamPlayer
var _audio_sync_callbacks: Array[Callable] = []
var _is_syncing_audio_ui: bool = false


func _ready() -> void:
	if not is_embedded_popup:
		SettingsManager.play_bgm("menu")
	_test_sfx_player = AudioStreamPlayer.new()
	_test_sfx_player.bus = "SFX"
	_test_sfx_player.stream = SND_TEST_SFX
	add_child(_test_sfx_player)
	_build_ui()
	if not SettingsManager.settings_changed.is_connected(_sync_audio_ui):
		SettingsManager.settings_changed.connect(_sync_audio_ui)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(_layout_overlay) and _layout_overlay.visible:
			_layout_overlay.visible = false
		else:
			_close_popup()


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


func _style_button(btn: Button, _bg: Color, border: Color, _corner: int = 10) -> void:
	var icon_name: String = "" if btn.icon != null else UIStyle.infer_icon_for_text(btn.text)
	UIStyle.style_layer_button(btn, _variant_for_color(border), icon_name, 14, 8)


func _make_win_card_stylebox() -> StyleBox:
	return UIStyle.make_panel_stylebox("gold", 16, 14)


func _make_tab_stylebox(active: bool, hover: bool = false) -> StyleBox:
	var vk: String = "gold" if active else "dark"
	var sk: String = "hover" if hover else "normal"
	var t_set: Dictionary = UIStyle.HD_BTN_TEXTURES[vk] as Dictionary
	var tex: Texture2D = t_set[sk] as Texture2D
	return UIStyle.make_hd_texture_stylebox(tex, 20, 11, 20.0, 20.0, 14.0, 14.0, Color.WHITE)


func _get_slider_knob_tex(highlight: bool) -> Texture2D:
	if not highlight and _slider_knob_tex != null:
		return _slider_knob_tex
	if highlight and _slider_knob_hl_tex != null:
		return _slider_knob_hl_tex
	var sz: int = 22
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var center := Vector2(float(sz) * 0.5 - 0.5, float(sz) * 0.5 - 0.5)
	var outer_r: float = float(sz) * 0.5 - 1.0
	var inner_r: float = outer_r - 2.6
	var rim_col: Color = Color(1.0, 0.92, 0.45) if highlight else Color(1.0, 0.82, 0.22)
	var core_col: Color = Color(1.0, 0.98, 0.86) if highlight else Color(0.98, 0.92, 0.62)
	for y in range(sz):
		for x in range(sz):
			var d: float = Vector2(float(x), float(y)).distance_to(center)
			if d > outer_r + 0.8:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			else:
				var a: float = clampf(outer_r + 0.5 - d, 0.0, 1.0)
				var base: Color = core_col if d < inner_r else rim_col
				base.a = a
				img.set_pixel(x, y, base)
	var tex := ImageTexture.create_from_image(img)
	if highlight:
		_slider_knob_hl_tex = tex
	else:
		_slider_knob_tex = tex
	return tex


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	if not is_embedded_popup:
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

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.03, 0.06, 0.84)
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
				_close_popup()
	)
	add_child(shade)

	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cc)
	UIStyle.apply_safe_area_to_control(cc)

	_popup_card = PanelContainer.new()
	_popup_card.custom_minimum_size = Vector2(820, 540)
	_popup_card.mouse_filter = Control.MOUSE_FILTER_STOP
	_popup_card.add_theme_stylebox_override("panel", _make_win_card_stylebox())
	cc.add_child(_popup_card)

	var card_v := VBoxContainer.new()
	card_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	card_v.add_theme_constant_override("separation", 10)
	_popup_card.add_child(card_v)

	# Popup Header
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	card_v.add_child(header)

	var hdr_spacer := Control.new()
	hdr_spacer.custom_minimum_size = Vector2(98, 0)
	header.add_child(hdr_spacer)

	var title := Label.new()
	title.text = "GAME SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UIStyle.FONT_MAIN)
	title.add_theme_font_size_override("font_size", 24)
	title.modulate = Color(1.0, 0.84, 0.24)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(98, 38)
	close_btn.focus_mode = Control.FOCUS_NONE
	UIStyle.style_layer_button(close_btn, "red", "", 14, 8)
	close_btn.pressed.connect(_close_popup)
	header.add_child(close_btn)

	# 3-Tab Bar (CONTROLS, CONFIGURATION, AUDIO)
	var tab_bar := HBoxContainer.new()
	tab_bar.add_theme_constant_override("separation", 10)
	card_v.add_child(tab_bar)

	var pages_host := Control.new()
	pages_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pages_host.clip_contents = true
	card_v.add_child(pages_host)

	_tab_buttons.clear()
	_tab_pages.clear()
	var tab_specs: Array[Dictionary] = [
		{"title": "CONTROLS", "icon": "crosshair"},
		{"title": "CONFIGURATION", "icon": "gear"},
		{"title": "AUDIO", "icon": "thunder"}
	]
	for idx in range(tab_specs.size()):
		var spec: Dictionary = tab_specs[idx]
		var tbtn := Button.new()
		tbtn.text = str(spec["title"])
		tbtn.icon = UIStyle.get_icon(str(spec["icon"]))
		tbtn.expand_icon = true
		tbtn.custom_minimum_size = Vector2(0, 42)
		tbtn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tbtn.focus_mode = Control.FOCUS_NONE
		tbtn.add_theme_font_override("font", UIStyle.FONT_MAIN)
		tbtn.add_theme_font_size_override("font_size", 15)
		tbtn.add_theme_constant_override("icon_max_width", 20)
		tbtn.add_theme_constant_override("h_separation", 8)
		tbtn.pressed.connect(_select_tab.bind(idx))
		tab_bar.add_child(tbtn)
		_tab_buttons.append(tbtn)

	_tab_pages.append(_build_controls_tab(pages_host))
	_tab_pages.append(_build_configuration_tab(pages_host))
	_tab_pages.append(_build_audio_tab(pages_host))

	_select_tab(0)
	_build_touch_layout_overlay()


func open_popup() -> void:
	_sync_audio_ui()
	_select_tab(0)
	visible = true
	if _popup_tween != null and _popup_tween.is_valid():
		_popup_tween.kill()
	_popup_card.pivot_offset = (_popup_card.size if _popup_card.size.x > 0.0 else _popup_card.custom_minimum_size) * 0.5
	_popup_card.scale = Vector2(0.92, 0.92)
	_popup_card.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_popup_tween = create_tween()
	_popup_tween.set_parallel(true)
	_popup_tween.tween_property(_popup_card, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_popup_tween.tween_property(_popup_card, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _close_popup() -> void:
	if _layout_overlay != null and _layout_overlay.visible:
		_cancel_layout_editor()
	if is_embedded_popup:
		visible = false
		closed.emit()
	else:
		NetworkManager.go_to_main_menu()


func _select_tab(idx: int) -> void:
	_active_tab_idx = clampi(idx, 0, maxi(0, _tab_pages.size() - 1))
	for i in range(_tab_pages.size()):
		_tab_pages[i].visible = (i == _active_tab_idx)
	for i in range(_tab_buttons.size()):
		var btn: Button = _tab_buttons[i]
		var is_act: bool = (i == _active_tab_idx)
		btn.add_theme_stylebox_override("normal", _make_tab_stylebox(is_act, false))
		btn.add_theme_stylebox_override("hover", _make_tab_stylebox(is_act, true))
		btn.add_theme_stylebox_override("pressed", _make_tab_stylebox(true, false))
		btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.42) if is_act else Color(0.76, 0.84, 0.96))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.56) if is_act else Color(0.92, 0.96, 1.0))
		btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.96, 0.65))
		btn.add_theme_color_override("icon_normal_color", GOLD_TEXT if is_act else Color(0.72, 0.82, 0.96))
		btn.add_theme_color_override("icon_hover_color", Color(1.0, 0.94, 0.52) if is_act else Color.WHITE)


func _create_tab_table(pages_host: Control, col1: String, col2: String, col3: String) -> Dictionary:
	var page := VBoxContainer.new()
	page.set_anchors_preset(Control.PRESET_FULL_RECT)
	page.add_theme_constant_override("separation", 8)
	pages_host.add_child(page)

	var hdr_panel := PanelContainer.new()
	hdr_panel.custom_minimum_size = Vector2(0, 46)
	hdr_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("topbar", 30, 12))
	page.add_child(hdr_panel)

	var hdr_row := HBoxContainer.new()
	hdr_row.add_theme_constant_override("separation", 12)
	hdr_panel.add_child(hdr_row)

	var h1 := Label.new()
	h1.text = col1
	h1.custom_minimum_size = Vector2(COL1_WIDTH, 0)
	h1.add_theme_font_size_override("font_size", 13)
	h1.modulate = Color(1.0, 0.86, 0.34)
	h1.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	h1.add_theme_constant_override("outline_size", 2)
	hdr_row.add_child(h1)

	var h2 := Label.new()
	h2.text = col2
	h2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h2.add_theme_font_size_override("font_size", 13)
	h2.modulate = Color(0.76, 0.84, 0.96)
	h2.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	h2.add_theme_constant_override("outline_size", 2)
	hdr_row.add_child(h2)

	var h3 := Label.new()
	h3.text = col3
	h3.custom_minimum_size = Vector2(COL3_WIDTH, 0)
	h3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h3.add_theme_font_size_override("font_size", 13)
	h3.modulate = Color(0.45, 0.96, 0.56)
	h3.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	h3.add_theme_constant_override("outline_size", 2)
	hdr_row.add_child(h3)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(scroll)

	var rows_v := VBoxContainer.new()
	rows_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rows_v.add_theme_constant_override("separation", 6)
	rows_v.set_meta("row_idx", 0)
	scroll.add_child(rows_v)

	return {"page": page, "rows": rows_v}


func _make_table_row_panel(rows_v: VBoxContainer, highlight_gold: bool = false) -> HBoxContainer:
	var r_idx: int = int(rows_v.get_meta("row_idx", 0))
	rows_v.set_meta("row_idx", r_idx + 1)

	var row_panel := PanelContainer.new()
	row_panel.custom_minimum_size = Vector2(0, 62)
	row_panel.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox("gold" if highlight_gold else "blue", 20, 12))
	rows_v.add_child(row_panel)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 12)
	row_panel.add_child(hb)
	return hb


func _add_row_label_block(row_hb: HBoxContainer, title_txt: String, desc_txt: String, title_col: Color = Color(0.96, 0.98, 1.0)) -> void:
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(COL1_WIDTH, 0)
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 2)
	row_hb.add_child(vb)

	var lbl := Label.new()
	lbl.text = title_txt
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	lbl.modulate = title_col
	vb.add_child(lbl)

	if not desc_txt.is_empty():
		var dl := Label.new()
		dl.text = desc_txt
		dl.add_theme_font_size_override("font_size", 11)
		dl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		dl.modulate = Color(0.64, 0.74, 0.88)
		vb.add_child(dl)


func _build_controls_tab(pages_host: Control) -> Control:
	var tbl := _create_tab_table(pages_host, "CONTROL SETTING", "ADJUSTMENT", "VALUE / STATUS")
	var v: VBoxContainer = tbl["rows"] as VBoxContainer

	_add_action_row(v, "Touch Controls Layout", "Drag sticks, fire, reload & ability buttons", "CUSTOMIZE TOUCH CONTROLS", "orange", _open_layout_editor)

	_add_slider_row(v, "Movement Stick Speed", "Left stick movement responsiveness", 0.4, 2.0, 0.05, SettingsManager.move_stick_sensitivity, "%.2fx", 1.0, func(val: float):
		SettingsManager.move_stick_sensitivity = val
		SettingsManager.apply_and_save()
	)

	_add_slider_row(v, "Aim Sensitivity", "Rotation stick aiming speed (0.05x - 1.00x)", SettingsManager.AIM_SENS_MIN, SettingsManager.AIM_SENS_MAX, 0.05, SettingsManager.aim_stick_sensitivity, "%.2fx", 0.65, func(val: float):
		SettingsManager.aim_stick_sensitivity = clampf(val, SettingsManager.AIM_SENS_MIN, SettingsManager.AIM_SENS_MAX)
		SettingsManager.apply_and_save()
	)

	_add_toggle_row(v, "Invert Up/Down Aim", "Flip vertical aiming axis", SettingsManager.invert_y_axis, func(on: bool):
		SettingsManager.invert_y_axis = on
		SettingsManager.apply_and_save()
	)
	return tbl["page"] as Control


func _build_configuration_tab(pages_host: Control) -> Control:
	var tbl := _create_tab_table(pages_host, "CONFIGURATION", "OPTIONS", "VALUE / STATUS")
	var v: VBoxContainer = tbl["rows"] as VBoxContainer

	_add_enemy_highlight_row(v)
	_add_fps_limit_row(v)
	return tbl["page"] as Control


func _build_audio_tab(pages_host: Control) -> Control:
	_audio_sync_callbacks.clear()
	var tbl := _create_tab_table(pages_host, "AUDIO CHANNEL", "LEVEL / STATE", "VALUE / STATUS")
	var v: VBoxContainer = tbl["rows"] as VBoxContainer

	var music_row := _add_toggle_row(v, "Music", "Menu trap music & battle themes", SettingsManager.music_enabled and not SettingsManager.master_muted, func(on: bool):
		SettingsManager.music_enabled = on
		if on:
			SettingsManager.master_muted = false
			if SettingsManager.master_volume <= 0.005:
				SettingsManager.master_volume = 0.85
			if SettingsManager.music_volume <= 0.005:
				SettingsManager.music_volume = 0.45
		SettingsManager.apply_and_save()
	)
	var m_btn: Button = music_row["button"] as Button
	var m_lbl: Label = music_row["state_label"] as Label
	_audio_sync_callbacks.append(func():
		var m_on: bool = SettingsManager.music_enabled and not SettingsManager.master_muted
		m_btn.set_pressed_no_signal(m_on)
		m_lbl.text = "Active" if m_on else "Disabled"
		m_lbl.modulate = Color(0.48, 0.94, 0.62) if m_on else Color(0.56, 0.64, 0.76)
		_style_toggle_pill(m_btn, m_on)
	)

	var sfx_row := _add_toggle_row(v, "Sound FX", "Gunfire, blasts, pickups & UI", SettingsManager.sfx_enabled and not SettingsManager.master_muted, func(on: bool):
		SettingsManager.sfx_enabled = on
		if on:
			SettingsManager.master_muted = false
			if SettingsManager.master_volume <= 0.005:
				SettingsManager.master_volume = 0.85
			if SettingsManager.sfx_volume <= 0.005:
				SettingsManager.sfx_volume = 0.85
		SettingsManager.apply_and_save()
	)
	var s_btn: Button = sfx_row["button"] as Button
	var s_lbl: Label = sfx_row["state_label"] as Label
	_audio_sync_callbacks.append(func():
		var s_on: bool = SettingsManager.sfx_enabled and not SettingsManager.master_muted
		s_btn.set_pressed_no_signal(s_on)
		s_lbl.text = "Active" if s_on else "Disabled"
		s_lbl.modulate = Color(0.48, 0.94, 0.62) if s_on else Color(0.56, 0.64, 0.76)
		_style_toggle_pill(s_btn, s_on)
	)

	var master_row := _add_slider_row(v, "Master Volume", "Global output across all audio", 0.0, 1.0, 0.02, SettingsManager.master_volume, "%d%%", 100.0, func(val: float):
		SettingsManager.master_volume = val
		if val > 0.005:
			SettingsManager.master_muted = false
		SettingsManager.apply_and_save()
	)
	var mv_sl: HSlider = master_row["slider"] as HSlider
	var mv_lbl: Label = master_row["value_label"] as Label
	_audio_sync_callbacks.append(func():
		mv_sl.set_value_no_signal(SettingsManager.master_volume)
		mv_lbl.text = "%d%%" % (SettingsManager.master_volume * 100.0)
	)

	var sfx_vol_row := _add_slider_row(v, "Sound Effects", "Weapon & explosion loudness", 0.0, 1.0, 0.02, SettingsManager.sfx_volume, "%d%%", 100.0, func(val: float):
		SettingsManager.sfx_volume = val
		if val > 0.005:
			SettingsManager.sfx_enabled = true
			SettingsManager.master_muted = false
		SettingsManager.apply_and_save()
	)
	var sv_sl: HSlider = sfx_vol_row["slider"] as HSlider
	var sv_lbl: Label = sfx_vol_row["value_label"] as Label
	_audio_sync_callbacks.append(func():
		sv_sl.set_value_no_signal(SettingsManager.sfx_volume)
		sv_lbl.text = "%d%%" % (SettingsManager.sfx_volume * 100.0)
	)

	var music_vol_row := _add_slider_row(v, "Background Music", "Menu & arena music loudness", 0.0, 1.0, 0.02, SettingsManager.music_volume, "%d%%", 100.0, func(val: float):
		SettingsManager.music_volume = val
		if val > 0.005:
			SettingsManager.music_enabled = true
			SettingsManager.master_muted = false
		SettingsManager.apply_and_save()
	)
	var muv_sl: HSlider = music_vol_row["slider"] as HSlider
	var muv_lbl: Label = music_vol_row["value_label"] as Label
	_audio_sync_callbacks.append(func():
		muv_sl.set_value_no_signal(SettingsManager.music_volume)
		muv_lbl.text = "%d%%" % (SettingsManager.music_volume * 100.0)
	)

	_add_action_row(v, "Audio Preview", "Play a sample shot on SFX bus", "TEST SOUND", "sky", func(): _test_sfx_player.play())
	return tbl["page"] as Control


func _sync_audio_ui() -> void:
	if _is_syncing_audio_ui:
		return
	_is_syncing_audio_ui = true
	for cb in _audio_sync_callbacks:
		if cb.is_valid():
			cb.call()
	_is_syncing_audio_ui = false


func _add_slider_row(
	parent: VBoxContainer,
	title_txt: String,
	desc_txt: String,
	min_v: float,
	max_v: float,
	step_v: float,
	initial: float,
	fmt: String,
	display_scale: float,
	on_change: Callable
) -> Dictionary:
	var row := _make_table_row_panel(parent, false)
	_add_row_label_block(row, title_txt, desc_txt)

	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.value = initial
	slider.custom_minimum_size = Vector2(0, 28)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.focus_mode = Control.FOCUS_NONE
	UIStyle.style_tactical_slider(slider)
	row.add_child(slider)

	var val_pill := PanelContainer.new()
	val_pill.custom_minimum_size = Vector2(COL3_WIDTH, 42)
	val_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	val_pill.add_theme_stylebox_override("panel", UIStyle.make_row_stylebox("gold", 14, 8))
	row.add_child(val_pill)

	var val_lbl := Label.new()
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val_lbl.add_theme_font_size_override("font_size", 14)
	val_lbl.modulate = GOLD_TEXT
	val_lbl.text = fmt % (initial * display_scale)
	val_pill.add_child(val_lbl)

	slider.value_changed.connect(func(v: float):
		val_lbl.text = fmt % (v * display_scale)
		on_change.call(v)
	)
	return {"slider": slider, "value_label": val_lbl}


func _style_toggle_pill(btn: Button, on: bool) -> void:
	if on:
		btn.text = "ON"
		btn.icon = UIStyle.get_icon("check")
		UIStyle.style_layer_button(btn, "green", "", 12, 6)
		btn.add_theme_color_override("font_color", Color(0.75, 1.0, 0.82))
		btn.add_theme_color_override("font_hover_color", Color(0.90, 1.0, 0.94))
		btn.add_theme_color_override("icon_normal_color", Color(0.75, 1.0, 0.82))
	else:
		btn.text = "OFF"
		btn.icon = null
		UIStyle.style_layer_button(btn, "red", "", 12, 6)
		btn.add_theme_color_override("font_color", Color(1.0, 0.78, 0.76))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.88, 0.86))


func _add_toggle_row(parent: VBoxContainer, title_txt: String, desc_txt: String, initial: bool, on_toggle: Callable) -> Dictionary:
	var row := _make_table_row_panel(parent, false)
	_add_row_label_block(row, title_txt, desc_txt)

	var state_lbl := Label.new()
	state_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	state_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	state_lbl.add_theme_font_size_override("font_size", 13)
	state_lbl.text = "Active" if initial else "Disabled"
	state_lbl.modulate = Color(0.48, 0.94, 0.62) if initial else Color(0.56, 0.64, 0.76)
	row.add_child(state_lbl)

	var btn := Button.new()
	btn.toggle_mode = true
	btn.button_pressed = initial
	btn.expand_icon = true
	btn.custom_minimum_size = Vector2(COL3_WIDTH, 36)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 14)
	btn.add_theme_constant_override("icon_max_width", 18)
	btn.add_theme_constant_override("h_separation", 8)
	_style_toggle_pill(btn, initial)
	btn.toggled.connect(func(on: bool):
		state_lbl.text = "Active" if on else "Disabled"
		state_lbl.modulate = Color(0.48, 0.94, 0.62) if on else Color(0.56, 0.64, 0.76)
		_style_toggle_pill(btn, on)
		on_toggle.call(on)
	)
	row.add_child(btn)
	return {"button": btn, "state_label": state_lbl}


func _add_fps_limit_row(parent: VBoxContainer) -> void:
	var is_mobile: bool = OS.has_feature("mobile") or OS.get_name() == "Android"
	var max_mobile_mode: int = SettingsManager.get_max_supported_fps_mode() if is_mobile else (SettingsManager.FPS_VALUES.size() - 1)
	var option_count: int = 3 if is_mobile else SettingsManager.FPS_LABELS.size()
	var row := _make_table_row_panel(parent, false)
	_add_row_label_block(row, "Frame Rate Limit", "Target max FPS (60 / 90 / 120)" if is_mobile else "Target max FPS (60 / 90 / 120 / Max)", Color(0.45, 0.92, 1.0))

	var btn_box := HBoxContainer.new()
	btn_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn_box.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_box.add_theme_constant_override("separation", 5)
	row.add_child(btn_box)

	var status_lbl := Label.new()
	status_lbl.custom_minimum_size = Vector2(COL3_WIDTH, 0)
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	status_lbl.add_theme_font_size_override("font_size", 13)
	row.add_child(status_lbl)

	var fps_btns: Array[Button] = []
	var refresh_fps := func() -> void:
		var cur_mode: int = clampi(SettingsManager.fps_limit_mode, 0, max_mobile_mode)
		if is_mobile and SettingsManager.fps_limit_mode != cur_mode:
			SettingsManager.fps_limit_mode = cur_mode
		for i in range(fps_btns.size()):
			var locked: bool = is_mobile and (i > max_mobile_mode)
			var is_sel: bool = (i == cur_mode) and not locked
			fps_btns[i].disabled = locked
			UIStyle.style_layer_button(fps_btns[i], "gold" if is_sel else "blue", "", 12, 6)
			if locked:
				fps_btns[i].modulate = Color(0.45, 0.48, 0.54, 0.55)
			else:
				fps_btns[i].modulate = Color.WHITE if is_sel else Color(0.75, 0.84, 0.95)
		status_lbl.text = SettingsManager.FPS_LABELS[cur_mode]
		status_lbl.modulate = Color(0.48, 0.94, 0.62)

	var short_labels: Array[String] = ["60", "90", "120", "MAX"]
	for i in range(option_count):
		var b := Button.new()
		b.text = short_labels[i] if i < short_labels.size() else SettingsManager.FPS_LABELS[i]
		b.custom_minimum_size = Vector2(56, 32)
		b.focus_mode = Control.FOCUS_NONE
		var mode_idx := i
		b.pressed.connect(func():
			if is_mobile and mode_idx > max_mobile_mode:
				return
			SettingsManager.fps_limit_mode = mode_idx
			SettingsManager.apply_and_save()
			refresh_fps.call()
		)
		btn_box.add_child(b)
		fps_btns.append(b)

	refresh_fps.call()


func _add_enemy_highlight_row(parent: VBoxContainer) -> void:
	var row := _make_table_row_panel(parent, false)
	_add_row_label_block(row, "Enemy Highlight", "Outline color around enemies", Color(1.0, 0.86, 0.34))

	var swatch_box := HBoxContainer.new()
	swatch_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	swatch_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	swatch_box.alignment = BoxContainer.ALIGNMENT_CENTER
	swatch_box.add_theme_constant_override("separation", 6)
	row.add_child(swatch_box)

	var status_lbl := Label.new()
	status_lbl.custom_minimum_size = Vector2(COL3_WIDTH, 0)
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	status_lbl.add_theme_font_size_override("font_size", 13)
	row.add_child(status_lbl)

	var swatch_btns: Array[Dictionary] = []
	var refresh_swatches := func() -> void:
		var cur_id: String = SettingsManager.enemy_highlight_color_id
		for entry in swatch_btns:
			var b: Button = entry["button"] as Button
			var eid: String = str(entry["id"])
			var col: Color = entry["color"] as Color
			var is_sel: bool = (eid == cur_id)
			var make_sb := func(is_hov: bool) -> StyleBoxFlat:
				var sb := StyleBoxFlat.new()
				sb.bg_color = Color(0.16, 0.19, 0.25, 0.96) if eid == "off" else col
				if is_hov and not is_sel:
					sb.bg_color = sb.bg_color.lightened(0.14)
				sb.set_corner_radius_all(7)
				sb.border_width_left = 3 if is_sel else 2
				sb.border_width_right = 3 if is_sel else 2
				sb.border_width_top = 3 if is_sel else 2
				sb.border_width_bottom = 3 if is_sel else 2
				sb.border_color = Color.WHITE if is_sel else (Color(0.55, 0.62, 0.74, 0.9) if is_hov else Color(0.06, 0.09, 0.14, 0.92))
				return sb
			b.add_theme_stylebox_override("normal", make_sb.call(false))
			b.add_theme_stylebox_override("hover", make_sb.call(true))
			b.add_theme_stylebox_override("pressed", make_sb.call(true))
			b.add_theme_stylebox_override("focus", make_sb.call(true))
		status_lbl.text = SettingsManager.get_enemy_highlight_label()
		status_lbl.modulate = Color(0.58, 0.66, 0.78) if cur_id == "off" else SettingsManager.get_enemy_highlight_color().lightened(0.22)

	for opt in SettingsManager.ENEMY_HIGHLIGHT_OPTIONS:
		var opt_id: String = str(opt["id"])
		var opt_lbl: String = str(opt["label"])
		var opt_col: Color = opt["color"] as Color
		var sbtn := Button.new()
		sbtn.custom_minimum_size = Vector2(44 if opt_id == "off" else 34, 34)
		sbtn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sbtn.focus_mode = Control.FOCUS_NONE
		sbtn.tooltip_text = opt_lbl
		if opt_id == "off":
			sbtn.text = "OFF"
			sbtn.add_theme_font_override("font", UIStyle.FONT_MAIN)
			sbtn.add_theme_font_size_override("font_size", 11)
			sbtn.add_theme_color_override("font_color", Color(0.84, 0.88, 0.94))
		else:
			sbtn.text = ""
		sbtn.pressed.connect(func():
			SettingsManager.enemy_highlight_color_id = opt_id
			SettingsManager.apply_and_save()
			refresh_swatches.call()
		)
		swatch_box.add_child(sbtn)
		swatch_btns.append({"button": sbtn, "id": opt_id, "color": opt_col})

	refresh_swatches.call()
	_audio_sync_callbacks.append(refresh_swatches)


func _add_action_row(parent: VBoxContainer, title_txt: String, desc_txt: String, btn_txt: String, variant: String, on_press: Callable) -> void:
	var row := _make_table_row_panel(parent, true)
	_add_row_label_block(row, title_txt, desc_txt, GOLD_TEXT)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	var btn := Button.new()
	btn.text = btn_txt
	btn.custom_minimum_size = Vector2(236, 38)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	btn.focus_mode = Control.FOCUS_NONE
	UIStyle.style_layer_button(btn, variant, UIStyle.infer_icon_for_text(btn_txt), 14, 8)
	btn.pressed.connect(on_press)
	row.add_child(btn)


func _input(event: InputEvent) -> void:
	if not visible:
		return

	if _layout_overlay.visible:
		if event is InputEventKey:
			var kev := event as InputEventKey
			if kev.pressed and not kev.echo and kev.keycode == KEY_ESCAPE:
				_cancel_layout_editor()
				get_viewport().set_input_as_handled()
				return
		if not _dragging_key.is_empty():
			if event is InputEventMouseMotion:
				_move_handle(_dragging_key, (event as InputEventMouseMotion).position - _drag_center_offset)
			elif event is InputEventMouseButton and not (event as InputEventMouseButton).pressed:
				_dragging_key = ""
			elif event is InputEventScreenDrag:
				_move_handle(_dragging_key, (event as InputEventScreenDrag).position - _drag_center_offset)
			elif event is InputEventScreenTouch and not (event as InputEventScreenTouch).pressed:
				_dragging_key = ""
		return

	if event is InputEventKey:
		var kev := event as InputEventKey
		if kev.pressed and not kev.echo and kev.keycode == KEY_ESCAPE:
			_close_popup()
			get_viewport().set_input_as_handled()


func _build_touch_layout_overlay() -> void:
	_layout_overlay = ColorRect.new()
	_layout_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_layout_overlay.color = Color(0.03, 0.05, 0.08, 0.94)
	_layout_overlay.visible = false
	_layout_overlay.z_index = 10
	add_child(_layout_overlay)

	var top_panel := PanelContainer.new()
	top_panel.anchor_left = 0.5
	top_panel.anchor_right = 0.5
	top_panel.offset_left = -460
	top_panel.offset_right = 460
	top_panel.offset_top = 12
	top_panel.offset_bottom = 72
	top_panel.add_theme_stylebox_override("panel", UIStyle.make_panel_stylebox("topbar", 14, 8))
	_layout_overlay.add_child(top_panel)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	top_panel.add_child(top_bar)

	_layout_sel_lbl = Label.new()
	_layout_sel_lbl.text = "MOVE STICK • 100%"
	_layout_sel_lbl.add_theme_font_size_override("font_size", 14)
	_layout_sel_lbl.modulate = GOLD_TEXT
	_layout_sel_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(_layout_sel_lbl)

	var minus_btn := Button.new()
	minus_btn.text = "-"
	minus_btn.custom_minimum_size = Vector2(36, 36)
	minus_btn.focus_mode = Control.FOCUS_NONE
	_style_button(minus_btn, Color(0.14, 0.20, 0.30), Color(0.50, 0.78, 1.0), 10)
	minus_btn.pressed.connect(func():
		_set_selected_layout_scale(SettingsManager.get_touch_element_scale(_selected_layout_key) - 0.10)
	)
	top_bar.add_child(minus_btn)

	_layout_size_slider = HSlider.new()
	_layout_size_slider.min_value = 0.50
	_layout_size_slider.max_value = 2.00
	_layout_size_slider.step = 0.05
	_layout_size_slider.value = 1.0
	_layout_size_slider.custom_minimum_size = Vector2(150, 34)
	_layout_size_slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_layout_size_slider.focus_mode = Control.FOCUS_NONE
	UIStyle.style_tactical_slider(_layout_size_slider)
	_layout_size_slider.value_changed.connect(func(v: float):
		if _layout_overlay.visible:
			_set_selected_layout_scale(v)
	)
	top_bar.add_child(_layout_size_slider)

	var plus_btn := Button.new()
	plus_btn.text = "+"
	plus_btn.custom_minimum_size = Vector2(36, 36)
	plus_btn.focus_mode = Control.FOCUS_NONE
	_style_button(plus_btn, Color(0.14, 0.20, 0.30), Color(0.50, 0.78, 1.0), 10)
	plus_btn.pressed.connect(func():
		_set_selected_layout_scale(SettingsManager.get_touch_element_scale(_selected_layout_key) + 0.10)
	)
	top_bar.add_child(plus_btn)

	var back_btn := Button.new()
	back_btn.text = "BACK"
	back_btn.custom_minimum_size = Vector2(94, 40)
	back_btn.add_theme_font_size_override("font_size", 14)
	_style_button(back_btn, Color(0.14, 0.18, 0.24), Color(0.62, 0.72, 0.86), 10)
	back_btn.pressed.connect(_cancel_layout_editor)
	top_bar.add_child(back_btn)

	var reset_btn := Button.new()
	reset_btn.text = "RESET"
	reset_btn.custom_minimum_size = Vector2(96, 40)
	reset_btn.add_theme_font_size_override("font_size", 14)
	_style_button(reset_btn, Color(0.24, 0.14, 0.14), Color(0.95, 0.42, 0.35), 10)
	reset_btn.pressed.connect(func():
		SettingsManager.reset_touch_layout()
		_position_layout_handles()
		_sync_layout_resize_ui()
	)
	top_bar.add_child(reset_btn)

	var done_btn := Button.new()
	done_btn.text = "SAVE"
	done_btn.custom_minimum_size = Vector2(102, 40)
	done_btn.add_theme_font_size_override("font_size", 14)
	_style_button(done_btn, Color(0.09, 0.32, 0.16), Color(0.28, 0.92, 0.45), 10)
	done_btn.pressed.connect(func():
		_dragging_key = ""
		_layout_overlay.visible = false
	)
	top_bar.add_child(done_btn)

	var handle_specs: Array[Dictionary] = [
		{"key": "left_stick", "label": "DRAG\nMOVE STICK", "size": Vector2(188, 188), "col": Color(0.25, 0.68, 1.0)},
		{"key": "right_stick", "label": "DRAG\nAIM & FIRE", "size": Vector2(188, 188), "col": Color(1.0, 0.48, 0.22)},
		{"key": "btn_reload", "label": "RLD", "size": Vector2(70, 70), "col": Color(0.68, 0.80, 0.98)},
		{"key": "btn_switch", "label": "SWAP", "size": Vector2(70, 70), "col": Color(0.95, 0.78, 0.35)},
		{"key": "btn_bomb", "label": "BOMB", "size": Vector2(78, 78), "col": Color(1.0, 0.56, 0.16)},
		{"key": "btn_knife", "label": "KNIFE", "size": Vector2(72, 72), "col": Color(0.96, 0.36, 0.38)},
		{"key": "btn_zoom", "label": "ZOOM", "size": Vector2(76, 76), "col": Color(0.45, 0.82, 1.0)},
		{"key": "btn_pickup", "label": "PICK", "size": Vector2(78, 78), "col": Color(0.45, 1.0, 0.65)},
		{"key": "btn_interact", "label": "USE", "size": Vector2(78, 78), "col": Color(0.42, 0.85, 1.0)},
		{"key": "btn_shoe", "label": "THROW", "size": Vector2(80, 80), "col": Color(0.35, 0.95, 0.68)},
		{"key": "btn_throw_prop", "label": "PROP", "size": Vector2(88, 88), "col": Color(1.0, 0.78, 0.36)},
		{"key": "ability_0", "label": "AB1", "size": Vector2(74, 74), "col": Color(1.0, 0.84, 0.24)},
		{"key": "ability_1", "label": "AB2", "size": Vector2(74, 74), "col": Color(0.45, 0.95, 0.65)},
		{"key": "ability_2", "label": "AB3", "size": Vector2(74, 74), "col": Color(0.76, 0.50, 1.0)},
		{"key": "ability_3", "label": "ULT", "size": Vector2(74, 74), "col": Color(1.0, 0.28, 0.28)}
	]

	_drag_handles.clear()
	for spec in handle_specs:
		var key: String = str(spec["key"])
		var col: Color = spec["col"] as Color
		var sz: Vector2 = spec["size"] as Vector2
		var btn := Button.new()
		btn.text = str(spec["label"])
		btn.focus_mode = Control.FOCUS_NONE
		UIStyle.style_touch_circle_button(btn, _variant_for_color(col), int(sz.x), 13)
		btn.size = sz
		btn.pivot_offset = sz * 0.5
		btn.modulate = Color(1.0, 1.0, 1.0, 0.86)
		btn.gui_input.connect(func(ev: InputEvent):
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.button_index == MOUSE_BUTTON_LEFT:
					if mb.pressed:
						_dragging_key = key
						_selected_layout_key = key
						_sync_layout_resize_ui()
						_position_layout_handles()
						_drag_center_offset = (mb.position - btn.size * 0.5) * btn.scale
					else:
						_dragging_key = ""
			elif ev is InputEventScreenTouch:
				var st := ev as InputEventScreenTouch
				if st.pressed:
					_dragging_key = key
					_selected_layout_key = key
					_sync_layout_resize_ui()
					_position_layout_handles()
					_drag_center_offset = (st.position - btn.size * 0.5) * btn.scale
				else:
					_dragging_key = ""
		)
		_layout_overlay.add_child(btn)
		_drag_handles[key] = btn


func _set_selected_layout_scale(new_sc: float) -> void:
	var key: String = _selected_layout_key if not _selected_layout_key.is_empty() else "left_stick"
	var clamped_sc: float = clampf(new_sc, 0.50, 2.00)
	var cur_norm: Vector2 = SettingsManager.touch_layout.get(key, Vector2(0.5, 0.5))
	var cur_rot: float = SettingsManager.get_touch_element_rot(key)
	SettingsManager.set_touch_element_transform(key, cur_norm, clamped_sc, cur_rot)
	_position_layout_handles()
	_sync_layout_resize_ui()


func _sync_layout_resize_ui() -> void:
	var key: String = _selected_layout_key if not _selected_layout_key.is_empty() else "left_stick"
	var sc: float = SettingsManager.get_touch_element_scale(key)
	var nice_name: String = key.to_upper().replace("_", " ")
	if key == "left_stick":
		nice_name = "MOVE STICK"
	elif key == "right_stick":
		nice_name = "AIM STICK"
	if is_instance_valid(_layout_sel_lbl):
		_layout_sel_lbl.text = "%s • %d%%" % [nice_name, int(round(sc * 100.0))]
	if is_instance_valid(_layout_size_slider) and not is_equal_approx(_layout_size_slider.value, sc):
		_layout_size_slider.set_value_no_signal(sc)


func _open_layout_editor() -> void:
	_dragging_key = ""
	if _selected_layout_key.is_empty():
		_selected_layout_key = "left_stick"
	_layout_backup = SettingsManager.touch_layout.duplicate(true)
	_layout_overlay.visible = true
	_position_layout_handles()
	_sync_layout_resize_ui()


func _cancel_layout_editor() -> void:
	_dragging_key = ""
	SettingsManager.restore_touch_layout(_layout_backup)
	_layout_overlay.visible = false


func _clamp_handle_pos(center_px: Vector2, ctrl_size: Vector2, vp_size: Vector2) -> Vector2:
	return Vector2(
		clampf(center_px.x - ctrl_size.x * 0.5, 10.0, maxf(10.0, vp_size.x - ctrl_size.x - 10.0)),
		clampf(center_px.y - ctrl_size.y * 0.5, 10.0, maxf(10.0, vp_size.y - ctrl_size.y - 10.0))
	)


func _position_layout_handles() -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	for key in _drag_handles.keys():
		var ctrl: Control = _drag_handles[key] as Control
		if is_instance_valid(ctrl):
			var sc: float = SettingsManager.get_touch_element_scale(key)
			ctrl.pivot_offset = ctrl.size * 0.5
			ctrl.scale = Vector2(sc, sc)
			ctrl.position = _clamp_handle_pos(SettingsManager.get_touch_element_px(key, vp_size), ctrl.size, vp_size)
			ctrl.modulate = Color(1.0, 0.96, 0.55, 0.98) if key == _selected_layout_key else Color(1.0, 1.0, 1.0, 0.80)


func _move_handle(key: String, center_screen_pos: Vector2) -> void:
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var ctrl: Control = _drag_handles.get(key) as Control
	var sc: float = SettingsManager.get_touch_element_scale(key)
	var half_sz: Vector2 = (ctrl.size * 0.5 * sc) if is_instance_valid(ctrl) else Vector2(58.0, 24.0)
	var clamped_center := Vector2(
		clampf(center_screen_pos.x, half_sz.x + 10.0, maxf(half_sz.x + 10.0, vp_size.x - half_sz.x - 10.0)),
		clampf(center_screen_pos.y, half_sz.y + 10.0, maxf(half_sz.y + 10.0, vp_size.y - half_sz.y - 10.0))
	)
	var norm := Vector2(clamped_center.x / maxf(1.0, vp_size.x), clamped_center.y / maxf(1.0, vp_size.y))
	SettingsManager.set_touch_element_pos(key, norm)
	if is_instance_valid(ctrl):
		ctrl.position = _clamp_handle_pos(SettingsManager.get_touch_element_px(key, vp_size), ctrl.size, vp_size)
