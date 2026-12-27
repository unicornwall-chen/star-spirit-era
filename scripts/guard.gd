class_name Guard extends Node2D
## 守護鈴獸的演出：掠過地面的影子、一閃而過的剪影，還有舞台上的光圈。
const FLAT := "shader_type canvas_item; uniform vec4 c : source_color; uniform float soft = 1.0; varying float al; void vertex(){ al = COLOR.a; }
void fragment(){
	vec2 q = UV + soft * vec2(sin(UV.y * 17.0 + TIME * 2.1), cos(UV.x * 13.0 + TIME * 1.7)) * .007; vec4 t = textureLod(TEXTURE, q, 1.0); float a = 0.0;
	for (int i = 0; i < 8; i++) { float r = float(i) * .7854; a += textureLod(TEXTURE, q + vec2(cos(r), sin(r)) * .016 * soft, 2.0).a; }
	float l = dot(t.rgb, vec3(.3, .59, .11)); vec3 k = mix(c.rgb, c.rgb * (.35 + 1.25 * l), soft); float low = mix(1.0, 1.0 - smoothstep(.62, .98, UV.y), soft);
	COLOR = vec4(k, mix(t.a, a / 8.0 * (.5 + .5 * t.a), soft) * low * c.a * al);
}"
var ring := 0.0; var col := Color.WHITE; var t := randf() * 6.0

static func shape(no: int, w: float, c: Color, soft := 1.0) -> Sprite2D:
	var s := Sprite2D.new(); s.texture = UI.tex("mon/%d" % no); s.scale = Vector2.ONE * w / s.texture.get_width()
	var sh := Shader.new(); sh.code = FLAT; var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("c", c); m.set_shader_parameter("soft", soft); s.material = m; return s
## 影子從地上滑過去（在人物腳下）
static func pass_by(no: int, at: Vector2, h: float) -> void:
	var s := shape(no, h * 6.5, Color(.02, .06, .14, .42), 0.0); s.scale.y *= .55; s.position = at + Vector2(900, 190); s.modulate.a = 0; G.main.map.add_child(s)
	Au.cry(no); var w := s.create_tween().set_parallel(); w.tween_property(s, "position", at + Vector2(-900, -150), 3.4).set_trans(Tween.TRANS_SINE); w.tween_property(s, "modulate:a", 1.0, .7); w.tween_property(s, "modulate:a", 0.0, .7).set_delay(2.7)
	await w.finished; s.queue_free()
## 剪影慢慢浮出來，看了一眼，又不見了
static func rise(no: int, at: Vector2, h: float, c: Color) -> void:
	var side := -1.0 if at.x > 700 else 1.0; var s := shape(no, h * 3.4, c); s.flip_h = (side < 0) != (no in G.bat.FACE_RIGHT)
	s.position = Vector2(at.x + side * h * 2.6, maxf(at.y - h * 1.5, h * 1.9)); s.modulate.a = 0; s.z_index = 3; G.main.actors.add_child(s); var k := s.scale; s.scale = k * .82
	Au.cry(no); var w := s.create_tween(); w.tween_property(s, "modulate:a", 1.0, .9); w.parallel().tween_property(s, "scale", k, 1.6).set_trans(Tween.TRANS_SINE); w.tween_interval(.5); w.tween_property(s, "modulate:a", 0.0, .9); w.parallel().tween_property(s, "position:y", s.position.y - h * .4, .9)
	await w.finished; s.queue_free()
## 牠腳下的紋章與往上飄的光點；身上有流動的紋路
static func stage(a: Actor, no: int, h: float) -> void:
	var g := Guard.new(); g.no = no; g.ring = h * 1.9; g.col = Crest.tone(no); a.add_child(g); a.move_child(g, 0); a.spr.material = Crest.rune(no)
var no := 0
func _process(dt: float) -> void: t += dt; queue_redraw()
func _draw() -> void:
	Crest.paint(self, no, Vector2.ZERO, ring, t, .5, false)
	for i in 14: # 往上飄的光點
		var f := fmod(t * .22 + i * .37, 1.0); var x := sin(i * 2.4 + t * .5) * ring * .8; draw_circle(Vector2(x, cos(i * 1.7) * ring * .35 - f * ring * 2.1), 3.4 * (1 - f * .5), Color(col.lerp(Color.WHITE, .4), sin(f * PI) * .9))
