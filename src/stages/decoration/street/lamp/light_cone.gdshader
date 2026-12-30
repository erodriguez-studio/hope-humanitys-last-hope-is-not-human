shader_type spatial;
// The faint cone a street lamp throws through the dust.
render_mode unshaded, blend_add, depth_draw_never, cull_back, fog_disabled, shadows_disabled;

uniform vec3 color : source_color;
uniform float strength = 0.08;
uniform float height = 3.0;

varying float down;

void vertex() {
	down = 0.5 - VERTEX.y / height;
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	ALBEDO = color;
	ALPHA = strength * pow(facing, 2.5) * (1.0 - down * 0.8) * smoothstep(0.0, 0.08, down);
}
