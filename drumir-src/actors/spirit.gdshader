shader_type spatial;
render_mode blend_mix, unshaded, cull_back, depth_prepass_alpha;
uniform vec4 tint : source_color = vec4(.40,.98,1.,1.);
uniform float power : hint_range(0.,1.) = 0.;
varying vec3 where;
void vertex(){
	where=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
	float edge=1.-clamp(dot(normalize(VIEW),normalize(NORMAL)),0.,1.);
	float falloff=edge*edge;
	float sweep=where.y*5.3-TIME*3.6+sin(where.z*6.2+where.x*3.7+TIME*1.52);
	float mist=.5+.5*sin(sweep);
	float vein=1.-smoothstep(.0,.13,abs(sin(sweep+.58*sin(where.x*7.+TIME))));
	vec3 inner=mix(vec3(.019,.048,.095),tint.rgb,.13+.25*mist);
	vec3 rim=mix(tint.rgb,vec3(1.),falloff*.56);
	ALBEDO=mix(inner,rim,min(1.,falloff*1.36+.56*vein));
	EMISSION=tint.rgb*(.18+.8*power)*(vein*.86+falloff*.78);
	ALPHA=clamp(.38+.45*falloff+.14*mist+.24*vein,0.,.94);
}
