shader_type spatial;
// Painted scenery in the finish of the backdrops: moonlit tops and edges, cool shade, grime and rain
// runs. The sun is ignored so it never tints them; lamps still light them.
render_mode fog_disabled, specular_disabled, ambient_light_disabled;

#define UPWARD
#include "res://src/shared/rendering/noise.gdshaderinc"
#include "res://src/shared/rendering/wear.gdshaderinc"

// Strength of the blotches, the rain runs and the rust patches.
uniform float grime = 0.2;
uniform float streaks = 0.3;
uniform float rust = 0.0;
uniform vec3 rust_color : source_color = vec3(0.34, 0.17, 0.11);
uniform vec3 haze_color : source_color = vec3(0.14, 0.15, 0.36);
// How much of the haze what stands far behind the route takes.
uniform float haze = 0.4;
// The tint of what the light reaches and how hard the steps are: the night of Stage 00 unless a stage sets its own.
uniform vec3 key_color = vec3(0.8, 1.0, 1.4);
uniform float key_mix = 0.7;
uniform float contrast = 1.0;
// World height where the piece meets the ground, to darken its foot.
instance uniform float ground_y = -1000.0;

varying vec3 world_position;
varying vec3 world_normal;
varying vec3 paint;

void vertex() {
	// The colour of the part, stored on its vertices as written: linearised like a source_color.
	paint = OUTPUT_IS_SRGB ? COLOR.rgb : mix(COLOR.rgb / 12.92, pow((COLOR.rgb + 0.055) / 1.055, vec3(2.4)), step(0.04045, COLOR.rgb));
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_normal = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(world_normal);
	vec3 a = abs(n);
	vec2 p = a.z >= max(a.x, a.y) ? world_position.xy : (a.x >= a.y ? world_position.zy : world_position.xz);
	// Moon from the upper left, falling off smoothly over what turns from it.
	vec3 moon = vec3(-0.445, 0.741, 0.494);
	float lit = dot(n, moon);
	float tone = mix(0.4, 0.66, smoothstep(-0.3, 0.15, lit));
	tone = mix(tone, 1.0, smoothstep(0.15, 0.45, lit));
	tone = mix(tone, 1.45, smoothstep(0.55, 0.74, lit));
	tone = mix(tone, 1.9, smoothstep(0.74, 0.96, lit));
	tone = 1.0 + (tone - 1.0) * contrast;
	vec3 result = paint * tone;
	if (lit > 0.6) {
		result = mix(result, result * key_color, key_mix);
	}
	float blotch = noise(p * 1.4) * 0.6 + noise(p * 6.0) * 0.4;
	result *= 1.0 + (blotch - 0.5) * 2.0 * grime;
	if (a.y < 0.7) {
		result *= 1.0 - smoothstep(0.56, 0.86, noise(vec2(p.x * 8.0, p.y * 0.6))) * streaks;
	}
	result = weathered(p, result, max(fwidth(p.x), fwidth(p.y)), 0.85);
	// Chamfers catch the light where the paint has worn thin, and what is colorless shines like steel.
	float chamfer = smoothstep(0.08, 0.25, 1.0 - max(a.x, max(a.y, a.z))) * smoothstep(0.1, 0.5, lit);
	result = mix(result, result * 1.45 + 0.008, chamfer);
	float high = max(paint.r, max(paint.g, paint.b));
	float steel = 1.0 - clamp((high - min(paint.r, min(paint.g, paint.b))) / max(high, 0.001) * 1.6, 0.0, 1.0);
	vec3 half_way = normalize(moon + normalize(CAMERA_POSITION_WORLD - world_position));
	result += key_color * (pow(max(dot(n, half_way), 0.0), 24.0) * (0.015 + 0.05 * steel));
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
