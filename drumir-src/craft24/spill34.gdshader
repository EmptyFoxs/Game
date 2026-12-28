shader_type spatial;
render_mode cull_disabled,world_vertex_coords,depth_draw_never,shadows_disabled,specular_disabled;

uniform float spin=1.;
varying float density;
void vertex(){
	vec3 p=VERTEX-MODEL_MATRIX[3].xyz;
	float level=max(0.,VERTEX.y+2.25);
	// Bucket lips leave the river on the downstream half of the wheel.
	density=smoothstep(.01,.32,level)*(1.-smoothstep(-.45,1.14,p.y))*step(.06,p.x)*spin;
	if(density>.001){
		float s=UV.y;
		float launch=.31*p.x*spin-.39;
		float t=s*(launch+sqrt(launch*launch+19.62*level))/9.81;
		// Free fall with the tangential velocity of the lip and slight
		// outward deflection as water spills past the side of the wheel.
		VERTEX.y+=launch*t-4.905*t*t;
		VERTEX.x+=(.33-.325*p.y)*spin*t+.045*s*s*sin(TIME*9.+COLOR.r*41.+s*4.);
		VERTEX.z+=(.08+.19*COLOR.r)*t*sign(p.z);
		VERTEX.x+=t*(.36*COLOR.g-.18);
		VERTEX.xz+=vec2(.79,-.56)*(UV.x-.5)*(.075+.085*COLOR.g)*(1.+s*.44);
	}
}
void fragment(){
	// Narrow strands separate as they fall; avoid transparent quads over
	// the entire wheel and avoid per-droplet updates on the CPU.
	float t=sqrt(UV.y+.006);
	float wave=sin(COLOR.r*51.+t*13.-TIME*12.);
	float drops=smoothstep(.14,.81,.62+.4*sin(t*34.-TIME*25.+COLOR.g*25.)+.19*wave);
	float edge=1.-smoothstep(.06,.48,abs(UV.x-.5+.117*wave));
	float veil=mix(.91,drops,smoothstep(.12,.79,UV.y));
	vec3 spray=vec3(.63,.78,.85)*(.9+.13*wave);
	ALBEDO=OUTPUT_IS_SRGB ? spray : pow(spray,vec3(2.2));
	EMISSION=vec3(.06,.11,.13)*drops;
	float strand=.68+.29*sin(UV.x*25.+COLOR.g*44.+t*3.-TIME*4.);
	ALPHA=.54*edge*veil*density*strand;
}
