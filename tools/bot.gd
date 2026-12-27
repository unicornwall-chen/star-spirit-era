extends Node
## 自動試玩：從頭玩到第二章結束，過程截圖。只給開發測試用，不會匯出。
## 用法：godot --path . -- --bot --speed=8 --out=/tmp/shots [--save=存檔.json] [--want=4] [--stop=10]
var log_lr := ""; var log_map := ""; var sig := ""; var sig_t := 0.0; var zaps := 0; var opt := {}; var shots := {}; var tick := 0.0; var cool := 0.0; var log_ch := -1; var stuck := 0.0; var lastp := Vector2.ZERO; var tour := 0; var menu_done := false; var fights := 0; var loses := 0; var started := false; var seen_txt := {}; var evo_n := 0; var real := 0.0; var ran := false; var shooting := 0
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a: opt[a.get_slice("=", 0).trim_prefix("--")] = a.get_slice("=", 1)
	Engine.time_scale = float(opt.get("speed", "1")); process_mode = PROCESS_MODE_ALWAYS; RenderingServer.render_loop_enabled = false
	G.S.opt.bl = int(opt.get("bl", "1"))
	for i in G.SLOTS: G.wipe(i)
func say(s: String) -> void: print("[bot %4d] %s" % [int(real), s])
func shot(n: String, delay := 0.0) -> void:
	if shots.has(n) or not opt.has("out"): return
	shots[n] = 1; shooting += 1
	if delay > 0: await get_tree().create_timer(delay).timeout
	# 需搭配 --fixed-fps 60：平常不畫，只在截圖前畫 5 格
	RenderingServer.render_loop_enabled = true
	for i in 5: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image(); if im: im.save_jpg("%s/%02d_%s.jpg" % [opt.out, shots.keys().find(n) + 1, n], .8)
	shooting -= 1; if shooting == 0: RenderingServer.render_loop_enabled = false
func _process(dt: float) -> void:
	real += dt / Engine.time_scale; tick -= dt; cool -= dt
	if tick > 0 or shooting: return
	if not G.bat.visible and thrown_t.size():
		for w in thrown_t: thrown[w] = true; say("故意輸：" + w)
		thrown_t.clear()
	tick = .12; var S: Dictionary = G.S; var M = G.main
	if real > float(opt.get("limit", "6000")): say("逾時！ch=%s map=%s busy=%s" % [S.ch, S.map, G.busy]); shots.erase("timeout"); await shot("timeout"); get_tree().quit(1); return
	if S.ch != log_ch:
		log_ch = S.ch; if opt.has("dump"): FileAccess.open("%s_%d.json" % [opt.dump, S.ch], FileAccess.WRITE).store_string(JSON.stringify(S))
		say("進度 ch=%d 地圖=%s 隊伍=%s" % [S.ch, S.map, S.party.map(func(m): return "%s%d" % [G.D[m.no].n, m.lv])]); if S.ch >= int(opt.get("stop", "99")): get_tree().quit(0); return
	var lr := "湖%s 岩%s 村%s 原%s 雪%s 裂%s" % [S.f.get("lk", 0), S.f.get("rk", 0), S.f.get("v", 0), S.f.get("g", 0), S.f.get("h", 0), S.f.get("t", 0)]
	if S.ch >= 9 and lr != log_lr: log_lr = lr; say("%s 隊伍=%s 種=%d 餘球%d" % [lr, S.party.map(func(m): return "%s%d" % [G.D[m.no].n, m.lv]), G.spc(), S.bag.orb])
	if opt.has("trace") and S.map != log_map: log_map = S.map; say("地圖 %s hp=%s" % [S.map, S.party.map(func(m): return "%d/%d" % [m.hp, G.mx(m)])])
	if opt.has("every") and not M.ttl.visible: shot("s%04d" % (int(real / float(opt.every)) * int(opt.every))); if shooting: return
	var sg := "%s|%s|%s|%s|%s|%s|%s" % [S.map, M.player.position if M.player else 0, G.bat.visible, G.bat.ml.text, G.dlg.tx.text, G.busy, G.pan.head.text if G.pan.visible else ""]
	if sg != sig: sig = sg; sig_t = real
	elif real - sig_t > 90:
		var b: Dictionary = G.bat.B; say("沒有動靜！ch=%d %s 選項=%s hp=%s 回合=%s %s 對 %s 招=%s 覆蓋=%s 進化=%s 呼喚=%s 結尾=%s 選擇=%s" % [S.ch, sg.replace("\n", " "), G.bat.slots.map(func(x): return x[1]), S.party.map(func(m): return m.hp), b.get("turn"), b.get("me", {}).get("no"), b.get("foe", {}).get("no"), b.get("foe", {}).get("mv"), G.fader.modulate.a, G.evo.visible, G.hold.visible, M.endc.visible, G.dlg.ch.visible]); get_tree().quit(1); return
	for l in M.get_children(): if l is CanvasLayer and l.layer == 40:
		var q: Splash = l.get_child(0).get_child(0)
		for k in [.8, 1.4, 2.0, 2.7, 3.4, 4.2]: if q.t > k: shot("brand%d" % (k * 10))
		if q.t < 4.3: return
	if M.ttl.visible:
		if G.busy or started: return
		shot("title"); if cool < -2.5:
			started = true
			if opt.has("save"): M.start_game(G.check(FileAccess.get_file_as_string(opt.save)))
			else: G.story.prologue()
		return
	for l in M.get_children(): if l is CanvasLayer:
		for q in l.get_child(0).get_children():
			if q is Lights:
				shot("lights%d" % q.got, .9); if shooting: return
				if q.L and cool < 0: cool = .3; q.reach(q.L[0].p, 60)
				return
			if q is Credits:
				for k in [6, 20, 40, 60, 76]: if q.t > k: shot("credits%d" % k)
				if not shooting and q.t > (78 if opt.has("out") else 4): q.finish()
				return
	if G.evo.visible: shot("evolve", 1.0); return
	if M.endc.visible:
		shot("end%d" % S.ch, .6); if shooting: return
		if cool < 0: cool = 2.5; _press(M.endc, "繼續探索")
	elif G.hold.visible: shot("hold", .2); G.hold.on = true
	elif G.pan.visible: _panel()
	elif G.dlg.ch.visible:
		var b = G.dlg.ch.get_children().map(func(x): return x.text); shot("choice_" + b[0].left(4)); if shooting: return
		var i := 0
		if b[0] == "整理隊伍和牧場": i = 1
		if opt.has("alt") and b[0] in ["會。", "對不起。", "要不要跟我走？", "我把牠帶出來。", "我幫妳特訓，贏比賽。", "把照片放回去"]: i = 1
		if b[0] == "看看鈴獸牧場": i = 1
		if b[0] == "先去琉璃湖。" and opt.get("way", "lake") == "rock": i = 1
		if b[0] == "問算命婆婆": asked += 1; i = mini(asked - 1, 3)
		if b[0] == "是毛球狸！": i = 2
		if b[0].begins_with("唸《"): i = randi() % 3
		if b[0].begins_with("出發去") and opt.has("alt"): i = 1
		if b[0] == "你不壞。" and opt.has("alt"): i = 1
		if b[0] == "第三座橋墩怎麼了？" and opt.has("alt"): i = 1
		if b[0] == "我來跟牠打。": i = 0 if opt.has("fightturtle") else 1
		G.dlg.chosen.emit(i)
	elif G.dlg.active():
		if G.dlg.cgv.visible: shot("cg_" + G.dlg.cg_name, .5)
		if G.dlg.nm.visible: shot("dlg_" + G.dlg.nl.text)
		if opt.has("talk") and G.dlg.nm.visible and not G.dlg.typing and not G.dlg.cgv.visible: shot("t%03d_%s_%s" % [S.ch, S.map, "%s-%s" % G.dlg.slot], .25); if shooting: return
		if G.dlg.tx.text.contains(opt.get("find", "@@")): G.dlg.typing = false; shot("find%d" % G.dlg.tx.text.length(), .6)
		if G.dlg.tx.text.length() > 48: shot("long")
		if shooting: return
		_fit()
		if opt.has("auto"): G.S.opt.auto = 1 # 測試自動播放：不點畫面，等它自己走
		else: G.dlg.next()
	elif G.bat.visible: _battle()
	elif G.busy == 0 and M.map: _walk()
func _fit() -> void:
	var l: Label = G.dlg.tx
	if l.get_line_count() * 50 > G.dlg.box.size.y - 60 and not seen_txt.has(l.text): seen_txt[l.text] = 1; say("對話框放不下（%d 行）：%s" % [l.get_line_count(), l.text])
func _press(n: Node, t: String) -> bool:
	for b in n.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled and (b.text == t or b.find_children("*", "Label", true, false).any(func(l): return l.text == t)): b.pressed.emit(); return true
	return false
func _panel() -> void:
	var t: String = G.pan.head.text; shot("panel_" + t.left(5).replace("／", ""), .1); if shooting: return
	if t == "選一個夥伴": G.pan.pick(int(opt.get("pick", "1")))
	elif t in ["新的夥伴", "又遇見了"]: G.pan.pick("ok")
	elif "學會了" in t: G.pan.pick("ok")
	elif "想學" in t: G.pan.pick(0)
	elif t == "換誰上場？":
		var best := -1
		for i in G.S.party.size(): if G.S.party[i].hp > 0 and not is_same(G.S.party[i], G.bat.B.me) and (best < 0 or G.S.party[i].lv > G.S.party[best].lv): best = i
		G.pan.pick(best if best >= 0 else "x")
	elif t == "鐘聲之路" and belli >= 0:
		shot("bells%d" % S_rung()); if shooting: return
		G.pan.pick(belli if G.story.bell_on(belli) else "b"); belli = -1; belln += 1
	elif t == "背包" and G.bat.visible: G.pan.pick(bagk if bagk else "x"); bagk = ""
	elif t == "要給誰用？": G.pan.pick(maxi(0, G.S.party.find(G.bat.B.me)))
	elif t == "雜貨攤": G.pan.pick("orb" if G.S.coin >= 20 and G.S.bag.orb < 15 else "potion" if G.S.coin >= 15 and G.S.bag.potion < 6 else "x")
	elif t == "聽聲音，挑壞鐵":
		var cs: Array = G.pan.body.find_children("*", "GridContainer", true, false)[0].get_children().map(func(b): return " ".join(b.find_children("*", "Label", true, false).map(func(l): return l.text)))
		var bad: int = cs.filter(func(x): return "壞的" in x).size()
		if plq >= 0 and "咚" in cs[plq] and not "壞的" in cs[plq]: G.pan.pick("m"); return
		if bad == 3: plq = -1; G.pan.pick("ok"); return
		plq = (plq + 1) % 8; G.pan.pick(plq)
	elif tourq.size(): cool = .4; G.pan.pick(tourq.pop_front())
	else: G.pan.pick("x")
var said_far := {}; var asked := 0; var sided := {}
var belli := -1; var belln := 0; var homed := 0
func S_rung() -> int: return G.story.rung()
var plq := -1; var thrown := {}; var thrown_t := {}; var bagk := ""; var tourq := []
func _battle() -> void:
	var sl: Array = G.bat.slots; if sl.is_empty(): return
	var B: Dictionary = G.bat.B; var m: Dictionary = B.me; var f: Dictionary = B.foe; var S: Dictionary = G.S
	var cmd := sl.any(func(x): return x[1] == "cmd"); var mv: int = sl.filter(func(x): return x[1] == "move").size(); var off := mv - 1 if mv and cmd else 0
	shot("battle_" + (B.tr if B.tr else "wild") + ("" if cmd else "_moves"), .1); if shooting: return
	# 每種對手第一場故意輸，測試輸了以後的流程
	var who: String = B.tr if B.tr else "turtle" if B.nc else "wild%d" % S.ch; var lose: bool = opt.has("throwfight") and not B.tut and not thrown.get(who, false)
	if lose: thrown_t[who] = 1; for q in S.party: q.hp = mini(q.hp, 1)
	if sl[0][1] == "opt":
		shot("learn")
		if not shooting: G.bat.act.emit(0)
		return
	if G.forgot.has(m.id) and cmd: shot("forget"); if not shooting: G.bat.act.emit(0)
	if G.forgot.has(m.id) and cmd: return
	if cmd and not lose:
		if B.core == f.no and not opt.has("alt"): G.bat.act.emit(sl.filter(func(x): return x[1] in ["cmd", "move"]).size() - 1); return
		var want: bool = not B.tr and not B.nc and S.bag.orb > 0 and (B.tut or not G.has(f.no) or S.party.size() < 4)
		if want and f.hp < G.mx(f) * .55: bagk = "orb"; G.bat.act.emit(1 + off); return
		if not B.called and (G.has_st(m) or m.hp < G.mx(m) * .5): G.bat.act.emit(3 + off); return
		if B.tr and m.hp < G.mx(m) * .4 and S.bag.soup + S.bag.potion > 0: bagk = "soup" if S.bag.soup else "potion"; G.bat.act.emit(1 + off); return
	if cmd and B.guard == 2 and S.bag.orb < 1: G.bat.act.emit(sl.filter(func(x): return x[1] in ["cmd", "move"]).size() - 1); return # 球用完就先離開
	if not mv: G.bat.act.emit(0); return
	if lose:
		var li: int = m.mv.size() - 1
		while li > 0 and (m.mv[li][1] < 1 or li == B.fogi): li -= 1
		G.bat.act.emit(li); return
	var bi := 0; var bv := -1.0; var soft: bool = not B.tr and not B.nc and S.bag.orb > 0 and (not G.has(f.no) or S.party.size() < 4)
	for i in m.mv.size():
		var v: Dictionary = G.M[m.mv[i][0]]; if m.mv[i][1] < 1 or i == B.fogi: continue
		var d: float = 0.5 if v.c == "s" else G.dmg(m, B.mb, f, B.fb, v, false, .92) * v.a / 100.0
		if soft and d >= f.hp: d = 1.0 / d
		if d > bv: bv = d; bi = i
	G.bat.act.emit(bi)
func ent(sp: String) -> Actor:
	var p: Vector2 = G.main.map.spot(sp)
	for e in G.main.ents: if e.position.distance_to(p) < 1 and e.act.is_valid(): return e
	return null
func use(sp: String) -> void:
	if opt.has("dbg"): say("use %s ent=%s d=%s busy=%d talk=%s" % [sp, ent(sp), ent(sp).position.distance_to(G.main.player.position) if ent(sp) else -1, G.busy, G.dlg.active()])
	var e := ent(sp); if e == null: say("找不到 " + sp + " @" + G.S.map); return
	if e.position.distance_to(G.main.player.position) < e.near * .95: G.main.interact(e)
	elif cool < 0: cool = 1.5; if not G.main.walk_toward(e.position + Vector2(0, 30 if e.position.y < G.main.player.position.y else -14), e): say("走不到 " + sp)
func to(m: String) -> void:
	if cool > 0: return
	cool = 1.5
	for e in G.main.map.exits: if e.node.to_map == m:
		var c := Vector2.ZERO; for v in e.poly: c += v / e.poly.size()
		G.main.walk_toward(c); return
const ROADS := {"plaza": ["lane", "road", "market"], "market": ["plaza"], "lane": ["plaza"], "road": ["plaza", "moss", "ford"], "ford": ["road", "hill", "mist"], "hill": ["ford"], "mist": ["ford", "lake"], "lake": ["mist"], "moss": ["road", "ruins", "glade"], "ruins": ["moss", "hall"], "hall": ["ruins"], "glade": ["moss", "deep"], "deep": ["glade", "canyon"], "canyon": ["deep", "forge", "high"], "forge": ["canyon"], "high": ["canyon", "gear", "snow"], "snow": ["high", "inn", "rift"], "inn": ["snow", "ice"], "ice": ["inn"], "rift": ["snow", "tower1"], "tower1": ["rift", "tower2"], "tower2": ["tower1", "stairs"], "stairs": ["tower2", "altar"], "altar": ["stairs"], "gear": ["high", "top"], "top": ["gear"], "gate": ["plaza"], "fog": []}
func hop(a: String, b: String) -> String:
	var q := [[a]]; var done := {a: 1}
	while q.size():
		var p: Array = q.pop_front()
		if p[-1] == b: return p[1] if p.size() > 1 else a
		for n in ROADS[p[-1]]: if not done.has(n): done[n] = 1; q.append(p + [n])
	return a
func dist(a: String, b: String) -> int:
	var k := 0
	while a != b and k < 30: a = hop(a, b); k += 1
	return k
func at(m: String) -> bool:
	if G.S.map == m: return true
	if G.S.map == "lake" and G.S.f.get("lk", 0) >= 4 and G.main.player.position.x > 740 and G.main.player.position.y < 400: use("back"); return false
	# 很遠的地方，而且兩邊都有敲過的鐘：用鐘過去
	var me: int = G.story.bell_at(G.S.map)
	if me >= 0 and G.S.ch >= 5 and G.S.ch < 15 and G.story.ROUTES[me].size() > 4 and G.story.stay() == "" and not (G.S.map == "tower1" and inside(G.main.player.position)) and not (G.S.map == "lake" and G.main.player.position.x > 700):
		var best := -1; var bd := dist(G.S.map, m) - 1
		for i in G.story.ROUTES.size():
			var a: String = G.story.ROUTES[i][0]
			if a != G.S.map and G.story.bell_on(i) and not (a == "plaza" and G.story.silent()) and dist(a, m) < bd: bd = dist(a, m); best = i
		if best >= 0: belli = best; poke(G.story.ROUTES[me][4]); return false
	var n := hop(G.S.map, m)
	var p: Vector2 = G.main.player.position
	if G.S.map == "moss" and n == "glade": use("bush")
	elif G.S.map == "tower1" and inside(p) and n != "tower2": use("out")
	elif G.S.map == "tower1" and n == "tower2": use("stairs" if inside(p) else "door")
	else: to(n)
	return false
func inside(p: Vector2) -> bool: return p.y < 360 and p.x > 715
func hurt() -> bool: return G.S.party.filter(func(m): return m.hp > G.mx(m) * .45).size() < maxi(1, G.S.party.size() / 2)
func hunt(m: String) -> void:
	if not at(m): return
	if G.main.wild.is_empty(): G.main.spawn(true); return
	if cool > 0: return
	cool = .5; var w: Array = G.main.wild.duplicate(); w.sort_custom(func(a, b): return a.position.distance_to(G.main.player.position) < b.position.distance_to(G.main.player.position)); G.main.walk_toward(w[0].position)
func top() -> int: return G.S.party.reduce(func(a, m): return maxi(a, m.lv), 0)
func _walk() -> void:
	for n in G.main.get_children(): if n is Storm:
		shot("storm", 2.0); if shooting: return
		if n.get_instance_id() != zaps: zaps = n.get_instance_id(); say("雷雨試煉開始 easy=%d" % n.easy)
		if cool < 0: cool = .4; G.main.walk_toward(n.goal)
		return
	var S: Dictionary = G.S; var M = G.main; shot("map_%s" % S.map, 2.5); if shooting: return
	if M.player.position.distance_to(lastp) < 1: stuck += .12
	else: stuck = 0; lastp = M.player.position
	if stuck > 12: say("卡住 map=%s ch=%d pos=%s target=%s hurt=%s wild=%s cool=%.1f exits=%s" % [S.map, S.ch, M.player.position, M.target, hurt(), M.wild.map(func(w): return M.find_path(w.position).size()), cool, M.map.exits.map(func(e): return M.find_path(e.poly[0]).size())]); stuck = 0; await shot("stuck%d" % shots.size()); M.target = {}; cool = 0
	if S.ch >= 5 and hurt():
		if S.map in ["road", "glade"]: use("camp")
		elif S.map in ["mist", "lake"]:
			if at("mist"): use("house")
		elif S.map in ["canyon", "forge"] and S.f.get("rk", 0) != 2:
			if at("canyon"): use("tent")
		elif S.map in ["high", "gear", "top"]:
			if at("gear"): use("baker")
		elif S.map in ["snow", "inn", "ice"]:
			if at("inn"): use("wen")
		elif S.map in ["rift", "tower1", "tower2"] and S.f.get("t", 0) >= 2:
			if at("rift"): use("camp")
		elif S.map in ["stairs", "altar"]:
			if at("altar"): use("bench")
		elif S.map == "rift": at("snow")
		elif S.map in ["deep", "canyon", "forge"]: at("glade")
		elif S.map == "ruins" and S.ch >= 8: use("xiaodi")
		else: at("road")
		return
	if opt.has("grind"): # 一直打野生鈴獸，偶爾故意輸
		if randf() < .02: thrown.clear()
		fights += 1; if fights % 4000 == 0: say("練功中")
		hunt(opt.grind); return
	if S.ch >= 5 and S.party.size() < 6 and S.ranch.size() and cool < 0: # 從牧場帶進隊伍
		var bi := 0; for i in S.ranch.size(): if S.ranch[i].lv > S.ranch[bi].lv: bi = i
		cool = .5; tourq = ["ranch", ["r", bi], "join", "x"]; M.open_menu(); return
	if S.ch >= 6 and S.map == "moss" and homed == 0 and S.bag.home > 0: homed = 1; say("用回村鈴"); tourq = ["bag", "home"]; M.open_menu(); return
	if homed == 1: homed = 2; say("回村鈴到了 " + S.map); shot("home", 1.0); return
	if opt.has("guard") and S.ch >= int(opt.get("gfrom", "11")) and S.ch <= 14 and (S.ch != 10 or S.f.get("v", 0) == 0) and G.story.stay() == "" and guard_tour(): return
	if opt.has("side") and S.ch >= 4 and S.ch != 10 and G.story.scene == "":
		for e in M.ents:
			if not e.has_meta("side") or not e.act.is_valid(): continue
			var sk := "%s@%d" % [e.get_meta("side"), S.ch]
			if sided.get(sk, 0) >= 3 or not S.party.any(func(m): return m.hp > 0): continue
			var q: Array = M.find_path(e.position); if q.is_empty() or q[-1].distance_to(e.position) > e.near * .9 and M.player.position.distance_to(e.position) > e.near * .95: if not said_far.has(sk): said_far[sk] = 1; say("走不到 " + sk + " %s" % (q[-1].distance_to(e.position) if q else -1)); sided[sk] = 9; continue
			if poke(e.position): sided[sk] = 9; say("聊天 " + sk)
			else: sided[sk] = sided.get(sk, 0) + .004; if sided[sk] >= 3: say("到不了 " + sk + " %s" % M.player.position)
			return
	if opt.has("side") and G.story.stay() == "":
		for t in {6: ["lane", "market"], 12: ["market", "forge", "gear", "mist", "canyon"], 13: ["market"], 16: ["lane", "market", "mist", "canyon", "gear", "snow", "inn", "hall", "high"]}.get(int(S.ch), []):
			var tk := "%s@%d" % [t, S.ch]
			if sided.has(tk): continue
			if fly(t) if S.ch >= 15 else at(t): sided[tk] = 1; say("到了 " + tk)
			return
	match int(S.ch):
		0: if cool < 0: cool = 2; M.walk_toward(Vector2(430, 750))
		2: if at("lane") and cool < 0: cool = 1; M.walk_toward(Vector2(470, 480))
		3: if at("plaza"): use("chenghai")
		4: if at("road") and cool < 0: cool = 1.5; M.walk_toward(Vector2(760, 690))
		5:
			if not menu_done: menu_done = true; tourq = ["team", 0, "b", "b", "dex", "bag", "b", "log", "b", "set", "spd", "b", "x"]; M.open_menu()
			elif S.party.size() < int(opt.get("want", "3")) or top() < int(opt.get("lv1", "8")): hunt("road")
			elif at("road"): use("aran")
		6:
			if tour == 0 and G.flag("mei"): tour = 1
			elif tour == 0:
				if at("plaza"): use("meihua")
			elif tour == 1:
				if at("plaza"): use("stall"); tour = 2 if S.coin < 15 or S.bag.orb >= 15 else 1
			elif tour == 2: use_done(at("moss"))
		7: if at("ruins"): use("xiaodi")
		8:
			if top() < int(opt.get("lv2", "15")): hunt("moss" if top() < 11 else "ruins")
			elif at("hall"): use("linye")
		9:
			if not G.flag("c9"):
				if at("glade"): use("chest9")
			elif not G.flag("c8"):
				if at("glade"): use("chest8")
			elif S.party.size() < 6: hunt("glade")
			else: far()
		10:
			match int(S.f.get("v", 0)):
				0: at("road")
				1:
					for i in 3: if not G.flag("ls%d" % i): if at("road"): use("lost%d" % i); return
				_: at("plaza")
		11:
			var g: int = S.f.get("g", 0); var need: int = [0, 26, 28, 30, 0][g] + int(opt.get("up", "0"))
			if g > 0 and top() < need: hunt("high"); return
			match g:
				0: at("high")
				1: if at("gear"): use("twins")
				2: if at("high"): use("leisha2")
				3: at("top")
		12:
			var h: int = S.f.get("h", 0); if top() < [0, 0, 0, 34, 0][h] + int(opt.get("up", "0")) and h == 3: hunt("snow"); return
			match h:
				0: at("snow")
				1: if at("inn"): use("wen")
				2, 3: if at("ice"): use("xueyin")
				_: at("inn")
		13:
			var t: int = S.f.get("t", 0); var need: int = [0, 0, 37, 38, 0, 40, 0][t] + int(opt.get("up", "0"))
			if top() < need and S.map != "tower2": hunt("snow" if t < 2 else "rift"); return
			match t:
				0: at("rift")
				1: if at("rift"): use("wuye")
				2, 3: if at("tower1"): use("moer" if inside(M.player.position) else "door")
				4, 5: at("tower2")
		14:
			if not opt.has("quick") and not hearts(): return
			match int(S.f.get("n", 0)):
				0: at("stairs")
				1: at("altar")
				_:
					if top() < 41 + int(opt.get("up", "0")): hunt("stairs")
					elif at("altar"): use("eclipse")
		15:
			if not menu2: menu2 = true; tourq = ["heart", "b", "dex", "b", "go", 11]; M.open_menu(); return
			for c in [["canyon", "", "y1"], ["gear", "twins", "y2"], ["ice", "xueyin", "y3"], ["inn", "wen", "y4"], ["tower1", "klaus", "y5"], ["lake", "jie", "y6"], ["mist", "fisher", "y7"]]:
				if G.flag(c[2]): continue
				if fly(c[0]) and c[1] != "":
					if c[0] == "tower1" and inside(M.player.position): use("out")
					else: use(c[1])
				return
			fly("altar")
		16:
			for n in G.story.LEGENDS:
				if legs.has(n) or (n == 300 and G.story.legends() < 11): continue
				var L: Array = G.story.LEGENDS[n]
				if G.has(n) or tries.get(n, 0) > int(opt.get("tries", "3")): legs[n] = 1; say("守護鈴獸 %d %s 試了 %d 次" % [n, "結伴" if G.has(n) else "沒抓到", tries.get(n, 0)]); return
				if S.bag.orb < 12: S.bag.orb = 40
				if hurt(): G.heal_all()
				if fly(L[0]): tries[n] = tries.get(n, 0) + (1 if poke(G.story.post(n)) else 0)
				return
			if not photo_ok and G.flag("photo"):
				if fly("road"): photo_ok = poke(Vector2(500, 655))
				return
			far()
var doing := ""; var menu2 := false; var legs := {}; var tries := {}; var photo_ok := false
## 用鐘聲之路飛到最近的地方，再走過去
func fly(m: String) -> bool:
	if G.S.map == m: return true
	var best := -1; var bd := 99
	for i in G.story.ROUTES.size():
		var a: String = G.story.ROUTES[i][0]; var d := 0; while a != m and d < 30: a = hop(a, m); d += 1
		if d < bd: bd = d; best = i
	var e: String = G.S.map; var k := 0; while e != m and k < 30: e = hop(e, m); k += 1
	if k <= bd + 1: return at(m)
	if cool < 0: cool = 2; var t: Array = G.story.ROUTES[best]; G.main.go(t[0], t[2], 0)
	return false
## 途中挑戰已經醒來的守護鈴獸（--guard=每隻最多試幾次）
func guard_tour() -> bool:
	if G.S.ch == 11 and G.S.f.get("g", 0) != 1: return false
	for n in G.story.LEGENDS:
		if legs.has(n) or not G.story.awake(n): continue
		if G.has(n) or tries.get(n, 0) >= int(opt.guard):
			legs[n] = 1; say("守護鈴獸 %d Lv.%d %s 試了 %d 次 通過=%s 隊伍最高 %d" % [n, G.story.guard_lv(n), "結伴" if G.has(n) else "沒抓到", tries.get(n, 0), G.flag("tr%d" % n), top()]); return true
		if G.S.bag.orb < 15: G.S.bag.orb = 15
		var L: Array = G.story.LEGENDS[n]; var P: Vector2 = G.main.player.position
		if L[0] == "lake" and G.S.map == "lake" and P.x < 740:
			use("cross"); return true
		if at(L[0]):
			if L[0] == "tower1" and inside(P): use("out")
			elif poke(G.story.post(n)): tries[n] = tries.get(n, 0) + 1
		return true
	if G.S.map == "lake" and G.main.player.position.x > 740 and G.main.player.position.y < 400: use("back"); return true
	return false
func poke(p: Vector2) -> bool:
	for e in G.main.ents: if e.position.distance_to(p) < 1 and e.act.is_valid():
		if e.position.distance_to(G.main.player.position) < e.near * .95: G.main.interact(e); return true
		if cool < 0: cool = 1.5; if not G.main.walk_toward(e.position + Vector2(0, 30 if e.position.y < G.main.player.position.y else -14), e): say("走不到 %s@%s" % [p, G.S.map])
		return false
	say("沒有東西 %s@%s" % [p, G.S.map]); return true
## 六則城鎮心事
func hearts() -> bool:
	var S: Dictionary = G.S
	for c in [["plaza", "baiyu", "sq1", 1], ["mist", "fisher", "sq2", 1], ["mist", "tailor", "p1", 1], ["lake", "ticket", "p2", 1], ["road", "kalu", "p3", 1], ["mist", "fisher", "sq2", 2], ["canyon", "fore", "sq3", 1], ["gear", "ami", "sq4", 1], ["snow", "kalu", "sq5", 1], ["snow", "film", "fmok", 1], ["snow", "kalu", "sq5", 2], ["rift", "cage", "sq6", 1]]:
		if int(S.f.get(c[2], 0)) >= c[3]: continue
		if doing != c[2] + str(c[3]): doing = c[2] + str(c[3]); say("心事 " + doing)
		if not at(c[0]): return false
		if c[1] == "film": for i in 3: if not G.flag("fm%d" % i): use("film%d" % i); return false
		if c[1] == "kalu" and c[0] == "road": poke(Vector2(855, 640)); return false
		use(c[1]); return false
	return true
func far() -> void:
	if G.S.map == "lake" and G.main.player.position.x > 700 and G.main.player.position.y < 400: use("back"); return
	var S: Dictionary = G.S; var L: int = S.f.get("lk", 0); var R: int = S.f.get("rk", 0); var first: String = opt.get("way", "lake")
	var go: String = first if (L if first == "lake" else R) < 4 else ("rock" if first == "lake" else "lake"); var need: int = int(opt.get("lv4", "19")) + (4 if L >= 4 or R >= 4 else 0)
	if L >= 4 and R >= 4:
		for c in [["ford", "chest12", "c12"], ["ford", "chest13", "c13"], ["ford", "iron0", "ir0"], ["hill", "chest14", "c14"], ["hill", "chest15", "c15"], ["hill", "iron1", "ir1"], ["lake", "chest19", "c19"], ["lake", "chest20", "c20"], ["mist", "chest18", "c18"], ["market", "chest10", "c10"], ["market", "chest11", "c11"], ["deep", "chest16", "c16"], ["deep", "chest17", "c17"], ["deep", "iron2", "ir2"], ["canyon", "chest22", "c22"], ["canyon", "chest23", "c23"], ["canyon", "iron3", "ir3"], ["forge", "chest24", "c24"], ["forge", "chest25", "c25"], ["forge", "iron4", "ir4"], ["forge", "tie", "br12"], ["high", "chest26", "c26"], ["high", "chest27", "c27"], ["high", "chest28", "c28"], ["gear", "chest29", "c29"], ["gear", "chest30", "c30"], ["gear", "chest31", "c31"], ["top", "chest32", "c32"], ["snow", "chest33", "c33"], ["snow", "chest34", "c34"], ["snow", "chest35", "c35"], ["snow", "ice0", "ib0"], ["snow", "ice1", "ib1"], ["inn", "chest36", "c36"], ["inn", "chest37", "c37"], ["ice", "chest38", "c38"], ["ice", "chest39", "c39"], ["rift", "chest40", "c40"], ["rift", "chest41", "c41"], ["rift", "chest42", "c42"], ["tower1", "chest43", "c43"], ["tower1", "chest44", "c44"], ["tower2", "chest45", "c45"], ["stairs", "chest46", "c46"], ["stairs", "chest47", "c47"], ["stairs", "chest48", "c48"], ["altar", "chest49", "c49"], ["altar", "chest50", "c50"], ["altar", "chest51", "c51"], ["altar", "chest52", "c52"], ["canyon", "left", "c53"]]:
			if G.flag(c[2]): continue
			if doing != c[1]: doing = c[1]; say("去拿 " + c[1])
			if (fly(c[0]) if S.ch >= 15 else at(c[0])):
				if c[0] == "tower1" and inside(G.main.player.position): use("out")
				else: use(c[1])
			return
		say("完成！結伴 %d 種，隊伍 %s，輸 %d 場" % [G.spc(), S.party.map(func(m): return "%s%d" % [G.D[m.no].n, m.lv]), loses]); get_tree().quit(0); return
	if go == "lake":
		match L:
			0: at("mist")
			1: if at("lake"): use("jie")
			2:
				if top() < need: hunt("lake")
				elif at("lake"): use("qing2")
			3: if at("lake"): use("cross")
	else:
		match R:
			0: at("canyon")
			1:
				if top() < need: hunt("canyon")
				elif at("forge"): use("tie")
			2: if at("canyon"): use("edge")
func use_done(ok: bool) -> void:
	if ok and cool < 0: use("turtle")
