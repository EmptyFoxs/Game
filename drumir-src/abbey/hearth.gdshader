shader_type spatial;
render_mode blend_mix,depth_draw_never,unshaded,cull_disabled,fog_disabled;
uniform sampler2D turbulence:repeat_enable,filter_linear;
uniform float glow22=0.8;
uniform float offset=0.0;
void vertex(){
 vec3 wp=MODEL_MATRIX[3].xyz;
 mat4 orient=mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],vec4(wp,1.0));
 MODELVIEW_MATRIX=VIEW_MATRIX*orient;
}
void fragment(){
 float time=TIME*.69+offset;
 vec2 p=vec2(UV.x-.5,1.-UV.y);
 float n=texture(turbulence,vec2(p.x*.56+offset,p.y*.37-time*.7)).r;
 float n2=texture(turbulence,vec2(p.x*1.34+.061*sin(time),p.y*.85-time)).r;
 float n3=texture(turbulence,vec2(p.x*2.+time*.21,p.y*1.34-time*1.36)).r;
 float high=p.y+p.y*.09*sin(time*8.1);
 high+=.064*sin(14.*p.x+time*2.4+n3*5.)*p.y;
 float flame_x=abs(p.x+(n-.45)*high*.54+high*high*.102);
 float shape=1.-smoothstep(.012,.35,flame_x+.31*high*high);
 float body=shape*(.26+n*.68+n2*.66+n3*.4)-high*.62;
 float tinder=smoothstep(.27,.55,body);
 float core=smoothstep(.58,1.08,body);
 float falloff=smoothstep(.01,.167,p.y)*(1.-smoothstep(.75,1.,p.y));
 // Fade an occluding flame near the lens, independently from the lamp.
 float dist=length(VERTEX);
 float near_fade=smoothstep(1.7,5.8,dist);
 ALPHA=falloff*tinder*glow22*mix(.24,1.,near_fade);
 vec3 ember=mix(vec3(.97,.128,.008),vec3(1.,.71,.13),core);
 float tip=smoothstep(.71,1.21,body+.23*n3);
 ALBEDO=mix(ember,vec3(1.,.966,.704),tip);
 EMISSION=vec3(.21,.125,.029)*core;
}
