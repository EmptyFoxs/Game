shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 shade : source_color;
uniform float twist;
varying vec3 world;
varying vec3 eye;
uniform vec2 focus;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	eye=MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
}
void fragment(){
	vec2 v=UV*2.-1.;
	float d=length(v);
	if(d>1.) discard;
	// Follow the same camera cutaway as the stone lintel.
	vec3 focus3=vec3(focus.x,1.06,focus.y);
	vec3 ray=eye-focus3;
	vec3 rel=world-focus3;
	float a=dot(rel,ray)/max(1.,dot(ray,ray));
	if(a>.026 && a<1. && length(rel-ray*a)<1.86) discard;
	float t=twist*TIME;
	float angle=atan(v.y,v.x+.00001);
	float l=angle*3.-d*9.+t*1.564;
	float ripple=sin(l+sin(d*8.+t)*.732);
	float thread=pow(.5+.5*ripple,6.)*smoothstep(.0,.31,d);
	float shards=pow(.5+.5*cos(angle*26.+t*2.),3.)*smoothstep(.844,.932,d);
	float edge=smoothstep(.763,.995,d);
	float core=1.-smoothstep(.0,.242,d);
	vec3 c=shade*(.156+.251*d+.317*thread+.224*edge);
	ALBEDO=c+mix(shade,vec3(1.),.64)*(.484*core+.674*shards+.343*edge);
}
