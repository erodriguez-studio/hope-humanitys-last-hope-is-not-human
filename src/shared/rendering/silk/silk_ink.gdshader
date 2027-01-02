shader_type spatial;
// The black outline of the thick threads, which hangs and snaps with them.
render_mode unshaded, cull_front, fog_disabled;
#include "silk.gdshaderinc"

uniform vec4 color : source_color = vec4(0.05, 0.03, 0.04, 1.0);
uniform float width = 0.005;

void vertex() {
	strand = CUSTOM0;
	snapped = recoil(CUSTOM0);
	VERTEX = settle(VERTEX, CUSTOM0, CUSTOM1) + NORMAL * width;
}

void fragment() {
	if (gone()) {
		discard;
	}
	ALBEDO = color.rgb;
}
