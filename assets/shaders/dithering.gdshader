#pragma disable_preprocessor

// based on ursc shader and acerola video

shader_type canvas_item;

// 0: bypass
uniform float color_depth: hint_range(0, 64, 8) = 24;

uniform sampler2D dithering_pattern_texture:
	hint_default_white, repeat_enable, filter_nearest;

void fragment() {
	vec3 base_color = texture(TEXTURE, UV).rgb;

	if (color_depth > 0.0) {
		vec2 dpt_size = vec2(textureSize(dithering_pattern_texture, 0));
		vec2 texture_size = vec2(textureSize(TEXTURE, 0));

		float dithering = 2.0 * texture(dithering_pattern_texture, UV * (texture_size / dpt_size)).r - 1.0;
		COLOR.rgb = floor((base_color.rgb + dithering / (color_depth)) * (color_depth - 1.0) + 0.5) / (color_depth - 1.0);
	} else {
		COLOR.rgb = base_color;
	}
}
