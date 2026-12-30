shader_type spatial;
// Unlit color shaded by the direction each face looks, so scenery reads as solid without the
// stage lights or fog tinting it away from the painted backdrops.
render_mode unshaded, fog_disabled;

uniform vec3 color : source_color;

varying vec3 world_normal;

void vertex() {
	world_normal = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(world_normal);
	// Front keeps the color; tops catch the sky, sides and undersides fall into shadow.
	float shade = 1.0 * n.z * n.z + (n.y > 0.0 ? 1.7 : 0.35) * n.y * n.y + (n.x > 0.0 ? 0.55 : 1.35) * n.x * n.x;
	ALBEDO = color * shade;
}
