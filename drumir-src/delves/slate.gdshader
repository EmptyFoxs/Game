shader_type spatial;
render_mode cull_disabled, fog_disabled, specular_schlick_ggx;

// Geometry is built once on entry. The red/green/blue channels of the small
// light field store local torch and mineral glows. Alpha stores contact shade.
#include "res://journey/sight.gdshaderinc"
uniform int craft24=0;
uniform sampler2D bricks : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D floor_map : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D plank : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform sampler2D glow : repeat_disable, filter_linear;
uniform vec2 focus;
uniform float extent=54.;
uniform bool magma=false;
uniform bool woodland=false;
uniform bool cave=false;
uniform bool terrace_art=false;
uniform bool brine34=false;
uniform bool arha34=false;
uniform int w1_bed34=-1;
uniform bool w1_surface34=true;
varying vec3 world;
varying vec3 axis;
varying vec3 eye;
varying vec3 tint;
void vertex(){
    if (terrace_art && UV.y < -.5) VERTEX=vec3(0.,-16.,0.);
    if(UV.x>10.5){
        float t=TIME*.71+UV.y;
        float up=UV.x<11.5?1.0:(UV.x<12.5?-1.0:0.0);
        VERTEX.y+=up*(fract(t*.37)-.5)*1.57+.21*sin(t);
        VERTEX.xz+=vec2(.29*sin(t+UV.y),.23*cos(t*.87));
    }else if(UV.x>9.5){
        float swing=.15*sin(TIME*3.14159);
        VERTEX.x+=(1.79-VERTEX.y)*swing;
        VERTEX.y+=(1.79-VERTEX.y)*swing*swing*.5;
    }
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    eye=MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
    axis=mat3(MODEL_MATRIX)*NORMAL;
    tint=OUTPUT_IS_SRGB?COLOR.rgb*.87:COLOR.rgb*COLOR.rgb;
}
void fragment(){
    vec3 p=world;
    float mat=UV.x;
    vec3 n=normalize(axis);
    if(p.y>.105){
        float cut=indoor_cut(p,eye,focus);
        if(cut>0. && fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))<cut)discard;
    }
    vec3 ns=abs(n);
    bool top=ns.y>max(ns.x,ns.z);
    vec2 uv=top?p.xz:(ns.z>ns.x?vec2(p.x,-p.y):vec2(p.z,-p.y));
    vec4 lights=texture(glow,p.xz/extent+.5);
    float ao=lights.a;
    vec3 local=lights.rgb;
    float depth=.20;
    float rough=.82;
    float metal=0.;
    float specular=.25;
    vec2 slope=texture(relief,uv*.39).xy*2.-1.;
    vec3 body=tint;
    vec3 lamp=vec3(0.);
    float stone=OUTPUT_IS_SRGB?1.19:2.41;
    if(mat<.5){
        body*=texture(bricks,uv*.39).rgb*stone;
    }else if(mat<1.5){
        body*=texture(plank,uv*.52).rgb*stone*1.1;
        depth=.12;
    }else if(mat>10.5){
        float t=TIME*.71+UV.y;
        float flicker=.78+.35*sin(t*2.);
        float fade_mote=mat<12.5?sin(3.14159*fract(t*.37)):1.;
        lamp=body*flicker*fade_mote;
        body*=.21*fade_mote;
        depth=0.;
    }else if(mat<2.5 || mat>9.5){
        metal=.63;
        rough=.29;
        depth=.03;
        lamp=tint*.045;
    }else if(mat<3.5){
        body*=texture(rock,uv*.36).rgb*stone;
        depth=.43;
    }else if(mat<4.5){
        float pulse=.9+.21*sin(TIME*4.9+p.x*4.+p.y*6.)+.07*sin(p.z*5.+TIME*10.);
        lamp=tint*(OUTPUT_IS_SRGB?.97:1.75)*pulse;
        if(craft24>1) {
            // Keep the core lit and model the facets of the salt tips.
            // The player and the surrounding light field are untouched.
            float bevel=.64+.27*dot(n,vec3(.49,.79,-.37));
            lamp*=bevel;
            body*=.43;
        }
        depth=0.;
    }else if(mat<5.5){
        rough=.19;
        metal=.29;
        depth=.07;
        lamp=tint*(.14+.07*sin(TIME*1.59+p.z+p.y*2.1));
        if(craft24>1) {
            float cut=.78+.19*dot(n,vec3(-.46,.74,.49));
            body*=cut;
            specular=.17;
            rough=.31;
        }
    }else if(mat<6.5){
        depth=.04;
    }else if(mat<7.5){
        // The floor shimmers near seepage and becomes dry in central aisles.
        float patch=texture(grain,p.xz*.147).r;
        vec3 chips=texture(rock,uv*.29).rgb;
        vec3 paving=texture(floor_map,uv*.235).rgb;
        float coverage=woodland?.73:clamp(ao*ao*.8+(patch-.45)*(cave?1.8:.35),.0,1.);
        body*=mix(chips,paving,coverage)*stone*(.59+.47*patch);
        if(cave)body*=vec3(.85,.96,1.);
        rough=.38+ao*.36;
        depth=.34;
        if(w1_surface34 && w1_bed34>=0 && craft24>0){
            float margin=smoothstep(.23,.65,1.-ao);
            float loose=smoothstep(.29,.72,patch+.15*slope.x);
            if(w1_bed34==1){
                // Warm clay under the chalk flakes at the foot of the ribs.
                float chalk=smoothstep(.47,.71,.58*patch+.31*chips.r+.11*paving.r+.10*slope.y);
                float seams=smoothstep(.46,.73,.81*paving.r+.19*patch);
                vec3 compact=paving*vec3(.96,.70,.52)*(.69+.21*seams);
                vec3 chips_mix=chips*vec3(1.28,1.17,1.03);
                // Irregular seams expose chalk in the clay shelves. The
                // contrast follows the wall and leaves the walk line clear.
                vec2 bands=vec2(p.x+.36*p.z,p.z-.24*p.x);
                float fractures=abs(fract(bands.x*1.58+.35*floor(bands.y*1.17)+patch*.55)-.5);
                float rim=clamp(fwidth(bands.x)*2.4,.022,.17);
                float chalk_line=(1.-smoothstep(.09-rim,.09+rim,fractures))*chalk*margin;
                vec3 clay=mix(compact,chips_mix,chalk*.64);
                clay=mix(clay,vec3(.68,.57,.44),chalk_line*.75);
                body=mix(body,tint*clay*stone*(.96+.29*patch),.42+.41*margin);
                rough=mix(.87,.64,(1.-margin)*loose)*(1.-.11*chalk_line);
            }else if(w1_bed34==4){
                // Packed earth on the walk line, shaggy moss and old
                // leaves in the pockets along the roots.
                float moss_cover=smoothstep(.42,.69,.74*patch+.26*chips.g+margin*.16);
                vec3 packed_earth=mix(chips,paving,.45)*vec3(.87,.74,.56);
                vec3 moss=mix(chips,paving,.62)*vec3(.61,.91,.45);
                // Larger broken leaves are legible from the game camera.
                // Filter the edges in world space, including at cell seams.
                vec2 cells=p.xz*2.08+vec2(.21*patch,.18*chips.r);
                vec2 cell=floor(cells);
                float seed=fract(dot(cell,vec2(.618034,.414214)));
                vec2 q=fract(cells)-.5+vec2(seed-.5,fract(seed*9.31)-.5)*.20;
                float turn=seed*6.283185;
                vec2 fibre=vec2(cos(turn),sin(turn));
                q=vec2(dot(q,fibre),dot(q,vec2(-fibre.y,fibre.x)));
                float shape=abs(q.x)*2.21+abs(q.y)*3.90+.88*abs(q.x*q.y);
                float rim=clamp(4.0*length(fwidth(cells)),.025,.22);
                float group=smoothstep(.42,.68,.68*patch+.32*paving.r+margin*.28);
                float leaf=(1.-smoothstep(.73-rim,.73+rim,shape))*smoothstep(.25,.56,seed)*group;
                float vein=(1.-smoothstep(.014,.052+rim*.23,abs(q.y+.074*q.x)))*leaf;
                vec3 litter=mix(vec3(.13,.066,.029),vec3(.34,.203,.086),seed)*(1.+vein*.28);
                vec3 earth=mix(packed_earth,moss,moss_cover)*(.68+.28*patch);
                earth=mix(earth,litter,leaf*.88);
                body=mix(body,tint*earth*stone,.51+.35*margin);
                rough=mix(.89,.70,moss_cover*(1.-leaf));
            }else if(w1_bed34==7){
                float crumb=smoothstep(.42,.72,patch+.17*slope.y);
                vec3 grit=mix(paving*vec3(.91,.63,.43),chips*vec3(1.28,.95,.69),crumb);
                body=mix(body,tint*grit*stone*(.81+.16*patch),margin*.73);
                specular*=1.-.31*margin;
            }else if(w1_bed34==10){
                // Layered ochre plates break into orange chips toward the walls.
                float strata=sin(dot(p.xz,vec2(.72,.52))*5.6+2.3*patch+.68*slope.x);
                float silt=smoothstep(-.68,.22,strata);
                float shingle=smoothstep(.38,.69,.59*chips.r+.30*patch+.11*slope.y+margin*.21);
                vec3 clay=paving*mix(vec3(.87,.49,.32),vec3(1.14,.71,.46),silt);
                vec3 broken=chips*vec3(1.12,.67,.43);
                body=mix(body,tint*mix(clay,broken,shingle*.75)*stone,.54+.28*margin);
                rough=mix(.83,.69,silt);
            }else if(w1_bed34==15){
                // Cool basalt on the walk line, grey ash caught in shallow pockets.
                float settle=smoothstep(.39,.68,.67*patch+.18*paving.r+.15*slope.y+margin*.18);
                vec3 basalt=chips*vec3(.64,.66,.73);
                vec3 ash=mix(chips,paving,.40)*vec3(.97,.92,.96);
                body=mix(body,tint*mix(basalt,ash,settle)*stone,.48+.34*margin);
                specular*=1.-.38*settle;
                rough=mix(.63,.90,settle);
            }
        }
    }else if(mat<8.5){
        vec2 drift=TIME*vec2(.014,.028);
        vec2 field=p.xz*vec2(.094,.13);
        float eddy=texture(grain,field+drift).r-.5;
        float fold=texture(grain,field.yx*1.35-drift.yx+eddy*.49).r-.5;
        vec2 bent=field+vec2(fold,eddy)*.39;
        float curl=texture(grain,bent*vec2(1.33,2.7)+drift).r-.5;
        float ripple=texture(grain,bent.yx*vec2(3.1,2.6)-drift).r-.5;
        slope=vec2(eddy+.68*curl,fold+ripple);
        float crest=curl+ripple*.45+eddy*.36;
        float foam=smoothstep(.22,.40,crest+max(.0,ao-.24)*.67);
        float vein=1.-smoothstep(.01,.08,abs(fold+eddy*.65+curl*.21));
        vec3 fire=mix(vec3(.25,.023,.013),tint,clamp(.65+crest*1.7,.0,1.));
        body=magma?fire*.59:tint*(.47+.43*eddy+.3*fold);
        lamp=magma?(fire*.91+vein*vec3(.39,.21,.019)):body*(.34+curl*.4)+foam*vec3(.19,.36,.45);
        float shade=smoothstep(.04,.25,ao+eddy*.16);
        body*=shade;
        lamp*=shade;
        rough=magma?.81:.27;
        specular=magma?.0:.26*shade;
        metal=magma?.0:.25*shade;
        depth=.75;
        if (arha34 && craft24>0) {
            // Still water reflects patchy daylight at a shallow angle. Keep
            // it procedural to avoid a screen texture and an extra camera.
            float glaze=pow(1.-clamp(dot(n,normalize(eye-p)),.0,1.),2.);
            float band=smoothstep(.07,.45,fold+.39*curl);
            float bank=smoothstep(.18,.39,ao);
            vec3 reflected=mix(vec3(.043,.112,.14),vec3(.16,.30,.35),band);
            body=mix(body*.94,reflected,.29+glaze*.32);
            lamp=(lamp*.52+reflected*(.13+.21*glaze))*shade;
            rough=mix(.38,.53,bank);
            specular=.17*shade;
            metal=.08;
            depth=.42;
        }
    }else{
        body*=texture(rock,uv*.21).rgb*.39;
        specular=0.;
        depth=.36;
    }
    if(craft24>1 && (mat<.5 || (mat>6.5 && mat<7.5))) {
        vec2 joints=uv*vec2(1.611,2.486)+slope*.037;
        joints.x+=floor(joints.y)*.5;
        vec2 f=fract(joints)-.5;
        vec2 bevel=max(abs(f)-vec2(.381,.334),vec2(.0));
        float seam=smoothstep(.063,.164,length(bevel*vec2(1.4,1.)));
        float damp=smoothstep(.39,.6,texture(grain,p.xz*.159).r+.132*slope.x)*(1.-smoothstep(.08,.86,p.y));
        float worn=cave?.28:1.;
        body*=1.-.41*seam*worn-.21*damp;
        slope+=bevel*sign(f)*3.35*worn;
        depth=max(depth,.44);
        rough=mix(rough,.33,damp);
        specular+=.116*damp;
        if(craft24==3 && !magma){
            float moss=smoothstep(.51,.75,texture(grain,uv*.485).r+.22*slope.x);
            body=mix(body,body*vec3(.56,1.34,1.14),moss*damp);
        }
    }
    vec3 tangent=top || ns.z>ns.x ? vec3(1.,0.,0.) : vec3(0.,0.,1.);
    vec3 bitan=top ? vec3(0.,0.,1.) : vec3(0.,1.,0.);
    NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*(tangent*slope.x+bitan*slope.y)*depth);
    float fade=smoothstep(.22,.91,p.y);
    float lightfall=1.-.67*smoothstep(2.45,5.75,p.y);
    float reach=1.-.96*smoothstep(4.5,15.,length(p.xz-focus));
    // Salt needles share the floor mesh. Only their marked facets use this material.
    bool salt=brine34 && craft24>0 && mat>3.5 && mat<5.5 && UV.y>1.9;
    bool lake_crystal=arha34 && craft24>0 && mat>=4.5 && mat<5.5;
    if (lake_crystal) {
        float face=.58+.38*abs(dot(n,vec3(-.52,.75,.40)));
        float strata=smoothstep(.24,.65,.5+.5*sin(p.y*11.+p.x*2.+slope.y));
        body*=mix(vec3(.53,.78,.87),vec3(.74,.91,.94),strata)*face;
        lamp*=.48+.22*strata;
        rough=.47;
        specular=.12;
        metal=.12;
    }
    if (salt) {
        float ice=smoothstep(2.05,2.96,UV.y);
        float face_light=.72+.24*dot(n,vec3(-.62,.61,.48));
        vec3 mineral=mix(vec3(.36,.70,.74),vec3(.96,.99,1.),ice)*face_light;
        body*=mineral*(craft24>1?.83:.65);
        lamp*=mineral*.77;
        rough=.39;
        specular=.12;
        metal=.09;
    }
    ALBEDO=body*mix(.49,.81,ao)*lightfall*reach;
    ROUGHNESS=rough;
    METALLIC=metal;
    SPECULAR=specular;
    AO=mix(.37,1.,max(ao,fade));
    vec3 glow_sum=lamp+body*local*1.19*lightfall+local*.025;
    if (salt || lake_crystal) {
        float peak=max(glow_sum.r,max(glow_sum.g,glow_sum.b));
        float excess=max(peak-(OUTPUT_IS_SRGB?.32:.59),0.);
        glow_sum*=1.-(excess-excess/(1.+excess*5.8))/max(.001,peak);
    } else if (craft24>1 && mat>3.5 && mat<5.5) {
        float peak=max(glow_sum.r,max(glow_sum.g,glow_sum.b));
        float excess=max(peak-(OUTPUT_IS_SRGB?.46:.87),0.);
        glow_sum*=1.-(excess-excess/(1.+excess*2.6))/max(.001,peak);
    }
    EMISSION=glow_sum*reach;
}
