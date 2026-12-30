shader_type canvas_item;

uniform vec4 lightning_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 5.0) = 2.0;
uniform float speed : hint_range(0.0, 10.0) = 2.0;
uniform float thickness : hint_range(0.001, 0.1) = 0.02;
uniform float jaggedness : hint_range(0.0, 10.0) = 4.0;
uniform float glow : hint_range(0.0, 3.0) = 1.5;

// Simple fractal noise
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);

	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));

	vec2 u = f * f * (3.0 - 2.0 * f);

	return mix(a, b, u.x) +
		   (c - a) * u.y * (1.0 - u.x) +
		   (d - b) * u.x * u.y;
}

// Lightning distance function
float lightning(vec2 uv) {
	float t = TIME * speed;

	float curve = noise(vec2(uv.y * jaggedness, t));
	float d = abs(uv.x - curve + sin(uv.y * 10.0 + t) * 0.05);

	return smoothstep(thickness, 0.0, d);
}

void fragment() {
	vec2 uv = UV;

	float l = lightning(uv);

	// Glow falloff
	float g = pow(l, glow);

	vec3 color = lightning_color.rgb * (l * intensity + g);

	COLOR = vec4(color, l * lightning_color.a);
}
