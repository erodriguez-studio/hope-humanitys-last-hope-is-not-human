shader_type spatial;
// A block standing on the ground or hung over it: a plated steel plinth with a lit lip, a hazard band,
// recessed bays and corner posts, so it reads as a thing to jump on and not as buried ground.
#include "res://src/stages/floor/floor.gdshaderinc"

const float POST = 0.22;
const float STOREY = 2.4;
const vec3 VOID = vec3(0.008, 0.009, 0.016);

// Left edge and size of the block.
uniform float from_x;
uniform float wide = 6.0;
uniform float tall = 2.0;

// A rivet head, lit from the upper left; 0 away from it.
float rivet(vec2 at, float radius) {
	if (length(at) > radius) {
		return 0.0;
	}
	return at.x + at.y < 0.0 ? 1.7 : 0.55;
}

// What a bay carries: louvres, a cross brace, a hatch or ribs with a plate. `p` is from its middle.
vec3 fitting(vec3 color, vec3 body, vec2 p, vec2 size, float kind) {
	vec2 half_size = size / 2.0;
	if (kind < 0.25) {
		if (abs(p.x) < half_size.x * 0.62 && abs(p.y) < half_size.y * 0.6) {
			float slat = fract(p.y / 0.15);
			color = slat < 0.45 ? VOID : body * (slat < 0.62 ? 1.5 : 0.95);
		}
	} else if (kind < 0.5) {
		float lean = half_size.y / half_size.x;
		float one = (p.y - p.x * lean) / sqrt(1.0 + lean * lean);
		float two = (p.y + p.x * lean) / sqrt(1.0 + lean * lean);
		float near = min(abs(one), abs(two));
		if (near < 0.075) {
			float side = abs(one) < abs(two) ? one : two;
			color = body * (side < 0.0 ? 1.3 : 0.75);
		}
		color = length(p) < 0.13 ? body * (p.x + p.y < 0.0 ? 1.55 : 0.85) : color;
	} else if (kind < 0.75) {
		vec2 door = vec2(min(0.55, half_size.x * 0.6), half_size.y * 0.72);
		vec2 d = abs(p) - door;
		if (max(d.x, d.y) < 0.0) {
			color = body * (max(d.x, d.y) > -0.045 ? (p.x * door.y + p.y * door.x < 0.0 ? 1.5 : 0.5) : 0.98);
			vec2 grip = p - vec2(door.x * 0.55, 0.0);
			if (abs(grip.x) < 0.035 && abs(grip.y) < 0.14) {
				color = surface_color * 1.9;
			}
		}
	} else {
		if (abs(p.x) < half_size.x - 0.18) {
			float rib = mod(p.x, 0.36);
			color = rib < 0.09 ? body * 1.18 : (rib < 0.14 ? body * 0.55 : color);
		}
		if (abs(p.x) < 0.34 && abs(p.y) < 0.14) {
			color = accent_color * (abs(p.y) > 0.1 || abs(p.x) > 0.3 ? 0.45 : 0.9);
			color = abs(p.y) < 0.035 && abs(p.x) < 0.24 && fract(p.x / 0.11) < 0.65 ? VOID : color;
		}
	}
	return color;
}

void fragment() {
	vec3 color;
	vec3 body = mix(face_color * 1.6, surface_color, 0.55);
	if (is_top()) {
		vec2 p = world_position.xz;
		color = surface_color * (0.92 + noise(p * 3.0) * 0.16);
		color *= 1.0 - joints(p - vec2(from_x, 0.0), vec2(1.5, 1.5), 0.028) * 0.55;
		color *= corner_bolts(p - vec2(from_x, 0.0), vec2(1.5, 1.5), 0.13, 0.033, fwidth(p.x));
		if (p.y > 1.14 && p.y < 1.34) {
			color = fract((p.x + p.y) / 0.6) < 0.5 ? accent_color * 0.8 : surface_color * 0.3;
		}
	} else if (normalize(world_normal).y < -0.5) {
		color = body * 0.45 * (1.0 - joints(world_position.xz, vec2(1.0, 1.5), 0.05) * 0.5);
	} else {
		bool side = abs(world_normal.x) > 0.5;
		float along = side ? world_position.z + 4.5 : world_position.x - from_x;
		float width = side ? 6.0 : wide;
		float down = top_y - world_position.y;
		float grain = 0.9 + noise(vec2(along, down) * 5.0) * 0.14 + noise(vec2(along, down) * 23.0) * 0.08;
		float bays = max(1.0, floor((width - POST * 2.0) / 1.8 + 0.5));
		float bay = (width - POST * 2.0) / bays;
		float storeys = max(1.0, floor(tall / STOREY + 0.5));
		float storey = tall / storeys;
		float column = clamp(floor((along - POST) / bay), 0.0, bays - 1.0);
		float level = clamp(floor(down / storey), 0.0, storeys - 1.0);
		vec2 cell = vec2(along - POST - column * bay, down - level * storey);

		color = body;
		// The recessed plate of this bay: shadowed under its top and left edges, lit on the others.
		float head = level < 0.5 ? 0.46 : 0.16;
		float foot = level > storeys - 1.5 ? 0.3 : 0.14;
		vec2 low = vec2(0.1, head);
		vec2 high = vec2(bay - 0.1, storey - foot);
		if (cell.x > low.x && cell.x < high.x && cell.y > low.y && cell.y < high.y) {
			color = body * 0.78;
			vec2 middle = (low + high) / 2.0;
			float kind = hash(vec2(column + floor(from_x), level * 7.0 + 2.0));
			color = fitting(color, body, cell - middle, high - low, kind);
			color *= cell.x < low.x + 0.05 || cell.y < low.y + 0.06 ? 0.42 : 1.0;
			color = cell.x > high.x - 0.045 || cell.y > high.y - 0.045 ? body * 1.45 : color;
			vec2 corner = min(cell - low, high - cell) - 0.12;
			float head_light = rivet(corner, 0.042);
			color = head_light > 0.0 ? body * head_light : color;
		}
		// Beams between storeys.
		if (level > 0.5 && cell.y < 0.1) {
			color = body * (cell.y < 0.045 ? 1.6 : 0.6);
		}
		// Corner posts, lit on the left one.
		if (along < POST || along > width - POST) {
			bool left = along < POST;
			float across = left ? along : along - (width - POST);
			color = body * (left ? 1.25 : 0.72);
			color *= across < 0.035 ? 1.3 : (across > POST - 0.035 ? 0.6 : 1.0);
			float bolt = rivet(vec2(across - POST / 2.0, mod(down, 0.55) - 0.3), 0.04);
			color = bolt > 0.0 ? body * bolt : color;
			// Tall ones carry a lamp strip down the left post.
			if (left && tall > 4.0 && abs(across - POST / 2.0) < 0.04 && abs(fract(down / STOREY) - 0.5) < 0.22) {
				color = accent_color * 1.5;
			}
		}
		// Grime running from the lip, and rust where it meets the ground.
		color *= 1.0 - smoothstep(0.56, 0.86, noise(vec2(along * 3.2, down * 0.8) + from_x)) * 0.22;
		color = mix(color, vec3(0.09, 0.038, 0.02),
				smoothstep(tall - 0.75, tall, down) * smoothstep(0.45, 0.75, noise(vec2(along * 1.7, down * 3.0))) * 0.6);
		// Hazard band under the lip.
		if (down > 0.17 && down < 0.36) {
			color = fract((along + down) / 0.42) < 0.5 ? accent_color * (0.75 + noise(vec2(along, down) * 9.0) * 0.3) : VOID * 2.0;
		}
		// The lip, then the kick plate.
		if (down < 0.17) {
			color = surface_color * (down < 0.05 ? 1.75 : (down < 0.135 ? 1.15 : 0.4));
			float bolt = rivet(vec2(mod(along, 0.5) - 0.25, down - 0.09), 0.033);
			color = bolt > 0.0 ? surface_color * bolt : color;
		}
		if (down > tall - 0.14) {
			color = body * (down > tall - 0.11 ? 0.34 : 1.2);
		}
		color *= grain * mix(1.0, 0.82, smoothstep(tall - 0.9, tall, down));
	}
	ALBEDO = finished(color, 1.0);
	ROUGHNESS = 0.82;
}
