shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D cliff : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D cliff_n : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D moss : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 pos;
varying vec3 n;
void vertex(){
	n = NORMAL;
	pos = VERTEX;
}
void fragment(){
	vec3 w = max(abs(normalize(n))-.25,vec3(0.));
	w *= w;
	w /= dot(w,vec3(1.));
	vec3 p = pos*.38;
	vec3 shade = texture(cliff,p.zy).rgb*w.x + texture(cliff,p.xz).rgb*w.y + texture(cliff,p.xy).rgb*w.z;
	vec3 a = texture(cliff_n,p.zy).rgb-.5;
	vec3 b = texture(cliff_n,p.xz).rgb-.5;
	vec3 c = texture(cliff_n,p.xy).rgb-.5;
	vec3 normal = vec3(0.,a.y,a.x)*w.x+vec3(b.x,0.,b.y)*w.y+vec3(c.x,c.y,0.)*w.z;
	vec3 green = texture(moss,pos.xz*.23+pos.y*.14).rgb * vec3(.46,.95,.45);
	float coat = smoothstep(.29,1.,n.y+green.g*1.55-shade.b*2.6);
	ALBEDO = mix(shade,green,coat*.81)*COLOR.rgb*1.58;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*normal*1.57);
	ROUGHNESS = .84;
	SPECULAR = .22;
}
