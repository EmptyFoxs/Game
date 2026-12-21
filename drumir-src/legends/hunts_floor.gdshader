shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;

uniform bool dunes = false;
varying vec2 pos;

void vertex() {
	pos = VERTEX.xz;
}

float fleck(vec2 p) {
	vec3 a = fract(vec3(p.xyx)*vec3(.1031,.1211,.1197));
	a += dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}

float grain(vec2 p) {
	vec2 c = floor(p);
	vec2 t = fract(p);
	t = t*t*(3.-2.*t);
	return mix(mix(fleck(c),fleck(c+vec2(1.,0.)),t.x),mix(fleck(c+vec2(0.,1.)),fleck(c+vec2(1.,1.)),t.x),t.y);
}

void fragment() {
	float detail = grain(pos*8.3);
	float coarse = grain(pos*1.22);
	float tooth = fleck(floor(pos*64.));
	if (dunes && abs(pos.y)>6.) {
		float gust = pos.y*1.8 + pos.x*.53 + sin(pos.x*1.6+pos.y*.55)*.32 + coarse*.5;
		float ripple = pow(.5+.5*sin(5.*gust),2.);
		float dune = grain(pos*.37);
		vec3 sand = mix(vec3(.45,.169,.052),vec3(.86,.505,.203),dune);
		ALBEDO = sand * (.74+.14*detail+.12*tooth+.14*coarse+.13*ripple);
		ROUGHNESS = .92;
	} else {
		vec2 p = pos;
		p.x *= dunes ? .34 : .64;
		p.x += .5*mod(floor(p.y),2.);
		vec2 edge = min(fract(p),1.-fract(p));
		float seam = smoothstep(.004,.025,min(edge.x,edge.y)-.011*detail);
		float ash = (.68+.35*detail+.16*tooth+.16*coarse) * (.57+.43*seam);
		vec3 base = dunes ? vec3(.39,.18,.065) : vec3(.084,.153,.158);
		float lichen = smoothstep(.54,.83,coarse*.65+detail*.35);
		vec3 spots = dunes ? vec3(.25,.142,.037) : vec3(.11,.292,.082);
		ALBEDO = (base*(.8+.29*fleck(floor(p)))+spots*lichen*.52)*ash;
		ROUGHNESS = .53 + .28*detail;
	}
}
