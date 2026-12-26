shader_type spatial;
render_mode cull_disabled;

uniform sampler2D planks : repeat_enable, filter_linear_mipmap;
uniform sampler2D rock : repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : repeat_enable, filter_linear_mipmap;
uniform vec3 visitor = vec3(100.0);
varying vec3 world;
varying vec2 uv_object;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	vec3 n=abs(NORMAL);
	uv_object=(n.y>max(n.x,n.z)?VERTEX.xz:(n.x>n.z?VERTEX.zy:VERTEX.xy))*.46;
}

void fragment(){
	// The furnishings have no collision. Cut a window around the player
	// where a beam or wagon would otherwise hide them from the camera.
	vec3 ray=normalize(CAMERA_POSITION_WORLD-world);
	vec3 offset=world-visitor;
	if(offset.y>.08 && dot(offset.xz,ray.xz)>-.03){
		float dist=length(offset.xz-ray.xz*clamp((offset.y-.15)/max(ray.y,.1),0.0,5.0));
		if(dist<.62 || length(offset.xz)<.48){discard;}
	}
	int k=int(UV.x+.5);
	vec3 paint=COLOR.rgb;
	if(k==0||k==1||k==2){
		vec3 grain=k==1?texture(planks,uv_object).rgb:texture(rock,uv_object).rgb;
		paint*=clamp(.57+grain*1.16,vec3(.59),vec3(1.17));
		vec2 bump=texture(relief,uv_object).rg-vec2(.5);
		NORMAL=normalize(NORMAL+vec3(bump*(k==0?.43:.20),0.0));
	}
	ALBEDO=OUTPUT_IS_SRGB?paint:paint*paint;
	ROUGHNESS=k==2?.48:.88;
	METALLIC=k==2?.42:0.0;
	SPECULAR=.24;
	if(k==4||k==5){
		EMISSION=ALBEDO*(k==4?.48+.052*sin(4.7*TIME+world.x*2.7):.22);
		ALBEDO*=.58;
	}
}
