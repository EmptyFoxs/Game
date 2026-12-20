shader_type spatial;
render_mode cull_disabled;
uniform sampler2D bark:source_color,repeat_enable,filter_linear_mipmap;
uniform vec3 foliage;
uniform vec3 mood;
uniform int zone;
varying vec3 world;
varying vec3 tint;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(UV.x>2.5){
		float breeze=sin(p.x*.62+p.z*.96+TIME*1.78);
		VERTEX.xz+=vec2(.064,.037)*breeze*UV.y;
	}
	tint=OUTPUT_IS_SRGB?COLOR.rgb*.87:COLOR.rgb*COLOR.rgb;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec3 a=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
	vec2 uv=vec2(world.x*.52+world.z*.41,-world.y*.28);
	vec3 skin=texture(bark,uv).rgb;
	vec3 c=tint;
	vec3 e=vec3(0.);
	if(UV.x>2.5){
		// Irregular individual leaflets along each wind-bent branch.
		float x=clamp((UV.x-3.)/.34,0.,1.);
		float y=UV.y;
		float frond=abs(fract((y-x*.26)*6.37)-.5);
		float edge=1.-abs(y*2.-1.);
		if(x>.059 && (frond>.27+.13*edge-.14*x || x>edge*1.25+.04))discard;
		float rise=smoothstep(1.21,6.21,world.y);
		c*=foliage*(.55+.48*rise)*(.82+.41*x+.22*y);
		c=mix(c,c*skin*(OUTPUT_IS_SRGB?2.54:5.7),.29);
		NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(a.x,.69,a.z));
		e=c*.093;
	}else{
		c*=skin*(OUTPUT_IS_SRGB?2.3:4.1)+vec3(.17);
	}
	ALBEDO=c*mood*mix(.47,1.,smoothstep(.0,.56,world.y))*(OUTPUT_IS_SRGB?.86:1.);
	EMISSION=e;
	ROUGHNESS=.88;
}
