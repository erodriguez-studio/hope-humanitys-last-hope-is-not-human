class_name ArclightFloor
extends ZoneHazard
## A strip of floor ARCLIGHT charges: marked while it warns, then alive with jumping threads of light.

var _threads: Array[Node3D] = []


func _ready() -> void:
	super()
	var bright := CelMaterials.glow(color.lerp(Color.WHITE, 0.45), 2.6)
	for shape in 2:
		var holder := Node3D.new()
		add_child(holder)
		var b := MeshBuilder.new()
		var points := []
		var half := area.size.x / 2.0
		var steps := maxi(2, int(area.size.x / 0.8))
		for index in steps + 1:
			var height := 0.08 if index % 2 == shape else area.size.y * 0.75
			points.append(Vector3(lerpf(-half, half, float(index) / steps), height, 0))
		ArclightBolt.build(b, bright, points, 0.12, shape * 3)
		b.build(holder)
		holder.global_position = Vector3(area.get_center().x, area.position.y, 0.15)
		holder.visible = false
		_threads.append(holder)


func _physics_process(delta: float) -> void:
	super(delta)
	var live := _age >= warn
	for index in _threads.size():
		_threads[index].visible = live and int(_age * 18.0) % 2 == index
