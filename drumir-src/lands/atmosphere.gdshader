shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform int zone;
uniform sampler2D grain:repeat_enable, filter_linear_mipmap;
varying float phase;
varying float mist;
void vertex(){
	vec4 v=MODEL_MATRIX[3];
	float t=INSTANCE_CUSTOM.x;
	phase=t;
	mist=INSTANCE_CUSTOM.y;
	float u=fract(t*12.687+TIME*(.081+.05*fract(17.67*t)));
	float size=.035+.071*fract(t*7.526);
	vec2 sheet=VERTEX.xy*size;
	if(zone==9 && mist>.5){
		v.x+=sin(TIME*.15+t*42.)*3.4;
		v.z+=sin(TIME*.12+t*35.)*.84;
		v.y=.74+.09*sin(TIME*.44+t*29.);
		sheet=VERTEX.xy*vec2(13.,1.41);
	}else if(zone==9){
		v.y=1.+sin(t*12.+TIME*.61)*.71;
		v.xz+=vec2(sin(t*81.+TIME*.73),cos(t*51.+TIME*.81))*.86;
	}else if(zone==10){
		v.y=4.2*u-.05;
		v.x+=sin(t*63.+TIME*1.72)*u;
		sheet.y*=2.;
		sheet*=sin(u*3.14159);
	}else{
		v.y=7.1*(1.-u)-.23;
		v.x+=u*5.1-2.55+sin(TIME*1.9+t*42.)*.52;
		v.z+=u*1.57+sin(t*22.+TIME*1.612);
		sheet.x+=sheet.y*-.61;
		sheet*=.86*sin(u*3.14159);
	}
	vec4 center=VIEW_MATRIX*v;
	POSITION=PROJECTION_MATRIX*vec4(center.xy+sheet,center.zw);
}
void fragment(){
	vec2 d=UV-.5;
	float k=dot(d,d);
	float a=1.-smoothstep(.017,.24,k);
	vec3 rgb=zone==9?vec3(.69,1.,.51):(zone==10?vec3(1.,.38,.092):vec3(.92,.99,1.));
	if(zone==9 && mist>.5){
		rgb=vec3(.53,.777,.72);
		a*=.28*texture(grain,UV*vec2(1.7,.34)+vec2(TIME*.018+phase,phase)).r;
	}else if(zone==9){
		a*=.63+.36*sin(TIME*2.7+phase*47.);
	}else if(zone==11){
		a*=.74;
	}
	ALBEDO=rgb;
	ALPHA=a;
}
