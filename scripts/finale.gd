extends "res://scripts/story.gd"
## 第九章、終章、六則「城鎮心事」、守護各地的傳說鈴獸，還有鐘聲之路。
## 前面八章在 story.gd；這裡接在它後面，需要改的地方用 super 蓋過去。

## 守護鈴獸：[地圖, 位置（名字或座標）, 全破後的等級]
const LEGENDS := {
	287: ["forge", "lg287", 45], 288: ["lake", "lg288", 45], 289: ["top", "lg289", 45], 290: ["ice", "lg290", 46], 291: ["canyon", "lg291", 46], 292: ["gear", "lg292", 46],
	293: ["hall", "deer2", 46], 295: ["altar", "lg295", 47], 296: ["tower2", "lg296", 47], 298: ["glade", Vector2(300, 255), 46], 299: ["rift", "lg299", 47], 300: ["altar", "lg300", 50]}
## 城鎮心事：[旗標, 名字, 完成的值, 開放條件, 還沒開放時的提示, 進行中的提示]
var HEARTS := [
	["sq1", "紅蘿蔔", 1, func(): return G.S.ch >= 11, "第五章以後，風鈴村", "風鈴村的白羽婆，好像有話想說。"],
	["sq2", "只泡一杯", 2, func(): return G.S.f.get("lk", 0) >= 4, "第三章以後，霧鐘鎮", "霧鐘鎮的老漁夫，桌上有一個杯子。"],
	["sq3", "第十二次", 1, func(): return G.S.f.get("rk", 0) >= 4, "第四章以後，琥珀岩谷", "琥珀岩谷的女工頭，需要一雙好耳朵。"],
	["sq4", "最後一名", 1, func(): return G.S.ch >= 12, "第六章以後，齒輪風車城", "風車城的廣場邊，有一隻走得很慢的烏龜。"],
	["sq5", "第一張照片", 2, func(): return G.S.ch >= 13, "第七章以後，銀雪冰原", "卡魯在銀雪冰原找東西。"],
	["sq6", "開著的籠子", 1, func(): return G.S.ch >= 14, "第八章以後，暗霧裂谷", "暗霧裂谷的東邊，有一排舊籠子。"]]
var quiet := false ## 演出換場時，不要換成那張地圖的音樂

func st(k: String) -> int: return int(G.S.f.get(k, 0))
func visits() -> int: return range(1, 8).filter(func(i): return G.flag("y%d" % i)).size()
## 什麼時候醒來（守護舞台開放）
func awake(n: int) -> bool:
	var c: int = G.S.ch
	match n:
		288: return st("lk") >= 4
		287, 291: return st("rk") >= 4
		289, 292: return c >= 12
		290: return c >= 13
		296, 299: return c >= 14
		300: return c >= 16 and legends() >= 11
	return c >= 16
## 舞台的位置。鐵橋通車以前，巨岩泰坦撐著斷橋的橋墩
func post(n: int) -> Vector2:
	var q = "gap" if n == 291 and G.S.ch < 15 else LEGENDS[n][1]
	return q if q is Vector2 else G.main.map.spot(q)
## 等級跟著故事走，不看玩家練到幾級
func guard_lv(n: int) -> int: return mini(LEGENDS[n][2], {9: 23, 10: 26, 11: 29, 12: 32, 13: 36, 14: 41}.get(int(G.S.ch), 99))
func legends() -> int: return LEGENDS.keys().filter(func(n): return G.has(n)).size()
func goal() -> Array:
	match int(G.S.ch):
		14: return ["第九章" if st("n") else "現在", ["從記憶鐘樓的頂端，登上雲裡的階梯", "沿著石階一直往上走", "準備好了，就去跟牠說話", ""][st("n")]]
		15: return [] if st("e") != 1 else ["終章　一年後", "用選單裡的「鐘聲之路」，去各地看看大家（%d／7）\n想好了，就去星穹聖壇赴約" % visits()]
	if G.S.ch >= 16: return ["冒險還在繼續", "名冊 %d／300　守護鈴獸 %d／12" % [G.spc(), legends()]]
	return super.goal()
func tint(m: String) -> Color:
	if scene == "race": return Color(.62, .66, .82)
	return super.tint(m)
func pals(m: String) -> Array:
	if scene != "" or G.S.ch >= 15: return []
	if m in ["stairs", "altar"]: return ["walk/xiaoli", "walk/aran"]
	return super.pals(m)
## 還沒開放的出口（連路標都不顯示）
func closed(m: String, to: String) -> bool: return m == "tower2" and to == "stairs" and G.S.ch < 14
func kalu_away() -> bool: return G.S.ch >= 13 and st("sq5") < 2
func boost(m: String) -> int: return super.boost(m) + (5 if G.S.ch >= 16 and m in ["high", "snow", "rift", "stairs"] else 0)

func note(p: Vector2, lb: String, act: Callable, near := 62.0) -> Actor:
	var a := Actor.new(); a.position = p; a.lb = lb; a.near = near; a.act = act; G.main.ents.append(a); return a
func mark(spot: String) -> void:
	var p: Vector2 = G.main.map.spot(spot)
	for e in G.main.ents: if e.position == p and e.act.is_valid(): e.set_mark("！")
func build(m: String) -> void:
	if scene in ["bells", "home", "roll9"]: return
	super.build(m); var c: int = G.S.ch; var late := c >= 15; var bi := bell_at(m)
	if bi >= 0 and ROUTES[bi].size() > 4 and scene == "" and c >= (4 if m == "plaza" else 5): put("", "item/bell", ring.bind(bi), {"id": "rbell", "pos": ROUTES[bi][4], "lb": "敲鐘", "near": 96.0, "solid": 20.0, "npc": false, "r": 1.0, "mark": m != "plaza" and not G.flag("bl_" + m)})
	match m:
		"plaza": if c >= 11 and scene == "" and (not G.flag("sq1")): mark("baiyu")
		"road":
			if kalu_away(): note(Vector2(855, 640), "看紙條", road_note)
			if G.flag("photo"): note(Vector2(500, 655), "看照片", album, 50)
		"lane": if late: put("aran", "walk/aran", tell.bind("aran9"), {"r": 1.12, "dir": 3})
		"mist":
			if st("lk") >= 4 and st("sq2") == 0 and scene == "": mark("fisher")
			if st("sq2") == 1 and not G.flag("p1"): thing("tailor", "問裁縫師", 62, func(): G.S.f.p1 = 1; await tell("q2_1"); Au.se("got")); mark("tailor")
		"lake": if st("sq2") == 1 and not G.flag("p2"): thing("ticket", "翻開石頭", 62, func(): G.S.f.p2 = 1; await tell("q2_2"); Au.se("got")); mark("ticket")
		"canyon":
			if st("rk") >= 4 and scene == "" and not G.flag("sq3"): mark("fore")
			if late: chest("c53", "left", func(): await give("orb", 30)); put("table", "npc/tiechui", tell.bind("tie9"), {"r": 1.24})
		"gear": if c >= 12: put("ami", "mon/216", ami, {"r": 1.0, "solid": 26.0, "near": 84.0, "lb": "蹲下來", "mark": not G.flag("sq4")})
		"snow":
			if c >= 13 and st("sq5") < 2:
				put("kalu", "npc/kalu", film_kalu, {"r": 1.2, "mark": st("sq5") == 0})
				if st("sq5") == 1: for i in 3: if not G.flag("fm%d" % i): thing("film%d" % i, "撥開雪", 62, film.bind(i)); mark("film%d" % i)
		"inn": if late: put("xiaoli", "walk/xiaoli", func(): await say("xiaoli", "奶奶說今天的剛剛好。……你要不要喝喝看？", "smile"), {"r": 1.08, "dir": 2})
		"rift":
			if c >= 14 and not G.flag("sq6"): put("cage", "mon/244", cage, {"r": .95, "near": 90.0, "lb": "靠近籠子", "mark": true})
			if G.flag("sq6") and st("sq6") == 2: put("grave" if late else "cage", "mon/244", tell.bind("q6_s2"), {"r": .9, "lb": "看看牠"})
		"tower1":
			if late: put("klaus", "walk/klaus", klaus_late, {"r": 1.2, "mark": not G.flag("y5")}); put("anya2", "npc/anya", klaus_late, {"r": 1.02})
		"stairs":
			for i in 3: thing("sign%d" % (i + 1), "看木牌", 52, tell.bind("sg%d" % (i + 1)))
			thing("wreath", "看花環", 56, tell.bind("wreath9")); thing("empty", "看台階", 50, tell.bind("sg0"))
			chest("c46", "chest46", func(): await give("orb", 20)); chest("c47", "chest47", func(): await give("soup", 5)); chest("c48", "chest48", func(): await coins(1500))
		"altar":
			thing("bench", "坐下休息", 76, func(): await hot("bench9", ["altar", 1060, 408])); if not late: thing("wreath", "看地上", 56, tell.bind("wreath9"))
			if c == 14 and scene == "": put("eclipse", "mon/294", eclipse, {"id": "eclipse", "r": 2.6, "solid": 58.0, "near": 128.0, "mark": st("n") == 2})
			if c >= 16: put("lg295" if G.has(295) else "seed", "mon/297", aster, {"r": 1.7, "solid": 30.0, "near": 100.0})
			chest("c49", "chest49", func(): await give("potion", 15)); chest("c50", "chest50", func(): await give("orb", 25)); chest("c51", "chest51", func(): await give("soup", 5)); chest("c52", "chest52", func(): await coins(2000))
	for n in LEGENDS:
		if scene != "" or LEGENDS[n][0] != m or G.has(n) or not awake(n): continue
		var a := put("", "mon/%d" % n, legend.bind(n), {"pos": post(n), "r": 2.0, "solid": 34.0, "near": 118.0, "lb": "靠近", "mark": true}); Guard.stage(a, n, G.main.map.person_height)
func trigger(m: String) -> void:
	var c: int = G.S.ch; var p: Vector2 = G.main.player.position
	if scene != "": return
	bell_near()
	if G.busy: return
	match m:
		"stairs":
			if c == 14 and st("n") == 0: G.main.event(func(): G.S.f.n = 1; G.S.heal = ["stairs", 560, 680]; await card("第九章　阿斯特"); G.main.refresh(); await tell("n_in")); return
			if c == 14 and not G.flag("nt") and p.y < 150 and p.x > 820: G.main.event(func(): G.S.f.nt = 1; await tell("n_top")); return
		"altar":
			if c == 14 and st("n") == 1: G.main.event(func(): G.S.f.n = 2; G.main.refresh(); await tell("alt_in")); return
			if c == 14 and st("n") == 3: G.main.event(bells); return # 中途離開的話，從鐘聲接回來
			if c == 15 and st("e") == 1: G.main.event(meet_again); return
		"lane": if c == 15 and st("e") == 0: G.main.event(home); return
		"plaza": if c == 15 and st("e") == 2: G.main.event(roll_call); return
		"canyon": if c == 15 and st("e") == 1 and not G.flag("y1"): G.main.event(bridge_day); return
	super.trigger(m)
	if not G.busy and scene == "": rumor(m)

# ---------- 第九章　阿斯特 ----------
func cut(on: String) -> void: hush(); await G.fader.to(true); if on: G.dlg.pic(on)
func eclipse() -> void:
	if not G.flag("e9"): G.S.f.e9 = 1; Au.play("story"); await cut("lights"); await G.fader.to(false); await tell("e9_0"); await cut(""); G.dlg.cg(""); await G.fader.to(false); await tell("e9_1"); Au.play(G.main.map.bgm)
	else: await tell("e9_ask"); await tell("e9_go")
	if await choose(["準備好了。", "再等一下。"]) == 1: await tell("e9_wait"); return
	hush(); if not able(): await say("hero", "（大家都累了。先去石碑旁邊坐一下。）"); return
	await tell("e9_2"); hush()
	# 第一階段：霧會蓋住招式。名冊登錄得越多，越蓋不住
	var r: String = await G.bat.start({"foe": [G.make(244, 40, {"iv": 14}), G.make(284, 40, {"iv": 14}), G.make(294, 43, {"iv": 16})], "tr": "灰霧", "bgm": "final", "fog": clampf(.95 - int(G.spc() / 30.0) * .13, .15, .95)}); G.heal_all()
	if r != "win": await tell("e9_lose"); return
	# 第二階段：夥伴們忘了自己的名字，一隻一隻喊回來。撐到鐘聲響起
	await tell("e9_fog"); hush(); G.forgot.clear(); for m in G.S.party: G.forgot[m.id] = 1
	var f := first(); var n: String = f.nick if f.nick else G.D[f.no].n; await G.hold.call_name("喊牠的名字\n「%s」" % n); G.forgot.erase(f.id); Au.cry(f.no); await nar("【%s抬起頭，慢慢走過來，靠在你的腳邊。】" % n); hush()
	if G.S.party.has(f) and not is_same(G.S.party[0], f): G.S.party.erase(f); G.S.party.push_front(f); G.main.refresh()
	var turn := [0]; await G.bat.start({"foe": [G.make(294, 44, {"iv": 16})], "tr": "灰霧", "bgm": "final", "forget": true, "tick": func():
		turn[0] += 1; if turn[0] >= 8 or G.bat.B.foe.hp < G.mx(G.bat.B.foe) * .3: Au.bell(.5); await G.bat.msg("……遠方，傳來了鐘聲。", 1.8); G.bat.B.end = "bells"})
	G.forgot.clear(); G.heal_all(); G.S.f.n = 3; await bells()
## 換到另一個地方演一段（主角不在場）
func away(map: String, at: Vector2, who: Array) -> void:
	hush(); await G.fader.to(true); quiet = true; G.main.set_map(map, at, 0); quiet = false
	for w in G.main.wild: w.queue_free()
	G.main.wild.clear(); G.main.player.visible = false; G.main.hide_buddy = true; G.main.hud.visible = false
	for w in who: var a := helper(w[0], w[1], w[2], w[0].begins_with("walk/")); a.dir = w[3] if w.size() > 3 else 0; if a.sheet == false and w.size() > 3: a.flip(w[3] == 3)
	await G.fader.to(false)
func bells() -> void:
	var M = G.main; scene = "bells"; Au.play(""); await tell("b_in"); Au.play("ending")
	var wolf := [["mon/244", Vector2(760, 352), .85, 3]] if st("sq6") == 2 else []
	var L := [["hall", Vector2(810, 330), [["walk/linye", Vector2(830, 262), 1.2, 1], ["mon/2", Vector2(880, 420), 1.05]], "b_hall"], ["lake", Vector2(490, 500), [["npc/qinglan", Vector2(430, 548), 1.12], ["npc/xiaojie", Vector2(520, 498), .98], ["mon/8", Vector2(500, 512), .6]], "b_lake"],
		["canyon", Vector2(730, 400), [["npc/tiechui", Vector2(800, 360), 1.24], ["npc/forewoman", Vector2(655, 425), 1.12]], "b_canyon"], ["gear", Vector2(720, 380), [["npc/twins", Vector2(775, 372), 1.12], ["npc/leisha", Vector2(690, 330), 1.14], ["npc/baker", Vector2(560, 400), 1.12]], "b_high"],
		["ice", Vector2(880, 340), [["npc/xueyin", Vector2(900, 312), 1.12], ["npc/wen", Vector2(820, 336), 1.1]], "b_ice"], ["tower2", Vector2(820, 350), [["npc/moer", Vector2(886, 350), 1.12], ["npc/wuye", Vector2(800, 344), 1.18], ["walk/klaus", Vector2(846, 326), 1.2, 3]] + wolf, "b_tower6" if wolf else "b_tower"],
		["plaza", Vector2(420, 440), [["npc/baiyu", Vector2(350, 426), 1.08], ["npc/chenghai", Vector2(520, 470), 1.22], ["npc/kalu", Vector2(585, 440), 1.2], ["npc/meihua", Vector2(470, 420), 1.08], ["npc/xiaodi", Vector2(430, 500), 1.02]], "b_plaza"]]
	for s in L:
		await away(s[0], s[1], s[2]); Au.bell(1.0)
		if s[0] == "plaza": var j := helper("npc/jinglan", Vector2(460, 540), 1.08); await j.walk_to([Vector2(330, 440)], M.map.person_height * 1.6)
		await tell(s[3])
	for i in 4: Au.bell(.7 + i * .1); await G.wait(.35)
	Au.play("flute"); await tell("b_all"); await finale_altar()
func finale_altar() -> void:
	var M = G.main; await away("altar", M.map.spot("hero") if M.map.has_node("Spots/hero") and G.S.map == "altar" else Vector2(722, 272), [["mon/294", Vector2(793, 214), 2.6], ["walk/aran", Vector2(672, 250), 1.12, 3], ["walk/xiaoli", Vector2(764, 296), 1.08, 1]])
	M.player.visible = true; M.player.dir = 3; Au.play("story"); await tell("b_end"); await tell("r9_0")
	await tell("r9_a" if await choose(["對不起。", "謝謝你。"]) == 0 else "r9_b"); await tell("r9_1"); hush()
	helper("item/seed", Vector2(770, 256), .4); Au.se("find"); await tell("r9_2"); await tell("r9_3"); await tell("r9_4"); await cut("catch"); await G.fader.to(false); await G.wait(2.0)
	var l := Lights.new(); M.layer(9).add_child(l); await l.done; l.queue_free()
	await cut(""); G.dlg.cg(""); await G.fader.to(false); await tell("r9_5")
	await away("mist", Vector2(520, 500), [["npc/fisherman", Vector2(540, 494), 1.18], ["npc/qinglan", Vector2(480, 500), 1.12]]); await tell("r9_6")
	Au.play("ending"); await cut("dawn"); await G.fader.to(false); await tell("d0")
	if await choose(["會。", "我不知道大家會不會，但我會。"]) == 0: await tell("d_a"); await tell("d_a2")
	else: await tell("d_b")
	G.own(297); G.own(294); await tell("d1"); Au.se("got"); await nar("【名冊登錄了「%s」。】" % G.D[297].n); await tell("d2"); hush(); await G.fader.to(true); G.dlg.cg("")
	await away("lane", Vector2(600, 510), [["npc/jinglan", Vector2(600, 498), 1.08]]); Au.play("flute"); await tell("d3"); hush(); await G.wait(1.2)
	await G.fader.to(true); scene = ""; G.S.ch = 15; G.S.f.e = 0; M.hide_buddy = false; M.hud.visible = true; M.set_map("lane", Vector2(470, 540), 3); G.S.heal = ["plaza", 1040, 545]; G.heal_all(); await G.fader.to(false); await M.ending(9); await home()

# ---------- 終章 ----------
func home() -> void:
	var M = G.main; await card("終章　回家"); scene = "home"; await away("lane", Vector2(570, 510), [["npc/jinglan", Vector2(606, 498), 1.08]]); Au.play("story")
	var a := helper("walk/aran", Vector2(430, 545), 1.12, true); await a.walk_to([Vector2(548, 512)], M.map.person_height * 1.2); a.dir = 3; await G.wait(.8); await tell("z0"); await tell("z1"); await tell("z2"); await cut("hug"); await G.fader.to(false); await tell("z3"); await cut(""); G.dlg.cg(""); await G.fader.to(false); await tell("z4"); hush()
	Au.se("chapter"); await G.fader.to(true, "一年後"); await G.wait(2.2); scene = ""; G.S.f.e = 1; M.hide_buddy = false; M.hud.visible = true; M.set_map("plaza", Vector2(600, 470), 0); G.heal_all(); await G.fader.to(false); await tell("y_in"); hush(); G.toast("選單裡多了「鐘聲之路」，可以直接去各地")
func seen_day(i: int, k: String) -> void:
	await tell(k)
	if G.flag("y%d" % i): return
	G.S.f["y%d" % i] = 1; Au.se("got")
	if visits() == 7: await nar("【每一個地方，都看過了。】"); await give("soup", 5)
func bridge_day() -> void:
	var M = G.main; var v: float = M.map.person_height * 1.2; var a := helper("walk/aran", Vector2(930, 318), 1.12, true); a.dir = 2; await tell("y_bridge"); hush(); await a.walk_to([Vector2(850, 342), Vector2(735, 398)], v); a.dir = 0; Au.se("step", .7); await G.wait(.4); Au.se("step", .7); await G.wait(.5); await tell("y_bridge2"); hush()
	a.walk_to([Vector2(640, 425), Vector2(420, 490), Vector2(230, 590)], v); await G.wait(1.6); await seen_day(1, "fore9")
func fore() -> void:
	if st("rk") >= 4 and not G.flag("sq3"): await plates(); return
	if G.S.ch >= 15: await tell("fore9")
	else: await super.fore()
func twins() -> void:
	if G.S.ch >= 15: await seen_day(2, "y_gear"); return
	await super.twins()
func xueyin() -> void:
	if G.S.ch >= 15: await seen_day(3, "y_ice"); return
	await super.xueyin()
func wen() -> void:
	if G.S.ch >= 15:
		await seen_day(4, "y_inn"); await hot("soup_rest", ["inn", 600, 452])
		if await choose(["整理隊伍和牧場", "再見"]) == 0: hush(); await G.pan.ranch()
	else: await super.wen()
func klaus_late() -> void:
	if not G.flag("y5"): await seen_day(5, "y_tower")
	else: await tell(["klaus9", "anya9"].pick_random())
func jie() -> void:
	if G.S.ch >= 15: await seen_day(6, "y_lake"); return
	await super.jie()
func fisher() -> void:
	if G.S.ch >= 15 and st("sq2") != 1: await seen_day(7, "y_mist"); return
	if st("lk") < 4: await super.fisher(); return
	match st("sq2"):
		0: await tell("q2a"); G.S.f.sq2 = 1; await nar("【要找的東西：毛衣（鎮上的裁縫師）、票根（琉璃湖畔）、照片（問卡魯）。】")
		1:
			if [1, 2, 3].all(func(i): return G.flag("p%d" % i)): await tell("q2b"); G.S.f.sq2 = 2; await give("orb", 10); await heart("只泡一杯")
			else: await tell("q2_w"); await nar("【還沒找到：%s】" % "、".join([1, 2, 3].filter(func(i): return not G.flag("p%d" % i)).map(func(i): return ["毛衣（鎮上的裁縫師）", "票根（琉璃湖畔）", "照片（問卡魯）"][i - 1])))
		_: await super.fisher()
func wuye() -> void:
	if G.S.ch >= 15: await tell("wuye9"); return
	await super.wuye()
func jinglan() -> void:
	if G.S.ch >= 15: await tell("jinglan9"); return
	await super.jinglan()
func chenghai() -> void:
	if G.S.ch >= 16 and G.spc() >= 300 and not G.flag("full"): G.S.f.full = 1; Au.play("ending"); await tell("full"); await coins(9999); Au.play(G.main.map.bgm)
	else: await super.chenghai()
func aster() -> void: await tell("ast_after"); await rest()
## 阿斯特在等，大家也真的來了
func meet_again() -> void:
	var M = G.main; var P: Actor = M.player; var v: float = M.map.person_height * 1.6; var a := helper("mon/297", Vector2(716, 330), 1.7); Au.play("story"); await P.walk_to([Vector2(470, 640), Vector2(560, 540), Vector2(640, 440)], v); P.face(a.position); await tell("z_sky"); await cut("climb"); Au.play("ending"); await G.fader.to(false); await tell("z_sky2"); hush(); await G.wait(1.0)
	await G.fader.to(true, "傍晚"); G.dlg.cg(""); await G.wait(1.6); G.S.f.e = 2; await roll_call()
func roll_call() -> void:
	var M = G.main; if G.fader.modulate.a < .5: await G.fader.to(true, "傍晚")
	Au.pre("credits"); scene = "roll9"; M.dusk = true; M.set_map("plaza", Vector2(700, 440), 1); M.hud.visible = false; M.hide_buddy = false; Au.play("flute")
	for w in [["npc/baiyu", Vector2(650, 432), 1.08], ["walk/aran", Vector2(752, 440), 1.12, 1], ["npc/jinglan", Vector2(806, 436), 1.08], ["npc/chenghai", Vector2(560, 470), 1.22], ["npc/meihua", Vector2(490, 452), 1.08], ["npc/kalu", Vector2(610, 505), 1.2], ["npc/xiaodi", Vector2(680, 515), 1.02], ["walk/xiaoli", Vector2(740, 512), 1.08, 1], ["npc/wen", Vector2(792, 520), 1.1], ["mon/5", Vector2(862, 474), .8]]:
		var h := helper(w[0], w[1], w[2], w[0].begins_with("walk/")); h.dir = w[3] if w.size() > 3 else 0
	await G.fader.to(false); await tell("z_roll"); hush(); await G.hold.call_name("唸他的名字\n「古木翁」"); Au.bell(.7); G.own(286); await tell("z_r1"); hush(); await G.hold.call_name("唸他的名字\n「陸遠」"); Au.bell(.7); await G.hold.call_name("唸她的名字\n「蘇晴」"); Au.bell(.7); await tell("z_r2"); await tell("z_r3"); await tell("z_end"); hush(); for i in 3: Au.bell(.8); await G.wait(.7)
	await G.fader.to(true); var c := Credits.new(); M.layer(11).add_child(c); await G.fader.to(false); await c.done; await G.fader.to(true); c.queue_free()
	M.dusk = false; scene = ""; G.S.ch = 16; G.S.f.e = 3; M.hud.visible = true; M.set_map("plaza", Vector2(640, 450), 3); G.heal_all(); await G.fader.to(false); await M.ending(10); M.player.face(M.map.spot("chenghai")); await tell("z_after")

# ---------- 守護各地的鈴獸：傳聞 → 試煉 → 結伴 ----------
## 傳聞：[鈴獸, 地圖, 什麼時候, 剪影顏色]
var RUMOR := [[288, "lake", func(): return st("lk") >= 1, Color(.1, .35, .55, .75)], [291, "canyon", func(): return st("rk") >= 1, Color(1, .7, .32, .8)], [287, "forge", func(): return st("rk") >= 1, Color(1, .52, .2, .85)],
	[289, "high", func(): return st("g") >= 1, Color(1, .93, .55, .85)], [292, "gear", func(): return st("g") >= 1, Color(1, .86, .5, .8)], [290, "snow", func(): return st("h") >= 1, Color(.45, .75, 1, .75)], [299, "rift", func(): return st("t") >= 1, Color(.85, .75, 1, .8)], [296, "tower1", func(): return st("t") >= 2, Color(.75, .6, 1, .8)]]
func rumor(m: String) -> void:
	var P: Actor = G.main.player; var h: float = G.main.map.person_height
	if m == "road" and G.S.ch in [5, 6] and not G.flag("om0") and P.position.distance_to(Vector2(630, 400)) < 230: G.main.event(func(): G.S.f.om0 = 1; await Guard.pass_by(288, P.position, h); await tell("om0")); return
	for r in RUMOR: if r[1] == m and not G.flag("om%d" % r[0]) and not awake(r[0]) and r[2].call(): G.main.event(func(): G.S.f["om%d" % r[0]] = 1; await Guard.rise(r[0], P.position, h, r[3]); await tell("om%d" % r[0])); return
	if waking(): G.main.event(wake)
func waking() -> Array: return LEGENDS.keys().filter(func(n): return awake(n) and not G.flag("aw%d" % n) and not G.has(n))
## 舞台開放的時候說一聲（舊存檔可能一次醒好幾隻，只說一次）
func wake() -> void:
	var a := waking(); if a.is_empty(): return
	for n in a: G.S.f["aw%d" % n] = 1
	Au.cry(a[0]); Au.bell(.5); var w := []
	for n in a: var q: String = G.main.map_title(LEGENDS[n][0]); if not q in w: w.append(q)
	await nar("【很遠的地方，有誰叫了一聲。】"); await nar("【%s的守護舞台亮起來了。】" % "、".join(w) if w.size() < 4 else "【各地的守護舞台，亮起來了 %d 座。】" % a.size())
	if not G.flag("aw"): G.S.f.aw = 1; await nar("【通過試煉，牠才會讓你丟球。選單的「守護鈴獸」，可以看牠們在哪裡。】")
	hush()
func legend(n: int) -> void:
	var ok: bool = G.flag("tr%d" % n); var lv := guard_lv(n); G.see(n)
	await tell("gd_again" if ok else "gs%d" % n)
	if await choose(["丟球看看" if ok else "接受試煉（Lv.%d）" % lv, "先不要"]) == 1: return
	hush(); if not able(): await say("hero", "（大家都累了。休息好再來。）"); return
	if not ok:
		var up := [false]; var t: String = await G.bat.start({"foe": [G.make(n, lv, {"iv": 20})], "bgm": "legend", "nc": true, "guard": 1, "tick": func(): # 剩一半體力時認真起來，一場只有一次
			var f: Dictionary = G.bat.B.foe
			if up[0] or f.hp > G.mx(f) * .5: return
			up[0] = true; Au.cry(n); G.bat.fm.go({"glow": 2.2, "k": 1.08}, .25); f.hp = mini(G.mx(f), f.hp + int(G.mx(f) * .25)); f.st = 0; for k in ["atk", "matk", "spd"]: G.bat.B.fb[k] = mini(6, G.bat.B.fb[k] + 1)
			G.bat.cards(); await G.bat.msg("%s認真起來了！" % G.D[n].n, 1.2); G.bat.fm.settle(.3)})
		if t == "lose": await G.bat.lost(); return
		if t != "win": await nar("【%s沒有走遠。準備好了，再來找牠。】" % G.D[n].n); return
		G.S.f["tr%d" % n] = 1; G.heal_all(); G.save(); await tell("gd_yes"); hush()
	if G.S.bag.orb < 1: await say("hero", "（晨露球用完了。去雜貨攤買幾顆再來。）"); return
	# 通過試煉以後：不會再把牠打倒，專心丟球就好
	var f := G.make(n, lv, {"iv": 20}); f.hp = maxi(1, int(G.mx(f) * .35)); var r: String = await G.bat.start({"foe": [f], "bgm": "legend", "pity": .12, "guard": 2})
	if r == "lose": await G.bat.lost(); return
	if r == "catch":
		if legends() == 11 and not G.has(300): await tell("lg_all")
		elif legends() == 12: await nar("【名冊最後十二頁，全部寫滿了。】")
	else: await nar("【%s沒有走遠。牠還在這裡等著。】" % G.D[n].n)
## 選單：十二隻守護鈴獸現在怎麼樣了
func guards() -> Variant:
	var a := [G.pan.text("牠們守著各自的地方。先聽見傳聞，等舞台亮了，就去接受試煉。輸了也沒關係，牠會等你。")]; var c := []
	for n in LEGENDS:
		var own: bool = G.has(n); var on := awake(n); var seen: bool = own or G.seen(n); var heard: bool = G.flag("om%d" % n) or n == 288 and G.flag("om0"); var im := UI.img(UI.mon(n), 118)
		if not own: im.modulate = Color(.12, .2, .3, .75 if on or heard else .22)
		var s := "已經結伴" if own else "%s・%s" % [G.main.map_title(LEGENDS[n][0]), "等著結伴" if G.flag("tr%d" % n) else "試煉 Lv.%d" % guard_lv(n)] if on else "聽過牠的傳聞" if heard else "還沒有消息"
		var b := UI.card(UI.col([im, G.pan.clabel(G.D[n].n.get_slice("・", 0) if seen else "？？？", 28, UI.INK, UI.bold), G.pan.clabel(s, 23, UI.TEAL if on and not own else UI.MUTE)], 0), 8); b.mouse_filter = Control.MOUSE_FILTER_PASS
		if on and not own: G.pan._sel(b)
		c.append(b)
	a.append(G.pan.grid(c, 230, 4))
	return await G.pan.ask("守護鈴獸（%d／12）" % legends(), a, true, true)

# ---------- 城鎮心事 ----------
func heart(n: String) -> void: Au.se("got"); await nar("【城鎮心事「%s」，聽完了。】" % n)
func baiyu() -> void:
	if G.S.ch >= 11 and not G.flag("sq1"): await tell("sq1"); G.S.f.sq1 = 1; await give("stew", 3); await heart("紅蘿蔔"); return
	if G.S.ch >= 16: await tell("baiyu9")
	else: await super.baiyu()
func kalu() -> void:
	if st("sq2") == 1 and not G.flag("p3"): G.S.f.p3 = 1; await tell("q2_3"); Au.se("got")
	else: await super.kalu()
func road_note() -> void:
	if st("sq2") == 1 and not G.flag("p3"): G.S.f.p3 = 1; await tell("q2_3n"); Au.se("got")
	else: await nar(G.TEXT.q2_3n[0][1])
## 敲敲看：好的鐵聲音清亮，壞的悶悶的。挑出三塊壞鐵
func plates() -> void:
	if not G.flag("s3a"): await tell("q3a"); G.S.f.s3a = 1
	else: await say("fore", "再敲敲看？每一塊都要敲。")
	if await choose(["拿起槌子", "等一下再來"]) == 1: await tell("q3_w"); return
	hush()
	while true:
		var bad := range(8); bad.shuffle(); bad = bad.slice(0, 3); var on := {}; var cur := -1; var said := {}
		while true:
			var c := []
			for i in 8:
				var b: Button = G.pan.small_card(UI.tex("item/iron"), "第 %d 塊" % (i + 1), ("【壞的】" if on.has(i) else "") + said.get(i, "還沒敲"), i, i == cur); c.append(b)
			var a := [G.pan.text("點鐵塊，敲敲看。清亮的「叮」是好的，悶悶的「咚」是壞的。\n把三塊壞鐵做上記號（%d／3）。" % on.size()), G.pan.grid(c, 190, 4)]
			if cur >= 0: a.append(G.pan.key(UI.btn("擦掉第 %d 塊的記號" % (cur + 1) if on.has(cur) else "第 %d 塊是壞的，做記號" % (cur + 1)), "m"))
			a.append(G.pan.dis(G.pan.key(UI.btn("交給女工頭", true), "ok"), on.size() != 3)); var k = await G.pan.ask("聽聲音，挑壞鐵", a)
			if k is String and k == "x": await tell("q3_w"); return
			if k is String and k == "ok": break
			if k is String:
				if on.has(cur): on.erase(cur)
				elif on.size() < 3: on[cur] = 1
				else: G.toast("已經挑了三塊。先擦掉一個記號。")
			else: cur = k; said[k] = "咚……" if k in bad else "叮——"; Au.se("weak" if k in bad else "bell", .7 if k in bad else 2.2, 2.0 if k in bad else -4.0)
		if bad.all(func(i): return on.has(i)): break
		await tell("q3_no"); hush()
	await tell("q3b"); G.S.f.sq3 = 1; await coins(600); await give("orb", 10); await heart("第十二次")
func ami() -> void:
	if G.flag("sq4"): await tell("q4e"); return
	await tell("q4a"); await tell("q4_a" if await choose(["我幫妳特訓，贏比賽。", "妳想贏的是什麼？"]) == 0 else "q4_b"); await tell("q4b"); hush()
	await G.fader.to(true, "比賽日"); scene = "race"; G.main.tint(); Au.play("storm"); await G.wait(1.4); await G.fader.to(false); await tell("q4c"); hush(); await G.fader.to(true); scene = ""; G.main.tint(); Au.play(G.main.map.bgm); await G.fader.to(false)
	await tell("q4d"); G.S.f.sq4 = 1; Au.se("got"); await nar("【得到「慢慢來鈴」。隊伍裡沒有上場的夥伴，會得到更多經驗。】"); await nar("【星風高原開始會遇到鐵錨龜了。】"); await heart("最後一名")
func film_kalu() -> void:
	match st("sq5"):
		0: await tell("q5a"); G.S.f.sq5 = 1; G.S.f.film = randi() % 3
		1:
			if not G.flag("fmok"): await tell("q5_w"); return
			await tell("q5b"); hush(); await G.fader.to(true, "", Color.WHITE); Au.se("find"); G.S.f.photo = G.S.party.map(func(m): return m.no); await G.wait(.3); await G.fader.to(false); await tell("q5c"); G.S.f.sq5 = 2; await give("soup", 3); await heart("第一張照片")
func film(i: int) -> void:
	G.S.f["fm%d" % i] = 1
	if i != st("film"): await nar(G.TEXT.q5_n[0 if i % 2 == 0 else 1][1]); return
	G.S.f.fmok = 1; for k in 3: G.S.f["fm%d" % k] = 1
	Au.se("got"); await tell("q5_y"); await say("hero", "（拿去給卡魯吧。）", "smile")
func album() -> void:
	await tell("photo"); hush(); var c := [UI.img(UI.tex("walk/hero_icon") if ResourceLoader.exists("res://art/walk/hero_icon.webp") else UI.tex("face/hero_smile"), 190)]
	for n in G.S.f.photo: c.append(UI.img(UI.mon(int(n)), 170))
	var r := HFlowContainer.new(); r.alignment = FlowContainer.ALIGNMENT_CENTER; r.add_theme_constant_override("h_separation", 6); for x in c: r.add_child(x)
	var box := PanelContainer.new(); var sb := UI.box(Color("dfeaf2"), 10, 14, Color("8a5a34"), 20, 16); box.add_theme_stylebox_override("panel", sb); box.add_child(r); await G.pan.ask("掛在營地的照片", [box, G.pan.clabel("銀雪冰原。光線很差，大家都在笑。　——卡魯攝", 28, UI.MUTE)])
	if await choose(["把照片放回去", "拿給大家看"]) == 1: await say("hero", "你們看，那天超冷的。", "smile")
func cage() -> void:
	if not G.flag("s6a"): await tell("q6a"); G.S.f.s6a = 1; await tell("q6_a" if await choose(["我把牠帶出來。", "我們陪牠坐一下。"]) == 0 else "q6_b")
	var M = G.main; hush(); await G.fader.to(true); var w := helper("npc/wuye", M.map.spot("cage") + Vector2(46, 6), 1.18); await G.wait(.4); await G.fader.to(false); await tell("q6b"); hush(); await G.fader.to(true, "天黑。天亮。\n第三天早上"); await G.wait(2.0); await G.fader.to(false); await tell("q6c"); await tell("q6_ask")
	if await choose(["要不要跟我走？", "想留下來也可以。"]) == 0:
		await tell("q6_j"); G.S.f.sq6 = 1; w.visible = false; hush(); await G.bat.caught(G.make(244, 36, {"iv": 20, "bond": 30}))
	else: await tell("q6_s"); G.own(244); G.S.f.sq6 = 2; await give("orb", 20)
	await heart("開著的籠子")

# ---------- 選單用 ----------
func hearts() -> Variant:
	var a := [G.pan.text("旅途上聽到的事。不聽也沒關係，聽了，會有一點不一樣。")]
	for h in HEARTS:
		var on: bool = h[3].call(); var v: int = st(h[0]); var ok: bool = v >= h[2]
		a.append(G.pan.item("letter" if on else "orb", h[1] if on else "？？？", "聽完了。" if ok else h[5] + ("（進行中）" if v > 0 else "") if on else h[4] + "可以聽到。"))
	return await G.pan.ask("城鎮心事（%d／6）" % HEARTS.filter(func(h): return st(h[0]) >= h[2]).size(), a, true, true)
