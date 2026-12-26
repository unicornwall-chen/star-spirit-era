class_name Lights extends Control
## 接住光點：不是戰鬥，不會失敗。光點慢慢飄下來，點一下或把手指移過去就接住，每一個裡面有一句話。
signal done
const WORDS := ["「她走的那天早上，我們才剛吵過架。」", "「我那時候應該牽緊他的手。」", "「奶奶教我唱過一首歌，我只記得第一句。」", "「囝囝，你只來了七天，可是媽媽記得你的重量。」", "「小狗在門口等了三天。第四天，我們陪牠一起等。」", "「我說過，長大要還你一顆糖。」", "「搬家那天，我忘了跟河說再見。」", "「我把牠的碗洗乾淨，收在最上面的櫃子。」", "「爸，我後來有考上。」", "「你先睡。燈我會留著。」"]
var L := []; var got := 0; var t := 0.0; var next := .6; var hold := 0.0; var lab: Label; var tip: Label; var over := false; var pops := []; var tex: GradientTexture2D
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); G.busy += 1
	var g := Gradient.new(); g.offsets = PackedFloat32Array([0, .18, .45, 1]); g.colors = PackedColorArray([Color(1, 1, .95), Color(1, .93, .68, .95), Color(1, .8, .45, .28), Color(1, .75, .4, 0)]); tex = GradientTexture2D.new(); tex.gradient = g; tex.fill = GradientTexture2D.FILL_RADIAL; tex.fill_from = Vector2(.5, .5); tex.fill_to = Vector2(1, .5); tex.width = 128; tex.height = 128
	lab = UI.lab("", 44, Color.WHITE, true, UI.kai); lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lab.add_theme_constant_override("outline_size", 14); lab.add_theme_color_override("font_outline_color", Color(UI.DEEP, .9)); lab.mouse_filter = MOUSE_FILTER_IGNORE; add_child(lab)
	tip = UI.lab("", 32, Color.WHITE); tip.add_theme_stylebox_override("normal", UI.box(Color(UI.DEEP, .75), 30, 0, UI.WOOD, 30, 8)); tip.mouse_filter = MOUSE_FILTER_IGNORE; add_child(tip)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed or e is InputEventMouseMotion and e.button_mask: reach(e.position, 92)
func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_accept") and L: reach(L[0].p, 10) # 用鍵盤時，接最早的那一個
func reach(p: Vector2, r: float) -> void:
	if over: return
	for l in L:
		if l.p.distance_to(p) < r and l.a > .4 and hold < .35:
			L.erase(l); pops.append({"p": l.p, "t": 0.0}); lab.text = WORDS[got]; lab.modulate.a = 0; hold = 1.5; got += 1; Au.se("find", .8 + got * .05, -3)
			if got >= WORDS.size(): over = true; L.clear(); finish()
			return
func finish() -> void: await G.wait(4.0); G.busy -= 1; done.emit()
func _process(dt: float) -> void:
	t += dt; next -= dt; hold = maxf(0, hold - dt); lab.modulate.a = move_toward(lab.modulate.a, 1.0, dt * 2.5)
	if next < 0 and L.size() < 4 and got + L.size() < WORDS.size(): next = 1.1; L.append({"p": Vector2(randf_range(.14, .86) * size.x, size.y * .1), "s": randf() * 6, "a": 0.0, "v": randf_range(46, 66)})
	for l in L:
		l.a = minf(1, l.a + dt); l.p += Vector2(sin(t * 1.3 + l.s) * 34, l.v) * dt
		if l.p.y > size.y * .7: l.v = -absf(l.v) # 沒接到也不會不見，會再飄回去
		if l.p.y < size.y * .1: l.v = absf(l.v)
	for q in pops: q.t += dt
	pops = pops.filter(func(q): return q.t < .9)
	lab.size = Vector2(minf(size.x - 80, 1300), 0); lab.position = Vector2((size.x - lab.size.x) / 2, size.y * .78 - lab.size.y / 2)
	tip.text = "伸手接住光點（%d／%d）" % [got, WORDS.size()]; tip.reset_size(); tip.position = Vector2((size.x - tip.size.x) / 2, 22); tip.visible = not over; queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(.1, .08, .2, .34)); draw_rect(Rect2(0, size.y * .66, size.x, size.y * .34), Color(.06, .1, .12, .3))
	for l in L: var r: float = 62 + sin(t * 3 + l.s) * 6; draw_texture_rect(tex, Rect2(l.p - Vector2(r, r), Vector2(r, r) * 2), false, Color(1, 1, 1, l.a))
	for q in pops: var k: float = q.t / .9; var r := 60 + 200 * k; draw_texture_rect(tex, Rect2(q.p - Vector2(r, r), Vector2(r, r) * 2), false, Color(1, 1, 1, (1 - k) * .9)); draw_arc(q.p, 40 + 150 * k, 0, TAU, 48, Color(1, .92, .6, 1 - k), 4, true)
