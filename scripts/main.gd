extends Control
## App root: theme, screen scale, and switching between home, editor and the course run.

var _screen: Control
var _wipe: Control          # the old look, sliding off after a light/dark switch


func _ready() -> void:
	_fit_window()
	UI.on_theme_changed = _turn_theme   # a method, not a lambda: a lambda in a static var crashes on quit
	_apply_theme()
	if Array(OS.get_cmdline_user_args()).any(func(a): return a.begins_with("--shots=")):
		add_child(load("res://scripts/shots.gd").new())


## Godot does not scale UI with the OS display setting on Windows, so match it ourselves.
func _fit_window() -> void:
	var w := get_window()
	var screen := w.current_screen
	var scale := DisplayServer.screen_get_scale(screen) if OS.get_name() == "macOS" else DisplayServer.screen_get_dpi(screen) / 96.0
	scale = clampf(snappedf(scale, 0.25), 1.0, 3.0)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--scale="):
			scale = a.trim_prefix("--scale=").to_float()
	w.content_scale_factor = scale
	w.min_size = Vector2i(Vector2(1024, 680) * scale)
	w.title = "StoryPalace"
	if "--windowed" not in OS.get_cmdline_user_args():
		w.mode = Window.MODE_MAXIMIZED


## Light or dark: the saved choice, or the system setting when none was made.
func _apply_theme() -> void:
	var d = Store.settings.get("dark")
	UI.set_dark(d if d is bool else DisplayServer.is_dark_mode())
	PalaceWorld._tex.clear()
	get_tree().root.theme = UI.build_theme()
	RenderingServer.set_default_clear_color(UI.BG)
	for c in get_children():
		if c is Tour:   # started while the switch was sliding; the new screen would cover it
			c.queue_free()
	if _screen is PalaceScreen:
		open_palace(_screen.palace, _screen.room, _screen.selected_id)
	else:
		show_home()


func _turn_theme() -> void:
	_start_wipe()
	_apply_theme()


## The old theme is pulled off the new one like a sheet of paper.
func _start_wipe() -> void:
	if UI.still() or DisplayServer.get_name() == "headless":
		return
	if _wipe:
		_wipe.queue_free()
	_wipe = Control.new()
	_wipe.clip_contents = true
	_wipe.size = size
	var old := TextureRect.new()
	old.texture = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	old.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	old.size = size
	_wipe.add_child(old)
	var edge := ColorRect.new()
	edge.color = UI.ACTION
	edge.size = Vector2(10, size.y)
	_wipe.add_child(edge)
	add_child(_wipe)
	var w := _wipe
	var tw := w.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tw.tween_method(func(x: float): w.size.x = x; edge.position.x = x - 10, size.x, 0.0, 0.45)
	tw.tween_callback(func():
		w.queue_free()
		if _wipe == w:
			_wipe = null)


func _swap(s: Control) -> void:
	if _screen:
		_screen.queue_free()
	_screen = s
	add_child(s)
	if _wipe:
		move_child(_wipe, -1)
	else:
		UI.fade_in(s)


func show_home() -> void:
	Store.flush()
	var h := Home.new()
	h.open_requested.connect(open_palace)
	_swap(h)


func open_palace(p: Dictionary, room := {}, selected := "") -> void:
	var s := PalaceScreen.new()
	s.setup(p)
	if not room.is_empty():
		s.room = room
		s.selected_id = selected
	s.back_requested.connect(show_home)
	s.run_requested.connect(func(mode): _run(s, p, mode))
	_swap(s)


func _run(editor: PalaceScreen, p: Dictionary, mode: String) -> void:
	if Store.count_items(p) == 0:
		UI.toast(editor, "Add a control first: click anywhere on the map.")
		return
	var t := Tour.new()
	t.setup(p, mode, Store.settings.get("view", "2d"), editor.room)
	editor.visible = false   # its 3D view and shortcuts stay idle under the run
	t.closed.connect(func():
		t.queue_free()
		if is_instance_valid(editor):
			editor.visible = true
			editor._redraw_view()
			editor._refresh_all())
	add_child(t)
