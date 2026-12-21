shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform float storm=0.;
varying highp vec2 sheet;
void vertex(){
    sheet=VERTEX.xz;
}
void fragment(){
    float t=UV.y;
    float age=UV2.y;
    float power=UV2.x;
    float broad=texture(grain,sheet*.26+vec2(.01,.043)*TIME).r;
    float grains=texture(grain,sheet*.79+vec2(.03,-.04)*TIME+broad*.08).r;
    float jitter=(broad-.5)*.23+(grains-.5)*(.17+.09*age);
    float x=abs(UV.x*2.-1.);
    float edge=.65+.14*t+jitter;
    float outer=1.-smoothstep(.018,.19+.06*age,abs(x-edge));
    float lip=1.-smoothstep(.012,.045,abs(x-edge-.117));
    float boil=(1.-smoothstep(.025,.48,x))*smoothstep(.25,.47,t);
    float foam=smoothstep(.29,.68,broad*.46+grains*.54);
    float breaking=(outer*(.56+.7*foam)+lip*.37*foam+boil*foam*.72);
    float fade=smoothstep(.0,.092,t)*(1.-smoothstep(.23,1.,age));
    ALPHA=clamp(breaking*fade*power,.0,.88);
    ALBEDO=mix(vec3(.23,.73,.78),vec3(.94,.995,.99),.19+.81*foam)*(1.-storm*.13);
}
