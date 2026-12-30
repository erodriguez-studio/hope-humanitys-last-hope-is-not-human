shader_type spatial;
// Turbulent plasma on a sphere. As the core it is solid and white hot; as the shell only its filaments and rim show.
render_mode unshaded, blend_add, depth_draw_never, fog_disabled;

uniform vec4 tint : source_color;
uniform float energy = 1.0;
uniform float flow = 0.0;
uniform bool shell = false;

varying vec3 local;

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
	local = normalize(VERTEX);
}

void fragment() {
	float facing = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float n = noise(local * 3.0 + vec3(0.0, flow * 3.0, flow)) * 0.65 + noise(local * 7.0 - vec3(flow * 5.0)) * 0.35;
	// Thin bright veins where the noise crosses its middle.
	float veins = pow(1.0 - abs(n * 2.0 - 1.0), 6.0);
	vec3 hot = mix(tint.rgb, vec3(1.0, 0.9, 0.8), 0.75);
	if (shell) {
		float rim = pow(1.0 - facing, 2.0) * smoothstep(0.0, 0.35, facing);
		ALBEDO = mix(tint.rgb, hot, veins) * (veins * 1.6 + rim * 0.9) * energy;
		ALPHA = smoothstep(0.0, 0.3, facing);
	} else {
		float heat = pow(facing, 2.5) + veins * 0.5;
		ALBEDO = mix(tint.rgb * 1.3, hot * 2.6, clamp(heat, 0.0, 1.0)) * energy;
		ALPHA = smoothstep(0.0, 0.6, facing + (n - 0.5) * 0.5);
	}
}
