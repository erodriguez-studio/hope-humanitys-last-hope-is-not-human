shader_type spatial;
// The line the sweep burns into the floor: molten under its foot (+X of the plane), then red, then char.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform vec4 color : source_color;
// Metres it runs, and how far behind the foot it still glows.
uniform float reach = 1.0;
uniform float cooling = 1.8;
// 1 while it burns, down to 0 as it goes cold.
uniform float heat = 1.0;

varying vec2 at;

float hash(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), f.x), mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	float behind = (1.0 - UV.x) * reach;
	// Ragged edges that stay where they were burnt.
	float rough = noise(at * 9.0) * 0.6 + noise(at * 23.0) * 0.4;
	float off = abs(UV.y * 2.0 - 1.0) + (rough - 0.5) * 0.5;
	float hot = exp(-behind / cooling * 2.2) * heat;
	float groove = 1.0 - smoothstep(0.1, 0.45 + hot * 0.25, off);
	float burnt = 1.0 - smoothstep(0.45, 0.9, off);
	vec3 molten = mix(color.rgb * 1.6, vec3(1.0, 0.82, 0.6) * 2.6, smoothstep(0.55, 1.0, hot * groove + rough * 0.15));
	ALBEDO = mix(vec3(0.02, 0.014, 0.014), molten, clamp(groove * hot * 1.5, 0.0, 1.0));
	float start = smoothstep(0.0, 0.25, UV.x * reach);
	ALPHA = burnt * start * mix(0.75 * exp(-behind / cooling * 0.6), 1.0, groove * hot) * smoothstep(0.0, 0.35, heat);
}
