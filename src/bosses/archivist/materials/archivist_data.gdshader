shader_type spatial;
// The data on the black shell of ARCHIVIST: rows running round it and a reticle about its eye, as light
// over the shell's own material.
render_mode unshaded, fog_disabled, blend_add, depth_draw_never;

#include "res://src/bosses/archivist/materials/glyphs.gdshaderinc"

uniform vec4 text : source_color;
uniform vec4 warning : source_color;
uniform float radius = 1.15;
uniform float alert = 0.0;
uniform float power = 1.0;

// Height of a row in radians and width of a character in units.
const float ROW = 0.088;
const float CELL = 0.072;

varying vec3 at;

void vertex() {
	at = VERTEX;
}

void fragment() {
	vec3 d = normalize(at);
	vec3 color = vec3(0.0);
	// The hollow side and the cut edges show no data.
	if (length(at) >= radius - 0.006) {
		float line = asin(clamp(d.y, -1.0, 1.0)) / ROW;
		float row = floor(line);
		float around = max(floor(TAU * radius * cos((row + 0.5) * ROW) / CELL), 1.0);
		float speed = (data_hash(vec2(row, 3.0)) - 0.5) * 0.06;
		float u = (atan(d.x, d.z) / TAU + 0.5 + TIME * speed) * around;
		float column = mod(floor(u), around);
		float detail = 1.0 - smoothstep(0.13, 0.32, fwidth(line));
		// Words with gaps between them, and here and there a bar filling up.
		float word = step(0.2, data_hash(vec2(column, row))) * step(0.3, data_hash(vec2(floor(column / 9.0), row + 40.0)));
		float mark = data_glyph(vec2(column, row), vec2(fract(u), 1.0 - fract(line)), detail) * word;
		if (data_hash(vec2(row, 11.0)) > 0.86) {
			float filled = fract(TIME * 0.2 + data_hash(vec2(row, 5.0)));
			mark = step(abs(fract(line) - 0.5), 0.2) * step(fract(u / around * 6.0), filled * 0.8);
		}
		// The front is kept clear for the eye, ringed by a reticle.
		float front = acos(clamp(d.z, -1.0, 1.0));
		if (front < 0.47) {
			float rings = step(abs(front - 0.34), 0.009) + step(abs(front - 0.45), 0.005);
			float ticks = step(abs(front - 0.395), 0.035) * step(abs(fract(atan(d.y, d.x) / TAU * 12.0) - 0.5), 0.05);
			mark = clamp(rings + ticks, 0.0, 1.0);
		}
		vec3 ink = mix(text.rgb, warning.rgb, alert);
		color = ink * (data_hash(vec2(row, 7.0)) > 0.8 ? 1.5 : 0.8) * mark * power;
	}
	ALBEDO = color;
}
