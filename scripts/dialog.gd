extends Control
## 對話、選項、劇情大圖。
const CH := {"hero": ["星羽", "hero", 0], "kid": ["小星羽", "kid", 0], "woman": ["女人的聲音", "", 1], "man": ["男人的聲音", "", 1], "deer": ["古木翁", "deer", 1],
	"baiyu": ["白羽婆", "baiyu", 1], "vill": ["村民們", "", 1], "jinglan": ["靜蘭", "jinglan", 1], "aran": ["阿嵐", "aran", 1], "chenghai": ["澄海博士", "chenghai", 1],
	"kalu": ["卡魯", "kalu", 1], "meihua": ["梅花婆婆", "meihua", 1], "fox": ["星火狐的心聲", "fox", 1], "linye": ["林葉", "linye", 1], "xiaodi": ["小笛", "xiaodi", 1],
	"turtle": ["青苔龜的心聲", "", 1], "wood": ["伐木工人", "", 1]}
## 頭像裁切範圍（x、y、寬、高，佔半身像的比例）
const HEAD := {"deer": Vector4(.3, .3, .5, .5), "fox": Vector4(.05, .05, .8, .8), "kid": Vector4(.18, .02, .62, .62)}
const CGS := {"mist": [.28, .72, ["kid"]], "deer": [.36, .44, ["deer"]], "roll": [.47, .47, ["baiyu", "aran"]], "hanky": [.47, .52, ["aran", "jinglan"]], "mural": [.2, .62, []], "two": [.12, .88, []]}
signal advance
signal chosen(i: int)
var cgv := Control.new(); var cgi := TextureRect.new(); var cg_name := ""; var cg_t := 0.0
var pl := TextureRect.new(); var pr := TextureRect.new(); var who := {}
var box := PanelContainer.new(); var tx := Label.new(); var nm := PanelContainer.new(); var nl: Label; var nx: Label
var ch := VBoxContainer.new(); var typing := false; var waiting := false; var t := 0.0
var av := TextureRect.new() ## 有劇情大圖時，改用對話框裡的小圓頭像，不擋圖

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	cgv.set_anchors_and_offsets_preset(PRESET_FULL_RECT); cgv.clip_contents = true; cgv.visible = false; cgv.mouse_filter = MOUSE_FILTER_IGNORE; add_child(cgv)
	var bg := ColorRect.new(); bg.color = Color("0c1a1a"); bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT); bg.mouse_filter = MOUSE_FILTER_IGNORE; cgv.add_child(bg)
	cgi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; cgi.stretch_mode = TextureRect.STRETCH_SCALE; cgi.mouse_filter = MOUSE_FILTER_IGNORE; cgv.add_child(cgi)
	for p in [pl, pr]:
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; p.mouse_filter = MOUSE_FILTER_IGNORE; p.visible = false; add_child(p)
	box.add_theme_stylebox_override("panel", UI.nine("ui/dlg", [67, 62, 48, 27], [72, 56, 56, 32])); box.mouse_filter = MOUSE_FILTER_IGNORE; add_child(box); box.visible = false
	tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tx.add_theme_font_size_override("font_size", 34); tx.add_theme_constant_override("line_spacing", 8); tx.size_flags_vertical = SIZE_FILL; tx.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING; box.add_child(tx)
	nm.add_theme_stylebox_override("panel", UI.box(UI.GOLD, 18, 3, UI.WOOD, 28, 3)); nl = UI.lab("", 34, UI.INK, false, UI.kai); nm.add_child(nl); nm.mouse_filter = MOUSE_FILTER_IGNORE; add_child(nm); nm.visible = false
	var sm := ShaderMaterial.new(); sm.shader = load("res://scenes/avatar.gdshader"); av.material = sm; av.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; av.mouse_filter = MOUSE_FILTER_IGNORE; av.visible = false; add_child(av)
	nx = UI.lab("▼", 28, UI.WOOD); add_child(nx); nx.visible = false
	ch.add_theme_constant_override("separation", 18); add_child(ch); ch.visible = false

func _process(dt: float) -> void:
	t += dt
	var W := size.x; var H := size.y; var land := W > H
	var bw := minf(W - 24, 1560.0 if not land else 1240.0); var bh := maxf(252.0 if not land else 214.0, box.get_combined_minimum_size().y)
	box.size = Vector2(bw, bh); box.position = Vector2((W - bw) / 2, H - bh - 14 - G.main.safe_bottom)
	var ind := 168.0 if av.visible else 0.0; tx.custom_minimum_size = Vector2(bw - 130 - ind, 0); tx.size_flags_horizontal = SIZE_SHRINK_END if av.visible else SIZE_FILL
	av.size = Vector2(160, 160); av.position = box.position + Vector2(56, (bh - 160) / 2 + 10)
	nm.reset_size(); nm.position = box.position + Vector2(56, -18)
	nx.position = box.position + Vector2(bw - 78, bh - 58 + sin(t * 7) * 4)
	var ps := minf(W * .66, H * (.5 if not land else .72))
	for p in [pl, pr]: p.size = Vector2(ps, ps)
	var off := maxf(0, W / 2 - 880)
	pl.position = Vector2(off - 12, box.position.y - ps + 26); pr.position = Vector2(W - ps - off + 12, box.position.y - ps + 26)
	var cw := minf(W * .86, 720); ch.size = Vector2(cw, 0); ch.position = Vector2((W - cw) / 2, maxf(20, (H * .5 if not land else H * .4) - ch.get_combined_minimum_size().y / 2))
	if cgv.visible:
		cg_t += dt; var c: Array = CGS[cg_name]
		if land:
			var s := maxf(W / 1344, H / 756) * (1.02 + .1 * minf(1, cg_t / 26)); cgi.size = Vector2(1344, 756) * s; cgi.position = (size - cgi.size) / 2
		else:
			var h := box.position.y + 14 # 圖的下緣剛好接到對話框，不會被蓋住
			cgi.size = Vector2(1344, 756) * h / 756; var k: float = lerpf(c[0], c[1], smoothstep(2.5, 16.0, cg_t)); cgi.position = Vector2(-(cgi.size.x - W) * k, 0)

func _dim(p: TextureRect, d: bool) -> void: p.modulate = Color(.5, .5, .5) if d else Color.WHITE
func say(c: String, text: String, face := "calm") -> void:
	G.busy += 1; visible = true; box.visible = true; ch.visible = false
	var I = CH.get(c)
	if I:
		nl.text = I[0]; nm.visible = true; var el: TextureRect = pr if I[2] else pl
		var big := not cgv.visible; av.visible = I[1] != "" and not big; el.visible = I[1] != "" and big
		if I[1] != "":
			var f := "face/%s_%s" % [I[1], face]; if not ResourceLoader.exists("res://art/%s.webp" % f): f = "face/%s_calm" % I[1]
			el.texture = UI.tex(f); av.texture = el.texture; av.material.set_shader_parameter("reg", HEAD.get(I[1], Vector4(.2, .0, .6, .6)))
		if not big: pl.visible = false; pr.visible = false
		_dim(pl, I[2] == 1); _dim(pr, I[2] == 0); tx.add_theme_color_override("font_color", UI.INK)
	else:
		nm.visible = false; av.visible = false; _dim(pl, true); _dim(pr, true); tx.add_theme_color_override("font_color", Color("5a4632"))
	G.S.log.append([I[0] if I else "", text])
	if G.S.log.size() > 80: G.S.log.pop_front()
	nx.visible = false; tx.text = text; typing = true; tx.visible_characters = 0
	if G.S.opt.spd != 2:
		var n := 0.0
		while typing and n < text.length():
			var i := int(n); n += get_process_delta_time() / .028 * (.3 if i > 0 and text[i - 1] in "。！？…—" else 1.0)
			tx.visible_characters = int(n); await get_tree().process_frame
	typing = false; tx.visible_characters = -1; nx.visible = true; waiting = true
	await advance
	waiting = false; nx.visible = false; Au.se("tap"); G.busy -= 1
func nar(text: String) -> void: await say("", text)
## 播放 data/story.json 裡的一段對話
func tell(key: String) -> void:
	for l in G.TEXT[key]: await say(l[0], l[1], l[2] if l.size() > 2 else "calm")
func hush() -> void:
	av.visible = false; box.visible = false; nm.visible = false; nx.visible = false; pl.visible = false; pr.visible = false; ch.visible = false
func next() -> void:
	if typing: typing = false
	elif waiting: advance.emit()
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
	cg_name = n; cg_t = 0; av.visible = false
	if n: cgi.texture = UI.tex("cg/" + n)
	cgv.visible = n != ""
