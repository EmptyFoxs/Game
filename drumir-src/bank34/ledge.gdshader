shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D lichen : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 place;
varying vec3 axis;
void vertex(){
	place=VERTEX;
	axis=NORMAL;
}
void fragment(){
	vec2 uv=vec2(place.x+.31*place.z,place.z+1.53*place.y)*.45;
	vec3 seam=texture(relief,uv).rgb-.5;
	float fleck=texture(grain,uv*.63).r;
	vec3 slate=texture(rock,uv).rgb;
	vec3 moss=texture(lichen,uv*1.91).rgb;
	float cap=smoothstep(.33,.86,axis.y+.46*(fleck-.5)+.52*seam.x);
	float water=1.-smoothstep(-2.27,-1.15,place.y+.33*fleck);
	vec3 stain=mix(slate*vec3(.69,.78,.85),moss*vec3(.79,1.18,.51),cap);
	stain*=mix(vec3(1.),vec3(.46,.59,.63),water);
	float line=abs(fract(place.y*2.36-place.x*.67+seam.y*.24+.13*fleck)-.5);
	stain*=mix(.67,1.,smoothstep(.0,.039,line+cap));
	ALBEDO=stain*COLOR.rgb*(OUTPUT_IS_SRGB?1.42:3.64);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(seam.x,seam.y,-seam.y*.44)*1.26);
	ROUGHNESS=mix(.89,.37,water);
	SPECULAR=.19+.12*water;
}
