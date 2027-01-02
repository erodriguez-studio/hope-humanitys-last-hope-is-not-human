shader_type canvas_item;
render_mode unshaded;

uniform sampler2D stage_screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float blur_lod;
uniform float brightness;

void fragment() {
	vec3 stage = textureLod(stage_screen, SCREEN_UV, blur_lod).rgb;
	float edge = smoothstep(0.3, 0.72, length(SCREEN_UV - vec2(0.5)));
	COLOR = vec4(stage * brightness * (1.0 - 0.5 * edge) + vec3(0.012, 0.019, 0.025), 1.0);
}
