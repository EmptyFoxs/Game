shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D stone : source_color, repeat_enable,filter_linear_mipmap;
uniform sampler2D stone_n : hint_normal, repeat_enable,filter_linear_mipmap;
uniform sampler2D stone_arm : repeat_enable,filter_linear_mipmap;
uniform sampler2D brick : source_color, repeat_enable,filter_linear_mipmap;
uniform sampler2D brick_n : hint_normal, repeat_enable,filter_linear_mipmap;
uniform sampler2D brick_arm : repeat_enable,filter_linear_mipmap;
uniform int surface_id=0;
varying vec3 position_world;
varying vec3 normal_world;
varying vec3 dye;
void vertex(){
 position_world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normal_world=(MODEL_MATRIX*vec4(NORMAL,0.)).xyz;
 dye=COLOR.rgb;
}
void fragment(){
 vec3 n=normalize(normal_world);
 vec3 p=position_world;
 vec3 a=abs(n);
 bool top=a.y>max(a.z,a.x);
 vec2 coord=top?p.xz:(a.z>a.x?vec2(p.x,-p.y):vec2(p.z,-p.y));
 vec2 uv=coord*.424;
 vec3 flecks=texture(stone,uv).rgb;
 vec3 slope=texture(stone_n,uv).xyz*2.0-1.0;
 vec3 attr=texture(stone_arm,uv).rgb;
 float warmth=smoothstep(.035,.165,dye.r-dye.b);
 vec3 granite=mix(vec3(.58,.625,.688),vec3(.94,.826,.704),warmth);
 vec3 diffuse=mix(dye,dye*granite*flecks*2.07,.85);
 if(surface_id==1 && !top){
  float face_weight=smoothstep(.1,.79,1.0-n.y*n.y)*(.77-warmth*.46);
  vec3 blocks=texture(brick,coord*.303).rgb;
  diffuse=mix(diffuse,blocks*granite*.94,face_weight);
  slope=mix(slope,texture(brick_n,coord*.303).xyz*2.-1.,face_weight);
  attr=mix(attr,texture(brick_arm,coord*.303).rgb,face_weight);
 }
 float metal=surface_id==2?1.0:0.0;
 if (surface_id==3) {diffuse=dye*mix(.68,1.36,flecks.g);}
 if (surface_id==2) {diffuse=dye*(.7+flecks.r);}
 float edge=smoothstep(-.16,1.0,p.y);
 float damp=surface_id==0?smoothstep(-1.92,-1.27,p.y+flecks.r*.23):edge;
 vec3 t=top?vec3(1.,0.,0.):(a.z>a.x?vec3(1.,0.,0.):vec3(0.,0.,1.));
 vec3 bin=top?vec3(0.,0.,1.):vec3(0.,1.,0.);
 float detail=surface_id==3?.048:mix(.44,.13,metal);
 vec3 projected=mat3(VIEW_MATRIX)*(t*slope.x+bin*slope.y)*detail;
 NORMAL=normalize(NORMAL+projected);
 ALBEDO=diffuse*mix(.63,1.,damp)*mix(.72,1.,attr.r);
 ROUGHNESS=clamp(mix(attr.g*.9,.4,metal)*mix(.5,1.,damp),.21,.89);
 METALLIC=metal*.7;
 SPECULAR=.35;
 AO=attr.r*mix(.73,1.,damp);
}
