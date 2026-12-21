shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;

// The pad and frame keep their upholstery and steel colours through the highlight.
uniform vec3 edge_color : source_color = vec3(0.17, 0.95, 0.92);
void fragment() {
	float rim = pow(clamp(1.0 - abs(dot(normalize(VIEW), NORMAL)), 0.0, 1.0), 2.7);
	float pulse = 0.5 + 0.5 * sin(TIME * 5.0);
	ALBEDO = edge_color;
	ALPHA = 0.06 + 0.03 * pulse + rim * (0.45 + 0.18 * pulse);
}
