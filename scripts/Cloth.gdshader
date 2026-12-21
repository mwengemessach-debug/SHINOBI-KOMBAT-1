shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D atlas : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 jacket : source_color;
uniform vec4 trim : source_color;
uniform vec4 hair : source_color;
uniform int section;
uniform int style;

void fragment() {
	vec3 texel = texture(atlas, UV).rgb;
	float value = max(max(texel.r, texel.g), texel.b);
	bool green_ink = texel.g > texel.r * 1.25 && texel.g > texel.b * 1.05;
	bool skin = texel.r > 0.78 && texel.g > 0.29 && texel.g < texel.r * 0.83;
	vec3 color = texel;
	if (section == 0) {
		if (green_ink) {
			color = jacket.rgb * (0.64 + value * 0.36);
		} else if (texel.r > texel.g * 1.55 && !skin) {
			color = hair.rgb * (0.64 + value * 0.36);
		}
		if (style == 6 && skin) {
			color = vec3(0.64, 0.075, 0.045) * (0.68 + value * 0.32);
		}
	} else if (!skin) {
		color = (green_ink ? jacket.rgb : trim.rgb) * (0.52 + value * 0.48);
		if (section == 2) {
			color = trim.rgb * (0.58 + value * 0.42);
			float weave = UV.y * 42.0 + sin(UV.x * 38.0 + float(style)) * 0.44;
			if (fract(weave) < 0.075) {
				color = jacket.rgb;
			}
		}
		if (section == 3) {
			color = mix(color, vec3(0.035, 0.038, 0.055), 0.48);
		}
		if (value < 0.028) {
			color = texel;
		}
	}
	ALBEDO = color;
	ROUGHNESS = section == 1 ? 0.46 : (section == 0 ? 0.54 : 0.76);
	METALLIC = section == 1 ? 0.22 : 0.02;
	SPECULAR = 0.42;
}
