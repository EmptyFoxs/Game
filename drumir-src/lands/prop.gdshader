shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D relief:hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D plank:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D rock:source_color,repeat_enable,filter_linear_mipmap;
uniform vec3 foliage;
uniform vec3 flowers;
uniform vec3 mood;
uniform int zone;
varying vec3 world;
varying vec3 axis;
varying vec3 tint;
void vertex(){
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float sway=sin(p.x*.62+p.z*.96+TIME*1.78);
	if(UV.x>2.5 && UV.x<4.5){
		VERTEX.xz+=vec2(.045,.018)*sway*smoothstep(.03,.46,p.y);
	}else if(UV.x>6.5 && UV.x<7.5){
		VERTEX.z+=.074*sway*(1.-UV.y);
	}else if(UV.x>8.5){
		float f=sin(p.x*24.+p.z*8.34+TIME*11.);
		VERTEX.xyz+=vec3(.055,.185,.033)*f*UV.y;
	}
	tint=OUTPUT_IS_SRGB?COLOR.rgb*.87:COLOR.rgb*COLOR.rgb;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=mat3(MODEL_MATRIX)*NORMAL;
}
void fragment(){
	vec3 a=normalize(axis);
	vec3 u=abs(a);
	bool top=u.y>max(u.x,u.z);
	vec2 uv=top?world.xz:(u.z>u.x?vec2(world.x,-world.y):vec2(world.z,-world.y));
	float k=UV.x;
	vec3 c=tint;
	vec3 e=vec3(0.);
	vec3 n=texture(relief,uv*.45).xyz*2.-1.;
	float d=.09;
	float rough=.81;
	float metal=0.;
	if(k<.5){
		c*=texture(stone,uv*.35).rgb*(OUTPUT_IS_SRGB?1.54:2.9)+vec3(.13);
		d=.41;
	}else if(k<1.5){
		c*=texture(rock,uv*.32).rgb*(OUTPUT_IS_SRGB?1.6:3.72)+vec3(.12);
		d=.61;
	}else if(k<2.5){
		c*=texture(plank,uv*vec2(.76,.27)).rgb*(OUTPUT_IS_SRGB?1.67:3.2)+vec3(.095);
		if(world.y<.11 && top){
			c*=1.53;
			e=c*.093;
		}
		d=.28;
	}else if(k<4.5){
		c*=k<3.5?foliage:mix(foliage,vec3(.76,1.,.74),.54);
		NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(a.x,.89,a.z));
		e=c*.113;
	}else if(k<5.5){
		rough=.18;
		metal=.36;
		e=c*(.83+.28*sin(TIME*1.56+world.z));
	}else if(k<6.5){
		rough=.29;
		metal=.58;
		e=c*.09;
	}else if(k<7.5){
		c*=1.+.21*n.z;
	}else if(k<8.5){
		c*=flowers;
		e=c*.21;
	}else{
		e=c*(1.9+.38*sin(TIME*9.+world.x*4.3));
	}
	vec3 tangent=top || u.z>u.x ? vec3(1.,0.,0.) : vec3(0.,0.,1.);
	vec3 bitangent=top ? vec3(0.,0.,1.) : vec3(0.,1.,0.);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(tangent*n.x+bitangent*n.y)*d);
	float x=smoothstep(-.08,.44,world.y);
	if(zone==9){
		float moss=smoothstep(.22,.91,n.y+.18)*smoothstep(.15,.83,a.y);
		if(k<2.5)c=mix(c,c*vec3(.62,1.31,.56),moss);
		if(k<2.5 && world.y<.34)rough=.36;
	}else if(zone==10){
		if(k<1.5){
			c*=vec3(.46,.51,.61);
			e+=vec3(.16,.034,.003)*(1.-smoothstep(.07,.82,world.y))*(.45+.4*n.x);
		}
		if(k>5.5 && k<6.5){metal=.37;rough=.36;}
	}else if(zone==11){
		float cap=smoothstep(.41,.78,a.y+.29*n.y+.13*n.x);
		if(k>5.5 && k<6.5 && c.b>c.r*1.36){
			vec3 frost=texture(rock,uv*vec2(.39,.21)).rgb;
			c=mix(c,vec3(.445,.743,.858),.33);
			c*=.77+frost.r*.61;
			rough=.46;
			d=.28;
			e+=vec3(.039,.098,.143)*clamp(world.y,.0,1.6);
		}
		if(k<2.5 || (k>5.5 && k<6.5)){
			c=mix(c*vec3(.61,.74,.96),vec3(.78,.89,.97)*(.86+.13*n.z),cap);
			rough=mix(rough,.73,cap);
			metal*=1.-cap;
			e+=vec3(.082,.154,.231)*cap;
		}
	}
	ALBEDO=c*mix(.56,1.,x)*mood;
	AO=mix(.66,1.,x);
	EMISSION=e;
	ROUGHNESS=rough;
	METALLIC=metal;
}
