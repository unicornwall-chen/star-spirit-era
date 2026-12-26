extends Node
## 開發用：直接開一場戰鬥，連拍指定招式。godot --path . --fixed-fps 60 -- --show --out=/tmp/x --bl=1 --mv=fire_m1,grass_ult
var opt := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if "=" in a: opt[a.get_slice("=", 0).trim_prefix("--")] = a.get_slice("=", 1)
	RenderingServer.render_loop_enabled = false; await get_tree().create_timer(.5).timeout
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
