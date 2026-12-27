extends Node
## 劇情與每張地圖上的人物。台詞在 data/story.json，這裡是「什麼時候發生什麼事」。
var hint := {}
var scene := ""   ## 正在演的場景（夜晚的祭壇、橋上、隔天早上），決定誰站在哪裡
func tell(k: String) -> void: await G.dlg.tell(k)
## 村民的話會跟著故事走：代號後面有 @章節 的，挑已經到的最後一個
func town(k: String) -> void:
	var c: int = G.S.ch; if (G.S.map == "mist" and G.S.f.get("lk", 0) >= 4) or (G.S.map == "canyon" and G.S.f.get("rk", 0) >= 4): c = maxi(c, 10)
	var q := k
	for i in range(5, c + 1): if G.TEXT.has("%s@%d" % [k, i]): q = "%s@%d" % [k, i]
	await tell(q)
func say(c: String, t: String, f := "calm") -> void: await G.dlg.say(c, t, f)
func nar(t: String) -> void: await G.dlg.nar(t)
func choose(a: Array) -> int: return await G.dlg.choose(a)
func hush() -> void: G.dlg.hush()
func goal() -> Array:
	var c: int = G.S.ch; var g := {0: "往前走，走到聽不見鐘聲為止", 2: "往南走，去靜蘭家看看", 3: "回到村子的巨樹下", 4: "從村子北邊走進 1 號林道", 5: "在草叢裡找夥伴。收服的鈴獸在選單的「牧場」，可以帶進隊伍" if G.S.party.size() < 3 else "準備好了，就往北走", 6: "從 1 號林道往北，走進翠影林道", 7: "穿過林道，去看看青苔遺跡的石牆", 8: "走進發著綠光的石門", 9: "", 10: ["聽不見村子的鐘聲。敲一下鐘，回 1 號林道看看", "霧裡有鈴獸迷路了。叫醒牠們（%d／3）" % range(3).filter(func(i): return G.flag("ls%d" % i)).size(), "快去村口！從 1 號林道往南走", "", ""][G.S.f.get("v", 0)], 11: ["從琥珀岩谷往北的山路，去星風高原", "往高原北邊走，去齒輪風車城", "去高原左邊的風車山丘找雷莎", "阿嵐在大風車上。從風車城的大風車上去", ""][G.S.f.get("g", 0)], 12: ["從高原右下角的路，去銀雪冰原", "往東走，去找亮著燈的旅館", "去旅館後面的冰宮，極光聖堂", "準備好了，就去跟雪音說話", ""][G.S.f.get("h", 0)],
		13: ["從冰原左上角的冰拱門，去暗霧裂谷", "準備好了，就去跟霧夜說話", "往裂谷深處走，去記憶鐘樓", "準備好了，就去跟莫爾說話", "從書庫後面的螺旋梯上去", "去鐘樓頂端找克勞斯", ""][G.S.f.get("t", 0)],
		14: "幫赤鋼找五塊好鐵（%d／5）" % irons() if irons() < 5 or not G.flag("br12") else "自由探索（第九章製作中）"}
	if c == 9:
		var a := lake_goal(); var b := rock_goal(); var L: int = G.S.f.get("lk", 0); var R: int = G.S.f.get("rk", 0)
		if G.S.map in ["mist", "lake"] and L < 4: return ["琉璃湖", a]
		if G.S.map in ["canyon", "forge"] and R < 4: return ["琥珀岩谷", b]
		if L in [1, 2, 3] or R == 4: return ["琉璃湖", a]
		if R in [1, 2, 3] or L == 4: return ["琥珀岩谷", b]
		return ["琥珀岩谷", b] if G.S.f.get("way", 0) else ["琉璃湖", a]
	return ["試著捕捉鈴獸" if c == 5 and G.S.party.size() + G.S.ranch.size() < 2 else "第五章" if c == 10 else "第六章" if c == 11 else "第七章" if c == 12 and G.S.f.get("h", 0) else "第八章" if c == 13 and G.S.f.get("t", 0) else "現在", g[c]] if g.has(c) else []
func lake_goal() -> String: return ["敲一下路邊的鐘，選「霧鐘鎮」出發", "從鎮下方的木棧道往琉璃湖畔走", "棧道盡頭有琴聲，去跟清瀾說話", "晚上了。從棧道盡頭渡水，去湖心的祭壇", ""][G.S.f.get("lk", 0)]
func rock_goal() -> String: return ["敲一下路邊的鐘，選「琥珀岩谷」出發", "往山上走，去熔爐找赤鋼師傅", "晚上了。去鐵橋斷掉的地方找赤鋼", "", ""][G.S.f.get("rk", 0)]
func kalu_away() -> bool: return false
func closed(_m: String, _to: String) -> bool: return false
func irons() -> int: return range(5).filter(func(i): return G.flag("ir%d" % i)).size()
## 晚上的地圖
func night(m: String) -> bool: return (m == "inn" and scene == "night") or (m in ["mist", "lake"] and G.S.f.get("lk", 0) == 3) or (m == "canyon" and G.S.f.get("rk", 0) == 2 and scene != "morning")
## 改道：第五章時，林道和村子之間要先經過村口
func via(m: String, to: String) -> Array: return ["gate", Vector2(885, 262), 0] if G.S.ch == 10 and G.S.f.get("v", 0) == 2 and [m, to] in [["road", "plaza"], ["plaza", "road"]] else []
## 特別的天色：第五章的灰霧、雷雨中的試煉
func tint(m: String) -> Color:
	if G.S.ch == 10 and G.S.f.get("v", 0) >= 1 and m in ["road", "gate", "plaza", "ford", "moss"]: return Color(.74, .78, .86)
	if m == "rift" and G.S.f.get("t", 0) < 2: return Color(.56, .56, .74) # 得到暗月徽章以前，裂谷很暗
	return Color(.62, .66, .82) if scene == "storm" else Color.WHITE
## 走在後面的同行夥伴
func pals(m: String) -> Array:
	if G.S.ch < 13 or m == "fog" or scene != "": return []
	return ["walk/xiaoli", "walk/aran"] if m in ["rift", "tower1", "tower2"] and G.S.f.get("t", 0) >= 1 else ["walk/xiaoli"]
## 先去的地方輕鬆一點，後去的地方大家都變強了
func boost(m: String) -> int:
	if m in ["mist", "lake"] and G.S.f.get("rk", 0) >= 4 and G.S.f.get("lk", 0) < 4: return 5
	if m in ["canyon", "forge"] and G.S.f.get("lk", 0) >= 4 and G.S.f.get("rk", 0) < 4: return 5
	return 5 if G.S.ch >= 10 and m in ["mist", "lake", "canyon", "forge"] else 0
## 出口不能走時回傳原因，可以走就回傳空字串
func blocked(m: String, to: String) -> String:
	var c: int = G.S.ch
	if scene == "storm": return "（信還沒送到。先去風車山丘。）"
	match [m, to]:
		["plaza", "road"]: return "先去找澄海博士吧。沒有夥伴，走不進林道。" if c < 4 else ""
		["road", "moss"]: return "（前面有人站在路中間。）" if c < 6 else ""
		["moss", "ruins"]: return "那隻青苔龜好像有話想說。先聽聽看吧。" if c < 7 else ""
		["ruins", "hall"]: return "（石門裡的光還很暗。先看看左邊那面牆吧。）" if c < 8 else ""
		["road", "ford"]: return "（再往東是溪谷。先把這條林道走熟吧。）" if c < 6 else ""
		["ford", "mist"]: return "（前面的霧太濃了，看不見路。……等我再可靠一點。）" if c < 9 else "（說好先去岩谷的。那邊的人還在等。）" if later(0) else ""
		["deep", "canyon"]: return "（說好先去湖邊的。那邊的人還在等。）" if later(1) else ""
		["road", "plaza"]: if c == 10 and G.S.f.get("v", 0) < 2: return "（還有鈴獸在霧裡迷路。先叫醒牠們吧。）"
		["gate", "road"]: return "（霧太濃了，不能往回走。）"
		["gate", "plaza"]: return "（古木翁還站在那裡。不能走。）"
		["canyon", "high"]: return "（往高原的山路正在清落石，還過不去。）" if c < 11 else ""
		["high", "gear"]: return "（先聽郵差把話說完吧。）" if G.S.f.get("g", 0) < 1 else ""
		["high", "snow"]: return "（往冰原的路很遠。先把高原上的事做完吧。）" if c < 12 else ""
		["snow", "rift"]: return "（冰拱門後面又黑又深。現在一個人去，太危險了。）" if c < 13 else ""
		["inn", "ice"]: return "（冰宮的門關著。先去旅館問問看吧。）" if G.S.f.get("h", 0) < 2 else ""
		["rift", "tower1"]: return "（太暗了，看不清楚路。先跟霧夜說話吧。）" if G.S.f.get("t", 0) < 2 else ""
		["gear", "top"]: return "（大風車的門鎖著。門上寫著「試煉通過才能上去」。）" if G.S.f.get("g", 0) < 3 else ""
	return ""

# ---------- 路邊的鐘：紀錄點，也能互相傳送 ----------
## [地圖, 顯示名稱, 到達位置, 圖, 鐘的位置]
const ROUTES := [["plaza", "風鈴村", Vector2(385, 445), "item/bell", Vector2(300, 415)], ["road", "1 號林道", Vector2(931, 483), "mon/46", Vector2(985, 440)],
	["moss", "翠影林道", Vector2(651, 525), "mon/16", Vector2(585, 485)], ["glade", "林間密徑", Vector2(931, 292), "mon/2", Vector2(985, 322)], ["ford", "1 號林道・溪谷", Vector2(215, 430), "mon/40", Vector2(160, 382)],
	["mist", "霧鐘鎮", Vector2(290, 600), "npc/fisherman", Vector2(222, 628)], ["lake", "琉璃湖畔", Vector2(270, 590), "mon/8", Vector2(205, 556)], ["canyon", "琥珀岩谷", Vector2(1125, 290), "mon/35", Vector2(1185, 268)],
	["high", "星風高原", Vector2(815, 495), "mon/281", Vector2(885, 500)], ["gear", "齒輪風車城", Vector2(655, 600), "mon/292", Vector2(735, 588)], ["snow", "銀雪冰原", Vector2(710, 425), "mon/45", Vector2(775, 452)],
	["inn", "冰原旅館", Vector2(500, 530), "mon/28", Vector2(430, 512)], ["rift", "暗霧裂谷", Vector2(595, 385), "mon/244", Vector2(560, 342)], ["tower1", "記憶鐘樓", Vector2(700, 500), "mon/153", Vector2(765, 520)],
	["tower2", "鐘樓頂端", Vector2(600, 500), "item/bell"], ["altar", "星穹聖壇", Vector2(539, 539), "mon/297", Vector2(478, 520)]]
const STOP := [["mist", "琉璃湖", Vector2(290, 600), "沿著 1 號林道往東，過了溪谷，\n走到聞得見水的味道。"], ["canyon", "琥珀岩谷", Vector2(1125, 290), "穿過翠影林道，沿著山路往北，\n走到石頭都變成了紅色。"]]
func bell_at(m: String) -> int:
	for i in ROUTES.size(): if ROUTES[i][0] == m: return i
	return -1
func rung() -> int: return ROUTES.filter(func(r): return G.flag("bl_" + r[0])).size()
## 第九階段（兩條路）：下一站是哪裡。0 湖、1 岩谷、-1 沒有
func next_stop() -> int:
	if G.S.ch != 9: return -1
	var L: int = G.S.f.get("lk", 0); var R: int = G.S.f.get("rk", 0); var w: int = G.S.f.get("way", 0)
	if L == 0 and R == 0: return w
	return 1 if L >= 4 and R == 0 else 0 if R >= 4 and L == 0 else -1
## 還沒輪到這條路（先走完選的那一條）
func later(w: int) -> bool: return G.S.ch == 9 and G.S.f.get(["lk", "rk"][w], 0) == 0 and next_stop() != w
func bell_on(i: int) -> bool: return G.S.ch >= 15 or G.flag("bl_" + ROUTES[i][0]) or (next_stop() >= 0 and STOP[next_stop()][0] == ROUTES[i][0])
## 現在不能跟著鐘聲走的原因
func stay() -> String:
	if G.S.ch < 4 or scene != "" or (G.S.ch == 14 and G.S.f.get("n", 0) >= 3) or (G.S.ch == 15 and G.S.f.get("e", 0) != 1): return "現在還不能離開這裡。"
	return ""
func silent() -> bool: return G.S.ch == 10 and G.S.f.get("v", 0) < 3
func homeless() -> String:
	if G.S.map == "plaza": return "這裡就是風鈴村。"
	return "搖了搖，沒有回聲。村子的鐘，聽不見了。" if silent() else stay()
func keep_bell(i: int) -> void:
	var r: Array = ROUTES[i]; G.S.f["bl_" + r[0]] = 1; G.S.heal = [r[0], r[2].x, r[2].y]; var e := find("rbell")
	if e: e.set_mark("")
## 走到鐘的旁邊，就會自動記住
func bell_near() -> bool:
	var i := bell_at(G.S.map)
	if i < 0 or ROUTES[i].size() < 5 or G.S.ch < 5 or scene != "" or G.busy or G.flag("bl_" + G.S.map) or G.main.player.position.distance_to(ROUTES[i][4]) > 105: return false
	keep_bell(i); Au.bell(.8)
	if G.flag("bl1"): G.toast("記住了%s的鐘聲" % ROUTES[i][1]); G.save()
	else:
		G.S.f.bl1 = 1; G.main.event(func(): await nar("【路邊的鐘響了一聲，記住了你的腳步。】"); await nar("【敲一下鐘，就能走到其它敲過的鐘那裡。夥伴累倒的時候，也會從最後一座鐘醒來。】"); await give("home", 1); await nar("【離鐘很遠也想回家，就打開背包，搖一搖回村鈴。村子的雜貨攤也有賣。】"))
	return true
func ring(i: int) -> void:
	Au.bell(); keep_bell(i); G.save()
	if range(ROUTES.size()).filter(bell_on).size() < 2: await tell("world_0"); await nar("【鐘聲傳得很遠。再找到別座鐘，就能互相走過去。】"); return
	var r = await routes(true)
	if r is int: Au.bell(.8); await fly(r)
func fly(i: int) -> void: await G.main.go(ROUTES[i][0], ROUTES[i][2], 0)
## 鐘的清單。在鐘旁邊（或全破以後）才能出發，其它時候只能看
func routes(near := false) -> Variant:
	var go: bool = near or G.S.ch >= 15; var c := []; var no := stay(); var nx := next_stop()
	for i in ROUTES.size():
		var r: Array = ROUTES[i]; var on := bell_on(i)
		if r.size() < 5 and not on: continue
		var here: bool = G.S.map == r[0]; var mute: bool = r[0] == "plaza" and silent()
		c.append(G.pan.dis(G.pan.small_card(UI.tex(r[3]) if on else UI.tex("item/orb"), r[1] if on else "？？？", "現在在這裡" if here else "聽不見鐘聲" if mute else "下一站" if nx >= 0 and STOP[nx][0] == r[0] else "" if on else "還沒找到鐘", i), here or mute or not on or not go or no != ""))
	return await G.pan.ask("鐘聲之路", [G.pan.text(no if no else "跟著鐘聲走，就到得了。想去哪裡？" if go else "走到路邊的鐘旁邊，敲一下就能出發。"), G.pan.grid(c, 230, 4)], true, not near)
## 以前的存檔沒有紀錄，照劇情進度補上走過的地方
func old_bells() -> void:
	var S: Dictionary = G.S; var f: Dictionary = S.f
	if G.flag("bl0") or S.ch < 5: f.bl0 = 1; return
	f.bl0 = 1; f.bl1 = 1; S.bag.home += 1; var L: int = f.get("lk", 0); var R: int = f.get("rk", 0)
	for q in [["plaza", true], ["road", true], ["moss", S.ch >= 7], ["ford", L > 0], ["mist", L > 0], ["lake", L > 1], ["glade", R > 0], ["canyon", R > 0], ["high", S.ch > 11 or f.get("g", 0) > 0], ["gear", S.ch > 11 or f.get("g", 0) > 1], ["snow", S.ch > 12 or f.get("h", 0) > 0], ["inn", S.ch > 12 or f.get("h", 0) > 1], ["rift", S.ch > 13 or f.get("t", 0) > 0], ["tower1", S.ch > 13 or f.get("t", 0) > 2]]: if q[1]: f["bl_" + q[0]] = 1
## 選好路就直接出發，到了就開始那一章
func depart(w: int) -> void:
	await G.fader.to(true, STOP[w][3]); await G.wait(2.6); G.heal_all(); G.main.set_map(STOP[w][0], STOP[w][2], 0); keep_bell(bell_at(STOP[w][0])); G.save(); await G.fader.to(false); await arrive(w)
func arrive(w: int) -> void:
	G.S.f[["lk", "rk"][w]] = 1; await card(["第三章　不認得的水獺", "第四章　第三座橋墩"][w]); await tell(["mist_in", "canyon_in"][w])

# ---------- 地圖上的人與物 ----------
func put(spot: String, img: String, act := Callable(), o := {}) -> Actor:
	var a := Actor.new(); a.position = o.pos if o.has("pos") else G.main.map.spot(spot); a.id = o.get("id", ""); a.lb = o.get("lb", "說話"); a.near = o.get("near", 78.0); a.solid = o.get("solid", 22.0); a.npc = o.get("npc", true); a.dir = o.get("dir", 0); a.act = act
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
	while true:
		var a := ["整理隊伍和牧場", "繼續走"]
		if skit() >= 0: a.push_front("聊聊天")
		var i := await choose(a)
		if a[i] == "聊聊天": hush(); await chat(); continue
		if a[i] != "繼續走": hush(); await G.pan.ranch()
		return
## 營火閒聊：依旅程進度，一次聊一段
func skit() -> int:
	var c: int = G.S.ch; var f: Dictionary = G.S.f; var two: bool = c in [13, 14] and scene == ""; var three: bool = two and G.S.map in ["rift", "tower1", "stairs", "altar"]
	var ok := [c >= 5, c >= 6, c >= 7, f.get("lk", 0) >= 4, f.get("rk", 0) >= 4, c >= 11, c >= 12 or f.get("g", 0) >= 2, c >= 12, two, three, three and f.get("t", 0) >= 2, three and c == 14, three and f.get("n", 0) >= 1, c >= 15]
	for i in ok.size(): if ok[i] and not G.flag("sk%d" % i) and G.S.party: return i
	return -1
func chat() -> void: var i := skit(); G.S.f["sk%d" % i] = 1; await tell("sk%d" % i); hush()
func find(id: String) -> Actor:
	for e in G.main.ents: if e.id == id: return e
	return null
func build(m: String) -> void:
	var c: int = G.S.ch
	match m:
		"plaza":
			if c < 4 or scene != "": put("bell", "item/bell", func(): Au.bell(); await tell("world_0"), {"lb": "敲鐘", "near": 66.0, "solid": 26.0, "npc": false})
			if c == 1: put("baiyu_roll", "npc/baiyu", Callable(), {"r": 1.08}); put("aran_roll", "walk/aran", Callable(), {"dir": 3}); return
			if scene == "mourn":
				put("mourn1", "npc/chenghai", Callable(), {"r": 1.22}); put("mourn2", "npc/jinglan", Callable(), {"r": 1.08}); put("mourn3", "npc/kalu", Callable(), {"r": 1.2}); put("mourn4", "npc/xiaodi", Callable(), {"r": 1.02}); return
			thing("stall", "買東西", 62, stall)
			put("meihua", "npc/meihua", meihua, {"lb": "休息", "r": 1.08}); put("baiyu", "npc/baiyu", baiyu, {"r": 1.08})
			if c >= 11: thing("stump", "看樹樁", 74, func(): await tell("stump2" if c >= 12 else "stump"))
			if c >= 11: put("chenghai", "npc/chenghai", chenghai, {"r": 1.22})
			elif c >= 3: put("deer", "mon/286", deer, {"r": 2.5, "solid": 62.0, "near": 120.0}); put("chenghai", "npc/chenghai", chenghai, {"r": 1.22, "mark": c == 3})
		"lane":
			if c == 2: put("jinglan_talk", "npc/jinglan"); put("aran", "walk/aran", Callable(), {"id": "aran", "dir": 3})
			else: put("jinglan", "npc/jinglan", jinglan)
			chest("c1", "chest1", func(): await give("orb", 5))
		"road":
			thing("camp", "休息", 95, camp.bind("world_8")); chest("c2", "chest2", func(): await give("potion", 3)); chest("c3", "chest3", func(): await give("soup", 1))
			if c == 10 and G.S.f.get("v", 0) == 1: for i in 3: if not G.flag("ls%d" % i): put("lost%d" % i, "mon/%d" % [244, 139, 228][i], lost.bind(i), {"lb": "喊住牠", "near": 78.0, "solid": 20.0, "r": .85, "mark": true})
			if not kalu_away(): put("kalu_first" if c < 5 else "kalu", "npc/kalu", kalu, {"r": 1.2, "mark": c < 5 or quest() != []})
			if c == 5: put("aran", "walk/aran", rival, {"id": "aran", "r": 1.1, "mark": true}); put("fox", "mon/4", Callable(), {"id": "fox", "r": .62})
		"moss":
			chest("c4", "chest4", func(): await give("cure", 2); await give("orb", 5)); chest("c5", "chest5", func(): await give("soup", 2)); thing("bush", "撥開樹叢" if G.flag("badge1") else "查看", 104, bush)
			if c == 6: put("turtle", "mon/16", turtle, {"lb": "靠近", "near": 100.0, "solid": 46.0, "r": .95, "mark": true})
			elif c > 6: put("turtle_after", "mon/16", func(): await town("t_turtles"), {"near": 64.0, "r": .95, "flip": true})
		"ruins": put("xiaodi", "npc/xiaodi", xiaodi, {"r": 1.02, "mark": c == 7}); chest("c6", "chest6", func(): await give("orb", 8)); chest("c7", "chest7", func(): await give("potion", 4))
		"hall":
			put("linye_top" if c >= 9 else "linye", "walk/linye", linye, {"r": 1.2, "mark": c == 8})
			if c == 8: put("deer2", "mon/2", Callable(), {"r": 1.05, "solid": 34.0})
			thing("bell", "敲鐘", 80, func(): Au.bell(); await tell("world_11"))
		"glade":
			thing("camp", "休息", 92, camp.bind("world_12")); chest("c8", "chest8", func(): await give("soup", 3); await give("orb", 10)); chest("c9", "chest9", func(): G.S.coin += 200; Au.se("got"); await tell("world_14"))
		"market":
			thing("stall2", "買東西", 70, stall); thing("wheel", "看水車", 60, tell.bind("wheel")); thing("fruit", "看攤子", 56, tell.bind("fruit")); thing("pond", "看溪水", 56, tell.bind("pond"))
			chest("c10", "chest10", func(): await give("cure", 3); await give("orb", 5)); chest("c11", "chest11", func(): await give("potion", 5))
		"ford":
			thing("stone", "看石柱", 60, tell.bind("stone")); chest("c12", "chest12", func(): await give("orb", 8)); chest("c13", "chest13", func(): await give("soup", 1)); iron(0)
		"hill":
			thing("view", "看風景", 64, tell.bind("view")); chest("c14", "chest14", func(): await give("soup", 2)); chest("c15", "chest15", func(): await give("orb", 12)); iron(1)
		"deep":
			thing("statue", "看石像", 60, tell.bind("statue")); chest("c16", "chest16", func(): await give("orb", 10)); chest("c17", "chest17", func(): await give("potion", 6)); iron(2)
		"mist":
			for i in 3: thing("note%d" % (i + 1), "看紙條", 58, tell.bind("mist_note%d" % (i + 1)))
			thing("house", "坐一下", 58, house); put("fisher", "npc/fisherman", fisher, {"r": 1.18}); chest("c18", "chest18", func(): await give("cure", 2); await give("potion", 4))
		"lake": lake()
		"gate": gate()
		"high": high()
		"gear": gear()
		"top":
			chest("c32", "chest32", func(): await give("soup", 5)); thing("view", "看風景", 70, tell.bind("topview"))
		"canyon": canyon()
		"snow": snow()
		"inn": inn()
		"ice": ice()
		"rift": rift()
		"tower1": tower1()
		"tower2": tower2()
		"forge":
			put("bear", "mon/35", func(): await say("bear", "他昨天有回來睡。打呼很大聲，換我沒睡好。" if G.S.f.get("rk", 0) >= 4 else "你喝水了沒？趕快喝一杯，不然他會一直講。"), {"id": "bear", "r": 1.5, "solid": 44.0, "near": 96.0}); if G.S.f.get("rk", 0) != 2: put("tie", "npc/tiechui", tie, {"r": 1.3, "mark": G.S.f.get("rk", 0) == 1 or (irons() == 5 and not G.flag("br12"))})
			chest("c24", "chest24", func(): await give("potion", 8)); chest("c25", "chest25", func(): await give("soup", 3)); iron(4); thing("bell3", "敲鐘", 70, func(): Au.bell(); await tell("world_11"))
func iron(i: int) -> void:
	if G.S.f.get("rk", 0) < 4 or G.flag("ir%d" % i): return
	put("iron%d" % i, "item/iron", func():
		G.S.f["ir%d" % i] = 1; Au.se("got"); await tell("iron_get"); if irons() == 1: await tell("iron_first")
		await nar("【找到好鐵 %d／5。%s】" % [irons(), "拿去熔爐給赤鋼吧。" if irons() == 5 else ""]), {"lb": "撿起來", "near": 60.0, "r": .36, "solid": 0.0, "npc": false, "mark": true})
func trigger(m: String) -> void:
	var S: Dictionary = G.S; var p: Vector2 = G.main.player.position; var now: float = G.main.clock
	match m:
		"fog":
			var k := clampf(p.y / 756, 0, 1)
			if now > G.main.bell_t: G.main.bell_t = now + 5.2 + k * 2.5; if k < .86: Au.bell(1 - k * .95)
			if k > .42 and not G.flag("f1"): S.f.f1 = 1; G.toast("鐘聲變小了")
			if k > .9 and not G.flag("f2"): S.f.f2 = 1; G.main.event(prologue_end)
		"lane": if S.ch == 2 and p.distance_to(Vector2(540, 520)) < 175: G.main.event(hanky)
		"gate": if S.ch == 10 and S.f.get("v", 0) == 2: G.main.event(siege)
		"plaza": if S.ch == 10 and S.f.get("v", 0) == 3: G.main.event(evening) # 中途離開的話，從傍晚點名接回來
		"snow": if S.ch == 12 and S.f.get("h", 0) == 0: G.main.event(func(): S.f.h = 1; S.heal = ["snow", 870, 224]; await card("第七章　被刮掉的名字"); G.main.refresh(); await tell("snow_in"))
		"ice", "inn": if S.ch == 12 and S.f.get("h", 0) == 4 and scene == "": G.main.event(soup) # 中途離開的話，從熱湯接回來
		"rift": if S.ch == 13 and S.f.get("t", 0) == 0: G.main.event(rift_in)
		"tower2": if S.ch == 13 and S.f.get("t", 0) == 5: G.main.event(klaus)
		"high": if S.ch == 11 and S.f.get("g", 0) == 0: G.main.event(letter)
		"top": if S.ch == 11 and S.f.get("g", 0) == 3: G.main.event(summit)
		"road":
			if S.ch == 10 and S.f.get("v", 0) == 0: G.main.event(func(): S.f.v = 1; await card("第五章　古木翁"); G.main.refresh(); await tell("v0")); return
			if S.ch == 4 and p.y < 700 and p.x > 700: G.main.event(kalu)
			elif S.ch == 5 and p.y < 215 and p.x > 380 and p.x < 700 and now > hint.get("rival", 0.0): hint.rival = now + 9; G.main.event(rival_ask)
		"mist": if S.ch >= 9 and S.f.get("lk", 0) == 0: G.main.event(arrive.bind(0))
		"canyon":
			if S.ch >= 9 and S.f.get("rk", 0) == 3 and scene == "": G.main.event(func(): S.f.rk = 4; await done(4)) # 在早上那段離開遊戲的話，從這裡接回來
			if S.ch >= 9 and S.f.get("rk", 0) == 0: G.main.event(arrive.bind(1))
		"moss":
			if S.ch != 6: return
			if not G.flag("c2"): G.main.event(func(): S.f.c2 = 1; Au.se("chapter"); await G.fader.to(true, "第二章　先聽，再說"); await G.wait(2.0); await G.fader.to(false))
			elif p.distance_to(Vector2(812, 480)) < 92 and now > hint.get("turtle", 0.0): hint.turtle = now + 7; G.main.event(turtle)
func card(t: String) -> void: Au.se("chapter"); await G.fader.to(true, t); await G.wait(2.0); await G.fader.to(false)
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
	G.busy += 1; var o: Dictionary = G.S.opt; G.S = G.fresh(); G.S.opt = o; hint = {}; scene = ""; Au.play("fog"); G.main.hud.visible = false; await G.fader.to(true, "五年前的秋天，北邊的裂谷裂開了一道口子。"); G.main.ttl.visible = false; Au.bell(); await G.wait(2.8)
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
	elif G.S.ch >= 11 and not G.flag("mk"): G.S.f.mk = 1; await tell("meihua5")
	else: await say("meihua", ["坐下。喝完才准說話。", "輸了？輸了也要吃飯啊。贏了就吃兩碗。", "你是不是又熬夜了？黑眼圈比毛球狸還黑。"].pick_random(), "smile")
	await rest(); await tell("meihua_2")
	if await choose(["整理隊伍和牧場" if G.S.ranch or G.S.party.size() > 5 else "看看鈴獸牧場", "再見"]) == 0: hush(); await G.pan.ranch()
func stall() -> void:
	if G.S.party: await G.pan.shop()
	else: await tell("world_1")
func baiyu() -> void: await tell("baiyu7" if G.S.ch >= 13 else "baiyu5" if G.S.ch >= 11 else "world_2" if G.S.ch == 2 else "world_3" if G.S.ch >= 6 else "world_4")
func deer() -> void:
	if G.S.ch == 3: await starter()
	else: await say("deer", "林道好玩嗎？……我沒有在擔心，我只是剛好醒著。" if G.S.ch >= 6 else "呼……嗯？我沒有睡，我在想事情。")
func chenghai() -> void:
	if G.S.ch >= 13 and not G.flag("ch7"): G.S.f.ch7 = 1; await tell("chenghai7"); return
	if G.S.ch >= 11 and not G.flag("ch5"): G.S.f.ch5 = 1; await tell("chenghai5"); return
	if G.S.ch == 3: await starter(); return
	if G.S.ch < 6: await tell("world_5"); return
	var n: int = G.spc(); await say("chenghai", "名冊上已經有 %d 個名字了！" % n, "smile"); await say("chenghai", "再多認識幾個！草叢裡的影子，每天都不太一樣。" if n < 8 else "我當年花了三年才寫到第八個。其中兩年是在找眼鏡。", "smile")
func jinglan() -> void:
	if G.S.ch == 11: await tell("jinglan5"); return
	await tell("world_6"); await say("jinglan", "隔壁那孩子好幾天沒經過了，是不是出遠門啦？……奇怪，我在擔心什麼。" if G.S.ch >= 6 else "剛剛有個穿藍大衣的孩子經過，手帕摺得比我還整齊。哪一家教的啊？", "calm")
	if not G.flag("tea"): G.S.f.tea = 1; await tell("world_7"); await give("potion", 3)
func hanky() -> void:
	await tell("hanky_0"); G.dlg.cg("hanky"); await tell("hanky_1"); G.dlg.cg(""); await tell("hanky_2"); hush()
	var a := find("aran"); var P: Actor = G.main.player; var v: float = G.main.map.person_height * 1.5; a.solid = 0; await a.walk_to([P.position + Vector2(62 if P.position.x < 470 else -62, 6)], v); P.face(a.position); a.face(P.position); await tell("hanky_3"); hush()
	await a.walk_to([Vector2(230, 400), Vector2(225, 320), Vector2(320, 250)], v); G.S.ch = 3; await G.fader.to(true); G.main.refresh(); await G.fader.to(false)
func starter() -> void:
	await tell("starter_0"); await tell("starter_2" if await choose(["去！", "……蚊子很多嗎？"]) == 0 else "starter_1"); await tell("starter_3"); hush(); var n := 0
	while true:
		var c := []; var nt := {1: "膽小，很細心", 4: "討厭別人插隊", 7: "看人吃苦瓜會哭"}
		for i in nt:
			var t := UI.types(i, true, 26); t.alignment = BoxContainer.ALIGNMENT_CENTER
			c.append(G.pan.key(UI.card(UI.col([UI.img(UI.mon(i), 190), G.pan.clabel(G.D[i].n, 32, UI.INK, UI.bold), t, G.pan.clabel(nt[i], 26, UI.MUTE)]), 8), i))
		n = await G.pan.ask("選一個夥伴", [G.pan.grid(c, 180, 3), G.pan.text("草剋水、水剋炎、炎剋草。三隻都能一路走到最後，選喜歡的就好。")], false, false, true)
		await say("hero", "%s！要不要跟我一起走？我有飯糰！" % G.D[n].n, "smile")
		if await choose(["就是%s了" % G.D[n].n, "再想一下"]) == 0: break
		hush()
	hush(); var m: Dictionary = G.make(n, 5, {"iv": 22, "bond": 12}); G.own(n); m.nick = await G.pan.ask_name(m, true); await tell("starter_4"); hush(); await G.hold.call_name("叫牠的名字\n「%s」" % G.nm(m)); G.S.party = [m]; Au.cry(n)
	await nar("【%s抬起頭，慢慢走過來，靠在你的腳邊。】" % G.nm(m)); await tell("starter_5"); await give("potion", 3); G.S.ch = 4; G.S.coin = 60; Au.se("got"); await nar("【%s成為了你的夥伴！】" % G.nm(m))
func quest() -> Array:
	for q in [[3, "q1"], [8, "q2"], [16, "q3"], [30, "q4"], [50, "q5"]]: if G.spc() >= q[0] and not G.flag(q[1]): return q
	return []
func kalu() -> void:
	if G.S.ch == 4:
		await tell("kalu_0"); await give("orb", 12); await tell("kalu_1"); hush(); await G.bat.start({"foe": [G.make(10, 3)], "tut": true}); G.S.ch = 5; await tell("kalu_2")
		for i in 5: G.main.spawn(true)
		return
	var q := quest()
	if q:
		G.S.f[q[1]] = 1; await say("kalu", "已經 %d 種了！？而且都不是屁股！這些給你，算是模特兒費。" % G.spc(), "smile")
		match q[0]:
			3: await give("orb", 8); await give("potion", 2)
			8: await give("orb", 10); await give("soup", 2)
			16: G.S.coin += 300; Au.se("got"); await tell("kalu_3")
			30: await give("orb", 20); await give("soup", 3)
			_: G.S.coin += 1000; Au.se("got"); await nar("【得到 1000 枚星幣。】")
		return
	for n in [3, 8, 16, 30, 50]: if G.spc() < n: await say("kalu", "湊到 %d 種鈴獸就來找我，有好東西！現在是 %d 種。噓，小聲一點，前面有一隻。" % [n, G.spc()], "smile"); return
	await say("kalu", "托你的福，我的屁股照片比例降到一成了！", "smile")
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
	if G.S.ch >= 13: await tell("xiaodi7")
	else: await say("xiaodi", "我在找最後一句！找到了第一個唱給你聽，還是五枚！" if G.S.ch >= 9 else "要聽歌嗎？今天特價，不收錢，拍手就好！", "smile")
	Au.play("flute"); hush(); await G.fader.to(true); G.heal_all(); await G.wait(3.0); await G.fader.to(false); await tell("xiaodi_4"); Au.play(G.main.map.bgm)
func linye() -> void:
	if G.S.ch >= 9: await say("linye", ["左邊的樹叢後面還有一條路。我上次去是三年前，走到一半就睡著了。", "你的夥伴吃飯了嗎？我？我忘了。", "……嗯？喔，你來了。我剛剛眼睛是睜開的，對吧？"].pick_random(), "smile"); await rest(); await tell("linye_0"); return
	if not G.flag("l1"): await tell("linye_1"); hush(); await G.wait(2.6); await tell("linye_2"); G.S.f.l1 = 1
	else: await tell("linye_3")
	if await choose(["開始試煉。", "我再準備一下。"]) == 1: await tell("linye_4"); return
	hush(); var r: String = await G.bat.start({"foe": [G.make(16, 11, {"iv": 16}), G.make(168, 12, {"iv": 16}), G.make(2, 14, {"iv": 16})], "tr": "林葉", "bgm": "trial"}); G.heal_all()
	if r != "win": await tell("linye_5"); return
	await tell("linye_6"); G.S.f.badge1 = 1; Au.se("got"); await tell("linye_7"); hush(); await G.fader.to(true, "黃昏"); await G.wait(.9); Au.play("story"); G.dlg.cg("two"); await G.fader.to(false); await tell("linye_8")
	var w := await choose(["先去琉璃湖。", "先去琥珀岩谷。"]); G.S.f.way = w; await say("hero", "橋斷了五年耶！再不去，真的有人要瘋了。我先去岩谷！" if w else "不認得自己的鈴獸……這個不能等。我先去湖邊！", "firm"); hush()
	await G.fader.to(true); G.dlg.cg(""); G.S.ch = 9; G.main.player.position = Vector2(700, 640); G.main.player.dir = 0; G.S.x = 700; G.S.y = 640; G.main.trail.clear(); G.main.refresh(); await G.fader.to(false); await G.main.ending(2); await depart(w)

# ---------- 第三章　不認得的水獺 ----------
func house() -> void: await tell("house0"); G.S.heal = ["mist", 470, 520]; await rest(); await tell("world_13")
func fisher() -> void:
	if G.S.f.get("lk", 0) >= 4: await tell("fisher2")
	elif G.flag("fi"): await tell("fisher1")
	else: await tell("fisher0"); G.S.f.fi = 1
func lake() -> void:
	var k: int = G.S.f.get("lk", 0)
	if scene == "altar":
		put("klaus", "walk/klaus", Callable(), {"id": "klaus", "r": 1.2}); put("xiaoli", "walk/xiaoli", Callable(), {"id": "xiaoli", "r": 1.08}); return
	if k != 3:
		put("jie", "npc/xiaojie", jie, {"r": .98, "solid": 14.0, "near": 74.0, "mark": k == 1}); put("otter", "mon/8", func(): await say("otter", "今天也是我贏。要不要跟他說我放水呢。" if k >= 4 else "這顆太圓。這顆太重。這顆……上次他說好看。"), {"r": .8, "solid": 14.0, "near": 50.0, "lb": "聽聽看"})
		if k >= 2: put("qing2", "npc/qinglan", qinglan, {"r": 1.12, "solid": 14.0, "mark": k == 2})
	if k >= 3:
		thing("cross", "渡水", 62, cross); thing("back", "渡水回岸邊", 58, back); thing("altar", "看石桌", 66, tell.bind("lake_note"))
		if k >= 4: chest("c21", "chest21", func(): await give("orb", 15)); thing("mirror", "看湖面", 50, mirror)
	chest("c19", "chest19", func(): await give("cure", 4)); chest("c20", "chest20", func(): await give("soup", 2))
func jie() -> void:
	if G.S.f.get("lk", 0) >= 4: await tell("jie_after"); return
	if G.S.f.lk >= 2: await say("jie", "……這顆是扁的。", "sad"); return
	G.dlg.pic("again"); await tell("jie0"); await tell("jie1" if await choose(["那你怎麼不回家？", "你在哭耶。"]) == 0 else "jie2"); await tell("jie3"); G.dlg.cg(""); hush()
	Au.play("flute"); G.S.f.lk = 2; await G.fader.to(true); G.main.refresh(); await G.fader.to(false); G.main.player.face(G.main.map.spot("qing2")); await tell("qing0"); Au.play(G.main.map.bgm); G.S.f.qi = 1; await fight_qing()
func qinglan() -> void:
	if G.S.f.lk >= 4: await tell("qing_after"); return
	await tell("qing_ask"); await fight_qing()
func fight_qing() -> void:
	if await choose(["開始試煉。", "我再準備一下。"]) == 1: await tell("qing_wait"); return
	hush(); var b := boost("lake"); var n := 20 + b; var r: String = await G.bat.start({"foe": [G.make(142, n - 3, {"iv": 14}), G.make(38, n - 2, {"iv": 14}), G.make(113, n, {"iv": 14})], "tr": "清瀾", "bgm": "trial", "mid": func(): await tell("otter_in"); hush(); await G.bat.join(G.make(8, n, {"iv": 10}), "豆子")}); G.heal_all()
	if r != "win": await tell("qing_lose"); return
	await tell("qing1"); G.S.f.badge2 = 1; Au.se("got"); await tell("qing2"); G.S.f.lk = 3; hush(); await G.fader.to(true, "晚上"); await G.wait(1.2); G.main.refresh(); await G.fader.to(false)
func ferry(sp: String, d: int) -> void:
	Au.se("t1"); await G.fader.to(true); var p: Vector2 = G.main.map.spot(sp); G.main.player.position = p; G.main.player.dir = d; G.S.x = p.x; G.S.y = p.y; G.main.trail.clear(); G.main.refresh(); await G.wait(.5); await G.fader.to(false)
func back() -> void: await ferry("cross", 2)
func cross() -> void:
	if G.S.f.lk != 3: await nar("【%s游在前面，回頭等你。】" % G.nm(G.S.party[0])); hush(); await ferry("back", 1); return
	if not G.S.party.any(func(m): return m.hp > 0): await say("hero", "（大家都累了。先去鎮上休息一下。）", "calm"); return
	scene = "altar"; await ferry("back", 1); Au.play("flute"); var P: Actor = G.main.player; var v: float = G.main.map.person_height * 1.5
	await P.walk_to([Vector2(832, 330), Vector2(842, 306)], v); P.face(G.main.map.spot("klaus")); await tell("night0"); hush()
	var a := Actor.new(); a.setup("walk/aran", G.main.map.person_height * 1.15, true); a.position = G.main.map.spot("back"); a.npc = true; G.main.ents.append(a); G.main.actors.add_child(a); Au.play("ruins"); await a.walk_to([Vector2(806, 352), Vector2(812, 330)], v * 1.5); a.face(G.main.map.spot("klaus"))
	await tell("night1"); await tell("night2"); hush(); var n := 20 + boost("lake")
	while true:
		var r: String = await G.bat.start({"foe": [G.make(58, n - 2), G.make(94, n - 2), G.make(232, n - 2), G.make(59, n)], "tr": "霧鐘團員", "ally": [G.make(5, n + 2, {"iv": 20}), "阿嵐的妖狐"]}); G.heal_all()
		if r == "win": break
		await tell("night_lose"); hush()
	Au.play(""); var k := find("klaus"); var x := find("xiaoli"); for e in [k, x]: e.solid = 0
	k.walk_to([Vector2(985, 262), Vector2(1010, 250)], v); create_tween().tween_property(k, "modulate:a", 0.0, 1.6); await G.wait(1.7); x.face(P.position); await tell("night3a"); hush(); Au.play("flute"); x.walk_to([Vector2(990, 262), Vector2(1010, 250)], v * .7); create_tween().tween_property(x, "modulate:a", 0.0, 1.8); await G.wait(1.6); await tell("night3b"); hush()
	await a.walk_to([Vector2(800, 350), Vector2(775, 372)], v); create_tween().tween_property(a, "modulate:a", 0.0, .5); await G.wait(.8)
	await G.fader.to(true); var q: Vector2 = G.main.map.spot("cross"); P.position = q; P.dir = 2; G.S.x = q.x; G.S.y = q.y; G.main.trail.clear(); scene = ""; G.S.f.lk = 4; await done(3)
func mirror() -> void:
	if G.flag("mir"): await nar("（倒影今天比較晚起，頭髮沒有梳。）"); return
	await nar("（倒影先笑了。）"); hush(); if not G.S.party.any(func(m): return m.hp > 0): return
	var r: String = await G.bat.start({"foe": [G.make(259, 24)]}); if r in ["win", "catch"]: G.S.f.mir = 1
	elif r == "lose": await G.bat.lost()
## 一章結束。兩邊都走完，就往第五章
func done(n: int) -> void:
	var both: bool = G.S.f.get("lk", 0) >= 4 and G.S.f.get("rk", 0) >= 4
	await G.fader.to(true); G.dlg.cg(""); G.main.refresh(); Au.play(G.main.map.bgm); await G.fader.to(false)
	if both: G.S.ch = 10; await tell("both"); hush()
	await G.main.ending(n)
	await G.story.wake()
	if both: return
	var w := next_stop(); await nar("【%s，還有人在等你。】" % STOP[w][1])
	if await choose(["出發去%s" % STOP[w][1], "先在這裡準備一下"]) == 0: hush(); await depart(w)
	else: await nar("【準備好了，敲一下鐘，選「%s」就能出發。】" % STOP[w][1])

# ---------- 第四章　第三座橋墩 ----------
func canyon() -> void:
	var k: int = G.S.f.get("rk", 0)
	if scene == "morning": put("table", "npc/tiechui", Callable(), {"r": 1.24}); put("fore", "npc/forewoman", Callable(), {"r": 1.12, "flip": true}); return
	if k == 2: put("edge", "npc/tiechui", bridge, {"id": "tie", "r": 1.24, "mark": scene == ""}); return
	put("fore", "npc/forewoman", fore, {"r": 1.12}); thing("tent", "喝水休息", 70, func(): await tell("tent"); G.S.heal = ["canyon", 1120, 250]; await rest(); await tell("world_13"))
	chest("c22", "chest22", func(): await give("orb", 10)); chest("c23", "chest23", func(): await give("cure", 3); await give("potion", 5)); iron(3)
func fore() -> void: await tell("fore2" if G.S.f.get("rk", 0) >= 4 else "fore1")
func tie() -> void:
	if G.S.f.rk >= 4:
		if irons() == 5 and not G.flag("br12"): await tell("tie_iron"); G.S.f.br12 = 1; G.S.coin += 800; Au.se("got"); await nar("【得到 800 枚星幣。】"); await give("orb", 15); await tell("tie_after")
		else: await tell("tie_done")
		return
	if not G.flag("ti"): await tell("tie0"); G.S.f.ti = 1
	else: await tell("tie_ask")
	if await choose(["開始試煉。", "我再準備一下。"]) == 1: await tell("tie_wait"); return
	hush(); var n := 20 + boost("forge"); var r: String = await G.bat.start({"foe": [G.make(26, n - 2, {"iv": 14}), G.make(34, n - 3, {"iv": 14}), G.make(35, n, {"iv": 14})], "tr": "赤鋼", "bgm": "trial"}); G.heal_all()
	if r != "win": await tell("tie_lose"); return
	await tell("tie1"); G.S.f.badge3 = 1; Au.se("got"); await tell("tie_q" if await choose(["第三座橋墩怎麼了？", "（先走了。肚子好脹。）"]) == 0 else "tie_go"); Au.play(""); await tell("tie2"); hush(); G.S.f.rk = 2; await G.fader.to(true); G.main.refresh(); await G.fader.to(false); Au.play(G.main.map.bgm)
func bridge() -> void:
	var P: Actor = G.main.player; var v: float = G.main.map.person_height * 1.4; var t := find("tie"); t.set_mark(""); t.solid = 0; Au.play("story")
	await P.walk_to([G.main.map.spot("hero")], v); P.face(t.position); G.dlg.pic("bridge"); await tell("bridge0"); G.dlg.cg(""); hush(); scene = "bridge"
	var a := Actor.new(); a.setup("walk/aran", G.main.map.person_height * 1.12, true); a.position = G.main.map.spot("aran_far"); a.npc = true; var f := Actor.new(); f.setup("mon/5", G.main.map.person_height * .8); f.position = a.position + Vector2(24, -14); f.npc = true
	for e in [a, f]: G.main.ents.append(e); G.main.actors.add_child(e)
	P.face(a.position); f.walk_to([G.main.map.spot("aran_near") + Vector2(34, -20)], v); await a.walk_to([Vector2(955, 285), G.main.map.spot("aran_near")], v); await tell("bridge1a"); G.dlg.pic("ayue"); await tell("bridge1b"); G.dlg.cg(""); hush()
	f.walk_to([Vector2(985, 285), Vector2(1080, 290), Vector2(1140, 370)], v); await a.walk_to([Vector2(960, 280), Vector2(1060, 280), Vector2(1130, 350)], v)
	await G.fader.to(true, "隔天早上"); await G.wait(1.4); scene = "morning"; P.position = Vector2(1090, 275); P.dir = 2; G.main.refresh(); await G.fader.to(false); await tell("morning"); hush()
	await G.fader.to(true); scene = "leave"; G.S.f.rk = 3; G.main.refresh(); P.position = Vector2(1150, 330); P.dir = 0; a = Actor.new(); a.setup("walk/aran", G.main.map.person_height * 1.12, true); a.npc = true; a.position = Vector2(1180, 372); G.main.ents.append(a); G.main.actors.add_child(a); a.face(P.position); await G.fader.to(false)
	await tell("leave"); hush(); await a.walk_to([Vector2(1140, 300), Vector2(1140, 245), Vector2(1215, 190), Vector2(1262, 140)], v * 1.3); scene = ""; G.S.f.rk = 4; await done(4)

# ---------- 第五章　古木翁 ----------
func helper(img: String, p: Vector2, r: float, sheet := false) -> Actor:
	var a := Actor.new(); a.setup(img, G.main.map.person_height * r, sheet); a.position = p; a.npc = true; G.main.ents.append(a); G.main.actors.add_child(a); return a
func lost(i: int) -> void:
	if not G.S.party.any(func(m): return m.hp > 0): await say("hero", "（大家都累了。先休息一下。）"); return
	hush(); var r: String = await G.bat.start({"foe": [G.make([244, 139, 228][i], 22 + i)], "nc": true, "bgm": "rival"})
	if r == "lose": await G.bat.lost(); return
	if r != "win": return
	await tell("lost_win"); hush(); await G.hold.call_name("喊牠的名字\n「%s」" % G.D[[244, 139, 228][i]].n); Au.se("got"); await tell("lost_name"); G.S.f["ls%d" % i] = 1; G.see([244, 139, 228][i])
	if range(3).all(func(k): return G.flag("ls%d" % k)): G.S.f.v = 2; await tell("lost_all")
func gate() -> void:
	put("deer", "mon/286", Callable(), {"id": "deer", "r": 2.5, "solid": 60.0})
	if scene == "farewell": put("baiyu", "npc/baiyu", Callable(), {"r": 1.08}); put("chenghai", "npc/chenghai", Callable(), {"r": 1.22})
func siege() -> void:
	var M = G.main; var P: Actor = M.player; var v: float = M.map.person_height * 1.7
	await P.walk_to([Vector2(800, 340), Vector2(760, 440), M.map.spot("hero")], v); P.face(M.map.spot("deer")); await tell("g0"); hush()
	var f := helper("mon/5", Vector2(400, 230), .8); var a := helper("walk/aran", Vector2(380, 235), 1.12, true); f.walk_to([Vector2(505, 330), M.map.spot("fox")], v); await a.walk_to([Vector2(500, 325), M.map.spot("aran")], v); a.face(M.map.spot("deer")); await tell("g1"); hush()
	var W := [[G.make(22, 24), G.make(244, 24)], [G.make(228, 25), G.make(23, 25), G.make(139, 25)], [G.make(284, 26), G.make(245, 27)]]; var turn := [0]
	var tick := func():
		var k: float = maxf(.04, .26 - .025 * turn[0]); turn[0] += 1; var m: Dictionary = G.bat.B.me
		if m.hp < G.mx(m): m.hp = mini(G.mx(m), m.hp + maxi(1, int(G.mx(m) * k))); Au.se("heal"); G.bat.cards(); await G.bat.msg("古木翁的光落在%s身上。" % G.nm(m) if k > .1 else "古木翁的光，越來越弱了。", .7)
	G.heal_all()
	for i in 3:
		while true:
			var r: String = await G.bat.start({"foe": W[i], "tr": "灰霧", "bgm": "siege", "ally": [G.make(5, 28, {"iv": 20}), "阿嵐的妖狐"], "tick": tick})
			if r == "win": break
			G.heal_all(); for m in W[i]: G.heal(m)
			await tell("w_lose"); hush()
		if i < 2: await tell(["w1", "w2"][i]); hush()
	Au.play("story"); await G.fader.to(true, "霧，退到村外了。"); await G.wait(1.6); scene = "farewell"; M.refresh(); a = helper("walk/aran", Vector2(520, 500), 1.12, true); a.dir = 3; helper("mon/5", Vector2(468, 512), .8); P.position = Vector2(570, 520); P.dir = 3; await G.fader.to(false)
	await tell("f0"); if await choose(["為什麼不告訴我？", "（什麼都不說）"]) == 0: await tell("f_ask")
	await tell("f1"); hush(); await G.fader.to(true); G.dlg.pic("brow"); await G.fader.to(false); await tell("f2"); Au.bell(.6); await tell("f3"); hush()
	G.S.f.v = 3; await memory(); await evening()
## 回憶：再走一次大霧夜，這次看得見爸媽的臉
func memory() -> void:
	var M = G.main; await G.fader.to(true, "想起來"); G.dlg.cg(""); await G.wait(1.6); M.hud.visible = false; scene = "memory"; M.set_map("fog", Vector2(640, 330), 0); Au.play("fog"); var P: Actor = M.player
	var m := helper("npc/suqing", P.position + Vector2(46, 8), 1.55); var d := helper("npc/luyuan", P.position + Vector2(-46, 6), 1.65); Au.bell(.8); await G.fader.to(false); await tell("m0"); hush()
	await G.fader.to(true); for e in [m, d]: e.visible = false
	await G.fader.to(false); Au.bell(.7); await P.walk_to([P.position + Vector2(-20, 120), P.position + Vector2(-50, 220)], M.map.person_height * 1.1); Au.bell(.5); await P.walk_to([P.position + Vector2(-30, 90)], M.map.person_height)
	await G.fader.to(true); G.dlg.pic("tower"); await G.fader.to(false); Au.bell(.3); await tell("m1"); hush(); await G.wait(1.0)
func evening() -> void:
	var M = G.main; await G.fader.to(true, "傍晚"); G.dlg.cg(""); await G.wait(1.4); scene = "mourn"; G.S.ch = 11; M.dusk = true; M.set_map("plaza", Vector2(640, 440), 0); M.hud.visible = true; M.hud.modulate.a = 0; var b := helper("npc/baiyu", Vector2(600, 428), 1.08); Au.play("flute"); await G.fader.to(false)
	await tell("r0"); var L := [["古木翁", "r_a"], ["陸遠", "r_b"], ["蘇晴", "r_c"]]
	while L: var i := 0 if L.size() == 1 else await choose(L.map(func(x): return x[0])); hush(); await G.hold.call_name("唸他的名字\n「%s」" % L[i][0]); Au.bell(.7); await tell(L[i][1]); L.remove_at(i)
	await tell("r1"); hush(); await G.fader.to(true, "夜裡"); await G.wait(1.2); M.dusk = false; M.tintc.color = Color(.52, .6, .92); M.player.position = Vector2(1085, 536); M.player.dir = 0; b.position = Vector2(1140, 536); await G.fader.to(false); await tell("r2"); Au.se("got"); hush()
	G.S.f.v = 4; G.S.f.seed = 1; await G.fader.to(true, "第二天早上"); await G.wait(1.2); scene = ""; M.set_map("plaza", Vector2(1000, 535), 0); G.S.heal = ["plaza", 1040, 545]; G.heal_all(); await G.fader.to(false); await M.ending(5)

# ---------- 第六章　沒有關的窗 ----------
func high() -> void:
	var k: int = G.S.f.get("g", 0)
	if k == 0 or k == 1: put("leisha", "npc/leisha", func(): await tell("leisha1"), {"id": "leisha", "r": 1.14})
	elif scene != "storm": put("leisha2", "npc/leisha", trial_leisha, {"r": 1.14, "mark": k == 2})
	else: put("leisha2", "npc/leisha", Callable(), {"r": 1.14})
	thing("sign", "看路標", 56, tell.bind("sign6"))
	if scene == "storm": return
	chest("c26", "chest26", func(): await give("orb", 15)); chest("c27", "chest27", func(): await give("soup", 3)); chest("c28", "chest28", func(): await give("potion", 10))
func letter() -> void:
	G.S.f.g = 1; await card("第六章　沒有關的窗"); var P: Actor = G.main.player; var v: float = G.main.map.person_height * 1.6; var l := find("leisha"); var q := l.position; l.solid = 0; l.position = Vector2(q.x + 60, q.y - 260); var b := helper("mon/53", l.position + Vector2(0, 4), 1.5); Au.cry(53)
	b.walk_to([q + Vector2(46, -8)], v * 2); await l.walk_to([q], v * 2); await P.walk_to([Vector2(150, 690)], v); P.face(q); await tell("h0"); await tell("leisha1")
func gear() -> void:
	var k: int = G.S.f.get("g", 0)
	put("twins", "npc/twins", twins, {"r": 1.12, "solid": 34.0, "near": 92.0, "mark": k == 1}); put("baker", "npc/baker", baker, {"r": 1.12, "lb": "吃麵包"}); thing("fount", "看時鐘", 56, tell.bind("fount")); thing("wire", "看電線", 44, tell.bind("wire"))
	chest("c29", "chest29", func(): await give("orb", 12)); chest("c30", "chest30", func(): await give("cure", 5)); chest("c31", "chest31", func(): G.S.coin += 400; Au.se("got"); await nar("【得到 400 枚星幣。】"))
func baker() -> void: await tell("baker0"); G.S.heal = ["gear", 560, 380]; await rest(); await tell("world_13")
func twins() -> void:
	var k: int = G.S.f.get("g", 0)
	if k >= 2: await tell("feng2" if k == 3 else "t2"); return
	if not G.flag("tw"): await tell("t0"); G.S.f.tw = 1
	else: await tell("t_ask")
	if await choose(["開始試煉。", "我再準備一下。"]) == 1: await tell("t_wait"); return
	hush(); var r: String = await G.bat.start({"foe": [G.make(32, 26, {"iv": 14}), G.make(201, 27, {"iv": 14}), G.make(273, 27, {"iv": 14}), G.make(146, 28, {"iv": 14})], "tr": "小風＆小輪", "bgm": "trial"}); G.heal_all()
	if r != "win": await tell("t_lose"); return
	G.S.f.badge4 = 1; Au.se("got"); await tell("t1"); G.S.f.g = 2
func trial_leisha() -> void:
	var k: int = G.S.f.get("g", 0)
	if k > 2: await say("leisha", "送到了沒？還沒？沒關係，我那個爺爺也是第二十六次才開門的。" if k == 3 else "聽說送到了！恭喜，你可以正式領制服了！", "smile"); return
	if not G.flag("run"):
		await tell("s0"); if await choose(["開始送信。", "我再準備一下。"]) == 1: return
		hush(); await run_storm(); return
	await fight_leisha()
func run_storm() -> void:
	var M = G.main; var n := 0
	while true:
		await G.fader.to(true); scene = "storm"; M.set_map("high", M.map.spot("storm"), 3); for w in M.wild: w.queue_free()
		M.wild.clear(); M.map.max_wild = 0; Au.play("storm"); await G.fader.to(false); G.toast("避開地上的黃圈，跑到山丘上的風車！")
		var s := Storm.new(); s.goal = M.map.spot("goal"); s.easy = mini(n, 3); M.add_child(s); var b := G.busy; G.busy = 0; var ok: bool = await s.over; G.busy = b; s.queue_free(); n += 1; M.map.max_wild = 6
		if ok: break
		await tell("s_lose")
		if await choose(["再送一次。", "先休息一下。"]) == 1: hush(); await G.fader.to(true); scene = ""; M.refresh(); Au.play(M.map.bgm); await G.fader.to(false); return
		hush()
	scene = ""; G.S.f.run = 1; M.refresh(); Au.play(M.map.bgm); await fight_leisha()
func fight_leisha() -> void:
	await tell("s1"); hush(); var r: String = await G.bat.start({"foe": [G.make(222, 28, {"iv": 14}), G.make(195, 28, {"iv": 14}), G.make(161, 29, {"iv": 14}), G.make(53, 30, {"iv": 14})], "tr": "雷莎", "bgm": "trial"}); G.heal_all()
	if r != "win": await tell("s_lose2"); return
	G.S.f.badge5 = 1; Au.se("got"); await tell("s2"); G.S.f.letter = 1; G.S.f.g = 3
func summit() -> void:
	var M = G.main; var P: Actor = M.player; var v: float = M.map.person_height * 1.6; var a := helper("walk/aran", M.map.spot("aran"), 1.12, true); var f := helper("mon/5", M.map.spot("fox"), .85); f.modulate = Color(1.25, .7, .7)
	await P.walk_to([Vector2(300, 590), Vector2(420, 480), Vector2(530, 420), M.map.spot("hero")], v * 1.3); P.face(a.position); a.face(P.position); await tell("a0"); hush()
	while true:
		var hinted := [false]; var r: String = await G.bat.start({"foe": [G.make(11, 29, {"iv": 14}), G.make(86, 29, {"iv": 14}), G.make(95, 30, {"iv": 14}), G.make(233, 30, {"iv": 14}), G.make(59, 31, {"iv": 14}), G.make(5, 33, {"iv": 16})], "tr": "阿嵐", "bgm": "storm", "core": 5, "tick": func(): if G.bat.B.foe.no == 5 and not hinted[0]: hinted[0] = true; await tell("a_hint"); hush()}); G.heal_all()
		if r == "win": break
		await tell("a_lose"); if await choose(["再試一次。", "先退下去休息。"]) == 1: hush(); await M.go("gear", Vector2(905, 278), 0); return
		hush()
	Au.play("story"); await tell("a1"); hush(); await a.walk_to([f.position + Vector2(-34, 6)], v); G.dlg.pic("foxhand"); await tell("a2"); hush()
	await G.fader.to(true, "雨停了"); G.dlg.cg(""); await G.wait(1.4); f.modulate = Color.WHITE; a.position = M.map.spot("wall") + Vector2(70, 0); a.dir = 0; f.position = M.map.spot("wall") + Vector2(34, 10); P.position = M.map.spot("wall"); P.dir = 0; await G.fader.to(false)
	await tell("n0"); hush(); await G.fader.to(true); G.dlg.pic("window"); await G.fader.to(false); await tell("n1"); hush(); await G.fader.to(true); G.dlg.cg(""); await G.fader.to(false); await tell("n2")
	if await choose(["（把信拿出來）", "（先安靜坐一下）"]) == 1: hush(); await G.fader.to(true); await G.wait(1.5); await G.fader.to(false); await tell("n_sit")
	await tell("n3"); hush(); f.walk_to([Vector2(540, 420), Vector2(430, 480), Vector2(280, 600)], v); await a.walk_to([Vector2(545, 415), Vector2(425, 482), Vector2(270, 595)], v); create_tween().tween_property(a, "modulate:a", 0.0, .4); create_tween().tween_property(f, "modulate:a", 0.0, .4); await G.wait(.6)
	G.S.f.g = 4; G.S.ch = 12; M.refresh(); Au.play(M.map.bgm); await M.ending(6)

# ---------- 第七章　被刮掉的名字 ----------
func able() -> bool: return G.S.party.any(func(m): return m.hp > 0)
func hot(k: String, h: Array) -> void:
	await tell(k); G.S.heal = h; await rest(); await tell("world_13")
	if skit() >= 0 and await choose(["聊聊天", "繼續走"]) == 0: hush(); await chat()
func coins(n: int) -> void: G.S.coin += n; Au.se("got"); await nar("【得到 %d 枚星幣。】" % n)
func snow() -> void:
	thing("sign7", "看路標", 56, tell.bind("sign7")); thing("church", "看大門", 56, tell.bind("churchdoor")); thing("spring", "泡溫泉", 62, func(): await hot("spring", ["snow", 870, 224]))
	chest("c33", "chest33", func(): await give("orb", 15)); chest("c34", "chest34", func(): await give("cure", 5)); chest("c35", "chest35", func(): await give("soup", 4))
	for i in 2: if not G.flag("ib%d" % i): thing("ice%d" % i, "破冰" if G.flag("badge6") else "看冰塊", 100, icy.bind(i))
func icy(i: int) -> void:
	if not G.flag("badge6"): await tell("icewall"); return
	G.S.f["ib%d" % i] = 1; Au.se("t9"); await tell("icebreak"); if i: await give("orb", 30)
	else: await coins(1200)
func inn() -> void:
	thing("lamp", "看油燈", 40, tell.bind("lamp")); thing("bench", "看腳印", 50, tell.bind("bench")); chest("c36", "chest36", func(): await give("potion", 10)); chest("c37", "chest37", func(): await give("orb", 15))
	put("wen", "npc/wen", wen if scene == "" else Callable(), {"id": "wen", "r": 1.1, "solid": 16.0, "mark": G.S.ch == 12 and G.S.f.get("h", 0) == 1})
func wen() -> void:
	if G.S.ch == 12 and G.S.f.get("h", 0) <= 1: await tell("w0"); G.S.f.h = 2
	else: await tell("wen1" if G.S.ch == 12 else ["wen2", "wen3"].pick_random())
	await hot("soup_rest", ["inn", 600, 452])
	if await choose(["整理隊伍和牧場", "再見"]) == 0: hush(); await G.pan.ranch()
func ice() -> void:
	put("xueyin", "npc/xueyin", xueyin, {"id": "xueyin", "r": 1.12, "mark": G.S.ch == 12 and G.S.f.get("h", 0) in [2, 3]}); thing("mural", "看壁畫", 52, tell.bind("mural7"))
	chest("c38", "chest38", func(): await give("soup", 4)); chest("c39", "chest39", func(): await give("orb", 20))
func xueyin() -> void:
	if G.S.ch >= 13: await tell("xy_after"); return
	if G.S.f.get("h", 0) == 2:
		Au.play("story"); await tell("x0"); hush(); await G.fader.to(true); G.dlg.pic("mural2"); await G.fader.to(false); await tell("x1"); hush(); await G.fader.to(true); G.dlg.cg(""); await G.fader.to(false)
		await tell("x_ask" if await choose(["名字是誰刮掉的？", "（等她自己說）"]) == 0 else "x_wait"); await tell("x2"); await tell("x_why" if await choose(["為什麼現在肯說了？", "妳為什麼不寄！"]) == 0 else "x_tell"); await tell("x3"); G.S.f.h = 3; Au.play(G.main.map.bgm)
	else: await tell("xy_ask")
	if await choose(["開始試煉。", "我再準備一下。"]) == 1: await tell("xy_wait"); return
	hush(); if not able(): await say("hero", "（大家都累了。先回旅館休息。）"); return
	var r: String = await G.bat.start({"foe": [G.make(29, 33, {"iv": 14}), G.make(149, 34, {"iv": 14}), G.make(164, 34, {"iv": 14}), G.make(30, 36, {"iv": 14})], "tr": "雪音", "bgm": "trial"}); G.heal_all()
	if r != "win": await tell("xy_lose"); return
	G.S.f.badge6 = 1; Au.se("got"); await tell("x4"); hush(); await song()
## 小笛帶來最後一句，小璃在門口接住了旋律
func song() -> void:
	var M = G.main; var P: Actor = M.player; var v: float = M.map.person_height * 1.7; var y := find("xueyin"); y.set_mark(""); Au.play("")
	var d := helper("npc/xiaodi", Vector2(690, 440), 1.0); await d.walk_to([Vector2(740, 400), Vector2(790, 345)], v); P.face(d.position); Au.play("flute"); await tell("x5"); hush()
	var x := helper("walk/xiaoli", Vector2(640, 500), 1.08, true); x.modulate.a = 0; create_tween().tween_property(x, "modulate:a", 1.0, .8); await x.walk_to([Vector2(700, 440), Vector2(752, 378)], v * .6); x.face(y.position); P.face(x.position); Au.bell(.9); M.tintc.color = Color(1.25, 1.2, 1.05); create_tween().tween_property(M.tintc, "color", Color.WHITE, 2.5)
	await tell("x6"); await tell("x7"); G.S.f.h = 4; await soup()
func soup() -> void:
	var M = G.main; hush(); await G.fader.to(true); scene = "soup"; M.set_map("inn", M.map.spot("hero") if G.S.map == "inn" else Vector2(600, 452), 2); var x := helper("walk/xiaoli", Vector2(604, 474), 1.08, true); x.dir = 2; M.player.position = Vector2(652, 474); M.player.dir = 2; Au.play("inn"); await G.fader.to(false); await tell("so0"); hush()
	await G.fader.to(true); G.dlg.pic("soup"); await G.fader.to(false); await tell("so1"); hush(); await G.fader.to(true, "夜裡"); G.dlg.cg(""); await G.wait(1.2); scene = "night"; M.refresh(); find("wen").visible = false
	x = helper("walk/xiaoli", Vector2(712, 462), 1.08, true); x.dir = 2; M.player.position = Vector2(666, 462); M.player.dir = 3; Au.play("flute"); await G.fader.to(false); await tell("so2"); Au.se("got"); hush()
	await G.fader.to(true, "第二天早上"); await G.wait(1.0); scene = ""; G.S.ch = 13; M.set_map("inn", Vector2(620, 462), 0); G.S.heal = ["inn", 600, 452]; G.heal_all(); await G.fader.to(false); await M.ending(7)

# ---------- 第八章　倒敲的鐘 ----------
func rift() -> void:
	var t: int = G.S.f.get("t", 0); put("wuye", "npc/wuye", wuye if t else Callable(), {"id": "wuye", "r": 1.18, "solid": 16.0, "mark": t == 1})
	if G.S.ch == 14: put("grave", "walk/klaus", tell.bind("kl_after"), {"r": 1.2})
	else: thing("grave", "看石碑", 56, tell.bind("grave"))
	if t < 2: return
	thing("camp", "休息", 70, func(): await hot("riftcamp", ["rift", 480, 412]))
	chest("c40", "chest40", func(): await give("orb", 20)); chest("c41", "chest41", func(): await give("soup", 5)); chest("c42", "chest42", func(): await coins(800))
func rift_in() -> void:
	var M = G.main; var P: Actor = M.player; var v: float = M.map.person_height * 1.5; G.S.f.t = 1; await card("第八章　倒敲的鐘"); M.refresh(); for p in M.pals: p.visible = false
	var x := helper("walk/xiaoli", Vector2(30, 726), 1.08, true); await P.walk_to([Vector2(100, 722)], v); x.position = Vector2(56, 716); x.dir = 3; var f := helper("mon/5", Vector2(8, 700), .8); var a := helper("walk/aran", Vector2(4, 706), 1.12, true); f.walk_to([Vector2(120, 692)], v); await a.walk_to([Vector2(82, 698)], v); a.face(P.position); P.face(a.position); await tell("r8in")
	P.dir = 3; a.dir = 3; x.dir = 3; await tell("q0"); await ask_wuye()
func wuye() -> void:
	var t: int = G.S.f.get("t", 0)
	if t == 1: await tell("q_ask"); await ask_wuye()
	else: await tell("q_after2" if G.S.ch >= 14 else "q_after")
func ask_wuye() -> void:
	if await choose(["開始試煉。", "我再準備一下。"]) == 1: await tell("q_wait"); return
	hush(); if not able(): await say("hero", "（大家都累了。先休息一下。）"); return
	var r: String = await G.bat.start({"foe": [G.make(181, 34, {"iv": 14}), G.make(95, 34, {"iv": 14}), G.make(59, 35, {"iv": 14}), G.make(96, 36, {"iv": 14})], "tr": "霧夜", "bgm": "trial"}); G.heal_all()
	if r != "win": await tell("q_lose"); return
	G.S.f.badge7 = 1; Au.se("got"); await tell("q1"); hush(); var c := G.main.tintc as CanvasModulate; G.S.f.t = 2; G.S.heal = ["rift", 480, 412]; Au.bell(.6); create_tween().tween_property(c, "color", Color.WHITE, 1.8); await G.wait(1.9); await tell("q2")
func tower1() -> void:
	var t: int = G.S.f.get("t", 0); thing("door", "進去", 46, func(): await tell("t_door"); hush(); await ferry("out", 3)); thing("out", "出去", 34, ferry.bind("door", 0))
	put("moer", "npc/moer", moer if scene == "" else Callable(), {"id": "moer", "r": 1.12, "solid": 14.0, "near": 62.0, "mark": t in [2, 3] and G.S.ch == 13}); thing("stairs", "上樓", 44, climb)
	chest("c43", "chest43", func(): await give("orb", 20)); chest("c44", "chest44", func(): await give("potion", 12))
	thing("desk", "看名冊", 30, tell.bind("desk"))
## 第一隻夥伴（編號最小的那隻）
func first() -> Dictionary: return (G.S.party + G.S.ranch).reduce(func(a, m): return m if a == null or m.id < a.id else a)
func moer() -> void:
	var t: int = G.S.f.get("t", 0)
	if t >= 4: await tell("m_after"); return
	if t == 2:
		var M = G.main; await tell("j0"); hush(); if await choose(["翻開日誌", "先深呼吸一下"]) == 1: hush(); await G.wait(1.4)
		Au.play("tower"); await G.fader.to(true); G.dlg.pic("tower"); await G.fader.to(false); await G.wait(.6)
		for l in G.TEXT.j_pages: Au.se("tap", .7); await nar(l[1])
		hush(); await G.fader.to(true); G.dlg.cg(""); for p in M.pals: p.visible = false
		M.player.position = M.map.spot("hero") + Vector2(6, -6); M.player.dir = 0; var a := helper("walk/aran", M.map.spot("hero") + Vector2(-30, -10), 1.12, true); a.dir = 3; var f := helper("mon/%d" % first().no, M.map.spot("hero") + Vector2(-6, 10), .6); f.visible = false; Au.play(""); await G.wait(.8); await G.fader.to(false)
		var L: Array = G.TEXT.j1; for i in 3: await say(L[i][0], L[i][1], L[i][2] if L[i].size() > 2 else "calm")
		f.visible = true; Au.cry(first().no); await nar(L[3][1]); Au.play("flute"); await tell("j2"); await tell("j3"); G.S.f.t = 3; Au.play(M.map.bgm)
	else: await tell("m_ask")
	if await choose(["開始試煉。", "我再準備一下。"]) == 1: await tell("m_wait"); return
	hush(); if not able(): await say("hero", "（大家都累了。先休息一下。）"); return
	var r: String = await G.bat.start({"foe": [G.make(41, 36, {"iv": 14}), G.make(119, 36, {"iv": 14}), G.make(285, 37, {"iv": 14}), G.make(42, 38, {"iv": 14})], "tr": "莫爾", "bgm": "trial"}); G.heal_all()
	if r != "win": await tell("m_lose"); return
	G.S.f.badge8 = 1; Au.se("got"); await tell("mo1"); G.S.f.t = 4
func climb() -> void:
	var t: int = G.S.f.get("t", 0)
	if t < 4: await tell("m_stair"); return
	if t == 4:
		await tell("e0"); hush(); Au.play("story"); await G.fader.to(true); G.dlg.pic("letter"); await G.fader.to(false); await tell("e1"); await tell("e2"); hush(); await G.fader.to(true); G.dlg.cg(""); await G.wait(1.0); await G.fader.to(false); await tell("e3"); G.S.f.t = 5
	hush(); await G.main.go("tower2", Vector2(706, 696), 1)
func tower2() -> void:
	if G.S.ch == 13: put("klaus", "walk/klaus", Callable(), {"id": "klaus", "r": 1.2, "dir": 1}); return
	if G.S.ch == 14: thing("anya", "看看安雅", 60, tell.bind("anya_sleep"))
	thing("rope", "看鐘繩", 56, tell.bind("rope")); chest("c45", "chest45", func(): await give("orb", 25))
func klaus() -> void:
	var M = G.main; var P: Actor = M.player; var v: float = M.map.person_height * 1.6; var k := find("klaus"); k.solid = 0; for p in M.pals: p.visible = false
	var H: Vector2 = M.map.spot("hero"); var a := helper("walk/aran", Vector2(690, 730), 1.12, true); var x := helper("walk/xiaoli", Vector2(724, 734), 1.08, true); var y := helper("mon/5", Vector2(708, 742), .8)
	a.walk_to([Vector2(660, 600), Vector2(600, 520), M.map.spot("aran")], v); x.walk_to([Vector2(690, 600), Vector2(700, 480), M.map.spot("xiaoli")], v); y.walk_to([Vector2(660, 600), M.map.spot("yan")], v); await P.walk_to([Vector2(665, 590), Vector2(650, 480), H], v)
	for q in [P, a, x]: q.face(k.position)
	await tell("k0"); hush(); var o := helper("npc/moer", Vector2(690, 720), 1.12); await o.walk_to([Vector2(650, 590), M.map.spot("moer")], v * .9); k.face(P.position); await tell("k1"); hush(); Au.bell(.5)
	await a.walk_to([Vector2(720, 390), Vector2(800, 372), Vector2(850, 330)], v * .8); a.dir = 3; Au.play("tower"); await tell("k2"); hush(); await a.walk_to([Vector2(800, 372), Vector2(720, 392), M.map.spot("aran")], v); a.face(k.position); await tell("k_hold"); hush()
	while true:
		var r: String = await G.bat.start({"foe": [G.make(245, 37, {"iv": 14}), G.make(199, 37, {"iv": 14}), G.make(138, 38, {"iv": 14}), G.make(156, 38, {"iv": 14}), G.make(120, 39, {"iv": 14}), G.make(57, 41, {"iv": 16})], "tr": "克勞斯", "bgm": "siege", "ally": [G.make(6, 41, {"iv": 20}), "阿嵐的小焰"]}); G.heal_all()
		if r == "win": break
		await tell("k_lose"); if await choose(["再試一次。", "先退下去休息。"]) == 1: hush(); await M.go("tower1", Vector2(898, 335), 0); return
		hush()
	Au.play(""); k.walk_to([Vector2(846, 326)], v * 1.4); await G.wait(.5); x.face(k.position); Au.play("flute"); await tell("k3"); hush(); await G.fader.to(true); G.dlg.pic("anya"); await G.fader.to(false); await tell("k4"); hush(); await G.fader.to(true); G.dlg.cg("")
	k.position = Vector2(446, 268); k.dir = 2; x.position = Vector2(486, 300); x.dir = 2; P.position = Vector2(512, 330); P.dir = 2; a.position = Vector2(544, 360); a.dir = 2; y.position = Vector2(570, 392); await G.fader.to(false); await tell("k5"); hush()
	Au.play("storm"); await G.fader.to(true); k.position = H + Vector2(60, -10); k.dir = 2; P.position = H + Vector2(-14, 6); P.dir = 3; x.position = H + Vector2(-56, 16); x.dir = 3; a.position = H + Vector2(-92, 30); a.dir = 3; y.position = H + Vector2(-120, 50); await G.fader.to(false)
	var u := helper("npc/wuye", Vector2(700, 710), 1.18); u.walk_to([Vector2(690, 600), Vector2(740, 470)], v * 1.2); await tell("k6"); Au.play("story"); await tell("k7"); hush()
	await G.fader.to(true); G.S.f.t = 6; G.S.ch = 14; M.refresh(); Au.play(M.map.bgm); await G.fader.to(false); await M.ending(8)
