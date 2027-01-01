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
	"gear": preload("res://assets/ui/icons/icon_settings_hd.png"),
	"user": preload("res://assets/ui/icons/icon_customize_hd.png"),
	"wifi": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Wifi_On.Png"),
	"thunder": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Thunder.Png"),
	"timer": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Timer.Png"),
	"target": preload("res://assets/Layer Lab/Sprite/Components/Icon_PictoIcons/32/Pictoicon_Target.Png"),
	"close": preload("res://assets/ui/icons/icon_quit_hd.png"),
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

const HD_BTN_TEXTURES: Dictionary = {
	"gold": {
		"normal": preload("res://assets/ui/tactical_ui/btn_tac_gold_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/btn_tac_gold_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/btn_tac_gold_pressed.png")
	},
	"green": {
		"normal": preload("res://assets/ui/tactical_ui/btn_tac_green_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/btn_tac_green_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/btn_tac_green_pressed.png")
	},
	"blue": {
		"normal": preload("res://assets/ui/tactical_ui/btn_tac_blue_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/btn_tac_blue_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/btn_tac_blue_pressed.png")
	},
	"sky": {
		"normal": preload("res://assets/ui/tactical_ui/btn_tac_sky_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/btn_tac_sky_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/btn_tac_sky_pressed.png")
	},
	"purple": {
		"normal": preload("res://assets/ui/tactical_ui/btn_tac_purple_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/btn_tac_purple_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/btn_tac_purple_pressed.png")
	},
	"red": {
		"normal": preload("res://assets/ui/tactical_ui/btn_tac_red_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/btn_tac_red_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/btn_tac_red_pressed.png")
	},
	"dark": {
		"normal": preload("res://assets/ui/tactical_ui/btn_tac_dark_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/btn_tac_dark_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/btn_tac_dark_pressed.png")
	}
}

const HD_PANEL_TEXTURES: Dictionary = {
	"gold": preload("res://assets/ui/tactical_ui/panel_tac_gold.png"),
	"cyan": preload("res://assets/ui/tactical_ui/panel_tac_cyan.png"),
	"topbar": preload("res://assets/ui/tactical_ui/panel_tac_topbar.png")
}

const HD_CARD_TEXTURES: Dictionary = {
	"gold": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_gold_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_gold_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_gold_pressed.png")
	},
	"green": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_green_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_green_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_green_pressed.png")
	},
	"blue": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_blue_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_blue_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_blue_pressed.png")
	},
	"sky": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_sky_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_sky_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_sky_pressed.png")
	},
	"purple": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_purple_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_purple_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_purple_pressed.png")
	},
	"red": {
		"normal": preload("res://assets/ui/tactical_ui/card_tac_red_normal.png"),
		"hover": preload("res://assets/ui/tactical_ui/card_tac_red_hover.png"),
		"pressed": preload("res://assets/ui/tactical_ui/card_tac_red_pressed.png")
	}
}

const HD_ROW_TEXTURES: Dictionary = {
	"gold": preload("res://assets/ui/tactical_ui/row_tac_gold.png"),
	"green": preload("res://assets/ui/tactical_ui/row_tac_green.png"),
	"blue": preload("res://assets/ui/tactical_ui/row_tac_blue.png"),
	"sky": preload("res://assets/ui/tactical_ui/row_tac_sky.png"),
	"red": preload("res://assets/ui/tactical_ui/row_tac_red.png"),
	"dark": preload("res://assets/ui/tactical_ui/row_tac_dark.png")
}

const HD_TOUCH_TEXTURES: Dictionary = {
	"steel": {
		"normal": preload("res://assets/ui/tactical_ui/touch_btn_steel_normal.png"),
		"pressed": preload("res://assets/ui/tactical_ui/touch_btn_steel_pressed.png")
	},
	"gold": {
		"normal": preload("res://assets/ui/tactical_ui/touch_btn_gold_normal.png"),
		"pressed": preload("res://assets/ui/tactical_ui/touch_btn_gold_pressed.png")
	},
	"green": {
		"normal": preload("res://assets/ui/tactical_ui/touch_btn_green_normal.png"),
		"pressed": preload("res://assets/ui/tactical_ui/touch_btn_green_pressed.png")
	},
	"sky": {
		"normal": preload("res://assets/ui/tactical_ui/touch_btn_sky_normal.png"),
		"pressed": preload("res://assets/ui/tactical_ui/touch_btn_sky_pressed.png")
	},
	"purple": {
		"normal": preload("res://assets/ui/tactical_ui/touch_btn_purple_normal.png"),
		"pressed": preload("res://assets/ui/tactical_ui/touch_btn_purple_pressed.png")
	},
	"red": {
		"normal": preload("res://assets/ui/tactical_ui/touch_btn_red_normal.png"),
		"pressed": preload("res://assets/ui/tactical_ui/touch_btn_red_pressed.png")
	}
}

const TEX_HUD_BAR_FRAME: Texture2D = preload("res://assets/ui/tactical_ui/hud_bar_frame.png")
const TEX_SLIDER_TRACK: Texture2D = preload("res://assets/ui/tactical_ui/slider_tac_track.png")
const TEX_SLIDER_SEG_EMPTY: Texture2D = preload("res://assets/ui/tactical_ui/slider_tac_seg_empty.png")
const TEX_SLIDER_SEG_FILL: Texture2D = preload("res://assets/ui/tactical_ui/slider_tac_seg_fill.png")
const TEX_SLIDER_SEG_FILL_HL: Texture2D = preload("res://assets/ui/tactical_ui/slider_tac_seg_fill_hl.png")
const TEX_SLIDER_GRABBER: Texture2D = preload("res://assets/ui/tactical_ui/slider_tac_grabber.png")
const TEX_SLIDER_GRABBER_HL: Texture2D = preload("res://assets/ui/tactical_ui/slider_tac_grabber_hl.png")
static var _slider_hit_knob_tex_cache: ImageTexture = null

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


static func _hd_card_key(variant: String) -> String:
	var k: String = variant.to_lower()
	if k == "yellow" or k == "orange":
		return "gold"
	if k == "gray" or k == "dark":
		return "blue"
	if k == "cyan":
		return "sky"
	if HD_CARD_TEXTURES.has(k):
		return k
	return "blue"


static func make_panel_stylebox(variant: String = "cyan", margin_h: int = 36, margin_v: int = 30) -> StyleBoxTexture:
	var k: String = variant.to_lower()
	if k == "topbar":
		var mh: int = maxi(margin_h, 34)
		var mv: int = maxi(margin_v, 14)
		return make_hd_texture_stylebox(HD_PANEL_TEXTURES["topbar"] as Texture2D, mh, mv, 68.0, 68.0, 14.0, 14.0, Color.WHITE)
	var pk: String = "gold" if (k == "gold" or k == "orange" or k == "yellow") else "cyan"
	var sb := make_hd_texture_stylebox(HD_PANEL_TEXTURES[pk] as Texture2D, maxi(margin_h, 36), maxi(margin_v, 30), 48.0, 48.0, 48.0, 48.0, Color.WHITE)
	sb.content_margin_top = float(maxi(margin_v, 30))
	return sb


static func make_card_stylebox(variant: String = "blue", tint: Color = Color(1.0, 1.0, 1.0, 0.94), margin_h: int = 20, margin_v: int = 15) -> StyleBox:
	var card_set: Dictionary = HD_CARD_TEXTURES[_hd_card_key(variant)] as Dictionary
	var tex: Texture2D = card_set["normal"] as Texture2D
	return make_hd_texture_stylebox(tex, maxi(margin_h, 20), maxi(margin_v, 15), 15.0, 15.0, 15.0, 15.0, Color(1.0, 1.0, 1.0, clampf(tint.a, 0.88, 1.0)))


static func make_row_stylebox(variant: String = "blue", margin_h: int = 22, margin_v: int = 12, alpha: float = 0.96) -> StyleBoxTexture:
	var k: String = variant.to_lower()
	if k == "yellow" or k == "orange":
		k = "gold"
	elif k == "cyan":
		k = "sky"
	elif k == "gray":
		k = "dark"
	elif k == "purple":
		k = "blue"
	elif not HD_ROW_TEXTURES.has(k):
		k = "blue"
	var tex: Texture2D = HD_ROW_TEXTURES[k] as Texture2D
	var is_compact: bool = margin_h < 16
	var sl: float = 18.0 if is_compact else (46.0 if k == "gold" else 40.0)
	var st: float = 10.0 if is_compact else 12.0
	return make_hd_texture_stylebox(tex, maxi(margin_h, 22) if not is_compact else margin_h, maxi(margin_v, 12) if not is_compact else margin_v, sl, sl, st, st, Color(1.0, 1.0, 1.0, clampf(alpha, 0.85, 1.0)))


static func style_card_button(btn: Button, variant: String = "blue", margin_h: int = 20, margin_v: int = 14, add_sheen: bool = true) -> void:
	if btn == null:
		return
	var mh: int = maxi(margin_h, 20)
	var mv: int = maxi(margin_v, 14)
	var card_set: Dictionary = HD_CARD_TEXTURES[_hd_card_key(variant)] as Dictionary
	var t_norm: Texture2D = card_set["normal"] as Texture2D
	var t_hov: Texture2D = card_set["hover"] as Texture2D
	var t_prs: Texture2D = card_set["pressed"] as Texture2D
	btn.add_theme_stylebox_override("normal", make_hd_texture_stylebox(t_norm, mh, mv, 15.0, 15.0, 15.0, 15.0, Color.WHITE))
	btn.add_theme_stylebox_override("hover", make_hd_texture_stylebox(t_hov, mh, mv, 15.0, 15.0, 15.0, 15.0, Color.WHITE))
	btn.add_theme_stylebox_override("pressed", make_hd_texture_stylebox(t_prs, mh, mv, 15.0, 15.0, 15.0, 15.0, Color.WHITE))
	btn.add_theme_stylebox_override("focus", make_hd_texture_stylebox(t_hov, mh, mv, 15.0, 15.0, 15.0, 15.0, Color.WHITE))
	btn.add_theme_stylebox_override("disabled", make_hd_texture_stylebox(t_norm, mh, mv, 15.0, 15.0, 15.0, 15.0, Color(0.55, 0.58, 0.65, 0.78)))
	btn.add_theme_font_override("font", FONT_MAIN)
	btn.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.86, 0.90, 0.94))
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.58, 0.62, 0.85))
	btn.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.08, 0.96))
	btn.add_theme_constant_override("outline_size", 3)
	btn.add_theme_constant_override("h_separation", 8)
	attach_button_motion(btn, 1.015, 0.96, add_sheen)


static func _hd_btn_key(variant: String) -> String:
	var k: String = variant.to_lower()
	if k == "yellow" or k == "orange":
		return "gold"
	if k == "gray":
		return "dark"
	if HD_BTN_TEXTURES.has(k):
		return k
	return "blue"


static func make_hd_texture_stylebox(
	tex: Texture2D,
	margin_h: int = 16,
	margin_v: int = 10,
	slice_l: float = 34.0,
	slice_r: float = 34.0,
	slice_t: float = 24.0,
	slice_b: float = 28.0,
	mod_col: Color = Color.WHITE
) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex
	sb.texture_margin_left = slice_l
	sb.texture_margin_right = slice_r
	sb.texture_margin_top = slice_t
	sb.texture_margin_bottom = slice_b
	sb.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_STRETCH
	sb.modulate_color = mod_col
	sb.content_margin_left = float(margin_h)
	sb.content_margin_right = float(margin_h)
	sb.content_margin_top = float(margin_v)
	sb.content_margin_bottom = float(margin_v)
	return sb


static func style_layer_button(btn: Button, variant: String = "blue", icon_name: String = "", margin_h: int = 16, margin_v: int = 10) -> void:
	if btn == null:
		return
	var btn_key: String = _hd_btn_key(variant)
	var tex_set: Dictionary = HD_BTN_TEXTURES.get(btn_key, HD_BTN_TEXTURES["blue"]) as Dictionary
	var t_norm: Texture2D = tex_set.get("normal", null) as Texture2D
	var t_hov: Texture2D = tex_set.get("hover", t_norm) as Texture2D
	var t_prs: Texture2D = tex_set.get("pressed", t_norm) as Texture2D
	var is_small: bool = (btn.custom_minimum_size.x > 0.0 and btn.custom_minimum_size.x < 68.0) or (btn.custom_minimum_size.y > 0.0 and btn.custom_minimum_size.y < 32.0)
	var is_micro: bool = (btn.custom_minimum_size.x > 0.0 and btn.custom_minimum_size.x <= 32.0) or (btn.custom_minimum_size.y > 0.0 and btn.custom_minimum_size.y <= 26.0)
	var is_short_txt: bool = btn.text.strip_edges().length() <= 4
	var eff_mh: int = (maxi(margin_h, 6) if is_micro else maxi(margin_h, 10)) if is_small else maxi(margin_h, 20)
	var eff_mv: int = (maxi(margin_v, 4) if is_micro else maxi(margin_v, 6)) if is_small else maxi(margin_v, 12)
	var sl: float = 14.0 if is_small else (22.0 if is_short_txt else (38.0 if btn_key == "gold" else 34.0))
	var st: float = 12.0 if is_small else (16.0 if is_short_txt else 18.0)
	var sb_slice: float = st

	if t_norm != null:
		btn.add_theme_stylebox_override("normal", make_hd_texture_stylebox(t_norm, eff_mh, eff_mv, sl, sl, st, sb_slice, Color.WHITE))
		btn.add_theme_stylebox_override("hover", make_hd_texture_stylebox(t_hov, eff_mh, eff_mv, sl, sl, st, sb_slice, Color.WHITE))
		btn.add_theme_stylebox_override("pressed", make_hd_texture_stylebox(t_prs, eff_mh, eff_mv, sl, sl, st, sb_slice, Color.WHITE))
		btn.add_theme_stylebox_override("disabled", make_hd_texture_stylebox(t_norm, eff_mh, eff_mv, sl, sl, st, sb_slice, Color(0.55, 0.58, 0.65, 0.78)))
		btn.add_theme_stylebox_override("focus", make_hd_texture_stylebox(t_hov, eff_mh, eff_mv, sl, sl, st, sb_slice, Color.WHITE))
	else:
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
	btn.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
	btn.add_theme_color_override("font_pressed_color", Color(0.86, 0.90, 0.94))
	btn.add_theme_color_override("font_disabled_color", Color(0.55, 0.58, 0.62, 0.85))
	btn.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.08, 0.96))
	btn.add_theme_constant_override("outline_size", 3)

	if not icon_name.is_empty():
		var ic: Texture2D = get_icon(icon_name)
		if ic != null:
			btn.icon = ic
			btn.expand_icon = true
			var btn_h: float = btn.custom_minimum_size.y
			var ic_w: int = 26 if btn_h >= 52.0 else (22 if btn_h >= 42.0 else 18)
			btn.add_theme_constant_override("icon_max_width", ic_w)
			btn.add_theme_constant_override("h_separation", 8)
			btn.add_theme_color_override("icon_normal_color", Color.WHITE)
			btn.add_theme_color_override("icon_hover_color", Color(1.08, 1.08, 1.08))
			btn.add_theme_color_override("icon_pressed_color", Color(0.86, 0.86, 0.90))

	attach_button_motion(btn, 1.015, 0.96, false)


static func _get_slider_hit_knob_texture() -> ImageTexture:
	if _slider_hit_knob_tex_cache != null:
		return _slider_hit_knob_tex_cache
	var img := Image.create(22, 34, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	_slider_hit_knob_tex_cache = ImageTexture.create_from_image(img)
	return _slider_hit_knob_tex_cache


static func style_tactical_slider(slider: HSlider) -> void:
	if slider == null:
		return
	var empty_track := StyleBoxEmpty.new()
	empty_track.content_margin_top = 11.0
	empty_track.content_margin_bottom = 11.0
	var empty_fill := StyleBoxEmpty.new()
	var hit_knob := _get_slider_hit_knob_texture()
	slider.add_theme_stylebox_override("slider", empty_track)
	slider.add_theme_stylebox_override("grabber_area", empty_fill)
	slider.add_theme_stylebox_override("grabber_area_highlight", empty_fill)
	slider.add_theme_icon_override("grabber", hit_knob)
	slider.add_theme_icon_override("grabber_highlight", hit_knob)
	if slider.custom_minimum_size.y < 34.0:
		slider.custom_minimum_size.y = 34.0
	if slider.has_meta("_hd_slider_styled"):
		slider.queue_redraw()
		return
	slider.set_meta("_hd_slider_styled", true)
	slider.set_meta("_hd_hover", false)
	slider.set_meta("_hd_drag", false)

	slider.mouse_entered.connect(func():
		if is_instance_valid(slider):
			slider.set_meta("_hd_hover", true)
			slider.queue_redraw()
	)
	slider.mouse_exited.connect(func():
		if is_instance_valid(slider):
			slider.set_meta("_hd_hover", false)
			slider.queue_redraw()
	)
	slider.drag_started.connect(func():
		if is_instance_valid(slider):
			slider.set_meta("_hd_drag", true)
			slider.queue_redraw()
	)
	slider.drag_ended.connect(func(_value_changed: bool):
		if is_instance_valid(slider):
			slider.set_meta("_hd_drag", false)
			slider.queue_redraw()
	)
	slider.draw.connect(func():
		if not is_instance_valid(slider):
			return
		var sz := slider.size
		if sz.x <= 24.0 or sz.y <= 10.0:
			return
		var cy: float = sz.y * 0.5
		var track_h: float = 22.0
		var track_y: float = cy - track_h * 0.5
		var cap_w: float = 8.0
		var tint: Color = Color.WHITE if slider.editable else Color(0.65, 0.70, 0.78, 0.72)

		# 3-piece crisp metallic track housing (256x88 -> 22px high at native crisp DPI)
		slider.draw_texture_rect_region(TEX_SLIDER_TRACK, Rect2(0.0, track_y, cap_w, track_h), Rect2(0.0, 0.0, 32.0, 88.0), tint)
		var mid_w: float = maxf(0.0, sz.x - cap_w * 2.0)
		if mid_w > 0.0:
			slider.draw_texture_rect_region(TEX_SLIDER_TRACK, Rect2(cap_w, track_y, mid_w, track_h), Rect2(32.0, 0.0, 192.0, 88.0), tint)
		slider.draw_texture_rect_region(TEX_SLIDER_TRACK, Rect2(sz.x - cap_w, track_y, cap_w, track_h), Rect2(224.0, 0.0, 32.0, 88.0), tint)

		var grab_w: float = 22.0
		var grab_h: float = 34.0
		var ratio: float = clampf(slider.get_as_ratio(), 0.0, 1.0)
		var grab_x: float = grab_w * 0.5 + maxf(0.0, sz.x - grab_w) * ratio
		var is_hl: bool = bool(slider.get_meta("_hd_hover", false)) or bool(slider.get_meta("_hd_drag", false))

		# Segmented recessed interior blocks
		var inner_x: float = 6.0
		var inner_w: float = maxf(0.0, sz.x - 12.0)
		var inner_y: float = track_y + 5.0
		var inner_h: float = 12.0
		var target_pitch: float = 14.0
		var seg_gap: float = 2.0
		var seg_count: int = maxi(5, int(round((inner_w + seg_gap) / target_pitch)))
		var seg_w: float = maxf(3.0, (inner_w - seg_gap * float(seg_count - 1)) / float(seg_count))
		var fill_tex: Texture2D = TEX_SLIDER_SEG_FILL_HL if is_hl else TEX_SLIDER_SEG_FILL
		for si in range(seg_count):
			var sx: float = inner_x + float(si) * (seg_w + seg_gap)
			var seg_center: float = sx + seg_w * 0.5
			var is_filled: bool = (ratio > 0.001) and (seg_center <= grab_x)
			slider.draw_texture_rect(fill_tex if is_filled else TEX_SLIDER_SEG_EMPTY, Rect2(sx, inner_y, seg_w, inner_h), false, tint)

		# 4x HD metallic beveled grabber thumb
		var g_tex: Texture2D = TEX_SLIDER_GRABBER_HL if is_hl else TEX_SLIDER_GRABBER
		slider.draw_texture_rect(g_tex, Rect2(grab_x - grab_w * 0.5, cy - grab_h * 0.5, grab_w, grab_h), false, tint)
	)


static func style_touch_circle_button(btn: Button, variant: String = "steel", diameter: int = 72, font_sz: int = 13) -> void:
	if btn == null:
		return
	var k: String = variant.to_lower()
	if not HD_TOUCH_TEXTURES.has(k):
		k = "steel"
	var t_set: Dictionary = HD_TOUCH_TEXTURES[k] as Dictionary
	var t_norm: Texture2D = t_set["normal"] as Texture2D
	var t_prs: Texture2D = t_set["pressed"] as Texture2D
	var pad: int = clampi(int(round(float(diameter) * 0.08)), 4, 10)
	btn.custom_minimum_size = Vector2(diameter, diameter)
	btn.add_theme_stylebox_override("normal", make_hd_texture_stylebox(t_norm, pad, pad, 0.0, 0.0, 0.0, 0.0, Color.WHITE))
	btn.add_theme_stylebox_override("hover", make_hd_texture_stylebox(t_norm, pad, pad, 0.0, 0.0, 0.0, 0.0, Color(1.08, 1.08, 1.08, 1.0)))
	btn.add_theme_stylebox_override("pressed", make_hd_texture_stylebox(t_prs, pad, pad, 0.0, 0.0, 0.0, 0.0, Color.WHITE))
	btn.add_theme_stylebox_override("focus", make_hd_texture_stylebox(t_norm, pad, pad, 0.0, 0.0, 0.0, 0.0, Color.WHITE))
	btn.add_theme_stylebox_override("disabled", make_hd_texture_stylebox(t_prs, pad, pad, 0.0, 0.0, 0.0, 0.0, Color(0.55, 0.58, 0.65, 0.72)))
	btn.add_theme_font_override("font", FONT_MAIN)
	btn.add_theme_font_size_override("font_size", font_sz)
	btn.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	btn.add_theme_color_override("font_hover_color", Color.WHITE)
	btn.add_theme_color_override("font_pressed_color", Color(0.86, 0.90, 0.95))
	btn.add_theme_color_override("font_disabled_color", Color(0.56, 0.60, 0.68, 0.82))
	btn.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.08, 0.96))
	btn.add_theme_constant_override("outline_size", 3)
	attach_button_motion(btn, 1.02, 0.92, false)


static func style_hud_progress_bar(pb: ProgressBar, fill_col: Color) -> void:
	if pb == null:
		return
	pb.modulate = Color.WHITE
	pb.set_meta("_hud_bar_col", fill_col)
	var empty_sb := StyleBoxEmpty.new()
	pb.add_theme_stylebox_override("background", empty_sb)
	pb.add_theme_stylebox_override("fill", empty_sb)
	if bool(pb.get_meta("_hud_bar_styled", false)):
		pb.queue_redraw()
		return
	pb.set_meta("_hud_bar_styled", true)
	pb.value_changed.connect(func(_v: float):
		if is_instance_valid(pb):
			pb.queue_redraw()
	)
	pb.draw.connect(func():
		if not is_instance_valid(pb):
			return
		var sz := pb.size
		if sz.x <= 12.0 or sz.y <= 6.0:
			return
		var col: Color = pb.get_meta("_hud_bar_col", Color(0.95, 0.28, 0.44)) as Color
		var tex_sz := TEX_HUD_BAR_FRAME.get_size()
		var cap_src_w: float = minf(44.0, tex_sz.x * 0.22)
		var cap_dst_w: float = minf(sz.x * 0.28, sz.y * (cap_src_w / maxf(1.0, tex_sz.y)))

		# 3-piece crisp gold-and-steel tactical housing
		pb.draw_texture_rect_region(TEX_HUD_BAR_FRAME, Rect2(0.0, 0.0, cap_dst_w, sz.y), Rect2(0.0, 0.0, cap_src_w, tex_sz.y), Color.WHITE)
		var mid_w: float = maxf(0.0, sz.x - cap_dst_w * 2.0)
		if mid_w > 0.0:
			pb.draw_texture_rect_region(TEX_HUD_BAR_FRAME, Rect2(cap_dst_w, 0.0, mid_w, sz.y), Rect2(cap_src_w, 0.0, tex_sz.x - cap_src_w * 2.0, tex_sz.y), Color.WHITE)
		pb.draw_texture_rect_region(TEX_HUD_BAR_FRAME, Rect2(sz.x - cap_dst_w, 0.0, cap_dst_w, sz.y), Rect2(tex_sz.x - cap_src_w, 0.0, cap_src_w, tex_sz.y), Color.WHITE)

		# Recessed inner fill area (keeps gold brackets and steel bevel fully visible)
		var pad_x: float = maxf(5.0, sz.y * 0.34)
		var pad_y: float = maxf(2.5, sz.y * 0.22)
		var inner_x: float = pad_x
		var inner_y: float = pad_y
		var inner_w: float = maxf(0.0, sz.x - pad_x * 2.0)
		var inner_h: float = maxf(2.0, sz.y - pad_y * 2.0)

		# Dark recessed track interior
		pb.draw_rect(Rect2(inner_x, inner_y, inner_w, inner_h), Color(0.05, 0.08, 0.13, 0.85), true)

		var ratio: float = clampf(pb.ratio, 0.0, 1.0)
		var fill_w: float = inner_w * ratio
		if fill_w > 0.5:
			# Main fill body
			pb.draw_rect(Rect2(inner_x, inner_y, fill_w, inner_h), col, true)
			# Top glossy highlight bevel
			var hl_h: float = maxf(1.5, inner_h * 0.38)
			pb.draw_rect(Rect2(inner_x, inner_y, fill_w, hl_h), Color(col.lightened(0.42).r, col.lightened(0.42).g, col.lightened(0.42).b, 0.65), true)
			# Bottom shadow bevel
			var sh_h: float = maxf(1.0, inner_h * 0.24)
			pb.draw_rect(Rect2(inner_x, inner_y + inner_h - sh_h, fill_w, sh_h), Color(col.darkened(0.38).r, col.darkened(0.38).g, col.darkened(0.38).b, 0.72), true)
			# Bright leading-edge energy glint
			if ratio > 0.03 and ratio < 0.99:
				pb.draw_rect(Rect2(inner_x + fill_w - 2.0, inner_y, 2.0, inner_h), Color(1.0, 1.0, 1.0, 0.75), true)

		# Subtle tactical segment ticks across the bar
		var seg_step: float = 14.0
		var sx: float = inner_x + seg_step
		while sx < inner_x + inner_w - 4.0:
			pb.draw_line(Vector2(sx, inner_y), Vector2(sx, inner_y + inner_h), Color(0.04, 0.07, 0.12, 0.42), 1.5)
			sx += seg_step
	)


static func attach_button_motion(btn: Button, hover_scale: float = 1.018, press_scale: float = 0.955, add_sheen: bool = false) -> void:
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
			if btn.has_meta("_ui_motion_tw"):
				var old_tw: Tween = btn.get_meta("_ui_motion_tw") as Tween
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
				if sh.has_meta("_sh_tw"):
					var old_sh: Tween = sh.get_meta("_sh_tw") as Tween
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


## Attaches Unity-style horizontal drag-to-scrub behavior to a parameter label + SpinBox pair.
static func attach_unity_drag_scrub(lbl: Control, sp: SpinBox) -> void:
	if lbl == null or sp == null:
		return
	lbl.mouse_filter = Control.MOUSE_FILTER_STOP
	lbl.mouse_default_cursor_shape = Control.CURSOR_HSIZE
	if lbl.tooltip_text.is_empty():
		lbl.tooltip_text = "Drag left/right to adjust (Shift: fast, Ctrl: fine)"
	var state := {"dragging": false, "start_x": 0.0, "start_val": sp.value}
	lbl.mouse_entered.connect(func():
		if not state["dragging"]:
			lbl.self_modulate = Color(0.55, 0.90, 1.0, 1.0)
	)
	lbl.mouse_exited.connect(func():
		if not state["dragging"]:
			lbl.self_modulate = Color.WHITE
	)
	lbl.gui_input.connect(func(ev: InputEvent):
		if not sp.editable:
			return
		if ev is InputEventMouseButton:
			var mb := ev as InputEventMouseButton
			if mb.button_index == MOUSE_BUTTON_LEFT:
				if mb.pressed:
					state["dragging"] = true
					state["start_x"] = mb.global_position.x
					state["start_val"] = sp.value
					lbl.self_modulate = Color(1.0, 0.85, 0.35, 1.0)
					lbl.accept_event()
				else:
					state["dragging"] = false
					lbl.self_modulate = Color.WHITE
					lbl.accept_event()
		elif ev is InputEventMouseMotion and state["dragging"]:
			var mm := ev as InputEventMouseMotion
			var dx: float = mm.global_position.x - float(state["start_x"])
			var step_v: float = sp.step if sp.step > 0.0 else 0.01
			var span: float = sp.max_value - sp.min_value
			var px_per_step: float = 2.0 if (span > 0.0 and (span / maxf(step_v, 0.0001)) > 200.0) else 4.0
			var mult: float = 4.0 if Input.is_key_pressed(KEY_SHIFT) else (0.25 if Input.is_key_pressed(KEY_CTRL) else 1.0)
			var raw_val: float = float(state["start_val"]) + (dx / px_per_step) * step_v * mult
			var snapped: float = snappedf(raw_val, step_v)
			sp.value = clampf(snapped, sp.min_value, sp.max_value)
			lbl.accept_event()
	)


static func get_safe_area_margins(vp: Viewport) -> Dictionary:
	var out: Dictionary = {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
	if vp == null:
		return out
	if not (OS.has_feature("mobile") or OS.get_name() in ["Android", "iOS"]):
		return out
	var win_sz: Vector2i = DisplayServer.window_get_size()
	if win_sz.x <= 0 or win_sz.y <= 0:
		return out
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	if safe.size.x <= 0 or safe.size.y <= 0:
		return out
	var vp_sz: Vector2 = vp.get_visible_rect().size
	if vp_sz.x <= 0.0 or vp_sz.y <= 0.0:
		return out
	var win_pos: Vector2i = DisplayServer.window_get_position()
	var sx: float = vp_sz.x / float(win_sz.x)
	var sy: float = vp_sz.y / float(win_sz.y)
	var l_px: float = maxf(0.0, float(safe.position.x - win_pos.x))
	var t_px: float = maxf(0.0, float(safe.position.y - win_pos.y))
	var r_px: float = maxf(0.0, float((win_pos.x + win_sz.x) - (safe.position.x + safe.size.x)))
	var b_px: float = maxf(0.0, float((win_pos.y + win_sz.y) - (safe.position.y + safe.size.y)))
	out["left"] = clampf(l_px * sx, 0.0, vp_sz.x * 0.14)
	out["top"] = clampf(t_px * sy, 0.0, vp_sz.y * 0.12)
	out["right"] = clampf(r_px * sx, 0.0, vp_sz.x * 0.14)
	out["bottom"] = clampf(b_px * sy, 0.0, vp_sz.y * 0.12)
	return out


static func apply_safe_area_to_control(ctrl: Control, base_l: float = 0.0, base_t: float = 0.0, base_r: float = 0.0, base_b: float = 0.0) -> void:
	if not is_instance_valid(ctrl):
		return
	var update_fn := func() -> void:
		if not is_instance_valid(ctrl) or not ctrl.is_inside_tree():
			return
		var m: Dictionary = get_safe_area_margins(ctrl.get_viewport())
		ctrl.offset_left = base_l + float(m["left"])
		ctrl.offset_top = base_t + float(m["top"])
		ctrl.offset_right = -(base_r + float(m["right"]))
		ctrl.offset_bottom = -(base_b + float(m["bottom"]))
	ctrl.call_deferred("set_meta", "_safe_area_bound", true)
	update_fn.call()
	var vp: Viewport = ctrl.get_viewport()
	if vp != null and not vp.size_changed.is_connected(update_fn):
		vp.size_changed.connect(update_fn)


static func apply_safe_area_to_margin(mc: MarginContainer, base_l: int = 18, base_t: int = 10, base_r: int = 18, base_b: int = 10) -> void:
	if not is_instance_valid(mc):
		return
	var update_fn := func() -> void:
		if not is_instance_valid(mc) or not mc.is_inside_tree():
			return
		var m: Dictionary = get_safe_area_margins(mc.get_viewport())
		mc.add_theme_constant_override("margin_left", base_l + int(round(float(m["left"]))))
		mc.add_theme_constant_override("margin_top", base_t + int(round(float(m["top"]))))
		mc.add_theme_constant_override("margin_right", base_r + int(round(float(m["right"]))))
		mc.add_theme_constant_override("margin_bottom", base_b + int(round(float(m["bottom"]))))
	update_fn.call()
	var vp: Viewport = mc.get_viewport()
	if vp != null and not vp.size_changed.is_connected(update_fn):
		vp.size_changed.connect(update_fn)
