shader_type spatial;
render_mode cull_back;

uniform int craft24=0;
uniform sampler2D plot : filter_linear, repeat_disable;
uniform sampler2D field : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D flags : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color;
uniform vec3 dust : source_color;
uniform float room;
uniform int work_floor = 0;
uniform int climate;
uniform bool boardwalk;
uniform int street = -1;
uniform int district = -1;
uniform bool statue_walk34 = false;
uniform bool fort_court34 = false;
uniform bool orchard_floor34 = true;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}

void fragment() {
	vec2 st = world*(boardwalk?vec2(.262,.416):vec2(.328));
	vec3 ground = texture(field,world*.126).rgb;
	vec3 tile = texture(flags,st).rgb;
	vec2 rough = texture(bumps,st).rg - .5;
	vec2 layout = texture(plot, UV+rough*.014).rg;
	if (craft24>1 && room<.5) {
		vec2 h=vec2(.0047,0.);
		vec2 uv=UV+rough*.006;
		layout=(layout*2.+texture(plot,uv+h).rg+texture(plot,uv-h).rg+
		        texture(plot,uv+h.yx).rg+texture(plot,uv-h.yx).rg)/6.;
	}
	float road = max(room,smoothstep(.22,.77,layout.r + (ground.r-.4)*.36));
	vec3 yard = (ground*1.237 + .163) * tint;
	vec3 stones = (tile*1.269 + .076) * dust;
	if (climate == 1) {
		// Blue-white powder, with a colder wind-polished stone road.
		yard = vec3(.51,.66,.82)*(.91 + .25*rough.y + .21*ground.b);
		stones = (tile.b*.93 + .22)*vec3(.69,.78,.9);
	} else if (climate == 2) {
		// Let fissures glow only in exposed patches outside buildings.
		float fissure = 1.-smoothstep(.0,.022,abs(ground.g-.326+rough.y*.045));
		float heat=.81+.228*sin(TIME*1.328+world.x*.81+world.y*.53);
		EMISSION = vec3(.91,.116,.017)*fissure*(1.-road)*heat;
		yard = vec3(.42,.29,.26)*(.33 + ground.g);
	} else if (climate == 3) {
		yard = vec3(.21,.26,.33)*(.42 + ground.b);
	} else if (climate == 4) {
		yard = vec3(.39,.399,.52)*(.5 + ground.g);
	}
	// Worn kerb stones and seams are evaluated from the same road mask.
	// Keep contact shade and edge wear independent of sun angle.
	float edge = 4.*road*(1.-road);
	float wear = mix(.72,1.23,tile.g);
	vec3 c = mix(yard,stones,road);
	if (boardwalk) {
		float seam=abs(fract(st.y*5.)-.5);
		c*=1.-road*.172*smoothstep(.439,.498,seam);
	}
	if(craft24>1 && !boardwalk){
		vec2 blocks=world*vec2(1.69,2.52)+rough*.055;
		blocks.x+=floor(blocks.y)*.5;
		float grain=fract(52.982*fract(dot(floor(blocks),vec2(.06711056,.00583715))));
		vec2 f=fract(blocks)-.5;
		vec2 bevel=max(abs(f)-vec2(.391,.317),vec2(.0));
		float rim=length(bevel*vec2(1.58,1.));
		float seam=smoothstep(.097,.176,rim);
		c*=1.+road*(.28*grain-.05-seam*.51);
		rough+=bevel*sign(f)*road*1.26;
		if(craft24==3)rough+=.28*(texture(bumps,world*.82).xy-.5);
	}
	c*=1.-edge*.196*wear;
	// Moulded channels in the waterfront towns. Deck planks bridge
	// the tidal basins and paved approaches remain dry at every door.
	if (street==6) {
		vec2 ripple=texture(bumps,world*.369+TIME*vec2(.038,.059)).rg-.5;
		float river=abs(world.x)+.237*rough.y;
		float basin=1.-smoothstep(4.13,5.16,river);
		if (district==24) basin=1.-smoothstep(2.46,3.0,abs(length(world)-6.17+ground.b));
		if (district==14) basin=1.-smoothstep(.88,1.2,abs(abs(world.y)-5.37));
		if (district==21) basin=smoothstep(1.9,3.4,abs(world.x+.91*sin(world.y*.98)));
		float wet=basin*(1.-smoothstep(.1,.54,road))*(1.-smoothstep(.12,.42,layout.g));
		float glint=sin(world.y*9.+TIME*1.82+ripple.y*11.)*.5+.5;
		vec3 pool=mix(vec3(.018,.211,.287),vec3(.116,.491,.529),glint*.44+ground.b*.68);
		pool+=vec3(.347,.529,.556)*smoothstep(.127,.217,ripple.x+.092*glint);
		c=mix(c,pool,wet);
		rough=mix(rough,ripple*1.86,wet);
		EMISSION=pool*.18*wet;
	} else if (street==7 && abs(world.y)>4.4) {
		// Sleepers and steel rails set flush with the ground.
		float w=abs(world.x);
		float iron=1.-smoothstep(.045,.091,abs(w-.55));
		float sleeper=(1.-smoothstep(.728,.856,w))*(1.-smoothstep(.143,.191,abs(fract(world.y*1.522)-.5)));
		c=mix(c,vec3(.248,.133,.074)*(.82+ground.x),sleeper);
		c=mix(c,vec3(.548,.612,.677)*(.76+rough.x),iron);
	} else if (street==1 || street==4) {
		float lane=1.-smoothstep(.12,.24,abs(road-.552));
		c=mix(c,street==1?vec3(.626,.419,.174):vec3(.328,.419,.439),lane*.61);
	} else if (street==5 || street==2) {
		// Exposed soil on the drovers' trails and in the orchard.
		c=mix(c,vec3(.512,.346,.175)*(.469+ground.g),road*.58);
	}
	// The street atlas remains the source of truth for all approaches.
	// Dust ripples and carriage ruts continue across Frontier intersections.
	if (district==7) {
		float wave=world.y*12.+world.x*2.4+2.*sin(world.x*1.43+world.y*.97)+rough.x*1.7;
		float dunes=.777+.061*sin(wave)+ground.r*.324;
		float trail=abs(abs(world.x+.36*sin(world.y*.48))-.598);
		float rut=(1.-smoothstep(.046,.122,trail))*road;
		vec3 sand=vec3(.891,.582,.279)*dunes;
		c=mix(sand,c,.42*road)*(1.-.31*rut-.12*edge);
		rough=rough*.39+vec2(.032,.119)*cos(wave)*(1.-road);
	} else if (district==15) {
		// Cool root veins break through layers of charcoal-coloured needles.
		float root=1.-smoothstep(.0,.067,abs(ground.r-.296+rough.x*.127));
		vec3 duff=vec3(.098,.084,.173)*(.58+ground.g*1.47);
		duff+=vec3(.133,.064,.203)*root;
		c=mix(duff,(tile.r+.34)*vec3(.357,.339,.491),road);
		EMISSION=vec3(.081,.013,.169)*root*(1.-road);
	} else if (district==35 && statue_walk34 && craft24>0 && room<.5) {
		// A limestone walk with a dark porphyry border. A pair of bronze
		// rings ties the radial lanes together at the foot of the statues.
		vec2 slab=world*vec2(.72,1.16)+rough*.028;
		slab.x+=.5*mod(floor(slab.y),2.);
		vec2 gap=abs(fract(slab)-.5);
		float line=smoothstep(.447,.498,max(gap.x,gap.y));
		float vein=1.-smoothstep(.0,.034,abs(tile.g-ground.r-.115));
		float rim=abs(length(world)-5.54);
		float bronze=1.-smoothstep(.045,.087,abs(rim-.255));
		float porphyry=max(1.-smoothstep(.235,.28,rim),smoothstep(.77,.99,edge));
		vec3 walk=vec3(.72,.596,.426)*(.628+.52*tile.r-.123*vein);
		vec3 bed=vec3(.223,.249,.23)*(.51+ground.g+.19*rough.x);
		c=mix(mix(bed,walk,road),vec3(.265,.093,.078)*(.55+tile.b),porphyry);
		c=mix(c*(1.-.416*line),vec3(.70,.409,.13)*(.7+tile.r),bronze);
		rough*=1.-.56*bronze;
	} else if (district==33 || district==35 || district==18) {
		// Enamelled diamond tiles separated by a double brass joint.
		vec2 lattice=abs(fract(vec2(world.x-world.y,world.x+world.y)*.483)-.5);
		float joint=abs(max(lattice.x,lattice.y)-.437);
		vec3 glaze=district==33?vec3(.13,.445,.341):(district==35?vec3(.86,.74,.59):vec3(.42,.193,.302));
		vec3 inlay=mix(glaze,vec3(.778,.564,.311),1.-smoothstep(.009,.032,joint));
		c=mix(c,inlay*(.578+tile.x),.711*road);
	} else if (district==34 && fort_court34 && craft24>0 && room<.5) {
		// Dark basalt under the wall. Damp mortar spreads through the joints
		// at the base of the stalls, stopping short of the worn carriageway.
		vec2 course=world*vec2(.91,1.46)+rough*.056;
		course.x+=.5*mod(floor(course.y),2.);
		vec2 gap=abs(fract(course)-.5);
		float seam34=smoothstep(.423,.497,max(gap.x,gap.y));
		float seep=smoothstep(.16,.52,ground.g+.28*layout.g+.12*rough.x);
		float moss=seep*(.33+.54*seam34+.13*edge);
		vec3 basalt=vec3(.19,.21,.235)*(.62+.88*ground.r+.27*tile.b);
		vec3 lichen=mix(vec3(.054,.09,.046),vec3(.23,.29,.097),ground.g);
		vec3 apron=mix(basalt*(1.-.51*seam34),lichen,moss);
		c=mix(c,apron,.81*(1.-road));
		c=mix(c,c*vec3(.72,.82,.87),edge*(1.-moss));
		rough*=1.-.37*seam34*(1.-road);
	} else if (district==32 && orchard_floor34 && craft24>0 && room<.5) {
		float soil_line=dot(world,vec2(.71,.43))+1.32*ground.r;
		float relief=.51*ground.r+.28*ground.g+.21*tile.g;
		float moss=smoothstep(.24,.63,relief+.055*sin(soil_line));
		float contact=smoothstep(.05,.44,layout.g);
		float chips=smoothstep(.26,.65,tile.r*.61+ground.b*.39);
		vec3 leaf_litter=mix(vec3(.171,.108,.063),vec3(.311,.213,.114),chips);
		vec3 low_growth=mix(vec3(.138,.191,.072),vec3(.255,.337,.121),relief);
		vec3 terrain=mix(leaf_litter,low_growth,moss*(1.-.54*contact));
		c=mix(c,terrain*(.87+.28*ground.g),.90*(1.-road));
		float border=.44*edge*contact;
		c=mix(c,leaf_litter,border);
		rough+=vec2(.067,-.071)*(moss-.45)*(1.-road);
	} else if (district==4 || district==5 || district==32) {
		float sun=sin(world.x*.817+world.y*.439+2.*ground.b);
		c=mix(c,vec3(.202,.384,.081)*(.847+ground.g+.296*sun),.72*(1.-road));
	} else if (district==11 || district==25) {
		float drift=sin(world.y*4.27+ground.r*4.+sin(world.x*2.96));
		c+=vec3(.105,.12,.099)*smoothstep(.1,.96,drift)*(1.-road);
	}
	// Handcart tracks connect the entrance and counter. Reuse the sampled
	// ground, normals and furniture shadows. No overlays or extra textures.
	if (craft24>1 && work_floor!=0) {
		vec2 p=world+rough*.081;
		float track=1.-smoothstep(.094,.426,abs(abs(p.x+.07*p.y)-.63));
		float foot=1.-smoothstep(.49,2.02,abs(p.x)+.59*ground.g);
		float wall=smoothstep(4.48,6.84,max(abs(p.x)-1.26,abs(p.y)));
		float grit=clamp(.34+.86*ground.r+.69*rough.g,0.,1.);
		float traffic=(.74*track+.26*foot)*(1.-smoothstep(2.07,3.,-p.y));
		if (work_floor==1) {
			// Coal moved from the western pile to the anvil. Wet scale
			// accumulates under the lip of the cooling bath to the east.
			float soot=length((p-vec2(-2.38,-1.17))*vec2(.367,.619)+vec2(0.,.326*(p.x+2.38)));
			float splash=length((p-vec2(4.47,.88))*vec2(.68,.47));
			c*=.88-.59*(1.-smoothstep(.48,1.62,soot-grit*.37));
			c=mix(c,c*vec3(.34,.54,.61),1.-smoothstep(.63,1.43,splash-grit*.6));
			c*=1.-.32*grit*traffic;
		} else if (work_floor==2) {
			float damp=smoothstep(.33,1.05,.74*wall+layout.g+.59*grit);
			c*=mix(vec3(.89,.883,.951),vec3(.26,.447,.38),damp);
			c+=.048*traffic*grit;
		} else if (work_floor==3 || work_floor==7) {
			c*=.91-.28*wall-.14*layout.g+.18*traffic*grit;
		} else if (work_floor==4) {
			c*=mix(vec3(.96,.89,.82),vec3(.61,.53,.46),wall*grit);
		} else {
			// Stone around the runner is worn to the local border colour.
			float lane=abs(abs(p.x)-1.68);
			float trim=1.-smoothstep(.018,.065,abs(lane-.16));
			c=mix(c,c*vec3(.98,.71,.32),trim*.89);
			c*=.88-.19*wall+.13*grit;
		}
		rough*=1.-.39*traffic;
	}
	// Preserve cold highlights without bleaching ice and the glazed squares.
	float peak=max(c.r,max(c.g,c.b));
	float surplus=max(peak-.48,0.);
	c*=1.-(surplus-surplus/(1.+surplus*1.88))/max(peak,.001);
	ALBEDO = c*(1.-.536*layout.g);
	AO=1.-.436*layout.g;
	ROUGHNESS = .946-road*(.147+tile.r*.161);
	NORMAL_MAP = vec3(.5+rough,1.);
	NORMAL_MAP_DEPTH = .71;
}
