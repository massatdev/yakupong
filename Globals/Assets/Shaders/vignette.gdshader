shader_type canvas_item;

uniform float innerRadius : hint_range(0.0, 1.0) = 0.7;
uniform float softness : hint_range(0.01, 1.0) = 0.3;
uniform vec4 vignetteColor : source_color = vec4(0.0, 0.0, 0.0, 1.0);

void fragment() {
	float dist = distance(UV, vec2(0.5));
	float vignette = smoothstep(innerRadius, innerRadius + softness, dist);
	COLOR = vec4(vignetteColor.rgb, vignette * vignetteColor.a);
}