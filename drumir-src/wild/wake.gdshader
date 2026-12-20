shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
void fragment(){
  float x=abs(UV.x-.5)*2.;
  float edge=.19+.83*UV.y+.05*sin(30.*UV.y-6.*TIME);
  float mask=1.-smoothstep(.025,.24,abs(x-edge));
  ALPHA=mask*.82*smoothstep(.055,.34,UV.y)*(1.-smoothstep(.6,.99,UV.y))*(.65+.35*sin(107.*UV.y-12.*TIME+10.*x));
  ALBEDO=vec3(.58,.91,.92);
}
