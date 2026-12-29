extends Control
## 回合制戰鬥。
signal act(i: int)
const STR := {"atk": "物攻", "matk": "法攻", "def": "物防", "res": "法防", "spd": "速度", "acc": "命中"}
var B := {}
## 原圖臉朝右的鈴獸（其他都朝左）。戰鬥時我方一律朝右、對手一律朝左。
const FACE_RIGHT := [1, 11, 13, 14, 16, 17, 18, 37, 40, 43, 54, 64, 67, 68, 70, 71, 73, 74, 76, 77, 79, 80, 85, 88, 91, 92, 94, 95, 97, 98, 118, 119, 121, 122, 124, 125, 127, 133, 166, 173, 175, 178, 181, 187, 188, 193, 202, 205, 208, 209, 211, 214, 217, 220, 223, 226, 232, 235, 244, 247, 251, 253, 254, 262, 265, 268, 271, 280, 281, 283, 286]
## 戰鬥版面：0 原版、1 底部細列、2 浮動圓鈕、3 招式牌
const LAYOUTS := ["原版", "底部細列", "浮動圓鈕", "招式牌"]
var bg := TextureRect.new(); var dimr := ColorRect.new(); var fx: Fx; var orb: TextureRect
var fm: Mo; var mm: Mo; var am: Mo; var fc := PanelContainer.new(); var mc := PanelContainer.new()
var fs := HFlowContainer.new(); var ms := HFlowContainer.new()
var pan := Panel.new(); var mbox := PanelContainer.new(); var ml: Label; var grid := Control.new(); var skip := false; var slots := []
var mcr := Crest.new(); var crest := Crest.new(); var title: VBoxContainer # 守護鈴獸背後的紋章、登場時的名號
var cz := 1.0; var cc := Vector2(.5, .5); var ct: Tween # 鏡頭：拉近幾倍、對準戰場的哪裡

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); visible = false; clip_contents = true
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; add_child(bg); dimr.color = Color("0a1420"); dimr.modulate.a = 0; add_child(dimr)
	crest.rays = true; crest.visible = false; add_child(crest); mcr.visible = false; add_child(mcr); fm = Mo.new(false); mm = Mo.new(true); am = Mo.new(true); add_child(fm); add_child(am); add_child(mm); fx = Fx.new(); fx.bat = self; add_child(fx)
	orb = UI.img(UI.tex("item/orb"), 118); orb.visible = false; orb.size = Vector2(118, 118); orb.pivot_offset = Vector2(59, 59); add_child(orb)
	for c in [fc, mc]: c.add_theme_stylebox_override("panel", UI.box(Color("fbf4e2ea"), 20, 3, UI.WOOD, 16, 7)); c.mouse_filter = MOUSE_FILTER_PASS; c.gui_input.connect(_card_tap); add_child(c)
	for c in [fs, ms]: c.mouse_filter = MOUSE_FILTER_IGNORE; c.add_theme_constant_override("h_separation", 6); c.add_theme_constant_override("v_separation", 6); add_child(c)
	fs.alignment = FlowContainer.ALIGNMENT_END
	var ps := UI.box(Color("12393a"), 0, 0, UI.GOLD, 0, 0); ps.border_width_top = 5; pan.add_theme_stylebox_override("panel", ps); add_child(pan)
	ml = UI.lab("", 30, UI.INK, true); ml.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; mbox.add_child(ml); add_child(mbox); mbox.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: skip = true)
	grid.mouse_filter = MOUSE_FILTER_IGNORE; grid.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(grid); restyle()
func lay() -> int: return clampi(G.S.opt.get("bl", 1), 0, 3)
func restyle() -> void:
	var l := lay(); var dark := l == 2; mbox.add_theme_stylebox_override("panel", UI.box(Color(UI.DEEP, .8) if dark else Color(UI.CREAM, .96), 20, 0 if dark else 3, UI.WOOD, 22, 6)); ml.add_theme_color_override("font_color", Color.WHITE if dark else UI.INK)
	ml.add_theme_font_size_override("font_size", 32 if l == 0 else 29); pan.visible = l == 0
func _unhandled_input(e: InputEvent) -> void:
	if visible and e.is_action_pressed("ui_accept"): skip = true
## 畫面任何地方點一下都能跳過訊息
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		if G.dlg.active(): G.dlg.next()
		skip = true
func _process(_dt: float) -> void:
	if not visible: return
	var W := size.x; var H := size.y; var sb: float = G.main.safe_bottom; var land := W > H; var l := lay(); var k := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * fx.shake
	dimr.position = Vector2.ZERO; dimr.size = size; dimr.modulate.a = fx.dim
	var A := Rect2(0, 0, W, H); var bot := 0.0 # A＝戰場範圍，bot＝底部被選單佔住的高度
	if l == 0:
		if land: pan.size = Vector2(W * .42, H); pan.position = Vector2(W * .58, 0); A.size.x = W * .58
		else: pan.size = Vector2(W, 470 + sb); pan.position = Vector2(0, H - 470 - sb); A.size.y = H - 470 - sb
	else: bot = sb + ([0, 204, 96, 206] if land else [0, 296, 100, 262])[l]
	bg.position = (k - Vector2(26, 26) - A.size * cc) * cz + A.size * cc; bg.size = (A.size + Vector2(52, 52)) * cz
	# 每隻鈴獸的情報都放在牠自己頭上：對手在右上、我方在左下
	var cw := minf(400, A.size.x * (.46 if l == 0 or not land else .3)); var hh := maxf(fc.get_combined_minimum_size().y, mc.get_combined_minimum_size().y); fc.size = Vector2(cw, hh); mc.size = Vector2(cw, hh) # 兩邊一樣大
	var fh := fc.size.y; var ch := mc.size.y; var f: float; var q: float; var av := A.size.y - bot
	if land:
		f = minf(av * .62, A.size.x * (.46 if l == 0 else .3)); q = minf(av - ch - 34, A.size.x * (.5 if l == 0 else .36))
		fm.position = Vector2(A.size.x * (.97 if l == 0 else .9) - f, maxf(24 + fh, A.size.y * .16)); mm.position = Vector2(A.size.x * (.01 if l == 0 else .1), av - q - 8)
	else:
		var up := 112.0 if l == 2 else 14.0; f = W * .56; q = W * .68; av -= up; var room := av - fh - 24 - ch - 8
		if f + q > room: f = minf(f, W * .97 - cw - 26); q = minf(q, (av - fh - 24) * .56); f = minf(f, av - fh - 24 - q)
		fm.position = Vector2(W * .97 - f, 24 + fh + maxf(0, room - f - q) * .4); mm.position = Vector2(W * .01, av - q)
	# 守護鈴獸和蝕夜：身體頂天立地，佔掉大半個戰場，另一邊縮到牠腳邊。自己帶守護鈴獸上場也一樣，兩隻都是的話我方是八成大
	var god: bool = B.guard > 0; var big: bool = god or B.foe.no == 294 or Crest.KIND.has(B.foe.no); var mine: bool = Crest.KIND.has(B.me.no); var fv := maxf(.4, 1 - fm.top); var mv := maxf(.4, 1 - mm.top)
	var gv := A.size.y - sb - (92.0 if l else 20.0); var al: bool = B.get("ally") != null
	if big and land:
		f = minf(gv * .99 / fv, A.size.x * (.7 if l else .9)); fm.position = Vector2(A.size.x - f * .955, gv * 1.035 - f) # 腳踩到選單上緣
		q = minf(gv * .8 / mv, A.size.x * (.34 if al else .5)) if mine else minf(av * .5, A.size.x * (.3 if l else .42)); mm.position = Vector2(A.size.x * (-.01 if mine else .015), (gv * 1.03 if mine else av) - q)
	elif big:
		f = minf(W * 1.02, av * .5 / fv); fm.position = Vector2(W * 1.01 - f, fh + 20 - fm.top * f); var fb_ := fm.position.y + f
		q = clampf((av - fb_ - ch - 14) / mv, W * .36, W * (.62 if mine else .5)); mm.position = Vector2(W * .01, av - q)
	elif mine and land:
		q = minf(gv * .99 / mv, A.size.x * (.4 if al else .66 if l else .8)); mm.position = Vector2(-q * .045, gv * 1.035 - q)
		f = minf(av * .5, A.size.x * (.3 if l else .42)); fm.position = Vector2(A.size.x * .985 - f, av - f)
	elif mine: q = minf(W * 1.0, (av - fm.position.y - f * .6 - ch) / mv); mm.position = Vector2(W * .01, av - q)
	fm.size = Vector2(f, f); mm.size = Vector2(q, q)
	fm.amp = 1.0 if not fc.visible else .16 if big and land else .5 if big else 1.0; mm.amp = (.12 if land else .5) if mine else 1.0
	fc.position = Vector2(clampf(fm.position.x + (f - cw) / 2, 14, A.size.x - cw - 14), maxf(14, fm.position.y + fm.top * f - fh - 8))
	if big: fc.position = Vector2(clampf(maxf(fm.position.x - cw * .94, cw + 26 if mine and land else 14.0), 14, A.size.x - cw - 14), 14)
	crest.visible = god
	mcr.visible = mine and fm.a > .5 and title == null and mc.visible
	if mine and mcr.no != B.me.no: mcr.no = B.me.no; mcr.grow = 0.0; create_tween().tween_property(mcr, "grow", 1.0, .9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	elif not mine: mcr.no = 0
	for e in [[crest, fm, f, fv, 1.12], [mcr, mm, q, mv, 1.12]]:
		if not e[0].visible: continue
		var z: float = minf(e[2] * 1.08, av * e[4]); var o: Vector2 = e[1].position + Vector2(e[2] * .5, e[2] * (1 - e[3] * .55))
		e[0].size = Vector2(z, z) * cz; e[0].position = A.size * cc + (o - A.size * cc) * cz - e[0].size / 2 + k * .4; e[0].modulate.a = 1.0 if title or not fc.visible else (1.0 - fx.dim * .6) * (1.0 if e[0] == crest else .75)
	am.visible = B.get("ally") != null # 一起作戰的夥伴站在我方斜後面
	if am.visible: mm.position.x += A.size.x * (.1 if land else .12); am.size = Vector2(q, q) * .72; am.position = Vector2(maxf(0, mm.position.x - q * .5), mm.position.y + q * .16)
	var my := maxf(14, mm.position.y + mm.top * q - ch - 8); var mx := clampf(mm.position.x + (q - cw) / 2, 14, A.size.x - cw - 14)
	var side := mine and land and not big # 我方頂天立地：情報移到牠身旁，跟守護戰左右相反
	if big and land: mx = 14
	elif side: my = 14; mx = clampf(mm.position.x + q - cw * .06, 14, A.size.x - cw - 14)
	elif my < fm.position.y + f: mx = maxf(14, minf(mx, fm.position.x - cw - 6)) # 跟對手同高時往左讓開
	mc.position = Vector2(mx, my); var foc := A.size * cc
	# 狀態標籤：排在情報框靠場地中間的那一側，一個都不會蓋到
	var sw := clampf(fc.position.x - 14 - 10, 146, 330); fs.size = Vector2(sw, 0); fs.position = fc.position + Vector2(-sw - 10, 4)
	sw = clampf(A.size.x - mc.position.x - cw - 24, 146, 330); if my < fm.position.y + f and mx + cw + sw > fc.position.x: sw = 150
	ms.size = Vector2(sw, 0); ms.position = mc.position + Vector2(cw + 10, 4)
	if big and land: fs.size = Vector2(cw, 0); fs.position = fc.position + Vector2(0, fh + 6)
	if side: ms.size = Vector2(cw, 0); ms.position = mc.position + Vector2(0, ch + 6); fs.size = Vector2(150, 0); fs.position = fc.position + Vector2(-160, 4)
	if title: title.position = Vector2(W * .06, H * .3)
	for e in ([fm, mm, am] if am.visible else [fm, mm]): e.position = foc + (e.position - foc) * cz + k * .7; e.size *= cz
	var fly := (side or big and mine and land) and mm.off.x > .08; var dive := big and land and fm.off.x < -.08 # 大隻的撲出去時，會擋到頭的情報框先淡掉
	for c in [fc, mc, fs, ms]: c.modulate.a = move_toward(c.modulate.a, 0.0 if fx.cut else .12 if (fly or dive) and (c == mc or c == fc) else 1.0, _dt * 7) # 大招喊招式名的時候先讓開
	_place(W, H, H - sb - 14, land, l)
func _rc(b: Control, x: float, y: float, w: float, h: float) -> void: b.position = Vector2(x, y); b.size = Vector2(w, h)
func _place(W: float, H: float, bt: float, land: bool, l: int) -> void:
	var cmd := slots.filter(func(s): return s[1] == "cmd").map(func(s): return s[0]); var mv := slots.filter(func(s): return s[1] == "move").map(func(s): return s[0]); var bk = null
	for s in slots: if s[1] == "back": bk = s[0]
	var opt := slots.filter(func(s): return s[1] == "opt").map(func(s): return s[0]); var n := cmd.size()
	if l == 0:
		var X := pan.position.x + 16; var w := pan.size.x - 32; var y := pan.position.y + 20; _rc(mbox, X, y, w, 112); y += 126; var a := slots.map(func(s): return s[0]); var rows := ceili(a.size() / 2.0); var h: float = (pan.position.y + pan.size.y - y - 16 - (G.main.safe_bottom if not land else 0.0) - 14 * (rows - 1)) / maxf(rows, 1)
		for i in a.size(): _rc(a[i], X + (i % 2) * (w / 2 + 7), y + (i / 2) * (h + 14), w if i == a.size() - 1 and i % 2 == 0 else w / 2 - 7, h)
		return
	if opt: # 學新招式：每一版都用兩欄清單
		var w := minf(W - 24, 900); var x := (W - w) / 2; var y := bt - 90 * 3
		for i in opt.size(): _rc(opt[i], x + (i % 2) * (w / 2 + 5), y + (i / 2) * 90, w if i == 4 else w / 2 - 5, 82)
		_rc(mbox, x, y - 96, w, 84); return
	match l:
		1:
			if n and land: var w := minf(190, W * .5 / n); _rc(mbox, 12, bt - 88, W - 36 - n * (w + 10), 88); for i in n: _rc(cmd[i], W - 12 - (n - i) * (w + 10) + 10, bt - 88, w, 88)
			elif n: var w := (W - 24 - (n - 1) * 10) / n; _rc(mbox, 12, bt - 184, W - 24, 86); for i in n: _rc(cmd[i], 12 + i * (w + 10), bt - 88, w, 88)
			elif mv:
				var col := mv.size() if land else 2; var rows := ceili(mv.size() / float(col)); var w := (W - 24 - (col - 1) * 10) / col; var y := bt - rows * 98 + 10
				for i in mv.size(): _rc(mv[i], 12 + (i % col) * (w + 10), y + (i / col) * 98, w, 88)
				_rc(mbox, 12, y - 88, W - 164, 78); _rc(bk, W - 142, y - 88, 130, 78)
			else: _rc(mbox, 12, bt - 88, W - 24, 88)
		2:
			_rc(mbox, 12, bt - 78, W - 24, 78); var c := Vector2(W - 112, bt - 78 - 116)
			if n:
				var pos := [Vector2.ZERO, Vector2(-170, 30), Vector2(-138, -112), Vector2(6, -166), Vector2(-292, -8)]
				for i in n: var r: float = 94 if i == 0 else 60; _rc(cmd[i], c.x + pos[i].x - r, c.y + pos[i].y - r, r * 2, r * 2)
			elif mv:
				var w := minf(344, W * .48); var top := bt - 92 - mv.size() * 84 + 8
				for i in mv.size(): _rc(mv[i], W - w - 12, top + i * 84, w, 76)
				_rc(bk, W - 94, top - 92, 82, 82)
		3:
			var ih := 78.0
			if mv:
				var h := 104.0 if land else 156.0; var w := (W - 24 - 30) / 4
				for i in mv.size(): _rc(mv[i], 12 + i * (w + 10), bt - h, w, h)
				_rc(mbox, 12, bt - h - 88, W - 24 - n * (ih + 8), ih); for i in n: _rc(cmd[i], W - 12 - (n - i) * (ih + 8) + 8, bt - h - 88, ih, ih)
			else: _rc(mbox, 12, bt - 88, W - 24, 88)

func pause_tap(s: float) -> void:
	skip = false
	while s > 0 and not skip:
		await get_tree().process_frame; s -= get_process_delta_time()
func msg(t: String, w := .8) -> void:
	ml.text = t; clear(); await pause_tap(w * [1.35, 1.0, .6, .45][G.dlg.spd()])
func clear() -> void:
	slots.clear()
	for c in grid.get_children(): grid.remove_child(c); c.queue_free()
func card(p: PanelContainer, m: Dictionary, me: bool) -> void:
	var h: int = G.mx(m); var x = float(m.xp - m.lv ** 3) / ((m.lv + 1) ** 3 - m.lv ** 3)
	var sig := str([m.id, m.no, m.lv, m.st, G.nm(m), G.S.opt.ty])
	if p.get_meta("m", "") != sig:
		p.set_meta("m", sig)
		for c in p.get_children(): p.remove_child(c); c.queue_free()
		var n := UI.lab(G.nm(m), 31, UI.INK, false, UI.bold); n.size_flags_horizontal = SIZE_EXPAND_FILL; n.clip_text = true
		var r := UI.types(m.no, false, 26) if G.S.opt.ty else UI.row([], 6); var sp := Control.new(); sp.size_flags_horizontal = SIZE_EXPAND_FILL
		r.add_child(sp); var hp := UI.lab("", 27)
		r.add_child(hp); var b := Bar.new(float(m.hp) / h, 18); var a := [UI.row([n, UI.lab("Lv.%d" % m.lv, 28)]), r, b]
		var xb: Bar = null
		if me: xb = Bar.new(x, 9, Color("3a86c8")); a.append(xb)
		else: var gap := Control.new(); gap.custom_minimum_size.y = 9; gap.mouse_filter = MOUSE_FILTER_IGNORE; a.append(gap) # 對手沒有經驗條，留一樣高的位置
		p.add_child(UI.col(a, 6)); p.set_meta("h", [hp, b, xb])
	var o: Array = p.get_meta("h")
	if me: o[0].text = "%d／%d" % [m.hp, h]; o[2].to(x)
	else: o[0].text = "★" if G.has(m.no) and not B.get("tr") else ""
	o[1].to(float(m.hp) / h)
## 選指令的時候點一下情報框：顯示或隱藏鈴獸屬性
func _card_tap(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and slots: G.S.opt.ty = 0 if G.S.opt.ty else 1; Au.se("tap"); cards()
func cards() -> void: card(fc, B.foe, false); card(mc, B.me, true); tags(fs, fm, B.foe, B.fb); tags(ms, mm, B.me, B.mb); _tired()
## 情報框旁的狀態標籤，跟鈴獸身上的效果
func _tired() -> void: mm.tired = B.me.hp < G.mx(B.me) * .3; fm.tired = B.foe.hp < G.mx(B.foe) * .3
func tags(p: HFlowContainer, e: Mo, m: Dictionary, b: Dictionary) -> void:
	var L := Status.list(m, b); e.stf.k = m.st if G.has_st(m) and m.hp > 0 else ""
	if p.get_meta("m", "") == str(L): return
	p.set_meta("m", str(L)); for c in p.get_children(): p.remove_child(c); c.queue_free()
	for q in L: p.add_child(Status.chip(q[0], q[1], q[2]))
func pop(me: bool, k: String, t: String, c: Color) -> void:
	var e := mm if me else fm; add_child(Status.Pop.new(k, t, c, Rect2(e.position, e.size)))
func set_mon(e: Mo, m: Dictionary) -> void:
	e.show_mon(UI.mon(m.no), m.no); e.im.flip_h = e.me != (m.no in FACE_RIGHT); if e.tw: e.tw.kill()
	# 從外側跳進場，落地壓一下、揚起塵土
	e.k = .35; e.glow = 3; e.a = 1; e.off = Vector2(-.55 * e.dir(), 0); e.lean = .2; e.rot = 0; e.sq = 1.1; e.th = 0; e.go({"off": Vector2.ZERO, "k": 1.0, "glow": 1.0, "lean": 0.0}, .3, Tween.TRANS_QUAD, Tween.EASE_OUT); e.leap(.42, .3); await G.wait(.3)
	fx.dust(e, 7); e.go({"sq": .78}, .06); await G.wait(.06); e.settle(.34); Au.cry(m.no); await G.wait(.2)
## 守護鈴獸登場：天色暗下來，紋章一圈一圈展開，黑影落地，再報出名號
func advent() -> void:
	var n: int = B.foe.no; crest.no = n; crest.grow = 0.0; crest.t = 0.0; ml.text = ""; mbox.modulate.a = 0; fc.visible = false; mc.visible = false
	fx.dim_to = .62; Au.bell(.45); await G.wait(.5)
	var w := create_tween().set_parallel(); w.tween_property(crest, "grow", 1.0, 1.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); w.tween_method(func(x: float): crest.t += x, .16, .0, 1.1); Au.se("find", .6); await G.wait(1.0)
	fm.show_mon(UI.mon(n), n); fm.im.flip_h = n in FACE_RIGHT; fm.k = 1.35; fm.glow = 0.0; fm.a = 0; fm.off = Vector2(0, -.5); fm.lean = 0; fm.rot = 0; fm.sq = 1.0; fm.th = 0; Au.cry(n)
	fm.go({"a": 1.0, "off": Vector2.ZERO, "k": 1.0}, .5, Tween.TRANS_QUAD, Tween.EASE_IN); await G.wait(.5); fx.shake = 26.0; fx.dust(fm, 16); Au.se("t5"); fm.go({"sq": .82}, .07); await G.wait(.07); fm.settle(.5)
	create_tween().tween_property(fm, "glow", 1.0, .6) # 不能用 go：會把落地回彈停在一半，整場都是扁的
	var nm: PackedStringArray = G.D[n].n.split("・"); title = UI.col([UI.lab("守護鈴獸", 32, Crest.tone2(n)), UI.lab(nm[0], 84, Color.WHITE, false, UI.kai), UI.lab(nm[1] if nm.size() > 1 else "", 42, Color("ffe3a1"), false, UI.kai)], 0); title.modulate.a = 0; title.mouse_filter = MOUSE_FILTER_IGNORE; add_child(title)
	for q in title.get_children(): if q is Label: q.add_theme_constant_override("outline_size", 14); q.add_theme_color_override("font_outline_color", Color("0a1420"))
	create_tween().tween_property(title, "modulate:a", 1.0, .35); Au.cry(n); await G.wait(1.9); w = create_tween().set_parallel(); w.tween_property(title, "modulate:a", 0.0, .3); fx.dim_to = 0.0; await G.wait(.4)
	title.queue_free(); title = null; mbox.modulate.a = 1; fc.visible = true; mc.visible = true
func new_st() -> Dictionary: return {"atk": 0, "matk": 0, "def": 0, "res": 0, "spd": 0, "acc": 0}
func stage(me: bool, k: String, n: int) -> void:
	var b: Dictionary = B.mb if me else B.fb; var m: Dictionary = B.me if me else B.foe; var o: int = b[k]; b[k] = clampi(o + n, -4, 4); Au.se("buff" if n > 0 else "down")
	if o != b[k]: cards(); pop(me, "up" if n > 0 else "down", STR[k] + ("提高" if n > 0 else "降低"), Status.UP if n > 0 else Status.DOWN)
	if o == b[k]: await msg("%s的%s不能再%s了。" % [G.nm(m), STR[k], "提高" if n > 0 else "降低"], .62)
	else: await msg("%s的%s%s%s了！" % [G.nm(m), STR[k], "大幅" if absi(n) > 1 else "", "提高" if n > 0 else "降低"], .62)
func inflict(me: bool, s: String) -> void:
	var m: Dictionary = B.me if me else B.foe
	if G.has_st(m): await msg("可是沒有效果。", .6); return
	m.st = s; if s == "slp": m.sl = 1 + randi() % 3
	cards(); pop(me, s, Status.AIL[s][0], Status.AIL[s][1]); await msg({"brn": "%s被灼傷了！", "par": "%s麻痺了，可能會動不了！", "slp": "%s睡著了。"}[s] % G.nm(m))
## 被打中的反應：傷害越大彈得越遠、停格越久、鏡頭推得越近
func react(e: Mo, part: float, ef: float, cr: bool) -> void:
	var p := clampf(.35 + part * 1.3 + (.2 if ef > 1 else -.12 if ef < 1 else 0.0) + (.25 if cr else 0.0), .25, 1.25); e.hurt(p); fx.shake = maxf(fx.shake, 5 + p * 12)
	if p > .6: zoom(1 + .06 * p, e, .08)
	await G.wait(.05); await stop(.03 + .07 * p); fx.dust(e, int(3 + p * 5)); await G.wait(.07); e.settle(.36); zoom(1.0, null, .3); await G.wait(.3)
## 停格：打中的瞬間兩邊都定住一下，才有重量
func stop(s: float) -> void:
	for e in [fm, mm, am]: e.freeze(true)
	fx.set_process(false); await G.wait(s); fx.set_process(true)
	for e in [fm, mm, am]: e.freeze(false)
## 鏡頭推近／拉回。e＝對準誰，null＝不換位置
func zoom(k: float, e: Mo, d: float) -> void:
	if ct: ct.kill()
	ct = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); ct.tween_property(self, "cz", k, d)
	if e and cz < 1.01: cc = ((e.position + e.size * Vector2(.5, .55)) / size).clamp(Vector2(.15, .3), Vector2(.85, .7))
func cheer(e: Mo, n := 2) -> void: # 開心地跳
	for i in n: e.go({"sq": .84}, .07); await G.wait(.07); e.go({"sq": 1.08}, .1); e.leap(.2, .28); await G.wait(.28)
	e.settle(.25)
func use_move(me: bool, slot: int) -> void:
	var a: Dictionary = B.me if me else B.foe; var d: Dictionary = B.foe if me else B.me; var ab: Dictionary = B.mb if me else B.fb; var db: Dictionary = B.fb if me else B.mb; var ae := mm if me else fm; var de := fm if me else mm
	if a.hp <= 0 or d.hp <= 0: return
	var who: String = ("" if me else (B.tr + "的") if B.tr else "" if B.guard else "野生的") + G.nm(a)
	if G.has_st(a) and a.st == "slp":
		if a.sl > 0: a.sl -= 1; await msg(who + "睡得很熟。"); return
		a.st = 0; cards(); await msg(who + "醒過來了！")
	if G.has_st(a) and a.st == "par" and randf() < .22: await msg(who + "身體麻麻的，動不了！"); return
	var v := {"n": "掙扎", "t": G.D[a.no].ty[0], "c": "p", "w": 30, "a": 100, "k": "x"}
	if slot >= 0: v = G.M[a.mv[slot][0]]; a.mv[slot][1] = maxi(0, a.mv[slot][1] - 1)
	await msg("%s使出了%s！" % [who, v.n], .66)
	if v.a and v.k != "buff" and v.k != "heal" and randf() * 100 > v.a * G.amul(ab.acc):
		await fx.miss(v, ae, de); await msg("%s躲開了！" % G.nm(d), .62); return
	if v.c != "s":
		var e: float = G.eff(v.t, d.no); var cr := randf() < .042; var x: int = G.dmg(a, ab, d, db, v, cr, randf_range(.85, 1))
		if not me and G.S.opt.story: x = maxi(1, int(x * .6))
		await fx.play(v, ae, de); Au.se("sup" if e > 1 else "weak" if e < 1 else "hit"); d.hp = maxi(0, d.hp - x); cards()
		await react(de, float(x) / G.mx(d), e, cr)
		if cr: await msg("擊中要害！", .58)
		if e > 1: await msg("效果絕佳！", .62)
		elif e < 1: await msg("效果不太好……", .62)
		if d.hp > 0 and v.k in ["p2", "m2"] and randf() < .15: await stage(not me, "def" if v.k == "p2" else "res", -1)
	elif v.k == "buff": await fx.play(v, ae, de); await stage(me, "atk" if G.D[a.no].ph else "matk", 1)
	elif v.k == "heal":
		var h: int = G.mx(a)
		if a.hp >= h: await msg("體力已經是滿的了。", .6); return
		fx.play(v, ae, de); a.hp = mini(h, a.hp + int(h * .4)); Au.se("heal"); cards(); await msg(who + "恢復了體力！", .7)
	elif v.k == "debuff": await fx.play(v, ae, de); await stage(not me, "def", -1); await stage(not me, "res", -1)
	elif v.k == "ctrl":
		await fx.play(v, ae, de)
		if v.e in ["brn", "par", "slp"]: await inflict(not me, v.e)
		elif v.e == "spd2": await stage(not me, "spd", -2)
		elif v.e == "atk": await stage(not me, "atk", -1); await stage(not me, "matk", -1)
		else: await stage(not me, "acc", -1)
## 一起作戰的夥伴：每回合最後幫忙出一招
func ally_turn() -> void:
	var a: Dictionary = B.ally.m; var d: Dictionary = B.foe; if d.hp <= 0 or B.me.hp <= 0: return
	var bv := -1.0; var v := {}; var st := new_st()
	for w in a.mv:
		var o: Dictionary = G.M[w[0]]; if o.c == "s": continue
		var x: float = G.dmg(a, st, d, B.fb, o, false, 1) * o.a * randf_range(.6, 1.0)
		if x > bv: bv = x; v = o
	if v.is_empty(): return
	await msg("%s使出了%s！" % [B.ally.n, v.n], .66)
	await fx.play(v, am, fm); var e: float = G.eff(v.t, d.no); Au.se("sup" if e > 1 else "weak" if e < 1 else "hit"); d.hp = maxi(0, d.hp - maxi(1, int(G.dmg(a, st, d, B.fb, v, false, .92) * .55))); cards()
	await react(fm, .15, e, false)
func join(m: Dictionary, n: String) -> void: B.ally = {"m": m, "n": n}; am.a = 0; am.im.texture = null; await set_mon(am, m)
func foe_move() -> int:
	var f: Dictionary = B.foe; var L := []; B.fs = B.get("fs", 0) + 1
	for i in f.mv.size():
		if f.mv[i][1] > 0:
			var v: Dictionary = G.M[f.mv[i][0]]; var s: float = B.me.hp * .16
			if v.c != "s": s = G.dmg(f, B.fb, B.me, B.mb, v, false, .92) * (v.a / 100.0) * (1.2 if B.tr else 1.0)
			elif v.k == "heal": s = s * 2.2 if f.hp < G.mx(f) * .45 else 0.0
			elif v.k == "ctrl": s = 0.0 if v.e in ["brn", "par", "slp"] and G.has_st(B.me) else s
			elif B.fs > 2: s *= .3
			L.append([i, s * s])
	if L.is_empty(): return -1
	if not B.tr and randf() < .35: return L.pick_random()[0]
	var r: float = randf() * L.reduce(func(q, x): return q + x[1], 0.0)
	for x in L:
		r -= x[1]
		if r <= 0: return x[0]
	return L[0][0]
func chance(m: Dictionary) -> float:
	return clampf((3 - 2.0 * m.hp / G.mx(m)) / 3 * G.D[m.no].r * (1.5 if G.has_st(m) else 1.0) / 255 + B.pity, 0, 1)
## 丟球前給玩家看的機率（跟真正判定用同一個算式）
func odds() -> String:
	var p := 1.0 if B.sure else chance(B.foe)
	return "不到 1%" if p < .01 else "%d%%" % mini(100, roundi(p * 100))
func can_orb() -> bool: return B.tr == "" and not B.nc and G.S.bag.orb > 0
func throw_orb() -> bool:
	var m: Dictionary = B.foe; G.S.bag.orb -= 1; ml.text = "丟出了晨露球！"; clear(); Au.se("thr")
	var a := mm.position + Vector2(mm.size.x / 2 - 59, 0); var b := fm.position + Vector2(fm.size.x / 2 - 59, fm.size.y * .3); orb.position = a; orb.rotation = 0; orb.visible = true
	var w := create_tween(); w.tween_method(func(t: float): orb.position = a.lerp(b, t) - Vector2(0, sin(t * PI) * 150); orb.rotation = t * TAU, 0.0, 1.0, .5); await w.finished
	fm.go({"k": .05, "glow": 3.0, "sq": 1.2}, .25, Tween.TRANS_BACK, Tween.EASE_IN); Au.se("find"); await G.wait(.32); fm.a = 0
	orb.rotation = 0; w = create_tween(); w.tween_property(orb, "position:y", fm.position.y + fm.size.y - 108, .45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT); await G.wait(.6)
	var p := 1.0 if B.sure else chance(m); var ok := randf() < p; var n := 3 if ok else 2 if randf() < p + .2 else 1
	for i in n:
		w = create_tween(); w.tween_property(orb, "rotation", -.42, .12); w.tween_property(orb, "rotation", .42, .2); w.tween_property(orb, "rotation", 0.0, .12); Au.se("shk"); await G.wait(.78)
	if not ok:
		orb.visible = false; fm.a = 1; fm.settle(.35); fm.leap(.25, .3); Au.cry(m.no); B.pity += .05; await msg("只差一點點！牠還沒準備好。" if n > 1 else "牠跑出來了！牠還不想走。", 1.1); return false
	ml.text = "球停下來了。"; await G.hold.call_name("叫牠的名字\n「%s」" % G.D[m.no].n); Au.se("got"); await msg("%s回應了你！" % G.D[m.no].n, 1.7); orb.visible = false
	return true
func learn(m: Dictionary, from: int) -> void:
	for l in G.D[m.no].L:
		var id: String = l[1]
		if l[0] <= from or l[0] > m.lv or m.mv.any(func(v): return v[0] == id): continue
		Au.se("up"); await G.pan.learn(m, id)
func mvs(v: Dictionary) -> String: return "%s・%s" % [G.NAMES[v.t], "威力 %d" % v.w if v.w else "變化"]
func add_xp(m: Dictionary, x: int) -> void:
	m.xp += x
	while m.lv < 100 and m.xp >= (m.lv + 1) ** 3:
		var o: Array = G.stats(m); var f: int = m.lv; m.lv += 1; var n: Array = G.stats(m); m.hp = mini(n[0], m.hp + n[0] - o[0]); cards(); Au.se("up")
		if is_same(m, B.me): cheer(mm)
		await msg("%s升到 %d 級！體力 +%d，速度 +%d" % [G.nm(m), m.lv, n[0] - o[0], n[5] - o[5]], 1.3); await learn(m, f); m.evq = 1
	cards()
func award(f: Dictionary) -> void:
	var live := 0
	for m in G.S.party:
		if m.hp <= 0: continue
		live += 1; var full: bool = B.used.has(m.id); var x := int(G.xp_gain(f, m) * (1.0 if full else .8 if G.flag("sq4") else .6) * (1.5 if B.tr else 1.0)); m.bond = mini(100, m.bond + (2 if full else 1))
		if is_same(m, B.me): await msg("%s得到 %d 點經驗！" % [G.nm(m), x], .85)
		await add_xp(m, x)
	if live > 1: await msg("隊伍裡的夥伴也得到了經驗。", .7)
## 按鈕選單。每項：h 標題、s 小字、t 屬性、off 不能按、pri 主要、cls 種類（cmd 指令、move 招式、back 返回、opt 清單）、ic 圖示
func pick(a: Array) -> int:
	clear(); var l := lay()
	for i in a.size():
		var o: Dictionary = a[i]; var cls: String = o.get("cls", "opt"); var b := UI.btn("", o.has("pri"), 0, 30); b.disabled = o.get("off", false); b.pressed.connect(func(): act.emit(i)); grid.add_child(b); slots.append([b, cls])
		if cls == "back":
			b.text = "✕" if l == 2 else "返回"
			if l == 2: _round(b, 41)
		elif cls == "cmd":
			if l == 0: b.text = o.h; b.add_theme_font_size_override("font_size", 34)
			elif l == 1: b.text = o.h; b.add_theme_font_size_override("font_size", 28)
			elif l == 2: b.text = o.h if o.h.length() < 3 else o.h.left(2) + "\n" + o.h.substr(2); _round(b, 94 if i == 0 else 60); b.add_theme_font_size_override("font_size", 36 if i == 0 else 25)
			else:
				_round(b, 39)
				b.text = o.h; b.add_theme_font_size_override("font_size", 25)
			if b.disabled and l == 3: b.modulate.a = .55
		else: _move_btn(b, o, l == 3 and cls == "move" and size.y > size.x, l)
	_process(0)
	if G.main.kb: (func(): if slots: slots[0][0].grab_focus()).call_deferred()
	var r: int = await act
	Au.se("tap"); return r
func _round(b: Button, r: int) -> void:
	for k in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		var x: StyleBoxFlat = b.get_theme_stylebox(k).duplicate(); x.set_corner_radius_all(r); x.content_margin_left = 4; x.content_margin_right = 4; if k != "focus": x.set_border_width_all(4); x.border_color = UI.GOLD if b.theme_type_variation == "Pri" else UI.WOOD
		b.add_theme_stylebox_override(k, x)
func _move_btn(b: Button, o: Dictionary, tall: bool, l: int) -> void:
	var tl := UI.lab(o.h, 29 if l else 32, UI.INK, false, UI.bold); tl.clip_text = not tall; tl.size_flags_horizontal = SIZE_EXPAND_FILL; var c: VBoxContainer; var e: float = o.get("e", 1.0)
	if o.has("t") and l: # 左邊一條屬性色，一眼看出是什麼招
		for k in ["normal", "hover"]: var x: StyleBoxFlat = b.get_theme_stylebox(k).duplicate(); x.border_color = Fx.COL[o.t]; x.border_width_left = 0 if tall else 10; x.border_width_top = 10 if tall else 0; b.add_theme_stylebox_override(k, x)
	var ef := UI.lab("" if not G.S.opt.adv else "▲絕佳" if e > 1 else "▼不佳" if e < 1 else "", 23, Color("1d7a3b") if e > 1 else Color("a03a2a"), false, UI.bold)
	if tall:
		tl.add_theme_font_size_override("font_size", 27 if o.h.length() < 5 else 23); tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; var s2 := UI.lab(o.s, 21, UI.MUTE); s2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ef.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; ef.add_theme_font_size_override("font_size", 21)
		var ic := UI.ty(o.t, 42); ic.size_flags_horizontal = SIZE_SHRINK_CENTER; c = UI.col([ic, tl, s2, ef], -2)
	else:
		var r := UI.row([tl], 8); if o.has("t"): r.add_child(UI.ty(o.t, 34)); r.move_child(r.get_child(1), 0)
		var q := UI.row([UI.lab(o.get("s", ""), 23, UI.MUTE), ef], 8); c = UI.col([r, q], -9)
	c.alignment = BoxContainer.ALIGNMENT_CENTER; c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); c.offset_left = 4 if tall else 18; c.offset_right = -4 if tall else -6; b.add_child(c); b.clip_contents = true
	if b.disabled: c.modulate.a = .5
func _moves(m: Dictionary) -> Array:
	var L := []
	for w in m.mv:
		if L.size() == B.fogi: L.append({"cls": "move", "h": "？？？", "t": 8, "s": "被霧蓋住了", "e": 1.0, "off": true}); continue
		var v: Dictionary = G.M[w[0]]; L.append({"cls": "move", "h": v.n, "t": v.t, "s": ("%s %d" % ["威力", v.w] if v.w else "變化") + "・剩%d" % w[1] if lay() != 3 or size.x > size.y else ("威力%d" % v.w if v.w else "變化"), "e": G.eff(v.t, B.foe.no) if v.w else 1.0, "off": w[1] <= 0})
	return L
func ask_act() -> Dictionary:
	var S: Dictionary = G.S; B.fogi = -1
	if B.forget and G.forgot.has(B.me.id): await recall()
	if B.fog and randf() < B.fog: # 霧會蓋住一招（至少留一招能用）
		var c := range(B.me.mv.size()).filter(func(i): return B.me.mv[i][1] > 0)
		if c.size() > 1: B.fogi = c.pick_random(); await msg("霧蓋住了「%s」。這一回合想不起來怎麼用。" % G.M[B.me.mv[B.fogi][0]].n, .9)
	while true:
		var m: Dictionary = B.me; var can: bool = not B.called and (G.has_st(m) or m.hp < G.mx(m) * .5)
		ml.text = ("卡魯：先用招式，讓牠的體力少一點。" if B.foe.hp > G.mx(B.foe) * .55 else "卡魯：就是現在，打開背包丟晨露球！") if B.tut else G.nm(m) + "要怎麼做？" + ("　丟球成功率 %s" % odds() if can_orb() else "")
		var no: bool = B.tr != "" or B.tut; var run := {"cls": "cmd", "h": "逃跑", "off": no}; var o := [{"cls": "cmd", "h": "招式", "pri": 1}, {"cls": "cmd", "h": "背包"}, {"cls": "cmd", "h": "鈴獸"}, {"cls": "cmd", "h": "呼喚名字" if lay() == 0 else "呼喚"} if can else run]
		if can and not no: o.append(run)
		if B.core == B.foe.no: o.append({"cls": "cmd", "h": "喊小焰"})
		var a := 0
		if lay() == 3: # 招式牌：招式直接攤在底部，少按一次
			var mv := _moves(m); a = await pick(mv + o.slice(1)); var mn := mv.size()
			if a < mn: return {"t": "m", "i": a}
			a = a - mn + 1
			if not m.mv.any(func(v): return v[1] > 0): return {"t": "m", "i": -1}
		else: a = await pick(o)
		if a == 0:
			if not m.mv.any(func(v): return v[1] > 0): return {"t": "m", "i": -1}
			ml.text = "要用哪一招？"; var L := _moves(m); L.append({"cls": "back", "h": "返回"}); var i: int = await pick(L)
			if i < m.mv.size(): return {"t": "m", "i": i}
		elif a == 1:
			var L := []
			for k in G.ITEMS:
				if k == "home" or k == "stew" and S.bag[k] < 1: continue
				var x: bool = k == "orb" and (B.tr != "" or B.nc); var ds: String = G.ITEMS[k][1]
				if k == "orb": ds = ("先通過牠的試煉，牠才會讓你丟球。" if B.guard else "牠現在不想跟任何人走。" if B.nc else "這是別人的夥伴，不能丟。") if x else "現在丟，成功率 %s。牠的體力越少、有灼傷麻痺睡眠，越容易成功。" % odds()
				L.append(G.pan.item(k, "%s × %d" % [G.ITEMS[k][0], S.bag[k]], ds, G.pan.dis(G.pan.key(UI.btn("使用"), k), S.bag[k] < 1 or x)))
			var r = await G.pan.ask("背包", L)
			if r == "orb": return {"t": "orb"}
			if r != "x":
				var i: int = await G.pan.pick_mon("要給誰用？", func(q): return G.item_no(r, q))
				if i >= 0: return {"t": "item", "k": r, "i": i}
		elif a == 2:
			var i: int = await G.pan.pick_swap("換誰上場？", func(q): return "牠已經在場上了。" if is_same(q, B.me) else "牠需要休息。" if q.hp <= 0 else "")
			if i >= 0: return {"t": "sw", "i": i}
		elif a < o.size() and o[a].h == "喊小焰": return {"t": "callfoe"}
		elif a == 3 and can:
			B.called = true; await G.hold.call_name("呼喚\n「%s」" % G.nm(m)); m.st = 0; var h := int(G.mx(m) * (.1 + .15 * minf(1, m.bond / 40.0))); m.hp = mini(G.mx(m), m.hp + h); Au.se("heal"); cards(); await msg("%s聽見了你的聲音！體力恢復 %d。" % [G.nm(m), h], 1.3)
		else: return {"t": "run"}
	return {}
## 最終戰：夥伴忘了自己是誰，喊牠的名字
func recall() -> void:
	var m: Dictionary = B.me; var n: String = m.nick if m.nick else G.D[m.no].n; ml.text = "牠看著你，不知道自己是誰。"; await pick([{"cls": "cmd", "h": "喊名字", "pri": 1}]); await G.hold.call_name("喊牠的名字\n「%s」" % n); G.forgot.erase(m.id); m.st = 0; m.hp = mini(G.mx(m), m.hp + int(G.mx(m) * .25)); Au.cry(m.no); mm.go({"glow": 2.2}, .12); cards(); await msg("%s想起來了！" % n, 1.1); mm.go({"glow": 1.0}, .2)
func swap(i: int) -> void:
	var m: Dictionary = G.S.party[i]; mm.wind(.1); await G.wait(.1); mm.go({"a": 0.0, "off": Vector2(-.7, 0), "lean": -.1, "sq": 1.05}, .24, Tween.TRANS_QUAD, Tween.EASE_IN); await G.wait(.25); B.me = m; B.mb = new_st(); B.used[m.id] = 1; cards(); await set_mon(mm, m); await msg("去吧，%s！" % G.nm(m), .6)
func down(e: Mo) -> void: # 晃一下，往後倒
	Au.se("faint"); e.jit = .6; e.go({"rot": -.42, "sq": .8, "off": Vector2(-.12 * e.dir(), .02)}, .34, Tween.TRANS_QUAD, Tween.EASE_IN); get_tree().create_timer(.34).timeout.connect(func(): fx.dust(e, 8); e.go({"a": 0.0, "off": Vector2(-.12 * e.dir(), .1)}, .35))
## o.foe：對手陣列；o.tr：訓練師名字；o.tut：教學；o.nc：不能捕捉。回傳 win／lose／run／catch
func start(o: Dictionary) -> String:
	var S: Dictionary = G.S; G.busy += 1; var lead = null
	for m in S.party: if m.hp > 0: lead = m; break
	if lead == null: G.busy -= 1; return "lose"
	B = {"foes": o.foe, "foe": o.foe[0], "me": lead, "mb": new_st(), "fb": new_st(), "tr": o.get("tr", ""), "used": {lead.id: 1}, "pity": o.get("pity", 0.0), "tut": o.get("tut", false), "sure": o.get("tut", false), "nc": o.get("nc", false), "called": false, "guard": o.get("guard", 0), "ally": null, "yield": o.get("yield", Callable()), "mid": o.get("mid", Callable()), "tick": o.get("tick", Callable()), "core": o.get("core", 0), "fog": o.get("fog", 0.0), "fogi": -1, "forget": o.get("forget", false), "end": "", "calm": 0, "turn": 0}
	Au.play(o.get("bgm", "rival" if B.tr else "battle")); await G.fader.to(true, "", Color("fff8e0")); bg.texture = UI.tex(o.get("bg", G.main.map.battle_bg)); bg.modulate = G.main.tintc.color.lerp(Color.WHITE, .25) if G.S.map != "rift" else Color.WHITE; visible = true; G.main.hud.visible = false
	fm.a = 0; mm.a = 0; fm.im.texture = null; mm.im.texture = null; clear(); ml.text = ""; orb.visible = false; fx.reset(); cz = 1.0; restyle(); fc.set_meta("m", ""); mc.set_meta("m", ""); cards(); G.see(B.foe.no); await G.fader.to(false)
	fm.im.material = Crest.rune(B.foe.no) if B.guard else null
	if B.guard == 1: await advent() # 只有試煉登場一次；之後再來丟球（2）就直接開始
	else: await set_mon(fm, B.foe)
	await msg("%s派出了%s！" % [B.tr, G.nm(B.foe)] if B.tr else ("%s看著你。" if B.guard else "野生的%s出現了！") % G.nm(B.foe), 1.0); await set_mon(mm, B.me); await msg("去吧，%s！" % G.nm(B.me), .65)
	if o.get("ally"): await join(o.ally[0], o.ally[1]); await msg("%s也站了出來！" % o.ally[1], .8)
	var res := ""
	while res == "":
		var a: Dictionary = await ask_act(); var fi := foe_move()
		match a.t:
			"run":
				if B.guard or randf() < G.stat(B.me, B.mb, "spd") / G.stat(B.foe, B.fb, "spd") * .6 + .35: Au.se("run"); await msg("順利離開了。"); res = "run"; break
				await msg("被攔下來了！")
			"orb": if await throw_orb(): res = "catch"; break
			"item": var m: Dictionary = S.party[a.i]; G.use_item(a.k, m); cards(); await msg("%s用了%s。" % [G.nm(m), G.ITEMS[a.k][0]], .9)
			"sw": await swap(a.i)
			"callfoe":
				await G.hold.call_name("喊牠的名字\n「小焰」"); B.calm += 1; Au.cry(B.foe.no); await msg(["牠的耳朵動了一下。", "牠想停下來。可是停不下來。", "牠停住了。牠看著阿嵐。"][B.calm - 1], 1.4)
				if B.calm >= 3: res = "win"; break
		if a.t == "m":
			var q := func(m: Dictionary, i: int) -> int: return 1 if i >= 0 and G.M[m.mv[i][0]].k == "prio" else 0
			var pm: int = q.call(B.me, a.i); var pf: int = q.call(B.foe, fi); var sm: float = G.stat(B.me, B.mb, "spd"); var sf: float = G.stat(B.foe, B.fb, "spd")
			var first: bool = pm > pf if pm != pf else randf() < .5 if sm == sf else sm > sf
			if first: await use_move(true, a.i); await use_move(false, fi)
			else: await use_move(false, fi); await use_move(true, a.i)
		else: await use_move(false, fi)
		if B.ally: await ally_turn()
		B.turn += 1
		if B.turn == 2 and B.mid.is_valid() and B.me.hp > 0: await B.mid.call(); G.dlg.hush()
		if B.tick.is_valid() and B.foe.hp > 0 and B.me.hp > 0: await B.tick.call()
		if B.core == B.foe.no and B.foe.hp > 0: B.foe.hp = maxi(0, B.foe.hp - maxi(1, G.mx(B.foe) / 12)); cards(); fm.go({"glow": 1.8}, .1); await msg("星核燒著牠自己。牠好痛。", .7); fm.go({"glow": 1.0}, .2)
		if B.end != "": res = B.end; break
		for m in [B.me, B.foe]:
			if m.hp > 0 and G.has_st(m) and m.st == "brn": m.hp = maxi(0, m.hp - maxi(1, G.mx(m) / 14)); cards(); await msg(G.nm(m) + "因為灼傷有點痛。", .62)
		if B.foe.hp <= 0:
			if B.tut: B.foe.hp = 1; cards(); await msg("卡魯：差一點就太用力了！現在丟球。", 1.2); continue
			if B.guard == 2: B.foe.hp = 1; cards(); await msg("%s站穩了。牠在等你的球。" % G.nm(B.foe), 1.2); continue
			if B.guard: await msg("%s停下來，點了點頭。" % G.nm(B.foe), 1.2)
			else: down(fm); await msg(G.nm(B.foe) + "沒有力氣了。" if B.tr else "野生的%s跑回草叢裡了。" % G.nm(B.foe), 1.0)
			await award(B.foe)
			if B.guard == 1 and await yield_foe(): continue
			var n = null
			for f in B.foes: if f.hp > 0: n = f; break
			if n == null: res = "win"; break
			B.foe = n; B.fb = new_st(); G.see(n.no); cards(); await set_mon(fm, n); await msg("%s派出了%s！" % [B.tr, G.nm(n)])
		if B.me.hp <= 0:
			down(mm); B.me.st = 0; await msg(G.nm(B.me) + "累倒了，先回來休息。", 1.1)
			if not S.party.any(func(m): return m.hp > 0): res = "lose"; break
			await swap(await G.pan.pick_swap("換誰上場？", func(q): return "牠需要休息。" if q.hp <= 0 else "", false))
	if res == "win":
		var c := 0; for f in B.foes: c += f.lv * (20 if B.tr else 4)
		S.coin += c; Au.se("win"); cheer(mm, 3); await msg("獲得 %d 枚星幣。" % c, 1.0)
	var cat = B.foe if res == "catch" else null
	if cat: await award(cat)
	await G.fader.to(true); visible = false; orb.visible = false; G.main.hud.visible = true; Au.play(G.main.map.bgm)
	for m in S.party: if G.has_st(m) and m.st == "slp": m.st = 0
	await G.fader.to(false)
	if cat: await caught(cat)
	for m in S.party:
		if m.get("evq", 0): 
			m.evq = 0
			if m.hp > 0 and G.can_evo(m) and not m.get("noev", 0): await G.evo.run(m)
	G.busy -= 1; return res
## 通過試煉：同一場打下去，牠吹一口氣，大家的體力都回來，接著就能丟球。沒有球的話到這裡結束
func yield_foe() -> bool:
	if not B["yield"].is_valid(): return false
	await B["yield"].call(); G.dlg.hush(); if G.S.bag.orb < 1: return false
	B.guard = 2; B.nc = false; B.pity = .12; B.foe.st = 0; B.foe.hp = maxi(1, int(G.mx(B.foe) * .35)); B.fb = new_st(); B.mb = new_st()
	var c: int = B.foe.lv * 4; G.S.coin += c; await msg("獲得 %d 枚星幣。" % c, .7)
	Au.se("rest"); fm.go({"glow": 1.9}, .15); cards(); await msg("%s的體力回來了一些。現在可以丟球了！" % G.nm(B.foe), 1.3); fm.go({"glow": 1.0}, .3); fm.settle(.3)
	return true
## 結伴以後不跳視窗：隊伍有空位就直接跟著走，滿了就自己去牧場（選單隨時可以換）。介紹看名冊，名字在「隊伍」或「牧場」裡取
func caught(m: Dictionary) -> void:
	var S: Dictionary = G.S; G.own(m.no); m.bond = 5; m.st = 0; S.f.catches = S.f.get("catches", 0) + 1; m.nick = ""
	G.heal(m)
	if S.party.size() < 6: S.party.append(m); G.toast(G.nm(m) + "加入了隊伍")
	else: S.ranch.append(m)
func lost() -> void:
	var h: Array = G.S.heal; var home: bool = h[0] == "plaza"
	await G.fader.to(true, "夥伴們都累了。\n你抱著牠們，" + ("跑回梅花婆婆那裡。" if home else "跟著鐘聲，走回%s。" % G.main.map_title(h[0]))); await G.wait(1.8); G.heal_all(); await G.main.set_map(h[0], Vector2(h[1], h[2]), 0); await G.fader.to(false)
	if home: await G.dlg.say("meihua", "先別說話，把湯喝完。輸了沒關係，跑回來了就好。")
	Au.se("rest"); await G.dlg.nar("【夥伴們的體力都恢復了。】"); G.dlg.hush()
