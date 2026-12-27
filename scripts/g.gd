extends Node
## 資料、存檔、數值規則。
const KEY := "starspirit-demo"
const NAMES := ["炎", "水", "草", "雷", "風", "岩", "冰", "光", "暗", "鋼", "晶", "靈"]
const ST_NAME := {"brn": "灼傷", "par": "麻痺", "slp": "睡眠"}
const ITEMS := {
	"orb": ["晨露球", "裝著巨樹晨露的球，是鈴獸休息的小房子。丟向野生鈴獸，邀牠一起走。戰鬥中使用。", 20],
	"potion": ["星果回復藥", "恢復 30 點體力。", 15],
	"cure": ["晨露解毒劑", "解除灼傷、麻痺、睡眠。", 15],
	"soup": ["梅花暖心湯", "體力全滿，異常全消。", 60],
	"home": ["回村鈴", "搖一搖，就會跟著鐘聲回到風鈴村。用過一次，鈴鐺就會安靜下來。", 30],
	"stew": ["沒有藏的湯", "隊伍裡每一隻的體力都恢復，累倒的也會站起來。紅蘿蔔切得很大塊。", 150]}
var C: Array; var M: Dictionary; var D := {}; var TEXT: Dictionary
var S := {}
var busy := 0
var main; var dlg; var bat; var pan; var story; var hold; var fader; var evo

func _init() -> void:
	randomize()
	var d: Dictionary = norm(JSON.parse_string(FileAccess.get_file_as_string("res://data/data.json")))
	C = d.C; M = d.M
	for k in M: M[k].id = k
	for k in d.D: D[int(k)] = d.D[k]
	TEXT = JSON.parse_string(FileAccess.get_file_as_string("res://data/story.json"))
	S = fresh()

func norm(v: Variant) -> Variant:
	match typeof(v):
		TYPE_FLOAT: return int(v) if v == floorf(v) and absf(v) < 1e15 else v
		TYPE_ARRAY: return v.map(norm)
		TYPE_DICTIONARY:
			var o := {}
			for k in v: o[k] = norm(v[k])
			return o
	return v

# ---------- 狀態與存檔（格式跟舊網頁版相同，進度可以沿用）----------
func fresh() -> Dictionary:
	return {"v": 1, "map": "fog", "x": 662, "y": 40, "dir": 0, "ch": 0, "f": {}, "party": [], "ranch": [],
		"bag": {"orb": 0, "potion": 0, "cure": 0, "soup": 0, "home": 0, "stew": 0}, "coin": 0, "seen": {}, "caught": {},
		"opt": {"bgm": 1, "se": 1, "story": 1, "spd": 1, "auto": 0, "bl": 1, "ty": 1, "adv": 1}, "heal": ["plaza", 1060, 540], "log": [], "play": 0}
func flag(k: String) -> bool:
	var v = S.f.get(k, 0)
	return not v.is_empty() if v is Array or v is String or v is Dictionary else bool(v)
## 三格存檔。第 1 格沿用以前的位置，舊進度會自動出現在第 1 格。
const SLOTS := 3
var slot := 0
func _where(i: int) -> String:
	if OS.has_feature("web"): return KEY if i == 0 else "%s-%d" % [KEY, i + 1]
	return "user://save.json" if i == 0 else "user://save%d.json" % (i + 1)
func put(i: int, s: Dictionary) -> void:
	var c: Dictionary = s.duplicate(); c.log = s.log.slice(-60); c.at = int(Time.get_unix_time_from_system()); var t := JSON.stringify(c)
	if OS.has_feature("web"):
		var ls = JavaScriptBridge.get_interface("localStorage")
		if ls: ls.setItem(_where(i), t)
	else:
		var f := FileAccess.open(_where(i), FileAccess.WRITE)
		if f: f.store_string(t)
func save() -> void:
	if S.party.is_empty() and S.ch < 2: return
	put(slot, S)
func read_save(i := -1) -> Dictionary:
	if i < 0: i = slot
	var t = null
	if OS.has_feature("web"):
		var ls = JavaScriptBridge.get_interface("localStorage")
		if ls: t = ls.getItem(_where(i))
	elif FileAccess.file_exists(_where(i)): t = FileAccess.get_file_as_string(_where(i))
	return check(t if t is String else "")
func wipe(i := -1) -> void:
	if i < 0: i = slot
	if OS.has_feature("web"):
		var ls = JavaScriptBridge.get_interface("localStorage")
		if ls: ls.removeItem(_where(i))
	elif FileAccess.file_exists(_where(i)): DirAccess.remove_absolute(_where(i))
## 最近玩的是哪一格；都沒有就回傳 -1
func last_slot() -> int:
	var b := -1; var at := -1
	for i in SLOTS:
		var s := read_save(i)
		if s and int(s.get("at", 0)) > at: at = int(s.get("at", 0)); b = i
	return b
func encode() -> String:
	var c: Dictionary = S.duplicate(); c.log = []
	return Marshalls.utf8_to_base64(JSON.stringify(c))
func decode(t: String) -> Dictionary:
	t = t.strip_edges().replace("\n", "").replace(" ", "")
	if t.length() < 40 or RegEx.create_from_string("^[A-Za-z0-9+/=]+$").search(t) == null: return {}
	return check(Marshalls.base64_to_utf8(t))
func check(t: String) -> Dictionary:
	if t == "": return {}
	var j := JSON.new()
	if j.parse(t) != OK or not j.data is Dictionary: return {}
	var s: Dictionary = norm(j.data)
	if s.get("v") != 1 or not s.get("party") is Array: return {}
	var o := fresh()
	for k in s:
		if o.has(k) and o[k] is Dictionary and k in ["opt", "bag"] and s[k] is Dictionary: o[k].merge(s[k], true)
		else: o[k] = s[k]
	for m in o.party + o.ranch:
		if not D.has(int(m.no)): return {}
	return o

# ---------- 鈴獸 ----------
func stats(m: Dictionary) -> Array:
	var o := []
	for i in 6: o.append(int((2 * D[m.no].b[i] + m.iv[i]) * m.lv / 100.0) + (5 if i else m.lv + 10))
	return o
func mx(m: Dictionary) -> int: return stats(m)[0]
var forgot := {} ## 最終戰：忘記自己名字的夥伴
func nm(m: Dictionary) -> String: return "？？？" if forgot.has(m.id) else m.nick if m.nick else D[m.no].n
func make(no: int, lv: int, o := {}) -> Dictionary:
	var iv := []
	for i in 6: iv.append(o.get("iv", randi() % 31))
	var m := {"no": no, "lv": lv, "xp": lv ** 3, "iv": iv, "nick": "", "bond": o.get("bond", 0), "st": 0, "sl": 0, "mv": [], "id": int(Time.get_unix_time_from_system()) % 10000000 * 1000 + randi() % 1000}
	for l in D[no].L.filter(func(l): return l[0] <= lv).slice(-4): m.mv.append([l[1], M[l[1]].pp])
	m.hp = mx(m)
	return m
func heal(m: Dictionary) -> void:
	m.hp = mx(m); m.st = 0; m.sl = 0
	for v in m.mv: v[1] = M[v[0]].pp
func heal_all() -> void: for m in S.party: heal(m)
func see(n: int) -> void: S.seen[str(n)] = 1
func own(n: int) -> void: S.seen[str(n)] = 1; S.caught[str(n)] = 1
func has(n: int) -> bool: return S.caught.has(str(n))
func seen(n: int) -> bool: return S.seen.has(str(n))
func spc() -> int: return S.caught.size()
func has_st(m: Dictionary) -> bool: return m.st is String and m.st != ""
func can_evo(m: Dictionary) -> bool: return D[m.no].get("to") and m.lv >= D[m.no].ev

# ---------- 戰鬥公式 ----------
func eff(t: int, no: int) -> float:
	var k := 1.0
	for x in D[no].ty: k *= C[t][x]
	return 3.0 if k >= 4 else .33 if k <= .25 else k
## 換 m 上場對 f 好不好。回傳 {s 分數, good 好處, bad 壞處, adv 有沒有屬性優勢}
func matchup(m: Dictionary, f: Dictionary) -> Dictionary:
	var st := {"atk": 0, "matk": 0, "def": 0, "res": 0, "spd": 0, "acc": 0}; var good := []; var bad := []; var top := 0.0; var bv := {}; var be := 0.0; var w := 1.0; var wt := -1; var guard := []
	for q in m.mv:
		var v: Dictionary = M[q[0]]; if v.c == "s" or q[1] <= 0: continue
		var x: float = dmg(m, st, f, st, v, false, .92) * v.a / 100.0
		if x > top: top = x; bv = v; be = eff(v.t, f.no)
	if bv.is_empty(): bad.append("攻擊招式用完了")
	elif be > 1: good.append("「%s」（%s）剋牠的%s" % [bv.n, NAMES[bv.t], "、".join(D[f.no].ty.filter(func(x): return C[bv.t][x] > 1).map(func(x): return NAMES[x]))])
	elif be < 1: bad.append("最強的「%s」對牠效果不好" % bv.n)
	for t in D[f.no].ty: # 對手最可能用自己屬性的招式
		var e := eff(t, m.no)
		if e > w or wt < 0: w = e; wt = t
		if e < 1: guard.append(NAMES[t])
	if w > 1: bad.append("怕牠的%s屬性" % NAMES[wt])
	elif guard: good.append("擋得住牠的%s屬性" % "、".join(guard))
	if m.lv <= f.lv - 8: bad.append("等級比牠低很多")
	return {"s": minf(1.4, top / maxf(1, f.hp)) / (.5 + .5 * w) * (.45 + .55 * float(m.hp) / mx(m)) * (.6 if has_st(m) else 1.0), "good": good, "bad": bad, "adv": be > 1 or w <= 1 and guard.size() > 0}
func smul(n: int) -> float: return (2 + n) / 2.0 if n >= 0 else 2.0 / (2 - n)
func amul(n: int) -> float: return (3 + n) / 3.0 if n >= 0 else 3.0 / (3 - n)
func stat(m: Dictionary, b: Dictionary, k: String) -> float:
	var v: float = stats(m)[["", "atk", "matk", "def", "res", "spd"].find(k)] * smul(b[k])
	return v * .5 if k == "spd" and m.st is String and m.st == "par" else v
func dmg(a: Dictionary, ab: Dictionary, d: Dictionary, db: Dictionary, v: Dictionary, crit: bool, r: float) -> int:
	var p: bool = v.c == "p"
	var x = ((2 * a.lv / 5.0 + 2) * v.w * stat(a, ab, "atk" if p else "matk") / stat(d, db, "def" if p else "res") / 85.0 + 2)
	x *= (1.5 if v.t in D[a.no].ty else 1.0) * eff(v.t, d.no) * (1.5 if crit else 1.0) * r
	if p and a.st is String and a.st == "brn": x *= .5
	return maxi(1, int(x))
func xp_gain(foe: Dictionary, m: Dictionary) -> int:
	return maxi(3, int(D[foe.no].tt / 5.0 * foe.lv / 5.0 * pow((2.0 * foe.lv + 10) / (foe.lv + m.lv + 10), 2.5)))
func item_no(k: String, m: Dictionary) -> String:
	if k == "stew": return "" if S.party.any(func(q): return q.hp < mx(q) or has_st(q)) else "大家現在都很好。"
	if k == "cure": return "" if has_st(m) else "牠沒有異常狀態。"
	if m.hp <= 0: return "牠需要到梅花婆婆那裡休息。"
	if m.hp >= mx(m) and (k == "potion" or not has_st(m)): return "牠的體力是滿的。" if k == "potion" else "牠現在很好。"
	return ""
func use_item(k: String, m: Dictionary) -> void:
	S.bag[k] -= 1; m.bond = mini(100, m.bond + 1); Au.se("heal")
	match k:
		"potion": m.hp = mini(mx(m), m.hp + 30)
		"cure": m.st = 0
		"soup": m.hp = mx(m); m.st = 0
		"stew": for q in S.party: q.hp = mx(q); q.st = 0
func wait(s: float) -> void: await get_tree().create_timer(s, true, false, false).timeout
func toast(t: String) -> void: main.toast(t)
