extends ColorRect
## 轉場黑幕（可以帶一段文字）。
var tx: Label
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); color = Color("0a1413"); modulate.a = 0; mouse_filter = MOUSE_FILTER_IGNORE
	tx = UI.lab("", 38, Color.WHITE, true, UI.kai); tx.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; tx.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; tx.add_theme_constant_override("line_spacing", 26); tx.set_anchors_and_offsets_preset(PRESET_FULL_RECT); tx.offset_left = 40; tx.offset_right = -40; add_child(tx)
func to(on: bool, t := "", c := Color("0a1413")) -> void:
	if on: color = c; tx.text = t
	var w := create_tween(); w.tween_property(self, "modulate:a", 1.0 if on else 0.0, .38); await w.finished
## 黑幕上換一句話
func line(t: String) -> void:
	var w := create_tween(); w.tween_property(tx, "modulate:a", 0.0, .25); w.tween_callback(func(): tx.text = t); w.tween_property(tx, "modulate:a", 1.0, .4); await w.finished
