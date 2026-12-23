shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never;

// Only the transparent ward mesh uses this pass. Local coordinates keep
// the travelling wave and the beacon on their own axes when the square turns.
varying vec3 local;
varying vec3 outward;
void vertex() {
	local=VERTEX;
	outward=NORMAL;
}
void fragment() {
	vec3 light=COLOR.rgb;
	float alpha=COLOR.a;
	float y=local.y;
	if (UV.x<.5) {
		// A brief wave runs outwards along the inlaid drow portal.
		float t=fract(TIME*.267);
		float r=length(local.xz);
		float front=1.-smoothstep(.03,.247,abs(r-3.8*t));
		float rise=1.-smoothstep(.06,.511,abs(t*8.-y));
		alpha*=front*(1.-smoothstep(.4,.75,t))+.63*rise*(1.-smoothstep(.26,.5,t));
	} else if (UV.x<1.5) {
		// The long beam fades at the summit, with a luminous core.
		float wave=.5+.5*sin(y*3.4-4.*TIME);
		alpha*=.63+.34*wave;
	} else {
		// Fresnel contour, with a thin film of moving colour and glints.
		float a=1.-abs(dot(normalize(NORMAL),normalize(VIEW)));
		float rim=smoothstep(.36,1.,a);
		float phase=sin(y*1.194+outward.x*4.361-TIME*.922);
		light=mix(vec3(.361,.871,1.),vec3(.949,.446,.872),phase*.5+.5);
		float flash=pow(max(0.,phase),14.);
		alpha*=.28+1.46*rim+.33*flash;
		light+=.34*rim;
	}
	ALBEDO=light;
	ALPHA=min(.48,alpha*.86);
}
