shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

// Rotate only this translucent shaft around the axis of the fixed lantern.
// World depth clips the far half of the cone against rooftops and trees.
varying float distance_along;
varying vec3 axis;
varying vec3 origin;
void vertex() {
	distance_along = VERTEX.x / 12.0;
	float a = TIME * .69 + MODEL_MATRIX[3].x * .013;
	mat2 turn = mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
	VERTEX.xz = turn * VERTEX.xz;
	axis = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX) * vec3(cos(a),0.,sin(a));
	origin = MODELVIEW_MATRIX[3].xyz;
}
void fragment() {
	float t = clamp(distance_along,0.,1.);
	// A smooth radial profile prevents the individual sides of the mesh
	// from appearing as parallel bands of light at low resolution.
	vec3 side = cross(VIEW,axis);
	float offset = abs(dot(origin,side))/max(.05,length(side));
	float radius = mix(.38,1.72,clamp((t-.05)/.95,0.,1.));
	float profile = 1.-smoothstep(.0,1.,offset/radius);
	float core = profile*profile;
	ALBEDO = mix(vec3(1.,.51,.115),vec3(1.,.86,.52),core);
	ALPHA = (.13*profile+.14*core) * (1.-smoothstep(.0,1.,t)) * (.95+.05*sin(TIME*3.1));
}
