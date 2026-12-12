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
var _drag_speed: float = 0.35
var _selected_asset_ids: Array[int] = []
var _anchor_asset_id: int = -1
var _copied_pivot: Dictionary = {}
var _paste_btn: Button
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
const ZOOM_MIN: float = 4.5
const ZOOM_MAX: float = 24.0

var _zoom_scale: float = 7.5
var _zoom_sl: HSlider = null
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
var _parent_switch_row: HBoxContainer
var _parent_icon_rect: TextureRect
var _parent_name_lbl: Label
var _per_head_chk: CheckBox
var _copy_head_anchors_btn: Button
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
	_rebuild_ref_dropdowns()
	_refresh_beta_slot_states()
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

	var ref_lbl := _make_lbl("Ref Character:", 12)
	ref_lbl.visible = false
	top_hb.add_child(ref_lbl)
	_ref_opt = OptionButton.new()
	_ref_opt.visible = false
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
	_rebuild_ref_dropdowns()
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
	_refresh_beta_slot_states()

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

	_parent_switch_row = HBoxContainer.new()
	_parent_switch_row.add_theme_constant_override("separation", 4)
	right_vb.add_child(_parent_switch_row)

	var p_prev_btn := Button.new()
	p_prev_btn.text = "<"
	p_prev_btn.custom_minimum_size = Vector2(28, 36)
	p_prev_btn.tooltip_text = "Previous Head / Torso"
	p_prev_btn.pressed.connect(func(): _cycle_parent_ref(-1))
	_parent_switch_row.add_child(p_prev_btn)

	_parent_icon_rect = TextureRect.new()
	_parent_icon_rect.custom_minimum_size = Vector2(36, 36)
	_parent_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_parent_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_parent_switch_row.add_child(_parent_icon_rect)

	_parent_name_lbl = _make_lbl("", 11, Color(0.90, 0.94, 1.0))
	_parent_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_parent_name_lbl.clip_text = true
	_parent_switch_row.add_child(_parent_name_lbl)

	var p_next_btn := Button.new()
	p_next_btn.text = ">"
	p_next_btn.custom_minimum_size = Vector2(28, 36)
	p_next_btn.tooltip_text = "Next Head / Torso"
	p_next_btn.pressed.connect(func(): _cycle_parent_ref(1))
	_parent_switch_row.add_child(p_next_btn)

	_per_head_chk = CheckBox.new()
	_per_head_chk.text = "Separate for this Head"
	_per_head_chk.tooltip_text = "When checked, Origin/Scale/Rot/Z only affect this asset when worn on the selected Ref Head"
	_per_head_chk.add_theme_font_size_override("font_size", 12)
	_per_head_chk.toggled.connect(_on_per_head_toggled)
	right_vb.add_child(_per_head_chk)

	_copy_head_anchors_btn = Button.new()
	_copy_head_anchors_btn.text = "Copy Head Anchors To..."
	_copy_head_anchors_btn.tooltip_text = "Copy all per-head anchors (hairs, hats, glasses, beards, masks) from this Head to another Head"
	_copy_head_anchors_btn.add_theme_font_size_override("font_size", 11)
	_copy_head_anchors_btn.pressed.connect(_copy_all_head_anchors_to)
	right_vb.add_child(_copy_head_anchors_btn)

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

	var cp_row := HBoxContainer.new()
	cp_row.add_theme_constant_override("separation", 6)
	right_vb.add_child(cp_row)

	var copy_btn := Button.new()
	copy_btn.text = "Copy"
	copy_btn.tooltip_text = "Copy current asset properties (Origin, Scale, Rot, Z, Flip) [Ctrl+C]"
	copy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy_btn.pressed.connect(_copy_current_pivot)
	cp_row.add_child(copy_btn)

	_paste_btn = Button.new()
	_paste_btn.text = "Paste"
	_paste_btn.tooltip_text = "Paste copied properties onto a matching asset type [Ctrl+V]"
	_paste_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_paste_btn.disabled = true
	_paste_btn.pressed.connect(_paste_current_pivot)
	cp_row.add_child(_paste_btn)

	var auto_btn := Button.new()
	auto_btn.text = "Auto Anchor (Detect Edges)"
	auto_btn.tooltip_text = "Detect parent head/torso edges and auto-fit position & scale (you can fine-tune after)"
	auto_btn.pressed.connect(_auto_anchor_selected)
	right_vb.add_child(auto_btn)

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
	zoom_sl.min_value = ZOOM_MIN
	zoom_sl.max_value = ZOOM_MAX
	zoom_sl.step = 0.25
	zoom_sl.value = _zoom_scale
	zoom_sl.value_changed.connect(func(v: float):
		_zoom_scale = v
		_center_stage()
	)
	_zoom_sl = zoom_sl
	right_vb.add_child(zoom_sl)

	var spd_lbl := _make_lbl("Drag Speed: %.2f" % _drag_speed, 12)
	right_vb.add_child(spd_lbl)
	var spd_sl := HSlider.new()
	spd_sl.min_value = 0.02
	spd_sl.max_value = 0.50
	spd_sl.step = 0.01
	spd_sl.value = _drag_speed
	spd_sl.value_changed.connect(func(v: float):
		_drag_speed = clampf(v, 0.02, 0.50)
		spd_lbl.text = "Drag Speed: %.2f" % _drag_speed
	)
	right_vb.add_child(spd_sl)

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
	return _can_per_head_override()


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
	ModularCharacter.invalidate_pivot_cache()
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
	ModularCharacter.invalidate_pivot_cache()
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
	if ProfileManager.BETA_RELEASE_MODE and tex_kind == "face_acc":
		return false
	var path: String = ModularCharacter.get_face_acc_texture_path(id) if tex_kind == "face_acc" else ModularCharacter.get_part_texture_path(tex_kind, id)
	if not ResourceLoader.exists(path):
		return false
	if ProfileManager.BETA_RELEASE_MODE and not ProfileManager.is_hd_part_path(path):
		return false
	return true


func _rebuild_ref_dropdowns() -> void:
	var dummy_indices: Array[int] = ProfileManager.get_visible_dummy_indices()
	if is_instance_valid(_ref_opt):
		_ref_opt.clear()
		var def_sel_idx := 0
		var seen_ref_pids: Dictionary = {}
		for dm_i in dummy_indices:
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
		if _ref_opt.item_count > 0:
			_ref_opt.select(def_sel_idx)
			_ref_base_id = _ref_opt.get_item_id(def_sel_idx)
	if is_instance_valid(_ghost_ref_opt):
		_ghost_ref_opt.clear()
		var g_sel := 0
		for arch in ProfileManager.ARCHETYPES:
			var apid: int = int(arch.get("part_id", 0))
			_ghost_ref_opt.add_item("%s (Agent)" % str(arch.get("callsign", "Agent")), apid)
			if apid == _ghost_ref_id:
				g_sel = _ghost_ref_opt.item_count - 1
		for dm_i in dummy_indices:
			var dm: Dictionary = ProfileManager.CUSTOM_DUMMIES[dm_i]
			var dpid: int = int(dm.get("part_id", 3))
			_ghost_ref_opt.add_item("%s (Char)" % str(dm.get("name", "Char")), dpid)
			if dpid == _ghost_ref_id:
				g_sel = _ghost_ref_opt.item_count - 1
		if _ghost_ref_opt.item_count > 0:
			_ghost_ref_opt.select(g_sel)
			_ghost_ref_id = _ghost_ref_opt.get_item_id(g_sel)


func _refresh_beta_slot_states() -> void:
	var beta: bool = ProfileManager.BETA_RELEASE_MODE
	for i in range(mini(_slot_btns.size(), SLOTS.size())):
		var is_disabled_slot: bool = beta and str(SLOTS[i]["key"]) == "face_acc"
		_slot_btns[i].disabled = is_disabled_slot
		_slot_btns[i].visible = not is_disabled_slot
	if beta and str(SLOTS[clampi(_slot_idx, 0, SLOTS.size() - 1)]["key"]) == "face_acc":
		_slot_idx = 1
		for i in range(_slot_btns.size()):
			_slot_btns[i].set_pressed_no_signal(i == _slot_idx)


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
	if tex_kind == "skin" and id >= ModularCharacter.SHOP_SKIN_ID_BASE:
		var si: int = id - ModularCharacter.SHOP_SKIN_ID_BASE
		return "Face %d: %s" % [si, ProfileManager.SHOP_SKIN_NAMES[si] if si < ProfileManager.SHOP_SKIN_NAMES.size() else "Face"]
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
	if tex_kind == "skin" and id >= ModularCharacter.SHOP_SKIN_ID_BASE:
		return prefix + ("Face %d" % (id - ModularCharacter.SHOP_SKIN_ID_BASE))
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
	if tex_kind == "skin":
		for i in range(ModularCharacter.SHOP_SKIN_COUNT):
			id_pool.append(ModularCharacter.SHOP_SKIN_ID_BASE + i)
	elif tex_kind == "head":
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
			var is_char := _is_custom_character_part_id(id) or (id >= ModularCharacter.SHOP_SKIN_ID_BASE)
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
		btn.button_pressed = _selected_asset_ids.has(id) or (id == _asset_id)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(86, 74)
		btn.add_theme_font_size_override("font_size", 10)
		if has_custom:
			btn.modulate = Color(0.55, 0.96, 1.0)
		var aid := id
		btn.pressed.connect(func(): _on_asset_btn_clicked(aid))
		_asset_grid.add_child(btn)
		_asset_btns[id] = btn
		_asset_order.append(id)
	if _selected_asset_ids.is_empty() and _asset_order.has(_asset_id):
		_selected_asset_ids = [_asset_id]
		_anchor_asset_id = _asset_id
	elif not _selected_asset_ids.is_empty():
		var filtered: Array[int] = []
		for sid in _selected_asset_ids:
			if _asset_order.has(sid):
				filtered.append(sid)
		_selected_asset_ids = filtered
		if _selected_asset_ids.is_empty() and not _asset_order.is_empty():
			_selected_asset_ids = [_asset_order[0]]
			_anchor_asset_id = _asset_order[0]
	_refresh_asset_btn_visuals()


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
		elif ke.keycode == KEY_S and not ke.echo:
			_save_pivots()
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_C and not ke.echo:
			_copy_current_pivot()
			get_viewport().set_input_as_handled()
		elif ke.keycode == KEY_V and not ke.echo:
			_paste_current_pivot()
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


func _refresh_asset_btn_visuals() -> void:
	var slot_key: String = str(_current_slot_dict()["key"])
	for k in _asset_btns.keys():
		var bid := int(k)
		var btn := _asset_btns[k] as Button
		var is_sel := _selected_asset_ids.has(bid)
		btn.set_pressed_no_signal(is_sel)
		var has_custom := _pivots.has("%s_%d" % [slot_key, bid])
		if is_sel and _selected_asset_ids.size() > 1:
			btn.modulate = Color(1.0, 0.88, 0.36)
		elif has_custom:
			btn.modulate = Color(0.55, 0.96, 1.0)
		else:
			btn.modulate = Color.WHITE


func _on_asset_btn_clicked(id: int) -> void:
	var shift := Input.is_key_pressed(KEY_SHIFT)
	var ctrl := Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META)
	if shift and _anchor_asset_id >= 0:
		var a_idx := _asset_order.find(_anchor_asset_id)
		var b_idx := _asset_order.find(id)
		if a_idx >= 0 and b_idx >= 0:
			if not ctrl:
				_selected_asset_ids.clear()
			for i in range(mini(a_idx, b_idx), maxi(a_idx, b_idx) + 1):
				var rid := _asset_order[i]
				if not _selected_asset_ids.has(rid):
					_selected_asset_ids.append(rid)
			_asset_id = id
		else:
			_selected_asset_ids = [id]
			_anchor_asset_id = id
			_asset_id = id
	elif ctrl:
		if _selected_asset_ids.has(id):
			if _selected_asset_ids.size() > 1:
				_selected_asset_ids.erase(id)
				_asset_id = _selected_asset_ids[_selected_asset_ids.size() - 1]
		else:
			_selected_asset_ids.append(id)
			_asset_id = id
			_anchor_asset_id = id
	else:
		_selected_asset_ids = [id]
		_anchor_asset_id = id
		_asset_id = id
	_set_preview_slot_id(_slot_idx, _asset_id)
	if str(_current_slot_dict()["key"]) == "torso":
		_set_ref_base_id(_asset_id)
	_refresh_asset_btn_visuals()
	_sync_spins()
	_refresh_preview()


func _select_asset(id: int) -> void:
	_selected_asset_ids = [id]
	_anchor_asset_id = id
	_asset_id = id
	_set_preview_slot_id(_slot_idx, id)
	if str(_current_slot_dict()["key"]) == "torso":
		_set_ref_base_id(id)
	_refresh_asset_btn_visuals()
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
	ModularCharacter.invalidate_pivot_cache()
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
	var per_parent := _can_per_head_override() and is_instance_valid(_per_head_chk) and _per_head_chk.button_pressed
	var parent_id := _per_head_parent_id()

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
	var scope_txt := (" (for Ref #%d)" % parent_id) if per_parent else ""
	var flip_txt := "%s%s" % ["  |  Flip H" if fh_b else "", "  |  Flip V" if fv_b else ""]
	dlg.dialog_text = "Warning: This will override the anchor (Origin, Scale, Rot, Z, Flip) for ALL %d %s%s.\n\nOrigin: (%.1f, %.1f)  |  Scale: %.2f  |  Rot: %.0f°  |  Z: %d%s\n\nProceed?" % [
		target_ids.size(), group_label, scope_txt, p.x, p.y, sv, rv, zv, flip_txt
	]
	dlg.confirmed.connect(func():
		_push_undo()
		var is_zero := absf(p.x) < 0.01 and absf(p.y) < 0.01 and absf(sv - 1.0) < 0.005 and absf(rv) < 0.1 and zv == 0 and not fh_b and not fv_b
		for tid in target_ids:
			var k := ("%s_%d@%d" % [slot_key, tid, parent_id]) if per_parent else ("%s_%d" % [slot_key, tid])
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
		ModularCharacter.invalidate_pivot_cache()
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
	_refresh_parent_switcher()
	_update_paste_btn_state()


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
			var rf_id := _per_head_parent_id() if _can_per_head_override() else _ref_base_id
			var rf_kind := "torso" if is_torso_ref else "skin"
			var rf_path := ModularCharacter.get_part_texture_path(rf_kind, rf_id)
			var rf_tex := load(rf_path) as Texture2D
			if rf_tex != null:
				_ref_face_sprite.texture = rf_tex
				_ref_face_sprite.hframes = 8 if rf_tex.get_width() >= rf_tex.get_height() * 4 else 1
				_ref_face_sprite.frame = 0
				var rf_flip := ModularCharacter.get_asset_flip(rf_kind, rf_id)
				_ref_face_sprite.flip_h = (not _facing_right) != (rf_flip.x != 0)
				_ref_face_sprite.flip_v = (rf_flip.y != 0)
				var fh := maxi(rf_tex.get_height(), 1)
				var rf_sc := ModularCharacter.get_asset_scale(rf_kind, rf_id)
				var base_s := float(ModularCharacter.FRAME_SIZE.y) / float(fh)
				_ref_face_sprite.scale = Vector2(base_s * rf_sc.x, base_s * rf_sc.y)
				var rf_piv := ModularCharacter.get_asset_pivot(rf_kind, rf_id)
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
			_zoom_scale = clampf(_zoom_scale * 1.12, ZOOM_MIN, ZOOM_MAX)
			if is_instance_valid(_zoom_sl):
				_zoom_sl.set_value_no_signal(_zoom_scale)
			_center_stage()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_zoom_scale = clampf(_zoom_scale / 1.12, ZOOM_MIN, ZOOM_MAX)
			if is_instance_valid(_zoom_sl):
				_zoom_sl.set_value_no_signal(_zoom_scale)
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
			var new_rot := _drag_start_rot + (mm.position.x - _drag_start_mouse.x) * 0.25
			var p := _get_current_pivot()
			_set_current_pivot(p.x, p.y, -1.0, new_rot, 9999)
		else:
			var nd_drag := _get_slot_node(_slot_idx)
			var total_sx: float = maxf(0.1, absf(nd_drag.global_scale.x) / maxf(0.1, _zoom_scale)) if nd_drag != null else 1.0
			var total_sy: float = maxf(0.1, absf(nd_drag.global_scale.y) / maxf(0.1, _zoom_scale)) if nd_drag != null else 1.0
			var g_rot: float = nd_drag.global_rotation if nd_drag != null else 0.0
			var drag_sens: float = minf(_drag_speed, 0.06) if mm.alt_pressed else _drag_speed
			var dpx := ((mm.position - _drag_start_mouse) * drag_sens / _zoom_scale).rotated(-g_rot)
			_set_current_pivot(_drag_start_ox + (dpx.x / total_sx) * dir, _drag_start_oy + (dpx.y / total_sy))
		_sync_spins()
		_refresh_preview()


func _get_parent_ref_ids(is_torso_parent: bool) -> Array[int]:
	var ids: Array[int] = []
	var tk: String = "torso" if is_torso_parent else "skin"
	for base_id in range(ModularCharacter.PART_OWNER_NAMES.size()):
		if _asset_exists(tk, base_id):
			ids.append(base_id)
	if not is_torso_parent:
		for i in range(ModularCharacter.SHOP_SKIN_COUNT):
			var sid := ModularCharacter.SHOP_SKIN_ID_BASE + i
			if _asset_exists("skin", sid):
				ids.append(sid)
	return ids


func _cycle_parent_ref(delta: int) -> void:
	if not _can_per_head_override():
		return
	var sk := str(_current_slot_dict()["key"])
	var is_torso_parent: bool = sk in ["skin", "legs", "hand_near", "hand_far"]
	var ids := _get_parent_ref_ids(is_torso_parent)
	if ids.is_empty():
		return
	var cur_id := _per_head_parent_id()
	var pos := ids.find(cur_id)
	if pos < 0:
		pos = 0
	var next_id := ids[wrapi(pos + delta, 0, ids.size())]
	if is_torso_parent:
		_preview_loadout["torso_id"] = next_id
	else:
		_preview_loadout["skin_id"] = next_id
	_set_ref_base_id(next_id)
	_sync_spins()
	_refresh_preview()


func _refresh_parent_switcher() -> void:
	if not is_instance_valid(_parent_switch_row):
		return
	var can_sw := _can_per_head_override()
	_parent_switch_row.visible = can_sw
	if not can_sw:
		return
	var sk := str(_current_slot_dict()["key"])
	var is_torso_parent: bool = sk in ["skin", "legs", "hand_near", "hand_far"]
	var tk: String = "torso" if is_torso_parent else "skin"
	var pid := _per_head_parent_id()
	if is_instance_valid(_parent_icon_rect):
		_parent_icon_rect.texture = _get_asset_icon(tk, tk, pid)
	if is_instance_valid(_parent_name_lbl):
		var prefix := "Torso: " if is_torso_parent else "Head: "
		_parent_name_lbl.text = prefix + _short_asset_label(tk, pid, false)
	if is_instance_valid(_copy_head_anchors_btn):
		_copy_head_anchors_btn.visible = can_sw and not is_torso_parent


func _copy_all_head_anchors_to() -> void:
	if not _can_per_head_override():
		return
	var src_id := _per_head_parent_id()
	var suffix := "@%d" % src_id
	var matching_keys: Array[String] = []
	for k_var in _pivots.keys():
		var k := str(k_var)
		if k.ends_with(suffix) and (k.begins_with("head_") or k.begins_with("face_acc_")):
			matching_keys.append(k)
	if matching_keys.is_empty():
		if is_instance_valid(_status_lbl):
			_status_lbl.text = "No per-head anchors found on %s." % _short_asset_label("skin", src_id, false)
			_status_lbl.modulate = Color(1.0, 0.55, 0.35)
		return

	var all_heads := _get_parent_ref_ids(false)
	var target_heads: Array[int] = []
	for hid in all_heads:
		if hid != src_id:
			target_heads.append(hid)
	if target_heads.is_empty():
		return

	var dlg := ConfirmationDialog.new()
	dlg.title = "Copy All Head Anchors"
	dlg.ok_button_text = "Copy Anchors"
	dlg.cancel_button_text = "Cancel"

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	var info_lbl := Label.new()
	info_lbl.text = "Copy %d per-head anchors (hairs, hats, glasses, beards, masks)\nfrom %s to target head:" % [
		matching_keys.size(), _short_asset_label("skin", src_id, false)
	]
	vb.add_child(info_lbl)

	var sel_state := {"id": target_heads[0]}
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(520, 280)
	vb.add_child(scroll)

	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	scroll.add_child(grid)

	var head_btns: Dictionary = {}
	var grp := ButtonGroup.new()
	for hid in target_heads:
		var hb := Button.new()
		hb.toggle_mode = true
		hb.button_group = grp
		hb.button_pressed = (hid == sel_state["id"])
		hb.custom_minimum_size = Vector2(120, 86)
		hb.text = _short_asset_label("skin", hid, false)
		hb.icon = _get_asset_icon("skin", "skin", hid)
		hb.expand_icon = true
		hb.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hb.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		hb.clip_text = true
		hb.add_theme_font_size_override("font_size", 11)
		hb.pressed.connect(func():
			sel_state["id"] = hid
		)
		grid.add_child(hb)
		head_btns[hid] = hb

	var overwrite_chk := CheckBox.new()
	overwrite_chk.text = "Overwrite existing anchors on target head"
	overwrite_chk.button_pressed = true
	vb.add_child(overwrite_chk)

	dlg.add_child(vb)
	dlg.confirmed.connect(func():
		var dst_id := int(sel_state["id"])
		var overwrite := overwrite_chk.button_pressed
		_push_undo()
		var copied_cnt := 0
		for src_k in matching_keys:
			var prefix := src_k.substr(0, src_k.length() - suffix.length())
			var dst_k := "%s@%d" % [prefix, dst_id]
			if not overwrite and _pivots.has(dst_k):
				continue
			_pivots[dst_k] = (_pivots[src_k] as Dictionary).duplicate(true)
			copied_cnt += 1
		ModularCharacter._asset_pivots = _pivots.duplicate(true)
		ModularCharacter._asset_pivots_loaded = true
		ModularCharacter.invalidate_pivot_cache()
		_rebuild_asset_list()
		_sync_spins()
		_refresh_preview()
		if is_instance_valid(_status_lbl):
			_status_lbl.text = "Copied %d anchors to %s — click Save." % [copied_cnt, _short_asset_label("skin", dst_id, false)]
			_status_lbl.modulate = Color(1.0, 0.85, 0.35)
		dlg.queue_free()
	)
	dlg.canceled.connect(func(): dlg.queue_free())
	add_child(dlg)
	dlg.popup_centered(Vector2i(560, 420))


func _update_paste_btn_state() -> void:
	if not is_instance_valid(_paste_btn):
		return
	var cur_key: String = str(_current_slot_dict()["key"])
	var copied_key: String = str(_copied_pivot.get("slot_key", ""))
	var can_paste: bool = (not _copied_pivot.is_empty()) and (copied_key == cur_key)
	_paste_btn.disabled = not can_paste
	if _copied_pivot.is_empty():
		_paste_btn.text = "Paste"
	elif can_paste:
		_paste_btn.text = ("Paste (%d)" % _selected_asset_ids.size()) if _selected_asset_ids.size() > 1 else "Paste"
	else:
		_paste_btn.text = "Paste (%s only)" % str(_copied_pivot.get("slot_label", copied_key))


func _copy_current_pivot() -> void:
	var sd := _current_slot_dict()
	var p := _get_current_pivot()
	_copied_pivot = {
		"slot_key": str(sd["key"]),
		"slot_label": str(sd["label"]),
		"ox": p.x,
		"oy": p.y,
		"s": _get_current_scale(),
		"rot": _get_current_rot(),
		"z": _get_current_z(),
		"fh": 1 if _get_current_flip_h() else 0,
		"fv": 1 if _get_current_flip_v() else 0,
	}
	_update_paste_btn_state()
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "Copied %s properties." % str(sd["label"])
		_status_lbl.modulate = Color(0.45, 0.92, 1.0)


func _paste_current_pivot() -> void:
	if _copied_pivot.is_empty():
		return
	var sd := _current_slot_dict()
	var cur_key: String = str(sd["key"])
	if str(_copied_pivot.get("slot_key", "")) != cur_key:
		if is_instance_valid(_status_lbl):
			_status_lbl.text = "Cannot paste %s onto %s!" % [str(_copied_pivot.get("slot_label", "")), str(sd["label"])]
			_status_lbl.modulate = Color(1.0, 0.42, 0.36)
		return
	_push_undo()
	var targets: Array[int] = _selected_asset_ids.duplicate()
	if targets.is_empty():
		targets = [_asset_id]
	var prev_id := _asset_id
	for tid in targets:
		_asset_id = tid
		_set_current_pivot(
			float(_copied_pivot.get("ox", 0.0)),
			float(_copied_pivot.get("oy", 0.0)),
			float(_copied_pivot.get("s", 1.0)),
			float(_copied_pivot.get("rot", 0.0)),
			int(_copied_pivot.get("z", 0)),
			int(_copied_pivot.get("fh", 0)),
			int(_copied_pivot.get("fv", 0))
		)
	_asset_id = prev_id
	_refresh_asset_btn_visuals()
	_sync_spins()
	_refresh_preview()
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "Pasted %s properties onto %d asset(s)." % [str(sd["label"]), targets.size()]
		_status_lbl.modulate = Color(0.45, 1.0, 0.65)


func _get_first_frame_image(path: String) -> Image:
	var tex := load(path) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return null
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	var frames := 8 if tex.get_width() >= tex.get_height() * 4 else 1
	if frames > 1:
		var fw := maxi(1, img.get_width() / frames)
		img = img.get_region(Rect2i(0, 0, fw, img.get_height()))
	return img


func _auto_anchor_selected() -> void:
	if not _can_per_head_override():
		return
	var sd := _current_slot_dict()
	var sk := str(sd["key"])
	var targets: Array[int] = _selected_asset_ids.duplicate()
	if targets.is_empty():
		targets = [_asset_id]
	var parent_id := _per_head_parent_id()
	var parent_kind := "torso" if (sk in ["skin", "legs", "hand_near", "hand_far"]) else "skin"
	var p_path := ModularCharacter.get_part_texture_path(parent_kind, parent_id)
	var p_img := _get_first_frame_image(p_path)
	if p_img == null:
		return
	var p_used := p_img.get_used_rect()
	if p_used.size.x <= 1 or p_used.size.y <= 1:
		return
	var pw := float(p_img.get_width())
	var ph := float(p_img.get_height())
	var p_base_s := float(ModularCharacter.FRAME_SIZE.y) / maxf(ph, 1.0)
	var p_sc := ModularCharacter.get_asset_scale(parent_kind, parent_id)
	var p_piv := ModularCharacter.get_asset_pivot(parent_kind, parent_id)
	var p_node_pos := _modular._anim_head.position if (parent_kind == "skin" and _modular != null and _modular._anim_head != null) else (_modular._anim_torso.position if (_modular != null and _modular._anim_torso != null) else Vector2.ZERO)

	# Measure cranium/upper-head width & center (ignoring wide ears/horns)
	var row_y := clampi(p_used.position.y + int(round(float(p_used.size.y) * 0.25)), p_used.position.y, p_used.position.y + p_used.size.y - 1)
	var rx0 := p_used.position.x + p_used.size.x
	var rx1 := p_used.position.x
	for x in range(p_used.position.x, p_used.position.x + p_used.size.x):
		if p_img.get_pixel(x, row_y).a > 0.25:
			rx0 = mini(rx0, x)
			rx1 = maxi(rx1, x)
	if rx1 <= rx0:
		rx0 = p_used.position.x
		rx1 = p_used.position.x + p_used.size.x - 1
	var p_cx_px := (float(rx0 + rx1) * 0.5) - pw * 0.5
	var p_top_px := float(p_used.position.y) - ph * 0.5
	var p_bot_px := float(p_used.position.y + p_used.size.y) - ph * 0.5
	var p_sx_total := p_base_s * p_sc.x
	var p_sy_total := p_base_s * p_sc.y
	var parent_cx := p_node_pos.x + (p_cx_px + p_piv.x) * p_sx_total
	var parent_top_y := p_node_pos.y + (p_top_px + p_piv.y) * p_sy_total
	var parent_bot_y := p_node_pos.y + (p_bot_px + p_piv.y) * p_sy_total
	var parent_w_world := float(rx1 - rx0 + 1) * p_sx_total
	var parent_h_world := parent_bot_y - parent_top_y

	_push_undo()
	var prev_id := _asset_id
	var tex_kind := str(sd["tex_kind"])
	var fitted := 0
	for tid in targets:
		var a_path := ModularCharacter.get_face_acc_texture_path(tid) if tex_kind == "face_acc" else ModularCharacter.get_part_texture_path(tex_kind, tid)
		var a_img := _get_first_frame_image(a_path)
		if a_img == null:
			continue
		var a_used := a_img.get_used_rect()
		if a_used.size.x <= 1 or a_used.size.y <= 1:
			continue
		var aw := float(a_img.get_width())
		var ah := float(a_img.get_height())
		var a_base_s := float(ModularCharacter.FRAME_SIZE.y) / maxf(ah, 1.0)
		var a_cx_px := (float(a_used.position.x) + float(a_used.size.x) * 0.5) - aw * 0.5
		var a_top_px := float(a_used.position.y) - ah * 0.5
		var a_bot_px := float(a_used.position.y + a_used.size.y) - ah * 0.5
		var new_s := 1.0
		var target_world_cx := parent_cx
		var target_world_y := parent_top_y
		var a_anchor_px_y := a_bot_px

		if sk == "head":
			var is_hair := tid >= ModularCharacter.SHOP_HAIR_ID_BASE
			var target_w := parent_w_world * (1.20 if is_hair else 1.12)
			new_s = clampf(target_w / maxf(float(a_used.size.x) * a_base_s, 1.0), 0.25, 2.50)
			a_anchor_px_y = lerpf(a_top_px, a_bot_px, 0.58 if is_hair else 0.72)
			target_world_y = parent_top_y + parent_h_world * (0.20 if is_hair else 0.16)
		elif sk == "face_acc":
			var is_mask := ModularCharacter.is_valid_mask_id(tid)
			var target_w := parent_w_world * (0.88 if is_mask else 0.84)
			new_s = clampf(target_w / maxf(float(a_used.size.x) * a_base_s, 1.0), 0.25, 2.50)
			a_anchor_px_y = (a_top_px + a_bot_px) * 0.5
			target_world_y = parent_top_y + parent_h_world * (0.74 if is_mask else 0.46)
		elif sk == "skin":
			var target_h := 38.0
			new_s = clampf(target_h / maxf(float(a_used.size.y) * a_base_s, 1.0), 0.25, 2.50)
			a_anchor_px_y = a_bot_px
			target_world_y = parent_top_y + 3.0
		else:
			continue

		var a_scale_total := a_base_s * new_s
		var ox := (target_world_cx - p_node_pos.x) / a_scale_total - a_cx_px
		var oy := (target_world_y - p_node_pos.y) / a_scale_total - a_anchor_px_y
		_asset_id = tid
		_set_current_pivot(ox, oy, new_s, 0.0, 9999)
		fitted += 1
	_asset_id = prev_id
	_refresh_asset_btn_visuals()
	_sync_spins()
	_refresh_preview()
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "Auto-anchored %d asset(s) to %s #%d — fine-tune if needed." % [fitted, parent_kind, parent_id]
		_status_lbl.modulate = Color(0.45, 1.0, 0.65)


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
