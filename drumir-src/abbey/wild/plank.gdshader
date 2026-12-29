shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D board : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D board_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform bool breach34=false;
varying vec2 span34;
void vertex(){
	span34 = VERTEX.xz;
}
void fragment(){
	if (breach34 && abs(span34.y)<1.277) discard;
	vec3 stain = texture(board,UV).rgb;
	vec3 grain = texture(board_n,UV).rgb-.5;
	ALBEDO = stain*COLOR.rgb*1.8;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*vec3(grain.y,0.,grain.x)*1.25);
	ROUGHNESS = .79;
	SPECULAR = .31;
}
