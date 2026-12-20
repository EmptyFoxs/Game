shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 tint : source_color;
uniform int motion;
varying float glow;
void vertex() {
	float phase = dot(VERTEX.xz,vec2(.67,1.71));
	float t=TIME+phase;
	float speed = motion==1 ? .166 : (motion==3 ? -.099 : .067);
	float f=fract(VERTEX.y/6.0-TIME*speed);
	float scale=smoothstep(.0,.08,f)*(1.0-smoothstep(.84,1.,f));
	VERTEX.y=.06+6.0*f;
	VERTEX.x+=sin(t*.72)*1.046+sin(.311*t)*1.59;
	VERTEX.z+=.81*cos(t*.618);
	if (motion==2) VERTEX.y=1.5+sin(t*.57)*1.14;
	float a=t*(motion==0?1.57:.23);
	VERTEX.xy+=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)))*UV*scale;
	VERTEX.z-=UV.y*.61*scale;
	glow=motion==3 ? 1.2+.65*sin(4.0*t):.81+.158*cos(2.0*t);
}
void fragment() {
	ALBEDO=tint*glow;
}
