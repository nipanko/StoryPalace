extends SceneTree
## Checks every data/ready_<id>.json that exists. Run: sh tests/run.sh res://tests/content.gd
## Set MISSING_OK=1 while the files are still being written.

const RESERVED := 0.07   # keep marker discs off the edges
const GAP := 0.13        # least distance between two markers, in room heights (a room is 1.6 wide, 1 high)
var bad := 0


func say(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	bad += 0 if ok else 1


func _initialize() -> void:
	await process_frame
	var art = load("res://scripts/scene_art.gd")
	var known := {}
	for g in load("res://scripts/emoji.gd").data():
		for e in g[1]:
			known[e[0]] = true
	for id in ["periodic", "light", "vocabulary"]:
		var path := "res://data/ready_%s.json" % id
		if not FileAccess.file_exists(path):
			if OS.get_environment("MISSING_OK") != "1":
				say(false, id + ": file is missing")
			continue
		var d = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not d is Dictionary:
			say(false, id + ": not valid JSON")
			continue
		var before := bad
		_check(id, d, art.THEMES, known)
		say(bad == before, id + " content is well formed")
	quit(1 if bad else 0)


func _need(ok: bool, what: String) -> void:
	if not ok:
		say(false, what)


func _check(id: String, d: Dictionary, themes: Dictionary, known: Dictionary) -> void:
	_need(d.name.length() <= 26, id + ": name over 26 letters")
	_need(d.tag.length() <= 24, id + ": tag over 24 letters")
	var icons := {}
	var titles := {}
	var used := {}
	var n := 0
	for r in d.rooms:
		_need(themes.has(r.theme) and not used.has(r.theme), "%s: theme %s unknown or used twice" % [id, r.theme])
		used[r.theme] = true
		_need(r.name.length() <= 26, "%s: room name too long: %s" % [id, r.name])
		_need(r.items.size() >= 2 and r.items.size() <= 5, "%s: %s needs 2 to 5 memories" % [id, r.name])
		for m in r.items:
			n += 1
			var at := "%s %d %s: " % [id, n, m.title]
			_need(known.has(m.icon), at + "icon is not in the app's emoji list: " + m.icon)
			_need(not icons.has(m.icon), at + "icon used twice " + m.icon)
			_need(not titles.has(m.title), at + "title used twice")
			icons[m.icon] = true
			titles[m.title] = true
			_need(m.title.length() >= 3 and m.title.length() <= 44, at + "title is %d letters (3 to 44)" % m.title.length())
			_need(m.story.length() >= 40 and m.story.length() <= 210, at + "story is %d letters (40 to 210)" % m.story.length())
			_need(m.x >= RESERVED and m.x <= 1 - RESERVED and m.y >= 0.14 and m.y <= 0.9, at + "marker too close to the edge")
			for o in r.items:
				if o != m:
					_need(Vector2((o.x - m.x) * 1.6, o.y - m.y).length() >= GAP, at + "marker overlaps " + o.title)
	_need(n >= 12 and n <= 20, "%s: %d memories (12 to 20)" % [id, n])
