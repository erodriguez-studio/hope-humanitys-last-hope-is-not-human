shader_type canvas_item;

uniform float menu_shade;
uniform float menu_gray;
uniform float ground_shade;
uniform float left_boot;
uniform float right_boot;
uniform float sole_height;
uniform float zoom = 1.0;

float shadow(vec2 p) {
	vec2 contact = p / vec2(0.064, 0.012);
	vec2 cast = vec2(p.x - p.y * 0.7, p.y - 0.045) / vec2(0.065, 0.065);
	return 0.87 * exp(-dot(contact, contact)) + 0.47 * exp(-dot(cast, cast));
}

void fragment() {
	// Crop from the sky on wide displays, keeping the rooftop under the boots.
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float ratio = aspect * TEXTURE_PIXEL_SIZE.x / TEXTURE_PIXEL_SIZE.y;
	vec2 anchor = vec2(0.5, 1.0);
	// Ease the camera move out on the rooftop so the ground stays still under Hope.
	float scale = mix(zoom, 1.0, smoothstep(0.74, sole_height, UV.y));
	vec2 view = vec2(0.5) + (UV - vec2(0.5)) / scale;
	vec2 uv = anchor + (view - anchor) * min(vec2(ratio, 1.0 / ratio), vec2(1.0));
	vec3 city = texture(TEXTURE, uv).rgb;
	float shade = menu_shade * (1.0 - smoothstep(0.31, 0.54, UV.x));
	city = mix(city, vec3(menu_gray), shade);
	city *= 1.0 - ground_shade * smoothstep(0.75, 1.0, UV.y);
	// The title camera keeps vertical FOV. Measure offsets in screen heights.
	vec2 p = vec2((UV.x - 0.5) * aspect, UV.y - sole_height);
	float occlusion = shadow(p - vec2(left_boot, 0.0)) + shadow(p - vec2(right_boot, 0.0));
	COLOR = vec4(city * (1.0 - min(occlusion, 0.95)), 1.0);
}
