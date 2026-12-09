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
	{"key": "face_acc",  "label": "Glasses",           "tex_kind": "face_acc", "subkind": "glasses"},
	{"key": "face_acc",  "label": "Beard / Mask",      "tex_kind": "face_acc", "subkind": "beard"},
]

var _pivots: Dictionary = {}
var _slot_idx: int = 1 # Default to Hat / Cap (head)
var _asset_id: int = 0
var _ref_base_id: int = 3 # Default to Custom Character Cole (commando)
var _show_full_body: bool = false
var _show_ref_face: bool = true
var _show_contra_ref: bool = false
var _ghost_ref_id: int = 0 # Default to Contra (part_id 0)
var _undo_stack: Array[Dictionary] = []
var _preview_loadout: Dictionary = {
	"skin_id": 3,
	"head_id": 3,
	"torso_id": 3,
	"legs_id": 3,
	"accessories_id": -1,
	"hands_id": 3,
	"face_acc_id": -1,
	"mask_id": -1,
}
var _owner_filter: int = 1 # 0 = All, 1 = Custom Characters, 2 = Agents
var _facing_right: bool = true
var _zoom_scale: float = 4.5
var _syncing: bool = false
var _dragging: bool = false
var _drag_rotating: bool = false
var _drag_start_mouse: Vector2 = Vector2.ZERO
var _drag_start_ox: float = 0.0
var _drag_start_oy: float = 0.0
var _drag_start_rot: float = 0.0

var _slot_btns: Array[Button] = []
var _filter_btns: Array[Button] = []
var _asset_grid: GridContainer
var _asset_scroll: ScrollContainer
var _asset_btns: Dictionary = {}
var _asset_order: Array[int] = []
var _icon_cache: Dictionary = {}
var _used_center_cache: Dictionary = {}
var _hovered_slot_idx: int = -1
var _ref_opt: OptionButton
var _ref_face_cb: CheckBox
var _full_body_cb: CheckBox
var _contra_ref_cb: CheckBox
var _ghost_ref_opt: OptionButton
var _undo_btn: Button
var _flip_btn: Button
var _canvas: Panel
var _stage_root: Node2D
var _contra_rig: ModularCharacter
var _ref_face_sprite: Sprite2D
var _modular: ModularCharacter
var _overlay: Control
var _sel_lbl: Label
var _per_head_chk: CheckBox
var _ox_spin: SpinBox
var _oy_spin: SpinBox
var _scale_spin: SpinBox
var _rot_spin: SpinBox
var _z_spin: SpinBox
var _flip_h_chk: CheckBox
var _flip_v_chk: CheckBox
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
	UIStyle.attach_unity_drag_scrub(lbl, sp)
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

	top_hb.add_child(_make_lbl("Ref Character:", 12))
	_ref_opt = OptionButton.new()
	var def_sel_idx := 0
	var seen_ref_pids: Dictionary = {}
	for dm_i in range(ProfileManager.CUSTOM_DUMMIES.size()):
		var dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[dm_i]
		var pid: int = int(dm.get("part_id", 3))
		seen_ref_pids[pid] = true
		_ref_opt.add_item("%s (%s)" % [str(dm.get("name", "Char")), ModularCharacter.get_part_owner_name(pid)], pid)
		if pid == _ref_base_id:
			def_sel_idx = _ref_opt.item_count - 1
	for arch in ProfileManager.ARCHETYPES:
		var apid: int = int(arch.get("part_id", 0))
		if seen_ref_pids.has(apid):
			continue
		seen_ref_pids[apid] = true
		_ref_opt.add_item("%s (Agent)" % str(arch.get("callsign", "Agent")), apid)
		if apid == _ref_base_id:
			def_sel_idx = _ref_opt.item_count - 1
	_ref_opt.select(def_sel_idx)
	_ref_opt.item_selected.connect(func(idx: int):
		_ref_base_id = _ref_opt.get_item_id(idx)
		if is_instance_valid(_per_head_chk):
			_per_head_chk.set_pressed_no_signal(_can_per_head_override() and _pivots.has(_per_head_key()))
		_sync_spins()
		_refresh_preview()
	)
	top_hb.add_child(_ref_opt)

	_ref_face_cb = CheckBox.new()
	_ref_face_cb.text = "Show Ref Face"
	_ref_face_cb.button_pressed = true
	_ref_face_cb.toggled.connect(func(on: bool):
		_show_ref_face = on
		_refresh_preview()
	)
	top_hb.add_child(_ref_face_cb)

	_full_body_cb = CheckBox.new()
	_full_body_cb.text = "Show Full Body"
	_full_body_cb.button_pressed = false
	_full_body_cb.toggled.connect(func(on: bool):
		_show_full_body = on
		_refresh_preview()
	)
	top_hb.add_child(_full_body_cb)

	_contra_ref_cb = CheckBox.new()
	_contra_ref_cb.text = "Ghost Ref:"
	_contra_ref_cb.tooltip_text = "Show semi-transparent standing reference character for size & origin comparison"
	_contra_ref_cb.button_pressed = false
	_contra_ref_cb.toggled.connect(func(on: bool):
		_show_contra_ref = on
		_refresh_preview()
	)
	top_hb.add_child(_contra_ref_cb)

	_ghost_ref_opt = OptionButton.new()
	for arch in ProfileManager.ARCHETYPES:
		var apid: int = int(arch.get("part_id", 0))
		_ghost_ref_opt.add_item("%s (Agent)" % str(arch.get("callsign", "Agent")), apid)
	for dm in ProfileManager.CUSTOM_DUMMIES:
		var dpid: int = int(dm.get("part_id", 3))
		_ghost_ref_opt.add_item("%s (Char)" % str(dm.get("name", "Char")), dpid)
	_ghost_ref_opt.select(0)
	_ghost_ref_opt.item_selected.connect(func(idx: int):
		_ghost_ref_id = _ghost_ref_opt.get_item_id(idx)
		_refresh_preview()
	)
	top_hb.add_child(_ghost_ref_opt)

	_undo_btn = Button.new()
	_undo_btn.text = "Undo (Ctrl+Z)"
	_undo_btn.disabled = true
	_undo_btn.pressed.connect(_undo_pivot)
	top_hb.add_child(_undo_btn)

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
	left_dock.custom_minimum_size = Vector2(304, 0)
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
	_asset_scroll = scroll

	_asset_grid = GridContainer.new()
	_asset_grid.columns = 3
	_asset_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_asset_grid.add_theme_constant_override("h_separation", 6)
	_asset_grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(_asset_grid)

	# Center Canvas
	_canvas = Panel.new()
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.clip_contents = true
	_canvas.add_theme_stylebox_override("panel", _make_dock_style(Color(0.07, 0.09, 0.13), 0))
	split.add_child(_canvas)

	_stage_root = Node2D.new()
	_stage_root.z_index = 10
	_canvas.add_child(_stage_root)

	_contra_rig = ModularCharacter.new()
	_contra_rig.z_index = -3
	_contra_rig.modulate = Color(0.65, 0.92, 1.0, 0.38)
	_contra_rig.visible = false
	_stage_root.add_child(_contra_rig)

	_ref_face_sprite = Sprite2D.new()
	_ref_face_sprite.centered = true
	_ref_face_sprite.z_index = -5
	_ref_face_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_stage_root.add_child(_ref_face_sprite)

	_modular = ModularCharacter.new()
	_stage_root.add_child(_modular)

	_overlay = Control.new()
	_overlay.z_index = 20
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

	_per_head_chk = CheckBox.new()
	_per_head_chk.text = "Separate for this Head"
	_per_head_chk.tooltip_text = "When checked, Origin/Scale/Rot/Z only affect this asset when worn on the selected Ref Head"
	_per_head_chk.add_theme_font_size_override("font_size", 12)
	_per_head_chk.toggled.connect(_on_per_head_toggled)
	right_vb.add_child(_per_head_chk)

	_ox_spin = _add_spin_row(right_vb, "Origin X:", -256.0, 256.0, 0.5)
	_oy_spin = _add_spin_row(right_vb, "Origin Y:", -256.0, 256.0, 0.5)
	_scale_spin = _add_spin_row(right_vb, "Size Scale:", 0.10, 3.00, 0.02)
	_scale_spin.value = 1.0
	_rot_spin = _add_spin_row(right_vb, "Rot (deg):", -180.0, 180.0, 1.0)
	_z_spin = _add_spin_row(right_vb, "Z vs Head:", -5.0, 5.0, 1.0)
	_ox_spin.value_changed.connect(func(_v: float): _on_spin_changed())
	_oy_spin.value_changed.connect(func(_v: float): _on_spin_changed())
	_scale_spin.value_changed.connect(func(_v: float): _on_spin_changed())
	_rot_spin.value_changed.connect(func(_v: float): _on_spin_changed())
	_z_spin.value_changed.connect(func(_v: float): _on_spin_changed())

	var z_row := HBoxContainer.new()
	z_row.add_theme_constant_override("separation", 4)
	right_vb.add_child(z_row)
	var z_front_btn := Button.new()
	z_front_btn.text = "Front of Head"
	z_front_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	z_front_btn.add_theme_font_size_override("font_size", 11)
	z_front_btn.pressed.connect(func(): _z_spin.value = 1.0)
	z_row.add_child(z_front_btn)
	var z_back_btn := Button.new()
	z_back_btn.text = "Behind Head"
	z_back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	z_back_btn.add_theme_font_size_override("font_size", 11)
	z_back_btn.pressed.connect(func(): _z_spin.value = -1.0)
	z_row.add_child(z_back_btn)

	var flip_row := HBoxContainer.new()
	flip_row.add_theme_constant_override("separation", 8)
	right_vb.add_child(flip_row)
	_flip_h_chk = CheckBox.new()
	_flip_h_chk.text = "Flip H"
	_flip_h_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_flip_h_chk.add_theme_font_size_override("font_size", 12)
	_flip_h_chk.toggled.connect(func(_on: bool): _on_spin_changed())
	flip_row.add_child(_flip_h_chk)
	_flip_v_chk = CheckBox.new()
	_flip_v_chk.text = "Flip V"
	_flip_v_chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_flip_v_chk.add_theme_font_size_override("font_size", 12)
	_flip_v_chk.toggled.connect(func(_on: bool): _on_spin_changed())
	flip_row.add_child(_flip_v_chk)

	var reset_btn := Button.new()
	reset_btn.text = "Reset Pivot, Size & Rot"
	reset_btn.pressed.connect(func():
		_push_undo()
		_set_current_pivot(0.0, 0.0, 1.0, 0.0, 0, 0, 0)
		_sync_spins()
		_refresh_preview()
	)
	right_vb.add_child(reset_btn)

	var copy_all_btn := Button.new()
	copy_all_btn.text = "Apply on All..."
	copy_all_btn.tooltip_text = "Apply the current Origin, Scale, Rot & Z to all matching assets in this category (asks confirmation)"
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


func _default_key() -> String:
	return "%s_%d" % [str(_current_slot_dict()["key"]), _asset_id]


func _per_head_parent_id() -> int:
	var sk := str(_current_slot_dict()["key"])
	if sk in ["head", "face_acc"]:
		return int(_preview_loadout.get("skin_id", _ref_base_id))
	if sk in ["skin", "legs", "hand_near", "hand_far"]:
		return int(_preview_loadout.get("torso_id", _ref_base_id))
	return _ref_base_id


func _per_head_key() -> String:
	return "%s_%d@%d" % [str(_current_slot_dict()["key"]), _asset_id, _per_head_parent_id()]


func _can_per_head_override() -> bool:
	var sk := str(_current_slot_dict()["key"])
	return (sk in ["head", "face_acc", "skin", "legs", "hand_near", "hand_far"]) and _per_head_parent_id() >= 0


func _is_per_head_active() -> bool:
	return _can_per_head_override() and is_instance_valid(_per_head_chk) and _per_head_chk.button_pressed


func _current_key() -> String:
	if _is_per_head_active():
		return _per_head_key()
	return _default_key()


func _push_undo() -> void:
	_undo_stack.append(_pivots.duplicate(true))
	if _undo_stack.size() > 60:
		_undo_stack.pop_front()
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = false


func _undo_pivot() -> void:
	if _undo_stack.is_empty():
		return
	_pivots = (_undo_stack.pop_back() as Dictionary).duplicate(true)
	ModularCharacter._asset_pivots = _pivots.duplicate(true)
	ModularCharacter._asset_pivots_loaded = true
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = _undo_stack.is_empty()
	_rebuild_asset_list()
	_sync_spins()
	_refresh_preview()
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "Undid last change (%d steps left)." % _undo_stack.size()
		_status_lbl.modulate = Color(1.0, 0.85, 0.35)


func _on_per_head_toggled(on: bool) -> void:
	if _syncing or not _can_per_head_override():
		return
	_push_undo()
	var phk := _per_head_key()
	if on:
		if not _pivots.has(phk):
			var dk := _default_key()
			if _pivots.has(dk) and _pivots[dk] is Dictionary:
				_pivots[phk] = (_pivots[dk] as Dictionary).duplicate(true)
			else:
				_pivots[phk] = {"ox": 0.0, "oy": 0.0}
	else:
		_pivots.erase(phk)
	ModularCharacter._asset_pivots = _pivots.duplicate(true)
	ModularCharacter._asset_pivots_loaded = true
	_sync_spins()
	_refresh_preview()


func _get_preview_slot_id(s_idx: int) -> int:
	var sd := SLOTS[clampi(s_idx, 0, SLOTS.size() - 1)]
	var sk := str(sd["key"])
	match sk:
		"skin": return int(_preview_loadout.get("skin_id", -1))
		"head": return int(_preview_loadout.get("head_id", -1))
		"torso": return int(_preview_loadout.get("torso_id", -1))
		"legs": return int(_preview_loadout.get("legs_id", -1))
		"back": return int(_preview_loadout.get("accessories_id", -1))
		"hand_near", "hand_far": return int(_preview_loadout.get("hands_id", -1))
		"face_acc":
			if str(sd.get("subkind", "")) == "beard":
				return int(_preview_loadout.get("mask_id", -1))
			return int(_preview_loadout.get("face_acc_id", -1))
	return -1


func _set_preview_slot_id(s_idx: int, id: int) -> void:
	var sd := SLOTS[clampi(s_idx, 0, SLOTS.size() - 1)]
	var sk := str(sd["key"])
	match sk:
		"skin": _preview_loadout["skin_id"] = id
		"head": _preview_loadout["head_id"] = id
		"torso": _preview_loadout["torso_id"] = id
		"legs": _preview_loadout["legs_id"] = id
		"back": _preview_loadout["accessories_id"] = id
		"hand_near", "hand_far": _preview_loadout["hands_id"] = id
		"face_acc":
			if ModularCharacter.is_valid_mask_id(id) or str(sd.get("subkind", "")) == "beard":
				_preview_loadout["mask_id"] = id
			else:
				_preview_loadout["face_acc_id"] = id


func _select_slot(idx: int) -> void:
	_slot_idx = clampi(idx, 0, SLOTS.size() - 1)
	for i in range(_slot_btns.size()):
		_slot_btns[i].set_pressed_no_signal(i == _slot_idx)
	_rebuild_asset_list()
	var eq_id := _get_preview_slot_id(_slot_idx)
	if eq_id >= 0 and _asset_btns.has(eq_id):
		_asset_id = eq_id
		for k in _asset_btns.keys():
			(_asset_btns[k] as Button).set_pressed_no_signal(int(k) == _asset_id)
	else:
		for k in _asset_btns.keys():
			(_asset_btns[k] as Button).set_pressed_no_signal(false)
	_sync_spins()
	_refresh_preview()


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
		if id >= ModularCharacter.SHOP_BEARD_ID_BASE:
			var bi: int = id - ModularCharacter.SHOP_BEARD_ID_BASE
			return "Beard %d: %s" % [bi, ProfileManager.SHOP_BEARD_NAMES[bi] if bi < ProfileManager.SHOP_BEARD_NAMES.size() else "Beard"]
		if id >= ModularCharacter.SHOP_GLASSES_ID_BASE:
			var gi: int = id - ModularCharacter.SHOP_GLASSES_ID_BASE
			return "Glasses %d: %s" % [gi, ProfileManager.SHOP_GLASSES_NAMES[gi] if gi < ProfileManager.SHOP_GLASSES_NAMES.size() else "Glasses"]
		if id >= 0 and id < ModularCharacter.FACE_ACC_FILES.size():
			return "%d: %s" % [id, ModularCharacter.FACE_ACC_FILES[id]]
		return "Face Acc %d" % id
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


func _get_asset_icon(tex_kind: String, slot_key: String, id: int) -> Texture2D:
	var ck := "%s_%s_%d" % [slot_key, tex_kind, id]
	if _icon_cache.has(ck):
		return _icon_cache[ck] as Texture2D
	var path: String = ModularCharacter.get_face_acc_texture_path(id) if tex_kind == "face_acc" else ModularCharacter.get_part_texture_path(tex_kind, id)
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return tex
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var fw: int = img.get_width() / ModularCharacter.SHEET_FRAMES if img.get_width() >= img.get_height() * 4 else img.get_width()
	var fh: int = img.get_height()
	var rx: int = 0
	var rw: int = maxi(1, fw)
	if slot_key == "hand_near":
		rw = maxi(1, fw / 2)
	elif slot_key == "hand_far":
		rx = fw / 2
		rw = maxi(1, fw / 2)
	var region := img.get_region(Rect2i(rx, 0, rw, fh))
	var used := region.get_used_rect()
	var out_tex: Texture2D = ImageTexture.create_from_image(region.get_region(used)) if (used.size.x > 0 and used.size.y > 0) else tex
	_icon_cache[ck] = out_tex
	return out_tex


func _short_asset_label(tex_kind: String, id: int, has_custom: bool) -> String:
	var prefix := "* " if has_custom else ""
	if tex_kind == "face_acc":
		if id >= ModularCharacter.SHOP_BEARD_ID_BASE:
			return prefix + ("Beard %d" % (id - ModularCharacter.SHOP_BEARD_ID_BASE))
		if id >= ModularCharacter.SHOP_GLASSES_ID_BASE:
			return prefix + ("Glass %d" % (id - ModularCharacter.SHOP_GLASSES_ID_BASE))
		return prefix + ("#%d" % id)
	if tex_kind == "head" and id >= ModularCharacter.SHOP_HAIR_ID_BASE:
		return prefix + ("Hair %d" % (id - ModularCharacter.SHOP_HAIR_ID_BASE))
	if tex_kind == "head" and id >= ModularCharacter.SHOP_HAT_ID_BASE:
		return prefix + ("Hat %d" % (id - ModularCharacter.SHOP_HAT_ID_BASE))
	for dm in ProfileManager.CUSTOM_DUMMIES:
		if int(dm.get("part_id", -1)) == id:
			return prefix + str(dm.get("name", id))
	for arch in ProfileManager.ARCHETYPES:
		if int(arch.get("part_id", -1)) == id:
			return prefix + str(arch.get("callsign", id))
	return prefix + str(id)


func _rebuild_asset_list() -> void:
	for ch in _asset_grid.get_children():
		ch.queue_free()
	_asset_btns.clear()
	_asset_order.clear()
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
	elif tex_kind == "face_acc":
		var subkind: String = str(sdict.get("subkind", ""))
		if subkind != "beard":
			for i in range(ModularCharacter.SHOP_GLASSES_COUNT):
				id_pool.append(ModularCharacter.SHOP_GLASSES_ID_BASE + i)
		if subkind != "glasses":
			for i in range(ModularCharacter.SHOP_BEARD_COUNT):
				id_pool.append(ModularCharacter.SHOP_BEARD_ID_BASE + i)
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
		btn.icon = _get_asset_icon(tex_kind, slot_key, id)
		btn.expand_icon = true
		btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		btn.text = _short_asset_label(tex_kind, id, has_custom)
		btn.tooltip_text = _asset_label(tex_kind, id)
		btn.clip_text = true
		btn.toggle_mode = true
		btn.button_pressed = (id == _asset_id)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(86, 74)
		btn.add_theme_font_size_override("font_size", 10)
		if has_custom:
			btn.modulate = Color(0.55, 0.96, 1.0)
		var aid := id
		btn.pressed.connect(func(): _select_asset(aid))
		_asset_grid.add_child(btn)
		_asset_btns[id] = btn
		_asset_order.append(id)


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if not (event is InputEventKey):
		return
	var ke := event as InputEventKey
	if not ke.pressed or ke.alt_pressed or ke.meta_pressed:
		return
	if ke.ctrl_pressed:
		if ke.keycode == KEY_Z and not ke.echo:
			_undo_pivot()
			get_viewport().set_input_as_handled()
		return
	if _asset_order.is_empty():
		return
	var fo := get_viewport().gui_get_focus_owner()
	if fo is LineEdit or fo is TextEdit:
		return
	var cols: int = maxi(_asset_grid.columns, 1) if is_instance_valid(_asset_grid) else 3
	var step := 0
	match ke.keycode:
		KEY_RIGHT: step = 1
		KEY_LEFT: step = -1
		KEY_DOWN: step = cols
		KEY_UP: step = -cols
		_: return
	var cur_idx := _asset_order.find(_asset_id)
	if cur_idx < 0:
		cur_idx = 0
	var next_idx := clampi(cur_idx + step, 0, _asset_order.size() - 1)
	var next_id := _asset_order[next_idx]
	if next_id != _asset_id:
		_select_asset(next_id)
		if is_instance_valid(_asset_scroll) and _asset_btns.has(next_id):
			_asset_scroll.ensure_control_visible(_asset_btns[next_id] as Control)
	get_viewport().set_input_as_handled()


func _set_ref_base_id(pid: int) -> void:
	_ref_base_id = pid
	if is_instance_valid(_ref_opt):
		var found := -1
		for i in range(_ref_opt.item_count):
			if _ref_opt.get_item_id(i) == pid:
				found = i
				break
		if found < 0:
			_ref_opt.add_item(ModularCharacter.get_part_owner_name(pid), pid)
			found = _ref_opt.item_count - 1
		_ref_opt.select(found)
	if is_instance_valid(_per_head_chk):
		_per_head_chk.set_pressed_no_signal(_can_per_head_override() and _pivots.has(_per_head_key()))


func _select_asset(id: int) -> void:
	_asset_id = id
	_set_preview_slot_id(_slot_idx, id)
	if str(_current_slot_dict()["key"]) == "torso":
		_set_ref_base_id(id)
	for k in _asset_btns.keys():
		(_asset_btns[k] as Button).set_pressed_no_signal(int(k) == id)
	_sync_spins()
	_refresh_preview()


func _get_current_entry() -> Dictionary:
	var k := _current_key()
	if _pivots.has(k) and _pivots[k] is Dictionary:
		return _pivots[k] as Dictionary
	var dk := _default_key()
	if k != dk and _pivots.has(dk) and _pivots[dk] is Dictionary:
		return _pivots[dk] as Dictionary
	return {}


func _get_current_pivot() -> Vector2:
	var d := _get_current_entry()
	if not d.is_empty():
		return Vector2(float(d.get("ox", 0.0)), float(d.get("oy", 0.0)))
	return Vector2.ZERO


func _get_current_scale() -> float:
	var d := _get_current_entry()
	if not d.is_empty():
		return float(d.get("s", 1.0))
	return 1.0


func _get_current_rot() -> float:
	var d := _get_current_entry()
	if not d.is_empty():
		return float(d.get("rot", 0.0))
	return 0.0


func _get_current_z() -> int:
	var d := _get_current_entry()
	if not d.is_empty():
		return int(d.get("z", 0))
	return 0


func _get_current_flip_h() -> bool:
	var d := _get_current_entry()
	return bool(d.get("fh", false)) if not d.is_empty() else false


func _get_current_flip_v() -> bool:
	var d := _get_current_entry()
	return bool(d.get("fv", false)) if not d.is_empty() else false


func _set_current_pivot(ox: float, oy: float, sc: float = -1.0, rot_deg: float = 9999.0, z_off: int = 9999, fh: int = -1, fv: int = -1) -> void:
	var k := _current_key()
	var sx := snappedf(ox, 0.5)
	var sy := snappedf(oy, 0.5)
	var sv := snappedf(sc if sc > 0.0 else _get_current_scale(), 0.02)
	var rv := snappedf(rot_deg if rot_deg < 9000.0 else _get_current_rot(), 1.0)
	var zv := z_off if z_off < 9000 else _get_current_z()
	var fh_b: bool = _get_current_flip_h() if fh < 0 else (fh != 0)
	var fv_b: bool = _get_current_flip_v() if fv < 0 else (fv != 0)
	var is_zero := absf(sx) < 0.01 and absf(sy) < 0.01 and absf(sv - 1.0) < 0.005 and absf(rv) < 0.1 and zv == 0 and not fh_b and not fv_b
	if is_zero and not (_is_per_head_active() and _pivots.has(_default_key())):
		_pivots.erase(k)
	else:
		var entry := {"ox": sx, "oy": sy}
		if absf(sv - 1.0) >= 0.005:
			entry["s"] = sv
		if absf(rv) >= 0.1:
			entry["rot"] = rv
		if zv != 0:
			entry["z"] = zv
		if fh_b:
			entry["fh"] = true
		if fv_b:
			entry["fv"] = true
		_pivots[k] = entry
	# Push live to ModularCharacter static cache for instant preview
	ModularCharacter._asset_pivots = _pivots.duplicate(true)
	ModularCharacter._asset_pivots_loaded = true
	if _asset_btns.has(_asset_id):
		var btn: Button = _asset_btns[_asset_id] as Button
		var has_custom := _pivots.has(k)
		btn.text = _short_asset_label(str(_current_slot_dict()["tex_kind"]), _asset_id, has_custom)
		btn.modulate = Color(0.55, 0.96, 1.0) if has_custom else Color.WHITE
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "%s -> (%.1f, %.1f) — click Save" % [k, sx, sy]
		_status_lbl.modulate = Color(0.45, 0.92, 1.0)


func _copy_pivot_to_slot() -> void:
	var p := _get_current_pivot()
	var sv := _get_current_scale()
	var rv := _get_current_rot()
	var zv := _get_current_z()
	var fh_b := _get_current_flip_h()
	var fv_b := _get_current_flip_v()
	var sdict := _current_slot_dict()
	var slot_key: String = str(sdict["key"])
	var per_parent := _is_per_head_active()

	var target_ids: Array[int] = []
	var group_label: String = str(sdict["label"])
	if slot_key == "face_acc":
		if _asset_id >= ModularCharacter.SHOP_MASK_ID_BASE:
			group_label = "Masks"
			for id in _asset_order:
				if id >= ModularCharacter.SHOP_MASK_ID_BASE:
					target_ids.append(id)
		elif ModularCharacter.is_valid_mask_id(_asset_id):
			group_label = "Beards"
			for id in _asset_order:
				if ModularCharacter.is_valid_mask_id(id) and id < ModularCharacter.SHOP_MASK_ID_BASE:
					target_ids.append(id)
		else:
			group_label = "Glasses"
			for id in _asset_order:
				if not ModularCharacter.is_valid_mask_id(id):
					target_ids.append(id)
	elif slot_key == "head":
		if _asset_id >= ModularCharacter.SHOP_HAIR_ID_BASE:
			group_label = "Hairs"
			for id in _asset_order:
				if id >= ModularCharacter.SHOP_HAIR_ID_BASE:
					target_ids.append(id)
		else:
			group_label = "Hats / Caps"
			for id in _asset_order:
				if id < ModularCharacter.SHOP_HAIR_ID_BASE:
					target_ids.append(id)
	else:
		for id in _asset_order:
			target_ids.append(id)

	if target_ids.is_empty():
		return

	var dlg := ConfirmationDialog.new()
	dlg.title = "Confirm Override All"
	dlg.ok_button_text = "Confirm"
	dlg.cancel_button_text = "Cancel"
	var scope_txt := (" (for Ref #%d)" % _ref_base_id) if per_parent else ""
	var flip_txt := "%s%s" % ["  |  Flip H" if fh_b else "", "  |  Flip V" if fv_b else ""]
	dlg.dialog_text = "Warning: This will override the anchor (Origin, Scale, Rot, Z, Flip) for ALL %d %s%s.\n\nOrigin: (%.1f, %.1f)  |  Scale: %.2f  |  Rot: %.0f°  |  Z: %d%s\n\nProceed?" % [
		target_ids.size(), group_label, scope_txt, p.x, p.y, sv, rv, zv, flip_txt
	]
	dlg.confirmed.connect(func():
		_push_undo()
		var is_zero := absf(p.x) < 0.01 and absf(p.y) < 0.01 and absf(sv - 1.0) < 0.005 and absf(rv) < 0.1 and zv == 0 and not fh_b and not fv_b
		for tid in target_ids:
			var k := ("%s_%d@%d" % [slot_key, tid, _ref_base_id]) if per_parent else ("%s_%d" % [slot_key, tid])
			var dk := "%s_%d" % [slot_key, tid]
			if is_zero and not (per_parent and _pivots.has(dk)):
				_pivots.erase(k)
			else:
				var entry := {"ox": p.x, "oy": p.y}
				if absf(sv - 1.0) >= 0.005:
					entry["s"] = sv
				if absf(rv) >= 0.1:
					entry["rot"] = rv
				if zv != 0:
					entry["z"] = zv
				if fh_b:
					entry["fh"] = true
				if fv_b:
					entry["fv"] = true
				_pivots[k] = entry
		ModularCharacter._asset_pivots = _pivots.duplicate(true)
		ModularCharacter._asset_pivots_loaded = true
		_rebuild_asset_list()
		_refresh_preview()
		if is_instance_valid(_status_lbl):
			_status_lbl.text = "Applied to %d %s%s — click Save." % [target_ids.size(), group_label, scope_txt]
			_status_lbl.modulate = Color(1.0, 0.85, 0.35)
		dlg.queue_free()
	)
	dlg.canceled.connect(func(): dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered()


func _sync_spins() -> void:
	_syncing = true
	if is_instance_valid(_per_head_chk):
		var sk_sync := str(_current_slot_dict()["key"])
		_per_head_chk.visible = _can_per_head_override()
		_per_head_chk.set_pressed_no_signal(_can_per_head_override() and _pivots.has(_per_head_key()))
		if sk_sync in ["skin", "legs", "hand_near", "hand_far"]:
			_per_head_chk.text = "Separate for this Torso"
			_per_head_chk.tooltip_text = "When checked, Origin/Scale/Rot/Z only affect this asset when worn on the selected Ref Torso"
		else:
			_per_head_chk.text = "Separate for this Head"
			_per_head_chk.tooltip_text = "When checked, Origin/Scale/Rot/Z only affect this asset when worn on the selected Ref Head"
	if is_instance_valid(_ref_face_cb):
		var sk_rf := str(_current_slot_dict()["key"])
		_ref_face_cb.text = "Show Ref Torso" if (sk_rf in ["skin", "legs", "hand_near", "hand_far"]) else "Show Ref Face"
	var p := _get_current_pivot()
	if is_instance_valid(_ox_spin):
		_ox_spin.value = p.x
	if is_instance_valid(_oy_spin):
		_oy_spin.value = p.y
	if is_instance_valid(_scale_spin):
		_scale_spin.value = _get_current_scale()
	if is_instance_valid(_rot_spin):
		_rot_spin.value = _get_current_rot()
	if is_instance_valid(_z_spin):
		_z_spin.value = float(_get_current_z())
	if is_instance_valid(_flip_h_chk):
		_flip_h_chk.set_pressed_no_signal(_get_current_flip_h())
	if is_instance_valid(_flip_v_chk):
		_flip_v_chk.set_pressed_no_signal(_get_current_flip_v())
	if is_instance_valid(_sel_lbl):
		var sdict := _current_slot_dict()
		_sel_lbl.text = "%s\n%s" % [str(sdict["label"]), _asset_label(str(sdict["tex_kind"]), _asset_id)]
	_syncing = false


func _on_spin_changed() -> void:
	if _syncing:
		return
	_push_undo()
	var sc: float = _scale_spin.value if is_instance_valid(_scale_spin) else 1.0
	var rv: float = _rot_spin.value if is_instance_valid(_rot_spin) else 0.0
	var zv: int = int(_z_spin.value) if is_instance_valid(_z_spin) else 0
	var fh: int = (1 if _flip_h_chk.button_pressed else 0) if is_instance_valid(_flip_h_chk) else -1
	var fv: int = (1 if _flip_v_chk.button_pressed else 0) if is_instance_valid(_flip_v_chk) else -1
	_set_current_pivot(_ox_spin.value, _oy_spin.value, sc, rv, zv, fh, fv)
	_refresh_preview()


func _refresh_preview() -> void:
	if _modular == null:
		return
	var sdict := _current_slot_dict()
	var slot_key: String = str(sdict["key"])
	var cfg := {
		"archetype_id": 0,
		"skin_id": int(_preview_loadout.get("skin_id", _ref_base_id)),
		"head_id": int(_preview_loadout.get("head_id", _ref_base_id)),
		"torso_id": int(_preview_loadout.get("torso_id", _ref_base_id)),
		"legs_id": int(_preview_loadout.get("legs_id", _ref_base_id)),
		"accessories_id": int(_preview_loadout.get("accessories_id", -1)),
		"hands_id": int(_preview_loadout.get("hands_id", _ref_base_id)),
		"face_acc_id": int(_preview_loadout.get("face_acc_id", -1)),
		"mask_id": int(_preview_loadout.get("mask_id", -1)),
		"shirt_color": Color.WHITE,
		"pants_color": Color.WHITE,
		"skin_color": Color.WHITE,
		"helmet_color": Color.WHITE,
		"gear_color": Color.WHITE,
	}

	_modular.apply_loadout(cfg)
	_modular._current_part_id = _ref_base_id
	_modular.set_sync_frame(0, not _facing_right)
	_modular.apply_weapon_arm_pose("none", 0.0 if _facing_right else PI, _facing_right, 0.0, -1.0)

	if not _show_full_body:
		for n in [_modular._anim_head, _modular._sprite_gear, _modular._anim_torso, _modular._anim_legs, _modular._sprite_back, _modular._sprite_hands, _modular._sprite_hand_far, _modular._sprite_face_acc, _modular._sprite_mask]:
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
			"face_acc": target_nd = _modular._sprite_mask if ModularCharacter.is_valid_mask_id(_asset_id) else _modular._sprite_face_acc
		if target_nd != null:
			target_nd.visible = true
			if not (slot_key in ["skin", "hand_near", "hand_far"]):
				target_nd.position = Vector2.ZERO
			target_nd.rotation = (1.0 if _facing_right else -1.0) * deg_to_rad(_get_current_rot())
			target_nd.z_index = _get_current_z()

	if is_instance_valid(_contra_rig):
		_contra_rig.visible = _show_contra_ref
		if _show_contra_ref:
			var gid := _ghost_ref_id
			var contra_cfg := {
				"archetype_id": 0,
				"skin_id": gid,
				"head_id": gid,
				"torso_id": gid,
				"legs_id": gid,
				"accessories_id": -1,
				"hands_id": gid,
				"face_acc_id": -1,
				"mask_id": -1,
				"shirt_color": Color.WHITE,
				"pants_color": Color.WHITE,
				"skin_color": Color.WHITE,
				"helmet_color": Color.WHITE,
				"gear_color": Color.WHITE,
			}
			_contra_rig.apply_loadout(contra_cfg)
			_contra_rig._current_part_id = gid
			_contra_rig.set_sync_frame(0, not _facing_right)
			_contra_rig.apply_weapon_arm_pose("none", 0.0 if _facing_right else PI, _facing_right, 0.0, -1.0)

	if is_instance_valid(_ref_face_sprite):
		var is_torso_ref := slot_key in ["skin", "legs", "hand_near", "hand_far"]
		var show_rf := _show_ref_face and (not _show_full_body) and ((slot_key in ["head", "face_acc"]) or is_torso_ref)
		_ref_face_sprite.visible = show_rf
		_ref_face_sprite.z_index = 0
		if show_rf:
			var rf_kind := "torso" if is_torso_ref else "skin"
			var rf_path := ModularCharacter.get_part_texture_path(rf_kind, _ref_base_id)
			var rf_tex := load(rf_path) as Texture2D
			if rf_tex != null:
				_ref_face_sprite.texture = rf_tex
				_ref_face_sprite.hframes = 8 if rf_tex.get_width() >= rf_tex.get_height() * 4 else 1
				_ref_face_sprite.frame = 0
				var rf_flip := ModularCharacter.get_asset_flip(rf_kind, _ref_base_id)
				_ref_face_sprite.flip_h = (not _facing_right) != (rf_flip.x != 0)
				_ref_face_sprite.flip_v = (rf_flip.y != 0)
				var fh := maxi(rf_tex.get_height(), 1)
				var rf_sc := ModularCharacter.get_asset_scale(rf_kind, _ref_base_id)
				var base_s := float(ModularCharacter.FRAME_SIZE.y) / float(fh)
				_ref_face_sprite.scale = Vector2(base_s * rf_sc.x, base_s * rf_sc.y)
				var rf_piv := ModularCharacter.get_asset_pivot(rf_kind, _ref_base_id)
				_ref_face_sprite.offset = Vector2(rf_piv.x * (1.0 if _facing_right else -1.0), rf_piv.y)
				_ref_face_sprite.modulate = Color.WHITE

	if is_instance_valid(_overlay):
		_overlay.queue_redraw()


func _get_slot_node(s_idx: int) -> Node2D:
	if _modular == null:
		return null
	var sd := SLOTS[clampi(s_idx, 0, SLOTS.size() - 1)]
	match str(sd["key"]):
		"skin": return _modular._anim_head
		"head": return _modular._sprite_gear
		"torso": return _modular._anim_torso
		"legs": return _modular._anim_legs
		"back": return _modular._sprite_back
		"hand_near": return _modular._sprite_hands
		"hand_far": return _modular._sprite_hand_far
		"face_acc":
			if str(sd.get("subkind", "")) == "beard":
				return _modular._sprite_mask
			return _modular._sprite_face_acc
	return null


func _get_sprite_used_rel_center(tex: Texture2D, hf: int, vf: int, fr: int) -> Vector2:
	if tex == null:
		return Vector2.ZERO
	var key := "%d:%d:%d:%d" % [tex.get_rid().get_id(), hf, vf, fr]
	if _used_center_cache.has(key):
		return _used_center_cache[key] as Vector2
	var rel := Vector2.ZERO
	var img := tex.get_image()
	if img != null:
		if img.is_compressed():
			img.decompress()
		var fw := maxi(1, int(img.get_width() / maxi(1, hf)))
		var fh := maxi(1, int(img.get_height() / maxi(1, vf)))
		var fx := (fr % maxi(1, hf)) * fw
		var fy := int(fr / maxi(1, hf)) * fh
		var sub := img if (hf <= 1 and vf <= 1) else img.get_region(Rect2i(fx, fy, fw, fh))
		var used := sub.get_used_rect()
		if used.has_area():
			rel = Vector2(
				float(used.position.x) + float(used.size.x) * 0.5 - float(fw) * 0.5,
				float(used.position.y) + float(used.size.y) * 0.5 - float(fh) * 0.5
			)
	_used_center_cache[key] = rel
	return rel


func _get_part_handle_screen_pos(nd: Node2D, center: Vector2) -> Vector2:
	if nd == null:
		return center
	var off := Vector2.ZERO
	var rel := Vector2.ZERO
	var fh := false
	var fv := false
	if nd is Sprite2D:
		var sp := nd as Sprite2D
		off = sp.offset
		fh = sp.flip_h
		fv = sp.flip_v
		rel = _get_sprite_used_rel_center(sp.texture, maxi(1, sp.hframes), maxi(1, sp.vframes), sp.frame)
	elif nd is AnimatedSprite2D:
		var asp := nd as AnimatedSprite2D
		off = asp.offset
		fh = asp.flip_h
		fv = asp.flip_v
		if asp.sprite_frames != null and asp.sprite_frames.has_animation(asp.animation):
			var tex := asp.sprite_frames.get_frame_texture(asp.animation, asp.frame)
			rel = _get_sprite_used_rel_center(tex, 1, 1, 0)
	var local_p := Vector2(-rel.x if fh else rel.x, -rel.y if fv else rel.y) + off
	var mod_p: Vector2 = _modular.to_local(nd.to_global(local_p)) if _modular != null else (nd.position + (local_p * nd.scale).rotated(nd.rotation))
	return center + mod_p * _zoom_scale


func _pick_handle_slot_at(pos: Vector2) -> int:
	if not _show_full_body or _modular == null:
		return -1
	var c := _stage_root.position if _stage_root != null else (_canvas.size * 0.5)
	# Priority order: frontmost/small accessories first, then hands, head, legs, torso, back
	var order: Array[int] = [7, 8, 1, 5, 6, 0, 3, 2, 4]
	var best_idx := -1
	var best_dist := 24.0
	for si in order:
		if si < 0 or si >= SLOTS.size():
			continue
		if _get_preview_slot_id(si) < 0:
			continue
		var nd := _get_slot_node(si)
		if nd == null or not nd.visible:
			continue
		var hp := _get_part_handle_screen_pos(nd, c)
		var d := hp.distance_to(pos)
		if d < best_dist:
			best_dist = d
			best_idx = si
	return best_idx


func _draw_pivot_handle(p: Vector2, label: String, is_sel: bool, is_hov: bool, font: Font) -> void:
	var border_col := Color(0.02, 0.03, 0.05, 0.96)
	if is_sel:
		var sel_col := Color(0.20, 0.94, 1.0, 0.98)
		_overlay.draw_arc(p, 15.0, 0.0, TAU, 28, border_col, 5.0, true)
		_overlay.draw_arc(p, 15.0, 0.0, TAU, 28, sel_col, 2.4, true)
		_overlay.draw_circle(p, 10.2, border_col)
		_overlay.draw_circle(p, 7.6, sel_col)
		_overlay.draw_circle(p, 2.4, Color.WHITE)
	elif is_hov:
		var hov_col := Color(1.0, 0.86, 0.28, 0.98)
		_overlay.draw_arc(p, 13.5, 0.0, TAU, 26, border_col, 4.4, true)
		_overlay.draw_arc(p, 13.5, 0.0, TAU, 26, hov_col, 2.2, true)
		_overlay.draw_circle(p, 9.4, border_col)
		_overlay.draw_circle(p, 7.0, hov_col)
		_overlay.draw_circle(p, 2.0, border_col)
		if font != null and label != "":
			var tag: String = label.to_upper()
			var tsz: Vector2 = font.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
			var box_r := Rect2(p + Vector2(14.0, -10.0), Vector2(tsz.x + 10.0, 18.0))
			_overlay.draw_rect(box_r, Color(0.04, 0.06, 0.10, 0.90))
			_overlay.draw_rect(box_r, hov_col, false, 1.2)
			_overlay.draw_string(font, box_r.position + Vector2(5.0, 13.0), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, hov_col)
	else:
		var fill_col := Color(0.96, 0.97, 1.0, 0.94)
		_overlay.draw_circle(p, 8.2, border_col)
		_overlay.draw_circle(p, 5.8, fill_col)
		_overlay.draw_circle(p, 1.8, border_col)


func _on_overlay_draw() -> void:
	var c := _stage_root.position if _stage_root != null else (_canvas.size * 0.5)
	_overlay.draw_line(Vector2(c.x, 0), Vector2(c.x, _overlay.size.y), Color(1.0, 0.85, 0.25, 0.16), 1.0)
	_overlay.draw_line(Vector2(0, c.y), Vector2(_overlay.size.x, c.y), Color(1.0, 0.85, 0.25, 0.16), 1.0)
	var ground_y := c.y + 48.0 * _zoom_scale
	_overlay.draw_line(Vector2(c.x - 160.0, ground_y), Vector2(c.x + 160.0, ground_y), Color(0.45, 0.95, 0.55, 0.45), 1.5)
	var orig_col := Color(1.0, 0.82, 0.22, 0.92)
	_overlay.draw_line(Vector2(c.x - 12.0, c.y), Vector2(c.x + 12.0, c.y), orig_col, 2.0)
	_overlay.draw_line(Vector2(c.x, c.y - 12.0), Vector2(c.x, c.y + 12.0), orig_col, 2.0)

	var font: Font = ThemeDB.fallback_font
	if _show_full_body and _modular != null:
		for si in range(SLOTS.size()):
			if si == _slot_idx or _get_preview_slot_id(si) < 0:
				continue
			var nd_other := _get_slot_node(si)
			if nd_other == null or not nd_other.visible:
				continue
			var hp := _get_part_handle_screen_pos(nd_other, c)
			_draw_pivot_handle(hp, str(SLOTS[si].get("label", "")), false, si == _hovered_slot_idx, font)

	# Draw cyan pivot indicator at the active slot node's handle
	var nd := _get_slot_node(_slot_idx)
	if nd != null:
		var piv_p := _get_part_handle_screen_pos(nd, c)
		_draw_pivot_handle(piv_p, str(SLOTS[_slot_idx].get("label", "")), true, false, font)


func _on_overlay_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				var hit_si := _pick_handle_slot_at(mb.position)
				if hit_si >= 0 and hit_si != _slot_idx:
					_select_slot(hit_si)
				_push_undo()
				_dragging = true
				_drag_rotating = (mb.button_index == MOUSE_BUTTON_RIGHT) or mb.shift_pressed
				_drag_start_mouse = mb.position
				var p := _get_current_pivot()
				_drag_start_ox = p.x
				_drag_start_oy = p.y
				_drag_start_rot = _get_current_rot()
			else:
				_dragging = false
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_zoom_scale = clampf(_zoom_scale + 0.35, 2.5, 7.5)
			_center_stage()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_scale = clampf(_zoom_scale - 0.35, 2.5, 7.5)
			_center_stage()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if not _dragging:
			var new_hov := _pick_handle_slot_at(mm.position)
			if new_hov != _hovered_slot_idx:
				_hovered_slot_idx = new_hov
				_overlay.queue_redraw()
			return
		var dir := 1.0 if _facing_right else -1.0
		if _drag_rotating or mm.shift_pressed:
			var new_rot := _drag_start_rot + (mm.position.x - _drag_start_mouse.x) * 0.5
			var p := _get_current_pivot()
			_set_current_pivot(p.x, p.y, -1.0, new_rot, 9999)
		else:
			var nd_drag := _get_slot_node(_slot_idx)
			var total_sx: float = maxf(0.1, absf(nd_drag.global_scale.x) / maxf(0.1, _zoom_scale)) if nd_drag != null else 1.0
			var total_sy: float = maxf(0.1, absf(nd_drag.global_scale.y) / maxf(0.1, _zoom_scale)) if nd_drag != null else 1.0
			var g_rot: float = nd_drag.global_rotation if nd_drag != null else 0.0
			var dpx := ((mm.position - _drag_start_mouse) / _zoom_scale).rotated(-g_rot)
			_set_current_pivot(_drag_start_ox + (dpx.x / total_sx) * dir, _drag_start_oy + (dpx.y / total_sy))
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
