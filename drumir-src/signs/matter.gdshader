shader_type spatial;
render_mode cull_back, specular_schlick_ggx;
// Vertex alpha stores the incandescence of each inlaid stone.
uniform sampler2D patina : repeat_enable,filter_linear_mipmap;
varying vec4 tint;
varying vec2 uv;
void vertex(){
    tint=COLOR;
    tint.rgb*=OUTPUT_IS_SRGB?vec3(.785):COLOR.rgb;
    vec3 n=abs(NORMAL);
    uv=n.y>max(n.x,n.z)?VERTEX.xz:(n.z>n.x?VERTEX.xy:VERTEX.zy);
}
void fragment(){
    float fleck=texture(patina,uv*.84).r;
    float gem=1.-tint.a;
    ALBEDO=tint.rgb*(.18+fleck*.91)*(1.-gem*.43);
    ROUGHNESS=.84-.44*fleck;
    METALLIC=.255*(1.-gem);
    float rim=1.-clamp(dot(NORMAL,VIEW),0.,1.);
    EMISSION=tint.rgb*gem*(1.17+.18*sin(3.*TIME+uv.y*3.)+rim*rim);
}
