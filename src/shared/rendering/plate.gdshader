shader_type spatial;
// Worn metal, the CHORUS finish. It is lit, and carries grime, drips, chipped paint, plate joints and
// corrupted veins. CHORUS is lit by its own lamps alone; a model without lamps sets `rig` and gets a
// key, a fill, an edge light and reflections from here, with shadow from the stage's sun.
render_mode ambient_light_disabled;
// Marks the silhouette, for effects drawn around it.
stencil_mode write, compare_always, 1;

uniform vec4 base : source_color;
// Light that reaches it from everywhere, from above and from below.
uniform vec4 sky : source_color = vec4(0.36, 0.38, 0.48, 1.0);
uniform vec4 ground : source_color = vec4(0.17, 0.12, 0.17, 1.0);
uniform vec4 corrupt : source_color = vec4(1.0, 0.25, 0.82, 1.0);
uniform float metal = 0.3;
uniform float rough = 0.55;
uniform float grime = 0.6;
uniform float chips = 0.4;
// Size of the plates its joints divide it into; 0 has none.
uniform float joint = 0.0;
// Moves the joints, in shares of a plate, so they need not run through the middle of a part.
uniform float joint_shift = 0.0;
uniform float veins = 0.0;
// Size of its grime, chips and scratches: above 1 makes them finer, for smaller models.
uniform float detail = 1.0;
// Strength of its own lights; 0 leaves it to the lamps.
uniform float rig = 0.0;
// Light that wraps the silhouette, to set a model apart from what is behind it; 0 has none.
uniform vec4 edge_light : source_color = vec4(0.45, 0.6, 0.95, 1.0);
uniform float edge = 0.0;
// How much of it the soot has covered, creeping in patches, and how hot the edge of the soot still glows.
uniform float burnt = 0.0;
uniform float ember = 0.0;

varying vec3 local_position;
varying vec3 local_normal;
varying vec3 world_normal;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mix(hash(cell), hash(cell + vec3(1, 0, 0)), f.x), mix(hash(cell + vec3(0, 1, 0)), hash(cell + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(cell + vec3(0, 0, 1)), hash(cell + vec3(1, 0, 1)), f.x), mix(hash(cell + vec3(0, 1, 1)), hash(cell + vec3(1, 1, 1)), f.x), f.y),
		f.z);
}

float fbm(vec3 p) {
	return noise(p) * 0.55 + noise(p * 2.1) * 0.3 + noise(p * 4.3) * 0.15;
}

// 1 on the whole values of `x`, `width` to each side, smoothed to the pixel `aa`.
float on_line(float x, float width, float aa) {
	float d = abs(fract(x + 0.5) - 0.5);
	return 1.0 - smoothstep(width - aa, width + aa, d);
}

void vertex() {
	local_position = VERTEX;
	local_normal = NORMAL;
	world_normal = MODEL_NORMAL_MATRIX * NORMAL;
}

void fragment() {
	vec3 p = local_position * detail;
	float broad = fbm(p * 1.6);
	vec3 color = base.rgb * (0.74 + 0.52 * broad);
	// Grime in patches and the drips that run down from it.
	float dirt = smoothstep(0.46, 0.72, fbm(p * 2.4 + 17.0));
	float drip = smoothstep(0.55, 0.82, noise(vec3(p.x * 9.0, p.y * 0.8, p.z * 9.0))) * noise(p * 1.3 + 5.0);
	color = mix(color, color * vec3(0.34, 0.26, 0.2), grime * clamp(dirt + drip * 1.6, 0.0, 1.0));
	// Paint chipped down to the steel, and fine scratches.
	float chip = smoothstep(0.69, 0.71, fbm(p * 5.5 + 3.0)) * chips;
	float near = 1.0 - smoothstep(1.0, 2.3, length(fwidth(p * 30.0)));
	float scratch = smoothstep(0.8, 0.92, noise(vec3(p.x * 30.0 + p.y * 19.0, p.y * 3.5 - p.x * 5.0, p.z * 30.0))) * chips * near;
	color = mix(color, vec3(0.45, 0.46, 0.5), max(chip, scratch * 0.55));
	if (joint > 0.0) {
		vec3 q = local_position / joint + joint_shift;
		vec3 aa = fwidth(q);
		// A joint is only drawn on the faces that cross it.
		vec3 across = 1.0 - smoothstep(vec3(0.6), vec3(0.85), abs(local_normal));
		float width = 0.009 / joint;
		float seam = max(max(on_line(q.x, width, aa.x) * across.x, on_line(q.y, width, aa.y) * across.y),
			on_line(q.z, width, aa.z) * across.z);
		// The lit lip of the plate under each joint.
		float lip = on_line(q.y + width * 2.2, width, aa.y) * across.y;
		color *= (1.0 - 0.7 * seam) * (1.0 + 0.28 * lip);
	}
	vec3 glowing = vec3(0.0);
	if (veins > 0.0) {
		float wave = abs(fbm(p * 2.2 + 31.0) - 0.5);
		float where = smoothstep(0.62, 0.78, noise(p * 0.9 + 2.0)) * veins;
		color *= 1.0 - 0.65 * (1.0 - smoothstep(0.015, 0.06, wave)) * where;
		glowing = corrupt.rgb * (1.0 - smoothstep(0.003, 0.013, wave)) * where * (1.0 + 0.6 * sin(TIME * 3.0 + broad * 14.0));
	}
	float soot = 0.0;
	if (burnt > 0.0) {
		float creep = fbm(p * 1.9 + 41.0) + 0.12 * (noise(p * 13.0) - 0.5);
		float front = mix(0.86, 0.08, burnt);
		soot = smoothstep(front - 0.03, front + 0.03, creep);
		float scorched = smoothstep(front - 0.22, front, creep);
		color = mix(color * mix(vec3(1.0), vec3(0.34, 0.28, 0.25), scorched), vec3(0.014, 0.012, 0.012) * (0.5 + broad), soot);
		float hot = smoothstep(front - 0.012, front + 0.008, creep) * (1.0 - smoothstep(front + 0.008, front + 0.045, creep));
		// Only here and there is the edge still alight.
		hot *= smoothstep(0.42, 0.66, noise(p * 3.1 + vec3(0.0, TIME * 0.5, 7.0)));
		glowing = glowing * (1.0 - soot) + vec3(1.0, 0.24, 0.04) * hot * ember * 2.0;
	}
	ALBEDO = color;
	METALLIC = mix(metal, 0.7, chip) * (1.0 - soot);
	ROUGHNESS = mix(clamp(rough + 0.3 * dirt * grime - 0.2 * chip, 0.15, 1.0), 0.95, soot);
	float up = normalize(world_normal).y * 0.5 + 0.5;
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0), 3.0);
	EMISSION = glowing + color * mix(ground.rgb, sky.rgb, up) + corrupt.rgb * rim * 0.045 + edge_light.rgb * rim * edge;
	if (rig > 0.0) {
		vec3 n = normalize(NORMAL);
		vec3 key_way = normalize(vec3(0.5, 0.72, 0.48));
		float key = max(dot(n, key_way), 0.0);
		float fill = max(dot(n, normalize(vec3(-0.85, 0.1, 0.5))), 0.0);
		float gloss = pow(max(dot(n, normalize(key_way + VIEW)), 0.0), mix(60.0, 8.0, ROUGHNESS));
		float behind = pow(1.0 - clamp(dot(n, VIEW), 0.0, 1.0), 2.5) * max(dot(n, normalize(vec3(-0.7, 0.6, -0.2))), 0.0);
		EMISSION += rig * (color * (vec3(1.0, 0.92, 0.82) * key * 0.85 + vec3(0.5, 0.52, 0.62) * fill * 0.4)
			+ vec3(1.0, 0.92, 0.82) * gloss * (1.0 - ROUGHNESS) * 0.22 + vec3(0.55, 0.65, 0.9) * behind * 0.35);
		// What metal mirrors: the ground below, the sky above and one bright band over the horizon.
		vec3 mirrored = reflect(-VIEW, n);
		float band = smoothstep(0.35, 0.55, mirrored.y) * (1.0 - smoothstep(0.7, 0.9, mirrored.y));
		vec3 around = mix(ground.rgb, sky.rgb, smoothstep(-0.2, 0.3, mirrored.y)) + vec3(0.5, 0.55, 0.65) * band * 0.6;
		EMISSION += rig * METALLIC * (1.0 - ROUGHNESS) * 1.6 * around * (color + 0.15);
	}
}

void light() {
	// The sun only adds to a model with its own lights, and casts its shadows on it.
	if (LIGHT_IS_DIRECTIONAL) {
		DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * LIGHT_COLOR / PI * ATTENUATION * 0.55 * min(rig, 1.0);
	} else {
		float lambert = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
		vec3 received = LIGHT_COLOR / PI * ATTENUATION;
		DIFFUSE_LIGHT += lambert * received;
		float gloss = pow(max(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0), mix(90.0, 8.0, ROUGHNESS));
		SPECULAR_LIGHT += gloss * (1.0 - ROUGHNESS) * lambert * received * 0.9;
	}
}
