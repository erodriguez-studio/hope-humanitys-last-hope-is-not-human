shader_type spatial;
// The sweep's beam on a cylinder one unit long from its eye (-Y) to its foot (+Y). The inner one is a hot
// line in a sheath of red plasma with pulses racing down it; the `coil` around it is two strands that
// wind and the rings of its interference.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;

uniform vec4 color : source_color;
uniform bool coil = false;
// Metres from the eye to the foot, and how many of them burn at the foot.
uniform float reach = 1.0;
uniform float bite = 0.0;
// 1 burning; near 0, the broken line that warns of it.
uniform float power = 1.0;

varying vec3 local;
varying float burning;

float hash(vec3 p) {
	return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

float noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y),
		f.z);
}

void vertex() {
	float along = (VERTEX.y + 0.5) * reach;
	local = vec3(normalize(VERTEX.xz + vec2(0.00001)), along).xzy;
	burning = 1.0 - smoothstep(bite * 0.7, bite * 1.4 + 0.001, reach - along);
	// It opens out of the eye, and swells where it burns.
	VERTEX.xz *= mix(0.45, 1.0, smoothstep(0.0, 0.7, along)) * (1.0 + (coil ? 0.15 : 0.6) * burning);
}

void fragment() {
	if (!coil && !FRONT_FACING) {
		discard;
	}
	float along = local.y;
	float facing = clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0);
	// 0 on the middle line, 1 on the silhouette.
	float d = sqrt(1.0 - facing * facing);
	vec3 hot = mix(color.rgb, vec3(1.0, 0.72, 0.6), 0.6);
	vec3 light;
	if (power < 0.5) {
		float dash = smoothstep(0.35, 0.45, abs(fract(along * 2.2 - TIME * 3.0) - 0.5) * 2.0);
		light = coil ? vec3(0.0) : color.rgb * dash * (1.0 - d * d) * 1.8;
	} else if (coil) {
		float turn = atan(local.x, local.z) / TAU;
		float strand = abs(fract(turn * 2.0 + along * 1.9 - TIME * 5.0) - 0.5);
		float ring = abs(fract(along * 0.9 - TIME * 7.0) - 0.5);
		float lines = (1.0 - smoothstep(0.02, 0.1, strand)) * (0.55 + 0.45 * noise(vec3(along * 5.0, TIME * 20.0, turn)));
		lines += (1.0 - smoothstep(0.01, 0.045, ring)) * 0.8;
		light = mix(color.rgb, hot, 0.3) * lines * (FRONT_FACING ? 1.0 : 0.45);
		// Gone before it reaches the floor, which would cut it.
		light *= smoothstep(0.0, 0.25, facing) * smoothstep(0.1, 0.6, reach - along);
	} else {
		vec3 flow = vec3(local.x * 1.6, along * 3.0 - TIME * 26.0, local.z * 1.6);
		float n = noise(flow) * 0.65 + noise(flow * 2.3) * 0.35;
		float threads = pow(1.0 - abs(n * 2.0 - 1.0), 7.0);
		float pulse = pow(0.5 + 0.5 * sin(along * 4.2 - TIME * 42.0), 6.0);
		float sheath = exp(-d * d * 4.0) * (1.0 - smoothstep(0.78, 1.0, d));
		float line = 1.0 - smoothstep(0.05, 0.24 + 0.1 * burning, d + (n - 0.5) * 0.16);
		light = color.rgb * sheath * (0.85 + threads * 1.3 + pulse * 0.7 + burning * 0.3);
		light += hot * line * (1.0 + 0.6 * pulse + 0.5 * burning);
	}
	ALBEDO = light;
}
