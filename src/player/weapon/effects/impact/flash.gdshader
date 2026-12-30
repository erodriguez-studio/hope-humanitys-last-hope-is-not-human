shader_type spatial;
// The plasma of the hit: a white-hot heart, ragged flames that tear apart, uneven rays and a lens streak.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;
#include "res://src/player/weapon/effects/impact/noise.gdshaderinc"

uniform vec4 tint : source_color;
uniform float life;
uniform float age;
uniform float seed;

void fragment() {
	float t = clamp(age / (life * 0.7), 0.0, 1.0);
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float angle = atan(p.y, p.x);
	// Sampled round a circle, so the flames have no seam.
	vec2 around = vec2(cos(angle), sin(angle));
	float n = noise(around * 2.6 + vec2(seed, r * 3.0 - t * 4.0)) * 0.65 + noise(p * 7.0 + seed - t * 3.0) * 0.35;
	float radius = mix(0.22, 0.72, 1.0 - pow(1.0 - t, 3.0));
	float flames = smoothstep(radius, radius * 0.15, r + (n - 0.5) * 0.55) * smoothstep(t * 0.95 - 0.4, t * 0.95, n);
	flames *= 1.0 - t * t;
	float core = exp(-r * r * (34.0 + t * 90.0)) * (1.0 - t) * 3.2;
	float rays = pow(noise(around * 6.0 + seed * 3.0), 5.0) * exp(-r * 2.6) * smoothstep(1.0, 0.6, r) * pow(1.0 - t, 2.0) * 3.0;
	float streak = exp(-abs(p.y) * 46.0) * pow(max(1.0 - abs(p.x), 0.0), 2.0) * pow(1.0 - t, 3.0);
	float halo = pow(max(1.0 - r, 0.0), 3.0) * (1.0 - t) * 0.55;
	vec3 hot = mix(tint.rgb, vec3(1.0), 0.8);
	ALBEDO = tint.rgb * (flames * 1.35 + rays + halo) + hot * (core + streak * 1.6);
}
