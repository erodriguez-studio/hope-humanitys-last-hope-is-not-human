shader_type spatial;
// Metro station wall: dado, subway tiles with some fallen off, the line's colored band and bare
// concrete above, split by structural ribs.
render_mode unshaded, fog_disabled;

#define UPWARD
#include "res://src/shared/rendering/surface.gdshaderinc"
#include "res://src/shared/rendering/wear.gdshaderinc"

uniform vec3 tile_color : source_color;
uniform vec3 base_color : source_color;
uniform float floor_y;

void fragment() {
	vec2 p = vec2(world_position.x, world_position.y - floor_y);
	vec2 size = vec2(0.56, 0.28);
	vec2 offset = vec2(step(1.0, mod(p.y / size.y, 2.0)) * 0.28, 0.0);
	float seed = hash(floor((p + offset) / size));
	vec3 color = tile_color * (0.82 + seed * 0.28);
	color *= 1.0 - joints(p + offset, size, 0.012) * 0.45;
	// Patches where the tiles have come off.
	float fallen = step(0.72, noise(floor((p + offset) / size) * 0.23 + 5.0));
	color = mix(color, base_color * (0.7 + noise(p * 9.0) * 0.4), fallen);
	if (p.y < 0.9) {
		color = base_color * (0.85 + noise(p * 7.0) * 0.25) * (1.0 - joints(p, vec2(1.4, 0.9), 0.02) * 0.5);
	}
	if (p.y > 3.55 && p.y < 3.95) {
		color = accent_color * (0.42 + noise(p * 6.0) * 0.18);
		color = abs(p.y - 3.75) < 0.035 ? tile_color * 1.5 : color;
	}
	if (p.y > 4.55) {
		color = base_color * (0.9 + noise(p * 2.0) * 0.3) * (1.0 - joints(p, vec2(2.0, 1.3), 0.025) * 0.45 - cracks(p * 0.8) * 0.3);
	}
	// Structural ribs, damp streaks and the shadow under the roof and below the platform.
	float rib = 1.0 - step(0.28, abs(mod(p.x, 6.0) - 3.0));
	color = mix(color, base_color * (abs(mod(p.x, 6.0) - 3.0) < 0.2 ? 1.25 : 0.7), rib);
	color *= 1.0 - smoothstep(0.55, 0.9, noise(vec2(p.x * 2.5, p.y * 0.25))) * 0.35;
	color *= mix(0.45, 1.0, smoothstep(-2.5, 0.4, p.y));
	ALBEDO = weathered(p, color, max(fwidth(p.x), fwidth(p.y)), 0.7);
}
