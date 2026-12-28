shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D bark : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 place;
void vertex(){
	place=VERTEX;
	float gust=sin(TIME*1.13+VERTEX.x*.76+VERTEX.z*.87);
	float ripple=sin(TIME*2.35+VERTEX.x*2.7+VERTEX.y*1.8);
	VERTEX.xz+=(gust*.036+ripple*.018)*vec2(1.,.45)*UV.y;
}
void fragment(){
	vec3 col=COLOR.rgb;
	if(UV.x>.74){
		col*=texture(bark,UV2*vec2(.73,.41)).rgb*(OUTPUT_IS_SRGB?2.16:4.7);
	}else{
		float speckle=texture(grain,place.xz*.78+place.y*.23).r;
		col*=.72+.58*speckle;
		if(UV.x>.18){
			// Broad leaves carry a raised vein and fine lateral ribbing.
			float ridge=1.-smoothstep(.002,.07,abs(UV2.x-.5));
			float ribs=sin(36.*UV2.y-8.*abs(UV2.x-.5));
			float fade=1.-smoothstep(.022,.095,fwidth(UV2.y));
			col*=1.+fade*(.27*ridge+.066*ribs);
		}
	}
	ALBEDO=OUTPUT_IS_SRGB?col:pow(max(col,vec3(.001)),vec3(2.2));
	SPECULAR=.14;
	ROUGHNESS=.79;
}
