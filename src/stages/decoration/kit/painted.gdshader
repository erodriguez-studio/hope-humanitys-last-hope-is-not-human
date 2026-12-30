shader_type spatial;
// Painted scenery in the finish of the backdrops: moonlit tops and edges, cool shade, grime and rain
// runs. The sun is ignored so it never tints them; lamps still light them.
render_mode fog_disabled, specular_disabled, ambient_light_disabled;

#include "res://src/shared/rendering/noise.gdshaderinc"

uniform vec3 color : source_color;
// Strength of the blotches, the rain runs and the rust patches.
uniform float grime = 0.2;
uniform float streaks = 0.3;
uniform float rust = 0.0;
uniform vec3 rust_color : source_color = vec3(0.34, 0.17, 0.11);
uniform vec3 haze_color : source_color = vec3(0.14, 0.15, 0.36);
// How much of the haze what stands far behind the route takes.
uniform float haze = 0.4;
// World height where the piece meets the ground, to darken its foot.
instance uniform float ground_y = -1000.0;

varying vec3 world_position;
varying vec3 world_normal;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(world_normal);
	vec3 a = abs(n);
	vec2 p = a.z >= max(a.x, a.y) ? world_position.xy : (a.x >= a.y ? world_position.zy : world_position.xz);
	// Moon from the upper left, in flat painted steps.
	float lit = dot(n, vec3(-0.445, 0.741, 0.494));
	float tone = lit > 0.8 ? 1.9 : (lit > 0.6 ? 1.45 : (lit > 0.3 ? 1.0 : (lit > -0.1 ? 0.66 : 0.4)));
	vec3 result = color * tone;
	if (lit > 0.6) {
		result = mix(result, result * vec3(0.8, 1.0, 1.4), 0.7);
	}
	float blotch = noise(p * 1.4) * 0.6 + noise(p * 6.0) * 0.4;
	result *= 1.0 + (blotch - 0.5) * 2.0 * grime;
	if (a.y < 0.7) {
		result *= 1.0 - smoothstep(0.56, 0.86, noise(vec2(p.x * 8.0, p.y * 0.6))) * streaks;
	}
	if (rust > 0.0) {
		float stain = noise(p * 2.4 + 4.0) * 0.7 + noise(p * 9.0) * 0.3;
		vec3 oxide = rust_color * tone * (0.6 + noise(p * 17.0) * 0.6);
		result = mix(result, oxide, smoothstep(1.0 - rust, 1.08 - rust, stain));
	}
	result *= mix(0.5, 1.0, smoothstep(0.0, 0.45, world_position.y - ground_y));
	result = mix(result, haze_color, smoothstep(2.5, 9.0, -world_position.z) * haze);
	ALBEDO = result;
	EMISSION = result;
}

void light() {
	if (!LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
	}
}
