shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform int family = 0;
uniform bool precise = false;
uniform float opening28 = 0.;
varying vec3 local;

void vertex() {
	local = VERTEX;
	VERTEX.xy += UV * opening28;
}

void fragment() {
	// Lock the material to the joint, including when the sole is planted.
	vec3 p = local * vec3(25.,39.,19.);
	float strand = p.x + p.y + 1.8*sin(p.z+.34*p.y);
	float fleck = sin(strand)*sin(p.x*3.+p.z*4.3);
	float heat = clamp(1.-COLOR.a,0.,1.);
	float grain = .95 + .075*fleck;
	float metal = .09;
	float rough = .65;
	if (precise) {
		float aa = 1.-smoothstep(.32,1.25,length(fwidth(p)));
		if (family==1) {
			float tuft = sin(5.7*strand + 1.82*fleck + 3.4*p.z);
			grain += aa*(.046*tuft+.045*sin(12.*strand+p.z*8.));
			rough += .048*tuft*aa;
			metal = .02;
		} else if (family==2) {
			float vein = abs(sin(strand*.43+fleck*.12));
			grain += aa*(.16*(1.-smoothstep(.02,.14,vein))-.05);
			rough = .53+.15*fleck;
			metal = .26;
		} else {
			float scales = sin(p.x*2.3+cos(p.z*1.9))*cos(2.7*p.y);
			grain += .105*aa*scales;
			rough = .46+.085*scales*aa;
		}
	}
	ALBEDO = COLOR.rgb*grain;
	ROUGHNESS = rough-.12*heat;
	METALLIC = metal;
	float edge = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	EMISSION = COLOR.rgb*heat*(.52+.48*heat)+vec3(.027,.033,.046)*edge*edge;
}
