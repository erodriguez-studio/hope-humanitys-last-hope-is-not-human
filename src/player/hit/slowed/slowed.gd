extends Node
## Hope caught in a web: she runs slower for a moment, her legs at the same slower pace, with the web tangled
## round them (`WebHold`). She cannot jump meanwhile; her dash stays whole.

const WebHold := preload("web/web_hold.gd")

var visual: HopeVisual
## What is left of her running speed.
var share := 1.0
var _left := 0.0
var _hold: WebHold


func _ready() -> void:
	_hold = WebHold.new(visual)
	add_child(_hold)


func begin(speed_share: float, seconds: float) -> void:
	share = speed_share
	_left = seconds
	visual.set_pace(share)
	_hold.close()


func caught() -> bool:
	return _left > 0.0


func update(delta: float) -> void:
	if _left <= 0.0:
		return
	_left -= delta
	if _left <= 0.0:
		_free()


## Once she is posed; `grounded` is whether she stands on the floor.
func after_pose(grounded: bool, delta: float) -> void:
	_hold.pose(_left, grounded, delta)


## Cut short: nothing is left on her.
func stop() -> void:
	_free()
	_hold.vanish()


func _free() -> void:
	share = 1.0
	_left = 0.0
	visual.set_pace(1.0)
