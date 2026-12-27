extends Control
## 選單、隊伍、名冊、背包、牧場、商店、設定。每個畫面回傳使用者按了什麼。
signal picked(k: Variant)
var DEX := []
var win := PanelContainer.new(); var head: Label; var bx: Button; var bb: Button; var sc := ScrollContainer.new(); var body := VBoxContainer.new()
var small := false

func _ready() -> void:
	for k in G.D: DEX.append(k)
	DEX.sort()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); visible = false
	var dim := ColorRect.new(); dim.color = Color(UI.DEEP, .72); dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(dim)
	win.add_theme_stylebox_override("panel", UI.nine("ui/panel", [48, 48, 48, 48], [40, 36, 34, 34])); add_child(win)
	head = UI.lab("", 44, UI.TEAL, false, UI.kai); head.size_flags_horizontal = SIZE_EXPAND_FILL; head.clip_text = true
	bb = UI.btn("返回", false, 80); bx = UI.btn("關閉", true, 80); bb.pressed.connect(func(): pick("b")); bx.pressed.connect(func(): pick("x"))
	var ln := ColorRect.new(); ln.color = UI.LINE; ln.custom_minimum_size.y = 3
	sc.size_flags_vertical = SIZE_EXPAND_FILL; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.scroll_deadzone = 14
	body.size_flags_horizontal = SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 14)
	var mg := MarginContainer.new(); mg.size_flags_horizontal = SIZE_EXPAND_FILL; mg.add_theme_constant_override("margin_right", 10); mg.add_theme_constant_override("margin_left", 6); mg.add_theme_constant_override("margin_top", 6); mg.add_theme_constant_override("margin_bottom", 10); mg.mouse_filter = MOUSE_FILTER_PASS; body.mouse_filter = MOUSE_FILTER_PASS
	mg.add_child(body); sc.add_child(mg)
	win.add_child(UI.col([UI.row([head, bb, bx], 12), ln, sc], 12))
func _process(_d: float) -> void:
	if not visible: return
	var w := minf(size.x - 16, 1400); var h := minf(size.y - 16 - G.main.safe_bottom, 1260)
	if small: h = minf(h, win.get_combined_minimum_size().y + body.get_combined_minimum_size().y + 20)
	win.size = Vector2(w, h); win.position = Vector2((size.x - w) / 2, (size.y - G.main.safe_bottom - h) / 2)
func pick(k: Variant) -> void: Au.se("tap"); picked.emit(k)
func bw() -> float: return minf(size.x - 16, 1400) - 100
func ask(title: String, items: Array, x := true, back := false, compact := false) -> Variant:
	G.busy += 1; var keep: int = sc.scroll_vertical if visible and head.text == title else 0
	for c in body.get_children(): body.remove_child(c); c.queue_free()
	for i in items: body.add_child(i)
	head.text = title; bx.visible = x; bb.visible = back; small = compact; visible = true; _process(0); sc.scroll_vertical = keep
	if keep: (func(): sc.scroll_vertical = keep).call_deferred()
	_settle(); if G.main.kb: _focus.call_deferred()
	var k = await picked
	visible = false; G.busy -= 1
	return k
## 自動換行的文字排好以後，重新計算捲動範圍
func _settle() -> void:
	for i in 2:
		await get_tree().process_frame
		for l in body.find_children("*", "Label", true, false): l.update_minimum_size()
		body.update_minimum_size(); sc.queue_sort()
func _focus() -> void:
	for b in body.find_children("*", "Button", true, false):
		if not b.disabled: b.grab_focus(); return
	(bx if bx.visible else bb).grab_focus()
func key(b: Button, k: Variant) -> Button: b.pressed.connect(func(): pick(k)); return b
func text(t: String, s := 28, c := UI.INK) -> Label: return UI.lab(t, s, c, true)
func h3(t: String) -> Label: return UI.lab(t, 36, UI.TEAL, false, UI.kai)
func grid(items: Array, minw: float, maxn := 9) -> GridContainer:
	var g := GridContainer.new(); g.columns = clampi(int((bw() + 14) / (minw + 14)), 1, maxn); g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); g.size_flags_horizontal = SIZE_EXPAND_FILL; g.mouse_filter = MOUSE_FILTER_PASS
	for i in items: g.add_child(i)
	return g
func clabel(t: String, s := 28, c := UI.INK, f: Font = null) -> Label:
	var l := UI.lab(t, s, c, true, f); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; return l
func mon_card(m: Dictionary, k: Variant, sel := false) -> Button:
	var tr := UI.types(m.no, false, 24); tr.add_child(UI.lab("Lv.%d" % m.lv, 26, UI.MUTE)); tr.move_child(tr.get_child(-1), 0); tr.alignment = BoxContainer.ALIGNMENT_CENTER
	if G.has_st(m): tr.add_child(UI.lab(G.ST_NAME[m.st], 24, UI.RED))
	var b := UI.card(UI.col([UI.img(UI.mon(m.no), 150), clabel(G.nm(m), 30, UI.INK, UI.bold), tr, Bar.new(float(m.hp) / G.mx(m), 16), clabel("%d／%d" % [m.hp, G.mx(m)], 25, UI.MUTE)]))
	if sel: _sel(b)
	return key(b, k)
func small_card(t: Texture2D, name: String, sub: String, k: Variant, sel := false) -> Button:
	var a := [UI.img(t, 108), clabel(name, 25)]
	if sub: a.append(clabel(sub, 23, UI.MUTE))
	var b := UI.card(UI.col(a, 0), 8)
	if sel: _sel(b)
	return key(b, k)
func _sel(b: Button) -> void:
	for s in ["normal", "hover"]:
		var x: StyleBoxFlat = UI.theme.get_stylebox(s, "Button").duplicate(); x.set_border_width_all(5); x.border_color = UI.GOLD; b.add_theme_stylebox_override(s, x)
func item(icon: String, name: String, desc: String, right: Button = null) -> Control:
	var r := UI.row([UI.img(UI.tex("item/" + icon), 92), UI.col([UI.lab(name, 31, UI.INK, true, UI.bold), text(desc, 26, UI.MUTE)], 0)], 14)
	if right: right.size_flags_vertical = SIZE_SHRINK_CENTER; r.add_child(right)
	r.mouse_filter = MOUSE_FILTER_PASS
	return r
func dis(b: Button, off: bool) -> Button: b.disabled = off; return b

# ---------- 選單 ----------
func menu() -> void:
	G.busy += 1; var jump := -1
	while true:
		var S: Dictionary = G.S; var c := []
		for a in [["team", "隊伍", UI.mon(S.party[0].no) if S.party else UI.tex("item/orb"), "%d／6 隻" % S.party.size()], ["ranch", "牧場", UI.mon(S.ranch[-1].no) if S.ranch else UI.tex("item/orb"), "%d 隻在這裡" % S.ranch.size()], ["dex", "名冊", UI.tex("item/book"), "已結伴 %d 種" % G.spc() if S.ch >= 6 else "還沒拿到"], ["bag", "背包", UI.tex("item/potion"), "%d 枚星幣" % S.coin], ["log", "對話回顧", UI.tex("item/hanky"), "再看一次"], ["set", "設定與存檔", UI.tex("item/compass"), "已玩 %d 分鐘" % int(S.play / 60.0) if S.play >= 60 else "自動存檔中"], ["heart", "城鎮心事", UI.tex("item/letter"), "%d／6" % G.story.HEARTS.filter(func(h): return G.story.st(h[0]) >= h[2]).size()], ["guard", "守護鈴獸", UI.tex("item/badge"), "結伴 %d／12" % G.story.legends()], ["go", "鐘聲之路", UI.tex("item/bell"), "去各地走走" if S.ch >= 15 else "敲過 %d 座鐘" % G.story.rung()]]:
			if a[0] == "heart" and S.ch < 9 or a[0] == "go" and (G.story.rung() < 1 or S.ch == 15 and S.f.get("e", 0) == 0) or a[0] == "ranch" and S.party.is_empty() or a[0] == "guard" and not G.flag("om0") and not G.story.LEGENDS.keys().any(G.story.awake): continue
			c.append(key(UI.card(UI.col([UI.img(a[2], 150), clabel(a[1], 34, UI.INK, UI.bold), clabel(a[3], 26, UI.MUTE)], 2)), a[0]))
		var k = await ask("選單", [grid(c, 230)])
		var r = "x"
		match k:
			"team": r = await team()
			"ranch": r = await ranch(true)
			"dex":
				if S.ch >= 6: r = await dex()
				else: G.toast("完成第一章就會拿到名冊。"); r = "b"
			"bag": r = await bag()
			"log": r = await logs()
			"heart": r = await G.story.hearts()
			"guard": r = await G.story.guards()
			"go": r = await G.story.routes()
			"set": r = await sets()
		if r is int: jump = r; break
		if not (r is String and r == "b"): break
	G.busy -= 1; G.main.refresh(); G.save()
	if jump >= 0: Au.bell(.8); G.story.fly(jump)
func team() -> Variant:
	while true:
		var c := []; for i in G.S.party.size(): c.append(mon_card(G.S.party[i], i))
		var k = await ask("隊伍", [grid(c, 270), text("點一隻看詳細、取名字。第一隻會跟著你走，也會先上場。" if c else "還沒有夥伴。")], true, true)
		if k is String: return k
		if await detail(G.S.party[k]) == "x": return "x"
	return "x"
func detail(m: Dictionary) -> Variant:
	while true:
		var d: Dictionary = G.D[m.no]; var s: Array = G.stats(m); var i: int = G.S.party.find(m)
		var nb := key(UI.btn("改名字" if m.nick else "取名字", false, 62, 27), "name"); nb.size_flags_horizontal = SIZE_SHRINK_BEGIN
		var info := UI.col([UI.lab("%s　Lv.%d" % [G.nm(m), m.lv], 34, UI.INK, true, UI.bold), nb, UI.lab("%s" % d.n, 26, UI.MUTE) if m.nick else null, UI.types(m.no), UI.lab(d.ro + "型", 28), Bar.new(float(m.hp) / s[0]), text("再 %d 點經驗升級" % ((m.lv + 1) ** 3 - m.xp)), text("羈絆 " + "♥".repeat(1 + m.bond / 25), 28, UI.RED)], 6)
		if d.get("to"): info.add_child(text("已經可以進化" if m.lv >= d.ev else "%d 級進化" % d.ev))
		var st := GridContainer.new(); st.columns = 3; st.add_theme_constant_override("h_separation", 16)
		for k in 6: st.add_child(UI.lab(["體力", "物攻", "法攻", "物防", "法防", "速度"][k], 28)); st.add_child(Bar.new(d.b[k] / 150.0, 16, Color("3f9d5b"))); st.add_child(UI.lab(str(s[k]), 28, UI.INK, false, UI.bold))
		var a := [UI.row([UI.img(UI.mon(m.no), minf(300, bw() * .4)), info], 16), st]
		for w in m.mv:
			var v: Dictionary = G.M[w[0]]; var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UI.box(Color("efe0be"), 14, 0, UI.WOOD, 16, 8)); p.mouse_filter = MOUSE_FILTER_PASS
			p.add_child(UI.col([UI.row([UI.ty(v.t, 36), UI.lab(v.n, 30, UI.INK, false, UI.bold), UI.lab(("威力 %d" % v.w if v.w else "變化") + "　%d／%d 次" % [w[1], v.pp], 26, UI.MUTE)], 10), text(v.d, 26)], 0)); a.append(p)
		for l in d.L:
			if l[0] > m.lv: a.append(text("%d 級會學到%s。" % [l[0], G.M[l[1]].n])); break
		var bs := [key(UI.btn("回想招式"), "moves")]
		if i > 0: bs.append(key(UI.btn("排到第一", true), "first"))
		if i < 0 and G.S.party.size() < 6: bs.append(key(UI.btn("帶進隊伍", true), "join"))
		if i >= 0 and G.can_evo(m): bs.append(key(UI.btn("進化", true), "evo"))
		if bs: a.insert(1, UI.row(bs, 14))
		var k = await ask(G.nm(m), a, true, true)
		match k:
			"join": G.S.ranch.erase(m); G.S.party.append(m); G.toast(G.nm(m) + "加入了隊伍"); return "b"
			"first": G.S.party.remove_at(i); G.S.party.push_front(m); G.main.trail.clear(); return "b"
			"name": m.nick = await input_name(d.n, m.nick)
			"moves": if await recall(m) == "x": return "x"
			"evo": await G.evo.run(m); m.noev = 0
			_: return k
	return "x"
## 招式卡：屬性、威力、命中、次數、效果都寫清楚
func move_card(id: String, k = null, tag := "", hot := false) -> Control:
	var v: Dictionary = G.M[id]; var kind: String = {"p": "物理", "m": "法術"}.get(v.c, "變化")
	var top := UI.row([UI.ty(v.t, 38), UI.lab(v.n, 31, UI.INK, false, UI.bold)], 10)
	if tag: top.add_child(UI.lab(tag, 25, UI.RED if hot else UI.TEAL, false, UI.bold))
	var s := "%s・%s　%s　%s　%d 次" % [G.NAMES[v.t], kind, "威力 %d" % v.w if v.w else "沒有傷害", "命中 %d" % v.a if v.a else "一定成功", v.pp]
	var body := UI.col([top, text(s, 26, UI.INK), text(v.d, 26, UI.MUTE)], 2)
	if k == null: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UI.box(Color("fff3c9") if hot else Color("efe0be"), 14, 4 if hot else 0, UI.GOLD, 16, 8)); p.add_child(body); p.size_flags_horizontal = SIZE_EXPAND_FILL; return p
	var b := UI.card(body, 8); b.size_flags_horizontal = SIZE_EXPAND_FILL; return key(b, k)
## 學新招式。還有空位就直接學會，只顯示能力；滿四招才需要選要換掉哪一招
func learn(m: Dictionary, id: String, again := false) -> bool:
	var new := move_card(id, null, "回想" if again else "新招式", true); var pp: int = G.M[id].pp
	if m.mv.size() < 4: m.mv.append([id, pp]); await ask("%s學會了%s！" % [G.nm(m), G.M[id].n], [new, key(UI.btn("好", true), "ok")], false); return true
	var c := []; for i in m.mv.size(): c.append(move_card(m.mv[i][0], i, "換掉這招"))
	var r = await ask("%s想學%s" % [G.nm(m), G.M[id].n], [new, text("只能記住四招。要換掉哪一招？忘記的招式，可以在「隊伍」點牠，用「回想招式」學回來。", 27), grid(c, 420, 2), key(UI.btn("先不學"), "no")], false)
	if not r is int: return false
	var o: String = G.M[m.mv[r][0]].n; m.mv[r] = [id, pp]; Au.se("up"); G.toast("忘記了%s，學會了%s！" % [o, G.M[id].n]); return true
## 學得會的全部招式：現在的型態，加上進化以前的
func known(m: Dictionary) -> Array:
	var out := []; var n: int = m.no
	while n > 0:
		for l in G.D[n].L: if l[0] <= m.lv and not l[1] in out: out.append(l[1])
		var pre := 0; for k in G.D: if int(G.D[k].get("to", 0)) == n and int(k) != n: pre = int(k)
		n = pre
	return out.filter(func(id): return not m.mv.any(func(v): return v[0] == id))
func recall(m: Dictionary) -> String:
	while true:
		var L := known(m); var a := [text("現在記得的招式", 28, UI.TEAL), grid(m.mv.map(func(v): return move_card(v[0])), 420, 2), text("想得起來的招式（點一下學回來，不用花錢）" if L else "會的招式現在都記得。升級以後，還會學到新的。", 28, UI.TEAL)]
		if L: a.append(grid(L.map(func(id): return move_card(id, id)), 420, 2))
		var k = await ask("%s的招式" % G.nm(m), a, true, true)
		if k in ["x", "b"]: return k
		await learn(m, k, true)
	return "x"
func where(n: int) -> String:
	var w := []
	for k in [["road", "1 號林道"], ["moss", "翠影林道"], ["ruins", "青苔遺跡"], ["glade", "林間密徑"], ["ford", "溪谷"], ["hill", "瞭望丘"], ["deep", "林道深處"], ["lake", "琉璃湖畔"], ["canyon", "琥珀岩谷"], ["high", "星風高原"], ["snow", "銀雪冰原"], ["rift", "暗霧裂谷"], ["stairs", "雲上的階梯"]]:
		if n in G.main.mon_table(k[0]): w.append(k[1])
	if G.story.LEGENDS.has(n): return "%s，牠在守護舞台上等你" % G.main.map_title(G.story.LEGENDS[n][0]) if G.story.awake(n) else "守著一個地方。故事再往前走，牠會醒來。"
	return "、".join(w) if w else "只在旅途的故事裡" if n in [286, 294, 297] else "從前一個型態進化"
func dex() -> Variant:
	while true:
		var c := []
		for n in DEX:
			var s: bool = G.seen(n); var o: bool = G.has(n)
			var b := small_card(UI.mon(n) if s else UI.tex("item/orb"), G.D[n].n if o else "見過" if s else "？？？", "%03d" % n, n)
			if not o: b.get_child(0).get_child(0).modulate = Color(0, 0, 0, .3)
			c.append(dis(b, not s))
		var k = await ask("名冊", [text("到目前為止的旅程：見過 %d 種，結伴 %d／300 種。" % [DEX.filter(G.seen).size(), G.spc()]), grid(c, 150)], true, true)
		if k is String: return k
		var d: Dictionary = G.D[k]; var o: bool = G.has(k); var im := UI.img(UI.mon(k), minf(320, bw() * .42)); if not o: im.modulate = Color(0, 0, 0, .3)
		var inf := [text("出現地點：" + where(k))]
		if o: inf = [UI.lab(d.lo, 34, UI.INK, true, UI.kai), UI.types(k), text("%s型　能力總和 %d" % [d.ro, d.tt]), text(("%d 級進化成%s" % [d.ev, G.D[d.to].n if G.seen(d.to) else "？？？"]) if d.get("to") else "最終型態")] + inf
		else: inf.push_front(text("結伴以後，名冊才會記下牠的名字。"))
		if await ask("%03d　%s" % [k, d.n if o else "還不知道名字"], [UI.row([im, UI.col(inf, 12)], 18)], true, true) == "x": return "x"
	return "x"
func bag() -> Variant:
	while true:
		var S: Dictionary = G.S; var a := [text("星幣 %d 枚" % S.coin)]
		for k in G.ITEMS: if k != "stew" or S.bag[k] > 0: a.append(item(k, "%s × %d" % [G.ITEMS[k][0], S.bag[k]], G.ITEMS[k][1], null if k == "orb" else dis(key(UI.btn("使用"), k), S.bag[k] < 1 or S.party.is_empty())))
		a.append(item("charm", "星形吊飾", "掛在背包上很久了。背面好像刻了什麼，磨得看不清楚。"))
		var B := [["翠影徽章", "林葉給的。拿著它，濃密的樹叢會讓出一條路。"], ["潮汐徽章", "清瀾給的。給聽得見別人說累的人。"], ["熾爐徽章", "赤鋼給的。摸起來永遠溫溫的。"], ["風車徽章", "小風和小輪給的。背面刻著「不用錢」。"], ["天雷徽章", "雷莎給的。慢一點到，也是到。"], ["極光徽章", "雪音給的。可以讓厚厚的冰裂開。"], ["暗月徽章", "霧夜給的。光很小，照得很遠。"], ["魂鈴徽章", "莫爾給的。給害怕，還是把日誌翻完的人。"]]
		for i in B.size(): if G.flag("badge%d" % (i + 1)): a.append(item("badge", B[i][0], B[i][1]))
		if G.flag("sq4"): a.append(item("charm", "慢慢來鈴", "阿密送的。隊伍裡沒有上場的夥伴，會得到更多經驗。"))
		if G.flag("clue1"): a.append(item("book", "線索：刮掉的名字", "遺跡的壁畫上，大家把發光的東西交給一個巨大的影子。影子的臉和名字，被人刮掉了。"))
		var k = await ask("背包", a, true, true)
		if k in ["x", "b"]: return k
		if k == "home":
			var no: String = G.story.homeless()
			if no: G.toast(no); continue
			S.bag.home -= 1; return 0 # 鐘聲之路的第 0 個：風鈴村
		var i: int = await pick_mon("要給誰用？", func(m): return G.item_no(k, m))
		if i >= 0: G.use_item(k, S.party[i]); G.toast(G.nm(S.party[i]) + "好多了")
	return "x"
func pick_mon(title: String, why: Callable, cancel := true) -> int:
	while true:
		var c := []; for i in G.S.party.size(): c.append(mon_card(G.S.party[i], i))
		var k = await ask(title, [grid(c, 270)], cancel)
		if k is String: return -1
		var w: String = why.call(G.S.party[k])
		if w == "": return k
		G.toast(w)
	return -1
## 戰鬥中換鈴獸：每一隻都寫出對上這個對手的好處、壞處，並推薦一隻
func pick_swap(title: String, why: Callable, cancel := true) -> int:
	var f: Dictionary = G.bat.B.foe; var P: Array = G.S.party; var R: Array = P.map(func(m): return G.matchup(m, f)); var best := -1; var now: int = P.find(G.bat.B.me)
	for i in P.size(): if P[i].hp > 0 and R[i].adv and not (R[i].good.is_empty()) and (best < 0 or R[i].s > R[best].s): best = i
	var weak := []; for t in 12: if G.eff(t, f.no) > 1: weak.append(t)
	while true:
		var wr := UI.row([UI.lab("對手　%s" % G.nm(f), 29, UI.INK, false, UI.bold), UI.types(f.no, true, 28), UI.lab("　怕", 27, UI.MUTE)], 8)
		for t in weak: wr.add_child(UI.ty(t, 34))
		if weak.is_empty(): wr.get_child(2).text = "　沒有特別怕的屬性"
		var tip := "隊伍裡沒有特別剋牠的，挑體力多的就好。"
		if best >= 0: tip = ("場上的%s就很適合：%s。" if best == now else "建議派%s：%s。") % [G.nm(P[best]), "，".join(R[best].good) + ("。不過" + "，".join(R[best].bad) if R[best].bad else "")]
		var c := []; for i in P.size(): c.append(_swap_card(P[i], i, R[i], i == best, i == now))
		var k = await ask(title, [wr, text(tip, 29, UI.TEAL), grid(c, 380 if size.x > size.y else 560, 3)], cancel)
		if k is String: return -1
		var w: String = why.call(P[k])
		if w == "": return k
		G.toast(w)
	return -1
func _swap_card(m: Dictionary, k: int, r: Dictionary, best: bool, now: bool) -> Button:
	var tr := UI.types(m.no, false, 26); tr.add_child(UI.lab("Lv.%d" % m.lv, 25, UI.MUTE))
	if G.has_st(m): tr.add_child(Status.chip(m.st, Status.AIL[m.st][0], Status.AIL[m.st][1]))
	var nl := UI.lab(G.nm(m), 30, UI.INK, false, UI.bold); nl.clip_text = true; nl.size_flags_horizontal = SIZE_EXPAND_FILL; var hd := UI.row([nl], 8)
	if best: var q := PanelContainer.new(); q.mouse_filter = MOUSE_FILTER_IGNORE; q.add_theme_stylebox_override("panel", UI.box(Status.UP, 12, 0, UI.GOLD, 12, 0)); q.add_child(UI.lab("推薦", 25, Color.WHITE, false, UI.bold)); hd.add_child(q)
	elif now or m.hp <= 0: hd.add_child(UI.lab("場上" if now else "休息中", 24, UI.MUTE))
	var a := [UI.row([UI.img(UI.mon(m.no), 112), UI.col([hd, tr, Bar.new(float(m.hp) / G.mx(m), 15), UI.lab("%d／%d" % [m.hp, G.mx(m)], 24, UI.MUTE)], 3)], 10)]
	if m.hp <= 0: r = {"good": [], "bad": ["需要休息，不能上場"]}
	for t in r.good: a.append(text("▲ " + t, 25, Color("1d7a3b")))
	for t in r.bad: a.append(text("▼ " + t, 25, Color("a03a2a")))
	if r.good.is_empty() and r.bad.is_empty(): a.append(text("屬性沒有特別好或不好", 25, UI.MUTE))
	var b := UI.card(UI.col(a, 3)); b.size_flags_vertical = SIZE_EXPAND_FILL
	if best: _sel(b)
	if m.hp <= 0: b.modulate = Color(.8, .8, .8, .75)
	return key(b, k)
func logs() -> Variant:
	var a := []
	for l in G.S.log.slice(-60): a.append(text((l[0] + "：" if l[0] else "") + l[1], 29))
	(func(): await get_tree().process_frame; await get_tree().process_frame; sc.scroll_vertical = 999999).call()
	return await ask("對話回顧", a if a else [text("還沒有對話。")], true, true)
func sets() -> Variant:
	while true:
		var o: Dictionary = G.S.opt
		var g := grid([key(UI.btn("音樂：" + ("開" if o.bgm else "關")), "bgm"), key(UI.btn("音效：" + ("開" if o.se else "關")), "se"), key(UI.btn("文字速度：" + G.dlg.SPD[G.dlg.spd()]), "spd"), key(UI.btn("劇情自動播放：" + ("開" if o.auto else "關")), "auto")], 250, 2)
		for b in g.get_children(): b.size_flags_horizontal = SIZE_EXPAND_FILL
		var g2 := grid([key(UI.btn("鈴獸屬性：" + ("顯示" if o.ty else "隱藏")), "ty"), key(UI.btn("相剋提示：" + ("顯示" if o.adv else "隱藏")), "adv")], 250, 2)
		for b in g2.get_children(): b.size_flags_horizontal = SIZE_EXPAND_FILL
		var df := UI.btn("難度：" + ("故事（受到的傷害少四成）" if o.story else "挑戰（正常傷害）"), false, 82, 29)
		var k = await ask("設定與存檔", [g, key(df, "story"), key(UI.btn("戰鬥版面：" + G.bat.LAYOUTS[G.bat.lay()], false, 82, 29), "bl"), g2, text("戰鬥中點一下情報框，也可以切換鈴獸屬性。", 26, UI.MUTE), h3("存檔"), text("現在存在第 %d 格，會自動存檔。換一格以後，原本那格會留著現在的進度。" % (G.slot + 1)), grid([key(UI.btn("換一格存檔"), "mv"), key(UI.btn("重新開始"), "new")], 250, 2), h3("存檔碼"), text("想換手機，就把存檔碼複製起來，到新手機貼上。"), key(UI.btn("複製我的存檔碼", true), "out"), key(UI.btn("貼上存檔碼來讀取"), "in"), h3("回到標題"), key(UI.btn("存檔並回到標題"), "ti")], true, true)
		match k:
			"bgm": o.bgm = 0 if o.bgm else 1; Au.vol()
			"se": o.se = 0 if o.se else 1
			"spd": o.spd = (G.dlg.spd() + 1) % 4
			"auto": o.auto = 0 if o.auto else 1
			"bl": o.bl = (G.bat.lay() + 1) % 4
			"ty": o.ty = 0 if o.ty else 1
			"adv": o.adv = 0 if o.adv else 1
			"story": o.story = 0 if o.story else 1
			"out": copy_code(G.encode())
			"mv":
				G.save(); var m := await pick_slot("之後要存在哪一格？", G.slot)
				if m >= 0: G.put(m, G.S); G.slot = m; G.toast("之後會存在第 %d 格。" % (m + 1))
			"new": G.save(); if await restart(): return "x"
			"in":
				var d := await paste_code()
				if d:
					var t := await pick_slot("讀到哪一格？")
					if t >= 0: G.save(); G.main.load_into.call_deferred(t, d); return "x"
			"ti": G.save(); G.main.title.call_deferred(); return "x"
			_: return k
	return "x"
# ---------- 三格存檔 ----------
func chap(s: Dictionary) -> String:
	if s.ch < 6: return "第一章　名字"
	if s.ch < 9: return "第二章　先聽，再說"
	var L: int = s.f.get("lk", 0); var R: int = s.f.get("rk", 0)
	if s.ch >= 16: return "喚名之森　完"
	if s.ch == 15: return "終章　一年後"
	if s.ch == 14: return "第九章　阿斯特" if s.f.get("n", 0) > 0 else "第八章　完"
	if s.ch == 13: return "第八章　倒敲的鐘" if s.f.get("t", 0) > 0 else "第七章　完"
	if s.ch == 12: return "第七章　被刮掉的名字" if s.f.get("h", 0) > 0 else "第六章　完"
	if s.ch == 11: return "第六章　沒有關的窗" if s.f.get("g", 0) > 0 else "第五章　完"
	if L >= 4 and R >= 4: return "第五章　古木翁" if s.f.get("v", 0) > 0 else "第四章　完"
	if L >= 1 and L < 4: return "第三章　不認得的水獺"
	if R >= 1 and R < 4: return "第四章　第三座橋墩"
	return "第三章　完" if L >= 4 else "第四章　完" if R >= 4 else "第二章　完"
func slot_card(i: int, hint := "從這裡開始新的冒險") -> Button:
	var s: Dictionary = G.read_save(i); var hd := UI.row([UI.lab("第 %d 格" % (i + 1), 34, UI.TEAL, false, UI.kai)]); var a := [hd]
	if s.is_empty(): a.append_array([UI.img(UI.tex("item/orb"), 96), clabel("空的", 30, UI.MUTE), clabel(hint, 25, UI.MUTE)]); hd.modulate.a = .8
	else:
		if i == G.last_slot():
			var sp := Control.new(); sp.size_flags_horizontal = SIZE_EXPAND_FILL; var tg := UI.lab("上次玩的", 23, Color.WHITE); tg.add_theme_stylebox_override("normal", UI.box(UI.TEAL, 14, 0, UI.TEAL, 14, 2)); tg.size_flags_vertical = SIZE_SHRINK_CENTER; hd.add_child(sp); hd.add_child(tg)
		var r := UI.row([], 2); r.alignment = BoxContainer.ALIGNMENT_CENTER; for m in s.party: r.add_child(UI.img(UI.mon(m.no), 62))
		var mi := int(s.play / 60.0); var tm := "玩了 %d 分鐘" % maxi(1, mi) if mi < 60 else "玩了 %d 小時 %d 分" % [mi / 60, mi % 60]; var at := int(s.get("at", 0))
		if at: var d := Time.get_datetime_dict_from_unix_time(at + int(Time.get_time_zone_from_system().bias) * 60); tm += "・%d/%d %02d:%02d" % [d.month, d.day, d.hour, d.minute]
		a.append_array([r, clabel(chap(s), 30, UI.INK, UI.bold), clabel("%s・%d 種鈴獸" % [G.main.map_title(s.map), s.caught.size()], 26), clabel(tm, 24, UI.MUTE)])
	var b := UI.card(UI.col(a, 6), 16); b.size_flags_vertical = SIZE_EXPAND_FILL; return key(b, i)
func saves() -> void:
	while true:
		var a := []; for i in G.SLOTS: a.append(slot_card(i))
		var k = await ask("選擇存檔", [grid(a, 330, 3), text("遊戲會自動存到正在玩的那一格，三格互不影響。", 26, UI.MUTE)], true, false, true)
		if k is String: return
		var s: Dictionary = G.read_save(k); var n := "第 %d 格" % (k + 1)
		if s.is_empty():
			match await ask(n, [key(UI.btn("從這格開始新的冒險", true, 96, 34), "new"), key(UI.btn("用存檔碼讀取", false, 90), "code")], true, true, true):
				"new": G.main.new_game(k); return
				"code": var d := await paste_code(); if d: G.put(k, d); G.slot = k; G.main.start_game(G.read_save(k)); return
				"x": return
			continue
		match await ask(n, [text("%s，%s，%d 隻夥伴" % [chap(s), G.main.map_title(s.map), s.party.size()], 30), key(UI.btn("繼續這個冒險", true, 96, 34), "go"), grid([key(UI.btn("複製到別格"), "cp"), key(UI.btn("這格重新開始"), "new"), key(UI.btn("刪除這格"), "del")], 220, 3)], true, true, true):
			"go": G.slot = k; G.main.start_game(s); return
			"cp": await copy_slot(k)
			"new": if await sure("%s重新開始？" % n, "這格原本的進度會消失。", "重新開始"): G.main.new_game(k); return
			"del": if await sure("刪除%s？" % n, "刪掉以後就找不回來了。", "刪除"): G.wipe(k); G.toast("%s已經清空。" % n); G.main.ttl.get_child(-1).build_menu()
			"x": return
## 重新開始：先選新進度要存在哪一格
func restart() -> bool:
	var t := await pick_slot("新的冒險要存在哪一格？", -1, "從這裡開始"); if t < 0: return false
	G.main.new_game.call_deferred(t); return true
func sure(t: String, m: String, yes: String) -> bool: return await ask(t, [text(m, 31), key(UI.btn(yes, true), "y"), key(UI.btn("取消"), "n")], false, false, true) == "y"
## 選一格來放，有東西的話會先問。回傳 -1 表示取消
func pick_slot(t: String, skip := -1, hint := "存到這一格") -> int:
	var a := []; for i in G.SLOTS: if i != skip: a.append(slot_card(i, hint))
	var k = await ask(t, [grid(a, 330, 3)], false, true, true); if k is String: return -1
	if G.read_save(k) and not await sure("蓋掉第 %d 格？" % (k + 1), "第 %d 格原本的進度會消失。" % (k + 1), "蓋掉"): return -1
	return k
func copy_slot(from: int) -> void:
	var t := await pick_slot("複製到哪一格？", from); if t < 0: return
	G.put(t, G.read_save(from)); G.toast("已經複製到第 %d 格。" % (t + 1))
func paste_code() -> Dictionary:
	var c: String = await input_text("貼上存檔碼", ""); if c == "": return {}
	var d: Dictionary = G.decode(c); if d.is_empty(): G.toast("這個存檔碼讀不出來，請確認有整段貼上。")
	return d
func load_code() -> void:
	var d := await paste_code(); if d.is_empty(): return
	var t := await pick_slot("讀到哪一格？"); if t < 0: return
	G.put(t, d); G.slot = t; G.main.start_game(G.read_save(t))
func copy_code(c: String) -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("(()=>{const c=%s,f=()=>window.prompt('長按選取這段文字來複製',c);navigator.clipboard?navigator.clipboard.writeText(c).catch(f):f()})()" % JSON.stringify(c))
	else: DisplayServer.clipboard_set(c)
	G.toast("存檔碼已複製")
## 網頁用瀏覽器內建的輸入框，手機打中文才不會出問題
func input_text(title: String, cur: String) -> String:
	if OS.has_feature("web"):
		var r = JavaScriptBridge.eval("window.prompt(%s,%s)" % [JSON.stringify(title), JSON.stringify(cur)], true)
		return r if r is String else cur
	var e := LineEdit.new(); e.text = cur; e.custom_minimum_size.y = 88; e.text_submitted.connect(func(_t): pick("ok"))
	var out := [cur]; e.text_changed.connect(func(t): out[0] = t)
	var k = await ask(title, [e, key(UI.btn("決定", true), "ok")], true, false, true)
	return out[0] if k == "ok" else cur
func input_name(orig: String, cur: String) -> String:
	var v: String = (await input_text("幫%s取名字（最多 6 個字，空白就用原名）" % orig, cur)).strip_edges().left(6)
	return "" if v == orig else v
## 第一次結伴的介紹。取名留到選單裡，不打斷冒險
func meet(m: Dictionary) -> void:
	var d: Dictionary = G.D[m.no]
	await ask("新的夥伴", [UI.row([UI.img(UI.mon(m.no), minf(330, bw() * .44)), UI.col([UI.lab(d.n, 42, UI.TEAL, true, UI.kai), UI.types(m.no), UI.lab("Lv.%d" % m.lv, 28), text(d.lo, 29)], 8)], 18), text("牠會先去牧場。想帶在身邊、想取名字，到「選單 → 牧場」點牠就可以。", 26, UI.MUTE), key(UI.btn("一起走吧", true), "ok")], false, false, true)
## 故事裡的第一隻夥伴：當場取名
func ask_name(m: Dictionary, neu: bool) -> String:
	var nick := ""; var d: Dictionary = G.D[m.no]
	while true:
		var k = await ask("新的夥伴" if neu else "又遇見了", [UI.row([UI.img(UI.mon(m.no), minf(330, bw() * .44)), UI.col([UI.lab(nick if nick else d.n, 42, UI.TEAL, true, UI.kai), UI.types(m.no), UI.lab("Lv.%d" % m.lv, 28), text(d.lo, 29)], 8)], 18), text("要替牠取名字嗎？可以不取。"), key(UI.btn("取名字" if nick == "" else "重新取名"), "n"), key(UI.btn("決定了", true), "ok")], false, false, true)
		if k == "n": nick = await input_name(d.n, nick)
		else: return nick
	return ""
func ranch(back := false) -> Variant:
	var a := -1
	while true:
		var P: Array = G.S.party; var R: Array = G.S.ranch; var c := []; var r := []
		for i in P.size(): c.append(small_card(UI.mon(P[i].no), G.nm(P[i]), "Lv.%d" % P[i].lv, ["p", i], a == i))
		for i in R.size(): r.append(small_card(UI.mon(R[i].no), G.nm(R[i]), "Lv.%d" % R[i].lv, ["r", i]))
		var v := [text("收服的鈴獸都會先來這裡。點牠可以看詳細、取名字、帶進隊伍（最多 6 隻）。\n想交換的話，先點隊伍裡的一隻，再點牧場裡的一隻。" if a < 0 else "再點一隻要交換的，或用下面的按鈕。"), h3("隊伍"), grid(c, 150)]
		if a >= 0: v.append(dis(key(UI.btn("把%s送去牧場" % G.nm(P[a])), ["s", 0]), P.size() < 2))
		v.append(h3("牧場")); v.append(grid(r, 150) if r else text("現在沒有鈴獸在牧場。收服的鈴獸都會先來這裡。"))
		var k = await ask("鈴獸牧場（%d 隻）" % R.size(), v, true, back)
		if k is String: return k
		if k[0] == "p": a = -1 if a == k[1] else k[1]
		elif k[0] == "s": var m = P[a]; P.remove_at(a); G.heal(m); R.append(m); a = -1
		elif a >= 0: var m = R[k[1]]; G.heal(P[a]); R[k[1]] = P[a]; P[a] = m; a = -1
		elif await detail(R[k[1]]) == "x": return "x"
	return "x"
func shop() -> void:
	while true:
		var a := [text("攤子上貼著紙條：「老闆去釣魚了，錢放罐子裡就好。」\n你有 %d 枚星幣。" % G.S.coin)]
		for k in G.ITEMS: if k != "stew" or G.flag("sq1"): a.append(item(k, G.ITEMS[k][0], "%d 枚星幣，你有 %d 個" % [G.ITEMS[k][2], G.S.bag[k]], dis(key(UI.btn("買一個"), k), G.S.coin < G.ITEMS[k][2])))
		var k = await ask("雜貨攤", a)
		if k == "x": return
		G.S.coin -= G.ITEMS[k][2]; G.S.bag[k] += 1; Au.se("coin")
