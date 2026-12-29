extends Node2D
## 世界：地圖、人物、相機、操作。
const RUN := 2.3
var map; var ents: Array[Actor] = []; var wild: Array[Actor] = []; var player: Actor; var buddy: Actor; var pals: Array[Actor] = []; var trail: Array[Vector2] = []; var signs := []
var actors := Node2D.new(); var marks := Node2D.new(); var tintc := CanvasModulate.new()
var cam := Vector2.ZERO; var z := 1.0; var step := 0.0; var moving := false; var near: Actor; var spawn_t := 0.0; var dusk := false; var hide_buddy := false; var big_buddy := false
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
	G.story = load("res://scripts/finale.gd").new(); add_child(G.story)
	if "--show" in OS.get_cmdline_user_args(): title()
	else: _brand()
	if "--bot" in OS.get_cmdline_user_args() and ResourceLoader.exists("res://tools/bot.gd"): add_child(load("res://tools/bot.gd").new())
	if "--show" in OS.get_cmdline_user_args() and ResourceLoader.exists("res://tools/show.gd"): add_child(load("res://tools/show.gd").new())

func _resize() -> void:
	var w := get_window(); var s := Vector2(w.size)
	w.content_scale_factor = .84 if s.x > s.y and not DisplayServer.is_touchscreen_available() else 1.0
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
	map = _scene(n).instantiate()
	if n == "canyon" and G.S.ch >= 15: # 鐵橋通車了，可以走到對岸
		map.get_node("Ground").texture = UI.tex("map/canyon2"); var w := Polygon2D.new(); w.polygon = PackedVector2Array([Vector2(860, 330), Vector2(860, 352), Vector2(800, 376), Vector2(690, 425), Vector2(560, 470), Vector2(420, 505), Vector2(340, 545), Vector2(250, 610), Vector2(170, 640), Vector2(180, 590), Vector2(300, 525), Vector2(390, 472), Vector2(540, 428), Vector2(640, 392), Vector2(770, 350)]); map.get_node("Walk").add_child(w)
	add_child(map); move_child(map, 0)
	if n == "plaza" and G.S.ch >= 11: map.get_node("Ground").texture = UI.tex("map/plaza2")
	G.S.map = n; G.S.x = p.x; G.S.y = p.y; G.S.dir = d
	if player: player.queue_free()
	player = Actor.new(); player.setup("walk/kid" if n == "fog" else "walk/hero", map.person_height, true, .24); player.position = p; player.dir = d; actors.add_child(player)
	mist.visible = map.foggy; RenderingServer.set_default_clear_color(Color("8e9c8c") if map.foggy else UI.DEEP); tint()
	refresh(); if not G.story.quiet: Au.play(map.bgm)
	for i in 4: spawn(true)
	_camera()
func tint() -> void: tintc.color = Color(1, .74, .58) if dusk else Color(.52, .6, .92) if G.story.night(G.S.map) else G.story.tint(G.S.map)
func go(n: String, p: Vector2, d: int) -> void:
	G.busy += 1; target = {}; joy = {}; moving = false; await G.fader.to(true); set_map(n, p, d); await G.fader.to(false); G.busy -= 1
	loc.text = map.title; var t := create_tween(); t.tween_property(loc, "modulate:a", 1.0, .4); t.tween_interval(1.4); t.tween_property(loc, "modulate:a", 0.0, .5); G.save(); G.story.trigger(n)
func refresh() -> void:
	if not map: return
	for e in ents: e.queue_free()
	ents.clear(); near = null; tint(); G.story.build(G.S.map)
	for e in ents: actors.add_child(e)
	var g: Array = G.story.goal(); goal.visible = g.size() > 0 and g[1] != ""
	if g: goal_a.text = g[0]; goal_b.text = g[1]
	if buddy: buddy.queue_free(); buddy = null
	if G.S.party.size() and G.S.map != "fog":
		buddy = Actor.new(); big_buddy = Crest.KIND.has(G.S.party[0].no); buddy.setup("mon/%d" % G.S.party[0].no, map.person_height * (2.0 if big_buddy else .58), false, .3); buddy.visible = false; actors.add_child(buddy)
	for p in pals: p.queue_free()
	pals.clear()
	for n in G.story.pals(G.S.map): var a := Actor.new(); a.setup(n, map.person_height * (1.08 if "xiaoli" in n else 1.12), true); a.visible = false; actors.add_child(a); pals.append(a)
	for s in signs: s[0].queue_free()
	signs.clear()
	if G.S.ch > 1:
		for e in map.exits:
			if e.node.label == "" or G.story.closed(G.S.map, e.node.to_map): continue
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
		if no == 216 and not G.flag("sq4"): continue # 鐵錨龜：聽完阿密的心事才會出現
		var a := Actor.new(); a.setup("mon/%d" % no, map.person_height * .72, false, .28); a.no = no; a.area = g; a.position = p; a.wait = randf() * 3; a.cool = 0.0 if first else 1.2; a.modulate.a = 1.0 if first else 0.0
		a.lv = map.level_max + randi() % 2 if G.D[no].tt > 360 else randi_range(map.level_min, map.level_max); a.lv += G.story.boost(G.S.map); wild.append(a); actors.add_child(a); return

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
	var s: Vector2i = cell.call(player.position)
	if g.is_point_solid(s): # 站在路邊、這一格中央不能站：改從旁邊最近的一格出發，不然會四面都是牆
		var bd := 1e9; var s0 := s
		for j in range(-2, 3): for i in range(-2, 3):
			var c := s0 + Vector2i(i, j)
			if not Rect2i(Vector2i.ZERO, map.GRID).has_point(c) or g.is_point_solid(c): continue
			var d: float = map.center(c).distance_to(player.position) + (0.0 if clear_line(player.position, map.center(c)) else 30.0)
			if d < bd: bd = d; s = c
	var solid := g.is_point_solid(s); g.set_point_solid(s, false)
	# 目的地本身不能站時，改走到最靠近的地方
	var goal_c: Vector2i = cell.call(to); var gs := g.is_point_solid(goal_c); g.set_point_solid(goal_c, false)
	var ids := g.get_id_path(s, goal_c, true); g.set_point_solid(goal_c, gs); g.set_point_solid(s, solid)
	if gs and ids.size() and ids[-1] == goal_c and goal_c != s: ids.remove_at(ids.size() - 1)
	for c in changed: g.set_point_solid(c, false)
	var P := []; for i in ids.slice(1 if s == cell.call(player.position) else 0): P.append(map.center(i))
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
	var m0: String = G.S.map; G.busy += 1; target = {}; joy = {}; moving = false; Au.se("ok")
	if e.npc: player.face(e.position); e.look(player.position); if buddy and buddy.visible: buddy.look(e.position)
	await e.act.call(); G.dlg.hush(); G.busy -= 1; refresh(); G.save()
	if G.S.map != m0: G.story.trigger(G.S.map)
## 對話裡的人在地圖上的哪裡（找不到就是沒有出現在畫面上）
const WHO := {"fox": ["5", "4"], "otter": ["8", "7"], "bear": ["35"], "turtle": ["16", "17"], "deer": ["286"], "aster": ["297"], "eclipse": ["294"]}
func actor_of(k: String) -> Actor:
	if not player or k == "": return null
	if k in ["hero", "kid"] and player.visible: return player
	if k == "pal": return buddy if buddy and buddy.visible else null
	var best: Actor = null
	for a in ents + pals:
		if not is_instance_valid(a) or a.img == "" or not a.is_visible_in_tree() or a.modulate.a < .3: continue
		var n := a.img.get_slice("/", 1); if n != k and not (a.img.begins_with("mon/") and n in WHO.get(k, [])): continue
		if not best or a.position.distance_to(player.position) < best.position.distance_to(player.position): best = a
	return best
## 說話的人和聽的人轉過去看著對方
func converse(k: String, to: String) -> void:
	if not map or not player: return
	var a := actor_of(k); var b := actor_of(to); if a and not b and a != player and player.visible: b = player
	if not a or not b or a == b or a.position.distance_to(b.position) > map.person_height * 9: return
	a.look(b.position); b.look(a.position)
	if player.visible and a != player and b != player and not player.going and a.position.distance_to(player.position) < map.person_height * 6: player.look(a.position)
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
	for s in signs: var sd := player.position.distance_to(s[1] + Vector2(0, 24)); s[0].modulate.a = clampf(1.7 - sd / 330, 0, 1) * clampf((sd - 34) / 40, .12, 1) * (0.0 if G.dlg.box.visible else 1.0)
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
			trail.append(p); if trail.size() > 60: trail.pop_front()
	for e in map.exits:
		if not Geometry2D.is_point_in_polygon(p, e.poly) or G.story.closed(S.map, e.node.to_map): continue
		var w: String = G.story.blocked(S.map, e.node.to_map); player.position = o if w else p
		if w == "":
			var u: Array = G.story.via(S.map, e.node.to_map); if u: go(u[0], u[1], u[2])
			else: go(e.node.to_map, e.node.arrive_at, e.node.arrive_dir)
			return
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
		if w.vel.x != 0: w.flip(w.vel.x > 0)
		w.hop = absf(sin(w.t * 9)) * 4 if w.vel != Vector2.ZERO else 0.0
		if w.cool <= 0 and w.position.distance_to(player.position) < h * .42: _meet(w); return
func _meet(w: Actor) -> void:
	wild.erase(w); w.queue_free(); var f := G.make(w.no, w.lv)
	event(func():
		Au.se("find"); var r: String = await G.bat.start({"foe": [f]}); for q in wild: q.cool = maxf(q.cool, 1.6)
		if r == "lose": await G.bat.lost())
func _buddy() -> void:
	if not buddy: return
	var q := trail[maxi(0, trail.size() - (26 if big_buddy else 14))] if trail.size() else player.position; var h: float = map.person_height; buddy.visible = q.distance_to(player.position) > h * (.5 if big_buddy else .2) and not hide_buddy
	if big_buddy: # 守護鈴獸跟在後面也是大隻的；擋到主角的時候變淡
		var d := q - player.position; buddy.modulate.a = move_toward(buddy.modulate.a, .4 if d.y > 2 and d.y < h * 2.1 and absf(d.x) < h * .9 else 1.0, .06)
	buddy.position = q - Vector2(0, .5); if buddy.turn == 0: buddy.hop = absf(sin(step * 11)) * 4 if moving else 0.0
	if absf(q.x - player.position.x) > 4 and (moving or G.busy == 0): buddy.flip(q.x < player.position.x)
	for i in pals.size(): # 同行夥伴跟在後面
		var a := pals[i]; var n := trail.size() - 26 - i * 13; if n < 0 or G.busy and not a.visible: a.visible = false; continue
		var p := trail[n]; if a.position.distance_to(p) > .5 and moving: a.face(trail[mini(n + 3, trail.size() - 1)])
		a.visible = not hide_buddy; a.position = p - Vector2(0, .7 + i * .1); a.going = moving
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
## 片頭：WALLDY STUDIO 金線動畫，播完或點一下跳過後接標題。只在打開遊戲時播一次
func _brand() -> void:
	var l := G.last_slot(); var o: Dictionary = G.read_save(l).get("opt", {}) if l >= 0 else {}
	G.busy += 1; hud.visible = false; var box := layer(40); var s := Splash.new(); s.sound = bool(o.get("bgm", 1)); box.add_child(s); await s.finished
	TitleScreen.opened = true; s.mouse_filter = Control.MOUSE_FILTER_IGNORE; title(); G.busy -= 1
	var tw := create_tween(); tw.tween_property(s, "modulate:a", 0.0, .6); await tw.finished; root.erase(box); box.get_parent().queue_free()
func title() -> void:
	hud.visible = false; ttl.visible = true; mist.visible = false; for c in ttl.get_children(): c.queue_free()
	Au.play("title"); ttl.add_child(TitleScreen.new())
## 從序章重新開始，之後自動存到第 i 格。在新進度第一次存檔以前，那一格原本的進度都還在
func new_game(i: int) -> void:
	G.slot = i; dusk = false; G.story.prologue()
func load_into(i: int, d: Dictionary) -> void: G.put(i, d); G.slot = i; start_game(G.read_save(i))
func start_game(s: Dictionary) -> void:
	G.busy += 1; await G.fader.to(true); G.S = s; G.story.scene = ""; Au.vol()
	if s.ch < 2: G.busy -= 1; G.fader.modulate.a = 0; G.story.prologue(); return
	if s.ch >= 10 and s.map == "fog": s.map = "plaza"; s.x = 640; s.y = 440 # 在回憶裡離開遊戲的話，從傍晚接回來
	if s.ch == 14 and s.f.get("n", 0) == 3: s.map = "altar"; s.x = 722; s.y = 272 # 決戰之後的演出中離開的話，從鐘聲接回來
	if s.ch == 15 and s.f.get("e", 0) == 0: s.map = "lane"; s.x = 470; s.y = 540
	if s.ch == 15 and s.f.get("e", 0) == 2: s.map = "plaza"; s.x = 700; s.y = 440
	G.story.old_bells()
	hide_buddy = false; G.forgot.clear(); ttl.visible = false; hud.visible = true; bm.visible = true; dusk = false; set_map(s.map, Vector2(s.x, s.y), s.dir)
	if not map.on_walk(player.position): set_map(s.heal[0], Vector2(s.heal[1], s.heal[2]), 0)
	G.save(); await G.fader.to(false); G.busy -= 1; G.story.trigger(G.S.map)
func ending(n: int) -> void:
	G.save(); for c in endc.get_children(): c.queue_free()
	var bg := ColorRect.new(); bg.color = Color(UI.DEEP, .93); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); endc.add_child(bg); var S: Dictionary = G.S; var mons := HFlowContainer.new(); mons.alignment = FlowContainer.ALIGNMENT_CENTER
	var wide := view().x > view().y
	for p in S.party: mons.add_child(UI.img(UI.mon(p.no), 150 if wide else 170))
	var a := [UI.lab("喚名之森　完" if n == 10 else "第%s章　完" % ["一", "二", "三", "四", "五", "六", "七", "八", "九", "十"][n - 1], 62 if wide else 76, Color("ffe3a1"), true, UI.kai), mons, UI.lab("你和 %d 隻夥伴，結伴了 %d 種鈴獸。\n總共玩了約 %d 分鐘。" % [S.party.size(), G.spc(), maxi(1, roundi(S.play / 60.0))], 32, Color.WHITE, true), UI.lab(["", "繩子有了，雨衣還沒有。\n從 1 號林道往北，就是翠影林道。那裡的鈴獸比較強，記得先休息。", "天一亮就出發，去琥珀岩谷。\n聽說那邊的人嗓門很大。" if G.S.f.get("way", 0) else "天一亮就出發，去琉璃湖。\n聽說那邊的魚很好吃。", "小杰和豆子，今天是第一天。", "明天早上七點開工。遲到的人會被丟下去。", "傍晚的點名，多了三個名字。\n阿嵐往高原去了。從琥珀岩谷的山路往北，去找他。", "阿嵐帶小焰去治療站了。信還在他的口袋裡，還沒打開。\n從高原右下角的路往東，去銀雪冰原。", "小璃跟你一起走了。她的筆記本，寫到第二十三條。\n從冰原左上角的冰拱門，可以去暗霧裂谷。", "安雅睡得很安穩。克勞斯和霧夜守著裂谷。\n雲裡的階梯，落在記憶鐘樓的頂端。", "光點都回家了。\n有一扇門，還沒有人敲。", "謝謝你陪星羽走到這裡。\n旅程還沒有結束：守護各地的鈴獸醒了，名冊也還有空白頁。"][n] + (["\n另一邊還有人在等你。", "\n該回風鈴村看看了。"][int(S.ch >= 10)] if n in [3, 4] else ""), 30, Color("d9e6df"), true)]
	for l in a: if l is Label: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b := UI.btn("繼續探索", true, 88 if wide else 104, 36); a.append(b); var v := UI.col(a, 16 if wide else 30); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; var mg := maxf(50, (view().x - (1140 if wide else 1000)) / 2); v.offset_left = mg; v.offset_right = -mg; endc.add_child(v)
	endc.visible = true; Au.play("ending"); if kb: b.grab_focus()
	await b.pressed; Au.se("ok"); endc.visible = false; Au.play(map.bgm)
func _notification(w: int) -> void:
	if w in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED]:
		joy = {}
		if map and not ttl.visible: G.save()
