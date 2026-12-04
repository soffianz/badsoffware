class_name ProgramBase
extends Node2D
## Base for the five Programs. Children of the Drill. Hidden and idle until bought.

var drill: Drill
var index: int = 0


func dps() -> float:
	return GameState.program_dps(index)


func _process(delta: float) -> void:
	var on: bool = GameState.program_levels[index] > 0
	if on != visible:
		visible = on
	if on:
		_run(delta)


func _run(_delta: float) -> void:
	pass
