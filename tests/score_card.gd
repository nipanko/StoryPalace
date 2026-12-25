extends SceneTree
## The "share your score" card: texts, file name, and a layout that holds for awkward results.
## Nothing is drawn headless, so pixels are not checked. Run: sh tests/run.sh res://tests/score_card.gd

var bad := 0
var card_script
var ui


func say(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	bad += 0 if ok else 1


func _data(over := {}) -> Dictionary:
	var d := {"name": "Class 10 Light", "got": 18, "total": 20, "secs": 185, "marks": [], "theme": "castle"}
	d.merge(over, true)
	if not over.has("marks"):
		for i in d.total:
			d.marks.append(i < d.got)
	return d


func _initialize() -> void:
	await process_frame
	card_script = load("res://scripts/score_card.gd")
	ui = load("res://scripts/ui.gd")
	_texts()
	var long := "An extremely long palace name that goes on and on ".repeat(8)
	var worst := {"got": 29, "total": 30, "secs": 360000}
	for c in [["a normal result", {}], ["an empty name", {"name": "  "}], ["a long name", {"name": long}],
			["a long word", {"name": "W".repeat(300)}], ["an emoji name", {"name": "👩‍🚀🏰💖".repeat(40)}],
			["a right-to-left name", {"name": "قصر الذاكرة الطويل جدا ".repeat(10)}], ["line breaks", {"name": "a\nb\n\n\nc\td"}],
			["total 0", {"got": 0, "total": 0}], ["total 1", {"got": 1, "total": 1}], ["got 0", {"got": 0}],
			["30 memories, long name, 100 hours", worst.merged({"name": long})], ["31 memories", {"got": 5, "total": 31}],
			["1000 memories", {"got": 1000, "total": 1000}], ["an unknown room", {"theme": "nowhere"}]]:
		await _layout(c[0], _data(c[1]))
	_themes()
	_privacy()
	await _popup()
	_saving()
	quit(1 if bad else 0)


func _texts() -> void:
	for t in [[-5, "0 s"], [0, "0 s"], [59, "59 s"], [60, "1 min 0 s"], [185, "3 min 5 s"], [3599, "59 min 59 s"], [3600, "1 h 0 min"], [7384, "2 h 3 min"]]:
		say(card_script.took(t[0]) == t[1], "%d seconds reads %s" % t)
	say(card_script.clean_name(" \n ") == "My palace", "an empty name gets a stand-in")
	say(card_script.file_name("Light") == "StoryPalace - Light.png", "plain file name")
	for n in ["", "CON", "..", "../../x", "a/b\\c:d*e?f\"g<h>i|j", "x\ny\tz", "é".repeat(300), "🏰 قصر"]:
		var f: String = card_script.file_name(n)
		say(f.is_valid_filename() and f.begins_with("StoryPalace - ") and f.ends_with(".png") and f.length() <= 80 and f == f.strip_escapes(), "safe file name: " + f)


func _labels(n: Node) -> Array:
	return n.find_children("*", "Label", true, false)


func _layout(what: String, d: Dictionary) -> void:
	var vp := SubViewport.new()
	vp.size = card_script.SIZE * 2
	vp.size_2d_override = card_script.SIZE
	vp.size_2d_override_stretch = true
	var card: Control = card_script.build(d)
	vp.add_child(card)
	root.add_child(vp)
	await process_frame
	await process_frame
	var area := Rect2(Vector2.ZERO, card_script.SIZE).grow(-16)   # what is left of the 24 margin after shadows and the tilt
	var out := []
	for c in card.find_children("*", "Control", true, false):
		if not c is ColorRect and not c is MarginContainer and not area.encloses(c.get_global_rect()):
			out.append("%s %s" % [c.get_class(), c.get_global_rect()])
	say(out.is_empty(), "%s: everything is on the card %s" % [what, out])
	var room: Control = _thumb(card)
	say(room.size.y >= 120, "%s: the room is %d high" % [what, room.size.y])
	var texts := _labels(card).map(func(l): return l.text)
	say(["StoryPalace", "Can you beat me?", "Free at storybookinteractive.com", "remembered from memory", "%d of %d" % [d.got, d.total],
		"Built with 💖 by Storybook Interactive Private Limited"].all(func(t): return t in texts), what + ": every line is there")
	var boxes := card.find_children("*", "GridContainer", true, false)
	say((boxes[0].get_child_count() if boxes else 0) == (d.total if d.total <= 30 else 0), what + ": one box per memory, none over 30")
	if what == "a normal result":
		say(is_equal_approx(vp.get_oversampling(), 2.0), "text is rasterised at 2x, not stretched")
	vp.free()


func _thumb(card: Control) -> Control:
	return card.find_children("*", "Control", true, false).filter(func(c): return c.get_script() == load("res://scripts/thumb.gd"))[0]


func _themes() -> void:
	ui.set_dark(true)
	var card: Control = card_script.build(_data())
	say(ui.dark and ui.TEXT == Color(ui.DARK.TEXT), "the app stays dark")
	say(card.get_child(0).color == Color(ui.LIGHT.BG) and card.theme.get_color("font_color", "Label") == Color(ui.LIGHT.TEXT), "the card is light in a dark app")
	card.free()
	ui.set_dark(false)


func _privacy() -> void:
	var card: Control = card_script.build(_data({"title": "SECRET", "story": "SECRET", "photo": "secret.png", "image": "secret.png"}))
	say(_thumb(card).room == {"theme": "castle"} and not _labels(card).any(func(l): return "SECRET" in l.text), "nothing but the score reaches the card")
	card.free()


func _popup() -> void:
	var owner := Control.new()
	root.add_child(owner)
	card_script.open(owner, _data())
	await process_frame
	var pop: Window = owner.get_child(0)
	say(pop.visible and pop.size.y <= 640, "the popup opens and fits the smallest window (%d high)" % pop.size.y)
	var close: Button = pop.find_children("*", "Button", true, false).filter(func(b): return b.text == "Close")[0]
	close.pressed.emit()
	await process_frame
	await process_frame
	say(owner.get_child_count() == 0, "closing it leaves nothing behind")
	owner.free()


func _saving() -> void:
	var owner := Control.new()
	root.add_child(owner)
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	var dir := OS.get_user_data_dir()
	card_script.save_to(owner, img, dir + "/one")
	card_script.save_to(owner, img, dir + "/two.PNG")
	say(FileAccess.file_exists(dir + "/one.png") and FileAccess.file_exists(dir + "/two.PNG"), "saves, adding .png only when it is missing")
	card_script.save_to(owner, img, dir + "/no/such/folder/x.png")
	say(_labels(owner).map(func(l): return l.text) == ["Saved as one.png", "Saved as two.PNG", "Could not write that file. Try another folder."], "says whether it was saved")
	owner.free()
