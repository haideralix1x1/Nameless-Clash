class_name AssetManagerPanel
extends Control

signal assets_modified(replaced_map: Dictionary, deleted_paths: Array)

static var runtime_replaced_paths: Dictionary = {}

const IMAGE_EXTS: Array[String] = ["png", "webp", "jpg", "jpeg", "svg"]
const AUDIO_EXTS: Array[String] = ["ogg", "wav", "mp3"]
const DATA_EXTS: Array[String] = ["json"]
const FONT_EXTS: Array[String] = ["ttf", "otf", "woff", "woff2", "fnt"]
const RESOURCE_EXTS: Array[String] = ["tres", "res", "tscn", "gdshader", "shader"]
const IGNORED_EXTS: Array[String] = ["import", "uid", "tmp", "bak", "ds_store", "db"]
const CATEGORIES: Array[String] = [
	"All Categories",
	"Tilemaps / Objects",
	"Tilemaps / BGs",
	"Tilemaps / Other",
	"Maps",
	"Sprites",
	"UI",
	"Weapons",
	"Audio",
	"Data / Levels",
	"Data / Config",
	"Fonts",
	"Layer Lab",
	"Other",
]

var _all_assets: Array[Dictionary] = []
var _filtered_assets: Array[Dictionary] = []
var _by_path: Dictionary = {}
var _scanned_once: bool = false

var _search_edit: LineEdit
var _cat_opt: OptionButton
var _usage_opt: OptionButton
var _sort_opt: OptionButton
var _refresh_btn: Button
var _del_unused_btn: Button
var _stats_lbl: Label

var _tree: Tree
var _preview_tex: TextureRect
var _audio_preview_box: VBoxContainer
var _audio_info_lbl: Label
var _audio_play_btn: Button
var _audio_player: AudioStreamPlayer
var _text_preview_lbl: Label
var _name_lbl: Label
var _path_lbl: Label
var _dims_lbl: Label
var _size_lbl: Label
var _status_lbl_insp: Label
var _replace_btn: Button
var _del_sel_btn: Button
var _open_explorer_btn: Button
var _refs_list: ItemList
var _bottom_status_lbl: Label

var _confirm_dlg: ConfirmationDialog
var _pending_delete_paths: Array[String] = []
var _pending_delete_label: String = ""

var _replace_dlg: FileDialog
var _pending_replace_path: String = ""


func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build_ui()


func on_tab_shown() -> void:
	refresh_scan()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		if not is_visible_in_tree():
			_stop_audio_preview()
	elif what == NOTIFICATION_EXIT_TREE or what == NOTIFICATION_PREDELETE:
		_stop_audio_preview()


func _build_ui() -> void:
	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	root_vbox.add_theme_constant_override("separation", 6)
	add_child(root_vbox)

	# Top toolbar
	var top_panel := PanelContainer.new()
	top_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var top_sb := StyleBoxFlat.new()
	top_sb.bg_color = Color(0.08, 0.11, 0.16, 0.96)
	top_sb.border_color = Color(0.24, 0.42, 0.62, 0.7)
	top_sb.set_border_width_all(1)
	top_sb.set_corner_radius_all(6)
	top_sb.content_margin_left = 10
	top_sb.content_margin_right = 10
	top_sb.content_margin_top = 6
	top_sb.content_margin_bottom = 6
	top_panel.add_theme_stylebox_override("panel", top_sb)
	root_vbox.add_child(top_panel)

	var tb_vbox := VBoxContainer.new()
	tb_vbox.add_theme_constant_override("separation", 6)
	top_panel.add_child(tb_vbox)

	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 8)
	tb_vbox.add_child(row1)

	_search_edit = LineEdit.new()
	_search_edit.placeholder_text = "Search assets (name or path)..."
	_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search_edit.custom_minimum_size = Vector2(200, 30)
	_search_edit.clear_button_enabled = true
	_search_edit.text_changed.connect(func(_t: String): _apply_filter_and_sort())
	row1.add_child(_search_edit)

	_cat_opt = OptionButton.new()
	_cat_opt.custom_minimum_size = Vector2(160, 30)
	for i in range(CATEGORIES.size()):
		_cat_opt.add_item(CATEGORIES[i], i)
	_cat_opt.item_selected.connect(func(_idx: int): _apply_filter_and_sort())
	row1.add_child(_cat_opt)

	_usage_opt = OptionButton.new()
	_usage_opt.custom_minimum_size = Vector2(128, 30)
	_usage_opt.add_item("All Usage", 0)
	_usage_opt.add_item("Used Only", 1)
	_usage_opt.add_item("Unused Only", 2)
	_usage_opt.item_selected.connect(func(_idx: int): _apply_filter_and_sort())
	row1.add_child(_usage_opt)

	_sort_opt = OptionButton.new()
	_sort_opt.custom_minimum_size = Vector2(168, 30)
	_sort_opt.add_item("Sort: Name (A-Z)", 0)
	_sort_opt.add_item("Sort: Unused First", 1)
	_sort_opt.add_item("Sort: Largest Px", 2)
	_sort_opt.add_item("Sort: Largest Size", 3)
	_sort_opt.item_selected.connect(func(_idx: int): _apply_filter_and_sort())
	row1.add_child(_sort_opt)

	_refresh_btn = Button.new()
	_refresh_btn.text = "Refresh"
	_refresh_btn.custom_minimum_size = Vector2(82, 30)
	_refresh_btn.pressed.connect(refresh_scan)
	row1.add_child(_refresh_btn)

	_del_unused_btn = Button.new()
	_del_unused_btn.text = "Delete Unused (0)"
	_del_unused_btn.custom_minimum_size = Vector2(150, 30)
	_del_unused_btn.modulate = Color(1.0, 0.48, 0.44)
	_del_unused_btn.tooltip_text = "Delete all Unused assets shown in the current filtered list"
	_del_unused_btn.pressed.connect(_on_delete_unused_pressed)
	row1.add_child(_del_unused_btn)

	_stats_lbl = Label.new()
	_stats_lbl.text = "Scanning assets..."
	_stats_lbl.add_theme_font_size_override("font_size", 13)
	_stats_lbl.modulate = Color(0.76, 0.86, 0.96)
	tb_vbox.add_child(_stats_lbl)

	# Main split
	var split := HSplitContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(split)

	# Left asset table (Tree)
	var list_panel := PanelContainer.new()
	list_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var list_sb := StyleBoxFlat.new()
	list_sb.bg_color = Color(0.05, 0.07, 0.11, 0.98)
	list_sb.border_color = Color(0.20, 0.30, 0.44, 0.7)
	list_sb.set_border_width_all(1)
	list_sb.set_corner_radius_all(6)
	list_panel.add_theme_stylebox_override("panel", list_sb)
	split.add_child(list_panel)

	_tree = Tree.new()
	_tree.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tree.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree.select_mode = Tree.SELECT_MULTI
	_tree.columns = 5
	_tree.hide_root = true
	_tree.column_titles_visible = true
	_tree.set_column_title(0, "Asset")
	_tree.set_column_title(1, "Status")
	_tree.set_column_title(2, "Details")
	_tree.set_column_title(3, "Size")
	_tree.set_column_title(4, "Category")
	_tree.set_column_expand(0, true)
	_tree.set_column_expand(1, false)
	_tree.set_column_expand(2, false)
	_tree.set_column_expand(3, false)
	_tree.set_column_expand(4, false)
	_tree.set_column_custom_minimum_width(0, 260)
	_tree.set_column_custom_minimum_width(1, 110)
	_tree.set_column_custom_minimum_width(2, 120)
	_tree.set_column_custom_minimum_width(3, 86)
	_tree.set_column_custom_minimum_width(4, 150)
	_tree.multi_selected.connect(func(_item: TreeItem, _col: int, _selected: bool): _update_inspector())
	_tree.item_selected.connect(_update_inspector)
	list_panel.add_child(_tree)

	# Right inspector
	var insp_panel := PanelContainer.new()
	insp_panel.custom_minimum_size = Vector2(360, 0)
	insp_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var insp_sb := StyleBoxFlat.new()
	insp_sb.bg_color = Color(0.07, 0.10, 0.15, 0.98)
	insp_sb.border_color = Color(0.24, 0.36, 0.52, 0.7)
	insp_sb.set_border_width_all(1)
	insp_sb.set_corner_radius_all(6)
	insp_sb.content_margin_left = 10
	insp_sb.content_margin_right = 10
	insp_sb.content_margin_top = 10
	insp_sb.content_margin_bottom = 10
	insp_panel.add_theme_stylebox_override("panel", insp_sb)
	split.add_child(insp_panel)

	var insp_vbox := VBoxContainer.new()
	insp_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	insp_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	insp_vbox.add_theme_constant_override("separation", 8)
	insp_panel.add_child(insp_vbox)

	var prev_frame := PanelContainer.new()
	prev_frame.custom_minimum_size = Vector2(0, 210)
	prev_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var pf_sb := StyleBoxFlat.new()
	pf_sb.bg_color = Color(0.03, 0.04, 0.06, 1.0)
	pf_sb.border_color = Color(0.25, 0.36, 0.50, 0.8)
	pf_sb.set_border_width_all(1)
	pf_sb.set_corner_radius_all(6)
	pf_sb.set_content_margin_all(8)
	prev_frame.add_theme_stylebox_override("panel", pf_sb)
	insp_vbox.add_child(prev_frame)

	_preview_tex = TextureRect.new()
	_preview_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_preview_tex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_tex.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	prev_frame.add_child(_preview_tex)

	_audio_preview_box = VBoxContainer.new()
	_audio_preview_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_audio_preview_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_audio_preview_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_audio_preview_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_audio_preview_box.add_theme_constant_override("separation", 10)
	_audio_preview_box.visible = false
	prev_frame.add_child(_audio_preview_box)

	_audio_info_lbl = Label.new()
	_audio_info_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_audio_info_lbl.add_theme_font_size_override("font_size", 14)
	_audio_info_lbl.modulate = Color(0.84, 0.94, 1.0)
	_audio_preview_box.add_child(_audio_info_lbl)

	_audio_play_btn = Button.new()
	_audio_play_btn.text = "Play Audio"
	_audio_play_btn.custom_minimum_size = Vector2(140, 32)
	_audio_play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_audio_play_btn.modulate = Color(0.55, 0.95, 0.72)
	_audio_play_btn.pressed.connect(_on_audio_play_toggled)
	_audio_preview_box.add_child(_audio_play_btn)

	_text_preview_lbl = Label.new()
	_text_preview_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_text_preview_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text_preview_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text_preview_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_preview_lbl.clip_text = true
	_text_preview_lbl.add_theme_font_size_override("font_size", 12)
	_text_preview_lbl.modulate = Color(0.80, 0.88, 0.96)
	_text_preview_lbl.visible = false
	prev_frame.add_child(_text_preview_lbl)

	_audio_player = AudioStreamPlayer.new()
	_audio_player.finished.connect(_on_audio_finished)
	add_child(_audio_player)

	_name_lbl = Label.new()
	_name_lbl.text = "Select an asset"
	_name_lbl.add_theme_font_size_override("font_size", 15)
	_name_lbl.modulate = Color(0.95, 0.98, 1.0)
	_name_lbl.clip_text = true
	insp_vbox.add_child(_name_lbl)

	_path_lbl = Label.new()
	_path_lbl.text = "-"
	_path_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_path_lbl.add_theme_font_size_override("font_size", 11)
	_path_lbl.modulate = Color(0.68, 0.78, 0.88)
	insp_vbox.add_child(_path_lbl)

	_dims_lbl = Label.new()
	_dims_lbl.text = "Dimensions: -"
	_dims_lbl.add_theme_font_size_override("font_size", 13)
	insp_vbox.add_child(_dims_lbl)

	_size_lbl = Label.new()
	_size_lbl.text = "File Size: -"
	_size_lbl.add_theme_font_size_override("font_size", 13)
	insp_vbox.add_child(_size_lbl)

	_status_lbl_insp = Label.new()
	_status_lbl_insp.text = "Status: -"
	_status_lbl_insp.add_theme_font_size_override("font_size", 13)
	insp_vbox.add_child(_status_lbl_insp)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 8)
	insp_vbox.add_child(act_row)

	_replace_btn = Button.new()
	_replace_btn.text = "Replace Asset..."
	_replace_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_replace_btn.custom_minimum_size = Vector2(0, 32)
	_replace_btn.modulate = Color(0.45, 0.88, 1.0)
	_replace_btn.disabled = true
	_replace_btn.tooltip_text = "Upload a new file to replace this asset (image swaps also update map references automatically)"
	_replace_btn.pressed.connect(_on_replace_pressed)
	act_row.add_child(_replace_btn)

	_del_sel_btn = Button.new()
	_del_sel_btn.text = "Delete Selected"
	_del_sel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_del_sel_btn.custom_minimum_size = Vector2(0, 32)
	_del_sel_btn.modulate = Color(1.0, 0.44, 0.40)
	_del_sel_btn.disabled = true
	_del_sel_btn.pressed.connect(_on_delete_selected_pressed)
	act_row.add_child(_del_sel_btn)

	_open_explorer_btn = Button.new()
	_open_explorer_btn.text = "Open in File Explorer"
	_open_explorer_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_open_explorer_btn.custom_minimum_size = Vector2(0, 30)
	_open_explorer_btn.modulate = Color(0.76, 0.90, 1.0)
	_open_explorer_btn.disabled = true
	_open_explorer_btn.tooltip_text = "Reveal the selected asset in your OS file explorer"
	_open_explorer_btn.pressed.connect(_on_open_in_explorer_pressed)
	insp_vbox.add_child(_open_explorer_btn)

	var refs_hdr := Label.new()
	refs_hdr.text = "Active References:"
	refs_hdr.add_theme_font_size_override("font_size", 13)
	refs_hdr.modulate = Color(0.84, 0.90, 0.98)
	insp_vbox.add_child(refs_hdr)

	_refs_list = ItemList.new()
	_refs_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_refs_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	insp_vbox.add_child(_refs_list)

	_bottom_status_lbl = Label.new()
	_bottom_status_lbl.text = "Ready"
	_bottom_status_lbl.add_theme_font_size_override("font_size", 12)
	_bottom_status_lbl.modulate = Color(0.75, 0.88, 0.96)
	root_vbox.add_child(_bottom_status_lbl)

	# Confirmation Dialog for deletes
	_confirm_dlg = ConfirmationDialog.new()
	_confirm_dlg.title = "Confirm Delete"
	_confirm_dlg.confirmed.connect(_execute_pending_delete)
	add_child(_confirm_dlg)

	# Native FileDialog for upload / replace
	_replace_dlg = FileDialog.new()
	_replace_dlg.use_native_dialog = true
	_replace_dlg.access = FileDialog.ACCESS_FILESYSTEM
	_replace_dlg.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	_replace_dlg.title = "Choose Replacement Image"
	_replace_dlg.filters = PackedStringArray(["*.png, *.webp, *.jpg, *.jpeg ; Image Files"])
	_replace_dlg.file_selected.connect(_on_replace_file_selected)
	add_child(_replace_dlg)


func _on_open_in_explorer_pressed() -> void:
	var sel := _get_selected_paths()
	if sel.is_empty():
		return
	var res_path: String = sel[0]
	var abs_p: String = ProjectSettings.globalize_path(res_path)
	var target: String = abs_p if FileAccess.file_exists(abs_p) else abs_p.get_base_dir()
	var err: Error = OS.shell_show_in_file_manager(target, true)
	if err != OK:
		err = OS.shell_open(abs_p.get_base_dir())
	if is_instance_valid(_bottom_status_lbl):
		if err == OK:
			_bottom_status_lbl.text = "Opened in File Explorer: %s" % res_path.get_file()
		else:
			_bottom_status_lbl.text = "Could not open File Explorer for: %s" % res_path


func refresh_scan() -> void:
	_scanned_once = true
	var prev_sel: Array[String] = _get_selected_paths()
	_all_assets.clear()
	_by_path.clear()

	var usage: Dictionary = _build_usage_index()
	_scan_assets_dir("res://assets", usage)
	_apply_filter_and_sort(prev_sel)
	if is_instance_valid(_bottom_status_lbl):
		var img_cnt: int = 0
		var aud_cnt: int = 0
		var oth_cnt: int = 0
		for rec in _all_assets:
			var k: String = str(rec.get("kind", "other"))
			if k == "image":
				img_cnt += 1
			elif k == "audio":
				aud_cnt += 1
			else:
				oth_cnt += 1
		_bottom_status_lbl.text = "Scanned %d project assets (%d images, %d audio, %d other)." % [
			_all_assets.size(), img_cnt, aud_cnt, oth_cnt
		]


func _scan_assets_dir(dir_path: String, usage: Dictionary) -> void:
	var da := DirAccess.open(dir_path)
	if da == null:
		return
	da.list_dir_begin()
	var entry: String = da.get_next()
	while not entry.is_empty():
		if not entry.begins_with("."):
			var full: String = dir_path.path_join(entry)
			if da.current_is_dir():
				_scan_assets_dir(full, usage)
			else:
				var ext: String = entry.get_extension().to_lower()
				if not (ext in IGNORED_EXTS) and not entry.ends_with(".import") and not entry.ends_with(".uid"):
					var kind: String = _detect_asset_kind(ext)
					var abs_p: String = ProjectSettings.globalize_path(full)
					var dims: Vector2i = _read_image_dimensions(abs_p, full, ext) if kind == "image" else Vector2i.ZERO
					var duration: float = _read_audio_duration(abs_p, full, ext) if kind == "audio" else -1.0
					var byte_len: int = _get_file_size(abs_p)
					var u: Dictionary = usage.get(full.to_lower(), {}) as Dictionary
					var map_refs: Array[String] = []
					for mr in (u.get("maps", []) as Array):
						map_refs.append(str(mr))
					var code_refs: Array[String] = []
					for cr in (u.get("code", []) as Array):
						code_refs.append(str(cr))
					var total_refs: int = int(u.get("count", 0))
					var is_used: bool = (not map_refs.is_empty()) or (not code_refs.is_empty())
					var rec: Dictionary = {
						"path": full,
						"name": entry,
						"ext": ext,
						"kind": kind,
						"category": _categorize_asset(full, kind),
						"width": dims.x,
						"height": dims.y,
						"duration": duration,
						"bytes": byte_len,
						"used": is_used,
						"map_refs": map_refs,
						"code_refs": code_refs,
						"ref_count": total_refs,
					}
					_all_assets.append(rec)
					_by_path[full] = rec
		entry = da.get_next()
	da.list_dir_end()


static func _detect_asset_kind(ext: String) -> String:
	if ext in IMAGE_EXTS:
		return "image"
	if ext in AUDIO_EXTS:
		return "audio"
	if ext in DATA_EXTS:
		return "data"
	if ext in FONT_EXTS:
		return "font"
	if ext in RESOURCE_EXTS:
		return "resource"
	return "other"


static func _categorize_asset(res_path: String, kind: String = "") -> String:
	var low: String = res_path.to_lower()
	if kind == "audio" or low.begins_with("res://assets/audio/"):
		return "Audio"
	if kind == "font":
		return "Fonts"
	if low.begins_with("res://assets/data/levels/") or (low.begins_with("res://assets/data/") and low.get_file().begins_with("organic_map_")):
		return "Data / Levels"
	if low.begins_with("res://assets/data/"):
		return "Data / Config"
	if low.begins_with("res://assets/tilemaps/objects/"):
		return "Tilemaps / Objects"
	if low.begins_with("res://assets/tilemaps/bgs/"):
		return "Tilemaps / BGs"
	if low.begins_with("res://assets/tilemaps/"):
		return "Tilemaps / Other"
	if low.begins_with("res://assets/maps/"):
		return "Maps"
	if low.begins_with("res://assets/sprites/"):
		return "Sprites"
	if low.begins_with("res://assets/ui/"):
		return "UI"
	if low.begins_with("res://assets/weapons/"):
		return "Weapons"
	if low.begins_with("res://assets/layer lab/"):
		return "Layer Lab"
	return "Other"


static func _read_audio_duration(abs_path: String, res_path: String, ext: String) -> float:
	if ext == "wav" and FileAccess.file_exists(abs_path):
		var f := FileAccess.open(abs_path, FileAccess.READ)
		if f != null:
			var f_len: int = int(f.get_length())
			if f_len >= 44:
				var riff: PackedByteArray = f.get_buffer(12)
				if riff.size() == 12 and riff.slice(0, 4).get_string_from_ascii() == "RIFF" and riff.slice(8, 12).get_string_from_ascii() == "WAVE":
					var byte_rate: int = 0
					var data_size: int = 0
					var pos: int = 12
					while pos + 8 <= f_len:
						f.seek(pos)
						var cid: String = f.get_buffer(4).get_string_from_ascii()
						var csize: int = int(f.get_32())
						if cid == "fmt " and csize >= 16 and pos + 20 <= f_len:
							f.seek(pos + 16)
							byte_rate = int(f.get_32())
						elif cid == "data":
							data_size = csize
						if byte_rate > 0 and data_size > 0:
							return float(data_size) / float(byte_rate)
						if csize < 0:
							break
						pos += 8 + csize + (csize & 1)
	if ResourceLoader.exists(res_path) and not runtime_replaced_paths.has(res_path):
		var st := load(res_path) as AudioStream
		if st != null:
			return st.get_length()
	if ext == "ogg" and FileAccess.file_exists(abs_path):
		var ogg_st := AudioStreamOggVorbis.load_from_file(abs_path)
		if ogg_st != null:
			return ogg_st.get_length()
	return -1.0


static func _get_file_size(abs_path: String) -> int:
	if not FileAccess.file_exists(abs_path):
		return 0
	var f := FileAccess.open(abs_path, FileAccess.READ)
	if f == null:
		return 0
	return int(f.get_length())


static func _read_image_dimensions(abs_path: String, res_path: String, ext: String) -> Vector2i:
	if FileAccess.file_exists(abs_path):
		var f := FileAccess.open(abs_path, FileAccess.READ)
		if f != null:
			var f_len: int = int(f.get_length())
			if ext == "png" and f_len >= 24:
				var hdr: PackedByteArray = f.get_buffer(24)
				if hdr.size() >= 24 and hdr[0] == 137 and hdr[1] == 80 and hdr[2] == 78 and hdr[3] == 71 and hdr[12] == 73 and hdr[13] == 72 and hdr[14] == 68 and hdr[15] == 82:
					var pw: int = (int(hdr[16]) << 24) | (int(hdr[17]) << 16) | (int(hdr[18]) << 8) | int(hdr[19])
					var ph: int = (int(hdr[20]) << 24) | (int(hdr[21]) << 16) | (int(hdr[22]) << 8) | int(hdr[23])
					if pw > 0 and ph > 0:
						return Vector2i(pw, ph)
			elif ext == "webp" and f_len >= 30:
				var whdr: PackedByteArray = f.get_buffer(30)
				if whdr.size() >= 30 and whdr[0] == 82 and whdr[1] == 73 and whdr[2] == 70 and whdr[3] == 70 and whdr[8] == 87 and whdr[9] == 69 and whdr[10] == 66 and whdr[11] == 80:
					# VP8X (extended header): 86, 80, 56, 88
					if whdr[12] == 86 and whdr[13] == 80 and whdr[14] == 56 and whdr[15] == 88:
						var w_x: int = 1 + (int(whdr[24]) | (int(whdr[25]) << 8) | (int(whdr[26]) << 16))
						var h_x: int = 1 + (int(whdr[27]) | (int(whdr[28]) << 8) | (int(whdr[29]) << 16))
						return Vector2i(w_x, h_x)
					# VP8L (lossless): 86, 80, 56, 76
					elif whdr[12] == 86 and whdr[13] == 80 and whdr[14] == 56 and whdr[15] == 76 and whdr[20] == 47:
						var b0: int = int(whdr[21])
						var b1: int = int(whdr[22])
						var b2: int = int(whdr[23])
						var b3: int = int(whdr[24])
						var bits: int = b0 | (b1 << 8) | (b2 << 16) | (b3 << 24)
						var w_l: int = (bits & 0x3FFF) + 1
						var h_l: int = ((bits >> 14) & 0x3FFF) + 1
						return Vector2i(w_l, h_l)
					# VP8  (lossy): 86, 80, 56, 32
					elif whdr[12] == 86 and whdr[13] == 80 and whdr[14] == 56 and whdr[15] == 32:
						if whdr[23] == 0x9d and whdr[24] == 0x01 and whdr[25] == 0x2a:
							var w_v8: int = (int(whdr[26]) | (int(whdr[27]) << 8)) & 0x3FFF
							var h_v8: int = (int(whdr[28]) | (int(whdr[29]) << 8)) & 0x3FFF
							if w_v8 > 0 and h_v8 > 0:
								return Vector2i(w_v8, h_v8)
	if ResourceLoader.exists(res_path) and not runtime_replaced_paths.has(res_path):
		var tex := load(res_path) as Texture2D
		if tex != null:
			var sz := tex.get_size()
			return Vector2i(int(round(sz.x)), int(round(sz.y)))
	if FileAccess.file_exists(abs_path):
		var img := Image.load_from_file(abs_path)
		if img != null and not img.is_empty():
			return img.get_size()
	return Vector2i.ZERO


func _build_usage_index() -> Dictionary:
	var usage: Dictionary = {}
	# 1. Scan all map JSON files (res://assets/data/levels, organic_map_*.json, user://levels)
	for map_path in _collect_all_map_json_paths():
		var txt: String = FileAccess.get_file_as_string(map_path)
		if txt.is_empty():
			continue
		var parsed: Variant = JSON.parse_string(txt)
		if not (parsed is Dictionary):
			continue
		var d: Dictionary = parsed as Dictionary
		var short_map: String = map_path.get_file()
		if map_path.begins_with("user://"):
			short_map = "user://" + short_map
		var counts: Dictionary = {}
		var bg_p: String = str(d.get("bg_path", ""))
		if not bg_p.is_empty():
			counts[bg_p] = int(counts.get(bg_p, 0)) + 1
		var items: Array = d.get("items", []) as Array
		for raw_it in items:
			if not (raw_it is Dictionary):
				continue
			var it := raw_it as Dictionary
			var ip: String = str(it.get("path", ""))
			if not ip.is_empty():
				counts[ip] = int(counts.get(ip, 0)) + 1
			if it.has("parts") and it["parts"] is Array:
				for raw_pt in (it["parts"] as Array):
					if raw_pt is Dictionary:
						var pp: String = str((raw_pt as Dictionary).get("path", ""))
						if not pp.is_empty():
							counts[pp] = int(counts.get(pp, 0)) + 1
		for p_key in counts.keys():
			var p: String = str(p_key)
			var c: int = int(counts[p_key])
			var rec := _ensure_usage_entry(usage, p)
			(rec["maps"] as Array).append("Map: %s (%d ref%s)" % [short_map, c, "" if c == 1 else "s"])
			rec["count"] = int(rec["count"]) + c

	# 2. Scan scripts, scenes, non-level data JSONs, weapon/resource .tres files, and project.godot for literal res://assets/... strings
	var code_files: Array[String] = []
	_collect_files_by_ext("res://scripts", ["gd"], code_files)
	_collect_files_by_ext("res://scenes", ["tscn", "tres"], code_files)
	_collect_files_by_ext("res://assets", ["tres"], code_files)
	_collect_files_by_ext("res://assets/data", ["json"], code_files, ["res://assets/data/levels"])
	if FileAccess.file_exists("res://project.godot"):
		code_files.append("res://project.godot")

	var rx := RegEx.new()
	rx.compile("(?i)res://assets/[^\"'\\r\\n\\)\\],;>]+?\\.(?:png|webp|jpg|jpeg|svg|ogg|wav|mp3|json|tres|res|ttf|otf|woff2?|fnt|gdshader|shader|tscn)")
	for cf in code_files:
		if cf.ends_with("/AssetManagerPanel.gd") or cf.get_file().begins_with("organic_map_"):
			continue
		var content: String = FileAccess.get_file_as_string(cf)
		if content.is_empty():
			continue
		var seen_in_file: Dictionary = {}
		for m in rx.search_all(content):
			var ap: String = m.get_string()
			var ap_key: String = ap.to_lower()
			if seen_in_file.has(ap_key):
				continue
			seen_in_file[ap_key] = true
			var rec := _ensure_usage_entry(usage, ap)
			(rec["code"] as Array).append("File: " + cf.get_file())
			rec["count"] = int(rec["count"]) + 1

	# 3. Dynamic runtime path conventions used in ModularCharacter.gd / Arena.gd / MainMenu.gd / NetworkManager.gd
	var dynamic_check := func(prefix: String, label: String, exts: Array) -> void:
		var da := DirAccess.open(prefix.get_base_dir())
		if da == null:
			return
		var fname_prefix: String = prefix.get_file()
		da.list_dir_begin()
		var f: String = da.get_next()
		while not f.is_empty():
			if not da.current_is_dir() and not f.begins_with("."):
				var ext: String = f.get_extension().to_lower()
				if ext in exts and (fname_prefix.is_empty() or f.begins_with(fname_prefix)):
					var full: String = prefix.get_base_dir().path_join(f)
					var rec := _ensure_usage_entry(usage, full)
					if not (label in (rec["code"] as Array)):
						(rec["code"] as Array).append(label)
						rec["count"] = int(rec["count"]) + 1
			f = da.get_next()
		da.list_dir_end()

	dynamic_check.call("res://assets/sprites/modular/", "Code: ModularCharacter.gd (dynamic)", ["png"])
	dynamic_check.call("res://assets/sprites/modular/agents/", "Code: ModularCharacter.gd (dynamic)", ["png", "webp"])
	dynamic_check.call("res://assets/sprites/modular/presets/", "Code: ModularCharacter.gd (dynamic)", ["png", "webp"])
	dynamic_check.call("res://assets/sprites/modular/glasses/", "Code: ModularCharacter.gd (dynamic)", ["png"])
	dynamic_check.call("res://assets/sprites/modular/hats/", "Code: ModularCharacter.gd (dynamic)", ["png"])
	dynamic_check.call("res://assets/sprites/modular/hairs/", "Code: ModularCharacter.gd (dynamic)", ["png"])
	dynamic_check.call("res://assets/sprites/modular/beards/", "Code: ModularCharacter.gd (dynamic)", ["png"])
	dynamic_check.call("res://assets/tilemaps/preview_map_", "Code: MainMenu.gd (dynamic)", ["png", "webp"])
	dynamic_check.call("res://assets/tilemaps/bg_map_", "Code: Arena.gd (dynamic)", ["png"])
	dynamic_check.call("res://assets/tilemaps/tiles_map_", "Code: Arena.gd (dynamic)", ["png"])
	dynamic_check.call("res://assets/data/levels/level_", "Code: Arena.gd / NetworkManager.gd (dynamic)", ["json"])
	dynamic_check.call("res://assets/data/organic_map_", "Code: Arena.gd (dynamic)", ["json"])

	return usage


static func _ensure_usage_entry(usage: Dictionary, res_path: String) -> Dictionary:
	var key: String = res_path.to_lower()
	if not usage.has(key):
		usage[key] = {"maps": [], "code": [], "count": 0}
	return usage[key] as Dictionary


func _collect_files_by_ext(dir_path: String, exts: Array, out: Array[String], exclude_dirs: Array = []) -> void:
	var da := DirAccess.open(dir_path)
	if da == null:
		return
	da.list_dir_begin()
	var f: String = da.get_next()
	while not f.is_empty():
		if not f.begins_with("."):
			var full: String = dir_path.path_join(f)
			if da.current_is_dir():
				if not (full in exclude_dirs):
					_collect_files_by_ext(full, exts, out, exclude_dirs)
			elif f.get_extension().to_lower() in exts:
				out.append(full)
		f = da.get_next()
	da.list_dir_end()


func _collect_all_map_json_paths() -> Array[String]:
	var out: Array[String] = []
	for dir_path in ["res://assets/data/levels", "user://levels"]:
		var da := DirAccess.open(dir_path)
		if da == null:
			continue
		da.list_dir_begin()
		var f: String = da.get_next()
		while not f.is_empty():
			if not da.current_is_dir() and f.get_extension().to_lower() == "json":
				out.append(dir_path.path_join(f))
			f = da.get_next()
		da.list_dir_end()
	var org_da := DirAccess.open("res://assets/data")
	if org_da != null:
		org_da.list_dir_begin()
		var of: String = org_da.get_next()
		while not of.is_empty():
			if not org_da.current_is_dir() and of.begins_with("organic_map_") and of.get_extension().to_lower() == "json":
				out.append("res://assets/data".path_join(of))
			of = org_da.get_next()
		org_da.list_dir_end()
	return out


func _apply_filter_and_sort(preserve_sel: Array[String] = []) -> void:
	if preserve_sel.is_empty() and is_instance_valid(_tree):
		preserve_sel = _get_selected_paths()

	var q: String = _search_edit.text.strip_edges().to_lower() if is_instance_valid(_search_edit) else ""
	var cat_sel: String = _cat_opt.get_item_text(_cat_opt.selected) if is_instance_valid(_cat_opt) else "All Categories"
	var usage_idx: int = _usage_opt.selected if is_instance_valid(_usage_opt) else 0
	var sort_idx: int = _sort_opt.selected if is_instance_valid(_sort_opt) else 0

	_filtered_assets.clear()
	var total_used: int = 0
	var total_unused: int = 0
	var total_bytes: int = 0
	var filtered_unused: int = 0
	var filtered_bytes: int = 0

	for rec in _all_assets:
		var u: bool = bool(rec["used"])
		var b: int = int(rec["bytes"])
		total_bytes += b
		if u:
			total_used += 1
		else:
			total_unused += 1

		if cat_sel != "All Categories" and str(rec["category"]) != cat_sel:
			continue
		if usage_idx == 1 and not u:
			continue
		if usage_idx == 2 and u:
			continue
		if not q.is_empty():
			var nm: String = str(rec["name"]).to_lower()
			var p: String = str(rec["path"]).to_lower()
			if not nm.contains(q) and not p.contains(q):
				continue

		_filtered_assets.append(rec)
		filtered_bytes += b
		if not u:
			filtered_unused += 1

	match sort_idx:
		1:
			_filtered_assets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				if bool(a["used"]) != bool(b["used"]):
					return not bool(a["used"])
				return str(a["path"]).naturalnocasecmp_to(str(b["path"])) < 0
			)
		2:
			_filtered_assets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				var pa: int = int(a["width"]) * int(a["height"])
				var pb: int = int(b["width"]) * int(b["height"])
				if pa != pb:
					return pa > pb
				return str(a["path"]).naturalnocasecmp_to(str(b["path"])) < 0
			)
		3:
			_filtered_assets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				if int(a["bytes"]) != int(b["bytes"]):
					return int(a["bytes"]) > int(b["bytes"])
				return str(a["path"]).naturalnocasecmp_to(str(b["path"])) < 0
			)
		_:
			_filtered_assets.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				var na: String = str(a["name"])
				var nb: String = str(b["name"])
				var cmp: int = na.naturalnocasecmp_to(nb)
				if cmp != 0:
					return cmp < 0
				return str(a["path"]).naturalnocasecmp_to(str(b["path"])) < 0
			)

	if is_instance_valid(_stats_lbl):
		_stats_lbl.text = "Showing %d / %d assets  •  Used: %d  •  Unused: %d  •  Filtered Size: %s (Total: %s)" % [
			_filtered_assets.size(),
			_all_assets.size(),
			total_used,
			total_unused,
			_format_bytes(filtered_bytes),
			_format_bytes(total_bytes),
		]
	if is_instance_valid(_del_unused_btn):
		_del_unused_btn.text = "Delete Unused (%d)" % filtered_unused
		_del_unused_btn.disabled = (filtered_unused <= 0)

	_populate_tree(preserve_sel)
	_update_inspector()


static func _format_asset_details(rec: Dictionary) -> String:
	var kind: String = str(rec.get("kind", "other"))
	var ext: String = str(rec.get("ext", "")).to_upper()
	match kind:
		"image":
			var w: int = int(rec.get("width", 0))
			var h: int = int(rec.get("height", 0))
			return ("%d x %d px" % [w, h]) if (w > 0 and h > 0) else "? px"
		"audio":
			var dur: float = float(rec.get("duration", -1.0))
			if dur > 0.0:
				return "%.2fs · %s" % [dur, ext]
			return "%s audio" % ext if not ext.is_empty() else "Audio"
		"data":
			return "Level JSON" if str(rec.get("category", "")) == "Data / Levels" else "JSON"
		"font":
			return "Font (%s)" % ext if not ext.is_empty() else "Font"
		"resource":
			return "Resource (%s)" % ext if not ext.is_empty() else "Resource"
		_:
			return ext if not ext.is_empty() else "File"


func _populate_tree(preserve_sel: Array[String]) -> void:
	if not is_instance_valid(_tree):
		return
	_tree.clear()
	var root := _tree.create_item()
	var sel_set: Dictionary = {}
	for p in preserve_sel:
		sel_set[p] = true

	for rec in _filtered_assets:
		var path: String = str(rec["path"])
		var u: bool = bool(rec["used"])
		var item := _tree.create_item(root)
		item.set_text(0, str(rec["name"]))
		item.set_tooltip_text(0, path)
		item.set_metadata(0, path)

		var status_txt: String = ("USED (%d)" % int(rec["ref_count"])) if u else "UNUSED"
		var status_col: Color = Color(0.40, 0.96, 0.56) if u else Color(1.0, 0.56, 0.36)
		item.set_text(1, status_txt)
		item.set_custom_color(1, status_col)
		item.set_text_alignment(1, HORIZONTAL_ALIGNMENT_CENTER)

		item.set_text(2, _format_asset_details(rec))
		item.set_text_alignment(2, HORIZONTAL_ALIGNMENT_RIGHT)

		item.set_text(3, _format_bytes(int(rec["bytes"])))
		item.set_text_alignment(3, HORIZONTAL_ALIGNMENT_RIGHT)

		item.set_text(4, str(rec["category"]))
		item.set_custom_color(4, Color(0.70, 0.80, 0.92))

		if sel_set.has(path):
			item.select(0)


func _get_selected_paths() -> Array[String]:
	var out: Array[String] = []
	if not is_instance_valid(_tree):
		return out
	var it: TreeItem = _tree.get_next_selected(null)
	while it != null:
		var p: String = str(it.get_metadata(0))
		if not p.is_empty() and not (p in out):
			out.append(p)
		it = _tree.get_next_selected(it)
	return out


func _update_inspector() -> void:
	_stop_audio_preview()
	var sel := _get_selected_paths()
	if is_instance_valid(_refs_list):
		_refs_list.clear()

	if sel.is_empty():
		if is_instance_valid(_preview_tex):
			_preview_tex.texture = null
			_preview_tex.visible = true
		if is_instance_valid(_audio_preview_box):
			_audio_preview_box.visible = false
		if is_instance_valid(_text_preview_lbl):
			_text_preview_lbl.visible = false
			_text_preview_lbl.text = ""
			_text_preview_lbl.remove_theme_font_override("font")
		if is_instance_valid(_name_lbl):
			_name_lbl.text = "No asset selected"
		if is_instance_valid(_path_lbl):
			_path_lbl.text = "-"
		if is_instance_valid(_dims_lbl):
			_dims_lbl.text = "Details: -"
		if is_instance_valid(_size_lbl):
			_size_lbl.text = "File Size: -"
		if is_instance_valid(_status_lbl_insp):
			_status_lbl_insp.text = "Status: -"
			_status_lbl_insp.modulate = Color.WHITE
		if is_instance_valid(_replace_btn):
			_replace_btn.disabled = true
		if is_instance_valid(_del_sel_btn):
			_del_sel_btn.text = "Delete Selected"
			_del_sel_btn.disabled = true
		if is_instance_valid(_open_explorer_btn):
			_open_explorer_btn.disabled = true
		return

	if is_instance_valid(_open_explorer_btn):
		_open_explorer_btn.disabled = false

	if sel.size() > 1:
		var sum_bytes: int = 0
		var used_cnt: int = 0
		for p in sel:
			if _by_path.has(p):
				var r := _by_path[p] as Dictionary
				sum_bytes += int(r["bytes"])
				if bool(r["used"]):
					used_cnt += 1
		var first_rec: Dictionary = _by_path.get(sel[0], {}) as Dictionary
		if str(first_rec.get("kind", "other")) == "image":
			if is_instance_valid(_preview_tex):
				_preview_tex.texture = _load_fresh_preview(sel[0])
				_preview_tex.visible = true
			if is_instance_valid(_audio_preview_box):
				_audio_preview_box.visible = false
			if is_instance_valid(_text_preview_lbl):
				_text_preview_lbl.visible = false
				_text_preview_lbl.remove_theme_font_override("font")
		else:
			if is_instance_valid(_preview_tex):
				_preview_tex.texture = null
				_preview_tex.visible = false
			if is_instance_valid(_audio_preview_box):
				_audio_preview_box.visible = false
			if is_instance_valid(_text_preview_lbl):
				_text_preview_lbl.remove_theme_font_override("font")
				_text_preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				_text_preview_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				_text_preview_lbl.text = "%d files selected" % sel.size()
				_text_preview_lbl.visible = true
		if is_instance_valid(_name_lbl):
			_name_lbl.text = "%d assets selected" % sel.size()
		if is_instance_valid(_path_lbl):
			_path_lbl.text = "Multiple selection (%d unused, %d used)" % [sel.size() - used_cnt, used_cnt]
		if is_instance_valid(_dims_lbl):
			_dims_lbl.text = "Details: multiple"
		if is_instance_valid(_size_lbl):
			_size_lbl.text = "Total Size: %s" % _format_bytes(sum_bytes)
		if is_instance_valid(_status_lbl_insp):
			_status_lbl_insp.text = "Status: %d Used / %d Unused" % [used_cnt, sel.size() - used_cnt]
			_status_lbl_insp.modulate = Color(1.0, 0.52, 0.42) if used_cnt > 0 else Color(0.45, 0.96, 0.58)
		if is_instance_valid(_replace_btn):
			_replace_btn.disabled = true
		if is_instance_valid(_del_sel_btn):
			_del_sel_btn.text = "Delete Selected (%d)" % sel.size()
			_del_sel_btn.disabled = false
		if is_instance_valid(_refs_list):
			for p in sel:
				_refs_list.add_item(p.get_file())
		return

	var path: String = sel[0]
	var rec: Dictionary = _by_path.get(path, {}) as Dictionary
	var kind: String = str(rec.get("kind", "other"))
	var ext: String = str(rec.get("ext", ""))
	var w: int = int(rec.get("width", 0))
	var h: int = int(rec.get("height", 0))
	var details_str: String = _format_asset_details(rec)

	if kind == "image":
		if is_instance_valid(_preview_tex):
			_preview_tex.texture = _load_fresh_preview(path)
			_preview_tex.visible = true
		if is_instance_valid(_audio_preview_box):
			_audio_preview_box.visible = false
		if is_instance_valid(_text_preview_lbl):
			_text_preview_lbl.visible = false
			_text_preview_lbl.remove_theme_font_override("font")
		if is_instance_valid(_dims_lbl):
			_dims_lbl.text = "Dimensions: %d x %d px" % [w, h] if (w > 0 and h > 0) else "Dimensions: unknown"
	elif kind == "audio":
		if is_instance_valid(_preview_tex):
			_preview_tex.texture = null
			_preview_tex.visible = false
		if is_instance_valid(_text_preview_lbl):
			_text_preview_lbl.visible = false
			_text_preview_lbl.remove_theme_font_override("font")
		if is_instance_valid(_audio_preview_box):
			_audio_preview_box.visible = true
		if is_instance_valid(_audio_info_lbl):
			var dur: float = float(rec.get("duration", -1.0))
			var dur_str: String = ("%.2fs" % dur) if dur > 0.0 else "Unknown duration"
			_audio_info_lbl.text = "%s AUDIO\n%s" % [ext.to_upper(), dur_str]
		if is_instance_valid(_audio_play_btn):
			_audio_play_btn.text = "Play Audio"
		if is_instance_valid(_dims_lbl):
			_dims_lbl.text = "Audio: %s" % details_str
	elif kind == "font":
		if is_instance_valid(_preview_tex):
			_preview_tex.texture = null
			_preview_tex.visible = false
		if is_instance_valid(_audio_preview_box):
			_audio_preview_box.visible = false
		if is_instance_valid(_text_preview_lbl):
			_text_preview_lbl.remove_theme_font_override("font")
			if ResourceLoader.exists(path):
				var font_res := load(path) as Font
				if font_res != null:
					_text_preview_lbl.add_theme_font_override("font", font_res)
			_text_preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			_text_preview_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			_text_preview_lbl.text = "Aa Bb Cc Dd Ee\n0123456789\n(%s)" % ext.to_upper()
			_text_preview_lbl.visible = true
		if is_instance_valid(_dims_lbl):
			_dims_lbl.text = "Type: Font (.%s)" % ext
	else:
		if is_instance_valid(_preview_tex):
			_preview_tex.texture = null
			_preview_tex.visible = false
		if is_instance_valid(_audio_preview_box):
			_audio_preview_box.visible = false
		if is_instance_valid(_text_preview_lbl):
			_text_preview_lbl.remove_theme_font_override("font")
			var snippet: String = _read_text_preview(path, ext)
			if not snippet.is_empty():
				_text_preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
				_text_preview_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
				_text_preview_lbl.text = snippet
			else:
				_text_preview_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				_text_preview_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				_text_preview_lbl.text = "[%s FILE]" % (ext.to_upper() if not ext.is_empty() else "BINARY")
			_text_preview_lbl.visible = true
		if is_instance_valid(_dims_lbl):
			_dims_lbl.text = "Type: %s" % details_str

	if is_instance_valid(_name_lbl):
		_name_lbl.text = str(rec.get("name", path.get_file()))
	if is_instance_valid(_path_lbl):
		_path_lbl.text = path
	if is_instance_valid(_size_lbl):
		_size_lbl.text = "File Size: %s" % _format_bytes(int(rec.get("bytes", 0)))
	var used: bool = bool(rec.get("used", false))
	if is_instance_valid(_status_lbl_insp):
		_status_lbl_insp.text = ("Status: USED (%d refs)" % int(rec.get("ref_count", 0))) if used else "Status: UNUSED"
		_status_lbl_insp.modulate = Color(0.40, 0.96, 0.56) if used else Color(1.0, 0.56, 0.36)
	if is_instance_valid(_replace_btn):
		_replace_btn.disabled = false
	if is_instance_valid(_del_sel_btn):
		_del_sel_btn.text = "Delete Selected"
		_del_sel_btn.disabled = false
	if is_instance_valid(_refs_list):
		for mr in (rec.get("map_refs", []) as Array):
			_refs_list.add_item(str(mr))
		for cr in (rec.get("code_refs", []) as Array):
			_refs_list.add_item(str(cr))
		if _refs_list.item_count == 0:
			_refs_list.add_item("Unused — safe to delete")


func _load_fresh_preview(res_path: String) -> Texture2D:
	var abs_p: String = ProjectSettings.globalize_path(res_path)
	if FileAccess.file_exists(abs_p):
		var img := Image.load_from_file(abs_p)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	if ResourceLoader.exists(res_path):
		return load(res_path) as Texture2D
	return null


func _load_fresh_audio(res_path: String) -> AudioStream:
	var abs_p: String = ProjectSettings.globalize_path(res_path)
	var ext: String = res_path.get_extension().to_lower()
	if runtime_replaced_paths.has(res_path) or not ResourceLoader.exists(res_path):
		if FileAccess.file_exists(abs_p):
			if ext == "ogg":
				return AudioStreamOggVorbis.load_from_file(abs_p)
			if ext == "wav":
				return AudioStreamWAV.load_from_file(abs_p)
			if ext == "mp3":
				var rf := FileAccess.open(abs_p, FileAccess.READ)
				if rf != null:
					var mp3 := AudioStreamMP3.new()
					mp3.data = rf.get_buffer(int(rf.get_length()))
					return mp3
	if ResourceLoader.exists(res_path):
		return load(res_path) as AudioStream
	return null


func _on_audio_play_toggled() -> void:
	if not is_instance_valid(_audio_player):
		return
	if _audio_player.playing:
		_stop_audio_preview()
		return
	var sel := _get_selected_paths()
	if sel.size() != 1:
		return
	var st := _load_fresh_audio(sel[0])
	if st == null:
		if is_instance_valid(_bottom_status_lbl):
			_bottom_status_lbl.text = "Could not decode audio: %s" % sel[0].get_file()
		return
	_audio_player.stream = st
	_audio_player.play()
	if is_instance_valid(_audio_play_btn):
		_audio_play_btn.text = "Stop Audio"


func _stop_audio_preview() -> void:
	if is_instance_valid(_audio_player):
		if _audio_player.playing:
			_audio_player.stop()
		_audio_player.stream = null
	if is_instance_valid(_audio_play_btn):
		_audio_play_btn.text = "Play Audio"


func _on_audio_finished() -> void:
	if is_instance_valid(_audio_play_btn):
		_audio_play_btn.text = "Play Audio"


static func _read_text_preview(res_path: String, ext: String) -> String:
	if not (ext in ["json", "tres", "tscn", "gdshader", "shader", "txt", "cfg", "md"]):
		return ""
	var abs_p: String = ProjectSettings.globalize_path(res_path)
	if not FileAccess.file_exists(abs_p):
		return ""
	var f := FileAccess.open(abs_p, FileAccess.READ)
	if f == null:
		return ""
	var lines: Array[String] = []
	var total_chars: int = 0
	while not f.eof_reached() and lines.size() < 10 and total_chars < 420:
		var ln: String = f.get_line()
		if lines.size() == 9:
			ln = ln.left(80)
		lines.append(ln)
		total_chars += ln.length() + 1
	var joined: String = "\n".join(lines).strip_edges()
	if joined.length() > 420:
		joined = joined.left(417) + "..."
	return joined


static func _format_bytes(b: int) -> String:
	if b >= 1048576:
		return "%.2f MB" % (float(b) / 1048576.0)
	if b >= 1024:
		return "%.1f KB" % (float(b) / 1024.0)
	return "%d B" % b


func _on_delete_selected_pressed() -> void:
	var sel := _get_selected_paths()
	if sel.is_empty():
		return
	var used_paths: Array[String] = []
	var total_bytes: int = 0
	for p in sel:
		if _by_path.has(p):
			var rec := _by_path[p] as Dictionary
			total_bytes += int(rec["bytes"])
			if bool(rec["used"]):
				used_paths.append(p)
	_pending_delete_paths = sel
	_pending_delete_label = "selected asset(s)"
	var msg: String = "Permanently delete %d selected asset(s) (%s) and their .import sidecars?" % [sel.size(), _format_bytes(total_bytes)]
	if not used_paths.is_empty():
		var sample: String = ""
		for i in range(mini(4, used_paths.size())):
			sample += "\n  • " + used_paths[i]
		if used_paths.size() > 4:
			sample += "\n  ... and %d more" % (used_paths.size() - 4)
		msg += "\n\nWARNING: %d selected asset(s) are currently USED! Deleting them may break maps or scripts:%s" % [used_paths.size(), sample]
	_confirm_dlg.dialog_text = msg
	_confirm_dlg.popup_centered()


func _on_delete_unused_pressed() -> void:
	var targets: Array[String] = []
	var total_bytes: int = 0
	for rec in _filtered_assets:
		if not bool(rec["used"]):
			targets.append(str(rec["path"]))
			total_bytes += int(rec["bytes"])
	if targets.is_empty():
		return
	_pending_delete_paths = targets
	_pending_delete_label = "unused asset(s)"
	var sample: String = ""
	for i in range(mini(5, targets.size())):
		sample += "\n  • " + targets[i]
	if targets.size() > 5:
		sample += "\n  ... and %d more" % (targets.size() - 5)
	_confirm_dlg.dialog_text = "Permanently delete %d UNUSED asset(s) (%s) shown in the current view?%s" % [targets.size(), _format_bytes(total_bytes), sample]
	_confirm_dlg.popup_centered()


func _execute_pending_delete() -> void:
	if _pending_delete_paths.is_empty():
		return
	var deleted: Array[String] = []
	var failed: int = 0
	for p in _pending_delete_paths:
		var abs_p: String = ProjectSettings.globalize_path(p)
		if FileAccess.file_exists(abs_p):
			var err: Error = DirAccess.remove_absolute(abs_p)
			if err == OK:
				deleted.append(p)
				runtime_replaced_paths.erase(p)
				var imp_p: String = abs_p + ".import"
				if FileAccess.file_exists(imp_p):
					DirAccess.remove_absolute(imp_p)
			else:
				failed += 1
		else:
			failed += 1
	_pending_delete_paths.clear()
	if not deleted.is_empty():
		assets_modified.emit({}, deleted)
	refresh_scan()
	if is_instance_valid(_bottom_status_lbl):
		if failed > 0:
			_bottom_status_lbl.text = "Deleted %d %s (%d failed)." % [deleted.size(), _pending_delete_label, failed]
		else:
			_bottom_status_lbl.text = "Deleted %d %s." % [deleted.size(), _pending_delete_label]


func _on_replace_pressed() -> void:
	var sel := _get_selected_paths()
	if sel.size() != 1:
		return
	_pending_replace_path = sel[0]
	var rec: Dictionary = _by_path.get(_pending_replace_path, {}) as Dictionary
	var kind: String = str(rec.get("kind", "other"))
	var ext: String = str(rec.get("ext", ""))
	if kind == "image":
		_replace_dlg.title = "Choose Replacement Image"
		_replace_dlg.filters = PackedStringArray(["*.png, *.webp, *.jpg, *.jpeg, *.svg ; Image Files"])
	elif kind == "audio":
		_replace_dlg.title = "Choose Replacement Audio"
		_replace_dlg.filters = PackedStringArray(["*.ogg, *.wav, *.mp3 ; Audio Files"])
	elif kind == "data":
		_replace_dlg.title = "Choose Replacement Data File"
		_replace_dlg.filters = PackedStringArray(["*.json ; JSON Files", "*.* ; All Files"])
	elif kind == "font":
		_replace_dlg.title = "Choose Replacement Font"
		_replace_dlg.filters = PackedStringArray(["*.ttf, *.otf, *.woff, *.woff2 ; Font Files"])
	else:
		_replace_dlg.title = "Choose Replacement File"
		if not ext.is_empty():
			_replace_dlg.filters = PackedStringArray(["*.%s ; %s Files" % [ext, ext.to_upper()], "*.* ; All Files"])
		else:
			_replace_dlg.filters = PackedStringArray(["*.* ; All Files"])
	_replace_dlg.current_file = _pending_replace_path.get_file()
	_replace_dlg.popup_centered_ratio(0.65)


func _on_replace_file_selected(src_abs_path: String) -> void:
	if _pending_replace_path.is_empty():
		return
	var old_res_path: String = _pending_replace_path
	_pending_replace_path = ""
	var rec: Dictionary = _by_path.get(old_res_path, {}) as Dictionary
	var kind: String = str(rec.get("kind", _detect_asset_kind(old_res_path.get_extension().to_lower())))
	var has_code_refs: bool = not (rec.get("code_refs", []) as Array).is_empty()
	var src_norm: String = src_abs_path.replace("\\", "/")
	var old_ext: String = old_res_path.get_extension().to_lower()
	var src_ext: String = src_norm.get_extension().to_lower()

	if kind != "image":
		_stop_audio_preview()
		if not FileAccess.file_exists(src_abs_path) or _get_file_size(src_abs_path) <= 0:
			if is_instance_valid(_bottom_status_lbl):
				_bottom_status_lbl.text = "Replace failed: could not read '%s'." % src_abs_path.get_file()
			return
		if has_code_refs and src_ext != old_ext:
			if is_instance_valid(_bottom_status_lbl):
				_bottom_status_lbl.text = "Replace cancelled: code-referenced .%s asset must be replaced with a .%s file." % [old_ext, old_ext]
			return
		var target_res_path: String = old_res_path
		if not has_code_refs and src_ext != old_ext:
			target_res_path = old_res_path.get_base_dir().path_join(src_norm.get_file())
		var target_abs: String = ProjectSettings.globalize_path(target_res_path)
		var old_abs: String = ProjectSettings.globalize_path(old_res_path)
		var copied: bool = true
		if src_norm.to_lower() != target_abs.replace("\\", "/").to_lower():
			copied = _copy_file_raw(src_abs_path, target_abs)
		if not copied:
			if is_instance_valid(_bottom_status_lbl):
				_bottom_status_lbl.text = "Replace failed: could not write '%s'." % target_res_path
			return
		runtime_replaced_paths[target_res_path] = true
		var dst_imp_nonimg: String = target_abs + ".import"
		if FileAccess.file_exists(dst_imp_nonimg):
			DirAccess.remove_absolute(dst_imp_nonimg)
		var removed_list: Array[String] = []
		if target_res_path != old_res_path and FileAccess.file_exists(old_abs):
			DirAccess.remove_absolute(old_abs)
			runtime_replaced_paths.erase(old_res_path)
			var old_imp_nonimg: String = old_abs + ".import"
			if FileAccess.file_exists(old_imp_nonimg):
				DirAccess.remove_absolute(old_imp_nonimg)
			removed_list.append(old_res_path)
		assets_modified.emit({old_res_path: target_res_path}, removed_list)
		refresh_scan()
		_select_path(target_res_path)
		if is_instance_valid(_bottom_status_lbl):
			_bottom_status_lbl.text = "Replaced %s (%s)." % [target_res_path.get_file(), _format_bytes(_get_file_size(target_abs))]
		return

	var img := Image.load_from_file(src_abs_path)
	if img == null or img.is_empty():
		if is_instance_valid(_bottom_status_lbl):
			_bottom_status_lbl.text = "Replace failed: could not load image '%s'." % src_abs_path.get_file()
		return

	var proj_root: String = ProjectSettings.globalize_path("res://").replace("\\", "/")
	if not proj_root.ends_with("/"):
		proj_root += "/"
	var assets_abs_prefix: String = proj_root + "assets/"

	# Case 1: Selected another existing asset already inside res://assets/
	if src_norm.to_lower().begins_with(assets_abs_prefix.to_lower()) and not has_code_refs:
		var rel: String = src_norm.substr(proj_root.length())
		var picked_res_path: String = "res://" + rel
		if picked_res_path == old_res_path:
			runtime_replaced_paths[old_res_path] = true
			assets_modified.emit({old_res_path: old_res_path}, [])
			refresh_scan()
			_select_path(old_res_path)
			return
		var swap_info: Dictionary = _swap_map_references(old_res_path, picked_res_path)
		assets_modified.emit({old_res_path: picked_res_path}, [])
		refresh_scan()
		_select_path(picked_res_path)
		if is_instance_valid(_bottom_status_lbl):
			_bottom_status_lbl.text = "Swapped %s -> %s (%d refs across %d maps)." % [old_res_path.get_file(), picked_res_path.get_file(), int(swap_info["refs"]), int(swap_info["maps"])]
		return

	# Case 2: Uploaded external file (or overwriting a code-referenced path in place)
	var new_res_path: String = old_res_path
	if not has_code_refs:
		new_res_path = old_res_path.get_base_dir().path_join(src_norm.get_file())

	var dst_abs_path: String = ProjectSettings.globalize_path(new_res_path)
	var old_abs_path: String = ProjectSettings.globalize_path(old_res_path)
	var write_ok: bool = false

	if src_norm.to_lower() == dst_abs_path.replace("\\", "/").to_lower():
		write_ok = true
	elif has_code_refs and src_ext != old_ext:
		if old_ext == "png":
			write_ok = (img.save_png(dst_abs_path) == OK)
		elif old_ext == "webp":
			write_ok = (img.save_webp(dst_abs_path, false, 0.95) == OK)
		elif old_ext == "jpg" or old_ext == "jpeg":
			write_ok = (img.save_jpg(dst_abs_path, 0.94) == OK)
		else:
			write_ok = _copy_file_raw(src_abs_path, dst_abs_path)
	else:
		write_ok = _copy_file_raw(src_abs_path, dst_abs_path)

	if not write_ok:
		if is_instance_valid(_bottom_status_lbl):
			_bottom_status_lbl.text = "Replace failed: could not write '%s'." % new_res_path
		return

	runtime_replaced_paths[new_res_path] = true
	var dst_imp: String = dst_abs_path + ".import"
	if FileAccess.file_exists(dst_imp):
		DirAccess.remove_absolute(dst_imp)

	var swap_res: Dictionary = {"maps": 0, "refs": 0}
	var deleted_list: Array[String] = []
	if new_res_path != old_res_path:
		swap_res = _swap_map_references(old_res_path, new_res_path)
		if FileAccess.file_exists(old_abs_path):
			DirAccess.remove_absolute(old_abs_path)
			runtime_replaced_paths.erase(old_res_path)
		var old_imp: String = old_abs_path + ".import"
		if FileAccess.file_exists(old_imp):
			DirAccess.remove_absolute(old_imp)
		deleted_list.append(old_res_path)

	assets_modified.emit({old_res_path: new_res_path}, deleted_list)
	refresh_scan()
	_select_path(new_res_path)
	if is_instance_valid(_bottom_status_lbl):
		var sz := img.get_size()
		if new_res_path != old_res_path:
			_bottom_status_lbl.text = "Replaced %s -> %s (%dx%d px) • Swapped %d refs across %d maps." % [
				old_res_path.get_file(), new_res_path.get_file(), sz.x, sz.y, int(swap_res["refs"]), int(swap_res["maps"])
			]
		else:
			_bottom_status_lbl.text = "Replaced %s in-place (%dx%d px)." % [new_res_path.get_file(), sz.x, sz.y]


static func _copy_file_raw(src_abs: String, dst_abs: String) -> bool:
	var rf := FileAccess.open(src_abs, FileAccess.READ)
	if rf == null:
		return false
	var bytes: PackedByteArray = rf.get_buffer(int(rf.get_length()))
	rf.close()
	var wf := FileAccess.open(dst_abs, FileAccess.WRITE)
	if wf == null:
		return false
	wf.store_buffer(bytes)
	wf.flush()
	wf.close()
	return true


func _swap_map_references(old_res_path: String, new_res_path: String) -> Dictionary:
	var maps_changed: int = 0
	var refs_swapped: int = 0
	for map_path in _collect_all_map_json_paths():
		var txt: String = FileAccess.get_file_as_string(map_path)
		if txt.is_empty():
			continue
		var parsed: Variant = JSON.parse_string(txt)
		if not (parsed is Dictionary):
			continue
		var d: Dictionary = parsed as Dictionary
		var file_swaps: int = 0
		if str(d.get("bg_path", "")) == old_res_path:
			d["bg_path"] = new_res_path
			file_swaps += 1
		var items: Array = d.get("items", []) as Array
		for raw_it in items:
			if not (raw_it is Dictionary):
				continue
			var it := raw_it as Dictionary
			if str(it.get("path", "")) == old_res_path:
				it["path"] = new_res_path
				file_swaps += 1
			if it.has("parts") and it["parts"] is Array:
				for raw_pt in (it["parts"] as Array):
					if raw_pt is Dictionary:
						var pt := raw_pt as Dictionary
						if str(pt.get("path", "")) == old_res_path:
							pt["path"] = new_res_path
							file_swaps += 1
		if file_swaps > 0:
			var wf := FileAccess.open(map_path, FileAccess.WRITE)
			if wf != null:
				wf.store_string(JSON.stringify(d, "\t"))
				wf.flush()
				wf.close()
				maps_changed += 1
				refs_swapped += file_swaps
	return {"maps": maps_changed, "refs": refs_swapped}


func _select_path(res_path: String) -> void:
	if not is_instance_valid(_tree):
		return
	var root := _tree.get_root()
	if root == null:
		return
	var ch := root.get_first_child()
	while ch != null:
		if str(ch.get_metadata(0)) == res_path:
			_tree.deselect_all()
			ch.select(0)
			_tree.scroll_to_item(ch)
			_update_inspector()
			return
		ch = ch.get_next()
