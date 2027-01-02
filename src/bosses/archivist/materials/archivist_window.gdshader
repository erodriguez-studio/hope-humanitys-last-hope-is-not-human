shader_type spatial;
// A hologram window of ARCHIVIST: a frame, a title bar and running text, a bar chart or a scan.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;

#include "res://src/bosses/archivist/materials/glyphs.gdshaderinc"

uniform vec4 text : source_color;
uniform vec4 warning : source_color;
uniform float alert = 0.0;
uniform float power = 1.0;
uniform float opacity = 0.65;
uniform vec2 size = vec2(0.9, 0.6);
// 0 text, 1 bar chart, 2 scan.
uniform int kind = 0;

void fragment() {
	// Units from the top left corner.
	vec2 p = UV * size;
	float mark = 1.0 - step(0.016, min(min(p.x, size.x - p.x), min(p.y, size.y - p.y)));
	float detail = 1.0 - smoothstep(0.13, 0.32, fwidth(p.y / 0.066));
	vec2 body = p - vec2(0.05, 0.14);
	vec2 area = size - vec2(0.1, 0.19);
	if (p.y < 0.1) {
		float name = data_glyph(vec2(floor(p.x / 0.05), float(kind)), fract(vec2(p.x / 0.05, p.y / 0.1)), detail);
		mark = max(mark, 0.6 * (1.0 - name * step(p.x, size.x * 0.55)));
	} else if (body.x > 0.0 && body.y > 0.0 && body.x < area.x && body.y < area.y) {
		if (kind == 0) {
			float row = floor(body.y / 0.066) + floor(TIME * 2.5 + size.x * 9.0);
			vec2 cell = vec2(floor(body.x / 0.046), row);
			float written = step(body.x, area.x * (0.3 + 0.7 * data_hash(vec2(row, 2.0)))) * step(0.18, data_hash(cell));
			mark = data_glyph(cell, fract(vec2(body.x / 0.046, body.y / 0.066)), detail) * written;
		} else if (kind == 1) {
			float column = floor(body.x / 0.085);
			float height = 0.5 + 0.42 * sin(TIME * (1.3 + data_hash(vec2(column, 1.0)) * 2.0) + column * 1.7);
			mark = step(area.y - body.y, height * area.y) * step(fract(body.x / 0.085), 0.62) * 0.8;
		} else {
			vec2 from = body - area * 0.5;
			float far = length(from) / (min(area.x, area.y) * 0.5);
			float lines = step(abs(far - 0.45), 0.03) + step(abs(far - 0.92), 0.03)
				+ step(min(abs(from.x), abs(from.y)), 0.005) * step(far, 1.0);
			float sweep = fract((atan(from.y, from.x) - TIME * 2.2) / TAU);
			mark = clamp(lines * 0.8 + sweep * sweep * sweep * step(far, 0.92), 0.0, 1.0);
		}
	}
	ALBEDO = mix(text.rgb, warning.rgb, alert);
	ALPHA = (0.09 + mark * 0.82) * opacity * power;
}
