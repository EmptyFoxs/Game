shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec3 sea_light=vec3(1.);
uniform vec3 glint=vec3(0.);
uniform vec2 sunlight=vec2(-.42,.09);
uniform float storm=0.;
uniform int surface_detail=0;
uniform vec3 solar_axis=vec3(.5,.7,.5);
uniform vec4 keel=vec4(0.);
uniform vec2 hull_span=vec2(0.);
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying highp vec2 world_xz;
varying float sand;

void vertex(){
    world_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    // Coastal shelves have negative UV.y; the open ocean is an ordinary plane.
    sand=UV.y<-.5 ? UV.x : 0.;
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
    if(sand>.001){
        // Refraction, two broken wave fronts, and a wet-sand undertone.
        float level=sand+wave*.18+chop*.16;
        float shoals=smoothstep(.01,.6,level);
        float lace=abs(fract(level*2.39-t*.27+ripple*.17)-.53);
        float wash=(1.-smoothstep(.024,.141,lace))*smoothstep(.03,.44,level);
        vec3 shallows=mix(vec3(.016,.35,.343),vec3(.181,.47,.357),deep*.83+wave*.35);
        col=mix(col,shallows+vec3(.04,.18,.16)*outline,shoals);
        col+=vec3(.53,.641,.58)*wash*(.51+chop)+vec3(.21,.41,.42)*smoothstep(.28,.62,level);
    }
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
        float peak=max(max(water.r,water.g),water.b);
        float high=max(peak-.51,0.);
        water*=1.-high*(1.-1./(1.+high*3.5))/max(peak,.0001);
    }
    if(hull_span.x>.01){
        vec2 delta=p-keel.xy;
        vec2 at=vec2(dot(delta,vec2(keel.w,-keel.z)),dot(delta,keel.zw))/hull_span;
        float radius=length(at);
        float hull=1.-smoothstep(.72,1.58,radius+.18*wave);
        float ring=abs(fract(radius*2.-t*.71+wave*.46)-.42);
        float eddy=(1.-smoothstep(.02,.17,ring))*smoothstep(.84,1.12,radius)*(1.-smoothstep(.96,1.85,radius));
        water*=1.-hull*.79;
        water+=vec3(.32,.54,.56)*eddy*(.64+ripple)*sea_light;
    }
    ALBEDO=OUTPUT_IS_SRGB?sqrt(max(water,vec3(0.))):water;
}
