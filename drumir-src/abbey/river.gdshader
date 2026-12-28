shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

uniform int craft24=0;
uniform vec4 wheel=vec4(6.53,-3.49,1.,.5); // axle xz, residual foam, blade pulse
uniform vec2 bridge_weather=vec2(0.); // night, rainfall
uniform sampler2D shore_map : repeat_disable, filter_linear;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;

varying vec2 river;
varying vec2 swell;

void vertex() {
	// Concentrate vertices near the crossing. Retain the far horizon and
	// sample waves in deformed world space, matching the floating leaves.
	VERTEX.xz *= vec2(0.56) + 0.44 * abs(VERTEX.xz) / vec2(46.0, 48.0);
	river = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	vec2 phase = vec2(dot(river, vec2(1.55, 0.67)), dot(river, vec2(0.86, -1.7)))
		- TIME * vec2(1.65, 1.3);
	VERTEX.y += dot(sin(phase), vec2(0.065, 0.043));
	vec2 waves = cos(phase) * vec2(0.065, 0.043);
	swell = vec2(dot(waves, vec2(1.55, 0.86)), dot(waves, vec2(0.67, -1.7)));
}

void fragment() {
	// The signed deflection bends the current around the actual shore rocks.
	vec3 shore = texture(shore_map, river / 64.0 + 0.5).rgb;
	float proximity = 1.0 - smoothstep(0.0, 0.54, shore.r);
	float wake = max(proximity * 0.8, shore.g);
	highp vec2 current = river - vec2(TIME * 1.45, 0.0);
	current.y -= (shore.b - 0.5) * 0.95;
	float eddy = texture(noise_map, current * vec2(0.044, 0.080) + vec2(TIME * 0.021, 0.0)).r - 0.5;
	highp vec2 bent = current + eddy * vec2(0.74, 0.42 + wake * 0.38);
	float chop = texture(noise_map, bent * vec2(0.195, 0.125)).r - 0.5;
	float stream = texture(noise_map, bent * vec2(0.068, 0.275) + vec2(TIME * 0.019, eddy * 0.15)).r - 0.5;
	float ripple = texture(noise_map, current * vec2(0.465, 0.795) + vec2(eddy, chop) * 0.14).r - 0.5;
	float cross_wave = texture(noise_map, bent.yx * vec2(0.295, 0.375) - vec2(0.23, TIME * 0.025)).r - 0.5;

	// Broad swells and fine cross-ripples bend the reflected sky independently.
	vec2 slope = vec2(stream + ripple * 0.66, chop + cross_wave * 0.85) * (0.55 + 0.21 * wake);
	// Rain breaks the smooth reflection before it reaches the mill.
	slope += bridge_weather.y * vec2(cross_wave, ripple) * .28;
	slope = clamp(slope + swell, vec2(-0.62), vec2(0.62));
	vec3 n = normalize(vec3(-slope.x, 1.0, -slope.y));
	NORMAL = mat3(VIEW_MATRIX) * n;
	vec3 eye = mat3(INV_VIEW_MATRIX) * VIEW;
	vec3 reflection = reflect(-eye, n);

	// Approximate reflected silhouettes of the bridge and its buttresses.
	vec2 skyline = abs(river + reflection.xz * (2.35 / max(0.17, reflection.y)));
	float bridge = (1.0 - smoothstep(3.2, 4.0, skyline.x)) * (1.0 - smoothstep(5.5, 6.5, skyline.y));
	float wall = smoothstep(5.3, 6.5, skyline.y) * (1.0 - smoothstep(10.5, 12.0, skyline.x));
	float sky = 1.0 - 0.80 * max(wall, bridge);
	float grazing = 1.0 - clamp(dot(eye, n), 0.0, 1.0);
	float fresnel = 0.055 + 0.72 * grazing * grazing * grazing;
	vec3 storm = mix(vec3(0.65, 0.76, 0.82), vec3(0.23, 0.35, 0.43), smoothstep(0.1, 0.85, reflection.y));
	float glint = pow(max(dot(reflection, vec3(-0.508, 0.479, -0.716)), 0.0), 65.0);
	vec3 light = storm * (fresnel + 0.21 * glint) * sky;
	light *= mix(vec3(1.),vec3(.19,.32,.51),bridge_weather.x)*(1.-.42*bridge_weather.y);
	vec2 torch = (abs(river + reflection.xz * (4.60 / max(0.20, reflection.y))) - vec2((river.x > 0.0 ? 4.85 : 3.85), 5.31)) * vec2(0.87, 1.06);
	float flare = 1.0 / (1.0 + 3.8 * dot(torch, torch));
	light += vec3(0.35, 0.20, 0.08) * flare * flare;

	// Bubbles gather at the contact line and shear away in broken streaks.
	float streaks = stream * 0.69 + ripple * 0.51 + chop * 0.48;
	float lace = 1.0 - smoothstep(0.022, 0.109, shore.r + 0.08 * stream + 0.055 * ripple);
	float foam = smoothstep(0.36, 0.58, streaks + 0.31 * wake + 0.07 * proximity + 0.23 * lace);
	vec3 water = mix(vec3(0.020, 0.090, 0.123), vec3(0.071, 0.267, 0.289),
		clamp(0.43 + 1.3 * eddy + 0.28 * stream + 0.24 * wake, 0.0, 1.0));
	water *= 0.82 + 0.18 * smoothstep(3.3, 5.5, abs(river.x));
	vec3 bubbles = vec3(0.74, 0.83, 0.84) * (0.90 + ripple * 0.33);
	vec3 base = mix(water, bubbles, foam);
	vec3 glow = mix(water * 0.21 + light, bubbles * 0.15, foam);
	if(craft24>1){
		// Dark jade in deeper stretches. Leave the sun and foam bright
		// instead of washing out the full width of the river.
		float shoal=clamp(.39+eddy*1.43+.4*stream+.28*wake,0.,1.);
		water=mix(vec3(.013,.082,.109),vec3(.054,.211,.212),shoal);
		// Fine capillary lines intersect the broader moving swells. Direction
		// follows the river even as deflection bends it around the masonry.
		vec2 seam_uv=bent*vec2(.21,1.13)+vec2(.081*TIME,.29*stream+.083*chop);
		float seam_noise=texture(noise_map,seam_uv).r-.5;
		float crest=smoothstep(.103,.284,seam_noise+.55*cross_wave+.46*ripple+.34*stream);
		float streak=1.-smoothstep(.005,.087,abs(seam_noise+.13*chop-.125));
		vec2 pier=vec2(abs(river.x)-3.61,river.y-1.87*clamp(round(river.y/1.87),-3.,3.));
		float seam=length(pier*vec2(.91,1.08));
		float surge=1.-smoothstep(.17,.52,seam+.16*streaks);
		float sideflow=abs(pier.y)-.19-.11*pier.x-.071*cross_wave;
		float trail=(1.-smoothstep(.025,.16,abs(sideflow)))*smoothstep(.0,.21,pier.x)*(1.-smoothstep(.39,1.42,pier.x));
		// V-shaped eddies expand downstream from the rising paddles.
		vec2 mill=river-wheel.xy;
		float flow=mill.x-.81;
		float swirl=abs(mill.y+.26*stream+.115*chop);
		float spread=max(.29,.48+.116*flow);
		float churn=(1.-smoothstep(spread*.41,spread+.31,swirl))*smoothstep(-2.51,-1.27,flow)*(1.-smoothstep(.94,3.54,flow));
		float wash=(1.-smoothstep(.025,.38,abs(swirl-spread)))*(1.-smoothstep(.48,2.52,abs(flow-.68)));
		float edge=max(lace,.64*proximity+.21*wake);
		float broken=smoothstep(-.19,.25,streaks+.48*cross_wave);
		float contact=max(max(surge,.87*trail),max(edge,.78*churn));
		float white=wheel.z*(churn*(.55+.23*wheel.w)+wash*.35);
		float mist=.58*surge+.4*trail+.41*edge+white;
		foam=clamp(mist*(.23+.72*broken)+smoothstep(.27,.57,streaks+.22*contact)*(.43+.25*contact),0.,.93);
		float flicker=smoothstep(.22,.38,.55*ripple+.4*cross_wave+.51*stream);
		vec2 reflected=river+reflection.xz*(1.6/max(.24,reflection.y))-wheel.xy;
		float vane=1.-smoothstep(1.25,2.1,length(reflected*vec2(1.,1.27)));
		light*=(1.-.64*vane)*.78;
		water*=.56+.34*smoothstep(.19,.83,seam);
		// Darken the open channel, but keep narrow interrupted streaks of
		// froth where waves cross the masonry and the current accelerates.
		float line=smoothstep(.06,.32,streaks+.19*eddy+.17*wake);
		foam=max(foam,line*line*(.11+.42*contact));
		float day=(1.-bridge_weather.x*.89)*(1.-.49*bridge_weather.y);
		light*=.48+.52*line;
		float sky_band=.22+.78*smoothstep(.12,.92,sky);
		float scatter=sky_band*(.022+.095*crest+.064*streak*line+.065*line);
		light+=vec3(.41,.71,.93)*scatter*day;
		float underfall=churn*wheel.z;
		foam=clamp(foam*(.62+.11*broken)+.23*max(underfall,edge)*streak+.12*crest*contact,0.,.85);
		// Break up broad patches on open water. Fine stipple stays in the
		// recirculation pocket and flows away from the submerged paddles.
		float flecks=texture(noise_map,current*vec2(1.18,2.47)+vec2(chop,ripple)*.29).r;
		foam*=(.51+.13*contact)+.38*smoothstep(.29,.68,flecks+.086*streak);
		foam+=underfall*.19*smoothstep(.53,.71,flecks);
		water+=vec3(.009,.024,.018)*sky_band;
		water*=1.+.22*stream+.34*seam_noise;
		// Small floating beech leaves, sparse, following the local current.
		vec2 tile=(current+vec2(.18*chop,.26*stream))*vec2(.43,.87);
		vec2 ij=floor(tile);
		float key=fract(ij.x*.34746+ij.y*.78402);
		vec2 leaf=(fract(tile)-vec2(.24+key*.54,.5+.21*sin(ij.y*33.)))*vec2(2.31,1.15);
		float hull=length(vec2(leaf.x,leaf.y*2.0+.77*leaf.x*sin(key*51.+TIME)));
		float litter=(1.-smoothstep(.037,.063,hull))*step(.62,key)*(1.-foam);
		water=mix(water,mix(vec3(.52,.17,.023),vec3(.97,.69,.21),fract(73.*key)),litter);
		base=mix(water,bubbles,foam);
		float sparks=flicker*(.07+.45*sky)*(.38+.62*contact);
		glow=mix(water*.082+light+vec3(.68,.81,.94)*sparks*(1.-bridge_weather.x),bubbles*.115,foam);
		glow=glow/(vec3(1.)+.53*glow);
	}
	if(craft24>1 && bridge_weather.y>.016){
		// Stagger impacts in world space. Rings drift downstream while
		// expanding. The existing moving noise breaks up each rim.
		vec2 cell=river*2.3;
		float seed=fract(dot(floor(cell),vec2(.38197,.75488)));
		float age=fract(TIME*1.86+seed*8.37);
		vec2 drop=fract(cell)-vec2(.36+.25*age,.39+.22*seed);
		float dist=abs(length(drop)-age*.31+.021*ripple);
		float ring=(1.-smoothstep(.011,.062,dist))*(1.-age);
		base=mix(base,vec3(.44,.59,.64),ring*bridge_weather.y*.53);
	}
	ALBEDO = OUTPUT_IS_SRGB ? base : pow(base, vec3(2.2));
	EMISSION = OUTPUT_IS_SRGB ? glow : pow(glow, vec3(2.2));
	ROUGHNESS = mix(0.205 + wake * 0.08 + .14*bridge_weather.y, 0.76, foam);
	SPECULAR = mix(craft24>1?.049:.24, .16, foam);
}
