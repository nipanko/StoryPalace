class_name ScoreCard
## "Share your score": a picture of a punch test result, saved as a PNG. It shows the palace name and the score,
## never memory titles, stories, pictures or room photos.

const SIZE := Vector2i(540, 675)   # laid out with the app's own sizes, then drawn at 2x: 1080 x 1350
const MAX_MARKS := 30


## data = {"name", "got", "total", "secs", "marks": Array[bool] in path order, "theme": room theme id}
static func open(owner: Control, data: Dictionary) -> void:
	var pop := PopupPanel.new()
	var root := UI.vbox(UI.S3)
	pop.add_child(root)
	root.add_child(UI.label("Share your score", "Display"))
	var frame := PanelContainer.new()
	frame.theme_type_variation = "Frame"
	var preview := TextureRect.new()
	preview.custom_minimum_size = Vector2(360, 450)
	preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	preview.accessibility_name = "%s: %d of %d remembered from memory in %s" % [clean_name(data.name), data.got, data.total, took(data.secs)]
	frame.add_child(preview)
	root.add_child(frame)
	var row := UI.hbox(UI.S3)
	var save := UI.button("Save picture", "download", "PrimaryButton")
	save.disabled = true   # until the picture is drawn
	var close := UI.button("Close")
	close.pressed.connect(pop.hide)
	row.add_child(save)
	row.add_child(close)
	root.add_child(row)
	pop.popup_hide.connect(pop.queue_free)
	UI.pop(pop, root)
	owner.add_child(pop)

	var vp := SubViewport.new()
	vp.size = SIZE * 2
	vp.size_2d_override = SIZE
	vp.size_2d_override_stretch = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.add_child(build(data))
	preview.add_child(vp)
	pop.popup_centered()
	UI.focus_later(close)
	if DisplayServer.get_name() == "headless":
		return   # nothing is drawn, so there is no picture to show or save
	# two frames for the layout to settle; process_frame keeps firing in low_processor_mode, frame_post_draw may not
	await owner.get_tree().process_frame
	if is_instance_valid(vp):
		await vp.get_tree().process_frame
	if not is_instance_valid(vp):
		return   # closed already
	RenderingServer.force_draw(false)
	var img := vp.get_texture().get_image()
	vp.queue_free()
	var small: Image = img.duplicate()
	small.generate_mipmaps()
	preview.texture = ImageTexture.create_from_image(small)
	save.disabled = false
	save.grab_focus()
	save.pressed.connect(func():
		pop.hide()   # the toast shows on the screen under it
		UI.file_dialog(owner, true, PackedStringArray(["*.png ; Picture"]), func(path): save_to(owner, img, path), file_name(data.name)))


static func save_to(owner: Control, img: Image, path: String) -> void:
	if path.get_extension().to_lower() != "png":
		path += ".png"
		if FileAccess.file_exists(path):   # the dialog only asked about the name as it was typed
			UI.toast(owner, "%s already exists. Choose another name." % path.get_file())
			return
	if img.save_png(path) != OK:
		UI.toast(owner, "Could not write that file. Try another folder.")
		return
	UI.toast(owner, "Saved as %s" % path.get_file())
	if DisplayServer.get_name() != "headless":
		OS.shell_show_in_file_manager(path)


## The card itself, always in the light palette. Colours are read while building, so the app's theme is back before anything draws.
static func build(data: Dictionary) -> Control:
	var was := UI.dark
	UI.set_dark(false)
	var card := Control.new()
	card.theme = UI.build_theme()
	card.layout_direction = Control.LAYOUT_DIRECTION_LTR
	card.size = SIZE
	card.add_child(UI.backdrop())
	var col := UI.vbox(UI.S3)
	var m := UI.margin(col, UI.S6, UI.S6, UI.S6, UI.S6)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(m)

	var head := UI.hbox(UI.S3)
	head.add_child(UI.logo(40))
	head.add_child(UI.label("StoryPalace", "Display"))
	col.add_child(head)

	var frame := PanelContainer.new()
	frame.theme_type_variation = "Pane"
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var room := Thumb.new()
	room.room = {"theme": data.theme}
	frame.add_child(room)
	col.add_child(frame)

	var title := UI.label(clean_name(data.name), "Display", true)
	title.text_direction = Control.TEXT_DIRECTION_AUTO
	title.max_lines_visible = 2
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	col.add_child(title)

	var result := UI.hbox(UI.S6)
	var text := "%d of %d" % [data.got, data.total]
	var score := UI.label(text, "Display")
	var wide := UI.font("black").get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 64).x
	score.add_theme_font_size_override(&"font_size", mini(64, int(64 * 290 / wide)))
	score.add_theme_stylebox_override(&"normal", UI.hard(UI.box(UI.MINT if data.got == data.total else UI.ACTION, UI.BORDER, UI.LINE, UI.RADIUS, Vector4(14, 4, 14, 6))))
	score.offset_transform_enabled = true
	score.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	score.offset_transform_rotation = deg_to_rad(-1.5)
	result.add_child(score)
	var side := UI.vbox(UI.S1)
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.add_child(UI.label("remembered from memory", "H2", true))
	side.add_child(UI.label("in " + took(data.secs), "H3"))
	result.add_child(side)
	col.add_child(result)

	if data.marks.size() > 0 and data.marks.size() <= MAX_MARKS:
		var punch := GridContainer.new()
		punch.columns = 15
		punch.add_theme_constant_override(&"h_separation", UI.S1)
		punch.add_theme_constant_override(&"v_separation", UI.S1)
		for ok in data.marks:
			var box := PanelContainer.new()
			box.add_theme_stylebox_override(&"panel", UI.box(UI.MINT if ok else UI.CORAL, UI.BORDER, UI.LINE, UI.RADIUS, Vector4(5, 5, 5, 5)))
			var mark := TextureRect.new()
			mark.texture = UI.icon_px("check" if ok else "x", 36, UI.ON_FILL)
			mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			mark.custom_minimum_size = Vector2(18, 18)
			box.add_child(mark)
			punch.add_child(box)
		col.add_child(punch)

	var foot := UI.vbox(UI.S1)
	foot.add_child(UI.label("Can you beat me?", "Display"))
	foot.add_child(UI.label("Free at storybookinteractive.com", "H2"))
	foot.add_child(UI.label("Built with 💖 by Storybook Interactive Private Limited", "Muted"))
	col.add_child(foot)
	UI.set_dark(was)
	return card


static func took(secs: int) -> String:
	secs = maxi(secs, 0)
	if secs >= 3600:
		return "%d h %d min" % [secs / 3600, secs / 60 % 60]
	return "%d min %d s" % [secs / 60, secs % 60] if secs >= 60 else "%d s" % secs


static func clean_name(name: String) -> String:
	var n := name.strip_escapes().strip_edges().left(120)
	return n if n != "" else "My palace"


## The prefix also keeps Windows' reserved names (CON, NUL) and leading dots out.
static func file_name(name: String) -> String:
	return ("StoryPalace - " + clean_name(name).left(60)).validate_filename().strip_edges() + ".png"
