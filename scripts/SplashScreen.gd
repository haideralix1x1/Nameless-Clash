extends Control

const SPLASH_BG_PATH: String = "res://assets/splash_bg.jpg"
const SPLASH_LOGO_PATH: String = "res://assets/company_logo.png"
const SPLASH_AUDIO_PATH: String = "res://assets/audio/Splash Audio.ogg"
const KICK_BASE_1_PATH: String = "res://assets/audio/KickBase.ogg"
const KICK_BASE_2_PATH: String = "res://assets/audio/kick base 2.ogg"
const NEXT_SCENE_PATH: String = "res://scenes/TitleIntro.tscn"
const MAIN_MENU_PRELOAD_PATH: String = "res://scenes/MainMenu.tscn"

const BG_COLOR: Color = Color(0.0157, 0.0431, 0.1059, 1.0)
const LOGO_ATLAS_SIZE: Vector2 = Vector2(1024.0, 1024.0)
const LOGO_ORIGIN: Vector2 = Vector2(512.0, 516.0)

const REG_EMBLEM: Rect2 = Rect2(290.0, 150.0, 448.0, 424.0)
const REG_NAMELESS: Rect2 = Rect2(150.0, 614.0, 742.0, 102.0)
const REG_FORGE: Rect2 = Rect2(298.0, 721.0, 448.0, 101.0)
const REG_SUBTITLE: Rect2 = Rect2(196.0, 837.0, 650.0, 45.0)

const IMPACT_TIME: float = 0.58
const SECOND_KICK_TIME: float = 0.92
const REVEAL_TIME: float = 4.00
const FADE_OUT_SEC: float = 0.55
const MAX_SPLASH_SEC: float = 6.50

var _layer: CanvasLayer
var _overlay: Control
var _stage: Control
var _bg_tex: TextureRect
var _back_fx: _SplashBackFX
var _front_fx: _SplashFrontFX
var _emblem_tex: TextureRect
var _nameless_tex: TextureRect
var _forge_tex: TextureRect
var _subtitle_tex: TextureRect
var _audio_player: AudioStreamPlayer
var _kick_player_1: AudioStreamPlayer
var _kick_player_2: AudioStreamPlayer

var _emblem_mat: ShaderMaterial
var _nameless_mat: ShaderMaterial
var _forge_mat: ShaderMaterial

var _emblem_base_pos: Vector2 = Vector2.ZERO
var _nameless_base_pos: Vector2 = Vector2.ZERO
var _forge_base_pos: Vector2 = Vector2.ZERO
var _subtitle_base_pos: Vector2 = Vector2.ZERO
var _unit_scale: float = 1.0

var _elapsed: float = 0.0
var _impact_triggered: bool = false
var _second_kick_triggered: bool = false
var _loaded_menu_scene: PackedScene = null
var _menu_load_done: bool = false
var _menu_added: bool = false
var _fading_out: bool = false
var _threaded_load_started: bool = false
var _reveal_tween: Tween = null


func _ready() -> void:
	if OS.has_feature("editor") and not ProfileManager.EDITOR_SPLASH_ENABLED:
		get_tree().change_scene_to_file.call_deferred(MAIN_MENU_PRELOAD_PATH)
		return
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

	_bg_tex = TextureRect.new()
	_bg_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_tex.texture = _load_texture(SPLASH_BG_PATH)
	_bg_tex.modulate = Color(1.0, 1.0, 1.0, 0.0)
	_overlay.add_child(_bg_tex)

	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(_stage)

	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_back_fx = _SplashBackFX.new()
	_back_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_back_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back_fx.material = add_mat
	_stage.add_child(_back_fx)

	var logo_tex: Texture2D = _load_texture(SPLASH_LOGO_PATH)

	_emblem_mat = _make_emblem_material(REG_EMBLEM)
	_nameless_mat = _make_wordmark_material(REG_NAMELESS, Color(1.0, 0.96, 0.86, 1.0))
	_forge_mat = _make_wordmark_material(REG_FORGE, Color(1.0, 0.72, 0.34, 1.0))

	_emblem_tex = _create_logo_slice(logo_tex, REG_EMBLEM, _emblem_mat)
	_nameless_tex = _create_logo_slice(logo_tex, REG_NAMELESS, _nameless_mat)
	_forge_tex = _create_logo_slice(logo_tex, REG_FORGE, _forge_mat)
	_subtitle_tex = _create_logo_slice(logo_tex, REG_SUBTITLE, null)

	_front_fx = _SplashFrontFX.new()
	_front_fx.set_anchors_preset(Control.PRESET_FULL_RECT)
	_front_fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front_fx.material = add_mat
	_stage.add_child(_front_fx)

	_audio_player = AudioStreamPlayer.new()
	_audio_player.name = "SplashAudioPlayer"
	_audio_player.bus = "Master"
	_audio_player.volume_db = 0.0
	_audio_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_audio_player)

	_kick_player_1 = AudioStreamPlayer.new()
	_kick_player_1.name = "SplashKickBase1"
	_kick_player_1.bus = "Master"
	_kick_player_1.volume_db = 0.0
	_kick_player_1.process_mode = Node.PROCESS_MODE_ALWAYS
	_kick_player_1.stream = _load_splash_audio(KICK_BASE_1_PATH)
	add_child(_kick_player_1)

	_kick_player_2 = AudioStreamPlayer.new()
	_kick_player_2.name = "SplashKickBase2"
	_kick_player_2.bus = "Master"
	_kick_player_2.volume_db = 0.0
	_kick_player_2.process_mode = Node.PROCESS_MODE_ALWAYS
	_kick_player_2.stream = _load_splash_audio(KICK_BASE_2_PATH)
	add_child(_kick_player_2)

	_overlay.resized.connect(_layout_stage)
	_layout_stage()
	call_deferred("_layout_stage")
	_apply_timeline(0.0, 0.0)

	if DisplayServer.get_name() == "headless":
		set_process(false)
		return

	var audio_stream: AudioStream = _load_splash_audio()
	if audio_stream != null:
		_audio_player.stream = audio_stream
		_audio_player.play()

	_threaded_load_started = (ResourceLoader.load_threaded_request(NEXT_SCENE_PATH, "PackedScene") == OK)
	ResourceLoader.load_threaded_request(MAIN_MENU_PRELOAD_PATH, "PackedScene")
	set_process(true)


func _exit_tree() -> void:
	if is_instance_valid(_reveal_tween):
		_reveal_tween.kill()
		_reveal_tween = null
	for ap in [_audio_player, _kick_player_1, _kick_player_2]:
		if is_instance_valid(ap):
			ap.stop()
			ap.stream = null


func _process(delta: float) -> void:
	_step_splash(delta)


func _step_splash(delta: float) -> void:
	var dt: float = clampf(delta, 0.0, 0.05)
	_elapsed += dt

	if _threaded_load_started and not _menu_load_done:
		var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(NEXT_SCENE_PATH)
		if status == ResourceLoader.THREAD_LOAD_LOADED:
			_loaded_menu_scene = ResourceLoader.load_threaded_get(NEXT_SCENE_PATH) as PackedScene
			_menu_load_done = true
		elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_menu_load_done = true

	if not _fading_out:
		if not _impact_triggered and _elapsed >= IMPACT_TIME:
			_trigger_impact()
		if not _second_kick_triggered and _elapsed >= SECOND_KICK_TIME:
			_second_kick_triggered = true
			if is_instance_valid(_kick_player_2) and _kick_player_2.stream != null:
				_kick_player_2.play()
		_apply_timeline(_elapsed, dt)

	if not _menu_added:
		var ready_for_reveal: bool = (_elapsed >= REVEAL_TIME and (_menu_load_done or not _threaded_load_started)) or (_elapsed >= MAX_SPLASH_SEC)
		if ready_for_reveal:
			var packed: PackedScene = _loaded_menu_scene if _loaded_menu_scene != null else (load(NEXT_SCENE_PATH) as PackedScene)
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

	var center: Vector2 = vp_size * 0.5
	_unit_scale = minf((vp_size.y * 0.62) / 710.0, (vp_size.x * 0.72) / 742.0)

	_emblem_base_pos = center + (REG_EMBLEM.position - LOGO_ORIGIN) * _unit_scale
	_nameless_base_pos = center + (REG_NAMELESS.position - LOGO_ORIGIN) * _unit_scale
	_forge_base_pos = center + (REG_FORGE.position - LOGO_ORIGIN) * _unit_scale
	_subtitle_base_pos = center + (REG_SUBTITLE.position - LOGO_ORIGIN) * _unit_scale

	_set_slice_box(_emblem_tex, REG_EMBLEM.size * _unit_scale, _emblem_base_pos)
	_set_slice_box(_nameless_tex, REG_NAMELESS.size * _unit_scale, _nameless_base_pos)
	_set_slice_box(_forge_tex, REG_FORGE.size * _unit_scale, _forge_base_pos)
	_set_slice_box(_subtitle_tex, REG_SUBTITLE.size * _unit_scale, _subtitle_base_pos)

	var emblem_center: Vector2 = center + (Vector2(514.0, 362.0) - LOGO_ORIGIN) * _unit_scale
	var divider_center: Vector2 = center + (Vector2(521.0, 829.0) - LOGO_ORIGIN) * _unit_scale
	if is_instance_valid(_back_fx):
		_back_fx.configure_geometry(emblem_center, _unit_scale, vp_size)
	if is_instance_valid(_front_fx):
		_front_fx.configure_geometry(emblem_center, divider_center, _unit_scale)


func _set_slice_box(tr: TextureRect, sz: Vector2, pos: Vector2) -> void:
	if not is_instance_valid(tr):
		return
	tr.size = sz
	tr.position = pos
	tr.pivot_offset = sz * 0.5


func _trigger_impact() -> void:
	_impact_triggered = true
	if is_instance_valid(_kick_player_1) and _kick_player_1.stream != null:
		_kick_player_1.play()
	if is_instance_valid(_back_fx):
		_back_fx.trigger_impact()
	if is_instance_valid(_front_fx):
		_front_fx.trigger_impact()


func _apply_timeline(t: float, dt: float) -> void:
	# Backdrop gentle studio bloom & slow optical settle (1.12 -> 1.00)
	if is_instance_valid(_bg_tex):
		var bg_fade: float = clampf(t / 0.52, 0.0, 1.0)
		var bg_t: float = clampf(t / REVEAL_TIME, 0.0, 1.0)
		var bg_sc: float = lerpf(1.12, 1.00, 1.0 - pow(1.0 - bg_t, 2.2))
		_bg_tex.scale = Vector2(bg_sc, bg_sc)
		_bg_tex.modulate = Color(1.0, 1.0, 1.0, bg_fade)

	# Damped micro-shake anchored right on IMPACT_TIME (0.58s)
	var shake_off := Vector2.ZERO
	if t >= IMPACT_TIME and t <= IMPACT_TIME + 0.28:
		var st: float = (t - IMPACT_TIME) / 0.28
		var amp: float = 4.2 * _unit_scale * pow(1.0 - st, 2.0)
		shake_off = Vector2(sin(st * 38.0) * amp * 0.65, cos(st * 48.0) * amp)
	if is_instance_valid(_stage):
		_stage.position = shake_off

	# 1. Wolf-Anvil Emblem: plunges in -> forge strike recoil -> subtle heroic breathe
	var em_a: float = clampf(t / 0.34, 0.0, 1.0)
	var em_scale: float = 1.0
	var em_y: float = 0.0
	if t < IMPACT_TIME:
		var k: float = clampf(t / IMPACT_TIME, 0.0, 1.0)
		var ease_in_val: float = 1.0 - pow(1.0 - k, 3.0)
		em_scale = lerpf(1.52, 1.00, ease_in_val)
		em_y = lerpf(-26.0 * _unit_scale, 0.0, ease_in_val)
	elif t < IMPACT_TIME + 0.34:
		var r: float = (t - IMPACT_TIME) / 0.34
		if r < 0.26:
			em_scale = lerpf(1.00, 0.94, r / 0.26)
		elif r < 0.65:
			em_scale = lerpf(0.94, 1.03, (r - 0.26) / 0.39)
		else:
			em_scale = lerpf(1.03, 1.00, (r - 0.65) / 0.35)
		em_y = sin((t - IMPACT_TIME) * 2.2) * 1.6 * _unit_scale
	else:
		em_y = sin((t - IMPACT_TIME) * 2.1) * 2.2 * _unit_scale

	var impact_flash: float = 0.0
	if t >= IMPACT_TIME and t <= IMPACT_TIME + 0.52:
		var fk: float = (t - IMPACT_TIME) / 0.52
		impact_flash = 0.88 * pow(1.0 - fk, 2.0)

	var em_sheen: float = -1.0
	if t >= 2.25 and t <= 3.15:
		var sk: float = (t - 2.25) / 0.90
		em_sheen = lerpf(-0.45, 1.65, sk)

	if is_instance_valid(_emblem_tex):
		_emblem_tex.position = _emblem_base_pos + Vector2(0.0, em_y)
		_emblem_tex.scale = Vector2(em_scale, em_scale)
		_emblem_tex.modulate = Color(1.0, 1.0, 1.0, em_a)
	if is_instance_valid(_emblem_mat):
		_emblem_mat.set_shader_parameter("flash_strength", impact_flash)
		_emblem_mat.set_shader_parameter("sheen_pos", em_sheen)

	# 2. NAMELESS wordmark: rises with smooth center-outward ignite reveal (0.92s..1.50s)
	var nm_rev: float = _ease_out_cubic(clampf((t - 0.92) / 0.58, 0.0, 1.0))
	var nm_a: float = clampf((t - 0.92) / 0.30, 0.0, 1.0)
	var nm_y: float = lerpf(16.0 * _unit_scale, 0.0, nm_rev)
	var nm_sheen: float = -1.0
	if t >= 2.55 and t <= 3.25:
		nm_sheen = lerpf(-0.45, 1.65, (t - 2.55) / 0.70)
	if is_instance_valid(_nameless_tex):
		_nameless_tex.position = _nameless_base_pos + Vector2(0.0, nm_y)
		_nameless_tex.modulate = Color(1.0, 1.0, 1.0, nm_a)
	if is_instance_valid(_nameless_mat):
		_nameless_mat.set_shader_parameter("reveal", nm_rev)
		_nameless_mat.set_shader_parameter("sheen_pos", nm_sheen)

	# 3. FORGE wordmark: rises with center-outward reveal & warm copper lock (1.24s..1.82s)
	var fg_rev: float = _ease_out_cubic(clampf((t - 1.24) / 0.58, 0.0, 1.0))
	var fg_a: float = clampf((t - 1.24) / 0.30, 0.0, 1.0)
	var fg_y: float = lerpf(14.0 * _unit_scale, 0.0, fg_rev)
	var fg_sc: float = lerpf(1.06, 1.00, fg_rev)
	var fg_sheen: float = -1.0
	if t >= 2.72 and t <= 3.42:
		fg_sheen = lerpf(-0.45, 1.65, (t - 2.72) / 0.70)
	if is_instance_valid(_forge_tex):
		_forge_tex.position = _forge_base_pos + Vector2(0.0, fg_y)
		_forge_tex.scale = Vector2(fg_sc, fg_sc)
		_forge_tex.modulate = Color(1.0, 1.0, 1.0, fg_a)
	if is_instance_valid(_forge_mat):
		_forge_mat.set_shader_parameter("reveal", fg_rev)
		_forge_mat.set_shader_parameter("sheen_pos", fg_sheen)

	# 4. Subtitle: calm editorial slide-in (1.62s..2.12s)
	var sub_k: float = _ease_out_cubic(clampf((t - 1.62) / 0.50, 0.0, 1.0))
	if is_instance_valid(_subtitle_tex):
		_subtitle_tex.position = _subtitle_base_pos + Vector2(0.0, lerpf(10.0 * _unit_scale, 0.0, sub_k))
		_subtitle_tex.modulate = Color(1.0, 1.0, 1.0, sub_k * 0.94)

	# 5. Procedural aura, sparks, shockwaves, lens flare & hairline divider
	if is_instance_valid(_back_fx):
		_back_fx.step_fx(t, dt, em_a)
	if is_instance_valid(_front_fx):
		_front_fx.step_fx(t, dt)


func _ease_out_cubic(x: float) -> float:
	var c: float = clampf(x, 0.0, 1.0)
	return 1.0 - pow(1.0 - c, 3.0)


func _create_logo_slice(logo_tex: Texture2D, reg: Rect2, mat: ShaderMaterial) -> TextureRect:
	var tr := TextureRect.new()
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.modulate = Color(1.0, 1.0, 1.0, 0.0)
	if logo_tex != null:
		var at := AtlasTexture.new()
		at.atlas = logo_tex
		at.region = reg
		at.filter_clip = true
		tr.texture = at
	if mat != null:
		tr.material = mat
	_stage.add_child(tr)
	return tr


func _make_emblem_material(reg: Rect2) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
varying vec4 v_mod;
uniform float flash_strength : hint_range(0.0, 1.0) = 0.0;
uniform float sheen_pos : hint_range(-1.0, 2.0) = -1.0;
uniform vec4 uv_bounds = vec4(0.0, 0.0, 1.0, 1.0);

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 tex_col = texture(TEXTURE, UV);
	vec2 luv = clamp((UV - uv_bounds.xy) / max(uv_bounds.zw, vec2(0.0001)), vec2(0.0), vec2(1.0));
	vec3 rgb = tex_col.rgb;
	vec3 impact_col = mix(vec3(1.0, 0.72, 0.28), vec3(1.0, 0.98, 0.92), flash_strength * 0.65);
	rgb = mix(rgb, impact_col, flash_strength * 0.78);
	float diag = luv.x * 0.80 + luv.y * 0.38;
	float band = exp(-pow((diag - sheen_pos) / 0.11, 2.0));
	vec3 sheen_tint = mix(vec3(1.0, 0.78, 0.36), vec3(0.45, 0.88, 1.0), clamp(luv.x, 0.0, 1.0));
	rgb += sheen_tint * band * 0.58 * tex_col.a;
	COLOR = vec4(rgb, tex_col.a) * v_mod;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("uv_bounds", Vector4(
		reg.position.x / LOGO_ATLAS_SIZE.x,
		reg.position.y / LOGO_ATLAS_SIZE.y,
		reg.size.x / LOGO_ATLAS_SIZE.x,
		reg.size.y / LOGO_ATLAS_SIZE.y
	))
	return mat


func _make_wordmark_material(reg: Rect2, glint: Color) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
varying vec4 v_mod;
uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform float sheen_pos : hint_range(-1.0, 2.0) = -1.0;
uniform vec4 glint_color = vec4(1.0, 0.92, 0.65, 1.0);
uniform vec4 uv_bounds = vec4(0.0, 0.0, 1.0, 1.0);

void vertex() {
	v_mod = COLOR;
}

void fragment() {
	vec4 tex_col = texture(TEXTURE, UV);
	vec2 luv = clamp((UV - uv_bounds.xy) / max(uv_bounds.zw, vec2(0.0001)), vec2(0.0), vec2(1.0));
	float half_dist = abs(luv.x - 0.5) * 2.0;
	float span = reveal * 1.16;
	float mask = reveal <= 0.001 ? 0.0 : (1.0 - smoothstep(max(0.0, span - 0.14), max(0.01, span), half_dist));
	float frontier = exp(-pow((half_dist - (reveal * 1.02)) / 0.075, 2.0)) * smoothstep(0.0, 0.12, reveal) * (1.0 - smoothstep(0.88, 1.0, reveal));
	float diag = luv.x * 0.85 + luv.y * 0.30;
	float band = exp(-pow((diag - sheen_pos) / 0.12, 2.0));
	vec3 rgb = tex_col.rgb + glint_color.rgb * (frontier * 0.65 + band * 0.52) * tex_col.a;
	COLOR = vec4(rgb, tex_col.a * mask) * v_mod;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("glint_color", glint)
	mat.set_shader_parameter("uv_bounds", Vector4(
		reg.position.x / LOGO_ATLAS_SIZE.x,
		reg.position.y / LOGO_ATLAS_SIZE.y,
		reg.size.x / LOGO_ATLAS_SIZE.x,
		reg.size.y / LOGO_ATLAS_SIZE.y
	))
	return mat


func _attach_main_menu(packed: PackedScene) -> void:
	_menu_added = true
	var tree := get_tree()
	if tree == null:
		return
	if packed == null:
		tree.change_scene_to_file(NEXT_SCENE_PATH)
		return
	var menu := packed.instantiate()
	if menu == null or tree.root == null:
		tree.change_scene_to_file(NEXT_SCENE_PATH)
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
		_reveal_tween.tween_property(_stage, "scale", Vector2(1.03, 1.03), FADE_OUT_SEC).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if is_instance_valid(_audio_player) and _audio_player.playing:
		_reveal_tween.tween_property(_audio_player, "volume_db", -32.0, FADE_OUT_SEC)
	_reveal_tween.set_parallel(false)
	_reveal_tween.tween_callback(_finish_cleanup)


func _finish_cleanup() -> void:
	if is_instance_valid(_overlay):
		_overlay.visible = false
	if is_instance_valid(_audio_player) and _audio_player.playing:
		_audio_player.stop()
	queue_free()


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


func _load_splash_audio(path: String = SPLASH_AUDIO_PATH) -> AudioStream:
	var stream: AudioStream = (load(path) as AudioStream) if ResourceLoader.exists(path) else null
	if stream == null and FileAccess.file_exists(path):
		stream = AudioStreamOggVorbis.load_from_file(path)
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = false
	return stream


func _input(event: InputEvent) -> void:
	if _fading_out:
		return
	if (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or (event is InputEventKey and (event as InputEventKey).pressed):
		if get_viewport() != null:
			get_viewport().set_input_as_handled()


class _SplashBackFX extends Control:
	var _center: Vector2 = Vector2(571.0, 260.0)
	var _unit_scale: float = 1.0
	var _vp_size: Vector2 = Vector2(1142.0, 642.0)
	var _time: float = 0.0
	var _aura_gain: float = 0.0
	var _shockwaves: Array[Dictionary] = []
	var _embers: Array[Dictionary] = []
	var _burst_sparks: Array[Dictionary] = []

	func _init() -> void:
		var rng := RandomNumberGenerator.new()
		rng.seed = 40921
		for i in range(24):
			var side_right: bool = (i % 2 == 1)
			var col := Color(0.24, 0.78, 1.0) if side_right else Color(1.0, 0.56, 0.16)
			if i % 6 == 5:
				col = Color(0.62, 0.34, 1.0)
			_embers.append({
				"ox": rng.randf_range(12.0, 220.0) * (1.0 if side_right else -1.0),
				"phase": rng.randf(),
				"speed": rng.randf_range(0.18, 0.34),
				"radius": rng.randf_range(1.6, 3.6),
				"sway": rng.randf_range(8.0, 22.0),
				"freq": rng.randf_range(2.2, 4.4),
				"col": col
			})

	func configure_geometry(emblem_center: Vector2, unit_sc: float, vp_sz: Vector2) -> void:
		_center = emblem_center
		_unit_scale = unit_sc
		_vp_size = vp_sz
		queue_redraw()

	func trigger_impact() -> void:
		_shockwaves.clear()
		_shockwaves.append({"age": 0.0, "dur": 0.62, "max_r": 250.0, "col": Color(1.0, 0.64, 0.18), "width": 5.0})
		_shockwaves.append({"age": 0.0, "dur": 0.78, "max_r": 345.0, "col": Color(0.22, 0.78, 1.0), "width": 3.5})
		_burst_sparks.clear()
		var rng := RandomNumberGenerator.new()
		rng.seed = 77319
		for i in range(28):
			var ang: float = (float(i) / 28.0) * TAU + rng.randf_range(-0.08, 0.08)
			var right_half: bool = cos(ang) >= 0.0
			var col := Color(0.32, 0.85, 1.0) if right_half else Color(1.0, 0.68, 0.22)
			if right_half and i % 4 == 0:
				col = Color(0.66, 0.38, 1.0)
			_burst_sparks.append({
				"pos": _center + Vector2.from_angle(ang) * rng.randf_range(16.0, 38.0) * _unit_scale,
				"vel": Vector2.from_angle(ang) * rng.randf_range(220.0, 520.0) * _unit_scale,
				"age": 0.0,
				"life": rng.randf_range(0.50, 0.92),
				"len": rng.randf_range(16.0, 32.0),
				"col": col
			})
		queue_redraw()

	func step_fx(t: float, dt: float, aura_gain: float) -> void:
		_time = t
		_aura_gain = aura_gain
		for i in range(_shockwaves.size() - 1, -1, -1):
			var sw: Dictionary = _shockwaves[i]
			sw["age"] = float(sw["age"]) + dt
			if float(sw["age"]) >= float(sw["dur"]):
				_shockwaves.remove_at(i)
		for i in range(_burst_sparks.size() - 1, -1, -1):
			var sp: Dictionary = _burst_sparks[i]
			sp["age"] = float(sp["age"]) + dt
			if float(sp["age"]) >= float(sp["life"]):
				_burst_sparks.remove_at(i)
				continue
			var v: Vector2 = sp["vel"] as Vector2
			v *= pow(0.18, dt)
			v.y -= 55.0 * _unit_scale * dt
			sp["vel"] = v
			sp["pos"] = (sp["pos"] as Vector2) + v * dt
		queue_redraw()

	func _draw() -> void:
		if _aura_gain <= 0.005:
			return
		var breathe: float = 0.88 + 0.12 * sin(_time * 2.1)
		var amber_c := _center + Vector2(-78.0 * _unit_scale, 8.0 * _unit_scale)
		var cyan_c := _center + Vector2(82.0 * _unit_scale, -12.0 * _unit_scale)

		# Dual-tone warm forge & electric wolf radial studio aura
		for k in range(5):
			var frac: float = 1.0 - (float(k) * 0.18)
			var alpha: float = (0.045 + float(k) * 0.022) * _aura_gain * breathe
			draw_circle(amber_c, 220.0 * _unit_scale * frac, Color(1.0, 0.48, 0.10, alpha))
			draw_circle(cyan_c, 225.0 * _unit_scale * frac, Color(0.18, 0.72, 1.0, alpha))

		# Slowly rotating subtle volumetric rays
		var ray_base_rot: float = _time * 0.06
		for ri in range(12):
			var a0: float = ray_base_rot + (float(ri) / 12.0) * TAU
			var spread: float = 0.11
			var ray_r: float = 290.0 * _unit_scale
			var ray_col := Color(0.24, 0.76, 1.0, 0.042 * _aura_gain) if cos(a0) >= 0.0 else Color(1.0, 0.56, 0.14, 0.042 * _aura_gain)
			var pts := PackedVector2Array([
				_center,
				_center + Vector2.from_angle(a0 - spread) * ray_r,
				_center + Vector2.from_angle(a0 + spread) * ray_r
			])
			var cols := PackedColorArray([
				ray_col,
				Color(ray_col.r, ray_col.g, ray_col.b, 0.0),
				Color(ray_col.r, ray_col.g, ray_col.b, 0.0)
			])
			draw_polygon(pts, cols)

		# Impact shockwaves
		for sw in _shockwaves:
			var p: float = clampf(float(sw["age"]) / float(sw["dur"]), 0.0, 1.0)
			var e: float = 1.0 - pow(1.0 - p, 3.0)
			var r: float = lerpf(24.0 * _unit_scale, float(sw["max_r"]) * _unit_scale, e)
			var c: Color = sw["col"] as Color
			c.a = 0.72 * pow(1.0 - p, 1.8)
			draw_arc(_center, r, 0.0, TAU, 64, c, float(sw["width"]) * _unit_scale * (1.0 - 0.55 * p), true)

		# Burst sparks
		for sp in _burst_sparks:
			var p: float = clampf(float(sp["age"]) / float(sp["life"]), 0.0, 1.0)
			var pos: Vector2 = sp["pos"] as Vector2
			var v: Vector2 = sp["vel"] as Vector2
			var dir: Vector2 = v.normalized() if v.length_squared() > 1.0 else Vector2.RIGHT
			var seg: float = float(sp["len"]) * _unit_scale * (1.0 - 0.5 * p)
			var col: Color = sp["col"] as Color
			col.a = 0.92 * pow(1.0 - p, 1.35)
			draw_line(pos - dir * seg, pos, col, 2.6 * _unit_scale * (1.0 - 0.4 * p), true)
			draw_circle(pos, 2.2 * _unit_scale * (1.0 - 0.5 * p), Color(1.0, 0.98, 0.90, col.a))

		# Ambient rising embers around emblem & title
		var amb_vis: float = clampf((_time - 0.45) / 0.8, 0.0, 1.0)
		if amb_vis > 0.01:
			for em in _embers:
				var p: float = fmod(float(em["phase"]) + _time * float(em["speed"]), 1.0)
				var base_x: float = _center.x + float(em["ox"]) * _unit_scale
				var y_top: float = _center.y - 230.0 * _unit_scale
				var y_bot: float = _center.y + 340.0 * _unit_scale
				var py: float = lerpf(y_bot, y_top, p)
				var px: float = base_x + sin(_time * float(em["freq"]) + float(em["phase"]) * TAU) * float(em["sway"]) * _unit_scale
				var fade_a: float = sin(p * PI) * 0.52 * amb_vis
				var col: Color = em["col"] as Color
				col.a = fade_a
				draw_circle(Vector2(px, py), float(em["radius"]) * _unit_scale, col)


class _SplashFrontFX extends Control:
	var _emblem_center: Vector2 = Vector2(571.0, 260.0)
	var _divider_center: Vector2 = Vector2(571.0, 560.0)
	var _unit_scale: float = 1.0
	var _time: float = 0.0
	var _flare_age: float = -1.0

	func configure_geometry(emblem_center: Vector2, divider_center: Vector2, unit_sc: float) -> void:
		_emblem_center = emblem_center
		_divider_center = divider_center
		_unit_scale = unit_sc
		queue_redraw()

	func trigger_impact() -> void:
		_flare_age = 0.0
		queue_redraw()

	func step_fx(t: float, dt: float) -> void:
		_time = t
		if _flare_age >= 0.0:
			_flare_age += dt
			if _flare_age > 0.60:
				_flare_age = -1.0
		queue_redraw()

	func _draw() -> void:
		# Horizontal anamorphic gold-to-cyan flare on forge strike impact (feathered diamond polygon)
		if _flare_age >= 0.0:
			var p: float = clampf(_flare_age / 0.52, 0.0, 1.0)
			var fa: float = pow(1.0 - p, 2.0)
			var half_w: float = lerpf(420.0, 110.0, p) * _unit_scale
			var half_h: float = lerpf(10.0, 2.0, p) * _unit_scale
			var cx: float = _emblem_center.x
			var cy: float = _emblem_center.y
			draw_circle(_emblem_center, 46.0 * _unit_scale * fa, Color(1.0, 0.94, 0.78, 0.45 * fa))
			draw_polygon(
				PackedVector2Array([Vector2(cx - half_w, cy), Vector2(cx, cy - half_h), Vector2(cx, cy + half_h)]),
				PackedColorArray([Color(1.0, 0.66, 0.16, 0.0), Color(1.0, 0.78, 0.30, 0.75 * fa), Color(1.0, 0.78, 0.30, 0.75 * fa)])
			)
			draw_polygon(
				PackedVector2Array([Vector2(cx, cy - half_h), Vector2(cx + half_w, cy), Vector2(cx, cy + half_h)]),
				PackedColorArray([Color(0.38, 0.88, 1.0, 0.75 * fa), Color(0.24, 0.78, 1.0, 0.0), Color(0.38, 0.88, 1.0, 0.75 * fa)])
			)
			draw_line(_emblem_center + Vector2(-half_w * 0.65, 0.0), _emblem_center + Vector2(half_w * 0.65, 0.0), Color(1.0, 0.98, 0.92, 0.85 * fa), 2.0 * _unit_scale, true)

		# Refined center-expanding hairline divider between FORGE & TECH & APP DEVELOPMENT
		if _time >= 1.62:
			var dk: float = 1.0 - pow(1.0 - clampf((_time - 1.62) / 0.50, 0.0, 1.0), 3.0)
			var hw: float = 295.0 * _unit_scale * dk
			var da: float = 0.75 * dk
			var l_pt := _divider_center - Vector2(hw, 0.0)
			var r_pt := _divider_center + Vector2(hw, 0.0)
			draw_line(l_pt, _divider_center, Color(1.0, 0.68, 0.24, da), 1.8 * _unit_scale, true)
			draw_line(_divider_center, r_pt, Color(0.28, 0.82, 1.0, da), 1.8 * _unit_scale, true)
			draw_circle(_divider_center, 2.6 * _unit_scale, Color(1.0, 0.96, 0.86, 0.90 * dk))
