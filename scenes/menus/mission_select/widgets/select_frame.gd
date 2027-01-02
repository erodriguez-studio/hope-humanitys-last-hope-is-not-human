class_name SelectFrame
extends RefCounted
## The cut metal frame shared by the parts of the stage select.

const WIDTH := 7.0
const CUT := 18.0


## Outline with the top left and bottom right corners cut, `inset` pixels inside `size`.
static func outline(size: Vector2, inset := 0.0) -> PackedVector2Array:
	var cut := CUT - inset * 0.5
	var end := size - Vector2.ONE * inset
	return PackedVector2Array([
		Vector2(inset + cut, inset), Vector2(end.x, inset), Vector2(end.x, end.y - cut),
		Vector2(end.x - cut, end.y), Vector2(inset, end.y), Vector2(inset, inset + cut),
	])


## The metal and its dark seat; what goes inside is drawn over `outline(size, WIDTH)`.
static func draw(canvas: CanvasItem, size: Vector2, metal: Color) -> void:
	canvas.draw_colored_polygon(outline(size), metal)
	canvas.draw_colored_polygon(outline(size, WIDTH - 3.0), Color("#060c16"))
	var edge := outline(size)
	edge.append(edge[0])
	canvas.draw_polyline(edge, metal.lightened(0.35), 1.5, true)


## A texture cropped to fill the frame.
static func picture(canvas: CanvasItem, size: Vector2, art: Texture2D, tint := Color.WHITE) -> void:
	var points := outline(size, WIDTH)
	var source := art.get_size()
	var scale := minf(source.x / size.x, source.y / size.y)
	var from := (source - size * scale) / 2.0
	var uvs := PackedVector2Array()
	for point in points:
		uvs.append((from + point * scale) / source)
	canvas.draw_polygon(points, PackedColorArray([tint]), uvs, art)
