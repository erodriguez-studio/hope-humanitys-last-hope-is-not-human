shader_type spatial;
// The discharge at the muzzle: a flash, a foreshortened pressure ring and a fan of sparks.
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, blend_add;

uniform vec4 tint : source_color;
uniform float progress;
uniform float power;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float t = progress;
	float fade = 1.0 - t;
	float r = length(p);
	float aa = fwidth(p.y);
	float flash = exp(-6.0 * r) * fade * 3.0;
	float radius = 0.14 + 0.62 * (1.0 - fade * fade);
	float ring = abs(length(p * vec2(3.6, 1.0)) - radius);
	float shock = 1.0 - smoothstep(0.018, 0.025 + 0.08 * fade + aa, ring);
	float sparks = 0.0;
	for (int i = 0; i < 9; i++) {
		float seed = fract(float(i) * 0.618 + 0.2);
		float angle = (float(i) - 4.0) * 0.26 + 0.16 * seed;
		vec2 axis = vec2(cos(angle), sin(angle));
		float dist = dot(p, axis);
		float across = abs(dot(p, vec2(-axis.y, axis.x)));
		float tip = (0.46 + 0.49 * seed) * (1.0 - 0.65 * fade * fade);
		float fraction = abs(dist - tip + 0.15 * fade) / (0.15 * fade + 0.025);
		float half_width = (0.018 + 0.022 * power) * max(0.0, 1.0 - fraction);
		sparks += (1.0 - smoothstep(half_width, half_width + aa, across)) * (1.0 - smoothstep(0.7, 1.0, fraction));
	}
	ALBEDO = tint.rgb * (shock + flash) + mix(tint.rgb, vec3(1.0), 0.52) * sparks * 2.0;
	ALPHA = fade;
}
