// The ruined building that stands over an underground zone, shared by the zone ceilings. Flat, in the
// zone's face color.
const vec3 VOID = vec3(0.006, 0.007, 0.016);
const vec3 AMBER = vec3(0.55, 0.3, 0.075);

// window bays between pilasters, floor bands and torn breaches.
vec3 facade(vec2 p, float grain) {
	float storey = floor(p.y / 2.0);
	float sy = mod(p.y, 2.0);
	float bay = floor(p.x / 1.5);
	float bx = mod(p.x, 1.5);
	vec3 color = face_color * (0.78 + hash(vec2(floor(p.x / 4.5), storey)) * 0.2) * grain;
	float pier = mod(p.x, 4.5);
	if (pier < 0.26) {
		color = face_color * (pier < 0.05 ? 1.45 : 1.12) * grain;
	}
	if (sy < 0.24) {
		color = face_color * (sy > 0.18 ? 1.55 : 1.15) * grain;
	}
	if (bx > 0.34 && bx < 1.22 && sy > 0.62 && sy < 1.68 && pier > 0.3) {
		float kind = hash(vec2(bay, storey + 3.0));
		vec2 w = vec2(bx - 0.34, sy - 0.62);
		bool frame = w.x < 0.05 || w.x > 0.83 || w.y < 0.07 || w.y > 1.0 || abs(w.x - 0.44) < 0.025;
		if (kind < 0.14) {
			color = vec3(0.075, 0.045, 0.028) * grain * (fract((w.y + w.x * 0.25) / 0.22) < 0.12 ? 0.4 : 1.0);
		} else if (kind > 0.93) {
			color = AMBER * (0.6 + hash(vec2(bay, storey)) * 0.5) * (w.y > 0.75 ? 0.55 : 1.0);
		} else {
			// Dark panes, with a slant of moonlight on the ones that are left.
			float left = step(0.42, noise(w * 5.0 + vec2(bay, storey) * 7.0));
			color = VOID + vec3(0.025, 0.04, 0.085) * left * (1.0 + step(0.9, fract((w.x + w.y) / 0.9)));
		}
		color = frame ? face_color * 1.3 * grain : color;
	}
	// The sill under each window.
	if (bx > 0.28 && bx < 1.28 && sy > 0.54 && sy <= 0.62) {
		color = face_color * 1.5 * grain;
	}
	// Where the collapse opened it: floors and bare columns inside.
	float breach = noise(p * vec2(0.26, 0.34) + vec2(13.0, 5.0)) + noise(p * 2.6) * 0.09;
	if (breach > 0.74) {
		color = VOID + face_color * 0.09 * step(0.5, noise(p * 1.7));
		if (sy < 0.16) {
			color = face_color * (sy > 0.11 ? 1.4 : 0.8) * grain;
		}
		if (pier < 0.14) {
			color = face_color * 0.6 * grain;
		}
		if (abs(fract(p.x / 0.37) - 0.5) < 0.04 && sy > 1.6 - noise(vec2(p.x * 3.0, storey)) * 0.9) {
			color = vec3(0.09, 0.038, 0.024);
		}
	} else if (breach > 0.71) {
		color = face_color * 1.35 * grain;
	}
	return color;
}

// The shell of a way out, over a climbing ceiling: poured concrete with no windows, since a building
// cut off by the slope would seem to start in mid air. `p` follows the slope; `along` is world X.
vec3 exit_shell(vec2 p, float along, float from_x, float grain) {
	vec2 size = vec2(2.6, 1.4);
	vec3 color = face_color * (0.62 + hash(floor(p / size)) * 0.14 + noise(p * 1.3) * 0.12) * grain;
	color *= 1.0 - joints(p, size, 0.028) * 0.45 - cracks(p * 0.8) * 0.2;
	color *= 1.0 - smoothstep(0.55, 0.9, noise(vec2(along * 3.0, p.y * 0.3))) * 0.22;
	// The corner pier that closes the building standing beside it.
	float corner = along - from_x;
	if (corner < 0.3) {
		color = face_color * (corner < 0.06 ? 1.45 : 1.05) * grain;
	}
	return color * mix(1.0, 0.6, smoothstep(1.0, 8.0, p.y));
}
