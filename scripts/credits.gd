class_name Credits extends Control
## 片尾名單：鏡頭從風鈴村一路往上，左邊依序出現名冊上每一隻結伴過的鈴獸。
signal done
const MAPS := ["plaza2", "road", "moss", "lake", "canyon2", "gear", "snow", "tower2", "altar"]
const TEXT := [["", "喚名之森", 78], ["", "", 20], ["企劃・圖片・音樂製作", "WALLDY STUDIO", 40], ["劇本・程式・部分配樂", "Claude", 40], ["圖片與音樂工具", "Grok　Gemini", 36], ["遊戲引擎", "Godot Engine", 36], ["字型", "Noto Sans CJK　霞鶩文楷　Kaisei Decol", 32], ["", "", 40],
	["登場人物", "星羽　阿嵐　小璃\n靜蘭　白羽婆　梅花婆婆　澄海博士　卡魯　小笛\n林葉　清瀾　小杰　豆子　赤鋼　女工頭\n小風　小輪　雷莎　麵包店老闆娘　阿密\n雪音　溫奶奶　霧夜　莫爾　克勞斯　安雅", 34], ["", "", 20], ["永遠的敲鐘人", "陸遠　蘇晴", 42], ["守了五年的", "古木翁", 42], ["抱了一百年的", "阿斯特", 42], ["", "", 60], ["", "謝謝你，\n一個一個喊出牠們的名字。", 46], ["", "", 60]]
var t := 0.0; var a := TextureRect.new(); var b := TextureRect.new(); var col: VBoxContainer; var mi := TextureRect.new(); var mn: Label; var mons := []; var ended := false; var idx := -1; var len := 82.0; var skip: Button
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); clip_contents = true; G.busy += 1; Au.play("credits")
	for n in 300: if G.has(n + 1): mons.append(n + 1)
	var bg := ColorRect.new(); bg.color = UI.DEEP; bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(bg)
	for r in [a, b]: r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; add_child(r)
	var sh := ColorRect.new(); sh.color = Color(.03, .1, .1, .58); sh.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(sh)
	col = VBoxContainer.new(); col.add_theme_constant_override("separation", 26); add_child(col)
	for x in TEXT:
		var v := []; if x[0]: v.append(UI.lab(x[0], 27, Color("ffe3a1")))
		if x[1]: v.append(UI.lab(x[1], x[2], Color.WHITE, true, UI.kai))
		else: var s := Control.new(); s.custom_minimum_size.y = x[2]; v.append(s)
		for l in v: if l is Label: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(UI.col(v, 2))
	mi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; mi.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; add_child(mi); mn = UI.lab("", 34, Color.WHITE, false, UI.kai); mn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; mn.add_theme_constant_override("outline_size", 10); mn.add_theme_color_override("font_outline_color", UI.DEEP); add_child(mn)
	skip = UI.btn("跳過", false, 60, 26); skip.pressed.connect(finish); add_child(skip); skip.modulate.a = .75
func finish() -> void:
	if ended: return
	ended = true; G.busy -= 1; done.emit()
func _process(dt: float) -> void:
	t += dt; var W := size.x; var H := size.y; var land := W > H; var n := MAPS.size(); var each := len / n; var i := mini(n - 1, int(t / each)); var k := t / each - i
	if i != idx: idx = i; a.texture = UI.tex("map/" + MAPS[i]); b.texture = UI.tex("map/" + MAPS[mini(n - 1, i + 1)])
	var hh := maxf(H * 1.34, W * .5625 * 1.12) # 比畫面高，慢慢往上帶
	a.size = Vector2(W, hh); a.position = Vector2(0, lerpf(H - hh, 0, clampf(k + .08, 0, 1))); b.size = a.size; b.position = Vector2(0, lerpf(H - hh, 0, .0 + maxf(0, k - .92))); b.modulate.a = smoothstep(.92, 1.0, k) if i < n - 1 else 0.0
	var cw := W * (.56 if land else .92); col.size = Vector2(cw, 0); col.position = Vector2(W * .4 if land else W * .04, lerpf(H + 20, -col.size.y + H * .42, clampf(t / len, 0, 1)))
	if mons: # 名冊上的每一隻，依序出現
		var q := clampf(t / (len - 3), 0, .9999) * mons.size(); var j := int(q); var f := q - j; var s := minf(W * .3, H * .5) if land else W * .34
		mi.texture = UI.mon(mons[j]); mi.size = Vector2(s, s); mi.position = Vector2(W * .2 - s / 2 if land else W * .06, H * .27 if land else H - s - 110); var al := 1.0 if mons.size() > 60 else clampf(minf(f, 1 - f) * 7, 0, 1); mi.modulate.a = al; mn.modulate.a = al; mn.text = G.D[mons[j]].n; mn.size = Vector2(s + 160, 44); mn.position = Vector2(mi.position.x - 80, mi.position.y + s + 6)
	skip.reset_size(); skip.position = Vector2(W - skip.size.x - 24, H - skip.size.y - 20 - G.main.safe_bottom)
	if t > len + 4.0: finish()
