shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D toolmarks33 : repeat_enable,filter_linear_mipmap;
uniform vec3 dye : source_color = vec3(.5,.19,.24);
uniform vec3 plate : source_color = vec3(.69,.72,.79);
uniform bool precise = false;
uniform int field34 = 0;
uniform float canopy60 = 0.;
varying vec2 surface;

void vertex(){
	surface=UV2;
}
void fragment(){
	vec3 hue=COLOR.rgb;
	float zone=surface.x;
	float smoothness=.67;
	float metal=.03;
	vec2 grain=UV*vec2(89.,37.);
	float aa=1.-smoothstep(.19,.82,length(fwidth(grain)));
	float weave=sin(grain.x*6.28)*cos(grain.y*6.28);
	// Evaluate gradients before material branches. The endcaps of tiny
	// rivets and the backs of fingers must not sparkle in a moving shot.
	vec2 ddx=dFdx(UV), ddy=dFdy(UV);
	vec2 footprint=abs(ddx)+abs(ddy);
	float nearby=1.-smoothstep(.012,.061,length(footprint));
	float lines=sin(6.28*(UV.x*17.+.32*sin(7.*UV.y)));
	if(zone<.5){
		// Skin. Warm the terminator a little without brightening eye sockets.
		smoothness=.59;
		RIM=.09;
		RIM_TINT=.85;
	} else if(zone<1.5){
		hue*=.95+.085*lines;
		smoothness=.53+.1*lines;
		if(field34==1){
			float strand=sin(89.*UV.x+4.*sin(UV.y*5.));
			hue*=1.08+.14*strand*nearby;
			smoothness=.84;
		}
		if(field34>=2){
			// Tawny guard hairs part in tapered locks above the darker roots.
			// Filter both scales independently as the camera pulls out.
			float lock=sin(UV.x*43.+2.8*sin(UV.y*5.4));
			float tufts=1.-smoothstep(.024,.115,footprint.x);
			hue*=1.02+.17*tufts*lock+.09*nearby*weave*aa;
			hue*=mix(vec3(.71,.61,.56),vec3(1.13,1.06,.98),smoothstep(.0,.84,UV.y));
			RIM=.23;
			RIM_TINT=.86;
			smoothness=.78;
		}
	} else if(zone<2.5 || zone>6.5){
		if(zone>6.5) hue*=plate;
		metal=.68;
		float abrasion=1.-smoothstep(.01,.13,abs(UV.y-.81-.026*sin(28.*UV.x)));
		hue*=.94+.1*abrasion;
		smoothness=.42-.07*abrasion;
		if(precise){
			// A worn ridge is burnished. The recesses keep oxide and
			// shallow hammer marks. Do not apply fabric grain to steel.
			float filed=textureGrad(toolmarks33,UV,ddx,ddy).r;
			float nick=1.-smoothstep(.56,.85,filed);
			float recess=1.-smoothstep(.015,.083,abs(UV.y-.75));
			hue*=1.-nearby*(nick*.39+.21*recess);
			smoothness+=nearby*(.19*nick+.079*recess);
			if(field34!=0){
				// A cool sky band, brown reflection below. Follow the normal of
				// each overlapping lamella as the fighter turns under the trees.
				vec3 bounce=(mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL));
				float sky=smoothstep(-.24,.41,bounce.y);
				float horizon=1.-smoothstep(.01,.25,abs(bounce.y-.19));
				float wear=smoothstep(.69,.94,filed)*abrasion;
				float bevel=pow(1.-clamp(abs(dot(NORMAL,VIEW)),.0,1.),3.);
				vec3 tint=mix(vec3(.94,.81,.72),vec3(1.06,1.15,1.22),sky);
				hue*=tint*(.98+.17*horizon+.11*wear);
				hue=mix(hue,vec3(.83,.85,.84),(.075*wear+.11*bevel)*smoothstep(.03,.29,hue.r+hue.g));
				smoothness=clamp(smoothness-.075*wear+.04*(1.-sky),.32,.69);
				metal=field34==1?.59:.54;
				RIM=.13;
				RIM_TINT=.67;
			}
		}
	} else if(zone<3.5){
		smoothness=.69;
		hue*=.95+.08*sin(61.*UV.x+9.*sin(25.*UV.y));
		// Burnished, dark edges flank a broken line of saddle stitch.
		float seam=abs(abs(UV.y-.5)-.38);
		float crease=1.-smoothstep(.014,.075,seam);
		float stitch33=(1.-smoothstep(.009,.027,seam))*(1.-smoothstep(.24,.38,abs(fract(UV.x*24.)-.5)));
		hue=mix(hue*(1.-.39*crease*nearby),vec3(.62,.35,.14),stitch33*nearby*.8);
		smoothness-=.17*crease*nearby;
		if(precise && field34!=0){
			float scars=textureGrad(toolmarks33,UV.yx,ddx.yx,ddy.yx).r;
			float edge=1.-smoothstep(.01,.096,min(UV.y,1.-UV.y));
			hue*=.8+.27*scars-.28*edge;
			smoothness+=.12*(1.-scars)-.1*edge;
		}
	} else if(zone<4.5 || zone>5.5){
		if(zone>5.5) hue*=dye;
		smoothness=.83;
		hue*=.96+.06*lines;
	} else {
		smoothness=.27;
	}
	if(precise && (zone>3.5 && zone<4.5 || zone>5.5 && zone<6.5)){
		hue*=1.+.086*weave*aa;
		smoothness+=.032*weave*aa;
	}
	// On the wide Wild Forest lens the dark steel is only a few pixels
	// across. Preserve a broad sky reflection as its fine highlights vanish.
	if(field34==1 && canopy60>0.){
		float far_view=smoothstep(15.,24.,-VERTEX.z);
		float rim=1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.);
		vec3 sky=vec3(.65,.77,.85)*metal*(.24+.43*rim);
		EMISSION=(hue*(.77+.46*rim)+sky)*canopy60*far_view;
	}
	ALBEDO=hue;
	// Normals are authored outwards on both mirror halves.
	METALLIC=metal;
	ROUGHNESS=smoothness;
	SPECULAR=field34==1 && zone<1.5 ? .16 : .34;
}
