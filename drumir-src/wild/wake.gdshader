shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float storm=0.;
uniform bool retro=false;
uniform vec3 sea_light=vec3(1.);
uniform highp vec4 keel=vec4(0.);
uniform vec2 span=vec2(1.);
varying highp vec2 sheet;
varying vec2 local;

void vertex(){
    sheet=VERTEX.xz;
    highp vec2 d=sheet-keel.xy;
    local=vec2(dot(d,vec2(keel.w,-keel.z)),dot(d,keel.zw))/span;
}

void fragment(){
    float t=UV.y;
    float age=UV2.y;
    float power=UV2.x;
    float x=abs(UV.x*2.-1.);
    float broad=texture(grain,sheet*.29+vec2(.01,.043)*TIME).r;
    float grains=broad;
    if(!retro){
        grains=texture(grain,sheet*.95+vec2(.03,-.04)*TIME+broad*.08).r;
    }
    // The loaded edge rises, sheds a second, narrower crest and breaks
    // into drifting pockets. Sample in world space so a turn cannot drag it.
    float jitter=(broad-.5)*.22+(grains-.5)*(.105+.09*age);
    float edge=.68+.09*t+jitter;
    float behind=edge-x;
    float crest=1.-smoothstep(.026,.14+.068*age,abs(behind));
    float foam=smoothstep(.26+.12*age,.68,broad*.46+grains*.54);
    float breaking=crest*(.45+.62*foam);
    float boil=(1.-smoothstep(.04,.54,x))*smoothstep(.24,.46,t);
    breaking+=boil*foam*.62;
    if(!retro){
        float lip=1.-smoothstep(.009,.053,abs(behind+.113));
        float train=sin(behind*37.+age*13.+5.4*broad);
        float eddies=smoothstep(.48,.99,train)*smoothstep(.04,.22,behind)
                   *(1.-smoothstep(.29,.63,behind));
        breaking+=(lip*.55+eddies*.72)*foam*smoothstep(.08,.26,t);
    }
    float clear_hull=smoothstep(.78,1.07,dot(local,local));
    float fade=smoothstep(.0,.092,t)*(1.-smoothstep(.21,1.,age));
    // Close the mesh softly even when the boat is still accelerating.
    fade*=1.-smoothstep(.87,1.,x);
    ALPHA=clamp(breaking*fade*power,.0,.78)*clear_hull;
    vec3 color=mix(vec3(.068,.402,.47),vec3(.83,.924,.95),.11+.89*foam);
    color*=sea_light*(1.-storm*.16);
    ALBEDO=OUTPUT_IS_SRGB?sqrt(color):color;
}
