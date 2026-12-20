shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never, shadows_disabled;

// A single translucent shell around the sword's narrow inlaid rune.
// It inherits the skinned mesh pose, without another light source.
varying float pulse;

void vertex() {
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	pulse = .5 + .5 * sin(dot(p,vec3(8.0,12.0,9.0)) - TIME * 5.3);
	VERTEX += NORMAL * (.043 + .012 * pulse);
}

void fragment() {
	float fade = max(0.0,dot(NORMAL,VIEW));
	ALBEDO = mix(vec3(.32,.08,.92),vec3(.08,.58,1.0),pulse);
	ALPHA = fade * fade * (.35 + .26 * pulse);
}
