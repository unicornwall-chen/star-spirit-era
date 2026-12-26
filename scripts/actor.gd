class_name Actor extends Node2D
## 地圖上的人物、鈴獸、寶箱，或看不見的互動點。
var id := ""
var lb := ""                 # 互動按鈕文字
var act := Callable()        # 互動時做的事
var near := 70.0             # 多近可以互動
var solid := 0.0             # 佔地半徑（0＝可以穿過）
var npc := false
var dir := 0                 # 0 下 1 上 2 左 3 右
var going := false
var height := 90.0
var sheet := false
var spr: Sprite2D
var hop := 0.0
var shadow := 0.0
var base := 1.0
var mark: Label
var t := randf() * 6.0
# 野生鈴獸用
var no := 0; var lv := 0; var area: PackedVector2Array; var vel := Vector2.ZERO; var wait := 0.0; var cool := 0.0

func setup(path: String, h: float, is_sheet := false, sh := 0.22) -> Actor:
	height = h; sheet = is_sheet; shadow = h * sh
	spr = Sprite2D.new(); spr.texture = UI.tex(path); add_child(spr)
	if sheet:
		spr.hframes = 4; spr.vframes = 4; base = h * 1.06 / 256.0
	else: base = h / spr.texture.get_height()
	spr.scale = Vector2(base, base); _pose()
	return self

func set_mark(s: String) -> void:
	if mark: mark.queue_free(); mark = null
	if s == "": return
	mark = UI.lab(s, 64, Color("ffd75e")); mark.add_theme_constant_override("outline_size", 18)
	mark.add_theme_color_override("font_outline_color", UI.INK); mark.scale = Vector2(.5, .5)
	mark.z_index = 5; add_child(mark)

func _pose() -> void:
	if not spr: return
	var fh: float = spr.texture.get_height() / float(spr.vframes)
	spr.position = Vector2(0, height * .03 - fh * spr.scale.y / 2.0 - hop)
	if sheet: spr.frame = dir * 4 + (int(t * 7.0) % 4 if going else 0)

func _process(dt: float) -> void:
	t += dt
	if not spr: return
	if npc and not sheet: spr.scale.y = base * (1.0 + sin(t * 1.4) * .008)
	_pose()
	if mark: mark.position = Vector2(-mark.size.x * .25, -height * 1.06 - 36 + sin(t * 3.8) * 4.0)

func _draw() -> void:
	if shadow > 0.0:
		draw_set_transform(Vector2.ZERO, 0, Vector2(1, .36))
		draw_circle(Vector2.ZERO, shadow, Color(.12, .16, .08, .3))

func face(p: Vector2) -> void:
	var d := p - position
	dir = (2 if d.x < 0 else 3) if absf(d.x) > absf(d.y) else (1 if d.y < 0 else 0)

## 依序走過幾個點
func walk_to(points: Array, speed: float) -> void:
	going = true
	for p: Vector2 in points:
		while position.distance_to(p) > 4.0:
			await get_tree().process_frame
			face(p); if spr and not sheet: spr.flip_h = p.x > position.x
			position = position.move_toward(p, speed * minf(get_process_delta_time(), .05 * Engine.time_scale))
	going = false
