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

// 1 on the joints of a grid of `size` slabs, `width` thick, smoothed to the pixel.
float joints(vec2 p, vec2 size, float width) {
	vec2 d = (0.5 - abs(fract(p / size) - 0.5)) * size;
	vec2 aa = fwidth(p);
	vec2 line = 1.0 - smoothstep(vec2(width) - aa, vec2(width) + aa, d);
	return max(line.x, line.y);
}

// Thin irregular cracks.
float cracks(vec2 p) {
	float n = noise(p * 0.9) + noise(p * 2.7) * 0.35;
	return 1.0 - smoothstep(0.0, 0.025, abs(n - 0.67));
}
