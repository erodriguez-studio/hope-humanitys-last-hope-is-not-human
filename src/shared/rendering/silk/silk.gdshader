shader_type spatial;
// A thread of web: pale, soft silk. Through some of them runs a faint pulse of RELAY's light.
render_mode cull_back;
#include "silk.gdshaderinc"

uniform vec4 silk : source_color = vec4(0.87, 0.87, 0.82, 1.0);
uniform vec4 pulse : source_color = vec4(0.31, 0.89, 1.0, 1.0);
uniform float energy = 0.7;

void vertex() {
	strand = CUSTOM0;
	snapped = recoil(CUSTOM0);
	VERTEX = settle(VERTEX, CUSTOM0, CUSTOM1);
}

void fragment() {
	if (gone()) {
		discard;
	}
	ALBEDO = silk.rgb * 0.4;
	ROUGHNESS = 0.65;
	SPECULAR = 0.3;
	float run = fract(strand.x - TIME * 0.9 + strand.y * 17.0);
	float bead = smoothstep(0.7, 0.92, run) * smoothstep(1.0, 0.92, run) * step(0.72, strand.y);
	EMISSION = silk.rgb * own_light(NORMAL) + pulse.rgb * energy * bead;
}
