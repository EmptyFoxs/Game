shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform sampler2D patina : repeat_enable, filter_linear_mipmap;
uniform int state=0;
uniform float strength=1.;
uniform float phase=0.;
varying vec2 stone;
void vertex(){
	stone=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 q=UV*2.-1.;
	float grain=texture(patina,stone*.57).r;
	float waves=texture(patina,stone*.36+vec2(.0,phase*.12)).r;
	float d=length(q);
	float r=d+.13*(grain-.5)+.039*sin(q.y*14.+q.x*7.);
	float alpha=1.-smoothstep(.86,1.,r);
	float lip=smoothstep(.77,.95,r);
	float sparkle=smoothstep(.50,.84,waves+.14*grain);
	float wave=smoothstep(.67,1.,cos(d*28.-phase*4.+waves*3.));
	vec3 ink=vec3(.05,.25,.37);
	if(state==0){
		ink=mix(ink,vec3(.4,.86,1.),.48*sparkle+.18*wave+.58*lip);
		alpha*=.61;
	}else if(state==1){
		ink=mix(vec3(.085,.064,.094),vec3(.68,.348,.132),.78*lip+.18*sparkle);
		ink+=vec3(.11,.11,.24)*wave;
		alpha*=.76;
	}else if(state==2){
		ink=mix(vec3(.07,.38,.62),vec3(.69,.97,1.),min(1.,.57*grain+.29*sparkle+.65*lip));
		alpha*=.75;
	}else if(state==3){
		float flame=clamp(.7*grain+waves*.85-.26,0.,1.);
		ink=mix(vec3(.147,.033,.016),vec3(1.,.40,.062),flame*flame);
		alpha*=.84;
	}else{
		ink=vec3(.055,.036,.062)+vec3(.41,.098,.025)*smoothstep(.65,.86,grain+.3*waves);
		alpha*=.66;
	}
	ALBEDO=OUTPUT_IS_SRGB ? ink : pow(ink,vec3(2.2));
	ALPHA=alpha*strength;
}
