// Shared by floors and ceilings: zone colors, world coordinates, noise and joint lines.
uniform vec3 surface_color : source_color;
uniform vec3 face_color : source_color;
uniform vec3 accent_color : source_color;

#include "res://src/shared/rendering/noise.gdshaderinc"

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

// 1 on the joints of a grid of `size` slabs, `width` thick, smoothed to the pixel. The slabs are bevelled
// beside them: below 0 on the edges that catch the light, from the upper left, and above it on the
// ones turned away. +y runs down the surface unless UPWARD is defined.
float joints(vec2 p, vec2 size, float width) {
	vec2 from = fract(p / size) * size;
	vec2 d = min(from, size - from);
	vec2 aa = fwidth(p);
	vec2 line = 1.0 - smoothstep(vec2(width) - aa, vec2(width) + aa, d);
	float lip = min(0.05, width * 2.2);
	vec2 bevel = (1.0 - smoothstep(vec2(width + lip) - aa, vec2(width + lip) + aa, d)) * (1.0 - line);
	vec2 lit = step(from, size - from);
#ifdef UPWARD
	lit.y = 1.0 - lit.y;
#endif
	bevel *= mix(vec2(0.55), vec2(-0.75), lit);
	float seam = max(line.x, line.y);
	return seam + clamp(bevel.x + bevel.y, -0.75, 0.55) * (1.0 - seam);
}

// Thin irregular cracks.
float cracks(vec2 p) {
	float n = noise(p * 0.9) + noise(p * 2.7) * 0.35;
	return 1.0 - smoothstep(0.0, 0.025, abs(n - 0.67));
}
