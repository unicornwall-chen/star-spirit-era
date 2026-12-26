extends Node
## 開發用：直接開一場戰鬥，連拍指定招式。godot --path . --fixed-fps 60 -- --show --out=/tmp/x --bl=1 --mv=fire_m1,grass_ult
var opt := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a: opt[a.get_slice("=", 0).trim_prefix("--")] = a.get_slice("=", 1)
	RenderingServer.render_loop_enabled = false; await get_tree().create_timer(.5).timeout
	if opt.has("title"): await title(); return
	G.S = G.fresh(); G.S.ch = 9; G.S.opt.bl = int(opt.get("bl", "1")); G.S.party = [G.make(int(opt.get("me", "5")), 18, {"iv": 20}), G.make(1, 9)]; G.S.bag = {"orb": 5, "potion": 3, "cure": 1, "soup": 1}
	G.main.ttl.visible = false; G.main.hud.visible = true; G.main.set_map(opt.get("map", "moss"), Vector2(600, 600)); G.bat.start({"foe": [G.make(int(opt.get("foe", "17")), 18, {"iv": 20})]})
	await get_tree().create_timer(4.5).timeout; await shot("a_menu")
	if G.S.opt.bl != 3: G.bat.act.emit(0); await get_tree().create_timer(.3).timeout; await shot("b_moves")
	G.bat.clear(); G.bat.ml.text = "熾尾妖狐使出了招式！"
	for m in opt.get("mv", "").split(",", false):
		var me: bool = not m.begins_with("-"); m = m.trim_prefix("-"); var v: Dictionary = G.M[m]; G.bat.fx.play(v, G.bat.mm if me else G.bat.fm, G.bat.fm if me else G.bat.mm); G.bat.ml.text = "%s！" % v.n
		var n := 14 if v.k == "ult" else 7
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
		n.build_menu(); await get_tree().create_timer(.3).timeout; await shot("m0"); G.pan.saves(); await get_tree().create_timer(.4).timeout; await shot("m1"); G.pan.pick(0); await get_tree().create_timer(.4).timeout; await shot("m2"); G.pan.pick("cp"); await get_tree().create_timer(.4).timeout; await shot("m3"); G.pan.pick("b"); await get_tree().create_timer(.3).timeout; G.pan.pick(2); await get_tree().create_timer(.4).timeout; await shot("m4")
	get_tree().quit()
## 三格存檔互不影響
func slots_test() -> void:
	for i in 3: G.wipe(i)
	var r := [G.last_slot() == -1]
	for i in 3: G.S = G.fresh(); G.S.ch = 4 + i; G.S.coin = 100 + i; G.S.party = [G.make(1, 5)]; G.slot = i; G.save()
	r.append(range(3).all(func(i): return G.read_save(i).coin == 100 + i)); G.slot = 1; G.S = G.read_save(1); G.S.coin = 999; G.save()
	r.append(G.read_save(0).coin == 100 and G.read_save(1).coin == 999 and G.read_save(2).coin == 102); G.wipe(2); r.append(G.read_save(2).is_empty() and G.read_save(0).coin == 100)
	G.put(2, G.read_save(1)); r.append(G.read_save(2).coin == 999); G.pan.paste_code; r.append(G.decode(G.encode()).coin == 999)
	for i in 3: G.wipe(i)
	print("SLOTS ", r); get_tree().quit()
