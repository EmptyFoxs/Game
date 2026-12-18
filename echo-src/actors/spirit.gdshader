shader_type spatial;
render_mode blend_mix,unshaded,cull_back,depth_prepass_alpha;
varying vec3 where;
void vertex(){
	where=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	float falloff=pow(1.-max(0.,dot(normalize(VIEW),normalize(NORMAL))),1.65);
	float pulse=.5+.5*sin(4.41*where.y-TIME*3.+sin(9.*where.z+TIME*1.2));
	ALBEDO=mix(vec3(.09,.29,.36),vec3(.56,.94,.99),falloff+pulse*.19);
	ALPHA=.28+.37*falloff+.14*pulse;
}
