shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D board : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fibers : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D granite : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D grit : hint_normal, repeat_enable, filter_linear_mipmap;
uniform int grade33=1;
varying vec3 pos;
varying vec3 axis;

void vertex(){
	pos=VERTEX;
	axis=NORMAL;
}
void fragment(){
	vec3 col=COLOR.rgb;
	vec3 n=abs(axis);
	vec2 uv=n.y>max(n.x,n.z)?pos.xz:(n.z>n.x?pos.xy:pos.zy);
	float role=COLOR.a;
	float metal=0.;
	float polish=.72;
	float occlusion=1.;
	vec3 light=vec3(0.);
	vec3 bump=vec3(0.);
	// UVs are local to the individual top faces. Keep the two wheel
	// ruts continuous through all the joints and skip small details at range.
	vec2 face=abs(UV);
	float aa=max(.001,max(fwidth(UV.x),fwidth(UV.y)));
	float close=1.-smoothstep(.078,.34,aa);
	if(role<.25){
		// Sample the centre of a single photographed stave. The dark grooves
		// between adjacent boards belong to physical gaps, not the texture.
		vec2 wood=vec2(uv.x*.44,pos.y*.64);
		if(role<.05){
			float z=pos.z*(42./12.72)+21.;
			float k=floor(z);
			wood=vec2((mod(k*7.,9.)+fract(z)*.78+.11)/9.+.055,pos.x*.309+k*.381);
			float edge=smoothstep(1.85,3.62,abs(pos.x));
			float wear=1.-smoothstep(.15,1.09,abs(abs(pos.x)-.96));
			occlusion=1.-edge*.39;
			col*=mix(vec3(1.),vec3(.72,.85,.78),edge)*(1.+wear*.115);
			polish=.71-wear*.23;
		}else if(role<.15){
			wood=vec2(uv.y*.37+.083,uv.x*.38);
		}
		vec3 grain=texture(board,wood).rgb;
		vec2 fiber=texture(fibers,wood).rg-.5;
		col*=clamp(.18+grain*(OUTPUT_IS_SRGB?2.48:9.6),vec3(.31),vec3(1.43));
		if(grade33>=2 && role<.05 && axis.y>.99){
			float rim=1.-smoothstep(.827-aa,1.+aa,face.y+fiber.y*.33);
			float split=1.-smoothstep(.01,.22+aa,abs(UV.y+fiber.x*.36-.23));
			float crack=split*smoothstep(.57,.98,face.x+.08*fiber.y);
			// Old cart tracks have polished out the high fibres. Darker
			// uncompressed oak remains at the edges and by the uprights.
			float rut=1.-smoothstep(.038,.174,abs(abs(pos.x)-.96+fiber.x*.11));
			col*=mix(vec3(.83,.78,.70),vec3(1.,.98,.93),rim)*(1.-.41*close*crack);
			polish=mix(.78, .48, .62*rut+.38*rim);
			fiber*=1.24-.63*rut;
		}
		bump=role<.05 ? vec3(fiber.y,0.,fiber.x)*1.05 : vec3(fiber.x,fiber.y,fiber.x)*.47;
	}else if(role<.46){
		float patina=texture(board,uv*1.415).r;
		col*=.77+patina*.92;
		polish=.31+patina*.18;
		metal=role<.36?.75:.59;
	}else if(role<.55){
		float strand=sin((pos.z+pos.y+pos.x*.37)*152.);
		col*=.94+.13*strand;
		polish=.89;
	}else if(role<.65){
		vec3 surface=texture(granite,uv*.248).rgb;
		vec2 grain=texture(grit,uv*.248).rg-.5;
		col*=.252+surface*(OUTPUT_IS_SRGB?.802:1.53);
		bump=n.y>.51 ? vec3(grain.x,0.,grain.y) : vec3(grain.x,grain.y,grain.x);
		polish=.91-surface.r*.23;
		if(grade33>=2 && axis.y>.99){
			// Pale chisel marks on the crest, dark mortar below. A second
			// scale of the same stone breaks up the east gate's long runs.
			float chip=grain.x*.42+grain.y*.34;
			if(grade33>=3){
				vec2 detail=texture(grit,uv*.965+vec2(.36,.79)).rg-.5;
				bump.xz+=detail*.54;
				chip+=detail.x*.59;
			}
			float edge=max(face.x,face.y)+chip;
			float lip=smoothstep(.72-aa,.90+aa,edge)*(1.-smoothstep(.89-aa,1.+aa,edge));
			float grout=smoothstep(.87-aa,1.05+aa,edge);
			float moss=grout*smoothstep(1.43,2.1,abs(pos.z))*smoothstep(6.,12.,pos.x);
			float polish_path=1.-smoothstep(.035,.20,abs(abs(pos.z)-.96+chip*.094));
			float track=polish_path*smoothstep(15.,17.,pos.x);
			col*=mix(vec3(1.),vec3(.50,.73,.47),moss*close);
			col*=1.+close*(.16*lip-.49*grout+chip*.47);
			col*=mix(vec3(.94,.94,.96),vec3(.79,.74,.66),track);
			bump.xz*=1.17-.49*track;
			polish=clamp(polish-.19*track+.16*grout,.49,.95);
			occlusion=1.-.26*grout*close;
		}
	}else if(role<.76){
		polish=.21;
		metal=.14;
		light=col*.32;
	}
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*bump);
	ALBEDO=(OUTPUT_IS_SRGB?col*.93:col*col)*occlusion;
	EMISSION=light;
	METALLIC=metal;
	ROUGHNESS=polish;
	AO=occlusion;
}
