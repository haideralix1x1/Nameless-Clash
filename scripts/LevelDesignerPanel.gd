class_name LevelDesignerPanel
extends VBoxContainer

const LEVELS_RES_DIR := "res://assets/data/levels"
const LEVELS_SCENES_DIR := "res://scenes/levels"
const LEVELS_USR_DIR := "user://levels"
const DEFAULT_CURVE_STEPS: int = 10
const _AssetManagerPanel := preload("res://scripts/AssetManagerPanel.gd")
const MARKER_TYPES: Array[Dictionary] = [
	{"key": "spawn_points", "code": "S", "label": "Player Spawn (S)", "color": Color(0.95, 0.58, 0.14)},
	{"key": "health_spawns", "code": "HP", "label": "Health Crate (HP)", "color": Color(0.24, 0.96, 0.44)},
	{"key": "heal_stations", "code": "HS", "label": "Heal Station (HS)", "color": Color(0.14, 0.92, 0.68)},
	{"key": "treasure_spawns", "code": "T", "label": "Treasure Box (T)", "color": Color(1.0, 0.85, 0.2)},
	{"key": "weapon_spawns", "code": "W", "label": "Weapon Spawn (W)", "color": Color(0.32, 0.78, 1.0)},
	{"key": "throwable_spawns", "code": "TH", "label": "Throwable (TH)", "color": Color(0.75, 0.45, 1.0)},
	{"key": "bomb_spawns", "code": "B", "label": "Bomb Spawn (B)", "color": Color(1.0, 0.32, 0.28)},
	{"key": "fan_spawns", "code": "F", "label": "Wind Fan (F)", "color": Color(0.32, 1.0, 0.82)},
	{"key": "fan_toggles", "code": "FT", "label": "Fan Toggle (FT)", "color": Color(0.45, 0.96, 0.36)},
	{"key": "rocket_spawns", "code": "R", "label": "Rocket Launcher (R)", "color": Color(1.0, 0.52, 0.16)},
	{"key": "rocket_toggles", "code": "RT", "label": "Rocket Toggle (RT)", "color": Color(1.0, 0.24, 0.22)},
	{"key": "jump_pads", "code": "JP", "label": "Jump Pad (JP)", "color": Color(0.28, 0.86, 1.0)},
	{"key": "portal_spawns", "code": "P", "label": "Portal Pair (P)", "color": Color(0.84, 0.36, 1.0)},
]

var _map_opt: OptionButton
var _map_name_edit: LineEdit
var _size_opt: OptionButton
var _snap_chk: CheckBox
var _col_chk: CheckBox
var _player_ref_chk: CheckBox
var _draw_curve_btn: Button
var _add_poly_box_btn: Button
var _place_spawn_btn: Button
var _marker_type_opt: OptionButton
var _active_marker_key: String = "spawn_points"
var _show_curves_chk: CheckBox
var _status_lbl: Label

var _cat_opt: OptionButton
var _folder_opt: OptionButton
var _asset_folders: Array[String] = []
var _search_edit: LineEdit
var _asset_list_box: VBoxContainer
var _all_assets: Array[Dictionary] = []
var _tex_cache: Dictionary = {}
var _palette_drag_path: String = ""
var _palette_drag_start: Vector2 = Vector2.ZERO
var _palette_drag_active: bool = false
var _palette_drag_ghost: TextureRect = null

var _canvas: _LevelCanvasView

var _bg_lbl: Label
var _map_size_lbl: Label
var _entity_scale_spin: SpinBox
var _cam_zoom_spin: SpinBox

var _sel_lbl: Label
var _px_spin: SpinBox
var _py_spin: SpinBox
var _sx_spin: SpinBox
var _sy_spin: SpinBox
var _lock_scale_chk: CheckBox
var _rot_spin: SpinBox
var _z_spin: SpinBox
var _fliph_chk: CheckBox
var _flipv_chk: CheckBox

var _has_col_chk: CheckBox
var _oneway_chk: CheckBox
var _col_type_opt: OptionButton
var _box_col_box: VBoxContainer
var _curve_col_box: VBoxContainer
var _cox_spin: SpinBox
var _coy_spin: SpinBox
var _cw_spin: SpinBox
var _ch_spin: SpinBox
var _col_rad_spin: SpinBox
var _col_steps_spin: SpinBox
var _syncing_ui: bool = false
var _copied_collider: Dictionary = {}
var _copy_col_btn: Button
var _paste_col_btn: Button
var _paste_col_flip_btn: Button
var _merge_col_btn: Button

var _current_map_id: int = 0
var _level_data: Dictionary = {
	"map_id": 0,
	"width": 2240.0,
	"height": 1280.0,
	"entity_scale": 1.0,
	"camera_zoom_mult": 1.0,
	"bg_path": "",
	"spawn_points": [],
	"health_spawns": [],
	"heal_stations": [],
	"treasure_spawns": [],
	"weapon_spawns": [],
	"throwable_spawns": [],
	"bomb_spawns": [],
	"fan_spawns": [],
	"fan_toggles": [],
	"rocket_spawns": [],
	"rocket_toggles": [],
	"jump_pads": [],
	"portal_spawns": [],
	"items": []
}
var _selected_idx: int = -1
var _selected_indices: Array[int] = []
var _selected_markers: Array[Dictionary] = []
var _multi_sel_chk: CheckBox
var _attach_btn: Button
var _detach_btn: Button
var _undo_stack: Array[Dictionary] = []
var _undo_btn: Button
var _dup_btn: Button
var _del_btn: Button
var _del_spawn_btn: Button
var _spawn_counts_lbl: Label


# --- Static Curved Collider Geometry Helpers (shared with Arena runtime) ---

static func eval_curve_point(a: Vector2, b: Vector2, ctrl: Variant, t: float) -> Vector2:
	if ctrl is Array and (ctrl as Array).size() >= 2:
		var c := Vector2(float(ctrl[0]), float(ctrl[1]))
		var u: float = 1.0 - t
		return a * (u * u) + c * (2.0 * u * t) + b * (t * t)
	return a.lerp(b, t)


static func eval_curve_midpoint(a: Vector2, b: Vector2, ctrl: Variant) -> Vector2:
	return eval_curve_point(a, b, ctrl, 0.5)


static func ctrl_from_midpoint(a: Vector2, b: Vector2, mid: Vector2) -> Vector2:
	return mid * 2.0 - (a + b) * 0.5


static func _signed_poly_area(poly: PackedVector2Array) -> float:
	var n: int = poly.size()
	if n < 3:
		return 0.0
	var s: float = 0.0
	for i in range(n):
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % n]
		s += a.x * b.y - b.x * a.y
	return s * 0.5


static func _append_unique_poly_pt(out: PackedVector2Array, pt: Vector2, min_dist: float = 1.5) -> void:
	if out.is_empty() or out[out.size() - 1].distance_to(pt) >= min_dist:
		out.append(pt)


static func build_local_collider_polygon(it: Dictionary) -> PackedVector2Array:
	var ctype: String = str(it.get("col_type", "box"))
	if ctype == "curve":
		var raw_pts: Array = it.get("col_pts", []) as Array
		if raw_pts.size() < 3:
			ctype = "box"
		else:
			var pts: Array[Vector2] = []
			for rp in raw_pts:
				if rp is Array and (rp as Array).size() >= 2:
					pts.append(Vector2(float(rp[0]), float(rp[1])))
			if pts.size() < 3:
				ctype = "box"
			else:
				var curves: Array = it.get("col_curves", []) as Array
				var steps: int = clampi(int(it.get("col_curve_steps", DEFAULT_CURVE_STEPS)), 3, 24)
				var out := PackedVector2Array()
				var n: int = pts.size()
				for i in range(n):
					var a: Vector2 = pts[i]
					var b: Vector2 = pts[(i + 1) % n]
					var ctrl: Variant = curves[i] if i < curves.size() else null
					_append_unique_poly_pt(out, a)
					if ctrl is Array and (ctrl as Array).size() >= 2:
						for s in range(1, steps):
							var t: float = float(s) / float(steps)
							_append_unique_poly_pt(out, eval_curve_point(a, b, ctrl, t))
				if out.size() > 3 and out[out.size() - 1].distance_to(out[0]) < 1.5:
					out.remove_at(out.size() - 1)
				return out

	var cw: float = maxf(8.0, float(it.get("col_w", 64.0)))
	var ch: float = maxf(8.0, float(it.get("col_h", 64.0)))
	var cox: float = float(it.get("col_ox", 0.0))
	var coy: float = float(it.get("col_oy", 0.0))
	var hw: float = cw * 0.5
	var hh: float = ch * 0.5
	var rad: float = maxf(0.0, float(it.get("col_corner_radius", 0.0)))
	if rad <= 0.5:
		return PackedVector2Array([
			Vector2(cox - hw, coy - hh),
			Vector2(cox + hw, coy - hh),
			Vector2(cox + hw, coy + hh),
			Vector2(cox - hw, coy + hh),
		])

	var r: float = minf(rad, minf(hw, hh) * 0.96)
	var arc_steps: int = 6
	var out_box := PackedVector2Array()
	var corners: Array = [
		{"c": Vector2(cox - hw + r, coy - hh + r), "a0": PI, "a1": PI * 1.5},
		{"c": Vector2(cox + hw - r, coy - hh + r), "a0": -PI * 0.5, "a1": 0.0},
		{"c": Vector2(cox + hw - r, coy + hh - r), "a0": 0.0, "a1": PI * 0.5},
		{"c": Vector2(cox - hw + r, coy + hh - r), "a0": PI * 0.5, "a1": PI},
	]
	for cn in corners:
		var ctr: Vector2 = cn["c"] as Vector2
		var a0: float = float(cn["a0"])
		var a1: float = float(cn["a1"])
		for si in range(arc_steps + 1):
			var ang: float = lerpf(a0, a1, float(si) / float(arc_steps))
			_append_unique_poly_pt(out_box, ctr + Vector2(cos(ang), sin(ang)) * r)
	if out_box.size() > 3 and out_box[out_box.size() - 1].distance_to(out_box[0]) < 1.5:
		out_box.remove_at(out_box.size() - 1)
	return out_box


static func build_collider_polygon(it: Dictionary) -> PackedVector2Array:
	var local_poly: PackedVector2Array = build_local_collider_polygon(it)
	var pos := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
	var rot_rad: float = deg_to_rad(float(it.get("rot", 0.0)))
	var out := PackedVector2Array()
	for pt in local_poly:
		out.append(pos + (pt.rotated(rot_rad) if not is_zero_approx(rot_rad) else pt))
	return out


static func sanitize_solid_polygon(poly: PackedVector2Array) -> Array[PackedVector2Array]:
	var dedup := PackedVector2Array()
	for pt in poly:
		_append_unique_poly_pt(dedup, pt, 1.5)
	if dedup.size() >= 3 and dedup[dedup.size() - 1].distance_to(dedup[0]) < 1.5:
		dedup.remove_at(dedup.size() - 1)
	if dedup.size() < 3:
		return []

	var clean := PackedVector2Array()
	var n: int = dedup.size()
	for i in range(n):
		var prev: Vector2 = dedup[(i - 1 + n) % n]
		var cur: Vector2 = dedup[i]
		var nxt: Vector2 = dedup[(i + 1) % n]
		var v1: Vector2 = (cur - prev)
		var v2: Vector2 = (nxt - cur)
		if v1.length() < 0.5 or v2.length() < 0.5:
			continue
		if absf(v1.normalized().cross(v2.normalized())) < 0.004 and v1.dot(v2) > 0.0:
			continue
		clean.append(cur)
	if clean.size() < 3:
		clean = dedup
	if absf(_signed_poly_area(clean)) < 16.0:
		return []

	var pieces: Array[PackedVector2Array] = Geometry2D.decompose_polygon_in_convex(clean)
	var valid: Array[PackedVector2Array] = []
	for p in pieces:
		if p.size() >= 3 and absf(_signed_poly_area(p)) >= 4.0:
			valid.append(p)
	if valid.is_empty():
		var hull: PackedVector2Array = Geometry2D.convex_hull(clean)
		if hull.size() >= 3 and absf(_signed_poly_area(hull)) >= 16.0:
			valid.append(hull)
	return valid


func _ready() -> void:
	clip_contents = true
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 4)
	_scan_assets()
	_build_ui()
	_load_level_for_map(0)


func _is_text_focus_active() -> bool:
	var vp := get_viewport()
	if vp == null:
		return false
	var fo: Control = vp.gui_get_focus_owner()
	if fo == null:
		return false
	return fo is LineEdit or fo is TextEdit or fo is CodeEdit


func _get_effective_selected_indices() -> Array[int]:
	var items: Array = _level_data.get("items", []) as Array
	var out: Array[int] = []
	var seen: Dictionary = {}
	for raw_idx in _selected_indices:
		var idx: int = int(raw_idx)
		if idx >= 0 and idx < items.size() and not seen.has(idx):
			seen[idx] = true
			out.append(idx)
	if out.is_empty() and _selected_idx >= 0 and _selected_idx < items.size():
		out.append(_selected_idx)
	out.sort()
	return out


func _has_any_selection() -> bool:
	return not _get_effective_selected_indices().is_empty() or not _selected_markers.is_empty()


func begin_palette_drag(apath: String, tex: Texture2D, global_pos: Vector2) -> void:
	_palette_drag_path = apath
	_palette_drag_start = global_pos
	_palette_drag_active = false
	if is_instance_valid(_palette_drag_ghost):
		_palette_drag_ghost.queue_free()
		_palette_drag_ghost = null
	if tex != null:
		var g := TextureRect.new()
		g.texture = tex
		g.custom_minimum_size = Vector2(64, 64)
		g.size = Vector2(64, 64)
		g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		g.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.top_level = true
		g.z_index = 999
		g.modulate = Color(1, 1, 1, 0.85)
		g.visible = false
		add_child(g)
		_palette_drag_ghost = g


func _input(event: InputEvent) -> void:
	if _palette_drag_path.is_empty():
		return
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if not _palette_drag_active and mm.global_position.distance_to(_palette_drag_start) > 8.0:
			_palette_drag_active = true
			if is_instance_valid(_palette_drag_ghost):
				_palette_drag_ghost.visible = true
		if _palette_drag_active and is_instance_valid(_palette_drag_ghost):
			_palette_drag_ghost.position = mm.global_position - Vector2(32, 32)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			var dropped_path: String = _palette_drag_path
			var was_active: bool = _palette_drag_active
			_palette_drag_path = ""
			_palette_drag_active = false
			if is_instance_valid(_palette_drag_ghost):
				_palette_drag_ghost.queue_free()
				_palette_drag_ghost = null
			if was_active and is_instance_valid(_canvas) and _canvas.get_global_rect().has_point(mb.global_position):
				var local_p: Vector2 = mb.global_position - _canvas.global_position
				var wp: Vector2 = _canvas._to_world(local_p)
				if _canvas.snap_enabled:
					wp = Vector2(round(wp.x / 32.0) * 32.0, round(wp.y / 32.0) * 32.0)
				add_item_at(dropped_path, wp)
				get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo:
			var text_busy: bool = _is_text_focus_active()
			if not text_busy and ke.ctrl_pressed and ke.keycode == KEY_Z:
				_undo()
				get_viewport().set_input_as_handled()
				return
			elif _canvas.draw_curve_mode:
				if ke.keycode == KEY_ESCAPE:
					_cancel_draw_curve()
					get_viewport().set_input_as_handled()
					return
				elif ke.keycode == KEY_BACKSPACE:
					_canvas.pop_draft_curve_point()
					get_viewport().set_input_as_handled()
					return
				elif ke.keycode == KEY_ENTER or ke.keycode == KEY_KP_ENTER:
					_finish_draw_curve()
					get_viewport().set_input_as_handled()
					return
			elif not text_busy:
				if ke.keycode == KEY_DELETE or ke.keycode == KEY_BACKSPACE:
					if _has_any_selection():
						_delete_selected()
						get_viewport().set_input_as_handled()
						return
				elif ke.ctrl_pressed and ke.keycode == KEY_D:
					if _has_any_selection():
						_duplicate_selected()
						get_viewport().set_input_as_handled()
						return
				elif ke.ctrl_pressed and ke.keycode == KEY_A:
					_select_all()
					get_viewport().set_input_as_handled()
					return
				elif ke.keycode == KEY_ESCAPE:
					if _canvas.place_spawn_mode and is_instance_valid(_place_spawn_btn):
						_place_spawn_btn.button_pressed = false
					else:
						_selected_idx = -1
						_selected_indices.clear()
						_selected_markers.clear()
						_sync_inspector()
						_canvas.queue_redraw()
					get_viewport().set_input_as_handled()
					return
		if not ke.echo and (ke.keycode == KEY_CTRL or ke.keycode == KEY_META or ke.keycode == KEY_ALT):
			_canvas.queue_redraw()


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
	_selected_indices.clear()
	_selected_markers.clear()
	if _selected_idx >= 0:
		_selected_indices.append(_selected_idx)
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = _undo_stack.is_empty()
	_sync_inspector()
	_canvas.queue_redraw()

	_status_lbl.text = "Undid last action"


func _scan_assets() -> void:
	_all_assets.clear()
	_asset_folders.clear()
	_scan_dir_recursive("res://assets/tilemaps", "Objects")
	_scan_dir_recursive("res://assets/maps", "Backgrounds")
	_all_assets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a["name"]).naturalnocasecmp_to(str(b["name"])) < 0
	)
	var seen_f: Dictionary = {}
	for a in _all_assets:
		var fld: String = str(a.get("folder", ""))
		if not fld.is_empty() and not seen_f.has(fld):
			seen_f[fld] = true
			_asset_folders.append(fld)
	_asset_folders.sort_custom(func(x: String, y: String) -> bool:
		return x.naturalnocasecmp_to(y) < 0
	)
	_populate_folder_dropdown()


func _populate_folder_dropdown() -> void:
	if not is_instance_valid(_folder_opt):
		return
	var prev_folder: String = ""
	if _folder_opt.selected > 0 and (_folder_opt.selected - 1) < _asset_folders.size():
		prev_folder = str(_folder_opt.get_item_metadata(_folder_opt.selected))
	_folder_opt.clear()
	_folder_opt.add_item("All Folders (%d)" % _all_assets.size(), 0)
	_folder_opt.set_item_metadata(0, "")
	var counts: Dictionary = {}
	for a in _all_assets:
		var fld: String = str(a.get("folder", ""))
		counts[fld] = int(counts.get(fld, 0)) + 1
	var restore_idx: int = 0
	for i in range(_asset_folders.size()):
		var fld: String = _asset_folders[i]
		var idx: int = i + 1
		_folder_opt.add_item("%s (%d)" % [fld, int(counts.get(fld, 0))], idx)
		_folder_opt.set_item_metadata(idx, fld)
		if fld == prev_folder:
			restore_idx = idx
	_folder_opt.select(restore_idx)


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
					var full_low: String = full.to_lower()
					if not full_low.contains("/objects/") and (low.begins_with("bg") or full_low.contains("/bg") or full_low.contains("/maps")):
						cat = "Backgrounds"
					var folder_rel: String = dir_path
					if folder_rel.begins_with("res://assets/tilemaps/objects/"):
						folder_rel = folder_rel.trim_prefix("res://assets/tilemaps/objects/")
					elif folder_rel.begins_with("res://assets/tilemaps/"):
						folder_rel = folder_rel.trim_prefix("res://assets/tilemaps/")
					elif folder_rel.begins_with("res://assets/"):
						folder_rel = folder_rel.trim_prefix("res://assets/")
					_all_assets.append({
						"name": f.get_basename(),
						"path": full,
						"cat": cat,
						"folder": folder_rel,
					})
		f = da.get_next()
	da.list_dir_end()


func _get_tex(path: String) -> Texture2D:
	if path.is_empty():
		return null
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	if _AssetManagerPanel.runtime_replaced_paths.has(path):
		var abs_rep: String = ProjectSettings.globalize_path(path)
		if FileAccess.file_exists(abs_rep):
			var img_rep := Image.load_from_file(abs_rep)
			if img_rep != null and not img_rep.is_empty():
				var it_rep := ImageTexture.create_from_image(img_rep)
				_tex_cache[path] = it_rep
				return it_rep
	if ResourceLoader.exists(path):
		var t := load(path) as Texture2D
		if t != null:
			_tex_cache[path] = t
			return t
	var abs_p: String = ProjectSettings.globalize_path(path) if path.begins_with("res://") else path
	if FileAccess.file_exists(abs_p):
		var img := Image.load_from_file(abs_p)
		if img != null and not img.is_empty():
			var it := ImageTexture.create_from_image(img)
			_tex_cache[path] = it
			return it
	return null


func _get_item_tex(it: Dictionary) -> Texture2D:
	var p: String = str(it.get("path", ""))
	if p.is_empty():
		return null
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
	var top_panel := PanelContainer.new()
	top_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_panel.clip_contents = true
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0.08, 0.11, 0.16)
	tsb.set_content_margin_all(5)
	top_panel.add_theme_stylebox_override("panel", tsb)
	add_child(top_panel)

	var top_row := HFlowContainer.new()
	top_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_row.add_theme_constant_override("h_separation", 5)
	top_row.add_theme_constant_override("v_separation", 4)
	top_panel.add_child(top_row)

	var map_lbl := Label.new()
	map_lbl.text = "Map:"
	top_row.add_child(map_lbl)

	_map_opt = OptionButton.new()
	_map_opt.custom_minimum_size = Vector2(124, 28)
	_map_opt.fit_to_longest_item = false
	_map_opt.clip_text = true
	_map_opt.item_selected.connect(func(idx: int): _load_level_for_map(idx))
	top_row.add_child(_map_opt)
	_refresh_map_dropdown(0)

	_map_name_edit = LineEdit.new()
	_map_name_edit.placeholder_text = "Map Name..."
	_map_name_edit.custom_minimum_size = Vector2(104, 28)
	_map_name_edit.text_changed.connect(func(t: String):
		_level_data["name"] = t.strip_edges()
	)
	top_row.add_child(_map_name_edit)

	var new_map_btn := Button.new()
	new_map_btn.text = "+ New"
	new_map_btn.modulate = Color(0.45, 0.90, 1.0)
	new_map_btn.custom_minimum_size = Vector2(56, 28)
	new_map_btn.pressed.connect(_create_new_map)
	top_row.add_child(new_map_btn)

	_size_opt = OptionButton.new()
	_size_opt.custom_minimum_size = Vector2(124, 28)
	_size_opt.fit_to_longest_item = false
	_size_opt.clip_text = true
	_size_opt.add_item("1x (2240x1280)", 0)
	_size_opt.add_item("2x (4480x2560)", 1)
	_size_opt.add_item("Custom / BG Size", 2)
	_size_opt.item_selected.connect(func(idx: int):
		if _syncing_ui:
			return
		if idx == 0:
			_push_undo()
			_level_data["width"] = 2240.0
			_level_data["height"] = 1280.0
			_sync_inspector()
			_canvas.queue_redraw()
		elif idx == 1:
			_push_undo()
			_level_data["width"] = 4480.0
			_level_data["height"] = 2560.0
			_sync_inspector()
			_canvas.queue_redraw()
		else:
			_match_size_to_bg()
	)
	top_row.add_child(_size_opt)

	_draw_curve_btn = Button.new()
	_draw_curve_btn.text = "+ Polygon"
	_draw_curve_btn.toggle_mode = true
	_draw_curve_btn.modulate = Color(0.35, 0.96, 1.0)
	_draw_curve_btn.custom_minimum_size = Vector2(80, 28)
	_draw_curve_btn.tooltip_text = "Draw a Polygon 2D collider (click corners; click first point, double-click, right-click, or Enter to close)"
	_draw_curve_btn.toggled.connect(_on_draw_curve_toggled)
	top_row.add_child(_draw_curve_btn)

	_add_poly_box_btn = Button.new()
	_add_poly_box_btn.text = "+ Poly Box"
	_add_poly_box_btn.modulate = Color(0.32, 1.0, 0.56)
	_add_poly_box_btn.custom_minimum_size = Vector2(80, 28)
	_add_poly_box_btn.tooltip_text = "Drop a 4-point Polygon 2D collider at canvas center"
	_add_poly_box_btn.pressed.connect(create_poly_box_at_view_center)
	top_row.add_child(_add_poly_box_btn)

	_place_spawn_btn = Button.new()
	_place_spawn_btn.text = "+ Marker"
	_place_spawn_btn.toggle_mode = true
	_place_spawn_btn.modulate = Color(1.0, 0.72, 0.28)
	_place_spawn_btn.custom_minimum_size = Vector2(78, 28)
	_place_spawn_btn.tooltip_text = "Place selected spawn marker on canvas (Left-click place, Right-click delete)"
	_place_spawn_btn.toggled.connect(_on_place_spawn_toggled)
	top_row.add_child(_place_spawn_btn)

	_marker_type_opt = OptionButton.new()
	_marker_type_opt.custom_minimum_size = Vector2(174, 28)
	_marker_type_opt.tooltip_text = "Choose which spawn/interactable marker type + Marker places (also selectable/draggable in canvas)"
	for i in range(MARKER_TYPES.size()):
		_marker_type_opt.add_item(str(MARKER_TYPES[i].get("label", "")), i)
	_marker_type_opt.item_selected.connect(_on_marker_type_selected)
	top_row.add_child(_marker_type_opt)

	_snap_chk = CheckBox.new()
	_snap_chk.text = "Snap"
	_snap_chk.button_pressed = false
	_snap_chk.toggled.connect(func(on: bool): _canvas.snap_enabled = on; _canvas.queue_redraw())
	top_row.add_child(_snap_chk)

	_col_chk = CheckBox.new()
	_col_chk.text = "Cols"
	_col_chk.button_pressed = true
	_col_chk.toggled.connect(func(on: bool): _canvas.show_colliders = on; _canvas.queue_redraw())
	top_row.add_child(_col_chk)

	_player_ref_chk = CheckBox.new()
	_player_ref_chk.text = "Player"
	_player_ref_chk.button_pressed = true
	_player_ref_chk.toggled.connect(func(on: bool): _canvas.show_player_ref = on; _canvas.queue_redraw())
	top_row.add_child(_player_ref_chk)

	var z_out := Button.new()
	z_out.text = "-"
	z_out.custom_minimum_size = Vector2(28, 28)
	z_out.pressed.connect(func(): _canvas.adjust_zoom(0.8))
	top_row.add_child(z_out)

	var z_fit := Button.new()
	z_fit.text = "Fit"
	z_fit.custom_minimum_size = Vector2(36, 28)
	z_fit.pressed.connect(func(): _canvas.fit_view())
	top_row.add_child(z_fit)

	var z_in := Button.new()
	z_in.text = "+"
	z_in.custom_minimum_size = Vector2(28, 28)
	z_in.pressed.connect(func(): _canvas.adjust_zoom(1.25))
	top_row.add_child(z_in)

	_undo_btn = Button.new()
	_undo_btn.text = "Undo"
	_undo_btn.disabled = true
	_undo_btn.custom_minimum_size = Vector2(52, 28)
	_undo_btn.pressed.connect(_undo)
	top_row.add_child(_undo_btn)

	var save_btn := Button.new()
	save_btn.text = "Save"
	save_btn.modulate = Color(0.45, 1.0, 0.58)
	save_btn.custom_minimum_size = Vector2(56, 28)
	save_btn.pressed.connect(_save_level)
	top_row.add_child(save_btn)

	var clear_btn := Button.new()
	clear_btn.text = "Clear"
	clear_btn.modulate = Color(1.0, 0.45, 0.42)
	clear_btn.custom_minimum_size = Vector2(54, 28)
	clear_btn.pressed.connect(_clear_custom_level)
	top_row.add_child(clear_btn)

	# Main 3-Pane Split
	var split := HBoxContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.clip_contents = true
	split.add_theme_constant_override("separation", 4)
	add_child(split)

	# Left: Asset Browser
	var left_panel := PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(216, 0)
	left_panel.clip_contents = true
	var lsb := StyleBoxFlat.new()
	lsb.bg_color = Color(0.07, 0.09, 0.14)
	lsb.set_content_margin_all(6)
	left_panel.add_theme_stylebox_override("panel", lsb)
	split.add_child(left_panel)

	var left_v := VBoxContainer.new()
	left_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_v.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_v.clip_contents = true
	left_v.add_theme_constant_override("separation", 5)
	left_panel.add_child(left_v)

	var ab_hdr_row := HBoxContainer.new()
	ab_hdr_row.add_theme_constant_override("separation", 4)
	left_v.add_child(ab_hdr_row)

	var ab_hdr := Label.new()
	ab_hdr.text = "ASSETS & MAPS"
	ab_hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ab_hdr.clip_text = true
	ab_hdr.modulate = Color(1.0, 0.86, 0.35)
	ab_hdr_row.add_child(ab_hdr)

	var rescan_btn := Button.new()
	rescan_btn.text = "↻"
	rescan_btn.tooltip_text = "Rescan asset folders"
	rescan_btn.custom_minimum_size = Vector2(28, 24)
	rescan_btn.pressed.connect(func():
		_tex_cache.clear()
		_scan_assets()
		_refresh_asset_list()
	)
	ab_hdr_row.add_child(rescan_btn)

	_cat_opt = OptionButton.new()
	_cat_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cat_opt.fit_to_longest_item = false
	_cat_opt.clip_text = true
	_cat_opt.add_item("All Assets & Maps", 0)
	_cat_opt.add_item("Objects & Tiles", 1)
	_cat_opt.add_item("Maps & Backgrounds", 2)
	_cat_opt.item_selected.connect(func(_i: int): _refresh_asset_list())
	left_v.add_child(_cat_opt)

	_folder_opt = OptionButton.new()
	_folder_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_folder_opt.fit_to_longest_item = false
	_folder_opt.clip_text = true
	_folder_opt.item_selected.connect(func(_i: int): _refresh_asset_list())
	left_v.add_child(_folder_opt)
	_populate_folder_dropdown()

	_search_edit = LineEdit.new()
	_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_edit.placeholder_text = "Search assets..."
	_search_edit.text_changed.connect(func(_t: String): _refresh_asset_list())
	left_v.add_child(_search_edit)

	var a_scroll := ScrollContainer.new()
	a_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	a_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	a_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_v.add_child(a_scroll)

	_asset_list_box = VBoxContainer.new()
	_asset_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_asset_list_box.add_theme_constant_override("separation", 4)
	a_scroll.add_child(_asset_list_box)

	# Center: Interactive Level Canvas
	var canvas_frame := PanelContainer.new()
	canvas_frame.mouse_filter = Control.MOUSE_FILTER_PASS
	canvas_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_frame.clip_contents = true
	canvas_frame.custom_minimum_size = Vector2(180, 120)
	var csb := StyleBoxFlat.new()
	csb.bg_color = Color(0.03, 0.04, 0.07)
	csb.border_color = Color(0.24, 0.34, 0.50)
	csb.set_border_width_all(1)
	canvas_frame.add_theme_stylebox_override("panel", csb)
	split.add_child(canvas_frame)

	_canvas = _LevelCanvasView.new()
	_canvas.owner_panel = self
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.focus_mode = Control.FOCUS_CLICK
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.resized.connect(func():
		if not _canvas.user_moved_cam:
			_canvas.fit_view()
	)
	canvas_frame.add_child(_canvas)

	# Right: Inspector
	var right_panel := PanelContainer.new()
	right_panel.custom_minimum_size = Vector2(252, 0)
	right_panel.clip_contents = true
	right_panel.add_theme_stylebox_override("panel", lsb)
	split.add_child(right_panel)

	var r_scroll := ScrollContainer.new()
	r_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	r_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_panel.add_child(r_scroll)

	var rv := VBoxContainer.new()
	rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rv.add_theme_constant_override("separation", 5)
	r_scroll.add_child(rv)

	var bg_row := HBoxContainer.new()
	rv.add_child(bg_row)
	_bg_lbl = Label.new()
	_bg_lbl.text = "BG: Default"
	_bg_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bg_lbl.clip_text = true
	bg_row.add_child(_bg_lbl)
	var clr_bg := Button.new()
	clr_bg.text = "Clear"
	clr_bg.pressed.connect(func():
		_push_undo()
		_level_data["bg_path"] = ""
		_sync_inspector()
		_canvas.queue_redraw()
	)
	bg_row.add_child(clr_bg)

	var msz_row := HBoxContainer.new()
	rv.add_child(msz_row)
	_map_size_lbl = Label.new()
	_map_size_lbl.text = "Size: 2240 x 1280"
	_map_size_lbl.modulate = Color(0.78, 0.88, 1.0)
	_map_size_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_map_size_lbl.clip_text = true
	msz_row.add_child(_map_size_lbl)
	var match_bg_btn := Button.new()
	match_bg_btn.text = "Match"
	match_bg_btn.pressed.connect(_match_size_to_bg)
	msz_row.add_child(match_bg_btn)

	_entity_scale_spin = _add_spin_row(rv, "Entity Scale", 0.25, 1.50, 0.02, func(v: float):
		_level_data["entity_scale"] = snappedf(v, 0.02)
		_canvas.queue_redraw()
	)

	var cam_row := HBoxContainer.new()
	rv.add_child(cam_row)
	var cam_l := Label.new()
	cam_l.text = "Cam Zoom"
	cam_l.custom_minimum_size = Vector2(72, 0)
	cam_l.clip_text = true
	cam_row.add_child(cam_l)
	_cam_zoom_spin = SpinBox.new()
	_cam_zoom_spin.min_value = 0.50
	_cam_zoom_spin.max_value = 4.00
	_cam_zoom_spin.step = 0.05
	_cam_zoom_spin.custom_minimum_size = Vector2(64, 0)
	_cam_zoom_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cam_zoom_spin.value_changed.connect(func(v: float):
		if not _syncing_ui:
			_level_data["camera_zoom_mult"] = snappedf(v, 0.05)
	)
	cam_row.add_child(_cam_zoom_spin)
	var auto_z_btn := Button.new()
	auto_z_btn.text = "Auto"
	auto_z_btn.pressed.connect(func():
		_push_undo()
		var es: float = maxf(0.25, float(_level_data.get("entity_scale", 1.0)))
		var target_z: float = clampf(snappedf(1.05 / es, 0.05), 0.50, 4.00)
		_level_data["camera_zoom_mult"] = target_z
		_sync_inspector()
		_status_lbl.text = "Auto Cam Zoom -> %.2fx for Entity Scale %.2fx" % [target_z, es]
	)
	cam_row.add_child(auto_z_btn)

	rv.add_child(HSeparator.new())

	_sel_lbl = Label.new()
	_sel_lbl.text = "No item selected"
	_sel_lbl.modulate = Color(1.0, 0.86, 0.35)
	_sel_lbl.clip_text = true
	rv.add_child(_sel_lbl)

	_px_spin = _add_spin_row(rv, "Pos X", -2000.0, 8000.0, 1.0, func(v: float): _set_item_prop("x", v))
	_py_spin = _add_spin_row(rv, "Pos Y", -2000.0, 6000.0, 1.0, func(v: float): _set_item_prop("y", v))

	_lock_scale_chk = CheckBox.new()
	_lock_scale_chk.text = "Lock Uniform Scale"
	_lock_scale_chk.clip_text = true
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
	_fliph_chk.clip_text = true
	_fliph_chk.toggled.connect(func(on: bool): if not _syncing_ui: _set_item_prop("flip_h", on))
	rv.add_child(_fliph_chk)

	_flipv_chk = CheckBox.new()
	_flipv_chk.text = "Flip Vertical"
	_flipv_chk.clip_text = true
	_flipv_chk.toggled.connect(func(on: bool): if not _syncing_ui: _set_item_prop("flip_v", on))
	rv.add_child(_flipv_chk)

	rv.add_child(HSeparator.new())
	var col_hdr := Label.new()
	col_hdr.text = "COLLIDER (Polygon 2D)"
	col_hdr.clip_text = true
	col_hdr.modulate = Color(0.45, 1.0, 0.62)
	rv.add_child(col_hdr)

	_has_col_chk = CheckBox.new()
	_has_col_chk.text = "Has Solid Collider"
	_has_col_chk.clip_text = true
	_has_col_chk.toggled.connect(func(on: bool): _set_item_prop("has_col", on))
	rv.add_child(_has_col_chk)

	_oneway_chk = CheckBox.new()
	_oneway_chk.text = "One-Way Platform"
	_oneway_chk.clip_text = true
	_oneway_chk.toggled.connect(func(on: bool): _set_item_prop("col_oneway", on))
	rv.add_child(_oneway_chk)

	var ct_row := HBoxContainer.new()
	rv.add_child(ct_row)
	var ct_l := Label.new()
	ct_l.text = "Shape"
	ct_l.custom_minimum_size = Vector2(54, 0)
	ct_l.clip_text = true
	ct_row.add_child(ct_l)
	_col_type_opt = OptionButton.new()
	_col_type_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_col_type_opt.fit_to_longest_item = false
	_col_type_opt.clip_text = true
	_col_type_opt.add_item("Box (Rect / Rounded)", 0)
	_col_type_opt.add_item("Polygon 2D", 1)
	_col_type_opt.item_selected.connect(func(idx: int):
		if _syncing_ui:
			return
		if idx == 1:
			_convert_selected_box_to_curve()
		else:
			_convert_selected_curve_to_box()
	)
	ct_row.add_child(_col_type_opt)

	_box_col_box = VBoxContainer.new()
	_box_col_box.add_theme_constant_override("separation", 4)
	rv.add_child(_box_col_box)

	_cox_spin = _add_spin_row(_box_col_box, "Col Off X", -2000.0, 2000.0, 1.0, func(v: float): _set_item_prop("col_ox", v))
	_coy_spin = _add_spin_row(_box_col_box, "Col Off Y", -2000.0, 2000.0, 1.0, func(v: float): _set_item_prop("col_oy", v))
	_cw_spin = _add_spin_row(_box_col_box, "Col Width", 8.0, 4000.0, 2.0, func(v: float): _set_item_prop("col_w", v))
	_ch_spin = _add_spin_row(_box_col_box, "Col Height", 8.0, 4000.0, 2.0, func(v: float): _set_item_prop("col_h", v))
	_col_rad_spin = _add_spin_row(_box_col_box, "Corner Curve", 0.0, 240.0, 2.0, func(v: float): _set_item_prop("col_corner_radius", v))

	var fit_col_btn := Button.new()
	fit_col_btn.text = "Fit Collider to Sprite"
	fit_col_btn.clip_text = true
	fit_col_btn.pressed.connect(_fit_selected_collider)
	_box_col_box.add_child(fit_col_btn)

	var to_curve_btn := Button.new()
	to_curve_btn.text = "Edit Polygon 2D"
	to_curve_btn.clip_text = true
	to_curve_btn.modulate = Color(0.35, 0.96, 1.0)
	to_curve_btn.pressed.connect(_convert_selected_box_to_curve)
	_box_col_box.add_child(to_curve_btn)

	_curve_col_box = VBoxContainer.new()
	_curve_col_box.add_theme_constant_override("separation", 4)
	_curve_col_box.visible = false
	rv.add_child(_curve_col_box)

	_show_curves_chk = CheckBox.new()
	_show_curves_chk.text = "Curve Handles (Alt+Drag)"
	_show_curves_chk.clip_text = true
	_show_curves_chk.button_pressed = false
	_show_curves_chk.toggled.connect(func(on: bool):
		_canvas.show_curve_handles = on
		_canvas.queue_redraw()
	)
	_curve_col_box.add_child(_show_curves_chk)

	_col_steps_spin = _add_spin_row(_curve_col_box, "Curve Detail", 3.0, 24.0, 1.0, func(v: float): _set_item_prop("col_curve_steps", int(v)))

	var crv_r0 := HBoxContainer.new()
	crv_r0.add_theme_constant_override("separation", 6)
	_curve_col_box.add_child(crv_r0)
	var trace_btn := Button.new()
	trace_btn.text = "Auto-Trace"
	trace_btn.clip_text = true
	trace_btn.modulate = Color(0.42, 1.0, 0.62)
	trace_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	trace_btn.pressed.connect(_auto_trace_selected_polygon)
	crv_r0.add_child(trace_btn)

	var simp_btn := Button.new()
	simp_btn.text = "Simplify"
	simp_btn.clip_text = true
	simp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	simp_btn.pressed.connect(func(): _simplify_selected_polygon())
	crv_r0.add_child(simp_btn)

	var crv_r1 := HBoxContainer.new()
	crv_r1.add_theme_constant_override("separation", 6)
	_curve_col_box.add_child(crv_r1)
	var smooth_btn := Button.new()
	smooth_btn.text = "Auto-Smooth"
	smooth_btn.clip_text = true
	smooth_btn.modulate = Color(0.42, 0.96, 1.0)
	smooth_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	smooth_btn.pressed.connect(_curve_auto_smooth)
	crv_r1.add_child(smooth_btn)

	var flat_btn := Button.new()
	flat_btn.text = "Flatten"
	flat_btn.clip_text = true
	flat_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flat_btn.pressed.connect(_curve_flatten)
	crv_r1.add_child(flat_btn)

	var crv_r2 := HBoxContainer.new()
	crv_r2.add_theme_constant_override("separation", 6)
	_curve_col_box.add_child(crv_r2)
	var sub_btn := Button.new()
	sub_btn.text = "Subdivide"
	sub_btn.clip_text = true
	sub_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sub_btn.pressed.connect(_curve_subdivide)
	crv_r2.add_child(sub_btn)

	var add_pt_btn := Button.new()
	add_pt_btn.text = "+ Point"
	add_pt_btn.clip_text = true
	add_pt_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_pt_btn.pressed.connect(_curve_add_point_longest_edge)
	crv_r2.add_child(add_pt_btn)

	var curve_help := Label.new()
	curve_help.text = "Unity Polygon 2D Controls:\n• Hover & drag edge: insert vertex\n• Drag green dot: move vertex\n• Ctrl+Click / Right-Click dot: delete\n• Alt+Drag edge: bend curve\n• Drag inside: move whole collider"
	curve_help.add_theme_font_size_override("font_size", 11)
	curve_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	curve_help.custom_minimum_size = Vector2(0, 0)
	curve_help.modulate = Color(0.68, 0.92, 1.0)
	_curve_col_box.add_child(curve_help)

	var col_cp_row := HBoxContainer.new()
	col_cp_row.add_theme_constant_override("separation", 6)
	rv.add_child(col_cp_row)

	_copy_col_btn = Button.new()
	_copy_col_btn.text = "Copy Col"
	_copy_col_btn.clip_text = true
	_copy_col_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_copy_col_btn.modulate = Color(0.55, 0.90, 1.0)
	_copy_col_btn.tooltip_text = "Copy this object's collider shape & properties (Box or Polygon 2D)"
	_copy_col_btn.pressed.connect(_copy_selected_collider)
	col_cp_row.add_child(_copy_col_btn)

	_paste_col_btn = Button.new()
	_paste_col_btn.text = "Paste Col"
	_paste_col_btn.clip_text = true
	_paste_col_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_paste_col_btn.modulate = Color(0.45, 1.0, 0.62)
	_paste_col_btn.disabled = true
	_paste_col_btn.tooltip_text = "Paste copied collider onto selected object(s) (auto-matches scale & Flip H)"
	_paste_col_btn.pressed.connect(func(): _paste_collider_to_selected(false))
	col_cp_row.add_child(_paste_col_btn)

	_paste_col_flip_btn = Button.new()
	_paste_col_flip_btn.text = "Paste Flip"
	_paste_col_flip_btn.clip_text = true
	_paste_col_flip_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_paste_col_flip_btn.modulate = Color(1.0, 0.85, 0.38)
	_paste_col_flip_btn.disabled = true
	_paste_col_flip_btn.tooltip_text = "Paste copied collider horizontally mirrored"
	_paste_col_flip_btn.pressed.connect(func(): _paste_collider_to_selected(true))
	col_cp_row.add_child(_paste_col_flip_btn)

	_merge_col_btn = Button.new()
	_merge_col_btn.text = "1 Collider for Selected"
	_merge_col_btn.clip_text = true
	_merge_col_btn.modulate = Color(0.40, 1.0, 0.72)
	_merge_col_btn.disabled = true
	_merge_col_btn.tooltip_text = "Disable individual colliders on all selected objects and create 1 single combined collider spanning all of them"
	_merge_col_btn.pressed.connect(_create_single_collider_for_selected)
	rv.add_child(_merge_col_btn)

	rv.add_child(HSeparator.new())
	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 6)
	rv.add_child(act_row)

	_dup_btn = Button.new()
	_dup_btn.text = "Duplicate"
	_dup_btn.clip_text = true
	_dup_btn.tooltip_text = "Duplicate selected object(s) & spawn(s) (Ctrl+D)"
	_dup_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dup_btn.pressed.connect(_duplicate_selected)
	act_row.add_child(_dup_btn)

	_del_btn = Button.new()
	_del_btn.text = "Delete"
	_del_btn.clip_text = true
	_del_btn.tooltip_text = "Delete selected object(s) & spawn(s) (Delete key)"
	_del_btn.modulate = Color(1.0, 0.45, 0.42)
	_del_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_del_btn.pressed.connect(_delete_selected)
	act_row.add_child(_del_btn)

	var sel_all_btn := Button.new()
	sel_all_btn.text = "Select All (Ctrl+A)"
	sel_all_btn.clip_text = true
	sel_all_btn.tooltip_text = "Select all objects and spawn markers on this map (Ctrl+A)"
	sel_all_btn.modulate = Color(0.72, 0.90, 1.0)
	sel_all_btn.pressed.connect(_select_all)
	rv.add_child(sel_all_btn)

	_multi_sel_chk = CheckBox.new()
	_multi_sel_chk.text = "Multi-Select (Shift+Click)"
	_multi_sel_chk.clip_text = true
	rv.add_child(_multi_sel_chk)

	var grp_row := HBoxContainer.new()
	grp_row.add_theme_constant_override("separation", 6)
	rv.add_child(grp_row)

	_attach_btn = Button.new()
	_attach_btn.text = "Attach Selected"
	_attach_btn.clip_text = true
	_attach_btn.modulate = Color(0.45, 0.92, 1.0)
	_attach_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_attach_btn.disabled = true
	_attach_btn.pressed.connect(_attach_selected)
	grp_row.add_child(_attach_btn)

	_detach_btn = Button.new()
	_detach_btn.text = "Detach"
	_detach_btn.clip_text = true
	_detach_btn.modulate = Color(1.0, 0.80, 0.36)
	_detach_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detach_btn.disabled = true
	_detach_btn.pressed.connect(_detach_selected)
	grp_row.add_child(_detach_btn)

	rv.add_child(HSeparator.new())
	var sp_hdr := Label.new()
	sp_hdr.text = "SPAWN POINTS"
	sp_hdr.modulate = Color(1.0, 0.78, 0.34)
	rv.add_child(sp_hdr)

	var sp_row := HBoxContainer.new()
	sp_row.add_theme_constant_override("separation", 6)
	rv.add_child(sp_row)

	var add_spawn_btn := Button.new()
	add_spawn_btn.text = "+ Add Spawn"
	add_spawn_btn.clip_text = true
	add_spawn_btn.modulate = Color(0.45, 1.0, 0.62)
	add_spawn_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_spawn_btn.tooltip_text = "Add selected marker type (S/T/W/TH/B) at view center"
	add_spawn_btn.pressed.connect(func(): add_marker_at_view_center())
	sp_row.add_child(add_spawn_btn)

	_del_spawn_btn = Button.new()
	_del_spawn_btn.text = "Del Spawn"
	_del_spawn_btn.clip_text = true
	_del_spawn_btn.modulate = Color(1.0, 0.45, 0.42)
	_del_spawn_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_del_spawn_btn.disabled = true
	_del_spawn_btn.tooltip_text = "Delete selected spawn marker(s) (or right-click marker / press Delete)"
	_del_spawn_btn.pressed.connect(_delete_selected_markers)
	sp_row.add_child(_del_spawn_btn)

	_spawn_counts_lbl = Label.new()
	_spawn_counts_lbl.text = "S:0 HP:0 HS:0 W:0 B:0 T:0 TH:0\nF:0 FT:0 R:0 RT:0 JP:0 P:0"
	_spawn_counts_lbl.add_theme_font_size_override("font_size", 11)
	_spawn_counts_lbl.modulate = Color(0.76, 0.86, 0.96)
	_spawn_counts_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_spawn_counts_lbl.clip_text = false
	rv.add_child(_spawn_counts_lbl)

	var bot_bar := PanelContainer.new()
	bot_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bot_bar.clip_contents = true
	var bsb := StyleBoxFlat.new()
	bsb.bg_color = Color(0.06, 0.08, 0.12)
	bsb.set_content_margin_all(4)
	bot_bar.add_theme_stylebox_override("panel", bsb)
	add_child(bot_bar)

	_status_lbl = Label.new()
	_status_lbl.text = "Delete key: remove selected • Ctrl+D: duplicate selected • Ctrl+A: select all • Right-click marker: delete"
	_status_lbl.add_theme_font_size_override("font_size", 12)
	_status_lbl.modulate = Color(0.75, 0.88, 1.0)
	_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_lbl.clip_text = true
	bot_bar.add_child(_status_lbl)

	_refresh_asset_list()


func _add_spin_row(parent: Control, lbl_txt: String, min_v: float, max_v: float, step_v: float, cb: Callable) -> SpinBox:
	var hb := HBoxContainer.new()
	parent.add_child(hb)
	var l := Label.new()
	l.text = lbl_txt
	l.custom_minimum_size = Vector2(72, 0)
	l.clip_text = true
	hb.add_child(l)
	var sp := SpinBox.new()
	sp.min_value = min_v
	sp.max_value = max_v
	sp.step = step_v
	sp.custom_minimum_size = Vector2(64, 0)
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.value_changed.connect(func(val: float):
		if not _syncing_ui:
			cb.call(val)
	)
	hb.add_child(sp)
	UIStyle.attach_unity_drag_scrub(l, sp)
	return sp


func _on_draw_curve_toggled(on: bool) -> void:
	if on:
		if is_instance_valid(_place_spawn_btn) and _place_spawn_btn.button_pressed:
			_place_spawn_btn.set_pressed_no_signal(false)
			_canvas.place_spawn_mode = false
		_canvas.start_draw_curve()
		_status_lbl.text = "Polygon Draw: Click corners • Click start / Double-Click / Right-Click / Enter to close • Esc cancel"
	else:
		if _canvas.draft_curve_pts.size() >= 3:
			_finish_draw_curve()
		else:
			_canvas.cancel_draw_curve()
			_status_lbl.text = "Cancelled polygon draw"


func _on_place_spawn_toggled(on: bool) -> void:
	if on and is_instance_valid(_draw_curve_btn) and _draw_curve_btn.button_pressed:
		_draw_curve_btn.set_pressed_no_signal(false)
		_canvas.cancel_draw_curve()
	_canvas.place_spawn_mode = on
	_canvas.queue_redraw()
	if on:
		var m: Dictionary = get_marker_meta(_active_marker_key)
		_status_lbl.text = "%s Mode: Click to add • Drag to move • Right-click marker to remove" % str(m.get("label", "Marker"))
	else:
		_status_lbl.text = "Exited Marker mode"


func _on_marker_type_selected(idx: int) -> void:
	if idx < 0 or idx >= MARKER_TYPES.size():
		return
	_active_marker_key = str(MARKER_TYPES[idx].get("key", "spawn_points"))
	var m: Dictionary = get_marker_meta(_active_marker_key)
	if is_instance_valid(_place_spawn_btn):
		_place_spawn_btn.modulate = m.get("color", Color(1.0, 0.72, 0.28)) as Color
	if _canvas.place_spawn_mode and is_instance_valid(_status_lbl):
		_status_lbl.text = "%s Mode: Click to add • Drag to move • Right-click marker to remove" % str(m.get("label", "Marker"))


static func get_marker_meta(key: String) -> Dictionary:
	for m in MARKER_TYPES:
		if str(m.get("key", "")) == key:
			return m
	return MARKER_TYPES[0]


func is_marker_selected(key: String, idx: int) -> bool:
	for sel in _selected_markers:
		if str(sel.get("key", "")) == key and int(sel.get("idx", -1)) == idx:
			return true
	return false


func select_single_marker(key: String, idx: int) -> void:
	_selected_markers.clear()
	_selected_markers.append({"key": key, "idx": idx})


func toggle_marker_selected(key: String, idx: int) -> void:
	for i in range(_selected_markers.size()):
		var sel: Dictionary = _selected_markers[i]
		if str(sel.get("key", "")) == key and int(sel.get("idx", -1)) == idx:
			_selected_markers.remove_at(i)
			return
	_selected_markers.append({"key": key, "idx": idx})


func add_marker_selected(key: String, idx: int) -> void:
	if not is_marker_selected(key, idx):
		_selected_markers.append({"key": key, "idx": idx})


func _maybe_spawn_paired_toggle(add_key: String, wp: Vector2) -> void:
	if add_key != "fan_spawns" and add_key != "rocket_spawns":
		return
	var toggle_key: String = "fan_toggles" if add_key == "fan_spawns" else "rocket_toggles"
	var sp_arr: Array = _level_data.get(add_key, []) as Array
	var tg_arr: Array = (_level_data.get(toggle_key, []) as Array) if _level_data.get(toggle_key) is Array else []
	if tg_arr.size() >= sp_arr.size():
		return
	var mw: float = maxf(640.0, float(_level_data.get("width", 2240.0)))
	var es: float = clampf(float(_level_data.get("entity_scale", 1.0)), 0.35, 3.0)
	var tx: float = clampf(wp.x - 80.0 * es, 32.0, mw - 32.0)
	tg_arr.append([snappedf(tx, 0.5), snappedf(wp.y, 0.5)])
	_level_data[toggle_key] = tg_arr


func add_marker_at_view_center(marker_key: String = "") -> int:
	var add_key: String = marker_key if not marker_key.is_empty() else _active_marker_key
	var mw: float = maxf(640.0, float(_level_data.get("width", 2240.0)))
	var mh: float = maxf(360.0, float(_level_data.get("height", 1280.0)))
	var wp := Vector2(mw * 0.5, mh * 0.5)
	if is_instance_valid(_canvas) and _canvas.size.x > 16.0 and _canvas.size.y > 16.0:
		wp = _canvas._to_world(_canvas.size * 0.5)
	wp.x = clampf(wp.x, 32.0, mw - 32.0)
	wp.y = clampf(wp.y, 32.0, mh - 32.0)
	if is_instance_valid(_canvas) and _canvas.snap_enabled:
		wp = Vector2(round(wp.x / 16.0) * 16.0, round(wp.y / 16.0) * 16.0)
	_push_undo()
	var sp_arr: Array = (_level_data.get(add_key, []) as Array) if _level_data.get(add_key) is Array else []
	sp_arr.append([snappedf(wp.x, 0.5), snappedf(wp.y, 0.5)])
	_level_data[add_key] = sp_arr
	_maybe_spawn_paired_toggle(add_key, wp)
	_selected_idx = -1
	_selected_indices.clear()
	select_single_marker(add_key, sp_arr.size() - 1)
	_sync_inspector()
	if is_instance_valid(_canvas):
		_canvas.queue_redraw()
	var meta: Dictionary = get_marker_meta(add_key)
	_status_lbl.text = "Added %s %s%d at (%d, %d)" % [str(meta.get("label", "Marker")), str(meta.get("code", "M")), sp_arr.size(), int(wp.x), int(wp.y)]
	return sp_arr.size() - 1


func _delete_selected_markers() -> void:
	if _selected_markers.is_empty():
		return
	_push_undo()
	var grouped: Dictionary = {}
	for sel in _selected_markers:
		var k: String = str(sel.get("key", ""))
		var mi: int = int(sel.get("idx", -1))
		if k.is_empty() or mi < 0:
			continue
		if not grouped.has(k):
			grouped[k] = []
		var arr := grouped[k] as Array
		if not (mi in arr):
			arr.append(mi)
	var removed_cnt: int = 0
	for k in grouped.keys():
		var sp_arr: Array = _level_data.get(k, []) as Array
		var idxs := grouped[k] as Array
		idxs.sort()
		idxs.reverse()
		for mi in idxs:
			if int(mi) >= 0 and int(mi) < sp_arr.size():
				sp_arr.remove_at(int(mi))
				removed_cnt += 1
		_level_data[k] = sp_arr
	_selected_markers.clear()
	_sync_inspector()
	if is_instance_valid(_canvas):
		_canvas.queue_redraw()
	_status_lbl.text = "Deleted %d spawn marker(s)" % removed_cnt


func ensure_default_marker_spawns() -> void:
	var w: float = maxf(640.0, float(_level_data.get("width", 2240.0)))
	var h: float = maxf(360.0, float(_level_data.get("height", 1280.0)))
	var es: float = clampf(float(_level_data.get("entity_scale", 1.0)), 0.35, 3.0)
	var mid: int = int(_level_data.get("map_id", _current_map_id))
	if not _level_data.has("treasure_spawns"):
		var ty: float = h * 0.11 if mid == 1 else h * 0.52
		_level_data["treasure_spawns"] = [[snappedf(w * 0.50, 0.5), snappedf(ty, 0.5)]]
	if not _level_data.has("weapon_spawns"):
		var ws: Array = []
		var sp_arr: Array = _level_data.get("spawn_points", []) as Array
		if sp_arr.is_empty():
			ws = [
				[snappedf(w * 0.25, 0.5), snappedf(h * 0.65, 0.5)],
				[snappedf(w * 0.75, 0.5), snappedf(h * 0.65, 0.5)],
			]
		else:
			for i in range(sp_arr.size()):
				var sp: Variant = sp_arr[i]
				if sp is Array and (sp as Array).size() >= 2:
					var dx: float = (180.0 if (i % 2 == 0) else -180.0) * es
					var wx: float = clampf(float(sp[0]) + dx, 80.0 * es, w - 80.0 * es)
					ws.append([snappedf(wx, 0.5), snappedf(float(sp[1]), 0.5)])
		_level_data["weapon_spawns"] = ws
	if not _level_data.has("throwable_spawns"):
		_level_data["throwable_spawns"] = [
			[snappedf(w * 0.50, 0.5), snappedf(h - 120.0 * es, 0.5)],
			[snappedf(w * 0.14, 0.5), snappedf(h * 0.72, 0.5)],
			[snappedf(w * 0.86, 0.5), snappedf(h * 0.72, 0.5)],
			[snappedf(w * 0.22, 0.5), snappedf(h * 0.30, 0.5)],
			[snappedf(w * 0.78, 0.5), snappedf(h * 0.30, 0.5)],
			[snappedf(w * 0.38, 0.5), snappedf(h * 0.52, 0.5)],
			[snappedf(w * 0.62, 0.5), snappedf(h * 0.52, 0.5)],
		]
	if not _level_data.has("bomb_spawns"):
		_level_data["bomb_spawns"] = [
			[snappedf(w * 0.28, 0.5), snappedf(h * 0.72, 0.5)],
			[snappedf(w * 0.50, 0.5), snappedf(h * 0.72, 0.5)],
			[snappedf(w * 0.72, 0.5), snappedf(h * 0.72, 0.5)],
		]
	if not _level_data.has("health_spawns"):
		_level_data["health_spawns"] = [
			[snappedf(w * 0.50, 0.5), snappedf(h * 0.52, 0.5)],
			[snappedf(w * 0.50, 0.5), snappedf(h * 0.20, 0.5)],
		]
	if not _level_data.has("heal_stations"):
		var hy: float = h * 0.52 if mid == 1 else (h * 0.78 if mid == 5 else (h * 0.48 if mid == 6 else (h * 0.86 if (mid == 3 or mid == 4) else h * 0.76)))
		var hx: float = w * 0.54 if mid == 6 else w * 0.50
		_level_data["heal_stations"] = [[snappedf(hx, 0.5), snappedf(hy, 0.5)]]
	if not _level_data.has("fan_spawns"):
		if mid == 0:
			_level_data["fan_spawns"] = [
				[snappedf(w * 0.143, 0.5), snappedf(h * 0.95, 0.5)],
				[snappedf(w * 0.799, 0.5), snappedf(h * 0.95, 0.5)],
			]
		else:
			_level_data["fan_spawns"] = []
	if not _level_data.has("fan_toggles"):
		if mid == 0:
			_level_data["fan_toggles"] = [
				[snappedf(w * 0.114, 0.5), snappedf(h * 0.95, 0.5)],
				[snappedf(w * 0.833, 0.5), snappedf(h * 0.95, 0.5)],
			]
		else:
			_level_data["fan_toggles"] = []
	if not _level_data.has("rocket_spawns"):
		if mid == 3:
			_level_data["rocket_spawns"] = [
				[snappedf(w * 0.147, 0.5), snappedf(h * 0.605, 0.5)],
				[snappedf(w * 0.846, 0.5), snappedf(h * 0.250, 0.5)],
			]
		else:
			_level_data["rocket_spawns"] = []
	if not _level_data.has("rocket_toggles"):
		if mid == 3:
			_level_data["rocket_toggles"] = [
				[snappedf(w * 0.107, 0.5), snappedf(h * 0.605, 0.5)],
				[snappedf(w * 0.879, 0.5), snappedf(h * 0.250, 0.5)],
			]
		else:
			_level_data["rocket_toggles"] = []
	if not _level_data.has("jump_pads"):
		if mid == 2:
			_level_data["jump_pads"] = [
				[snappedf(w * 0.24, 0.5), snappedf(h * 0.80, 0.5)],
				[snappedf(w * 0.76, 0.5), snappedf(h * 0.80, 0.5)],
			]
		elif mid == 3:
			_level_data["jump_pads"] = [
				[snappedf(w * 0.23, 0.5), snappedf(h * 0.78, 0.5)],
				[snappedf(w * 0.77, 0.5), snappedf(h * 0.78, 0.5)],
			]
		elif mid == 4 or mid == 6:
			_level_data["jump_pads"] = [
				[snappedf(w * 0.22, 0.5), snappedf(h * 0.80, 0.5)],
				[snappedf(w * 0.78, 0.5), snappedf(h * 0.80, 0.5)],
			]
		elif mid == 5:
			_level_data["jump_pads"] = [
				[snappedf(w * 0.14, 0.5), snappedf(h * 0.78, 0.5)],
				[snappedf(w * 0.86, 0.5), snappedf(h * 0.78, 0.5)],
			]
		elif mid >= 7:
			_level_data["jump_pads"] = [
				[snappedf(w * 0.24, 0.5), snappedf(h * 0.78, 0.5)],
				[snappedf(w * 0.76, 0.5), snappedf(h * 0.78, 0.5)],
			]
		else:
			_level_data["jump_pads"] = []
	if not _level_data.has("portal_spawns"):
		if mid == 1:
			_level_data["portal_spawns"] = [
				[snappedf(w * 0.12, 0.5), snappedf(h * 0.46, 0.5)],
				[snappedf(w * 0.88, 0.5), snappedf(h * 0.46, 0.5)],
			]
		elif mid == 2:
			_level_data["portal_spawns"] = [
				[snappedf(w * 0.085, 0.5), snappedf(h * 0.84, 0.5)],
				[snappedf(w * 0.915, 0.5), snappedf(h * 0.84, 0.5)],
				[snappedf(w * 0.237, 0.5), snappedf(h * 0.575, 0.5)],
				[snappedf(w * 0.763, 0.5), snappedf(h * 0.575, 0.5)],
			]
		elif mid == 3:
			_level_data["portal_spawns"] = [
				[snappedf(w * 0.08, 0.5), snappedf(h * 0.36, 0.5)],
				[snappedf(w * 0.92, 0.5), snappedf(h * 0.36, 0.5)],
			]
		elif mid == 5:
			_level_data["portal_spawns"] = [
				[snappedf(w * 0.26, 0.5), snappedf(h * 0.35, 0.5)],
				[snappedf(w * 0.74, 0.5), snappedf(h * 0.35, 0.5)],
			]
		else:
			_level_data["portal_spawns"] = []


func _cancel_draw_curve() -> void:
	_canvas.cancel_draw_curve()
	if is_instance_valid(_draw_curve_btn):
		_draw_curve_btn.set_pressed_no_signal(false)
	_status_lbl.text = "Cancelled curve draw"


func _finish_draw_curve() -> void:
	var pts: Array[Vector2] = _canvas.draft_curve_pts.duplicate()
	_canvas.cancel_draw_curve()
	if is_instance_valid(_draw_curve_btn):
		_draw_curve_btn.set_pressed_no_signal(false)
	if pts.size() < 3:
		_status_lbl.text = "Need at least 3 vertices for a curved collider"
		return
	create_curve_collider_item(pts)


func create_curve_collider_item(world_pts: Array[Vector2], oneway: bool = false, smooth: bool = false) -> int:
	if world_pts.size() < 3:
		return -1
	_push_undo()
	var ctr := Vector2.ZERO
	for p in world_pts:
		ctr += p
	ctr /= float(world_pts.size())
	ctr = Vector2(round(ctr.x), round(ctr.y))
	var local_pts: Array = []
	var curves: Array = []
	for p in world_pts:
		var lp: Vector2 = p - ctr
		local_pts.append([snappedf(lp.x, 0.5), snappedf(lp.y, 0.5)])
		curves.append(null)
	var items: Array = _level_data.get("items", []) as Array
	var curve_num: int = items.size() + 1
	var it: Dictionary = {
		"name": "CurveCollider_%d" % curve_num,
		"path": "",
		"is_collider_only": true,
		"x": ctr.x,
		"y": ctr.y,
		"sx": 1.0,
		"sy": 1.0,
		"rot": 0.0,
		"z": 0,
		"flip_h": false,
		"flip_v": false,
		"has_col": true,
		"col_oneway": oneway,
		"col_type": "curve",
		"col_pts": local_pts,
		"col_curves": curves,
		"col_curve_steps": DEFAULT_CURVE_STEPS,
	}
	if smooth:
		_apply_auto_smooth_to_item(it)
	items.append(it)
	_level_data["items"] = items
	_selected_idx = items.size() - 1
	_selected_indices = [_selected_idx]
	_sync_inspector()
	_canvas.queue_redraw()

	_status_lbl.text = "Created Polygon 2D #%d (%d vertices)" % [_selected_idx + 1, world_pts.size()]
	return _selected_idx


func create_poly_box_at_view_center() -> int:
	if is_instance_valid(_draw_curve_btn) and _draw_curve_btn.button_pressed:
		_draw_curve_btn.set_pressed_no_signal(false)
		_canvas.cancel_draw_curve()
	if is_instance_valid(_place_spawn_btn) and _place_spawn_btn.button_pressed:
		_place_spawn_btn.set_pressed_no_signal(false)
		_canvas.place_spawn_mode = false
	var w: float = float(_level_data.get("width", 2240.0))
	var h: float = float(_level_data.get("height", 1280.0))
	var ctr: Vector2 = _canvas.get_view_center_world()
	ctr.x = clampf(ctr.x, 64.0, maxf(128.0, w - 64.0))
	ctr.y = clampf(ctr.y, 64.0, maxf(128.0, h - 64.0))
	var es: float = clampf(float(_level_data.get("entity_scale", 1.0)), 0.25, 1.50)
	var hw: float = round(90.0 * maxf(0.55, es))
	var hh: float = round(56.0 * maxf(0.55, es))
	var pts: Array[Vector2] = [
		ctr + Vector2(-hw, -hh),
		ctr + Vector2(hw, -hh),
		ctr + Vector2(hw, hh),
		ctr + Vector2(-hw, hh),
	]
	var idx: int = create_curve_collider_item(pts, false, false)
	if idx >= 0:
		_status_lbl.text = "Created Polygon 2D #%d — drag any edge to insert & pull vertices!" % (idx + 1)
	return idx


func delete_polygon_vertex(vtx_idx: int) -> bool:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return false
	var it: Dictionary = items[_selected_idx] as Dictionary
	if str(it.get("col_type", "box")) != "curve":
		return false
	var raw_pts: Array = it.get("col_pts", []) as Array
	var curves: Array = it.get("col_curves", []) as Array
	var n: int = raw_pts.size()
	if vtx_idx < 0 or vtx_idx >= n:
		return false
	if n <= 3:
		_status_lbl.text = "Polygon needs at least 3 vertices"
		return false
	_push_undo()
	raw_pts.remove_at(vtx_idx)
	if vtx_idx < curves.size():
		curves.remove_at(vtx_idx)
	var prev_e: int = (vtx_idx - 1 + raw_pts.size()) % raw_pts.size()
	if prev_e >= 0 and prev_e < curves.size():
		curves[prev_e] = null
	it["col_pts"] = raw_pts
	it["col_curves"] = curves
	_canvas._hover_vtx_idx = -1
	_canvas._hover_edge_idx = -1
	_canvas._hover_curve_mid_idx = -1
	_sync_inspector()
	_canvas.queue_redraw()

	_status_lbl.text = "Deleted vertex (%d remaining)" % raw_pts.size()
	return true


func _match_size_to_bg() -> void:
	var bgp: String = str(_level_data.get("bg_path", ""))
	if bgp.is_empty():
		return
	var tex := _get_tex(bgp)
	if tex == null:
		return
	var tsz: Vector2 = tex.get_size()
	if tsz.x < 64.0 or tsz.y < 64.0:
		return
	_push_undo()
	_level_data["width"] = tsz.x
	_level_data["height"] = tsz.y
	_sync_inspector()
	_canvas.fit_view()
	_status_lbl.text = "Matched map dimensions to BG (%dx%d)" % [int(tsz.x), int(tsz.y)]


func _convert_selected_box_to_curve() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if str(it.get("col_type", "box")) == "curve" and (it.get("col_pts", []) as Array).size() >= 3:
		_sync_inspector()
		_canvas.queue_redraw()
		return
	_push_undo()
	var cw: float = maxf(8.0, float(it.get("col_w", 64.0)))
	var ch: float = maxf(8.0, float(it.get("col_h", 64.0)))
	var cox: float = float(it.get("col_ox", 0.0))
	var coy: float = float(it.get("col_oy", 0.0))
	var hw: float = cw * 0.5
	var hh: float = ch * 0.5
	var rad: float = clampf(float(it.get("col_corner_radius", 0.0)), 0.0, minf(hw, hh) * 0.96)
	var pts: Array = []
	var curves: Array = []
	if rad > 2.0:
		pts = [
			[cox - hw + rad, coy - hh],
			[cox + hw - rad, coy - hh],
			[cox + hw, coy - hh + rad],
			[cox + hw, coy + hh - rad],
			[cox + hw - rad, coy + hh],
			[cox - hw + rad, coy + hh],
			[cox - hw, coy + hh - rad],
			[cox - hw, coy - hh + rad],
		]
		curves = [
			null,
			[cox + hw, coy - hh],
			null,
			[cox + hw, coy + hh],
			null,
			[cox - hw, coy + hh],
			null,
			[cox - hw, coy - hh],
		]
	else:
		pts = [
			[cox - hw, coy - hh],
			[cox + hw, coy - hh],
			[cox + hw, coy + hh],
			[cox - hw, coy + hh],
		]
		curves = [null, null, null, null]
	it["col_type"] = "curve"
	it["col_pts"] = pts
	it["col_curves"] = curves
	if not it.has("col_curve_steps"):
		it["col_curve_steps"] = DEFAULT_CURVE_STEPS
	items[_selected_idx] = it
	_sync_inspector()
	_canvas.queue_redraw()

	_status_lbl.text = "Converted to Polygon 2D — drag any edge to insert vertex • Ctrl+Click dot to delete"


func _convert_selected_curve_to_box() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if str(it.get("col_type", "box")) == "box":
		_sync_inspector()
		_canvas.queue_redraw()
		return
	_push_undo()
	var poly: PackedVector2Array = build_local_collider_polygon(it)
	if poly.size() >= 3:
		var min_v := Vector2(INF, INF)
		var max_v := Vector2(-INF, -INF)
		for pt in poly:
			min_v.x = minf(min_v.x, pt.x)
			min_v.y = minf(min_v.y, pt.y)
			max_v.x = maxf(max_v.x, pt.x)
			max_v.y = maxf(max_v.y, pt.y)
		var c := (min_v + max_v) * 0.5
		it["col_ox"] = snappedf(c.x, 0.5)
		it["col_oy"] = snappedf(c.y, 0.5)
		it["col_w"] = maxf(16.0, snappedf(max_v.x - min_v.x, 1.0))
		it["col_h"] = maxf(16.0, snappedf(max_v.y - min_v.y, 1.0))
	it["col_type"] = "box"
	items[_selected_idx] = it
	_sync_inspector()
	_canvas.queue_redraw()



static func _apply_auto_smooth_to_item(it: Dictionary) -> void:
	var raw_pts: Array = it.get("col_pts", []) as Array
	var n: int = raw_pts.size()
	if n < 3:
		return
	var pts: Array[Vector2] = []
	for rp in raw_pts:
		pts.append(Vector2(float(rp[0]), float(rp[1])))
	var curves: Array = []
	for i in range(n):
		var j: int = (i + 1) % n
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[j]
		var chord: Vector2 = b - a
		var L: float = chord.length()
		if L < 8.0:
			curves.append(null)
			continue
		var prev_p: Vector2 = pts[(i - 1 + n) % n]
		var next_p: Vector2 = pts[(j + 1) % n]
		var va: Vector2 = b - prev_p
		var vb: Vector2 = next_p - a
		if va.length_squared() < 1.0 or vb.length_squared() < 1.0:
			curves.append(null)
			continue
		var t_a: Vector2 = va.normalized()
		var t_b: Vector2 = vb.normalized()
		var offset: Vector2 = (t_a - t_b) * (L * 0.14)
		var max_off: float = L * 0.35
		if offset.length() > max_off:
			offset = offset.normalized() * max_off
		if offset.length() < 1.5:
			curves.append(null)
		else:
			var mid_target: Vector2 = (a + b) * 0.5 + offset
			var ctrl: Vector2 = ctrl_from_midpoint(a, b, mid_target)
			curves.append([snappedf(ctrl.x, 0.5), snappedf(ctrl.y, 0.5)])
	it["col_curves"] = curves


func _curve_auto_smooth() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if str(it.get("col_type", "box")) != "curve":
		return
	_push_undo()
	_apply_auto_smooth_to_item(it)
	_canvas.queue_redraw()
	_status_lbl.text = "Auto-smoothed curve handles"


func _curve_flatten() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if str(it.get("col_type", "box")) != "curve":
		return
	_push_undo()
	var n: int = (it.get("col_pts", []) as Array).size()
	var curves: Array = []
	for _i in range(n):
		curves.append(null)
	it["col_curves"] = curves
	_canvas.queue_redraw()
	_status_lbl.text = "Flattened all edges to straight lines"


func _curve_subdivide() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if str(it.get("col_type", "box")) != "curve":
		return
	var raw_pts: Array = it.get("col_pts", []) as Array
	var n: int = raw_pts.size()
	if n < 3 or n >= 48:
		return
	_push_undo()
	var curves: Array = it.get("col_curves", []) as Array
	var new_pts: Array = []
	var new_curves: Array = []
	for i in range(n):
		var a := Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))
		var b := Vector2(float(raw_pts[(i + 1) % n][0]), float(raw_pts[(i + 1) % n][1]))
		var ctrl: Variant = curves[i] if i < curves.size() else null
		new_pts.append([snappedf(a.x, 0.5), snappedf(a.y, 0.5)])
		if ctrl is Array and (ctrl as Array).size() >= 2:
			var c := Vector2(float(ctrl[0]), float(ctrl[1]))
			var q0: Vector2 = a.lerp(c, 0.5)
			var q1: Vector2 = c.lerp(b, 0.5)
			var mid: Vector2 = q0.lerp(q1, 0.5)
			new_pts.append([snappedf(mid.x, 0.5), snappedf(mid.y, 0.5)])
			new_curves.append([snappedf(q0.x, 0.5), snappedf(q0.y, 0.5)])
			new_curves.append([snappedf(q1.x, 0.5), snappedf(q1.y, 0.5)])
		else:
			var mid_s: Vector2 = a.lerp(b, 0.5)
			new_pts.append([snappedf(mid_s.x, 0.5), snappedf(mid_s.y, 0.5)])
			new_curves.append(null)
			new_curves.append(null)
	it["col_pts"] = new_pts
	it["col_curves"] = new_curves
	_canvas.queue_redraw()
	_status_lbl.text = "Subdivided curve polygon to %d vertices" % new_pts.size()


func _curve_add_point_longest_edge() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if str(it.get("col_type", "box")) != "curve":
		return
	var raw_pts: Array = it.get("col_pts", []) as Array
	var n: int = raw_pts.size()
	if n < 3:
		return
	var best_i: int = 0
	var best_len: float = -1.0
	for i in range(n):
		var a := Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))
		var b := Vector2(float(raw_pts[(i + 1) % n][0]), float(raw_pts[(i + 1) % n][1]))
		var d: float = a.distance_to(b)
		if d > best_len:
			best_len = d
			best_i = i
	_split_curve_edge(best_i, 0.5)


func _split_curve_edge(edge_idx: int, t: float, push_undo: bool = true) -> int:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return -1
	var it: Dictionary = items[_selected_idx] as Dictionary
	var raw_pts: Array = it.get("col_pts", []) as Array
	var curves: Array = it.get("col_curves", []) as Array
	var n: int = raw_pts.size()
	if n < 3 or edge_idx < 0 or edge_idx >= n:
		return -1
	while curves.size() < n:
		curves.append(null)
	if push_undo:
		_push_undo()
	var a := Vector2(float(raw_pts[edge_idx][0]), float(raw_pts[edge_idx][1]))
	var b := Vector2(float(raw_pts[(edge_idx + 1) % n][0]), float(raw_pts[(edge_idx + 1) % n][1]))
	var ctrl: Variant = curves[edge_idx]
	var tc: float = clampf(t, 0.02, 0.98)
	if ctrl is Array and (ctrl as Array).size() >= 2:
		var c := Vector2(float(ctrl[0]), float(ctrl[1]))
		var q0: Vector2 = a.lerp(c, tc)
		var q1: Vector2 = c.lerp(b, tc)
		var pt: Vector2 = q0.lerp(q1, tc)
		raw_pts.insert(edge_idx + 1, [snappedf(pt.x, 0.5), snappedf(pt.y, 0.5)])
		curves[edge_idx] = [snappedf(q0.x, 0.5), snappedf(q0.y, 0.5)]
		curves.insert(edge_idx + 1, [snappedf(q1.x, 0.5), snappedf(q1.y, 0.5)])
	else:
		var pt_s: Vector2 = a.lerp(b, tc)
		raw_pts.insert(edge_idx + 1, [snappedf(pt_s.x, 0.5), snappedf(pt_s.y, 0.5)])
		curves.insert(edge_idx + 1, null)
	it["col_pts"] = raw_pts
	it["col_curves"] = curves
	_canvas.queue_redraw()
	_status_lbl.text = "Inserted polygon vertex (%d vertices total)" % raw_pts.size()
	return edge_idx + 1


static func _rdp_perp_dist(pt: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var len_sq: float = ab.length_squared()
	if len_sq < 0.0001:
		return pt.distance_to(a)
	return absf(ab.x * (a.y - pt.y) - (a.x - pt.x) * ab.y) / sqrt(len_sq)


static func _rdp_simplify_open(pts: Array[Vector2], eps: float) -> Array[Vector2]:
	var n: int = pts.size()
	if n <= 2:
		return pts.duplicate()
	var max_d: float = -1.0
	var max_i: int = -1
	var a: Vector2 = pts[0]
	var b: Vector2 = pts[n - 1]
	for i in range(1, n - 1):
		var d: float = _rdp_perp_dist(pts[i], a, b)
		if d > max_d:
			max_d = d
			max_i = i
	if max_d > eps and max_i > 0:
		var left: Array[Vector2] = _rdp_simplify_open(pts.slice(0, max_i + 1), eps)
		var right: Array[Vector2] = _rdp_simplify_open(pts.slice(max_i, n), eps)
		var merged: Array[Vector2] = left.slice(0, left.size() - 1)
		merged.append_array(right)
		return merged
	return [a, b]


static func _rdp_simplify_closed(pts: Array[Vector2], eps: float) -> Array[Vector2]:
	var n: int = pts.size()
	if n <= 3:
		return pts.duplicate()
	var best_ia: int = 0
	var best_ib: int = n / 2
	var best_d2: float = -1.0
	for ia in range(n):
		for ib in range(ia + 1, n):
			var d2: float = pts[ia].distance_squared_to(pts[ib])
			if d2 > best_d2:
				best_d2 = d2
				best_ia = ia
				best_ib = ib
	var c1: Array[Vector2] = []
	for k in range(best_ia, best_ib + 1):
		c1.append(pts[k])
	var c2: Array[Vector2] = []
	for k in range(best_ib, n):
		c2.append(pts[k])
	for k in range(0, best_ia + 1):
		c2.append(pts[k])
	var s1: Array[Vector2] = _rdp_simplify_open(c1, eps)
	var s2: Array[Vector2] = _rdp_simplify_open(c2, eps)
	var out: Array[Vector2] = s1.slice(0, maxi(0, s1.size() - 1))
	out.append_array(s2.slice(0, maxi(0, s2.size() - 1)))
	if out.size() < 3:
		return pts.duplicate()
	return out


func _simplify_selected_polygon(epsilon: float = 4.5) -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if str(it.get("col_type", "box")) != "curve":
		return
	var raw_pts: Array = it.get("col_pts", []) as Array
	var n: int = raw_pts.size()
	if n <= 3:
		_status_lbl.text = "Polygon already has minimum 3 vertices"
		return
	var pts: Array[Vector2] = []
	for rp in raw_pts:
		if rp is Array and (rp as Array).size() >= 2:
			pts.append(Vector2(float(rp[0]), float(rp[1])))
	var simp: Array[Vector2] = _rdp_simplify_closed(pts, epsilon)
	if simp.size() < 3 or simp.size() >= pts.size():
		_status_lbl.text = "Polygon already simplified (%d vertices)" % pts.size()
		return
	_push_undo()
	var new_pts: Array = []
	var new_curves: Array = []
	for pt in simp:
		new_pts.append([snappedf(pt.x, 0.5), snappedf(pt.y, 0.5)])
		new_curves.append(null)
	it["col_pts"] = new_pts
	it["col_curves"] = new_curves
	_canvas._hover_vtx_idx = -1
	_canvas._hover_edge_idx = -1
	_canvas._hover_curve_mid_idx = -1
	_sync_inspector()
	_canvas.queue_redraw()

	_status_lbl.text = "Simplified polygon: %d -> %d vertices" % [n, new_pts.size()]


func _auto_trace_item_from_sprite(it: Dictionary, simp_eps: float = 5.5) -> bool:
	var item_path: String = str(it.get("path", ""))
	if item_path.is_empty():
		return false
	var tex := _get_item_tex(it)
	if tex == null:
		return false
	var img: Image = tex.get_image()
	if img == null or img.is_empty():
		return false
	if img.is_compressed():
		img.decompress()
	var bmp := BitMap.new()
	bmp.create_from_image_alpha(img, 0.25)
	var polys: Array[PackedVector2Array] = bmp.opaque_to_polygons(Rect2i(Vector2i.ZERO, img.get_size()), 3.5)
	var best_poly := PackedVector2Array()
	var best_area: float = 0.0
	for p in polys:
		if p.size() >= 3:
			var area: float = absf(_signed_poly_area(p))
			if area > best_area:
				best_area = area
				best_poly = p
	if best_poly.size() < 3:
		return false
	var half_img := Vector2(img.get_size()) * 0.5
	var fh: bool = bool(it.get("flip_h", false))
	var fv: bool = bool(it.get("flip_v", false))
	var sx: float = float(it.get("sx", 1.0)) * (-1.0 if fh else 1.0)
	var sy: float = float(it.get("sy", 1.0)) * (-1.0 if fv else 1.0)
	if fh != fv:
		best_poly.reverse()
	var pts_vec: Array[Vector2] = []
	for pt in best_poly:
		pts_vec.append(Vector2((pt.x - half_img.x) * sx, (pt.y - half_img.y) * sy))
	if simp_eps > 0.0 and pts_vec.size() > 6:
		var simp := _rdp_simplify_closed(pts_vec, simp_eps)
		if simp.size() >= 3:
			pts_vec = simp
	var new_pts: Array = []
	var new_curves: Array = []
	for lp in pts_vec:
		new_pts.append([snappedf(lp.x, 0.5), snappedf(lp.y, 0.5)])
		new_curves.append(null)
	if new_pts.size() < 3:
		return false
	it["col_type"] = "curve"
	it["col_pts"] = new_pts
	it["col_curves"] = new_curves
	if not it.has("col_curve_steps"):
		it["col_curve_steps"] = DEFAULT_CURVE_STEPS
	return true


func _auto_trace_selected_polygon() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	var item_path: String = str(it.get("path", ""))
	if not item_path.is_empty():
		var copy_it: Dictionary = it.duplicate(true)
		if not _auto_trace_item_from_sprite(copy_it, 0.0):
			_status_lbl.text = "Auto-Trace: Could not extract opaque sprite silhouette"
			return
		_push_undo()
		items[_selected_idx] = copy_it
		_canvas._hover_vtx_idx = -1
		_canvas._hover_edge_idx = -1
		_canvas._hover_curve_mid_idx = -1
		_sync_inspector()
		_canvas.queue_redraw()
		_status_lbl.text = "Auto-traced Polygon 2D (%d vertices)" % (copy_it.get("col_pts", []) as Array).size()
		return
	var new_pts: Array = []
	if true:
		var bgp: String = str(_level_data.get("bg_path", ""))
		var bg_tex := _get_tex(bgp)
		if bg_tex == null:
			_status_lbl.text = "Auto-Trace: Needs a sprite or map background image"
			return
		var bg_img: Image = bg_tex.get_image()
		if bg_img == null or bg_img.is_empty():
			_status_lbl.text = "Auto-Trace: Empty background image"
			return
		if bg_img.is_compressed():
			bg_img.decompress()
		var world_poly: PackedVector2Array = build_collider_polygon(it)
		var min_v := Vector2(INF, INF)
		var max_v := Vector2(-INF, -INF)
		for wp in world_poly:
			min_v.x = minf(min_v.x, wp.x)
			min_v.y = minf(min_v.y, wp.y)
			max_v.x = maxf(max_v.x, wp.x)
			max_v.y = maxf(max_v.y, wp.y)
		if min_v.x > max_v.x:
			var cx: float = float(it.get("x", 0.0))
			var cy: float = float(it.get("y", 0.0))
			min_v = Vector2(cx - 64.0, cy - 64.0)
			max_v = Vector2(cx + 64.0, cy + 64.0)
		var bg_w: int = bg_img.get_width()
		var bg_h: int = bg_img.get_height()
		var x0: int = clampi(int(floor(min_v.x - 12.0)), 0, maxi(0, bg_w - 2))
		var y0: int = clampi(int(floor(min_v.y - 12.0)), 0, maxi(0, bg_h - 2))
		var x1: int = clampi(int(ceil(max_v.x + 12.0)), x0 + 2, bg_w)
		var y1: int = clampi(int(ceil(max_v.y + 12.0)), y0 + 2, bg_h)
		var crop: Image = bg_img.get_region(Rect2i(x0, y0, x1 - x0, y1 - y0))
		var bmp2 := BitMap.new()
		bmp2.create_from_image_alpha(crop, 0.25)
		var polys2: Array[PackedVector2Array] = bmp2.opaque_to_polygons(Rect2i(Vector2i.ZERO, crop.get_size()), 3.5)
		var best2 := PackedVector2Array()
		var best_a2: float = 0.0
		for p in polys2:
			if p.size() >= 3:
				var a2: float = absf(_signed_poly_area(p))
				if a2 > best_a2:
					best_a2 = a2
					best2 = p
		if best2.size() < 3:
			_status_lbl.text = "Auto-Trace: No opaque region found inside collider bounds"
			return
		for pt2 in best2:
			var wp2 := Vector2(float(x0) + pt2.x, float(y0) + pt2.y)
			var lp2: Vector2 = _canvas._world_to_item_local(it, wp2)
			new_pts.append([snappedf(lp2.x, 0.5), snappedf(lp2.y, 0.5)])

	if new_pts.size() < 3:
		_status_lbl.text = "Auto-Trace: Traced polygon had fewer than 3 vertices"
		return
	_push_undo()
	var new_curves: Array = []
	for _ci in range(new_pts.size()):
		new_curves.append(null)
	it["col_type"] = "curve"
	it["col_pts"] = new_pts
	it["col_curves"] = new_curves
	if not it.has("col_curve_steps"):
		it["col_curve_steps"] = DEFAULT_CURVE_STEPS
	items[_selected_idx] = it
	_canvas._hover_vtx_idx = -1
	_canvas._hover_edge_idx = -1
	_canvas._hover_curve_mid_idx = -1
	_sync_inspector()
	_canvas.queue_redraw()

	_status_lbl.text = "Auto-traced Polygon 2D (%d vertices)" % new_pts.size()


func on_assets_changed(replaced_map: Dictionary = {}, _deleted_paths: Array = []) -> void:
	_tex_cache.clear()
	_scan_assets()
	_refresh_asset_list()
	if not replaced_map.is_empty():
		_load_level_for_map(_current_map_id)
	elif is_instance_valid(_canvas):
		_canvas.queue_redraw()


func _refresh_asset_list() -> void:
	for ch in _asset_list_box.get_children():
		ch.queue_free()
	var cat_idx: int = _cat_opt.selected
	var sel_folder: String = ""
	if is_instance_valid(_folder_opt) and _folder_opt.selected > 0:
		sel_folder = str(_folder_opt.get_item_metadata(_folder_opt.selected))
	var q: String = _search_edit.text.strip_edges().to_lower()
	var shown: int = 0
	for a in _all_assets:
		if not sel_folder.is_empty() and str(a.get("folder", "")) != sel_folder:
			continue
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
		row.owner_panel = self
		row.asset_path = apath
		row.asset_name = aname
		row.tex = _get_tex(apath)
		row.mouse_filter = Control.MOUSE_FILTER_STOP
		row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		row.add_theme_constant_override("separation", 6)

		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(44, 44)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.texture = row.tex
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)

		var lbl := Label.new()
		lbl.text = aname
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.clip_text = true
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(lbl)

		if cat == "Backgrounds":
			var bg_btn := Button.new()
			bg_btn.text = "BG"
			bg_btn.pressed.connect(func():
				_push_undo()
				_level_data["bg_path"] = apath
				var btex := _get_tex(apath)
				if btex != null:
					var bsz: Vector2 = btex.get_size()
					var cur_items: Array = _level_data.get("items", []) as Array
					if cur_items.is_empty() or apath.contains("/maps/"):
						_level_data["width"] = bsz.x
						_level_data["height"] = bsz.y
						_level_data["skip_border_tiles"] = true
						_level_data["use_organic_shader"] = true
				_sync_inspector()
				_canvas.fit_view()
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
	var low: String = apath.get_file().to_lower()
	var is_deco: bool = low.begins_with("deco_") or low.contains("wall_bg") or low.contains("pyramid_backwall") or low.contains("palm") or low.contains("crystal") or low.contains("fern") or low.contains("vine_hang") or low.contains("hanging_roots") or low.contains("water_pool") or low.contains("rose_window") or low.contains("candelabra") or low.contains("thorn_hang") or low.contains("banner") or low.contains("tendrils_hang") or low.contains("star_flora") or low.contains("debris_rocks") or low.contains("ice_crystal") or low.contains("rocks_pile") or low.contains("icicles_hang") or low.contains("pine_frozen") or low.contains("ice_puddle")
	var is_oneway: bool = (not is_deco) and (low.contains("oneway") or low.contains("bridge"))
	var z_def: int = 0
	if low.contains("wall_bg"):
		z_def = -5
	elif low.contains("rose_window") or low.contains("pyramid_backwall"):
		z_def = -3
	elif low.contains("palm") or low.contains("fern") or low.contains("candelabra") or low.contains("banner") or low.contains("star_flora") or low.contains("debris_rocks") or low.contains("rocks_pile") or low.contains("pine_frozen"):
		z_def = -2
	elif low.contains("water_pool"):
		z_def = 3
	elif low.contains("crystal") or low.contains("vine_hang") or low.contains("hanging_roots") or low.contains("thorn_hang") or low.contains("tendrils_hang") or low.contains("ice_crystal") or low.contains("icicles_hang") or low.contains("ice_puddle"):
		z_def = -1

	var map_w: float = float(_level_data.get("width", 2240.0))
	var max_tex_side: float = maxf(sz.x, sz.y)
	var def_sc: float = 1.0
	if map_w >= 3500.0:
		if max_tex_side < 160.0:
			def_sc = 2.0
		elif max_tex_side < 260.0:
			def_sc = 1.35

	var it: Dictionary = {
		"path": apath,
		"x": round(world_pos.x),
		"y": round(world_pos.y),
		"sx": def_sc,
		"sy": def_sc,
		"rot": 0.0,
		"z": z_def,
		"flip_h": false,
		"flip_v": false,
		"has_col": false,
		"col_oneway": is_oneway,
		"col_type": "box",
		"col_ox": 0.0,
		"col_oy": 0.0,
		"col_w": maxf(16.0, sz.x * def_sc),
		"col_h": maxf(16.0, sz.y * def_sc),
		"col_corner_radius": 0.0,
	}
	if is_oneway:
		var hw: float = maxf(12.0, sz.x * def_sc * 0.5)
		var hh: float = maxf(10.0, sz.y * def_sc * 0.5)
		var deck_h: float = minf(sz.y * def_sc, maxf(20.0, sz.y * def_sc * 0.45))
		it["col_type"] = "curve"
		it["col_pts"] = [
			[snappedf(-hw, 0.5), snappedf(-hh, 0.5)],
			[snappedf(hw, 0.5), snappedf(-hh, 0.5)],
			[snappedf(hw, 0.5), snappedf(-hh + deck_h, 0.5)],
			[snappedf(-hw, 0.5), snappedf(-hh + deck_h, 0.5)],
		]
		it["col_curves"] = [null, null, null, null]
		it["col_curve_steps"] = DEFAULT_CURVE_STEPS
	elif (not is_deco) and (apath.to_lower().contains("/objects/galaxy_hd/") or apath.to_lower().contains("/objects/snow_hd/") or apath.to_lower().contains("/objects/blackhole_hd/") or apath.to_lower().contains("/objects/desert_hd/")):
		it["col_w"] = maxf(16.0, snappedf(sz.x * 0.92, 0.5))
		it["col_h"] = maxf(16.0, snappedf(sz.y * 0.88, 0.5))
	elif (not is_deco) and apath.to_lower().contains("/objects/"):
		_auto_trace_item_from_sprite(it, 6.0)

	var items: Array = _level_data.get("items", []) as Array
	items.append(it)
	_level_data["items"] = items
	_selected_idx = items.size() - 1
	_selected_indices = [_selected_idx]
	_sync_inspector()
	_canvas.queue_redraw()



static func scale_item_collider(it: Dictionary, rx: float, ry: float) -> void:
	it["col_ox"] = snappedf(float(it.get("col_ox", 0.0)) * rx, 0.5)
	it["col_oy"] = snappedf(float(it.get("col_oy", 0.0)) * ry, 0.5)
	it["col_w"] = maxf(8.0, snappedf(float(it.get("col_w", 64.0)) * rx, 0.5))
	it["col_h"] = maxf(8.0, snappedf(float(it.get("col_h", 64.0)) * ry, 0.5))
	it["col_corner_radius"] = maxf(0.0, snappedf(float(it.get("col_corner_radius", 0.0)) * minf(rx, ry), 0.5))
	var pts: Array = it.get("col_pts", []) as Array
	if pts.size() >= 3:
		var new_pts: Array = []
		for p in pts:
			if p is Array and (p as Array).size() >= 2:
				new_pts.append([snappedf(float(p[0]) * rx, 0.5), snappedf(float(p[1]) * ry, 0.5)])
		it["col_pts"] = new_pts
	var curves: Array = it.get("col_curves", []) as Array
	if not curves.is_empty():
		var new_curves: Array = []
		for c in curves:
			if c is Array and (c as Array).size() >= 2:
				new_curves.append([snappedf(float(c[0]) * rx, 0.5), snappedf(float(c[1]) * ry, 0.5)])
			else:
				new_curves.append(null)
		it["col_curves"] = new_curves


static func mirror_item_collider(it: Dictionary, mirror_x: bool, mirror_y: bool) -> void:
	if not mirror_x and not mirror_y:
		return
	var mx: float = -1.0 if mirror_x else 1.0
	var my: float = -1.0 if mirror_y else 1.0
	if mirror_x:
		it["col_ox"] = snappedf(-float(it.get("col_ox", 0.0)), 0.5)
	if mirror_y:
		it["col_oy"] = snappedf(-float(it.get("col_oy", 0.0)), 0.5)
	var orig_pts: Array = it.get("col_pts", []) as Array
	var orig_curves: Array = it.get("col_curves", []) as Array
	var n: int = orig_pts.size()
	if n >= 3:
		var new_pts: Array = []
		var new_curves: Array = []
		var rev: bool = (mirror_x != mirror_y)
		for j in range(n):
			var src_v: int = (n - 1 - j) if rev else j
			var op: Variant = orig_pts[src_v]
			if op is Array and (op as Array).size() >= 2:
				new_pts.append([snappedf(float(op[0]) * mx, 0.5), snappedf(float(op[1]) * my, 0.5)])
			else:
				new_pts.append([0.0, 0.0])
			var src_e: int = ((n - 2 - j + n) % n) if rev else j
			var oc: Variant = orig_curves[src_e] if src_e < orig_curves.size() else null
			if oc is Array and (oc as Array).size() >= 2:
				new_curves.append([snappedf(float(oc[0]) * mx, 0.5), snappedf(float(oc[1]) * my, 0.5)])
			else:
				new_curves.append(null)
		it["col_pts"] = new_pts
		it["col_curves"] = new_curves
	if it.has("parts") and it["parts"] is Array:
		var parts: Array = it["parts"] as Array
		for raw_p in parts:
			if raw_p is Dictionary:
				var pt := raw_p as Dictionary
				if mirror_x:
					pt["dx"] = snappedf(-float(pt.get("dx", 0.0)), 0.5)
					pt["flip_h"] = not bool(pt.get("flip_h", false))
					pt["rot"] = -float(pt.get("rot", 0.0))
				if mirror_y:
					pt["dy"] = snappedf(-float(pt.get("dy", 0.0)), 0.5)
					pt["flip_v"] = not bool(pt.get("flip_v", false))
					pt["rot"] = -float(pt.get("rot", 0.0))


func _set_item_prop(k: String, v: Variant) -> void:
	if _syncing_ui:
		return
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		if _selected_markers.size() == 1 and (k == "x" or k == "y"):
			var sm: Dictionary = _selected_markers[0]
			var mk: String = str(sm.get("key", ""))
			var mi: int = int(sm.get("idx", -1))
			var sp_arr: Array = _level_data.get(mk, []) as Array
			if mi >= 0 and mi < sp_arr.size() and sp_arr[mi] is Array and (sp_arr[mi] as Array).size() >= 2:
				var pt := sp_arr[mi] as Array
				pt[0 if k == "x" else 1] = snappedf(float(v), 0.5)
				sp_arr[mi] = pt
				_level_data[mk] = sp_arr
				if is_instance_valid(_canvas):
					_canvas.queue_redraw()
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	if (k == "sx" or k == "sy") and not bool(it.get("is_collider_only", false)):
		var old_s: float = maxf(0.05, float(it.get(k, 1.0)))
		var new_s: float = maxf(0.05, float(v))
		var ratio: float = new_s / old_s
		if not is_equal_approx(ratio, 1.0):
			scale_item_collider(it, ratio if k == "sx" else 1.0, ratio if k == "sy" else 1.0)
	elif k == "flip_h" or k == "flip_v":
		var old_f: bool = bool(it.get(k, false))
		var new_f: bool = bool(v)
		if old_f != new_f:
			_push_undo()
			mirror_item_collider(it, k == "flip_h", k == "flip_v")
	it[k] = v
	items[_selected_idx] = it
	if k == "sx" or k == "sy" or k == "flip_h" or k == "flip_v":
		_sync_inspector()
	_canvas.queue_redraw()



func get_item_size(it: Dictionary) -> Vector2:
	if bool(it.get("is_collider_only", false)) or (str(it.get("path", "")).is_empty() and not (it.has("parts") and it["parts"] is Array)):
		var local_poly: PackedVector2Array = build_local_collider_polygon(it)
		if local_poly.size() >= 3:
			var min_v := Vector2(INF, INF)
			var max_v := Vector2(-INF, -INF)
			for pt in local_poly:
				min_v.x = minf(min_v.x, pt.x)
				min_v.y = minf(min_v.y, pt.y)
				max_v.x = maxf(max_v.x, pt.x)
				max_v.y = maxf(max_v.y, pt.y)
			return Vector2(maxf(24.0, max_v.x - min_v.x), maxf(24.0, max_v.y - min_v.y))
		return Vector2(maxf(24.0, float(it.get("col_w", 64.0))), maxf(24.0, float(it.get("col_h", 64.0))))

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
	it["col_type"] = "box"
	it["col_ox"] = 0.0
	it["col_oy"] = 0.0
	it["col_w"] = maxf(16.0, sz.x)
	it["col_h"] = maxf(16.0, sz.y)
	_sync_inspector()
	_canvas.queue_redraw()


func _copy_selected_collider() -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var it: Dictionary = items[_selected_idx] as Dictionary
	_copied_collider = {
		"has_col": bool(it.get("has_col", true)),
		"col_oneway": bool(it.get("col_oneway", false)),
		"col_type": str(it.get("col_type", "box")),
		"col_ox": float(it.get("col_ox", 0.0)),
		"col_oy": float(it.get("col_oy", 0.0)),
		"col_w": float(it.get("col_w", 64.0)),
		"col_h": float(it.get("col_h", 64.0)),
		"col_corner_radius": float(it.get("col_corner_radius", 0.0)),
		"col_curve_steps": int(it.get("col_curve_steps", DEFAULT_CURVE_STEPS)),
		"col_pts": (it.get("col_pts", []) as Array).duplicate(true),
		"col_curves": (it.get("col_curves", []) as Array).duplicate(true),
		"src_flip_h": bool(it.get("flip_h", false)),
		"src_flip_v": bool(it.get("flip_v", false)),
		"src_sx": maxf(0.05, float(it.get("sx", 1.0))),
		"src_sy": maxf(0.05, float(it.get("sy", 1.0))),
		"src_is_col_only": bool(it.get("is_collider_only", false)),
	}
	_sync_inspector()
	if is_instance_valid(_status_lbl):
		var ctype: String = "Polygon 2D" if str(_copied_collider["col_type"]) == "curve" else "Box"
		_status_lbl.text = "Copied %s collider from #%d — select another object and click Paste Col" % [ctype, _selected_idx + 1]


func _paste_collider_to_selected(force_flip_h: bool = false) -> void:
	if _copied_collider.is_empty():
		return
	var items: Array = _level_data.get("items", []) as Array
	var targets: Array[int] = []
	for idx in _selected_indices:
		if idx >= 0 and idx < items.size() and not (idx in targets):
			targets.append(idx)
	if targets.is_empty() and _selected_idx >= 0 and _selected_idx < items.size():
		targets.append(_selected_idx)
	if targets.is_empty():
		return

	_push_undo()
	var src_is_col: bool = bool(_copied_collider.get("src_is_col_only", false))
	var src_sx: float = maxf(0.05, float(_copied_collider.get("src_sx", 1.0)))
	var src_sy: float = maxf(0.05, float(_copied_collider.get("src_sy", 1.0)))
	var src_flip: bool = bool(_copied_collider.get("src_flip_h", false))
	var src_flip_v: bool = bool(_copied_collider.get("src_flip_v", false))
	var ctype: String = str(_copied_collider.get("col_type", "box"))

	for ti in targets:
		var dst: Dictionary = items[ti] as Dictionary
		var dst_is_col: bool = bool(dst.get("is_collider_only", false))
		var rx: float = 1.0
		var ry: float = 1.0
		if not src_is_col and not dst_is_col:
			rx = maxf(0.05, float(dst.get("sx", 1.0))) / src_sx
			ry = maxf(0.05, float(dst.get("sy", 1.0))) / src_sy
		var auto_flip: bool = (not src_is_col) and (not dst_is_col) and (bool(dst.get("flip_h", false)) != src_flip)
		var mirror_x: bool = (auto_flip != force_flip_h)
		var mirror_y: bool = (not src_is_col) and (not dst_is_col) and (bool(dst.get("flip_v", false)) != src_flip_v)

		dst["has_col"] = bool(_copied_collider.get("has_col", true))
		dst["col_oneway"] = bool(_copied_collider.get("col_oneway", false))
		dst["col_type"] = ctype
		dst["col_ox"] = snappedf(float(_copied_collider.get("col_ox", 0.0)) * rx * (-1.0 if mirror_x else 1.0), 0.5)
		dst["col_oy"] = snappedf(float(_copied_collider.get("col_oy", 0.0)) * ry * (-1.0 if mirror_y else 1.0), 0.5)
		dst["col_w"] = maxf(8.0, snappedf(float(_copied_collider.get("col_w", 64.0)) * rx, 0.5))
		dst["col_h"] = maxf(8.0, snappedf(float(_copied_collider.get("col_h", 64.0)) * ry, 0.5))
		dst["col_corner_radius"] = maxf(0.0, snappedf(float(_copied_collider.get("col_corner_radius", 0.0)) * minf(rx, ry), 0.5))
		dst["col_curve_steps"] = int(_copied_collider.get("col_curve_steps", DEFAULT_CURVE_STEPS))

		if ctype == "curve":
			var orig_pts: Array = _copied_collider.get("col_pts", []) as Array
			var orig_curves: Array = _copied_collider.get("col_curves", []) as Array
			var n: int = orig_pts.size()
			if n >= 3:
				var new_pts: Array = []
				var new_curves: Array = []
				var mx: float = -1.0 if mirror_x else 1.0
				var my: float = -1.0 if mirror_y else 1.0
				var rev: bool = (mirror_x != mirror_y)
				for j in range(n):
					var src_v: int = (n - 1 - j) if rev else j
					var op: Variant = orig_pts[src_v]
					if op is Array and (op as Array).size() >= 2:
						new_pts.append([snappedf(float(op[0]) * rx * mx, 0.5), snappedf(float(op[1]) * ry * my, 0.5)])
					else:
						new_pts.append([0.0, 0.0])
					var src_e: int = ((n - 2 - j + n) % n) if rev else j
					var oc: Variant = orig_curves[src_e] if src_e < orig_curves.size() else null
					if oc is Array and (oc as Array).size() >= 2:
						new_curves.append([snappedf(float(oc[0]) * rx * mx, 0.5), snappedf(float(oc[1]) * ry * my, 0.5)])
					else:
						new_curves.append(null)
				dst["col_pts"] = new_pts
				dst["col_curves"] = new_curves
		else:
			dst.erase("col_pts")
			dst.erase("col_curves")

	_sync_inspector()
	_canvas.queue_redraw()
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "Pasted collider onto %d object(s)" % targets.size()


func _create_single_collider_for_selected() -> void:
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
	var any_col: bool = false
	var all_oneway: bool = true

	for idx in valid_idxs:
		var it: Dictionary = items[idx] as Dictionary
		max_z = maxi(max_z, int(it.get("z", 0)))
		if bool(it.get("has_col", true)):
			var poly := build_collider_polygon(it)
			if poly.size() >= 3:
				for pt in poly:
					min_v.x = minf(min_v.x, pt.x)
					min_v.y = minf(min_v.y, pt.y)
					max_v.x = maxf(max_v.x, pt.x)
					max_v.y = maxf(max_v.y, pt.y)
				any_col = true
				all_oneway = all_oneway and bool(it.get("col_oneway", false))
				continue
		var p := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
		var sz := get_item_size(it)
		min_v.x = minf(min_v.x, p.x - sz.x * 0.5)
		min_v.y = minf(min_v.y, p.y - sz.y * 0.5)
		max_v.x = maxf(max_v.x, p.x + sz.x * 0.5)
		max_v.y = maxf(max_v.y, p.y + sz.y * 0.5)

	var remove_col_only: Array[int] = []
	for idx in valid_idxs:
		var it: Dictionary = items[idx] as Dictionary
		if bool(it.get("is_collider_only", false)):
			remove_col_only.append(idx)
		else:
			it["has_col"] = false
	remove_col_only.sort()
	for r_i in range(remove_col_only.size() - 1, -1, -1):
		items.remove_at(remove_col_only[r_i])

	var center: Vector2 = (min_v + max_v) * 0.5
	var total_sz: Vector2 = max_v - min_v
	var combined_col: Dictionary = {
		"name": "Combined Collider (%d)" % valid_idxs.size(),
		"path": "",
		"is_collider_only": true,
		"x": snappedf(center.x, 0.5),
		"y": snappedf(center.y, 0.5),
		"sx": 1.0,
		"sy": 1.0,
		"rot": 0.0,
		"z": max_z + 1,
		"flip_h": false,
		"flip_v": false,
		"has_col": true,
		"col_type": "box",
		"col_oneway": any_col and all_oneway,
		"col_corner_radius": 0.0,
		"col_curve_steps": DEFAULT_CURVE_STEPS,
		"col_ox": 0.0,
		"col_oy": 0.0,
		"col_w": maxf(16.0, snappedf(total_sz.x, 0.5)),
		"col_h": maxf(16.0, snappedf(total_sz.y, 0.5)),
	}
	items.append(combined_col)
	_selected_idx = items.size() - 1
	_selected_indices.clear()
	_selected_indices.append(_selected_idx)
	_selected_markers.clear()
	_sync_inspector()
	_canvas.queue_redraw()
	if is_instance_valid(_status_lbl):
		_status_lbl.text = "Created 1 shared collider for %d objects (click Edit Polygon 2D to customize shape)" % valid_idxs.size()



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
		elif not str(it.get("path", "")).is_empty():
			parts.append({
				"path": str(it.get("path", "")),
				"dx": ipos.x - center.x,
				"dy": ipos.y - center.y,
				"sx": isc.x,
				"sy": isc.y,
				"rot": float(it.get("rot", 0.0)),
				"flip_h": bool(it.get("flip_h", false)),
				"flip_v": bool(it.get("flip_v", false)),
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
		"flip_v": false,
		"has_col": true,
		"col_type": "box",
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
			"flip_v": bool(pt.get("flip_v", false)),
			"has_col": true,
			"col_type": "box",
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
	var eff_indices: Array[int] = _get_effective_selected_indices()
	var valid_markers: Array[Dictionary] = []
	for sel in _selected_markers:
		var mk: String = str(sel.get("key", ""))
		var mi: int = int(sel.get("idx", -1))
		var sp_arr: Array = _level_data.get(mk, []) as Array
		if mi >= 0 and mi < sp_arr.size():
			valid_markers.append({"key": mk, "idx": mi})
	if eff_indices.is_empty() and valid_markers.is_empty():
		return
	_push_undo()
	var new_indices: Array[int] = []
	for idx in eff_indices:
		var copy: Dictionary = (items[idx] as Dictionary).duplicate(true)
		copy["x"] = float(copy.get("x", 0.0)) + 48.0
		copy["y"] = float(copy.get("y", 0.0)) + 48.0
		items.append(copy)
		new_indices.append(items.size() - 1)
	var new_markers: Array[Dictionary] = []
	for vm in valid_markers:
		var mk: String = str(vm["key"])
		var mi: int = int(vm["idx"])
		var sp_arr: Array = _level_data.get(mk, []) as Array
		var pt_raw: Variant = sp_arr[mi]
		if pt_raw is Array and (pt_raw as Array).size() >= 2:
			sp_arr.append([float(pt_raw[0]) + 48.0, float(pt_raw[1]) + 48.0])
			_level_data[mk] = sp_arr
			new_markers.append({"key": mk, "idx": sp_arr.size() - 1})
	_selected_indices = new_indices
	_selected_idx = new_indices[new_indices.size() - 1] if not new_indices.is_empty() else -1
	_selected_markers = new_markers
	_sync_inspector()
	if is_instance_valid(_canvas):
		_canvas.queue_redraw()
	_status_lbl.text = "Duplicated %d object(s) & %d spawn(s)" % [new_indices.size(), new_markers.size()]


func duplicate_selected_snapped(dir: Vector2) -> void:
	var items: Array = _level_data.get("items", []) as Array
	if _selected_idx < 0 or _selected_idx >= items.size():
		return
	var src_it: Dictionary = items[_selected_idx] as Dictionary
	_push_undo()
	var copy: Dictionary = src_it.duplicate(true)
	var step_sz: Vector2 = get_item_size(src_it)
	var rot_mod: float = absf(fmod(absf(float(src_it.get("rot", 0.0))), 180.0))
	if absf(rot_mod - 90.0) < 1.0:
		step_sz = Vector2(step_sz.y, step_sz.x)
	copy["x"] = snappedf(float(src_it.get("x", 0.0)) + dir.x * step_sz.x, 0.5)
	copy["y"] = snappedf(float(src_it.get("y", 0.0)) + dir.y * step_sz.y, 0.5)
	items.append(copy)
	var new_idx: int = items.size() - 1
	_selected_indices = [new_idx]
	_selected_idx = new_idx
	_selected_markers.clear()
	_sync_inspector()
	if is_instance_valid(_canvas):
		_canvas.queue_redraw()
	_status_lbl.text = "Added snapped duplicate #%d" % (new_idx + 1)


func _delete_selected() -> void:
	var items: Array = _level_data.get("items", []) as Array
	var eff_indices: Array[int] = _get_effective_selected_indices()
	var grouped_markers: Dictionary = {}
	var has_markers: bool = false
	for sel in _selected_markers:
		var mk: String = str(sel.get("key", ""))
		var mi: int = int(sel.get("idx", -1))
		var sp_arr: Array = _level_data.get(mk, []) as Array
		if mi >= 0 and mi < sp_arr.size():
			if not grouped_markers.has(mk):
				grouped_markers[mk] = []
			var arr := grouped_markers[mk] as Array
			if not (mi in arr):
				arr.append(mi)
			has_markers = true
	if eff_indices.is_empty() and not has_markers:
		return
	_push_undo()
	var del_items: int = 0
	var del_order: Array[int] = eff_indices.duplicate()
	del_order.sort()
	del_order.reverse()
	for idx in del_order:
		if idx >= 0 and idx < items.size():
			items.remove_at(idx)
			del_items += 1
	var del_markers: int = 0
	for mk in grouped_markers.keys():
		var sp_arr: Array = _level_data.get(mk, []) as Array
		var idxs := grouped_markers[mk] as Array
		idxs.sort()
		idxs.reverse()
		for mi in idxs:
			if int(mi) >= 0 and int(mi) < sp_arr.size():
				sp_arr.remove_at(int(mi))
				del_markers += 1
		_level_data[mk] = sp_arr
	_selected_idx = -1
	_selected_indices.clear()
	_selected_markers.clear()
	_sync_inspector()
	if is_instance_valid(_canvas):
		_canvas.queue_redraw()
	_status_lbl.text = "Deleted %d object(s) & %d spawn(s)" % [del_items, del_markers]


func _select_all() -> void:
	var items: Array = _level_data.get("items", []) as Array
	_selected_indices.clear()
	for i in range(items.size()):
		_selected_indices.append(i)
	_selected_idx = items.size() - 1 if not items.is_empty() else -1
	_selected_markers.clear()
	for mt in MARKER_TYPES:
		var mk: String = str(mt.get("key", ""))
		var sp_arr: Array = _level_data.get(mk, []) as Array
		for si in range(sp_arr.size()):
			_selected_markers.append({"key": mk, "idx": si})
	_sync_inspector()
	if is_instance_valid(_canvas):
		_canvas.queue_redraw()
	_status_lbl.text = "Selected all: %d object(s) & %d spawn(s) — Ctrl+D duplicates all, Delete removes all" % [_selected_indices.size(), _selected_markers.size()]


func _sync_inspector() -> void:
	_syncing_ui = true
	var bgp: String = str(_level_data.get("bg_path", ""))
	_bg_lbl.text = "BG: " + (bgp.get_file() if not bgp.is_empty() else "Default")
	var mw: float = float(_level_data.get("width", 2240.0))
	var mh: float = float(_level_data.get("height", 1280.0))
	if is_instance_valid(_map_size_lbl):
		_map_size_lbl.text = "Size: %dx%d" % [int(round(mw)), int(round(mh))]
	if is_instance_valid(_size_opt):
		if absf(mw - 2240.0) < 4.0 and absf(mh - 1280.0) < 64.0:
			_size_opt.selected = 0
		elif absf(mw - 4480.0) < 4.0 and absf(mh - 2560.0) < 128.0:
			_size_opt.selected = 1
		else:
			_size_opt.selected = 2
	if is_instance_valid(_entity_scale_spin):
		_entity_scale_spin.value = clampf(float(_level_data.get("entity_scale", 1.0)), 0.25, 1.50)
	if is_instance_valid(_cam_zoom_spin):
		_cam_zoom_spin.value = clampf(float(_level_data.get("camera_zoom_mult", 1.0)), 0.50, 4.00)

	var items: Array = _level_data.get("items", []) as Array
	var eff_sel: Array[int] = _get_effective_selected_indices()
	var n_items: int = eff_sel.size()
	var n_markers: int = _selected_markers.size()
	var total_sel: int = n_items + n_markers
	if is_instance_valid(_dup_btn):
		_dup_btn.disabled = (total_sel == 0)
		_dup_btn.text = "Duplicate (%d)" % total_sel if total_sel >= 2 else "Duplicate"
	if is_instance_valid(_del_btn):
		_del_btn.disabled = (total_sel == 0)
		_del_btn.text = "Delete (%d)" % total_sel if total_sel >= 2 else "Delete"
	if is_instance_valid(_del_spawn_btn):
		_del_spawn_btn.disabled = (n_markers == 0)
		_del_spawn_btn.text = "Del Spawn (%d)" % n_markers if n_markers >= 2 else "Del Spawn"
	if is_instance_valid(_spawn_counts_lbl):
		var c_s: int = (_level_data.get("spawn_points", []) as Array).size()
		var c_hp: int = (_level_data.get("health_spawns", []) as Array).size()
		var c_hs: int = (_level_data.get("heal_stations", []) as Array).size()
		var c_w: int = (_level_data.get("weapon_spawns", []) as Array).size()
		var c_b: int = (_level_data.get("bomb_spawns", []) as Array).size()
		var c_t: int = (_level_data.get("treasure_spawns", []) as Array).size()
		var c_th: int = (_level_data.get("throwable_spawns", []) as Array).size()
		var c_f: int = (_level_data.get("fan_spawns", []) as Array).size()
		var c_ft: int = (_level_data.get("fan_toggles", []) as Array).size()
		var c_r: int = (_level_data.get("rocket_spawns", []) as Array).size()
		var c_rt: int = (_level_data.get("rocket_toggles", []) as Array).size()
		var c_jp: int = (_level_data.get("jump_pads", []) as Array).size()
		var c_p: int = (_level_data.get("portal_spawns", []) as Array).size()
		_spawn_counts_lbl.text = "S:%d HP:%d HS:%d W:%d B:%d T:%d TH:%d\nF:%d FT:%d R:%d RT:%d JP:%d P:%d" % [c_s, c_hp, c_hs, c_w, c_b, c_t, c_th, c_f, c_ft, c_r, c_rt, c_jp, c_p]

	var has_clip: bool = not _copied_collider.is_empty()
	if is_instance_valid(_attach_btn):
		_attach_btn.disabled = (_selected_indices.size() < 2)
		_attach_btn.text = "Attach (%d)" % _selected_indices.size() if _selected_indices.size() >= 2 else "Attach Selected"
	if is_instance_valid(_merge_col_btn):
		_merge_col_btn.disabled = (_selected_indices.size() < 2)
		_merge_col_btn.text = "1 Collider for All (%d)" % _selected_indices.size() if _selected_indices.size() >= 2 else "1 Collider for Selected"
	if _selected_idx < 0 or _selected_idx >= items.size():
		if total_sel >= 2:
			_sel_lbl.text = "%d items, %d spawns selected" % [n_items, n_markers]
		elif n_markers == 1:
			var sm: Dictionary = _selected_markers[0]
			var mk: String = str(sm.get("key", ""))
			var mi: int = int(sm.get("idx", 0))
			var meta_m: Dictionary = get_marker_meta(mk)
			_sel_lbl.text = "Marker %s%d (%s)" % [str(meta_m.get("code", "M")), mi + 1, str(meta_m.get("label", ""))]
			var m_arr: Array = _level_data.get(mk, []) as Array
			if mi >= 0 and mi < m_arr.size() and m_arr[mi] is Array and (m_arr[mi] as Array).size() >= 2:
				_px_spin.value = float((m_arr[mi] as Array)[0])
				_py_spin.value = float((m_arr[mi] as Array)[1])
		else:
			_sel_lbl.text = "No item selected"
		if is_instance_valid(_detach_btn):
			_detach_btn.disabled = true
		if is_instance_valid(_copy_col_btn):
			_copy_col_btn.disabled = true
		if is_instance_valid(_paste_col_btn):
			_paste_col_btn.disabled = true
		if is_instance_valid(_paste_col_flip_btn):
			_paste_col_flip_btn.disabled = true
		if is_instance_valid(_box_col_box):
			_box_col_box.visible = true
		if is_instance_valid(_curve_col_box):
			_curve_col_box.visible = false
		_syncing_ui = false
		return

	var it: Dictionary = items[_selected_idx] as Dictionary
	var is_grp: bool = it.has("parts") and it["parts"] is Array
	if is_instance_valid(_detach_btn):
		_detach_btn.disabled = not is_grp
	if is_instance_valid(_copy_col_btn):
		_copy_col_btn.disabled = false
	if is_instance_valid(_paste_col_btn):
		_paste_col_btn.disabled = not has_clip
	if is_instance_valid(_paste_col_flip_btn):
		_paste_col_flip_btn.disabled = not has_clip
	var fallback_nm: String = str(it.get("path", "")).get_file().get_basename()
	if fallback_nm.is_empty():
		fallback_nm = "CurvedCollider" if str(it.get("col_type", "box")) == "curve" else "Collider"
	if total_sel >= 2:
		_sel_lbl.text = "%d selected (#%d: %s)" % [total_sel, _selected_idx + 1, str(it.get("name", fallback_nm))]
	else:
		_sel_lbl.text = "#%d: %s" % [_selected_idx + 1, str(it.get("name", fallback_nm))]
	_px_spin.value = float(it.get("x", 0.0))
	_py_spin.value = float(it.get("y", 0.0))
	_sx_spin.value = float(it.get("sx", 1.0))
	_sy_spin.value = float(it.get("sy", 1.0))
	_rot_spin.value = float(it.get("rot", 0.0))
	_z_spin.value = float(it.get("z", 0))
	_fliph_chk.button_pressed = bool(it.get("flip_h", false))
	_flipv_chk.button_pressed = bool(it.get("flip_v", false))
	_has_col_chk.button_pressed = bool(it.get("has_col", true))
	_oneway_chk.button_pressed = bool(it.get("col_oneway", false))

	var is_curve: bool = (str(it.get("col_type", "box")) == "curve")
	_col_type_opt.selected = 1 if is_curve else 0
	_box_col_box.visible = not is_curve
	_curve_col_box.visible = is_curve
	_cox_spin.value = float(it.get("col_ox", 0.0))
	_coy_spin.value = float(it.get("col_oy", 0.0))
	_cw_spin.value = float(it.get("col_w", 64.0))
	_ch_spin.value = float(it.get("col_h", 64.0))
	_col_rad_spin.value = float(it.get("col_corner_radius", 0.0))
	_col_steps_spin.value = clampf(float(it.get("col_curve_steps", DEFAULT_CURVE_STEPS)), 3.0, 24.0)
	_syncing_ui = false


func _convert_organic_to_level_data(map_id: int, org: Dictionary) -> Dictionary:
	var items: Array = []
	var poly_idx: int = 0
	for raw_poly in (org.get("outline_polygons", org.get("polygons", [])) as Array):
		var pts_arr: Array = raw_poly as Array
		if pts_arr.size() < 3:
			continue
		poly_idx += 1
		var ctr := Vector2.ZERO
		var vecs: Array[Vector2] = []
		for rp in pts_arr:
			if rp is Array and (rp as Array).size() >= 2:
				var v := Vector2(float(rp[0]), float(rp[1]))
				vecs.append(v)
				ctr += v
		if vecs.size() < 3:
			continue
		ctr /= float(vecs.size())
		var lpts: Array = []
		var lcurves: Array = []
		for v in vecs:
			var lp := v - ctr
			lpts.append([snappedf(lp.x, 0.5), snappedf(lp.y, 0.5)])
			lcurves.append(null)
		items.append({
			"name": "TerrainCurve_%d" % poly_idx,
			"path": "",
			"is_collider_only": true,
			"x": snappedf(ctr.x, 0.5),
			"y": snappedf(ctr.y, 0.5),
			"sx": 1.0,
			"sy": 1.0,
			"rot": 0.0,
			"z": 0,
			"flip_h": false,
			"flip_v": false,
			"has_col": true,
			"col_oneway": false,
			"col_type": "curve",
			"col_pts": lpts,
			"col_curves": lcurves,
			"col_curve_steps": DEFAULT_CURVE_STEPS,
		})
	for raw_ow in (org.get("oneway_platforms", []) as Array):
		var ow := raw_ow as Dictionary
		var x0: float = float(ow.get("x0", 0.0))
		var x1: float = float(ow.get("x1", 0.0))
		var oy: float = float(ow.get("y", 0.0))
		if x1 <= x0 + 8.0:
			continue
		items.append({
			"name": "OneWayBridge",
			"path": "",
			"is_collider_only": true,
			"x": (x0 + x1) * 0.5,
			"y": oy + 9.0,
			"sx": 1.0,
			"sy": 1.0,
			"rot": 0.0,
			"z": 0,
			"flip_h": false,
			"flip_v": false,
			"has_col": true,
			"col_oneway": true,
			"col_type": "box",
			"col_ox": 0.0,
			"col_oy": 0.0,
			"col_w": x1 - x0,
			"col_h": 18.0,
		})
	return {
		"map_id": map_id,
		"name": str(org.get("name", NetworkManager.BASE_MAP_NAMES[map_id] if map_id < NetworkManager.BASE_MAP_NAMES.size() else "Map %d" % map_id)),
		"width": float(org.get("width", 2240.0)),
		"height": float(org.get("height", 1280.0)),
		"entity_scale": float(org.get("entity_scale", 1.0)),
		"camera_zoom_mult": float(org.get("camera_zoom_mult", 1.0)),
		"skip_border_tiles": true,
		"use_organic_shader": true,
		"theme": str(org.get("theme", "moss")),
		"bg_path": str(org.get("bg_path", "")),
		"spawn_points": org.get("spawn_points", []).duplicate(true),
		"walkable_spots": org.get("walkable_spots", []).duplicate(true),
		"crystals": org.get("crystals", []).duplicate(true),
		"items": items,
	}


func _load_level_for_map(map_id: int) -> void:
	_current_map_id = map_id
	_selected_idx = -1
	_selected_indices.clear()
	_selected_markers.clear()
	_undo_stack.clear()
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = true
	if is_instance_valid(_draw_curve_btn) and _draw_curve_btn.button_pressed:
		_draw_curve_btn.set_pressed_no_signal(false)
		_canvas.cancel_draw_curve()
	if is_instance_valid(_place_spawn_btn) and _place_spawn_btn.button_pressed:
		_place_spawn_btn.set_pressed_no_signal(false)
		_canvas.place_spawn_mode = false

	var is_2x: bool = map_id in [3, 5, 7, 11, 12]
	_level_data = {
		"map_id": map_id,
		"width": 4480.0 if is_2x else 2240.0,
		"height": 2496.0 if is_2x else 1248.0,
		"entity_scale": 1.0,
		"camera_zoom_mult": 1.0,
		"bg_path": "",
		"spawn_points": [],
		"items": []
	}
	var loaded_saved: bool = false
	var scene_paths: Array[String] = [
		"%s/level_%d.tscn" % [LEVELS_SCENES_DIR, map_id],
		"%s/level_%d.tscn" % [LEVELS_USR_DIR, map_id],
	]
	for sp in scene_paths:
		if ResourceLoader.exists(sp):
			var packed := ResourceLoader.load(sp, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
			if packed != null:
				var parsed_sc := level_data_from_scene(packed, map_id)
				if not parsed_sc.is_empty():
					_level_data = parsed_sc
					loaded_saved = true
					break
	if not loaded_saved:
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
	if not loaded_saved:
		var org_p: String = "res://assets/data/organic_map_%d.json" % map_id
		if FileAccess.file_exists(org_p):
			var oparsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(org_p))
			if oparsed is Dictionary:
				_level_data = _convert_organic_to_level_data(map_id, oparsed as Dictionary)
				loaded_saved = true
	if not loaded_saved and map_id >= 0 and map_id < NetworkManager.BASE_MAP_NAMES.size():
		var arena_script: GDScript = load("res://scripts/Arena.gd") as GDScript
		if arena_script != null:
			var builtin_data: Dictionary = arena_script.call("export_builtin_level_data", map_id) as Dictionary
			if not builtin_data.is_empty():
				_level_data = builtin_data
	if is_instance_valid(_map_name_edit):
		var def_name: String = NetworkManager.MAP_NAMES[map_id] if map_id < NetworkManager.MAP_NAMES.size() else ("Custom Map %d" % (map_id + 1))
		_map_name_edit.text = str(_level_data.get("name", def_name))
	ensure_default_marker_spawns()
	_sync_inspector()
	_canvas.user_moved_cam = false
	_canvas.fit_view()
	if is_instance_valid(_status_lbl):
		var cnt: int = (_level_data.get("items", []) as Array).size()
		_status_lbl.text = "Loaded %s (%d objects, Entity %.2fx, Zoom %.2fx)" % [
			str(_level_data.get("name", "Map %d" % map_id)),
			cnt,
			float(_level_data.get("entity_scale", 1.0)),
			float(_level_data.get("camera_zoom_mult", 1.0))
		]


func on_tab_shown() -> void:
	if is_instance_valid(_canvas):
		if not _canvas.user_moved_cam:
			_canvas.fit_view()
		_canvas.queue_redraw()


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
	_selected_indices.clear()
	_selected_markers.clear()
	_undo_stack.clear()
	if is_instance_valid(_undo_btn):
		_undo_btn.disabled = true
	var is_2x: bool = (_size_opt.selected == 1) if is_instance_valid(_size_opt) else false
	_level_data = {
		"map_id": new_id,
		"name": new_name,
		"width": 4480.0 if is_2x else 2240.0,
		"height": 2560.0 if is_2x else 1280.0,
		"entity_scale": 1.0,
		"camera_zoom_mult": 1.0,
		"skip_border_tiles": true,
		"bg_path": "",
		"spawn_points": [],
		"health_spawns": [],
		"heal_stations": [],
		"treasure_spawns": [],
		"weapon_spawns": [],
		"throwable_spawns": [],
		"bomb_spawns": [],
		"fan_spawns": [],
		"fan_toggles": [],
		"rocket_spawns": [],
		"rocket_toggles": [],
		"jump_pads": [],
		"portal_spawns": [],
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
	_level_data["map_id"] = _current_map_id
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(LEVELS_SCENES_DIR))
	DirAccess.make_dir_recursive_absolute(LEVELS_USR_DIR)
	var packed: PackedScene = bake_level_to_scene(_level_data)
	var ok_res: bool = false
	if packed != null:
		var res_sc: String = "%s/level_%d.tscn" % [LEVELS_SCENES_DIR, _current_map_id]
		var usr_sc: String = "%s/level_%d.tscn" % [LEVELS_USR_DIR, _current_map_id]
		if ResourceSaver.save(packed, res_sc) == OK:
			ok_res = true
		ResourceSaver.save(packed, usr_sc)
	NetworkManager.reload_custom_maps()
	_refresh_map_dropdown(_current_map_id)
	_status_lbl.text = "Baked level_%d.tscn!" % _current_map_id if ok_res else "Baked level_%d.tscn to user://levels!" % _current_map_id


func _clear_custom_level() -> void:
	_level_data["items"] = []
	_level_data["bg_path"] = ""
	_level_data["spawn_points"] = []
	_level_data["health_spawns"] = []
	_level_data["heal_stations"] = []
	_level_data["treasure_spawns"] = []
	_level_data["weapon_spawns"] = []
	_level_data["throwable_spawns"] = []
	_level_data["bomb_spawns"] = []
	_level_data["fan_spawns"] = []
	_level_data["fan_toggles"] = []
	_level_data["rocket_spawns"] = []
	_level_data["rocket_toggles"] = []
	_level_data["jump_pads"] = []
	_level_data["portal_spawns"] = []
	_selected_idx = -1
	_selected_indices.clear()
	_selected_markers.clear()
	var res_sc: String = ProjectSettings.globalize_path("%s/level_%d.tscn" % [LEVELS_SCENES_DIR, _current_map_id])
	var usr_sc: String = ProjectSettings.globalize_path("%s/level_%d.tscn" % [LEVELS_USR_DIR, _current_map_id])
	if FileAccess.file_exists(res_sc):
		DirAccess.remove_absolute(res_sc)
	if FileAccess.file_exists(usr_sc):
		DirAccess.remove_absolute(usr_sc)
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


static func _load_tex_for_bake(p: String) -> Texture2D:
	if p.is_empty():
		return null
	if ResourceLoader.exists(p):
		var res := ResourceLoader.load(p) as Texture2D
		if res != null:
			return res
	if FileAccess.file_exists(p):
		var img := Image.load_from_file(p)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


static func bake_level_to_scene(data: Dictionary) -> PackedScene:
	var map_id: int = int(data.get("map_id", 0))
	var w: float = float(data.get("width", 2240.0))
	var h: float = float(data.get("height", 1280.0))
	var es: float = clampf(float(data.get("entity_scale", 1.0)), 0.25, 1.50)
	var zoom_m: float = clampf(float(data.get("camera_zoom_mult", 1.0)), 0.50, 4.00)
	var skip_borders: bool = bool(data.get("skip_border_tiles", false))
	var bg_path: String = str(data.get("bg_path", ""))
	var map_name: String = str(data.get("name", "Map %d" % map_id))

	var root := Node2D.new()
	root.name = "Level_%d" % map_id
	root.set_meta("map_id", map_id)
	root.set_meta("map_name", map_name)
	root.set_meta("width", w)
	root.set_meta("height", h)
	root.set_meta("entity_scale", es)
	root.set_meta("camera_zoom_mult", zoom_m)
	root.set_meta("skip_border_tiles", skip_borders)
	root.set_meta("bg_path", bg_path)
	if data.has("water_pools") and data["water_pools"] is Array and not (data["water_pools"] as Array).is_empty():
		root.set_meta("water_pools", (data["water_pools"] as Array).duplicate(true))

	if not bg_path.is_empty():
		var bg_tex := _load_tex_for_bake(bg_path)
		if bg_tex != null:
			var bg_sp := Sprite2D.new()
			bg_sp.name = "Background"
			bg_sp.texture = bg_tex
			bg_sp.centered = false
			var t_sz: Vector2 = bg_tex.get_size()
			bg_sp.scale = Vector2(w / maxf(1.0, t_sz.x), h / maxf(1.0, t_sz.y))
			bg_sp.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			bg_sp.z_index = -10
			root.add_child(bg_sp)
			bg_sp.owner = root

	var items_grp := Node2D.new()
	items_grp.name = "Items"
	root.add_child(items_grp)
	items_grp.owner = root

	var cols_grp := Node2D.new()
	cols_grp.name = "Colliders"
	root.add_child(cols_grp)
	cols_grp.owner = root

	var items: Array = data.get("items", []) as Array
	for idx in range(items.size()):
		var it := items[idx] as Dictionary
		var pos := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
		var sc := Vector2(float(it.get("sx", 1.0)), float(it.get("sy", 1.0)))
		var rot_rad: float = deg_to_rad(float(it.get("rot", 0.0)))
		var z_val: int = clampi(int(it.get("z", 0)), -50, 50)
		var raw_p_str: String = str(it.get("path", "")).to_lower()
		var raw_n_str: String = str(it.get("name", "")).to_lower()
		var is_ramp: bool = raw_p_str.contains("ramp") or raw_n_str.contains("ramp") or raw_p_str.contains("slope") or raw_n_str.contains("slope") or not is_zero_approx(rot_rad)

		var item_node: Node2D = null
		if it.has("parts") and it["parts"] is Array:
			var grp := Node2D.new()
			grp.name = "Item_%d" % idx
			grp.position = pos
			grp.scale = sc
			grp.rotation = rot_rad
			grp.z_index = z_val
			items_grp.add_child(grp)
			grp.owner = root
			var parts_arr: Array = it["parts"] as Array
			for pi in range(parts_arr.size()):
				var pt := parts_arr[pi] as Dictionary
				var ptex := _load_tex_for_bake(str(pt.get("path", "")))
				if ptex != null:
					var sp := Sprite2D.new()
					sp.name = "Part_%d" % pi
					sp.texture = ptex
					sp.position = Vector2(float(pt.get("dx", 0.0)), float(pt.get("dy", 0.0)))
					sp.scale = Vector2(float(pt.get("sx", 1.0)), float(pt.get("sy", 1.0)))
					sp.rotation = deg_to_rad(float(pt.get("rot", 0.0)))
					sp.flip_h = bool(pt.get("flip_h", false))
					sp.flip_v = bool(pt.get("flip_v", false))
					grp.add_child(sp)
					sp.owner = root
			item_node = grp
		elif not bool(it.get("is_collider_only", false)):
			var p: String = str(it.get("path", ""))
			var tex := _load_tex_for_bake(p)
			var has_reg: bool = tex != null and it.has("region") and it["region"] is Array and (it["region"] as Array).size() >= 4
			var reg_rect := Rect2()
			if has_reg:
				var reg: Array = it["region"] as Array
				reg_rect = Rect2(float(reg[0]), float(reg[1]), float(reg[2]), float(reg[3]))
			if tex != null and bool(it.get("tiled", false)):
				var tiled_tex: Texture2D = tex
				if has_reg:
					var at := AtlasTexture.new()
					at.atlas = tex
					at.region = reg_rect
					tiled_tex = at
				var tsz: Vector2 = tiled_tex.get_size() * sc.abs()
				var tr := TextureRect.new()
				tr.name = "Item_%d" % idx
				tr.texture = tiled_tex
				tr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
				tr.stretch_mode = TextureRect.STRETCH_TILE
				tr.size = tsz
				tr.position = pos - tsz * 0.5
				tr.rotation = rot_rad
				tr.flip_h = bool(it.get("flip_h", false))
				tr.flip_v = bool(it.get("flip_v", false))
				tr.z_index = z_val
				tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tr.set_meta("ld_item", it.duplicate(true))
				items_grp.add_child(tr)
				tr.owner = root
			elif tex != null:
				var sp := Sprite2D.new()
				sp.name = "Item_%d" % idx
				sp.texture = tex
				if has_reg:
					sp.region_enabled = true
					sp.region_rect = reg_rect
				sp.position = pos
				sp.scale = sc
				sp.rotation = rot_rad
				sp.flip_h = bool(it.get("flip_h", false))
				sp.flip_v = bool(it.get("flip_v", false))
				sp.z_index = z_val
				items_grp.add_child(sp)
				sp.owner = root
				item_node = sp
		else:
			var col_holder := Node2D.new()
			col_holder.name = "Item_%d" % idx
			col_holder.position = pos
			col_holder.scale = sc
			col_holder.rotation = rot_rad
			col_holder.z_index = z_val
			items_grp.add_child(col_holder)
			col_holder.owner = root
			item_node = col_holder

		if item_node != null:
			item_node.set_meta("ld_item", it.duplicate(true))

		if bool(it.get("has_col", true)):
			var is_ow: bool = bool(it.get("col_oneway", false))
			var ctype: String = str(it.get("col_type", "box"))
			var cradius: float = float(it.get("col_corner_radius", 0.0))
			if ctype == "curve" or cradius > 0.5 or not is_zero_approx(rot_rad):
				var world_poly: PackedVector2Array = build_collider_polygon(it)
				var pieces: Array[PackedVector2Array] = sanitize_solid_polygon(world_poly)
				if not pieces.is_empty():
					var pbody := StaticBody2D.new()
					pbody.name = "Col_%d" % idx
					pbody.collision_layer = 1
					pbody.collision_mask = 0
					if is_ow:
						pbody.add_to_group("oneway_platforms")
					elif is_ramp:
						pbody.add_to_group("slippery_ramps")
					pbody.set_meta("world_poly", world_poly)
					cols_grp.add_child(pbody)
					pbody.owner = root
					for pi in range(pieces.size()):
						var cpoly := CollisionPolygon2D.new()
						cpoly.name = "Poly_%d" % pi
						cpoly.build_mode = CollisionPolygon2D.BUILD_SOLIDS
						cpoly.polygon = pieces[pi]
						if is_ow:
							cpoly.one_way_collision = true
							cpoly.one_way_collision_margin = maxf(4.0, 10.0 * es)
						pbody.add_child(cpoly)
						cpoly.owner = root
			else:
				var cw: float = maxf(8.0, float(it.get("col_w", 64.0)))
				var ch: float = maxf(8.0, float(it.get("col_h", 64.0)))
				var c_ctr := pos + Vector2(float(it.get("col_ox", 0.0)), float(it.get("col_oy", 0.0)))
				var body := StaticBody2D.new()
				body.name = "Col_%d" % idx
				body.position = c_ctr
				body.collision_layer = 1
				body.collision_mask = 0
				if is_ow:
					body.add_to_group("oneway_platforms")
				elif is_ramp:
					body.add_to_group("slippery_ramps")
				cols_grp.add_child(body)
				body.owner = root
				var col := CollisionShape2D.new()
				col.name = "Shape"
				var shape := RectangleShape2D.new()
				shape.size = Vector2(cw, ch)
				col.shape = shape
				if is_ow:
					col.one_way_collision = true
					col.one_way_collision_margin = maxf(4.0, 10.0 * es)
				body.add_child(col)
				col.owner = root

	var markers_grp := Node2D.new()
	markers_grp.name = "Markers"
	root.add_child(markers_grp)
	markers_grp.owner = root

	var all_marker_keys: Array[String] = []
	for mt in MARKER_TYPES:
		all_marker_keys.append(str(mt.get("key", "")))
	all_marker_keys.append("walkable_spots")
	all_marker_keys.append("crystals")
	for mk in all_marker_keys:
		var arr: Array = data.get(mk, []) as Array
		if arr.is_empty():
			continue
		var sub := Node2D.new()
		sub.name = mk
		markers_grp.add_child(sub)
		sub.owner = root
		for mi in range(arr.size()):
			var raw_pt: Variant = arr[mi]
			if raw_pt is Array and (raw_pt as Array).size() >= 2:
				var m2d := Marker2D.new()
				m2d.name = "M_%d" % mi
				m2d.position = Vector2(float(raw_pt[0]), float(raw_pt[1]))
				sub.add_child(m2d)
				m2d.owner = root

	var packed := PackedScene.new()
	packed.pack(root)
	root.free()
	return packed


static func level_data_from_scene(packed: PackedScene, fallback_id: int = 0) -> Dictionary:
	if packed == null:
		return {}
	var root := packed.instantiate() as Node2D
	if root == null:
		return {}
	var out: Dictionary = {
		"map_id": int(root.get_meta("map_id", fallback_id)),
		"name": str(root.get_meta("map_name", "Map %d" % fallback_id)),
		"width": float(root.get_meta("width", 2240.0)),
		"height": float(root.get_meta("height", 1280.0)),
		"entity_scale": float(root.get_meta("entity_scale", 1.0)),
		"camera_zoom_mult": float(root.get_meta("camera_zoom_mult", 1.0)),
		"skip_border_tiles": bool(root.get_meta("skip_border_tiles", false)),
		"bg_path": str(root.get_meta("bg_path", "")),
		"items": [],
	}
	if root.has_meta("water_pools"):
		out["water_pools"] = (root.get_meta("water_pools") as Array).duplicate(true)

	var items_arr: Array = []
	var items_grp := root.get_node_or_null("Items")
	if items_grp != null:
		for ch in items_grp.get_children():
			var it: Dictionary = {}
			if ch.has_meta("ld_item") and ch.get_meta("ld_item") is Dictionary:
				it = (ch.get_meta("ld_item") as Dictionary).duplicate(true)
			if ch is Sprite2D:
				var sp := ch as Sprite2D
				it["x"] = snappedf(sp.position.x, 0.5)
				it["y"] = snappedf(sp.position.y, 0.5)
				it["sx"] = sp.scale.x
				it["sy"] = sp.scale.y
				it["rot"] = snappedf(rad_to_deg(sp.rotation), 0.1)
				it["z"] = sp.z_index
				it["flip_h"] = sp.flip_h
				it["flip_v"] = sp.flip_v
				if sp.texture != null and not sp.texture.resource_path.is_empty():
					it["path"] = sp.texture.resource_path
				if sp.region_enabled:
					it["region"] = [sp.region_rect.position.x, sp.region_rect.position.y, sp.region_rect.size.x, sp.region_rect.size.y]
			elif ch is TextureRect:
				var tr := ch as TextureRect
				it["tiled"] = true
				it["x"] = snappedf(tr.position.x + tr.size.x * 0.5, 0.5)
				it["y"] = snappedf(tr.position.y + tr.size.y * 0.5, 0.5)
				it["rot"] = snappedf(rad_to_deg(tr.rotation), 0.1)
				it["z"] = tr.z_index
				it["flip_h"] = tr.flip_h
				it["flip_v"] = tr.flip_v
			elif ch is Node2D:
				var n2 := ch as Node2D
				it["x"] = snappedf(n2.position.x, 0.5)
				it["y"] = snappedf(n2.position.y, 0.5)
				it["sx"] = n2.scale.x
				it["sy"] = n2.scale.y
				it["rot"] = snappedf(rad_to_deg(n2.rotation), 0.1)
				it["z"] = n2.z_index
			if not it.is_empty():
				items_arr.append(it)
	out["items"] = items_arr

	var markers_grp := root.get_node_or_null("Markers")
	if markers_grp != null:
		for sub in markers_grp.get_children():
			var pts: Array = []
			for m in sub.get_children():
				if m is Node2D:
					var mp := (m as Node2D).position
					pts.append([snappedf(mp.x, 0.5), snappedf(mp.y, 0.5)])
			out[sub.name] = pts

	root.free()
	return out


class _AssetDragRow extends HBoxContainer:
	var owner_panel: LevelDesignerPanel
	var asset_path: String = ""
	var asset_name: String = ""
	var tex: Texture2D

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and owner_panel != null:
				owner_panel.begin_palette_drag(asset_path, tex, mb.global_position)

	func _get_drag_data(_at_position: Vector2) -> Variant:
		var preview := TextureRect.new()
		preview.texture = tex
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	var show_player_ref: bool = true
	var show_curve_handles: bool = false
	var user_moved_cam: bool = false

	var draw_curve_mode: bool = false
	var draft_curve_pts: Array[Vector2] = []
	var _hover_world: Vector2 = Vector2.ZERO
	var _hover_screen: Vector2 = Vector2.ZERO
	var _hover_vtx_idx: int = -1
	var _hover_edge_idx: int = -1
	var _hover_edge_t: float = 0.5
	var _hover_edge_world: Vector2 = Vector2.ZERO
	var _hover_curve_mid_idx: int = -1
	var _hover_snap_dup_dir: int = -1
	var place_spawn_mode: bool = false

	var _drag_mode: String = "" # "pan", "move", "scale", "multi_scale", "marquee", "col_br", "curve_vtx", "curve_mid", "spawn"
	var _drag_curve_idx: int = -1
	var _drag_marker_key: String = ""
	var _drag_marker_idx: int = -1
	var _drag_start_mouse: Vector2 = Vector2.ZERO
	var _drag_start_val: Vector2 = Vector2.ZERO
	var _drag_start_scale: Vector2 = Vector2.ONE
	var _drag_prev_local: Vector2 = Vector2.ZERO
	var _multi_drag_start: Dictionary = {}
	var _multi_scale_anchor: Vector2 = Vector2.ZERO
	var _multi_scale_orig_size: Vector2 = Vector2.ONE
	var _marquee_start_scr: Vector2 = Vector2.ZERO
	var _marquee_end_scr: Vector2 = Vector2.ZERO
	var _marquee_add_mode: bool = false
	var _multi_spawn_start: Dictionary = {}

	func _get_item_world_rect(it: Dictionary) -> Rect2:
		if bool(it.get("is_collider_only", false)):
			var poly := LevelDesignerPanel.build_collider_polygon(it)
			if poly.size() >= 3:
				var min_p := poly[0]
				var max_p := poly[0]
				for pt in poly:
					min_p.x = minf(min_p.x, pt.x)
					min_p.y = minf(min_p.y, pt.y)
					max_p.x = maxf(max_p.x, pt.x)
					max_p.y = maxf(max_p.y, pt.y)
				return Rect2(min_p, max_p - min_p)
			var cw := float(it.get("col_w", 64.0))
			var ch := float(it.get("col_h", 64.0))
			var c_ctr := Vector2(float(it.get("x", 0.0)) + float(it.get("col_ox", 0.0)), float(it.get("y", 0.0)) + float(it.get("col_oy", 0.0)))
			return Rect2(c_ctr - Vector2(cw, ch) * 0.5, Vector2(cw, ch))
		var sz: Vector2 = owner_panel.get_item_size(it)
		return Rect2(Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0))) - sz * 0.5, sz)

	func _get_multi_selection_bounds(items: Array) -> Rect2:
		var has_any := false
		var min_v := Vector2(INF, INF)
		var max_v := Vector2(-INF, -INF)
		for idx in owner_panel._selected_indices:
			if idx < 0 or idx >= items.size():
				continue
			var r := _get_item_world_rect(items[idx] as Dictionary)
			min_v.x = minf(min_v.x, r.position.x)
			min_v.y = minf(min_v.y, r.position.y)
			max_v.x = maxf(max_v.x, r.end.x)
			max_v.y = maxf(max_v.y, r.end.y)
			has_any = true
		for sel_m in owner_panel._selected_markers:
			var m_key: String = str(sel_m.get("key", ""))
			var s_idx: int = int(sel_m.get("idx", -1))
			var sp_arr: Array = owner_panel._level_data.get(m_key, []) as Array
			if s_idx < 0 or s_idx >= sp_arr.size():
				continue
			var sp_raw: Variant = sp_arr[s_idx]
			if sp_raw is Array and (sp_raw as Array).size() >= 2:
				var sx := float(sp_raw[0])
				var sy := float(sp_raw[1])
				min_v.x = minf(min_v.x, sx - 18.0)
				min_v.y = minf(min_v.y, sy - 18.0)
				max_v.x = maxf(max_v.x, sx + 18.0)
				max_v.y = maxf(max_v.y, sy + 18.0)
				has_any = true
		if not has_any:
			return Rect2()
		return Rect2(min_v, Vector2(maxf(8.0, max_v.x - min_v.x), maxf(8.0, max_v.y - min_v.y)))

	func _snapshot_multi_drag(items: Array) -> void:
		_multi_drag_start.clear()
		for idx in owner_panel._selected_indices:
			if idx < 0 or idx >= items.size():
				continue
			var it := items[idx] as Dictionary
			_multi_drag_start[idx] = {
				"x": float(it.get("x", 0.0)),
				"y": float(it.get("y", 0.0)),
				"sx": float(it.get("sx", 1.0)),
				"sy": float(it.get("sy", 1.0)),
				"col_ox": float(it.get("col_ox", 0.0)),
				"col_oy": float(it.get("col_oy", 0.0)),
				"col_w": float(it.get("col_w", 64.0)),
				"col_h": float(it.get("col_h", 64.0)),
				"col_corner_radius": float(it.get("col_corner_radius", 0.0)),
				"col_pts": (it.get("col_pts", []) as Array).duplicate(true),
				"col_curves": (it.get("col_curves", []) as Array).duplicate(true),
			}
		_multi_spawn_start.clear()
		for sel_m in owner_panel._selected_markers:
			var m_key: String = str(sel_m.get("key", ""))
			var s_idx: int = int(sel_m.get("idx", -1))
			var sp_arr: Array = owner_panel._level_data.get(m_key, []) as Array
			if s_idx < 0 or s_idx >= sp_arr.size():
				continue
			var sp_raw: Variant = sp_arr[s_idx]
			if sp_raw is Array and (sp_raw as Array).size() >= 2:
				_multi_spawn_start["%s:%d" % [m_key, s_idx]] = {
					"key": m_key,
					"idx": s_idx,
					"pos": Vector2(float(sp_raw[0]), float(sp_raw[1])),
				}

	func _apply_multi_scale(items: Array, wp: Vector2) -> void:
		var cur_span: Vector2 = wp - _multi_scale_anchor
		var orig_diag: float = maxf(24.0, _multi_scale_orig_size.length())
		var proj: float = cur_span.dot(_multi_scale_orig_size.normalized())
		var f: float = clampf(proj / orig_diag, 0.15, 6.0)
		for m_idx_v in _multi_drag_start.keys():
			var m_idx: int = int(m_idx_v)
			if m_idx < 0 or m_idx >= items.size():
				continue
			var mst: Dictionary = _multi_drag_start[m_idx] as Dictionary
			var mit: Dictionary = items[m_idx] as Dictionary
			mit["x"] = snappedf(_multi_scale_anchor.x + (float(mst["x"]) - _multi_scale_anchor.x) * f, 0.5)
			mit["y"] = snappedf(_multi_scale_anchor.y + (float(mst["y"]) - _multi_scale_anchor.y) * f, 0.5)
			mit["sx"] = maxf(0.05, snappedf(float(mst["sx"]) * f, 0.01))
			mit["sy"] = maxf(0.05, snappedf(float(mst["sy"]) * f, 0.01))
			mit["col_ox"] = snappedf(float(mst["col_ox"]) * f, 0.5)
			mit["col_oy"] = snappedf(float(mst["col_oy"]) * f, 0.5)
			mit["col_w"] = maxf(8.0, snappedf(float(mst["col_w"]) * f, 0.5))
			mit["col_h"] = maxf(8.0, snappedf(float(mst["col_h"]) * f, 0.5))
			mit["col_corner_radius"] = maxf(0.0, snappedf(float(mst.get("col_corner_radius", 0.0)) * f, 0.5))
			var orig_pts: Array = mst.get("col_pts", []) as Array
			if orig_pts.size() >= 3:
				var new_pts: Array = []
				for op in orig_pts:
					if op is Array and (op as Array).size() >= 2:
						new_pts.append([snappedf(float(op[0]) * f, 0.5), snappedf(float(op[1]) * f, 0.5)])
				mit["col_pts"] = new_pts
			var orig_curves: Array = mst.get("col_curves", []) as Array
			if not orig_curves.is_empty():
				var new_curves: Array = []
				for oc in orig_curves:
					if oc is Array and (oc as Array).size() >= 2:
						new_curves.append([snappedf(float(oc[0]) * f, 0.5), snappedf(float(oc[1]) * f, 0.5)])
					else:
						new_curves.append(null)
				mit["col_curves"] = new_curves
		for sk in _multi_spawn_start.keys():
			var rec: Dictionary = _multi_spawn_start[sk] as Dictionary
			var m_key: String = str(rec.get("key", ""))
			var s_idx: int = int(rec.get("idx", -1))
			var sp_arr: Array = owner_panel._level_data.get(m_key, []) as Array
			if s_idx >= 0 and s_idx < sp_arr.size():
				var orig_sp: Vector2 = rec.get("pos", Vector2.ZERO) as Vector2
				sp_arr[s_idx] = [
					snappedf(_multi_scale_anchor.x + (orig_sp.x - _multi_scale_anchor.x) * f, 0.5),
					snappedf(_multi_scale_anchor.y + (orig_sp.y - _multi_scale_anchor.y) * f, 0.5),
				]

	func _init() -> void:
		clip_contents = true
		mouse_filter = Control.MOUSE_FILTER_STOP

	func start_draw_curve() -> void:
		draw_curve_mode = true
		draft_curve_pts.clear()
		_drag_mode = ""
		queue_redraw()

	func cancel_draw_curve() -> void:
		draw_curve_mode = false
		draft_curve_pts.clear()
		queue_redraw()

	func pop_draft_curve_point() -> void:
		if not draft_curve_pts.is_empty():
			draft_curve_pts.remove_at(draft_curve_pts.size() - 1)
			queue_redraw()

	func adjust_zoom(mult: float, anchor: Vector2 = Vector2.INF) -> void:
		var center: Vector2 = anchor if anchor != Vector2.INF else (size * 0.5)
		var before := (center - cam_offset) / cam_zoom
		cam_zoom = clampf(cam_zoom * mult, 0.14, 6.0)
		cam_offset = center - before * cam_zoom
		user_moved_cam = true
		queue_redraw()

	func fit_view() -> void:
		if owner_panel == null:
			return
		var w: float = float(owner_panel._level_data.get("width", 2240.0))
		var h: float = float(owner_panel._level_data.get("height", 1280.0))
		var avail: Vector2 = size if size.x > 10.0 else Vector2(820, 560)
		cam_zoom = clampf(minf((avail.x - 40.0) / maxf(1.0, w), (avail.y - 40.0) / maxf(1.0, h)), 0.14, 2.5)
		cam_offset = (avail - Vector2(w, h) * cam_zoom) * 0.5
		user_moved_cam = false
		queue_redraw()

	func get_view_center_world() -> Vector2:
		return (size * 0.5 - cam_offset) / cam_zoom

	func _to_world(screen_pos: Vector2) -> Vector2:
		return (screen_pos - cam_offset) / cam_zoom

	func _to_screen(world_pos: Vector2) -> Vector2:
		return cam_offset + world_pos * cam_zoom

	func _item_local_to_world(it: Dictionary, lp: Vector2) -> Vector2:
		var pos := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
		var rot_rad: float = deg_to_rad(float(it.get("rot", 0.0)))
		return pos + (lp.rotated(rot_rad) if not is_zero_approx(rot_rad) else lp)

	func _world_to_item_local(it: Dictionary, wp: Vector2) -> Vector2:
		var pos := Vector2(float(it.get("x", 0.0)), float(it.get("y", 0.0)))
		var rot_rad: float = deg_to_rad(float(it.get("rot", 0.0)))
		var rel: Vector2 = wp - pos
		return rel.rotated(-rot_rad) if not is_zero_approx(rot_rad) else rel

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		return data is Dictionary and str((data as Dictionary).get("type", "")) == "level_asset"

	func _drop_data(at_position: Vector2, data: Variant) -> void:
		if owner_panel != null and data is Dictionary:
			var wp := _to_world(at_position)
			if snap_enabled:
				wp = Vector2(round(wp.x / 32.0) * 32.0, round(wp.y / 32.0) * 32.0)
			owner_panel.add_item_at(str((data as Dictionary)["path"]), wp)

	func _find_marker_at(pos: Vector2) -> Dictionary:
		var best_dist: float = 20.0
		var best_hit: Dictionary = {}
		var e_scale: float = float(owner_panel._level_data.get("entity_scale", 1.0))
		var cap_r: float = 22.0 * e_scale * cam_zoom
		var cap_h: float = 84.0 * e_scale * cam_zoom
		for mt in LevelDesignerPanel.MARKER_TYPES:
			var m_key: String = str(mt.get("key", ""))
			var sp_arr: Array = owner_panel._level_data.get(m_key, []) as Array
			for i in range(sp_arr.size()):
				var sp: Variant = sp_arr[i]
				if sp is Array and (sp as Array).size() >= 2:
					var s_scr: Vector2 = _to_screen(Vector2(float(sp[0]), float(sp[1])))
					var d: float = pos.distance_to(s_scr)
					if m_key == "spawn_points" and show_player_ref:
						var body_c := s_scr + Vector2(0.0, -11.0 * e_scale * cam_zoom)
						if absf(pos.x - body_c.x) <= cap_r and absf(pos.y - body_c.y) <= cap_h * 0.5:
							d = minf(d, 10.0)
					if d <= best_dist:
						best_dist = d
						best_hit = {"key": m_key, "idx": i}
		return best_hit

	func _find_curve_edge_hit(it: Dictionary, pos: Vector2) -> Dictionary:
		var raw_pts: Array = it.get("col_pts", []) as Array
		var curves: Array = it.get("col_curves", []) as Array
		var n: int = raw_pts.size()
		if n < 3:
			return {}
		var best_edge: int = -1
		var best_t: float = 0.5
		var best_dist: float = 11.0
		var best_a := Vector2.ZERO
		var best_b := Vector2.ZERO
		var best_ctrl: Variant = null
		for i in range(n):
			var a_l := Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))
			var b_l := Vector2(float(raw_pts[(i + 1) % n][0]), float(raw_pts[(i + 1) % n][1]))
			var ctrl: Variant = curves[i] if i < curves.size() else null
			var prev_scr: Vector2 = _to_screen(_item_local_to_world(it, a_l))
			var seg_steps: int = 12 if (ctrl is Array and (ctrl as Array).size() >= 2) else 1
			for si in range(1, seg_steps + 1):
				var t0: float = float(si - 1) / float(seg_steps)
				var t1: float = float(si) / float(seg_steps)
				var p1_scr: Vector2 = _to_screen(_item_local_to_world(it, LevelDesignerPanel.eval_curve_point(a_l, b_l, ctrl, t1)))
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(pos, prev_scr, p1_scr)
				var d: float = pos.distance_to(closest)
				if d < best_dist:
					best_dist = d
					var seg_len: float = prev_scr.distance_to(p1_scr)
					var frac: float = (closest.distance_to(prev_scr) / seg_len) if seg_len > 0.01 else 0.5
					best_edge = i
					best_t = lerpf(t0, t1, frac)
					best_a = a_l
					best_b = b_l
					best_ctrl = ctrl
				prev_scr = p1_scr
		if best_edge >= 0:
			var local_pt: Vector2 = LevelDesignerPanel.eval_curve_point(best_a, best_b, best_ctrl, best_t)
			var world_pt: Vector2 = _item_local_to_world(it, local_pt)
			return {"edge": best_edge, "t": best_t, "world_pt": world_pt}
		return {}

	func _update_polygon_hover(screen_pos: Vector2) -> void:
		_hover_vtx_idx = -1
		_hover_edge_idx = -1
		_hover_curve_mid_idx = -1
		if draw_curve_mode or place_spawn_mode or not show_colliders or owner_panel == null:
			return
		var items: Array = owner_panel._level_data.get("items", []) as Array
		if owner_panel._selected_idx < 0 or owner_panel._selected_idx >= items.size():
			return
		var sel: Dictionary = items[owner_panel._selected_idx] as Dictionary
		if not bool(sel.get("has_col", true)) or str(sel.get("col_type", "box")) != "curve":
			return
		var raw_pts: Array = sel.get("col_pts", []) as Array
		var curves: Array = sel.get("col_curves", []) as Array
		var n: int = raw_pts.size()
		if n < 3:
			return
		var best_v: int = -1
		var best_vd: float = 10.5
		for i in range(n):
			var v_scr: Vector2 = _to_screen(_item_local_to_world(sel, Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))))
			var vd: float = screen_pos.distance_to(v_scr)
			if vd <= best_vd:
				best_vd = vd
				best_v = i
		if best_v >= 0:
			_hover_vtx_idx = best_v
			return
		if show_curve_handles:
			var best_m: int = -1
			var best_md: float = 10.0
			for i in range(n):
				var a_l := Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))
				var b_l := Vector2(float(raw_pts[(i + 1) % n][0]), float(raw_pts[(i + 1) % n][1]))
				var ctrl: Variant = curves[i] if i < curves.size() else null
				var m_scr: Vector2 = _to_screen(_item_local_to_world(sel, LevelDesignerPanel.eval_curve_midpoint(a_l, b_l, ctrl)))
				var md: float = screen_pos.distance_to(m_scr)
				if md <= best_md:
					best_md = md
					best_m = i
			if best_m >= 0:
				_hover_curve_mid_idx = best_m
				return
		var e_hit := _find_curve_edge_hit(sel, screen_pos)
		if not e_hit.is_empty():
			_hover_edge_idx = int(e_hit["edge"])
			_hover_edge_t = float(e_hit["t"])
			_hover_edge_world = e_hit["world_pt"] as Vector2

	func _gui_input(event: InputEvent) -> void:
		if owner_panel == null:
			return
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed:
				grab_focus()
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
				adjust_zoom(1.12, mb.position)
				return
			if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
				adjust_zoom(0.89, mb.position)
				return
			if mb.button_index == MOUSE_BUTTON_RIGHT:
				if mb.pressed:
					if draw_curve_mode:
						if draft_curve_pts.size() >= 3:
							owner_panel._finish_draw_curve()
						else:
							owner_panel._cancel_draw_curve()
						return
					var is_alt_r: bool = mb.alt_pressed or Input.is_key_pressed(KEY_ALT)
					if _try_right_click_handle(mb.position, is_alt_r):
						return
					_drag_mode = "pan"
					_drag_start_mouse = mb.position
					_drag_start_val = cam_offset
				else:
					_drag_mode = ""
				return
			if mb.button_index == MOUSE_BUTTON_MIDDLE:
				if mb.pressed:
					_drag_mode = "pan"
					_drag_start_mouse = mb.position
					_drag_start_val = cam_offset
				else:
					_drag_mode = ""
				return
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					_handle_left_press(mb)
				else:
					if _drag_mode == "marquee":
						var mw_a := _to_world(_marquee_start_scr)
						var mw_b := _to_world(_marquee_end_scr)
						var m_rect := Rect2(Vector2(minf(mw_a.x, mw_b.x), minf(mw_a.y, mw_b.y)), Vector2(absf(mw_b.x - mw_a.x), absf(mw_b.y - mw_a.y)))
						if m_rect.size.x >= 4.0 or m_rect.size.y >= 4.0:
							var items_m: Array = owner_panel._level_data.get("items", []) as Array
							if not _marquee_add_mode:
								owner_panel._selected_indices.clear()
								owner_panel._selected_markers.clear()
							for mi in range(items_m.size()):
								var ir := _get_item_world_rect(items_m[mi] as Dictionary)
								if m_rect.intersects(ir) and not (mi in owner_panel._selected_indices):
									owner_panel._selected_indices.append(mi)
							var m_rect_sp := m_rect.grow(10.0)
							for mt in LevelDesignerPanel.MARKER_TYPES:
								var m_key: String = str(mt.get("key", ""))
								var sp_arr_m: Array = owner_panel._level_data.get(m_key, []) as Array
								for si in range(sp_arr_m.size()):
									var sp_raw: Variant = sp_arr_m[si]
									if sp_raw is Array and (sp_raw as Array).size() >= 2:
										var swp := Vector2(float(sp_raw[0]), float(sp_raw[1]))
										if m_rect_sp.has_point(swp):
											owner_panel.add_marker_selected(m_key, si)
							owner_panel._selected_idx = owner_panel._selected_indices[owner_panel._selected_indices.size() - 1] if not owner_panel._selected_indices.is_empty() else -1
							owner_panel._sync_inspector()
							var total_m: int = owner_panel._selected_indices.size() + owner_panel._selected_markers.size()
							if is_instance_valid(owner_panel._status_lbl) and total_m >= 2:
								owner_panel._status_lbl.text = "Selected %d objects & %d markers — drag to move all or drag bottom-right handle to resize all" % [owner_panel._selected_indices.size(), owner_panel._selected_markers.size()]
					_drag_mode = ""
					_drag_curve_idx = -1
					_drag_marker_key = ""
					_drag_marker_idx = -1
					_multi_drag_start.clear()
					_multi_spawn_start.clear()
					_hover_screen = mb.position
					_update_polygon_hover(mb.position)
					queue_redraw()
		elif event is InputEventMouseMotion:
			var mm := event as InputEventMouseMotion
			_hover_screen = mm.position
			_hover_world = _to_world(mm.position)
			if snap_enabled:
				_hover_world = Vector2(round(_hover_world.x / 16.0) * 16.0, round(_hover_world.y / 16.0) * 16.0)
			if _drag_mode.is_empty():
				_update_polygon_hover(mm.position)
				_hover_snap_dup_dir = _hit_snap_dup_button(mm.position)
				if draw_curve_mode or owner_panel._selected_idx >= 0:
					queue_redraw()
				return
			if _drag_mode == "pan":
				cam_offset = _drag_start_val + (mm.position - _drag_start_mouse)
				user_moved_cam = true
				queue_redraw()
			elif _drag_mode == "marquee":
				_marquee_end_scr = mm.position
				queue_redraw()
			elif _drag_mode == "multi_scale":
				var items_ms: Array = owner_panel._level_data.get("items", []) as Array
				_apply_multi_scale(items_ms, _to_world(mm.position))
				owner_panel._sync_inspector()
				queue_redraw()
			elif _drag_mode == "multi_move_spawn":
				var delta_s := _to_world(mm.position) - _to_world(_drag_start_mouse)
				if snap_enabled:
					delta_s = Vector2(round(delta_s.x / 16.0) * 16.0, round(delta_s.y / 16.0) * 16.0)
				var items_mm: Array = owner_panel._level_data.get("items", []) as Array
				for m_idx_v in _multi_drag_start.keys():
					var m_idx: int = int(m_idx_v)
					if m_idx < 0 or m_idx >= items_mm.size():
						continue
					var mst: Dictionary = _multi_drag_start[m_idx] as Dictionary
					var mit: Dictionary = items_mm[m_idx] as Dictionary
					mit["x"] = snappedf(float(mst["x"]) + delta_s.x, 0.5)
					mit["y"] = snappedf(float(mst["y"]) + delta_s.y, 0.5)
				for sk in _multi_spawn_start.keys():
					var rec: Dictionary = _multi_spawn_start[sk] as Dictionary
					var m_key: String = str(rec.get("key", ""))
					var s_idx: int = int(rec.get("idx", -1))
					var sp_arr_mm: Array = owner_panel._level_data.get(m_key, []) as Array
					if s_idx >= 0 and s_idx < sp_arr_mm.size():
						var orig_sp: Vector2 = rec.get("pos", Vector2.ZERO) as Vector2
						sp_arr_mm[s_idx] = [snappedf(orig_sp.x + delta_s.x, 0.5), snappedf(orig_sp.y + delta_s.y, 0.5)]
				owner_panel._sync_inspector()
				queue_redraw()
			elif _drag_mode == "spawn":
				var sp_arr: Array = owner_panel._level_data.get(_drag_marker_key, []) as Array
				if _drag_marker_idx >= 0 and _drag_marker_idx < sp_arr.size():
					var wp_s := _drag_start_val + (_to_world(mm.position) - _to_world(_drag_start_mouse))
					if snap_enabled:
						wp_s = Vector2(round(wp_s.x / 16.0) * 16.0, round(wp_s.y / 16.0) * 16.0)
					sp_arr[_drag_marker_idx] = [snappedf(wp_s.x, 0.5), snappedf(wp_s.y, 0.5)]
					queue_redraw()
			elif owner_panel._selected_idx >= 0:
				var items: Array = owner_panel._level_data.get("items", []) as Array
				if owner_panel._selected_idx >= items.size():
					return
				var it: Dictionary = items[owner_panel._selected_idx] as Dictionary
				var wp := _to_world(mm.position)
				var sp := _to_world(_drag_start_mouse)
				var d := wp - sp
				if _drag_mode == "curve_vtx":
					var raw_pts: Array = it.get("col_pts", []) as Array
					var curves: Array = it.get("col_curves", []) as Array
					var n: int = raw_pts.size()
					if _drag_curve_idx >= 0 and _drag_curve_idx < n:
						var lp: Vector2 = _world_to_item_local(it, wp)
						if snap_enabled:
							lp = Vector2(round(lp.x / 8.0) * 8.0, round(lp.y / 8.0) * 8.0)
						var dv: Vector2 = lp - _drag_prev_local
						_drag_prev_local = lp
						raw_pts[_drag_curve_idx] = [snappedf(lp.x, 0.5), snappedf(lp.y, 0.5)]
						var prev_e: int = (_drag_curve_idx - 1 + n) % n
						for ei in [prev_e, _drag_curve_idx]:
							if ei < curves.size() and curves[ei] is Array and (curves[ei] as Array).size() >= 2:
								var c := Vector2(float(curves[ei][0]), float(curves[ei][1])) + dv * 0.5
								curves[ei] = [snappedf(c.x, 0.5), snappedf(c.y, 0.5)]
						it["col_pts"] = raw_pts
						it["col_curves"] = curves
				elif _drag_mode == "curve_mid":
					var raw_pts: Array = it.get("col_pts", []) as Array
					var curves: Array = it.get("col_curves", []) as Array
					var n: int = raw_pts.size()
					if _drag_curve_idx >= 0 and _drag_curve_idx < n:
						while curves.size() < n:
							curves.append(null)
						var a_l := Vector2(float(raw_pts[_drag_curve_idx][0]), float(raw_pts[_drag_curve_idx][1]))
						var b_l := Vector2(float(raw_pts[(_drag_curve_idx + 1) % n][0]), float(raw_pts[(_drag_curve_idx + 1) % n][1]))
						var mid_l: Vector2 = _world_to_item_local(it, wp)
						var ctrl_l: Vector2 = LevelDesignerPanel.ctrl_from_midpoint(a_l, b_l, mid_l)
						curves[_drag_curve_idx] = [snappedf(ctrl_l.x, 0.5), snappedf(ctrl_l.y, 0.5)]
						it["col_curves"] = curves
				elif _drag_mode == "move":
					var nx := _drag_start_val.x + d.x
					var ny := _drag_start_val.y + d.y
					if snap_enabled:
						nx = round(nx / 32.0) * 32.0
						ny = round(ny / 32.0) * 32.0
					if _multi_drag_start.size() <= 1 and not bool(it.get("is_collider_only", false)):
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
							if bool(oit.get("is_collider_only", false)):
								continue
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
					if _multi_drag_start.size() >= 2 or not _multi_spawn_start.is_empty():
						var delta_m := Vector2(nx - _drag_start_val.x, ny - _drag_start_val.y)
						for m_idx_v in _multi_drag_start.keys():
							var m_idx: int = int(m_idx_v)
							if m_idx < 0 or m_idx >= items.size():
								continue
							var mst: Dictionary = _multi_drag_start[m_idx] as Dictionary
							var mit: Dictionary = items[m_idx] as Dictionary
							mit["x"] = snappedf(float(mst["x"]) + delta_m.x, 0.5)
							mit["y"] = snappedf(float(mst["y"]) + delta_m.y, 0.5)
						for sk in _multi_spawn_start.keys():
							var rec: Dictionary = _multi_spawn_start[sk] as Dictionary
							var m_key: String = str(rec.get("key", ""))
							var s_idx: int = int(rec.get("idx", -1))
							var sp_arr_mv: Array = owner_panel._level_data.get(m_key, []) as Array
							if s_idx >= 0 and s_idx < sp_arr_mv.size():
								var orig_sp: Vector2 = rec.get("pos", Vector2.ZERO) as Vector2
								sp_arr_mv[s_idx] = [snappedf(orig_sp.x + delta_m.x, 0.5), snappedf(orig_sp.y + delta_m.y, 0.5)]
					else:
						it["x"] = nx
						it["y"] = ny
				elif _drag_mode == "multi_scale":
					_apply_multi_scale(items, wp)
				elif _drag_mode == "scale":
					var factor: float = clampf(1.0 + (d.x + d.y) * 0.005, 0.1, 8.0)
					var new_sx: float = maxf(0.05, snappedf(_drag_start_scale.x * factor, 0.05))
					var new_sy: float = maxf(0.05, snappedf(_drag_start_scale.y * factor, 0.05))
					it["sx"] = new_sx
					it["sy"] = new_sy
					if _multi_drag_start.has(owner_panel._selected_idx) and not bool(it.get("is_collider_only", false)):
						var mst_s: Dictionary = _multi_drag_start[owner_panel._selected_idx] as Dictionary
						var rx_s: float = new_sx / maxf(0.05, _drag_start_scale.x)
						var ry_s: float = new_sy / maxf(0.05, _drag_start_scale.y)
						it["col_ox"] = snappedf(float(mst_s["col_ox"]) * rx_s, 0.5)
						it["col_oy"] = snappedf(float(mst_s["col_oy"]) * ry_s, 0.5)
						it["col_w"] = maxf(8.0, snappedf(float(mst_s["col_w"]) * rx_s, 0.5))
						it["col_h"] = maxf(8.0, snappedf(float(mst_s["col_h"]) * ry_s, 0.5))
						it["col_corner_radius"] = maxf(0.0, snappedf(float(mst_s.get("col_corner_radius", 0.0)) * minf(rx_s, ry_s), 0.5))
						var orig_pts_s: Array = mst_s.get("col_pts", []) as Array
						if orig_pts_s.size() >= 3:
							var new_pts_s: Array = []
							for op in orig_pts_s:
								if op is Array and (op as Array).size() >= 2:
									new_pts_s.append([snappedf(float(op[0]) * rx_s, 0.5), snappedf(float(op[1]) * ry_s, 0.5)])
							it["col_pts"] = new_pts_s
						var orig_curves_s: Array = mst_s.get("col_curves", []) as Array
						if not orig_curves_s.is_empty():
							var new_curves_s: Array = []
							for oc in orig_curves_s:
								if oc is Array and (oc as Array).size() >= 2:
									new_curves_s.append([snappedf(float(oc[0]) * rx_s, 0.5), snappedf(float(oc[1]) * ry_s, 0.5)])
								else:
									new_curves_s.append(null)
							it["col_curves"] = new_curves_s
				elif _drag_mode == "col_br":
					it["col_w"] = maxf(16.0, snappedf(_drag_start_val.x + d.x * 2.0, 2.0))
					it["col_h"] = maxf(16.0, snappedf(_drag_start_val.y + d.y * 2.0, 2.0))
				owner_panel._sync_inspector()
				queue_redraw()

	func _try_right_click_handle(pos: Vector2, is_alt: bool = false) -> bool:
		var m_hit: Dictionary = _find_marker_at(pos)
		if not m_hit.is_empty():
			var m_key: String = str(m_hit.get("key", ""))
			var s_idx: int = int(m_hit.get("idx", -1))
			var sp_arr: Array = owner_panel._level_data.get(m_key, []) as Array
			if s_idx >= 0 and s_idx < sp_arr.size():
				owner_panel._push_undo()
				sp_arr.remove_at(s_idx)
				owner_panel._level_data[m_key] = sp_arr
				owner_panel._selected_markers.clear()
				owner_panel._sync_inspector()
				var meta: Dictionary = LevelDesignerPanel.get_marker_meta(m_key)
				owner_panel._status_lbl.text = "Removed %s %s%d" % [str(meta.get("label", "Marker")), str(meta.get("code", "M")), s_idx + 1]
				queue_redraw()
				return true

		var items: Array = owner_panel._level_data.get("items", []) as Array
		if owner_panel._selected_idx >= 0 and owner_panel._selected_idx < items.size():
			var sel: Dictionary = items[owner_panel._selected_idx] as Dictionary
			if show_colliders and bool(sel.get("has_col", true)) and str(sel.get("col_type", "box")) == "curve":
				var raw_pts: Array = sel.get("col_pts", []) as Array
				var curves: Array = sel.get("col_curves", []) as Array
				var n: int = raw_pts.size()
				for i in range(n):
					var v_scr: Vector2 = _to_screen(_item_local_to_world(sel, Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))))
					if pos.distance_to(v_scr) <= 11.0:
						owner_panel.delete_polygon_vertex(i)
						return true
				for i in range(n):
					var a_l := Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))
					var b_l := Vector2(float(raw_pts[(i + 1) % n][0]), float(raw_pts[(i + 1) % n][1]))
					var ctrl: Variant = curves[i] if i < curves.size() else null
					var m_scr: Vector2 = _to_screen(_item_local_to_world(sel, LevelDesignerPanel.eval_curve_midpoint(a_l, b_l, ctrl)))
					if pos.distance_to(m_scr) <= 11.0 and ctrl != null and (show_curve_handles or is_alt):
						owner_panel._push_undo()
						while curves.size() < n:
							curves.append(null)
						curves[i] = null
						sel["col_curves"] = curves
						owner_panel._status_lbl.text = "Straightened edge #%d" % (i + 1)
						queue_redraw()
						return true
				var e_hit := _find_curve_edge_hit(sel, pos)
				if not e_hit.is_empty():
					var ei: int = int(e_hit["edge"])
					var ctrl_e: Variant = curves[ei] if ei < curves.size() else null
					if ctrl_e != null and (show_curve_handles or is_alt):
						owner_panel._push_undo()
						while curves.size() < n:
							curves.append(null)
						curves[ei] = null
						sel["col_curves"] = curves
						owner_panel._status_lbl.text = "Straightened edge #%d" % (ei + 1)
						queue_redraw()
						return true
		return false

	func _handle_left_press(mb: InputEventMouseButton) -> void:
		var pos: Vector2 = mb.position
		if draw_curve_mode:
			if mb.double_click and draft_curve_pts.size() >= 3:
				owner_panel._finish_draw_curve()
				return
			var wp_d := _to_world(pos)
			if snap_enabled:
				wp_d = Vector2(round(wp_d.x / 16.0) * 16.0, round(wp_d.y / 16.0) * 16.0)
			if draft_curve_pts.size() >= 3 and pos.distance_to(_to_screen(draft_curve_pts[0])) <= 14.0:
				owner_panel._finish_draw_curve()
				return
			if draft_curve_pts.is_empty() or draft_curve_pts[draft_curve_pts.size() - 1].distance_to(wp_d) >= 1.0:
				draft_curve_pts.append(Vector2(snappedf(wp_d.x, 0.5), snappedf(wp_d.y, 0.5)))
			queue_redraw()
			return

		if place_spawn_mode:
			var m_hit: Dictionary = _find_marker_at(pos)
			if not m_hit.is_empty():
				var m_key: String = str(m_hit.get("key", ""))
				var s_idx: int = int(m_hit.get("idx", -1))
				owner_panel.select_single_marker(m_key, s_idx)
				owner_panel._sync_inspector()
				owner_panel._push_undo()
				_drag_mode = "spawn"
				_drag_marker_key = m_key
				_drag_marker_idx = s_idx
				_drag_start_mouse = pos
				var sp_cur: Array = owner_panel._level_data.get(m_key, []) as Array
				if s_idx >= 0 and s_idx < sp_cur.size() and sp_cur[s_idx] is Array:
					_drag_start_val = Vector2(float(sp_cur[s_idx][0]), float(sp_cur[s_idx][1]))
				queue_redraw()
				return
			var wp_s := _to_world(pos)
			if snap_enabled:
				wp_s = Vector2(round(wp_s.x / 16.0) * 16.0, round(wp_s.y / 16.0) * 16.0)
			owner_panel._push_undo()
			var add_key: String = owner_panel._active_marker_key
			var sp_arr: Array = (owner_panel._level_data.get(add_key, []) as Array) if owner_panel._level_data.get(add_key) is Array else []
			sp_arr.append([snappedf(wp_s.x, 0.5), snappedf(wp_s.y, 0.5)])
			owner_panel._level_data[add_key] = sp_arr
			owner_panel._maybe_spawn_paired_toggle(add_key, wp_s)
			owner_panel.select_single_marker(add_key, sp_arr.size() - 1)
			owner_panel._sync_inspector()
			var meta: Dictionary = LevelDesignerPanel.get_marker_meta(add_key)
			owner_panel._status_lbl.text = "Added %s %s%d at (%d, %d)" % [str(meta.get("label", "Marker")), str(meta.get("code", "M")), sp_arr.size(), int(wp_s.x), int(wp_s.y)]
			queue_redraw()
			return

		var items: Array = owner_panel._level_data.get("items", []) as Array
		var is_ctrl: bool = mb.ctrl_pressed or mb.meta_pressed or Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META)
		var is_alt: bool = mb.alt_pressed or Input.is_key_pressed(KEY_ALT)
		var is_shift: bool = mb.shift_pressed or Input.is_key_pressed(KEY_SHIFT)
		var is_multi: bool = is_shift or (is_instance_valid(owner_panel._multi_sel_chk) and owner_panel._multi_sel_chk.button_pressed)
		var total_sel: int = owner_panel._selected_indices.size() + owner_panel._selected_markers.size()

		if not is_multi:
			var snap_btn_idx: int = _hit_snap_dup_button(pos)
			if snap_btn_idx >= 0:
				var snap_btns: Array[Dictionary] = _get_snap_dup_buttons(items[owner_panel._selected_idx] as Dictionary)
				owner_panel.duplicate_selected_snapped(snap_btns[snap_btn_idx]["dir"] as Vector2)
				_hover_snap_dup_dir = _hit_snap_dup_button(pos)
				return

		if total_sel >= 2 and not is_multi:
			var gb := _get_multi_selection_bounds(items)
			if gb.size.x > 0.0 and gb.size.y > 0.0:
				var gb_br := _to_screen(gb.end)
				if pos.distance_to(gb_br) <= 14.0:
					owner_panel._push_undo()
					_snapshot_multi_drag(items)
					_multi_scale_anchor = gb.position
					_multi_scale_orig_size = gb.size
					_drag_mode = "multi_scale"
					_drag_start_mouse = pos
					return

		if not place_spawn_mode:
			var m_hit_any: Dictionary = _find_marker_at(pos)
			if not m_hit_any.is_empty():
				var hk: String = str(m_hit_any.get("key", ""))
				var hi: int = int(m_hit_any.get("idx", -1))
				if is_multi:
					owner_panel.toggle_marker_selected(hk, hi)
					owner_panel._sync_inspector()
					queue_redraw()
					return
				elif owner_panel.is_marker_selected(hk, hi) and total_sel >= 2:
					owner_panel._push_undo()
					_snapshot_multi_drag(items)
					_drag_mode = "multi_move_spawn"
					_drag_start_mouse = pos
					queue_redraw()
					return
				else:
					owner_panel._selected_idx = -1
					owner_panel._selected_indices.clear()
					owner_panel.select_single_marker(hk, hi)
					owner_panel._sync_inspector()
					owner_panel._push_undo()
					_drag_mode = "spawn"
					_drag_marker_key = hk
					_drag_marker_idx = hi
					_drag_start_mouse = pos
					var sp_cur2: Array = owner_panel._level_data.get(hk, []) as Array
					if hi >= 0 and hi < sp_cur2.size() and sp_cur2[hi] is Array:
						_drag_start_val = Vector2(float(sp_cur2[hi][0]), float(sp_cur2[hi][1]))
					queue_redraw()
					return

		if owner_panel._selected_idx >= 0 and owner_panel._selected_idx < items.size() and total_sel <= 1:
			var sel: Dictionary = items[owner_panel._selected_idx] as Dictionary
			if show_colliders and bool(sel.get("has_col", true)) and str(sel.get("col_type", "box")) == "curve":
				var raw_pts: Array = sel.get("col_pts", []) as Array
				var curves: Array = sel.get("col_curves", []) as Array
				var n: int = raw_pts.size()
				var best_v: int = -1
				var best_vd: float = 10.5
				var best_lp := Vector2.ZERO
				for i in range(n):
					var lp := Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))
					var vd: float = pos.distance_to(_to_screen(_item_local_to_world(sel, lp)))
					if vd <= best_vd:
						best_vd = vd
						best_v = i
						best_lp = lp
				if best_v >= 0:
					if is_ctrl:
						owner_panel.delete_polygon_vertex(best_v)
						return
					owner_panel._push_undo()
					_drag_mode = "curve_vtx"
					_drag_curve_idx = best_v
					_drag_start_mouse = pos
					_drag_prev_local = best_lp
					_hover_vtx_idx = best_v
					_hover_edge_idx = -1
					queue_redraw()
					return
				if show_curve_handles:
					for i in range(n):
						var a_l := Vector2(float(raw_pts[i][0]), float(raw_pts[i][1]))
						var b_l := Vector2(float(raw_pts[(i + 1) % n][0]), float(raw_pts[(i + 1) % n][1]))
						var ctrl: Variant = curves[i] if i < curves.size() else null
						var m_scr := _to_screen(_item_local_to_world(sel, LevelDesignerPanel.eval_curve_midpoint(a_l, b_l, ctrl)))
						if pos.distance_to(m_scr) <= 10.0:
							owner_panel._push_undo()
							_drag_mode = "curve_mid"
							_drag_curve_idx = i
							_drag_start_mouse = pos
							return
				var e_hit := _find_curve_edge_hit(sel, pos)
				if not e_hit.is_empty():
					if is_alt:
						owner_panel._push_undo()
						_drag_mode = "curve_mid"
						_drag_curve_idx = int(e_hit["edge"])
						_drag_start_mouse = pos
						return
					var new_idx: int = owner_panel._split_curve_edge(int(e_hit["edge"]), float(e_hit["t"]), true)
					if new_idx >= 0:
						var upd_pts: Array = sel.get("col_pts", []) as Array
						_drag_mode = "curve_vtx"
						_drag_curve_idx = new_idx
						_drag_start_mouse = pos
						_drag_prev_local = Vector2(float(upd_pts[new_idx][0]), float(upd_pts[new_idx][1]))
						_hover_vtx_idx = new_idx
						_hover_edge_idx = -1
						owner_panel._sync_inspector()
						queue_redraw()
						return

			if not is_multi:
				if not bool(sel.get("is_collider_only", false)):
					var sc_h := _get_scale_handle_screen(sel)
					if pos.distance_to(sc_h) <= 12.0:
						owner_panel._push_undo()
						_snapshot_multi_drag(items)
						_drag_mode = "scale"
						_drag_start_mouse = pos
						_drag_start_scale = Vector2(float(sel.get("sx", 1.0)), float(sel.get("sy", 1.0)))
						return
				if show_colliders and bool(sel.get("has_col", true)) and str(sel.get("col_type", "box")) == "box":
					var ch := _get_col_handle_screen(sel)
					if pos.distance_to(ch) <= 12.0:
						owner_panel._push_undo()
						_drag_mode = "col_br"
						_drag_start_mouse = pos
						_drag_start_val = Vector2(float(sel.get("col_w", 64.0)), float(sel.get("col_h", 64.0)))
						return

		var sorted_order: Array[int] = _get_z_sorted_indices(items)
		var wp := _to_world(pos)
		var picked: int = -1
		for k in range(sorted_order.size() - 1, -1, -1):
			var i: int = sorted_order[k]
			var it: Dictionary = items[i] as Dictionary
			if bool(it.get("has_col", true)) and (bool(it.get("is_collider_only", false)) or str(it.get("col_type", "box")) == "curve"):
				var poly := LevelDesignerPanel.build_collider_polygon(it)
				if poly.size() >= 3 and Geometry2D.is_point_in_polygon(wp, poly):
					picked = i
					break
			if not bool(it.get("is_collider_only", false)):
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

		if not is_multi and picked >= 0 and total_sel >= 2 and (picked in owner_panel._selected_indices):
			owner_panel._selected_idx = picked
			owner_panel._push_undo()
			_snapshot_multi_drag(items)
			var it_grp: Dictionary = items[picked] as Dictionary
			_drag_mode = "move"
			_drag_start_mouse = pos
			_drag_start_val = Vector2(float(it_grp.get("x", 0.0)), float(it_grp.get("y", 0.0)))
			owner_panel._sync_inspector()
			queue_redraw()
			return

		if picked < 0:
			if not is_multi:
				owner_panel._selected_idx = -1
				owner_panel._selected_indices.clear()
				owner_panel._selected_markers.clear()
			_hover_vtx_idx = -1
			_hover_edge_idx = -1
			_hover_curve_mid_idx = -1
			owner_panel._sync_inspector()
			_drag_mode = "marquee"
			_marquee_start_scr = pos
			_marquee_end_scr = pos
			_marquee_add_mode = is_multi
			queue_redraw()
			return

		owner_panel._selected_idx = picked
		owner_panel._selected_indices.clear()
		owner_panel._selected_indices.append(picked)
		owner_panel._selected_markers.clear()
		_hover_vtx_idx = -1
		_hover_edge_idx = -1
		_hover_curve_mid_idx = -1
		owner_panel._sync_inspector()
		owner_panel._push_undo()
		_snapshot_multi_drag(items)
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

	func _get_snap_dup_buttons(it: Dictionary) -> Array[Dictionary]:
		var wr: Rect2 = _get_item_world_rect(it)
		var tl: Vector2 = _to_screen(wr.position)
		var br: Vector2 = _to_screen(wr.end)
		var sr_scr := Rect2(tl, br - tl)
		var ctr: Vector2 = sr_scr.get_center()
		var pad: float = 18.0
		return [
			{"dir": Vector2.RIGHT, "pos": Vector2(sr_scr.end.x + pad, ctr.y)},
			{"dir": Vector2.LEFT, "pos": Vector2(sr_scr.position.x - pad, ctr.y)},
			{"dir": Vector2.DOWN, "pos": Vector2(ctr.x, sr_scr.end.y + pad)},
			{"dir": Vector2.UP, "pos": Vector2(ctr.x, sr_scr.position.y - pad)},
		]

	func _hit_snap_dup_button(pos: Vector2) -> int:
		if draw_curve_mode or place_spawn_mode or owner_panel == null:
			return -1
		var total_sel: int = owner_panel._selected_indices.size() + owner_panel._selected_markers.size()
		if total_sel > 1:
			return -1
		var items: Array = owner_panel._level_data.get("items", []) as Array
		if owner_panel._selected_idx < 0 or owner_panel._selected_idx >= items.size():
			return -1
		var btns: Array[Dictionary] = _get_snap_dup_buttons(items[owner_panel._selected_idx] as Dictionary)
		for bi in range(btns.size()):
			var bpos: Vector2 = btns[bi]["pos"] as Vector2
			if pos.distance_to(bpos) <= 13.0:
				return bi
		return -1

	func _draw_player_capsule_ref(screen_pos: Vector2, e_scale: float) -> void:
		var r_px: float = 22.0 * e_scale * cam_zoom
		var h_px: float = 84.0 * e_scale * cam_zoom
		var body_c := screen_pos + Vector2(0.0, -11.0 * e_scale * cam_zoom)
		var fill_c := Color(0.25, 0.78, 1.0, 0.28)
		var edge_c := Color(0.45, 0.92, 1.0, 0.90)
		var cyl_h: float = maxf(0.0, h_px - r_px * 2.0)
		var top_c := body_c - Vector2(0.0, cyl_h * 0.5)
		var bot_c := body_c + Vector2(0.0, cyl_h * 0.5)
		draw_circle(top_c, r_px, fill_c)
		draw_circle(bot_c, r_px, fill_c)
		draw_rect(Rect2(top_c.x - r_px, top_c.y, r_px * 2.0, cyl_h), fill_c)
		draw_arc(top_c, r_px, PI, TAU, 14, edge_c, 1.5)
		draw_arc(bot_c, r_px, 0.0, PI, 14, edge_c, 1.5)
		draw_line(top_c - Vector2(r_px, 0.0), bot_c - Vector2(r_px, 0.0), edge_c, 1.5)
		draw_line(top_c + Vector2(r_px, 0.0), bot_c + Vector2(r_px, 0.0), edge_c, 1.5)

	func _get_z_sorted_indices(items: Array) -> Array[int]:
		var indices: Array[int] = []
		for i in range(items.size()):
			indices.append(i)
		indices.sort_custom(func(a: int, b: int) -> bool:
			var za: int = int((items[a] as Dictionary).get("z", 0))
			var zb: int = int((items[b] as Dictionary).get("z", 0))
			return a < b if za == zb else za < zb
		)
		return indices

	func _draw() -> void:
		if owner_panel == null:
			return
		var w: float = float(owner_panel._level_data.get("width", 2240.0))
		var h: float = float(owner_panel._level_data.get("height", 1280.0))
		var e_scale: float = clampf(float(owner_panel._level_data.get("entity_scale", 1.0)), 0.25, 1.50)
		var tl := _to_screen(Vector2.ZERO)
		var br := _to_screen(Vector2(w, h))
		var arena_r := Rect2(tl, br - tl)
		draw_rect(arena_r, Color(0.02, 0.025, 0.03))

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
		for i in _get_z_sorted_indices(items):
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
					draw_set_transform(_to_screen(ppos), deg_to_rad(float(pt.get("rot", 0.0)) + float(it.get("rot", 0.0))), Vector2(-1.0 if bool(pt.get("flip_h", false)) else 1.0, -1.0 if bool(pt.get("flip_v", false)) else 1.0))
					draw_texture_rect(ptex, Rect2(-psz * 0.5, psz), bool(pt.get("tiled", false)))
					draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			elif not bool(it.get("is_collider_only", false)):
				var tex := owner_panel._get_item_tex(it)
				draw_set_transform(s_pos, deg_to_rad(float(it.get("rot", 0.0))), Vector2(-1.0 if bool(it.get("flip_h", false)) else 1.0, -1.0 if bool(it.get("flip_v", false)) else 1.0))
				if tex != null:
					draw_texture_rect(tex, Rect2(-s_sz * 0.5, s_sz), bool(it.get("tiled", false)))
				elif str(it.get("path", "")) != "":
					draw_rect(Rect2(-s_sz * 0.5, s_sz), Color(0.5, 0.5, 0.6, 0.5))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			if show_colliders and bool(it.get("has_col", true)):
				var is_ow: bool = bool(it.get("col_oneway", false))
				var is_sel: bool = (i == owner_panel._selected_idx)
				var base_col := Color(1.0, 0.72, 0.20) if is_ow else Color(0.24, 1.0, 0.42)
				var fill_a: float = 0.16 if is_sel else 0.10
				var line_a: float = 0.96 if is_sel else 0.78
				var world_poly: PackedVector2Array = LevelDesignerPanel.build_collider_polygon(it)
				if world_poly.size() >= 3:
					var scr_poly := PackedVector2Array()
					for wp in world_poly:
						scr_poly.append(_to_screen(wp))
					var tris: PackedInt32Array = Geometry2D.triangulate_polygon(scr_poly)
					if not tris.is_empty():
						draw_colored_polygon(scr_poly, Color(base_col.r, base_col.g, base_col.b, fill_a))
					var closed := scr_poly.duplicate()
					closed.append(scr_poly[0])
					draw_polyline(closed, Color(base_col.r, base_col.g, base_col.b, line_a), 2.4 if is_sel else 1.8)

			if i == owner_panel._selected_idx:
				if not bool(it.get("is_collider_only", false)):
					var sr := Rect2(s_pos - s_sz * 0.5, s_sz)
					draw_rect(sr, Color(1.0, 0.88, 0.24), false, 2.0)
					draw_circle(_get_scale_handle_screen(it), 6.0, Color(0.32, 0.88, 1.0))
				if show_colliders and bool(it.get("has_col", true)):
					if str(it.get("col_type", "box")) == "curve":
						var raw_pts: Array = it.get("col_pts", []) as Array
						var curves: Array = it.get("col_curves", []) as Array
						var n: int = raw_pts.size()
						var is_ctrl_del: bool = Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META)
						var is_alt_bend: bool = show_curve_handles or Input.is_key_pressed(KEY_ALT) or _drag_mode == "curve_mid"
						var v_scrs: Array[Vector2] = []
						for vi in range(n):
							v_scrs.append(_to_screen(_item_local_to_world(it, Vector2(float(raw_pts[vi][0]), float(raw_pts[vi][1])))))

						if _hover_vtx_idx == -1 and _hover_edge_idx >= 0 and _hover_edge_idx < n and _drag_mode.is_empty():
							var e_a := Vector2(float(raw_pts[_hover_edge_idx][0]), float(raw_pts[_hover_edge_idx][1]))
							var e_b := Vector2(float(raw_pts[(_hover_edge_idx + 1) % n][0]), float(raw_pts[(_hover_edge_idx + 1) % n][1]))
							var e_ctrl: Variant = curves[_hover_edge_idx] if _hover_edge_idx < curves.size() else null
							var hi_pts := PackedVector2Array()
							var hi_steps: int = 12 if (e_ctrl is Array and (e_ctrl as Array).size() >= 2) else 1
							for si in range(hi_steps + 1):
								var tt: float = float(si) / float(hi_steps)
								hi_pts.append(_to_screen(_item_local_to_world(it, LevelDesignerPanel.eval_curve_point(e_a, e_b, e_ctrl, tt))))
							draw_polyline(hi_pts, Color(0.65, 1.0, 0.75, 1.0), 3.2)
							var edge_scr: Vector2 = _to_screen(_hover_edge_world)
							if Input.is_key_pressed(KEY_ALT):
								var b_sz: float = 6.0
								var b_diamond := PackedVector2Array([
									edge_scr + Vector2(0.0, -b_sz),
									edge_scr + Vector2(b_sz, 0.0),
									edge_scr + Vector2(0.0, b_sz),
									edge_scr + Vector2(-b_sz, 0.0),
								])
								draw_colored_polygon(b_diamond, Color(1.0, 0.92, 0.22))
							else:
								draw_circle(edge_scr, 6.5, Color(1.0, 1.0, 1.0, 0.95))
								draw_circle(edge_scr, 4.8, Color(0.24, 1.0, 0.42, 1.0))

						if is_ctrl_del and _hover_vtx_idx >= 0 and _hover_vtx_idx < n and n > 3:
							var prev_vi: int = (_hover_vtx_idx - 1 + n) % n
							var next_vi: int = (_hover_vtx_idx + 1) % n
							draw_line(v_scrs[prev_vi], v_scrs[next_vi], Color(0.35, 1.0, 0.55, 0.55), 1.8)
							draw_line(v_scrs[prev_vi], v_scrs[_hover_vtx_idx], Color(1.0, 0.26, 0.26, 0.95), 2.8)
							draw_line(v_scrs[_hover_vtx_idx], v_scrs[next_vi], Color(1.0, 0.26, 0.26, 0.95), 2.8)

						if is_alt_bend:
							for vi in range(n):
								var a_l := Vector2(float(raw_pts[vi][0]), float(raw_pts[vi][1]))
								var b_l := Vector2(float(raw_pts[(vi + 1) % n][0]), float(raw_pts[(vi + 1) % n][1]))
								var ctrl: Variant = curves[vi] if vi < curves.size() else null
								var mid_scr := _to_screen(_item_local_to_world(it, LevelDesignerPanel.eval_curve_midpoint(a_l, b_l, ctrl)))
								var d_col := Color(1.0, 0.92, 0.22) if (ctrl != null) else Color(0.24, 0.92, 1.0, 0.85)
								var d_sz: float = 5.8 if (vi == _hover_curve_mid_idx or (_drag_mode == "curve_mid" and vi == _drag_curve_idx) or ctrl != null) else 4.5
								var diamond := PackedVector2Array([
									mid_scr + Vector2(0.0, -d_sz),
									mid_scr + Vector2(d_sz, 0.0),
									mid_scr + Vector2(0.0, d_sz),
									mid_scr + Vector2(-d_sz, 0.0),
								])
								draw_colored_polygon(diamond, d_col)

						for vi in range(n):
							var v_scr: Vector2 = v_scrs[vi]
							var is_vhov: bool = (vi == _hover_vtx_idx) or (_drag_mode == "curve_vtx" and vi == _drag_curve_idx)
							var v_r: float = 6.5 if is_vhov else 4.6
							if is_vhov and is_ctrl_del:
								draw_circle(v_scr, v_r + 1.5, Color(1.0, 1.0, 1.0, 0.92))
								draw_circle(v_scr, v_r, Color(1.0, 0.22, 0.22, 1.0))
							elif is_vhov:
								draw_circle(v_scr, v_r + 1.5, Color(1.0, 1.0, 1.0, 0.95))
								draw_circle(v_scr, v_r, Color(0.28, 1.0, 0.48, 1.0))
							else:
								draw_circle(v_scr, v_r, Color(0.24, 1.0, 0.42, 1.0))
								draw_arc(v_scr, v_r, 0.0, TAU, 14, Color(0.04, 0.14, 0.08), 1.5)
					else:
						draw_circle(_get_col_handle_screen(it), 6.0, Color(0.32, 1.0, 0.48))
				if owner_panel._selected_indices.size() + owner_panel._selected_markers.size() <= 1 and not draw_curve_mode and not place_spawn_mode:
					var snap_btns: Array[Dictionary] = _get_snap_dup_buttons(it)
					var wr_sel: Rect2 = _get_item_world_rect(it)
					for bi in range(snap_btns.size()):
						var bpos: Vector2 = snap_btns[bi]["pos"] as Vector2
						var bdir: Vector2 = snap_btns[bi]["dir"] as Vector2
						var is_bhov: bool = (bi == _hover_snap_dup_dir)
						if is_bhov:
							var prev_tl: Vector2 = _to_screen(wr_sel.position + Vector2(bdir.x * wr_sel.size.x, bdir.y * wr_sel.size.y))
							var prev_br: Vector2 = _to_screen(wr_sel.end + Vector2(bdir.x * wr_sel.size.x, bdir.y * wr_sel.size.y))
							var prev_scr := Rect2(prev_tl, prev_br - prev_tl)
							draw_rect(prev_scr, Color(0.35, 0.92, 1.0, 0.12))
							draw_rect(prev_scr, Color(0.45, 0.96, 1.0, 0.78), false, 1.5)
						var br_rad: float = 11.0 if is_bhov else 9.5
						var fill_col: Color = Color(0.14, 0.36, 0.44, 0.96) if is_bhov else Color(0.08, 0.12, 0.16, 0.90)
						var ring_col: Color = Color(0.45, 0.96, 1.0, 1.0) if is_bhov else Color(0.35, 0.90, 1.0, 0.90)
						draw_circle(bpos, br_rad, fill_col)
						draw_arc(bpos, br_rad, 0.0, TAU, 20, ring_col, 1.8)
						var plus_r: float = 4.8 if is_bhov else 4.2
						draw_line(bpos - Vector2(plus_r, 0.0), bpos + Vector2(plus_r, 0.0), Color(1.0, 1.0, 1.0, 0.98), 2.0)
						draw_line(bpos - Vector2(0.0, plus_r), bpos + Vector2(0.0, plus_r), Color(1.0, 1.0, 1.0, 0.98), 2.0)
			elif i in owner_panel._selected_indices:
				var sr2 := Rect2(s_pos - s_sz * 0.5, s_sz)
				draw_rect(sr2, Color(0.35, 0.90, 1.0), false, 2.0)

		# Multi-selection group bounding box + bottom-right resize handle
		if owner_panel._selected_indices.size() + owner_panel._selected_markers.size() >= 2:
			var gb_w := _get_multi_selection_bounds(items)
			if gb_w.size.x > 0.0 and gb_w.size.y > 0.0:
				var gb_tl := _to_screen(gb_w.position)
				var gb_br := _to_screen(gb_w.end)
				var gb_scr := Rect2(gb_tl, gb_br - gb_tl)
				draw_rect(gb_scr, Color(0.25, 0.92, 1.0, 0.07))
				draw_rect(gb_scr, Color(0.25, 0.92, 1.0, 0.92), false, 2.2)
				draw_circle(gb_br, 8.5, Color(1.0, 1.0, 1.0, 0.95))
				draw_circle(gb_br, 6.5, Color(0.22, 0.88, 1.0, 1.0))

		# Live Marquee Box Selection Preview
		if _drag_mode == "marquee":
			var m_tl := Vector2(minf(_marquee_start_scr.x, _marquee_end_scr.x), minf(_marquee_start_scr.y, _marquee_end_scr.y))
			var m_sz := Vector2(absf(_marquee_end_scr.x - _marquee_start_scr.x), absf(_marquee_end_scr.y - _marquee_start_scr.y))
			var m_scr := Rect2(m_tl, m_sz)
			draw_rect(m_scr, Color(0.28, 0.85, 1.0, 0.14))
			draw_rect(m_scr, Color(0.35, 0.92, 1.0, 0.95), false, 1.8)

		# Connection links for paired Fan/Toggle, Rocket/Toggle, and Portal pairs
		var fans_arr: Array = owner_panel._level_data.get("fan_spawns", []) as Array
		var fan_tgs: Array = owner_panel._level_data.get("fan_toggles", []) as Array
		for fi in range(mini(fans_arr.size(), fan_tgs.size())):
			if fans_arr[fi] is Array and fan_tgs[fi] is Array and (fans_arr[fi] as Array).size() >= 2 and (fan_tgs[fi] as Array).size() >= 2:
				var fp_s := _to_screen(Vector2(float(fans_arr[fi][0]), float(fans_arr[fi][1])))
				var ft_s := _to_screen(Vector2(float(fan_tgs[fi][0]), float(fan_tgs[fi][1])))
				draw_dashed_line(ft_s, fp_s, Color(0.32, 0.96, 0.72, 0.72), 2.0, 6.0)
		var rkt_arr: Array = owner_panel._level_data.get("rocket_spawns", []) as Array
		var rkt_tgs: Array = owner_panel._level_data.get("rocket_toggles", []) as Array
		for ri in range(mini(rkt_arr.size(), rkt_tgs.size())):
			if rkt_arr[ri] is Array and rkt_tgs[ri] is Array and (rkt_arr[ri] as Array).size() >= 2 and (rkt_tgs[ri] as Array).size() >= 2:
				var rp_s := _to_screen(Vector2(float(rkt_arr[ri][0]), float(rkt_arr[ri][1])))
				var rt_s := _to_screen(Vector2(float(rkt_tgs[ri][0]), float(rkt_tgs[ri][1])))
				draw_dashed_line(rt_s, rp_s, Color(1.0, 0.42, 0.22, 0.78), 2.0, 6.0)
		var pt_arr: Array = owner_panel._level_data.get("portal_spawns", []) as Array
		for pi in range(0, pt_arr.size() - 1, 2):
			if pt_arr[pi] is Array and pt_arr[pi + 1] is Array and (pt_arr[pi] as Array).size() >= 2 and (pt_arr[pi + 1] as Array).size() >= 2:
				var pa_s := _to_screen(Vector2(float(pt_arr[pi][0]), float(pt_arr[pi][1])))
				var pb_s := _to_screen(Vector2(float(pt_arr[pi + 1][0]), float(pt_arr[pi + 1][1])))
				draw_dashed_line(pa_s, pb_s, Color(0.84, 0.42, 1.0, 0.72), 2.0, 7.0)

		# All spawn & interactable markers
		var font: Font = get_theme_default_font()
		var sp_arr: Array = owner_panel._level_data.get("spawn_points", []) as Array
		for mt in LevelDesignerPanel.MARKER_TYPES:
			var m_key: String = str(mt.get("key", ""))
			var m_code: String = str(mt.get("code", "M"))
			var m_col: Color = mt.get("color", Color(1.0, 0.8, 0.3)) as Color
			var m_arr: Array = owner_panel._level_data.get(m_key, []) as Array
			for si in range(m_arr.size()):
				var sp_raw: Variant = m_arr[si]
				if sp_raw is Array and (sp_raw as Array).size() >= 2:
					var swp := Vector2(float(sp_raw[0]), float(sp_raw[1]))
					var s_scr := _to_screen(swp)
					if m_key == "spawn_points" and show_player_ref:
						_draw_player_capsule_ref(s_scr, e_scale)
					if owner_panel.is_marker_selected(m_key, si):
						draw_arc(s_scr, 14.0, 0.0, TAU, 18, Color(0.28, 0.94, 1.0, 0.95), 2.4)
					if m_key == "treasure_spawns":
						var tr := Rect2(s_scr - Vector2(7.5, 6.5), Vector2(15.0, 13.0))
						draw_rect(tr, m_col)
						draw_rect(tr, Color(0.12, 0.08, 0.02), false, 1.6)
						draw_line(s_scr + Vector2(-7.5, -1.0), s_scr + Vector2(7.5, -1.0), Color(0.12, 0.08, 0.02), 1.4)
					elif m_key == "health_spawns":
						var hr := Rect2(s_scr - Vector2(7.5, 7.5), Vector2(15.0, 15.0))
						draw_rect(hr, Color(0.14, 0.72, 0.30))
						draw_rect(hr, Color(0.04, 0.16, 0.06), false, 1.6)
						draw_line(s_scr + Vector2(-4.5, 0.0), s_scr + Vector2(4.5, 0.0), Color.WHITE, 2.4)
						draw_line(s_scr + Vector2(0.0, -4.5), s_scr + Vector2(0.0, 4.5), Color.WHITE, 2.4)
					elif m_key == "heal_stations":
						draw_circle(s_scr, 8.5, Color(0.08, 0.42, 0.30))
						draw_arc(s_scr, 8.5, 0.0, TAU, 16, m_col, 2.0)
						draw_line(s_scr + Vector2(-4.5, 0.0), s_scr + Vector2(4.5, 0.0), Color.WHITE, 2.4)
						draw_line(s_scr + Vector2(0.0, -4.5), s_scr + Vector2(0.0, 4.5), Color.WHITE, 2.4)
					elif m_key == "fan_spawns":
						var fr := Rect2(s_scr - Vector2(11.0, 4.5), Vector2(22.0, 9.0))
						draw_rect(fr, Color(0.16, 0.42, 0.44))
						draw_rect(fr, m_col, false, 1.8)
						draw_polyline(PackedVector2Array([s_scr + Vector2(-5.0, -6.5), s_scr + Vector2(0.0, -12.0), s_scr + Vector2(5.0, -6.5)]), m_col, 2.0)
					elif m_key == "fan_toggles" or m_key == "rocket_toggles":
						var sr := Rect2(s_scr - Vector2(6.5, 6.5), Vector2(13.0, 13.0))
						draw_rect(sr, Color(0.14, 0.17, 0.22))
						draw_rect(sr, Color(0.75, 0.82, 0.90), false, 1.6)
						draw_circle(s_scr, 3.6, m_col)
					elif m_key == "rocket_spawns":
						var dir_s: float = 1.0
						if si < rkt_tgs.size() and rkt_tgs[si] is Array and (rkt_tgs[si] as Array).size() >= 2:
							if float(rkt_tgs[si][0]) > swp.x:
								dir_s = -1.0
						var rr := Rect2(s_scr - Vector2(9.0, 5.0), Vector2(18.0, 10.0))
						draw_rect(rr, Color(0.24, 0.28, 0.24))
						draw_rect(rr, m_col, false, 1.8)
						draw_line(s_scr, s_scr + Vector2(dir_s * 14.0, 0.0), m_col, 2.2)
						draw_line(s_scr + Vector2(dir_s * 14.0, 0.0), s_scr + Vector2(dir_s * 9.0, -4.0), m_col, 2.0)
						draw_line(s_scr + Vector2(dir_s * 14.0, 0.0), s_scr + Vector2(dir_s * 9.0, 4.0), m_col, 2.0)
					elif m_key == "jump_pads":
						var jr := Rect2(s_scr - Vector2(10.0, 3.5), Vector2(20.0, 7.0))
						draw_rect(jr, m_col)
						draw_rect(jr, Color(0.04, 0.14, 0.24), false, 1.5)
						draw_polyline(PackedVector2Array([s_scr + Vector2(-4.5, -5.5), s_scr + Vector2(0.0, -10.5), s_scr + Vector2(4.5, -5.5)]), Color.WHITE, 1.8)
					elif m_key == "portal_spawns":
						draw_arc(s_scr, 8.5, 0.0, TAU, 18, m_col, 2.4)
						draw_arc(s_scr, 4.5, 0.0, TAU, 14, Color.WHITE, 1.6)
					elif m_key == "weapon_spawns":
						var dm := PackedVector2Array([
							s_scr + Vector2(0.0, -8.5),
							s_scr + Vector2(8.5, 0.0),
							s_scr + Vector2(0.0, 8.5),
							s_scr + Vector2(-8.5, 0.0),
						])
						draw_colored_polygon(dm, m_col)
						draw_polyline(PackedVector2Array([dm[0], dm[1], dm[2], dm[3], dm[0]]), Color(0.04, 0.1, 0.18), 1.5)
					elif m_key == "throwable_spawns":
						var tri := PackedVector2Array([
							s_scr + Vector2(0.0, -8.0),
							s_scr + Vector2(7.5, 6.5),
							s_scr + Vector2(-7.5, 6.5),
						])
						draw_colored_polygon(tri, m_col)
						draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), Color(0.12, 0.04, 0.18), 1.5)
					elif m_key == "bomb_spawns":
						draw_circle(s_scr, 6.5, m_col)
						draw_arc(s_scr, 7.5, 0.0, TAU, 14, Color(0.14, 0.02, 0.02), 1.6)
						draw_line(s_scr + Vector2(3.0, -5.0), s_scr + Vector2(7.0, -9.5), Color(1.0, 0.9, 0.3), 1.8)
					else:
						draw_circle(s_scr, 6.5, Color(1.0, 0.62, 0.14, 0.95))
						draw_arc(s_scr, 7.5, 0.0, TAU, 14, Color(0.08, 0.05, 0.02), 1.6)
					if font != null:
						draw_string(font, s_scr + Vector2(10.0, 4.0), "%s%d" % [m_code, si + 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, m_col.lightened(0.35))

		if sp_arr.is_empty() and show_player_ref:
			_draw_player_capsule_ref(_to_screen(Vector2(w * 0.5, h * 0.5)), e_scale)

		# Live Draft Curve Polygon Preview
		if draw_curve_mode:
			var dcnt: int = draft_curve_pts.size()
			if dcnt > 0:
				var prev_p: Vector2 = _to_screen(draft_curve_pts[0])
				for di in range(1, dcnt):
					var cur_p: Vector2 = _to_screen(draft_curve_pts[di])
					draw_line(prev_p, cur_p, Color(0.25, 0.96, 1.0, 0.95), 2.4)
					prev_p = cur_p
				var hov_scr: Vector2 = _to_screen(_hover_world)
				draw_line(prev_p, hov_scr, Color(0.25, 0.96, 1.0, 0.65), 1.8)
				if dcnt >= 3:
					draw_line(hov_scr, _to_screen(draft_curve_pts[0]), Color(0.25, 0.96, 1.0, 0.35), 1.5)
				for di in range(dcnt):
					var vp := _to_screen(draft_curve_pts[di])
					var r_v: float = 8.0 if (di == 0 and dcnt >= 3) else 5.5
					var c_v := Color(1.0, 0.92, 0.22) if (di == 0 and dcnt >= 3) else Color(0.32, 1.0, 0.52)
					draw_circle(vp, r_v, c_v)
