extends Control
class_name ModeIntroBanner

## Animated "Diagonal Comic Slash & Shatter" match-start announcement screen.
## Responsive to any viewport resolution and respects the SFX audio bus.

signal finished

const SFX_KICK_1_PATH := "res://assets/audio/KickBase.ogg"
const SFX_KICK_2_PATH := "res://assets/audio/kick base 2.ogg"
const FONT_PATH := "res://assets/Layer Lab/Fonts/LilitaOne-Regular.ttf"

var _active: bool = false
var _elapsed: float = 0.0
var _enter_dur: float = 0.36
var _hold_dur: float = 1.15
var _exit_dur: float = 0.30

var _shake_amp: float = 0.0
var _flash_a: float = 0.0
var _bg_a: float = 0.0
var _slash_progress: float = 0.0
var _title_text: String = ""
var _sub_text: String = ""
var _title_scale: float = 1.0
var _title_a: float = 0.0
var _accent_col: Color = Color(0.82, 0.09, 0.11, 1.0)
var _accent_hot: Color = Color(1.0, 0.24, 0.14, 1.0)

var _shards: Array = []
var _sparks: Array = []
var _speed_lines: Array = []
var _font_bold: Font = null
var _sfx1: AudioStreamPlayer = null
var _sfx2: AudioStreamPlayer = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	if ResourceLoader.exists(FONT_PATH):
		_font_bold = load(FONT_PATH)
	_sfx1 = AudioStreamPlayer.new()
	_sfx1.bus = "SFX"
	_sfx1.volume_db = -1.0
	add_child(_sfx1)
	_sfx2 = AudioStreamPlayer.new()
	_sfx2.bus = "SFX"
	_sfx2.volume_db = -3.0
	add_child(_sfx2)


func is_playing() -> bool:
	return _active


func play_intro(title: String, subtitle: String, accent_primary: Color = Color(0.80, 0.08, 0.10), accent_hot: Color = Color(1.0, 0.24, 0.14)) -> void:
	_title_text = title.to_upper()
	_sub_text = subtitle.to_upper()
	_accent_col = accent_primary
	_accent_hot = accent_hot
	_elapsed = 0.0
	_active = true
	visible = true
	_seed_fx()
	_play_slam_sfx()
	queue_redraw()


func _play_slam_sfx() -> void:
	if is_instance_valid(_sfx1) and ResourceLoader.exists(SFX_KICK_1_PATH):
		_sfx1.stream = load(SFX_KICK_1_PATH)
		_sfx1.play()
	if is_instance_valid(_sfx2) and ResourceLoader.exists(SFX_KICK_2_PATH):
		_sfx2.stream = load(SFX_KICK_2_PATH)
		_sfx2.play()


func _seed_fx() -> void:
	_shards.clear()
	_sparks.clear()
	_speed_lines.clear()
	var sz: Vector2 = get_viewport_rect().size
	if sz.x < 10.0 or sz.y < 10.0:
		sz = Vector2(1280.0, 720.0)
	var center: Vector2 = sz * 0.5
	var sc: float = sz.y / 720.0

	for i in range(18):
		var ang: float = randf() * TAU
		var spd: float = randf_range(240.0, 760.0) * sc
		var sh_sz: float = randf_range(16.0, 44.0) * sc
		_shards.append({
			"pos": center + Vector2(randf_range(-240.0, 240.0), randf_range(-80.0, 80.0)) * sc,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"rot": randf() * TAU,
			"rspd": randf_range(-6.0, 6.0),
			"sz": sh_sz,
			"tint": Color(0.84, 0.88, 0.94) if (i % 3 != 0) else _accent_hot.lerp(Color.WHITE, 0.25)
		})
	for i in range(52):
		var ang: float = deg_to_rad(-14.0 + randf_range(-22.0, 22.0)) + (PI if (i % 2 == 0) else 0.0)
		var spd: float = randf_range(220.0, 920.0) * sc
		_sparks.append({
			"pos": center + Vector2(randf_range(-340.0, 340.0), randf_range(-90.0, 90.0)) * sc,
			"vel": Vector2(cos(ang), sin(ang)) * spd,
			"len": randf_range(10.0, 34.0) * sc,
			"col": Color(1.0, randf_range(0.62, 0.92), 0.18, 1.0)
		})
	for i in range(34):
		_speed_lines.append({
			"ang": (float(i) / 34.0) * TAU + randf_range(-0.04, 0.04),
			"inner": randf_range(230.0, 400.0) * sc,
			"thick": randf_range(2.0, 5.5) * sc,
			"alpha": randf_range(0.28, 0.72)
		})


func _process(delta: float) -> void:
	if not _active:
		return
	var dt: float = minf(delta, 0.05)
	_elapsed += dt
	var total_dur: float = _enter_dur + _hold_dur + _exit_dur

	for s in _shards:
		s["pos"] = (s["pos"] as Vector2) + (s["vel"] as Vector2) * dt
		s["vel"] = (s["vel"] as Vector2) * pow(0.93, dt * 30.0)
		s["rot"] = float(s["rot"]) + float(s["rspd"]) * dt
	for sp in _sparks:
		sp["pos"] = (sp["pos"] as Vector2) + (sp["vel"] as Vector2) * dt
		sp["vel"] = (sp["vel"] as Vector2) * pow(0.94, dt * 30.0)

	if _elapsed < _enter_dur:
		var t: float = clampf(_elapsed / _enter_dur, 0.0, 1.0)
		var ease_out: float = 1.0 - pow(1.0 - t, 3.0)
		_bg_a = clampf(t * 2.5, 0.0, 1.0)
		_slash_progress = clampf(t * 2.2, 0.0, 1.0)
		_title_a = ease_out
		_title_scale = lerpf(1.62, 0.94, t / 0.65) if t < 0.65 else lerpf(0.94, 1.0, (t - 0.65) / 0.35)
		_shake_amp = lerpf(28.0, 4.0, ease_out)
		_flash_a = maxf(0.0, (1.0 - t * 2.4) * 0.70)
	elif _elapsed < _enter_dur + _hold_dur:
		var ht: float = _elapsed - _enter_dur
		_bg_a = 1.0
		_slash_progress = 1.0
		_title_a = 1.0
		_flash_a = 0.0
		_shake_amp = 1.8 if ht < 0.35 else 0.4
		_title_scale = 1.0 + sin(ht * 4.5) * 0.012
	elif _elapsed < total_dur:
		var et: float = clampf((_elapsed - _enter_dur - _hold_dur) / _exit_dur, 0.0, 1.0)
		_bg_a = 1.0 - et
		_title_a = maxf(0.0, 1.0 - et * 1.45)
		_title_scale = lerpf(1.0, 1.28, et)
		_slash_progress = 1.0 + et * 0.4
		_shake_amp = 10.0 * (1.0 - et)
		_flash_a = maxf(0.0, (0.45 - et) * 0.60)
	else:
		_active = false
		visible = false
		_bg_a = 0.0
		_flash_a = 0.0
		_title_a = 0.0
		_shake_amp = 0.0
		finished.emit()
		return

	queue_redraw()


func _draw() -> void:
	if not _active and _bg_a <= 0.005:
		return
	var sz: Vector2 = get_viewport_rect().size
	if sz.x < 10.0 or sz.y < 10.0:
		return
	var center: Vector2 = sz * 0.5
	var sc: float = sz.y / 720.0
	var shake: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * (_shake_amp * sc)

	# 1. Dark comic backdrop
	if _bg_a > 0.005:
		draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.03, 0.05, _bg_a * 0.90), true)

	if _slash_progress > 0.01:
		draw_set_transform(center + shake, 0.0, Vector2.ONE)
		var max_r: float = sz.length() * 0.72
		for ln in _speed_lines:
			var a: float = float(ln["ang"])
			var d0: float = float(ln["inner"])
			var dir := Vector2(cos(a), sin(a))
			draw_line(dir * d0, dir * max_r, Color(1.0, 1.0, 1.0, float(ln["alpha"]) * _bg_a), float(ln["thick"]), true)

		# 2. Diagonal comic slash band (-14 deg)
		draw_set_transform(center + shake, deg_to_rad(-14.0), Vector2(_slash_progress, 1.0))
		var band_w: float = sz.length() * 1.15
		var band_h: float = 240.0 * sc
		draw_rect(Rect2(-band_w * 0.5, -band_h * 0.5 - 12.0 * sc, band_w, band_h + 24.0 * sc), Color(0.02, 0.02, 0.03, _bg_a), true)
		var c_main := Color(_accent_col.r, _accent_col.g, _accent_col.b, _bg_a)
		var c_hot := Color(_accent_hot.r, _accent_hot.g, _accent_hot.b, _bg_a * 0.92)
		draw_rect(Rect2(-band_w * 0.5, -band_h * 0.5, band_w, band_h), c_main, true)
		draw_rect(Rect2(-band_w * 0.5, -band_h * 0.22, band_w, band_h * 0.44), c_hot, true)
		draw_rect(Rect2(-band_w * 0.5, -10.0 * sc, band_w, 20.0 * sc), Color(1.0, 0.80, 0.24, _bg_a * 0.85), true)
		var step_x: float = 105.0 * sc
		for k in range(-8, 9):
			var sx: float = float(k) * step_x
			var top_pts := PackedVector2Array([
				Vector2(sx, -band_h * 0.5),
				Vector2(sx + 48.0 * sc, -band_h * 0.5 - 26.0 * sc),
				Vector2(sx + 78.0 * sc, -band_h * 0.5)
			])
			var bot_pts := PackedVector2Array([
				Vector2(sx + 20.0 * sc, band_h * 0.5),
				Vector2(sx - 25.0 * sc, band_h * 0.5 + 26.0 * sc),
				Vector2(sx + 60.0 * sc, band_h * 0.5)
			])
			draw_colored_polygon(top_pts, c_main)
			draw_colored_polygon(bot_pts, c_main)

		# 3. Fiery sparks
		draw_set_transform(shake, 0.0, Vector2.ONE)
		for sp in _sparks:
			var p: Vector2 = sp["pos"]
			var v: Vector2 = (sp["vel"] as Vector2).normalized()
			var l: float = float(sp["len"])
			var c: Color = sp["col"]
			c.a = _bg_a * 0.95
			draw_line(p - v * l, p + v * l * 0.4, c, 3.0 * sc, true)
			draw_circle(p, 2.6 * sc, Color(1.0, 0.96, 0.75, _bg_a))

		# 4. Flying shattered shards
		for s in _shards:
			var p: Vector2 = s["pos"]
			var r: float = float(s["rot"])
			var sh_sz: float = float(s["sz"])
			var tint: Color = s["tint"]
			tint.a = _bg_a
			draw_set_transform(p + shake, r, Vector2.ONE)
			var poly := PackedVector2Array([
				Vector2(-sh_sz, -sh_sz * 0.35),
				Vector2(sh_sz * 0.25, -sh_sz * 0.65),
				Vector2(sh_sz, sh_sz * 0.20),
				Vector2(-sh_sz * 0.20, sh_sz * 0.55)
			])
			draw_colored_polygon(poly, tint)
			var outline := PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]])
			draw_polyline(outline, Color(0.04, 0.04, 0.06, _bg_a), 3.2 * sc, true)

		# 5. Slanted Comic Title + Gold-Trimmed Subtitle Ribbon
		if _title_a > 0.01 and _font_bold != null:
			draw_set_transform(center + shake + Vector2(0.0, -14.0 * sc), deg_to_rad(-5.5), Vector2(_title_scale, _title_scale))
			var fsz: int = maxi(42, int(round(102.0 * sc)))
			var t_size: Vector2 = _font_bold.get_string_size(_title_text, HORIZONTAL_ALIGNMENT_CENTER, -1, fsz)
			var t_pos := Vector2(-t_size.x * 0.5, t_size.y * 0.30)
			var out_sz: int = maxi(8, int(round(20.0 * sc)))
			draw_string_outline(_font_bold, t_pos + Vector2(6.0, 8.0) * sc, _title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, out_sz + 2, Color(_accent_col.r * 0.7, _accent_col.g * 0.4, _accent_col.b * 0.4, _title_a * 0.95))
			draw_string_outline(_font_bold, t_pos, _title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, out_sz, Color(0.03, 0.03, 0.05, _title_a))
			draw_string(_font_bold, t_pos, _title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(1.0, 0.86, 0.28, _title_a))
			draw_string(_font_bold, t_pos + Vector2(0.0, -2.0 * sc), _title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fsz, Color(1.0, 0.97, 0.78, _title_a * 0.45))

			if not _sub_text.is_empty():
				var s_fsz: int = maxi(16, int(round(30.0 * sc)))
				var s_size: Vector2 = _font_bold.get_string_size(_sub_text, HORIZONTAL_ALIGNMENT_CENTER, -1, s_fsz)
				var rw: float = s_size.x + 56.0 * sc
				var rh: float = 46.0 * sc
				var ry: float = 52.0 * sc
				var trim := PackedVector2Array([
					Vector2(-rw * 0.5 + 10.0 * sc, ry - 4.0 * sc),
					Vector2(rw * 0.5 + 18.0 * sc, ry - 4.0 * sc),
					Vector2(rw * 0.5 - 10.0 * sc, ry + rh + 4.0 * sc),
					Vector2(-rw * 0.5 - 18.0 * sc, ry + rh + 4.0 * sc)
				])
				var ribbon := PackedVector2Array([
					Vector2(-rw * 0.5 + 14.0 * sc, ry),
					Vector2(rw * 0.5 + 14.0 * sc, ry),
					Vector2(rw * 0.5 - 14.0 * sc, ry + rh),
					Vector2(-rw * 0.5 - 14.0 * sc, ry + rh)
				])
				draw_colored_polygon(trim, Color(1.0, 0.78, 0.22, _title_a))
				draw_colored_polygon(ribbon, Color(0.05, 0.05, 0.08, _title_a * 0.96))
				var s_pos := Vector2(-s_size.x * 0.5, ry + 32.0 * sc)
				draw_string_outline(_font_bold, s_pos, _sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, s_fsz, maxi(3, int(round(6.0 * sc))), Color(0.02, 0.02, 0.04, _title_a))
				draw_string(_font_bold, s_pos, _sub_text, HORIZONTAL_ALIGNMENT_LEFT, -1, s_fsz, Color(0.98, 0.98, 1.0, _title_a))

	# 6. Impact flash
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _flash_a > 0.005:
		draw_rect(Rect2(Vector2.ZERO, sz), Color(1.0, 0.92, 0.78, _flash_a), true)
