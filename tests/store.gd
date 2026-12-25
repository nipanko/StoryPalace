extends SceneTree
## Saving, importing and ready-made palaces against bad input. Run: sh tests/run.sh res://tests/store.gd

var bad := 0


func say(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	bad += 0 if ok else 1


func _initialize() -> void:
	await process_frame
	var store = root.get_node("Store")
	var file: String = OS.get_user_data_dir().path_join("x.palace")
	var write := func(palace: Dictionary, images: Variant):
		var f := FileAccess.open(file, FileAccess.WRITE)
		f.store_string(JSON.stringify({"format": "memory-palace", "version": 1, "palace": palace, "images": images}))
		f.close()

	write.call({"name": "Class 10: Light", "ready": "light", "rooms": []}, {})
	store.import_palace(file)
	var light: Dictionary = store.add_ready_made("light")
	say(store.count_items(light) == 18, "an imported palace with the same name does not replace the ready-made one")
	light.name = "My light notes"
	say(store.add_ready_made("light") == light, "a renamed copy is still found")
	store.duplicate_palace(light)
	say(store.add_ready_made("light") == light, "a duplicate is not taken for the original")
	store.delete_palace(light)
	say(store.count_items(store.add_ready_made("light")) == 18 and store.palaces[0].name == "Class 10: Light", "after a delete it comes back fresh")

	write.call({"name": "n".repeat(5000), "score": 5000, "rooms": []}, {})
	var p: Dictionary = store.import_palace(file)
	say(p.score == 100 and p.name.length() == 200, "an impossible score and a huge name are cut down")
	var n: int = store.palaces.size()
	for images in [null, 7, ["a.png"]]:
		write.call({"name": "x", "rooms": []}, images)
		store.import_palace(file)
	say(store.palaces.size() == n, "pictures of the wrong type are refused")
	say(store._normalize({"id": 7.0, "rooms": []}).id is String, "a number as an id becomes text")

	store.flush()
	var saves := [0]
	store.saved.connect(func(): saves[0] += 1)
	var blocked: String = "user://palaces/" + p.id + ".json.tmp"
	DirAccess.make_dir_absolute(blocked)   # a folder in the way makes the write fail
	store.mark_dirty(p)
	store.flush()
	say(saves[0] == 0 and store._dirty.has(p.id), "a failed save is not reported as saved")
	DirAccess.remove_absolute(blocked)
	store.flush()
	say(saves[0] == 1 and store._dirty.is_empty(), "and is saved once it can be")
	quit(1 if bad else 0)
