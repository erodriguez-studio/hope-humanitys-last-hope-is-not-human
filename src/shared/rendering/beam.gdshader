shader_type spatial;
// Soft edged light: a thin hot core inside a halo that fades to nothing. Works on a cylinder or a sphere.
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform vec4 color : source_color;
uniform float energy = 1.0;
// Fraction of the radius taken by the white core.
uniform float core = 0.16;
// Length of the beam for the ripple and the faded tip; 0 for a round glow.
uniform float span = 0.0;
// 0 keeps the beam solid up to its end.
uniform float tip_fade = 1.0;
varying float along;

void vertex() {
	along = VERTEX.y + span * 0.5;
}

void fragment() {
	// 0 on the middle line of the shape, 1 on its silhouette.
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float d = sqrt(1.0 - facing * facing);
	float hot = 1.0 - smoothstep(core * 0.4, core * 1.5, d);
	float halo = exp(-d * d * 9.0) * (1.0 - smoothstep(0.75, 1.0, d));
	float ripple = 1.0;
	float tip = 1.0;
	if (span > 0.0) {
		ripple = 0.86 + 0.09 * sin(along * 23.0 - TIME * 60.0) + 0.05 * sin(along * 7.3 - TIME * 31.0);
		tip = 1.0 - smoothstep(span * 0.7, span, along) * tip_fade;
	}
	ALBEDO = (color.rgb * halo * 0.9 + mix(color.rgb, vec3(1.0), 0.85) * hot * 1.8) * energy * ripple;
	ALPHA = tip;
}
