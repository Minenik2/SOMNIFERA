shader_type canvas_item;

uniform float outline_size : hint_range(0.0, 20.0) = 6.0;
uniform vec4 outline_color : source_color = vec4(0.2, 0.6, 1.0, 1.0);
uniform float wobble_strength : hint_range(0.0, 50.0) = 12.0;
uniform float wobble_speed : hint_range(0.0, 10.0) = 2.5;

void fragment() {
	vec2 uv = UV;

	// Lovecraft wobble
	float distort = sin(uv.y * 15.0 + TIME * wobble_speed) * wobble_strength * 0.005;
	uv.x += distort;

	// Simple glowing border
	float border = smoothstep(0.0, outline_size / float(TEXTURE_PIXEL_SIZE.x), uv.x)
				+ smoothstep(1.0, 1.0 - outline_size / float(TEXTURE_PIXEL_SIZE.x), uv.x)
				+ smoothstep(0.0, outline_size / float(TEXTURE_PIXEL_SIZE.y), uv.y)
				+ smoothstep(1.0, 1.0 - outline_size / float(TEXTURE_PIXEL_SIZE.y), uv.y);

	border = clamp(border, 0.0, 1.0);

	COLOR = outline_color * border;
}
