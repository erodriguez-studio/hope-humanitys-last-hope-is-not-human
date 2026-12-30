shader_type spatial;
// Shards knocked loose: solid, tumbling, lit like the painted models and still glowing where they tore.
render_mode unshaded, fog_disabled;

uniform vec4 tint : source_color;
uniform vec4 body : source_color;
uniform float life;
uniform float age;

const float DRAG = 2.2;
const float GRAVITY = 12.0;

varying vec3 face;
varying float heat;
varying vec3 local;

vec3 turn(vec3 v, vec3 axis, float angle) {
	return v * cos(angle) + cross(axis, v) * sin(angle) + axis * dot(axis, v) * (1.0 - cos(angle));
}

void vertex() {
	vec3 start = INSTANCE_CUSTOM.xyz;
	float seed = INSTANCE_CUSTOM.a;
	float own = life * (1.0 + 0.55 * seed);
	float t = min(age, own);
	vec3 at = start * (1.0 - exp(-DRAG * t)) / DRAG - vec3(0.0, 0.5 * GRAVITY * t * t, 0.0);
	vec3 axis = normalize(vec3(fract(seed * 7.1) - 0.5, fract(seed * 13.7) - 0.5, fract(seed * 29.3) - 0.5) + 0.001);
	float angle = t * (14.0 + seed * 20.0) + seed * 6.28;
	float shrink = 1.0 - smoothstep(own * 0.65, own, age);
	local = VERTEX;
	face = turn(NORMAL, axis, angle);
	heat = clamp(1.0 - age / (life * 0.7), 0.0, 1.0);
	VERTEX = (at + turn(VERTEX * (0.7 + seed * 0.8), axis, angle)) * step(0.001, shrink);
}

void fragment() {
	float lit = dot(normalize(face), normalize(vec3(0.5, 0.72, 0.5)));
	vec3 color = body.rgb * (lit > 0.6 ? 1.5 : (lit > 0.1 ? 0.95 : 0.45));
	ALBEDO = color + tint.rgb * heat * heat * (1.0 + step(0.01, local.x) * 1.6);
}
