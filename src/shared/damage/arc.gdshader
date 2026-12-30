shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;

uniform vec3 tint : source_color;
uniform float opacity;
uniform float phase;

void vertex() {
	// UV2 holds a second path. The contact points stay fixed during the return stroke.
	VERTEX.xy += UV2 * smoothstep(0.22, 0.52, phase);
}

void fragment() {
	float d = abs(UV.y);
	float core = 1.0 - smoothstep(0.04, 0.18 + min(fwidth(d), 0.35) * 0.25, d);
	float glow = exp(-d * d * 5.0);
	float front = smoothstep(0.0, 0.18, 0.94 + phase * 3.0 - UV.x);
	float pulse = 1.0 - 0.52 * smoothstep(0.08, 0.34, phase) + 0.36 * smoothstep(0.34, 0.48, phase);
	float fade = pulse * (1.0 - smoothstep(0.49, 1.0, phase));
	ALBEDO = tint * (0.34 * glow + 0.60 * core) + vec3(0.48, 0.68, 0.84) * core;
	ALPHA = opacity * front * fade * COLOR.a;
}
