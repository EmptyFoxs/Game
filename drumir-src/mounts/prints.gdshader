shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float clock;
uniform int sole=0;
varying vec4 mark;
varying float puff;
void vertex(){
    float age=mod(clock-INSTANCE_CUSTOM.x+16.,16.);
    float intensity=INSTANCE_CUSTOM.y;
    mark=vec4(age,intensity,INSTANCE_CUSTOM.zw);
    puff=VERTEX.y;
    if(puff>1.5) {
        // A short-lived wavelet at the point of contact in wet ground.
        float alive=step(.16,mark.z)*(1.-step(.4,age))*step(.01,intensity);
        POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX.x*alive,.004,VERTEX.z*alive,1.);
    } else if(puff>.5) {
        vec3 origin=MODEL_MATRIX[3].xyz;
        float progress=clamp(age*2.23,.0,1.);
        origin+=MODEL_MATRIX[2].xyz*progress*.46*intensity;
        origin.y+=.07+progress*(.23+.19*intensity);
        float size=(.08+progress*.42*intensity)*(1.+.38*mark.w);
        vec3 point=origin+INV_VIEW_MATRIX[0].xyz*UV.x*size+INV_VIEW_MATRIX[1].xyz*UV.y*size*.78;
        POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(point,1.);
    } else {
        POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
    }
}
void fragment(){
    float wet=mark.z;
    float snow=mark.w;
    float mask=0.;
    vec3 tint=vec3(.1,.046,.024);
    if(puff>1.5) {
        float a=clamp(mark.x*2.5,0.,1.);
        float dist=length(UV)+.016*cos(UV.x*14.+UV.y*9.);
        float ring=1.-smoothstep(.012,.087,abs(dist-.12-.78*sqrt(a)));
        mask=ring*(1.-a)*wet*mark.y*.8;
        tint=vec3(.69,.89,.96);
    } else if(puff>.5) {
        float t=mark.x*2.23;
        float r=length(UV)+.087*sin(UV.x*9.+UV.y*3.+t*4.)+.072*cos(UV.y*11.);
        mask=(1.-smoothstep(.04,.95,r))*(1.-smoothstep(.07,1.,t))*.6*mark.y*(1.-.79*wet);
        tint=mix(vec3(.79,.592,.345),vec3(.77,.94,1.),snow);
    } else {
        float shape;
        if(sole==1) {
            // Rounded toe, tread gap and separate heel.
            float toe=length((UV+vec2(0.,.31))*vec2(1.13,1.));
            float heel=length((UV-vec2(0.,.49))*vec2(1.,1.35));
            shape=1.-smoothstep(.37,.58,min(toe,heel+.10));
        } else if(sole==2) {
            float cleft=length(vec2(abs(UV.x)-.353,UV.y*.49));
            shape=1.-smoothstep(.18,.341,cleft);
        } else {
            float d=length(UV*vec2(1.,.85));
            shape=(1.-smoothstep(.09,.26,abs(d-.59)))*(1.-smoothstep(.24,.58,UV.y));
        }
        mask=shape*(1.-smoothstep(.15,1.73,mark.x))*(.42+.19*wet+.25*snow);
        tint=mix(tint,vec3(.11,.28,.39),snow);
    }
    ALBEDO=tint;
    ALPHA=mask*step(.01,mark.y);
}
