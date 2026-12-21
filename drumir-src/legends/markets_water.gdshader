shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;

uniform float clock = 0.0;
uniform float flow = 0.0;
uniform float fade = 1.0;
uniform bool source = false;

// The end of a crest travels the length of the channel. Use simulation
// time for both the displacement and the comb of foam so pause is exact.
void vertex() {
	if (!source) {
		float t = clock * 7.6;
		float u = UV.x * 11.0;
		float v = UV.y * 29.0;
		float swell = sin(v - t + cos(u)) * .12 + cos(u - v * .6 + t) * .045;
		float lip = 1.0 - smoothstep(.76,1.0,abs(2.0*UV.x - 1.0));
		float close = 1.0 - smoothstep(.91,1.0,UV.y);
		VERTEX.y += flow * (.24 + swell + .24 * exp(-UV.y * 6.0)) * lip * close;
		VERTEX.x += flow * (.065*sin(v*2.1 - t*1.2) + .035*cos(v*5.6-t)) * (1.0-lip);
		VERTEX.z += flow * smoothstep(.85,1.0,UV.y) * (.16*cos(u*2.8+t)+.095*sin(6.0*u-t));
	}
}
void fragment() {
	float t = clock;
	vec3 ice = vec3(.61, .99, 1.0);
	vec3 mid = vec3(.025,.64,.86);
	vec3 deep = vec3(.02,.19,.36);
	if (source) {
		vec2 r = UV * 2.0 - 1.0;
		float d = length(r);
		float a = atan(r.y, r.x + .0001);
		float spiral = .5 + .5*cos(4.0*a + d*15.0 + 6.0*t);
		float rim = smoothstep(.71, .86, d);
		ALBEDO = mix(mix(deep, mid, spiral*.62),ice,clamp(rim + .28*spiral,0.,1.));
		ALPHA = (1.0-smoothstep(.92,.995,d))*fade*(.41+.43*flow+.38*rim);
	} else {
		float x = abs(UV.x-.5)*2.0;
		float y = UV.y;
		float edge = smoothstep(.90,.98,x);
		float swirl = sin(14.0*y-5.7*t + 6.2*UV.x);
		float drift = .6*sin(UV.x*16. + swirl*2.8 + t*.42);
		float froth = smoothstep(.56,.97,cos(y*51.0-t*14.0+swirl*2.2+drift*2.4));
		froth *= .5+.5*sin(drift*4.0+2.0*t);
		float wake = smoothstep(.70,.98,x + .07*swirl);
		float ripple = .5+.5*cos(UV.x*39.0 + y*8. - t*5. + swirl + drift);
		float arrow = smoothstep(.84,.99,cos(y*31.416-3.0*t+5.0*x))*(1.0-smoothstep(.42,.56,x));
		vec3 water = mix(deep,mid,.56 + .31*ripple);
		float eddy = sin(34.0*UV.x + 1.6*sin(35.0*y-8.0*t)) * cos(56.0*y-t*4.0);
		float fan = smoothstep(.69,.95,y+.04*eddy);
		float sliver = smoothstep(.70,.95,cos(134.0*y - 32.0*t + 3.0*swirl + eddy + 2.6*drift));
		float spray = smoothstep(.48,.98,.55+.6*eddy) * (wake + fan + .14);
		water *= .81 + .21*eddy;
		water = mix(water,ice,clamp(froth*.86 + wake*.48 + edge*.32 + spray + sliver*(.19+.7*fan+.22*swirl),0.,1.));
		vec3 marker = mix(mid, ice, max(arrow, edge));
		ALBEDO = mix(marker,water,flow);
		float banks = 1.0 - smoothstep(.86,1.026,x+.052*eddy);
		float mouth = 1.0 - smoothstep(.845,.993,y+.035*eddy+.09*x*x);
		ALPHA = fade*mix(clamp(.12+arrow*.82+edge*.84,0.,1.),.91*banks*mouth,flow);
	}
}
