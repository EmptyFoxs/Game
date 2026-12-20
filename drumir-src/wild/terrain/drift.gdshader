shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
uniform int zone;
uniform vec3 light;
varying float opacity;
varying float seed;
void vertex(){
    vec4 origin = MODEL_MATRIX[3];
    seed = INSTANCE_CUSTOM.x;
    float t = fract(seed*12.687+TIME*(.062+.037*fract(17.67*seed)));
    float k = fract(seed*7.526);
    float size = .036+.063*k;
    vec2 sheet = VERTEX.xy*size;
    opacity = sin(3.14159*t);
    if (zone==11) {
        origin.y=7.1*(1.-t)-.23;
        origin.x+=t*5.1-2.55+sin(TIME*1.9+seed*42.)*.52;
        origin.z+=t*1.57+sin(seed*22.+TIME*1.612);
        sheet.x+=sheet.y*-.61;
    } else if(zone==10 || zone==1){
        origin.y=4.2*t-.05;
        origin.x+=sin(seed*63.+TIME*1.72)*t;
        sheet.y*=2.;
    } else if(zone==0 || zone==7 || zone==4){
        origin.y=5.1*(1.-t)+sin(TIME*1.4+seed*13.)*.34;
        origin.xz+=vec2(t*6.4-2.2,sin(TIME*1.4+seed*59.)*1.7);
        float spin=seed*88.+TIME*3.1;
        sheet=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*sheet;
        sheet*=vec2(1.35,.49+.47*cos(2.*spin));
    } else {
        origin.y=1.53+sin(seed*11.1+TIME*.48)*1.25;
        origin.xz+=vec2(sin(seed*81.+TIME*.73),cos(seed*51.+TIME*.81))*.86;
        sheet*=1.22;
    }
    vec4 center=VIEW_MATRIX*origin;
    POSITION=PROJECTION_MATRIX*vec4(center.xy+sheet,center.zw);
}
void fragment(){
    vec2 d = UV-.5;
    float a=1.-smoothstep(.017,.24,dot(d,d));
    ALBEDO=light*(.77+.43*fract(seed*6.11));
    ALPHA=a*opacity*.83;
}
