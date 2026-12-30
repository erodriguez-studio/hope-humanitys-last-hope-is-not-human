shader_type spatial;
render_mode unshaded, fog_disabled;
stencil_mode write, compare_always, 1;

uniform vec4 color : source_color;
uniform float energy = 1.35;
uniform vec2 center;
uniform float radius;
varying vec2 lens;

void vertex() {
	lens = (VERTEX.xy - center) / radius;
}

void fragment() {
	// A recessed red emitter under glass. Fade fine details at stage scale.
	float r = length(lens);
	float detail = 1.0 - smoothstep(0.25, 0.95, length(fwidth(lens)));
	float iris = smoothstep(0.46, 0.55, r) - smoothstep(0.65, 0.74, r);
	float edge = smoothstep(0.75, 1.0, r);
	float glint = 1.0 - smoothstep(0.10, 0.21, length(lens - vec2(-0.36, 0.46)));
	vec3 light = color.rgb * (1.0 - 0.65 * edge * detail);
	light += vec3(0.36, 0.13, 0.025) * (1.0 - smoothstep(0.0, 0.57, r));
	light += detail * (vec3(0.22, 0.065, 0.01) * iris + vec3(0.85, 0.56, 0.39) * glint);
	ALBEDO = light * energy;
}
