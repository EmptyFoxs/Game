shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
// All spatial signals, including the course of the river, use world metres.
// Local coordinates are confined to the fading settlement and contact masks.
uniform sampler2D wild_grass : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D old_leaves : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D dry_soil : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D courtyard : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D ridges : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D blades : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D contact : repeat_disable, filter_linear;
uniform bool town;
uniform int links34=0;
uniform int trail_ends61=0;
uniform int province34=-1;
uniform highp vec4 edges34;
float bend34(float u, float edge) {
    float v=smoothstep(town ? 13. : 2.,24.,abs(u));
    return edge*v+sin(v*6.2831853)*(town ? .33 : .81);
}
float path34(vec2 pos) {
    float d=99.;
    if ((links34 & (pos.x>=0. ? 1 : 2))!=0)
        d=abs(pos.y-bend34(pos.x,pos.x>=0. ? edges34.x : edges34.y));
    if ((links34 & (pos.y>=0. ? 4 : 8))!=0)
        d=min(d,abs(pos.x-bend34(pos.y,pos.y>=0. ? edges34.z : edges34.w)));
    if (links34!=0) d=min(d,length(pos));
    if (town) d=min(d,min(min(abs(pos.x),abs(pos.y))+6.*smoothstep(12.,20.,length(pos)),length(pos)-5.8));
    return d;
}
uniform bool geological;
uniform vec2 wash_center;
uniform int craft24=0;
uniform bool drift34=true;
uniform bool hinter34=true;
uniform bool coppice34=true;
uniform bool seedbed34=true;
uniform bool hollow34=true;
uniform bool verge_litter34=true;
uniform float road_cover = 1.;
uniform float rainfall = 0.;
varying float beach;
varying vec4 geology;
varying vec3 terrain;

varying vec2 world;
varying vec2 local;
void vertex(){
    world = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    local = VERTEX.xz;
    beach = -VERTEX.y;
    geology = geological ? CUSTOM0 : vec4(0.);
    terrain = vec3(NORMAL.xz, VERTEX.y);
}
void fragment(){
    highp vec2 p = world;
    vec2 s = mat2(vec2(.179,.067),vec2(-.067,.179))*p;
    vec2 v = mat2(vec2(.257,-.049),vec2(.049,.257))*p;
    float broad = texture(grain,p*.025).r;
    float mid = texture(grain,s*.72).r;
    float grit = texture(grain,p*.46).r;
    float wear = broad*.53+mid*.34+grit*.13-.5;
    // Keep interpolation continuous when a vertex is shared with another chunk.
    vec4 measures = clamp(vec4(UV, UV2) + wear*.79,0.,1.);
    float salt = measures.z;
    float paved = smoothstep(.16,.98,measures.x);
    float dune = smoothstep(.04,.96,geology.x);
    float gorge = smoothstep(.04,.96,geology.y);
    float arid = min(1.,dune+gorge);
    float lava = smoothstep(.14,.86,measures.y)*(1.-arid);
    float snow = smoothstep(.13,.96,COLOR.a+wear*.78);
    float earth = smoothstep(.15,.83,measures.w);
    float stone = max(paved,lava);
    vec3 grass = texture(wild_grass,s).rgb;
    vec3 leaves = texture(old_leaves,v).rgb;
    vec3 soil = texture(dry_soil,s*.79).rgb;
    vec3 slate = texture(rock,v*.81).rgb;
    vec3 tile = texture(courtyard,p*.26).rgb;
    float peat = smoothstep(-.072,.22,wear+(mid-.44)*.17);
    vec3 lawn = mix(grass,leaves,earth*.81);
    lawn = mix(lawn,soil,peat*(.51+.27*earth));
    vec3 rubble = mix(slate,tile,smoothstep(.15,.83,paved+wear*1.6));
    vec3 bed = mix(lawn,rubble,stone)*COLOR.rgb;
    bed *= (.75 + .38 * mid + .33 * smoothstep(.13,.8,broad));
    vec2 n = mix(texture(blades,s).rg,texture(ridges,v).rg,stone)-.5;

    float radius = length(local);
    float settlement = town ? 1.-smoothstep(15.,22.8,radius+wear*3.) : 0.;
    float road = 0.;
    float tread34 = 0.;
    float field34 = 1.;
    if(craft24>0 && (town || links34!=0)) {
        float d=path34(local);
        field34=smoothstep(1.54,2.56,d);
        float fray=.78*wear+.23*(grit-.5);
        float lane=1.-smoothstep(.83,1.49,d+fray);
        float verge=smoothstep(.99,1.52,d+fray)*(1.-smoothstep(1.6,3.44,d+fray));
        float rut=1.-smoothstep(.032,.155,abs(d-.61+.14*wear));
        tread34=rut;
        float yard=town ? 1.-smoothstep(7.,15.,radius) : 0.;
        float crush=smoothstep(.34,.71,mid+.17*wear);
        vec3 dust=mix(soil*vec3(1.37,1.12,.86),slate*.92,stone*.33+crush*.13);
        dust=mix(dust,tile*1.04,yard*.71);
        dust*=1.-rut*.31*(1.-yard);
        bed*=1.-.14*verge*(1.-arid);
        road=lane*mix(1.,road_cover,yard);
        bed=mix(bed,dust,road);
        n*=1.-road*.41;
        // Keep the last two metres shared. Adjacent cells can belong to
        // different districts, even when this lane links both towns.
        float blend34=1.-smoothstep(20.,23.9,max(abs(local.x),abs(local.y)));
        float shoulder34=blend34*(1.-yard)*(1.-smoothstep(2.9,5.,d+fray));
        float print34=shoulder34*road;
        if (province34==2) {
            float chips=smoothstep(.66,.79,grit+.23*mid);
            bed=mix(bed,slate*vec3(1.17,1.15,1.12),.54*shoulder34*chips);
            bed*=1.-.19*print34;
        } else if (province34==3) {
            vec2 wall=p*vec2(1.41,2.97);
            wall.x+=.5*mod(floor(wall.y),2.);
            vec2 brick=abs(fract(wall+.045*wear)-.5);
            float joints=smoothstep(.412,.49,max(brick.x,brick.y));
            float broken=smoothstep(.29,.67,grit*.37+.72*mid+.19*wear);
            bed=mix(bed,mix(soil*vec3(1.47,.91,.72),tile,.38)*(1.-joints*.48),
                print34*broken*.92);
        } else if (province34==5) {
            float moss34=smoothstep(.38,.59,mid+.23*wear+.12*grit);
            bed=mix(bed,grass*vec3(.76,1.04,.53),moss34*shoulder34*(.89-.79*road));
            bed*=1.-.16*shoulder34;
        } else if (province34==6) {
            float clay34=smoothstep(.47,.69,mid+.16*grit);
            bed=mix(bed,soil*vec3(1.02,.72,.62),shoulder34*(.2+.6*clay34));
            n*=1.-print34*.41*clay34;
        } else if (province34==8) {
            float trail34=(1.-smoothstep(.47,.96,d+.29*fray));
            bed=mix(bed,leaves*vec3(.78,.93,.79),.77*shoulder34*(1.-trail34));
        } else if (province34==9) {
            // Split and darken the damp ends of each timber. Keep holes
            // between the slats visible without using alpha or more tiles.
            float grain34=abs(local.y)>abs(local.x)?p.y:p.x;
            float slat34=grain34*3.13+.034*grit;
            float cut34=smoothstep(.401,.493,abs(fract(slat34)-.5));
            float salt34=smoothstep(.52,.74,mid+.21*grit+.28*wear);
            vec3 plank34=soil*vec3(1.05,1.09,1.07)*(.94+.17*sin(floor(slat34)*8.4));
            plank34*=1.-.57*cut34-.18*smoothstep(.69,.99,d);
            bed=mix(bed,plank34,shoulder34*(1.-smoothstep(.9,1.13,d+.09*wear)));
            bed=mix(bed,vec3(.71,.73,.61),salt34*verge*blend34*.59);
        } else if(province34>=11 && province34!=15){
            // A continuous centre line comes from the same curve as the
            // grass exclusion. Fade local materials before crossing a seam.
            float along34=abs(local.y)>abs(local.x)?p.y:p.x;
            float nick34=grit*.16+wear*.23;
            float worn34=smoothstep(.28,.69,mid+wear);
            float trim34=shoulder34*(1.-smoothstep(1.04,1.45,d+fray*.47));
            if(province34==11 || province34==25){
                // Staggered boot marks break the snow cap beside the sled.
                float boot34=length(vec2((d-.29+wear*.13)*7.1,(fract(along34*1.37)-.5)*2.36));
                tread34=max(tread34,(1.-smoothstep(.58,.91,boot34))*shoulder34);
                bed=mix(bed,slate*vec3(.54,.87,1.04),print34*(province34==25?.81:.34));
            } else if(province34==12){
                float iron34=(1.-smoothstep(.044,.092,abs(d-.60)));
                float sleeper34=1.-smoothstep(.104,.174,abs(fract(along34*1.57)-.5));
                vec3 rail34=mix(soil*vec3(1.14,.84,.65),soil*vec3(.68,.44,.35),sleeper34);
                rail34=mix(rail34,vec3(.39,.36,.32)+slate*.4,iron34);
                bed=mix(bed,rail34,trim34*(1.-smoothstep(.83,.98,d)));
            } else if(province34==13 || province34==18){
                vec3 chalk34=mix(slate,vec3(.68,.63,.52),.22+.23*worn34);
                bed=mix(bed,chalk34,trim34*(province34==13?.63:.37));
                bed=mix(bed,leaves*.86,blend34*verge*.33);
            } else if(province34==14 || province34==16 || province34==20 || province34==33 || province34==35){
                float radial34=province34==20?radius:along34;
                float seam34=abs(fract(radial34*(province34==33?1.83:1.17)+nick34*.35)-.5);
                float joints34=smoothstep(.425,.493,seam34);
                vec3 colour34=province34==16?vec3(.84,.69,.99):province34==33?vec3(.58,.88,.79):vec3(1.14,1.08,1.01);
                vec3 paving34=mix(slate,tile,.55+worn34*.21)*colour34;
                paving34*=1.-.53*joints34;
                if(province34==20)paving34=mix(paving34,vec3(.16,.21,.084),joints34*worn34);
                if(province34==35)paving34*=1.-.53*rut;
                bed=mix(bed,paving34,trim34*.95);
                n+=trim34*joints34*sign(fract(radial34)-.5)*.15;
            } else if(province34==17 || province34==27 || province34==34){
                float tear34=abs(d-.43+wear*.55+grit*.069);
                vec3 gravel34=mix(slate,soil,worn34*.6);
                if(province34==34)gravel34*=.43+.57*smoothstep(.012,.087,tear34);
                bed=mix(bed,gravel34,trim34*.81);
            } else if(province34==19 || province34==26 || province34==30){
                bed=mix(bed,slate*vec3(.68,.53,.45),trim34*.81);
                bed=mix(bed,vec3(.21,.192,.186),worn34*print34*.34);
            } else if(province34==21 || province34==22 || province34==23){
                vec3 shore34=province34==22?vec3(.61,.94,.78):province34==23?vec3(.73,.89,1.12):vec3(1.13,.93,.72);
                bed=mix(bed,mix(slate,soil,.65)*shore34,trim34*.8);
                if(province34==23)bed+=vec3(.082,.099,.108)*trim34*smoothstep(.77,.91,grit);
            } else if(province34==24){
                float gap34=smoothstep(.413,.488,abs(fract(along34*2.68+.061*grit)-.5));
                bed=mix(bed,soil*vec3(1.01,.84,.63)*(1.-.68*gap34),trim34);
            } else if(province34==28 || province34==31){
                bed=mix(bed,soil*vec3(1.4,1.13,.79),print34*.79);
                bed=mix(bed,grass*.84,verge*blend34*worn34);
            } else if(province34==29 || province34==32){
                float ridges34=smoothstep(.68,.92,sin(along34*8.7+wear*4.+d*d*2.55));
                bed=mix(bed,leaves*vec3(.84,.91,.56),verge*blend34*.73);
                if(province34==32)bed=mix(bed,soil*vec3(.68,.55,.39),ridges34*trim34*.78);
            }
        }
    } else if (province34==8 && links34!=0) {
        // Retro has no edge batches. Expose the same winding through-path
        // from the samples already in use without enabling advanced shading.
        float d=path34(local);
        float edge=0.;
        if((trail_ends61 & (local.x>=0.?1:2))!=0) edge=abs(local.x);
        if((trail_ends61 & (local.y>=0.?4:8))!=0) edge=max(edge,abs(local.y));
        float fade=1.-smoothstep(18.,23.89,edge);
        road=(1.-smoothstep(.65,1.46,d+.53*wear))*fade;
        if(town) road=max(road,1.-smoothstep(8.15,15.2,radius+wear*3.7))*road_cover;
        // Needle litter under the bushes, with moss showing through in
        // breaks. Keep it legible beyond the short Retro grass draw range.
        float bank=(1.-smoothstep(1.74,4.79,d+1.95*wear))*fade*(1.-settlement);
        float moss=smoothstep(.36,.64,mid+.31*wear+.24*(grit-.5));
        vec3 duff=mix(leaves*vec3(.87,.74,.52),grass*vec3(.62,.91,.51),moss);
        bed=mix(bed,duff,.81*bank*(1.-stone));
        bed=mix(bed,soil*vec3(1.34,1.13,.89),road);
        n*=1.-road*.41;
    } else if (town) {
        float axis = min(abs(local.x),abs(local.y));
        float fray = wear*2.7 + .25*(grit-.5);
        float lane = 1.-smoothstep(1.46,2.77,axis+fray);
        float yard = 1.-smoothstep(8.15,15.2,radius+fray*1.37);
        road = max(yard,lane*(1.-smoothstep(19.2,23.89,radius))) * road_cover;
        float cart = 1.-smoothstep(.028,.158,abs(axis-1.11+.18*wear));
        vec3 dust = mix(soil,tile, (.10+.6*stone)*smoothstep(.21,.76,broad+mid*.26));
        bed = mix(bed,dust*vec3(1.42,1.19,.97)*(1.-cart*.28),road);
    }
    // A broad slope in the light field sits under the finer material normals.
    // These samples and the shadow from the clouds share the same noise map.
    vec2 shoulder=vec2(texture(grain,p*.025+vec2(.032,0.)).r,
                       texture(grain,p*.025+vec2(0.,.032)).r)-broad;
    float clouds=texture(grain,p*.0074-vec2(.0038,.0013)*TIME).r;
    float sunbreak=smoothstep(.22,.62,clouds+.116*(mid-.5));
    float ground=(1.-road)*(1.-stone);
    n+=shoulder*mix(.24,.74,ground);
    vec3 grass_hue=mix(vec3(.65,.86,.89),vec3(1.34,1.13,.77),smoothstep(.26,.69,broad+.114*grit));
    bed*=mix(vec3(1.),grass_hue,ground*.82);
    vec3 glow = vec3(0.);
    float rough = .87;
    float darkwood=smoothstep(.02,.97,geology.w);
    if(darkwood>.001){
        float roots=abs(.35*mid+.37*broad+.28*grit-.454);
        float moss=1.-smoothstep(.015,.129,roots);
        vec3 humus=leaves*vec3(.31,.29,.384)+slate*vec3(.083,.123,.172);
        vec3 fungi=vec3(.048,.082,.105)*smoothstep(.49,.71,grit);
        vec3 forest=mix(humus*.7,humus*vec3(.92,1.53,1.71)+fungi,moss);
        bed=mix(bed,forest,darkwood*(1.-road*.62));
        glow+=vec3(.021,.057,.123)*darkwood*moss*smoothstep(.61,.72,grit)*(1.-road);
    }
    if (lava>.005) {
        // Exposed veins of incandescent basalt, broken up by cooled clinker.
        float seam = abs(broad*.53+mid*.39+grit*.08-.517);
        float split = 1.-smoothstep(.002,.021,seam);
        float crust=1.-smoothstep(.027,.073,seam);
        vec3 fire=vec3(1.,.092,.007)*(.83*split+.217*crust)+vec3(1.,.49,.018)*split*split;
        float pulse=.78+.20*sin(TIME*1.48+p.x*.62+mid*4.86);
        n+=vec2(split-.36*crust,crust*.38)*lava*.39;
        bed = mix(bed,slate*vec3(.69,.61,.72),lava*(1.-road));
        glow += fire*pulse*lava*(1.-road)*smoothstep(.17,.61,grit);
    }
    // A stony, walkable stream. The banks flare out into tarns in the marsh.
    float river = 9.2+sin(p.x*.074)*8.6+sin(p.x*.271)*1.20+sin(p.x*.015)*17.;
    float across=mod(p.y-river+42.,84.)-42.;
    float channel=abs(across);
    float width = 1.91+sin(.185*p.x)*.58+wear*4.63+salt*2.16;
    float lagoon = smoothstep(.02,.23,wear+.015)*smoothstep(.28,.92,salt);
    float cover = max(1.-smoothstep(width-.49,width+.32,channel),lagoon);
    float wet = cover*(1.-arid)*(1.-settlement)*(1.-road)*(1.-lava)*(1.-paved);
    vec3 film = vec3(.04,.105,.118);
    float shore_mask=(1.-arid)*(1.-settlement)*(1.-road)*(1.-lava)*(1.-paved)*(1.-snow);
    float strand=1.-smoothstep(.04,1.25,abs(channel-width-.37));
    bed=mix(bed,mix(slate,soil,.42)*vec3(.78,.89,.73),strand*shore_mask);
    if(wet>.003){
        // Flow follows the bend. Two counter-sliding ripples paint short
        // bright streaks on the shallows; the dark bed stays fixed below.
        vec2 flow=vec2(p.x,across)*vec2(.186,.54);
        float fast=texture(grain,flow-vec2(TIME*.154,.05*TIME)).r;
        float slow=texture(grain,flow*.59+vec2(-TIME*.078,TIME*.033)).r;
        float crest=fast*.58+slow*.42;
        vec2 pulse=vec2(fast,slow)-.5;
        float bank=smoothstep(.08,.99,channel/max(1.,width)+.48*wear);
        vec3 pool=mix(vec3(.023,.126,.184),vec3(.083,.384,.343),bank);
        pool=mix(pool,pool*vec3(.69,1.21,.66),salt);
        float caustic=1.-smoothstep(.004,.048,abs(crest-.56));
        film=pool*(.73+.54*slow)+slate*(.21+.28*bank);
        float shine=smoothstep(.628,.811,crest);
        float foam=(1.-smoothstep(.046,.36,abs(wet-.76+fast*.15)))*smoothstep(.31,.77,slow);
        glow+=(vec3(.71,.96,1.)*shine+vec3(.22,.36,.33)*foam+vec3(.026,.101,.084)*caustic)*wet*(1.-snow);
        film=mix(film,film*vec3(.36,.33,.64),darkwood);
        bed=mix(bed,film,wet);
        n=mix(n,pulse*.29,wet);
        rough=mix(rough,.28,wet);
    }
    if (snow>.002) {
        float fault = 1.-smoothstep(.003,.022,abs(wear+.009));
        float shelf = max(wet,smoothstep(.03,.24,wear+.04*cos(p.x*1.38+p.y*.47)));
        float drift = texture(grain,vec2(p.x*.044+p.y*.112,p.y*.368+p.x*.094)+wear*.73).r;
        vec3 powder = mix(vec3(.45,.58,.72),vec3(.85,.91,.98),.43*grit+.57*drift);
        vec3 ice = mix(vec3(.037,.135,.21),vec3(.143,.359,.441),mid)+slate*.108;
        // Even on the packed paths, banks of snow survive away from cart tracks.
        float tracks = craft24>0 ? tread34 : 1.-smoothstep(.06,.32,abs(min(abs(local.x),abs(local.y))-1.11+.17*wear));
        float cap = snow*(1.-(.34+tracks*.40)*road);
        bed = mix(bed, mix(powder*(.76+.26*mid),ice,shelf),cap);
        glow += vec3(.076,.226,.312)*fault*cap*shelf;
        n = mix(n,vec2(drift-.5,mid-.5)*.11,cap);
        rough = mix(rough,.8-shelf*.52,cap);
    }
    // Ground relief is part of the shared triangle mesh, including rock
    // ledges. Use its actual elevation to carry bedding across hillsides.
    float slope = length(terrain.xy);
    float exposure = smoothstep(.08,.5,slope + .114*wear);
    float talus = exposure*geology.z*(1.-wet)*(1.-snow)*(1.-lava);
    bed=mix(bed,slate*COLOR.rgb*vec3(1.1,1.04,1.),.77*talus);
    float worn=1.-(.56+.19*tread34)*road;
    if(dune>.001){
        // Ripples perpendicular to the prevailing wind. Crests reflect
        // ochre sunlight. The shaded slip face collects a cooler red dust.
        float ridge=p.x*9.2+p.y*16.61+sin(p.x*1.82-p.y*1.16)*1.42+mid*5.;
        float ripple=sin(ridge)+.36*sin(2.*ridge+.61);
        float crest=smoothstep(1.5,3.68,terrain.z+.39*wear);
        float lee=clamp(.43+dot(terrain.xy,vec2(.78,1.39)),0.,1.);
        vec3 sand=mix(vec3(.94,.601,.263),vec3(.58,.264,.118),lee);
        sand=mix(sand,vec3(1.,.778,.437),.44*crest);
        float fleck=texture(dry_soil,p*.64).r;
        sand*=.688+mid*.168+.19*wear+.071*grit+.036*ripple+.149*fleck;
        // Windblown sediment softens the shoulders but not the ruts.
        if (craft24>0) {
            sand*=1.-road*(.07+.15*tread34);
            sand=mix(sand,sand*vec3(.91,.77,.67),.31*road*smoothstep(.34,.72,fleck));
        }
        bed=mix(bed,sand,dune*worn);
        n=mix(n,vec2(.049,.078)*cos(ridge)+vec2(soil.r-.32,grit-.54)*.134,dune);
        rough=.97;
    }
    if(gorge>.001){
        float level=terrain.z+.27*mid+.16*sin(p.x*.91)+.31*sin(p.x*.23+p.y*.118);
        float stratum=fract(level*.704);
        float ledge=1.-smoothstep(.023,.103,abs(stratum-.44));
        float streak=smoothstep(.48,.54,stratum)*(1.-smoothstep(.68,.97,stratum));
        vec3 clay=mix(vec3(.538,.184,.087),vec3(.84,.372,.159),smoothstep(.16,.75,mid));
        vec3 face=mix(vec3(.389,.105,.069),vec3(.773,.312,.119),.65+.26*sin(level*9.2));
        face=mix(face,vec3(.927,.536,.29),streak*.684);
        face*=1.-.44*ledge;
        vec3 stonewall=texture(rock,vec2(p.x*.238+terrain.y*.44,-terrain.z*.22+p.y*.058)).rgb;
        face*=.64+stonewall.r*1.23;
        float base=1.-smoothstep(.17,.76,terrain.z+.24*wear);
        clay=mix(clay,vec3(.966,.638,.348),base*(.57+.28*mid));
        float stones=texture(old_leaves,p*.277+wear*.126).r;
        clay*=.441+.223*mid+.09*grit+.11*wear+.39*stones;
        // Gravel and ribbons of ochre follow the physical wash. Its position
        // is measured in this province's own metres, as in Relief.channel().
        float ribbon=p.x-wash_center.x;
        float washline=p.y-wash_center.y-sin(ribbon*.076)*3.-sin(ribbon*.146)*1.4;
        float trackedge=abs(washline+.53*sin(.63*ribbon)+.74*wear);
        float sandbank=1.-smoothstep(.68,1.54,trackedge);
        float shingle=1.-smoothstep(.013,.134,abs(trackedge-1.26));
        clay=mix(clay,vec3(.927,.594,.354)*(.724+stones*.236),sandbank*.66*base);
        clay*=1.-.267*shingle*base;
        clay*=.92+.17*stones;
        face*=.855;
        float vein=abs(2.*fract(level*1.46)-1.);
        face*=.81+.22*smoothstep(.01,.21,vein);
        vec3 sandstone=mix(clay,face,exposure);
        bed=mix(bed,sandstone,gorge*worn);
        n=mix(n,(vec2(slate.r,soil.r)-.32)*.29,gorge*.77);
    }
    if (beach>.0181) {
        // The last metre is a translucent wash over sand and stone.
        // Keep the foam inside the physical waterline at -8 cm.
        float d = (beach-.018)/.062;
        float tide = sin(TIME*1.7 + p.x*.91 + p.y*.63+mid*3.1);
        float edge = d + (.097*tide+.28*(grit-.5)+.47*(mid-.5))*smoothstep(.0,.53,d);
        float bank = smoothstep(.0,.41,edge);
        float wash = smoothstep(.46,.79,edge);
        float surf = (1.-smoothstep(.01,.143,abs(edge-.654)))*smoothstep(.14,.74,grit);
        bed = mix(bed,mix(soil*vec3(1.96,1.81,1.66),slate,.34),bank*(1.-snow));
        bed = mix(bed,vec3(.044,.144,.158),wash);
        glow = mix(glow,vec3(.011,.102,.136),wash) + vec3(.32,.54,.51)*surf;
        rough = mix(rough,.31,wash);
        n = mix(n, n*.28, wash);
    }
    // Break the open flats into wind-combed drifts. Reuse material and
    // noise samples already present above. Leave wheel ruts, water and
    // streamed boundaries alone, even when two provinces share a cell edge.
    if(drift34 && craft24>0 && field34>0.){
        float inland34=1.-smoothstep(19.7,23.86,max(abs(local.x),abs(local.y)));
        float strength34=field34*inland34*(1.-wet)*(1.-.87*darkwood);
        float veins34=mid*.42+broad*.37+grit*.21+.15*n.y;
        float pool34=smoothstep(.317,.643,veins34);
        float fleck34=smoothstep(.56,.79,grit+.21*n.x);
        float chalk34=1.-smoothstep(.012,.071,abs(veins34-.512));
        if(province34==19 || province34==2 || province34==27){
            // Exposed bone, charcoal and iron. Pale crumbs collect in
            // the cracks between long, wind-scoured bands of cinders.
            vec3 oxides34=province34==19?vec3(.79,.64,.61):
                (province34==2?vec3(.94,.84,.62):vec3(.64,.68,.72));
            vec3 wash34=mix(soil*oxides34,slate*vec3(.47,.51,.59),pool34);
            wash34*=.67+.33*mid+.21*grit;
            float ridge34=abs(fract(dot(p,vec2(.22,-.714))+.49*mid+.28*grit)-.5);
            float seam34=1.-smoothstep(.017,.081,ridge34);
            vec3 grit34=vec3(.178,.152,.107)*(fleck34*chalk34);
            wash34=wash34*(1.-.28*seam34)+grit34;
            bed=mix(bed,wash34,(.34+.44*pool34)*strength34);
            n+=vec2(-.036,.118)*seam34*strength34;
        } else if(province34==26 || province34==30){
            // A cooler shelf of basalt reaches the cape. Rust coloured
            // clinker around the Citadel leaves more of the hot vein open.
            vec3 crust34=province34==26?vec3(.63,.73,.81):vec3(.91,.58,.47);
            float island34=smoothstep(.307,.683,mid+.25*wear+.076*grit)*strength34;
            bed=mix(bed,slate*crust34*(.61+.64*grit),island34*.72);
            glow*=1.-island34*(province34==26?.71:.49);
            n+=vec2(fleck34,-chalk34)*.12*island34;
        } else if(province34==0 || province34==4 || province34==14 || province34==31 || province34==33){
            vec3 leaf34=province34==31?vec3(1.01,.83,.51):
                (province34==4 || province34==33?vec3(.57,.94,.61):vec3(.74,.87,.52));
            vec3 mat34=mix(leaves*vec3(.93,.78,.51),grass*leaf34,.19+.77*pool34);
            mat34*=.82+.47*mid-.16*chalk34+.14*fleck34;
            bed=mix(bed,mat34,(.21+.53*pool34)*strength34);
        } else if(hinter34 && (province34==1 || province34==7 || province34==10 || province34==28)){
            // Broken windrows, parallel to the parched leaf fans. Dye only
            // dry ground. The canyon banks and the cart ruts stay visible.
            float dry34=strength34*(1.-smoothstep(.0,.12,beach))*(1.-settlement);
            float wave34=abs(fract(dot(p,vec2(.29,-.83))+.68*mid+.31*grit)-.5);
            float lip34=(1.-smoothstep(.03,.129,wave34))*smoothstep(.2,.65,broad+.23*grit);
            if(province34==1 || province34==28){
                vec3 thatch34=mix(leaves*vec3(1.22,.87,.53),grass*vec3(.87,.97,.56),pool34);
                float runner34=smoothstep(.17,.79,mid+.29*fleck34+.25*lip34);
                if(province34==28)thatch34*=vec3(.74,.96,.93);
                bed=mix(bed,thatch34*(.87+.32*grit),(.19+.49*runner34)*dry34);
            }else{
                float scour34=(.51*chalk34+.36*pool34)*(1.-exposure);
                vec3 wash34=mix(soil*vec3(1.11,.77,.51),slate*vec3(.96,.73,.58),fleck34);
                if(province34==10)wash34*=vec3(1.16,.78,.61);
                bed=mix(bed,wash34,scour34*dry34*.62);
            }
            bed*=1.-.16*dry34*lip34;
            n+=vec2(-.034,.067)*dry34*lip34;
        } else if(hinter34 && (province34==6 || province34==9 || province34==21)){
            // Sea wrack and peat islands accumulate in sheltered hollows.
            // Their bleached rims fade into the original channel and tide.
            float marsh34=strength34*(1.-smoothstep(.0,.054,beach))*(1.-settlement);
            float edge34=1.-smoothstep(.013,.08,abs(veins34-.428-.058*grit));
            float seep34=(1.-pool34)*marsh34;
            vec3 mat34=mix(leaves*vec3(.58,.71,.54),grass*vec3(.71,.89,.56),pool34);
            if(province34==21)mat34*=vec3(1.38,1.1,.94);
            bed=mix(bed,mat34,marsh34*(.26+.28*pool34));
            vec3 rake34=province34==6?vec3(.133,.161,.082):vec3(.42,.394,.285);
            bed=mix(bed,rake34,marsh34*edge34*(.044+.33*fleck34));
            n+=vec2(grit-.52,mid-.49)*.22*marsh34*edge34;
            rough=mix(rough,.48,seep34*.72);
        } else if(province34==11 || province34==25){
            vec3 blue34=province34==11?vec3(.47,.62,.78):vec3(.34,.59,.75);
            float ice34=(.37*chalk34+.17*pool34)*strength34*snow;
            bed=mix(bed,blue34*(.78+.33*grit),ice34);
            n+=vec2(-.1,.056)*ice34;
        } else if(province34==3 || province34==12 || province34==13 || province34==16 || province34==23 || province34==35){
            vec3 flint34=province34==12 || province34==3?vec3(1.06,.73,.43):
                (province34==16?vec3(.72,.53,.88):vec3(.79,.88,.92));
            vec3 alluvium34=slate*flint34*(.66+.61*mid+.19*fleck34);
            bed=mix(bed,alluvium34,(.42*pool34+.28*chalk34)*strength34);
        }
        // Edge-safe deposits using the existing soil samples. Keep the
        // temperature and shine of lava, snow and exposed water independent.
        if(coppice34 && province34==30){
            // Cooled hollows in clinker, oxidised rims over dark vents.
            float vent34=abs(mid*.41+broad*.19+grit*.24+soil.r*.16-.458);
            float coast34=strength34*(1.-smoothstep(.0,.075,beach))*(1.-settlement);
            float slag34=(1.-smoothstep(.039,.143,vent34))*coast34;
            float rust34=(1.-smoothstep(.012,.05,abs(vent34-.101)))*coast34;
            bed=mix(bed,slate*vec3(.37,.31,.35),.67*slag34);
            bed=mix(bed,soil*vec3(1.04,.61,.37),.43*rust34);
            glow*=1.-.61*slag34;
            n+=vec2(grit-.44,mid-.53)*.23*slag34;
        }else if(coppice34 && (province34==11 || province34==25)){
            // Snow combed downslope around the foot of the young pines.
            float gust34=dot(p,vec2(.138,.312))+.28*grit+.73*mid+.88*broad;
            float comb34=1.-smoothstep(.04,.23,abs(fract(gust34)-.49));
            float cover34=comb34*strength34*(1.-settlement)*snow*(1.-smoothstep(.0,.07,beach));
            vec3 frost34=province34==11?vec3(.35,.48,.66):vec3(.24,.43,.61);
            bed=mix(bed,frost34*(.59+.67*grit),.39*cover34);
            n+=vec2(.043,.079)*cover34;
        }else if(coppice34 && (province34==5 || province34==8 || province34==18 || province34==32)){
            // Copper leaf litter under the cedars, with pockets of moss.
            float moss34=smoothstep(.31,.68,grit*.23+mid*.39+broad*.38);
            vec3 mulch34=province34==8?vec3(.88,.63,.47):vec3(.89,.75,.51);
            vec3 mantle34=mix(leaves*mulch34,grass*vec3(.45,.73,.37),moss34);
            float canopy34=strength34*(1.-settlement)*(1.-smoothstep(.0,.053,beach));
            bed=mix(bed,mantle34,canopy34*(.22+.39*pool34));
            rough=mix(rough,.67,moss34*canopy34);
        }else if(coppice34 && (province34==20 || province34==29 || province34==35)){
            // Bright lichen settles around the buried slab corners.
            float joint34=1.-smoothstep(.02,.082,abs(veins34-.54+.081*grit));
            float mat34=joint34*strength34*(1.-settlement)*(1.-smoothstep(.0,.044,beach));
            vec3 tone34=province34==20?vec3(.77,.71,.38):vec3(.54,.72,.46);
            bed=mix(bed,leaves*tone34+grass*.16,mat34*(.39+.29*fleck34));
            n+=vec2(.068,-.043)*mat34;
        }
        // Old masonry, burned clay and shade support different ground cover.
        // Build the low layer from the existing samples, off the road and water.
        if(hollow34 && (province34==3 || province34==10 || province34==15)){
            float patch34=smoothstep(.31,.69,.43*broad+.39*mid+.18*grit);
            float lip34=1.-smoothstep(.022,.102,abs(veins34-.49));
            float bank34=strength34*(1.-settlement)*(1.-smoothstep(.0,.072,beach))
                *(1.-smoothstep(.25,.71,stone))*(1.-lava)*(1.-snow);
            if(province34==3){
                vec3 ivy34=mix(leaves*vec3(.63,.68,.42),grass*vec3(.54,.89,.37),patch34);
                bed=mix(bed,ivy34,bank34*(.23+.50*patch34));
                bed=mix(bed,slate*vec3(1.1,.84,.59),.38*bank34*lip34*fleck34);
            } else if(province34==10){
                vec3 wash34=mix(soil*vec3(1.18,.83,.62),slate*vec3(.78,.71,.58),patch34);
                float tuft34=smoothstep(.46,.73,mid+.23*grit+.13*broad);
                vec3 dry_leaf34=mix(wash34,grass*vec3(.91,.88,.49),tuft34*.62);
                bed=mix(bed,dry_leaf34,bank34*(.26+.36*lip34));
            } else {
                vec3 mould34=mix(leaves*vec3(.40,.45,.54),grass*vec3(.65,.75,.59),patch34);
                bed=mix(bed,mould34,bank34*(.27+.41*patch34));
                bed=mix(bed,slate*vec3(.82,.85,.78),.21*bank34*lip34*fleck34);
            }
            n+=vec2(-.051,.039)*(patch34-.47)*bank34;
        }
        // Low growth fills the ground between the larger plants. Use
        // the same grain and leaf samples at all supported phone tiers.
        if(seedbed34 && (province34==12 || province34==13 || province34==23)){
            float seed34=clamp(.47*mid+.34*broad+.19*grit+.1*n.x,0.,1.);
            float root34=smoothstep(.33,.61,seed34);
            float fringe34=1.-smoothstep(.026,.092,abs(seed34-.46+.055*grit));
            float dry34=strength34*(1.-settlement)*(1.-smoothstep(.0,.071,beach))*(1.-arid)*(1.-lava)*(1.-snow);
            float fleck34=smoothstep(.31,.76,grass.g*.52+grit*.48);
            vec3 base34=province34==12?vec3(.58,.72,.33):(province34==13?vec3(.43,.67,.42):vec3(.41,.70,.63));
            vec3 leaf34=province34==12?vec3(.95,.81,.43):(province34==13?vec3(.79,.91,.57):vec3(.92,1.02,.71));
            vec3 cover34=mix(leaves*base34,grass*leaf34,fleck34)*(.73+.43*mid);
            bed=mix(bed,cover34,dry34*(.1+.63*root34)*(.65+.35*fringe34));
            n+=vec2(.041,-.058)*(fleck34-.47)*dry34*root34;
            rough=mix(rough,.78,dry34*.61*root34);
        }
    }
    // Match the low layer to the plants already growing on these banks.
    // The old material remains beneath roads, doorways and shared cell edges.
    if(verge_litter34 && craft24>0 && (province34==1 || province34==4 || province34==7)){
        float edge_fade=1.-smoothstep(19.,23.6,max(abs(local.x),abs(local.y)));
        float dry_bank=field34*edge_fade*(1.-settlement)*(1.-wet)
            *(1.-smoothstep(.01,.09,beach))*(1.-smoothstep(.32,.75,stone));
        float texture_mix=smoothstep(.29,.63,.48*mid+.36*broad+.16*grit);
        if(province34==1){
            vec3 steppe=mix(soil*vec3(1.19,.82,.49),leaves*vec3(1.14,.89,.48),texture_mix);
            float straw=smoothstep(.47,.68,grit*.56+mid*.44);
            bed=mix(bed,mix(steppe,grass*vec3(1.11,.96,.67),.38*straw),dry_bank*(.16+.43*texture_mix));
            rough=mix(rough,.82,dry_bank*texture_mix*.45);
        }else if(province34==4){
            vec3 leaf_duff=leaves*vec3(.74,.63,.47)*(.84+.24*grit);
            vec3 moss=grass*vec3(.57,.78,.47)*(.70+.30*mid);
            float sockets=smoothstep(.39,.59,.39*broad+.51*mid+.10*grit);
            bed=mix(bed,mix(leaf_duff,moss,sockets),dry_bank*(.25+.47*texture_mix));
            n=mix(n,n*.76,dry_bank*sockets);
        }else{
            float gravel=smoothstep(.53,.76,.47*mid+.53*grit);
            vec3 grit_bed=mix(soil*vec3(1.11,.80,.53),slate*vec3(1.04,.92,.70),gravel);
            float pocket=smoothstep(.42,.74,.67*broad+.25*mid+.08*grit);
            bed=mix(bed,grit_bed,dry_bank*pocket*(.29+.32*gravel));
            n+=vec2(.021,-.031)*dry_bank*pocket*(gravel-.4);
        }
    }
    // Fine sand exposed at low tide by the west pier. Fade within the
    // cell, keeping the outer banks and the road surface unchanged.
    if(province34==21 && craft24>0) {
        vec2 shore34=world-vec2(-466.,242.);
        float reach34=1.-smoothstep(.51,1.,length(shore34*vec2(.106,.078))+.09*(mid-.5));
        float fan34=reach34*(1.-smoothstep(.02,.23,stone))*(1.-wet)*(1.-road);
        float tide34=smoothstep(-6.,3.,shore34.x+1.3*(broad-.5));
        float comb34=sin(10.*shore34.x+2.5*mid+.7*shore34.y);
        vec3 sand34=mix(vec3(.25,.17,.095),vec3(.55,.39,.20),tide34);
        bed=mix(bed,sand34*(.77+.27*grit+.08*comb34)+.19*soil,fan34*.83);
        rough=mix(rough,.34+.51*tide34,fan34);
        n.x+=fan34*.039*comb34;
    }
    // A wet road remains darker after the shower passes. Reuse the grain
    // taps so pooled rain adds no additional texture lookups.
    float damp = rainfall*(1.-lava)*(1.-snow)*(1.-wet);
    float puddle = smoothstep(.47,.67,mid+.08*broad)*damp;
    bed *= 1.-.23*damp;
    rough = mix(rough,.17,puddle);
    n *= 1.-.55*puddle;
    // Shallow hollows reflect the sky. Each spatial cell has its own rain
    // clock. The second wave trails behind the expanding first crest.
    if(rainfall>.055 && snow<.28 && lava<.1) {
        vec2 cell=p*1.52;
        vec2 id=floor(cell);
        float seed=fract(52.982*fract(dot(id,vec2(.06711056,.00583715))));
        vec2 rel=fract(cell)-.5+.098*vec2(sin(seed*74.),cos(seed*42.));
        float distance_to_drop=length(rel);
        float age=fract(TIME*(1.15+.61*seed)+seed*31.);
        float d=distance_to_drop-.385*age;
        float crest=(1.-smoothstep(.002,.029,abs(d)))+.58*(1.-smoothstep(.002,.023,abs(d+.089)));
        float strength=crest*(1.-age)*smoothstep(.02,.19,age)*max(puddle,wet*rainfall);
        n+=rel/max(distance_to_drop,.01)*strength*.35;
        glow+=vec3(.19,.29,.35)*strength;
        bed=mix(bed,bed*vec3(.62,.85,.96)+vec3(.015,.056,.089),puddle*.85);
    }
    if(craft24>1){
        vec2 slabs=p*vec2(1.44,2.21)+n*.085;
        slabs.x+=floor(slabs.y)*.5;
        float hue=fract(52.982*fract(dot(floor(slabs),vec2(.06711056,.00583715))));
        vec2 t=fract(slabs)-.5;
        vec2 corner=max(abs(t)-vec2(.38,.33),vec2(0.));
        float groove=length(corner*vec2(1.45,1.));
        float ramp=smoothstep(.065,.166,groove);
        float tiles=(town ? 1.-smoothstep(9.,16.,radius) : 0.)*road*smoothstep(.22,.59,mid*.68+broad*.34+.11)*(1.-snow*.75);
        bed*=1.+tiles*(.19*hue+.032-.57*ramp);
        n+=tiles*corner*sign(t)*ramp*2.17;
        float speck=smoothstep(.58,.71,grit)*smoothstep(.49,.73,mid);
        bed=mix(bed,bed*vec3(1.32,1.26,1.17),speck*(1.-wet));
        if(craft24==3){
            vec2 grit_n=texture(blades,p*.91).rg*2.-1.;
            n+=grit_n*(.134+.29*arid)*(1.-.91*wet)*(1.-puddle);
        }
    }
    float shade = texture(contact,local/48.+.5).r;
    vec3 ambient = mix(vec3(.76,.81,.9),vec3(1.08,1.05,.97),smoothstep(.18,.78,broad));
    vec3 atmosphere=mix(vec3(.68,.76,.87),vec3(1.08,1.04,.99),sunbreak);
    ALBEDO=bed*shade*ambient*atmosphere*(OUTPUT_IS_SRGB?.83:1.);
    EMISSION = glow*shade;
    NORMAL = normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(n.x,0.,-n.y)*1.12);
    SPECULAR = .22+wet*.25;
    ROUGHNESS = rough;
}
