class_name ReadyMade
## Palaces that come with the app: data/ready_<id>.json holds the rooms and memories; build() makes the user's own copy.

const LIST := ["periodic", "light", "vocabulary"]


static func doc(id: String) -> Dictionary:
	return load("res://data/ready_%s.json" % id).data


static func build(id: String) -> Dictionary:
	var d := doc(id)
	var rooms := []
	for r in d.rooms:
		var room := Store.new_room(r.name, r.theme)
		for m in r.items:
			var it := Store.new_item(m.x, m.y)
			it.icon = m.icon
			it.title = m.title
			it.story = m.story
			room.items.append(it)
		rooms.append(room)
	return {
		"id": Store.new_id("p"), "name": d.name, "created": Time.get_unix_time_from_system(),
		"practiced": 0.0, "score": -1, "rooms": rooms, "ready": id,
	}
