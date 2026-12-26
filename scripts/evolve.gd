extends Control
## 進化畫面。
var im: TextureRect; var tx: Label; var bt: Button; var fl := false; var t := 0.0; var stop := false
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); visible = false
	var g := Gradient.new(); g.colors = PackedColorArray([Color("fff7d8"), Color("3a8c86"), UI.DEEP]); g.offsets = PackedFloat32Array([0, .6, 1])
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(.5, .5); gt.fill_to = Vector2(1.05, 1.05); gt.width = 256; gt.height = 256
	var b := TextureRect.new(); b.texture = gt; b.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; b.stretch_mode = TextureRect.STRETCH_SCALE; b.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(b)
	im = UI.img(null, 0); add_child(im); tx = UI.lab("", 42, Color.WHITE, true, UI.kai); tx.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tx.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tx.add_theme_stylebox_override("normal", UI.box(Color(UI.DEEP, .72), 26, 0, UI.WOOD, 30, 12)); add_child(tx)
	bt = UI.btn("先不要進化", false, 90); bt.pressed.connect(func(): stop = true); add_child(bt)
func _process(dt: float) -> void:
	if not visible: return
	t += dt; var s := minf(size.x * .66, size.y * .48); im.size = Vector2(s, s); im.pivot_offset = im.size / 2; im.position = Vector2((size.x - s) / 2, size.y * .1)
	var k := absf(sin(t * 6.3)) if fl else 0.0; im.modulate = Color(1 + 7 * k, 1 + 7 * k, 1 + 7 * k); im.scale = Vector2.ONE * (1 - .08 * k)
	tx.size = Vector2(minf(size.x - 60, 900), 150); tx.position = Vector2((size.x - tx.size.x) / 2, im.position.y + s + 20)
	bt.size = Vector2(320, 90); bt.position = Vector2(size.x / 2 - 160, tx.position.y + 160)
func run(m: Dictionary) -> void:
	G.busy += 1; stop = false; var o: String = G.nm(m); var to: int = G.D[m.no].to
	im.texture = UI.mon(m.no); fl = false; tx.text = "咦？%s的樣子……" % o; bt.visible = true; visible = true; Au.play("")
	await G.wait(1.4); Au.se("evo"); fl = true
	for i in 18:
		if stop: break
		await G.wait(.2)
	bt.visible = false; fl = false
	if stop:
		m.noev = 1; tx.text = "%s停下來了，牠願意再等等。之後可以在隊伍畫面讓牠進化。" % o; await G.wait(2.4)
	else:
		var f: int = G.mx(m); m.no = to; m.noev = 0; m.hp = maxi(1, m.hp + G.mx(m) - f); G.own(to); im.texture = UI.mon(to); Au.cry(to); Au.se("got")
		tx.text = "恭喜！%s進化成%s了！" % [o, G.D[to].n]; m.bond = mini(100, m.bond + 5); await G.wait(2.8)
	visible = false; Au.play(G.main.map.bgm); G.busy -= 1
