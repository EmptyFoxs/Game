shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

uniform int craft24=0;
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
		vec2 mill=(river-vec2(6.53,-3.49))*vec2(.51,1.46);
		float d=length(mill);
		float spray=1.-smoothstep(.03,.174,abs(d-.78+.071*sin(TIME*5.6+mill.x*3.)+.15*streaks));
		float current=1.-smoothstep(.053,.27,abs(d-1.24+.07*sin(TIME*3.41-d)));
		float droplets=spray*smoothstep(.06,.44,ripple+.6*stream+.17)+current*.23;
		vec2 reflected=river+reflection.xz*(1.6/max(.24,reflection.y))-vec2(6.53,-3.49);
		float vane=1.-smoothstep(1.25,2.1,length(reflected*vec2(1.,1.27)));
		glow*=1.-.58*vane;
		glow=glow/(vec3(1.)+.79*glow);
		base=mix(base,vec3(.52,.74,.69),droplets*.69);
		base*=.87+.13*smoothstep(.086,.28,shore.r);
		if(craft24==3)base*=1.+.05*sin(river.y*17.+4.*ripple+TIME*1.81);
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
	SPECULAR = mix(0.24, 0.16, foam);
}
