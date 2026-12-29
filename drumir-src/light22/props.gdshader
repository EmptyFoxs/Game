shader_type spatial;
uniform float rain34=0.;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D board : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D fibers : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D granite : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D grit : hint_normal, repeat_enable, filter_linear_mipmap;
uniform bool breach34=false;
uniform int grade33=1;
uniform int canopy_level=0;
uniform sampler2D canopy : repeat_enable, filter_linear_mipmap;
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
	float wet=0.;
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
			if(breach34 && abs(pos.z)<1.277 && pos.y<.036) discard;
			float z=pos.z*(42./12.72)+21.;
			float k=floor(z);
			wood=vec2((mod(k*7.,9.)+fract(z)*.78+.11)/9.+.055,pos.x*.309+k*.381);
			if(grade33>=2){
				// Each length of oak is cut from inside one stave. Let the
				// grain run down it, with a little bow where the saw drifted.
				float bow=.039*sin(1.93*pos.x+k*7.17);
				wood=vec2((floor(fract(k*.61803)*9.)+.16+.68*fract(z)+bow)/9.+.056,
					pos.x*(.205+.081*fract(k*.38197))+k*.731);
			}
			float edge=smoothstep(1.85,3.62,abs(pos.x));
			float wear=1.-smoothstep(.095,.82,abs(abs(pos.x)-.96));
			// Water collects beneath the curb, especially at the joints.
			wet=edge*smoothstep(.35,1.,edge+.19*face.y);
			occlusion=1.-edge*.27;
			col*=mix(vec3(1.),vec3(.509,.60,.60),wet)*(1.+wear*.085);
			polish=.81-wear*.15-wet*.23;
		}else if(role<.08){
			// Hewn piles are milled vertically. Bind their wet line to
			// the river below deck. Their sawn caps use the horizontal cut.
			wood=n.y>.86 ? pos.xz*.52 : vec2(uv.x*.27,pos.y*.31);
			wet=1.-smoothstep(-1.72,.24,pos.y);
			col*=mix(vec3(.85,.89,.91),vec3(.36,.46,.43),wet);
			if(grade33>=2){
				vec2 off=vec2(abs(pos.x)-3.61,pos.z-1.87*round(pos.z/1.87));
				if(n.y>.86 && pos.y>.95){
					float rings=length(off+vec2(.051,.019));
					col*=1.12+.115*sin(rings*234.+sin(43.*off.x))-.24*smoothstep(.143,.197,rings);
				}else{
					col*=.89+.11*cos(83.*uv.x+.49*sin(pos.y*4.8))+.08*sin(uv.x*41.+pos.y*3.1);
				}
			}
			polish=.83-wet*.29;
		}else if(role<.15){
			wood=vec2(uv.y*.37+.083,uv.x*.38);
		}
		vec3 grain=texture(board,wood).rgb;
		vec2 fiber=texture(fibers,wood).rg-.5;
		col*=clamp(.18+grain*(OUTPUT_IS_SRGB?2.48:9.6),vec3(.31),vec3(1.43));
		if(grade33>=2 && role<.05 && axis.y>.99){
			// A continuous projected canopy over the bridge. Broad crowns keep
			// still, while leaf-scale gaps drift a few centimetres in the wind.
			if(canopy_level>0){
				vec2 p=pos.xz;
				vec2 sway=vec2(sin(TIME*1.13+dot(p,vec2(.76,.87))),cos(TIME*.71+p.y))*.046;
				vec2 u=mat2(vec2(.81,-.59),vec2(.59,.81))*p;
				float crown=texture(canopy,u*vec2(.048,.089)+.39).r;
				float leaves=texture(canopy,(p+sway)*.182).r;
				float gap=crown*.62+leaves*.38;
				if(canopy_level==2 && grade33>=3){
					gap=mix(gap,texture(canopy,(u+sway)*.41).r,.148);
				}
				// The long opening between the trees follows the traffic lane.
				float lane=1.-smoothstep(.45,3.8,abs(p.x+.53*sin(p.y*.82)));
				float clearing=1.-smoothstep(.75,2.7,length((p+vec2(0.,.45))*vec2(.74,1.)));
				float beam=smoothstep(.388,.659,gap+.105*lane-.064+.088*clearing);
				beam=mix(beam,.89,clearing*.52);
				vec3 shade=mix(vec3(.26,.308,.381),vec3(1.25,1.202,1.14),beam);
				col*=mix(vec3(1.),shade,canopy_level==2?1.:.64);
				fiber*=.72+.071*beam;
			}
			float rim=1.-smoothstep(.827-aa,1.+aa,face.y+fiber.y*.33);
			// Raised fibres and seasoning checks run parallel to the boards.
			float cut=fract(floor(pos.z*(42./12.72)+21.)*.7124);
			float wave=wood.x*(375.+cut*68.)+.79*sin(wood.y*(4.1+cut*4.))+fiber.x*.78;
			float ray=sin(wave)*.55+sin(wave*2.13)*.32+sin(wave*.58)*.13;
			col*=vec3(.97,.959,1.025)*(1.+.103*ray*(1.-smoothstep(.075,.32,aa)));
			float lip=smoothstep(.65,.89,face.y)*(1.-smoothstep(.89,1.,face.y));
			col*=1.+.142*lip*close;
			// Stagger shrinkage cracks along the grain at each butt joint.
			float seed=fract(floor(pos.z*(42./12.72)+21.)*.618);
			float split=1.-smoothstep(.006,.065+aa,abs(UV.y+fiber.x*.51-.93*seed+.43));
			float crack=split*smoothstep(.45,.97,face.x+.08*fiber.y);
			float joint=smoothstep(.92-aa,1.+aa,face.x+fiber.y*.09);
			occlusion*=1.-.41*close*joint;
			// Old cart tracks have polished out the high fibres. Darker
			// uncompressed oak remains at the edges and by the uprights.
			float rut=1.-smoothstep(.038,.174,abs(abs(pos.x)-.96+fiber.x*.11));
			col*=mix(vec3(.83,.78,.70),vec3(1.,.98,.93),rim)*(1.-.41*close*crack);
			polish=mix(.86,.61,.62*rut+.38*rim)-wet*.25;
			fiber*=1.19-.53*rut;
			if(grade33>=3){
				// Wide mottling from a second cut across the same atlas.
				// Only the deck samples it. Avoid tiny specular highlights.
				float streak=texture(board,wood*vec2(.57,.33)+vec2(.73,.18)).r;
				float ash=clamp(streak*(OUTPUT_IS_SRGB?2.91:10.4),.52,1.38);
				col*=mix(.91,1.035,ash);
				polish=clamp(polish+.13*(1.-ash),.47,.93);
			}
		}
		if(rain34>.001 && role<.08){
			// Water beads in soft fibres and sinks into worn margins first.
			// Bound the gloss even for the face pointing at the right fire.
			float rib=smoothstep(.18,.72,grain.r+fiber.x*.23);
			float mist=rain34*(.53+.32*n.y+.15*(1.-rib));
			float film=mist*(1.-.61*wet);
			col*=mix(vec3(1.),vec3(.68,.747,.806),film);
			polish=mix(polish,max(.42,polish-.29),film);
			fiber*=1.-.18*film;
		}
		bump=role<.05 ? vec3(fiber.y,0.,fiber.x)*1.05 : vec3(fiber.x,fiber.y,fiber.x)*.47;
	}else if(role<.46){
		float patina=texture(board,uv*1.415).r;
		col*=.77+patina*.92;
		polish=.31+patina*.18;
		metal=role<.36?.75:.59;
		if(role<.28){
			if(grade33>=2){
				float shine=smoothstep(.29,.97,axis.y);
				col*=vec3(.92,.98,1.06)*(.78+.85*shine);
			}
			polish=.58+.21*patina;
			metal=.52;
		}
	}else if(role<.55){
		float strand=sin((pos.z+pos.y+pos.x*.37)*113.);
		col*=1.01+.23*strand;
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
