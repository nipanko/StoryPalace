extends SceneTree
## Ids must not repeat, even when thousands are made in one millisecond.

func _initialize() -> void:
	await process_frame
	var store = root.get_node("Store")
	var seen := {}
	for i in 20000:
		seen[store.new_id("m")] = true
	print("PASS 20,000 ids, none repeated" if seen.size() == 20000 else "FAIL %d ids repeated" % (20000 - seen.size()))
	quit(0 if seen.size() == 20000 else 1)
