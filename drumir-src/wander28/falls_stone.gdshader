shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D ridges : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D plank : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 focus;
uniform vec4 mechanism; // Tilt, lid, water in left and right bowls.
uniform bool running=false;
uniform bool close_view=false;
varying vec3 world;
varying vec3 local;
varying vec3 axis;
varying vec3 tint;
varying vec3 eye;
varying float kind;
mat2 turn(float a){
	return mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
}
void vertex(){
	kind=mod(UV.x+.1,10.)-.1;
	if (kind>7.5 && kind<8.5){
		float level=UV.x>19.?mechanism.w:mechanism.z;
		vec2 center=vec2(UV.x>19.?3.35:1.85,1.05);
		VERTEX.xz=center+(VERTEX.xz-center)*(.46+.54*level);
		VERTEX.y=1.095+.234*level+.006*sin(TIME*3.+9.*VERTEX.x);
		if (level<.01) VERTEX.y=-.2;
	} else if (kind>8.5 && !running){
		VERTEX.y=-.2;
	}
	if (UV.x>9.5){
		bool bowl=UV.x>19.;
		vec2 pivot=bowl?vec2(1.19,1.05):vec2(.55,-3.65);
		mat2 hinge=turn(bowl?mechanism.x*.65:-mechanism.y*1.40);
		VERTEX.yz=hinge*(VERTEX.yz-pivot)+pivot;
		NORMAL.yz=hinge*NORMAL.yz;
	}
	local=VERTEX;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=mat3(MODEL_MATRIX)*NORMAL;
	eye=MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
	tint=OUTPUT_IS_SRGB?COLOR.rgb*.9:COLOR.rgb*COLOR.rgb;
}
void fragment(){
	// Cut only geometry in front of the player. Aiming from the side
	// must also reveal the niche while leaving the outer ridge intact.
	vec3 dir=eye-focus;
	float t=dot(world-focus,dir)/max(.01,dot(dir,dir));
	if (t>0. && t<1. && world.y>focus.y-.85){
		vec3 d=(world-focus)-dir*t;
		float dist=dot(d,d);
		float mask=1.-smoothstep(1.32,2.96,dist);
		float hash=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
		if (hash<mask) discard;
	}
	vec3 n=normalize(axis);
	vec3 slope=abs(n);
	bool top=slope.y>max(slope.x,slope.z);
	vec2 uv=top?local.xz:vec2(slope.z>slope.x?local.x:local.z,-local.y);
	vec3 col=tint;
	vec3 glow=vec3(0.);
	float shine=0.;
	float rough=.78;
	if (kind<.5){
		vec3 detail=texture(rock,uv*.47).rgb;
		float damp=(1.-smoothstep(.0,1.38,local.y))*.44+
			(1.-smoothstep(.09,1.42,abs(local.z)))*(1.-smoothstep(1.47,2.86,abs(local.x)))*.52;
		col*=detail*(OUTPUT_IS_SRGB?1.18:2.61)+vec3(.39,.45,.47);
		col*=mix(vec3(1.),vec3(.52,.67,.71),damp);
		rough=.81-.51*damp;
		if (close_view){
			vec2 heightmap=texture(ridges,uv*.47).xy-.5;
			vec3 dx=top || slope.z>slope.x?vec3(1.,0.,0.):vec3(0.,0.,1.);
			vec3 dy=top?vec3(0.,0.,1.):vec3(0.,-1.,0.);
			NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*(dx*heightmap.x+dy*heightmap.y)*.65);
			float seam=abs(fract(local.y*1.32+local.x*.18+detail.g*.32)-.5);
			col*=.79+.21*smoothstep(.03,.16,seam);
		}
		float moss=smoothstep(.43,.88,n.y)*smoothstep(.19,.62,detail.g+.14);
		col=mix(col,col*vec3(.82,1.17,.54),moss);
	} else if (kind<1.5){
		col*=.43+texture(plank,uv*vec2(.52,.88)).rgb*(OUTPUT_IS_SRGB?1.68:3.26);
	} else if (kind<2.5){
		shine=.39;
		rough=.31;
		col*=.85+.22*texture(rock,uv*1.85).g;
		glow=col*.24;
	} else if (kind>7.5){
		rough=.19;
		glow=col*(.24+.12*sin(36.*local.y+TIME*9.));
	} else if (kind>5.5){
		glow=col*.15;
	} else if (kind>3.5){
		glow=col*(.66+.055*cos(TIME*2.));
		rough=.36;
	}
	// Warm alcove bounce without an additional omnidirectional light.
	float niche=1.-smoothstep(.73,1.94,length(local-vec3(0.,.72,-3.38)));
	glow+=col*vec3(.42,.32,.21)*niche;
	ALBEDO=col;
	ROUGHNESS=rough;
	METALLIC=shine;
	EMISSION=glow;
}
