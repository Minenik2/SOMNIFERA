shader_type canvas_item;

uniform float wobble_strength : hint_range(0.0, 20.0) = 4.0;
uniform float pulse_strength : hint_range(0.0, 10.0) = 2.0;
uniform float speed = 1.2;
uniform float jitter_strength : hint_range(0.0, 10.0) = 1.0;

float rand(vec2 n) {
	return fract(sin(dot(n, vec2(12.9898, 78.233))) * 43758.5453123);
}

// Smooth pseudo-noise
float noise(vec2 p) {
	vec2 ip = floor(p);
	vec2 u = fract(p);
	u = u * u * (3.0 - 2.0 * u);

	float a = rand(ip);
	float b = rand(ip + vec2(1.0, 0.0));
	float c = rand(ip + vec2(0.0, 1.0));
	float d = rand(ip + vec2(1.0, 1.0));

	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void fragment() {
	vec2 uv = UV;

	float t = TIME * speed;

	// Organic wobble noise
	float n = noise(uv * 3.0 + t * 0.3);

	// Larger, slow displacement (eldritch breathing)
	float pulse = sin(t * 0.8) * pulse_strength * 0.002;

	// Micro jitter (disturbing nervous movement)
	float jitter = (rand(UV * t) - 0.5) * jitter_strength * 0.002;

	// Distort texture coordinates
	uv += vec2(
		sin(uv.y * 8.0 + t) * wobble_strength * 0.002,
		cos(uv.x * 6.0 + t * 1.4) * wobble_strength * 0.002
	);

	uv += jitter;
	uv += pulse * n;

	COLOR = texture(TEXTURE, uv);
}
