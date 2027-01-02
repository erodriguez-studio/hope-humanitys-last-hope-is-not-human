shader_type spatial;
// Sewers: old brickwork under the roof. Its face is a cut through what is over the tunnel, stone
// lintel and poured concrete above it. Flat.
#include "res://src/stages/ceiling/ceiling.gdshaderinc"
#include "res://src/stages/ceiling/facade.gdshaderinc"

// Top of the lintel, measured from its lower edge, and the world height of the street.
const float LINTEL = 0.52;
const float STREET = 0.0;

// Running bond, one brick `size` big.
float bond(vec2 p, vec2 size) {
	return joints(p + vec2(step(1.0, mod(p.y / size.y, 2.0)) * size.x * 0.5, 0.0), size, 0.016);
}

void fragment() {
	bool under = is_underside();
	vec3 color;
	if (under) {
		vec2 p = world_position.xz;
		vec2 size = vec2(0.6, 0.26);
		vec2 offset = vec2(step(1.0, mod(p.y / size.y, 2.0)) * 0.3, 0.0);
		color = surface_color * (0.7 + hash(floor((p + offset) / size)) * 0.55 + noise(p * 9.0) * 0.15);
		color *= 1.0 - bond(p, size) * 0.55;
		float moss = smoothstep(0.66, 0.9, noise(p * vec2(1.4, 1.1) + 11.0)) * 0.6;
		color = mix(color, accent_color * (0.25 + noise(p * 14.0) * 0.35), moss);
	} else {
		vec2 p = face_coords();
		float height = world_position.y;
		float grain = 0.86 + noise(p * 3.0) * 0.22 + noise(p * 17.0) * 0.1;
		if (p.y < 0.14) {
			color = face_color * (p.y > 0.1 ? 1.9 : 1.45) * grain;
		} else if (p.y < LINTEL) {
			// The stones the roof rests on, all the way up the way out.
			color = face_color * (1.05 + hash(vec2(floor(p.x / 0.9), 5.0)) * 0.35) * grain;
			color *= 1.0 - joints(vec2(p.x, 0.5), vec2(0.9, 1.0), 0.03) * 0.55 - cracks(p * 2.0) * 0.2;
		} else {
			// One plain wall all the way up, the same as over the way out.
			color = exit_shell(p, world_position.x, -100000.0, grain);
		}
		if (height < STREET) {
			float damp = smoothstep(0.62, 0.86, noise(p * vec2(1.6, 1.3) + 5.0));
			color = mix(color, accent_color * (0.22 + noise(p * 14.0) * 0.25), damp * 0.6);
			color *= 1.0 - smoothstep(0.55, 0.9, noise(vec2(p.x * 3.0, p.y * 0.3))) * 0.28;
		}
	}
	ALBEDO = finished(color, 0.8);
}
