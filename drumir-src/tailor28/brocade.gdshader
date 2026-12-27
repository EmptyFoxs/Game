shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec3 wool : source_color;
uniform vec3 braid : source_color;
uniform int order;
uniform bool close_up;

float stroke(float dist, float width, float feather) {
	return 1.0-smoothstep(width-feather,width+feather,abs(dist));
}

void fragment() {
	vec2 uv=UV;
	vec2 p=(uv-vec2(.5,.57))*vec2(1.,1.24);
	p.x=abs(p.x);
	float aa=max(.001, max(fwidth(p.x),fwidth(p.y))*.68);
	float edge=min(.5-p.x,(1.-uv.y)*1.24);
	float trim=stroke(edge-.026,.009,aa)+stroke(edge-.071,.003,aa);
	float spacing=uv.y*13.+uv.x*10.;
	float knots=abs(fract(spacing)-.5);
	trim+=stroke(edge-.039-.036*knots,.004,aa)*(1.-smoothstep(.012,.036,aa));
	float crest=stroke(p.x+abs(p.y)*.71-.157,.006,aa);
	if(order==0) {
		// Rising wings and a split lance.
		vec2 feather=vec2(p.x,p.y-.102);
		for(int j=0;j<4;j++) {
			float i=float(j);
			float spread=.346-.04*i;
			float line=feather.y+feather.x*(.52+i*.14)+.54*feather.x*feather.x+.06-.1*i;
			crest+=stroke(line,.019,aa)*smoothstep(.061,.108,feather.x)*(1.-smoothstep(spread-.075,spread,feather.x));
		}
		crest+=stroke(p.x,.011,aa)*(1.-smoothstep(.258,.301,abs(p.y)));
		crest+=stroke(p.x+abs(p.y)*.60-.063,.019,aa);
	} else if(order==1) {
		float r=length(p);
		crest+=stroke(r-.218,.009,aa)+stroke(r-.245,.003,aa);
		crest+=stroke(r-.196-.119*cos(8.*atan(p.y,p.x+.0001)),.013,aa);
	} else {
		crest+=stroke(length(vec2(p.x,p.y*.65))-.182,.009,aa);
		crest+=stroke(p.x-abs(p.y)*.56,.017,aa)*(1.-smoothstep(.21,.32,abs(p.y)));
	}
	float glitter=clamp(trim+crest,0.,1.);
	float grain=1.;
	if(close_up) {
		vec2 freq=uv*vec2(117.,139.);
		grain+=.087*sin(freq.x*6.28)*sin(freq.y*6.28)*(1.-smoothstep(.22,.74,length(fwidth(freq))));
	}
	vec3 felt=wool*(1.12-.46*smoothstep(.01,.07,edge)*(1.-smoothstep(.074,.10,edge)));
	felt*=.74+.28*smoothstep(.03,.46,uv.y);
	ALBEDO=mix(felt,braid,glitter)*grain;
	ROUGHNESS=mix(.83,.46,glitter);
	METALLIC=.51*glitter;
	SPECULAR=.33;
}
