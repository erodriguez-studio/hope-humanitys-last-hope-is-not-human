shader_type spatial;
// Steel decking: riveted tread plates with flush grates and a painted edge. Its face is the girder
// that carries it, cross braced over the dark, with a run of pipe.
#include "res://src/stages/floor/floor.gdshaderinc"

const vec3 VOID = vec3(0.008, 0.009, 0.016);

void fragment() {
	vec3 color;
	if (is_top()) {
		vec2 p = world_position.xz;
		color = surface_color * (0.85 + noise(p * 3.0) * 0.18 + noise(p * 0.5) * 0.14);
		color *= 0.9 + hash(floor(p / vec2(2.0, 1.5))) * 0.2;
		// Raised tread, drawn.
		vec2 cell = floor(p / 0.2);
		vec2 f = fract(p / 0.2) - 0.5;
		float lean = mod(cell.x + cell.y, 2.0) < 1.0 ? 1.0 : -1.0;
		float tread = step(abs(f.x - f.y * lean), 0.14) * step(abs(f.x + f.y * lean), 0.62);
		color *= 1.0 + tread * 0.3;
		color *= 1.0 - joints(p, vec2(2.0, 1.5), 0.028) * 0.6;
		color *= corner_bolts(p, vec2(2.0, 1.5), 0.14, 0.035, fwidth(p.x));
		vec2 g = vec2(mod(p.x, 7.0) - 3.5, p.y + 0.9);
		if (abs(g.x) < 0.8 && abs(g.y) < 0.35) {
			color = fract(g.x / 0.16) < 0.6 ? VOID : surface_color * 0.6;
		}
		if (p.y > 1.14 && p.y < 1.34) {
			color = fract((p.x + p.y) / 0.6) < 0.5 ? accent_color * (0.65 + noise(p * 9.0) * 0.3) : surface_color * 0.3;
		}
		// Rust where water stands.
		color = mix(color, vec3(0.13, 0.055, 0.028), smoothstep(0.66, 0.82, noise(p * 0.8 + 31.0)) * 0.55);
	} else {
		vec2 p = face_coords();
		float grain = 0.85 + noise(p * 4.0) * 0.2 + noise(p * 19.0) * 0.1;
		if (p.y < 0.2) {
			color = surface_color * (p.y < 0.06 ? 1.5 : 1.1) * grain;
		} else if (p.y < 0.72) {
			color = face_color * (p.y < 0.28 || p.y > 0.64 ? 1.7 : 1.05) * grain;
			vec2 rivet = vec2(mod(p.x, 0.4) - 0.2, p.y - 0.46);
			color = length(rivet) < 0.04 ? surface_color * 1.25 : color;
			color *= 1.0 - joints(vec2(p.x, 0.5), vec2(3.0, 1.0), 0.02) * 0.6;
		} else {
			color = VOID + face_color * 0.16 * grain;
			// Braces, posts and pipes.
			float span = mod(p.x, 3.0);
			float drop = clamp((p.y - 0.72) / 2.3, 0.0, 1.0);
			if (p.y < 3.05 && (abs(span - drop * 3.0) < 0.085 || abs(span - 3.0 + drop * 3.0) < 0.085)) {
				color = face_color * 0.95 * grain;
			}
			if (span < 0.16 || span > 2.84) {
				color = face_color * (span < 0.07 ? 1.5 : 1.1) * grain;
			}
			if (abs(p.y - 3.15) < 0.13) {
				color = face_color * (p.y < 3.1 ? 1.6 : 0.95) * grain;
			}
			float pipe = p.y - 2.35;
			if (abs(pipe) < 0.16) {
				color = mix(face_color, accent_color, 0.22) * (1.25 - (pipe + 0.16) * 2.4) * grain;
				color *= fract(p.x / 2.2) < 0.07 ? 1.6 : 1.0;
			}
			if (p.y > 3.3) {
				color = face_color * 0.55 * grain * (1.0 - joints(p, vec2(4.0, 1.6), 0.04) * 0.5);
			}
		}
		color *= p.y < 0.2 ? 1.0 : depth_shade(p.y);
		color = cliff(p, color);
	}
	ALBEDO = finished(color, 1.0);
	ROUGHNESS = 0.82;
}
