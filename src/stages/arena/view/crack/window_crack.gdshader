shader_type spatial;
// Cracks in a sheet of glass, drawn out to `grown`. UV.x is how far from the blow a point is, UV.y goes
// across the line; UV2.x is the tint of a loose shard, 0 on the lines, and UV2.y how much
// shorter that crack stops.
render_mode unshaded, cull_disabled, fog_disabled, depth_draw_never;

uniform float grown = 0.2;
uniform float opacity = 0.5;
uniform vec3 color : source_color = vec3(0.93, 0.92, 0.87);

void fragment() {
	float inside = grown * (1.0 - UV2.y * (1.0 - grown)) - UV.x;
	if (inside <= 0.0) {
		discard;
	}
	if (UV2.x > 0.0) {
		ALBEDO = color;
		ALPHA = UV2.x * smoothstep(0.0, 0.12, inside) * opacity;
	} else {
		// Hairline at the tip, open further back; one lip catches the light and the other is in shade.
		float open = mix(0.3, 1.0, smoothstep(0.0, 0.3, inside));
		float across = abs(UV.y) / open;
		float core = 1.0 - smoothstep(0.3, 0.55, across);
		float lip = 1.0 - smoothstep(0.7, 1.0, across);
		ALBEDO = mix(vec3(0.05, 0.05, 0.07), color, core);
		ALPHA = max(core, lip * 0.5) * opacity;
	}
}
