extends VBoxContainer
## Interactive Asset Pivot / Origin editor for Nameless Studio.
## Lets you set per-asset origin offsets (ox, oy) saved in res://assets/data/asset_pivots.json
## so customization swaps in AvatarGarage/MainMenu/Arena place every head, hat, torso,
## legs, hand, and accessory by its configured origin instead of raw sprite center.

const SLOTS: Array[Dictionary] = [
	{"key": "skin",      "label": "Head (Skull/Face)", "tex_kind": "skin"},
	{"key": "head",      "label": "Hat / Cap (Gear)",  "tex_kind": "head"},
	{"key": "torso",     "label": "Torso",             "tex_kind": "torso"},
	{"key": "legs",      "label": "Legs",              "tex_kind": "legs"},
	{"key": "back",      "label": "Back / Wing",       "tex_kind": "accessories"},
	{"key": "hand_near", "label": "Near Hand",         "tex_kind": "hands"},
	{"key": "hand_far",  "label": "Far Hand",          "tex_kind": "hands"},
	{"key": "face_acc",  "label": "Face Accessory",    "tex_kind": "face_acc"},
]

var _pivots: Dictionary = {}
var _slot_idx: int = 1 # Default to Hat / Cap (head)
var _asset_id: int = 0
var _ref_base_id: int = 0 # -1 = match asset owner, >= 0 = fixed reference body
var _show_full_body: bool = false
var _owner_filter: int = 1 # 0 = All, 1 = Custom Characters, 2 = Agents
var _facing_right: bool = true
var _zoom_scale: float = 4.5
var _syncing: bool = false
var _dragging: bool = false
var _drag_start_mouse: Vector2 = Vector2.ZERO
var _drag_start_ox: float = 0.0
var _drag_start_oy: float = 0.0

var _slot_btns: Array[Button] = []
var _filter_btns: Array[Button] = []
var _asset_list_vb: VBoxContainer
var _asset_btns: Dictionary = {}
var _ref_opt: OptionButton
var _full_body_cb: CheckBox
var _flip_btn: Button
var _canvas: Panel
var _stage_root: Node2D
var _modular: ModularCharacter
var _overlay: Control
var _sel_lbl: Label
var _ox_spin: SpinBox
var _oy_spin: SpinBox
var _status_lbl: Label


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 0)
	_pivots = ModularCharacter.load_asset_pivots(true).duplicate(true)
	_build_ui()
	_select_slot(1)


func on_tab_shown() -> void:
	_pivots = ModularCharacter.load_asset_pivots(true).duplicate(true)
	_rebuild_asset_list()
	_sync_spins()
	_refresh_preview()


func _make_dock_style(col: Color, pad: int = 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.content_margin_left = pad
	sb.content_margin_right = pad
	sb.content_margin_top = pad
	sb.content_margin_bottom = pad
	return sb


func _make_lbl(txt: String, sz: int = 13, col: Color = Color(0.78, 0.85, 0.94)) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.modulate = col
	return l


func _add_spin_row(parent: Control, label_txt: String, min_v: float, max_v: float, step_v: float) -> SpinBox:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var lbl := Label.new()
	lbl.text = label_txt
	lbl.custom_minimum_size = Vector2(84, 0)
	lbl.add_theme_font_size_override("font_size", 13)
	row.add_child(lbl)
	var sp := SpinBox.new()
	sp.min_value = min_v
	sp.max_value = max_v
	sp.step = step_v
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	parent.add_child(row)
	return sp


func _build_ui() -> void:
	# Top toolbar
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", _make_dock_style(Color(0.10, 0.13, 0.19), 6))
	add_child(top_bar)
	var top_hb := HBoxContainer.new()
	top_hb.add_theme_constant_override("separation", 8)
	top_bar.add_child(top_hb)

	top_hb.add_child(_make_lbl("ASSET PIVOTS (Per-Asset Origin for Customization)", 13, Color(0.45, 0.92, 1.0)))

	top_hb.add_child(_make_lbl("Test On Body:", 12))
	_ref_opt = OptionButton.new()
	_ref_opt.add_item("Match Asset Owner", 0)
	for i in range(ModularCharacter.PART_OWNER_NAMES.size()):
		_ref_opt.add_item("%d: %s" % [i, ModularCharacter.PART_OWNER_NAMES[i]], i + 1)
	_ref_opt.select(1) # Contra default
	_ref_opt.item_selected.connect(func(idx: int):
		_ref_base_id = idx - 1
		_refresh_preview()
	)
	top_hb.add_child(_ref_opt)

	_full_body_cb = CheckBox.new()
	_full_body_cb.text = "Show Full Body"
	_full_body_cb.button_pressed = false
	_full_body_cb.toggled.connect(func(on: bool):
		_show_full_body = on
		_refresh_preview()
	)
	top_hb.add_child(_full_body_cb)

	_flip_btn = Button.new()
	_flip_btn.text = "Facing: RIGHT"
	_flip_btn.pressed.connect(func():
		_facing_right = not _facing_right
		_flip_btn.text = "Facing: RIGHT" if _facing_right else "Facing: LEFT"
		_refresh_preview()
	)
	top_hb.add_child(_flip_btn)

	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hb.add_child(sp)

	var save_btn := Button.new()
	save_btn.text = "SAVE ASSET PIVOTS"
	save_btn.custom_minimum_size = Vector2(150, 30)
	save_btn.modulate = Color(0.45, 1.0, 0.65)
	save_btn.pressed.connect(_save_pivots)
	top_hb.add_child(save_btn)

	# 3-Column body
	var split := HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 0)
	add_child(split)

	# Left Dock: Slots + Asset list
	var left_dock := PanelContainer.new()
	left_dock.custom_minimum_size = Vector2(270, 0)
	left_dock.add_theme_stylebox_override("panel", _make_dock_style(Color(0.11, 0.14, 0.20), 8))
	split.add_child(left_dock)

	var left_vb := VBoxContainer.new()
	left_vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vb.add_theme_constant_override("separation", 6)
	left_dock.add_child(left_vb)

	left_vb.add_child(_make_lbl("1. Asset Slot", 13, Color(1.0, 0.86, 0.42)))
	var slot_grid := GridContainer.new()
	slot_grid.columns = 2
	slot_grid.add_theme_constant_override("h_separation", 4)
	slot_grid.add_theme_constant_override("v_separation", 4)
	left_vb.add_child(slot_grid)

	for i in range(SLOTS.size()):
		var btn := Button.new()
		btn.text = str(SLOTS[i]["label"])
		btn.toggle_mode = true
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 28)
		btn.add_theme_font_size_override("font_size", 11)
		var si := i
		btn.pressed.connect(func(): _select_slot(si))
		slot_grid.add_child(btn)
		_slot_btns.append(btn)

	left_vb.add_child(_make_lbl("2. Filter", 12, Color(1.0, 0.86, 0.42)))
	var filt_hb := HBoxContainer.new()
	filt_hb.add_theme_constant_override("separation", 4)
	left_vb.add_child(filt_hb)
	for fi in range(3):
		var fb := Button.new()
		fb.text = ["All", "Characters", "Agents"][fi]
		fb.toggle_mode = true
		fb.button_pressed = (fi == _owner_filter)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.custom_minimum_size = Vector2(0, 26)
		fb.add_theme_font_size_override("font_size", 11)
		var f_idx := fi
		fb.pressed.connect(func():
			_owner_filter = f_idx
			for j in range(_filter_btns.size()):
				_filter_btns[j].set_pressed_no_signal(j == _owner_filter)
			_rebuild_asset_list()
			if _asset_btns.size() > 0 and not _asset_btns.has(_asset_id):
				_select_asset(int(_asset_btns.keys()[0]))
		)
		filt_hb.add_child(fb)
		_filter_btns.append(fb)

	left_vb.add_child(_make_lbl("3. Select Asset (* = has custom pivot)", 12, Color(1.0, 0.86, 0.42)))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_vb.add_child(scroll)

	_asset_list_vb = VBoxContainer.new()
	_asset_list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_asset_list_vb.add_theme_constant_override("separation", 3)
	scroll.add_child(_asset_list_vb)

	# Center Canvas
	_canvas = Panel.new()
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.clip_contents = true
	_canvas.add_theme_stylebox_override("panel", _make_dock_style(Color(0.07, 0.09, 0.13), 0))
	split.add_child(_canvas)

	_stage_root = Node2D.new()
	_canvas.add_child(_stage_root)

	_modular = ModularCharacter.new()
	_stage_root.add_child(_modular)

	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_overlay.draw.connect(_on_overlay_draw)
	_overlay.gui_input.connect(_on_overlay_input)
	_canvas.add_child(_overlay)
	_canvas.resized.connect(_center_stage)
	call_deferred("_center_stage")

	# Right Dock: Pivot Inspector
	var right_dock := PanelContainer.new()
	right_dock.custom_minimum_size = Vector2(240, 0)
	right_dock.add_theme_stylebox_override("panel", _make_dock_style(Color(0.11, 0.14, 0.20), 10))
	split.add_child(right_dock)

	var right_vb := VBoxContainer.new()
	right_vb.add_theme_constant_override("separation", 8)
	right_dock.add_child(right_vb)

	right_vb.add_child(_make_lbl("Asset Pivot / Origin", 14, Color(0.45, 0.92, 1.0)))
	_sel_lbl = _make_lbl("No asset selected", 12, Color(0.95, 0.96, 1.0))
	_sel_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	right_vb.add_child(_sel_lbl)

	_ox_spin = _add_spin_row(right_vb, "Origin X:", -80.0, 80.0, 0.5)
	_oy_spin = _add_spin_row(right_vb, "Origin Y:", -80.0, 80.0, 0.5)
	_ox_spin.value_changed.connect(func(_v: float): _on_spin_changed())
	_oy_spin.value_changed.connect(func(_v: float): _on_spin_changed())

	var reset_btn := Button.new()
	reset_btn.text = "Reset Pivot (0, 0)"
	reset_btn.pressed.connect(func():
		_set_current_pivot(0.0, 0.0)
		_sync_spins()
		_refresh_preview()
	)
	right_vb.add_child(reset_btn)

	var copy_all_btn := Button.new()
	copy_all_btn.text = "Apply Pivot to All in Slot"
	copy_all_btn.tooltip_text = "Copy the current (Origin X, Origin Y) to every asset in this slot"
	copy_all_btn.pressed.connect(_copy_pivot_to_slot)
	right_vb.add_child(copy_all_btn)

	var zoom_lbl := _make_lbl("Zoom:", 12)
	right_vb.add_child(zoom_lbl)
	var zoom_sl := HSlider.new()
	zoom_sl.min_value = 2.5
	zoom_sl.max_value = 7.5
	zoom_sl.step = 0.25
	zoom_sl.value = _zoom_scale
	zoom_sl.value_changed.connect(func(v: float):
		_zoom_scale = v
		_center_stage()
	)
	right_vb.add_child(zoom_sl)

	var sp2 := Control.new()
	sp2.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vb.add_child(sp2)

	var hint := _make_lbl("Controls:\n• Left-Drag in center: Move asset origin\n• Changes apply in AvatarGarage, MainMenu & Gameplay when saved", 11, Color(0.72, 0.78, 0.86))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD
	right_vb.add_child(hint)

	_status_lbl = _make_lbl("Ready.", 12, Color(0.55, 0.95, 0.72))
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	right_vb.add_child(_status_lbl)


func _center_stage() -> void:
	if _stage_root == null or _canvas == null:
		return
	_stage_root.position = _canvas.size * 0.5
	_stage_root.scale = Vector2(_zoom_scale, _zoom_scale)
	if is_instance_valid(_overlay):
		_overlay.queue_redraw()


func _current_slot_dict() -> Dictionary:
	return SLOTS[clampi(_slot_idx, 0, SLOTS.size() - 1)]


func _current_key() -> String:
	return "%s_%d" % [str(_current_slot_dict()["key"]), _asset_id]


func _select_slot(idx: int) -> void:
	_slot_idx = clampi(idx, 0, SLOTS.size() - 1)
	for i in range(_slot_btns.size()):
		_slot_btns[i].set_pressed_no_signal(i == _slot_idx)
	_rebuild_asset_list()
	if _asset_btns.size() > 0:
		var first_id: int = int(_asset_btns.keys()[0])
		_select_asset(first_id)


func _asset_exists(tex_kind: String, id: int) -> bool:
	var path: String = ModularCharacter.get_face_acc_texture_path(id) if tex_kind == "face_acc" else ModularCharacter.get_part_texture_path(tex_kind, id)
	return ResourceLoader.exists(path)


func _is_custom_character_part_id(id: int) -> bool:
	for dm in ProfileManager.CUSTOM_DUMMIES:
		if int(dm.get("part_id", -1)) == id:
			return true
	return false


func _asset_label(tex_kind: String, id: int) -> String:
	if tex_kind == "face_acc":
		return "%d: %s" % [id, ModularCharacter.FACE_ACC_FILES[id]]
	if tex_kind == "head" and id >= ModularCharacter.SHOP_HAIR_ID_BASE:
		var hi: int = id - ModularCharacter.SHOP_HAIR_ID_BASE
		return "Hair %d: %s" % [hi, ProfileManager.SHOP_HAIR_NAMES[hi] if hi < ProfileManager.SHOP_HAIR_NAMES.size() else "Hair"]
	if tex_kind == "head" and id >= ModularCharacter.SHOP_HAT_ID_BASE:
		var ti: int = id - ModularCharacter.SHOP_HAT_ID_BASE
		return "Hat %d: %s" % [ti, ProfileManager.SHOP_HAT_NAMES[ti] if ti < ProfileManager.SHOP_HAT_NAMES.size() else "Hat"]
	var owner: String = ModularCharacter.get_part_owner_name(id)
	for dm in ProfileManager.CUSTOM_DUMMIES:
		if int(dm.get("part_id", -1)) == id:
			return "%s (%s)" % [str(dm.get("name", owner)), owner]
	for arch in ProfileManager.ARCHETYPES:
		if int(arch.get("part_id", -1)) == id:
			return "%s (%s)" % [str(arch.get("callsign", owner)), owner]
	return "%d: %s" % [id, owner]


func _rebuild_asset_list() -> void:
	for ch in _asset_list_vb.get_children():
		ch.queue_free()
	_asset_btns.clear()
	var sdict := _current_slot_dict()
	var slot_key: String = str(sdict["key"])
	var tex_kind: String = str(sdict["tex_kind"])
	var id_pool: Array[int] = []
	var max_n: int = ModularCharacter.FACE_ACC_FILES.size() if tex_kind == "face_acc" else ModularCharacter.PART_OWNER_NAMES.size()
	for base_id in range(max_n):
		id_pool.append(base_id)
	if tex_kind == "head":
		for i in range(ModularCharacter.SHOP_HAT_COUNT):
			id_pool.append(ModularCharacter.SHOP_HAT_ID_BASE + i)
		for i in range(ModularCharacter.SHOP_HAIR_COUNT):
			id_pool.append(ModularCharacter.SHOP_HAIR_ID_BASE + i)
	for id in id_pool:
		if not _asset_exists(tex_kind, id):
			continue
		if tex_kind != "face_acc" and _owner_filter != 0:
			var is_char := _is_custom_character_part_id(id) or (id >= ModularCharacter.SHOP_HAT_ID_BASE)
			if _owner_filter == 1 and not is_char:
				continue
			if _owner_filter == 2 and is_char:
				continue
		var k := "%s_%d" % [slot_key, id]
		var has_custom := _pivots.has(k)
		var btn := Button.new()
		btn.text = ("* " if has_custom else "") + _asset_label(tex_kind, id)
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.toggle_mode = true
		btn.button_pressed = (id == _asset_id)
		btn.custom_minimum_size = Vector2(0, 26)
		btn.add_theme_font_size_override("font_size", 12)
		if has_custom:
			btn.modulate = Color(0.55, 0.96, 1.0)
		var aid := id
		btn.pressed.connect(func(): _select_asset(aid))
		_asset_list_vb.add_child(btn)
		_asset_btns[id] = btn


func _select_asset(id: int) -> void:
	_asset_id = id
	for k in _asset_btns.keys():
		(_asset_btns[k] as Button).set_pressed_no_signal(int(k) == id)
	_sync_spins()
	_refresh_preview()


func _get_current_pivot() -> Vector2:
	var k := _current_key()
	if _pivots.has(k) and _pivots[k] is Dictionary:
		var d: Dictionary = _pivots[k] as Dictionary
		return Vector2(float(d.get("ox", 0.0)), float(d.get("oy", 0.0)))
	return Vector2.ZERO


func _set_current_pivot(ox: float, oy: float) -> void:
	var k := _current_key()
	var sx := snappedf(ox, 0.5)
	var sy := snappedf(oy, 0.5)
	if absf(sx) < 0.01 and absf(sy) < 0.01:
		_pivots.erase(k)
	else:
		_pivots[k] = {"ox": sx, "oy": sy}
	# Push live to ModularCharacter static cache for instant preview
	ModularCharacter._asset_pivots = _pivots.duplicate(true)
	ModularCharacter._asset_pivots_loaded = true
	if _asset_btns.has(_asset_id):
		var btn: Button = _asset_btns[_asset_id] as Button
		var has_custom := _pivots.has(k)
		btn.text = ("* " if has_custom else "") + _asset_label(str(_current_slot_dict()["tex_kind"]), _asset_id)
		btn.modulate = Color(0.55, 0.96, 1.0) if has_custom else Color.WHITE
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "%s -> (%.1f, %.1f) — click Save" % [k, sx, sy]
		_status_lbl.modulate = Color(0.45, 0.92, 1.0)


func _copy_pivot_to_slot() -> void:
	var p := _get_current_pivot()
	var sdict := _current_slot_dict()
	var slot_key: String = str(sdict["key"])
	var tex_kind: String = str(sdict["tex_kind"])
	var count := 0
	for id in _asset_btns.keys():
		var k := "%s_%d" % [slot_key, int(id)]
		if absf(p.x) < 0.01 and absf(p.y) < 0.01:
			_pivots.erase(k)
		else:
			_pivots[k] = {"ox": p.x, "oy": p.y}
		count += 1
	ModularCharacter._asset_pivots = _pivots.duplicate(true)
	ModularCharacter._asset_pivots_loaded = true
	_rebuild_asset_list()
	_refresh_preview()
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "Copied (%.1f, %.1f) to %d %s assets." % [p.x, p.y, count, tex_kind]
		_status_lbl.modulate = Color(1.0, 0.85, 0.35)


func _sync_spins() -> void:
	_syncing = true
	var p := _get_current_pivot()
	if is_instance_valid(_ox_spin):
		_ox_spin.value = p.x
	if is_instance_valid(_oy_spin):
		_oy_spin.value = p.y
	if is_instance_valid(_sel_lbl):
		var sdict := _current_slot_dict()
		_sel_lbl.text = "%s\n%s" % [str(sdict["label"]), _asset_label(str(sdict["tex_kind"]), _asset_id)]
	_syncing = false


func _on_spin_changed() -> void:
	if _syncing:
		return
	_set_current_pivot(_ox_spin.value, _oy_spin.value)
	_refresh_preview()


func _refresh_preview() -> void:
	if _modular == null:
		return
	var sdict := _current_slot_dict()
	var slot_key: String = str(sdict["key"])
	var base_id: int = _asset_id if _ref_base_id < 0 else _ref_base_id
	var cfg := {
		"archetype_id": 0,
		"skin_id": base_id,
		"head_id": base_id,
		"torso_id": base_id,
		"legs_id": base_id,
		"accessories_id": -1,
		"hands_id": base_id,
		"face_acc_id": -1,
		"shirt_color": Color.WHITE,
		"pants_color": Color.WHITE,
		"skin_color": Color.WHITE,
		"helmet_color": Color.WHITE,
		"gear_color": Color.WHITE,
	}
	match slot_key:
		"skin": cfg["skin_id"] = _asset_id
		"head": cfg["head_id"] = _asset_id
		"torso": cfg["torso_id"] = _asset_id
		"legs": cfg["legs_id"] = _asset_id
		"back": cfg["accessories_id"] = _asset_id
		"hand_near", "hand_far": cfg["hands_id"] = _asset_id
		"face_acc": cfg["face_acc_id"] = _asset_id

	_modular.apply_loadout(cfg)
	_modular.set_sync_frame(0, not _facing_right)
	_modular.apply_weapon_arm_pose("none", 0.0 if _facing_right else PI, _facing_right, 0.0, -1.0)

	if not _show_full_body:
		for n in [_modular._anim_head, _modular._sprite_gear, _modular._anim_torso, _modular._anim_legs, _modular._sprite_back, _modular._sprite_hands, _modular._sprite_hand_far, _modular._sprite_face_acc]:
			if n != null:
				n.visible = false
		var target_nd: Node2D = null
		match slot_key:
			"skin": target_nd = _modular._anim_head
			"head": target_nd = _modular._sprite_gear
			"torso": target_nd = _modular._anim_torso
			"legs": target_nd = _modular._anim_legs
			"back": target_nd = _modular._sprite_back
			"hand_near": target_nd = _modular._sprite_hands
			"hand_far": target_nd = _modular._sprite_hand_far
			"face_acc": target_nd = _modular._sprite_face_acc
		if target_nd != null:
			target_nd.visible = true

	if is_instance_valid(_overlay):
		_overlay.queue_redraw()


func _on_overlay_draw() -> void:
	var c := _stage_root.position if _stage_root != null else (_canvas.size * 0.5)
	_overlay.draw_line(Vector2(c.x, 0), Vector2(c.x, _overlay.size.y), Color(1.0, 0.85, 0.25, 0.16), 1.0)
	_overlay.draw_line(Vector2(0, c.y), Vector2(_overlay.size.x, c.y), Color(1.0, 0.85, 0.25, 0.16), 1.0)
	var ground_y := c.y + 48.0 * _zoom_scale
	_overlay.draw_line(Vector2(c.x - 160.0, ground_y), Vector2(c.x + 160.0, ground_y), Color(0.45, 0.95, 0.55, 0.45), 1.5)
	var orig_col := Color(1.0, 0.82, 0.22, 0.92)
	_overlay.draw_line(Vector2(c.x - 12.0, c.y), Vector2(c.x + 12.0, c.y), orig_col, 2.0)
	_overlay.draw_line(Vector2(c.x, c.y - 12.0), Vector2(c.x, c.y + 12.0), orig_col, 2.0)

	# Draw cyan pivot indicator at the active slot node's position
	var slot_key := str(_current_slot_dict()["key"])
	var nd: Node2D = null
	match slot_key:
		"skin": nd = _modular._anim_head
		"head": nd = _modular._sprite_gear
		"torso": nd = _modular._anim_torso
		"legs": nd = _modular._anim_legs
		"back": nd = _modular._sprite_back
		"hand_near": nd = _modular._sprite_hands
		"hand_far": nd = _modular._sprite_hand_far
		"face_acc": nd = _modular._sprite_face_acc
	if nd != null:
		var piv_p := c + nd.position * _zoom_scale
		var p_col := Color(0.25, 0.95, 1.0, 0.95)
		_overlay.draw_arc(piv_p, 10.0, 0.0, TAU, 24, p_col, 2.0, true)
		_overlay.draw_line(piv_p + Vector2(-14, 0), piv_p + Vector2(14, 0), p_col, 1.5)
		_overlay.draw_line(piv_p + Vector2(0, -14), piv_p + Vector2(0, 14), p_col, 1.5)


func _on_overlay_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_dragging = true
				_drag_start_mouse = mb.position
				var p := _get_current_pivot()
				_drag_start_ox = p.x
				_drag_start_oy = p.y
			else:
				_dragging = false
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom_scale = clampf(_zoom_scale + 0.35, 2.5, 7.5)
			_center_stage()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_scale = clampf(_zoom_scale - 0.35, 2.5, 7.5)
			_center_stage()
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		var dir := 1.0 if _facing_right else -1.0
		var dpx := (mm.position - _drag_start_mouse) / _zoom_scale
		_set_current_pivot(_drag_start_ox + dpx.x * dir, _drag_start_oy + dpx.y)
		_sync_spins()
		_refresh_preview()


func _save_pivots() -> void:
	var json_str := JSON.stringify(_pivots, "  ")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/data"))
	var ok_res := false
	var f_res := FileAccess.open("res://assets/data/asset_pivots.json", FileAccess.WRITE)
	if f_res != null:
		f_res.store_string(json_str)
		f_res.close()
		ok_res = true
	var f_usr := FileAccess.open("user://asset_pivots.json", FileAccess.WRITE)
	if f_usr != null:
		f_usr.store_string(json_str)
		f_usr.close()
	ModularCharacter.load_asset_pivots(true)
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "Saved %d asset pivots!" % _pivots.size() if ok_res else "Saved to user:// (res:// write failed)"
		_status_lbl.modulate = Color(0.45, 1.0, 0.65)
