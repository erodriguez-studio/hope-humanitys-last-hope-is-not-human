shader_type spatial;
// Air lit by a discharge, as a volume: the light is added up along the line of sight through the box, so it
// has depth, wraps whoever stands in it and ends at whatever is behind.
render_mode unshaded, blend_add, depth_draw_never, cull_back, fog_disabled, shadows_disabled;

const int STEPS = 16;
// How far in from its ends the light fades.
const float END = 0.3;

uniform sampler2D depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec4 color : source_color;
uniform float energy = 1.0;
uniform vec3 size = vec3(1.0);
// 1 rises off the floor in tongues; 0 fills a cone from the coil at its top down to the floor.
uniform float rising = 1.0;

varying vec3 local;
varying flat vec3 eye;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(cell), hash(cell + vec3(1, 0, 0)), f.x), mix(hash(cell + vec3(0, 1, 0)), hash(cell + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(cell + vec3(0, 0, 1)), hash(cell + vec3(1, 0, 1)), f.x), mix(hash(cell + vec3(0, 1, 1)), hash(cell + vec3(1, 1, 1)), f.x), f.y),
		f.z);
}

float density(vec3 at) {
	float across = smoothstep(0.0, END, size.x * 0.5 - abs(at.x));
	float deep = at.z / (size.z * 0.5);
	float round_off = (1.0 - deep * deep) * (1.0 - deep * deep);
	float up = at.y / size.y + 0.5;
	float tall;
	float grain;
	if (rising > 0.5) {
		// Tongues of uneven height that climb and go out.
		float tongue = noise(vec3(at.x * 2.6, at.y * 2.0 - TIME * 3.5, at.z * 2.6));
		tall = pow(clamp(1.0 - up * (0.7 + 1.5 * tongue), 0.0, 1.0), 2.0);
		grain = 0.6 + 0.8 * tongue;
	} else {
		// It opens out of the coil, as its lightning does, and is round all along.
		float open = mix(1.0, 0.12, smoothstep(0.45, 1.0, up));
		float out_to = length(vec2(at.x / (size.x * 0.5), deep)) / open;
		across = pow(clamp(1.0 - out_to * out_to, 0.0, 1.0), 0.8);
		round_off = 1.0;
		tall = mix(0.9, 0.7, up);
		grain = 0.3 + 1.4 * noise(vec3(at.x * 4.0, at.y * 0.8 + TIME * 11.0, at.z * 4.0));
	}
	return across * round_off * tall * grain;
}

void vertex() {
	local = VERTEX;
	eye = (inverse(MODEL_MATRIX) * INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
}

void fragment() {
	vec3 way = normalize(local - eye);
	float from = distance(local, eye);
	vec3 far = (size * 0.5 - sign(way) * eye) / max(abs(way), vec3(1e-5));
	float to = min(far.x, min(far.y, far.z));
	// Nothing past what is already drawn there.
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth, SCREEN_UV).r, 1.0);
	to = min(to, length(behind.xyz / behind.w));
	float stride = max(to - from, 0.0) / float(STEPS);
	float at = from + stride * fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	float light = 0.0;
	for (int index = 0; index < STEPS; index++) {
		light += density(eye + way * at);
		at += stride;
	}
	ALBEDO = color.rgb * light * stride / (size.z * 0.5) * energy;
}
