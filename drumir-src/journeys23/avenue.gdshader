shader_type spatial;

uniform sampler2D ground:source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D walk:source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D stone_n:hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D boards:source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 mood = vec3(1.);
uniform int surface;
uniform float phase;
uniform vec2 destination = vec2(200.);
varying vec2 p;

void vertex(){
	p=VERTEX.xz;
}

float edge(float d,float r,float blur){
	return 1.0-smoothstep(r,r+blur,abs(d));
}

void fragment(){
	vec2 cell = mod(p+16.,vec2(32.))-16.;
	vec2 seed = (p-cell)*.079;
	float ripple=sin(.32*p.y+seed.x+phase)+.71*cos(.17*p.x-seed.y);
	vec2 lane=cell+vec2(sin(.152*p.y+seed.x),cos(.218*p.x+seed.y))*min(vec2(1.),abs(cell.yx)*.153);
	float d=min(abs(lane.x),abs(lane.y));
	vec2 uv=vec2(.158*p.x+.037*p.y,.158*p.y-.037*p.x);
	vec3 earth = texture(ground,uv).rgb;
	vec3 stone = texture(walk,p*.245).rgb;
	vec2 b = texture(stone_n,p*.321).rg-vec2(.5);
	float grit=clamp(earth.r*1.24+stone.r*.64,0.,1.);
	float mark=edge(d+grit*.48+ripple*.34,1.71,1.83);
	vec3 col=mix(earth,stone,mark);
	vec3 light=vec3(0.);
	float wet=.0;
	float relief=.46;
	if(surface==0){
		// Bands of cart wheels and cut sand.
		float track=edge(d-.67,.085,.17);
		col*=.92+grit*.18-track*.36;
	}else if(surface==1){
		// Ore rails and sleepers run between the mine galleries.
		float tie=edge(mod(p.x+.38,.76)-.38,.101,.035)*edge(cell.y,1.02,.047);
		float rail=edge(abs(cell.y)-.733,.057,.039);
		col=mix(col,texture(boards,p*vec2(.44,.32)).rgb*.83,tie);
		col=mix(col,vec3(.29,.246,.22)*(.7+grit*.3),rail);
		light+=rail*vec3(.024,.018,.011);
	}else if(surface==2){
		// Planked causeways over moving water. The channels sit beside the
		// traversable deck, never above it.
		float gutter=abs(abs(cell.y)-4.12);
		wet=edge(gutter,.704,.194)*(1.-edge(cell.x,2.43,.076));
		float seam=edge(mod(p.x+.225,.45)-.225,.008,.019);
		float boarded=edge(cell.y,3.31,.071);
		col=mix(col,texture(boards,p.yx*vec2(.246,.25)).rgb*(1.-.52*seam),boarded);
		vec2 flow=texture(stone_n,p*.269+vec2(TIME*.118,0.)).rg-vec2(.5);
		wet*=1.-edge(mod(p.x+3.,6.)-3.,.551,.019);
		col=mix(col,vec3(.064,.245,.247)*(.86+.25*flow.x),wet);
		b=mix(b,flow,wet);
		light+=vec3(.039,.108,.113)*wet*(.47+sin(p.y*8.+p.x*.52+TIME*2.1)*.17);
	}else if(surface==3){
		float band=edge(abs(cell.y)-2.75,.065,.044)+edge(abs(cell.x)-2.75,.065,.044);
		float badge=edge(length(cell)-2.36,.096,.026);
		col=mix(col,vec3(.52,.31,.154),min(1.,(band+badge)*(.41+grit*.39)));
	}else{
		float moss = smoothstep(.11,.35,b.x+ripple*.099);
		col*=mix(vec3(.83,.91,.98),vec3(.63,.91,.67),moss);
		wet=.17*moss;
	}
	float goal=length(p-destination);
	float sigil=edge(goal-1.63,.041,.05)+edge(goal-1.455,.022,.037);
	light+=vec3(.18,.36,.29)*sigil*(.78+.18*sin(TIME*3.2));
	float apron= smoothstep(3.64,7.08,min(abs(cell.x),abs(cell.y)));
	col*=1.-.32*apron;
	ALBEDO=clamp(col*mood*(OUTPUT_IS_SRGB?.73:.66),vec3(.01),vec3(.61));
	EMISSION=light;
	NORMAL_MAP=vec3(.5+b.x*relief,.5+b.y*relief,.98);
	ROUGHNESS=.91-.55*wet;
	SPECULAR=.21;
}
