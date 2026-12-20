shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
varying vec3 local_position;

void vertex() {
    local_position = VERTEX;
}

void fragment() {
    // Mineral veins and fur striations remain anchored to each rigid segment.
    vec3 p = local_position * vec3(24.0,39.0,19.0);
    float bands = sin(p.y + p.x + 1.8 * sin(p.z+p.y*.34));
    float tooth = 0.9 + .093 * bands * sin(p.x*3.0 + p.z*4.3);
    float heat = 1.0 - COLOR.a;
    ALBEDO = COLOR.rgb * tooth * .97;
    METALLIC = 0.14;
    ROUGHNESS = 0.61 + 0.115 * bands - 0.20 * heat;
    EMISSION = COLOR.rgb * heat * (.79 + heat*1.62);
}
