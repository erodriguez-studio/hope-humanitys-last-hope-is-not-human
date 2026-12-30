shader_type spatial;
render_mode unshaded, depth_draw_never, world_vertex_coords;

// Nearby motes share the same small eddies as they drift through the stage.
void vertex() {
	vec3 p = MODEL_MATRIX[3].xyz;
	float phase = p.x * 1.4 + p.z * 2.1 + TIME * 1.1;
	vec2 drift = vec2(0.07 * sin(p.y * 1.8 + TIME * 0.75), 0.09 * sin(phase) + 0.025 * sin(phase * 2.3));
	VERTEX.xy += drift;
}

void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float softness = 1.0 - smoothstep(0.0, 0.95, dot(d, d));
	ALBEDO = COLOR.rgb;
	ALPHA = COLOR.a * softness * softness;
}
