extends Control

const UIStyle = preload("res://scripts/UIStyle.gd")
const DEMO_ARENA_SCRIPT = preload("res://scripts/ModeDemoArena.gd")

var _running: bool = false
var _elapsed: float = 0.0
var _phase: int = 0
var _joined_count: int = 1
var _bot_names: Array[String] = []
var _bot_avatars: Array[Dictionary] = []
var _head_icon_cache: Dictionary = {}

var _status_lbl: Label
var _lobby_root: VBoxContainer
var _top_hint_lbl: Label
var _slot_cards: Array[PanelContainer] = []
var _start_bar: PanelContainer
var _start_bar_lbl: Label
var _vpc: SubViewportContainer
var _vp: SubViewport
var _arena: Node = null

var _style_slot_open: StyleBoxFlat
var _style_slot_leader: StyleBoxFlat
var _style_slot_member: StyleBoxFlat
var _style_start_idle: StyleBoxFlat
var _style_start_active: StyleBoxFlat


func _ready() -> void:
	custom_minimum_size = Vector2(490, 296)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	clip_contents = true
	_init_styles()
	_build_preview_ui()
	set_process(false)


func _init_styles() -> void:
	_style_slot_open = StyleBoxFlat.new()
	_style_slot_open.bg_color = Color(0.11, 0.14, 0.19, 0.94)
	_style_slot_open.border_width_left = 1
	_style_slot_open.border_width_right = 1
	_style_slot_open.border_width_top = 1
	_style_slot_open.border_width_bottom = 1
	_style_slot_open.border_color = Color(0.24, 0.36, 0.44, 0.65)
	_style_slot_open.corner_radius_top_left = 5
	_style_slot_open.corner_radius_top_right = 5
	_style_slot_open.corner_radius_bottom_left = 5
	_style_slot_open.corner_radius_bottom_right = 5
	_style_slot_open.content_margin_left = 4
	_style_slot_open.content_margin_right = 4
	_style_slot_open.content_margin_top = 3
	_style_slot_open.content_margin_bottom = 3

	_style_slot_leader = StyleBoxFlat.new()
	_style_slot_leader.bg_color = Color(0.19, 0.23, 0.29, 0.98)
	_style_slot_leader.border_width_left = 2
	_style_slot_leader.border_width_right = 2
	_style_slot_leader.border_width_top = 2
	_style_slot_leader.border_width_bottom = 2
	_style_slot_leader.border_color = Color(0.46, 0.88, 0.98, 0.95)
	_style_slot_leader.corner_radius_top_left = 5
	_style_slot_leader.corner_radius_top_right = 5
	_style_slot_leader.corner_radius_bottom_left = 5
	_style_slot_leader.corner_radius_bottom_right = 5
	_style_slot_leader.content_margin_left = 4
	_style_slot_leader.content_margin_right = 4
	_style_slot_leader.content_margin_top = 3
	_style_slot_leader.content_margin_bottom = 3

	_style_slot_member = _style_slot_leader.duplicate()
	_style_slot_member.border_color = Color(0.32, 0.86, 0.62, 0.88)

	_style_start_idle = StyleBoxFlat.new()
	_style_start_idle.bg_color = Color(0.08, 0.36, 0.18, 0.96)
	_style_start_idle.border_width_left = 1
	_style_start_idle.border_width_right = 1
	_style_start_idle.border_width_top = 1
	_style_start_idle.border_width_bottom = 1
	_style_start_idle.border_color = Color(0.28, 0.90, 0.48, 0.88)
	_style_start_idle.corner_radius_top_left = 5
	_style_start_idle.corner_radius_top_right = 5
	_style_start_idle.corner_radius_bottom_left = 5
	_style_start_idle.corner_radius_bottom_right = 5
	_style_start_idle.content_margin_top = 4
	_style_start_idle.content_margin_bottom = 4

	_style_start_active = _style_start_idle.duplicate()
	_style_start_active.bg_color = Color(0.14, 0.52, 0.24, 1.0)
	_style_start_active.border_color = Color(0.68, 1.0, 0.56, 1.0)


func _build_preview_ui() -> void:
	# Live Map SubViewport (shown during Phase 3: Spawning on Map)
	_vpc = SubViewportContainer.new()
	_vpc.stretch = true
	_vpc.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vpc.visible = false
	add_child(_vpc)

	_vp = SubViewport.new()
	_vp.world_2d = World2D.new()
	_vp.size = Vector2i(490, 296)
	_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_vpc.add_child(_vp)

	# Miniature Replica of the Real Squad Slots Local Wi-Fi Lobby
	_lobby_root = VBoxContainer.new()
	_lobby_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lobby_root.add_theme_constant_override("separation", 6)
	add_child(_lobby_root)

	# Top Room Info Bar
	var top_bar := PanelContainer.new()
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0.08, 0.12, 0.18, 0.96)
	tsb.border_width_left = 1
	tsb.border_width_right = 1
	tsb.border_width_top = 1
	tsb.border_width_bottom = 1
	tsb.border_color = Color(0.28, 0.72, 0.88, 0.72)
	tsb.corner_radius_top_left = 6
	tsb.corner_radius_top_right = 6
	tsb.corner_radius_bottom_left = 6
	tsb.corner_radius_bottom_right = 6
	tsb.content_margin_left = 10
	tsb.content_margin_right = 10
	tsb.content_margin_top = 4
	tsb.content_margin_bottom = 4
	top_bar.add_theme_stylebox_override("panel", tsb)
	_lobby_root.add_child(top_bar)

	var top_row := HBoxContainer.new()
	top_row.add_theme_constant_override("separation", 8)
	top_bar.add_child(top_row)

	_top_hint_lbl = Label.new()
	_top_hint_lbl.text = "Host a room or tap a nearby Wi-Fi game to join!"
	_top_hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_top_hint_lbl.clip_text = true
	_top_hint_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_top_hint_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_top_hint_lbl.add_theme_font_size_override("font_size", 10)
	_top_hint_lbl.modulate = Color(0.92, 0.96, 1.0)
	top_row.add_child(_top_hint_lbl)

	var ip_lbl := Label.new()
	ip_lbl.text = "Room IP: 192.168.100.10"
	ip_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	ip_lbl.add_theme_font_size_override("font_size", 10)
	ip_lbl.modulate = Color(0.38, 0.96, 0.56)
	top_row.add_child(ip_lbl)

	# Squad Slots Main Frame
	var slots_frame := PanelContainer.new()
	slots_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var fsb := StyleBoxFlat.new()
	fsb.bg_color = Color(0.06, 0.09, 0.15, 0.98)
	fsb.border_width_left = 2
	fsb.border_width_right = 2
	fsb.border_width_top = 2
	fsb.border_width_bottom = 2
	fsb.border_color = Color(0.32, 0.58, 0.72, 0.72)
	fsb.corner_radius_top_left = 7
	fsb.corner_radius_top_right = 7
	fsb.corner_radius_bottom_left = 7
	fsb.corner_radius_bottom_right = 7
	fsb.content_margin_left = 8
	fsb.content_margin_right = 8
	fsb.content_margin_top = 6
	fsb.content_margin_bottom = 6
	slots_frame.add_theme_stylebox_override("panel", fsb)
	_lobby_root.add_child(slots_frame)

	var fv := VBoxContainer.new()
	fv.add_theme_constant_override("separation", 5)
	slots_frame.add_child(fv)

	var hdr_lbl := Label.new()
	hdr_lbl.text = "SQUAD SLOTS"
	hdr_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	hdr_lbl.add_theme_font_size_override("font_size", 11)
	hdr_lbl.modulate = Color(1.0, 0.82, 0.32)
	fv.add_child(hdr_lbl)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	fv.add_child(grid)

	_slot_cards.clear()
	for _i in range(10):
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _style_slot_open)
		grid.add_child(card)
		_slot_cards.append(card)

	# Bottom Green START BATTLE Bar
	_start_bar = PanelContainer.new()
	_start_bar.add_theme_stylebox_override("panel", _style_start_idle)
	fv.add_child(_start_bar)

	_start_bar_lbl = Label.new()
	_start_bar_lbl.text = "START BATTLE (1/10)"
	_start_bar_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_start_bar_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_start_bar_lbl.add_theme_font_size_override("font_size", 12)
	_start_bar_lbl.add_theme_color_override("font_color", Color(0.97, 0.99, 1.0))
	_start_bar_lbl.add_theme_color_override("font_outline_color", Color(0.02, 0.06, 0.04, 0.95))
	_start_bar_lbl.add_theme_constant_override("outline_size", 2)
	_start_bar.add_child(_start_bar_lbl)

	# Bottom floating stage indicator (shown over map spawn)
	_status_lbl = Label.new()
	_status_lbl.anchor_left = 0.0
	_status_lbl.anchor_right = 1.0
	_status_lbl.anchor_top = 1.0
	_status_lbl.anchor_bottom = 1.0
	_status_lbl.offset_top = -24.0
	_status_lbl.offset_bottom = -4.0
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.add_theme_font_override("font", UIStyle.FONT_MAIN)
	_status_lbl.add_theme_font_size_override("font_size", 11)
	_status_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_status_lbl.add_theme_constant_override("outline_size", 3)
	_status_lbl.modulate = Color(1.0, 0.88, 0.36)
	_status_lbl.visible = false
	add_child(_status_lbl)


func _make_head_icon(av: Dictionary) -> Texture2D:
	var arch_id: int = clampi(int(av.get("archetype_id", 0)), 0, ProfileManager.ARCHETYPES.size() - 1)
	var arch: Dictionary = ProfileManager.ARCHETYPES[arch_id]
	var parts: Dictionary = arch.get("parts", {})
	var def_part: int = ProfileManager.get_archetype_part_id(arch_id)
	var skin_id: int = ModularCharacter.clamp_skin_id(int(av.get("skin_id", parts.get("skin", def_part))))
	var torso_id: int = clampi(int(av.get("torso_id", parts.get("torso", def_part))), 0, ModularCharacter.MAX_PART_INDEX)
	var raw_head: int = int(av.get("head_id", parts.get("head", def_part)))
	var head_id: int = ModularCharacter.clamp_head_id(raw_head) if raw_head >= 0 else -1
	var face_acc_id: int = ModularCharacter.clamp_face_acc_id(int(av.get("face_acc_id", -1)))
	var mask_id: int = ModularCharacter.clamp_mask_id(int(av.get("mask_id", -1)))
	var key: String = "%d_%d_%d_%d_%d_%d" % [arch_id, skin_id, torso_id, head_id, face_acc_id, mask_id]
	if _head_icon_cache.has(key):
		return _head_icon_cache[key] as Texture2D

	var skin_path: String = ModularCharacter.get_part_texture_path("skin", skin_id)
	var skin_tex: Texture2D = (load(skin_path) as Texture2D) if ResourceLoader.exists(skin_path) else null
	var head_tex: Texture2D = null
	if head_id >= 0:
		var head_path: String = ModularCharacter.get_part_texture_path("head", head_id)
		if ResourceLoader.exists(head_path):
			head_tex = load(head_path) as Texture2D
	if skin_tex == null and head_tex == null:
		return null
	var canvas := Image.create(192, 192, false, Image.FORMAT_RGBA8)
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
		var sx: float = base_s * sc.x * 1.6
		var sy: float = base_s * sc.y * 1.6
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
	var center := Vector2(96.0, 96.0)

	var h_piv := ModularCharacter.get_asset_pivot("head", head_id, skin_id) if head_id >= 0 else Vector2.ZERO
	var h_sc := (ModularCharacter.get_asset_scale("head", head_id, skin_id) * skin_sc) if head_id >= 0 else Vector2.ONE
	var h_fl := ModularCharacter.get_asset_flip("head", head_id, skin_id) if head_id >= 0 else Vector2i.ZERO
	var h_z := ModularCharacter.get_asset_z_offset("head", head_id, skin_id) if head_id >= 0 else 0

	if head_tex != null and h_z < skin_z:
		blit_part.call(head_tex, center, h_piv, h_sc, h_fl)
		blit_part.call(skin_tex, center, skin_piv, skin_sc, skin_fl)
	else:
		blit_part.call(skin_tex, center, skin_piv, skin_sc, skin_fl)
		if head_tex != null:
			blit_part.call(head_tex, center, h_piv, h_sc, h_fl)

	if mask_id >= 0:
		var m_path: String = ModularCharacter.get_mask_texture_path(mask_id)
		if not m_path.is_empty() and ResourceLoader.exists(m_path):
			var m_tex: Texture2D = load(m_path) as Texture2D
			var m_piv := ModularCharacter.get_asset_pivot("mask", mask_id, skin_id)
			var m_sc := ModularCharacter.get_asset_scale("mask", mask_id, skin_id) * skin_sc
			var m_fl := ModularCharacter.get_asset_flip("mask", mask_id, skin_id)
			blit_part.call(m_tex, center, m_piv, m_sc, m_fl)

	if face_acc_id >= 0:
		var f_path: String = ModularCharacter.get_face_acc_texture_path(face_acc_id)
		if not f_path.is_empty() and ResourceLoader.exists(f_path):
			var f_tex: Texture2D = load(f_path) as Texture2D
			var f_piv := ModularCharacter.get_asset_pivot("face_acc", face_acc_id, skin_id)
			var f_sc := ModularCharacter.get_asset_scale("face_acc", face_acc_id, skin_id) * skin_sc
			var f_fl := ModularCharacter.get_asset_flip("face_acc", face_acc_id, skin_id)
			blit_part.call(f_tex, center, f_piv, f_sc, f_fl)

	var used: Rect2i = canvas.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return null
	var trimmed: Image = canvas.get_region(used)
	var sf: float = 88.0 / float(maxi(used.size.x, used.size.y))
	var tw: int = maxi(1, int(round(float(used.size.x) * sf)))
	var th: int = maxi(1, int(round(float(used.size.y) * sf)))
	trimmed.resize(tw, th, Image.INTERPOLATE_LANCZOS)
	var sq := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	sq.fill(Color(0, 0, 0, 0))
	sq.blit_rect(trimmed, Rect2i(0, 0, tw, th), Vector2i((96 - tw) / 2, (96 - th) / 2))
	var tex_out := ImageTexture.create_from_image(sq)
	_head_icon_cache[key] = tex_out
	return tex_out


func start_demo() -> void:
	_running = true
	_reset_cycle()
	set_process(true)


func stop_demo() -> void:
	_running = false
	set_process(false)
	_clear_arena()


func _clear_arena() -> void:
	if is_instance_valid(_arena):
		_arena.queue_free()
		_arena = null
	if is_instance_valid(_vpc):
		_vpc.visible = false
	if is_instance_valid(_status_lbl):
		_status_lbl.visible = false


func _reset_cycle() -> void:
	_clear_arena()
	_elapsed = 0.0
	_phase = 0
	_joined_count = 1
	_bot_names.clear()
	_bot_avatars.clear()

	# Slot 0: Local player as Leader
	_bot_names.append(ProfileManager.player_name)
	_bot_avatars.append(ProfileManager.to_dict())

	# Slots 1..4: Real in-game Agents joining over Local Wi-Fi
	var used_arch: Array[int] = []
	for _i in range(4):
		_bot_names.append(ProfileManager.random_player_name())
		if AgentData.AGENTS.size() > 0:
			var aid: int = randi() % AgentData.AGENTS.size()
			while aid in used_arch and used_arch.size() < AgentData.AGENTS.size():
				aid = randi() % AgentData.AGENTS.size()
			used_arch.append(aid)
			_bot_avatars.append(ProfileManager.build_archetype_avatar_dict(aid))

	if is_instance_valid(_lobby_root):
		_lobby_root.visible = true
	_refresh_lobby_slots()


func _refresh_lobby_slots() -> void:
	for i in range(_slot_cards.size()):
		var card: PanelContainer = _slot_cards[i]
		if not is_instance_valid(card):
			continue
		for c in card.get_children():
			c.queue_free()

		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		v.add_theme_constant_override("separation", 5)
		card.add_child(v)

		if i < _joined_count and i < _bot_names.size():
			var is_ldr: bool = (i == 0)
			card.add_theme_stylebox_override("panel", _style_slot_leader if is_ldr else _style_slot_member)

			var head_tr := TextureRect.new()
			head_tr.texture = _make_head_icon(_bot_avatars[i])
			head_tr.custom_minimum_size = Vector2(78, 78)
			head_tr.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			head_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			head_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			v.add_child(head_tr)

			var nl := Label.new()
			nl.text = _bot_names[i]
			nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nl.clip_text = true
			nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			nl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			nl.add_theme_font_size_override("font_size", 16)
			nl.add_theme_color_override("font_color", Color(0.97, 0.99, 1.0))
			nl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.95))
			nl.add_theme_constant_override("outline_size", 3)
			v.add_child(nl)

			var rl := Label.new()
			rl.text = "★ LEADER" if is_ldr else "MEMBER"
			rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			rl.add_theme_font_override("font", UIStyle.FONT_MAIN)
			rl.add_theme_font_size_override("font_size", 12)
			rl.add_theme_color_override("font_color", Color(1.0, 0.86, 0.30) if is_ldr else Color(0.42, 0.96, 0.62))
			rl.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.95))
			rl.add_theme_constant_override("outline_size", 2)
			v.add_child(rl)
		else:
			card.add_theme_stylebox_override("panel", _style_slot_open)
			var ol := Label.new()
			ol.text = "Slot %d\nOpen" % (i + 1)
			ol.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ol.add_theme_font_override("font", UIStyle.FONT_MAIN)
			ol.add_theme_font_size_override("font_size", 14)
			ol.modulate = Color(0.45, 0.52, 0.62)
			v.add_child(ol)

	if is_instance_valid(_start_bar_lbl):
		_start_bar_lbl.text = "START BATTLE (%d/10)" % _joined_count


func _process(delta: float) -> void:
	if not _running:
		return
	_elapsed += delta
	if _elapsed < 1.3:
		_top_hint_lbl.text = "Hosting Local Wi-Fi room — waiting for nearby players..."
		_start_bar.add_theme_stylebox_override("panel", _style_start_idle)
		_start_bar_lbl.text = "START BATTLE (1/10)"
	elif _elapsed < 4.5:
		var target_joined: int = mini(5, 1 + int((_elapsed - 1.3) / 0.72) + 1)
		if target_joined != _joined_count:
			_joined_count = target_joined
			_refresh_lobby_slots()
		_top_hint_lbl.text = "Nearby players joining squad over Local Wi-Fi (%d/10)..." % _joined_count
		_start_bar.add_theme_stylebox_override("panel", _style_start_idle)
	elif _elapsed < 6.0:
		if _joined_count < 5:
			_joined_count = 5
			_refresh_lobby_slots()
		var rem: int = maxi(1, int(ceil(6.0 - _elapsed)))
		_top_hint_lbl.text = "Leader tapped START BATTLE — launching match!"
		_start_bar.add_theme_stylebox_override("panel", _style_start_active)
		_start_bar_lbl.text = "START BATTLE (5/10)  •  LAUNCHING IN %d..." % rem
	elif _elapsed < 10.6:
		if _phase < 3:
			_phase = 3
			_lobby_root.visible = false
			_vpc.visible = true
			_status_lbl.visible = true
			_arena = DEMO_ARENA_SCRIPT.new()
			_arena.set("demo_is_agent", false)
			_arena.set("zoom_level", 5)
			_vp.add_child(_arena)
		_status_lbl.text = "SPAWNING SQUAD ON MAP!"
	else:
		_reset_cycle()
