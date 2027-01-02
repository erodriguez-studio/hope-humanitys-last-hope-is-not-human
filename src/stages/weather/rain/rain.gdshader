shader_type canvas_item;
// Falling streaks in three layers, the nearest longer, faster and brighter.

uniform vec3 color : source_color = vec3(0.7, 0.78, 0.9);
uniform float opacity = 0.35;
uniform float speed = 1.6;
uniform float slant = 0.18;
// Shifts the streaks as the camera moves.
uniform float drift = 0.0;
uniform float intensity = 1.0;

float hash(float n) {
	return fract(sin(n * 91.345) * 47453.21);
}

float layer(vec2 uv, float columns, float rate, float length_share) {
	float x = (uv.x + uv.y * slant + drift) * columns;
	float column = floor(x);
	float y = fract(uv.y * 1.5 - TIME * rate * (0.8 + 0.4 * hash(column)) + hash(column + 7.0));
	float streak = smoothstep(1.0 - length_share, 1.0, y);
	float thin = 1.0 - smoothstep(0.015, 0.05, abs(fract(x) - 0.2 - 0.6 * hash(column + 3.0)));
	return streak * thin;
}

void fragment() {
	float rain = layer(UV, 160.0, speed, 0.14) * 0.5 + layer(UV, 110.0, speed * 1.3, 0.17) * 0.75 + layer(UV, 70.0, speed * 1.7, 0.2);
	COLOR = vec4(color, clamp(rain * opacity * intensity, 0.0, 1.0));
}
