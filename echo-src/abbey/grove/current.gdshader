shader_type spatial;
render_mode cull_disabled, unshaded;

vec2 turn(vec2 v, float angle) {
	float cs = cos(angle), sn = sin(angle);
	return vec2(cs*v.x - sn*v.y, sn*v.x + cs*v.y);
}

void vertex() {
	float i = float(INSTANCE_ID);
	float t = TIME + i*3.7311;
	if (i < 52.) {
		float age = fract(t*.113);
		VERTEX *= smoothstep(0.,.046,age)*(1.-smoothstep(.91,1.,age));
		VERTEX.xz = turn(VERTEX.xz,t*2.17);
		VERTEX.xy = turn(VERTEX.xy,t*1.42);
		VERTEX.yz = turn(VERTEX.yz,t*1.16);
		VERTEX += vec3(-10.8+mod(i*11.53,17.)+age*4.1+sin(t*1.7)*.42,
			5.8*(1.-age)+.056, -23.7+mod(i*13.61,42.6)+.54*cos(t*1.24));
	} else {
		float x = -14.+mod(t*(1.16+.32*sin(i*6.17)),28.);
		float z = mod(i*1.684,6.8)-3.4+sin(t*.75)*.3;
		VERTEX.xz = turn(VERTEX.xz,.66*t) + vec2(x,z);
		// Keep each corner just above the travelling waves in river.gdshader.
		vec2 phase = vec2(dot(VERTEX.xz, vec2(1.55, .67)), dot(VERTEX.xz, vec2(.86, -1.7)))
			- TIME * vec2(1.65, 1.3);
		VERTEX.y += -2.178 + dot(sin(phase), vec2(.065,.043));
	}
}

void fragment() {
	vec3 dry = COLOR.rgb*.78;
	ALBEDO = OUTPUT_IS_SRGB ? dry : pow(dry,vec3(2.2));
}
