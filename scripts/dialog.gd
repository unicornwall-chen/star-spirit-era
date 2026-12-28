extends Control
## 對話、選項、劇情大圖。
const CH := {"hero": ["星羽", "hero", 0], "kid": ["小星羽", "kid", 0], "woman": ["女人的聲音", "", 1], "man": ["男人的聲音", "", 1], "deer": ["古木翁", "deer", 1],
	"baiyu": ["白羽婆", "baiyu", 1], "vill": ["村民們", "", 1], "jinglan": ["靜蘭", "jinglan", 1], "aran": ["阿嵐", "aran", 1], "chenghai": ["澄海博士", "chenghai", 1],
	"kalu": ["卡魯", "kalu", 1], "meihua": ["梅花婆婆", "meihua", 1], "fox": ["星火狐的心聲", "fox", 1], "linye": ["林葉", "linye", 1], "xiaodi": ["小笛", "xiaodi", 1],
	"turtle": ["青苔龜的心聲", "turtle", 1], "wood": ["伐木工人", "", 1],
	"fisher": ["老漁夫", "fisherman", 1], "jie": ["小杰", "xiaojie", 1], "otter": ["水獺的心聲", "otter", 1], "qinglan": ["清瀾", "qinglan", 1], "klaus": ["克勞斯", "klaus", 1], "xiaoli": ["小璃", "xiaoli", 1],
	"fore": ["女工頭", "forewoman", 1], "tie": ["赤鋼", "tiechui", 1], "bear": ["黑岩巨熊的心聲", "bear", 1],
	"yan": ["小焰的心聲", "fox", 1], "mom": ["媽媽", "suqing", 1], "dad": ["爸爸", "luyuan", 1], "leisha": ["雷莎", "leisha", 1], "feng": ["小風", "twins", 1], "lun": ["小輪", "twins", 1], "baker": ["麵包店老闆娘", "baker", 1],
	"wen": ["溫奶奶", "wen", 1], "xueyin": ["雪音", "xueyin", 1], "wuye": ["霧夜", "wuye", 1], "moer": ["莫爾", "moer", 1], "anya": ["安雅的聲音", "", 1], "anya2": ["安雅", "anya", 1], "aster": ["阿斯特", "aster", 1], "eclipse": ["蝕夜", "eclipse", 1], "all": ["所有人", "", 1], "ami": ["阿密", "", 1], "judge": ["裁判", "", 1], "tailor": ["裁縫師", "", 1], "shade": ["幽影狼的心聲", "", 1], "pal": ["夥伴的心聲", "", 1]}
## 原圖臉朝右的人（其他都朝左或正面）。左邊的人要朝右、右邊的人要朝左，才像在看著對方說話
## 村民的大頭照（face/代號_calm），只有一種表情
const FOLK := {"高個子": "f_tall", "矮個子": "f_short", "水果攤老闆": "f_fruit", "算命婆婆": "f_fortune", "老先生": "f_oldman", "磨坊主人": "f_mill", "藥房老闆": "f_drug", "裁縫師": "f_tailor", "風鈴師傅": "f_chime", "鐘錶匠": "f_clock", "老太太": "f_granny", "登山客": "f_guest"}
const FACE_R := ["f_tall", "f_oldman", "f_drug", "f_chime", "f_clock", "f_fruit", "f_mill", "hero", "kid", "baiyu", "chenghai", "jinglan", "kalu", "leisha", "linye", "meihua", "qinglan", "suqing", "tiechui", "xiaodi", "xiaoli"]
## 劇情圖：[直式一開始看哪裡, 直式最後看哪裡]
const CGS := {"ev1": [.3, .8], "ev2": [.2, .75], "ev3": [.15, .75], "ev4": [.7, .35], "ev5": [.3, .5], "ev6": [.35, .7], "mist": [.28, .72], "deer": [.36, .44], "roll": [.47, .47], "hanky": [.47, .52], "mural": [.2, .62], "two": [.12, .88], "again": [.2, .75], "bridge": [.25, .85], "ayue": [.35, .6], "brow": [.95, .6], "tower": [.4, .62], "foxhand": [.25, .6], "window": [.3, .55], "mural2": [.15, .8], "soup": [.2, .75], "letter": [.42, .62], "anya": [.35, .68], "lights": [.5, .5], "catch": [.1, .85], "dawn": [.2, .8], "hug": [.35, .5], "climb": [.3, .9]}
## 橫式時把圖往上移多少（重點在畫面下方、會被對話框蓋住的圖）
const CGUP := {"brow": .17, "foxhand": .2, "again": -.03, "bridge": -.1, "ayue": -.2, "tower": .1, "letter": .16, "climb": .2}
const CGDROP := ["climb"] ## 反過來：先看下面的人，再慢慢往上帶
const CGPAN := ["letter", "foxhand", "again", "bridge", "ayue"] ## 先看上半（臉），再慢慢往下帶到手和地上
var cgm := ShaderMaterial.new()
## 文字速度：每個字幾秒、自動播放時每個字多留幾秒
const SPD := ["慢", "普通", "快", "立即"]
const RATE := [.06, .03, .013, 0.0]
const HOLD := [.15, .1, .07, .07]
signal chosen(i: int)
var cgv := Control.new(); var cgi := TextureRect.new(); var cg_name := ""; var cg_t := 0.0
var pl := TextureRect.new(); var pr := TextureRect.new(); var slot := ["", ""]; var mood := ["calm", "calm"]; var last := -1; var lean := [0.0, 0.0]; var lit := [false, false]; var prev := "" # 左右各站著誰、上一句是哪一邊說的
var box := PanelContainer.new(); var tx := Label.new(); var nm := PanelContainer.new(); var nl: Label; var nx: Label
var ch := VBoxContainer.new(); var typing := false; var waiting := false; var t := 0.0
var scrim := TextureRect.new(); var go := false; var auto_t := 0.0; var auto_n := 1.0
var ba: Button; var bs: Button

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
	cgv.set_anchors_and_offsets_preset(PRESET_FULL_RECT); cgv.clip_contents = true; cgv.visible = false; cgv.mouse_filter = MOUSE_FILTER_IGNORE; add_child(cgv)
	var bg := ColorRect.new(); bg.color = Color("0c1a1a"); bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT); bg.mouse_filter = MOUSE_FILTER_IGNORE; cgv.add_child(bg)
	var sm := ShaderMaterial.new(); sm.shader = load("res://scenes/cgfade.gdshader"); cgi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; cgi.stretch_mode = TextureRect.STRETCH_SCALE; cgi.mouse_filter = MOUSE_FILTER_IGNORE; cgv.add_child(cgi); cgm.shader = sm.shader; cgm.set_shader_parameter("b", .16)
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
	for i in 2: # 說話的人往中間靠一點、亮起來；聽的人退一點、暗下去
		var p: TextureRect = [pl, pr][i]; lean[i] = lerpf(lean[i], (26.0 if lit[i] else -14.0), minf(1, dt * 9)); var g := .56 if not lit[i] else 1.0; p.modulate = p.modulate.lerp(Color(g, g, g, 1), minf(1, dt * 11))
	pl.position = Vector2(off - 12 + lean[0], box.position.y - ps + 26); pr.position = Vector2(W - ps - off + 12 - lean[1], box.position.y - ps + 26)
	var cw := minf(W * .86, 720); ch.size = Vector2(cw, 0); ch.position = Vector2((W - cw) / 2, maxf(20, (H * .5 if not land else H * .4) - ch.get_combined_minimum_size().y / 2))
	if cgv.visible:
		cg_t += dt; var c: Array = CGS.get(cg_name, [.3, .7]) # 劇情圖永遠全畫面，不放大頭照
		if land: var s := maxf(W / 1344, H / 756) * (1.02 + .1 * minf(1, cg_t / 26)); cgi.size = Vector2(1344, 756) * s; var up: float = CGUP.get(cg_name, 0.0); cgi.position = Vector2((W - cgi.size.x) / 2, ((H - cgi.size.y) * (.5 if up == 0 else 1.0) - H * up) * (smoothstep(1.6, 6.5, cg_t) if cg_name in CGPAN else 1.0 - smoothstep(5.0, 11.0, cg_t) if cg_name in CGDROP else 1.0)); cgi.material = cgm if up > 0 else null
		else: cgi.material = null; var h := box.position.y + 14; cgi.size = Vector2(1344, 756) * h / 756; cgi.position = Vector2(-(cgi.size.x - W) * lerpf(c[0], c[1], smoothstep(2.5, 16.0, cg_t)), 0)

## 把 k 的大頭照放到第 i 邊（0 左、1 右），臉朝向中間
func _stand(i: int, k: String, face: String) -> bool:
	var f := "face/%s_%s" % [k, face]; if not ResourceLoader.exists("res://art/%s.webp" % f): f = "face/%s_calm" % k
	if not ResourceLoader.exists("res://art/%s.webp" % f): return false # 還沒有大頭照的就先不放
	var p: TextureRect = [pl, pr][i]
	if slot[i] != k or not p.visible: p.modulate.a = 0; lean[i] = -60.0
	p.texture = UI.tex(f); p.flip_h = (k in FACE_R) != (i == 0); p.visible = true; slot[i] = k; mood[i] = face; return true
## 新開口的人站到上一位說話者的對面，兩個人才會面對面
func _side(k: String) -> int:
	if slot[0] == k: return 0
	if slot[1] == k: return 1
	if last < 0: return 0 if k in ["hero", "kid"] else 1
	return 1 - last
## to：說給誰聽（tell 會自動往下找）；單獨一句時就是上一個說話的人
func say(c: String, text: String, face := "calm", to := "") -> void:
	G.busy += 1; visible = true; box.visible = true; ch.visible = false
	var I = CH.get(c)
	if c.begins_with("@"): I = [c.substr(1), _key(c), 1] # 村民與路人（沒有大頭照的 _key 是空的）
	if c == "pal": I = [G.nm(G.story.first()) + "的心聲", "", 1]
	if I:
		nl.text = I[0]; nm.visible = true; var k: String = "pal" if c == "pal" else I[1]
		if I[1] != "" and not cgv.visible:
			var i := _side(I[1]); if _stand(i, I[1], face): last = i
			lit = [i == 0, i == 1]
			# 聽的人如果就在旁邊，一開始就一起出現
			var o := 1 - i; var q: String = to if to else slot[o] # 旁白之後，剛剛在說話的人也一起回來
			if q and q != I[1] and not [pl, pr][o].visible and not text.begins_with("（") and G.main.actor_of(q): _stand(o, q, mood[o] if q == slot[o] else "calm")
		else: lit = [false, false]
		if not text.begins_with("（") and not cgv.visible: G.main.converse(k, to if to else prev if prev != k else "")
		prev = k
		tx.add_theme_color_override("font_color", UI.INK)
	else:
		nm.visible = false; pl.visible = false; pr.visible = false; tx.add_theme_color_override("font_color", Color("5a4632"))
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
	var L: Array = G.TEXT[key]
	for i in L.size(): await say(L[i][0], L[i][1], L[i][2] if L[i].size() > 2 else "calm", _to(L, i))
## 這一句是說給誰聽的：上一個別的人；一開場就往下找第一個回話的人
func _to(L: Array, i: int) -> String:
	var k := _key(L[i][0]); if k == "" or L[i][1].begins_with("（"): return ""
	for s in [-1, 1]:
		var j: int = i + s
		while j >= 0 and j < L.size() and L[j][0] != "":
			var q := _key(L[j][0]); if q != "" and q != k: return q
			j += s
	return ""
func _key(c: String) -> String: return FOLK.get(c.substr(1).trim_suffix("團員"), "") if c.begins_with("@") else "pal" if c == "pal" else CH[c][1] if CH.has(c) else ""
func hush() -> void:
	box.visible = false; nm.visible = false; nx.visible = false; pl.visible = false; pr.visible = false; ch.visible = false; slot = ["", ""]; last = -1; prev = ""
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
## 有這張劇情圖才切過去；還沒畫好的，先留在地圖上演
func pic(n: String) -> void:
	if ResourceLoader.exists("res://art/cg/%s.webp" % n): cg(n)
func cg(n: String) -> void:
	if n: cg_name = n; cg_t = 0; cgi.texture = UI.tex("cg/" + n)
	pl.visible = false; pr.visible = false; cgv.visible = n != ""
