shader_type spatial;
// What the instruments of the control room show, always running. `mode`: 0 a trace, 1 levels, 2 a log
// scrolling up, 3 the sweep of the round scope, 4 the line of shelters being called one by one.
render_mode unshaded, fog_disabled, blend_mix, depth_draw_never;

uniform int mode = 0;
uniform vec3 ink : source_color = vec3(0.42, 0.85, 0.5);
uniform vec3 idle : source_color = vec3(0.4, 0.22, 0.1);
uniform float sweep_seconds = 3.2;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float trace(float x) {
	float beat = fract(x * 1.6);
	float spike = exp(-pow((beat - 0.5) * 22.0, 2.0)) * 0.3 - exp(-pow((beat - 0.58) * 26.0, 2.0)) * 0.16;
	return 0.5 + spike + sin(x * 21.0) * 0.035 + sin(x * 47.0) * 0.018;
}

void fragment() {
	vec2 p = vec2(UV.x, 1.0 - UV.y);
	float on = 0.0;
	float alpha = 1.0;
	vec3 color = ink;
	if (mode == 0) {
		float x = p.x + TIME * 0.35;
		float slope = abs(trace(x + 0.004) - trace(x - 0.004)) / 0.008;
		float gap = abs(p.y - trace(x)) / sqrt(1.0 + slope * slope * 0.3);
		on = (1.0 - smoothstep(0.012, 0.035, gap)) * 1.5 + exp(-gap * 22.0) * 0.3;
		on += (step(0.96, fract(p.x * 8.0)) + step(0.94, fract(p.y * 5.0))) * 0.1;
	} else if (mode == 1) {
		float bar = floor(p.x * 6.0);
		float level = 0.2 + 0.6 * abs(sin(TIME * (0.9 + hash(vec2(bar, 1.0))) + bar * 2.1)) * (0.6 + 0.4 * hash(vec2(bar, floor(TIME * 7.0))));
		float cell = step(0.18, fract(p.x * 6.0)) * step(0.25, fract(p.y * 12.0));
		on = cell * (p.y < level ? 1.0 : 0.08);
	} else if (mode == 2) {
		float y = p.y * 8.0 - floor(TIME * 2.5);
		float row = floor(y);
		float word = step(0.2, hash(vec2(floor(p.x * 9.0), row)));
		on = word * step(p.x, 0.35 + 0.6 * hash(vec2(row, 3.0))) * step(0.06, p.x) * step(0.45, fract(y)) * 0.9;
	} else if (mode == 3) {
		vec2 q = p * 2.0 - 1.0;
		float radius = length(q);
		float hand = -TIME * TAU / sweep_seconds;
		float behind = mod(atan(q.y, q.x) - hand, TAU) / TAU;
		float fade = pow(1.0 - behind, 5.0);
		on = fade * 0.75 + step(behind, 0.006) * 1.2;
		// What it found lights up as the hand goes over it and dies away.
		vec2 found = vec2(0.34, 0.26);
		float since = mod(atan(found.y, found.x) - hand, TAU) / TAU;
		float blip = (1.0 - smoothstep(0.05, 0.09, length(q - found))) * (0.15 + pow(1.0 - since, 2.0) * 1.6);
		color = mix(ink, vec3(1.0, 0.5, 0.2), step(0.01, blip));
		on = max(on, blip);
		alpha = clamp(on, 0.0, 1.0) * step(radius, 1.0);
	} else {
		float cell = floor(p.x * 12.0);
		float x = fract(p.x * 12.0);
		alpha = step(0.18, x) * step(x, 0.82);
		float called = floor(mod(TIME * 4.0, 16.0));
		bool answers = cell == 7.0;
		color = answers ? ink : idle;
		on = answers ? 0.5 + 1.1 * step(0.35, fract(TIME * 1.4)) : 0.5;
		on += called == cell ? 1.8 : 0.0;
	}
	if (mode < 3) {
		// Scan lines, a slow roll and the glass behind.
		on *= 0.86 + 0.14 * sin(p.y * 160.0);
		on *= 1.0 + 0.25 * smoothstep(0.94, 1.0, 1.0 - abs(fract(p.y + TIME * 0.17) - 0.5));
		ALBEDO = ink * 0.06 + color * on;
	} else {
		ALBEDO = color * max(on, 0.02);
	}
	ALPHA = alpha;
}
