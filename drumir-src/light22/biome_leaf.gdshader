shader_type spatial;
render_mode cull_disabled, world_vertex_coords, diffuse_lambert_wrap;

uniform vec2 walker;
uniform bool leaves=false;
uniform vec3 base_tone=vec3(.255,.451,.128);
uniform vec3 tip_tone=vec3(.663,.737,.301);
varying vec3 hue;
varying vec3 axis;

void vertex() {
	vec3 root = MODEL_MATRIX[3].xyz;
	vec2 offset = VERTEX.xz - walker;
	float height = max(0.,VERTEX.y-root.y);
	// The displacement and the spring-back are continuous across clumps.
	float push = 1. - smoothstep(.16,.88,length(offset));
	float wind = sin(dot(root.xz,vec2(.83,.54))-TIME*1.49);
	float ripple = sin(dot(VERTEX.xz,vec2(-1.71,2.1))+TIME*3.14);
	vec2 gust = vec2(.24,.12) * (.27+wind) + vec2(-.064,.086)*ripple;
	VERTEX.xz += (offset*push*2.1 + gust*min(1.,height*2.)) * height;
	VERTEX.y -= height*push*.84;
	// Hide the streaming edge outside the near camera, without alpha.
	float far_shrink = smoothstep(12.,16.35,distance(root.xz,walker));
	VERTEX = mix(VERTEX,root-vec3(0.,.17,0.),far_shrink);
	axis = NORMAL;
	// Chromatic vertex colours are reserved for stems and pollen.
	vec3 bed = COLOR.g>COLOR.b*1.2 ? vec3(1.) : INSTANCE_CUSTOM.rgb;
	vec3 petals = mix(vec3(.97,.73,.39),vec3(.84,.66,.98),.5+.5*sin(root.x*2.5+root.z*3.7));
	hue = COLOR.rgb*mix(petals,bed,smoothstep(.18,.53,dot(bed,vec3(.31,.57,.12))));
	if(!leaves && COLOR.g<COLOR.b*1.2)hue=max(hue,petals*.64);
	if(leaves) {
		float pattern=.47+.32*sin(root.x*.79+root.z*.61)+.16*sin(root.z*5.3-root.x*3.6);
		float grad=smoothstep(.0,1.,UV.y);
		vec3 albedo=mix(base_tone,tip_tone,clamp(pattern*.65+grad*.33,0.,1.));
		hue=mix(albedo,max(albedo*.68,INSTANCE_CUSTOM.rgb),.34)*(.55+.48*grad);
		axis=normalize(vec3(axis.x,.96,axis.z));
	}
	if (!OUTPUT_IS_SRGB) hue *= hue;
}
void fragment() {
	float rib = 1.-smoothstep(.01,.145,abs(UV.x));
	float edge = smoothstep(.72,1.,abs(UV.x));
	vec3 col = hue*(1. + rib*.126 - edge*.117);
	ALBEDO = col;
	EMISSION = col*(leaves?.145:.088);
	NORMAL = normalize(mat3(VIEW_MATRIX) * normalize(axis));
	ROUGHNESS = .76;
	SPECULAR = .17;
}
