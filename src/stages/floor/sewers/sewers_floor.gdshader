shader_type spatial;
// Sewers: wet stone flags with a water channel along the back wall, over a wall of old bricks with
// moss. The climb out is ridged concrete on big stone blocks.
#include "res://src/stages/floor/floor.gdshaderinc"

// Where the channel's kerb is, toward the back wall.
const float CHANNEL = -2.75;

vec3 water(vec2 p) {
	float flow = noise(vec2(p.x * 1.4 - TIME * 0.9, p.y * 6.0));
	vec3 color = vec3(0.02, 0.055, 0.14) + vec3(0.06, 0.13, 0.27) * smoothstep(0.55, 0.8, flow);
	// Foam gathered along the wall.
	color += vec3(0.1, 0.17, 0.26) * smoothstep(0.66, 0.85, noise(vec2(p.x * 3.0 - TIME * 0.5, p.y * 5.0))) * (1.0 - smoothstep(-4.4, -3.5, p.y));
	return color;
}

void fragment() {
	vec3 color;
	float roughness = 0.45;
	if (is_top()) {
		vec2 p = world_position.xz;
		if (slope != 0.0) {
			// Cross ridges to climb by, between two kerbs.
			float ridge = fract(p.x / 0.42);
			color = surface_color * (0.82 + noise(p * 5.0) * 0.3);
			color *= ridge < 0.2 ? 1.5 : (ridge < 0.34 ? 0.55 : 1.0);
			if (p.y > 1.2 || abs(p.y + 3.9) < 0.3) {
				color = surface_color * (1.25 + noise(p * 8.0) * 0.25) * (1.0 - joints(vec2(p.x, 0.5), vec2(1.1, 1.0), 0.03) * 0.5);
			}
		} else if (p.y < CHANNEL - 0.22) {
			color = water(p);
			roughness = 0.2;
		} else if (p.y < CHANNEL) {
			color = surface_color * (1.3 + noise(p * 8.0) * 0.25) * (1.0 - joints(vec2(p.x, 0.5), vec2(1.1, 1.0), 0.03) * 0.5);
		} else {
			vec2 offset = vec2(step(1.0, mod(p.y / 0.9, 2.0)) * 0.65, 0.0);
			color = surface_color * (0.75 + hash(floor((p + offset) / vec2(1.3, 0.9))) * 0.3 + noise(p * 6.0) * 0.2);
			color *= 1.0 - joints(p + offset, vec2(1.3, 0.9), 0.035) * 0.6;
			float puddle = smoothstep(0.6, 0.68, noise(p * vec2(0.6, 1.1)));
			color = mix(color, vec3(0.03, 0.07, 0.17) + vec3(0.07, 0.13, 0.25) * smoothstep(0.55, 0.8, noise(p * vec2(2.0, 9.0) + TIME * 0.25)), puddle);
		}
	} else {
		vec2 p = face_coords();
		// The climb is built of blocks twice the size of the bricks around it.
		vec2 size = slope != 0.0 ? vec2(1.25, 0.56) : vec2(0.6, 0.26);
		vec2 offset = vec2(step(1.0, mod(p.y / size.y, 2.0)) * size.x * 0.5, 0.0);
		color = face_color * (0.7 + hash(floor((p + offset) / size)) * 0.55 + noise(p * 9.0) * 0.15);
		color *= 1.0 - joints(p + offset, size, slope != 0.0 ? 0.03 : 0.018) * 0.55;
		float moss = smoothstep(0.5, 0.75, noise(p * vec2(1.6, 0.9))) * (1.0 - smoothstep(0.2, 1.8, p.y));
		color = mix(color, accent_color * (0.3 + noise(p * 14.0) * 0.4), moss);
		// Stone coping along the edge.
		if (p.y < 0.26) {
			color = surface_color * (p.y < 0.07 ? 1.5 : 0.95 + noise(p * 8.0) * 0.25) * (1.0 - joints(vec2(p.x, 0.5), vec2(1.3, 1.0), 0.03) * 0.5);
		}
		color *= depth_shade(p.y);
	}
	ALBEDO = finished(color, roughness < 0.3 ? 0.0 : 0.8);
	ROUGHNESS = roughness;
}
