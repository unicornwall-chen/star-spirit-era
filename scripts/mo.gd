class_name Mo extends Control
## 場上的一隻鈴獸。只有一張圖，但畫在 10×10 的網格上，身體能彎、能壓縮、能往前探，
## 所以蓄力、撲擊、被打飛、喘氣都做得出來，不用替每隻鈴獸另外畫動作。
const N := 10
const FLY := "鳥雀鷹鷲蝶翼蝠鴿鳳鴉蜂燕鷗鶴蛾" ## 名字有這些字的會拍翅膀
const FLOAT := ["水母", "燈魚", "幽靈", "霧神", "倒影", "雲獸", "氣球", "風靈", "蒲公", "灰霧影", "魂師", "燭火", "書頁", "音符", "時鐘", "石碑靈", "提燈星", "陶罐"]
var im := Pic.new(); var stf := Status.Body.new(); var me := false; var t := randf() * 3; var tw: Tween; var at: Tween
var off := Vector2.ZERO; var k := 1.0; var glow := 1.0; var a := 1.0; var top := 0.0
var lean := 0.0  ## 身體往前（正）、往後（負）傾
var sq := 1.0    ## 壓扁（<1）、拉長（>1）
var th := 0.0    ## 頭往前探
var rot := 0.0   ## 以腳為軸轉（正＝往前倒）
var amp := 1.0   ## 跳躍高度的倍率：頂天立地的大隻跳低一點，頭才不會衝出畫面
var air := 0.0   ## 離地多高（身長的倍數）
var jit := 0.0   ## 抖動，會自己停
var kind := 0    ## 0 走獸、1 拍翅膀、2 飄浮、3 笨重
var base: Texture2D; var bf := false; var atk: Texture2D; var striking := false ## 出招姿勢（art/atk/編號.webp，臉朝左），有放才會換
var tired := false; var hold := false; var ghosts := []; var gt := 0.0; var lastp := Vector2.ZERO; var trail := false

class Pic extends Control:
	var texture: Texture2D: set = _set_tex
	var flip_h := false; var pts := PackedVector2Array(); var idx := PackedInt32Array(); var uv := PackedVector2Array(); var ar := 1.0
	func _init() -> void:
		mouse_filter = MOUSE_FILTER_IGNORE
		for y in Mo.N: for x in Mo.N: var i: int = y * (Mo.N + 1) + x; idx.append_array([i, i + 1, i + Mo.N + 1, i + 1, i + Mo.N + 2, i + Mo.N + 1])
	func _set_tex(x: Texture2D) -> void: texture = x; ar = float(x.get_width()) / x.get_height() if x else 1.0; queue_redraw()
	func _draw() -> void:
		var m: Mo = get_parent()
		if not texture or size.x < 4: return
		for g in m.ghosts: _put(m.shape(g.q, self), Color(1.1, 1.2, 1.35, .34 * (1 - g.t / .22) * m.a))
		_put(m.shape(m.now(), self), modulate2)
	var modulate2 := Color.WHITE
	func _put(p: PackedVector2Array, c: Color) -> void:
		var cs := PackedColorArray(); cs.resize(p.size()); cs.fill(c); uv.resize(p.size())
		for y in Mo.N + 1: for x in Mo.N + 1: var u := float(x) / Mo.N; uv[y * (Mo.N + 1) + x] = Vector2(1 - u if flip_h else u, float(y) / Mo.N)
		RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), idx, p, cs, uv, PackedInt32Array(), PackedFloat32Array(), texture.get_rid())

func _init(mine: bool) -> void:
	me = mine; set_meta("shk", Vector2.ZERO); mouse_filter = MOUSE_FILTER_IGNORE; add_child(im); add_child(stf)
func dir() -> float: return 1.0 if me else -1.0
func now() -> Dictionary: return {"o": Vector2(off.x, off.y * amp if off.y < 0 else off.y), "k": k, "lean": lean, "sq": sq, "th": th, "rot": rot, "air": air * amp}
## 網格每個點現在的位置
func shape(q: Dictionary, s: Pic) -> PackedVector2Array:
	var W := size.x; var z := 4.0 / 3 if striking else 1.0 # 出招圖的畫布大一圈（512 對 384），動作才放得下
	var w := W * minf(1, s.ar) * z; var h := W / maxf(1, s.ar) * z; var y0 := (W - W / maxf(1, s.ar)) / 2 + W / maxf(1, s.ar) - h; var d := dir(); var out := PackedVector2Array(); out.resize((N + 1) * (N + 1))
	var sp := 1.0 if kind != 3 else .7
	if tired: sp *= 1.5
	var br := (.02 if not tired else .034) * sin(t * 2.6 * sp); var sway := .014 * sin(t * 1.5 * sp); var hv := 0.0; var fl := 0.0
	if kind == 1: hv = .035 + .03 * sin(t * 5.2); fl = .05 * sin(t * 5.2 + .9)
	elif kind == 2: hv = .035 + .028 * sin(t * 1.9); sway *= 2.2
	if stf.k == "slp": sway *= .3; hv *= .2; fl = 0; br = .03 * sin(t * 1.3)
	var sy: float = q.k * q.sq * (1 + br); var sx: float = q.k / sqrt(maxf(.2, q.sq)) * (1 - br * .5); var foot := Vector2(W / 2, y0 + h); var ln: float = q.lean + (-.05 if tired else 0.0); var cr := cos(q.rot * d); var sr := sin(q.rot * d)
	for y in N + 1:
		var v := float(y) / N; var up := 1 - v # up：離腳多遠
		for x in N + 1:
			var u := float(x) / N; var f := u if me else 1 - u # f：0 尾巴、1 臉
			var px := (u - .5) * w * sx; var py := -up * h * sy
			px += d * W * (ln * pow(up, 1.5) + q.th * up * f * f + sway * up * up)       # 傾身、探頭、搖晃
			py += W * (q.th * .35 * f * f * up + (.028 * sin(t * 3.1 * sp + 1) * pow(1 - f, 2) * up if kind != 1 else 0.0)) # 尾巴擺
			py += h * fl * pow(absf(u - .5) * 2, 1.6) * minf(1, up * 1.6)               # 翅膀
			out[y * (N + 1) + x] = foot + Vector2(px * cr - py * sr, px * sr + py * cr) + Vector2(q.o.x, q.o.y - q.air - hv) * W
	return out
func _process(dt: float) -> void:
	if hold: dt = 0
	t += dt; jit = move_toward(jit, 0, dt * 3.2); im.size = size; stf.size = size; stf.position = Vector2(off.x, off.y - air) * size; stf.visible = a > .6 and k > .6
	im.position = Vector2(randf_range(-1, 1), randf_range(-.6, .6)) * jit * size.x * .03; var g := Color(glow, glow, glow, a)
	if stf.k == "slp": g = Color(glow * .72, glow * .76, glow * .95, a)
	elif stf.k == "par" and fmod(t, 1.1) < .12: im.position.x += sin(t * 90) * size.x * .008
	im.modulate2 = g
	# 動得快的時候留殘影
	for q in ghosts: q.t += dt
	ghosts = ghosts.filter(func(q): return q.t < .22); gt -= dt; var p := off - Vector2(0, air)
	if gt <= 0 and (p - lastp).length() > .05: gt = .028; ghosts.append({"q": now(), "t": 0.0})
	lastp = lastp.lerp(p, minf(1, dt * 30)); queue_redraw(); im.queue_redraw()
func _draw() -> void:
	var h := maxf(0, air - minf(0, off.y)); draw_set_transform(Vector2(size.x * (.5 + off.x), size.y * (.95 + maxf(0, off.y))), 0, Vector2(1, .2)); draw_circle(Vector2.ZERO, size.x * .38 * minf(k, 1) * (1 - .45 * minf(1, h)) * (.86 if kind in [1, 2] else 1.0), Color(.1, .23, .11, .4 * a * (1 - .5 * minf(1, h))))

func go(props: Dictionary, d: float, tr := Tween.TRANS_SINE, es := Tween.EASE_IN_OUT) -> void:
	# 往前攻的時候換成出招姿勢，縮回來、被打、回原位就換回去
	if props.get("lean", 0.0) >= .2 or props.get("th", 0.0) >= .1: strike(true)
	elif props.get("lean", 0.0) < 0 or props.get("off", Vector2.ONE) == Vector2.ZERO: strike(false)
	if tw: tw.kill()
	tw = create_tween().set_parallel().set_trans(tr).set_ease(es)
	for p in props: tw.tween_property(self, p, props[p], d)
const REST := {"off": Vector2.ZERO, "k": 1.0, "glow": 1.0, "a": 1.0, "lean": 0.0, "sq": 1.0, "th": 0.0, "rot": 0.0}
func reset() -> void: go(REST, .28)
func strike(on: bool) -> void:
	if not atk or on == striking: return
	if on: base = im.texture; bf = im.flip_h; im.texture = atk; im.flip_h = me
	else: im.texture = base; im.flip_h = bf
	striking = on
## 彈回原位：有一點過頭再停住
func settle(d := .42) -> void: go(REST, d, Tween.TRANS_BACK, Tween.EASE_OUT)
## 跳一下（h＝身長的倍數）
func leap(h: float, d: float) -> void:
	if at: at.kill()
	at = create_tween(); at.tween_property(self, "air", h, d * .45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT); at.tween_property(self, "air", 0.0, d * .55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
## 蓄力：壓低、往後縮
func wind(d := .16, p := 1.0) -> void: go({"off": Vector2(-.06 * dir() * p, 0), "sq": 1 - .16 * p, "lean": -.15 * p, "th": -.05 * p}, d, Tween.TRANS_QUAD, Tween.EASE_OUT)
## 被打中：往後彈、仰頭、抖
func hurt(p: float) -> void: jit = p; go({"glow": 2.4, "off": Vector2(-.13 * dir() * p, 0), "lean": -.24 * p, "sq": 1 - .16 * p, "th": -.08 * p}, .07, Tween.TRANS_EXPO, Tween.EASE_OUT)
func freeze(on: bool) -> void:
	hold = on
	for x in [tw, at]:
		if not x or not x.is_valid(): continue
		if on: x.pause()
		else: x.play()
## 換圖，順便量出圖的頭頂在哪（0＝框的最上面）
func show_mon(x: Texture2D, no: int) -> void:
	striking = false; var ap := "res://art/atk/%d.webp" % no; atk = load(ap) if ResourceLoader.exists(ap) else null
	im.texture = x; var g := x.get_image(); if g.is_compressed(): g.decompress()
	var s := float(maxi(g.get_width(), g.get_height())); top = clampf((s - g.get_height()) / 2 / s + g.get_used_rect().position.y / s, 0, .5)
	var d: Dictionary = G.D[no]; kind = 3 if 9 in d.ty or 5 in d.ty and d.ro == "坦克" else 0; ghosts.clear(); air = 0
	for c in FLY: if c in d.n: kind = 1
	for c in FLOAT: if c in d.n: kind = 2
