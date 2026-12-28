shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec2 joint[14];
uniform float shade;
varying vec2 deck;
void vertex(){
	deck=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
float limb(vec2 a,vec2 b,float r,float blur){
	vec2 q=deck-a,v=b-a;
	float t=clamp(dot(v,q)/max(.00001,dot(v,v)),0.,1.);
	float d=length(q-t*v);
	return 1.-smoothstep(r-blur,r+blur,d);
}
void fragment(){
	float body=limb(joint[4],joint[5],.319,.112);
	body=max(body,limb(joint[5],joint[6],.224,.109));
	body=max(body,limb(joint[7],joint[8],.191,.107));
	body=max(body,limb(joint[7],joint[9],.147,.097));
	body=max(body,limb(joint[8],joint[10],.117,.101));
	body=max(body,limb(joint[9],joint[9],.269,.13));
	body=max(body,.71*limb(joint[10],joint[13],.04,.079));
	for(int i=0;i<2;i++){
		body=max(body,limb(joint[i],joint[i+11],.117,.052));
		body=max(body,limb(joint[i],joint[i+2],.109,.052));
		body=max(body,limb(joint[i+2],joint[4],.154,.085));
	}
	float mask=(1.-smoothstep(3.11,3.26,abs(deck.x)))*(1.-smoothstep(6.16,6.34,abs(deck.y)));
	ALPHA=shade*mask*body*smoothstep(0.,.046,min(min(UV.x,UV.y),min(1.-UV.x,1.-UV.y)));
	ALBEDO=OUTPUT_IS_SRGB?vec3(.054,.041,.045):vec3(.003,.002,.002);
}
