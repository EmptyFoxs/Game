shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float clock;
varying vec4 mark;
varying float puff;
void vertex(){
    float age=mod(clock-INSTANCE_CUSTOM.x+16.,16.);
    float intensity=INSTANCE_CUSTOM.y;
    mark=vec4(age,intensity,INSTANCE_CUSTOM.zw);
    puff=VERTEX.y;
    if(puff>.5) {
        vec3 origin=MODEL_MATRIX[3].xyz;
        float progress=clamp(age*2.23,.0,1.);
        origin+=MODEL_MATRIX[2].xyz*progress*.46*intensity;
        origin.y+=.07+progress*(.23+.19*intensity);
        float size=.08+progress*.42*intensity;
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
    if(puff>.5) {
        float t=mark.x*2.23;
        float r=length(UV)+.087*sin(UV.x*9.+UV.y*3.+t*4.)+.072*cos(UV.y*11.);
        mask=(1.-smoothstep(.04,.95,r))*(1.-smoothstep(.07,1.,t))*.6*mark.y*(1.-.79*wet);
        tint=mix(vec3(.79,.592,.345),vec3(.77,.94,1.),snow);
    } else {
        float d=length(UV*vec2(1.,.85));
        float horseshoe=1.-smoothstep(.09,.26,abs(d-.59));
        mask=horseshoe*(1.-smoothstep(.24,.58,UV.y))*(1.-smoothstep(.15,1.73,mark.x))*(.42+.19*wet);
        tint=mix(tint,vec3(.11,.28,.39),snow);
    }
    ALBEDO=tint;
    ALPHA=mask*step(.01,mark.y);
}
