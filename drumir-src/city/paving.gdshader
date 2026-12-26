shader_type spatial;
render_mode specular_schlick_ggx;
uniform int craft24=0;
uniform sampler2D paver : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D nmap : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D crease : repeat_enable, filter_linear_mipmap;
uniform sampler2D seal : source_color, repeat_disable, filter_linear_mipmap_anisotropic;
uniform sampler2D softer : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform float dusk = 0.;
uniform float sunset = 0.;
varying vec3 world;
void vertex(){
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment(){
	vec2 p=world.xz;
	float r=length(p);
	vec2 uv=p*.276;
	vec3 attr=texture(crease,uv).rgb;
	vec3 bump=texture(nmap,uv).xyz*2.-1.;
	vec3 marble=texture(paver,uv).rgb;
	vec3 basalt=texture(rock,p*.28).rgb;
	vec3 ornament=texture(seal,p*.0877+.5).rgb;
	float cloud=texture(softer,p*.065+TIME*vec2(.003,.002)).r;
	float moss=texture(softer,p*.37).g;
	float ao=COLOR.r;
	float road=min(abs(p.x),abs(p.y));
	float stripe=smoothstep(2.31,2.34,road)*(1.-smoothstep(2.77,2.8,road));
	float inlay=1.-smoothstep(.014,.028,abs(abs(road-2.55)-.128));
	float band=1.-smoothstep(.021,.043,abs(r-5.643));
	float lane=1.-smoothstep(2.76,2.94,road);
	float lawn=smoothstep(6.8,7.44,-p.x)*smoothstep(6.65,7.44,-p.y)*(1.-smoothstep(18.9,19.5,-p.x));
	float grass=lawn*smoothstep(.042,.207,moss+.16*(1.-ao))*(.39+.61*smoothstep(.65,1.22,abs(p.y+12.)));
	vec3 col=mix(basalt*.97,marble*.8,lane);
	grass=max(grass,smoothstep(24.,26.5,p.x)*(1.-lane*.81));
	col=mix(col,marble*vec3(.25,.39,.45),stripe);
	vec3 gold=vec3(.72,.45,.21)*(.64+.55*attr.r);
	col=mix(col,gold,inlay);
	col=mix(col,texture(softer,p*.21).rgb*vec3(.81,1.13,.91),grass);
	float rose=1.-smoothstep(5.58,5.63,r);
	float bronze=smoothstep(.059,.25,ornament.r-ornament.b)*rose;
	col=mix(col,ornament*vec3(1.05,1.06,1.08),rose);
	col=mix(col,gold,band);
	float wet=smoothstep(.035,.38,cloud+moss*.14)*smoothstep(.25,.95,attr.r);
	float luminance=dot(ornament,vec3(.31,.51,.18));
	vec2 engraving=clamp(vec2(dFdx(luminance),dFdy(luminance)),-.139,.139);
	vec2 surface=bump.xy*mix(.61,.12,rose);
	if(craft24>1){
		float cover=(1.-grass)*(1.-rose)*(1.-stripe)*(1.-inlay);
		vec2 stones=p*vec2(1.37,2.23)+bump.xy*.048;
		stones.x+=floor(stones.y)*.5;
		vec2 v=fract(stones)-.5;
		vec2 corner=max(abs(v)-vec2(.402,.331),vec2(.0));
		float groove=length(corner*vec2(1.641,1.));
		float hue=fract(52.982*fract(dot(floor(stones),vec2(.06711056,.00583715))));
		col*=1.+cover*(.175*hue-.028-.58*smoothstep(.068,.167,groove));
		surface+=corner*sign(v)*cover*1.87;
		// A second, recessed chain of knotted brass next to each kerb.
		float braid=1.-smoothstep(.021,.055,abs(road-2.28-sin(max(abs(p.x),abs(p.y))*6.33)*.092));
		col=mix(col,gold*.91,braid*cover);
		if(craft24==3)surface+=.19*(texture(nmap,p*.82).xy-.5)*cover;
	}
	vec3 norm=normalize(mat3(VIEW_MATRIX)*vec3(surface.x,1.,surface.y));
	norm.xy-=engraving*rose*1.2;
	NORMAL=normalize(norm);
	ALBEDO=col*(OUTPUT_IS_SRGB?.84:1.)*ao*mix(.84,1.24,cloud)*mix(.75,1.,attr.r);
	ROUGHNESS=clamp(attr.g*.82-.16*wet-bronze*.14,.26,.95);
	METALLIC=max(max(bronze,band),inlay)*.5;
	SPECULAR=.38+.21*wet;
	// The bronze zodiac catches the last sunlight. At night the astrolabe
	// at the centre projects a slow travelling reflection across the rings.
	float lit=max(band,max(inlay,bronze));
	float sweep=pow(max(0.,dot(p/max(.05,r),vec2(cos(TIME*.55),sin(TIME*.55)))),8.);
	EMISSION=lit*(vec3(.17,.067,.012)*sunset+vec3(.029,.143,.178)*dusk*(.36+1.23*sweep));
	AO=ao*attr.r;
}
