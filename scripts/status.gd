class_name Status
## 戰鬥狀態的顯示：情報框旁的標籤、鈴獸身上的效果、成功時跳出的大字。
const AIL := {"brn": ["灼傷", Color("d9481c"), Color("ffd27a")], "par": ["麻痺", Color("b98a00"), Color("fff2a0")], "slp": ["睡眠", Color("4a63b8"), Color("dfe8ff")]}
const STAT := {"atk": "物攻", "matk": "法攻", "def": "物防", "res": "法防", "spd": "速度", "acc": "命中"}
const UP := Color("1f8a4c"); const DOWN := Color("7a4bb0")

## 小圖示：灼傷火焰、麻痺閃電、睡眠 Z、能力上升／下降箭頭
class Icon extends Control:
	var k := ""; var c := Color.WHITE
	func _init(kind: String, s: float, col := Color.WHITE) -> void:
		k = kind; c = col; custom_minimum_size = Vector2(s, s); mouse_filter = MOUSE_FILTER_IGNORE; size_flags_vertical = SIZE_SHRINK_CENTER
	func _draw() -> void: Status.draw_icon(self, k, size / 2, minf(size.x, size.y) / 2, c)

static func draw_icon(n: CanvasItem, k: String, p: Vector2, r: float, c: Color) -> void:
	var v := PackedVector2Array()
	match k:
		"brn": v = [Vector2(.05, -1), Vector2(.42, -.45), Vector2(.72, .05), Vector2(.66, .55), Vector2(.3, .95), Vector2(-.3, .95), Vector2(-.68, .55), Vector2(-.7, .1), Vector2(-.42, -.2), Vector2(-.22, .08), Vector2(-.12, -.4)]
		"par": v = [Vector2(.3, -1), Vector2(-.6, .15), Vector2(-.08, .15), Vector2(-.3, 1), Vector2(.62, -.22), Vector2(.1, -.22)]
		"slp": v = [Vector2(-.7, -.8), Vector2(.7, -.8), Vector2(.7, -.45), Vector2(-.15, .45), Vector2(.7, .45), Vector2(.7, .8), Vector2(-.7, .8), Vector2(-.7, .45), Vector2(.15, -.45), Vector2(-.7, -.45)]
		"up": v = [Vector2(0, -.95), Vector2(.85, 0), Vector2(.36, 0), Vector2(.36, .9), Vector2(-.36, .9), Vector2(-.36, 0), Vector2(-.85, 0)]
		"down": v = [Vector2(0, .95), Vector2(.85, 0), Vector2(.36, 0), Vector2(.36, -.9), Vector2(-.36, -.9), Vector2(-.36, 0), Vector2(-.85, 0)]
	for i in v.size(): v[i] = p + v[i] * r
	n.draw_colored_polygon(v, c); v.append(v[0]); n.draw_polyline(v, c, 1.2, true)

static func chip(kind: String, t: String, bg: Color, big := false) -> PanelContainer:
	var q := PanelContainer.new(); q.mouse_filter = Control.MOUSE_FILTER_IGNORE; q.add_theme_stylebox_override("panel", UI.box(bg, 13 if not big else 26, 3, Color("fffaf0"), 10 if not big else 24, 1 if not big else 6))
	var r := UI.row([Icon.new(kind, 25 if not big else 46), UI.lab(t, 27 if not big else 46, Color.WHITE, false, UI.bold)], 6 if not big else 12); q.add_child(r); return q
## 目前有哪些狀態：先異常，再能力變化
static func list(m: Dictionary, b: Dictionary) -> Array:
	var a := []
	if G.has_st(m): a.append([m.st, AIL[m.st][0], AIL[m.st][1]])
	for k in STAT:
		var n: int = b.get(k, 0)
		if n: a.append(["up" if n > 0 else "down", "%s %d" % [STAT[k], absi(n)], UP if n > 0 else DOWN])
	return a

## 蓋在鈴獸身上的效果：火苗、電光、Z。狀態解除就消失
class Body extends Control:
	var k := ""; var t := 0.0; var a := 0.0
	func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE
	func _process(dt: float) -> void:
		t += dt; a = move_toward(a, 1.0 if k else 0.0, dt * 4); if k or a > 0: queue_redraw()
	func _draw() -> void:
		if k == "" or size.x < 10: return
		var W := size.x
		match k:
			"brn":
				for i in 7:
					var q := fmod(t * .75 + i * .37, 1.0); var x: float = [.24, .72, .45, .84, .14, .58, .34][i]; var s := W * .052 * sin(minf(1, q * 1.5) * PI * .75 + .3) * (1 - q * .5)
					var p := Vector2(W * (x + sin(t * 3 + i * 2) * .012), W * (.86 - q * .42)); var o := minf(1, q * 6) * (1 - q) * a
					Status.draw_icon(self, "brn", p, s * 1.35, Color(1, .36, .08, o)); Status.draw_icon(self, "brn", p + Vector2(0, s * .3), s * .7, Color(1, .87, .36, o))
			"par":
				for i in 4:
					var u := t * 1.7 + i * .29; var f := fmod(u, 1.0); if f > .34: continue
					var g := floorf(u) * 7.3 + i * 13.1; var c := Vector2(W * (.2 + .6 * absf(sin(g))), W * (.25 + .55 * absf(sin(g * 1.7)))); var d := Vector2.from_angle(g * 3.1); var pts := PackedVector2Array()
					for j in 5: pts.append(c + d * W * .055 * (j - 2) + d.orthogonal() * W * .032 * (1 if j % 2 else -1))
					draw_polyline(pts, Color(.72, .5, 0, a * .8), W * .022, true); draw_polyline(pts, Color(1, .97, .5, a), W * .011, true)
			"slp":
				for i in 3:
					var q := fmod(t * .42 + i / 3.0, 1.0); var p := Vector2(W * (.6 + q * .4 + sin(t * 2 + i) * .012), W * (.5 - q * .24)); var s := W * (.03 + .04 * q); var o := minf(1, q * 5) * (1 - q) * a * 1.4
					Status.draw_icon(self, "slp", p + Vector2(2, 3), s, Color(.12, .16, .4, minf(1, o) * .8)); Status.draw_icon(self, "slp", p, s, Color(.86, .92, 1, minf(1, o)))

## 成功的那一刻：鈴獸身上跳出大標籤，能力變化再加一排往上／往下的箭頭
class Pop extends Control:
	var t := 0.0; var chip: PanelContainer; var k := ""; var c := Color.WHITE; const LIFE := 1.25
	func _init(kind: String, text: String, col: Color, r: Rect2) -> void:
		mouse_filter = MOUSE_FILTER_IGNORE; position = r.position; size = r.size; k = kind; c = col; chip = Status.chip(kind, text, col, true); add_child(chip)
	func _process(dt: float) -> void:
		t += dt * Engine.time_scale / maxf(Engine.time_scale, .001); if t > LIFE: queue_free(); return
		chip.reset_size(); chip.pivot_offset = chip.size / 2; var q := minf(1, t / .16); var s := lerpf(.3, 1.15, q) if q < 1 else lerpf(1.15, 1.0, minf(1, (t - .16) / .1)); chip.scale = Vector2(s, s)
		chip.position = Vector2((size.x - chip.size.x) / 2, size.y * .58 - chip.size.y / 2 - 26 * smoothstep(.2, LIFE, t)); chip.modulate.a = minf(1, (LIFE - t) / .25); queue_redraw()
	func _draw() -> void:
		if k in ["up", "down"]:
			for i in 6:
				var q := clampf((t - i * .06) / .8, 0, 1); if q <= 0 or q >= 1: continue
				var y: float = lerpf(.95, .2, q) if k == "up" else lerpf(.15, .9, q); Status.draw_icon(self, k, Vector2(size.x * [.16, .82, .34, .68, .06, .94][i], size.y * y), size.x * .055, Color(c.lightened(.35), sin(q * PI) * .9))
		else:
			var q := minf(1, t / .5); draw_arc(size / 2, size.x * (.2 + .36 * q), 0, TAU, 64, Color(c.lightened(.4), (1 - q)), 10 * (1 - q) + 1, true)
