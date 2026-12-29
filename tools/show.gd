extends Node
## 開發用：直接開一場戰鬥，連拍指定招式。godot --path . --fixed-fps 60 -- --show --out=/tmp/x --bl=1 --mv=fire_m1,grass_ult
var opt := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a: opt[a.get_slice("=", 0).trim_prefix("--")] = a.get_slice("=", 1)
	RenderingServer.render_loop_enabled = false; await get_tree().create_timer(.5).timeout
	if opt.has("title"): await title(); return
	if opt.has("status"): await status(); return
	if opt.has("act"): await acts(); return
	if opt.has("bells"): await bells(); return
	if opt.has("gods"): await gods(); return
	if opt.has("walk"): await walks(); return
	if opt.has("catch"): await catch_run(); return
	if opt.has("evs"):
		if opt.evs == "1": await evs()
		else: await evrun()
		return
	if opt.has("guards"): await guards(); return
	if opt.has("credits"): # 片尾：直接跳到指定秒數拍照
		G.S = G.fresh(); for i in 90: G.S.caught[str(i * 3 + 1)] = 1
		G.main.ttl.visible = false; var c := Credits.new(); G.main.layer(11).add_child(c)
		for x in [2.0, 30.0, 70.0, 79.0, 82.5]: c.t = x; await get_tree().create_timer(.3).timeout; await shot("cr_%d" % x)
		get_tree().quit(); return
	G.S = G.fresh(); G.S.ch = 9; G.S.opt.bl = int(opt.get("bl", "1")); G.S.party = [G.make(int(opt.get("me", "5")), 18, {"iv": 20}), G.make(1, 9)]; G.S.bag = {"orb": 5, "potion": 3, "cure": 1, "soup": 1, "home": 1, "stew": 0}
	G.main.ttl.visible = false; G.main.hud.visible = true; G.main.set_map(opt.get("map", "moss"), Vector2(600, 600)); G.bat.start({"foe": [G.make(int(opt.get("foe", "17")), 18, {"iv": 20})]})
	await get_tree().create_timer(4.5).timeout; await shot("a_menu")
	if G.S.opt.bl != 3: G.bat.act.emit(0); await get_tree().create_timer(.3).timeout; await shot("b_moves")
	G.bat.clear(); G.bat.ml.text = "熾尾妖狐使出了招式！"
	for m in opt.get("mv", "").split(",", false):
		var me: bool = not m.begins_with("-"); m = m.trim_prefix("-"); var v: Dictionary = G.M[m]; G.bat.fx.play(v, G.bat.mm if me else G.bat.fm, G.bat.fm if me else G.bat.mm); G.bat.ml.text = "%s！" % v.n
		var n := 14 if v.k in ["ult", "m3", "p3", "m2"] else 9
		for i in n: await get_tree().create_timer(.115 if v.k != "ult" else .14).timeout; if i % (2 if v.k == "ult" else 1) == 0: await shot("m_%s_%02d" % [m, i])
		await get_tree().create_timer(1.2).timeout
	get_tree().quit()
func shot(n: String) -> void:
	RenderingServer.render_loop_enabled = true; Engine.time_scale = .02
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [opt.out, n], .85); RenderingServer.render_loop_enabled = false; Engine.time_scale = 1

## --title=1：標題畫面連拍；--title=2：存檔選單
func title() -> void:
	if opt.title == "4": slots_test(); return
	if opt.title == "3": RenderingServer.render_loop_enabled = true; for i in G.SLOTS: G.wipe(i)
	if opt.title == "3": var q: TitleScreen = G.main.ttl.get_child(-1); q.build_menu(); q.pal_t = 5.0; q.bird_t = 2.0; await get_tree().create_timer(1.0).timeout; q.tap(Vector2.ZERO); await get_tree().create_timer(11.0).timeout; get_tree().quit(); return
	var n: TitleScreen = G.main.ttl.get_child(-1); await get_tree().create_timer(.6).timeout; await shot("t0"); n.tap(Vector2.ZERO)
	for i in 14: await get_tree().create_timer(.15).timeout; await shot("t1_%02d" % i)
	await get_tree().create_timer(4.0).timeout; await shot("t2"); await get_tree().create_timer(5.0).timeout; await shot("t3")
	if opt.title == "2":
		for i in 2: var s := G.fresh(); s.ch = [7, 4][i]; s.map = ["moss", "plaza"][i]; s.play = [5200, 700][i]; s.caught = {"1": 1, "5": 1}; for q in [5, 10, 46, 16][i * 2 + 1] % 5 + 1: s.party.append(G.make([5, 10, 46, 16, 20, 4][q], 12)); G.put(i, s)
		n.build_menu(); await get_tree().create_timer(.3).timeout; await shot("m0"); G.pan.restart(); await get_tree().create_timer(.4).timeout; await shot("m5"); G.pan.pick(0); await get_tree().create_timer(.4).timeout; await shot("m6"); G.pan.pick("n"); await get_tree().create_timer(.3).timeout; G.pan.saves(); await get_tree().create_timer(.4).timeout; await shot("m1"); G.pan.pick(0); await get_tree().create_timer(.4).timeout; await shot("m2"); G.pan.pick("cp"); await get_tree().create_timer(.4).timeout; await shot("m3"); G.pan.pick("b"); await get_tree().create_timer(.3).timeout; G.pan.pick(2); await get_tree().create_timer(.4).timeout; await shot("m4")
	get_tree().quit()
## 三格存檔互不影響
func slots_test() -> void:
	for i in 3: G.wipe(i)
	var r := [G.last_slot() == -1]
	for i in 3: G.S = G.fresh(); G.S.ch = 4 + i; G.S.coin = 100 + i; G.S.party = [G.make(1, 5)]; G.slot = i; G.save()
	r.append(range(3).all(func(i): return G.read_save(i).coin == 100 + i)); G.slot = 1; G.S = G.read_save(1); G.S.coin = 999; G.save()
	r.append(G.read_save(0).coin == 100 and G.read_save(1).coin == 999 and G.read_save(2).coin == 102); G.wipe(2); r.append(G.read_save(2).is_empty() and G.read_save(0).coin == 100)
	G.put(2, G.read_save(1)); r.append(G.read_save(2).coin == 999); G.pan.paste_code; r.append(G.decode(G.encode()).coin == 999)
	# 遊戲中途：換格、重新開始、蓋掉前取消
	for i in 3: G.wipe(i)
	var w := func(): await get_tree().create_timer(.25).timeout
	G.S = G.fresh(); G.S.ch = 5; G.S.map = "road"; G.S.x = 700; G.S.y = 600; G.S.coin = 50; G.S.party = [G.make(1, 9)]; G.slot = 0; G.main.start_game(G.S); await get_tree().create_timer(3.0).timeout
	G.main.open_menu(); await w.call(); G.pan.pick("set"); await w.call(); G.pan.pick("mv"); await w.call(); G.pan.pick(1); await w.call(); r.append(G.slot == 1 and G.read_save(0).coin == 50 and G.read_save(1).coin == 50); G.pan.pick("x"); await w.call()
	G.S.coin = 77; G.save(); r.append(G.read_save(0).coin == 50 and G.read_save(1).coin == 77)
	G.main.open_menu(); await w.call(); G.pan.pick("set"); await w.call(); G.pan.pick("new"); await w.call(); G.pan.pick(0); await w.call(); G.pan.pick("n"); await w.call(); r.append(G.slot == 1 and G.S.coin == 77)
	G.pan.pick("new"); await w.call(); G.pan.pick(2); await get_tree().create_timer(2.0).timeout; r.append(G.slot == 2 and G.S.ch == 0 and G.read_save(2).is_empty() and G.read_save(0).coin == 50 and G.read_save(1).coin == 77)
	G.save(); r.append(G.read_save(2).is_empty()); G.S.ch = 2; G.S.party = [G.make(4, 5)]; G.save(); r.append(G.read_save(2).ch == 2 and G.read_save(1).coin == 77)
	for i in 3: G.wipe(i)
	print("SLOTS ", r); get_tree().quit()

## --status=1：狀態標籤、鈴獸身上的效果、跳出的大字
func status() -> void:
	G.S = G.fresh(); G.S.ch = 9; G.S.party = [G.make(int(opt.get("me", "11")), 24), G.make(1, 9)]; G.S.bag = {"orb": 5, "potion": 3, "cure": 1, "soup": 1, "stew": 0}
	G.main.ttl.visible = false; G.main.set_map(opt.get("map", "moss"), Vector2(600, 600)); G.bat.start({"foe": [G.make(int(opt.get("foe", "17")), 24)]}); await get_tree().create_timer(4.5).timeout; await shot("s0")
	var b = G.bat; for q in [[0, false, "brn"], [1, true, "par"], [2, false, "slp"]]:
		b.B.foe.st = 0 if not q[1] else b.B.foe.st; b.inflict(q[1], q[2]); for i in 4: await get_tree().create_timer(.22).timeout; await shot("a%d_%d" % [q[0], i])
		await get_tree().create_timer(1.0).timeout; await shot("a%d_z" % q[0])
	b.stage(false, "def", -1); await get_tree().create_timer(.3).timeout; await shot("b0"); await get_tree().create_timer(1.2).timeout; b.stage(true, "atk", 1); await get_tree().create_timer(.4).timeout; await shot("b1"); await get_tree().create_timer(1.2).timeout
	for k in ["res", "spd", "acc"]: b.stage(false, k, -1); b.stage(true, k, 1); await get_tree().create_timer(1.3).timeout
	await shot("c")
	G.S.party = [b.B.me, G.make(5, 26), G.make(8, 22), G.make(28, 25), G.make(46, 20), G.make(1, 9)]; G.S.party[3].hp = 0; G.S.party[2].st = "brn"; G.S.party[4].nick = "小雲"; b.B.me.st = 0
	G.pan.pick_swap("換誰上場？", func(_q): return ""); await get_tree().create_timer(.4).timeout; await shot("d_swap"); G.pan.pick("x"); await get_tree().create_timer(.3).timeout
	G.pan.detail(G.S.party[4]); await get_tree().create_timer(.4).timeout; await shot("f_name"); get_tree().quit()

## --act=fire_m1,miss:grass_p1：我方對敵方出招（含被打中的反應），每 .05 秒拍一張
func acts() -> void:
	G.S = G.fresh(); G.S.ch = 9; G.S.party = [G.make(int(opt.get("me", "5")), 24, {"iv": 20})]; G.S.bag = {"orb": 5, "potion": 3, "cure": 1, "soup": 1, "stew": 0}
	G.main.ttl.visible = false; G.main.set_map(opt.get("map", "moss"), Vector2(600, 600)); G.bat.start({"foe": [G.make(int(opt.get("foe", "17")), 24, {"iv": 20})]}); var b = G.bat
	for i in 14: await get_tree().create_timer(.05).timeout; if b.fm.a > .5 and i > 3: await shot("in_%02d" % i)
	await get_tree().create_timer(4.0).timeout; b.clear()
	for q in opt.act.split(","):
		var id: String = q.get_slice(":", q.get_slice_count(":") - 1); var v: Dictionary = G.M[id]; b.ml.text = v.n + "！"; var done := [false]
		var f := func():
			if q.begins_with("miss"): await b.fx.miss(v, b.mm, b.fm)
			elif q.begins_with("foe"): await b.fx.play(v, b.fm, b.mm); await b.react(b.mm, .3, 2.0, false)
			else:
				await b.fx.play(v, b.mm, b.fm)
				if v.c != "s": await b.react(b.fm, .4, 2.0, false)
			if q.begins_with("ko"): b.down(b.fm)
			done[0] = true
		f.call(); var n := 0; var extra := 0
		while extra < 9: await get_tree().create_timer(.05).timeout; await shot("m_%s_%02d" % [q.replace(":", "_"), n]); n += 1; extra += int(done[0])
		b.fm.reset(); await get_tree().create_timer(.6).timeout
	get_tree().quit()

## --bells=1：每一座鐘的位置、丟球機率、屬性開關、牧場與設定
func bells() -> void:
	var w := func(t := .3): await get_tree().create_timer(t).timeout
	G.S = G.fresh(); G.S.ch = 12; G.S.f = {"bl0": 1, "bl1": 1, "lk": 4, "rk": 4, "h": 3, "t": 3, "g": 4, "v": 4, "mei": 1}; G.S.coin = 500; G.S.party = [G.make(76, 20), G.make(9, 21), G.make(27, 20)]; G.S.ranch = [G.make(43, 9), G.make(289, 40), G.make(181, 30)]; G.S.bag.orb = 9; G.S.bag.home = 2; G.S.bag.potion = 3
	G.main.ttl.visible = false; G.main.hud.visible = true
	for r in G.story.ROUTES:
		if r.size() < 5: continue
		G.main.set_map(r[0], r[2]); var P: Actor = G.main.player; var ok: bool = G.main.free_at(r[2]); var a := []
		for e in G.main.ents: if e.position != r[4] and e.position.distance_to(r[4]) < 60: a.append([e.lb, e.position])
		for e in G.main.map.exits: G.S.ch = 12; a.append(G.main.find_path(e.poly[0]).size())
		G.main.mist.visible = false; await w.call(1.0); print("鐘 %s 站得住=%s 可敲=%s 記住=%s 附近=%s" % [r[0], ok, G.main.near.lb if G.main.near else "-", G.flag("bl_" + r[0]), a]); await shot("bell_" + r[0])
		if not G.flag("bl_" + r[0]): G.story.bell_near(); print("   走近後 ", G.flag("bl_" + r[0]))
	G.pan.shop(); await w.call(); await shot("p_shop"); G.pan.pick("x"); G.pan.ranch(true); await w.call(); await shot("p_ranch"); G.pan.pick("x"); G.pan.sets(); await w.call(); await shot("p_sets"); G.pan.pick("x"); G.story.routes(true); await w.call(); await shot("p_routes"); G.pan.pick("x")
	G.main.set_map("moss", Vector2(640, 515)); G.bat.start({"foe": [G.make(76, 18)]}); await w.call(5.0); await shot("b_a")
	G.bat.B.foe.hp = 5; G.bat.cards(); G.bat.act.emit(1); await w.call(); await shot("b_bag"); G.pan.pick("x"); await w.call(); await shot("b_low")
	var e := InputEventMouseButton.new(); e.pressed = true; e.button_index = MOUSE_BUTTON_LEFT; e.position = G.bat.fc.position + Vector2(60, 40); e.global_position = e.position; get_viewport().push_input(e, true); await w.call(); await shot("b_hide"); print("點情報框後 ty=", G.S.opt.ty)
	get_tree().quit()

## --guards=1：每座守護舞台、傳聞剪影與選單頁
func guards() -> void:
	var w := func(t := .3): await get_tree().create_timer(t).timeout
	G.S = G.fresh(); G.S.ch = 14; G.S.f = {"bl0": 1, "bl1": 1, "lk": 4, "rk": 4, "h": 5, "t": 6, "g": 4, "v": 4, "mei": 1, "aw": 1, "om0": 1}; G.S.party = [G.make(6, 40), G.make(9, 41)]; G.S.bag.orb = 9
	for r in G.story.ROUTES: G.S.f["bl_" + r[0]] = 1
	for n in G.story.LEGENDS: G.S.f["aw%d" % n] = 1
	G.main.ttl.visible = false; G.main.hud.visible = true
	for n in ([] if opt.guards == "2" else G.story.LEGENDS):
		G.S.ch = 16 if n in [293, 295, 298, 300] else 14
		if n == 300: for q in G.story.LEGENDS: if q != 300: G.own(q)
		G.main.set_map(G.story.LEGENDS[n][0], Vector2(600, 500)); G.main.set_map(G.story.LEGENDS[n][0], G.story.post(n) + Vector2(20, 62)); var o: bool = G.main.free_at(G.main.player.position); await w.call(1.2)
		print("舞台 %d %s 站得住=%s 可互動=%s" % [n, G.story.LEGENDS[n][0], o, G.main.near.lb if G.main.near else "-"]); await shot("g%d" % n)
	G.S.ch = 9; G.S.caught = {"288": 1}; G.S.seen["291"] = 1; G.S.f.om287 = 1; G.S.f.tr291 = 1; G.story.guards(); await w.call(); await shot("menu"); G.pan.pick("x")
	G.main.set_map("road", Vector2(760, 470)); G.S.ch = 5; await w.call(.5); Guard.pass_by(288, G.main.player.position, G.main.map.person_height); await w.call(1.6); await shot("r0"); await w.call(3.0)
	for r in G.story.RUMOR:
		G.S.ch = 13; G.S.f.t = 2; G.S.f.h = 4; G.main.set_map(r[1], G.story.ROUTES[G.story.bell_at(r[1])][2] if G.story.bell_at(r[1]) >= 0 else Vector2(670, 560)); await w.call(.5); Guard.rise(r[0], G.main.player.position, G.main.map.person_height, r[3]); await w.call(1.8); await shot("r%d" % r[0]); await w.call(2.0)
	get_tree().quit()

## --gods=1：十二隻守護鈴獸的登場、戰鬥畫面，還有學招式的面板
func gods() -> void:
	var w := func(t := .3): await get_tree().create_timer(t).timeout
	G.S = G.fresh(); G.S.ch = 16; G.S.f = {"bl0": 1}; G.S.party = [G.make(int(opt.get("me", "6")), 40), G.make(9, 41)]; G.S.bag.orb = 9; G.main.ttl.visible = false; G.main.hud.visible = true
	var m: Dictionary = G.S.party[0]; print("會的招式 ", m.mv, " 回想 ", G.pan.known(m))
	G.pan.learn(m, "fire_m1"); await w.call(); await shot("q_learn"); G.pan.pick("no"); await w.call(.1); G.pan.recall(m); await w.call(); await shot("q_recall"); G.pan.pick("x"); await w.call(.1); G.pan.detail(m); await w.call(); await shot("q_detail"); G.pan.pick("x"); await w.call(.1)
	for n in G.story.LEGENDS:
		if opt.gods != "1" and int(opt.gods) != n: continue
		G.main.set_map(G.story.LEGENDS[n][0], Vector2(600, 500)); G.bat.start({"foe": [G.make(n, 45)], "nc": true, "guard": 1, "bgm": "legend"}); await w.call(3.9); await shot("a%d" % n); await w.call(5.0); await shot("b%d" % n)
		G.bat.visible = false; G.bat.B.guard = 0; G.busy = 0
		if G.bat.title: G.bat.title.queue_free(); G.bat.title = null
		await w.call(.1)
	get_tree().quit()

## --evs=1：村民大頭照與六段小插曲的劇情圖
func evs() -> void:
	G.S = G.fresh(); G.S.ch = 12; G.main.ttl.visible = false; G.main.hud.visible = true; G.main.set_map("plaza", Vector2(620, 480)); var D = G.dlg
	for q in [["風鈴師傅", "一個風鈴要燒三次。"], ["老先生", "三斤？我沒有要買魚！"], ["水果攤老闆", "橘子被偷了！"], ["算命婆婆", "你包包沒關好。"], ["磨坊主人", "第十八次。"], ["藥房老闆", "藥！我賣藥！"], ["裁縫師", "這件要改。"], ["鐘錶匠", "昨天沒有爆炸。"], ["老太太", "現在是下午。"], ["登山客", "湯太好喝了。"], ["高個子", "祕密任務！"], ["矮個子團員", "你地圖拿反了啦。"]]:
		D.say("hero", "你好。"); await get_tree().create_timer(.4).timeout; D.next(); D.next(); await get_tree().create_timer(.2).timeout
		D.say("@" + q[0], q[1]); await get_tree().create_timer(.9).timeout; await shot("f_" + q[0]); D.next(); D.next(); await get_tree().create_timer(.2).timeout; D.hush()
	for i in 6: D.pic("ev%d" % (i + 1)); D.say("hero", "這裡是台詞的位置，看看有沒有擋到臉。"); await get_tree().create_timer(4.0).timeout; await shot("ev%d" % (i + 1)); D.next(); D.next(); await get_tree().create_timer(.2).timeout; D.hush()
	get_tree().quit()

## --evs=2：把五段沒有戰鬥的小插曲從頭跑完，每張劇情圖拍一張
func evrun() -> void:
	G.S = G.fresh(); G.S.ch = 14; G.S.party = [G.make(6, 40)]; G.main.ttl.visible = false; G.main.hud.visible = true; G.main.set_map("market", Vector2(600, 520)); var D = G.dlg; var st: Array = [false]
	for q in [["ev1", [3, 2]], ["ev3", [1]], ["ev4", [0]], ["ev5", [2]], ["ev6", [2]]]:
		var picks: Array = q[1].duplicate(); st[0] = false; var seen := ""; var run := func(): await G.story.call(q[0]); st[0] = true
		run.call(); var n := 0
		while not st[0] and n < 2000:
			n += 1; await get_tree().create_timer(.12).timeout
			if D.cgv.visible and D.box.visible and D.cg_name + D.tx.text != seen: seen = D.cg_name + D.tx.text; print(q[0], " 圖=", D.cg_name, " ", D.nl.text if D.nm.visible else "旁白", "：", D.tx.text)
			if D.ch.visible: D.chosen.emit(picks.pop_front())
			elif D.active(): D.next()
		print(q[0], " 結束=", st[0], " 旗標=", G.flag(q[0]), " 圖收起=", not D.cgv.visible, " busy=", G.busy)
	get_tree().quit()

## --catch=編號 [--party=隻數]：試煉一擊打贏，看回血、丟球、收服，再在地圖上走兩步
func catch_run() -> void:
	var w := func(t := .3): await get_tree().create_timer(t).timeout
	var n := int(opt["catch"]); G.S = G.fresh(); G.S.ch = 16; G.S.f = {"bl0": 1}; for i in int(opt.get("party", "2")): G.S.party.append(G.make([6, 9, 27, 46, 28, 8][i], 99))
	G.S.bag.orb = 9; G.main.ttl.visible = false; G.main.hud.visible = true; G.main.set_map(G.story.LEGENDS[n][0], Vector2(600, 500)); var b = G.bat; var st: Array = [false]; var log := []; var adv := 0; var was := false; var shots := {}
	var run := func(): await G.story.legend(n); st[0] = true
	run.call(); var k := 0
	while not st[0] and k < 4000:
		k += 1; await w.call(.1); if b.title and not was: adv += 1
		was = b.title != null
		if b.visible and (log.is_empty() or log[-1] != b.ml.text) and b.ml.text: log.append(b.ml.text); if b.ml.text.contains("現在可以丟球") : await shot("y_heal")
		if G.dlg.ch.visible: G.dlg.chosen.emit(0)
		elif G.dlg.active(): if b.visible and not shots.has("d"): shots.d = 1; await w.call(1.5); await shot("y_yes")
		if G.dlg.active() and not G.dlg.ch.visible: G.dlg.next()
		if G.pan.visible: print("視窗：", G.pan.head.text); G.pan.pick("orb" if G.pan.head.text == "背包" else "ok")
		if G.hold.visible: G.hold.on = true
		if b.visible and b.slots.filter(func(x): return x[1] == "cmd").size():
			if b.B.guard == 1: b.B.me.hp = G.mx(b.B.me); b.act.emit(0)
			else: if not shots.has("m"): shots.m = 1; await shot("y_menu")
			if b.B.guard == 2: b.B.sure = true; b.act.emit(1)
		elif b.visible and b.slots.filter(func(x): return x[1] == "move").size():
			var mi := 0; for i in b.B.me.mv.size(): if G.M[b.B.me.mv[i][0]].w: mi = i
			b.B.foe.hp = 1; b.act.emit(mi)
	print("結束=", st[0], " 登場次數=", adv, " 結伴=", G.has(n), " 隊伍=", G.S.party.map(func(m): return m.no), " 牧場=", G.S.ranch.map(func(m): return m.no), " busy=", G.busy); print("\n".join(log)); await w.call(.4); await shot("y_after")
	get_tree().quit()

## --walk=1：守護鈴獸跟在主角後面走（從左邊跟、從上面跟、從下面跟）
func walks() -> void:
	G.S = G.fresh(); G.S.ch = 16; G.S.f = {"bl0": 1}; G.main.ttl.visible = false; G.main.hud.visible = true; var i := 0
	for q in [[288, "plaza", Vector2(1, 0)], [293, "moss", Vector2(0, 1)], [291, "road", Vector2(0, -1)], [300, "high", Vector2(1, 0)], [290, "snow", Vector2(-1, 0)], [6, "plaza", Vector2(1, 0)]]:
		G.S.party = [G.make(q[0], 40)]; G.main.set_map(q[1], Vector2(680, 480)); G.main.player.position = Vector2(680, 480); G.main.trail.clear()
		for k in 40: G.main.trail.append(Vector2(680, 480) - q[2] * (39 - k) * 4.2)
		await get_tree().create_timer(.8).timeout; await shot("w%d" % i); i += 1
	get_tree().quit()
