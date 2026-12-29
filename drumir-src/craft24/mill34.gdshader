shader_type spatial;
uniform float rain34=0.;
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
	// The turning wheel keeps its own waterline even in dry weather.
	wet=max(wet,rain34*(.51+.12*clamp(vein,0.,1.))*(1.-iron));
	vec3 c=COLOR.rgb*mix(vec3(1.),vec3(.66,.78,.86),wet);
	c*=mix(clamp(vein+.22,.47,1.29),.8+.24*vein,iron);
	c*=mix(vec3(.64,.635,.62),vec3(.97,.97,.95),iron)*(.68+.32*smoothstep(.22,.91,radial));
	// Wet edges of the paddle and the riveted tyre reflect the open sky.
	float rim=1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.);
	float glimmer=smoothstep(.51,1.22,vein)*wet*(.41+.59*rim);
	float sheen=smoothstep(1.57,1.71,radial)*(.048+.163*glimmer+.084*iron);
	vec3 steel=vec3(.57,.79,1.)*(sheen+.10*iron*rim);
	EMISSION=OUTPUT_IS_SRGB ? steel : pow(steel,vec3(2.2));
	ALBEDO=OUTPUT_IS_SRGB ? c : pow(c,vec3(2.2));
	ROUGHNESS=mix(.79,.43,iron)-wet*.28;
	SPECULAR=.26+wet*.13;
	METALLIC=iron*.54;
}
