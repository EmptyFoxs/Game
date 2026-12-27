shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 gesture = vec4(0.0);
uniform bool mother = false;
uniform bool fine = false;
varying float slot;
varying vec3 tone;

void vertex() {
	slot=UV2.x;
	float blink=gesture.x;
	float speaking=gesture.y;
	float joy=gesture.w;
	if (slot>4.5 && slot<5.5) {
		VERTEX.y=mix(VERTEX.y,UV2.y,blink);
	} else if ((slot>5.5 && slot<6.5) || slot>8.5) {
		VERTEX.y+=UV2.y*blink;
	} else if (slot>6.5 && slot<7.5) {
		VERTEX.y+=.004*joy*UV.x+.0025*speaking*(1.-UV.x)-.003*blink;
	} else if (slot>7.5 && slot<8.5) {
		VERTEX.y+=speaking*UV2.y+.0056*joy*UV.x*UV.x;
		VERTEX.x*=1.+.09*joy-.08*speaking;
		VERTEX.z+=.002*speaking-.001*joy;
	} else if (slot<.5) {
		float jaw=1.-smoothstep(-.134,-.086,VERTEX.y);
		VERTEX.y-=.008*speaking*jaw;
		VERTEX.z-=.003*jaw*speaking;
	}
	tone=OUTPUT_IS_SRGB?COLOR.rgb:COLOR.rgb*COLOR.rgb;
}
void fragment() {
	vec3 ink=tone;
	float metal=0.;
	float rough=.68;
	float spec=.24;
	if (slot>4.5 && slot<5.5) {
		vec2 eye=vec2(UV.x-gesture.z*.30,UV.y*.40-.03);
		float r=length(eye);
		float aa=clamp(fwidth(r),.025,.14);
		vec3 iris=mother?vec3(.31,.20,.083):vec3(.086,.33,.335);
		iris*=1.-.37*eye.y;
		iris=mix(iris,vec3(.068,.045,.043),smoothstep(.34,.45,r));
		iris=mix(vec3(.035,.021,.025),iris,smoothstep(.22-aa,.22+aa,r));
		float shine=1.-smoothstep(.045,.12+aa,length(eye-vec2(-.14,.16)));
		iris=mix(iris,vec3(.96,.935,.83),shine);
		ink=mix(OUTPUT_IS_SRGB?iris:iris*iris,ink,smoothstep(.45-aa,.45+aa,r));
		rough=.40;
	} else if (slot>1.5 && slot<2.5) {
		metal=.39;
		rough=.39;
	} else if (fine && slot>.5 && slot<1.5) {
		float strand=UV.x*19.+.6*sin(UV.y*8.);
		float aa=1.-smoothstep(.12,.75,fwidth(strand));
		ink*=1.+.093*sin(6.283*strand)*aa;
		rough=.53;
	} else if (fine && slot>3.5 && slot<4.5) {
		vec2 thread=UV*vec2(93.,41.);
		float aa=1.-smoothstep(.18,.78,length(fwidth(thread)));
		ink*=1.+.065*sin(6.283*thread.x)*cos(6.283*thread.y)*aa;
	}
	ALBEDO=ink;
	METALLIC=metal;
	ROUGHNESS=rough;
	SPECULAR=spec;
}
