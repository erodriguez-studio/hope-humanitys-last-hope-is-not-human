shader_type spatial;
// Sewer wall: old brickwork between stone buttresses, patched and broken, with damp streaks, moss and
// the stain the water left.
render_mode unshaded, fog_disabled;

#define UPWARD
#include "res://src/shared/rendering/surface.gdshaderinc"
#include "res://src/shared/rendering/wear.gdshaderinc"

uniform vec3 tile_color : source_color;
uniform vec3 base_color : source_color;
uniform float floor_y;

void fragment() {
	vec2 p = vec2(world_position.x, world_position.y - floor_y);
	vec2 size = vec2(0.62, 0.3);
	vec2 offset = vec2(step(1.0, mod(p.y / size.y, 2.0)) * 0.31, 0.0);
	vec2 brick = floor((p + offset) / size);
	vec3 color = tile_color * (0.7 + hash(brick) * 0.5 + noise(p * 9.0) * 0.15);
	// Repairs in another batch of brick, and gaps where one has dropped out.
	float patched = step(0.7, noise(p * vec2(0.3, 0.55) + 21.0));
	color *= mix(vec3(1.0), vec3(1.34, 1.08, 0.9), patched);
	color *= hash(brick + 4.1) > 0.975 ? 0.25 : 1.0;
	color *= 1.0 - joints(p + offset, size, 0.018) * 0.55 - cracks(p * 0.55) * 0.3 * step(0.55, noise(p * 0.4 + 7.0));
	// Stone buttresses between the bays.
	float from_rib = abs(mod(p.x, 6.0) - 3.0);
	if (from_rib < 0.4) {
		color = base_color * (from_rib < 0.3 ? 1.35 : 0.8) * (0.85 + noise(p * 6.0) * 0.3) * (1.0 - joints(p, vec2(6.0, 0.7), 0.02) * 0.5);
	} else if (from_rib < 0.62) {
		color *= 0.62;
	}
	float moss = smoothstep(0.64, 0.85, noise(p * vec2(1.3, 0.9) + 3.0)) * 0.55;
	color = mix(color, accent_color * (0.3 + noise(p * 14.0) * 0.3), moss);
	// Where the water once stood: darker below a ragged, uneven tide mark.
	float ragged = p.y + (noise(vec2(p.x * 1.7, 0.0)) - 0.5) * 0.34 + (noise(p * 6.0) - 0.5) * 0.14;
	color *= mix(0.66, 1.0, smoothstep(1.02, 1.2, ragged));
	color = mix(color, accent_color * 0.34, (1.0 - smoothstep(0.02, 0.16, abs(ragged - 1.12))) * noise(p * vec2(0.9, 3.0)));
	color *= 1.0 - smoothstep(0.55, 0.9, noise(vec2(p.x * 2.5, p.y * 0.25))) * 0.4;
	color *= mix(0.4, 1.0, smoothstep(-2.5, 0.4, p.y)) * mix(1.0, 0.6, smoothstep(4.0, 7.0, p.y));
	ALBEDO = weathered(p, color, max(fwidth(p.x), fwidth(p.y)), 0.7);
}
