shader_type spatial;
render_mode cull_disabled, unshaded, depth_draw_never, shadows_disabled;
uniform float time_of_day;
uniform float dusk;
uniform vec2 focus;
uniform float breeze;
varying vec3 pigment;
varying float fade;
// The field is centred on the camera but the trajectory of each leaf is in
// fixed street coordinates. Fade at the wrap seam and on the ground.
void vertex(){
	vec4 k=INSTANCE_CUSTOM;
	float phase=k.z*6.2831853;
	float clock=time_of_day*(.76+k.w*.42);
	float t=fract(phase+clock*.164);
	float flap=sin(clock*4.1+phase);
	vec2 at=(k.xy-.5)*23.+vec2(1.05,.51)*clock+vec2(flap,.83*cos(clock*2.+phase))*.57;
	vec2 d=mod(at-focus+11.5,23.)-11.5;
	float h=mix(.035,5.2,1.-smoothstep(.0,.84,t));
	float lift=(1.-smoothstep(.17,1.52,length(d)))*breeze;
	h+=lift*(.38+.23*flap);
	d+=lift*normalize(d+vec2(.0001))*.46;
	float angle=phase+clock*2.7;
	vec2 q=VERTEX.xy*vec2(.169,.268)*(.61+.52*k.w);
	vec2 axis=vec2(cos(angle),sin(angle));
	float roll=(.5+.49*flap)*smoothstep(.045,.5,h);
	vec3 offset=vec3(axis.x*q.y-axis.y*q.x*cos(roll),q.x*sin(roll),axis.y*q.y+axis.x*q.x*cos(roll));
	vec3 p=vec3(focus.x+d.x,h,focus.y+d.y)+offset;
	float flicker=.5+.5*cos(clock*3.1+phase);
	pigment=mix(vec3(.64,.138,.025),vec3(1.,.693,.194),k.w)*(.72+.38*flicker);
	fade=smoothstep(.0,.13,t)*(1.-smoothstep(.82,.99,t))*(1.-smoothstep(8.7,11.4,max(abs(d.x),abs(d.y))));
	vec4 v=VIEW_MATRIX*vec4(p,1.);
	fade*=smoothstep(3.,7.,-v.z);
	POSITION=PROJECTION_MATRIX*v;
}
void fragment(){
	vec2 p=UV*2.-1.;
	float u=abs(p.x+.15*sin(p.y*3.));
	float edge=u+.87*abs(p.y)*abs(p.y)+.062*cos(14.*p.y);
	float vein=1.-smoothstep(.01,.085,u);
	vec3 albedo=pigment*(.72+.24*step(0.,p.x)+.33*vein);
	ALBEDO=(OUTPUT_IS_SRGB? albedo:albedo*albedo)*mix(1.,.38,dusk);
	ALPHA=(1.-smoothstep(.69,.85,edge))*fade*.91;
}
