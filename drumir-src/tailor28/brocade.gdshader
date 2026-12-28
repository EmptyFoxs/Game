shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D felt33 : repeat_enable,filter_linear_mipmap;
uniform vec3 wool : source_color;
uniform vec3 braid : source_color;
uniform int order;
uniform bool close_up;
uniform vec3 weather28=vec3(0.);

float stroke(float dist, float width, float feather) {
	return 1.0-smoothstep(width-feather,width+feather,abs(dist));
}

// Stable in cloth UVs even when the armature twists. No extra texture.
float fleck(vec2 cell) {
	vec3 a=fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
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
		vec2 badge=vec2(p.x*1.63,(p.y-.158)*1.31);
		crest=stroke(badge.x+abs(badge.y)*.71-.157,.007,aa*1.55);
		vec2 feather=vec2(badge.x,badge.y-.102);
		for(int j=0;j<3;j++) {
			float i=float(j);
			float spread=.346-.04*i;
			float line=feather.y+feather.x*(.52+i*.14)+.54*feather.x*feather.x+.06-.1*i;
			crest+=stroke(line,.019,aa*1.53)*smoothstep(.061,.108,feather.x)*(1.-smoothstep(spread-.075,spread,feather.x));
		}
		crest+=stroke(badge.x,.013,aa*1.53)*(1.-smoothstep(.258,.301,abs(badge.y)));
		crest+=stroke(badge.x+abs(badge.y)*.60-.063,.019,aa*1.53);
	} else if(order==1) {
		float r=length(p);
		crest+=stroke(r-.218,.009,aa)+stroke(r-.245,.003,aa);
		crest+=stroke(r-.196-.119*cos(8.*atan(p.y,p.x+.0001)),.013,aa);
	} else {
		crest+=stroke(length(vec2(p.x,p.y*.65))-.182,.009,aa);
		crest+=stroke(p.x-abs(p.y)*.56,.017,aa)*(1.-smoothstep(.21,.32,abs(p.y)));
	}
	// A contrasting inner binding with interlocked lozenges. Size the
	// shoulder panels from the yoke down. Keep thread width stable in motion.
	float near33=1.-smoothstep(.007,.028,aa);
	vec2 band=vec2(uv.y*15.,edge*21.);
	float wraps=abs(fract(band.x)-.5)+abs(band.y-1.10);
	float cord=stroke(wraps-.31,.073,aa*19.)*near33;
	float border=stroke(edge-.089,.004,aa);
	float glitter=clamp(max(cord,trim+crest)+border*.78,0.,1.);
	if(order==0) {
		glitter=clamp(.65*crest+.73*stroke(edge-.03,.006,aa)+.36*border+.24*cord,0.,1.);
	}
	float grain=1.;
	if(close_up) {
		vec2 freq=uv*vec2(117.,139.);
		grain+=.087*sin(freq.x*6.28)*sin(freq.y*6.28)*(1.-smoothstep(.22,.74,length(fwidth(freq))));
	}
	// Sample the existing wool swatch in the armature's UV frame. The
	// broad woven ribs converge at the collar and do not crawl on turns.
	float nap=texture(felt33,uv*vec2(.81,1.14)).r;
	float ribs=cos(27.65*uv.x+uv.y*1.14);
	grain*=clamp(.24+.87*nap,.68,1.08);
	vec3 felt=wool*(1.12-.46*smoothstep(.01,.07,edge)*(1.-smoothstep(.074,.10,edge)));
	felt*=.74+.28*smoothstep(.03,.46,uv.y);
	felt*=.89+.12*ribs;
	float panel=smoothstep(.124,.18,edge)*(1.-smoothstep(.193,.24,edge));
	float chevron=abs(fract(uv.y*8.+p.x*3.1)-.5);
	felt=mix(felt,braid,.26*panel*(1.-smoothstep(.034,.12+aa*8.,chevron))*near33);
	// A little ambient occlusion under the raised metal thread.
	float under=clamp(glitter-.13,0.,1.);
	vec3 wire=braid*(.79+.18*under+.065*ribs);
	if(order==0) {
		// Compressed wool absorbs more light in the deep pleats. Use the
		// same phase as the moving mesh. No screen-dependent fabric masks.
		float u=uv.x*2.-1.;
		float phase=u*10.4+.63*sin(4.3*u+2.9*uv.y)+1.68*uv.y+.91*sin(3.3*uv.y-1.2*u);
		float pleat=.5+.5*cos(phase);
		float occlusion=1.-.39*pleat;
		float fade=smoothstep(.55,.98,uv.y);
		felt*=vec3(.39,.46,.52)*occlusion;
		felt*=1.-.19*fade;
		felt=mix(felt,vec3(.073,.039,.029),(.19+.27*(1.-nap))*fade);
		// Deep crimson folds and dusty brass leaves on a worn border.
		wire=mix(wire,vec3(.26,.151,.07),.76)*(.64+.36*occlusion);
		vec2 motif=vec2(fract(uv.x*17.)-.5,(.974-uv.y)*13.);
		float leaf=abs(motif.x)+.43*abs(motif.y-.35);
		float stitch=1.-smoothstep(.12,.19+aa*6.,leaf);
		glitter=clamp(glitter+.45*stitch+.21*stroke(edge-.014,.01,aa),0.,1.);
		// A scuffed fold-back at the hem, with individually worn stitches.
		float seam34=stroke(uv.y-.967,.01,aa)+.43*stroke(uv.y-.925,.004,aa);
		float chip34=1.-smoothstep(.14,.31,abs(fract(31.*uv.x)-.5));
		glitter=clamp(glitter+seam34*(.51+.32*chip34)+.57*stitch,0.,1.);
		glitter*=.88-.18*pleat-.16*(1.-nap);
		felt=mix(felt,vec3(.11,.048,.03),.28*smoothstep(.86,.99,uv.y+.08*(nap-.5)));
	}
	ALBEDO=mix(felt,wire,glitter)*grain;
	ROUGHNESS=mix(.92-.13*nap,.53-.093*under,glitter);
	if(close_up) {
		// Perturb the actual deformed normal using the screen-space
		// gradient of braid height. No static tangent frame on skinned cloth.
		float relief=0.00094*glitter+0.00075*nap;
		vec3 dx=dFdx(VERTEX), dy=dFdy(VERTEX);
		vec3 tang=cross(dy,NORMAL), bitang=cross(NORMAL,dx);
		float det=dot(dx,tang);
		vec3 grad=(tang*dFdx(relief)+bitang*dFdy(relief))*sign(det);
		NORMAL=normalize(NORMAL-near33*grad/max(abs(det),.0000008));
	}
	METALLIC=.51*glitter;
	SPECULAR=order==0?.18:.33;
	if(weather28.x+weather28.z>0.) {
		// Saturated felt goes dark, while threads of metal stay legible.
		// Fresh rain gathers along folds and the bottom binding first.
		float channels=.5+.5*ribs;
		float pools=.65*smoothstep(.74,.97,uv.y)+.36*(1.-smoothstep(.0,.35,uv.y));
		float soak=clamp(weather28.x*(.72+.21*channels+pools)+weather28.z*.16,0.,1.);
		float drops=0.;
		if(close_up) {
			vec2 cells=uv*vec2(57.,44.);
			vec2 d=(fract(cells)-.5)*vec2(1.,.67);
			drops=step(.73,fleck(floor(cells)))*(1.-smoothstep(.035,.18,length(d)));
			drops*=weather28.z*(1.-smoothstep(.003,.012,aa));
		}
		ALBEDO*=1.-soak*mix(.49,.11,glitter);
		ROUGHNESS=max(.33,ROUGHNESS-soak*mix(.25,.08,glitter)-.23*drops);
		SPECULAR+=.065*soak+.09*drops;
	}
	if(weather28.y>0.) {
		// A broken line of frost along the yoke and dust on raised folds.
		float facing=abs(dot(NORMAL,VIEW_MATRIX[1].xyz));
		float drift=1.-smoothstep(.035,.32+.24*facing,uv.y);
		float grain_ice=fleck(floor(uv*vec2(39.,53.)));
		if(close_up) {
			float fine=fleck(floor(uv*vec2(118.,164.)));
			grain_ice=mix(grain_ice,fine,.48*(1.-smoothstep(.002,.006,aa)));
		}
		float crust=smoothstep(.58,1.05,grain_ice+.69*drift+.19*facing);
		crust=mix(crust,.72*drift+.18*facing, smoothstep(.009,.025,aa));
		float ice=weather28.y*(.14+.68*drift+.22*facing)*crust;
		ALBEDO=mix(ALBEDO,vec3(.57,.67,.78),ice);
		ROUGHNESS=mix(ROUGHNESS,.92,ice);
		METALLIC*=1.-ice;
	}
}
