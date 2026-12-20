shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform float strength;
varying vec3 tint;
varying float pool;
void vertex(){
    vec4 p = MODEL_MATRIX[3];
    pool = INSTANCE_CUSTOM.w;
    vec3 col = INSTANCE_CUSTOM.rgb;
    float flicker = .93 + .053*sin(TIME*4.5+p.x*11.) + .037*sin(TIME*8.4+p.z*2.);
    tint = (OUTPUT_IS_SRGB?col:col*col) * strength * flicker;
    if(pool>.5){
        p.xz += VERTEX.xy * 5.2;
        POSITION = PROJECTION_MATRIX*VIEW_MATRIX*p;
    }else{
        vec4 q = VIEW_MATRIX*p;
        q.xy += VERTEX.xy * 2.35;
        q.z += .19;
        POSITION = PROJECTION_MATRIX*q;
    }
}
void fragment(){
    vec2 v = UV*2.-1.;
    float d = dot(v,v);
    float r = max(0.,1.-d);
    ALBEDO = tint;
    ALPHA = pool>.5 ? r*r*.215 : r*r*(.086 + .56/(1.+33.*d));
}
