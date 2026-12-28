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
	// A vertical split in the bank must not stretch the strata across
	// its sides. Crossfade three projections using the original slope.
	vec3 w=abs(normalize(axis));
	w=w*w;
	w=w*w;
	w/=max(.001,dot(w,vec3(1.)));
	vec3 p=place*vec3(.32,.26,.32);
	vec3 basalt=texture(rock,p.xy).rgb*w.z+texture(rock,p.zy).rgb*w.x+texture(rock,p.xz).rgb*w.y;
	vec2 f=texture(relief,p.xy).rg-.5;
	vec2 s=texture(relief,p.zy).rg-.5;
	vec2 t=texture(relief,p.xz).rg-.5;
	vec3 bevel=vec3(f.x,f.y,0.)*w.z+vec3(0.,s.y,s.x)*w.x+vec3(t.x,0.,t.y)*w.y;
	float fleck=texture(grain,p.xz*1.44+place.y*.14).r;
	vec3 moss=texture(lichen,p.xz*1.32+place.y*.13).rgb;
	float cap=smoothstep(.53,.96,axis.y+1.19*(fleck-.55)+1.13*bevel.x+.64*bevel.y);
	float wet=1.-smoothstep(-2.3,-1.36,place.y+.28*fleck);
	vec3 slate=mix(basalt,vec3(dot(basalt,vec3(.28,.53,.19))),.63);
	vec3 alga=mix(basalt,moss,.52)*vec3(.56,.74,.24);
	vec3 stain=mix(slate*vec3(.85,.91,.98),alga,cap);
	stain*=mix(vec3(1.),vec3(.52,.63,.69),wet);
	float quartz=smoothstep(.63,.81,fleck+bevel.z*.33);
	stain*=.67+.51*fleck+quartz*.34;
	float seam=1.-smoothstep(.0,.046,abs(fract(place.y*.58+place.x*.82+.21*fleck+.081*bevel.y)-.43));
	stain*=1.-.31*seam;
	// Small road chips pick up brown dust instead of dark river moss.
	float chip=smoothstep(.39,.57,axis.y)*smoothstep(6.1,6.6,abs(place.z));
	stain=mix(stain,slate*vec3(1.08,.93,.76)+vec3(.055,.033,.014),chip);
	ALBEDO=stain*mix(COLOR.rgb,vec3(.66,.58,.51),chip)*(OUTPUT_IS_SRGB?1.24:1.74);
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*bevel*1.35);
	ROUGHNESS=mix(.88,.44,wet);
	SPECULAR=.17+.13*wet;
}
