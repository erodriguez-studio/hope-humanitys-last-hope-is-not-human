shader_type spatial;
// Outline: the back faces grown along the smoothed normal that MeshBuilder stores in CUSTOM0.
render_mode unshaded, cull_front, fog_disabled;
// Marks the silhouette, for effects drawn around it.
stencil_mode write, compare_always, 1;

uniform vec4 color : source_color = vec4(0.05, 0.03, 0.04, 1.0);
uniform float width = 0.005;

void vertex() {
	VERTEX += CUSTOM0.xyz * width;
}

void fragment() {
	ALBEDO = color.rgb;
}
