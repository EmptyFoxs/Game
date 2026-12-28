shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// Grain follows the axle instead of swimming over the turning blades.
uniform sampler2D oak : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 timber;
varying float height;
void vertex(){
	timber=VERTEX;
	height=(MODEL_MATRIX*vec4(VERTEX,1.)).y;
}
void fragment(){
	float radial=length(timber.xy);
	vec2 grain=vec2(radial*.34+timber.z*.14, timber.z*.65+(timber.x+timber.y)*.141);
	float vein=texture(oak,grain).g*(OUTPUT_IS_SRGB?2.54:8.1);
	float iron=step(1.5,UV.x);
	// Rising boards shed their water more slowly than those entering it.
	float high_water=mix(-1.28,.53,smoothstep(-.86,.94,(MODEL_MATRIX*vec4(timber,0.)).x));
	float wet=1.-smoothstep(-2.12,high_water,height+.21*(vein-.6));
	vec3 c=COLOR.rgb*mix(vec3(1.),vec3(.59,.68,.75),wet);
	c*=mix(clamp(vein+.22,.47,1.29),.8+.24*vein,iron);
	c*=mix(vec3(.58,.52,.47),vec3(.83,.82,.79),iron)*(.68+.32*smoothstep(.22,.91,radial));
	ALBEDO=OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS=mix(.79,.43,iron)-wet*.28;
	SPECULAR=.26+wet*.13;
	METALLIC=iron*.54;
}
