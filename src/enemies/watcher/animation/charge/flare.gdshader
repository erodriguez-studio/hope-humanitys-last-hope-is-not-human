shader_type spatial;
// Lens flare around the eye: a halo, turning rays, a wide horizontal streak and a ring that can sweep through it.
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled;

uniform vec4 tint : source_color;
uniform float halo = 0.0;
uniform float flash = 0.0;
// Radius of the ring as a part of the quad, and its strength.
uniform float ring_radius = 0.0;
uniform float ring = 0.0;
uniform float spin = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float angle = atan(p.y, p.x);
	float glow = exp(-r * 7.0) * halo;
	float rays = pow(abs(sin(angle * 3.0 + spin)), 24.0) + 0.6 * pow(abs(sin(angle * 5.0 - spin * 1.7)), 40.0);
	float burst = rays * exp(-r * 4.0) * flash;
	float streak = exp(-abs(p.y) * 55.0) * exp(-abs(p.x) * 3.0) * flash * 1.6;
	float wave = exp(-pow((r - ring_radius) * 22.0, 2.0)) * ring;
	float core = exp(-r * 16.0) * flash * 2.0;
	float light = glow + burst + streak + wave + core;
	ALBEDO = mix(tint.rgb, vec3(1.0, 0.92, 0.85), clamp(streak + core + burst * 0.5, 0.0, 1.0)) * light * 1.8;
	ALPHA = 1.0 - smoothstep(0.75, 1.0, r);
}
