shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
uniform sampler2D frame_tex: hint_screen_texture, filter_linear_mipmap,repeat_disable;
uniform sampler2D z_tex:hint_depth_texture,filter_nearest,repeat_disable;
uniform float density=0.32;
uniform vec3 haze=vec3(.73,.80,.85);
uniform float focus=15.0;
uniform float speckle=0.0;
void vertex(){ POSITION=vec4(VERTEX.xy,1.0,1.0); }
vec3 point(vec2 uv,mat4 ip){
    float z=textureLod(z_tex,uv,0.0).r;
    vec4 p=ip*vec4(vec3(uv,z)*2.-1.,1.);
    return p.xyz/p.w;
}
float luma(vec3 x){return dot(x,vec3(.2126,.7152,.0722));}
void fragment(){
    vec2 uv=SCREEN_UV;
    vec3 pos=point(uv,INV_PROJECTION_MATRIX);
    vec3 wp=(INV_VIEW_MATRIX*vec4(pos,1.)).xyz;
    float dist=-pos.z;
    vec2 uv1=1./VIEWPORT_SIZE;
    vec3 norm=normalize(cross(dFdx(pos),dFdy(pos)));
    if(norm.z<0.)norm=-norm;
    float shade=0.;
    float r=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))));
    float angle=r*6.283185;
    vec2 v=vec2(cos(angle),sin(angle));
    for(int i=0;i<16;i++){
        float rad=(float(i)+1.)*.0625;
        vec2 s=uv+v*uv1*(2.+rad*rad*VIEWPORT_SIZE.y*.063*focus/max(dist,1.));
        vec3 delta=point(s,INV_PROJECTION_MATRIX)-pos;
        float d=length(delta);
        float ao=max(0.,dot(norm,delta)/max(d,.001)-.14);
        shade+=ao*(1.-smoothstep(.06,1.12,d));
        v=mat2(vec2(-.73737,.67549),vec2(-.67549,-.73737))*v;
    }
    vec3 src=textureLod(frame_tex,uv,0.).rgb;
    vec3 blur=textureLod(frame_tex,uv,1.55).rgb;
    vec3 mid=textureLod(frame_tex,uv,3.).rgb;
    vec3 low=textureLod(frame_tex,uv,5.).rgb;
    vec3 c=src+clamp((src-blur)*.32+(blur-mid)*.09,vec3(-.052),vec3(.052));
    c*=1.-min(.62,shade*.175);
    float t=luma(c);
    c=mix(vec3(t),c,1.08);
    c=(c-.38)*1.09+.385;
    c+=vec3(-.017,.015,.045)*(1.-smoothstep(.055,.41,t));
    c*=mix(vec3(.87,.97,1.06),vec3(1.09,1.015,.91),smoothstep(.09,.69,t));
    vec3 glow=max(mid-vec3(.58,.52,.45),vec3(0.))*.39+max(low-vec3(.38,.34,.30),vec3(0.))*.36;
    c+=glow*.52;
    float shafts=.45+.21*cos(uv.x*22.+uv.y*10.)+.17*cos(uv.x*46.+uv.y*21.)+.08*sin(uv.x*137.+uv.y*62.5);
    float fog=smoothstep(focus*.94,focus*1.72,dist)*density;
    float rays=pow(max(0.,1.0-length((uv-vec2(.21,0.))*vec2(1.17,.82))),1.65);
    c=mix(c,haze,fog);
    c+=vec3(1.,.819,.488)*rays*(.044+shafts*.19);
    c=max(c,vec3(0.));
    c=c/(1.+.66*max(c-.675,vec3(0.)));
    vec2 vig=(uv-.5)*vec2(1.17,1.);
    c*=1.0-.50*dot(vig,vig);
    ALBEDO=clamp(c+(r-.5)*.003,vec3(.007),vec3(1.));
}
