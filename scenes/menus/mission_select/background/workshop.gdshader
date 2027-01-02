shader_type canvas_item;
render_mode unshaded;

uniform float brightness;
uniform float lamp_dip;
uniform float fan_rpm;

// Coordinates are in source pixels so the fixtures follow the crop.
float light_pool(vec2 p, vec2 center, vec2 radius) {
	return 1.0 - smoothstep(0.0, 1.0, length((p - center) / radius));
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec3 paint = COLOR.rgb;
	vec2 hub = p - vec2(1587.0, 178.0);
	float radius = length(hub);
	if (radius < 48.0 && radius > 9.0) {
		// Move the blades behind the fixed wire guard.
		float angle = atan(hub.y, hub.x) - TIME * fan_rpm * TAU / 60.0;
		float blade = smoothstep(-0.2, 0.25, cos(angle * 5.0 + radius * 0.036));
		float mask = smoothstep(9.0, 14.0, radius) * (1.0 - smoothstep(44.0, 48.0, radius));
		float guard = smoothstep(0.17, 0.29, paint.r);
		paint = mix(paint, vec3(0.17, 0.14, 0.11) * (1.0 - blade * 0.8), mask * (1.0 - guard));
	}
	float cycle = mod(TIME, 11.0);
	float dip = exp(-abs(cycle - 4.0) * 24.0) + 0.55 * exp(-abs(cycle - 4.24) * 32.0);
	float lamp = light_pool(p, vec2(202.0, 73.0), vec2(276.0, 325.0));
	paint *= brightness * (1.0 - lamp * lamp_dip * dip);
	float radio = light_pool(p, vec2(87.0, 320.0), vec2(36.0, 23.0));
	paint += vec3(0.21, 0.11, 0.025) * radio * (0.5 + 0.5 * sin(TIME * 3.0));
	float led = light_pool(p, vec2(1310.0, 551.0), vec2(8.0));
	paint += vec3(0.18, 0.58, 0.12) * led * smoothstep(0.35, 0.7, sin(TIME * 5.0));
	COLOR = vec4(paint, 1.0);
}
