class_name TitleScreen
extends Control
## 標題畫面：會動的背景、一個字一個字登場的標題、選單。
## 標題字的設計檔在 tools/title/（底字 Kaisei Decol，SIL OFL）。
const BW := 1344.0; const BH := 756.0
const GAP := .4      ## 字與字之間隔幾秒
const LAND := .24    ## 每個字從天上落到定位的時間
const NOTE := [1.0, 1.125, 1.26, 1.498]
static var opened := false  ## 第一次要先點一下，瀏覽器才准播聲音
var clock := 0.0; var t0 := -1.0; var landed := 0; var ready_menu := false; var ring_t := -9.0; var shake := 0.0; var next_ring := 6.0
var world := Node2D.new(); var bg := Sprite2D.new(); var rot: Array[Sprite2D] = []; var air := Node2D.new(); var over := Node2D.new()
var chars: Array[Sprite2D] = []; var base: Array[Vector2] = []; var csize := 1.0; var pop := [-9.0, -9.0, -9.0, -9.0]; var bell := Sprite2D.new()
var bits := []; var burst := []; var birds := []; var bird_t := 5.0
var pal := Sprite2D.new(); var pal_t := 3.0; var pal_v := 0.0; var pal_y := 0.0; var pal_no := 10; var pal_spin := 0.0
var shade := TextureRect.new(); var menu: VBoxContainer; var tip: Label; var land_was := true

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); clip_contents = true
	var back := ColorRect.new(); back.color = UI.DEEP; back.set_anchors_and_offsets_preset(PRESET_FULL_RECT); back.mouse_filter = MOUSE_FILTER_IGNORE; add_child(back); add_child(world)
	bg.texture = UI.tex("title/bg"); bg.centered = false; bg.scale = Vector2(.5, .5); var sm := ShaderMaterial.new(); sm.shader = load("res://scenes/title_bg.gdshader"); sm.set_shader_parameter("m1", UI.tex("title/m1")); sm.set_shader_parameter("m2", UI.tex("title/m2")); bg.material = sm; world.add_child(bg)
	for d in [[Vector2(227, 436.5), .5], [Vector2(604.2, 482.4), .326]]:
		var r := Sprite2D.new(); r.texture = UI.tex("title/rotor"); r.position = d[0]; r.scale = Vector2(d[1], d[1]); r.modulate = Color(.97, .95, .9); world.add_child(r); rot.append(r)
	pal.visible = false; world.add_child(pal); world.add_child(air); air.draw.connect(_draw_air)
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0, .52, 1]); gr.colors = PackedColorArray([Color(UI.DEEP, 0), UI.DEEP, UI.DEEP]); var gt := GradientTexture2D.new(); gt.gradient = gr; gt.width = 4; gt.height = 64; gt.fill_from = Vector2.ZERO; gt.fill_to = Vector2(0, 1)
	shade.texture = gt; shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shade.stretch_mode = TextureRect.STRETCH_SCALE; shade.mouse_filter = MOUSE_FILTER_IGNORE; add_child(shade)
	for i in 4:
		var c := Sprite2D.new(); c.texture = UI.tex("title/t%d" % (i + 1)); c.visible = false; var m := ShaderMaterial.new(); m.shader = load("res://scenes/title_char.gdshader"); c.material = m; add_child(c); chars.append(c); base.append(Vector2.ZERO)
	bell.texture = UI.tex("title/bell"); bell.offset = Vector2(0, 84 - 36); bell.position = Vector2(31.6, 51.2); chars[1].add_child(bell)
	add_child(over); over.draw.connect(_draw_over)
	tip = UI.lab("點一下開始", 48, Color.WHITE, false, UI.kai); tip.add_theme_stylebox_override("normal", UI.box(Color(UI.DEEP, .72), 50, 3, UI.GOLD, 56, 12)); add_child(tip); tip.visible = not opened
	for i in 26: _bit(true)
	land_was = size.x > size.y; build_menu(); _process(0); if opened: t0 = clock + .5
func intro_done() -> bool: return t0 >= 0 and clock > t0 + GAP * 3 + LAND + .35
## 畫面點一下：開始 → 跳過登場 → 之後可以點標題字和飛過的鈴獸
func tap(p: Vector2) -> void:
	if t0 < 0: opened = true; tip.visible = false; t0 = clock + .15; Au.se("ok"); return
	if not intro_done(): t0 = clock - GAP * 3 - LAND - .4; return
	for i in 4:
		if chars[i].position.distance_to(p) < 100 * csize * 2.2: _hit(i, .5); return
	if pal.visible and (world.transform * pal.position).distance_to(p) < 90: Au.cry(pal_no); pal_spin = 1.0; _spark(world.transform * pal.position, 10, 180)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == 1: tap(e.position); accept_event()
func _unhandled_input(e: InputEvent) -> void:
	if is_visible_in_tree() and G.busy == 0 and e is InputEventKey and e.pressed and not e.echo and not ready_menu: tap(Vector2(-999, -999)); get_viewport().set_input_as_handled()

func build_menu() -> void:
	if menu: menu.queue_free()
	var land := size.x > size.y; menu = VBoxContainer.new(); menu.add_theme_constant_override("separation", 16); menu.modulate.a = 1.0 if ready_menu else 0.0; add_child(menu)
	var l: int = G.last_slot(); var s: Dictionary = G.read_save(l) if l >= 0 else {}; if s: G.S.opt = s.opt
	var w := clampf(size.x * .36, 420, 560) if land else minf(560, size.x * .8); var h := 92 if land else 108
	if s: menu.add_child(_b("繼續冒險\n第 %d 格・%s・%d 隻夥伴" % [l + 1, G.main.map_title(s.map), s.party.size()], true, func(): G.slot = l; G.main.start_game(s), 116 if land else 130, w))
	else: menu.add_child(_b("開始冒險", true, G.pan.restart, h, w))
	if s: var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 14); r.add_child(_b("重新開始", false, G.pan.restart, h, (w - 14) / 2)); r.add_child(_b("選擇存檔", false, G.pan.saves, h, (w - 14) / 2)); menu.add_child(r)
	else: menu.add_child(_b("用存檔碼讀取", false, G.pan.load_code, h, w))
	var f := UI.lab("序章到第八章 試玩版", 24, Color.WHITE); f.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; f.add_theme_constant_override("outline_size", 8); f.add_theme_color_override("font_outline_color", UI.DEEP); menu.add_child(f)
	_lock()
func _lock() -> void:
	for b in menu.find_children("*", "Button", true, false): b.disabled = false; b.mouse_filter = MOUSE_FILTER_STOP if ready_menu else MOUSE_FILTER_IGNORE; b.focus_mode = FOCUS_ALL if ready_menu else FOCUS_NONE
func _b(t: String, pri: bool, f: Callable, h: int, w: float) -> Button:
	var b := UI.btn(t, pri, h, 35); b.custom_minimum_size.x = w; var hx: Color = UI.GOLD if pri else UI.WOOD
	for k in ["normal", "hover", "pressed"]: var x: StyleBoxFlat = UI.theme.get_stylebox(k, "Pri" if pri else "Button").duplicate(); x.set_corner_radius_all(28); x.set_border_width_all(4); x.border_width_bottom = 8; x.border_color = hx; x.shadow_color = Color(0, .08, .06, .35); x.shadow_size = 10; x.shadow_offset = Vector2(0, 5); b.add_theme_stylebox_override(k, x)
	b.pressed.connect(func(): if G.busy == 0 and ready_menu: Au.se("ok"); f.call()); return b

func _process(dt: float) -> void:
	dt = minf(dt, .1); clock += dt; var W := size.x; var H := size.y; var land := W > H; if land != land_was: land_was = land; build_menu.call_deferred()
	# 背景：橫式填滿，直式對準主角；一開場鏡頭慢慢拉遠
	var z := 1.0 + .07 * exp(-maxf(0, clock) * .55); var k: float; var p := Vector2.ZERO
	if land: k = maxf(W / BW, H / BH) * z; p = Vector2((W - BW * k) * .5, (H - BH * k) * .5)
	else: k = H * .84 / BH * z; p = Vector2(clampf(W * .5 - BW * k * .295, W - BW * k, 0), 0)
	shake = maxf(0, shake - dt * 26); world.scale = Vector2(k, k); world.position = p + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake; (bg.material as ShaderMaterial).set_shader_parameter("t", clock + 20)
	shade.visible = not land; shade.position = Vector2(0, H * .62); shade.size = Vector2(W, H * .38 + 2)
	rot[0].rotation = clock * .55; rot[1].rotation = clock * .8 + .6
	_layout_chars(W, H, land); _chars(dt)
	if t0 < 0: tip.reset_size(); tip.position = Vector2((W - tip.size.x) / 2, H * .78); tip.modulate.a = .72 + .28 * sin(clock * 3.2)
	if not ready_menu and intro_done(): ready_menu = true; _lock(); if G.main.kb: menu.get_child(0).grab_focus()
	menu.modulate.a = move_toward(menu.modulate.a, 1.0 if ready_menu else 0.0, dt * 3); menu.reset_size()
	var off := (1 - menu.modulate.a) ** 2 * 50; menu.position = Vector2(W * .7 - menu.size.x / 2 if land else (W - menu.size.x) / 2, H - menu.size.y - (22 if land else 60) - G.main.safe_bottom + off)
	_air(dt); _pal(dt); air.queue_redraw(); over.queue_redraw()
func _layout_chars(W: float, H: float, land: bool) -> void:
	if land:
		var s := minf(W * .138, H * .35); csize = s / 496 * 1.22; var x := W * .685 - s * 1.5; var y := H * .27
		for i in 4: base[i] = Vector2(x + s * [0.0, 1.03, 2.0, 3.0][i], y + s * [.02, -.05, .1, -.04][i])
	else:
		var s := minf(W * .43, H * .21); csize = s / 496 * 1.12
		for i in 4: base[i] = Vector2(W * .5 + s * [-.53, .5, -.42, .56][i], H * .13 + s * [-.05, .05, .9, .98][i])
## 每個字：從上面落下、彈一下，之後輕輕浮動
func _chars(dt: float) -> void:
	var idle := intro_done(); var sw := fmod(clock - t0 - 2.2, 7.0) * .9 if idle else -1.0
	for i in 4:
		var c := chars[i]; var u := clock - t0 - GAP * i if t0 >= 0 else -1.0; c.visible = u > 0; if u <= 0: continue
		var s := 1.0; var y := 0.0; var a := 1.0
		if u < LAND: var q := u / LAND; s = lerpf(2.1, 1.0, q * q); y = -120 * (1 - q); a = minf(1, q * 2.5)
		elif landed <= i: landed = i + 1; _hit(i, 1.0)
		var e: float = clock - pop[i]; var sq := exp(-5.5 * e) * cos(e * 19) * .17 if e < 2 else 0.0
		var f := minf(1, maxf(0, u - .9)); c.scale = Vector2(s * (1 + sq), s * (1 - sq)) * csize; c.position = base[i] + Vector2(0, y + sin(clock * 1.6 + i * .9) * 4 * f); c.rotation = sin(clock * 1.1 + i * 1.7) * .012 * f; c.modulate.a = a
		var m: ShaderMaterial = c.material; m.set_shader_parameter("flash", exp(-7 * e) * .9 if e < 1.5 else 0.0); m.set_shader_parameter("sweep", sw * 1.1 - i * .55 - .2 if idle else -1.0)
	if idle:
		next_ring -= dt; if next_ring < 0: next_ring = randf_range(7, 11); ring_t = clock
	var r := clock - ring_t; bell.rotation = sin(r * 6.2) * exp(-r * .75) * .42 + sin(clock * 1.9) * .035
func _hit(i: int, power: float) -> void:
	pop[i] = clock; Au.se("bell", NOTE[i] * 1.25, -3 if power == 1.0 else -7); if i == 1: ring_t = clock
	if power == 1.0: shake = 7
	_spark(base[i], int(20 * power) + 4, 420); burst.append({"k": 2, "p": base[i], "v": Vector2.ZERO, "t": 0.0, "l": .55, "s": 190 * csize * 2, "r": 0.0, "w": 0.0, "c": Color("ffe9a8")})
func _spark(p: Vector2, n: int, v: float) -> void:
	for j in n:
		var a := randf() * TAU; burst.append({"k": j % 3 / 2, "p": p + Vector2.from_angle(a) * 40, "v": Vector2.from_angle(a) * randf_range(.35, 1) * v, "t": 0.0, "l": randf_range(.7, 1.3), "s": randf_range(7, 15), "r": randf() * TAU, "w": randf_range(-6, 6), "c": [Color("ffe08a"), Color("fff7d6"), Color("9be07a")][j % 3]})

# ---------- 空中的東西：飄絮、花瓣、落葉、光點、鳥、飛過的鈴獸 ----------
func _bit(any := false) -> void:
	var k := randi() % 4; var b := {"k": k, "r": randf() * TAU, "w": randf_range(-1.2, 1.2), "ph": randf() * 9, "t": 0.0, "l": 60.0, "s": randf_range(.7, 1.25)}
	match k:
		0: b.p = Vector2(randf_range(-40, BW * .8), randf_range(330, BH)); b.v = Vector2(randf_range(16, 34), randf_range(-13, -5))
		1: b.p = Vector2(randf_range(-60, BW * .7), randf_range(-60, 200)); b.v = Vector2(randf_range(22, 42), randf_range(14, 26))
		2: b.p = Vector2(randf_range(640, 1040), randf_range(130, 240)); b.v = Vector2(randf_range(8, 26), randf_range(18, 30)); b.l = 16.0
		3: b.p = Vector2(randf_range(0, BW), randf_range(430, BH)); b.v = Vector2(randf_range(-5, 5), randf_range(-12, -4)); b.l = randf_range(5, 10)
	if any: b.p += b.v * randf_range(0, 14); b.t = randf() * minf(b.l, 9) * .6
	bits.append(b)
func _air(dt: float) -> void:
	for b in bits: b.t += dt; b.p += (b.v + Vector2(sin(clock * .9 + b.ph) * 9, cos(clock * 1.3 + b.ph) * 6)) * dt; b.r += b.w * dt
	bits = bits.filter(func(b): return b.t < b.l and b.p.x < BW + 40 and b.p.y > -80 and b.p.y < BH + 40)
	while bits.size() < 34: _bit()
	for b in burst: b.t += dt; b.p += b.v * dt; b.v = b.v * exp(-2.4 * dt) + Vector2(0, 120 * dt if b.k == 1 else 40 * dt); b.r += b.w * dt
	burst = burst.filter(func(b): return b.t < b.l)
	bird_t -= dt
	if bird_t < 0:
		bird_t = randf_range(13, 20); var o := Vector2(-40, randf_range(150, 250)); for i in 5: birds.append({"p": o + Vector2(-i * 17 - randf() * 8, (i % 2 * 2 - 1) * i * 6), "v": Vector2(46, -5), "f": randf() * 6})
	for b in birds: b.p += b.v * dt
	birds = birds.filter(func(b): return b.p.x < BW + 60)
func _pal(dt: float) -> void:
	if not pal.visible:
		pal_t -= dt; if pal_t < 0:
			pal_no = [10, 46, 103].pick_random(); pal.texture = UI.mon(pal_no); pal_v = randf_range(52, 74); pal_y = randf_range(300, 380); pal.position = Vector2(-50, pal_y); pal.flip_h = not pal_no in G.bat.FACE_RIGHT; var s := 74.0 / pal.texture.get_width(); pal.scale = Vector2(s, s); pal.visible = true
		return
	pal_spin = maxf(0, pal_spin - dt * 1.4); pal.position.x += pal_v * dt * (1 + pal_spin * 2); pal.position.y = pal_y + sin(clock * 2.1) * 14 - absf(sin(clock * 5.2)) * 5 - sin(pal_spin * PI) * 40; pal.rotation = sin(clock * 2.1) * .09 + pal_spin * TAU
	if pal.position.x > BW + 60: pal.visible = false; pal_t = randf_range(7, 13)
func _leaf(n: Node2D, p: Vector2, r: float, s: float, c: Color) -> void:
	n.draw_set_transform(p, r, Vector2(s, s * (.55 + .45 * absf(sin(r * 1.7))))); n.draw_colored_polygon(PackedVector2Array([Vector2(-1, 0), Vector2(-.45, -.42), Vector2(.3, -.4), Vector2(1, 0), Vector2(.3, .4), Vector2(-.45, .42)]), c); n.draw_line(Vector2(-1, 0), Vector2(.9, 0), c.darkened(.25), .12)
func _draw_air() -> void:
	for b in birds:
		var f := sin(clock * 9 + b.f) * 4; air.draw_set_transform(b.p, 0, Vector2.ONE); air.draw_polyline(PackedVector2Array([Vector2(-8, -f), Vector2(-3.5, -1.5 - f * .3), Vector2.ZERO, Vector2(3.5, -1.5 - f * .3), Vector2(8, -f)]), Color(.23, .25, .32, .75), 1.7, true)
	for b in bits:
		var a := minf(1, minf(b.t / 1.2, (b.l - b.t) / 1.2))
		match b.k:
			0:
				air.draw_set_transform(b.p, sin(clock * .8 + b.ph) * .35, Vector2(b.s, b.s)); air.draw_line(Vector2(0, 9), Vector2.ZERO, Color(1, .97, .85, .85 * a), .8, true)
				for i in 7: var q := Vector2.from_angle(-PI / 2 + (i - 3) * .36) * 8; air.draw_line(Vector2.ZERO, q, Color(1, 1, 1, .85 * a), .7, true); air.draw_circle(q, .8, Color(1, 1, 1, .9 * a))
				air.draw_circle(Vector2(0, 9.5), 1.1, Color(.55, .42, .25, a))
			1: _leaf(air, b.p, b.r, 5.5 * b.s, Color(1, .93, .9, .95 * a))
			2: _leaf(air, b.p, b.r, 6 * b.s, Color(.62, .78, .3, .95 * a))
			3:
				var g := a * (.45 + .55 * sin(clock * 2.4 + b.ph)); if g > 0: air.draw_set_transform(b.p, 0, Vector2(b.s, b.s)); air.draw_circle(Vector2.ZERO, 6, Color(1, .95, .55, .13 * g)); air.draw_circle(Vector2.ZERO, 3.4, Color(1, .96, .62, .3 * g)); air.draw_circle(Vector2.ZERO, 1.5, Color(1, 1, .88, g))
	# 浮空城頂端的星光
	var y := 91.5 - sin((clock + 20) * .8) * 7.6; var s := .75 + .35 * sin(clock * 2.6) + .1 * sin(clock * 7.3); air.draw_set_transform(Vector2(378, y), 0, Vector2(s, s))
	for r in [0.0, PI / 2]: var d := Vector2.from_angle(r); var n := d.orthogonal(); air.draw_colored_polygon(PackedVector2Array([d * 21, n * 1.8, -d * 21, -n * 1.8]), Color(1, .97, .82, .85))
	air.draw_circle(Vector2.ZERO, 8, Color(1, .95, .7, .25)); air.draw_circle(Vector2.ZERO, 3.6, Color(1, 1, .95, .95)); air.draw_set_transform(Vector2.ZERO)
func _draw_over() -> void:
	for b in burst:
		var q: float = b.t / b.l; var c: Color = b.c; c.a = 1 - q * q
		if b.k == 2: over.draw_set_transform(b.p); over.draw_arc(Vector2.ZERO, b.s * (.35 + .8 * sqrt(q)), 0, TAU, 64, Color(c, (1 - q) * .8), 10 * (1 - q) + 1, true)
		elif b.k == 1: _leaf(over, b.p, b.r, b.s * 1.2, Color(Color("8fd06a"), c.a))
		else:
			over.draw_set_transform(b.p, b.r, Vector2.ONE * b.s * (1 - q * .6)); var v := PackedVector2Array(); for i in 8: v.append(Vector2.from_angle(i * PI / 4) * (1.0 if i % 2 == 0 else .32))
			over.draw_colored_polygon(v, c)
	over.draw_set_transform(Vector2.ZERO)
