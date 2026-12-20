shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float clock;
uniform vec2 fall;
varying float opacity;
varying float splash;
varying float ice;
void vertex(){
    vec4 seed = INSTANCE_CUSTOM;
    ice = step(fall.x,min(seed.w,.999)*(fall.x+fall.y));
    float t = fract(seed.x*17.31 + seed.y*7.23 + clock*mix(1.46,.17,ice)*(.86+.3*seed.z));
    float h = min(t*mix(1.125,1.,ice),1.);
    vec2 p = (seed.xy-.5)*34.;
    vec2 center = MODEL_MATRIX[3].xz;
    p += vec2(1.19,-.52)*h;
    if(ice>.5){
        p += vec2(2.8*h+sin(clock*1.74+seed.z*48.)*.48,cos(clock*1.4+seed.y*57.)*.67);
    }
    vec2 rel = mod(p-center+17.,34.)-17.;
    float edge = 1.-smoothstep(14.,17.,max(abs(rel.x),abs(rel.y)));
    vec4 pos = vec4(center.x+rel.x,.045+8.8*(1.-h),center.y+rel.y,1.);
    float k = .74+.57*seed.z;
    opacity = edge*smoothstep(0.,.12,h)*(fall.x+fall.y);
    splash = max(0.,9.*t-8.)*(1.-ice);
    if(splash>0.){
        pos.xz += VERTEX.xy*(.06+.33*splash);
        opacity *= .47*(1.-splash);
        POSITION = PROJECTION_MATRIX*VIEW_MATRIX*pos;
    }else{
        vec4 c = VIEW_MATRIX*pos;
        opacity *= smoothstep(2.5,6.5,-c.z);
        vec2 sheet = VERTEX.xy*k;
        if(ice>.5){
            sheet *= .071;
            opacity *= .94*(1.-smoothstep(.83,1.,h));
        }else{
            sheet *= vec2(.021,.34);
            sheet.x -= sheet.y*.22;
            opacity *= .46;
        }
        c.xy += sheet;
        POSITION = PROJECTION_MATRIX*c;
    }
}
void fragment(){
    vec2 d = UV*2.-1.;
    float dist = dot(d,d);
    float a = splash>0. ? 1.-smoothstep(.025,.32,abs(dist-.59)) : 1.-smoothstep(.05,.97,dist);
    ALBEDO = mix(vec3(.64,.82,1.),vec3(.93,.985,1.),ice);
    ALPHA = opacity*a;
}
