shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

uniform sampler2D flow_texture : repeat_enable, filter_linear_mipmap;
varying vec2 river;

void vertex(){
	river = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	VERTEX.y += 0.052 * sin(river.y * 3.7 + TIME * 2.3) + 0.04 * sin(river.x * 2.7 - TIME * 3.3);
}

void fragment(){
	vec2 current = river * vec2(0.063, 0.157);
	float cloud = texture(flow_texture, current * 0.35 + vec2(-TIME * 0.037, 0.0)).r;
	vec2 warp = (texture(flow_texture, current * 0.55 - vec2(TIME * 0.069, 0.0)).rg - 0.5) * 0.24;
	float a = texture(flow_texture, current + warp - vec2(0.12 * TIME, 0.0)).r;
	float b = texture(flow_texture, current * 2.38 + warp + vec2(-0.16 * TIME, 0.02 * TIME)).r;
	float edge = smoothstep(3.28, 5.65, abs(river.y) + (cloud - 0.44) * 2.06);
	float crest = smoothstep(0.73, 0.85, a * 0.74 + b * 0.26 + edge * 0.24);
	vec3 blue = mix(vec3(0.017, 0.121, 0.16), vec3(0.056, 0.49, 0.469), cloud * 0.94 + a * 0.28);
	blue += vec3(0.034, 0.084, 0.09) * b;
	blue = mix(blue, vec3(0.59, 0.87, 0.856), crest);
	ALBEDO = OUTPUT_IS_SRGB ? blue : pow(blue, vec3(2.2));
	EMISSION = ALBEDO * 0.29;
	ROUGHNESS = 0.39;
	SPECULAR = 0.46;
	NORMAL_MAP = vec3(0.48+a*0.046, 0.43+b*0.14, 1.0);
}
