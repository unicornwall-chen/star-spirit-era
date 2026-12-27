class_name Fx extends Control
## 招式演出。每一招＝「屬性」決定顏色、形狀、聲音，「種類」決定動作，所以每招看起來都不一樣。
const COL := [Color("ff7a2a"), Color("3aa0f0"), Color("5fbf3a"), Color("ffd52e"), Color("4fd0b4"), Color("a8794a"), Color("a5e4ff"), Color("ffe27a"), Color("7a3fc0"), Color("b9c4d2"), Color("ff6fb8"), Color("b49af0")]
const HOT := [Color("fff0a0"), Color("d8f4ff"), Color("e6ffb0"), Color("fffbd8"), Color("eafff8"), Color("e8cfa4"), Color("ffffff"), Color("fffdf0"), Color("d79bff"), Color("ffffff"), Color("ffe4f4"), Color("f4ecff")]
var mir := 1.0 ## 專屬圖都畫成朝右；敵人出招時左右翻面
var own := "" ## 這一招的專屬圖（art/fx/招式代號.webp），沒有就用屬性圖
var bat; var glow := Control.new(); var P := []; var S := []; var beam := {}; var cut := {}; var shake := 0.0; var dim := 0.0; var dim_to := 0.0; var flash := 0.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	glow.mouse_filter = MOUSE_FILTER_IGNORE; glow.set_anchors_and_offsets_preset(PRESET_FULL_RECT); var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; glow.material = m; glow.show_behind_parent = true; add_child(glow); glow.draw.connect(_draw_glow)
func reset() -> void: P.clear(); S.clear(); beam = {}; cut = {}; shake = 0; dim = 0; dim_to = 0; flash = 0
func _process(dt: float) -> void:
	shake = move_toward(shake, 0, dt * 46); dim = move_toward(dim, dim_to, dt * 3.2); flash = move_toward(flash, 0, dt * 2.6)
	for q in P: q.t += dt; q.v += q.g * dt; q.v *= pow(q.drag, dt * 60); q.p += q.v * dt; q.r += q.w * dt
	P = P.filter(func(q): return q.t < q.life)
	for s in S: s.t += dt
	S = S.filter(func(s): return s.t < s.life)
	if beam: beam.t += dt; if beam.t > beam.life: beam = {}
	if cut: cut.t += dt; if cut.t > cut.life: cut = {}
	queue_redraw(); glow.queue_redraw()

# ---------- 粒子 ----------
func one(p: Vector2, v: Vector2, ty: int, size: float, life: float, g := Vector2.ZERO, drag := 1.0, shape := -1) -> void:
	P.append({"p": p, "v": v, "ty": ty, "s": size, "life": life, "t": 0.0, "g": g, "drag": drag, "r": randf() * TAU, "w": randf_range(-6, 6), "sh": ty if shape < 0 else shape})
func burst(p: Vector2, ty: int, n: int, sp: float, size := 22.0, up := 0.0) -> void:
	for i in n: one(p, Vector2.from_angle(randf() * TAU) * sp * randf_range(.35, 1) - Vector2(0, up), ty, size * randf_range(.6, 1.3), randf_range(.4, .8), Vector2(0, 500 if ty in [1, 2, 5, 9] else -160 if ty == 0 else 0), .95)
func pic(ty: int, p: Vector2, a: float, b: float, life := .6, spin := .5) -> void: S.append({"k": "pic", "tex": own if own else "fx/%d" % ty, "ty": ty, "p": p, "a": a, "b": b, "life": life, "t": 0.0, "r": randf_range(-.07, .07) if own else randf_range(-.4, .2), "w": spin * (.1 if own else 1.0), "m": mir if own else 1.0})
func ring(ty: int, p: Vector2, a: float, b: float, life := .45, flat := 1.0, width := 14.0) -> void: S.append({"k": "ring", "ty": ty, "p": p, "a": a, "b": b, "life": life, "t": 0.0, "f": flat, "w": width})
func slash(ty: int, p: Vector2, r: float, ang: float, life := .26) -> void: S.append({"k": "slash", "ty": ty, "p": p, "a": r, "r": ang, "life": life, "t": 0.0})
func lines(ty: int, a: Vector2, b: Vector2) -> void:
	for i in 12: S.append({"k": "line", "ty": ty, "p": a + Vector2(randf_range(-90, 90), randf_range(-110, 110)), "q": b + Vector2(randf_range(-60, 60), randf_range(-80, 80)), "life": randf_range(.18, .32), "t": -randf() * .08})
func _col(ty: int, a := 1.0) -> Color: return Color(COL[ty], a)
func _draw() -> void:
	for q in P:
		var k: float = 1.0 - q.t / q.life; var a := minf(1, k * 2.2); var s: float = q.s * (.55 + .45 * k); draw_set_transform(q.p, q.r if q.sh in [2, 4, 5, 6, 8, 9, 10] else 0.0); _shape(q.sh, s, _col(q.ty, a), Color(HOT[q.ty], a))
	draw_set_transform(Vector2.ZERO)
	for s in S:
		if s.t < 0: continue
		var k: float = s.t / s.life
		if s.k == "slash": _slash(s, k, 1.5, _col(s.ty, .95 * (1 - k * k))); _slash(s, k, .55, Color(HOT[s.ty], 1 - k * k))
	if cut:
		var k: float = cut.t / cut.life; var o := smoothstep(0, .15, k) * (1 - smoothstep(.85, 1, k)); var y := size.y * .4; var h := 150.0 * o
		draw_colored_polygon(PackedVector2Array([Vector2(0, y - h * .75), Vector2(size.x, y - h * 1.05), Vector2(size.x, y + h * .75), Vector2(0, y + h * 1.05)]), Color(COL[cut.ty].darkened(.62), .9))
		draw_line(Vector2(0, y - h * .75), Vector2(size.x, y - h * 1.05), HOT[cut.ty], 5); draw_line(Vector2(0, y + h * 1.05), Vector2(size.x, y + h * .75), HOT[cut.ty], 5)
		var fs := 78; var w := UI.kai.get_string_size(cut.n, 0, -1, fs).x; draw_string(UI.kai, Vector2((size.x - w) / 2 + lerpf(120, -40, k), y + 26), cut.n, 0, -1, fs, Color(1, 1, 1, o))
	if flash > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(1, 1, 1, minf(1, flash)))
func _slash(s: Dictionary, k: float, w: float, c: Color) -> void:
	var o: Vector2 = s.p - Vector2(cos(s.r), sin(s.r) * .55).rotated(s.r * .4) * s.a * .85 # 讓刀光劃過身體中央
	var pts := PackedVector2Array(); var n := 14; var a0: float = s.r - 1.15; var sweep := 2.3 * minf(1, k * 2.6)
	for i in n + 1: pts.append(o + Vector2(cos(a0 + sweep * i / n), sin(a0 + sweep * i / n) * .55).rotated(s.r * .4) * s.a)
	for i in range(n, -1, -1):
		var t := float(i) / n; pts.append(o + Vector2(cos(a0 + sweep * t), sin(a0 + sweep * t) * .55).rotated(s.r * .4) * s.a * (1 - .2 * w * sin(t * PI)))
	if sweep > .1: draw_colored_polygon(pts, c)
func _draw_glow() -> void:
	for q in P:
		var k: float = 1.0 - q.t / q.life; glow.draw_circle(q.p, q.s * 1.1, Color(COL[q.ty], .16 * k))
	for s in S:
		if s.t < 0: continue
		var k: float = s.t / s.life; var c: Color = COL[s.ty]; var h: Color = HOT[s.ty]
		match s.k:
			"pic":
				var r: float = lerpf(s.a, s.b, 1 - pow(1 - k, 2.5)); glow.draw_set_transform(s.p, s.r + s.w * k, Vector2(s.m, 1)); glow.draw_texture_rect(UI.tex(s.tex), Rect2(-r / 2, -r / 2, r, r), false, Color(1, 1, 1, smoothstep(0, .12, k) * (1 - smoothstep(.62, 1, k)))); glow.draw_set_transform(Vector2.ZERO)
			"fly":
				for g in [[.16, .25], [.08, .5], [0.0, 1.0]]: # 後面拖兩個淡淡的殘影
					var u := clampf(k - g[0], 0, 1); glow.draw_set_transform(s.p.lerp(s.q, u), s.r); glow.draw_texture_rect(UI.tex(s.tex), Rect2(-s.a / 2, -s.a / 2, s.a, s.a), false, Color(1, 1, 1, g[1] * smoothstep(0, .1, k))); glow.draw_set_transform(Vector2.ZERO)
			"ring":
				var r: float = lerpf(s.a, s.b, 1 - pow(1 - k, 2)); glow.draw_set_transform(s.p, 0, Vector2(1, s.f)); glow.draw_arc(Vector2.ZERO, r, 0, TAU, 48, Color(c, 1 - k), s.w * (1 - k * .6), true); glow.draw_arc(Vector2.ZERO, r * .93, 0, TAU, 48, Color(h, .7 * (1 - k)), s.w * .4, true); glow.draw_set_transform(Vector2.ZERO)
			"line":
				var a: Vector2 = s.p.lerp(s.q, clampf(k * 1.6 - .5, 0, 1)); var b: Vector2 = s.p.lerp(s.q, minf(1, k * 1.8)); glow.draw_line(a, b, Color(c, 1 - k), 9); glow.draw_line(a, b, Color(h, 1 - k), 3)
	if beam:
		var k: float = beam.t / beam.life; var w: float = beam.w * smoothstep(0, .18, k) * (1 - smoothstep(.72, 1, k)) * (1 + .12 * sin(beam.t * 70)); var e: Vector2 = beam.a.lerp(beam.b, smoothstep(0, .2, k)); var c: Color = COL[beam.ty]
		for m in [[1.9, .22], [1.25, .5], [.7, .9]]: glow.draw_line(beam.a, e, Color(c, m[1]), w * m[0]); glow.draw_circle(beam.a, w * m[0] * .55, Color(c, m[1])); glow.draw_circle(e, w * m[0] * .75, Color(c, m[1]))
		glow.draw_line(beam.a, e, HOT[beam.ty], w * .4)
## 每個屬性自己的碎片形狀
func _shape(sh: int, s: float, c: Color, h: Color) -> void:
	match sh:
		0: draw_colored_polygon(PackedVector2Array([Vector2(0, -s * 1.3), Vector2(s * .62, -s * .1), Vector2(s * .5, s * .5), Vector2(0, s * .75), Vector2(-s * .5, s * .5), Vector2(-s * .62, -s * .1)]), c); draw_circle(Vector2(0, s * .22), s * .32, h)
		1: draw_colored_polygon(PackedVector2Array([Vector2(0, -s), Vector2(s * .55, s * .05), Vector2(-s * .55, s * .05)]), c); draw_circle(Vector2(0, s * .22), s * .58, c); draw_circle(Vector2(-s * .16, s * .08), s * .18, h)
		2: draw_colored_polygon(PackedVector2Array([Vector2(-s, 0), Vector2(-s * .3, -s * .48), Vector2(s * .5, -s * .3), Vector2(s, 0), Vector2(s * .4, s * .34), Vector2(-s * .4, s * .42)]), c); draw_line(Vector2(-s * .9, 0), Vector2(s * .8, 0), h, maxf(1.5, s * .1))
		3:
			var p := PackedVector2Array([Vector2(-s * .2, -s * 1.5), Vector2(s * .35, -s * .4), Vector2(-s * .25, -s * .1), Vector2(s * .3, s * 1.4)]); draw_polyline(p, c, s * .42); draw_polyline(p, h, s * .16)
		4: draw_arc(Vector2.ZERO, s * 1.3, -.2, 2.3, 12, c, s * .28); draw_arc(Vector2.ZERO, s * 1.15, .1, 2.0, 12, h, s * .1)
		5: draw_colored_polygon(PackedVector2Array([Vector2(-s * .9, -s * .2), Vector2(-s * .2, -s * .85), Vector2(s * .75, -s * .55), Vector2(s * .9, s * .35), Vector2(s * .1, s * .85), Vector2(-s * .75, s * .5)]), c.darkened(.2)); draw_colored_polygon(PackedVector2Array([Vector2(-s * .6, -s * .2), Vector2(-s * .15, -s * .65), Vector2(s * .5, -s * .4), Vector2(0, 0)]), h)
		6:
			for i in 3: var d := Vector2.from_angle(i * PI / 3) * s; draw_line(-d, d, c, s * .22); draw_line(-d * .8, d * .8, h, s * .1)
		7, 11: draw_colored_polygon(PackedVector2Array([Vector2(0, -s * 1.3), Vector2(s * .24, -s * .24), Vector2(s * 1.3, 0), Vector2(s * .24, s * .24), Vector2(0, s * 1.3), Vector2(-s * .24, s * .24), Vector2(-s * 1.3, 0), Vector2(-s * .24, -s * .24)]), c); draw_circle(Vector2.ZERO, s * .3, h)
		8: draw_circle(Vector2.ZERO, s * .75, Color(c, c.a * .75)); draw_circle(Vector2(s * .25, -s * .2), s * .5, Color(.12, .04, .2, c.a))
		9: draw_colored_polygon(PackedVector2Array([Vector2(-s * 1.4, 0), Vector2(0, -s * .3), Vector2(s * 1.4, 0), Vector2(0, s * .3)]), c); draw_line(Vector2(-s, 0), Vector2(s, 0), h, s * .12)
		10: draw_colored_polygon(PackedVector2Array([Vector2(0, -s * 1.3), Vector2(s * .5, -s * .4), Vector2(s * .3, s), Vector2(-s * .3, s), Vector2(-s * .5, -s * .4)]), c); draw_colored_polygon(PackedVector2Array([Vector2(0, -s * 1.3), Vector2(s * .1, s), Vector2(-s * .3, s), Vector2(-s * .5, -s * .4)]), h)
		20: draw_string(UI.kai, Vector2(-s * .5, s * .5), "Z", 0, -1, int(s * 1.8), c); 
		21: draw_colored_polygon(PackedVector2Array([Vector2(0, -s), Vector2(s, 0), Vector2(s * .4, 0), Vector2(s * .4, s), Vector2(-s * .4, s), Vector2(-s * .4, 0), Vector2(-s, 0)]), c)
		22: draw_colored_polygon(PackedVector2Array([Vector2(0, s), Vector2(s, 0), Vector2(s * .4, 0), Vector2(s * .4, -s), Vector2(-s * .4, -s), Vector2(-s * .4, 0), Vector2(-s, 0)]), c)
		23: draw_rect(Rect2(-s, -s * .32, s * 2, s * .64), c); draw_rect(Rect2(-s * .32, -s, s * .64, s * 2), c)
		24: draw_circle(Vector2.ZERO, s * 1.7, Color(c, c.a * .4))
		25: for i in 5: draw_circle(Vector2.from_angle(i * 1.257) * s * .55 * (1 if i % 2 else .7), s * (1.5 - i * .16), Color(.86, .8, .68, c.a * .11)) # 塵土：幾團疊在一起的淡霧

# ---------- 招式 ----------
func mid(e: Control) -> Vector2: return e.position + e.size * Vector2(.5, .56)
func w(t: float) -> void: await G.wait(t)
func hit(ty: int, p: Vector2, big: float, sh := 6.0) -> void: pic(ty, p, big * .4, big * 1.3); burst(p, ty, 12, 520, big * .05); shake = maxf(shake, sh)
## 平常不放圖的招式（先制、強化、治癒、弱化、異常），有專屬圖時才多放一張
func extra(p: Vector2, z: float) -> void: if own: pic(0, p, z * .5, z * 1.15, .8, .15)
## 腳邊揚起塵土
func dust(e: Mo, n: int) -> void:
	var f := e.position + Vector2(e.size.x * (.5 + e.off.x), e.size.y * .95)
	for i in n: one(f + Vector2(randf_range(-.3, .3) * e.size.x, 0), Vector2(randf_range(-230, 230), randf_range(-130, -20)), 5, e.size.x * randf_range(.03, .075), randf_range(.35, .65), Vector2(0, -40), .93, 25)
## 撲過去：前傾、拉長，後腳踢起塵土
func rush(a: Mo, to: Vector2, d := .13) -> void: dust(a, 5); a.go({"off": to, "sq": 1.1, "lean": .24, "th": .1, "glow": 1.0, "a": 1.0}, d, Tween.TRANS_QUAD, Tween.EASE_IN)
## 跳回原位
func home(a: Mo, d := .3) -> void:
	var st := a.striking; a.go(Mo.REST, d, Tween.TRANS_QUAD, Tween.EASE_IN_OUT); a.strike(st) # 出招姿勢留到落地才收
	a.leap(.24, d); get_tree().create_timer(d).timeout.connect(func(): dust(a, 3); a.sq = .88; a.settle(.24))
## 沒打中：對手往後一閃
func miss(v: Dictionary, a: Mo, d: Mo) -> void:
	a.wind(.13); await w(.14); Au.se("thr", 1.2)
	if v.k in ["p1", "p2", "p3", "prio", "x"]: rush(a, dash(a, d, .42), .13)
	else: a.go({"lean": .2, "th": .12, "sq": 1.05}, .1); _shot(v.t, mid(a), mid(d) + Vector2(a.dir() * d.size.x * .3, -d.size.y * .5), .32, 40, d.size.x * .08)
	await w(.07); Au.se("run", 1.4); d.go({"off": Vector2(-.3 * d.dir(), 0), "lean": -.2, "sq": .92}, .12, Tween.TRANS_QUAD, Tween.EASE_OUT); d.leap(.2, .26); await w(.22); home(a, .24); dust(d, 4); d.settle(.34); await w(.2)
func dash(a, d, k := .56) -> Vector2: return (mid(d) - mid(a)) / a.size * k
## 播放一招；回傳時剛好是「打中」的瞬間
func play(v: Dictionary, a: Mo, d: Mo) -> void:
	var ty: int = v.t; var A := mid(a); var B := mid(d); var z := d.size.x; var k: String = v.k; dim_to = .38; own = "fx/" + v.id if ResourceLoader.exists("res://art/fx/%s.webp" % v.get("id", "")) else ""
	mir = 1.0 if A.x <= B.x else -1.0
	match k:
		"m1" when own: # 有專屬圖：整張圖飛過去
			a.wind(.13); a.glow = 1.6; Au.se("t%d" % ty); pic(ty, A, a.size.x * .25, a.size.x * .6, .3, 0); await w(.13); a.go({"lean": .22, "th": .14, "sq": 1.06, "off": Vector2(.05 * a.dir(), 0), "glow": 1.0}, .08); fly(v.id, A, B, z * .72, .34); await w(.3); a.settle(.3); hit(ty, B, z * .95)
		"m1": # 三連射
			a.wind(.13); a.glow = 1.5; Au.se("t%d" % ty); await w(.12)
			for i in 3: a.go({"lean": .2, "th": .13, "sq": 1.05, "off": Vector2(.04 * a.dir(), 0)}, .04); get_tree().create_timer(.05).timeout.connect(func(): a.go({"lean": -.02, "th": 0.0, "sq": .95, "off": Vector2(-.02 * a.dir(), 0)}, .05)); _shot(ty, A, B + Vector2(randf_range(-.14, .14), randf_range(-.14, .14)) * z, .26, (i - 1) * 90.0, z * .09); await w(.1)
			a.settle(.3); await w(.18); hit(ty, B, z * .95)
		"p1", "x": # 衝上去連抓三下
			a.wind(.14); await w(.15); rush(a, dash(a, d), .13); await w(.13)
			for i in 3: a.go({"off": dash(a, d) + Vector2(.05 * a.dir(), [0, -.05, .02][i]), "lean": [.3, .06, .34][i], "th": [.16, .02, .18][i], "sq": [1.0, 1.08, .94][i]}, .05); d.jit = .5; slash(ty, B + Vector2(0, (i - 1) * z * .1), z * .56, [-.5, .6, -.1][i] + (PI if i == 1 else 0.0)); burst(B, ty, 5, 420, z * .05); Au.se("weak", .9 + i * .15); shake = 5; await w(.09)
			Au.se("t%d" % ty); pic(ty, B, z * .3, z * .9, .4); home(a)
		"prio": # 瞬間穿過
			a.wind(.07, .7); await w(.07); a.go({"a": .15, "glow": 2.4, "lean": .3}, .05); dust(a, 6); lines(ty, A, B); if own: fly(v.id, A, B, z * .8, .2)
			Au.se("run", 1.5); await w(.12); a.go({"off": dash(a, d, .7), "a": 1.0, "glow": 1.0}, .05); await w(.06)
			slash(ty, B, z * .7, -.6, .3); slash(ty, B, z * .7, .7 + PI, .3); Au.se("t%d" % ty, 1.3); extra(B, z); burst(B, ty, 10, 700, z * .045); shake = 7; home(a, .24)
		"m2": # 蓄力後從天而降
			_gather(ty, A, a.size.x); a.go({"glow": 1.7, "k": 1.06, "air": .16, "lean": -.12, "sq": 1.08}, .28); Au.se("buff"); await w(.36); a.go({"glow": 1.0, "k": 1.0, "air": 0.0, "lean": .22, "th": .14, "sq": .88}, .09, Tween.TRANS_QUAD, Tween.EASE_IN); Au.se("t%d" % ty)
			for i in 9: var q := B + Vector2(randf_range(-.42, .42), randf_range(-.1, .32)) * z; _shot(ty, q + Vector2(randf_range(-120, 120), -size.y * .55), q, .24, 0, z * .1); await w(.06)
			a.settle(.35); await w(.16); shake = 12; hit(ty, B, z * 1.15, 13); ring(ty, B + Vector2(0, z * .3), z * .1, z * .75, .5, .35)
		"p2": # 跳起來重踩
			a.wind(.18, 1.5); await w(.18); dust(a, 7); a.strike(true); bat.zoom(1.05, d, .3); a.go({"off": Vector2(dash(a, d).x * .7, dash(a, d).y - .46), "k": 1.1, "sq": 1.16, "lean": .1, "rot": -.12}, .26, Tween.TRANS_QUAD, Tween.EASE_OUT); Au.se("thr", .8); await w(.3); a.go({"off": dash(a, d, .7), "k": 1.0, "sq": 1.1, "lean": .1, "rot": .16}, .09, Tween.TRANS_QUAD, Tween.EASE_IN); await w(.09); a.go({"sq": .72, "rot": 0.0, "lean": 0.0}, .04); d.go({"sq": .7}, .05)
			var f := B + Vector2(0, z * .34); ring(ty, f, z * .1, z * .95, .5, .3, 26); ring(ty, f, z * .05, z * .6, .4, .3, 16); shake = 17; Au.se("t%d" % ty, .75); Au.se("hit", .7)
			for i in 20: one(f + Vector2(randf_range(-.5, .5) * z, 0), Vector2(randf_range(-160, 160), randf_range(-900, -350)), ty, z * .055 * randf_range(.7, 1.5), .75, Vector2(0, 1700))
			pic(ty, B, z * .4, z * 1.15); await bat.stop(.06); home(a, .34)
		"m3": # 光束
			_gather(ty, A, a.size.x * 1.2); bat.zoom(1.05, a, .35); a.jit = .5; a.go({"glow": 2.0, "lean": -.2, "sq": .9, "off": Vector2(-.05 * a.dir(), 0)}, .35); Au.se("buff", .8); await w(.42); bat.zoom(1.03, null, .1); a.go({"lean": .2, "th": .16, "sq": 1.0, "off": Vector2(-.1 * a.dir(), 0)}, .07); beam = {"a": A, "b": B, "ty": ty, "t": 0.0, "life": .75, "w": z * .2}; Au.se("t%d" % ty, .8); shake = 9; await w(.12)
			for i in 5: burst(B, ty, 6, 620, z * .05); shake = 10; a.jit = .5; d.jit = .8; d.go({"off": Vector2(-.02 * i * d.dir(), 0), "lean": -.05 * i}, .07); await w(.08)
			a.settle(.35); hit(ty, B, z * 1.35, 14)
		"p3": # 殘影亂舞再一記重擊
			a.wind(.12); await w(.12); bat.zoom(1.07, d, .3)
			for i in 4: d.jit = .6; lines(ty, A if i == 0 else B + Vector2.from_angle(i * 2.1) * z * .8, B); a.go({"off": dash(a, d, .66) + Vector2.from_angle(i * 1.9) * .35, "a": .6, "lean": .3 if i % 2 else -.1, "sq": 1.1}, .07); a.strike(true); slash(ty, B, z * .6, i * 1.4, .22); Au.se("weak", 1.1 + i * .12); burst(B, ty, 5, 520, z * .045); shake = 6; await w(.11)
			a.go({"off": Vector2(dash(a, d).x, dash(a, d).y - .36), "a": 1.0, "k": 1.12, "lean": -.2, "sq": 1.12, "rot": -.2}, .14); a.strike(true); await w(.17); a.go({"off": dash(a, d, .66), "k": 1.0, "lean": .34, "th": .16, "rot": .12, "sq": .94}, .07); await w(.07); Au.se("t%d" % ty, .7); slash(ty, B, z * .95, -1.2, .4); ring(ty, B, z * .1, z * .9); hit(ty, B, z * 1.4, 20); await bat.stop(.08); home(a, .34)
		"ult": # 全場變暗、招式名、漩渦、爆發
			dim_to = .78; Au.se("sup", .7); cut = {"n": v.n, "ty": ty, "t": 0.0, "life": 1.05}; bat.zoom(1.1, a, .5); a.jit = .5; a.go({"glow": 1.8, "k": 1.12, "air": .22, "lean": -.12, "sq": 1.08}, .5); await w(.8); a.jit = 1; await w(.15); bat.zoom(1.05, null, .12); a.go({"air": .1, "lean": .28, "th": .18, "sq": 1.02}, .08); Au.se("t%d" % ty, .7)
			for i in 34: var an := i * .55; var q := Vector2.from_angle(an) * z * (1.15 - i * .018); one(B + q, -q * 2.2 + q.orthogonal() * 2.6, ty, z * .06, .55, Vector2.ZERO, .985); d.jit = .7; if i % 3 == 0: await w(.045)
			flash = 1.0; Au.se("sup", .8); shake = 26; pic(ty, B, z * .6, z * 2.6, 1.0, 1.4); pic(ty, B, z * .3, z * 1.7, .8, -1.2); for i in 3: ring(ty, B, z * .1, z * (1.0 + i * .45), .5 + i * .16, 1, 24)
			burst(B, ty, 46, 1050, z * .065); await bat.stop(.09); a.air = 0; a.leap(.2, .3); a.settle(.4)
		"buff":
			Au.se("t%d" % ty, 1.2); a.go({"sq": .84, "glow": 1.3}, .12); await w(.12); a.go({"glow": 1.6, "sq": 1.14, "k": 1.08, "lean": -.06}, .16, Tween.TRANS_BACK, Tween.EASE_OUT); a.jit = .5; extra(A, a.size.x)
			for i in 3: ring(ty, A + Vector2(0, a.size.y * (.32 - i * .24)), a.size.x * .5, a.size.x * .56, .6, .28, 12); await w(.13); for j in 5: one(A + Vector2(randf_range(-.42, .42) * a.size.x, a.size.y * .3), Vector2(0, randf_range(-420, -260)), ty, a.size.x * .05, .8, Vector2.ZERO, 1.0, 21)
			a.settle(.35)
		"heal":
			a.go({"sq": .94, "glow": 1.25}, .3)
			extra(A, a.size.x)
			for i in 4: ring(2, A + Vector2(0, a.size.y * .32), a.size.x * .2, a.size.x * .55, .6, .28, 10); await w(.11); for j in 5: one(A + Vector2(randf_range(-.42, .42) * a.size.x, randf_range(-.1, .35) * a.size.y), Vector2(0, randf_range(-240, -130)), 2 if j % 2 else ty, a.size.x * .035, .9, Vector2.ZERO, 1.0, 23 if j % 2 else -1)
			a.leap(.12, .26); a.settle(.3)
		"debuff":
			a.wind(.12, .7); await w(.12); a.go({"lean": .16, "th": .1, "sq": 1.04}, .08); Au.se("t%d" % ty, .8)
			for i in 3: _shot(ty, A, B, .22, (i - 1) * 60.0, z * .07); await w(.07)
			a.settle(.3); await w(.14); extra(B, z); d.go({"sq": .84, "lean": -.08}, .3)
			for i in 3: ring(ty, B + Vector2(0, z * (-.3 + i * .24)), z * .56, z * .4, .5, .28, 12); await w(.11); for j in 5: one(B + Vector2(randf_range(-.42, .42), -.35) * z, Vector2(0, randf_range(260, 420)), ty, z * .05, .7, Vector2.ZERO, 1.0, 22)
			d.settle(.3)
		"ctrl": a.wind(.12, .7); await w(.12); a.go({"lean": .16, "th": .1, "sq": 1.04}, .1); extra(B, z); d.jit = .4; await _ctrl(v.e, ty, A, B, z); a.settle(.3)
	dim_to = 0.0
## 專屬圖裡，招式原本朝哪個方向飛（度）。之後的圖都畫成朝右＝0
const HEAD := {"fire_m1": 140.0, "water_m1": -20.0, "grass_m1": -45.0, "wind_m1": 45.0, "crystal_m1": -14.0}
func fly(id: String, a: Vector2, b: Vector2, s: float, life: float) -> void:
	var r := (b - a).angle() - deg_to_rad(HEAD.get(id, 0.0)); S.append({"k": "fly", "tex": own, "ty": 0, "p": a, "q": b, "a": s, "r": 0.0 if id in ["electric_m1", "earth_m1", "light_m1", "spirit_m1"] else r, "life": life, "t": 0.0})
func _shot(ty: int, a: Vector2, b: Vector2, life: float, bend: float, s: float) -> void:
	var n := (b - a).orthogonal().normalized() * bend; var tw := create_tween(); var o := {"n": 0}
	tw.tween_method(func(t: float):
		var p := a.lerp(b, t) + n * sin(t * PI); o.n += 1; one(p, (b - a).normalized() * 60, ty, s * (1.15 if o.n % 2 else .8), .2, Vector2.ZERO, .9), 0.0, 1.0, life)
	tw.tween_callback(func(): burst(b, ty, 4, 380, s * .6); shake = maxf(shake, 4))
func _gather(ty: int, p: Vector2, s: float) -> void:
	ring(ty, p, s * .7, s * .12, .4, 1, 10)
	for i in 18: var q := Vector2.from_angle(randf() * TAU) * s * randf_range(.5, .8); one(p + q, -q * 2.5, ty, s * .04, .38)
func _ctrl(e: String, ty: int, A: Vector2, B: Vector2, z: float) -> void:
	Au.se("t%d" % ty, .9)
	match e:
		"slp":
			for i in 16: one(A.lerp(B, .1) + Vector2(randf_range(-40, 40), 0), (B - A) * randf_range(1.0, 1.5) + Vector2(0, randf_range(-140, 60)), ty, z * .035, .8, Vector2(0, 60), .985); if i % 2: await w(.03)
			for i in 3: one(B + Vector2(z * (.1 + i * .1), -z * (.2 + i * .1)), Vector2(40, -110), 11, z * (.07 + i * .025), 1.1, Vector2.ZERO, 1.0, 20); await w(.16)
		"brn":
			for i in 22: var an := i * .5; one(B + Vector2(cos(an) * .4, .3 - i * .025) * z, Vector2(0, -150), 0, z * .06, .55); if i % 2: await w(.03)
		"par":
			for i in 6:
				for j in 4: one(B + Vector2(randf_range(-.42, .42), randf_range(-.42, .38)) * z, Vector2.ZERO, 3, z * .075, .16)
				shake = 5; await w(.08)
		"acc":
			for i in 14: one(B + Vector2(randf_range(-.5, .5), randf_range(-.45, .2)) * z, Vector2(randf_range(-50, 50), -20), ty, z * .13, 1.0, Vector2.ZERO, 1.0, 24); await w(.035)
		"spd2":
			for i in 26: var an := i * .62; one(B + Vector2(cos(an) * .5, .35 - i * .03) * z, Vector2(-sin(an) * 420, -30), ty, z * .06, .4); if i % 2: await w(.025)
		_:
			for i in 4: ring(ty, A.lerp(B, .15 + i * .25), z * .1, z * .4, .5, 1, 16); await w(.09)
			for i in 12: one(B + Vector2.from_angle(i * .52) * z * .5, Vector2.from_angle(i * .52) * -160, 8, z * .06, .7)
			await w(.2)
