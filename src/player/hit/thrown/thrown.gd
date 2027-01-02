extends RefCounted
## Hope flung by a blow: she flies without control, slides back on a knee and a hand once she lands,
## and gets up.

## Until she is back on her feet.
var active := false
## Seconds since she landed; 0 in the air.
var down := 0.0
var _speed := 0.0


func begin(speed: float) -> void:
	active = true
	down = 0.0
	_speed = absf(speed)


func stop() -> void:
	active = false
	down = 0.0


## In the air and while she slides her input does nothing.
func helpless() -> bool:
	return active and down < ConfigService.thrown.slide_time


## Her speed along the floor: whole in the air, dying away over the slide.
func drift(speed: float, delta: float) -> float:
	if down <= 0.0:
		return speed
	return move_toward(speed, 0.0, _speed * delta / ConfigService.thrown.slide_time)


## After she has moved. True on the tick she lands.
func update(grounded: bool, delta: float) -> bool:
	if not active:
		return false
	var landed := grounded and down <= 0.0
	down = down + delta if grounded else 0.0
	if down >= ConfigService.thrown.total():
		stop()
	return landed
