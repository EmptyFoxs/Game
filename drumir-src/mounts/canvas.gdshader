shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform float yard;
uniform float drop;
uniform float wind;
uniform float helm;

void vertex() {
    float s = clamp((yard-VERTEX.y)/drop,0.,1.);
    float pulse = .032*sin(3.7*TIME+VERTEX.x*3.7+5.*s);
    float shape = (.063+.137*wind)*sin(3.14159*s);
    // The yard holds the upper edge, the free foot moves with the gusts.
    VERTEX.z -= shape+s*pulse;
    VERTEX.x += s*(.088*helm+.037*sin(2.13*TIME+4.*s));
    NORMAL.y += .19*cos(3.14159*s)*wind;
    NORMAL = normalize(NORMAL);
}
void fragment() {
    vec3 cloth = COLOR.rgb;
    ALBEDO = OUTPUT_IS_SRGB ? sqrt(cloth) : cloth;
    ROUGHNESS = .9;
}
