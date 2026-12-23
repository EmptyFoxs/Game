shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D plank : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D pores : source_color, repeat_enable, filter_linear_mipmap;
uniform float dusk = 0.;
uniform vec2 focus = vec2(17.,0.);
varying vec3 world;
varying vec3 axis;
varying vec3 tint;
varying vec3 eye;
void vertex() {
	tint=OUTPUT_IS_SRGB ? COLOR.rgb*.826 : COLOR.rgb*COLOR.rgb;
	if (UV.x>5.5 && UV.x<7.5) {
		float fabric=step(UV.x,6.5);
		float sway=sin(VERTEX.x*1.14+VERTEX.z*.77+TIME*1.37);
		VERTEX.xz+=vec2(.051,.039)*sway*smoothstep(.22,1.15,VERTEX.y)*(1.-.4*fabric);
	}
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis = mat3(MODEL_MATRIX)*NORMAL;
	eye=MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
}
void fragment() {
	vec3 p=world;
	// Each twig carries three pairs of narrow leaflets and a pointed terminal leaf.
	if (UV.x>6.5 && UV.x<7.5 && p.y>.55) {
		float x=abs(UV.x-7.)*2.564;
		float y=UV.y;
		float u=x/max(.35,1.-.82*y*y);
		float v=abs(fract((y-.24*u)*3.58)-.5);
		bool tips=(u<1. && v<.4*(1.-abs(u*2.-1.))+.07 && y>.204*u);
		bool apex=abs(x)*3.7+abs((y-.85)*6.)<1.;
		if(!tips && !apex && x>.04)discard;
	}
	// Geometric cutaway on the line of sight. Preserve low collision cues at the feet.
	if (p.y>.54) {
		vec3 o=vec3(focus.x,1.06,focus.y);
		vec3 ray=eye-o;
		vec3 v=p-o;
		float t=dot(v,ray)/max(1.,dot(ray,ray));
		vec3 d=v-ray*t;
		if (t>.027 && t<1.) {
			float dist=dot(d,d);
			float gap=1.04-.60*t;
			if(dist<gap*gap*4.8){
				float a=smoothstep(.54,.87,p.y)*(1.-smoothstep(2.77,4.8,dist/(gap*gap)));
				float hash=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
				if(hash<a)discard;
			}
		}
	}
	vec3 n=normalize(axis);
	vec3 sz=abs(n);
	bool top=sz.y>max(sz.x,sz.z);
	vec2 uv=top?p.xz:(sz.z>sz.x?vec2(p.x,-p.y):vec2(p.z,-p.y));
	vec2 st=uv*.39;
	vec3 fleck=texture(pores,st).rgb;
	vec3 surf=texture(stone,st).rgb;
	vec3 perturb=texture(relief,st).xyz*2.-1.;
	float wear=dot(fleck,vec3(.31,.53,.16));
	float patina=mix(.7,1.39,wear);
	float mat=UV.x;
	float rough=.75;
	float metal=0.;
	vec3 color=tint*patina;
	vec3 glow=vec3(0.);
	float depth=.081;
	if (mat<.5) {
		color=tint*mix(vec3(.47),surf*(OUTPUT_IS_SRGB?1.77:2.82),.73)*mix(.82,1.21,wear);
		rough=.81;
		depth=.38;
	} else if (mat<1.5) {
		color=tint*(texture(plank,uv*vec2(.61,.37)).rgb*2.75+vec3(.12));
		rough=.62;
	} else if (mat<2.5) {
		metal=.58;
		rough=.21+wear*.28;
		glow=tint*.052;
	} else if (mat<3.5) {
		vec2 s=vec2(uv.x*3.1,-p.y*4.89);
		s.x+=.5*mod(floor(s.y),2.);
		float v=fract(s.y);
		float u=fract(s.x);
		float shadow=smoothstep(.0,.16,v)*smoothstep(.005,.051,u);
		color=tint*patina*mix(.44,1.21,shadow);
		rough=.38;
		metal=.25;
		depth=.27;
	} else if (mat<4.5) {
		glow=tint*(.70+dusk*.66)*(1.9+.3*sin(TIME*3.86+p.z)+.31*cos(TIME*3.02+p.x));
	} else if (mat<5.5) {
		rough=.18;
		metal=.26;
		// Thin lead lattice across stained glass. Dusk lights the panes from within.
		vec2 stained=vec2(uv.x*3.8,uv.y*3.1);
		float lead=min(abs(fract(stained.x+stained.y)-.5),abs(fract(stained.x-stained.y)-.5));
		float glass=smoothstep(.012,.065,lead);
		color*=.26+.74*glass;
		glow=mix(tint*patina*.44,vec3(1.,.42,.09)*(.99+.22*sin(uv.y*3.)),dusk)*glass;
	} else if (mat<6.5) {
		color=tint*mix(.79,1.25,wear);
	} else if (mat<7.5) {
		NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(n.x,.75,n.z));
		glow=tint*.18;
	} else {
		vec2 w=vec2(p.x+p.y*.4,p.z+p.y*.15);
		vec2 wave=texture(relief,w*.68+TIME*vec2(-.091,.16)).rg-texture(relief,w*.87+TIME*vec2(.052,-.066)).rg;
		float crest=.5+.5*cos(length(w)*29.-TIME*5.+wave.y*2.);
		NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(wave.x,.06,wave.y)*.87);
		color=tint*mix(.58,1.01,crest);
		rough=.136;
		metal=.28;
		glow=color*.35+vec3(.36,.58,.66)*smoothstep(.24,.54,wave.x);
	}
	vec3 tangent=top || sz.z>sz.x ? vec3(1.,0.,0.) : vec3(0.,0.,1.);
	vec3 bitangent=top ? vec3(0.,0.,1.) : vec3(0.,1.,0.);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(tangent*perturb.x+bitangent*perturb.y)*depth);
	float base=smoothstep(-.072,.84,p.y);
	ALBEDO=color*mix(.66,1.,base);
	ROUGHNESS=rough;
	METALLIC=metal;
	EMISSION=glow;
	AO=mix(.56,1.,base);
}
