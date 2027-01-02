shader_type spatial;
// A blinking warning lens.
render_mode unshaded, fog_disabled;

uniform vec3 color : source_color = vec3(1.0, 0.16, 0.16);
instance uniform float phase = 0.0;

void fragment() {
	float on = step(fract(TIME / 1.3 + phase), 0.42);
	ALBEDO = color * mix(0.18, 1.9, on);
}
