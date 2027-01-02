shader_type spatial;
// Hard painted planes with a narrow cool edge, independent of stage lighting.
render_mode unshaded, fog_disabled;
// Marks the silhouette, for effects drawn around it.
stencil_mode write, compare_always, 1;

uniform vec4 base : source_color;
uniform vec4 shadow_tint : source_color;
uniform vec4 rim_color : source_color;
uniform float wear = 0.0;
// 0 is painted; 1 adds reflections, a sharp glint and a brushed grain.
uniform float metallic = 0.0;
// Light thrown from something close, such as Hope's own beam, in the same hard planes. 0 is none.
uniform vec4 cast_color : source_color = vec4(1.0);
uniform vec3 cast_at;
uniform float cast_light = 0.0;
varying vec3 local_position;
varying vec3 smooth_normal;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	local_position = VERTEX;
	smooth_normal = MODELVIEW_NORMAL_MATRIX * CUSTOM0.xyz;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	vec3 soft = normalize(smooth_normal);
	vec3 key = normalize(vec3(0.52, 0.72, 0.51));
	float lit = dot(mix(n, soft, 0.24), key);
	vec3 shade = base.rgb * shadow_tint.rgb;
	vec3 color = lit < -0.12 ? shade * 0.43 : shade;
	if (lit > 0.23) color = base.rgb * 0.66;
	if (lit > 0.47) color = base.rgb;
	if (lit > 0.85) color = base.rgb * 1.30;
	// Glancing facets on the left catch the blue backlight.
	float edge = dot(soft, VIEW);
	float facing = dot(soft, normalize(vec3(-0.92, 0.48, 0.0)));
	if (edge < 0.38 && facing > 0.54) {
		color = mix(color, rim_color.rgb, edge < 0.21 ? 0.85 : 0.39);
	}
	if (wear > 0.0) {
		// Small diagonal chips fixed to the armor. Fade them at gameplay distance.
		vec3 p = local_position * 124.0;
		p.y += p.x * 0.65 + p.z * 0.4;
		float detail = 1.0 - smoothstep(1.0, 2.3, length(fwidth(p)));
		if (hash(floor(p * vec3(0.6, 1.8, 0.8))) < wear) color *= 1.0 - 0.72 * detail;
	}
	if (metallic > 0.0) {
		float sky = reflect(-VIEW, soft).y;
		color *= mix(1.0, 0.72 + 0.42 * smoothstep(-0.15, 0.1, sky) + 0.2 * smoothstep(0.55, 0.65, sky), metallic);
		float glint = pow(max(dot(soft, normalize(key + VIEW)), 0.0), 28.0);
		color += (base.rgb * 0.5 + 0.5) * smoothstep(0.25, 0.75, glint) * 0.55 * metallic;
		vec3 grain = local_position * vec3(260.0, 14.0, 260.0);
		float fade = 1.0 - smoothstep(1.0, 2.3, length(fwidth(grain)));
		color *= 1.0 + (hash(floor(grain)) - 0.5) * 0.16 * fade * metallic;
	}
	if (cast_light > 0.0) {
		vec3 to = (VIEW_MATRIX * vec4(cast_at, 1.0)).xyz - VERTEX;
		float far = length(to);
		float toward = dot(mix(n, soft, 0.24), to / max(far, 0.001));
		float band = toward > 0.45 ? 1.0 : (toward > 0.0 ? 0.5 : 0.0);
		float amount = cast_light * band * (1.0 - smoothstep(0.25, 1.6, far));
		color = mix(color, cast_color.rgb, amount * 0.4) + cast_color.rgb * amount * 0.3;
	}
	ALBEDO = color;
}
