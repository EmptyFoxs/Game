shader_type spatial;
render_mode cull_disabled, depth_draw_never, specular_disabled;
uniform float clock;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec4 stamp;
varying float layer;
varying highp vec2 world;

void vertex() {
    float age=mod(clock-INSTANCE_CUSTOM.x+16.,16.);
    float ground=INSTANCE_CUSTOM.z;
    float life=INSTANCE_CUSTOM.w;
    layer=VERTEX.y;
    NORMAL=vec3(0.,1.,0.);
    stamp=vec4(age,INSTANCE_CUSTOM.y,ground,life);
    bool alive=age<life;
    if(layer>1.5){
        alive=alive && age<.4 && (ground==1. || ground==4.);
        VERTEX.y=.004;
    }else if(layer>.5){
        alive=alive && age<.45 && ground!=1. && ground!=4.;
        float t=age*2.22;
        vec3 origin=MODEL_MATRIX[3].xyz-MODEL_MATRIX[2].xyz*t*.41*abs(stamp.y);
        origin.y+=.08+t*(.21+.17*abs(stamp.y));
        vec2 puff=UV*(.07+.38*t*abs(stamp.y));
        vec3 view=(VIEW_MATRIX*vec4(origin,1.)).xyz+vec3(puff.x,puff.y*.7,0.);
        POSITION=PROJECTION_MATRIX*vec4(view,1.);
    }else{
        alive=alive && ground>0. && ground<4.;
    }
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
    if(layer<.5 || layer>1.5) POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
    if(!alive) POSITION=vec4(0.,0.,0.,1.);
}

void fragment() {
    float age=stamp.x;
    float force=abs(stamp.y);
    float ground=round(stamp.z);
    float opacity;
    vec3 tint;
    if(layer>1.5){
        float t=clamp(age*2.5,0.,1.);
        float d=length(UV)+.016*cos(UV.x*14.+UV.y*9.);
        opacity=(1.-smoothstep(.012,.087,abs(d-.12-.78*sqrt(t))))*(1.-t)*force*.75;
        tint=vec3(.69,.89,.96);
    }else if(layer>.5){
        float t=age*2.22;
        float r=length(UV)+.087*sin(UV.x*9.+UV.y*3.+t*4.)+.072*cos(UV.y*11.);
        opacity=(1.-smoothstep(.04,.95,r))*(1.-smoothstep(.07,1.,t))*.56*force;
        tint=ground==3. ? vec3(.77,.94,1.) : vec3(.79,.592,.345);
    }else{
        float grit=texture(grain,world*.46).r;
        vec2 p=vec2(UV.x*sign(stamp.y),UV.y);
        // An asymmetric instep, rounded ball, separate heel and chevron lugs.
        float toe=length(vec2((p.x+.06-.11*p.y)*.86,p.y-.36))-.516;
        float heel=length(vec2((p.x-.058)*.71,p.y+.54))-.316;
        float edge=min(toe,heel)+.058*(grit-.5);
        float aa=clamp(fwidth(edge)*.67,.022,.149);
        float lip=smoothstep(-.086-aa,aa,edge);
        float lug=abs(fract((p.y+.23*abs(p.x))*4.1)-.5);
        float bars=(1.-smoothstep(.032,.15+aa,lug))*(1.-smoothstep(.04,.105,aa));
        float washed=0.;
        vec3 rim;
        if(ground==2.){
            tint=vec3(.216,.084,.027);
            rim=vec3(.96,.65,.31);
        }else{
            // Same noise field as the soil shader. Don't stamp the glossy
            // pools of the salt marsh or patches of exposed glacier ice.
            vec2 s=mat2(vec2(.179,.067),vec2(-.067,.179))*world;
            float wear=.53*texture(grain,world*.025).r+.34*texture(grain,s*.72).r+.13*grit-.5;
            if(ground==3.){
                washed=smoothstep(.03,.24,wear+.04*cos(world.x*1.38+world.y*.47));
                tint=vec3(.069,.181,.322);
                rim=vec3(.89,.94,.98);
            }else{
                washed=smoothstep(.02,.23,wear+.015);
                tint=vec3(.049,.021,.012);
                rim=vec3(.344,.235,.127);
            }
        }
        tint=mix(tint*(.81+.29*grit),rim,max(lip,.32*bars));
        opacity=(1.-smoothstep(.026-aa,.056+aa,edge))*(.64+.26*force);
        opacity*=(1.-smoothstep(.33,1.,age/stamp.w))*(1.-washed);
    }
    ALBEDO=tint;
    ALPHA=opacity;
}
