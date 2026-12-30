// Shared by the zone floors.
render_mode fog_disabled, specular_disabled;


#include "res://src/shared/rendering/surface.gdshaderinc"

uniform float top_y;
// How much the walking surface drops per unit of X, from `slope_from_x`; 0 for level ground.
uniform float slope = 0.0;
uniform float slope_from_x = 0.0;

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
