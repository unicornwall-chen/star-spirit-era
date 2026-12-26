@tool
extends Polygon2D
## 地圖出口：主角走進這塊黃色區域就會換地圖。
@export var to_map := ""          ## 目的地地圖檔名（空白＝目前不開放）
@export var label := ""           ## 路牌文字
@export var label_at := Vector2.ZERO   ## 路牌位置
@export var arrive_at := Vector2.ZERO  ## 到了新地圖站在哪裡
@export_enum("下", "上", "左", "右") var arrive_dir := 0
