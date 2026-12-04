class_name UIStyle
extends RefCounted

const FONT_MAIN: FontFile = preload("res://assets/Layer Lab/Fonts/LilitaOne-Regular.ttf")
const FONT_TITLE: FontFile = FONT_MAIN

const BTN_TEXTURES: Dictionary = {
	"green": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Green.Png"),
	"blue": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Blue.Png"),
	"orange": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Orange.Png"),
	"purple": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Purple.Png"),
	"red": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Red.Png"),
	"sky": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Sky.Png"),
	"dark": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Dark.Png"),
	"gray": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Gray.Png"),
	"yellow": preload("res://assets/Layer Lab/Sprite/Components/Button/Button01_Yellow.Png")
}

const FRAME_TEXTURES: Dictionary = {
	"blue": preload("res://assets/Layer Lab/Sprite/Components/Frame/CardFrame03_Single_Blue.png"),
	"green": preload("res://assets/Layer Lab/Sprite/Components/Frame/CardFrame03_Single_Green.png"),
	"orange": preload("res://assets/Layer Lab/Sprite/Components/Frame/CardFrame03_Single_Orange.png"),
	"purple": preload("res://assets/Layer Lab/Sprite/Components/Frame/CardFrame03_Single_Purple.png")
}

const ICONS: Dictionary = {
	"battle": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Battle.Png"),
	"sword": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Sword.Png"),
	"boom": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Boom.Png"),
	"gear": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Gear.Png"),
	"user": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_User.Png"),
	"wifi": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Wifi_On.Png"),
	"thunder": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Thunder.Png"),
	"timer": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Timer.Png"),
	"target": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Target.Png"),
	"close": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Close.Png"),
	"trophy": preload("res://assets/ui/icons/icon_achievements.png"),
	"leaderboard": preload("res://assets/ui/icons/icon_leaderboards.png"),
	"weapons": preload("res://assets/ui/icons/icon_weapons.png"),
	"star": preload("res://assets/ui/icons/icon_credits.png"),
	"crate": preload("res://assets/ui/icons/icon_crate.png"),
	"map": preload("res://assets/ui/icons/icon_map.png"),
	"back": preload("res://assets/ui/icons/icon_back.png"),
	"play": preload("res://assets/ui/icons/icon_play.png"),
	"check": preload("res://assets/ui/icons/icon_check.png")
}

const CLASSIC_PALETTES: Dictionary = {
	"green": {
		"bg": Color(0.08, 0.22, 0.14, 0.92),
		"border": Color(0.32, 0.90, 0.52, 0.95),
		"bevel": Color(0.04, 0.11, 0.07, 0.98),
		"glow": Color(0.30, 0.95, 0.54, 0.34)
	},
	"blue": {
		"bg": Color(0.07, 0.14, 0.25, 0.92),
		"border": Color(0.34, 0.72, 1.0, 0.95),
		"bevel": Color(0.04, 0.08, 0.14, 0.98),
		"glow": Color(0.34, 0.76, 1.0, 0.34)
	},
	"sky": {
		"bg": Color(0.06, 0.18, 0.26, 0.92),
		"border": Color(0.38, 0.90, 1.0, 0.95),
		"bevel": Color(0.03, 0.10, 0.15, 0.98),
		"glow": Color(0.38, 0.90, 1.0, 0.36)
	},
	"orange": {
		"bg": Color(0.22, 0.14, 0.05, 0.92),
		"border": Color(1.0, 0.72, 0.26, 0.95),
		"bevel": Color(0.11, 0.07, 0.02, 0.98),
		"glow": Color(1.0, 0.74, 0.24, 0.36)
	},
	"yellow": {
		"bg": Color(0.24, 0.18, 0.05, 0.92),
		"border": Color(1.0, 0.84, 0.28, 0.96),
		"bevel": Color(0.12, 0.09, 0.02, 0.98),
		"glow": Color(1.0, 0.86, 0.28, 0.38)
	},
	"purple": {
		"bg": Color(0.15, 0.09, 0.26, 0.92),
		"border": Color(0.74, 0.50, 1.0, 0.95),
		"bevel": Color(0.08, 0.05, 0.14, 0.98),
		"glow": Color(0.76, 0.48, 1.0, 0.36)
	},
	"red": {
		"bg": Color(0.24, 0.08, 0.10, 0.92),
		"border": Color(0.98, 0.36, 0.36, 0.95),
		"bevel": Color(0.12, 0.04, 0.05, 0.98),
		"glow": Color(1.0, 0.34, 0.34, 0.36)
	},
	"gray": {
		"bg": Color(0.08, 0.11, 0.17, 0.90),
		"border": Color(0.42, 0.54, 0.70, 0.90),
		"bevel": Color(0.04, 0.06, 0.10, 0.98),
		"glow": Color(0.48, 0.68, 0.92, 0.26)
	},
	"dark": {
		"bg": Color(0.08, 0.11, 0.17, 0.90),
		"border": Color(0.42, 0.54, 0.70, 0.90),
		"bevel": Color(0.04, 0.06, 0.10, 0.98),
		"glow": Color(0.48, 0.68, 0.92, 0.26)
	}
}


static func get_icon(icon_name: String) -> Texture2D:
	return ICONS.get(icon_name, null) as Texture2D


static func infer_icon_for_text(text_str: String) -> String:
	var upper: String = text_str.strip_edges().to_upper()
	if upper.is_empty():
		return ""
	if upper in ["+", "-", "<", ">", "X", "✕"]:
		return ""
	if upper == "ABILITY" or upper.begins_with("ULT:"):
		return ""
	if upper == "NC SHOP" or upper == "+ NC" or upper.begins_with("BUY ") or upper.begins_with("OPEN 1X") or upper.begins_with("OPEN 10X") or upper.begins_with("COLLECT +"):
		return ""
	if upper.contains("ACHIEVEMENT"):
		return "trophy"
	if upper.contains("LEADERBOARD") or upper.contains("TOP 10"):
		return "leaderboard"
	if upper.contains("WEAPON") or upper.contains("GUNFIGHT") or upper.contains("ARSENAL"):
		return "weapons"
	if upper.contains("CRATE") or upper.contains("OPEN FREE"):
		return "crate"
	if upper.contains("CREDITS") or upper.contains("AWESOME") or upper.contains("MAKE LEADER"):
		return "star"
	if upper.contains("MAP"):
		return "map"
	if upper.contains("BACK") or upper.begins_with("< MENU"):
		return "back"
	if upper.contains("QUIT") or upper.contains("CLOSE") or upper.contains("LEAVE"):
		return "close"
	if upper.contains("SETTINGS") or upper.contains("TOUCH CONTROLS") or upper.contains("RESET"):
		return "gear"
	if upper.contains("CUSTOMIZE") or upper.contains("SOLO CAREER") or upper.contains("HERO"):
		return "user"
	if upper.contains("PRACTICE") or upper.contains("TEST SOUND"):
		return "target"
	if upper.contains("AGENT") or upper.contains("RANDOMIZE"):
		return "thunder"
	if upper.contains("WIFI") or upper.contains("HOST") or upper.contains("LOBBY") or upper.contains("CREATE ROOM") or upper.contains("JOIN") or upper.contains("MULTIPLAYER"):
		return "wifi"
	if upper.contains("SOLO") or upper.contains("BATTLE") or upper.contains("FREE-FOR-ALL") or upper.contains("TEAM"):
		return "battle"
	if upper.contains("EQUIP") or upper.contains("COLLECT") or upper.contains("SAVE") or upper.contains("READY") or upper.contains("LOCK IN"):
		return "check"
	if upper.contains("CONTINUE") or upper.contains("SKIP") or upper.contains("START"):
		return "play"
	return ""


static func _get_classic_palette(variant: String) -> Dictionary:
	var key := variant.to_lower()
	if CLASSIC_PALETTES.has(key):
		return CLASSIC_PALETTES[key]
	return CLASSIC_PALETTES["blue"]


static func make_custom_button_stylebox(
	bg: Color,
	border: Color,
	bevel: Color,
	margin_h: int = 16,
	margin_v: int = 10,
	pressed_state: bool = false,
	hover_glow: Color = Color(0.0, 0.0, 0.0, 0.0)
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = bevel if pressed_state else border.lerp(bevel, 0.16)
	sb.set_corner_radius_all(10)
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = 3 if pressed_state else 2
	sb.border_width_bottom = 2 if pressed_state else 4
	if hover_glow.a > 0.01:
		sb.shadow_color = hover_glow
		sb.shadow_size = 8
		sb.shadow_offset = Vector2.ZERO
	else:
		sb.shadow_color = Color(0.0, 0.0, 0.0, 0.42)
		sb.shadow_size = 1 if pressed_state else 4
		sb.shadow_offset = Vector2(0, 1 if pressed_state else 2)
	sb.content_margin_left = float(margin_h)
	sb.content_margin_right = float(margin_h)
	sb.content_margin_top = float(margin_v)
	sb.content_margin_bottom = float(margin_v)
	return sb


static func make_button_stylebox(_tex: Texture2D, tint: Color = Color.WHITE, margin_h: int = 16, margin_v: int = 10) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = tint
	sb.border_color = tint.lightened(0.24)
	sb.set_corner_radius_all(10)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 3
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.36)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(0, 2)
	sb.content_margin_left = float(margin_h)
	sb.content_margin_right = float(margin_h)
	sb.content_margin_top = float(margin_v)
	sb.content_margin_bottom = float(margin_v)
	return sb


static func make_card_stylebox(variant: String = "blue", tint: Color = Color(1.0, 1.0, 1.0, 0.94), margin_h: int = 16, margin_v: int = 12) -> StyleBoxFlat:
	var pal: Dictionary = _get_classic_palette(variant)
	var border_col: Color = pal["border"] as Color
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.048, 0.074, 0.132, clampf(tint.a, 0.84, 0.94))
	sb.border_color = border_col
	sb.set_corner_radius_all(14)
	sb.border_width_left = 2
	sb.border_width_top = 2
	sb.border_width_right = 2
	sb.border_width_bottom = 3
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.48)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_left = float(margin_h)
	sb.content_margin_right = float(margin_h)
	sb.content_margin_top = float(margin_v)
	sb.content_margin_bottom = float(margin_v)
	return sb


static func style_layer_button(btn: Button, variant: String = "blue", icon_name: String = "", margin_h: int = 16, margin_v: int = 10) -> void:
	if btn == null:
		return
	var pal: Dictionary = _get_classic_palette(variant)
	var bg: Color = pal["bg"] as Color
	var border: Color = pal["border"] as Color
	var bevel: Color = pal["bevel"] as Color
	var glow: Color = pal.get("glow", Color(0.0, 0.0, 0.0, 0.0)) as Color

	btn.add_theme_stylebox_override("normal", make_custom_button_stylebox(bg, border, bevel, margin_h, margin_v, false))
	btn.add_theme_stylebox_override("hover", make_custom_button_stylebox(bg.lightened(0.09), border.lightened(0.12), bevel, margin_h, margin_v, false, glow))
	btn.add_theme_stylebox_override("pressed", make_custom_button_stylebox(bg.darkened(0.12), border.darkened(0.08), bevel, margin_h, margin_v, true))
	btn.add_theme_stylebox_override("disabled", make_custom_button_stylebox(bg.darkened(0.32), border.darkened(0.36), bevel, margin_h, margin_v, false))
	btn.add_theme_stylebox_override("focus", make_custom_button_stylebox(bg, border.lightened(0.14), bevel, margin_h, margin_v, false, glow * 0.65))

	btn.add_theme_font_override("font", FONT_MAIN)
	btn.add_theme_color_override("font_color", Color(0.94, 0.96, 0.98))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.84, 0.88, 0.92))
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.58, 0.62, 0.85))
	btn.add_theme_color_override("font_outline_color", Color(0.03, 0.05, 0.09, 0.94))
	btn.add_theme_constant_override("outline_size", 2)

	if not icon_name.is_empty():
		var ic: Texture2D = get_icon(icon_name)
		if ic != null:
			btn.icon = ic
			btn.expand_icon = true
			var btn_h: float = btn.custom_minimum_size.y
			var ic_w: int = 34 if btn_h >= 48.0 else (28 if btn_h >= 38.0 else 24)
			btn.add_theme_constant_override("icon_max_width", ic_w)
			btn.add_theme_constant_override("h_separation", 8)
			btn.add_theme_color_override("icon_normal_color", Color(0.88, 0.91, 0.95, 0.90))
			btn.add_theme_color_override("icon_hover_color", Color(0.96, 0.98, 1.0, 0.96))
			btn.add_theme_color_override("icon_pressed_color", Color(0.76, 0.80, 0.86, 0.90))

	attach_button_motion(btn, 1.03, 0.96, false)


static func attach_button_motion(btn: Button, hover_scale: float = 1.035, press_scale: float = 0.955, add_sheen: bool = false) -> void:
	if btn == null:
		return
	if not bool(btn.get_meta("_ui_motion_bound", false)):
		btn.set_meta("_ui_motion_bound", true)
		btn.resized.connect(func():
			if is_instance_valid(btn):
				btn.pivot_offset = btn.size * 0.5
		)
		var animate_scale := func(target: Vector2, dur: float, trans: Tween.TransitionType) -> void:
			if not is_instance_valid(btn) or not btn.is_inside_tree():
				return
			btn.pivot_offset = btn.size * 0.5
			var old_tw: Tween = btn.get_meta("_ui_motion_tw", null) as Tween
			if old_tw != null and is_instance_valid(old_tw):
				old_tw.kill()
			var tw := btn.create_tween().set_trans(trans).set_ease(Tween.EASE_OUT)
			tw.tween_property(btn, "scale", target, dur)
			btn.set_meta("_ui_motion_tw", tw)
		btn.mouse_entered.connect(func():
			if not is_instance_valid(btn) or btn.disabled:
				return
			animate_scale.call(Vector2(hover_scale, hover_scale), 0.14, Tween.TRANS_BACK)
			var sh: Control = btn.get_node_or_null("_HoverSheen") as Control
			if sh != null and sh.is_inside_tree():
				var old_sh: Tween = sh.get_meta("_sh_tw", null) as Tween
				if old_sh != null and is_instance_valid(old_sh):
					old_sh.kill()
				sh.set_meta("_t", 0.0)
				sh.queue_redraw()
				var stw := sh.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				stw.tween_method(func(v: float):
					if is_instance_valid(sh):
						sh.set_meta("_t", v)
						sh.queue_redraw()
				, 0.0, 1.0, 0.42)
				sh.set_meta("_sh_tw", stw)
		)
		btn.mouse_exited.connect(func():
			if is_instance_valid(btn):
				animate_scale.call(Vector2.ONE, 0.13, Tween.TRANS_QUAD)
		)
		btn.button_down.connect(func():
			if is_instance_valid(btn) and not btn.disabled:
				animate_scale.call(Vector2(press_scale, press_scale), 0.06, Tween.TRANS_QUAD)
		)
		btn.button_up.connect(func():
			if not is_instance_valid(btn):
				return
			var target: Vector2 = Vector2(hover_scale, hover_scale) if (not btn.disabled and btn.is_hovered()) else Vector2.ONE
			animate_scale.call(target, 0.14, Tween.TRANS_BACK)
		)
	if add_sheen and btn.get_node_or_null("_HoverSheen") == null:
		var sheen := Control.new()
		sheen.name = "_HoverSheen"
		sheen.set_anchors_preset(Control.PRESET_FULL_RECT)
		sheen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sheen.clip_contents = true
		sheen.set_meta("_t", -1.0)
		sheen.draw.connect(func():
			if not is_instance_valid(sheen):
				return
			var t: float = float(sheen.get_meta("_t", -1.0))
			if t < 0.0 or t >= 1.0:
				return
			var sz: Vector2 = sheen.size
			if sz.x <= 2.0 or sz.y <= 2.0:
				return
			var x_pos: float = lerpf(-sz.x * 0.45, sz.x * 1.25, t)
			var w: float = maxf(26.0, sz.x * 0.22)
			var skew: float = sz.y * 0.35
			var a: float = sin(t * PI) * 0.22
			var pts := PackedVector2Array([
				Vector2(x_pos, 0.0),
				Vector2(x_pos + w, 0.0),
				Vector2(x_pos + w - skew, sz.y),
				Vector2(x_pos - skew, sz.y),
			])
			sheen.draw_colored_polygon(pts, Color(1.0, 1.0, 1.0, a))
		)
		btn.add_child(sheen)


static func animate_overlay_pop_in(overlay: Control, card: Control = null) -> void:
	if overlay == null:
		return
	overlay.visible = true
	overlay.modulate.a = 0.0
	if overlay.is_inside_tree():
		var tw := overlay.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(overlay, "modulate:a", 1.0, 0.18)
	else:
		overlay.modulate.a = 1.0
	if card != null and is_instance_valid(card) and card.is_inside_tree():
		var pop_fn := func() -> void:
			if not is_instance_valid(card) or not card.is_inside_tree():
				return
			card.pivot_offset = card.size * 0.5
			card.scale = Vector2(0.93, 0.93)
			var ctw := card.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			ctw.tween_property(card, "scale", Vector2.ONE, 0.22)
		pop_fn.call_deferred()


static func make_inline_new_badge(text: String = "NEW", font_size: int = 10) -> PanelContainer:
	var badge := PanelContainer.new()
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.92, 0.16, 0.22, 0.98)
	sb.border_color = Color(1.0, 0.88, 0.34, 0.98)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.content_margin_left = 7.0
	sb.content_margin_right = 7.0
	sb.content_margin_top = 1.5
	sb.content_margin_bottom = 1.5
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.45)
	sb.shadow_size = 2
	badge.add_theme_stylebox_override("panel", sb)

	var lbl := Label.new()
	lbl.text = text
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", FONT_MAIN)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.98, 0.86))
	lbl.add_theme_color_override("font_outline_color", Color(0.18, 0.02, 0.04, 0.95))
	lbl.add_theme_constant_override("outline_size", 2)
	badge.add_child(lbl)
	return badge


static func attach_new_badge(parent: Control, badge_name: String = "NewBadge", text: String = "NEW", offset_right: float = -6.0, offset_top: float = 6.0, font_size: int = 11) -> PanelContainer:
	var existing: PanelContainer = parent.get_node_or_null(badge_name) as PanelContainer
	if existing != null:
		return existing
	var badge := make_inline_new_badge(text, font_size)
	badge.name = badge_name
	badge.z_index = 4
	badge.anchor_left = 1.0
	badge.anchor_right = 1.0
	badge.anchor_top = 0.0
	badge.anchor_bottom = 0.0
	badge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	badge.grow_vertical = Control.GROW_DIRECTION_END
	badge.offset_left = offset_right
	badge.offset_right = offset_right
	badge.offset_top = offset_top
	badge.offset_bottom = offset_top
	badge.resized.connect(func():
		if is_instance_valid(badge):
			badge.pivot_offset = badge.size * 0.5
	)
	badge.tree_entered.connect(func():
		if is_instance_valid(badge) and not bool(badge.get_meta("_pulse_started", false)):
			badge.set_meta("_pulse_started", true)
			badge.pivot_offset = badge.size * 0.5
			var tw := badge.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			tw.tween_property(badge, "scale", Vector2(1.08, 1.08), 0.65)
			tw.tween_property(badge, "scale", Vector2.ONE, 0.65)
	)
	parent.add_child(badge)
	return badge


static func set_new_badge_visible(parent: Control, is_visible: bool, badge_name: String = "NewBadge", offset_right: float = -6.0, offset_top: float = 6.0, font_size: int = 11) -> void:
	if parent == null:
		return
	var badge: PanelContainer = parent.get_node_or_null(badge_name) as PanelContainer
	if is_visible:
		if badge == null:
			badge = attach_new_badge(parent, badge_name, "NEW", offset_right, offset_top, font_size)
		badge.visible = true
	elif badge != null:
		badge.visible = false
