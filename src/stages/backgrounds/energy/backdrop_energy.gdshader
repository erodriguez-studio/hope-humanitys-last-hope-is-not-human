shader_type canvas_item;
// Energy over a painted backdrop: the core beats and sends out rings, arcs leap from it and motes rise.

uniform vec3 color : source_color;
uniform float strength;
uniform float speed;
// Center of the core and its radius, in pixels of the backdrop.
uniform vec2 core;
uniform float radius;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float fbm(vec2 p) {
	return noise(p) * 0.6 + noise(p * 2.3) * 0.27 + noise(p * 5.1) * 0.13;
}

void fragment() {
	vec4 paint = texture(TEXTURE, UV);
	vec2 px = UV / TEXTURE_PIXEL_SIZE;
	vec2 from = px - core;
	float away = length(from) / radius;
	float angle = atan(from.y, from.x);
	float time = TIME * speed;
	// What is already lit takes the energy most; the dark steel in front of it hardly does.
	float lit = smoothstep(0.3, 0.85, dot(paint.rgb, vec3(0.3, 0.5, 0.2)));

	float beat = 0.6 + 0.25 * sin(time * 2.2) + 0.15 * sin(time * 5.3);
	// The heart of the core churns.
	float heart = smoothstep(1.15, 0.2, away) * (0.35 + 0.8 * fbm(px / 34.0 + vec2(time * 0.7, -time * 1.6))) * beat;
	float halo = exp(-away * 0.75) * beat * (0.2 + 0.5 * lit);

	// Rings leaving the core.
	float wave = fract(away / 4.0 - time * 0.32);
	float ring = smoothstep(0.86, 0.97, wave) * smoothstep(1.0, 0.97, wave) * exp(-away * 0.22) * step(1.0, away) * (0.25 + 0.75 * lit);

	// Arcs: thin crooked filaments, each alive for a moment.
	float arc = 0.0;
	for (int index = 0; index < 5; index++) {
		float turn = time * 1.7 + float(index) * 0.73;
		float life = floor(turn);
		vec2 seed = vec2(life, float(index) * 17.0);
		float heading = hash(seed) * TAU;
		float bend = (fbm(vec2(away * 3.0 + life * 7.0, time * 9.0 + float(index))) - 0.5) * 0.75;
		float off = abs(atan(sin(angle - heading - bend), cos(angle - heading - bend))) * away * radius;
		float reach = 2.2 + 3.0 * hash(seed + 3.0);
		float span = smoothstep(0.55, 0.9, away) * smoothstep(reach, reach * 0.5, away);
		float flash = step(0.35, hash(seed + 9.0)) * sin(fract(turn) * PI) * (0.6 + 0.4 * hash(vec2(floor(TIME * 24.0), float(index))));
		arc += (smoothstep(3.5, 0.0, off) + 0.35 * exp(-off / 14.0)) * span * flash;
	}

	// Motes drawn up out of the depths.
	vec2 grid = vec2(px.x / 26.0, px.y / 26.0 + time * 1.4);
	grid.y += hash(vec2(floor(grid.x), 0.0)) * 20.0;
	vec2 cell = floor(grid);
	float mote = step(0.965, hash(cell)) * smoothstep(0.2, 0.0, length((fract(grid) - 0.5) * vec2(1.0, 0.55))) * (0.5 + 0.5 * sin(time * 4.0 + hash(cell) * 40.0));

	vec3 glow = color * (heart * 0.9 + halo * 0.6 + ring * 0.55 + mote * 0.9) + mix(color, vec3(1.0), 0.6) * arc;
	COLOR = vec4(paint.rgb + glow * strength, paint.a);
}
