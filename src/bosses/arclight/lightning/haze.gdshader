shader_type spatial;
// The light a discharge throws on the floor: brightest along its middle and soft all around.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec4 color : source_color;
uniform float energy = 1.0;
uniform vec2 size = vec2(1.0);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(cell), hash(cell + vec2(1, 0)), f.x), mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 at = (UV - 0.5) * size;
	float ends = smoothstep(0.0, 0.35, size.x * 0.5 - abs(at.x));
	float fall = ends * pow(1.0 - abs(UV.y * 2.0 - 1.0), 1.5);
	vec2 p = at * 2.4;
	vec2 run = vec2(TIME * 4.0, TIME * 1.5);
	float grain = 0.5 + 0.55 * noise(p + run) + 0.45 * noise(p * 2.1 + run * 1.7 + 9.0);
	ALBEDO = color.rgb * fall * grain * energy;
}
