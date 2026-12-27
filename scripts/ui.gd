class_name UI
## 共用的外觀元件：顏色、按鈕、文字、血條、屬性圖示。
const CREAM := Color("f8efd9"); const INK := Color("3a2a1c"); const MUTE := Color("7a6248"); const WOOD := Color("8a5a33")
const TEAL := Color("12504f"); const GOLD := Color("e0b04a"); const RED := Color("b8432f"); const LINE := Color("d8c39c"); const DEEP := Color("0c2422")
static var _tex := {}
static var kai: Font; static var sans: Font; static var bold: Font; static var theme: Theme

static func tex(p: String) -> Texture2D:
	if not _tex.has(p): _tex[p] = load("res://art/%s.webp" % p)
	return _tex[p]
static func mon(no: int) -> Texture2D: return tex("mon/%d" % no)

static func box(bg: Color, r := 18, bw := 0, bc := WOOD, px := 22, py := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.set_corner_radius_all(r); s.set_border_width_all(bw); s.border_color = bc
	s.content_margin_left = px; s.content_margin_right = px; s.content_margin_top = py; s.content_margin_bottom = py; s.anti_aliasing_size = 1.0
	return s
static func nine(p: String, m: Array, pad: Array) -> StyleBoxTexture:
	var s := StyleBoxTexture.new(); s.texture = tex(p)
	s.texture_margin_left = m[0]; s.texture_margin_top = m[1]; s.texture_margin_right = m[2]; s.texture_margin_bottom = m[3]
	s.content_margin_left = pad[0]; s.content_margin_top = pad[1]; s.content_margin_right = pad[2]; s.content_margin_bottom = pad[3]
	return s

static func init() -> void:
	sans = load("res://fonts/sans.otf"); var k: FontFile = load("res://fonts/kai.ttf"); k.fallbacks = [sans]; kai = k
	var b := FontVariation.new(); b.base_font = sans; b.variation_embolden = .55; bold = b
	ThemeDB.fallback_font = sans; theme = Theme.new(); theme.default_font = sans; theme.default_font_size = 30
	theme.set_color("font_color", "Label", INK)
	_btn_styles("Button", Color("ecdcb8"), Color("c9ae7d"), INK)
	theme.set_type_variation("Pri", "Button"); _btn_styles("Pri", TEAL, Color("0a3332"), Color.WHITE)
	theme.set_font("font", "Button", bold); theme.set_font("font", "Pri", bold); theme.set_font_size("font_size", "Button", 31); theme.set_font_size("font_size", "Pri", 31)
	var g := box(Color("00000022"), 6, 0, WOOD, 6, 0); var h := box(Color("8a5a33aa"), 6, 0, WOOD, 6, 0)
	theme.set_stylebox("scroll", "VScrollBar", g)
	for n in ["grabber", "grabber_highlight", "grabber_pressed"]: theme.set_stylebox(n, "VScrollBar", h)
	for n in ["normal", "focus"]:
		theme.set_stylebox(n, "LineEdit", box(Color.WHITE, 16, 3)); theme.set_stylebox(n, "TextEdit", box(Color.WHITE, 16, 3))
	for n in ["LineEdit", "TextEdit"]: theme.set_color("font_color", n, INK); theme.set_color("caret_color", n, INK)

static func _btn_styles(n: String, bg: Color, sh: Color, fg: Color) -> void:
	var a := box(bg, 18, 0, WOOD, 22, 10); a.border_width_bottom = 5; a.border_color = sh
	var p := box(bg.darkened(.08), 18, 0, WOOD, 22, 10); p.border_width_top = 3; p.border_color = Color(0, 0, 0, 0)
	var d := box(Color(bg, .5), 18, 0, WOOD, 22, 10)
	var f := box(Color(0, 0, 0, 0), 20, 5, GOLD); f.draw_center = false; f.expand_margin_left = 4; f.expand_margin_right = 4; f.expand_margin_top = 4; f.expand_margin_bottom = 4
	theme.set_stylebox("normal", n, a); theme.set_stylebox("hover", n, a); theme.set_stylebox("pressed", n, p); theme.set_stylebox("hover_pressed", n, p); theme.set_stylebox("disabled", n, d); theme.set_stylebox("focus", n, f)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]: theme.set_color(c, n, fg)
	theme.set_color("font_disabled_color", n, Color(fg, .45))

static func lab(t: String, size := 30, col := INK, wrap := false, font: Font = null) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col)
	l.add_theme_font_override("font", font if font else sans)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
static func btn(t: String, pri := false, h := 82, size := 31) -> Button:
	var b := Button.new(); b.text = t; b.custom_minimum_size = Vector2(0, h); b.add_theme_font_size_override("font_size", size)
	if pri: b.theme_type_variation = "Pri"
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	return b
## 內容自訂的按鈕（圖＋文字）
static func card(inner: Control, pad := 12) -> Button:
	var b := btn("", false, 0); inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); b.add_child(inner)
	inner.offset_left = pad; inner.offset_right = -pad; inner.offset_top = pad; inner.offset_bottom = -pad
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fit := func(): b.custom_minimum_size.y = inner.get_combined_minimum_size().y + pad * 2
	inner.minimum_size_changed.connect(fit); fit.call()
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b
static func img(t: Texture2D, s: float) -> TextureRect:
	var r := TextureRect.new(); r.texture = t; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(s, s); r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
static func ty(i: int, s := 40.0) -> TextureRect:
	var a := AtlasTexture.new(); a.atlas = tex("ui/types"); a.region = Rect2(i * 96, 0, 96, 96)
	var r := img(a, s); r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return r
static func row(items: Array, sep := 8, center := false) -> HBoxContainer:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", sep); h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if center: h.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in items: h.add_child(i)
	return h
static func col(items: Array, sep := 4) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in items: if i: v.add_child(i)
	return v
static func types(no: int, names := true, size := 28) -> HBoxContainer:
	var a := []
	for t in G.D[no].ty:
		a.append(ty(t, size * 1.35))
		if names: a.append(lab(G.NAMES[t], size))
	return row(a, 6)
