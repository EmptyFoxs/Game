shader_type spatial;
render_mode blend_add,depth_draw_never,unshaded,cull_disabled,fog_disabled;
uniform vec3 ink;
uniform int shape=0; // 0 glow, 1 ground ring, 2 gate, 3 pressure plate
void vertex(){
    if (shape==0) {
        MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
    }
}
float line(float dist,float width){
    float aa=max(.005,fwidth(dist));
    return 1.-smoothstep(width-aa,width+aa,abs(dist));
}
void fragment(){
    vec2 p=UV*2.-1.;
    float r=length(p);
    float a=atan(p.y,p.x+.00001);
    float light=0.;
    if (shape==0){
        float edge=max(0.,1.-r);
        light=edge*edge*(.66+.13*sin(TIME*4.));
    } else if (shape==2){
        float spiral=cos(22.*r-4.*TIME+3.*a+sin(a*5.+TIME));
        float bend=r+.022*spiral;
        light=(.22+.1*spiral+.16*sin(a*7.+TIME+14.*r))*(1.-smoothstep(.76,1.,r));
        light+=line(bend-.78,.015)*.56+line(bend-.74,.066)*.28+.47*(1.-smoothstep(.12,.34,r));
    } else {
        float turn=a+TIME*.23;
        float glyph=abs(fract(turn*1.90986)-.5);
        float mark=abs(r-.78)+.35*glyph;
        light=line(r-.95,.014)+line(r-.875,.007)*.5;
        light+=line(mark-.078,.013)*.8+line(r-.66,.012)*step(.15,glyph);
        float pulse=.5+.5*sin(TIME*4.);
        light+=(.13+.16*pulse)*(1.-smoothstep(.01,.26,abs(r-.8)));
        if (shape==3){
            float warn=abs(fract((a+1.57)*.63662)-.5);
            light+=line(r-.34-.52*warn,.024)*step(warn,.26);
            light+=.17+.28*pulse+line(r-.18,.03);
        }
    }
    ALPHA=light*(1.-smoothstep(.97,1.,r));
    ALBEDO=OUTPUT_IS_SRGB ? ink*1.18 : ink*ink*1.32;
}
