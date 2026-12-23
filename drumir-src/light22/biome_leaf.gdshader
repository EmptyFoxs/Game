shader_type spatial;
render_mode cull_disabled, world_vertex_coords, diffuse_lambert_wrap;

uniform vec2 walker;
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
	hue = COLOR.rgb*bed;
	if (!OUTPUT_IS_SRGB) hue *= hue;
}
void fragment() {
	float rib = 1.-smoothstep(.01,.145,abs(UV.x));
	float edge = smoothstep(.72,1.,abs(UV.x));
	vec3 col = hue*(1. + rib*.126 - edge*.117);
	ALBEDO = col;
	EMISSION = col*.095;
	NORMAL = normalize(mat3(VIEW_MATRIX) * normalize(axis));
	ROUGHNESS = .76;
	SPECULAR = .17;
}
