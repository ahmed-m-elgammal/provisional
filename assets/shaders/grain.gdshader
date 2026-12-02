shader_type canvas_item;
// Print grain: static paper noise, a halftone dot screen and a soft vignette. No screen texture needed.
uniform float strength : hint_range(0.0, 1.0) = 0.6;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 px = FRAGCOORD.xy;
	float g = hash(floor(px * 0.5));
	vec2 c = fract(px / 5.0) - 0.5;
	float dots = smoothstep(0.42, 0.22, length(c));
	vec2 sv = UV - 0.5;
	float vig = smoothstep(0.30, 0.80, length(sv * vec2(1.0, 1.2)));
	float a = (g * 0.10 + dots * 0.045) * strength + vig * 0.38 * strength;
	COLOR = vec4(0.04, 0.06, 0.11, a);
}
