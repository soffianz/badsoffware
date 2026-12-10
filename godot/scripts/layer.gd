class_name Layer
extends Control
## Additive glow layer: asks its owner to paint into it.

var view: Control = null


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m: CanvasItemMaterial = CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = m


func _draw() -> void:
	if view != null:
		view.call("paint_glow", self)
