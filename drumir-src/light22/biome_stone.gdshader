shader_type spatial;
render_mode cull_disabled, world_vertex_coords;

uniform sampler2D cliff : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D lichen : source_color, repeat_enable, filter_linear_mipmap;
uniform vec2 walker;
varying vec3 pos;
varying vec3 axis;
varying vec4 tint;

void vertex() {
	vec3 anchor = MODEL_MATRIX[3].xyz;
	VERTEX = mix(VERTEX,anchor-vec3(0.,.35,0.),smoothstep(13.,16.35,distance(anchor.xz,walker)));
	pos = VERTEX;
	axis = NORMAL;
	tint = vec4(max(COLOR.rgb,vec3(.54))*max(INSTANCE_CUSTOM.rgb,vec3(.24,.215,.18)),INSTANCE_CUSTOM.a);
}
void fragment() {
	vec3 w = abs(normalize(axis));
	w *= w;
	w *= w;
	w /= max(.001,dot(w,vec3(1.)));
	vec3 p = pos*.94;
	vec3 stone = texture(cliff,p.zy).rgb*w.x + texture(cliff,p.xz).rgb*w.y + texture(cliff,p.xy).rgb*w.z;
	vec2 a = texture(relief,p.zy).rg-.5;
	vec2 b = texture(relief,p.xz).rg-.5;
	vec2 c = texture(relief,p.xy).rg-.5;
	vec3 bump = vec3(0.,a.y,a.x)*w.x + vec3(b.x,0.,b.y)*w.y + vec3(c,0.)*w.z;
	vec3 n = normalize(axis+bump*1.36);
	vec3 moss = texture(lichen,p.xz*.36+p.y*.27).rgb;
	float cap = smoothstep(.42,1.17,n.y+moss.g*.97-stone.r*.72)*tint.a;
	float value = dot(stone,vec3(.31,.47,.22));
	float seam = .95+.05*sin((pos.y+.039*value)*61.+pos.x*1.68+pos.z*.81);
	vec3 rock = tint.rgb*(.38+value*1.22)*seam;
	if(!OUTPUT_IS_SRGB) rock = tint.rgb*tint.rgb*(.25+value*1.76)*seam;
	vec3 green = moss*vec3(.74,1.14,.68);
	ALBEDO = mix(rock,green,cap*.79);
	NORMAL = normalize(mat3(VIEW_MATRIX)*n);
	SPECULAR = .24;
	ROUGHNESS = .84+cap*.14;
}
