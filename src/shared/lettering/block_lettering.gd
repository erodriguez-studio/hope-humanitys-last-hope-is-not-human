class_name BlockLettering
extends RefCounted
## HOPE's display face: chamfered capitals drawn as polygons, leaning forward and cut by one thin
## scanline, so the lower part of a letter can slip sideways like a bad signal.

## Cap height in glyph units.
const CAP := 10.0
## How far right each unit of height leans.
const LEAN := 0.18
## Top and bottom of the scanline cut.
const CUT := Vector2(6.6, 6.95)
const SPACE := 3.2
const TRACKING := 1.3

## Per letter: the polygons above the cut and the ones below it, already leaning.
static var _cache := {}
static var _widths := {}


## Width of one letter in glyph units, without its lean.
static func advance(letter: String) -> float:
	if not _widths.has(letter):
		var widest := 0.0 if BlockGlyphs.SHAPES.has(letter) else SPACE
		for shape: Array in BlockGlyphs.SHAPES.get(letter, []):
			for i in range(0, shape.size(), 2):
				widest = maxf(widest, shape[i])
		_widths[letter] = widest
	return _widths[letter]


## Width of a line in pixels.
static func width(text: String, height: float, tracking := TRACKING) -> float:
	var units := LEAN * CAP + tracking * maxi(text.length() - 1, 0)
	for letter in text:
		units += advance(letter)
	return units * height / CAP


## Left edge of each letter, from the left edge of the line.
static func lefts(text: String, height: float, tracking := TRACKING) -> PackedFloat32Array:
	var result := PackedFloat32Array()
	var units := 0.0
	for letter in text:
		result.append(units * height / CAP)
		units += advance(letter) + tracking
	return result


static func draw_text(canvas: CanvasItem, text: String, at: Vector2, height: float, top: Color,
		bottom: Color, ink := Color.TRANSPARENT, ink_width := 0.0, tracking := TRACKING) -> void:
	var offsets := lefts(text, height, tracking)
	for i in text.length():
		draw_letter(canvas, text[i], at + Vector2(offsets[i], 0), height, top, bottom, ink, ink_width)


## One letter with its top left corner at `at`, shaded from `top` to `bottom` inside an `ink` border.
## `slip` moves what is below the cut.
static func draw_letter(canvas: CanvasItem, letter: String, at: Vector2, height: float, top: Color,
		bottom: Color, ink := Color.TRANSPARENT, ink_width := 0.0, slip := 0.0) -> void:
	var unit := height / CAP
	var pieces: Array[PackedVector2Array] = []
	var shades: Array[PackedColorArray] = []
	var parts: Array = _parts(letter)
	for half in 2:
		var shift := at + Vector2(slip if half == 1 else 0.0, 0.0)
		for source: PackedVector2Array in parts[half]:
			var points := PackedVector2Array()
			var shade := PackedColorArray()
			for point in source:
				points.append(shift + point * unit)
				shade.append(top.lerp(bottom, point.y / CAP))
			pieces.append(points)
			shades.append(shade)
	# Smoothing lines would show as seams inside a letter that is still see-through.
	var solid := top.a >= 1.0 and bottom.a >= 1.0
	# Every border first, so none covers a neighbouring piece.
	if ink_width > 0.0 and ink.a > 0.0:
		for points in pieces:
			for grown in Geometry2D.offset_polygon(points, ink_width, Geometry2D.JOIN_MITER):
				canvas.draw_colored_polygon(grown, ink)
				if solid:
					grown.append(grown[0])
					canvas.draw_polyline(grown, ink, 1.0, true)
	for i in pieces.size():
		canvas.draw_polygon(pieces[i], shades[i])
		if not solid:
			continue
		# Polygons are not antialiased; their edges are smoothed over.
		var edge := pieces[i].duplicate()
		edge.append(edge[0])
		var edge_shade := shades[i].duplicate()
		edge_shade.append(edge_shade[0])
		canvas.draw_polyline_colors(edge, edge_shade, 1.0, true)


static func _parts(letter: String) -> Array:
	if _cache.has(letter):
		return _cache[letter]
	var halves := [[], []]
	var bands: Array[PackedVector2Array] = [_band(-1.0, CUT.x), _band(CUT.y, CAP + 1.0)]
	for shape: Array in BlockGlyphs.SHAPES.get(letter, []):
		var outline := PackedVector2Array()
		for i in range(0, shape.size(), 2):
			outline.append(Vector2(shape[i], shape[i + 1]))
		for half in 2:
			for piece in Geometry2D.intersect_polygons(outline, bands[half]):
				for i in piece.size():
					piece[i].x += (CAP - piece[i].y) * LEAN
				halves[half].append(piece)
	_cache[letter] = halves
	return halves


static func _band(from: float, to: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(-1, from), Vector2(12, from), Vector2(12, to), Vector2(-1, to)])
