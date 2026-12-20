shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec2 world_xz;
void vertex(){world_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float field(vec2 p,float t){
    return sin(p.x*1.3+t*.81+sin(p.y*1.7+t))*cos(p.y*2.44+p.x*.72+t)
      +.47*sin(p.y*4.9-p.x*.9+t*2.2+sin(p.x*2.3))+.29*cos(p.x*5.-p.y*7.7+t*2.);
}
void fragment(){
    vec2 p=world_xz;
    float t=TIME*.85;
    float f=field(p,t);
    float h=field(p*.135,t*.23);
    vec3 col=mix(vec3(.009,.051,.092),vec3(.014,.22,.239),clamp(.38+.24*h+.11*f,0.,1.));
    float l=smoothstep(.83,1.42,f)*smoothstep(.15,.83,field(p*.68+1.5,-t));
    col+=vec3(.13,.41,.42)*l+vec3(.28,.58,.61)*smoothstep(1.38,1.62,f);
    ALBEDO=col;
}
