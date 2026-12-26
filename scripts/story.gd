extends Node
## 劇情與每張地圖上的人物。台詞在 data/story.json，這裡是「什麼時候發生什麼事」。
var hint := {}
func tell(k: String) -> void: await G.dlg.tell(k)
func say(c: String, t: String, f := "calm") -> void: await G.dlg.say(c, t, f)
func nar(t: String) -> void: await G.dlg.nar(t)
func choose(a: Array) -> int: return await G.dlg.choose(a)
func hush() -> void: G.dlg.hush()
func goal() -> Array:
	var c: int = G.S.ch; var g := {0: "往前走，走到聽不見鐘聲為止", 2: "往南走，去靜蘭家看看", 3: "回到村子的巨樹下", 4: "從村子北邊走進 1 號林道", 5: "在草叢裡找夥伴，準備好再往北走", 6: "從 1 號林道往北，走進翠影林道", 7: "穿過林道，去看看青苔遺跡的石牆", 8: "走進發著綠光的石門", 9: "自由探索，林道裡的樹叢會讓路了"}
	return ["試著捕捉星靈" if c == 5 and G.S.party.size() < 2 else "現在", g[c]] if g.has(c) else []
## 出口不能走時回傳原因，可以走就回傳空字串
func blocked(m: String, to: String) -> String:
	var c: int = G.S.ch
	match [m, to]:
		["plaza", "road"]: return "先去找澄海博士吧。沒有夥伴，走不進林道。" if c < 4 else ""
		["road", "moss"]: return "（前面有人站在路中間。）" if c < 6 else ""
		["moss", "ruins"]: return "那隻青苔龜好像有話想說。先聽聽看吧。" if c < 7 else ""
		["ruins", "hall"]: return "（石門裡的光還很暗。先看看左邊那面牆吧。）" if c < 8 else ""
		["road", ""]: return "往霧鐘鎮的路還在搶修。（完整版開放）"
		["glade", ""]: return "（樹太密了，前面沒有路。）"
	return ""

# ---------- 地圖上的人與物 ----------
func put(spot: String, img: String, act := Callable(), o := {}) -> Actor:
	var a := Actor.new(); a.position = G.main.map.spot(spot); a.id = o.get("id", ""); a.lb = o.get("lb", "說話"); a.near = o.get("near", 78.0); a.solid = o.get("solid", 22.0) * .8; a.npc = o.get("npc", true); a.dir = o.get("dir", 0); a.act = act
	if img: a.setup(img, G.main.map.person_height * o.get("r", 1.15), img.begins_with("walk/")); a.spr.flip_h = o.get("flip", false)
	if o.get("mark"): a.set_mark("！")
	G.main.ents.append(a); return a
func thing(spot: String, lb: String, near: float, act: Callable) -> void: put(spot, "", act, {"lb": lb, "near": near, "solid": 0.0, "npc": false})
func chest(id: String, spot: String, f: Callable) -> void:
	if G.flag(id): put(spot, "item/chest", Callable(), {"r": .62, "solid": 18.0, "npc": false})
	else: put(spot, "item/chest0", func(): G.S.f[id] = 1; G.main.refresh(); await f.call(), {"lb": "打開", "near": 64.0, "r": .62, "solid": 18.0, "npc": false})
func give(k: String, n: int) -> void: G.S.bag[k] += n; Au.se("got"); await nar("【得到了%s × %d。】" % [G.ITEMS[k][0], n])
func rest() -> void: await G.fader.to(true); G.heal_all(); Au.se("rest"); await G.wait(.9); await G.fader.to(false)
func camp(k: String) -> void:
	await tell(k); await rest(); await tell("world_9")
	if await choose(["整理隊伍和牧場", "繼續走"]) == 0: hush(); await G.pan.ranch()
func find(id: String) -> Actor:
	for e in G.main.ents: if e.id == id: return e
	return null
func build(m: String) -> void:
	var c: int = G.S.ch
	match m:
		"plaza":
			put("bell", "item/bell", func(): Au.bell(); await tell("world_0"), {"lb": "敲鐘", "near": 66.0, "solid": 26.0, "npc": false})
			if c == 1: put("baiyu_roll", "npc/baiyu", Callable(), {"r": 1.08}); put("aran_roll", "walk/aran", Callable(), {"dir": 3}); return
			thing("stall", "買東西", 62, stall)
			put("meihua", "npc/meihua", meihua, {"lb": "休息", "r": 1.08}); put("baiyu", "npc/baiyu", baiyu, {"r": 1.08})
			if c >= 3: put("deer", "mon/286", deer, {"r": 2.5, "solid": 62.0, "near": 120.0}); put("chenghai", "npc/chenghai", chenghai, {"r": 1.22, "mark": c == 3})
		"lane":
			if c == 2: put("jinglan_talk", "npc/jinglan"); put("aran", "walk/aran", Callable(), {"id": "aran", "dir": 3})
			else: put("jinglan", "npc/jinglan", jinglan)
			chest("c1", "chest1", func(): await give("orb", 5))
		"road":
			thing("camp", "休息", 95, camp.bind("world_8")); chest("c2", "chest2", func(): await give("potion", 3)); chest("c3", "chest3", func(): await give("soup", 1))
			put("kalu_first" if c < 5 else "kalu", "npc/kalu", kalu, {"r": 1.2, "mark": c < 5 or quest() != []})
			if c == 5: put("aran", "walk/aran", rival, {"id": "aran", "r": 1.1, "mark": true}); put("fox", "mon/4", Callable(), {"id": "fox", "r": .62})
		"moss":
			chest("c4", "chest4", func(): await give("cure", 2); await give("orb", 5)); chest("c5", "chest5", func(): await give("soup", 2)); thing("bush", "撥開樹叢" if G.flag("badge1") else "查看", 104, bush)
			if c == 6: put("turtle", "mon/16", turtle, {"lb": "靠近", "near": 100.0, "solid": 46.0, "r": .95, "mark": true})
			elif c > 6: put("turtle_after", "mon/16", func(): await nar(["【青苔龜閉著眼睛，下面傳來很小很小的敲殼聲。】", "（還沒。再等一下。再等一下就好。）"].pick_random()), {"near": 64.0, "r": .95, "flip": true})
		"ruins": put("xiaodi", "npc/xiaodi", xiaodi, {"r": 1.02, "mark": c == 7}); chest("c6", "chest6", func(): await give("orb", 8)); chest("c7", "chest7", func(): await give("potion", 4))
		"hall":
			put("linye_top" if c >= 9 else "linye", "npc/linye", linye, {"r": 1.42, "mark": c == 8})
			if c == 8: put("deer2", "mon/2", Callable(), {"r": 1.05, "solid": 34.0})
			thing("bell", "敲鐘", 80, func(): Au.bell(); await tell("world_11"))
		"glade":
			thing("camp", "休息", 92, camp.bind("world_12")); chest("c8", "chest8", func(): await give("soup", 3); await give("orb", 10)); chest("c9", "chest9", func(): G.S.coin += 200; Au.se("got"); await tell("world_14"))
func trigger(m: String) -> void:
	var S: Dictionary = G.S; var p: Vector2 = G.main.player.position; var now: float = G.main.clock
	match m:
		"fog":
			var k := clampf(p.y / 756, 0, 1)
			if now > G.main.bell_t: G.main.bell_t = now + 5.2 + k * 2.5; if k < .86: Au.bell(1 - k * .95)
			if k > .42 and not G.flag("f1"): S.f.f1 = 1; G.toast("鐘聲變小了")
			if k > .9 and not G.flag("f2"): S.f.f2 = 1; G.main.event(prologue_end)
		"lane": if S.ch == 2 and p.distance_to(Vector2(540, 520)) < 175: G.main.event(hanky)
		"road":
			if S.ch == 4 and p.y < 700 and p.x > 700: G.main.event(kalu)
			elif S.ch == 5 and p.y < 215 and p.x > 380 and p.x < 700 and now > hint.get("rival", 0.0): hint.rival = now + 9; G.main.event(rival_ask)
		"moss":
			if S.ch != 6: return
			if not G.flag("c2"): G.main.event(func(): S.f.c2 = 1; Au.se("chapter"); await G.fader.to(true, "第二章　先聽，再說"); await G.wait(2.0); await G.fader.to(false))
			elif p.distance_to(Vector2(812, 480)) < 92 and now > hint.get("turtle", 0.0): hint.turtle = now + 7; G.main.event(turtle)
func rival_ask() -> void:
	await tell("trig_0")
	if await choose(["走過去", "再準備一下"]) == 0: await rival()
	else: G.main.player.position = Vector2(440, 255); G.S.x = 440; G.S.y = 255
func bush() -> void:
	if not G.flag("badge1"): await nar("（樹叢長得很密，後面好像有路。要是有人能請它讓開就好了。）"); return
	if not G.flag("gl"): G.S.f.gl = 1; await tell("world_10")
	hush(); await G.main.go("glade", Vector2(440, 690), 1)

# ---------- 序章 ----------
func prologue() -> void:
	G.busy += 1; var o: Dictionary = G.S.opt; G.S = G.fresh(); G.S.opt = o; hint = {}; Au.play("fog"); G.main.hud.visible = false; await G.fader.to(true, "五年前的秋天，北邊的裂谷裂開了一道口子。"); G.main.ttl.visible = false; Au.bell(); await G.wait(2.8)
	for t in ["從裡面出來的不是火，也不是水，是霧。\n灰色的，很輕，走得比馬慢一點。", "它不傷人，不毀房子，\n碰到你的時候甚至有點溫暖。", "只是霧走了以後，有人看著自己家的門，\n想不起來鑰匙放在哪裡。", "有人看著自己的孩子，客氣地問：\n「小朋友，你找誰？」"]: await G.fader.line(t); await G.wait(3.0)
	G.dlg.cg("mist"); await G.fader.to(false); Au.bell(.9); await tell("prologue_0"); Au.bell(.9); await tell("prologue_1"); hush()
	await G.fader.to(true); G.dlg.cg(""); G.main.bell_t = G.main.clock + 5; G.main.set_map("fog", Vector2(662, 24), 0); G.main.hud.visible = true; G.main.bm.visible = false; await G.fader.to(false); G.busy -= 1; G.toast("按住畫面往下拖，就能走路")
func prologue_end() -> void:
	await G.fader.to(true); Au.bell(.12); await G.wait(2.6); await G.fader.line("最後一下鐘聲，沒有等到下一下。"); await G.wait(2.6); Au.play("story"); G.dlg.cg("deer"); await G.fader.to(false); await tell("prologueEnd_0"); hush()
	await G.fader.to(true, "五年後"); G.dlg.cg(""); await G.wait(1.5); G.S.ch = 1; G.main.dusk = true; G.main.set_map("plaza", G.main.map.spot("start") if G.main.map.has_node("Spots/start") else Vector2(600, 470), 1); G.dlg.cg("roll"); Au.se("chapter"); await G.fader.line("第一章　名字"); await G.wait(2.0); G.main.bm.visible = true; await G.fader.to(false); await roll()
func roll() -> void:
	Au.bell(.8); await tell("roll_0"); hush(); await G.fader.to(true); G.dlg.cg(""); await G.fader.to(false); await tell("roll_1"); hush()
	await G.fader.to(true, "第二天早上"); await G.wait(1.2); G.main.dusk = false; G.S.ch = 2; G.main.set_map("plaza", Vector2(600, 470), 0); await G.fader.to(false); G.toast("按住畫面拖曳走路，也可以直接點地面")

# ---------- 第一章 ----------
func meihua() -> void:
	G.S.heal = ["plaza", 1040, 545]
	if not G.flag("mei"):
		G.S.f.mei = 1; await tell("meihua_0")
		if G.S.party: await tell("meihua_1")
	else: await say("meihua", ["累了就回來。輸贏是外面的事，喝湯是這裡的事。", "湯是熱的，慢慢喝。", "有好好睡覺嗎？騙人的話，湯會知道喔。"].pick_random(), "smile")
	await rest(); await tell("meihua_2")
	if await choose(["整理隊伍和牧場" if G.S.ranch or G.S.party.size() > 5 else "看看星靈牧場", "再見"]) == 0: hush(); await G.pan.ranch()
func stall() -> void:
	if G.S.party: await G.pan.shop()
	else: await tell("world_1")
func baiyu() -> void: await tell("world_2" if G.S.ch == 2 else "world_3" if G.S.ch >= 6 else "world_4")
func deer() -> void:
	if G.S.ch == 3: await starter()
	else: await say("deer", "牠們願意告訴你名字，是因為你先停下來聽。" if G.S.ch >= 6 else "不必急著變強。先記得牠喜歡什麼、怕什麼。")
func chenghai() -> void:
	if G.S.ch == 3: await starter(); return
	if G.S.ch < 6: await tell("world_5"); return
	var n: int = G.spc(); await say("chenghai", "名冊上已經有 %d 個名字了！" % n, "smile"); await say("chenghai", "再多認識幾個吧。草叢裡的影子，每天都不太一樣。" if n < 8 else "你知道嗎，我當年花了三年才寫到第八個。其中兩年是在找眼鏡。", "smile")
func jinglan() -> void:
	await tell("world_6"); await say("jinglan", "今天有個穿藍大衣的孩子經過，把手帕摺得好整齊。……是哪一家的孩子呢，教得真好。", "sad" if G.S.ch >= 6 else "calm")
	if not G.flag("tea"): G.S.f.tea = 1; await tell("world_7"); await give("potion", 3)
func hanky() -> void:
	await tell("hanky_0"); G.dlg.cg("hanky"); G.dlg.pl.visible = false; G.dlg.pr.visible = false; await tell("hanky_1"); G.dlg.cg(""); await tell("hanky_2"); hush()
	var a := find("aran"); var P: Actor = G.main.player; var v: float = G.main.map.person_height * 1.5; a.solid = 0; await a.walk_to([P.position + Vector2(48 if P.position.x < 470 else -48, 5)], v); P.face(a.position); a.face(P.position); await tell("hanky_3"); hush()
	await a.walk_to([Vector2(230, 400), Vector2(225, 320), Vector2(320, 250)], v); G.S.ch = 3; await G.fader.to(true); G.main.refresh(); await G.fader.to(false)
func starter() -> void:
	await tell("starter_0"); await tell("starter_2" if await choose(["我願意。", "我有點怕。"]) == 0 else "starter_1"); await tell("starter_3"); hush(); var n := 0
	while true:
		var c := []; var nt := {1: "很小心", 4: "很在意公平", 7: "很會替別人難過"}
		for i in nt:
			var t := UI.types(i, true, 26); t.alignment = BoxContainer.ALIGNMENT_CENTER
			c.append(G.pan.key(UI.card(UI.col([UI.img(UI.mon(i), 190), G.pan.clabel(G.D[i].n, 32, UI.INK, UI.bold), t, G.pan.clabel(nt[i], 26, UI.MUTE)]), 8), i))
		n = await G.pan.ask("選一個夥伴", [G.pan.grid(c, 180, 3), G.pan.text("草剋水、水剋炎、炎剋草。三隻都能一路走到最後，選喜歡的就好。")], false, false, true)
		await say("hero", "%s……你願意跟我走嗎？" % G.D[n].n, "smile")
		if await choose(["就是%s了" % G.D[n].n, "再想一下"]) == 0: break
		hush()
	hush(); var m: Dictionary = G.make(n, 5, {"iv": 22, "bond": 12}); G.own(n); m.nick = await G.pan.ask_name(m, true); await tell("starter_4"); hush(); await G.hold.call_name("叫牠的名字\n「%s」" % G.nm(m)); G.S.party = [m]; Au.cry(n)
	await nar("【%s抬起頭，慢慢走過來，靠在你的腳邊。】" % G.nm(m)); await tell("starter_5"); await give("potion", 3); G.S.ch = 4; G.S.coin = 60; Au.se("got"); await nar("【%s成為了你的夥伴！】" % G.nm(m))
func quest() -> Array:
	for q in [[3, "q1"], [8, "q2"], [16, "q3"]]: if G.spc() >= q[0] and not G.flag(q[1]): return q
	return []
func kalu() -> void:
	if G.S.ch == 4:
		await tell("kalu_0"); await give("orb", 12); await tell("kalu_1"); hush(); await G.bat.start({"foe": [G.make(10, 3)], "tut": true}); G.S.ch = 5; await tell("kalu_2")
		for i in 5: G.main.spawn(true)
		return
	var q := quest()
	if q:
		G.S.f[q[1]] = 1; await say("kalu", "已經 %d 種了？你比我會交朋友。這些給你，算是照片的模特兒費。" % G.spc(), "smile")
		match q[0]:
			3: await give("orb", 8); await give("potion", 2)
			8: await give("orb", 10); await give("soup", 2)
			_: G.S.coin += 300; Au.se("got"); await tell("kalu_3")
		return
	for n in [3, 8, 16]: if G.spc() < n: await say("kalu", "跟 %d 種星靈結伴的時候來找我，有好東西。現在是 %d 種。" % [n, G.spc()], "smile"); return
	await say("kalu", "這一帶的照片，你幫我補齊好多。謝啦。", "smile")
func rival() -> void:
	if not G.S.party.any(func(m): return m.hp > 0): await tell("rival_0"); return
	await tell("rival_1"); hush(); var r: String = await G.bat.start({"foe": [G.make(4, 6, {"iv": 18})], "tr": "阿嵐"}); G.heal_all(); await tell("rival_2" if r == "win" else "rival_3"); hush(); G.S.f.rw = 1 if r == "win" else 0
	var a := find("aran"); var f := find("fox"); var v: float = G.main.map.person_height * 1.5; a.set_mark(""); a.solid = 0; f.solid = 0; a.walk_to([Vector2(575, 85), Vector2(560, 40), Vector2(566, -60)], v); await G.wait(.5); await f.walk_to([Vector2(600, 95)], v); f.spr.flip_h = false
	await tell("rival_4"); hush(); G.S.ch = 6; G.own(G.S.party[0].no); Au.se("got"); await tell("rival_5"); hush(); await G.main.ending(1)

# ---------- 第二章 ----------
func turtle() -> void:
	await tell("turtle_0"); var c := await choose(["我來跟牠打。", "我先聽聽看。"]); hush()
	if c == 0:
		var r: String = await G.bat.start({"foe": [G.make(16, 9)], "nc": true})
		if r == "lose": G.heal_all(); await tell("turtle_1")
		else: await tell("turtle_2")
		await tell("turtle_3")
	else: await tell("turtle_4")
	G.main.player.dir = 1; await tell("turtle_5"); if c == 0: await tell("turtle_6")
	Au.se("got"); await tell("turtle_7"); G.S.f.t1 = c; G.S.ch = 7; hush(); await G.fader.to(true); G.main.refresh(); await G.fader.to(false); await tell("turtle_8")
func xiaodi() -> void:
	if G.S.ch == 7:
		Au.play("flute"); await tell("xiaodi_0"); Au.play(""); await tell("xiaodi_1"); hush(); G.dlg.cg("mural"); await tell("xiaodi_2"); hush(); G.dlg.cg(""); G.S.f.clue1 = 1; G.S.ch = 8; Au.play(G.main.map.bgm); Au.se("got"); await tell("xiaodi_3"); return
	await say("xiaodi", "徽章好漂亮！等我找到最後一句，第一個唱給你聽。" if G.S.ch >= 9 else "要聽歌嗎？累的星靈聽了會睡得很香喔。", "smile"); Au.play("flute"); hush(); await G.fader.to(true); G.heal_all(); await G.wait(3.0); await G.fader.to(false); await tell("xiaodi_4"); Au.play(G.main.map.bgm)
func linye() -> void:
	if G.S.ch >= 9: await say("linye", ["樹叢會幫你讓路了。左邊那條小路後面，住著一些很害羞的孩子。", "你的夥伴今天吃飯了嗎？先問這個，再問牠累不累。", "等的時候什麼都不做，是很難的事。你做得到。"].pick_random(), "smile"); await rest(); await tell("linye_0"); return
	if not G.flag("l1"): await tell("linye_1"); hush(); await G.wait(2.6); await tell("linye_2"); G.S.f.l1 = 1
	else: await tell("linye_3")
	if await choose(["開始試煉。", "我再準備一下。"]) == 1: await tell("linye_4"); return
	hush(); var r: String = await G.bat.start({"foe": [G.make(16, 11, {"iv": 16}), G.make(168, 12, {"iv": 16}), G.make(2, 14, {"iv": 16})], "tr": "林葉", "bgm": "trial"}); G.heal_all()
	if r != "win": await tell("linye_5"); return
	await tell("linye_6"); G.S.f.badge1 = 1; Au.se("got"); await tell("linye_7"); hush(); await G.fader.to(true, "黃昏"); await G.wait(.9); Au.play("story"); G.dlg.cg("two"); await G.fader.to(false); await tell("linye_8")
	var w := await choose(["先去琉璃湖。", "先去琥珀岩谷。"]); G.S.f.way = w; await say("hero", "橋斷了，那邊的人回不了家。我先去岩谷。" if w else "被自己的星靈忘記，一定很難過。我先去湖邊。", "firm"); hush()
	await G.fader.to(true); G.dlg.cg(""); G.S.ch = 9; G.main.player.position = Vector2(700, 640); G.main.player.dir = 0; G.S.x = 700; G.S.y = 640; G.main.trail.clear(); G.main.refresh(); await G.fader.to(false); await G.main.ending(2)
