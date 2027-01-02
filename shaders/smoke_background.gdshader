shader_type spatial;
render_mode unshaded;

// Dark, ominous drifting smoke: domain-warped FBM noise in near-black
// charcoal/purple, with faint sickly grey-green wisps and a slow ember glow.

uniform vec3 dark_color : source_color = vec3(0.012, 0.008, 0.018);
uniform vec3 smoke_color : source_color = vec3(0.045, 0.038, 0.07);
uniform vec3 wisp_color : source_color = vec3(0.16, 0.19, 0.17);
uniform vec3 ember_color : source_color = vec3(0.23, 0.10, 0.06);
uniform float speed : hint_range(0.01, 1.0) = 0.12;
uniform float scale : hint_range(1.0, 12.0) = 4.5;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float value = 0.0;
	float amplitude = 0.5;
	for (int i = 0; i < 5; i++) {
		value += amplitude * noise(p);
		p = p * 2.03 + vec2(11.5, 7.2);
		amplitude *= 0.55;
	}
	return value;
}

void fragment() {
	vec2 p = UV * scale;
	float t = TIME * speed;

	// Domain warp: two slow noise fields bend the smoke so it curls
	// instead of sliding like a flat texture.
	vec2 warp = vec2(
		fbm(p + vec2(0.0, t * 0.35)),
		fbm(p + vec2(5.2, 1.3 - t * 0.25))
	);
	float n = fbm(p + (warp - 0.5) * 2.2 + vec2(t * 0.18, -t * 0.12));

	// Faster, fainter wisps drifting the other way.
	float wisp = smoothstep(0.62, 0.95, fbm(p * 2.1 - vec2(t * 0.35, -t * 0.2)));

	vec3 color = mix(dark_color, smoke_color, smoothstep(0.25, 0.85, n));
	color = mix(color, wisp_color, wisp * 0.35);

	// A dying ember glow that breathes very slowly in the gloom.
	float ember = smoothstep(0.72, 0.95, n) * (0.5 + 0.5 * sin(TIME * 0.25 + n * 8.0));
	color += ember_color * ember * 0.5;

	// Vignette: the edges sink into black.
	float vignette = smoothstep(1.15, 0.35, distance(UV, vec2(0.5)));
	color *= mix(0.55, 1.0, vignette);

	ALBEDO = color;
}
