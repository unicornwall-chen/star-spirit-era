extends Node
## 音樂與音效。
var pl: Array[AudioStreamPlayer] = []
var cur := ""
var idx := 0
var se_pool: Array[AudioStreamPlayer] = []
var si := 0
var cache := {}
const JING := {"got": "j_catch", "evo": "j_evolve", "win": "j_win", "rest": "j_rest", "chapter": "j_chapter"}
var jp := AudioStreamPlayer.new()
## 循環的起點、終點（秒）。網頁版的配樂放在 web/music/*.mp3，由瀏覽器在背景載入、解碼，換地圖才不會卡
var loops: Dictionary = {}
var web := OS.has_feature("web")

func _ready() -> void:
	loops = JSON.parse_string(FileAccess.get_file_as_string("res://data/loops.json"))
	for i in 2:
		var p := AudioStreamPlayer.new(); p.volume_db = -60; add_child(p); pl.append(p)
	for i in 8:
		var p := AudioStreamPlayer.new(); add_child(p); se_pool.append(p)
	add_child(jp); jp.finished.connect(_duck.bind(0.0))

func _vol() -> float: return -5.0 if G.S.opt.bgm else -80.0
## 先載好等一下要播的曲子
func pre(n: String) -> void:
	if web: _js("pre('%s')" % n)
func _js(s: String) -> void: JavaScriptBridge.eval("window.BGM&&BGM." + s, true)
func _lin(db: float) -> float: return 0.0 if db < -60 else db_to_linear(db)
func vol() -> void:
	if web: _js("vol(%f,.2)" % _lin(_vol())); return
	if cur != "": pl[idx].volume_db = _vol()
func _bgm(n: String) -> AudioStream:
	if not cache.has(n):
		var s: AudioStreamOggVorbis = load("res://audio/bgm/%s.ogg" % n); s.loop = not n.begins_with("j_") and not (loops.has(n) and loops[n][1] <= 0); s.loop_offset = loops[n][0] if loops.has(n) else 0.0; cache[n] = s
	return cache[n]
func play(n: String) -> void:
	if n == cur: return
	cur = n
	if web:
		if loops.has(n): _js("play('%s',%f,%f,%f)" % [n, loops[n][0], loops[n][1], _lin(_vol())])
		else: _js("stop()")
		return
	var old := pl[idx]; idx = 1 - idx; var now := pl[idx]
	if old.playing:
		var t := create_tween(); t.tween_property(old, "volume_db", -50.0, .6 * Engine.time_scale); t.tween_callback(old.stop)
	if n == "" or not ResourceLoader.exists("res://audio/bgm/%s.ogg" % n): return
	now.stream = _bgm(n); now.volume_db = -40; now.play()
	create_tween().tween_property(now, "volume_db", _vol(), .8 * Engine.time_scale)
func _duck(d: float) -> void:
	if web: _js("vol(%f,.3)" % _lin(_vol() + (d if G.S.opt.bgm else 0.0))); return
	if cur != "" and G.S.opt.bgm: create_tween().tween_property(pl[idx], "volume_db", _vol() + d, .3 * Engine.time_scale)
func se(n: String, pitch := 1.0, db := 0.0) -> void:
	if not G.S.opt.se: return
	if JING.has(n):
		jp.stream = _bgm(JING[n]); jp.volume_db = -3; jp.play(); _duck(-14.0); return
	var f := "res://audio/se/%s.wav" % n
	if not cache.has(f): cache[f] = load(f)
	var p := se_pool[si]; si = (si + 1) % se_pool.size()
	p.stream = cache[f]; p.pitch_scale = pitch; p.volume_db = -6 + db; p.play()
func bell(v := 1.0) -> void: se("bell", 1.0, linear_to_db(maxf(v, .02)) + 3)
func cry(no: int) -> void:
	if G.D.has(no): se("cry%d" % (no % 4), clampf(1.45 - G.D[no].tt / 900.0 + (no * 37 % 11) * .02, .6, 1.6))
