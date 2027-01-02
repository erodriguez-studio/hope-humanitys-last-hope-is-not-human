shader_type spatial;
// Broken street: patched asphalt with a worn lane line and a paved sidewalk behind the curb. Its face
// is a cut through the road: layers of asphalt, gravel, fill, clay and bedrock that wander along the
// route, with whatever was buried under this stretch of it.
#include "res://src/stages/floor/floor.gdshaderinc"

const float CURB_Z = -1.5;
// Length of the stretch that has one buried thing of its own.
const float STRETCH = 7.0;
const vec3 VOID = vec3(0.004, 0.004, 0.01);

// Where the road leaves the route toward the back: the X the turn starts at, the X the ground ends at
// and the radius of the turn. All zero leaves it running straight.
uniform vec3 road_end = vec3(0.0);
// Where the road comes in from the back: the X the ground starts at, the X the turn ends at and its
// radius. All zero leaves it running straight.
uniform vec3 road_start = vec3(0.0);
// For a road built as a strip of its own: UV is the distance along it and across it.
uniform bool ribbon = false;

vec3 road(vec2 p) {
	vec3 color = surface_color * (0.8 + noise(p * 14.0) * 0.45 + noise(p * 0.6) * 0.15);
	// Repairs a shade off, with a tarred seam around them.
	vec2 cell = floor(p / vec2(3.7, 1.3));
	if (hash(cell + 2.0) > 0.74) {
		vec2 at = abs(fract(p / vec2(3.7, 1.3)) - 0.5) * vec2(3.7, 1.3);
		if (at.x < 1.3 && at.y < 0.5) {
			color *= 0.68 + hash(cell) * 0.2;
			color *= at.x > 1.25 || at.y > 0.45 ? 0.5 : 1.0;
		}
	}
	float dash = step(fract(p.x / 2.4), 0.55) * (1.0 - step(0.09, abs(p.y)));
	color = mix(color, vec3(0.55, 0.55, 0.5), dash * smoothstep(0.3, 0.6, noise(p * 6.0)));
	color *= 1.0 - cracks(p) * 0.6;
	// Potholes, with their broken rim.
	float pit = noise(p * vec2(1.1, 1.7) + 23.0) + noise(p * 8.0) * 0.14;
	color *= pit > 0.92 ? 0.35 : (pit > 0.87 ? 1.35 : 1.0);
	float lid = length(vec2(mod(p.x + 4.0, 13.0) - 6.5, (p.y - 0.75) * 1.25));
	if (lid < 0.46) {
		color = surface_color * (lid > 0.38 || fract(lid / 0.11) < 0.3 ? 0.55 : 1.25);
	}
	return color;
}

vec3 sidewalk(vec2 p) {
	vec3 color = accent_color * (0.65 + noise(p * 7.0) * 0.2);
	vec2 slab = floor(p / vec2(1.1, 0.75));
	color *= 0.85 + hash(slab) * 0.3;
	if (hash(slab + 31.0) > 0.9) {
		color = face_color * (0.6 + noise(p * 16.0) * 0.7);
	}
	return color * (1.0 - joints(p, vec2(1.1, 0.75), 0.025) * 0.5 - cracks(p * 1.3) * 0.35);
}

// Torn-up ground where the road no longer is: gravel and tipped slabs of asphalt.
vec3 rubble(vec2 p) {
	vec2 stone = stones(p / 0.2);
	vec3 color = mix(face_color, surface_color, 0.6) * (0.45 + stone.x * 0.55) * (stone.y < 0.1 ? 0.5 : 1.0);
	vec2 slab = stones(p / 0.75 + 11.0);
	if (slab.x > 0.66 && slab.y > 0.12) {
		color = surface_color * (0.6 + slab.x * 0.55) * (slab.y < 0.2 ? 1.7 : 1.0);
	}
	return color;
}

// The road past the start of its turn: a quarter circle to the back and straight on from there. Inside
// the turn there is paving, outside it the ground is broken up.
vec3 turning_road(vec2 p) {
	float radius = road_end.z;
	vec2 from_centre = p - vec2(road_end.x, -radius);
	// The road's own coordinates: along it, and across it toward the outside of the turn.
	vec2 q = vec2(road_end.x + radius * atan(from_centre.x, from_centre.y), length(from_centre) - radius);
	if (p.y < -radius) {
		q = vec2(road_end.x + radius * 1.5708 - radius - p.y, from_centre.x - radius);
	}
	float ragged = (noise(p * 2.3) - 0.5) * 0.45 + (noise(p * 7.0) - 0.5) * 0.18;
	float outside = q.y - 1.5 + ragged;
	if (outside > 0.0) {
		return rubble(p) * (outside < 0.12 ? 0.45 : 1.0);
	}
	if (outside > -0.08) {
		return accent_color * 0.6;
	}
	return q.y > CURB_Z ? road(q) : sidewalk(p);
}

// The road before the end of its turn: it comes straight from the back and a quarter circle brings it
// onto the route. Paving on both sides of it.
vec3 arriving_road(vec2 p) {
	float radius = road_start.z;
	vec2 from_centre = p - vec2(road_start.y, -radius);
	// The road's own coordinates: along it, and across it toward the outside of the turn.
	vec2 q = vec2(road_start.y - radius * atan(-from_centre.x, from_centre.y), length(from_centre) - radius);
	if (p.y < -radius) {
		q = vec2(road_start.y - radius * 1.5708 + radius + p.y, -from_centre.x - radius);
	}
	if (abs(q.y) < 1.5) {
		return road(q);
	}
	return sidewalk(p) * (abs(q.y) < 1.62 ? 1.25 : 1.0);
}

// Draws over `color` what is buried at p, x along the cut and y down from the road.
vec3 buried(vec2 p, vec3 color, float grain) {
	float segment = floor((p.x + 3.0) / STRETCH);
	float pick = hash(vec2(segment, 17.0));
	vec2 q = vec2(mod(p.x + 3.0, STRETCH) - STRETCH / 2.0 + (hash(vec2(segment, 5.0)) - 0.5) * 2.2, p.y);
	vec3 concrete = accent_color * 0.62 * grain;
	if (pick < 0.2) {
		// A storm drain cut across.
		float r = length(q - vec2(0.0, 1.35));
		if (r < 0.5) {
			color = r < 0.36 ? VOID : concrete * (q.y < 1.35 ? 1.15 : 0.7);
			color = r < 0.36 && q.y > 1.55 ? vec3(0.02, 0.05, 0.1) : color;
		}
	} else if (pick < 0.38) {
		// Footings of an older building, broken off at the bottom.
		if (abs(q.x) < 1.35 && q.y > 0.9 && q.y < 1.9 + noise(q * 4.0) * 0.6) {
			vec2 size = vec2(0.34, 0.15);
			float row = floor(q.y / size.y);
			vec2 brick = vec2(q.x + mod(row, 2.0) * size.x * 0.5, q.y);
			color = vec3(0.075, 0.032, 0.028) * (0.6 + hash(floor(brick / size)) * 0.7) * grain;
			color *= 1.0 - joints(brick, size, 0.014) * 0.55;
		}
	} else if (pick < 0.5) {
		// A concrete cable trench, its cover gone, with the cables still in it.
		float end = 2.0 + noise(vec2(q.y * 6.0, segment)) * 0.35;
		if (abs(q.x) < end && q.y > 1.0 && q.y < 1.62) {
			color = concrete;
			if (q.y > 1.1 && q.y < 1.52 && abs(q.x) < end - 0.1) {
				color = VOID + face_color * 0.06;
				for (int i = 0; i < 3; i++) {
					float sag = sin(q.x * 1.7 + float(i) * 2.1) * 0.025;
					float d = q.y - (1.19 + float(i) * 0.12 + sag);
					if (abs(d) < 0.042) {
						vec3 sheath = i == 0 ? vec3(0.11, 0.025, 0.02) : (i == 1 ? vec3(0.02, 0.035, 0.09) : vec3(0.09, 0.06, 0.012));
						color = sheath * (d < -0.012 ? 1.8 : 1.0);
					}
				}
			}
		}
	} else if (pick < 0.66) {
		// A brick service vault, long abandoned.
		vec2 c = q - vec2(0.0, 4.6);
		bool hollow = (c.y < 0.0 && length(c) < 1.1) || (c.y >= 0.0 && c.y < 0.9 && abs(c.x) < 1.1);
		bool ring = (c.y < 0.0 && length(c) < 1.4) || (c.y >= 0.0 && c.y < 1.15 && abs(c.x) < 1.4);
		if (hollow) {
			color = VOID + face_color * 0.08 * step(0.75, c.y + noise(q * 3.0) * 0.4);
		} else if (ring) {
			float around = c.y < 0.0 ? atan(c.y, c.x) * 1.4 : c.y;
			color = vec3(0.07, 0.03, 0.028) * grain * (fract(around / 0.2) < 0.12 ? 0.45 : 1.0);
		}
	} else if (pick < 0.84) {
		// Slabs of something demolished and buried where it fell.
		for (int i = 0; i < 3; i++) {
			float turn = (hash(vec2(segment, float(i))) - 0.5) * 1.4;
			vec2 c = q - vec2(float(i) * 0.75 - 0.75, 1.3 + hash(vec2(float(i), segment)) * 0.45);
			c = vec2(c.x * cos(turn) + c.y * sin(turn), c.y * cos(turn) - c.x * sin(turn));
			if (abs(c.x) < 0.55 && abs(c.y) < 0.11) {
				color = concrete * (c.y < -0.06 ? 1.35 : 0.85);
			} else if (abs(c.x) < 0.78 && abs(c.y) < 0.018) {
				color = vec3(0.09, 0.04, 0.024);
			}
		}
	}
	// A water main that runs for a long way before it was cut.
	if (hash(vec2(floor(p.x / 23.0), 41.0)) > 0.45) {
		float d = p.y - 2.75 - (noise(vec2(p.x * 0.15, 1.0)) - 0.5) * 0.5;
		if (abs(d) < 0.17) {
			color = vec3(0.09, 0.042, 0.026) * grain * (d < -0.06 ? 1.7 : (d > 0.08 ? 0.55 : 1.0));
			color *= mod(p.x, 1.9) < 0.12 ? 1.5 : 1.0;
		}
	}
	return color;
}

vec3 cut(vec2 p) {
	float ragged = p.y + (noise(p * 3.0) - 0.5) * 0.16;
	float grain = 0.75 + noise(p * 13.0) * 0.5;
	if (p.y < 0.07) {
		return accent_color;
	}
	if (ragged < 0.3 + noise(vec2(p.x * 0.4, 8.0)) * 0.18) {
		return surface_color * (0.7 + noise(p * 16.0) * 0.5);
	}
	// Each layer's lower edge wanders on its own.
	float gravel = 0.72 + noise(vec2(p.x * 0.33, 2.0)) * 0.4;
	float fill = 1.5 + noise(vec2(p.x * 0.19, 4.0)) * 1.0;
	float clay = 3.1 + noise(vec2(p.x * 0.14, 6.0)) * 1.3;
	float rock = 5.6 + noise(vec2(p.x * 0.11, 9.0)) * 1.6;
	vec3 color;
	if (ragged < gravel) {
		vec2 stone = stones(p / 0.14);
		color = accent_color * (0.24 + stone.x * 0.2) * (stone.y < 0.1 ? 0.75 : 1.0) * (0.85 + noise(p * 14.0) * 0.3);
	} else if (ragged < fill) {
		color = face_color * (0.72 + noise(p * 1.3) * 0.2) * grain;
		vec2 stone = stones(p / 0.3);
		if (stone.x > 0.82 && stone.y > 0.3) {
			color = accent_color * (0.25 + stone.x * 0.2) * grain;
		}
	} else if (ragged < clay) {
		color = face_color * vec3(1.35, 1.05, 0.9) * (0.75 + noise(p * vec2(0.8, 5.0)) * 0.35) * grain;
	} else if (ragged < rock) {
		color = face_color * 0.68 * grain;
		vec2 stone = stones(p / 0.55);
		if (stone.x > 0.7 && stone.y > 0.18) {
			color = face_color * (0.9 + stone.x * 0.45) * grain;
		}
	} else {
		vec2 stone = stones(p * vec2(0.55, 0.95) + vec2(0.0, noise(vec2(p.x * 0.3, 1.0))));
		color = face_color * vec3(0.8, 0.85, 1.15) * (0.6 + stone.x * 0.6) * grain;
		color *= stone.y < 0.07 ? 0.35 : (stone.y < 0.13 ? 1.35 : 1.0);
	}
	return buried(p, color, grain) * depth_shade(p.y);
}

void fragment() {
	vec3 color;
	if (ribbon) {
		color = road(UV);
	} else if (is_top()) {
		vec2 p = world_position.xz;
		if (road_end.y > 0.0 && world_position.y < top_y - max(world_position.x - slope_from_x, 0.0) * slope - 0.5) {
			// What lies under the layer that fell away.
			color = rubble(p) * 0.55;
		} else if (road_end.y > 0.0 && p.x > road_end.x) {
			color = turning_road(p);
		} else if (road_start.y > 0.0 && p.x < road_start.y) {
			color = arriving_road(p);
		} else {
			color = p.y > CURB_Z ? road(p) : sidewalk(p);
		}
	} else {
		color = cut(face_coords());
	}
	ALBEDO = finished(color, 0.35);
	ROUGHNESS = 0.95;
}
