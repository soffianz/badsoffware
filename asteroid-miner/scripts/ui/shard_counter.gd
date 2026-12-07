class_name ShardCounter
extends Control
## Top-left Kernel Shard count with a little crystal icon.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(160, 60)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var c := Vector2(30, 30)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -26), c + Vector2(20, -6), c + Vector2(10, 24), c + Vector2(-10, 24), c + Vector2(-20, -6)]), Palette.BONE)
	draw_polyline(PackedVector2Array([c + Vector2(-20, -6), c + Vector2(20, -6)]), Palette.BG_BLACK, 3.0)
	draw_string(Hud.body(), Vector2(62, 42), str(GameState.shards), HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Palette.BONE)
