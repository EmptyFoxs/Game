shader_type spatial;
render_mode unshaded,fog_disabled,depth_draw_never,depth_test_disabled,cull_disabled,shadows_disabled;
uniform sampler2D color_buffer:hint_screen_texture,filter_linear_mipmap,repeat_disable;
uniform sampler2D depth_buffer:hint_depth_texture,filter_nearest,repeat_disable;
uniform int taps=6;
uniform float detail=.25;
void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
vec3 to_view(vec2 q,mat4 ip) {
	float z=textureLod(depth_buffer,q,0.).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc=vec3(q,z)*2.-1.;
#else
	vec3 ndc=vec3(q*2.-1.,z);
#endif
	vec4 p=ip*vec4(ndc,1.);
	return p.xyz/p.w;
}
void fragment() {
	vec2 uv=SCREEN_UV;
	vec3 p=to_view(uv,INV_PROJECTION_MATRIX);
	vec3 nx=cross(dFdx(p),dFdy(p));
	vec3 n=nx/max(length(nx),.00000001);
	if(n.z<0.)n=-n;
	float occ=0.;
	float radius=clamp(.38*VIEWPORT_SIZE.y/max(-p.z,1.),6.,42.);
	vec2 v=vec2(.8,.6);
	for(int i=0;i<16;i++) {
		if(i>=taps)break;
		float u=(float(i)+.5)/max(1.,float(taps));
		vec2 neighbor=uv+v/VIEWPORT_SIZE*(1.45+radius*u*u);
		vec3 diff=to_view(neighbor,INV_PROJECTION_MATRIX)-p;
		float len=length(diff);
		occ+=max(0.,dot(n,diff)/max(len,.001)-.115)*(1.-smoothstep(.06,.75,len));
		v=mat2(vec2(-.737369,.67549),vec2(-.67549,-.737369))*v;
	}
	vec3 src=textureLod(color_buffer,uv,0.).rgb;
	vec3 blur=textureLod(color_buffer,uv,1.36).rgb;
	vec3 c=src+clamp((src-blur)*detail,vec3(-.032),vec3(.032));
	c*=1.-min(.32,occ*1.86/max(float(taps),1.));
	// Compress light above the knee only. No fixed-position rays or screen wash.
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	// The LDR screen texture has already gone through the filmic transform.
	// Match its mid-tones in the second pass, keeping dark colours legible.
	c*=mix(vec3(.90),vec3(.865),smoothstep(vec3(.13),vec3(.43),c));
#endif
	float hi=max(c.r,max(c.g,c.b));
	float excess=max(0.,hi-.68);
	c*=(1.-(excess-excess/(1.+excess*1.35))/max(.001,hi));
	ALBEDO=clamp(c,vec3(0.),vec3(1.));
}
