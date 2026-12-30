shader_type spatial;
// Glossy painted metal: a gradient from a cool shadow to a warm light, bands of reflection, a sharp
// glint and the energy bouncing off the silhouette. Independent of stage lighting.
render_mode unshaded, fog_disabled;

uniform vec4 deep : source_color;
uniform vec4 base : source_color;
uniform vec4 bright : source_color;
uniform vec4 bounce : source_color;
varying vec3 smooth_normal;

void vertex() {
	smooth_normal = MODELVIEW_NORMAL_MATRIX * CUSTOM0.xyz;
}

void fragment() {
	// Mostly smooth, keeping a hint of the facets.
	vec3 n = normalize(mix(normalize(NORMAL), normalize(smooth_normal), 0.6));
	vec3 key = normalize(vec3(0.45, 0.65, 0.6));
	float lit = dot(n, key);
	vec3 color = mix(deep.rgb, base.rgb, smoothstep(-0.25, 0.65, lit));
	color = mix(color, bright.rgb, smoothstep(0.6, 0.98, lit));
	// Reflections that slide over the metal as it turns.
	color += bright.rgb * (1.0 - smoothstep(0.03, 0.12, abs(n.x + 0.48))) * 0.25;
	color += bright.rgb * (1.0 - smoothstep(0.02, 0.07, abs(n.x - 0.62))) * 0.12;
	float glint = pow(max(dot(n, normalize(key + VIEW)), 0.0), 40.0);
	color += vec3(1.0) * glint * 0.55;
	float edge = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.5);
	color = mix(color, bounce.rgb, edge * 0.5);
	ALBEDO = color;
}
