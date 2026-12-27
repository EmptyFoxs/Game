shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 focus;
uniform vec3 sky=vec3(1.);
uniform float aperture=0.;
uniform bool close_view=false;
varying vec3 local;
varying vec3 world;
varying vec3 eye;
varying float life;
void vertex(){
	life=1.;
	if (UV.x<1.5){
		float t=UV.y;
		float ch=sin(UV.x*21.+t*13.-TIME*5.)+.47*sin(UV.x*38.-t*9.+TIME*2.9);
		float side=sign(UV.x);
		float edge=abs(UV.x);
		float gap=aperture*smoothstep(.05,.70,t);
		VERTEX.x+=side*(gap*(1.09-.96*edge)+.036*ch*t*edge);
		VERTEX.z+=.051*t*ch;
	} else if (UV.x>3.5){
		// Droplets have individual launch speed, heading and air time.
		float t=fract(TIME*(1.2+COLOR.g)+COLOR.r);
		float jump=t*(1.-t);
		VERTEX.x+=sign(VERTEX.x)*aperture*(1.04-.62*abs(VERTEX.x));
		VERTEX.y+=jump*(.6+COLOR.b*1.53);
		VERTEX.xz+=vec2(COLOR.b-.5,.2+.65*COLOR.r)*t;
		float size=.008+.019*COLOR.g+.026*jump;
		vec2 uv=(UV-vec2(4.5,.5))*2.;
		vec3 billboard=mat3(INV_VIEW_MATRIX)*vec3(uv*size,0.);
		VERTEX+=billboard*mat3(MODEL_MATRIX);
		life=jump*3.6;
	}
	local=VERTEX;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	eye=MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
}
void fragment(){
	vec3 dir=eye-focus;
	float t=dot(world-focus,dir)/max(.01,dot(dir,dir));
	float cover=1.;
	if(world.y>focus.y-.96 && t>0. && t<1.)cover=.038+.962*smoothstep(.59,1.73,length(world-focus-dir*t));
	vec3 col;
	float alpha;
	if(UV.x>3.5){
		float d=length(UV-vec2(4.5,.5));
		alpha=(1.-smoothstep(.13,.5,d))*life;
		col=vec3(.54,.77,.84);
	} else if(UV.x>1.5){
		vec2 p=local.xz-vec2(0.,.31);
		vec2 offset=vec2(.03,-.35)*TIME;
		vec2 q=vec2(abs(p.x)-mix(.74,1.37,aperture),p.y);
		float foam=texture(grain,p*vec2(.61,.95)+offset).r;
		float wave=texture(grain,p*vec2(.42,.58)+offset*.43).r;
		float splash=length(q*vec2(.61+.41*aperture,1.56));
		float crest=abs(fract(splash*2.66+wave*.93-TIME*.91)-.5);
		float bubbles=smoothstep(.39,.68,foam+.19*(1.-smoothstep(.16,.71,splash)));
		float ring=(1.-smoothstep(.014,.133,crest))*smoothstep(.13,.72,foam);
		col=mix(vec3(.032,.19,.201),vec3(.55,.78,.85),bubbles*.63+ring*.24);
		alpha=(1.-smoothstep(.55,1.,abs(UV.x-2.5)*2.))*(1.-smoothstep(.51,1.,UV.y));
		alpha*=smoothstep(.0,.29,UV.y)*(.63+.25*foam);
	} else {
		// Counter-moving diagonal threads break up the curved sheet.
		vec2 p=vec2(UV.x*3.8,UV.y*.74-.65*TIME);
		float vein=texture(grain,p).r;
		float strand=texture(grain,p*vec2(2.31,1.67)+vec2(.031*TIME,vein*.22)).r;
		float mist=close_view?texture(grain,p*vec2(1.52,4.6)).r:vein;
		float impact=smoothstep(.76,.994,UV.y);
		float edge=smoothstep(.69,1.,abs(UV.x));
		float white=smoothstep(.44,.77,.49*vein+.46*strand+.12*mist+impact*.19);
		float fleck=smoothstep(.56,.78,mist)*(.54+impact*.42);
		float lace=smoothstep(.64,.81,strand)*.52;
		col=mix(vec3(.017,.144,.186),vec3(.15,.52,.56),vein);
		col=mix(col,vec3(.60,.78,.89),min(.91,white*.78+fleck+lace));
		alpha=.70+.21*white+.08*strand-.21*edge;
		alpha*=smoothstep(.05,.34,vein+strand-.43*edge);
	}
	vec3 water=col*sky;
	ALBEDO=OUTPUT_IS_SRGB?sqrt(max(water,vec3(0.))):water;
	ALPHA=clamp(alpha*cover,.0,.98);
}
