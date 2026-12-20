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
uniform bool blackwood;
varying vec3 world;
varying vec3 tint;
varying vec3 axis;
varying float cutout;
varying float above_ground;
void vertex(){
    vec3 anchor = MODEL_MATRIX[3].xyz;
    vec3 p = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    above_ground = p.y-anchor.y;
    float breeze = sin(dot(p.xz,vec2(.62,.96))+TIME*1.78);
    if((UV.x>9.5 && UV.x<12.5) || (UV.x>2.5 && UV.x<4.5)){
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
    float shade = sin(dot(anchor.xz,vec2(23.161,4.117)));
    tint = (OUTPUT_IS_SRGB?COLOR.rgb*.87:COLOR.rgb*COLOR.rgb) * vec3(1.+shade*.11,1.+shade*.066,1.-shade*.07);
    world = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    axis = normalize(mat3(MODEL_MATRIX)*NORMAL);
    // Project the camera's focus to the actor's chest. Only foreground
    // geometry in that corridor dissolves. No global shader state is needed.
    vec3 eye = MAIN_CAM_INV_VIEW_MATRIX[3].xyz;
    vec3 ray = MAIN_CAM_INV_VIEW_MATRIX[2].xyz;
    vec2 delta = world.xz-eye.xz+(eye.y-world.y)*ray.xz/max(.18,ray.y);
    cutout = length(delta-vec2(-.12,.75));
}
void fragment(){
    if (above_ground>.59 && cutout<3.86) {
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
    }else if (tree) {
        vec3 skin = texture(bark, vec2(world.x*.52+world.z*.41,-world.y*.28)).rgb;
        if(k>2.5){
            float x=clamp((k-3.)/.34,0.,1.);
            float y=UV.y;
            float frond=abs(fract((y-x*.26)*6.37)-.5);
            float edge=1.-abs(y*2.-1.);
            if(x>.059 && (frond>.27+.13*edge-.14*x || x>edge*1.25+.04))discard;
            float rise=smoothstep(.86,4.83,above_ground);
            vec3 leaf = OUTPUT_IS_SRGB?mix(vec3(.82),foliage,.69):foliage;
            c*=leaf*(.57+.56*rise)*(.82+.41*x+.22*y);
            c=mix(c,c*skin*(OUTPUT_IS_SRGB?2.54:5.7),.29);
            NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(a.x,.69,a.z));
            if(zone==11)c=mix(c,vec3(.69,.82,.96),.81*rise);
            float rim=clamp(.24*a.y+.32*a.x-.24*a.z+.52,0.,1.);
            c*=mix(vec3(.64,.74,.85),vec3(1.34,1.19,.86),rim);
            e=c*.086;
        }else{
            c*=skin*(OUTPUT_IS_SRGB?2.3:4.1)+vec3(.17);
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
    float base=smoothstep(-.075,.56,above_ground);
    ALBEDO=c*mix(.57,1.,base);
    AO=mix(.66,1.,base);
    EMISSION=e;
    ROUGHNESS=rough;
    METALLIC=metal;
}
