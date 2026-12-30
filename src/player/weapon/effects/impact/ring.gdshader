shader_type spatial;
// The pressure wave: a thin, broken ring that runs outward and thins away.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;
#include "res://src/player/weapon/effects/impact/noise.gdshaderinc"

uniform vec4 tint : source_color;
uniform float life;
uniform float age;
uniform float seed;

void fragment() {
	float t = clamp(age / (life * 0.75), 0.0, 1.0);
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float angle = atan(p.y, p.x);
	float radius = mix(0.12, 0.9, 1.0 - (1.0 - t) * (1.0 - t));
	float width = 0.06 * (1.0 - t) + 0.006;
	// Thin outside, trailing inward.
	float spread = r > radius ? width * 0.45 : width * 1.8;
	float ring = exp(-pow((r - radius) / spread, 2.0));
	float broken = 0.35 + 0.9 * noise(vec2(cos(angle), sin(angle)) * 3.5 + seed);
	ALBEDO = tint.rgb * ring * broken * pow(1.0 - t, 1.8) * 1.15;
}
