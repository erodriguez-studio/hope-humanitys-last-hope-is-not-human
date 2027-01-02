shader_type spatial;
// Metro: concrete panels and light strips under the roof. Its face is a cut through the ground over
// the station, roof slab, backfill and street, with the collapsed building standing on top. Flat.
#include "res://src/stages/ceiling/ceiling.gdshaderinc"
#include "res://src/stages/ceiling/facade.gdshaderinc"

// Top of the roof slab, measured from its lower edge, and the world height of the street over it.
const float SLAB = 0.85;
const float STREET = 0.0;

void fragment() {
	vec3 color;
	if (is_underside()) {
		vec2 p = world_position.xz;
		color = surface_color * (0.8 + hash(floor(p / vec2(2.0, 1.5))) * 0.25 + noise(p * 5.0) * 0.15);
		color *= 1.0 - joints(p, vec2(2.0, 1.5), 0.035) * 0.5;
		// A row of lamps set into the panels; most are dead.
		if (abs(p.y + 0.2) < 0.12 && abs(fract(p.x / 4.0) - 0.5) < 0.2) {
			color = hash(vec2(floor(p.x / 4.0), 3.0)) < 0.45 ? accent_color : color * 0.45;
		}
	} else {
		vec2 p = face_coords();
		float height = world_position.y;
		float grain = 0.86 + noise(p * 3.0) * 0.22 + noise(p * 17.0) * 0.1;
		if (p.y < 0.18) {
			color = face_color * (p.y > 0.13 ? 1.7 : 1.25) * grain;
		} else if (p.y < SLAB) {
			// The roof slab, with the ends of its bars.
			color = face_color * (p.y > SLAB - 0.09 ? 1.3 : 0.95) * grain;
			color *= 1.0 - joints(p - vec2(0.0, 0.5), vec2(4.0, 6.0), 0.025) * 0.55 - cracks(p * 0.9) * 0.25;
			vec2 bar = vec2(mod(p.x, 0.5) - 0.25, p.y - 0.42);
			color = length(bar) < 0.04 ? vec3(0.06, 0.025, 0.018) : color;
		} else if (slope > 0.0) {
			color = exit_shell(p, world_position.x, slope_from_x, grain);
		} else if (height < STREET - 0.5) {
			// Backfill, with a drain laid in it.
			color = face_color * (0.34 + noise(p * 2.0) * 0.2 + noise(p * 14.0) * 0.18) * vec3(1.25, 1.0, 0.85);
			if (noise(p * 4.0 + 9.0) > 0.66) {
				color = face_color * 0.62 * grain;
			}
			float pipe = height - STREET + 1.35;
			if (abs(pipe) < 0.13 && noise(vec2(p.x * 0.12, 2.0)) > 0.38) {
				color = vec3(0.075, 0.038, 0.028) * (pipe > 0.04 ? 1.8 : 1.0) * (mod(p.x, 1.7) < 0.1 ? 1.6 : 1.0);
			}
		} else if (height < STREET + 0.12) {
			color = height < STREET - 0.14 ? face_color * 0.85 * grain : face_color * (height > STREET + 0.05 ? 1.9 : 0.45);
		} else {
			color = facade(vec2(p.x, height - STREET - 0.12), grain) * mix(1.0, 0.7, smoothstep(1.0, 9.0, height));
		}
		if (p.y < SLAB || height < STREET) {
			color *= 1.0 - smoothstep(0.55, 0.9, noise(vec2(p.x * 3.0, p.y * 0.3))) * 0.3;
		}
	}
	ALBEDO = finished(color, 0.8);
}
