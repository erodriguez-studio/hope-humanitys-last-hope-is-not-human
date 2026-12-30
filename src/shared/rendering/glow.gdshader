shader_type spatial;
// Lights of a model; values above 1 bloom.
render_mode unshaded, fog_disabled;
// Marks the silhouette, for effects drawn around it.
stencil_mode write, compare_always, 1;

uniform vec4 color : source_color = vec4(0.56, 0.9, 0.96, 1.0);
uniform float energy = 1.3;

void fragment() {
	ALBEDO = color.rgb * energy;
}
