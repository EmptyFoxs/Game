shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D toolmarks33 : repeat_enable,filter_linear_mipmap;
uniform vec3 dye : source_color = vec3(.5,.19,.24);
uniform vec3 plate : source_color = vec3(.69,.72,.79);
uniform bool precise = false;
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
	ALBEDO=hue;
	// Normals are authored outwards on both mirror halves.
	METALLIC=metal;
	ROUGHNESS=smoothness;
	SPECULAR=.34;
}
