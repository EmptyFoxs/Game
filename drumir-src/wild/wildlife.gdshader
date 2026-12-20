shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform int species=0;
uniform float wind=0.;
uniform float daylight=1.;
varying vec3 tint;
varying float strength;

void vertex(){
    vec4 seed=INSTANCE_CUSTOM;
    vec3 local=VERTEX*(.79+.41*seed.w);
    vec2 center=MODEL_MATRIX[3].xz;
    vec2 p;
    float t=TIME;
    float id=seed.y*63.;
    float yaw=0.;
    tint=sqrt(max(COLOR.rgb,vec3(0.)));
    strength=1.;
    if(species==0){
        tint=max(tint,vec3(.06,.27,.32));
        // Neighbours share their heading, but beat their fins independently.
        float side=seed.z>.55 ? 1. : -1.;
        p=vec2(4.5*side,2.1*side)+vec2(.86,.43)*side*t+(seed.xy-.5)*vec2(5.,3.3);
        p+=vec2(.452*sin(.98*t+id),.31*sin(.47*t+id));
        yaw=side>0.?1.11:4.25;
        float fin=sin(t*9.3+id+VERTEX.z*15.3);
        local.x+=fin*.043*(1.-smoothstep(-.23,.161,VERTEX.z));
        local.y=-.068;
        strength=.51+.19*sin(id+.84*t);
    }else if(species==1){
        // Two hinged wing sections, brief flapping bouts and long glides.
        float side=abs(VERTEX.x);
        tint=max(tint,vec3(.93,.91,.85)*(1.-.73*smoothstep(.33,.51,side)));
        float beat=sin(t*8.46+id);
        float stroke=beat*smoothstep(-.26,.38,sin(t*1.6+id));
        local.y+=stroke*side*.54+.084*side;
        local.y+=max(0.,side-.273)*.48*sin(t*8.46+id-.84)*abs(stroke);
        local.x*=1.-.19*abs(stroke);
        local.y+=3.78+1.24*seed.w+.22*sin(t*1.19+id);
        p=(seed.xy-.5)*27.+vec2(2.84,-1.47)*t+vec2(.61,.93)*sin(t*.72+id);
        yaw=2.05-.23*cos(.72*t+id);
    }else{
        float flap=.84*(.63+sin(t*(15.+seed.w*6.)+id));
        local.x*=cos(flap);
        local.y+=abs(VERTEX.x)*sin(flap);
        local.y+=.79+.65*seed.w+.29*sin(t*2.85+id);
        p=(seed.xy-.5)*21.+vec2(1.47*sin(t+id),.81*cos(t*1.24+id));
        yaw=1.57+t+id;
        vec3 pigment=seed.w>.68 ? vec3(.24,.91,1.) : vec3(1.,.61,.12);
        if(seed.z>.73)pigment=vec3(1.,.93,.62);
        tint=max(tint,vec3(.97-.75*smoothstep(.122,.142,abs(VERTEX.x))));
        tint*=mix(vec3(.24,1.,.75),pigment,daylight);
        strength=(.86+.14*daylight)*(1.-.56*wind);
    }
    vec2 rel=mod(p-center+13.5,27.)-13.5;
    float d=max(abs(rel.x),abs(rel.y));
    strength*=1.-smoothstep(10.,13.4,d);
    local.xz=mat2(vec2(cos(yaw),-sin(yaw)),vec2(sin(yaw),cos(yaw)))*local.xz;
    local.xz+=center+rel;
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(local,1.);
}
void fragment(){
    vec3 c=tint*mix(.73,1.,daylight);
    ALBEDO=OUTPUT_IS_SRGB?c:c*c;
    ALPHA=strength;
}
