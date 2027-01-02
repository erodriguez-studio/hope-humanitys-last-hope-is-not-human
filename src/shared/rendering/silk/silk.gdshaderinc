// What every part of a web shares, on Hope or stuck where it landed: how it hangs, closes and snaps.
// CUSTOM0 is where a vertex is along its thread, the thread's own number (0 to 1), how much it hangs there and
// the thread of `footing` it belongs to, from 1, or 0. CUSTOM1 is its height between boots and thighs and how
// free it waves.

// Share of the web that is out.
uniform float reveal = 1.0;
// Seconds since the first thread gave; below 0 it holds. All have given `spread` seconds later.
uniform float tear = -1.0;
uniform float spread = 0.45;
// Metres the web between her legs hangs, at her boots and at her thighs.
uniform vec2 slack = vec2(0.0);
// Each thread to the floor: how much of it is out, how far it has snapped and the metres it hangs.
uniform vec4 footing[12];

// Seconds a snapped thread takes to draw back.
const float RECOIL = 0.28;
// How fast it drops.
uniform float drop = 5.0;

// CUSTOM0 and `recoil`, which each vertex() hands on.
varying vec4 strand;
varying float snapped;

// How far this thread has drawn back, from 0 while it holds to 1.
float recoil(vec4 place) {
	return tear < 0.0 ? 0.0 : clamp((tear - place.y * spread) / RECOIL, 0.0, 1.0);
}

vec3 settle(vec3 at, vec4 place, vec4 more) {
	float hang = mix(slack.x, slack.y, clamp(more.x, 0.0, 1.0));
	int tie = int(place.w + 0.5);
	if (tie > 0) {
		hang = footing[tie - 1].z;
	}
	at.y -= hang * place.z;
	at.y -= drop * pow(recoil(place) * RECOIL, 2.0) * (tie > 0 ? 0.0 : 1.0);
	float wave = TIME * 5.0 + place.y * 40.0 - place.x * 3.0;
	return at + vec3(sin(wave), 0.3 * sin(wave * 1.7), cos(wave * 0.8)) * more.y * 0.035;
}

// Not out yet, or already drawn back from where it broke.
bool gone() {
	int tie = int(strand.w + 0.5);
	if (tie > 0) {
		vec4 foot = footing[tie - 1];
		return 1.0 - strand.x > foot.x || (foot.y > 0.0 && abs(strand.x - 0.55) < foot.y * 0.56);
	}
	// They do not all start at once.
	if (strand.x > reveal * 1.5 - strand.y * 0.5) {
		return true;
	}
	float middle = 0.25 + 0.5 * fract(strand.y * 7.3);
	return snapped > 0.0 && abs(strand.x - middle) < snapped * 0.76;
}

// Its own soft light from above and to one side, as Hope has hers: it reads the same wherever she stands.
float own_light(vec3 normal) {
	return 0.32 + 0.42 * smoothstep(-0.5, 0.9, dot(normal, normalize(vec3(0.52, 0.72, 0.51))));
}
