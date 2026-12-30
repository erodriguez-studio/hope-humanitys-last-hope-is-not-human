shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, fog_disabled, cull_disabled;

// Set per wisp by SmokePlume. The quads already face the side-view camera.
instance uniform float age = 0.0;
instance uniform float seed = 0.0;
instance uniform vec4 tint = vec4(0.0);

float hash(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0 - 2.0*f);
	return mix(mix(hash(cell), hash(cell + vec2(1, 0)), f.x),
		mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	// The wisps share a rising current. Older ones fan out at different rates.
	float flow = age * 7.0 - TIME * 4.0;
	VERTEX.x += age * (0.3 * sin(flow) + 0.13 * sin(2.1 * flow + seed));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	vec2 flow = p * 2.6 + vec2(seed, age * 1.7);
	float billow = noise(flow);
	float detail = noise(flow * 2.7 + billow * 1.4 + age);
	float density = billow * 0.64 + detail * 0.36;
	float edge = length(p) + (0.5 - density) * (0.55 + age * 0.3);
	float mask = 1.0 - smoothstep(0.04, 0.92, edge);
	mask *= 1.0 - smoothstep(0.76, 1.0, length(p));
	ALBEDO = tint.rgb * (0.68 + 0.64 * density);
	ALPHA = tint.a * mask * mix(0.17, 0.75, smoothstep(0.18, 0.8, density));
}
