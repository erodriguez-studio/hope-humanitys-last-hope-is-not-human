// Shared by the zone ceilings. Unshaded: the stage light comes from above and would leave them black.
render_mode unshaded, fog_disabled;

#include "res://src/shared/rendering/surface.gdshaderinc"

uniform float bottom_y;
// How much the lower edge climbs per unit of X, from `slope_from_x`; 0 for a level ceiling.
uniform float slope = 0.0;
uniform float slope_from_x = 0.0;

bool is_underside() {
	return normalize(world_normal).y < -0.5;
}

// Along the face and up from its lower edge.
vec2 face_coords() {
	float along = abs(world_normal.x) > 0.5 ? world_position.z : world_position.x;
	return vec2(along, world_position.y - bottom_y - max(world_position.x - slope_from_x, 0.0) * slope);
}

// The higher the face, the darker, so the lower edge stands out.
float height_shade(float height) {
	return mix(1.0, 0.55, smoothstep(0.3, 5.0, height));
}
