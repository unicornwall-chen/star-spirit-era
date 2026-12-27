class_name Crest extends Control
## 守護鈴獸的專屬紋章。每一隻的外圈相同（鐘的刻度），裡面的圖樣跟著牠的屬性與故事。
## [主紋, 幾個, 中心星形的角數]
const KIND := {287: ["flame", 8, 8], 288: ["wave", 7, 7], 289: ["bolt", 6, 6], 290: ["snow", 6, 6], 291: ["rock", 6, 6], 292: ["gear", 8, 8], 293: ["gem", 8, 4], 295: ["wing", 6, 5], 296: ["clock", 12, 12], 298: ["petal", 8, 5], 299: ["twin", 2, 7], 300: ["star", 12, 12]}
## 身上流動的紋路（地圖和戰鬥共用）
const RUNE := "shader_type canvas_item; uniform vec4 c : source_color; uniform float k = 1.0; varying vec4 m; void vertex(){ m = COLOR; }
void fragment(){
	vec4 t = texture(TEXTURE, UV); vec2 u = UV; float T = TIME;
	float f = sin(u.x * 12.0 + sin(u.y * 8.0 + T * .5) * 1.6) + sin(u.y * 14.0 - T * .4 + sin(u.x * 9.0) * 1.4) + sin((u.x + u.y) * 9.0 + T * .3) * .6;
	float w = fwidth(f) + .02; float ln = 1.0 - smoothstep(0.0, .06 + w, abs(fract(f * .8) - .5));
	float band = pow(.5 + .5 * sin((u.y * 1.4 + T * .32) * 6.283), 3.0);
	vec3 g = c.rgb * ln * (.12 + 1.05 * band) * k; float a = smoothstep(.35, .9, t.a);
	COLOR = vec4((t.rgb + g * a) * m.rgb, t.a * m.a);
}"
static var mats := {}
static func rune(no: int) -> ShaderMaterial:
	if not mats.has(no):
		var sh := Shader.new(); sh.code = RUNE; var s := ShaderMaterial.new(); s.shader = sh; s.set_shader_parameter("c", tone(no).lerp(Color.WHITE, .25)); mats[no] = s
	return mats[no]
static func tone(no: int) -> Color: return Fx.COL[G.D[no].ty[0]].lerp(Color.WHITE, .2)
static func tone2(no: int) -> Color: return Fx.COL[G.D[no].ty[-1]].lerp(Color.WHITE, .35)

var no := 0; var t := 0.0; var grow := 1.0; var flat := 1.0; var R := 0.0; var rays := false
func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE
func _process(dt: float) -> void:
	if visible: t += dt; queue_redraw()
func _draw() -> void:
	if not KIND.has(no): return
	var r := R if R > 0 else minf(size.x, size.y) / 2; paint(self, no, size / 2 if R <= 0 else Vector2.ZERO, r * grow, t, flat, rays)

static func _xf(o: Vector2, rot: float, flat_: float) -> Transform2D: return Transform2D(0, o) * Transform2D(Vector2(1, 0), Vector2(0, flat_), Vector2.ZERO) * Transform2D(rot, Vector2.ZERO)
static func paint(ci: CanvasItem, n: int, o: Vector2, r: float, t_: float, fl: float, ray: bool) -> void:
	if r < 4: return
	var a := tone(n); var b := tone2(n); var K: Array = KIND[n]; var w := maxf(1.5, r * .012)
	if ray: # 背後的光芒
		ci.draw_set_transform_matrix(_xf(o, t_ * .05, fl))
		for i in 18: var q := i * TAU / 18; var l := r * (1.35 + .22 * sin(t_ * 1.3 + i * 2.1)); ci.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(q - .075) * l, Vector2.from_angle(q + .075) * l]), PackedColorArray([Color(b, .34), Color(b, 0), Color(b, 0)]))
	ci.draw_set_transform_matrix(_xf(o, 0, fl)); ci.draw_circle(Vector2.ZERO, r, Color(a.darkened(.55), .3)); ci.draw_circle(Vector2.ZERO, r * .62, Color(a, .1))
	# 外圈：慢慢轉的鐘刻
	ci.draw_set_transform_matrix(_xf(o, t_ * .12, fl)); ci.draw_arc(Vector2.ZERO, r, 0, TAU, 72, Color(a, .95), w * 1.7, true); ci.draw_arc(Vector2.ZERO, r * .9, 0, TAU, 72, Color(b, .7), w, true)
	for i in 48: var q := i * TAU / 48; var d := Vector2.from_angle(q); ci.draw_line(d * r * (.905 if i % 4 == 0 else .945), d * r * .99, Color(b, .9 if i % 4 == 0 else .5), w * (1.5 if i % 4 == 0 else .8), true)
	# 中心星形：反著轉
	ci.draw_set_transform_matrix(_xf(o, -t_ * .18, fl)); var p: int = K[2]; var sk := maxi(2, int(p * .4)); var s := PackedVector2Array()
	for i in p: s.append(Vector2.from_angle(i * TAU / p) * r * .52); s.append(Vector2.from_angle((i + sk) % p * TAU / p) * r * .52)
	ci.draw_multiline(s, Color(b, .75), w, true); ci.draw_arc(Vector2.ZERO, r * .53, 0, TAU, 56, Color(a, .85), w * 1.2, true)
	# 主紋：一圈
	var num: int = K[1]
	for i in num:
		var q := i * TAU / num + t_ * .12; ci.draw_set_transform_matrix(_xf(o, 0, fl) * Transform2D(q, Vector2.from_angle(q) * r * .71)); motif(ci, K[0], r * .17, a, b, w, t_ + i * .7)
	if K[0] == "clock": # 兩根指針
		for h in [[.44, -t_ * .9, 1.8], [.3, -t_ * .15, 2.8]]: ci.draw_set_transform_matrix(_xf(o, h[1], fl)); ci.draw_line(Vector2.ZERO, Vector2(r * h[0], 0), Color(b, .95), w * h[2], true)
	if K[0] == "twin":
		for i in 2: var q := t_ * .4 + i * PI; ci.draw_set_transform_matrix(_xf(o, 0, fl) * Transform2D(q, Vector2.from_angle(q) * r * .27)); motif(ci, "star", r * .15, a, b, w, t_ + i * PI)
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
## 單一圖樣，朝外（+x）畫，z＝大小
static func motif(ci: CanvasItem, k: String, z: float, a: Color, b: Color, w: float, t_: float) -> void:
	var f := Color(a, .62 + .25 * sin(t_ * 2.0)); var l := Color(b, .98); var p := PackedVector2Array()
	match k:
		"flame": p = PackedVector2Array([Vector2(1.35, -.18), Vector2(.8, .2), Vector2(.35, .5), Vector2(-.15, .6), Vector2(-.6, .45), Vector2(-.85, .1), Vector2(-.78, -.25), Vector2(-.45, -.5), Vector2(.2, -.62), Vector2(-.02, -.32), Vector2(.12, -.12), Vector2(.6, -.14)])
		"bolt": p = PackedVector2Array([Vector2(1.1, -.1), Vector2(.05, .5), Vector2(.12, .1), Vector2(-1, .4), Vector2(-.1, -.5), Vector2(-.12, -.08)])
		"rock": for i in 6: p.append(Vector2.from_angle(i * TAU / 6) * (.82 if i % 2 else .95))
		"gem": p = PackedVector2Array([Vector2(1.1, 0), Vector2(.1, .5), Vector2(-.8, 0), Vector2(.1, -.5)])
		"wing": p = PackedVector2Array([Vector2(1.2, -.35), Vector2(.7, .25), Vector2(.05, .5), Vector2(-.8, .35), Vector2(-.9, .05), Vector2(-.2, -.05), Vector2(.4, -.3)])
		"petal": for i in 14: var q := i * TAU / 14; p.append(Vector2(cos(q) * .95 + .1, sin(q) * .46 * (1.0 + .5 * cos(q))))
		"star": for i in 8: p.append(Vector2.from_angle(i * TAU / 8) * (1.0 if i % 2 == 0 else .34))
		"gear": for i in 24: p.append(Vector2.from_angle((i + .5) * TAU / 24) * (.92 if i % 4 < 2 else .66))
		"twin": for i in 5: p.append(Vector2.from_angle(-.95 + i * .475) * 1.0); 
		"clock": ci.draw_line(Vector2(-z * .5, 0), Vector2(z * .55, 0), l, w * 2.2, true); ci.draw_circle(Vector2(z * .8, 0), w * 1.6, l); return
		"wave":
			for c in 2:
				var s := PackedVector2Array(); for i in 16: var q := i / 15.0; s.append(Vector2.from_angle(PI * .9 - q * 5.2) * z * (.95 - q * .72) * (1.0 - c * .3) + Vector2(z * .05, 0))
				ci.draw_polyline(s, [l, f][c], w * (1.8 - c * .5), true)
			return
		"snow":
			for i in 6:
				var d := Vector2.from_angle(i * TAU / 6); ci.draw_line(Vector2.ZERO, d * z, l, w * 1.3, true)
				for s in [-1, 1]: ci.draw_line(d * z * .55, d * z * .55 + d.rotated(s * .9) * z * .34, f, w, true)
			return
	if k == "twin": for i in range(4, -1, -1): p.append(Vector2.from_angle(-.95 + i * .475) * Vector2(.62, .72) + Vector2(.08, 0)) # 彎月
	for i in p.size(): p[i] *= z
	ci.draw_colored_polygon(p, f); p.append(p[0]); ci.draw_polyline(p, l, w, true)
	if k == "gear": ci.draw_circle(Vector2.ZERO, z * .3, Color(b, .9))
	elif k == "rock": ci.draw_polyline(PackedVector2Array([Vector2(-.4, -.6) * z, Vector2(.05, -.1) * z, Vector2(-.2, .25) * z, Vector2(.3, .7) * z]), l, w * .8, true)
	elif k == "gem": ci.draw_line(Vector2(.1, .5) * z, Vector2(.1, -.5) * z, l, w * .7, true)
