extends Control
## 對話、選項、劇情大圖。
const CH := {"hero": ["星羽", "hero", 0], "kid": ["小星羽", "kid", 0], "woman": ["女人的聲音", "", 1], "man": ["男人的聲音", "", 1], "deer": ["古木翁", "deer", 1],
	"baiyu": ["白羽婆", "baiyu", 1], "vill": ["村民們", "", 1], "jinglan": ["靜蘭", "jinglan", 1], "aran": ["阿嵐", "aran", 1], "chenghai": ["澄海博士", "chenghai", 1],
	"kalu": ["卡魯", "kalu", 1], "meihua": ["梅花婆婆", "meihua", 1], "fox": ["星火狐的心聲", "fox", 1], "linye": ["林葉", "linye", 1], "xiaodi": ["小笛", "xiaodi", 1],
	"turtle": ["青苔龜的心聲", "", 1], "wood": ["伐木工人", "", 1]}
## 劇情圖：[直式一開始看哪裡, 直式最後看哪裡, 大頭照站哪邊（0 左、1 右）]
const CGS := {"mist": [.28, .72, 0], "deer": [.36, .44, 1], "roll": [.47, .47, 1], "hanky": [.47, .52, 1], "mural": [.2, .62, 1], "two": [.12, .88, 1]}
## 文字速度：每個字幾秒、自動播放時每個字多留幾秒
const SPD := ["慢", "普通", "快", "立即"]
const RATE := [.06, .03, .013, 0.0]
const HOLD := [.15, .1, .07, .07]
signal chosen(i: int)
var cgv := Control.new(); var cgi := TextureRect.new(); var cg_name := ""; var cg_t := 0.0
var pl := TextureRect.new(); var pr := TextureRect.new(); var who := {}
var box := PanelContainer.new(); var tx := Label.new(); var nm := PanelContainer.new(); var nl: Label; var nx: Label
var ch := VBoxContainer.new(); var typing := false; var waiting := false; var t := 0.0
var side := 0.0 ## 劇情圖讓位給大頭照的程度（0 全畫面、1 讓開）
var blur := TextureRect.new(); var scrim := TextureRect.new(); var go := false; var auto_t := 0.0; var auto_n := 1.0
var ba: Button; var bs: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	cgv.set_anchors_and_offsets_preset(PRESET_FULL_RECT); cgv.clip_contents = true; cgv.visible = false; cgv.mouse_filter = MOUSE_FILTER_IGNORE; add_child(cgv)
	var bg := ColorRect.new(); bg.color = Color("0c1a1a"); bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT); bg.mouse_filter = MOUSE_FILTER_IGNORE; cgv.add_child(bg)
	blur.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; blur.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; blur.set_anchors_and_offsets_preset(PRESET_FULL_RECT); blur.mouse_filter = MOUSE_FILTER_IGNORE; blur.modulate = Color(.8, .8, .8); cgv.add_child(blur)
	var sm := ShaderMaterial.new(); sm.shader = load("res://scenes/cgfade.gdshader"); cgi.material = sm; cgi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; cgi.stretch_mode = TextureRect.STRETCH_SCALE; cgi.mouse_filter = MOUSE_FILTER_IGNORE; cgv.add_child(cgi)
	var gr := Gradient.new(); gr.colors = PackedColorArray([Color(UI.DEEP, 0), UI.DEEP]); var gt := GradientTexture2D.new(); gt.gradient = gr; gt.width = 4; gt.height = 64; gt.fill_from = Vector2.ZERO; gt.fill_to = Vector2(0, 1)
	scrim.texture = gt; scrim.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; scrim.stretch_mode = TextureRect.STRETCH_SCALE; scrim.mouse_filter = MOUSE_FILTER_IGNORE; scrim.visible = false; add_child(scrim)
	for p in [pl, pr]:
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; p.mouse_filter = MOUSE_FILTER_IGNORE; p.visible = false; add_child(p)
		var fm := ShaderMaterial.new(); fm.shader = sm.shader; fm.set_shader_parameter("b", .13); p.material = fm
	box.add_theme_stylebox_override("panel", UI.nine("ui/dlg", [67, 62, 48, 27], [72, 56, 56, 32])); box.mouse_filter = MOUSE_FILTER_IGNORE; add_child(box); box.visible = false
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tx.add_theme_font_size_override("font_size", 34); tx.add_theme_constant_override("line_spacing", 8); tx.size_flags_vertical = SIZE_FILL; tx.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING; box.add_child(tx)
	nm.add_theme_stylebox_override("panel", UI.box(UI.GOLD, 18, 3, UI.WOOD, 28, 3)); nl = UI.lab("", 34, UI.INK, false, UI.kai); nm.add_child(nl); nm.mouse_filter = MOUSE_FILTER_IGNORE; add_child(nm); nm.visible = false
	nx = UI.lab("▼", 28, UI.WOOD); add_child(nx); nx.visible = false
	ch.add_theme_constant_override("separation", 18); add_child(ch); ch.visible = false
	# 對話框右上角的兩顆小按鈕：自動播放、文字速度
	ba = UI.btn("", false, 0, 26); bs = UI.btn("", false, 0, 26)
	for b in [ba, bs]: b.focus_mode = FOCUS_NONE; b.mouse_filter = MOUSE_FILTER_STOP; b.visible = false; add_child(b)
	ba.pressed.connect(func(): G.S.opt.auto = 0 if G.S.opt.auto else 1; auto_t = 0; Au.se("tap"); chips())
	bs.pressed.connect(func(): G.S.opt.spd = (spd() + 1) % 4; auto_t = 0; Au.se("tap"); chips())

func spd() -> int: return clampi(int(G.S.opt.spd), 0, 3)
func chips() -> void:
	var on: bool = G.S.opt.auto; ba.text = "自動：開" if on else "自動：關"; bs.text = "速度：" + SPD[spd()]
	for b in [ba, bs]:
		var hi: bool = on and b == ba
		for k in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, UI.box(UI.TEAL if hi else Color("fbf4e2"), 18, 3, UI.GOLD if hi else UI.WOOD, 14, 2))
		for k in ["font_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(k, Color.WHITE if hi else UI.INK)
## 縮到很小再放大，當作模糊的底圖
func _blurred(x: Texture2D) -> Texture2D:
	var g := x.get_image(); if g.is_compressed(): g.decompress()
	g.resize(20, 11, Image.INTERPOLATE_LANCZOS); g.resize(160, 90, Image.INTERPOLATE_CUBIC); return ImageTexture.create_from_image(g)

func _process(dt: float) -> void:
	t += dt
	var W := size.x; var H := size.y; var land := W > H
	var bw := minf(W - 24, 1560.0 if not land else 1240.0); var bh := maxf(252.0 if not land else 214.0, box.get_combined_minimum_size().y)
	box.size = Vector2(bw, bh); box.position = Vector2((W - bw) / 2, H - bh - 14 - G.main.safe_bottom)
	tx.custom_minimum_size = Vector2(bw - 130, 0)
	for b in [ba, bs]: b.visible = box.visible
	ba.size = Vector2(142, 56); bs.size = Vector2(158, 56); bs.position = box.position + Vector2(bw - 158 - 34, -30); ba.position = bs.position - Vector2(142 + 10, 0)
	scrim.visible = box.visible; scrim.position = Vector2(0, box.position.y - 30); scrim.size = Vector2(W, maxf(0, H - scrim.position.y - (70 if land else 0)) + (70 if land else 0))
	nm.reset_size(); nm.position = box.position + Vector2(56, -18)
	nx.position = box.position + Vector2(bw - 78, bh - 58 + sin(t * 7) * 4)
	var ps := minf(W * .66, H * (.5 if not land else .78))
	for p in [pl, pr]: p.size = Vector2(ps, ps)
	var off := maxf(0, W / 2 - 880)
	pl.position = Vector2(off - 12, box.position.y - ps + 26); pr.position = Vector2(W - ps - off + 12, box.position.y - ps + 26)
	var cw := minf(W * .86, 720); ch.size = Vector2(cw, 0); ch.position = Vector2((W - cw) / 2, maxf(20, (H * .5 if not land else H * .4) - ch.get_combined_minimum_size().y / 2))
	if cgv.visible:
		cg_t += dt; var c: Array = CGS[cg_name]; var by := box.position.y; var rt: bool = c[2] == 1
		side = move_toward(side, 1.0 if pl.visible or pr.visible else 0.0, dt * 2.2); var k := smoothstep(0.0, 1.0, side); var a: Rect2; var b: Rect2
		if land: # 橫式：圖完整縮到大頭照旁邊
			var s := maxf(W / 1344, H / 756) * (1.02 + .1 * minf(1, cg_t / 26)); a = Rect2((size - Vector2(1344, 756) * s) / 2, Vector2(1344, 756) * s)
			var gap := off + ps * .56; s = clampf((W - gap) / 1344, (by + 60) / 756, H / 756); b.size = Vector2(1344, 756) * s; b.position = Vector2(W - gap - b.size.x if rt else gap, 0)
		else: # 直式：圖在上、大頭照在下
			var h := by + 14; var q: float = lerpf(c[0], c[1], smoothstep(2.5, 16.0, cg_t)); a.size = Vector2(1344, 756) * h / 756; a.position = Vector2(-(a.size.x - W) * q, 0)
			h = maxf(by - ps * .8, W * 756 / 1344); b.size = Vector2(1344, 756) * h / 756; b.position = Vector2(-(b.size.x - W) * q, 0)
		cgi.position = a.position.lerp(b.position, k); cgi.size = a.size.lerp(b.size, k); var m: ShaderMaterial = cgi.material
		m.set_shader_parameter("l", .16 * k if land and not rt else 0.0); m.set_shader_parameter("r", .16 * k if land and rt else 0.0); m.set_shader_parameter("b", (.1 if land else .16) * k)

func _dim(p: TextureRect, d: bool) -> void: p.modulate = Color(.5, .5, .5) if d else Color.WHITE
func say(c: String, text: String, face := "calm") -> void:
	G.busy += 1; visible = true; box.visible = true; ch.visible = false
	var I = CH.get(c)
	if I:
		var rt: bool = CGS[cg_name][2] == 1 if cgv.visible else I[2] == 1 # 有劇情圖時固定站同一邊
		nl.text = I[0]; nm.visible = true; var el: TextureRect = pr if rt else pl
		if I[1] != "":
			var f := "face/%s_%s" % [I[1], face]; if not ResourceLoader.exists("res://art/%s.webp" % f): f = "face/%s_calm" % I[1]
			el.visible = true; el.texture = UI.tex(f); el.set_meta("who", c)
			if cgv.visible: (pl if rt else pr).visible = false
		for p in [pl, pr]: _dim(p, p != el or I[1] == "")
		tx.add_theme_color_override("font_color", UI.INK)
	else:
		nm.visible = false; _dim(pl, true); _dim(pr, true); tx.add_theme_color_override("font_color", Color("5a4632"))
	G.S.log.append([I[0] if I else "", text])
	if G.S.log.size() > 80: G.S.log.pop_front()
	nx.visible = false; tx.text = text; typing = true; tx.visible_characters = 0
	chips(); var n := 0.0
	while typing and n < text.length() and RATE[spd()] > 0:
		var i := int(n); n += get_process_delta_time() / RATE[spd()] * (.3 if i > 0 and text[i - 1] in "。！？…—" else 1.0)
		tx.visible_characters = int(n); await get_tree().process_frame
	typing = false; tx.visible_characters = -1; nx.visible = true; waiting = true; go = false; auto_t = 0
	while not go:
		await get_tree().process_frame
		if G.S.opt.auto: auto_t += get_process_delta_time(); go = go or auto_t > .9 + text.length() * HOLD[spd()]
	waiting = false; nx.visible = false; Au.se("tap"); G.busy -= 1
func nar(text: String) -> void: await say("", text)
## 播放 data/story.json 裡的一段對話
func tell(key: String) -> void:
	for l in G.TEXT[key]: await say(l[0], l[1], l[2] if l.size() > 2 else "calm")
func hush() -> void:
	box.visible = false; nm.visible = false; nx.visible = false; pl.visible = false; pr.visible = false; ch.visible = false
func next() -> void:
	if typing: typing = false
	elif waiting: go = true
func active() -> bool: return typing or waiting
func choose(a: Array) -> int:
	G.busy += 1
	for c in ch.get_children(): c.queue_free(); ch.remove_child(c)
	for i in a.size():
		var b := UI.btn(a[i], false, 100, 34); b.pressed.connect(func(): chosen.emit(i)); ch.add_child(b)
		for s in ["normal", "hover"]:
			var x: StyleBoxFlat = b.get_theme_stylebox(s).duplicate(); x.set_border_width_all(3); x.border_width_bottom = 6; x.border_color = UI.WOOD; b.add_theme_stylebox_override(s, x)
	ch.visible = true
	if G.main.kb: ch.get_child(0).grab_focus()
	var r: int = await chosen
	ch.visible = false; Au.se("ok"); G.busy -= 1
	return r
func cg(n: String) -> void:
	if n: cg_name = n; cg_t = 0; side = 0; cgi.texture = UI.tex("cg/" + n); blur.texture = _blurred(cgi.texture)
	pl.visible = false; pr.visible = false; cgv.visible = n != ""
