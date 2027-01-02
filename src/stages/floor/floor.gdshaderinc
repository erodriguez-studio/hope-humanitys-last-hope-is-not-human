// Shared by the zone floors.
render_mode fog_disabled, specular_disabled;


#include "res://src/shared/rendering/surface.gdshaderinc"
#include "res://src/shared/rendering/wear.gdshaderinc"

uniform float top_y;
// How much the walking surface drops per unit of X, from `slope_from_x`; 0 for level ground.
uniform float slope = 0.0;
uniform float slope_from_x = 0.0;
// 1 where a long drop can put the depths of a face in view.
uniform float cliffs = 0.0;

bool is_top() {
	return normalize(world_normal).y > 0.5;
}

// Along the face and down from the walking surface; side faces of pits run along Z.
vec2 face_coords() {
	float along = abs(world_normal.x) > 0.5 ? world_position.z : world_position.x;
	return vec2(along, top_y - max(world_position.x - slope_from_x, 0.0) * slope - world_position.y);
}

// The deeper the face, the darker, so the walking edge stands out and a pit reads as deep.
float depth_shade(float depth) {
	return mix(1.0, 0.45, smoothstep(0.2, 4.5, depth)) * mix(1.0, 0.55, smoothstep(4.5, 10.0, depth));
}

// What holds the ground up, seen only down a long drop: beams, ribs and a lamp now and then, so a
// tall face reads as built and not as a hole.
vec3 cliff(vec2 p, vec3 color) {
	float deep = cliffs * smoothstep(4.2, 5.6, p.y);
	if (deep <= 0.0) {
		return color;
	}
	vec3 steel = mix(face_color, surface_color, 0.35);
	vec3 built = steel * (0.55 + noise(p * 3.0) * 0.12 + noise(p * 0.6) * 0.1);
	vec2 cell = vec2(mod(p.x, 4.0), mod(p.y - 5.0, 4.0));
	built *= 1.0 - joints(p, vec2(1.0, 2.0), 0.012) * 0.3;
	built = cell.x < 0.3 ? steel * (cell.x < 0.08 ? 1.0 : 0.7) : built;
	built = cell.y < 0.24 ? steel * (cell.y < 0.07 ? 1.55 : 0.85) : built;
	built = cell.y >= 0.24 && cell.y < 0.4 ? built * 0.45 : built;
	if (abs(cell.x - 2.15) < 0.24 && abs(cell.y - 0.95) < 0.06 && hash(floor(vec2(p.x, p.y - 5.0) / 4.0)) > 0.5) {
		built = accent_color * 1.1;
	}
	return mix(color, built, deep);
}

// Irregular stones one unit across: x is the stone's own random value, y its distance to the joint.
vec2 stones(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float near = 8.0;
	float next = 8.0;
	float id = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 o = vec2(float(x), float(y));
			vec2 c = o + vec2(hash(i + o), hash(i + o + 19.7)) - f;
			float d = length(c);
			if (d < near) {
				next = near;
				near = d;
				id = hash(i + o + 5.3);
			} else {
				next = min(next, d);
			}
		}
	}
	return vec2(id, next - near);
}

// The finish of this floor, weathered as far as `amount`, with water runs down its faces.
vec3 finished(vec3 color, float amount) {
	bool top = is_top();
	vec2 p = top ? world_position.xz : face_coords();
	color = weathered(p, color, max(fwidth(p.x), fwidth(p.y)), amount);
	return top ? color : drips(p, color, amount * 0.6);
}
