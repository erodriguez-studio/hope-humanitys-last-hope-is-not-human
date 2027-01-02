shader_type spatial;
// Stages 01 to 11, as flat as the metro's: panels receding to the back with a row of lamps set into
// them, some dead. Its face is the cut through the slab and the solid over it. Flat.
#include "res://src/stages/ceiling/ceiling.gdshaderinc"

const float LIP = 0.18;
const float SLAB = 0.85;
// Where the row of lamps runs.
const float LAMPS_Z = -2.4;

void fragment() {
	vec3 color;
	if (is_underside()) {
		vec2 p = world_position.xz;
		color = surface_color * (0.8 + hash(floor(p / vec2(2.0, 1.5))) * 0.25 + noise(p * 5.0) * 0.15);
		color *= 1.0 - joints(p, vec2(2.0, 1.5), 0.035) * 0.5;
		color *= corner_bolts(p, vec2(2.0, 1.5), 0.15, 0.04, fwidth(p.x));
		// Darker toward the back wall.
		color *= mix(0.65, 1.15, smoothstep(-4.5, 1.5, p.y));
		if (abs(p.y - LAMPS_Z) < 0.13 && abs(fract(p.x / 4.0) - 0.5) < 0.2) {
			color = hash(vec2(floor(p.x / 4.0), 3.0)) < 0.65 ? accent_color : color * 0.45;
		}
	} else {
		vec2 p = face_coords();
		float grain = 0.86 + noise(p * 3.0) * 0.22 + noise(p * 17.0) * 0.1;
		if (p.y < LIP) {
			color = face_color * (p.y > 0.13 ? 1.7 : 1.25) * grain;
		} else if (p.y < SLAB) {
			color = face_color * (p.y > SLAB - 0.09 ? 1.3 : 0.95) * grain;
			color *= 1.0 - joints(p - vec2(0.0, 0.5), vec2(4.0, 6.0), 0.025) * 0.55 - cracks(p * 0.9) * 0.25;
		} else {
			// The solid above, in courses that fade with height.
			color = face_color * (0.55 + hash(floor(p / vec2(2.6, 1.4))) * 0.14) * grain;
			color *= 1.0 - joints(p - vec2(0.0, SLAB), vec2(2.6, 1.4), 0.028) * 0.45;
			color *= height_shade(p.y);
		}
	}
	ALBEDO = finished(color, 0.8);
}
