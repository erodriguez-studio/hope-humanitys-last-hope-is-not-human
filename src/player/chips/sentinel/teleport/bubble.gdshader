shader_type spatial;
// The field the Sentinel arrives in: a sphere that shows only toward its rim, rippling.
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform vec3 tint : source_color;
uniform float strength = 0.0;

varying vec3 local;

void vertex() {
	local = normalize(VERTEX);
}

void fragment() {
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 2.5);
	float ripple = 0.72 + 0.28 * sin(local.y * 22.0 + sin(local.x * 9.0) * 2.0 - TIME * 34.0);
	ALBEDO = tint;
	ALPHA = rim * ripple * strength;
}
