shader_type spatial;
uniform float rain34=0.;
render_mode cull_disabled, diffuse_burley;

uniform int craft24=0;
uniform bool ragged_bank34=true;
uniform sampler2D meadow : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D meadow_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D path : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D path_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D leaves : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D leaves_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D patch : repeat_enable, filter_linear_mipmap;
varying vec3 loc;
void vertex(){
	loc = VERTEX;
}
void fragment(){
	vec2 p = loc.xz;
	float macro = texture(patch,p*.055).r;
	float mid = texture(patch,p*.16).r;
	float grit = texture(patch,p*.51).r;
	float noise = (macro*.54+mid*.3+grit*.16)-.5;
	vec2 uv1 = mat2(vec2(.116,-.052),vec2(.052,.116))*p;
	vec2 uv2 = p*.251;
	vec2 uv3 = mat2(vec2(.228,.14),vec2(-.14,.228))*p;
	vec3 grass = texture(meadow,uv1).rgb * vec3(.58,1.17,.73);
	vec3 dust = texture(path,uv2).rgb * vec3(1.12,1.,.9);
	vec3 litter = texture(leaves,uv3).rgb * vec3(.84,.70,.60);
	// The mesh stores the distance to the two branches of the path in UV.x.
	float trail = 1.-smoothstep(.97,2.86,UV.x + noise*5.5 + (dust.r-.22)*1.35);
	// Metre distances from the same polyline as the vegetation. Keep the
	// ripple much smaller than the width of the grass shoulder.
	float verge = UV2.x + .31*noise + .13*(mid-.5) + .10*(grit-.5);
	float roots = 0.;
	float colonize = 0.;
	if(craft24>0){
		if(ragged_bank34){
			// Let short moss and duff interrupt the worn edge. One noise
			// patch extends across several treads, with finer broken tips.
			float coast=smoothstep(6.46,7.14,abs(p.y));
			float scatter = (mid-.5)*.43 + (grit-.5)*.31;
			float merge=smoothstep(.30,.66,.61*mid+.39*grit);
			verge+=coast*scatter;
			colonize=coast*(1.-smoothstep(0.,.47,abs(verge-1.22)))*merge;
		}
		trail=1.-smoothstep(.77,1.60,verge);
		trail*=1.-colonize*.42;
		// Keep shade under the bending runners. Use the same track
		// distance as the meshes, even where the orchard path forks.
		roots=1.-smoothstep(.0,.49,abs(verge-1.31));
		grass*=vec3(.95,.83,.91)*(1.-.16*roots);
	}
	float fall = smoothstep(.015,.24,noise + (litter.r-.24)*.33 + .19*trail + .06*UV.y);
	fall *= 1.-trail*.68;
	float edge = smoothstep(.07,1.,UV.y);
	float wet = smoothstep(.0,2.1,-loc.y);
	float canopy = mix(.72,1.11,smoothstep(-.15,.16,macro-.49+(mid-.5)*.37));
	float smoothing=0.;
	vec3 earth = mix(mix(grass,dust,trail),litter,fall);
	if(craft24==1){
		// A continuous moss and humus bed beneath the light phone mesh.
		// Reuse the three noise scales and ground samples already fetched.
		float turf=smoothstep(6.40,6.89,abs(p.y))*(1.-wet)*(1.-edge);
		float cover=turf*(1.-trail);
		float opening=smoothstep(.35,.69,.46*mid+.28*grit+.26*macro);
		float moss=smoothstep(.22,.68,.43*grit+.26*mid+.31*macro+.05*step(0.,p.y));
		vec3 loam=mix(litter*vec3(.62,.74,.54),grass*vec3(.96,.88,.72),.24+.62*moss);
		vec3 shade=mix(vec3(.45,.49,.56),vec3(.79,.79,.7),opening);
		if(!OUTPUT_IS_SRGB)shade*=shade;
		earth=mix(earth,loam*shade*(1.-.16*roots),cover);
		fall=mix(fall,1.-moss,cover);
	}
	if(craft24>1){
		float rut=1.-smoothstep(.043,.219,abs(UV2.x-.64+noise*.16));
		earth*=1.-.26*trail*rut;
		float drift=smoothstep(.41,.69,mid-.39*noise)*wet;
		earth=mix(earth,earth*vec3(.62,.93,.81),drift);
		if(craft24==3)earth*=.879+.214*texture(patch,p*1.94).r;
		// Both terraces continue past the end of the guided walk.
		float bank=(1.-smoothstep(10.,16.,abs(p.x)))*(1.-smoothstep(25.,32.,abs(p.y)));
		float tread=trail;
		float opening=smoothstep(.37,.71,mid*.48+grit*.25+.27*macro+.058*tread);
		float shade=mix(.62,1.,opening)*mix(.71,.97,tread);
		float green=smoothstep(.23,.70,.50*grit+.29*mid+.21*macro+.06*smoothstep(-1.,1.,p.y));
		vec3 compost=mix(litter*vec3(.67,.74,.61),grass*vec3(.93,.91,.76),green)*.86;
		// Low shaded roots along the worn edge, never painted across the road.
		compost*=1.-.13*roots;
		// Foot traffic compresses fine silt and leaves broken fragments on
		// the outer ruts. Smooth the worn center without losing their relief.
		vec3 fine=texture(path,uv2*.42+.67).rgb;
		vec3 clay=mix(dust,fine,.51)*vec3(1.08,1.03,1.16);
		vec3 bed=mix(compost,clay,tread);
		smoothing=.39*bank*tread;
		bed*=1.-.19*rut*tread;
		vec3 dapple=vec3(shade)*mix(vec3(.77,.79,.95),vec3(1.,.96,.92),opening);
		if(!OUTPUT_IS_SRGB)dapple*=dapple;
		earth=mix(earth,bed*dapple,bank);
	}
	// Film hangs in the two compressed wheel tracks after rain ends.
	float water34=0.;
	if(rain34>.001 && craft24>0){
		float track34=1.-smoothstep(.031,.223,abs(UV2.x-.64+noise*.16));
		float pool34=trail*smoothstep(.23,.80,.57*track34+.34*grit+.23*mid);
		water34=rain34*(1.-wet)*(.36+.64*pool34);
		earth*=mix(vec3(1.),vec3(.57,.664,.709),water34);
		smoothing+=water34*.24;
	}
	if(craft24>0 && ragged_bank34){
		vec3 low_leaf=mix(litter*vec3(.66,.75,.56),grass*vec3(.73,.76,.63),.36+.39*mid);
		float freckle=colonize*(1.-wet)*(1.-edge);
		earth=mix(earth,low_leaf,freckle*.57);
	}
	ALBEDO = earth * canopy * (1.-.42*edge) * (1.-.94*smoothstep(1.,2.,UV.y)) * (1.-.55*wet) * mix(vec3(1.),vec3(.7,.78,.65),UV.y*.57);
	vec3 rgb = mix(mix(texture(meadow_n,uv1).rgb,texture(path_n,uv2).rgb,trail),texture(leaves_n,uv3).rgb,fall);
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*vec3(rgb.x-.5,0.,.5-rgb.y)*(1.19-smoothing));
	SPECULAR = .21 + wet*.21 + water34*.08;
	ROUGHNESS = .91-wet*.53-water34*.45;
}
