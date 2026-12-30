class_name BakedData
extends Resource

@export var data: Variant = {}


static func load_variant(res_path: String) -> Variant:
	if ResourceLoader.exists(res_path):
		var bd := ResourceLoader.load(res_path)
		if bd != null:
			return bd.get("data")
	return null


static func load_dict(res_path: String) -> Dictionary:
	var v: Variant = load_variant(res_path)
	return v as Dictionary if v is Dictionary else {}


static func save_variant(res_path: String, val: Variant) -> bool:
	var dir_p: String = res_path.get_base_dir()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_p))
	var bd := new()
	bd.set("data", val)
	return ResourceSaver.save(bd, res_path) == OK
