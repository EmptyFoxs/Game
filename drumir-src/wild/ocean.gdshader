shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec3 sea_light=vec3(1.);
uniform vec3 glint=vec3(0.);
uniform vec2 sunlight=vec2(-.42,.09);
uniform float storm=0.;
uniform highp vec2 pier_center;
uniform int surface_detail=0;
uniform vec3 solar_axis=vec3(.5,.7,.5);
uniform highp mat4 to_boat;
uniform float thrust=0.;
uniform vec2 hull_span=vec2(0.);
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying highp vec2 world_xz;
varying float sand;

void vertex(){
    world_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    // Coastal shelves have negative UV.y; the open ocean is an ordinary plane.
    sand=UV.y<-.5 ? UV.x : 0.;
}

// Fold the two rows onto the nearest of the eight piles in pier_deck.gd.
// The current flows towards +Z. The first wake dies beneath the deck
// before the next pile starts. Neither streaming nor steering moves it.
float pile_wash(vec2 dock, float wave, float ripple){
    float post_x=dock.x<0. ? (dock.x< -2.015 ? -2.96 : -1.07) : (dock.x<1.805 ? 1.07 : 2.54);
    vec2 rel=vec2(dock.x-post_x,dock.y<0. ? dock.y+.80 : dock.y-.80);
    float radius=length(rel);
    float collar=1.-smoothstep(.15,.30,radius+.042*ripple);
    if(surface_detail==0){return .68*collar;}
    float downstream=dock.y<0. ? 1.-smoothstep(.49,.80,rel.y) : 1.-smoothstep(1.48,2.92,rel.y);
    float flank=smoothstep(-.18,.19,rel.y)*downstream;
    float curl=sin(rel.y*7.-TIME*3.7+post_x*3.);
    float cross_stream=abs(rel.x+.063*curl*flank+.055*wave);
    float span=.144+max(rel.y,0.)*.175+.033*ripple;
    float wake=(1.-smoothstep(.016,.124,abs(cross_stream-span)))*flank;
    float eddies=0.;
    if(surface_detail>=2){
        // Alternating crests detach and fan out as they drift past each pile.
        float arc=abs(fract((rel.y-cross_stream*.71)*1.86-TIME*.89+post_x+ripple*.19)-.5);
        eddies=(1.-smoothstep(.023,.21,arc))*flank*(1.-smoothstep(.0,.27,abs(cross_stream-span*.69)));
    }
    return clamp(.82*collar+wake*(.49+.21*curl+.44*ripple)+.46*eddies,0.,1.);
}

void fragment(){
    // Follow two crossing wave trains in metres. Only the small ripples
    // scatter in all directions. All three are independent of boat speed.
    highp vec2 p=world_xz;
    float t=TIME;
    vec2 q=mat2(vec2(.82,.57),vec2(-.57,.82))*p;
    float swell=texture(grain,p*.014+vec2(-.004,.003)*t).r-.5;
    float deep=texture(grain,p*.033).r;
    vec2 wind=vec2(.031,.082)*t;
    float wave=texture(grain,q*vec2(.063,.26)+wind+swell*.15).r-.5;
    float chop=texture(grain,p*vec2(.132,.223)-wind.yx*.64+wave*.18).r-.5;
    float ripple=texture(grain,q*vec2(.37,.91)+wind.yx+vec2(wave,chop)*.23).r-.5;
    float crest=wave+.58*chop+.39*ripple;
    float line=sin(q.y*4.2+t*1.83+wave*3.1+swell*8.6);
    vec2 slope=vec2(wave+.44*ripple,chop*.78+.32*ripple+.126*line)*(1.+.27*storm);
    float shoal=smoothstep(.04,.96,.32+.77*swell+.41*deep+.38*wave);
    vec3 col=mix(vec3(.006,.036,.094),vec3(.012,.245,.242),shoal);
    float lip=abs(crest-.22+.09*line);
    float outline=(1.-smoothstep(.0,.052,lip))*smoothstep(-.16,.22,wave);
    float foam=smoothstep(.376-.054*storm,.585,crest);
    float sheen=smoothstep(.052,.37,crest);
    col+=vec3(.04,.133,.14)*sheen+vec3(.52,.61,.62)*foam+vec3(.069,.123,.116)*outline;
    // Sunlight plays across steep wave fronts and becomes a long trail at dusk.
    float mirror=abs(VIEW.x-sunlight.x+.37*slope.y);
    float lane=1.-smoothstep(.015,.39,mirror);
    float glimmer=smoothstep(.216,.441,crest+.16*line);
    vec3 reflected=glint*mix(.08,1.,lane)*(.125+.74*sheen+.84*foam);
    reflected+=vec3(1.,.844,.621)*glimmer*lane*lane*sunlight.y;
    float sky=smoothstep(.03,.44,VIEW.y+slope.x*.75);
    // Land coverage grows towards the bank. Drive the crests *into* it on
    // all shores, including islands. At zero coverage this joins the open
    // water exactly. Use only the noise already sampled above on every tier.
    float froth=0.;
    if(sand>.001){
        float level=sand+wave*.066+chop*.033+swell*.078;
        float shelf=smoothstep(.0,.28,sand);
        float beach=smoothstep(.17,.51,level);
        vec3 shallows=mix(vec3(.012,.26,.262),vec3(.198,.477,.327),beach);
        col=mix(col,shallows+vec3(.042,.132,.139)*(outline+wave+.31*deep),shelf*.82);
        float run=fract(level*4.51-TIME*.328+ripple*.089);
        float head=1.-smoothstep(.016,.126+.045*storm,abs(run-.78));
        float bubbles=smoothstep(-.245,.151,chop+ripple*.69+storm*.077);
        float breaker=head*(.58+.42*bubbles);
        if(surface_detail>0){
            // A broken, aerated sheet trails the bright edge. Water sinks
            // back into the trough between waves, leaving thin marbling.
            float trail=smoothstep(.18,.69,run)*(1.-smoothstep(.67,.82,run));
            float swash=smoothstep(.37,.54,sand+.046*line+.07*wave);
            float lace=1.-smoothstep(.035,.21,abs(chop+1.15*ripple+.35*wave));
            breaker+=trail*(.16+.44*lace)*bubbles+swash*(.21+.51*lace);
            col*=1.-.19*shelf*(1.-smoothstep(.0,.26,abs(run-.26)));
        }
        froth=smoothstep(.0,.16,sand)*min(.94,breaker);
    }
    highp vec2 dock=p-pier_center;
    if(abs(dock.x)<4. && abs(dock.y)<3.8){
        froth=max(froth,pile_wash(dock,wave,ripple));
    }
    col=mix(col,vec3(.62,.798,.749),froth);
    reflected*=1.-.86*froth;
    vec3 water=(col+sky*vec3(.027,.071,.104))*sea_light+reflected;
    if(surface_detail>0){
        // Reflect the sky about the local water normal in world space. A
        // bounded sun lobe keeps long streaks legible in low light.
        vec3 eye=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
        vec2 small=vec2(0.);
        if(surface_detail>=2){
            vec2 r=mat2(vec2(.57,-.82),vec2(.82,.57))*p;
            small.x=texture(grain,r*vec2(.77,1.51)+wind*.77).r-.5;
            small.y=texture(grain,r*vec2(-1.31,.55)-wind.yx*.63).r-.5;
        }
        vec3 n=normalize(vec3(-slope.x*.37+small.x*.089,1.,-slope.y*.37+small.y*.089));
        vec3 ray=reflect(-eye,n);
        float grazing=1.-clamp(dot(n,eye),0.,1.);
        float fresnel=.024+.976*pow(grazing,5.);
        vec3 skyColor=mix(vec3(.26,.41,.52),vec3(.065,.154,.265),smoothstep(.04,.91,ray.y));
        skyColor=skyColor*sea_light+glint*.25;
        float alignment=max(dot(ray,solar_axis),0.);
        float spec=pow(alignment,40.)*.113;
        if(surface_detail==3){
            spec+=pow(alignment,210.)*.33;
            float thread=abs(fract(crest*1.8+small.x*.19+t*.071)-.52);
            col+=vec3(.101,.128,.13)*smoothstep(.26,.55,crest)*(1.-smoothstep(.01,.063,thread));
        }
        vec3 ambient=mix(col*sea_light,skyColor,min(.67,fresnel+.07));
        water=ambient+reflected*.38+vec3(1.,.80,.57)*spec*sunlight.y;
    }
    // Limit reflected glints on Retro as well. Keep dark tones unchanged.
    float peak=max(max(water.r,water.g),water.b);
    float high=max(peak-.51,0.);
    water*=1.-high*(1.-1./(1.+high*3.5))/max(peak,.0001);
    if(hull_span.x>.01){
        // Transform the water plane into the pitching, banked hull.
        // Match Ship._at rather than drawing an ellipse around the mast.
        highp vec3 at=(to_boat*vec4(p.x,-.078,p.y,1.)).xyz;
        if(abs(at.x)<hull_span.x+.82 && abs(at.z)<hull_span.y+.66){
            float along=abs(at.z)/hull_span.y;
            float rise=smoothstep(0.,1.,along);
            float kind=clamp(floor((hull_span.y-1.6)*2.),0.,2.);
            float height=.60+.054*kind+rise*rise*(.35+.12*kind);
            float level=clamp((at.y+.17)/height,0.,1.);
            float side=hull_span.x*(1.-pow(min(along,1.),2.82))*(.74+.26*level);
            float gap=max(abs(at.x)-side,abs(at.z)-hull_span.y);
            float contact=1.-smoothstep(-.035,.43,gap);
            water*=1.-contact*.69;
            if(surface_detail>0){
                float bow=smoothstep(-.34,.88,-at.z/hull_span.y);
                float lip_width=.052+thrust*(.062+.117*bow);
                float edge=1.-smoothstep(.008,lip_width,abs(gap-.051-wave*.093));
                float lace=smoothstep(-.37,.25,ripple+.58*chop+.25*wave);
                float wash=edge*(.12+thrust*(.36+.33*bow))*(.48+.52*lace);
                water=mix(water,vec3(.52,.76,.74)*sea_light,wash);
            }
        }
    }
    ALBEDO=OUTPUT_IS_SRGB?sqrt(max(water,vec3(0.))):water;
}
