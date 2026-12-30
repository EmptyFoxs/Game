shader_type spatial;
render_mode blend_add,depth_draw_never,unshaded,cull_disabled,shadows_disabled;

uniform sampler2D glow:source_color,filter_linear;
uniform float strength=.36;

void vertex() {
	vec3 position=MODEL_MATRIX[3].xyz;
	mat4 billboard=mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],vec4(position,1.));
	MODELVIEW_MATRIX=VIEW_MATRIX*billboard;
}

void fragment() {
	vec4 falloff=texture(glow,UV);
	ALBEDO=falloff.rgb;
	ALPHA=falloff.a*strength;
}
