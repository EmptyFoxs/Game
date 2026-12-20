shader_type spatial;
uniform sampler2D base:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D path:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D base_n:hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D path_n:hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D rose:source_color,repeat_enable,filter_linear_mipmap;
uniform sampler2D patch:repeat_enable,filter_linear_mipmap;
uniform vec3 mood;
uniform int zone;
uniform int variant;
uniform float phase;
varying vec2 p;
void vertex(){p=VERTEX.xz;}
float stripe(float d,float w){return 1.-smoothstep(w,w+.032,abs(d));}
void fragment(){
	float macro=texture(patch,p*.049+vec2(.46,phase)).r;
	float mid=texture(patch,p*.173).r;
	float grit=texture(patch,p*.492).r;
	float f=macro*.52+mid*.33+grit*.15-.5;
	float v=float(variant);
	bool hall=zone==2 || zone==3;
	bool forest=zone==0 || (zone>=4 && zone<9);
	vec2 s=mat2(vec2(.146,.058),vec2(-.058,.146))*p;
	vec2 b=mat2(vec2(.231,-.124),vec2(.124,.231))*p;
	if(hall){s=p*.208;b=p*.299;}
	float axis=sin(p.y*.251+phase)*(2.1+v*.63)+.69*sin(p.y*.537-1.);
	float axis2=cos(p.x*.272+phase)*3.3+v*3.-5.;
	float d=abs(p.x-axis);
	if(variant==1 || variant==3){d=min(d,abs(p.y-axis2));}
	if(variant==2){d=min(d,abs(length(p)-8.31));}
	if(hall){d=min(abs(p.x),abs(abs(p.y)-7.35));}
	if(zone==1){d=abs(p.x+6.-4.*v);}
	vec3 a=texture(base,s).rgb;
	vec3 c=texture(path,b).rgb;
	float blend=1.-smoothstep(.77,2.38,d+f*5.2+.65*(c.r-.24));
	if(hall){blend=1.-smoothstep(1.81,1.9,d);}
	vec3 g=mix(a,c,blend);
	vec2 n=mix(texture(base_n,s).rg,texture(path_n,b).rg,blend)-.5;
	float wet=0.;
	float metal=0.;
	vec3 glow=vec3(0.);
	float w=max(abs(p.x)-15.,abs(p.y)-19.);
	if(zone==9){
		// Brine recedes at the shore, leaving white salt lines around the bars.
		float flow=sin(.61*p.y+phase+sin(p.x*.5))*1.65;
		float pool=f+.094*cos(p.x*.93+p.y*.23+flow);
		float delta=abs(p.x-(v-1.5)*3.)-.81;
		float bank=min(pool-.008,delta*.119+f*.42);
		float wetland=1.-smoothstep(-.046,.043,bank);
		float salt=1.-smoothstep(.006,.026,abs(bank-.057));
		float outside=smoothstep(-.84,2.52,w);
		wet=max(wetland,outside);
		vec2 wave=texture(path_n,p*.29+TIME*vec2(.055,.016)).rg-texture(path_n,p*.66+TIME*vec2(-.021,.034)).rg;
		n=mix(n,wave*.37,wet);
		vec3 bed=mix(c*vec3(.87,.86,.61),a*vec3(.76,.91,.85),smoothstep(.036,.16,pool));
		vec3 water=mix(vec3(.019,.104,.083),vec3(.113,.31,.23),smoothstep(-.18,.026,bank));
		float ripple=.5+.5*sin(p.x*3.1+p.y*8.3+f*42.+TIME*2.7);
		g=mix(bed,mix(water+a*.16,vec3(.079,.35,.30),ripple*.15),wet);
		g=mix(g,vec3(.74,.83,.68),salt*(.16+.29*grit));
		glow+=smoothstep(.21,.57,wave.x)*vec3(.32,.68,.71)*wet;
		glow+=vec3(.018,.056,.042)*wet;
	}else if(zone==10){
		// Deep seams are outside the path. Inside, cool channels in a blacksmith's casting floor.
		float molten=abs(.31*mid+.69*macro+.075*(grit-.5)-.51);
		float faults=smoothstep(.02,.19,abs(f)+mid*.12);
		float pulse=.71+.19*sin(phase+p.y*2.+p.x*.37+TIME*1.73)+.1*sin(TIME*3.+grit*6.);
		float edge=smoothstep(-.83,1.54,w);
		float crack=1.-smoothstep(.002,.011+edge*.061,molten);
		float ember=1.-smoothstep(.0,.051+edge*.065,molten);
		g=mix(a*vec3(.39,.42,.49),c*vec3(.51,.43,.42),.34+.42*macro);
		g*=clamp(.65+mid*.81,.38,1.24);
		glow+=mix(vec3(.36,.037,.005)*ember,vec3(1.69,.343,.023)*crack,.47)*pulse*(.31+.69*faults);
		glow+=vec3(1.19,.24,.009)*edge*(.24+.84*crack)*pulse;
		vec2 off=variant==1 ? vec2(5.2,0.) : vec2(0.);
		vec2 core=abs(p)-off;
		float r=length(core);
		float radius=variant==3?7.34:3.71;
		float curb=stripe(r-radius,.115)+stripe(r-radius-.41,.061);
		if(variant==0 || variant==2)curb=max(curb,stripe(abs(p.x)-4.17-v*2.,.92));
		g=mix(g,vec3(.34,.176,.088)*(.68+.65*grit),curb);
		metal=.41*curb;
		glow=mix(glow,vec3(.08,.017,.007),curb);
	}else if(zone==11){
		// Layered ice, trapped pale air bubbles, parallel broken edges and wind-scoured snow.
		float veins=abs(.61*macro+.39*mid+.041*(grit-.5)-.473);
		float fault=(1.-smoothstep(.003,.012,veins))+.18*(1.-smoothstep(.0,.03,veins));
		float blue=smoothstep(-.097,.147,-f+.034*cos(p.x*1.36+p.y*.37));
		float trench=abs(p.x+cos(.29*p.y)*.74+f*3.35);
		if(variant==2)blue=max(blue,1.-smoothstep(1.24,2.72,trench));
		float outside=smoothstep(-.53,1.87,w);
		blue=max(blue,outside);
		vec3 ice=mix(vec3(.034,.149,.21),vec3(.16,.342,.425),mid)+a*.083;
		glow+=vec3(.14,.28,.35)*fault*blue;
		glow+=vec3(.067,.098,.137)*blue*macro;
		float wind=texture(patch,vec2(p.x*.043+p.y*.14,p.y*.46+p.x*.107)+.86*f).r;
		vec3 snow=mix(vec3(.48,.594,.716),vec3(.93,.966,.982),grit*.41+wind*.59);
		g=mix(snow*(.73+.16*mid+.29*c.r),ice,blue);
		n=mix(n,vec2(wind-.53,mid-.5)*.24,.72);
		n=mix(n,n*.31,blue);
		wet=blue*.94;
		if(variant==1 || variant==3){
			float ring=length(p)-(variant==1?4.7:8.1);
			vec2 local=abs(p);
			if(variant==3)local=abs(vec2(local.x-local.y,local.x+local.y)*.7071);
			float ray=min(local.x,local.y);
			float branch=abs(local.x-local.y);
			float ray_tip=min(ray,branch*.7071);
			float mark=max(stripe(ray_tip,.07),stripe(abs(ray_tip-.81)+abs(ring+1.6)-.74,.043));
			glow+=vec3(.03,.16,.37)*mark*(1.-smoothstep(-.26,.01,ring));
			glow+=vec3(.051,.35,.72)*(stripe(ring,.039)+stripe(ring-.32,.026))*(.49+.41*mid);
		}
	}else if(forest){
		float canopy=smoothstep(-.14,.185,f);
		g*=mix(vec3(.56,.59,.72),vec3(1.14,1.09,.97),canopy);
		if(variant==2 || (zone==4 && variant==3) || zone==6 || zone==7){
			float brook=abs(p.y+.21*p.x-cos(p.x*.45+phase)*1.6-5.);
			wet=1.-smoothstep(.69,1.51,brook+f*2.85);
		}
		if(zone==8){
			float ring=abs(length(p)-6.-v);
			float rim=stripe(ring-.27,.022)+stripe(ring,.039);
			float wear=smoothstep(-.28,.03,f);
			g=mix(g,c,wear*stripe(ring,.82));
			glow+=vec3(.036,.4,.455)*wear*rim;
		}
	}else if(hall){
		vec3 gold=vec3(.74,.449,.16);
		float edge=stripe(d-1.83,.054);
		if(zone==3){
			float rug=1.-smoothstep(1.31,1.36,d);
			float embroidery=stripe(d-1.19,.031)+stripe(d-1.03,.026);
			float motif=abs(fract((abs(p.y)+abs(p.x))*.85)-.5);
			embroidery+=stripe(d+motif*.43-1.02,.024);
			vec3 brocade=mix(vec3(.36,.028,.022),vec3(.128,.052,.28),v*.29);
			g=mix(g,brocade*(.81+mid*.46),rug);
			edge+=embroidery*rug;
			n*=1.-rug*.81;
		}
		edge=clamp(edge,0.,1.);
		g=mix(g,gold,edge);
		metal=.42*edge;
		vec2 center=p;
		if(variant==1){center.x=abs(center.x)-7.9;}
		if(variant==2){center.y=abs(center.y)-8.;}
		if(variant==3){center=abs(p)-vec2(7.5,8.);}
		float r=length(center);
		float radius=zone==3?4.25:3.14;
		vec3 mosaic=texture(rose,center/(radius*2.)+.5).rgb;
		g=mix(g,mosaic,1.-smoothstep(radius-.13,radius,r));
		g=mix(g,gold,stripe(r-radius,.071)+stripe(r-radius-.22,.026));
		g*=mix(.48,1.09,smoothstep(-.24,.13,f));
	}else{
		g*=mix(.27,.96,smoothstep(-.135,.19,f));
		wet=smoothstep(.031,.158,f+(variant==2?.115:0.))*(1.-blend);
	}
	float outer=smoothstep(-.15,1.94,w);
	if(forest || zone==1){
		wet=max(wet,outer);
		if(wet>.015){
			vec2 wave=texture(path_n,p*.43+TIME*vec2(.087,.043)).rg-texture(path_n,p*.65+TIME*vec2(-.04,.049)).rg;
			n=mix(n,wave*.6,wet);
			g=mix(g,vec3(.038,.145,.16)+g*.19,wet);
			glow+=smoothstep(.31,.67,wave.x)*vec3(.28,.48,.54)*wet;
		}
	}
	float shadow=1.-.56*smoothstep(-.73,.31,w);
	ALBEDO=g*mood*shadow*(OUTPUT_IS_SRGB?.76:1.)*(1.-.66*smoothstep(.4,6.,w));
	EMISSION=glow;
	NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(n.x,0.,-n.y)*1.38);
	SPECULAR=.26+wet*.28;
	ROUGHNESS=.88-wet*.69-metal;
	METALLIC=metal;
}
