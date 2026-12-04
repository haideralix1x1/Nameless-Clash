extends Control

const BG_PATH: String = "res://assets/title_intro/title_intro_bg.jpg"
const TARGET_PATH: String = "res://assets/title_intro/title_intro_target.png"
const GUN_PATH: String = "res://assets/title_intro/title_intro_gun.png"
const NAME_PATH: String = "res://assets/title_intro/title_intro_name.png"
const MAIN_MENU_PATH: String = "res://scenes/MainMenu.tscn"

const SFX_TARGET_PATH: String = "res://assets/audio/Click 1.ogg"
const SFX_GUN_PATH: String = "res://assets/audio/reload_shotgun.ogg"
const SFX_NAME_PATH: String = "res://assets/audio/shoot_shotgun.ogg"

const BG_COLOR: Color = Color(0.02, 0.02, 0.03, 1.0)

const TARGET_START_TIME: float = 0.38
const TARGET_IMPACT_TIME: float = 0.76
const GUN_START_TIME: float = 0.95
const GUN_IMPACT_TIME: float = 1.28
const NAME_START_TIME: float = 1.52
const NAME_IMPACT_TIME: float = 1.84
const BLUR_START_TIME: float = 2.65
const REVEAL_TIME: float = 3.15
const FADE_OUT_SEC: float = 0.50
const MAX_INTRO_SEC: float = 5.00

var _layer: CanvasLayer
var _overlay: Control
var _stage: Control
var _bg_tex: TextureRect
var _fx_back: _IntroBackFX
var _target_tex: TextureRect
var _gun_tex: TextureRect
var _fx_front: _IntroFrontFX
var _name_tex: TextureRect
var _blur_overlay: ColorRect

var _target_mat: ShaderMaterial
var _gun_mat: ShaderMaterial
var _name_mat: ShaderMaterial
var _blur_mat: ShaderMaterial

var _sfx_target: AudioStreamPlayer
var _sfx_gun: AudioStreamPlayer
var _sfx_name: AudioStreamPlayer

var _unit_scale: float = 1.0
var _emblem_center: Vector2 = Vector2.ZERO
var _emblem_size: Vector2 = Vector2.ZERO
var _target_base_pos: Vector2 = Vector2.ZERO
var _gun_base_pos: Vector2 = Vector2.ZERO
var _name_base_pos: Vector2 = Vector2.ZERO

var _elapsed: float = 0.0
var _target_impact_fired: bool = false
var _gun_impact_fired: bool = false
var _name_impact_fired: bool = false
var _threaded_load_started: bool = false
var _menu_load_done: bool = false
var _loaded_menu_scene: PackedScene = null
var _menu_added: bool = false
var _fading_out: bool = false
var _reveal_tween: Tween = null


func _ready() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 100
	add_child(_layer)

	_overlay = Control.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.clip_contents = true
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_layer.add_child(_overlay)

	var fallback_bg := ColorRect.new()
	fallback_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	fallback_bg.color = BG_COLOR
	fallback_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(fallback_bg)

	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_stage)

	_bg_tex = TextureRect.new()
	_bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_tex.texture = _load_texture(BG_PATH)
	_bg_tex.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_stage.add_child(_bg_tex)

	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_fx_back = _IntroBackFX.new()
	_fx_back.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_back.material = add_mat
	_stage.add_child(_fx_back)

	_target_mat = _make_flash_material(Color(1.0, 0.25, 0.30, 1.0))
	_target_tex = _create_layer_rect(_load_texture(TARGET_PATH), _target_mat)

	_gun_mat = _make_flash_material(Color(1.0, 0.88, 0.80, 1.0))
	_gun_tex = _create_layer_rect(_load_texture(GUN_PATH), _gun_mat)

	_fx_front = _IntroFrontFX.new()
	_fx_front.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fx_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_front.material = add_mat
	_stage.add_child(_fx_front)

	_name_mat = _make_name_material()
	_name_tex = _create_layer_rect(_load_texture(NAME_PATH), _name_mat)

	_blur_mat = _make_blur_material()
	_blur_overlay = ColorRect.new()
	_blur_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blur_overlay.color = Color(1.0, 1.0, 1.0, 1.0)
	_blur_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blur_overlay.material = _blur_mat
	_blur_overlay.visible = false
	_overlay.add_child(_blur_overlay)

	_sfx_target = _make_sfx_player("IntroSfxTarget", SFX_TARGET_PATH, -4.0)
	_sfx_gun = _make_sfx_player("IntroSfxGun", SFX_GUN_PATH, -3.0)
	_sfx_name = _make_sfx_player("IntroSfxName", SFX_NAME_PATH, -7.0)

	_overlay.resized.connect(_layout_stage)
	_layout_stage()
	call_deferred("_layout_stage")
	_apply_timeline(0.0, 0.0)

	if DisplayServer.get_name() == "headless":
		set_process(false)
		return

	_threaded_load_started = (ResourceLoader.load_threaded_request(MAIN_MENU_PATH, "PackedScene") == OK)
	set_process(true)


func _exit_tree() -> void:
	if is_instance_valid(_reveal_tween):
		_reveal_tween.kill()
		_reveal_tween = null
	for p in [_sfx_target, _sfx_gun, _sfx_name]:
		if is_instance_valid(p):
			p.stop()
			p.stream = null


func _process(delta: float) -> void:
	_step_intro(delta)


func _step_intro(delta: float) -> void:
	var dt: float = clampf(delta, 0.0, 0.05)
	_elapsed += dt

	if _threaded_load_started and not _menu_load_done:
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(MAIN_MENU_PATH)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_loaded_menu_scene = ResourceLoader.load_threaded_get(MAIN_MENU_PATH) as PackedScene
			_menu_load_done = true
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_menu_load_done = true

	if not _fading_out:
		if not _target_impact_fired and _elapsed >= TARGET_IMPACT_TIME:
			_trigger_target_impact()
		if not _gun_impact_fired and _elapsed >= GUN_IMPACT_TIME:
			_trigger_gun_impact()
		if not _name_impact_fired and _elapsed >= NAME_IMPACT_TIME:
			_trigger_name_impact()
		_apply_timeline(_elapsed, dt)

	if not _menu_added:
		var ready_for_reveal: bool = (_elapsed >= REVEAL_TIME and (_menu_load_done or not _threaded_load_started)) or (_elapsed >= MAX_INTRO_SEC)
		if ready_for_reveal:
			var packed: PackedScene = _loaded_menu_scene if _loaded_menu_scene != null else (load(MAIN_MENU_PATH) as PackedScene)
			_attach_main_menu(packed)
			_start_reveal_fade()


func _layout_stage() -> void:
	if not is_instance_valid(_overlay) or not is_instance_valid(_stage):
		return
	var vp_size: Vector2 = _overlay.size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		vp_size = get_viewport_rect().size
	if vp_size.x <= 1.0 or vp_size.y <= 1.0:
		return

	if is_instance_valid(_bg_tex):
		_bg_tex.pivot_offset = vp_size * 0.5
	_stage.pivot_offset = vp_size * 0.5

	var ref_h: float = minf(vp_size.y, vp_size.x * (571.0 / 1024.0))
	_unit_scale = ref_h / 571.0

	_emblem_size = Vector2(ref_h * 0.96, ref_h * 0.96)
	_emblem_center = Vector2(vp_size.x * 0.50, vp_size.y * 0.48)
	_target_base_pos = _emblem_center - _emblem_size * 0.5
	_gun_base_pos = _emblem_center - _emblem_size * 0.5

	var name_size := Vector2(ref_h * (1024.0 / 571.0) * 0.72, ref_h * 0.72)
	_name_base_pos = Vector2(vp_size.x * 0.50, vp_size.y * 0.735) - name_size * 0.5

	_set_layer_box(_target_tex, _emblem_size, _target_base_pos)
	_set_layer_box(_gun_tex, _emblem_size, _gun_base_pos)
	_set_layer_box(_name_tex, name_size, _name_base_pos)

	var muzzle_tip := _emblem_center + Vector2(_emblem_size.x * 0.27, -_emblem_size.y * 0.19)
	if is_instance_valid(_fx_back):
		_fx_back.configure_geometry(_emblem_center, _unit_scale, vp_size)
	if is_instance_valid(_fx_front):
		_fx_front.configure_geometry(_emblem_center, muzzle_tip, _unit_scale, vp_size)


func _set_layer_box(tr: TextureRect, sz: Vector2, pos: Vector2) -> void:
	if not is_instance_valid(tr):
		return
	tr.size = sz
	tr.position = pos
	tr.pivot_offset = sz * 0.5


func _trigger_target_impact() -> void:
	_target_impact_fired = true
	if is_instance_valid(_fx_back):
		_fx_back.trigger_target_impact()
	_play_stream(_sfx_target)


func _trigger_gun_impact() -> void:
	_gun_impact_fired = true
	if is_instance_valid(_fx_front):
		_fx_front.trigger_gun_impact()
	_play_stream(_sfx_gun)


func _trigger_name_impact() -> void:
	_name_impact_fired = true
	if is_instance_valid(_fx_front):
		_fx_front.trigger_name_impact()
	_play_stream(_sfx_name)


func _apply_timeline(t: float, dt: float) -> void:
	# 1. Shattered comic background enters first (0.00s..0.42s), then settles softly
	var bg_fade: float = clampf(t / 0.28, 0.0, 1.0)
	var bg_in: float = _ease_out_cubic(clampf(t / 0.42, 0.0, 1.0))
	var bg_settle: float = clampf((t - 0.42) / maxf(BLUR_START_TIME - 0.42, 0.1), 0.0, 1.0)
	var bg_sc: float = lerpf(1.22, 1.00, bg_in) + bg_settle * 0.025
	if is_instance_valid(_bg_tex):
		_bg_tex.scale = Vector2(bg_sc, bg_sc)
		_bg_tex.modulate = Color(1.0, 1.0, 1.0, bg_fade)

	# Damped camera shake across the 3 layer locks
	var shake_off := Vector2.ZERO
	shake_off += _calc_shake(t, TARGET_IMPACT_TIME, 0.20, 3.5 * _unit_scale, 34.0)
	shake_off += _calc_shake(t, GUN_IMPACT_TIME, 0.22, 5.0 * _unit_scale, 42.0)
	shake_off += _calc_shake(t, NAME_IMPACT_TIME, 0.26, 6.0 * _unit_scale, 46.0)
	if is_instance_valid(_stage):
		_stage.position = shake_off

	var idle_breathe: float = sin(maxf(0.0, t - 2.0) * 2.3) * 1.5 * _unit_scale if t >= 2.0 else 0.0

	# 2. Red Target spins & locks over background (0.38s..0.98s)
	var tg_a: float = clampf((t - TARGET_START_TIME) / 0.16, 0.0, 1.0)
	var tg_sc: float = 1.95
	var tg_rot: float = -0.78
	if t >= TARGET_START_TIME and t < TARGET_IMPACT_TIME:
		var tk: float = _ease_out_cubic((t - TARGET_START_TIME) / (TARGET_IMPACT_TIME - TARGET_START_TIME))
		tg_sc = lerpf(1.95, 0.93, tk)
		tg_rot = lerpf(-0.78, 0.0, tk)
	elif t >= TARGET_IMPACT_TIME and t < 0.98:
		var tr_k: float = (t - TARGET_IMPACT_TIME) / (0.98 - TARGET_IMPACT_TIME)
		tg_sc = lerpf(0.93, 1.04, clampf(tr_k / 0.45, 0.0, 1.0)) if tr_k < 0.45 else lerpf(1.04, 1.00, (tr_k - 0.45) / 0.55)
		tg_rot = 0.0
	elif t >= 0.98:
		tg_sc = 1.00
		tg_rot = 0.0

	var tg_flash: float = 0.0
	if t >= TARGET_IMPACT_TIME and t <= TARGET_IMPACT_TIME + 0.34:
		var tfk: float = (t - TARGET_IMPACT_TIME) / 0.34
		tg_flash = 0.72 * pow(1.0 - tfk, 2.0)

	if is_instance_valid(_target_tex):
		_target_tex.position = _target_base_pos + Vector2(0.0, idle_breathe * 0.6)
		_target_tex.scale = Vector2(tg_sc, tg_sc)
		_target_tex.rotation = tg_rot
		_target_tex.modulate = Color(1.0, 1.0, 1.0, tg_a)
	if is_instance_valid(_target_mat):
		_target_mat.set_shader_parameter("flash_strength", tg_flash)

	# 3. Shotgun whips diagonally onto target (0.95s..1.52s)
	var gn_a: float = clampf((t - GUN_START_TIME) / 0.14, 0.0, 1.0)
	var gn_off := Vector2(-105.0, 58.0) * _unit_scale
	var gn_sc: float = 1.32
	var gn_rot: float = -0.16
	if t >= GUN_START_TIME and t < GUN_IMPACT_TIME:
		var gk: float = _ease_out_cubic((t - GUN_START_TIME) / (GUN_IMPACT_TIME - GUN_START_TIME))
		gn_off = gn_off.lerp(Vector2.ZERO, gk)
		gn_sc = lerpf(1.32, 0.95, gk)
		gn_rot = lerpf(-0.16, 0.0, gk)
	elif t >= GUN_IMPACT_TIME and t < 1.52:
		var gr_k: float = (t - GUN_IMPACT_TIME) / (1.52 - GUN_IMPACT_TIME)
		gn_off = Vector2.ZERO
		gn_sc = lerpf(0.95, 1.04, clampf(gr_k / 0.45, 0.0, 1.0)) if gr_k < 0.45 else lerpf(1.04, 1.00, (gr_k - 0.45) / 0.55)
		gn_rot = 0.0
	elif t >= 1.52:
		gn_off = Vector2(0.0, idle_breathe)
		gn_sc = 1.00
		gn_rot = 0.0

	var gn_flash: float = 0.0
	if t >= GUN_IMPACT_TIME and t <= GUN_IMPACT_TIME + 0.30:
		var gfk: float = (t - GUN_IMPACT_TIME) / 0.30
		gn_flash = 0.80 * pow(1.0 - gfk, 2.0)

	if is_instance_valid(_gun_tex):
		_gun_tex.position = _gun_base_pos + gn_off
		_gun_tex.scale = Vector2(gn_sc, gn_sc)
		_gun_tex.rotation = gn_rot
		_gun_tex.modulate = Color(1.0, 1.0, 1.0, gn_a)
	if is_instance_valid(_gun_mat):
		_gun_mat.set_shader_parameter("flash_strength", gn_flash)

	# 4. "Nameless Clash" logo slams in (1.52s..2.08s) + metallic sheen (1.90s..2.50s)
	var nm_a: float = clampf((t - NAME_START_TIME) / 0.14, 0.0, 1.0)
	var nm_off := Vector2(0.0, 24.0 * _unit_scale)
	var nm_sc: float = 1.65
	if t >= NAME_START_TIME and t < NAME_IMPACT_TIME:
		var nk: float = _ease_out_cubic((t - NAME_START_TIME) / (NAME_IMPACT_TIME - NAME_START_TIME))
		nm_off = Vector2(0.0, lerpf(24.0 * _unit_scale, 0.0, nk))
		nm_sc = lerpf(1.65, 0.94, nk)
	elif t >= NAME_IMPACT_TIME and t < 2.08:
		var nr_k: float = (t - NAME_IMPACT_TIME) / (2.08 - NAME_IMPACT_TIME)
		nm_off = Vector2.ZERO
		nm_sc = lerpf(0.94, 1.03, clampf(nr_k / 0.45, 0.0, 1.0)) if nr_k < 0.45 else lerpf(1.03, 1.00, (nr_k - 0.45) / 0.55)
	elif t >= 2.08:
		nm_off = Vector2.ZERO
		nm_sc = 1.00

	var nm_flash: float = 0.0
	if t >= NAME_IMPACT_TIME and t <= NAME_IMPACT_TIME + 0.30:
		var nfk: float = (t - NAME_IMPACT_TIME) / 0.30
		nm_flash = 0.72 * pow(1.0 - nfk, 2.0)

	var nm_sheen: float = -1.0
	if t >= 1.90 and t <= 2.50:
		nm_sheen = lerpf(-0.45, 1.65, (t - 1.90) / 0.60)

	if is_instance_valid(_name_tex):
		_name_tex.position = _name_base_pos + nm_off
		_name_tex.scale = Vector2(nm_sc, nm_sc)
		_name_tex.modulate = Color(1.0, 1.0, 1.0, nm_a)
	if is_instance_valid(_name_mat):
		_name_mat.set_shader_parameter("flash_strength", nm_flash)
		_name_mat.set_shader_parameter("sheen_pos", nm_sheen)

	# 5. Blurred + black overlay covers everything smoothly before MainMenu appears (2.65s..3.15s)
	if is_instance_valid(_blur_overlay) and is_instance_valid(_blur_mat):
		if t >= BLUR_START_TIME:
			var bk: float = clampf((t - BLUR_START_TIME) / maxf(REVEAL_TIME - BLUR_START_TIME, 0.01), 0.0, 1.0)
			var bs: float = bk * bk * (3.0 - 2.0 * bk)
			_blur_overlay.visible = bs > 0.001
			_blur_mat.set_shader_parameter("blur_amount", bs)
			_blur_mat.set_shader_parameter("dark_amount", bs * 0.80)
		else:
			_blur_overlay.visible = false
			_blur_mat.set_shader_parameter("blur_amount", 0.0)
			_blur_mat.set_shader_parameter("dark_amount", 0.0)

	if is_instance_valid(_fx_back):
		_fx_back.step_fx(t, dt, tg_a)
	if is_instance_valid(_fx_front):
		_fx_front.step_fx(t, dt)


func _calc_shake(t: float, impact_t: float, dur: float, amp_base: float, freq: float) -> Vector2:
	if t < impact_t or t > impact_t + dur:
		return Vector2.ZERO
	var st: float = (t - impact_t) / dur
	var amp: float = amp_base * pow(1.0 - st, 2.0)
	return Vector2(sin(st * freq) * amp * 0.65, cos(st * freq * 1.25) * amp)


func _ease_out_cubic(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	return 1.0 - pow(1.0 - c, 3.0)


func _create_layer_rect(tex: Texture2D, mat: ShaderMaterial) -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.modulate = Color(1.0, 1.0, 1.0, 0.0)
	tr.texture = tex
	if mat != null:
		tr.material = mat
	_stage.add_child(tr)
	return tr


func _make_flash_material(flash_tint: Color) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
varying vec4 v_mod;
uniform float flash_strength : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color = vec4(1.0, 0.3, 0.3, 1.0);

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 tex_col = texture(TEXTURE, UV);
	vec3 rgb = mix(tex_col.rgb, flash_color.rgb, flash_strength * 0.65);
	COLOR = vec4(rgb, tex_col.a) * v_mod;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("flash_color", flash_tint)
	return mat


func _make_name_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
varying vec4 v_mod;
uniform float flash_strength : hint_range(0.0, 1.0) = 0.0;
uniform float sheen_pos : hint_range(-1.0, 2.0) = -1.0;

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 tex_col = texture(TEXTURE, UV);
	float diag = UV.x * 0.85 + UV.y * 0.30;
	float band = exp(-pow((diag - sheen_pos) / 0.11, 2.0));
	vec3 rgb = mix(tex_col.rgb, vec3(1.0, 0.94, 0.90), flash_strength * 0.58);
	rgb += vec3(1.0, 0.96, 0.92) * band * 0.55 * tex_col.a;
	COLOR = vec4(rgb, tex_col.a) * v_mod;
}
"""
	return _bind_shader(sh)


func _bind_shader(sh: Shader) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = sh
	return mat


func _make_blur_material() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear;
uniform float blur_amount : hint_range(0.0, 1.0) = 0.0;
uniform float dark_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE * (blur_amount * 8.5);
	vec4 sum = texture(screen_tex, SCREEN_UV) * 0.16;
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x, 0.0)) * 0.09;
	sum += texture(screen_tex, SCREEN_UV - vec2(px.x, 0.0)) * 0.09;
	sum += texture(screen_tex, SCREEN_UV + vec2(0.0, px.y)) * 0.09;
	sum += texture(screen_tex, SCREEN_UV - vec2(0.0, px.y)) * 0.09;
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x * 0.72, px.y * 0.72)) * 0.07;
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x * 0.72, px.y * 0.72)) * 0.07;
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x * 0.72, -px.y * 0.72)) * 0.07;
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x * 0.72, -px.y * 0.72)) * 0.07;
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x * 1.9, px.y * 0.7)) * 0.05;
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x * 1.9, -px.y * 0.7)) * 0.05;
	sum += texture(screen_tex, SCREEN_UV + vec2(-px.x * 0.7, px.y * 1.9)) * 0.05;
	sum += texture(screen_tex, SCREEN_UV + vec2(px.x * 0.7, -px.y * 1.9)) * 0.05;

	float dist = length(SCREEN_UV - vec2(0.5));
	float vig = smoothstep(0.18, 0.88, dist) * 0.35;
	vec3 darkened = mix(sum.rgb, vec3(0.015, 0.02, 0.03), clamp(dark_amount + vig * blur_amount, 0.0, 0.96));
	float out_a = clamp(max(blur_amount, dark_amount), 0.0, 1.0);
	COLOR = vec4(darkened, out_a);
}
"""
	return _bind_shader(sh)


func _attach_main_menu(packed: PackedScene) -> void:
	_menu_added = true
	var tree := get_tree()
	if tree == null:
		return
	if packed == null:
		tree.change_scene_to_file(MAIN_MENU_PATH)
		return
	var menu := packed.instantiate()
	if menu == null or tree.root == null:
		tree.change_scene_to_file(MAIN_MENU_PATH)
		return
	tree.root.add_child(menu)
	tree.current_scene = menu


func _start_reveal_fade() -> void:
	if _fading_out:
		return
	_fading_out = true
	set_process(false)
	if is_instance_valid(_overlay):
		_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if is_instance_valid(_reveal_tween):
		_reveal_tween.kill()
	_reveal_tween = create_tween()
	_reveal_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_reveal_tween.set_parallel(true)
	if is_instance_valid(_overlay):
		_reveal_tween.tween_property(_overlay, "modulate:a", 0.0, FADE_OUT_SEC).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if is_instance_valid(_stage):
		_reveal_tween.tween_property(_stage, "scale", Vector2(1.04, 1.04), FADE_OUT_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_reveal_tween.set_parallel(false)
	_reveal_tween.tween_callback(_finish_cleanup)


func _finish_cleanup() -> void:
	if is_instance_valid(_overlay):
		_overlay.visible = false
	queue_free()


func _make_sfx_player(node_name: String, audio_path: String, vol_db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.name = node_name
	p.bus = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
	p.volume_db = vol_db
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	if ResourceLoader.exists(audio_path):
		p.stream = load(audio_path) as AudioStream
	elif FileAccess.file_exists(audio_path):
		p.stream = AudioStreamOggVorbis.load_from_file(audio_path)
	add_child(p)
	return p


func _play_stream(p: AudioStreamPlayer) -> void:
	if DisplayServer.get_name() == "headless":
		return
	if is_instance_valid(p) and p.stream != null:
		p.play()


func _load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		var tex := load(path) as Texture2D
		if tex != null:
			return tex
	var abs_p: String = ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(abs_p):
		var img := Image.load_from_file(abs_p)
		if img != null and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return null


func _input(event: InputEvent) -> void:
	if _fading_out:
		return
	if (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventKey and (event as InputEventKey).pressed):
		if get_viewport() != null:
			get_viewport().set_input_as_handled()


class _IntroBackFX extends Control:
	var _center: Vector2 = Vector2(571.0, 260.0)
	var _unit_scale: float = 1.0
	var _vp_size: Vector2 = Vector2(1142.0, 642.0)
	var _time: float = 0.0
	var _aura_gain: float = 0.0
	var _shockwaves: Array[Dictionary] = []

	func configure_geometry(center: Vector2, unit_scale: float, vp_size: Vector2) -> void:
		_center = center
		_unit_scale = maxf(unit_scale, 0.25)
		_vp_size = vp_size

	func trigger_target_impact() -> void:
		_shockwaves.append({"t": 0.0, "dur": 0.45, "r0": 18.0, "r1": 290.0, "w": 6.0, "col": Color(1.0, 0.20, 0.28)})

	func step_fx(t: float, _dt: float, aura_gain: float) -> void:
		_time = t
		_aura_gain = aura_gain
		for i in range(_shockwaves.size() - 1, -1, -1):
			_shockwaves[i]["t"] = float(_shockwaves[i]["t"]) + _dt
			if float(_shockwaves[i]["t"]) >= float(_shockwaves[i]["dur"]):
				_shockwaves.remove_at(i)
		queue_redraw()

	func _draw() -> void:
		if _aura_gain > 0.01:
			var pulse: float = 0.85 + 0.15 * sin(_time * 4.2)
			var base_r: float = 210.0 * _unit_scale * pulse
			for step_i in range(4):
				var frac: float = float(step_i + 1) / 4.0
				var a: float = (1.0 - frac * 0.72) * 0.12 * _aura_gain
				draw_circle(_center, base_r * (0.45 + frac * 0.7), Color(0.95, 0.14, 0.22, a))
		for sw in _shockwaves:
			var sk: float = clampf(float(sw["t"]) / float(sw["dur"]), 0.0, 1.0)
			var ease_s: float = 1.0 - pow(1.0 - sk, 2.2)
			var rad: float = lerpf(float(sw["r0"]) * _unit_scale, float(sw["r1"]) * _unit_scale, ease_s)
			var col: Color = sw["col"]
			col.a = pow(1.0 - sk, 1.8) * 0.75
			draw_arc(_center, rad, 0.0, TAU, 48, col, float(sw["w"]) * _unit_scale * (1.0 - sk * 0.55), true)


class _IntroFrontFX extends Control:
	var _center: Vector2 = Vector2(571.0, 260.0)
	var _muzzle_pos: Vector2 = Vector2(700.0, 180.0)
	var _unit_scale: float = 1.0
	var _vp_size: Vector2 = Vector2(1142.0, 642.0)
	var _gun_flash: float = 0.0
	var _name_flash: float = 0.0

	func configure_geometry(center: Vector2, muzzle_pos: Vector2, unit_scale: float, vp_size: Vector2) -> void:
		_center = center
		_muzzle_pos = muzzle_pos
		_unit_scale = maxf(unit_scale, 0.25)
		_vp_size = vp_size

	func trigger_gun_impact() -> void:
		_gun_flash = 1.0

	func trigger_name_impact() -> void:
		_name_flash = 1.0

	func step_fx(_t: float, dt: float) -> void:
		_gun_flash = maxf(0.0, _gun_flash - dt * 3.8)
		_name_flash = maxf(0.0, _name_flash - dt * 4.2)
		queue_redraw()

	func _draw() -> void:
		if _gun_flash > 0.01:
			var a: float = _gun_flash * _gun_flash
			var r: float = 42.0 * _unit_scale * (1.2 - _gun_flash * 0.3)
			draw_circle(_muzzle_pos, r * 0.55, Color(1.0, 0.24, 0.28, a * 0.55))
			var beam: float = 86.0 * _unit_scale * _gun_flash
			draw_line(_muzzle_pos - Vector2(beam * 0.4, beam * 0.25), _muzzle_pos + Vector2(beam, -beam * 0.55), Color(1.0, 0.42, 0.45, a * 0.85), 3.0 * _unit_scale, true)
			draw_line(_muzzle_pos - Vector2(beam * 0.2, -beam * 0.2), _muzzle_pos + Vector2(beam * 0.25, beam * 0.25), Color(1.0, 0.85, 0.85, a * 0.65), 2.0 * _unit_scale, true)
		if _name_flash > 0.01:
			var na: float = _name_flash * _name_flash * 0.16
			draw_rect(Rect2(Vector2.ZERO, _vp_size), Color(1.0, 0.32, 0.34, na))
