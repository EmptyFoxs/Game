shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform int craft24=0;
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
	float fall = smoothstep(.015,.24,noise + (litter.r-.24)*.33 + .19*trail + .06*UV.y);
	fall *= 1.-trail*.68;
	float edge = smoothstep(.07,1.,UV.y);
	float wet = smoothstep(.0,2.1,-loc.y);
	float canopy = mix(.72,1.11,smoothstep(-.15,.16,macro-.49+(mid-.5)*.37));
	float smoothing=0.;
	vec3 earth = mix(mix(grass,dust,trail),litter,fall);
	if(craft24>1){
		float rut=1.-smoothstep(.043,.219,abs(UV.x-.92+noise*.27));
		earth*=1.-.26*trail*rut;
		float drift=smoothstep(.41,.69,mid-.39*noise)*wet;
		earth=mix(earth,earth*vec3(.62,.93,.81),drift);
		if(craft24==3)earth*=.879+.214*texture(patch,p*1.94).r;
		// Narrow warm trail in cool leaf mould. Keep the two original wheel
		// tracks and the full slope of the walkable terrace.
		float bank=(1.-smoothstep(8.,14.,abs(p.x)))*(1.-smoothstep(5.,11.,abs(p.y+8.)));
		float tread=1.-smoothstep(.98,2.6,UV.x+.43*(mid-.5)+noise*1.7);
		float opening=smoothstep(.37,.71,mid*.48+grit*.25+.27*macro+.058*tread);
		float shade=mix(.56,1.,opening)*mix(.46,.98,tread);
		vec3 compost=mix(litter*vec3(.7,.82,.59),grass*vec3(.78,.87,.49),smoothstep(.37,.68,grit));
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
	ALBEDO = earth * canopy * (1.-.42*edge) * (1.-.94*smoothstep(1.,2.,UV.y)) * (1.-.55*wet) * mix(vec3(1.),vec3(.7,.78,.65),UV.y*.57);
	vec3 rgb = mix(mix(texture(meadow_n,uv1).rgb,texture(path_n,uv2).rgb,trail),texture(leaves_n,uv3).rgb,fall);
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*vec3(rgb.x-.5,0.,.5-rgb.y)*(1.19-smoothing));
	SPECULAR = .21 + wet*.21;
	ROUGHNESS = .91-wet*.53;
}
