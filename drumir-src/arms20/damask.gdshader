shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

// Opaque facets. The vertex alpha channel on gems/veins carries the
// inscription mask. No extra light, transparent pass or player-wide tint.
varying float metal_y;
varying float mark;
varying vec3 enamel;

void vertex() {
	metal_y = VERTEX.y;
	mark = 1.0 - COLOR.a;
	enamel = COLOR.rgb;
}

void fragment() {
	float edge = 1.0 - clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0);
	float flash = max(sin(metal_y * 6.3 - TIME * 3.4), 0.0);
	flash = flash * flash * flash * flash;
	float rim = edge * edge;
	ALBEDO = enamel;
	ROUGHNESS = 0.28 + mark * 0.19;
	METALLIC = 0.58 - mark * 0.38;
	EMISSION = enamel * (0.10 + rim * 0.21 + mark * (0.94 + flash * 1.25));
}
