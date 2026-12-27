shader_type spatial;
render_mode cull_disabled;
uniform sampler2D wood:repeat_enable,filter_linear_mipmap;
uniform sampler2D stone:repeat_enable,filter_linear_mipmap;
uniform sampler2D rough:hint_normal,repeat_enable,filter_linear_mipmap;
uniform vec2 hero;
uniform vec4 followers=vec4(0.);
uniform vec2 goal=vec2(200.);
uniform vec3 mood=vec3(1.);
varying vec3 world;
varying vec2 atlas;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if (UV.x>6.8 && UV.x<7.2) VERTEX.x+=sin(TIME*1.8+world.x*2.1+world.z*.87)*min(VERTEX.y*.104,.069);
	if (UV.x>5.8 && UV.x<6.2) VERTEX.z+=sin(TIME*2.1+world.x*1.1+world.y*2.3)*.038;
	vec3 face=abs(NORMAL);
	atlas=face.y>max(face.x,face.z)?VERTEX.xz:vec2(face.z>face.x?VERTEX.x:VERTEX.z,-VERTEX.y);
}

// Connect the silhouettes to the original opening. Project halfway up
// the body so the head and the boots stay in view when the camera moves.
bool corridor(vec2 p, vec2 end_point) {
	float k=clamp(dot(p,end_point)/max(.001,dot(end_point,end_point)),0.,1.);
	vec2 gap=p-end_point*k;
	return dot(gap,gap)<2.86;
}

void fragment(){
	vec3 ray=normalize(CAMERA_POSITION_WORLD-world);
	vec2 ground=world.xz-ray.xz*max(0.,world.y-.52)/max(.1,ray.y);
	if(world.y>.28 && (distance(ground,hero)<1.69 || distance(ground,goal)<1.81)){
		discard;
	}
	if(world.y>.28 && any(notEqual(followers,vec4(0.)))){
		vec2 group=world.xz-hero-ray.xz*max(0.,world.y-1.02)/max(.1,ray.y);
		if(dot(group,group)<64. && (corridor(group,followers.xy) || corridor(group,followers.zw))){
			discard;
		}
	}
	int kind=int(UV.x+.5);
	vec3 c=COLOR.rgb;
	float gloss=.0;
	vec3 light=vec3(.0);
	if(kind<=3){
		vec3 grain=kind==1?texture(wood,atlas*.48).rgb:texture(stone,atlas*.34).rgb;
		c*=clamp(.57+grain*1.1,vec3(.58),vec3(1.13));
		vec2 bump=texture(rough,atlas*.43).rg-vec2(.5);
		NORMAL=normalize(NORMAL+vec3(bump*(kind==0?.51:.23),0.));
	}
	if(kind==3){
		float tile=fract(atlas.x*2.04+floor(atlas.y*1.96)*.5);
		c*=.77+.23*smoothstep(.019,.074,tile);
	}
	if(kind==4 || kind==5){
		light+=c*(kind==4?.42+.055*sin(TIME*4.2+world.x*2.):.19);
		c*=.66;
	}
	if(kind==7){
		vec3 leaf=texture(rough,world.xz*.87).rgb;
		c*=.71+.53*leaf.g;
		NORMAL=normalize(NORMAL+vec3((leaf.rg-.5)*.62,.0));
	}
	if(kind==8){
		vec2 wave=texture(rough,atlas*.23+vec2(.16*TIME,.052*TIME)).rg-vec2(.5);
		NORMAL=normalize(NORMAL+vec3(wave*.29,.0));
		gloss=.28;
	}
	ALBEDO=(OUTPUT_IS_SRGB?c:c*c)*mood;
	EMISSION=light;
	ROUGHNESS=kind==2?.479:.879-gloss;
	SPECULAR=.24;
	METALLIC=kind==2?.32:0.;
}
