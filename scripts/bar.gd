class_name Bar extends Control
## 體力條、經驗條。
var v := 1.0
var col := Color("3f9d5b")
var auto := true
var tw: Tween
func _init(ratio := 1.0, h := 18.0, c = null) -> void:
	v = clampf(ratio, 0, 1); custom_minimum_size = Vector2(0, h); size_flags_horizontal = SIZE_EXPAND_FILL; size_flags_vertical = SIZE_SHRINK_CENTER
	mouse_filter = MOUSE_FILTER_IGNORE
	if c is Color: col = c; auto = false
func to(r: float) -> void:
	r = clampf(r, 0, 1)
	if is_equal_approx(r, v): return
	if tw: tw.kill()
	tw = create_tween(); tw.tween_method(func(x): v = x; queue_redraw(), v, r, .45)
func _draw() -> void:
	var s := UI.box(Color("d2bf98"), int(size.y / 2)); draw_style_box(s, Rect2(Vector2.ZERO, size))
	if v > 0:
		var c := col
		if auto: c = Color("c5432f") if v < .22 else Color("d99a24") if v < .5 else Color("3f9d5b")
		draw_style_box(UI.box(c, int(size.y / 2)), Rect2(0, 0, maxf(size.y, size.x * v), size.y))
