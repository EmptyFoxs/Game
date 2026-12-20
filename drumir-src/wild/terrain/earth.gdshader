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
uniform float road_cover = 1.;
uniform float rainfall = 0.;
varying float beach;
varying vec2 world;
varying vec2 local;
void vertex(){
    world = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    local = VERTEX.xz;
    beach = -VERTEX.y;
}
void fragment(){
    vec2 p = world;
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
    float lava = smoothstep(.14,.86,measures.y);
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
    if (town) {
        float axis = min(abs(local.x),abs(local.y));
        float fray = wear*2.7 + .25*(grit-.5);
        float lane = 1.-smoothstep(1.46,2.77,axis+fray);
        float yard = 1.-smoothstep(8.15,15.2,radius+fray*1.37);
        road = max(yard,lane*(1.-smoothstep(19.2,23.89,radius))) * road_cover;
        float cart = 1.-smoothstep(.028,.158,abs(axis-1.11+.18*wear));
        vec3 dust = mix(soil,tile, (.10+.6*stone)*smoothstep(.21,.76,broad+mid*.26));
        bed = mix(bed,dust*vec3(1.42,1.19,.97)*(1.-cart*.28),road);
    }
    vec3 glow = vec3(0.);
    float rough = .87;
    if (lava>.005) {
        // Exposed veins of incandescent basalt, broken up by cooled clinker.
        float seam = abs(broad*.53+mid*.39+grit*.08-.517);
        float split = 1.-smoothstep(.002,.021,seam);
        vec3 fire = vec3(.82,.148,.014)*(split*.7+.1*(1.-smoothstep(.017,.059,seam)));
        float pulse = .76+.19*sin(TIME*1.74+p.x*.62+mid*4.86);
        bed = mix(bed,slate*vec3(.69,.61,.72),lava*(1.-road));
        glow += fire*pulse*lava*(1.-road)*smoothstep(.17,.61,grit);
    }
    // A stony, walkable stream. The banks flare out into tarns in the marsh.
    float river = 9.2+sin(p.x*.074)*8.6+sin(p.x*.271)*1.20+sin(p.x*.015)*17.;
    float channel = abs(mod(p.y-river+42.,84.)-42.);
    float width = 1.91+sin(.185*p.x)*.58+wear*4.63+salt*2.16;
    float lagoon = smoothstep(.02,.23,wear+.015)*smoothstep(.28,.92,salt);
    float cover = max(1.-smoothstep(width-.49,width+.32,channel),lagoon);
    float wet = cover*(1.-settlement)*(1.-road)*(1.-lava)*(1.-paved);
    vec3 film = vec3(.04,.105,.118);
    if (wet>.003) {
        vec2 drift = TIME*vec2(.057,.013);
        vec2 pulse = texture(blades,p*.23-drift).rg - texture(blades,v*1.29+drift*.75).rg;
        float shoals = smoothstep(-.15,.88,channel-width+1.41+mid*.44);
        film = mix(vec3(.026,.093,.122),vec3(.087,.245,.238),shoals)+slate*.12;
        film = mix(film,film*vec3(.71,1.26,.62),salt);
        float shine = smoothstep(.36,.67,pulse.x+mid*.115);
        float shore = smoothstep(.1,.99,wet)*(1.-smoothstep(.83,1.,wet));
        glow += ((vec3(.22,.38,.43)*shine + vec3(.18,.28,.29)*shore)*wet)*(1.-snow);
        bed = mix(bed,film,wet);
        n = mix(n,pulse*.31,wet);
        rough = mix(rough,.25,wet);
    }
    if (snow>.002) {
        float fault = 1.-smoothstep(.003,.022,abs(wear+.009));
        float shelf = max(wet,smoothstep(.03,.24,wear+.04*cos(p.x*1.38+p.y*.47)));
        float drift = texture(grain,vec2(p.x*.044+p.y*.112,p.y*.368+p.x*.094)+wear*.73).r;
        vec3 powder = mix(vec3(.45,.58,.72),vec3(.85,.91,.98),.43*grit+.57*drift);
        vec3 ice = mix(vec3(.037,.135,.21),vec3(.143,.359,.441),mid)+slate*.108;
        // Even on the packed paths, banks of snow survive away from cart tracks.
        float tracks = 1.-smoothstep(.06,.32,abs(min(abs(local.x),abs(local.y))-1.11+.17*wear));
        float cap = snow*(1.-(.34+tracks*.40)*road);
        bed = mix(bed, mix(powder*(.76+.26*mid),ice,shelf),cap);
        glow += vec3(.076,.226,.312)*fault*cap*shelf;
        n = mix(n,vec2(drift-.5,mid-.5)*.11,cap);
        rough = mix(rough,.8-shelf*.52,cap);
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
    // A wet road remains darker after the shower passes. Reuse the grain
    // taps so pooled rain adds no additional texture lookups.
    float damp = rainfall*(1.-lava)*(1.-snow)*(1.-wet);
    float puddle = smoothstep(.47,.67,mid+.08*broad)*damp;
    bed *= 1.-.23*damp;
    rough = mix(rough,.17,puddle);
    n *= 1.-.55*puddle;
    float shade = texture(contact,local/48.+.5).r;
    vec3 ambient = mix(vec3(.76,.81,.9),vec3(1.08,1.05,.97),smoothstep(.18,.78,broad));
    ALBEDO = bed*shade*ambient*(OUTPUT_IS_SRGB?.83:1.);
    EMISSION = glow*shade;
    NORMAL = normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(n.x,0.,-n.y)*1.12);
    SPECULAR = .22+wet*.25;
    ROUGHNESS = rough;
}
