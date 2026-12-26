class_name Storm extends Node2D
## 雷莎的試煉：地上亮起來的圈，過一下就會打雷。被打到三次就重來，走到終點就過關。
signal over(ok: bool)
var goal := Vector2.ZERO; var easy := 0; var hits := 0; var t := .8; var bolts := []; var last := Vector2.ZERO; var ended := false; var flash := 0.0
const FALL := 1.0
func _ready() -> void: z_index = 2; last = G.main.player.position
func _process(dt: float) -> void:
	queue_redraw(); flash = move_toward(flash, 0, dt * 4)
	if ended: return
	var p: Vector2 = G.main.player.position; var v := (p - last) / maxf(dt, .001); last = p
	if G.busy == 0:
		if p.distance_to(goal) < 46: end(true); return
		t -= dt
		if t <= 0:
			t = .62 + easy * .3
			var q := p + v.limit_length(200) * randf_range(.3, 1.05) + Vector2(randf_range(-46, 46), randf_range(-26, 26)); bolts.append({"p": q, "t": 0.0, "r": 34.0 - easy * 3})
	for b in bolts:
		var was: float = b.t; b.t += dt
		if was < FALL and b.t >= FALL:
			Au.se("t3", randf_range(.8, 1.1), -4); flash = .5
			if G.busy == 0 and ((p - b.p) * Vector2(1, 1.7)).length() < b.r: _hit(); if ended: return
	bolts = bolts.filter(func(b): return b.t < FALL + .32)
func _hit() -> void:
	hits += 1; Au.se("hit"); var P: Actor = G.main.player; P.modulate = Color(1.9, 1.8, 1.0); G.main.target = {}; G.main.joy = {}; G.toast("被雷打到了（%d／3）" % hits)
	if hits >= 3: end(false); return
	G.busy += 1; await G.wait(.45); G.busy -= 1; if is_instance_valid(P): P.modulate = Color.WHITE
func end(ok: bool) -> void:
	ended = true; bolts.clear(); G.main.player.modulate = Color.WHITE; over.emit(ok)
func _draw() -> void:
	for b in bolts:
		var k := clampf(b.t / FALL, 0, 1); draw_set_transform(b.p, 0, Vector2(1, .58))
		if b.t < FALL:
			draw_circle(Vector2.ZERO, b.r, Color(1, .85, .2, .16 + .22 * k)); draw_arc(Vector2.ZERO, b.r, 0, TAU, 40, Color(1, .9, .35, .95), 3, true); draw_circle(Vector2.ZERO, b.r * k, Color(1, .95, .5, .35))
		else:
			draw_circle(Vector2.ZERO, b.r * 1.25, Color(1, 1, .8, .8)); draw_set_transform(b.p); var a := PackedVector2Array([Vector2(randf_range(-30, 30), -420)])
			for i in range(1, 7): a.append(Vector2(randf_range(-20, 20) * (1 - i / 6.0), -420 + 70 * i))
			draw_polyline(a, Color(1, .92, .4, .9), 9, true); draw_polyline(a, Color.WHITE, 4, true)
	draw_set_transform(goal, 0, Vector2(1, .58)); draw_arc(Vector2.ZERO, 26 + sin(Time.get_ticks_msec() * .005) * 4, 0, TAU, 40, Color(.5, 1, .8, .9), 4, true); draw_set_transform(Vector2.ZERO)
	if flash > 0: draw_rect(Rect2(0, 0, 1344, 756), Color(1, 1, .9, flash * .35))
