extends Control
## 按住呼喚名字。
signal done
var p := 0.0; var on := false; var lb: Label; var c := Vector2.ZERO
const R := 138.0
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); visible = false
	lb = UI.lab("", 50, Color.WHITE, false, UI.kai); lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; lb.add_theme_constant_override("outline_size", 14); lb.add_theme_color_override("font_outline_color", UI.DEEP); add_child(lb)
func call_name(t: String) -> void:
	G.busy += 1; lb.text = t; p = 0; on = false; visible = true
	await done
	visible = false; on = false; Au.se("find"); G.busy -= 1
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == 1:
		var w := on; on = e.pressed and e.position.distance_to(c) < R * 1.25
		if on and not w: Au.se("buff")
func _process(dt: float) -> void:
	if not visible: return
	c = Vector2(size.x / 2, size.y * (.6 if size.y > size.x else .64)); lb.reset_size(); lb.position = Vector2(size.x / 2 - lb.size.x / 2, c.y - R - 60 - lb.size.y)
	p = clampf(p + dt * (.91 if on or Input.is_action_pressed("ui_accept") else -.5), 0, 1); queue_redraw()
	if p >= 1: done.emit()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(UI.DEEP, .45))
	draw_circle(c, R, Color(1, 1, 1, .27)); draw_circle(c, R - 23, UI.TEAL)
	if p > 0: draw_arc(c, R - 11.5, -PI / 2, -PI / 2 + TAU * p, 64, UI.GOLD, 23, true)
	var s := UI.bold.get_string_size("按住呼喚", 0, -1, 38); draw_string(UI.bold, c + Vector2(-s.x / 2, 13), "按住呼喚", 0, -1, 38, Color.WHITE)
