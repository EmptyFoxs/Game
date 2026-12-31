shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D timber : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D bark : source_color, repeat_enable, filter_linear_mipmap;
uniform vec3 foliage;
uniform vec3 flowers;
uniform int zone;
uniform bool tree;
uniform bool spruce;
uniform bool ultra_foliage;
uniform bool blackwood;
uniform int craft24=0;
uniform bool grove28=false;
uniform bool birch28=false;
uniform vec4 walker28;
uniform float wet28=0.;
uniform bool karst59=false;
uniform bool forest60=false;
uniform vec3 hero59;
varying vec3 sight59;
varying vec3 world;
varying vec3 tint;
varying vec3 axis;
varying float cutout;
varying float above_ground;
void vertex(){
    vec3 anchor = MODEL_MATRIX[3].xyz;
    float shade = sin(dot(anchor.xz,vec2(23.161,4.117)));
    // Per-colony variation, fixed to world coordinates through every LOD.
    // UV2.x 8..11 marks a complete jointed piece, never individual faces.
    bool colony=craft24>0 && UV2.x>7.5 && UV2.x<11.5;
    bool rigid=colony && UV2.y>.5;
    float patina=1.;
    if(colony){
        float seed=fract(shade*2.643+UV2.x*.618034+anchor.z*.082);
        float spread=smoothstep(.11,.82,seed);
        if(UV2.y>1.5){
            // Broken remains protrude in occasional drifts. Let the
            // surrounding rubble and lichen stay above the ash elsewhere.
            float scour=sin(dot(anchor.xz,vec2(.59,.93))+.42*shade);
            spread*=smoothstep(-.28,.78,scour+.24*seed);
        }
        float rise=mix(rigid?.021:.56,1.,spread);
        VERTEX.xz*=mix(rigid?.41:.79,1.,spread);
        VERTEX.y=min(VERTEX.y,.0)+max(VERTEX.y,.0)*rise;
        patina=mix(rigid?.47:.8,1.09,spread);
    }
    vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    above_ground = p.y-anchor.y;
    float breeze = sin(dot(p.xz,vec2(.62,.96))+TIME*1.78);
    if(!rigid && ((UV.x>9.5 && UV.x<12.5) || (UV.x>2.5 && UV.x<4.5))){
        // World space gusts travel through beds of differently rotated stems.
        float gust=sin(dot(anchor.xz,vec2(.43,.23))-TIME*1.41);
        float flutter=sin(dot(p.xz,vec2(2.2,-1.47))+TIME*3.47);
        float power=UV.x>9.5 ? UV.y*.194 : (tree ? UV.y*.171 : smoothstep(.02,.47,above_ground)*.068);
        vec2 shift=vec2(1.,.34)*(.28+.60*gust+.31*breeze)+vec2(.22,-.16)*flutter;
        VERTEX.xz += vec2(dot(MODEL_MATRIX[0].xz,shift),dot(MODEL_MATRIX[2].xz,shift))*power;
    }else if(UV.x>6.5 && UV.x<7.5){

        VERTEX.z += .074*breeze*(1.-UV.y);
    }else if(UV.x>8.5 && UV.x<9.5){
        float gust = sin(p.x*24.+p.z*8.34+TIME*11.);
        VERTEX.xyz += vec3(.055,.185,.033)*gust*UV.y;
    }
    if(craft24>1) {
        // Bend the wood and its leaf fans together. The same wave drives every
        // vertex at the branch joint, and the roots stay fixed even in storms.
        if(tree || grove28) {
            float sway=sin(dot(anchor.xz,vec2(.31,.18))-TIME*1.17);
            float reach=smoothstep(.35,6.8,above_ground);
            float flex=reach*(.15+.09*wet28)*(.45+sway);
            vec2 offset=vec2(1.,.33)*flex;
            VERTEX.xz+=vec2(dot(MODEL_MATRIX[0].xz,offset),dot(MODEL_MATRIX[2].xz,offset));
        } else if(!rigid && ((UV.x>9.5 && UV.x<12.5) || (UV.x>3.5 && UV.x<4.5))) {
            // Compress around both feet and let the stems recover behind a
            // moving walker. The tail is smoothed in world space, even at 30 Hz.
            vec2 dir=walker28.zw-walker28.xy;
            vec2 contact_delta=p.xz-walker28.xy;
            float t=clamp(dot(contact_delta,dir)/max(.001,dot(dir,dir)),0.,1.);
            contact_delta-=dir*t;
            float force=(1.-smoothstep(.06,.68,length(contact_delta)))*(1.-.56*t);
            // In thick forest the fronds in front of the boots can cover
            // the entire coat at the wide lens. Part a short strip towards
            // the eye, using the same foot position and wind as the trail.
            if(zone==8){
                vec2 front=MAIN_CAM_INV_VIEW_MATRIX[2].xz;
                // The chest projects onto the ground behind the boots.
                // Fold the low leaves there too, without stretching the stems.
                float reach=clamp(dot(contact_delta,front)/max(.01,dot(front,front)),forest60?-2.14:.0,1.16);
                float edge=length(contact_delta-front*reach);
                force=max(force,1.-smoothstep(.44,1.11,edge));
                if(forest60)VERTEX.y-=max(.0,VERTEX.y)*1.35*(1.-smoothstep(.96,1.55,edge));
            }
            float bend=max(.0,above_ground)*force;
            vec2 offset=(contact_delta*1.6-dir*.14)*bend;
            VERTEX.xz+=vec2(dot(MODEL_MATRIX[0].xz,offset),dot(MODEL_MATRIX[2].xz,offset));
            VERTEX.y-=max(.0,VERTEX.y)*force*.79;
        }
    }
    tint = patina*(OUTPUT_IS_SRGB?COLOR.rgb*.87:COLOR.rgb*COLOR.rgb) * vec3(1.+shade*.11,1.+shade*.066,1.-shade*.07);
    world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    axis = normalize(mat3(MODEL_MATRIX)*NORMAL);
    // Project the camera's focus to the actor's chest. Only foreground
    // geometry in that corridor dissolves. No global shader state is needed.
    vec3 eye = MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
    vec3 ray = MAIN_CAM_INV_VIEW_MATRIX[2].xyz;
    vec2 delta = world.xz-eye.xz+(eye.y-world.y)*ray.xz/max(.18,ray.y);
    cutout = length(delta-vec2(-.12,.75));
    if(karst59 || (forest60 && craft24>1 && (tree || grove28))){
        // Interpolate the signed offsets, not the distance at the corners
        // of large faces. Project onto the plane through the chest.
        vec3 centre=hero59+vec3(0.,1.,0.);
        vec3 to_eye=eye-centre;
        vec3 w=world-centre;
        float t=dot(w,ray)/max(.1,dot(to_eye,ray));
        vec3 gap=w-to_eye*t;
        sight59=vec3(dot(gap,MAIN_CAM_INV_VIEW_MATRIX[0].xyz),
                     dot(gap,MAIN_CAM_INV_VIEW_MATRIX[1].xyz),t);
    }
}
// One UV triangle spans half a spray. The outer corner lies at 62%
// along its spine. Measure the local width so tips round off before
// reaching the straight polygon edges. No texture cards or alpha pass.
float twig_hash(float v) {
    float h=fract(v*.1031);
    h*=h+33.33;
    return fract(h*(h+h));
}
vec3 spray(float x,float y,float seed,float far_filter) {
    float rim=max(.016,min(y*1.613,(1.-y)*2.632));
    float reach=x/rim;
    float sheath=.018+.067*(1.-y);
    float midrib=1.-smoothstep(.002,sheath,x);
    float phase=(y-x*(.204+.084*x))*(13.6+seed*3.1)+seed+.124*sin(18.*y+seed*6.);
    float branch=twig_hash(floor(phase)+seed*127.);
    float t=fract(phase)*2.-1.;
    // The tips on each short stem curl towards the leader. Fine needles
    // are filtered back into the spray before they become sub-pixel.
    float tip=1.-t*t;
    float teeth=fract(phase*3.17-x*3.38+branch);
    float fibre=1.-abs(2.*teeth-1.);
    float length_ratio=.57+.34*branch+.113*fibre;
    float outline=length_ratio*(.34+.66*tip);
    float coverage=outline-reach;
    coverage=min(coverage,(fibre+.57-reach*.86)*.72);
    coverage=mix(coverage,.764-reach,far_filter);
    coverage=max(coverage,sheath-x);
    float glint=(.65+.34*tip+.26*fibre)*(.86+.21*branch);
    glint=mix(glint,.94,far_filter);
    glint=mix(glint,.62+.27*y,midrib);
    return vec3(coverage,glint,t*(1.-far_filter)*.23);
}
vec3 birch(float x,float y,float seed,float far_filter) {
    float rim=max(.02,min(y*1.613,(1.-y)*2.632));
    float reach=x/rim;
    float line=(y-.218*x-.065*x*x)*(4.7+seed*.84)+seed;
    float variation=twig_hash(floor(line)+seed*73.);
    float side=2.*fract(line)-1.;
    float q=clamp(reach/(.72+.28*variation),.0,1.);
    // Pointed ovate leaves, with a raised midrib and small serrations.
    float tooth=abs(fract(q*7.1+.43*abs(side))-.5);
    float width=sqrt(max(0.,4.*q*(1.-q)))*(1.16-.33*q)+.088*tooth;
    float coverage=min(width-abs(side),.72+.28*variation-reach);
    coverage=mix(coverage,.79-reach,far_filter);
    coverage=max(coverage,.083-.046*y-x);
    float vein=1.-smoothstep(.0,.128,abs(side));
    float shade=.76+.24*variation+.19*vein+.14*side+.07*tooth;
    return vec3(coverage,mix(shade,.94,far_filter),side*.27*(1.-far_filter));
}
void fragment(){
    if(karst59 || (forest60 && craft24>1 && (tree || grove28))){
        // Leave surfaces behind the hero intact. Keep the silhouette clear,
        // dithering only the narrow transition beyond it.
        if(!IN_SHADOW_PASS && sight59.z>0. && above_ground>.42){
            vec2 offset=sight59.xy/max(.1,1.-sight59.z);
            // Foreground branches can hide both exits of the bend. Keep
            // a short length of trail visible to either side of the hero.
            if(forest60)offset-=clamp(offset,vec2(-1.22,-.52),vec2(1.22,.89));
            float radius=length(offset*vec2(1.,.83));
            float grain=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711056,.00583715))));
            if(radius<1.49+.45*grain)discard;
        }
    }else if (above_ground>.59 && cutout<3.86) {
        float grain = fract(52.982 * fract(dot(floor(FRAGCOORD.xy),vec2(.06711056,.00583715))));
        float coverage = 1.-smoothstep(1.38,3.8,cutout);
        if(grain < smoothstep(.56,1.57,above_ground)*coverage*.98) discard;
    }
    vec3 a = normalize(axis);
    vec3 u = abs(a);
    bool top = u.y>max(u.x,u.z);
    vec2 uv = top?world.xz:(u.z>u.x?vec2(world.x,-world.y):vec2(world.z,-world.y));
    float k = UV.x;
    vec3 c = tint;
    vec3 e = vec3(0.);
    float rough = .81;
    float metal = 0.;
    if(k>12.5){
        vec3 grain=texture(rock,uv*.5).rgb;
        c*=mix(vec3(1.),grain*(OUTPUT_IS_SRGB?1.89:4.1)+vec3(.27),.52);
        if(craft24>1){
            float trace=world.y*.94+world.x*.061+.094*grain.r+.24*sin(world.z*.86);
            float vein=abs(fract(trace*3.)-.5);
            c*=mix(vec3(.57,.42,.35),vec3(1.06,1.03,.96),smoothstep(.012,.113,vein));
            if(craft24==3)c*=1.+.079*sin(trace*89.)*grain.r;
        }
        vec3 stone_normal=texture(relief,uv*.482).xyz*2.-1.;
        NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(stone_normal.x,.14*stone_normal.y,stone_normal.y)*.21);
    }else if(k>9.5){
        if(k<10.5){
            vec3 leaf=mix(vec3(.84,1.,.81),foliage,.51);
            c*=leaf;
            e=c*.084;
        }else{
            if(k<11.5)c*=flowers;
            e=c*(.122+.141*max(0.,a.y));
        }
        NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(a.x,.91,a.z));
    }else if (tree || (blackwood && craft24>1 && k>2.98 && k<3.5)) {
        vec3 skin = texture(bark, vec2(world.x*.52+world.z*.41,-world.y*.28)).rgb;
        if(k>2.5){
            float x=clamp((k-3.)/.34,0.,1.);
            float y=UV.y;
            float rise=smoothstep(.86,4.83,above_ground);
            vec3 leaf = OUTPUT_IS_SRGB?mix(vec3(.82),foliage,.69):foliage;
            if(ultra_foliage){
                float seed=fract(dot(a,vec3(.814,2.651,4.317)));
                float far_filter=smoothstep(.76,2.1,fwidth(y)*(spruce?26.:11.));
                vec3 detail=spruce?spray(x,y,seed,far_filter):birch(x,y,seed,far_filter);
                if(detail.x<0.) discard;
                vec3 sunlit=mix(vec3(.66,.84,.81),vec3(1.10,1.04,.89),smoothstep(.04,.94,y+.18*x));
                c*=mix(leaf,vec3(.81,1.,.89),.23)*sunlit*(.67+.42*rise);
                c*=detail.y*(.89+.28*x+.13*y);
                c*=mix(vec3(1.),skin*(OUTPUT_IS_SRGB?2.48:5.5),.145);
                vec3 face=vec3(a.x,.73,a.z)+vec3(.63,.22,-.87)*detail.z;
                NORMAL=normalize(mat3(VIEW_MATRIX)*face);
                rough=.72;
            }else{
                float frond=abs(fract((y-x*.26)*6.37)-.5);
                float edge=1.-abs(y*2.-1.);
                if(x>.059 && (frond>.27+.13*edge-.14*x || x>edge*1.25+.04))discard;
                c*=leaf*(.57+.56*rise)*(.82+.41*x+.22*y);
                c=mix(c,c*skin*(OUTPUT_IS_SRGB?2.54:5.7),.29);
                NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(a.x,.69,a.z));
            }
            if(zone==11)c=mix(c,vec3(.69,.82,.96),.81*rise);
            float rim=clamp(.24*a.y+.32*a.x-.24*a.z+.52,0.,1.);
            c*=mix(vec3(.64,.74,.85),vec3(1.34,1.19,.86),rim);
            e=c*.086;
        }else{
            c*=skin*(OUTPUT_IS_SRGB?2.3:4.1)+vec3(.17);
            if(craft24>1){
                float ridges=sin(38.*(world.x+world.z)+1.9*skin.r+sin(world.y*5.));
                c*=.94+.14*ridges;
                rough=.91;
                if(birch28 && above_ground>.24) {
                    // Short dark lenticels break up the pale paper bark. Reuse
                    // its existing texture sample, filtering out distant strokes.
                    float y=above_ground*10.1+skin.r*.73+sin(world.x*3.+world.z*4.)*.36;
                    float lenticel=(1.-smoothstep(.043,.144,abs(fract(y)-.5)))*
                        smoothstep(.33,.86,sin(world.x*8.+world.z*11.+floor(y)*1.72));
                    float penumbra=smoothstep(.33,1.22,above_ground);
                    vec3 bark_color=mix(vec3(.39,.34,.28),vec3(.69,.66,.54),penumbra);
                    if(!OUTPUT_IS_SRGB)bark_color*=bark_color;
                    c=mix(c,bark_color,.61*penumbra)*(1.-.78*lenticel);
                }
            }
            float lichen=(1.-smoothstep(.08,1.93,above_ground))*smoothstep(.23,.72,skin.r+.16*a.y);
            if(zone>=4 && zone<=9)c=mix(c,vec3(.18,.28,.086),lichen*.72);
        }
    } else if(k<2.5) {
        vec3 n=texture(relief,uv*.45).xyz*2.-1.;
        float strength=.28;
        if(k<.5){
            c*=texture(stone,uv*.35).rgb*(OUTPUT_IS_SRGB?1.54:2.9)+vec3(.13);
            strength=.41;
        }else if(k<1.5){
            c*=texture(rock,uv*.32).rgb*(OUTPUT_IS_SRGB?1.6:3.72)+vec3(.12);
            strength=.61;
        }else{
            c*=texture(timber,uv*vec2(.76,.27)).rgb*(OUTPUT_IS_SRGB?1.67:3.2)+vec3(.095);
            if(above_ground<.11 && top){
                c*=1.53;
                e=c*.093;
            }
        }
        vec3 tangent=top || u.z>u.x ? vec3(1.,0.,0.) : vec3(0.,0.,1.);
        vec3 bitangent=top ? vec3(0.,0.,1.) : vec3(0.,1.,0.);
        NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(tangent*n.x+bitangent*n.y)*strength);
        if(zone==9 || (zone>=4 && zone<=8)){
            float moss=smoothstep(.21,.88,n.y+.16)*smoothstep(.15,.83,a.y);
            c=mix(c,c*vec3(.64,1.38,.54),moss);
            if(world.y<.34)rough=.36;
        }
        if(zone==10 && k<1.5){
            c*=vec3(.46,.51,.61);
            e+=vec3(.16,.034,.003)*(1.-smoothstep(.07,.82,world.y))*(.45+.4*n.x);
        }
    }else if(k<4.5){
        c*=k<3.5?foliage:mix(foliage,vec3(.72,1.,.72),.42);
        NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(a.x,.98,a.z));
        e=c*.14;
    }else if(k<5.5){
        rough=.18;
        metal=.36;
        e=c*(.83+.28*sin(TIME*1.56+world.z));
    }else if(k<6.5){
        rough=.29;
        metal=.58;
        e=c*.09;
    }else if(k<7.5){
        c*=1.07;
    }else if(k<8.5){
        c*=flowers;
        e=c*.21;
    }else{
        e=c*(1.9+.38*sin(TIME*9.+world.x*4.3));
    }
    if(!tree && zone==11 && (k<2.5 || (k>5.5 && k<6.5))){
        float cap=smoothstep(.46,.81,a.y+.11*sin(world.x*3.153+world.z*.86));
        if(k>5.5 && c.b>c.r*1.36){
            vec3 frost=texture(rock,uv*vec2(.39,.21)).rgb;
            c=mix(c,vec3(.445,.743,.858),.33);
            c*=.77+frost.r*.61;
            e+=vec3(.039,.098,.143)*clamp(world.y,.0,1.6);
        }
        c=mix(c*vec3(.61,.74,.96),vec3(.78,.89,.97),cap);
        rough=mix(rough,.73,cap);
        metal*=1.-cap;
        e+=vec3(.082,.154,.231)*cap;
    }
    if(blackwood && (tree || k>9.5 || (k>2.5 && k<4.5))){
        vec3 moon=mix(vec3(.085,.081,.129),vec3(.188,.246,.287),smoothstep(.24,3.5,above_ground));
        c*=moon;
        e=e*vec3(.187,.295,.438);
    }
    if(craft24>1 && (tree || grove28 || (k>9.5 && k<12.5))) {
        // Wet needles cool and darken; keep enough roughness to avoid a
        // specular flash under the directional light on mobile.
        float runoff=wet28*smoothstep(.01,.74,above_ground);
        c*=mix(vec3(1.),vec3(.69,.78,.85),runoff);
        e*=1.-runoff*.36;
        rough=mix(rough,.47,runoff);
    }
    float base=smoothstep(-.075,.56,above_ground);
    ALBEDO=c*mix(.57,1.,base);
    AO=mix(.66,1.,base);
    EMISSION=e;
    ROUGHNESS=rough;
    METALLIC=metal;
}
