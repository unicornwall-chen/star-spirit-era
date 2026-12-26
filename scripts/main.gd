extends Node2D
## 世界：地圖、人物、相機、操作。
const RUN := 2.3
var map; var ents: Array[Actor] = []; var wild: Array[Actor] = []; var player: Actor; var buddy: Actor; var trail: Array[Vector2] = []; var signs := []
var actors := Node2D.new(); var marks := Node2D.new(); var tintc := CanvasModulate.new()
var cam := Vector2.ZERO; var z := 1.0; var step := 0.0; var moving := false; var near: Actor; var spawn_t := 0.0; var dusk := false; var hide_buddy := false
var talk := 0.0; var joy := {}; var target := {}; var kb := false; var safe_bottom := 0.0; var clock := 0.0; var bell_t := 0.0; var map_cache := {}
var hud := Control.new(); var goal := PanelContainer.new(); var goal_a: Label; var goal_b: Label; var bm: Button; var ab: Button; var loc: Label; var joyv := Control.new(); var mist := ColorRect.new()
var toastp := PanelContainer.new(); var toastl: Label; var toast_tw: Tween; var ttl := Control.new(); var endc := Control.new(); var root: Array[Control] = []; var rest45 := 0.0

func layer(n: int) -> Control:
	var l := CanvasLayer.new(); l.layer = n; add_child(l); var c := Control.new(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.theme = UI.theme; l.add_child(c); root.append(c); return c
func _ready() -> void:
	UI.init(); G.main = self; get_window().size_changed.connect(_resize); _resize()
	actors.y_sort_enabled = true; actors.z_index = 1; marks.z_index = 3; add_child(tintc); add_child(actors); add_child(marks); marks.draw.connect(_draw_marks)
	var l1 := layer(1); mist.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mist.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sm := ShaderMaterial.new(); sm.shader = load("res://scenes/mist.gdshader"); mist.material = sm; mist.visible = false; l1.add_child(mist)
	_build_hud(layer(2))
	for a in [[5, "bat", "battle"], [8, "dlg", "dialog"], [12, "pan", "panels"], [14, "evo", "evolve"], [16, "hold", "hold"], [20, "fader", "fader"]]:
		var n: Control = load("res://scripts/%s.gd" % a[2]).new(); G.set(a[1], n); layer(a[0]).add_child(n)
	layer(10).add_child(ttl); layer(13).add_child(endc); ttl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); endc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); endc.visible = false
	var tl := layer(30); toastp.add_theme_stylebox_override("panel", UI.box(Color(UI.DEEP, .92), 22, 0, UI.WOOD, 34, 14)); toastl = UI.lab("", 30, Color.WHITE); toastl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; toastp.add_child(toastl); toastp.modulate.a = 0; toastp.mouse_filter = Control.MOUSE_FILTER_IGNORE; tl.add_child(toastp)
	G.story = load("res://scripts/story.gd").new(); add_child(G.story)
	title()
	if "--bot" in OS.get_cmdline_user_args() and ResourceLoader.exists("res://tools/bot.gd"): add_child(load("res://tools/bot.gd").new())
	if "--show" in OS.get_cmdline_user_args() and ResourceLoader.exists("res://tools/show.gd"): add_child(load("res://tools/show.gd").new())

func _resize() -> void:
	var w := get_window(); var s := Vector2(w.size)
	w.content_scale_factor = .84 if s.x > s.y and not DisplayServer.is_touchscreen_available() else 1.0
	if ttl.visible and G.pan and not G.pan.visible: title.call_deferred()
	var p := s.y / s.x > 2.0 and DisplayServer.is_touchscreen_available(); safe_bottom = 26.0 if p else 0.0
func view() -> Vector2: return get_viewport_rect().size

func _build_hud(l: Control) -> void:
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.visible = false; l.add_child(hud)
	joyv.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(joyv); joyv.draw.connect(func():
		if joy.get("mv"): joyv.draw_circle(joy.o, 100, Color(1, 1, 1, .2)); joyv.draw_arc(joy.o, 100, 0, TAU, 48, Color(1, 1, 1, .6), 3, true); joyv.draw_circle(joy.o + joy.d, 44, Color(1, 1, 1, .75)))
	goal.add_theme_stylebox_override("panel", UI.box(Color("fbf4e2ee"), 22, 3, UI.WOOD, 22, 8)); goal.mouse_filter = Control.MOUSE_FILTER_IGNORE; goal.position = Vector2(18, 18)
	goal_a = UI.lab("現在", 24, UI.MUTE); goal_b = UI.lab("", 28, UI.INK, true); goal.add_child(UI.col([goal_a, goal_b], 0)); hud.add_child(goal)
	bm = UI.btn("", false, 0); for s in ["normal", "hover", "pressed"]: bm.add_theme_stylebox_override(s, UI.box(Color("fbf4e2ee"), 48, 3, UI.WOOD, 12, 12))
	bm.icon = UI.tex("item/book"); bm.expand_icon = true; bm.focus_mode = Control.FOCUS_NONE; bm.pressed.connect(open_menu); hud.add_child(bm)
	ab = UI.btn("", true, 0, 34); ab.focus_mode = Control.FOCUS_NONE; for s in ["normal", "hover", "pressed"]: ab.add_theme_stylebox_override(s, UI.box(UI.TEAL if s != "pressed" else UI.TEAL.darkened(.2), 56, 5, UI.GOLD, 40, 10))
	ab.pressed.connect(func(): if near: interact(near)); ab.visible = false; hud.add_child(ab)
	loc = UI.lab("", 46, Color.WHITE, false, UI.kai); loc.add_theme_stylebox_override("normal", UI.box(Color(UI.DEEP, .8), 50, 0, UI.WOOD, 54, 12)); loc.modulate.a = 0; hud.add_child(loc)
func _layout() -> void:
	hud.modulate.a = move_toward(hud.modulate.a, 0.0 if G.dlg.box.visible else 1.0, get_process_delta_time() * 5)
	var v := view(); goal.size = Vector2(minf(v.x * .66, 720), 0); bm.size = Vector2(96, 96); bm.position = Vector2(v.x - 114, 18)
	ab.size = Vector2(maxf(160, ab.get_combined_minimum_size().x), 114); ab.position = Vector2(v.x - ab.size.x - 32, v.y - 114 - 44 - safe_bottom); loc.reset_size(); loc.position = Vector2((v.x - loc.size.x) / 2, v.y * .24)
	toastl.autowrap_mode = TextServer.AUTOWRAP_OFF; toastp.reset_size()
	if toastp.size.x > v.x * .92: toastl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; toastp.size = Vector2(v.x * .92, 0)
	toastp.position = Vector2((v.x - toastp.size.x) / 2, 150)
func toast(t: String) -> void:
	toastl.text = t
	if toast_tw: toast_tw.kill()
	toast_tw = create_tween(); toast_tw.tween_property(toastp, "modulate:a", 1.0, .2); toast_tw.tween_interval(2.2); toast_tw.tween_property(toastp, "modulate:a", 0.0, .3)
func open_menu() -> void: if G.busy == 0: target = {}; joy = {}; G.pan.menu()

# ---------- 地圖 ----------
func _scene(n: String) -> PackedScene:
	if not map_cache.has(n): map_cache[n] = load("res://maps/%s.tscn" % n)
	return map_cache[n]
func mon_table(n: String) -> Array:
	var st := _scene(n).get_state()
	for i in st.get_node_property_count(0): if st.get_node_property_name(0, i) == "monsters": return st.get_node_property_value(0, i).keys()
	return []
func map_title(n: String) -> String:
	var st := _scene(n).get_state()
	for i in st.get_node_property_count(0): if st.get_node_property_name(0, i) == "title": return st.get_node_property_value(0, i)
	return ""
func set_map(n: String, p: Vector2, d := 0) -> void:
	if not ResourceLoader.exists("res://maps/%s.tscn" % n): n = "plaza"; p = Vector2(1060, 540)
	for w in wild: w.queue_free()
	wild.clear(); trail.clear(); target = {}; near = null
	if map: map.queue_free()
	map = _scene(n).instantiate(); add_child(map); move_child(map, 0)
	G.S.map = n; G.S.x = p.x; G.S.y = p.y; G.S.dir = d
	if player: player.queue_free()
	player = Actor.new(); player.setup("walk/kid" if n == "fog" else "walk/hero", map.person_height, true, .24); player.position = p; player.dir = d; actors.add_child(player)
	mist.visible = map.foggy; RenderingServer.set_default_clear_color(Color("8e9c8c") if map.foggy else UI.DEEP); tintc.color = Color(1, .74, .58) if dusk else Color.WHITE
	refresh(); Au.play(map.bgm)
	for i in 4: spawn(true)
	_camera()
func go(n: String, p: Vector2, d: int) -> void:
	G.busy += 1; target = {}; joy = {}; moving = false; await G.fader.to(true); set_map(n, p, d); await G.fader.to(false); G.busy -= 1
	loc.text = map.title; var t := create_tween(); t.tween_property(loc, "modulate:a", 1.0, .4); t.tween_interval(1.4); t.tween_property(loc, "modulate:a", 0.0, .5); G.save()
func refresh() -> void:
	if not map: return
	for e in ents: e.queue_free()
	ents.clear(); near = null; G.story.build(G.S.map)
	for e in ents: actors.add_child(e)
	var g: Array = G.story.goal(); goal.visible = g.size() > 0
	if g: goal_a.text = g[0]; goal_b.text = g[1]
	if buddy: buddy.queue_free(); buddy = null
	if G.S.party.size() and G.S.map != "fog":
		buddy = Actor.new(); buddy.setup("mon/%d" % G.S.party[0].no, map.person_height * .58, false, .3); buddy.visible = false; actors.add_child(buddy)
	for s in signs: s[0].queue_free()
	signs.clear()
	if G.S.ch > 1:
		for e in map.exits:
			if e.node.label == "": continue
			var l := UI.lab(e.node.label, 36, UI.INK, false, UI.bold); l.add_theme_stylebox_override("normal", UI.box(Color("fbf4e2f0"), 16, 4, UI.WOOD, 22, 3)); l.scale = Vector2(.5, .5); l.reset_size(); l.position = e.node.label_at - l.get_combined_minimum_size() * .25; l.theme = UI.theme; marks.add_child(l); signs.append([l, e.node.label_at])
func free_at(p: Vector2) -> bool:
	if not map.ground_ok(p): return false
	for e in ents: if e.solid > 0:
		var d := (p - e.position) / Vector2(e.solid, e.solid * .5)
		if d.length_squared() < 1: return false
	return true
func spawn(first := false) -> void:
	if map.monsters.is_empty() or G.S.ch < 5 or wild.size() >= map.max_wild: return
	var g: PackedVector2Array = map.grass.pick_random(); var r := Rect2(g[0], Vector2.ZERO); for p in g: r = r.expand(p)
	for k in 40:
		var p := r.position + Vector2(randf(), randf()) * r.size
		if not Geometry2D.is_point_in_polygon(p, g) or not free_at(p) or p.distance_to(player.position) < 150 or ents.any(func(e): return e.position.distance_to(p) < 70): continue
		var tot := 0; for m in map.monsters.values(): tot += m
		var q := randi() % tot; var no := 0
		for m in map.monsters:
			q -= map.monsters[m]
			if q < 0: no = m; break
		var a := Actor.new(); a.setup("mon/%d" % no, map.person_height * .72, false, .28); a.no = no; a.area = g; a.position = p; a.wait = randf() * 3; a.cool = 0.0 if first else 1.2; a.modulate.a = 1.0 if first else 0.0
		a.lv = map.level_max + randi() % 2 if G.D[no].tt > 360 else randi_range(map.level_min, map.level_max); wild.append(a); actors.add_child(a); return

# ---------- 操作 ----------
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == 1:
		kb = false
		if G.dlg.active():
			if e.pressed: G.dlg.next()
		elif G.busy: joy = {}
		elif e.pressed: joy = {"o": e.position, "d": Vector2.ZERO, "t": clock, "mv": false}; target = {}
		elif joy:
			if not joy.mv and clock - joy.t < .4: tap(e.position / z + cam)
			joy = {}
	elif e is InputEventMouseMotion and joy:
		var d: Vector2 = e.position - joy.o
		if d.length() > 22: joy.mv = true
		joy.d = d.limit_length(100)
	elif e is InputEventScreenTouch and e.index > 0 and e.pressed and ab.visible and ab.get_global_rect().has_point(e.position) and near: joy = {}; interact(near)
	elif e is InputEventKey and e.pressed and not e.echo:
		kb = true; _kb_focus()
		if e.is_action("ui_accept") or e.keycode == KEY_Z:
			if G.dlg.active(): G.dlg.next()
			elif G.busy == 0 and near: interact(near)
		elif e.keycode == KEY_A and G.dlg.active(): G.dlg.ba.pressed.emit()
		elif e.keycode in [KEY_ESCAPE, KEY_X] and G.busy == 0 and hud.visible: open_menu()
		elif e.keycode in [KEY_ESCAPE, KEY_X] and G.pan.visible: G.pan.pick("b" if G.pan.bb.visible else "x") if G.pan.bx.visible or G.pan.bb.visible else null
## 用鍵盤時，先幫忙選好第一個按鈕
func _kb_focus() -> void:
	var f := get_viewport().gui_get_focus_owner()
	if f and f.is_visible_in_tree(): return
	for h in [G.pan, G.dlg.ch, G.bat.grid, endc, ttl]:
		if not h.is_visible_in_tree(): continue
		if h == G.pan: G.pan._focus(); return
		for b in h.find_children("*", "Button", true, false): if not b.disabled: b.grab_focus(); return
func tap(p: Vector2) -> void:
	var h: float = map.person_height; var t: Actor
	for e in ents: if e.act.is_valid() and absf(e.position.x - p.x) < h * .55 and p.y < e.position.y + 16 and p.y > e.position.y - maxf(e.height, h): t = e; break
	if t and t.position.distance_to(player.position) < t.near + 30: interact(t); return
	walk_toward(t.position + Vector2(0, 30 if t.position.y < player.position.y else -14) if t else p, t)
func walk_toward(p: Vector2, e: Actor = null) -> bool:
	var P := find_path(p); target = {"p": P, "e": e, "n": 0} if P.size() else {}
	return P.size() > 0
## 自動找路，再把路線拉直
func find_path(to: Vector2) -> Array:
	var g: AStarGrid2D = map.grid; var changed := []; var cell := func(p: Vector2) -> Vector2i: return Vector2i(p / 14.0).clamp(Vector2i.ZERO, map.GRID - Vector2i.ONE)
	for e in ents: if e.solid > 0:
		var a: Vector2i = cell.call(e.position - Vector2(e.solid, e.solid * .5)); var b: Vector2i = cell.call(e.position + Vector2(e.solid, e.solid * .5))
		for j in range(a.y, b.y + 1): for i in range(a.x, b.x + 1):
			var c := Vector2i(i, j)
			if not g.is_point_solid(c) and not free_at(map.center(c)): g.set_point_solid(c); changed.append(c)
	var s: Vector2i = cell.call(player.position); var solid := g.is_point_solid(s); g.set_point_solid(s, false)
	# 目的地本身不能站時，改走到最靠近的地方
	var goal_c: Vector2i = cell.call(to); var gs := g.is_point_solid(goal_c); g.set_point_solid(goal_c, false)
	var ids := g.get_id_path(s, goal_c, true); g.set_point_solid(goal_c, gs); g.set_point_solid(s, solid)
	if gs and ids.size() and ids[-1] == goal_c and goal_c != s: ids.remove_at(ids.size() - 1)
	for c in changed: g.set_point_solid(c, false)
	var P := []; for i in ids.slice(1): P.append(map.center(i))
	if P.is_empty() and ids.size() == 1: P.append(map.center(s)) # 已經在最靠近的一格，就站到格子中央（門口才踩得到）
	var O := []; var cur := player.position; var i := 0
	while i < P.size():
		var j := P.size() - 1
		while j > i and not clear_line(cur, P[j]): j -= 1
		O.append(P[j]); cur = P[j]; i = j + 1
	if free_at(to) and clear_line(cur, to): O.append(to)
	return O
func clear_line(a: Vector2, b: Vector2) -> bool:
	var n := ceili(a.distance_to(b) / 6)
	for i in range(1, n): if not free_at(a.lerp(b, float(i) / n)): return false
	return true
func interact(e: Actor) -> void:
	if G.busy or not e.act.is_valid(): return
	G.busy += 1; target = {}; joy = {}; moving = false; Au.se("ok")
	if e.npc: player.face(e.position); if e.sheet: e.face(player.position)
	await e.act.call(); G.dlg.hush(); G.busy -= 1; refresh(); G.save()
func event(f: Callable) -> void:
	if G.busy: return
	G.busy += 1; target = {}; joy = {}; moving = false; await f.call(); G.dlg.hush(); G.busy -= 1; refresh(); G.save()

# ---------- 每一格更新 ----------
func _process(dt: float) -> void:
	clock += dt; _layout()
	if not map or ttl.visible: return
	if not DisplayServer.window_is_focused() and OS.has_feature("web"): pass
	player.going = false
	if G.busy == 0: G.S.play += dt; _move(minf(dt, .05 * Engine.time_scale)); 
	if G.busy == 0: _wild(dt)
	if G.busy: ab.visible = false; moving = false
	else:
		near = null; var b := 1e9
		for e in ents: if e.act.is_valid():
			var d := ((e.position - player.position) * Vector2(1, 1.2)).length()
			if d < e.near and d < b: b = d; near = e
		ab.visible = near != null; if near and ab.text != near.lb: ab.text = near.lb
	player.going = moving; _buddy(); _camera(); marks.queue_redraw(); joyv.queue_redraw()
	for s in signs: var sd := player.position.distance_to(s[1] + Vector2(0, 24)); s[0].modulate.a = clampf(1.7 - sd / 330, 0, 1) * clampf((sd - 34) / 40, .12, 1)
	var m := int(rest45 / 2700); rest45 += dt; if int(rest45 / 2700) > m: toast("玩 45 分鐘了，看看遠方，休息一下吧。")
func _move(dt: float) -> void:
	var v := Input.get_vector("left", "right", "up", "down"); var exact := false; var S: Dictionary = G.S; var p := player.position
	if joy.get("mv"): v += joy.d / 100.0
	if v.length() > .05: target = {}
	elif target:
		var P: Array = target.p; while P.size() > 1 and P[0].distance_to(p) < 9: P.pop_front()
		var e = target.e if is_instance_valid(target.e) else null
		if (P.size() < 2 and P[0].distance_to(p) < 1.5) or (e and e.position.distance_to(p) < e.near * .8):
			target = {}; moving = false; if e: interact(e)
			return
		v = (P[0] - p).normalized(); exact = true
	moving = false
	if v.length() < .18: return
	v = v.limit_length(1)
	if map.foggy and v.y < -.2 and absf(v.y) > absf(v.x):
		if not G.flag("back"): S.f.back = 1; event(func(): await G.dlg.nar("（不能回頭。回頭會走錯路。）"))
		return
	var sp: float = map.person_height * (1.25 if map.foggy else RUN) * dt; var o := p
	if exact: p = p.move_toward(target.p[0], sp)
	else:
		if free_at(p + Vector2(v.x * sp, 0)): p.x += v.x * sp
		if free_at(p + Vector2(0, v.y * sp * .86)): p.y += v.y * sp * .86
		if p.distance_to(o) < sp * .15:
			for a in [.6, -.6, 1.1, -1.1]:
				var n := p + v.rotated(a) * sp * .7
				if free_at(n): p = n; break
	player.position = p; player.dir = (2 if v.x < 0 else 3) if absf(v.x) > absf(v.y) * 1.05 else (1 if v.y < 0 else 0)
	moving = p.distance_to(o) > .05; S.x = p.x; S.y = p.y; S.dir = player.dir
	if moving:
		var s0 := int(step * 3.4); step += dt; if int(step * 3.4) != s0: Au.se("step", randf_range(.9, 1.1), -8)
		if trail.is_empty() or trail[-1].distance_to(p) > 4:
			trail.append(p); if trail.size() > 40: trail.pop_front()
	for e in map.exits:
		if not Geometry2D.is_point_in_polygon(p, e.poly): continue
		var w: String = G.story.blocked(S.map, e.node.to_map); player.position = o if w else p
		if w == "": go(e.node.to_map, e.node.arrive_at, e.node.arrive_dir); return
		S.x = o.x; S.y = o.y; target = {}
		if not e.said: e.said = true; get_tree().create_timer(2.5).timeout.connect(func(): e.said = false); event(func(): await G.dlg.nar(w))
		return
	G.story.trigger(S.map)
func _wild(dt: float) -> void:
	spawn_t += dt; if spawn_t > 5: spawn_t = 0; spawn()
	var h: float = map.person_height
	for w in wild:
		w.modulate.a = minf(1, w.modulate.a + dt * 2); w.wait -= dt; w.cool -= dt
		if w.wait < 0: w.wait = randf_range(1, 3.5); w.vel = Vector2.ZERO if randf() < .45 else Vector2.from_angle(randf() * TAU) * Vector2(h * .3, h * .2)
		var n := w.position + w.vel * dt
		if Geometry2D.is_point_in_polygon(n, w.area): w.position = n
		else: w.wait = 0
		if w.vel.x != 0: w.spr.flip_h = w.vel.x > 0
		w.hop = absf(sin(w.t * 9)) * 4 if w.vel != Vector2.ZERO else 0.0
		if w.cool <= 0 and w.position.distance_to(player.position) < h * .42: _meet(w); return
func _meet(w: Actor) -> void:
	wild.erase(w); w.queue_free(); var f := G.make(w.no, w.lv)
	event(func():
		Au.se("find"); var r: String = await G.bat.start({"foe": [f]}); for q in wild: q.cool = maxf(q.cool, 1.6)
		if r == "lose": await G.bat.lost())
func _buddy() -> void:
	if not buddy: return
	var q := trail[maxi(0, trail.size() - 14)] if trail.size() else player.position; var h: float = map.person_height; buddy.visible = q.distance_to(player.position) > h * .2 and not hide_buddy
	buddy.position = q - Vector2(0, .5); buddy.hop = absf(sin(step * 11)) * 4 if moving else 0.0; if absf(q.x - player.position.x) > 4: buddy.spr.flip_h = q.x < player.position.x
func _camera() -> void:
	var v := view(); var h: float = map.person_height; z = maxf(maxf(v.x / 1344, v.y / 756), 118 / h); var w := v / z; var p := player.position
	cam.x = clampf(p.x - w.x / 2, 0, maxf(0, 1344 - w.x)); talk = move_toward(talk, 1.0 if G.dlg.box.visible and not G.dlg.cgv.visible else 0.0, get_process_delta_time() * 2.4); var tk := smoothstep(0.0, 1.0, talk)
	cam.y = p.y - h * .4 - w.y * lerpf(.44 if v.y > v.x else .5, .26 if v.y > v.x else .36, tk)
	if not map.foggy: cam.y = clampf(cam.y, 0, maxf(0, 756 - w.y) + w.y * (.2 if v.y > v.x else .12) * tk)
	get_viewport().canvas_transform = Transform2D(0, Vector2(z, z), 0, -cam * z)
	if map.foggy: mist.material.set_shader_parameter("center", (p - Vector2(0, h * .45) - cam) * z); mist.material.set_shader_parameter("size", v); mist.material.set_shader_parameter("r0", h * z * .9)
func _draw_marks() -> void:
	if target and not target.e:
		var P: Vector2 = target.p[-1]; marks.draw_set_transform(P, 0, Vector2(1, .5)); marks.draw_arc(Vector2.ZERO, 13 + sin(clock * 8) * 3, 0, TAU, 32, Color(1, .94, .66, .9), 3, true)

# ---------- 標題 ----------
func title() -> void:
	hud.visible = false; ttl.visible = true; mist.visible = false; for c in ttl.get_children(): c.queue_free()
	var land := view().x > view().y; var back := ColorRect.new(); back.color = UI.DEEP; back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ttl.add_child(back)
	var bg := TextureRect.new(); bg.texture = UI.tex("bg/title"); bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ttl.add_child(bg)
	if not land: # 直式：畫面對準主角，下方漸層留給按鈕
		var h := view().y * .84; var w := h * 1344 / 756; bg.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT); bg.size = Vector2(w, h); bg.position = Vector2(clampf(view().x * .5 - w * .295, view().x - w, 0), 0)
		var gr := Gradient.new(); gr.colors = PackedColorArray([Color(UI.DEEP, 0), UI.DEEP]); var gt := GradientTexture2D.new(); gt.gradient = gr; gt.width = 4; gt.height = 64; gt.fill_from = Vector2.ZERO; gt.fill_to = Vector2(0, 1)
		var sh := TextureRect.new(); sh.texture = gt; sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sh.stretch_mode = TextureRect.STRETCH_SCALE; ttl.add_child(sh); sh.position = Vector2(0, h * .8); sh.size = Vector2(view().x, h * .2 + 1)
	var s: Dictionary = G.read_save(); if s: G.S.opt = s.opt
	Au.play("title"); var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_top = 36; v.offset_bottom = -26 - safe_bottom; v.alignment = BoxContainer.ALIGNMENT_CENTER; ttl.add_child(v)
	if land: v.offset_left = view().x * .56; v.offset_right = -view().x * .03
	var lg := UI.img(UI.tex("ui/logo"), 0); lg.custom_minimum_size = Vector2(0, view().y * .34 if land else minf(view().x * .8 / 2, view().y * .42)); v.add_child(lg); var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(sp)
	var m := GridContainer.new(); m.columns = 1; m.add_theme_constant_override("v_separation", 14 if land else 18)
	m.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_theme_constant_override("separation", 14); v.add_child(m); var bwid := minf(480, view().x * .38) if land else minf(560, view().x * .8)
	if s: m.add_child(_tb("繼續冒險\n%s，%d 隻夥伴" % [map_title(s.map), s.party.size()], true, start_game.bind(s), 108 if land else 128))
	m.add_child(_tb("從頭開始", s.is_empty(), _new.bind(not s.is_empty()), 82 if land else 104)); m.add_child(_tb("輸入存檔碼", false, _code, 82 if land else 104))
	var f := UI.lab("序章到第二章 試玩版", 26, Color.WHITE); f.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; f.add_theme_constant_override("outline_size", 8); f.add_theme_color_override("font_outline_color", UI.DEEP); v.add_child(f)
	for b in m.get_children(): b.custom_minimum_size.x = bwid
func _tb(t: String, pri: bool, f: Callable, h := 104) -> Button:
	var b := UI.btn(t, pri, h, 36); b.pressed.connect(func(): if G.busy == 0: Au.se("ok"); f.call()); return b
func _new(old: bool) -> void:
	if old:
		var k = await G.pan.ask("從頭開始？", [G.pan.text("原本的進度會被新的冒險蓋掉。", 31), G.pan.key(UI.btn("從頭開始", true), "y"), G.pan.key(UI.btn("取消"), "n")], false, false, true)
		if k != "y": return
		G.wipe()
	G.story.prologue()
func _code() -> void:
	var t: String = await G.pan.input_text("貼上存檔碼", ""); if t == "": return
	var s: Dictionary = G.decode(t); if s: start_game(s)
	else: toast("這個存檔碼讀不出來，請確認有整段貼上。")
func start_game(s: Dictionary) -> void:
	G.busy += 1; await G.fader.to(true); G.S = s; Au.vol()
	if s.ch < 2: G.busy -= 1; G.fader.modulate.a = 0; G.story.prologue(); return
	ttl.visible = false; hud.visible = true; bm.visible = true; dusk = false; set_map(s.map, Vector2(s.x, s.y), s.dir)
	if not map.on_walk(player.position): set_map(s.heal[0], Vector2(s.heal[1], s.heal[2]), 0)
	await G.fader.to(false); G.busy -= 1
func ending(n: int) -> void:
	G.save(); for c in endc.get_children(): c.queue_free()
	var bg := ColorRect.new(); bg.color = Color(UI.DEEP, .93); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); endc.add_child(bg); var S: Dictionary = G.S; var mons := HFlowContainer.new(); mons.alignment = FlowContainer.ALIGNMENT_CENTER
	for p in S.party: mons.add_child(UI.img(UI.mon(p.no), 170))
	var a := [UI.lab("第%s章　完" % ["一", "二"][n - 1], 76, Color("ffe3a1"), true, UI.kai), mons, UI.lab("你和 %d 隻夥伴，結伴了 %d 種鈴獸。\n總共玩了約 %d 分鐘。" % [S.party.size(), G.spc(), maxi(1, roundi(S.play / 60.0))], 32, Color.WHITE, true), UI.lab("第二章從翠影林道開始。從 1 號林道往北走就到了，那裡的鈴獸比較強，記得先休息。" if n == 1 else "試玩版到這裡。翠影林道左邊的樹叢現在會讓路，後面的林間密徑住著比較少見的鈴獸，可以把 42 種收集完整。", 30, Color("d9e6df"), true)]
	for l in a: if l is Label: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b := UI.btn("繼續探索", true, 104, 36); a.append(b); var v := UI.col(a, 30); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; var mg := maxf(50, (view().x - 1000) / 2); v.offset_left = mg; v.offset_right = -mg; endc.add_child(v)
	endc.visible = true; Au.play("ending"); if kb: b.grab_focus()
	await b.pressed; Au.se("ok"); endc.visible = false; Au.play(map.bgm)
func _notification(w: int) -> void:
	if w in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED]:
		joy = {}
		if map and not ttl.visible: G.save()
