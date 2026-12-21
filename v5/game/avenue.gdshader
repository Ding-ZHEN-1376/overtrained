shader_type spatial;
render_mode cull_disabled;
varying vec3 street;
uniform bool waterside = false;
void vertex() {
	street = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
float grain(vec2 p) {
	vec3 a = fract(vec3(p.xyx) * vec3(.1031, .103, .0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}
void fragment() {
	vec3 c = COLOR.rgb;
	vec2 p = street.xz;
	float grad = max(length(fwidth(p)), 0.0001);
	float close = 1.0 - smoothstep(.039, .17, grad);
	ROUGHNESS = .82;
	if (!waterside) {
		float dusty = (grain(floor(p * 86.0)) - .5) * .127 * (1.0 - smoothstep(.01, .046, grad));
		if (street.y < -.024 && c.r > .47) {
			vec2 cell = p * vec2(1.25, 1.72);
			cell.x += .5 * mod(floor(cell.y), 2.);
			vec2 edges = .5 - abs(fract(cell) - .5);
			float grout = 1. - smoothstep(.001, .011 + grad * .66, min(edges.x,edges.y));
			c *= 1. + dusty * .52 + (grain(floor(cell)) - .5) * .063 - .21 * grout * close;
		} else if (street.y < .014) {
			c *= 1. + dusty + (grain(floor(p * 4.6)) - .5) * .038 * close;
		}
	} else if (street.y < .11 && c.g > c.r * 1.65 && c.b > c.r * 1.86) {
		float u = TIME * .853;
		float ripple = sin(1.56 * p.y + sin(p.x * .72 + u) + u) * .62
			+ sin(p.y * 4.8 - u + sin(p.x * 1.3 + u * .7)) * .31
			+ sin(p.y * 8.2 + p.x * .51 + 1.97 * u) * .15;
		float glint = smoothstep(.83, .92 + min(.6, grad * 2.), ripple);
		c = c * (.937 + .061 * ripple) + vec3(.29, .265, .213) * glint;
		ROUGHNESS = .48;
	}
	ALBEDO = c;
}
