class_name LevelDesignerPanel
extends VBoxContainer

const LEVELS_RES_DIR := "res://assets/data/levels"
const LEVELS_USR_DIR := "user://levels"

var _map_opt: OptionButton
var _map_name_edit: LineEdit
var _size_opt: OptionButton
var _snap_chk: CheckBox
var _col_chk: CheckBox
var _status_lbl: Label

var _cat_opt: OptionButton
var _search_edit: LineEdit
var _asset_list_box: VBoxContainer
var _all_assets: Array[Dictionary] = []
var _tex_cache: Dictionary = {}

var _canvas: _LevelCanvasView

var _bg_lbl: Label
var _sel_lbl: Label
var _px_spin: SpinBox
var _py_spin: SpinBox
var _sx_spin: SpinBox
var _sy_spin: SpinBox
var _lock_scale_chk: CheckBox
var _rot_spin: SpinBox
var _z_spin: SpinBox
var _fliph_chk: CheckBox

var _has_col_chk: CheckBox
var _cox_spin: SpinBox
var _coy_spin: SpinBox
var _cw_spin: SpinBox
var _ch_spin: SpinBox
var _syncing_ui: bool = false

var _current_map_id: int = 0
var _level_data: Dictionary = {
	"map_id": 0,
	"width": 2240.0,
	"height": 1280.0,
	"bg_path": "",
	"items": []
}
var _selected_idx: int = -1
var _selected_indices: Array[int] = []
var _multi_sel_chk: CheckBox
var _attach_btn: Button
var _detach_btn: Button
var _undo_stack: Array[Dictionary] = []
var _undo_btn: Button


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)
	_scan_assets()
	_build_ui()
	_load_level_for_map(0)


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.ctrl_pressed and ke.keycode == KEY_Z:
			_undo()
			get_viewport().set_input_as_handled()


func _push_undo() -> void:
	_undo_stack.append(_level_data.duplicate(true))
	if _undo_stack.size() > 40:
		_undo_stack.pop_front()
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = _undo_stack.is_empty()


func _undo() -> void:
	if _undo_stack.is_empty():
		return
	_level_data = _undo_stack.pop_back() as Dictionary
	var items: Array = _level_data.get("items", []) as Array
	_selected_idx = mini(_selected_idx, items.size() - 1)
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = _undo_stack.is_empty()
	_sync_inspector()
	_canvas.queue_redraw()
	_status_lbl.text = "Undid last action"


func _scan_assets() -> void:
	_all_assets.clear()
	_scan_dir_recursive("res://assets/tilemaps", "Objects")
	_all_assets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["name"]).naturalnocasecmp_to(str(b["name"])) < 0
	)


func _scan_dir_recursive(dir_path: String, category: String) -> void:
	var da := DirAccess.open(dir_path)
	if da == null:
		return
	da.list_dir_begin()
	var f: String = da.get_next()
	while not f.is_empty():
		if not f.begins_with("."):
			var full: String = dir_path.path_join(f)
			if da.current_is_dir():
				_scan_dir_recursive(full, category)
			else:
				var ext: String = f.get_extension().to_lower()
				var low: String = f.to_lower()
				if ext in ["png", "jpg", "jpeg", "webp"] and not low.begins_with("preview_"):
					var cat: String = category
					if low.contains("bg") or full.to_lower().contains("/bg"):
						cat = "Backgrounds"
					_all_assets.append({
						"name": f.get_basename(),
						"path": full,
						"cat": cat,
					})
		f = da.get_next()
	da.list_dir_end()


func _get_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		if t != null:
			_tex_cache[path] = t
			return t
	if FileAccess.file_exists(path):
		var img := Image.load_from_file(path)
		if img != null and not img.is_empty():
			var it := ImageTexture.create_from_image(img)
			_tex_cache[path] = it
			return it
	return null


func _get_item_tex(it: Dictionary) -> Texture2D:
	var p: String = str(it.get("path", ""))
	if it.has("region") and it["region"] is Array:
		var reg: Array = it["region"] as Array
		if reg.size() >= 4:
			var key: String = "%s#%d,%d,%d,%d" % [p, int(reg[0]), int(reg[1]), int(reg[2]), int(reg[3])]
			if _tex_cache.has(key):
				return _tex_cache[key] as Texture2D
			var base := _get_tex(p)
			if base != null:
				var img := base.get_image()
				if img != null:
					var sub := img.get_region(Rect2i(int(reg[0]), int(reg[1]), int(reg[2]), int(reg[3])))
					var rt := ImageTexture.create_from_image(sub)
					_tex_cache[key] = rt
					return rt
	return _get_tex(p)


func _build_ui() -> void:
	# Top Toolbar
	var top_panel := PanelContainer.new()
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0.08, 0.11, 0.16)
	tsb.set_content_margin_all(6)
	top_panel.add_theme_stylebox_override("panel", tsb)
	add_child(top_panel)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	top_panel.add_child(top_row)

	var map_lbl := Label.new()
	map_lbl.text = "Map:"
	top_row.add_child(map_lbl)

	_map_opt = OptionButton.new()
	_map_opt.custom_minimum_size = Vector2(150, 30)
	_map_opt.item_selected.connect(func(idx: int): _load_level_for_map(idx))
	top_row.add_child(_map_opt)
	_refresh_map_dropdown(0)

	_map_name_edit = LineEdit.new()
	_map_name_edit.placeholder_text = "Map Name..."
	_map_name_edit.custom_minimum_size = Vector2(130, 30)
	_map_name_edit.text_changed.connect(func(t: String):
		_level_data["name"] = t.strip_edges()
	)
	top_row.add_child(_map_name_edit)

	var new_map_btn := Button.new()
	new_map_btn.text = "+ New Map"
	new_map_btn.modulate = Color(0.45, 0.90, 1.0)
	new_map_btn.custom_minimum_size = Vector2(96, 30)
	new_map_btn.pressed.connect(_create_new_map)
	top_row.add_child(new_map_btn)

	_size_opt = OptionButton.new()
	_size_opt.custom_minimum_size = Vector2(146, 30)
	_size_opt.add_item("1x (2240x1280)", 0)
	_size_opt.add_item("2x (4480x2560)", 1)
	_size_opt.item_selected.connect(func(idx: int):
		_push_undo()
		_level_data["width"] = 4480.0 if idx == 1 else 2240.0
		_level_data["height"] = 2560.0 if idx == 1 else 1280.0
		_canvas.queue_redraw()
	)
	top_row.add_child(_size_opt)

	_snap_chk = CheckBox.new()
	_snap_chk.text = "Snap 32px"
	_snap_chk.button_pressed = false
	_snap_chk.toggled.connect(func(on: bool): _canvas.snap_enabled = on; _canvas.queue_redraw())
	top_row.add_child(_snap_chk)

	_col_chk = CheckBox.new()
	_col_chk.text = "Colliders"
	_col_chk.button_pressed = true
	_col_chk.toggled.connect(func(on: bool): _canvas.show_colliders = on; _canvas.queue_redraw())
	top_row.add_child(_col_chk)

	var z_out := Button.new()
	z_out.text = " - "
	z_out.pressed.connect(func(): _canvas.adjust_zoom(0.8))
	top_row.add_child(z_out)

	var z_fit := Button.new()
	z_fit.text = "Fit"
	z_fit.pressed.connect(func(): _canvas.fit_view())
	top_row.add_child(z_fit)

	var z_in := Button.new()
	z_in.text = " + "
	z_in.pressed.connect(func(): _canvas.adjust_zoom(1.25))
	top_row.add_child(z_in)

	_undo_btn = Button.new()
	_undo_btn.text = "Undo"
	_undo_btn.disabled = true
	_undo_btn.custom_minimum_size = Vector2(72, 30)
	_undo_btn.pressed.connect(_undo)
	top_row.add_child(_undo_btn)

	var save_btn := Button.new()
	save_btn.text = "Save Level"
	save_btn.modulate = Color(0.45, 1.0, 0.58)
	save_btn.custom_minimum_size = Vector2(104, 30)
	save_btn.pressed.connect(_save_level)
	top_row.add_child(save_btn)

	var clear_btn := Button.new()
	clear_btn.text = "Clear Custom"
	clear_btn.modulate = Color(1.0, 0.45, 0.42)
	clear_btn.custom_minimum_size = Vector2(106, 30)
	clear_btn.pressed.connect(_clear_custom_level)
	top_row.add_child(clear_btn)

	_status_lbl = Label.new()
	_status_lbl.text = "Drag objects onto canvas • Ctrl+Z Undo • Right-drag pan • Wheel zoom"
	_status_lbl.modulate = Color(0.75, 0.88, 1.0)
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_child(_status_lbl)

	# Main 3-Pane Split
	var split := HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 6)
	add_child(split)

	# Left: Asset Browser
	var left_panel := PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(270, 0)
	var lsb := StyleBoxFlat.new()
	lsb.bg_color = Color(0.07, 0.09, 0.14)
	lsb.set_content_margin_all(6)
	left_panel.add_theme_stylebox_override("panel", lsb)
	split.add_child(left_panel)

	var left_v := VBoxContainer.new()
	left_v.add_theme_constant_override("separation", 6)
	left_panel.add_child(left_v)

	var ab_hdr := Label.new()
	ab_hdr.text = "ASSETS (Drag & Drop)"
	ab_hdr.modulate = Color(1.0, 0.86, 0.35)
	left_v.add_child(ab_hdr)

	_cat_opt = OptionButton.new()
	_cat_opt.add_item("All Tilemap Assets", 0)
	_cat_opt.add_item("Objects & Tiles", 1)
	_cat_opt.add_item("Backgrounds", 2)
	_cat_opt.item_selected.connect(func(_i: int): _refresh_asset_list())
	left_v.add_child(_cat_opt)

	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Search assets..."
	_search_edit.text_changed.connect(func(_t: String): _refresh_asset_list())
	left_v.add_child(_search_edit)

	var a_scroll := ScrollContainer.new()
	a_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	a_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_v.add_child(a_scroll)

	_asset_list_box = VBoxContainer.new()
	_asset_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_asset_list_box.add_theme_constant_override("separation", 4)
	a_scroll.add_child(_asset_list_box)

	# Center: Interactive Level Canvas
	var canvas_frame := PanelContainer.new()
	canvas_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.03, 0.04, 0.07)
	csb.border_color = Color(0.24, 0.34, 0.50)
	csb.set_border_width_all(1)
	canvas_frame.add_theme_stylebox_override("panel", csb)
	split.add_child(canvas_frame)

	_canvas = _LevelCanvasView.new()
	_canvas.owner_panel = self
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_frame.add_child(_canvas)

	# Right: Inspector
	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size = Vector2(276, 0)
	right_panel.add_theme_stylebox_override("panel", lsb)
	split.add_child(right_panel)

	var r_scroll := ScrollContainer.new()
	r_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_panel.add_child(r_scroll)

	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 6)
	r_scroll.add_child(rv)

	var bg_row := HBoxContainer.new()
	rv.add_child(bg_row)
	_bg_lbl = Label.new()
	_bg_lbl.text = "BG: Default"
	_bg_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bg_lbl.clip_text = true
	bg_row.add_child(_bg_lbl)
	var clr_bg := Button.new()
	clr_bg.text = "Clear BG"
	clr_bg.pressed.connect(func():
		_level_data["bg_path"] = ""
		_sync_inspector()
		_canvas.queue_redraw()
	)
	bg_row.add_child(clr_bg)

	rv.add_child(HSeparator.new())

	_sel_lbl = Label.new()
	_sel_lbl.text = "No item selected"
	_sel_lbl.modulate = Color(1.0, 0.86, 0.35)
	_sel_lbl.clip_text = true
	rv.add_child(_sel_lbl)

	_px_spin = _add_spin_row(rv, "Pos X", -2000.0, 6000.0, 1.0, func(v: float): _set_item_prop("x", v))
	_py_spin = _add_spin_row(rv, "Pos Y", -2000.0, 4000.0, 1.0, func(v: float): _set_item_prop("y", v))

	_lock_scale_chk = CheckBox.new()
	_lock_scale_chk.text = "Lock Uniform Scale"
	_lock_scale_chk.button_pressed = true
	rv.add_child(_lock_scale_chk)

	_sx_spin = _add_spin_row(rv, "Scale X", 0.05, 8.0, 0.05, func(v: float):
		_set_item_prop("sx", v)
		if _lock_scale_chk.button_pressed and not _syncing_ui:
			_set_item_prop("sy", v)
			_sync_inspector()
	)
	_sy_spin = _add_spin_row(rv, "Scale Y", 0.05, 8.0, 0.05, func(v: float):
		_set_item_prop("sy", v)
		if _lock_scale_chk.button_pressed and not _syncing_ui:
			_set_item_prop("sx", v)
			_sync_inspector()
	)
	_rot_spin = _add_spin_row(rv, "Rot (deg)", -180.0, 180.0, 1.0, func(v: float): _set_item_prop("rot", v))
	_z_spin = _add_spin_row(rv, "Z-Index", -20.0, 20.0, 1.0, func(v: float): _set_item_prop("z", int(v)))

	_fliph_chk = CheckBox.new()
	_fliph_chk.text = "Flip Horizontal"
	_fliph_chk.toggled.connect(func(on: bool): _set_item_prop("flip_h", on))
	rv.add_child(_fliph_chk)

	rv.add_child(HSeparator.new())
	var col_hdr := Label.new()
	col_hdr.text = "COLLIDER (Green Box)"
	col_hdr.modulate = Color(0.45, 1.0, 0.62)
	rv.add_child(col_hdr)

	_has_col_chk = CheckBox.new()
	_has_col_chk.text = "Has Solid Collider"
	_has_col_chk.toggled.connect(func(on: bool): _set_item_prop("has_col", on))
	rv.add_child(_has_col_chk)

	_cox_spin = _add_spin_row(rv, "Col Off X", -1000.0, 1000.0, 1.0, func(v: float): _set_item_prop("col_ox", v))
	_coy_spin = _add_spin_row(rv, "Col Off Y", -1000.0, 1000.0, 1.0, func(v: float): _set_item_prop("col_oy", v))
	_cw_spin = _add_spin_row(rv, "Col Width", 8.0, 3000.0, 2.0, func(v: float): _set_item_prop("col_w", v))
	_ch_spin = _add_spin_row(rv, "Col Height", 8.0, 3000.0, 2.0, func(v: float): _set_item_prop("col_h", v))

	var fit_col_btn := Button.new()
	fit_col_btn.text = "Fit Collider to Sprite"
	fit_col_btn.pressed.connect(_fit_selected_collider)
	rv.add_child(fit_col_btn)

	rv.add_child(HSeparator.new())
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 6)
	rv.add_child(act_row)

	var dup_btn := Button.new()
	dup_btn.text = "Duplicate"
	dup_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dup_btn.pressed.connect(_duplicate_selected)
	act_row.add_child(dup_btn)

	var del_btn := Button.new()
	del_btn.text = "Delete"
	del_btn.modulate = Color(1.0, 0.45, 0.42)
	del_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	del_btn.pressed.connect(_delete_selected)
	act_row.add_child(del_btn)

	_multi_sel_chk = CheckBox.new()
	_multi_sel_chk.text = "Multi-Select (or Shift+Click)"
	rv.add_child(_multi_sel_chk)

	var grp_row := HBoxContainer.new()
	grp_row.add_theme_constant_override("separation", 6)
	rv.add_child(grp_row)

	_attach_btn = Button.new()
	_attach_btn.text = "Attach Selected"
	_attach_btn.modulate = Color(0.45, 0.92, 1.0)
	_attach_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_attach_btn.disabled = true
	_attach_btn.pressed.connect(_attach_selected)
	grp_row.add_child(_attach_btn)

	_detach_btn = Button.new()
	_detach_btn.text = "Detach"
	_detach_btn.modulate = Color(1.0, 0.80, 0.36)
	_detach_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detach_btn.disabled = true
	_detach_btn.pressed.connect(_detach_selected)
	grp_row.add_child(_detach_btn)

	_refresh_asset_list()


func _add_spin_row(parent: Control, lbl_txt: String, min_v: float, max_v: float, step_v: float, cb: Callable) -> SpinBox:
	var hb := HBoxContainer.new()
	parent.add_child(hb)
	var l := Label.new()
	l.text = lbl_txt
	l.custom_minimum_size = Vector2(88, 0)
	hb.add_child(l)
	var sp := SpinBox.new()
	sp.min_value = min_v
	sp.max_value = max_v
	sp.step = step_v
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.value_changed.connect(func(val: float):
		if not _syncing_ui:
			cb.call(val)
	)
	hb.add_child(sp)
	return sp


func _refresh_asset_list() -> void:
	for ch in _asset_list_box.get_children():
		ch.queue_free()
	var cat_idx: int = _cat_opt.selected
	var q: String = _search_edit.text.strip_edges().to_lower()
	var shown: int = 0
	for a in _all_assets:
		var cat: String = str(a["cat"])
		if cat_idx == 1 and cat != "Objects":
			continue
		if cat_idx == 2 and cat != "Backgrounds":
			continue
		var aname: String = str(a["name"])
		if not q.is_empty() and not aname.to_lower().contains(q):
			continue
		if shown >= 400:
			break
		shown += 1

		var apath: String = str(a["path"])
		var row := _AssetDragRow.new()
		row.asset_path = apath
		row.asset_name = aname
		row.tex = _get_tex(apath)
		row.add_theme_constant_override("separation", 6)

		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(40, 40)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = row.tex
		icon.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(icon)

		var lbl := Label.new()
		lbl.text = aname
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.clip_text = true
		lbl.mouse_filter = Control.MOUSE_FILTER_PASS
		row.add_child(lbl)

		if cat == "Backgrounds":
			var bg_btn := Button.new()
			bg_btn.text = "BG"
			bg_btn.pressed.connect(func():
				_push_undo()
				_level_data["bg_path"] = apath
				_sync_inspector()
				_canvas.queue_redraw()
			)
			row.add_child(bg_btn)

		var add_btn := Button.new()
		add_btn.text = "+"
		add_btn.pressed.connect(func():
			var center_w: Vector2 = _canvas.get_view_center_world()
			add_item_at(apath, center_w)
		)
		row.add_child(add_btn)
		_asset_list_box.add_child(row)


func add_item_at(apath: String, world_pos: Vector2) -> void:
	_push_undo()
	var tex := _get_tex(apath)
	var sz: Vector2 = tex.get_size() if tex != null else Vector2(128, 64)
	var it: Dictionary = {
		"path": apath,
		"x": round(world_pos.x),
		"y": round(world_pos.y),
		"sx": 1.0,
		"sy": 1.0,
		"rot": 0.0,
		"z": 0,
		"flip_h": false,
		"has_col": true,
		"col_ox": 0.0,
		"col_oy": 0.0,
		"col_w": maxf(16.0, sz.x),
		"col_h": maxf(16.0, sz.y),
	}
	var items: Array = _level_data.get("items", []) as Array
	items.append(it)
	_level_data["items"] = items
	_selected_idx = items.size() - 1
	_sync_inspector()
	_canvas.queue_redraw()


func _set_item_prop(k: String, v: Variant) -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	it[k] = v
	items[_selected_idx] = it
	_canvas.queue_redraw()


func get_item_size(it: Dictionary) -> Vector2:
	var sc := Vector2(float(it.get("sx", 1.0)), float(it.get("sy", 1.0)))
	if it.has("parts") and it["parts"] is Array:
		var min_v := Vector2(INF, INF)
		var max_v := Vector2(-INF, -INF)
		for raw_p in (it["parts"] as Array):
			var pt := raw_p as Dictionary
			var ptex := _get_item_tex(pt)
			var psz := (ptex.get_size() if ptex != null else Vector2(64, 64)) * Vector2(float(pt.get("sx", 1.0)), float(pt.get("sy", 1.0)))
			var dp := Vector2(float(pt.get("dx", 0.0)), float(pt.get("dy", 0.0)))
			min_v.x = minf(min_v.x, dp.x - psz.x * 0.5)
			min_v.y = minf(min_v.y, dp.y - psz.y * 0.5)
			max_v.x = maxf(max_v.x, dp.x + psz.x * 0.5)
			max_v.y = maxf(max_v.y, dp.y + psz.y * 0.5)
		if min_v.x == INF:
			return Vector2(64, 64) * sc
		return (max_v - min_v) * sc
	var tex := _get_item_tex(it)
	return (tex.get_size() if tex != null else Vector2(64, 64)) * sc


func _fit_selected_collider() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	var sz: Vector2 = get_item_size(it)
	_push_undo()
	it["col_ox"] = 0.0
	it["col_oy"] = 0.0
	it["col_w"] = maxf(16.0, sz.x)
	it["col_h"] = maxf(16.0, sz.y)
	_sync_inspector()
	_canvas.queue_redraw()


func _attach_selected() -> void:
	var items: Array = _level_data.get("items", []) as Array
	var valid_idxs: Array[int] = []
	for idx in _selected_indices:
		if idx >= 0 and idx < items.size() and not (idx in valid_idxs):
			valid_idxs.append(idx)
	if valid_idxs.size() < 2:
		return
	_push_undo()
	var min_v := Vector2(INF, INF)
	var max_v := Vector2(-INF, -INF)
	var max_z: int = -999
	for idx in valid_idxs:
		var it: Dictionary = items[idx] as Dictionary
		var p := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
		var sz := get_item_size(it)
		min_v.x = minf(min_v.x, p.x - sz.x * 0.5)
		min_v.y = minf(min_v.y, p.y - sz.y * 0.5)
		max_v.x = maxf(max_v.x, p.x + sz.x * 0.5)
		max_v.y = maxf(max_v.y, p.y + sz.y * 0.5)
		max_z = maxi(max_z, int(it.get("z", 0)))
	var center: Vector2 = (min_v + max_v) * 0.5
	var total_sz: Vector2 = max_v - min_v
	var parts: Array = []
	for idx in valid_idxs:
		var it: Dictionary = items[idx] as Dictionary
		var ipos := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
		var isc := Vector2(float(it.get("sx", 1.0)), float(it.get("sy", 1.0)))
		if it.has("parts") and it["parts"] is Array:
			for raw_p in (it["parts"] as Array):
				var pt := (raw_p as Dictionary).duplicate(true)
				pt["dx"] = (ipos.x - center.x) + float(pt.get("dx", 0.0)) * isc.x
				pt["dy"] = (ipos.y - center.y) + float(pt.get("dy", 0.0)) * isc.y
				pt["sx"] = float(pt.get("sx", 1.0)) * isc.x
				pt["sy"] = float(pt.get("sy", 1.0)) * isc.y
				parts.append(pt)
		else:
			parts.append({
				"path": str(it.get("path", "")),
				"dx": ipos.x - center.x,
				"dy": ipos.y - center.y,
				"sx": isc.x,
				"sy": isc.y,
				"rot": float(it.get("rot", 0.0)),
				"flip_h": bool(it.get("flip_h", false)),
			})
	valid_idxs.sort()
	for i in range(valid_idxs.size() - 1, -1, -1):
		items.remove_at(valid_idxs[i])
	var grp_item: Dictionary = {
		"name": "Attached (%d)" % parts.size(),
		"parts": parts,
		"x": round(center.x),
		"y": round(center.y),
		"sx": 1.0,
		"sy": 1.0,
		"rot": 0.0,
		"z": max_z,
		"flip_h": false,
		"has_col": true,
		"col_ox": 0.0,
		"col_oy": 0.0,
		"col_w": maxf(16.0, round(total_sz.x)),
		"col_h": maxf(16.0, round(total_sz.y)),
	}
	items.append(grp_item)
	_selected_idx = items.size() - 1
	_selected_indices.clear()
	_selected_indices.append(_selected_idx)
	if is_instance_valid(_multi_sel_chk):
		_multi_sel_chk.button_pressed = false
	_sync_inspector()
	_canvas.queue_redraw()
	_status_lbl.text = "Attached %d objects into 1 object with 1 collider!" % parts.size()


func _detach_selected() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if not (it.has("parts") and it["parts"] is Array):
		return
	_push_undo()
	var gpos := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
	var gsc := Vector2(float(it.get("sx", 1.0)), float(it.get("sy", 1.0)))
	var gz: int = int(it.get("z", 0))
	var parts: Array = it["parts"] as Array
	items.remove_at(_selected_idx)
	_selected_indices.clear()
	for raw_p in parts:
		var pt := raw_p as Dictionary
		var ptex := _get_tex(str(pt.get("path", "")))
		var psz: Vector2 = ptex.get_size() if ptex != null else Vector2(64, 64)
		var sx: float = float(pt.get("sx", 1.0)) * gsc.x
		var sy: float = float(pt.get("sy", 1.0)) * gsc.y
		items.append({
			"path": str(pt.get("path", "")),
			"x": gpos.x + float(pt.get("dx", 0.0)) * gsc.x,
			"y": gpos.y + float(pt.get("dy", 0.0)) * gsc.y,
			"sx": sx,
			"sy": sy,
			"rot": float(pt.get("rot", 0.0)),
			"z": gz,
			"flip_h": bool(pt.get("flip_h", false)),
			"has_col": true,
			"col_ox": 0.0,
			"col_oy": 0.0,
			"col_w": maxf(16.0, psz.x * sx),
			"col_h": maxf(16.0, psz.y * sy),
		})
		_selected_indices.append(items.size() - 1)
	_selected_idx = items.size() - 1
	_sync_inspector()
	_canvas.queue_redraw()


func _duplicate_selected() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	_push_undo()
	var copy: Dictionary = (items[_selected_idx] as Dictionary).duplicate(true)
	copy["x"] = float(copy.get("x", 0.0)) + 48.0
	copy["y"] = float(copy.get("y", 0.0)) + 48.0
	items.append(copy)
	_selected_idx = items.size() - 1
	_selected_indices.clear()
	_selected_indices.append(_selected_idx)
	_sync_inspector()
	_canvas.queue_redraw()


func _delete_selected() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	_push_undo()
	items.remove_at(_selected_idx)
	_selected_idx = mini(_selected_idx, items.size() - 1)
	_selected_indices.clear()
	if _selected_idx >= 0:
		_selected_indices.append(_selected_idx)
	_sync_inspector()
	_canvas.queue_redraw()


func _sync_inspector() -> void:
	_syncing_ui = true
	var bgp: String = str(_level_data.get("bg_path", ""))
	_bg_lbl.text = "BG: " + (bgp.get_file() if not bgp.is_empty() else "Default")
	var items: Array = _level_data.get("items", []) as Array
	if is_instance_valid(_attach_btn):
		_attach_btn.disabled = (_selected_indices.size() < 2)
		_attach_btn.text = "Attach (%d)" % _selected_indices.size() if _selected_indices.size() >= 2 else "Attach Selected"
	if _selected_idx < 0 or _selected_idx >= items.size():
		_sel_lbl.text = "No item selected"
		if is_instance_valid(_detach_btn):
			_detach_btn.disabled = true
		_syncing_ui = false
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	var is_grp: bool = it.has("parts") and it["parts"] is Array
	if is_instance_valid(_detach_btn):
		_detach_btn.disabled = not is_grp
	_sel_lbl.text = "#%d: %s" % [_selected_idx + 1, str(it.get("name", str(it.get("path", "")).get_file().get_basename()))]
	_px_spin.value = float(it.get("x", 0.0))
	_py_spin.value = float(it.get("y", 0.0))
	_sx_spin.value = float(it.get("sx", 1.0))
	_sy_spin.value = float(it.get("sy", 1.0))
	_rot_spin.value = float(it.get("rot", 0.0))
	_z_spin.value = float(it.get("z", 0))
	_fliph_chk.button_pressed = bool(it.get("flip_h", false))
	_has_col_chk.button_pressed = bool(it.get("has_col", true))
	_cox_spin.value = float(it.get("col_ox", 0.0))
	_coy_spin.value = float(it.get("col_oy", 0.0))
	_cw_spin.value = float(it.get("col_w", 64.0))
	_ch_spin.value = float(it.get("col_h", 64.0))
	_syncing_ui = false


func _load_level_for_map(map_id: int) -> void:
	_current_map_id = map_id
	_selected_idx = -1
	_selected_indices.clear()
	_undo_stack.clear()
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = true
	var is_2x: bool = map_id in [3, 5, 7, 11, 12]
	_level_data = {
		"map_id": map_id,
		"width": 4480.0 if is_2x else 2240.0,
		"height": 2496.0 if is_2x else 1248.0,
		"bg_path": "",
		"items": []
	}
	var loaded_saved: bool = false
	var paths: Array[String] = [
		"%s/level_%d.json" % [LEVELS_RES_DIR, map_id],
		"%s/level_%d.json" % [LEVELS_USR_DIR, map_id],
	]
	for p in paths:
		if FileAccess.file_exists(p):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			if parsed is Dictionary:
				_level_data = parsed as Dictionary
				loaded_saved = true
				break
	if not loaded_saved and map_id >= 0 and map_id < NetworkManager.BASE_MAP_NAMES.size():
		var arena_script: GDScript = load("res://scripts/Arena.gd") as GDScript
		if arena_script != null:
			var builtin_data: Dictionary = arena_script.call("export_builtin_level_data", map_id) as Dictionary
			if not builtin_data.is_empty():
				_level_data = builtin_data
	if is_instance_valid(_map_name_edit):
		var def_name: String = NetworkManager.MAP_NAMES[map_id] if map_id < NetworkManager.MAP_NAMES.size() else ("Custom Map %d" % (map_id + 1))
		_map_name_edit.text = str(_level_data.get("name", def_name))
	_size_opt.selected = 1 if float(_level_data.get("width", 2240.0)) > 3000.0 else 0
	_sync_inspector()
	_canvas.fit_view()
	if is_instance_valid(_status_lbl):
		var cnt: int = (_level_data.get("items", []) as Array).size()
		_status_lbl.text = "Loaded %s (%d objects)" % [str(_level_data.get("name", "Map %d" % map_id)), cnt]


func _refresh_map_dropdown(select_id: int) -> void:
	if not is_instance_valid(_map_opt):
		return
	_map_opt.clear()
	for i in range(NetworkManager.MAP_NAMES.size()):
		_map_opt.add_item("%d: %s" % [i, NetworkManager.MAP_NAMES[i]], i)
	_map_opt.selected = clampi(select_id, 0, NetworkManager.MAP_NAMES.size() - 1)


func _create_new_map() -> void:
	var new_id: int = maxi(NetworkManager.BASE_MAP_NAMES.size(), NetworkManager.MAP_NAMES.size())
	var typed: String = _map_name_edit.text.strip_edges() if is_instance_valid(_map_name_edit) else ""
	var new_name: String = typed if (not typed.is_empty() and not (typed in NetworkManager.MAP_NAMES)) else ("Custom Map %d" % (new_id + 1))
	_current_map_id = new_id
	_selected_idx = -1
	_undo_stack.clear()
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = true
	var is_2x: bool = (_size_opt.selected == 1) if is_instance_valid(_size_opt) else false
	_level_data = {
		"map_id": new_id,
		"name": new_name,
		"width": 4480.0 if is_2x else 2240.0,
		"height": 2560.0 if is_2x else 1280.0,
		"bg_path": "",
		"items": []
	}
	if is_instance_valid(_map_name_edit):
		_map_name_edit.text = new_name
	_save_level()
	_refresh_map_dropdown(new_id)
	_sync_inspector()
	_canvas.fit_view()
	_status_lbl.text = "Created new map %d: %s" % [new_id, new_name]


func _save_level() -> void:
	if is_instance_valid(_map_name_edit):
		var nm: String = _map_name_edit.text.strip_edges()
		if not nm.is_empty():
			_level_data["name"] = nm
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(LEVELS_RES_DIR))
	DirAccess.make_dir_recursive_absolute(LEVELS_USR_DIR)
	var txt: String = JSON.stringify(_level_data, "\t")
	var res_p: String = "%s/level_%d.json" % [LEVELS_RES_DIR, _current_map_id]
	var usr_p: String = "%s/level_%d.json" % [LEVELS_USR_DIR, _current_map_id]
	var ok_res: bool = false
	var f_res := FileAccess.open(res_p, FileAccess.WRITE)
	if f_res != null:
		f_res.store_string(txt)
		f_res.close()
		ok_res = true
	var f_usr := FileAccess.open(usr_p, FileAccess.WRITE)
	if f_usr != null:
		f_usr.store_string(txt)
		f_usr.close()
	NetworkManager.reload_custom_maps()
	_refresh_map_dropdown(_current_map_id)
	_status_lbl.text = "Saved level_%d.json!" % _current_map_id if ok_res else "Saved to user://levels!"


func _clear_custom_level() -> void:
	_level_data["items"] = []
	_level_data["bg_path"] = ""
	_selected_idx = -1
	var res_p: String = ProjectSettings.globalize_path("%s/level_%d.json" % [LEVELS_RES_DIR, _current_map_id])
	var usr_p: String = ProjectSettings.globalize_path("%s/level_%d.json" % [LEVELS_USR_DIR, _current_map_id])
	if FileAccess.file_exists(res_p):
		DirAccess.remove_absolute(res_p)
	if FileAccess.file_exists(usr_p):
		DirAccess.remove_absolute(usr_p)
	NetworkManager.reload_custom_maps()
	var next_id: int = clampi(_current_map_id, 0, NetworkManager.MAP_NAMES.size() - 1)
	_refresh_map_dropdown(next_id)
	if next_id != _current_map_id:
		_load_level_for_map(next_id)
	else:
		_sync_inspector()
		_canvas.queue_redraw()
	_status_lbl.text = "Cleared custom layout for map %d" % _current_map_id


class _AssetDragRow extends HBoxContainer:
	var asset_path: String = ""
	var asset_name: String = ""
	var tex: Texture2D

	func _get_drag_data(_at_position: Vector2) -> Variant:
		var preview := TextureRect.new()
		preview.texture = tex
		preview.custom_minimum_size = Vector2(56, 56)
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		set_drag_preview(preview)
		return {"type": "level_asset", "path": asset_path}


class _LevelCanvasView extends Control:
	var owner_panel: LevelDesignerPanel
	var cam_offset: Vector2 = Vector2(40, 40)
	var cam_zoom: float = 0.42
	var snap_enabled: bool = false
	var show_colliders: bool = true

	var _drag_mode: String = "" # "pan", "move", "scale", "col_br"
	var _drag_start_mouse: Vector2 = Vector2.ZERO
	var _drag_start_val: Vector2 = Vector2.ZERO
	var _drag_start_scale: Vector2 = Vector2.ONE

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP

	func adjust_zoom(mult: float) -> void:
		var center := size * 0.5
		var before := (center - cam_offset) / cam_zoom
		cam_zoom = clampf(cam_zoom * mult, 0.14, 2.5)
		cam_offset = center - before * cam_zoom
		queue_redraw()

	func fit_view() -> void:
		if owner_panel == null:
			return
		var w: float = float(owner_panel._level_data.get("width", 2240.0))
		var h: float = float(owner_panel._level_data.get("height", 1280.0))
		var avail: Vector2 = size if size.x > 10.0 else Vector2(820, 560)
		cam_zoom = clampf(minf((avail.x - 40.0) / maxf(1.0, w), (avail.y - 40.0) / maxf(1.0, h)), 0.14, 1.5)
		cam_offset = (avail - Vector2(w, h) * cam_zoom) * 0.5
		queue_redraw()

	func get_view_center_world() -> Vector2:
		return (size * 0.5 - cam_offset) / cam_zoom

	func _to_world(screen_pos: Vector2) -> Vector2:
		return (screen_pos - cam_offset) / cam_zoom

	func _to_screen(world_pos: Vector2) -> Vector2:
		return cam_offset + world_pos * cam_zoom

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		return data is Dictionary and str((data as Dictionary).get("type", "")) == "level_asset"

	func _drop_data(at_position: Vector2, data: Variant) -> void:
		if owner_panel != null and data is Dictionary:
			var wp := _to_world(at_position)
			if snap_enabled:
				wp = Vector2(round(wp.x / 32.0) * 32.0, round(wp.y / 32.0) * 32.0)
			owner_panel.add_item_at(str((data as Dictionary)["path"]), wp)

	func _gui_input(event: InputEvent) -> void:
		if owner_panel == null:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
				adjust_zoom(1.12)
				return
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
				adjust_zoom(0.89)
				return
			if mb.button_index in [MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_RIGHT]:
				if mb.pressed:
					_drag_mode = "pan"
					_drag_start_mouse = mb.position
					_drag_start_val = cam_offset
				else:
					_drag_mode = ""
				return
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_handle_left_press(mb.position)
				else:
					_drag_mode = ""
		elif event is InputEventMouseMotion and not _drag_mode.is_empty():
			var mm := event as InputEventMouseMotion
			if _drag_mode == "pan":
				cam_offset = _drag_start_val + (mm.position - _drag_start_mouse)
				queue_redraw()
			elif owner_panel._selected_idx >= 0:
				var items: Array = owner_panel._level_data.get("items", []) as Array
				if owner_panel._selected_idx >= items.size():
					return
				var it: Dictionary = items[owner_panel._selected_idx] as Dictionary
				var wp := _to_world(mm.position)
				var sp := _to_world(_drag_start_mouse)
				var d := wp - sp
				if _drag_mode == "move":
					var nx := _drag_start_val.x + d.x
					var ny := _drag_start_val.y + d.y
					if snap_enabled:
						nx = round(nx / 32.0) * 32.0
						ny = round(ny / 32.0) * 32.0
					var half_sz: Vector2 = owner_panel.get_item_size(it) * 0.5
					var aw: float = float(owner_panel._level_data.get("width", 2240.0))
					var ah: float = float(owner_panel._level_data.get("height", 1280.0))
					var snap_thr: float = 14.0 / maxf(0.25, cam_zoom)
					if absf((nx - half_sz.x) - 0.0) <= snap_thr:
						nx = half_sz.x
					elif absf((nx + half_sz.x) - aw) <= snap_thr:
						nx = aw - half_sz.x
					if absf((ny - half_sz.y) - 0.0) <= snap_thr:
						ny = half_sz.y
					elif absf((ny + half_sz.y) - ah) <= snap_thr:
						ny = ah - half_sz.y
					for oi in range(items.size()):
						if oi == owner_panel._selected_idx:
							continue
						var oit: Dictionary = items[oi] as Dictionary
						var ohalf: Vector2 = owner_panel.get_item_size(oit) * 0.5
						var ox: float = float(oit.get("x", 0.0))
						var oy: float = float(oit.get("y", 0.0))
						if absf((nx - half_sz.x) - (ox + ohalf.x)) <= snap_thr:
							nx = ox + ohalf.x + half_sz.x
						elif absf((nx + half_sz.x) - (ox - ohalf.x)) <= snap_thr:
							nx = ox - ohalf.x - half_sz.x
						if absf(ny - oy) <= snap_thr * 0.65:
							ny = oy
						elif absf((ny - half_sz.y) - (oy + ohalf.y)) <= snap_thr:
							ny = oy + ohalf.y + half_sz.y
						elif absf((ny + half_sz.y) - (oy - ohalf.y)) <= snap_thr:
							ny = oy - ohalf.y - half_sz.y
					it["x"] = nx
					it["y"] = ny
				elif _drag_mode == "scale":
					var factor: float = clampf(1.0 + (d.x + d.y) * 0.005, 0.1, 8.0)
					it["sx"] = snappedf(_drag_start_scale.x * factor, 0.05)
					it["sy"] = snappedf(_drag_start_scale.y * factor, 0.05)
				elif _drag_mode == "col_br":
					it["col_w"] = maxf(16.0, snappedf(_drag_start_val.x + d.x * 2.0, 2.0))
					it["col_h"] = maxf(16.0, snappedf(_drag_start_val.y + d.y * 2.0, 2.0))
				owner_panel._sync_inspector()
				queue_redraw()

	func _handle_left_press(pos: Vector2) -> void:
		var items: Array = owner_panel._level_data.get("items", []) as Array
		var is_multi: bool = Input.is_key_pressed(KEY_SHIFT) or (is_instance_valid(owner_panel._multi_sel_chk) and owner_panel._multi_sel_chk.button_pressed)
		if not is_multi and owner_panel._selected_idx >= 0 and owner_panel._selected_idx < items.size():
			var sel: Dictionary = items[owner_panel._selected_idx] as Dictionary
			var sc_h := _get_scale_handle_screen(sel)
			if pos.distance_to(sc_h) <= 12.0:
				owner_panel._push_undo()
				_drag_mode = "scale"
				_drag_start_mouse = pos
				_drag_start_scale = Vector2(float(sel.get("sx", 1.0)), float(sel.get("sy", 1.0)))
				return
			if show_colliders and bool(sel.get("has_col", true)):
				var ch := _get_col_handle_screen(sel)
				if pos.distance_to(ch) <= 12.0:
					owner_panel._push_undo()
					_drag_mode = "col_br"
					_drag_start_mouse = pos
					_drag_start_val = Vector2(float(sel.get("col_w", 64.0)), float(sel.get("col_h", 64.0)))
					return

		var wp := _to_world(pos)
		var picked: int = -1
		for i in range(items.size() - 1, -1, -1):
			var it: Dictionary = items[i] as Dictionary
			var sz: Vector2 = owner_panel.get_item_size(it)
			var r := Rect2(Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0))) - sz * 0.5, sz)
			if r.has_point(wp):
				picked = i
				break

		if is_multi and picked >= 0:
			if picked in owner_panel._selected_indices:
				owner_panel._selected_indices.erase(picked)
				owner_panel._selected_idx = owner_panel._selected_indices[owner_panel._selected_indices.size() - 1] if not owner_panel._selected_indices.is_empty() else -1
			else:
				owner_panel._selected_indices.append(picked)
				owner_panel._selected_idx = picked
			owner_panel._sync_inspector()
			queue_redraw()
			return

		owner_panel._selected_idx = picked
		owner_panel._selected_indices.clear()
		if picked >= 0:
			owner_panel._selected_indices.append(picked)
		owner_panel._sync_inspector()
		if picked >= 0:
			owner_panel._push_undo()
			var it2: Dictionary = items[picked] as Dictionary
			_drag_mode = "move"
			_drag_start_mouse = pos
			_drag_start_val = Vector2(float(it2.get("x", 0.0)), float(it2.get("y", 0.0)))
		queue_redraw()

	func _get_scale_handle_screen(it: Dictionary) -> Vector2:
		var sz: Vector2 = owner_panel.get_item_size(it)
		return _to_screen(Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0))) + sz * 0.5)

	func _get_col_handle_screen(it: Dictionary) -> Vector2:
		var cx := float(it.get("x", 0.0)) + float(it.get("col_ox", 0.0)) + float(it.get("col_w", 64.0)) * 0.5
		var cy := float(it.get("y", 0.0)) + float(it.get("col_oy", 0.0)) + float(it.get("col_h", 64.0)) * 0.5
		return _to_screen(Vector2(cx, cy))

	func _draw() -> void:
		if owner_panel == null:
			return
		var w: float = float(owner_panel._level_data.get("width", 2240.0))
		var h: float = float(owner_panel._level_data.get("height", 1280.0))
		var tl := _to_screen(Vector2.ZERO)
		var br := _to_screen(Vector2(w, h))
		var arena_r := Rect2(tl, br - tl)
		draw_rect(arena_r, Color(0.06, 0.09, 0.14))

		var bgp: String = str(owner_panel._level_data.get("bg_path", ""))
		var bg_tex := owner_panel._get_tex(bgp)
		if bg_tex != null:
			draw_texture_rect(bg_tex, arena_r, false)

		if snap_enabled:
			var step_px: float = 64.0 * cam_zoom
			if step_px >= 10.0:
				var gx: float = tl.x
				while gx <= br.x:
					draw_line(Vector2(gx, tl.y), Vector2(gx, br.y), Color(1, 1, 1, 0.06), 1.0)
					gx += step_px
				var gy: float = tl.y
				while gy <= br.y:
					draw_line(Vector2(tl.x, gy), Vector2(br.x, gy), Color(1, 1, 1, 0.06), 1.0)
					gy += step_px

		draw_rect(arena_r, Color(0.95, 0.78, 0.28, 0.8), false, 2.0)

		var items: Array = owner_panel._level_data.get("items", []) as Array
		for i in range(items.size()):
			var it: Dictionary = items[i] as Dictionary
			var pos := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
			var sc := Vector2(float(it.get("sx", 1.0)), float(it.get("sy", 1.0)))
			var sz := owner_panel.get_item_size(it)
			var s_pos := _to_screen(pos)
			var s_sz := sz * cam_zoom
			if it.has("parts") and it["parts"] is Array:
				for raw_p in (it["parts"] as Array):
					var pt := raw_p as Dictionary
					var ptex := owner_panel._get_item_tex(pt)
					if ptex == null:
						continue
					var ppos := pos + Vector2(float(pt.get("dx", 0.0)) * sc.x, float(pt.get("dy", 0.0)) * sc.y)
					var psz := ptex.get_size() * Vector2(float(pt.get("sx", 1.0)) * sc.x, float(pt.get("sy", 1.0)) * sc.y) * cam_zoom
					draw_set_transform(_to_screen(ppos), deg_to_rad(float(pt.get("rot", 0.0)) + float(it.get("rot", 0.0))), Vector2(-1.0 if bool(pt.get("flip_h", false)) else 1.0, 1.0))
					draw_texture_rect(ptex, Rect2(-psz * 0.5, psz), bool(pt.get("tiled", false)))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			else:
				var tex := owner_panel._get_item_tex(it)
				draw_set_transform(s_pos, deg_to_rad(float(it.get("rot", 0.0))), Vector2(-1.0 if bool(it.get("flip_h", false)) else 1.0, 1.0))
				if tex != null:
					draw_texture_rect(tex, Rect2(-s_sz * 0.5, s_sz), bool(it.get("tiled", false)))
				else:
					draw_rect(Rect2(-s_sz * 0.5, s_sz), Color(0.5, 0.5, 0.6, 0.5))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			if show_colliders and bool(it.get("has_col", true)):
				var cw := float(it.get("col_w", 64.0)) * cam_zoom
				var ch := float(it.get("col_h", 64.0)) * cam_zoom
				var c_ctr := _to_screen(pos + Vector2(float(it.get("col_ox", 0.0)), float(it.get("col_oy", 0.0))))
				var cr := Rect2(c_ctr - Vector2(cw, ch) * 0.5, Vector2(cw, ch))
				draw_rect(cr, Color(0.25, 1.0, 0.45, 0.16))
				draw_rect(cr, Color(0.25, 1.0, 0.45, 0.88), false, 2.0)

			if i == owner_panel._selected_idx:
				var sr := Rect2(s_pos - s_sz * 0.5, s_sz)
				draw_rect(sr, Color(1.0, 0.88, 0.24), false, 2.0)
				draw_circle(_get_scale_handle_screen(it), 6.0, Color(0.32, 0.88, 1.0))
				if show_colliders and bool(it.get("has_col", true)):
					draw_circle(_get_col_handle_screen(it), 6.0, Color(0.32, 1.0, 0.48))
			elif i in owner_panel._selected_indices:
				var sr2 := Rect2(s_pos - s_sz * 0.5, s_sz)
				draw_rect(sr2, Color(0.35, 0.90, 1.0), false, 2.0)
