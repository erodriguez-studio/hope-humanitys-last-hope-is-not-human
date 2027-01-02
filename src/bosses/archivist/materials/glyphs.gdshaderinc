// Made-up characters of 3 by 5 pixels, for the data ARCHIVIST shows.

float data_hash(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

// How lit the character `cell` is at `uv` inside it, from its top left. With less `detail`, far away,
// it fades to its average.
float data_glyph(vec2 cell, vec2 uv, float detail) {
	vec2 inner = (uv - vec2(0.14, 0.17)) / vec2(0.72, 0.66);
	float inside = step(0.0, inner.x) * step(inner.x, 1.0) * step(0.0, inner.y) * step(inner.y, 1.0);
	float bit = step(0.46, data_hash(floor(inner * vec2(3.0, 5.0)) + cell * vec2(7.31, 3.17)));
	return mix(0.24, bit * inside, detail);
}
