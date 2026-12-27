shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

uniform sampler2D planks : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D grain : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 focus = vec3(999.0);
uniform vec2 drive = vec2(0.0);
uniform bool detailed = false;
uniform bool shell = false;
uniform float opening = 0.0;
varying vec3 world;
varying vec3 eye;
varying vec3 point;
varying vec3 axis;
varying vec3 tint;
varying float kind;

mat2 turn(float t) {
	return mat2(vec2(cos(t),sin(t)),vec2(-sin(t),cos(t)));
}
void vertex() {
	// Material class in the units, moving group in the tens.
	kind=mod(UV.x+.1,10.)-.1;
	point=VERTEX;
	axis=NORMAL;
	if(UV.x>9.5) {
		vec2 center=vec2(1.02,2.30);
		vec2 hinge=vec2(2.99,2.34);
		mat2 axle=turn(drive.x);
		float angle=(.26*sin(drive.x*2.-.1)+.14*sin(drive.x*3.))*drive.y;
		mat2 swing=turn(angle);
		if(UV.x<19.5) {
			VERTEX.yz=center+axle*(VERTEX.yz-center);
			NORMAL.yz=axle*NORMAL.yz;
		} else if(UV.x<29.5) {
			VERTEX.xy=hinge+swing*(VERTEX.xy-hinge);
			NORMAL.xy=swing*NORMAL.xy;
		} else if(UV.x<39.5 && VERTEX.x<3.49) {
			VERTEX.xy=hinge+swing*(VERTEX.xy-hinge);
		} else if(UV.x>39.5 && VERTEX.x>4.5) {
			VERTEX.yz=center+axle*(VERTEX.yz-center);
		}
	}
	eye=MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	tint=OUTPUT_IS_SRGB?COLOR.rgb*.89:COLOR.rgb*COLOR.rgb;
}

void fragment() {
	// Opaque depth throughout the transition. Roll back from the lintel to
	// the ridge and rear eaves. Feather only the narrow moving cut edge.
	if(shell && opening>0.) {
		vec3 reach=(point-vec3(0.,2.28,3.24))*vec3(.80,.65,.88);
		float distance_to_door=length(reach);
		float radius=opening*7.82;
		if(distance_to_door+0.14<radius) discard;
		if(distance_to_door<radius) {
			float grain_cut=fract(dot(floor(FRAGCOORD.xy),vec2(.75488,.56984)));
			if(distance_to_door+.14*grain_cut<radius) discard;
		}
	}
	vec3 sight=eye-focus;
	float d=dot(world-focus,sight)/max(.01,dot(sight,sight));
	if(d>0. && d<1. && world.y>focus.y-.64) {
		vec3 v=world-focus-d*sight;
		float fade=1.-smoothstep(1.12,2.66,dot(v,v));
		float stipple=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
		if(stipple<fade) discard;
	}
	// The oblique camera sees the east wall in front of the foundry.
	// Lower only its near side when indoors, leaving the far walls intact.
	if(!shell && opening>0. && point.x>3.41 && point.y>.42 && point.z>-2.84 && eye.x>world.x && focus.x<world.x) {
		float sill=mix(3.35,.52,opening)+.23*smoothstep(1.6,2.84,abs(point.z));
		if(point.y>sill) discard;
	}
	vec3 n=abs(axis);
	bool top=n.y>max(n.x,n.z);
	vec2 uv=top?point.xz:vec2(n.z>n.x?point.x:point.z,-point.y);
	vec3 col=tint;
	vec3 glow=vec3(0.);
	vec3 fleck=texture(stone,uv*.84).rgb;
	float scale=OUTPUT_IS_SRGB?1.0:2.1;
	float wear=clamp(fleck.g*scale,0.,1.);
	float metal=0.;
	float rough=.79;
	if(kind<.5) {
		col*=.54+fleck*scale*1.12;
	} else if(kind<1.5) {
		vec2 wood=uv*vec2(.43,.58);
		col*=.50+texture(planks,wood).rgb*(OUTPUT_IS_SRGB?1.46:4.85);
		if(detailed) {
			vec2 relief=texture(grain,wood).xy-.5;
			vec3 horizontal=top || n.z>n.x ? vec3(1.,0.,0.) : vec3(0.,0.,1.);
			vec3 vertical=top ? vec3(0.,0.,1.) : vec3(0.,-1.,0.);
			NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*(horizontal*relief.x+vertical*relief.y)*.54);
		}
		if(col.b>col.r*1.66) glow=col*.32;
	} else if(kind<2.5) {
		col*=mix(vec3(.48,.71,.67),vec3(1.06),smoothstep(.15,.43,wear));
		metal=.43;
		rough=.33+wear*.28;
		glow=.17*col;
	} else if(kind<3.5) {
		col*=.66+.78*wear;
		rough=.53;
	} else if(kind>4.5 && kind<5.5) {
		glow=col*(.63+.11*sin(drive.x*3.+point.x*3.));
		rough=.81;
	} else if(kind>7.5) {
		float bubble=sin(39.*point.z+drive.x*10.);
		col*=.94+.16*bubble;
		rough=.23;
		glow=col*.14;
	} else {
		if(detailed) col*=.94+.07*sin(uv.x*96.)*sin(uv.y*110.);
		glow=col*.16;
	}
	// A soft daylight wash on the work surface and the casting bench.
	float bench=1.-smoothstep(.21,1.49,length(point-vec3(-2.70,1.32,-.75)));
	float forge=1.-smoothstep(.17,1.22,length(point-vec3(2.6,1.34,-1.69)));
	glow+=col*(bench*vec3(.29,.25,.21)+forge*vec3(.34,.21,.17));
	float rim=min(3.57-abs(point.x),3.08-abs(point.z));
	float floor_shadow=1.-smoothstep(.02,.91,abs(rim));
	float ao=1.-.36*floor_shadow*(1.-smoothstep(.03,.85,point.y));
	ALBEDO=col*ao;
	ROUGHNESS=rough;
	METALLIC=metal;
	EMISSION=glow;
}
