shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform float clock;
uniform bool retro=false;
uniform vec3 sea_light=vec3(1.);
varying float height;
varying float alpha;
varying float age;

void vertex() {
    float t=mod(clock-INSTANCE_CUSTOM.x+8.,8.);
    float power=INSTANCE_CUSTOM.y;
    float seed=INSTANCE_CUSTOM.z;
    vec3 origin=MODEL_MATRIX[3].xyz;
    float i=round(VERTEX.y*10.);
    height=i;
    age=t;
    alpha=0.;
    vec3 point=origin;
    if(i<.5) {
        float s=(.125+.69*sqrt(t))*step(.01,power);
        point.xz+=UV*s;
        alpha=power*INSTANCE_CUSTOM.w*(1.-smoothstep(.0,.78,t));
    } else if(!retro) {
        // Six particles leave the blade at slightly different speeds.
        // Project world-space parabolas into camera-facing droplets.
        float n=fract(seed+.618*i);
        float speed=(1.1+1.41*power)*(.61+.39*n);
        float lap=t*speed-4.905*t*t;
        float lateral=(i-3.5)*.24;
        point+=t*(MODEL_MATRIX[2].xyz*(.6+.81*n)+MODEL_MATRIX[0].xyz*lateral);
        point.y+=max(lap,0.);
        float size=(.017+.019*n)*step(.0,lap)*step(.01,power);
        point+=size*(INV_VIEW_MATRIX[0].xyz*UV.x+INV_VIEW_MATRIX[1].xyz*UV.y*1.35);
        alpha=power*smoothstep(.0,.036,lap);
    }
    POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(point,1.);
}

void fragment() {
    float r=length(UV);
    vec3 tint=OUTPUT_IS_SRGB?sqrt(sea_light):sea_light;
    if(height<.5) {
        float wave=r+.027*sin(UV.y*13.+age*7.)+.039*cos(UV.x*12.);
        float rim=1.-smoothstep(.013,.085,abs(wave-.86));
        float lace=1.-smoothstep(.01,.062,abs(wave-.54));
        ALPHA=alpha*(rim+.43*lace)*.84;
        ALBEDO=vec3(.59,.85,.92)*tint;
    } else {
        ALPHA=alpha*(1.-smoothstep(.45,1.,r));
        ALBEDO=vec3(.81,.92,.96)*tint;
    }
}
