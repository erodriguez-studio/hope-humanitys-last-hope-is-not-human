// The finish of the characters, painted flat on the stage surfaces. Include it after noise.gdshaderinc.
// `p` is in world units on the surface and `px` the world size of a pixel there. +y runs down the
// surface unless UPWARD is defined.

// How worn every stage surface looks: 1 as approved, 0 clean.
const float WEAR = 1.0;

// Grime in patches, paint worn off in chips and the odd scratch; `amount` 0 leaves the color alone.
vec3 weathered(vec2 p, vec3 color, float px, float amount) {
	amount *= WEAR;
	float grey = dot(color, vec3(0.299, 0.587, 0.114));
	float dirt = noise(p * 0.8 + 13.0) * 0.65 + noise(p * 3.4) * 0.35;
	color *= 1.0 - smoothstep(0.52, 0.78, dirt) * 0.3 * amount;
	// Chips: a little paler inside a darker rim, ragged, small and gathered in a few places.
	float chip = noise(p * 5.0 + 31.0) * 0.5 + noise(p * 17.0) * 0.3 + noise(p * 43.0) * 0.2;
	float region = smoothstep(0.56, 0.76, noise(p * 1.1 + 71.0)) * amount;
	float bare = smoothstep(0.71, 0.73, chip);
	color = mix(color, mix(color, vec3(grey), 0.6) * 1.3, bare * region * 0.75);
	color *= 1.0 - (smoothstep(0.68, 0.71, chip) - bare) * region * 0.4;
	// A short stroke in some of the cells, gone where a pixel is too wide to hold it.
	vec2 cell = floor(p / 0.7);
	vec2 q = (fract(p / 0.7) - 0.5) * 0.7;
	float turn = hash(cell + 3.0) * 3.14159;
	vec2 along = vec2(cos(turn), sin(turn));
	float across = abs(dot(q, vec2(-along.y, along.x)));
	float stroke = (1.0 - smoothstep(0.003, 0.003 + px, across)) * (1.0 - smoothstep(0.04, 0.12, abs(dot(q, along))));
	stroke *= step(0.82, hash(cell)) * (1.0 - smoothstep(0.012, 0.03, px));
	return color + vec3(grey) * stroke * 0.3 * amount;
}

// Runs of water down an upright surface.
vec3 drips(vec2 p, vec3 color, float amount) {
	float run = smoothstep(0.6, 0.85, noise(vec2(p.x * 9.0, p.y * 0.7))) * noise(p * vec2(1.4, 0.9) + 5.0);
	return color * (1.0 - run * 0.55 * amount * WEAR);
}

// The shade of a bolt head `inset` from the corners of a grid of `size` plates: lit from the upper
// left, in a dark seat. 1 away from the bolts.
float corner_bolts(vec2 p, vec2 size, float inset, float radius, float px) {
	vec2 q = (fract(p / size) - 0.5) * size;
	vec2 at = q - sign(q) * (size / 2.0 - inset);
#ifndef UPWARD
	at.y = -at.y;
#endif
	float d = length(at);
	float head = 1.0 - smoothstep(radius - px, radius + px, d);
	float seat = (1.0 - smoothstep(radius * 1.6 - px, radius * 1.6 + px, d)) - head;
	float lit = clamp(dot(at / radius, vec2(-0.7, 0.7)), -1.0, 1.0);
	return 1.0 + head * (0.25 + lit * 0.6) - seat * 0.4;
}
