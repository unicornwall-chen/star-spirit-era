class_name Crest extends Control
## 守護鈴獸的專屬紋章。每一隻的外圈相同（鐘刻與小鈴鐺），裡面的圖樣跟著牠的屬性與故事（art/crest/編號.webp）。
const KIND := [287, 288, 289, 290, 291, 292, 293, 295, 296, 298, 299, 300]
## 身上由下往上流過的光（地圖和戰鬥共用）
const RUNE := "shader_type canvas_item; uniform vec4 c : source_color; uniform float k = 1.0; varying vec4 m; void vertex(){ m = COLOR; }
void fragment(){
	vec4 t = texture(TEXTURE, UV); vec2 u = UV; float T = TIME;
	float band = pow(.5 + .5 * sin((u.y * 1.4 + T * .32) * 6.283), 3.0);
	vec3 g = c.rgb * band * dot(t.rgb, vec3(.33)) * .34 * k; float a = smoothstep(.35, .9, t.a);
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
## 圖分成兩塊畫：外圈（鐘刻和小鈴鐺）慢慢轉，裡面的圖樣不動。圖比圓大一點，留給光暈
const CUT := {287: 0.715, 288: 0.705, 289: 0.72, 290: 0.755, 291: 0.705, 292: 0.71, 293: 0.715, 295: 0.705, 296: 0.765, 298: 0.71, 299: 0.72, 300: 0.725}
const SEG := 48
static var mesh := {}
static func _mesh(cut: float) -> Array:
	if not mesh.has(cut):
		var p := PackedVector2Array(); var u := PackedVector2Array(); var x := PackedInt32Array()
		for i in SEG + 1: for r: float in [cut, 1.0]: var d := Vector2.from_angle(i * TAU / SEG) * r; p.append(d); u.append(d * .5 + Vector2(.5, .5))
		for i in SEG: var j := i * 2; x.append_array([j, j + 1, j + 3, j, j + 3, j + 2])
		var p2 := PackedVector2Array([Vector2.ZERO]); var u2 := PackedVector2Array([Vector2(.5, .5)]); var x2 := PackedInt32Array()
		for i in SEG + 1: var d := Vector2.from_angle(i * TAU / SEG) * cut; p2.append(d); u2.append(d * .5 + Vector2(.5, .5))
		for i in SEG: x2.append_array([0, i + 1, i + 2])
		mesh[cut] = [p, u, x, p2, u2, x2]
	return mesh[cut]
static func paint(ci: CanvasItem, n: int, o: Vector2, r: float, t_: float, fl: float, ray: bool) -> void:
	if r < 4: return
	var a := tone(n); var b := tone2(n)
	if ray: # 背後的光芒
		ci.draw_set_transform_matrix(_xf(o, t_ * .05, fl))
		for i in 18: var q := i * TAU / 18; var l := r * (1.35 + .22 * sin(t_ * 1.3 + i * 2.1)); ci.draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2.from_angle(q - .075) * l, Vector2.from_angle(q + .075) * l]), PackedColorArray([Color(b, .34), Color(b, 0), Color(b, 0)]))
	ci.draw_set_transform_matrix(_xf(o, 0, fl)); ci.draw_circle(Vector2.ZERO, r, Color(a.darkened(.78), .5)) # 墊一層暗色，雪地上也看得清楚
	var tx := UI.tex("crest/%d" % n); var M := _mesh(CUT[n]); var z := Transform2D(0, Vector2.ONE * r / .943, 0, Vector2.ZERO); var c := Color(1.12, 1.12, 1.12, .9 + .1 * sin(t_ * 1.7)); var cs := PackedColorArray()
	cs.resize(M[0].size()); cs.fill(c); ci.draw_set_transform_matrix(_xf(o, t_ * .1, fl) * z); RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), M[2], M[0], cs, M[1], PackedInt32Array(), PackedFloat32Array(), tx.get_rid())
	cs.resize(M[3].size()); cs.fill(c); ci.draw_set_transform_matrix(_xf(o, 0, fl) * z); RenderingServer.canvas_item_add_triangle_array(ci.get_canvas_item(), M[5], M[3], cs, M[4], PackedInt32Array(), PackedFloat32Array(), tx.get_rid())
	ci.draw_set_transform_matrix(Transform2D.IDENTITY)
