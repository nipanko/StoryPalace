# Ready-made palace files
`data/ready_<id>.json`:
`{"name": "...", "tag": "...", "rooms": [{"name": "...", "theme": "kitchen", "items": [{"icon": "🫖", "title": "...", "story": "...", "x": 0.3, "y": 0.4}]}]}`
- Rooms and items are in walking order. x and y run 0..1 across the drawn room.
- Themes and what is really in each room: `THEMES` in `scripts/scene_art.gd` (`decor` = emoji, x, y, size), plus the code-drawn things: window (living, bedroom, kitchen, classroom), classroom blackboard, library shelves, hallway front door, castle banners and red carpet, kitchen counter, garden path, beach sea, rugs. A theme is used once per palace.
- **Every story happens at an object that is really at that spot**, and the marker sits on or beside it. See `scripts/sample.gd` for the voice: one or two short, vivid, slightly silly sentences that carry the fact.
- title = the thing to remember. story = the picture that makes it stick. icon = the picture's emoji, not a copy of the object already drawn there.
- Facts must be right. A sound-alike trick is a trick: never call it the word's origin. Nothing violent, crude or about real living people, brands or religions. Suits age 13 and up.
- Check: `sh tests/run.sh res://tests/content.gd`
