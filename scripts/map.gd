extends Node2D
## 一張地圖。在編輯器裡可以直接拉動：
## Walk＝可以走的地方（藍）、Block＝障礙（紅）、Grass＝會出現星靈的草叢（綠）、
## Exits＝出口（黃）、Spots＝人物和寶箱的位置。遊戲中這些輔助色塊會自動隱藏。
@export var title := ""
@export var person_height := 90.0   ## 人物高度（地圖像素）
@export var bgm := "village"
@export var battle_bg := "bg/meadow"
@export var foggy := false
@export var monsters := {}          ## 星靈編號: 出現比重
@export var level_min := 1
@export var level_max := 1
@export var max_wild := 0

const SIZE := Vector2(1344, 756)
const CELL := 14.0
const GRID := Vector2i(96, 54)
var walk: Array[PackedVector2Array] = []
var block: Array[PackedVector2Array] = []
var grass: Array[PackedVector2Array] = []
var exits: Array = []
var grid := AStarGrid2D.new()

func _ready() -> void:
	for pair in [["Walk", walk], ["Block", block], ["Grass", grass]]:
		var holder := get_node_or_null(pair[0] as String)
		if holder:
			for p in holder.get_children(): pair[1].append(_world(p))
			holder.visible = false
	for e in $Exits.get_children(): exits.append({"node": e, "poly": _world(e), "said": false})
	$Exits.visible = false
	$Spots.visible = false
	grid.region = Rect2i(Vector2i.ZERO, GRID)
	grid.cell_size = Vector2(CELL, CELL)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for j in GRID.y: for i in GRID.x:
		grid.set_point_solid(Vector2i(i, j), not ground_ok(center(Vector2i(i, j))))
	if foggy: _fog_edges()

func _world(p: Polygon2D) -> PackedVector2Array:
	var o := PackedVector2Array()
	for v in p.polygon: o.append(to_local(p.to_global(v)))
	return o

static func center(c: Vector2i) -> Vector2: return Vector2(c) * CELL + Vector2(7, 7)

## 地面能不能站（不含人物）
func ground_ok(p: Vector2) -> bool:
	for b in block: if Geometry2D.is_point_in_polygon(p, b): return false
	for w in walk: if Geometry2D.is_point_in_polygon(p, w): return true
	return false

func on_walk(p: Vector2) -> bool:
	for w in walk: if Geometry2D.is_point_in_polygon(p, w): return true
	return false

func spot(n: String) -> Vector2: return $Spots.get_node(n).position

func _fog_edges() -> void:
	for d in [[0.0, 200.0, false], [620.0, 756.0, true]]:
		var g := Gradient.new()
		var a := Color("8e9c8c"); var b := Color("8e9c8c00")
		g.colors = PackedColorArray([b, a] if d[2] else [a, b])
		var t := GradientTexture2D.new(); t.gradient = g; t.width = 4; t.height = 128
		t.fill_from = Vector2(0, 0); t.fill_to = Vector2(0, 1)
		var s := Sprite2D.new(); s.texture = t; s.centered = false
		s.position = Vector2(0, d[0]); s.scale = Vector2(SIZE.x / 4.0, (d[1] - d[0]) / 128.0)
		add_child(s)
