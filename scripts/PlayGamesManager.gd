extends Node

## Google Play Games Services v2 bridge (Sign-In & Gamer Profile).
## Uses native Android plugin `NamelessPlayGames` (com.google.android.gms:play-services-games-v2).
## Safe no-op on Windows / Desktop / Editor.

signal sign_in_changed(signed_in: bool, display_name: String, player_id: String)
signal sign_in_failed(reason: String)

var is_signed_in: bool = false
var display_name: String = ""
var player_id: String = ""
var last_error: String = ""

var _plugin: Object = null


func _ready() -> void:
	if OS.get_name() == "Android" and Engine.has_singleton("NamelessPlayGames"):
		_plugin = Engine.get_singleton("NamelessPlayGames")
		if _plugin != null:
			if _plugin.has_signal("sign_in_result"):
				_plugin.connect("sign_in_result", _on_sign_in_result)
			if _plugin.has_signal("sign_in_error"):
				_plugin.connect("sign_in_error", _on_sign_in_error)
			call_deferred("check_sign_in")


func is_android_plugin_available() -> bool:
	return _plugin != null


func is_configured() -> bool:
	if _plugin == null:
		return false
	if _plugin.has_method("isConfigured"):
		return bool(_plugin.call("isConfigured"))
	return false


func check_sign_in() -> void:
	if _plugin != null and _plugin.has_method("checkSignIn"):
		_plugin.call("checkSignIn")


func sign_in() -> void:
	if _plugin == null:
		last_error = "Google Play Games is only available on Android builds."
		sign_in_failed.emit(last_error)
		return
	if not is_configured():
		last_error = "Play Games App ID not set in games_ids.xml yet."
		sign_in_failed.emit(last_error)
		return
	if _plugin.has_method("signIn"):
		_plugin.call("signIn")


func _on_sign_in_result(authenticated: bool, p_display_name: String, p_player_id: String) -> void:
	is_signed_in = authenticated
	display_name = p_display_name.strip_edges()
	player_id = p_player_id.strip_edges()
	if authenticated:
		last_error = ""
		if not display_name.is_empty():
			var clean_name: String = display_name.substr(0, 18)
			if ProfileManager.player_name != clean_name:
				ProfileManager.player_name = clean_name
				ProfileManager.save_profile()
	sign_in_changed.emit(is_signed_in, display_name, player_id)


func _on_sign_in_error(reason: String) -> void:
	last_error = reason
	sign_in_failed.emit(reason)
