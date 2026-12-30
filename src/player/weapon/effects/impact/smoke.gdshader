shader_type spatial;
// Puffs left by the hit, shaded as round bodies and tinted by the plasma while it burns.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_mix;
#include "res://src/player/weapon/effects/impact/noise.gdshaderinc"

uniform vec4 tint : source_color;
uniform float life;
uniform float age;
uniform float size;

varying float seed;

void vertex() {
	vec3 start = INSTANCE_CUSTOM.xyz;
	seed = INSTANCE_CUSTOM.a;
	float t = clamp(age / (life * 1.55), 0.0, 1.0);
	float radius = size * (0.1 + 0.2 * (1.0 - pow(1.0 - t, 3.0))) * (0.7 + 0.6 * seed);
	vec3 at = start * (1.0 - exp(-3.5 * age)) / 3.5 + vec3(0.0, 0.45 * age, -0.08 - seed * 0.1);
	VERTEX = at + vec3(VERTEX.xy * radius * 2.0, 0.0);
}

void fragment() {
	float t = clamp(age / (life * 1.55), 0.0, 1.0);
	vec2 p = UV * 2.0 - 1.0;
	float lumps = noise(p * 2.4 + seed * 31.0) * 0.6 + noise(p * 5.5 - seed * 17.0 + t * 2.0) * 0.4;
	float r = length(p) + (lumps - 0.5) * 0.7;
	vec3 n = vec3(p.x, -p.y, sqrt(max(1.0 - dot(p, p), 0.0)));
	float lit = clamp(dot(n, normalize(vec3(-0.5, 0.7, 0.5))) * 0.5 + 0.5 + (lumps - 0.5) * 0.5, 0.0, 1.0);
	vec3 color = mix(vec3(0.035, 0.04, 0.075), vec3(0.2, 0.22, 0.32), lit * lit);
	float glow = clamp(1.0 - age / (life * 0.6), 0.0, 1.0);
	ALBEDO = color + tint.rgb * glow * glow * (1.0 - lit) * 0.9;
	ALPHA = smoothstep(0.95, 0.35, r) * smoothstep(0.0, 0.08, t) * pow(1.0 - t, 1.2) * 0.82;
}
