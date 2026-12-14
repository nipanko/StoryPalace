class_name UI
## The design system: neo-brutalist tokens (flat colour, thick ink outlines, hard offset shadows),
## one type scale (Inter), the app Theme, panels, and widget factories. Screens use these and nothing ad hoc.

# ---------- colour tokens ----------
const ON_FILL := Color("#14121C")             # text and icons on the bright fills, in both themes
const LIGHT := {"TEXT": "#14121C", "MUTED": "#4A4658", "SUBTLE": "#696479", "BG": "#E3DEFF", "SURFACE": "#FFFFFF", "SUNKEN": "#C9C1F5",
	"HOVER": "#F0EDFF", "BORDER": "#14121C", "SHADOW": "#14121C", "ACCENT": "#4F46E5", "ACCENT_TINT": "#DDD9FF",
	"ACTION": "#FFD22E", "ACTION_HOVER": "#FFE06B", "PINK": "#FF9BC8", "MINT": "#7FE3B0", "SKY": "#8FD3FF", "CORAL": "#FF9A8B",
	"SUCCESS": "#1F7A4D", "DANGER": "#B3261E", "FOCUS": "#4F46E5"}
const DARK := {"TEXT": "#F6F3FF", "MUTED": "#BDB6D2", "SUBTLE": "#9A92B3", "BG": "#17132A", "SURFACE": "#241E3D", "SUNKEN": "#0E0B1B",
	"HOVER": "#352D57", "BORDER": "#F6F3FF", "SHADOW": "#6357E8", "ACCENT": "#5F54EE", "ACCENT_TINT": "#3A3170",
	"ACTION": "#FFD22E", "ACTION_HOVER": "#FFE06B", "PINK": "#FF8ABF", "MINT": "#6EDDA4", "SKY": "#7CC8FA", "CORAL": "#FF8D7D",
	"SUCCESS": "#1F7A4D", "DANGER": "#FF8D7D", "FOCUS": "#FFD22E"}

static var TEXT := Color(LIGHT.TEXT)
static var MUTED := Color(LIGHT.MUTED)         # secondary text
static var SUBTLE := Color(LIGHT.SUBTLE)       # captions, placeholders, disabled
static var BG := Color(LIGHT.BG)               # app background
static var SURFACE := Color(LIGHT.SURFACE)     # panels, cards, inputs
static var SUNKEN := Color(LIGHT.SUNKEN)       # canvas wells, tracks
static var HOVER := Color(LIGHT.HOVER)
static var BORDER := Color(LIGHT.BORDER)       # every outline and rule
static var SHADOW := Color(LIGHT.SHADOW)       # every hard shadow
static var ACCENT := Color(LIGHT.ACCENT)       # the path, number tags, checked controls; text on it is white
static var ACCENT_TINT := Color(LIGHT.ACCENT_TINT)   # the selected row
static var ACTION := Color(LIGHT.ACTION)       # the one primary action on a screen
static var ACTION_HOVER := Color(LIGHT.ACTION_HOVER)
static var PINK := Color(LIGHT.PINK)           # header fills, one per kind of panel
static var MINT := Color(LIGHT.MINT)
static var SKY := Color(LIGHT.SKY)
static var CORAL := Color(LIGHT.CORAL)
static var SUCCESS := Color(LIGHT.SUCCESS)
static var DANGER := Color(LIGHT.DANGER)
static var FOCUS := Color(LIGHT.FOCUS)

static var dark := false
static var on_theme_changed := Callable()


## Switches every colour token between the light and dark palettes.
static func set_dark(d: bool) -> void:
	dark = d
	var p: Dictionary = DARK if d else LIGHT
	TEXT = Color(p.TEXT); MUTED = Color(p.MUTED); SUBTLE = Color(p.SUBTLE); BG = Color(p.BG)
	SURFACE = Color(p.SURFACE); SUNKEN = Color(p.SUNKEN); HOVER = Color(p.HOVER)
	BORDER = Color(p.BORDER); SHADOW = Color(p.SHADOW)
	ACCENT = Color(p.ACCENT); ACCENT_TINT = Color(p.ACCENT_TINT)
	ACTION = Color(p.ACTION); ACTION_HOVER = Color(p.ACTION_HOVER)
	PINK = Color(p.PINK); MINT = Color(p.MINT); SKY = Color(p.SKY); CORAL = Color(p.CORAL)
	SUCCESS = Color(p.SUCCESS); DANGER = Color(p.DANGER); FOCUS = Color(p.FOCUS)


## Flips the theme, remembers the choice and asks the app to rebuild the screen.
static func toggle_dark() -> void:
	Store.settings.dark = not dark
	Store.save_settings()
	if on_theme_changed.is_valid():
		on_theme_changed.call()


## Adds the display settings to a "More" menu: light, dark or the system's choice, and animations.
static func add_display_items(menu: PopupMenu) -> void:
	menu.add_radio_check_item("Light", 100)
	menu.add_radio_check_item("Dark", 101)
	menu.add_radio_check_item("Match system", 102)
	menu.add_separator()
	menu.add_check_item("Animations", 103)
	var sync := func():
		var d = Store.settings.get("dark")
		menu.set_item_checked(menu.get_item_index(100), d is bool and not d)
		menu.set_item_checked(menu.get_item_index(101), d is bool and d)
		menu.set_item_checked(menu.get_item_index(102), not d is bool)
		menu.set_item_checked(menu.get_item_index(103), not still())
	menu.about_to_popup.connect(sync)
	menu.id_pressed.connect(func(id):
		if id < 100:
			return
		if id == 103:
			Store.settings.motion = still()
			Store.save_settings()
			return
		if id == 102:
			Store.settings.erase("dark")
		else:
			Store.settings.dark = id == 101
		Store.save_settings()
		on_theme_changed.call())


static func theme_button() -> Button:
	return ThemeSwitch.new()


# ---------- metrics ----------
const S1 := 4
const S2 := 8
const S3 := 12
const S4 := 16
const S6 := 24
const S8 := 32
const LINE := 2                          # every outline
const RADIUS := 4                        # every corner
const DROP := 4                          # hard shadow under panels, cards and popups
const DROP_BTN := 3                      # hard shadow under buttons
const BAR_H := 60                        # toolbar height
const HEAD_H := 42                       # panel header height
const FAST := 0.1                        # motion: state changes
const BASE := 0.24                       # motion: surfaces appearing

static var _fonts := {}
static var _icons := {}
static var _icon_svg: Dictionary


## Inter at a named weight, regular 400 to black 900.
static func font(name: String) -> Font:
	if not _fonts.has(name):
		var base: FontFile = load("res://fonts/Inter.ttf")
		var fb: Array[Font] = [SceneArt.font()]  # colour emoji inside any text
		base.fallbacks = fb
		var v := FontVariation.new()
		v.base_font = base
		var wght: int = {"regular": 400, "medium": 500, "semibold": 600, "bold": 700, "heavy": 800, "black": 900}.get(name, 400)
		v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): wght}
		_fonts[name] = v
	return _fonts[name]


## Lucide icon rendered white at 2x so it stays sharp; tint it with modulate or theme icon colours.
static func icon(name: String) -> Texture2D:
	if not _icons.has(name):
		if _icon_svg.is_empty():
			_icon_svg = load("res://data/icons.json").data
		var img := Image.new()
		img.load_svg_from_string(_icon_svg.get(name, _icon_svg["x"]), 2.0)
		_icons[name] = ImageTexture.create_from_image(img)
	return _icons[name]


## A pre-tinted icon at an exact pixel size, for places the theme cannot tint (input adornments).
static func icon_px(name: String, px: int, color: Color) -> Texture2D:
	var key := "%s@%d#%s" % [name, px, color.to_html(false)]
	if not _icons.has(key):
		icon(name)  # loads the SVG table
		var svg: String = _icon_svg.get(name, _icon_svg["x"])
		_icons[key] = _svg_tex_scaled(svg.replace("#ffffff", "#" + color.to_html(false)), px / 24.0)
	return _icons[key]


static func _svg_tex_scaled(svg: String, scale: float) -> Texture2D:
	var img := Image.new()
	img.load_svg_from_string(svg, scale)
	return ImageTexture.create_from_image(img)


static func _svg_tex(svg: String) -> Texture2D:
	var img := Image.new()
	img.load_svg_from_string(svg, 1.0)
	return ImageTexture.create_from_image(img)


static func box(bg: Color, border := Color.TRANSPARENT, bw := 0, radius := RADIUS, pad := Vector4(12, 7, 12, 7)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad.x
	s.content_margin_top = pad.y
	s.content_margin_right = pad.z
	s.content_margin_bottom = pad.w
	s.anti_aliasing = true
	return s


## The hard shadow: a solid offset copy of the shape, never a blur.
static func hard(s: StyleBoxFlat, drop := DROP) -> StyleBoxFlat:
	s.shadow_color = SHADOW
	s.shadow_size = 1   # 0 would not draw at all
	s.shadow_offset = Vector2(drop, drop)
	return s


static func build_theme() -> Theme:
	var t := Theme.new()
	t.default_font = font("regular")
	t.default_font_size = 14

	# Buttons
	_button(t, "Button", SURFACE, HOVER, ACCENT_TINT, BORDER, TEXT, TEXT)
	_button(t, "PrimaryButton", ACTION, ACTION_HOVER, ACTION, BORDER, ON_FILL, ON_FILL)
	_button(t, "FlatButton", Color.TRANSPARENT, ACTION, ACTION, Color.TRANSPARENT, TEXT, ON_FILL)
	_button(t, "DangerButton", Color.TRANSPARENT, CORAL, CORAL, Color.TRANSPARENT, DANGER, ON_FILL)
	_button(t, "IconButton", Color.TRANSPARENT, ACTION, ACTION, Color.TRANSPARENT, TEXT, ON_FILL)
	_button(t, "HeadButton", Color.TRANSPARENT, Color.WHITE, Color.WHITE, Color.TRANSPARENT, ON_FILL, ON_FILL)  # on a coloured header
	_button(t, "SegButton", SURFACE, HOVER, ACCENT, Color.TRANSPARENT, TEXT, TEXT)
	for ty in ["PrimaryButton", "FlatButton", "DangerButton", "IconButton", "HeadButton", "SegButton"]:
		t.set_type_variation(ty, "Button")
	for ty in ["Button", "PrimaryButton", "FlatButton", "DangerButton", "SegButton"]:
		t.set_font(&"font", ty, font("bold"))
		t.set_font_size(&"font_size", ty, 14)
		t.set_constant(&"h_separation", ty, 6)
		t.set_constant(&"icon_max_width", ty, 16)
	for ty in ["IconButton", "HeadButton"]:
		for st in ["normal", "hover", "pressed", "disabled"]:
			t.get_stylebox(st, ty).set_content_margin_all(6)
		t.set_constant(&"icon_max_width", ty, 18)

	# Segmented control: one outlined strip, the pressed segment is filled
	for st in ["normal", "hover", "pressed"]:
		var sb := box(t.get_stylebox(st, "SegButton").bg_color, Color.TRANSPARENT, 0, RADIUS - LINE, Vector4(12, 6, 12, 6))
		t.set_stylebox(st, "SegButton", sb)
	t.set_stylebox(&"hover_pressed", "SegButton", t.get_stylebox(&"pressed", "SegButton"))
	for c in ["font_pressed_color", "font_hover_pressed_color", "icon_pressed_color", "icon_hover_pressed_color"]:
		t.set_color(c, "SegButton", Color.WHITE)
	t.set_font_size(&"font_size", "SegButton", 13)
	t.set_constant(&"icon_max_width", "SegButton", 14)

	# Type scale: 11 / 13 / 14 / 17 / 28 / 36
	t.set_color(&"font_color", "Label", TEXT)
	for v in [["Hero", "black", 36, TEXT], ["Display", "black", 28, TEXT], ["H2", "heavy", 17, TEXT], ["H3", "bold", 14, TEXT],
			["Body", "regular", 15, TEXT], ["Muted", "medium", 13, MUTED], ["Caps", "heavy", 11, TEXT], ["BarTitle", "heavy", 14, TEXT]]:
		t.set_type_variation(v[0], "Label")
		t.set_font(&"font", v[0], font(v[1]))
		t.set_font_size(&"font_size", v[0], v[2])
		t.set_color(&"font_color", v[0], v[3])
	t.set_constant(&"line_spacing", "Body", 5)
	t.set_constant(&"line_spacing", "Muted", 4)
	t.set_constant(&"line_spacing", "Display", 0)

	# Inputs
	for ty in ["LineEdit", "TextEdit"]:
		t.set_stylebox(&"normal", ty, box(SURFACE, BORDER, LINE, RADIUS, Vector4(10, 7, 10, 7)))
		t.set_stylebox(&"focus", ty, box(Color.TRANSPARENT, FOCUS, 4, RADIUS, Vector4(10, 7, 10, 7)))
		t.set_stylebox(&"read_only", ty, box(HOVER, BORDER, LINE, RADIUS, Vector4(10, 7, 10, 7)))
		t.set_color(&"font_color", ty, TEXT)
		t.set_color(&"font_placeholder_color", ty, SUBTLE)
		t.set_color(&"caret_color", ty, TEXT)
		t.set_color(&"selection_color", ty, Color(ACCENT, 0.35))
		t.set_color(&"clear_button_color", ty, SUBTLE)
		t.set_font_size(&"font_size", ty, 14)
	t.set_constant(&"line_spacing", "TextEdit", 5)
	t.set_type_variation("TitleEdit", "LineEdit")
	t.set_stylebox(&"normal", "TitleEdit", box(Color.TRANSPARENT, Color.TRANSPARENT, 0, RADIUS, Vector4(6, 4, 6, 4)))
	t.set_stylebox(&"focus", "TitleEdit", box(SURFACE, FOCUS, 3, RADIUS, Vector4(6, 4, 6, 4)))
	t.set_font(&"font", "TitleEdit", font("heavy"))
	t.set_font_size(&"font_size", "TitleEdit", 17)

	# Surfaces
	t.set_stylebox(&"panel", "Panel", box(SURFACE))
	t.set_stylebox(&"panel", "PanelContainer", box(Color.TRANSPARENT, Color.TRANSPARENT, 0, 0, Vector4.ZERO))
	t.set_type_variation("Pane", "PanelContainer")
	t.set_stylebox(&"panel", "Pane", hard(box(SURFACE, BORDER, LINE, RADIUS, Vector4(LINE, LINE, LINE, LINE))))
	t.set_type_variation("Frame", "PanelContainer")
	t.set_stylebox(&"panel", "Frame", box(SUNKEN, BORDER, LINE, RADIUS, Vector4(LINE, LINE, LINE, LINE)))
	t.set_stylebox(&"panel", "PopupPanel", hard(box(SURFACE, BORDER, LINE, RADIUS, Vector4(S4, S4, S4, S4))))
	t.set_stylebox(&"panel", "PopupMenu", hard(box(SURFACE, BORDER, LINE, RADIUS, Vector4(4, 4, 4, 4))))
	t.set_stylebox(&"hover", "PopupMenu", box(ACTION, Color.TRANSPARENT, 0, 2))
	t.set_stylebox(&"separator", "PopupMenu", _rule())
	t.set_color(&"font_color", "PopupMenu", TEXT)
	t.set_color(&"font_hover_color", "PopupMenu", ON_FILL)
	t.set_color(&"font_disabled_color", "PopupMenu", SUBTLE)
	t.set_font(&"font", "PopupMenu", font("semibold"))
	t.set_font_size(&"font_size", "PopupMenu", 14)
	t.set_constant(&"v_separation", "PopupMenu", 8)
	t.set_constant(&"item_start_padding", "PopupMenu", 10)
	t.set_constant(&"item_end_padding", "PopupMenu", 16)
	t.set_stylebox(&"panel", "TooltipPanel", box(ON_FILL, BORDER, LINE, RADIUS, Vector4(10, 6, 10, 6)))
	t.set_color(&"font_color", "TooltipLabel", Color.WHITE)
	t.set_font_size(&"font_size", "TooltipLabel", 12)

	# Dialog windows (rename, confirm)
	var frame := hard(box(SURFACE, BORDER, LINE, RADIUS, Vector4.ZERO))
	frame.expand_margin_left = 8
	frame.expand_margin_right = 8
	frame.expand_margin_bottom = 8
	frame.expand_margin_top = 42
	t.set_stylebox(&"embedded_border", "Window", frame)
	t.set_stylebox(&"embedded_unfocused_border", "Window", frame)
	t.set_font(&"title_font", "Window", font("heavy"))
	t.set_font_size(&"title_font_size", "Window", 15)
	t.set_color(&"title_color", "Window", TEXT)
	t.set_constant(&"title_height", "Window", 34)
	var x := '<svg xmlns="http://www.w3.org/2000/svg" width="20" height="20"><path d="M6 6l8 8M14 6l-8 8" stroke="#%s" stroke-width="2.4" stroke-linecap="round"/></svg>' % TEXT.to_html(false)
	t.set_icon(&"close", "Window", _svg_tex(x))
	t.set_icon(&"close_pressed", "Window", _svg_tex(x))
	t.set_stylebox(&"panel", "AcceptDialog", box(SURFACE, Color.TRANSPARENT, 0, 0, Vector4(S4, S3, S4, S4)))

	# Scrollbars
	for ty in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox(&"scroll", ty, box(Color.TRANSPARENT, Color.TRANSPARENT, 0, 4, Vector4(3, 3, 3, 3)))
		t.set_stylebox(&"grabber", ty, box(BORDER, Color.TRANSPARENT, 0, 4, Vector4(3, 3, 3, 3)))
		t.set_stylebox(&"grabber_highlight", ty, box(ACCENT, Color.TRANSPARENT, 0, 4, Vector4(3, 3, 3, 3)))
		t.set_stylebox(&"grabber_pressed", ty, box(ACCENT, Color.TRANSPARENT, 0, 4, Vector4(3, 3, 3, 3)))

	# Check boxes
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		t.set_color(c, "CheckBox", TEXT)
	for st in ["normal", "pressed", "hover", "hover_pressed"]:
		t.set_stylebox(st, "CheckBox", box(HOVER if st.begins_with("hover") else Color.TRANSPARENT, Color.TRANSPARENT, 0, RADIUS, Vector4(6, 4, 6, 4)))
	t.set_stylebox(&"focus", "CheckBox", _focus())
	var off := '<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18"><rect x="1.5" y="1.5" width="15" height="15" rx="3" fill="#%s" stroke="#%s" stroke-width="2"/></svg>' % [SURFACE.to_html(false), BORDER.to_html(false)]
	var on := '<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18"><rect x="1.5" y="1.5" width="15" height="15" rx="3" fill="#%s" stroke="#%s" stroke-width="2"/><path d="M5 9.3l2.7 2.7 5.3-6" fill="none" stroke="#fff" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg>' % [ACCENT.to_html(false), BORDER.to_html(false)]
	t.set_icon(&"unchecked", "CheckBox", _svg_tex(off))
	t.set_icon(&"checked", "CheckBox", _svg_tex(on))
	t.set_constant(&"h_separation", "CheckBox", 8)
	var dot := '<svg xmlns="http://www.w3.org/2000/svg" width="18" height="18"><circle cx="9" cy="9" r="7" fill="#%s" stroke="#%s" stroke-width="2"/><circle cx="9" cy="9" r="3" fill="#%s"/></svg>'
	var line := BORDER.to_html(false)
	t.set_icon(&"unchecked", "PopupMenu", _svg_tex(off))
	t.set_icon(&"checked", "PopupMenu", _svg_tex(on))
	t.set_icon(&"radio_unchecked", "PopupMenu", _svg_tex(dot % [SURFACE.to_html(false), line, SURFACE.to_html(false)]))
	t.set_icon(&"radio_checked", "PopupMenu", _svg_tex(dot % [ACCENT.to_html(false), line, "ffffff"]))
	t.set_constant(&"h_separation", "PopupMenu", 10)
	return t


static func _focus() -> StyleBoxFlat:
	var s := box(Color.TRANSPARENT, FOCUS, 3, RADIUS + 3)
	s.draw_center = false
	s.set_expand_margin_all(4)
	return s


static func _rule() -> StyleBoxLine:
	var l := StyleBoxLine.new()
	l.color = BORDER
	l.thickness = LINE
	return l


## `border` transparent means a quiet button: its outline only shows on hover.
static func _button(t: Theme, ty: String, bg: Color, hover: Color, press: Color, border: Color, fg: Color, hover_fg: Color) -> void:
	t.set_stylebox(&"normal", ty, box(bg, border, LINE))
	t.set_stylebox(&"hover", ty, box(hover, BORDER, LINE))
	t.set_stylebox(&"pressed", ty, box(press, BORDER, LINE))
	t.set_stylebox(&"disabled", ty, box(Color.TRANSPARENT, SUBTLE if border.a > 0 else Color.TRANSPARENT, LINE))
	t.set_stylebox(&"focus", ty, _focus())
	for part in ["font", "icon"]:
		for c in ["normal_color" if part == "icon" else "color", "focus_color"]:
			t.set_color("%s_%s" % [part, c], ty, fg)
		for c in ["hover_color", "pressed_color", "hover_pressed_color"]:
			t.set_color("%s_%s" % [part, c], ty, hover_fg)
		t.set_color(part + "_disabled_color", ty, SUBTLE)


# ---------- structure ----------

## A panel: outlined surface with a flat coloured header (title + actions) and a body.
## Returns {root, bar, body}. Add HeadButtons to `bar`; put content in `body`.
static func panel(title: String, fill: Color, body_pad := 0) -> Dictionary:
	var w := PanelContainer.new()
	w.theme_type_variation = "Pane"
	var col := VBoxContainer.new()
	col.add_theme_constant_override(&"separation", 0)
	w.add_child(col)
	var head := PanelContainer.new()
	var sb := box(fill, BORDER, 0, 0, Vector4(S3, 0, S1 + 2, 0))
	sb.corner_radius_top_left = RADIUS - LINE
	sb.corner_radius_top_right = RADIUS - LINE
	sb.border_width_bottom = LINE
	head.add_theme_stylebox_override(&"panel", sb)
	head.custom_minimum_size.y = HEAD_H
	var row := hbox(S1)
	var l := label(title, "BarTitle")
	l.add_theme_color_override(&"font_color", ON_FILL)
	l.name = "Title"
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	head.add_child(row)
	col.add_child(head)
	var body := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		body.add_theme_constant_override("margin_" + side, body_pad)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(body)
	return {"root": w, "bar": row, "body": body}


## A full-width bar (toolbar or status bar) with a rule on one edge.
static func bar(height: int, line_top := false) -> Dictionary:
	var p := PanelContainer.new()
	var sb := box(SURFACE, BORDER, 0, 0, Vector4(S3, 0, S3, 0))
	if line_top:
		sb.border_width_top = LINE
	else:
		sb.border_width_bottom = LINE
	p.add_theme_stylebox_override(&"panel", sb)
	p.custom_minimum_size.y = height
	var row := hbox(S2)
	p.add_child(row)
	return {"root": p, "row": row}


static func backdrop() -> ColorRect:
	var c := ColorRect.new()
	c.color = BG
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


## A small outlined status tag: neutral, accent, success or danger.
static func badge(text: String, tone := "neutral") -> PanelContainer:
	var tones := {"neutral": SURFACE, "accent": ACTION, "success": MINT, "danger": CORAL}
	var p := PanelContainer.new()
	p.add_theme_stylebox_override(&"panel", box(tones[tone], BORDER, LINE, RADIUS, Vector4(8, 2, 8, 2)))
	p.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	p.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var l := label(text)
	l.add_theme_font_override(&"font", font("bold"))
	l.add_theme_font_size_override(&"font_size", 12)
	l.add_theme_color_override(&"font_color", TEXT if tone == "neutral" else ON_FILL)
	p.add_child(l)
	return p


## The numbered tag every memory carries, in lists and on cards.
static func number_tag(num: int) -> Label:
	var l := label(str(num))
	l.add_theme_font_override(&"font", font("heavy"))
	l.add_theme_font_size_override(&"font_size", 12)
	l.add_theme_color_override(&"font_color", Color.WHITE)
	l.add_theme_stylebox_override(&"normal", box(ACCENT, BORDER, LINE, RADIUS, Vector4(6, 2, 6, 2)))
	l.custom_minimum_size = Vector2(26, 26)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l


## Keyboard hints drawn as keycaps: [["Space", "show the answer"], ["Esc", "stop"]].
static func keys(list: Array) -> HFlowContainer:
	var row := HFlowContainer.new()
	row.add_theme_constant_override(&"h_separation", S3)
	row.add_theme_constant_override(&"v_separation", S2)
	for k in list:
		var pair := hbox(6)
		var cap := label(k[0])
		cap.add_theme_font_override(&"font", font("bold"))
		cap.add_theme_font_size_override(&"font_size", 11)
		var sb := box(SURFACE, BORDER, LINE, RADIUS, Vector4(6, 2, 6, 2))
		sb.border_width_bottom = LINE * 2
		cap.add_theme_stylebox_override(&"normal", sb)
		pair.add_child(cap)
		pair.add_child(label(k[1], "Muted"))
		row.add_child(pair)
	return row


static func logo(size: int) -> TextureRect:
	var r := TextureRect.new()
	r.texture = load("res://icon.svg")
	r.custom_minimum_size = Vector2(size, size)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return r


# ---------- motion ----------

## True when animation is off: the user's choice in the app, or else the system's "reduce motion" setting.
static func still() -> bool:
	var m = Store.settings.get("motion")
	return not m if m is bool else DisplayServer.accessibility_should_reduce_animation() == 1


## Surfaces slam in: up from below with a small overshoot. Works inside containers.
static func appear(c: Control, delay := 0.0) -> void:
	if still():
		return
	c.modulate.a = 0.0
	c.offset_transform_enabled = true
	c.offset_transform_pivot_ratio = Vector2(0.5, 0.5)
	c.offset_transform_position = Vector2(0, 28)
	c.offset_transform_scale = Vector2(0.96, 0.96)
	var tw := c.create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "modulate:a", 1.0, FAST).set_delay(delay)
	tw.tween_property(c, "offset_transform_position", Vector2.ZERO, BASE).set_delay(delay)
	tw.tween_property(c, "offset_transform_scale", Vector2.ONE, BASE).set_delay(delay)


## A stamp: lands big, then settles. For results and answers.
static func stamp(c: Control) -> void:
	if still():
		return
	c.offset_transform_enabled = true
	c.offset_transform_pivot_ratio = Vector2(0, 0.5)
	c.offset_transform_scale = Vector2(1.25, 1.25)
	c.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(c, "offset_transform_scale", Vector2.ONE, BASE)


static func fade_in(c: Control) -> void:
	if still():
		return
	c.modulate.a = 0.0
	c.create_tween().tween_property(c, "modulate:a", 1.0, FAST)


## Popups open with the same slam as cards.
static func pop(w: Window, content: Control) -> void:
	w.about_to_popup.connect(func(): appear(content))


## The physical button: it lifts on hover and is pushed flat onto its own hard shadow when pressed.
## Added as a child, it draws the shadow behind the button and moves the whole button, content included.
class Lift extends Control:
	var drop := 3.0
	var _t := 0.0            # how far the button has moved toward its shadow
	var _b: BaseButton
	var _tw: Tween

	func _init(d: float) -> void:
		drop = d
		show_behind_parent = true
		mouse_filter = MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(PRESET_FULL_RECT)

	func _ready() -> void:
		_b = get_parent()
		_b.mouse_entered.connect(_to.bind(-2.0))
		_b.mouse_exited.connect(_to.bind(0.0))
		_b.button_down.connect(_to.bind(drop))
		_b.button_up.connect(func(): _to(-2.0 if _b.is_hovered() else 0.0))
		_b.draw.connect(queue_redraw)

	func _to(t: float) -> void:
		if _b.disabled or not is_inside_tree():
			return
		if _tw:
			_tw.kill()
		_b.offset_transform_enabled = true
		_tw = create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC if t > 0 else Tween.TRANS_BACK)
		_tw.tween_method(_set_t, _t, t, 0.0 if UI.still() else (0.05 if t > 0 else UI.FAST * 1.6))

	func _set_t(t: float) -> void:
		_t = t
		_b.offset_transform_position = Vector2(t, t)
		queue_redraw()

	func _draw() -> void:
		var d := drop - _t
		if _b.disabled or d < 0.5:
			return
		draw_style_box(UI.box(UI.SHADOW), Rect2(Vector2(d, d), size))


## Light/dark as a real switch: a sun or moon knob that slides across before the theme turns over.
class ThemeSwitch extends Button:
	var _x := 0.0

	func _init() -> void:
		theme_type_variation = "IconButton"
		custom_minimum_size = Vector2(60, 32)
		size_flags_vertical = Control.SIZE_SHRINK_CENTER
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tooltip_text = "Switch to light mode" if UI.dark else "Switch to dark mode"
		accessibility_name = tooltip_text
		for st in ["normal", "hover", "pressed"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		_x = 1.0 if UI.dark else 0.0
		pressed.connect(_flip)

	func _flip() -> void:
		disabled = true   # one flip at a time: the screen is rebuilt when it lands
		var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float): _x = v; queue_redraw(), _x, 1.0 - _x, 0.0 if UI.still() else 0.16)
		tw.tween_callback(UI.toggle_dark)

	func _draw() -> void:
		var r := Rect2(Vector2(0, 1), Vector2(60, 30))
		draw_style_box(UI.box(UI.SKY.lerp(UI.ACCENT, _x), UI.BORDER, UI.LINE), r)
		var k := Rect2(lerpf(0.0, 30.0, _x), 1, 30, 30)
		draw_style_box(UI.box(UI.ACTION_HOVER if is_hovered() else UI.ACTION, UI.BORDER, UI.LINE), k)
		draw_texture_rect(UI.icon_px("moon" if _x > 0.5 else "sun", 16, UI.ON_FILL), Rect2(k.get_center() - Vector2(8, 8), Vector2(16, 16)), false)


# ---------- factories ----------

static func button(text: String, icon_name := "", variation := "Button", tip := "") -> Button:
	var b := Button.new()
	b.text = text
	b.theme_type_variation = variation
	if icon_name != "":
		b.icon = icon(icon_name)
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if variation in ["Button", "PrimaryButton"]:
		b.add_child(Lift.new(DROP_BTN))
	return b


## A segmented control. `list` holds [label, icon, tooltip, Callable]; returns {root, buttons}.
static func segments(list: Array) -> Dictionary:
	var root := PanelContainer.new()
	root.add_theme_stylebox_override(&"panel", box(SURFACE, BORDER, LINE, RADIUS, Vector4(LINE, LINE, LINE, LINE)))
	root.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var row := hbox(0)
	root.add_child(row)
	var group := ButtonGroup.new()
	var buttons: Array[Button] = []
	for e in list:
		var b := button(e[0], e[1], "SegButton", e[2])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
		b.button_group = group
		b.pressed.connect(e[3])
		row.add_child(b)
		buttons.append(b)
	return {"root": root, "buttons": buttons}


## Opens a menu under `anchor`, or at the pointer when there is none (right-click).
static func open_menu(menu: PopupMenu, anchor: Control = null) -> void:
	var at := menu.get_parent().get_viewport().get_mouse_position()
	if anchor:
		at = anchor.get_global_rect().position + Vector2(0, anchor.size.y + 6)
	menu.popup(Rect2i(at, Vector2i.ZERO))


static func icon_button(icon_name: String, tip: String, variation := "IconButton") -> Button:
	var b := button("", icon_name, variation, tip)
	b.accessibility_name = tip
	b.custom_minimum_size = Vector2(32, 32)
	b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return b


static func label(text: String, variation := "", wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.theme_type_variation = variation
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func hbox(sep := S2) -> HBoxContainer:
	var b := HBoxContainer.new()
	b.add_theme_constant_override(&"separation", sep)
	return b


static func vbox(sep := S2) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.add_theme_constant_override(&"separation", sep)
	return b


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func vrule() -> Control:
	var c := ColorRect.new()
	c.color = BORDER
	c.custom_minimum_size = Vector2(LINE, 24)
	c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return c


static func margin(child: Control, l: int, t: int, r: int, b: int) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override(&"margin_left", l)
	m.add_theme_constant_override(&"margin_top", t)
	m.add_theme_constant_override(&"margin_right", r)
	m.add_theme_constant_override(&"margin_bottom", b)
	m.add_child(child)
	return m


## Focus after the current frame, skipping controls that were already replaced.
static func focus_later(c: Control) -> void:
	(func(): if is_instance_valid(c) and c.is_inside_tree(): c.grab_focus()).call_deferred()


static func plural(n: int, one: String, many: String) -> String:
	return "%d %s" % [n, one if n == 1 else many]


static func ago(unix: float) -> String:
	if unix <= 0:
		return "Not tested yet"
	var d := int((Time.get_unix_time_from_system() - unix) / 86400.0)
	if d <= 0:
		return "Tested today"
	return "Tested yesterday" if d == 1 else "Tested %d days ago" % d


## Native open/save dialog. `cb` receives the chosen path.
static func file_dialog(owner: Node, save: bool, filters: PackedStringArray, cb: Callable, suggested := "") -> void:
	var fd := FileDialog.new()
	fd.use_native_dialog = true
	fd.access = FileDialog.ACCESS_FILESYSTEM
	fd.file_mode = FileDialog.FILE_MODE_SAVE_FILE if save else FileDialog.FILE_MODE_OPEN_FILE
	fd.filters = filters
	fd.current_file = suggested
	fd.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS if save else OS.SYSTEM_DIR_PICTURES)
	fd.file_selected.connect(func(p): cb.call(p); fd.queue_free())
	fd.canceled.connect(fd.queue_free)
	owner.add_child(fd)
	fd.popup_centered(Vector2i(900, 600))


static func confirm(owner: Node, title: String, text: String, ok: String, cb: Callable) -> void:
	var d := ConfirmationDialog.new()
	d.title = title
	d.dialog_text = text
	d.add_theme_font_override(&"title_font", font("heavy"))
	d.dialog_autowrap = true
	d.ok_button_text = ok
	d.confirmed.connect(cb)
	d.visibility_changed.connect(func(): if not d.visible: d.queue_free())
	owner.add_child(d)
	d.get_ok_button().theme_type_variation = "PrimaryButton"
	d.popup_centered(Vector2i(420, 0))
	# every confirm in the app deletes something, so its button is coral, not the yellow of a next step
	d.get_ok_button().add_theme_stylebox_override(&"normal", box(CORAL, BORDER, LINE))
	d.get_ok_button().add_theme_stylebox_override(&"hover", box(CORAL.lightened(0.25), BORDER, LINE))
	for b in [d.get_ok_button(), d.get_cancel_button()]:
		b.add_child(Lift.new(DROP_BTN))
	d.get_cancel_button().grab_focus()   # Enter must not delete by accident


## A transient message at the bottom centre. `action` adds a button: [label, Callable].
static func toast(owner: Control, text: String, action := [], seconds := 2.6) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override(&"panel", hard(box(MINT, BORDER, LINE, RADIUS, Vector4(S4, S2, S2 if action else S4, S2))))
	var row := hbox(S3)
	var l := label(text, "H3")
	l.add_theme_color_override(&"font_color", ON_FILL)
	row.add_child(l)
	if action:
		var b := button(action[0], "", "HeadButton")
		b.add_theme_stylebox_override(&"normal", box(Color.WHITE, ON_FILL, LINE))
		b.pressed.connect(func(): action[1].call(); p.queue_free())
		row.add_child(b)
	p.add_child(row)
	owner.add_child(p)
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 44)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	appear(p)
	var tw := p.create_tween()
	tw.tween_interval(seconds)
	tw.tween_property(p, "modulate:a", 0.0, FAST)
	tw.tween_callback(p.queue_free)
