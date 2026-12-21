shader_type spatial;
render_mode cull_disabled;

uniform sampler2D masonry : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D timber : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D relief : hint_normal, repeat_enable, filter_linear_mipmap;
uniform int district;
uniform vec3 socket;
varying vec2 world;
varying vec3 tint;
varying vec2 local;

void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	local=VERTEX.xz;
	tint=OUTPUT_IS_SRGB?COLOR.rgb*.86:COLOR.rgb*COLOR.rgb;
}
void fragment() {
	float material=UV.x;
	vec3 pigment=tint;
	vec2 rough=texture(relief,world*.452).rg-.5;
	float wear=dot(texture(masonry,world*.421).rgb,vec3(.31,.57,.12));
	float depth=.33;
	float polish=.734;
	if (material>7.5) {
		// Moving ripples on the canal, trapped air on blue ice, and old
		// lava plates floating over the red-hot cracks of the lower gate.
		vec2 water=texture(relief,world*.224+vec2(.023,-.042)*TIME).rg-.5;
		float glint=smoothstep(.067,.168,water.y*.547+rough.x*.31);
		pigment*=.886+.141*wear+water.x*.547;
		pigment+=vec3(.284,.331,.299)*glint;
		rough=mix(water,rough,.32);
		depth=.786;
		polish=.307;
		if (district==11) {
			pigment=mix(vec3(.358,.617,.77),vec3(.89,.982,1.),wear);
			pigment+=vec3(.079,.089,.153)*glint;
		} else if (district==30) {
			EMISSION=vec3(.856,.095,.006)*(.712+glint);
		}
	} else if (material>5.5) {
		pigment*=.856+.43*wear;
	} else if (material>3.5) {
		EMISSION=tint*.254;
		polish=.3;
	} else if (material>1.5) {
		pigment*=.836+.681*wear;
		METALLIC=.323;
		polish=.411;
	} else if (material>.5) {
		vec3 grain=texture(timber,world*vec2(.291,.371)).rgb;
		pigment*=grain*2.136+.312;
	} else {
		pigment*=.562+wear*1.21;
	}
	// Soft contact beneath the three existing foundations at all sun angles.
	vec2 foot=vec2(abs(local.x)-socket.x,local.y+socket.y);
	float contact=min(length(local)-1.13,length(foot)-.641);
	// Pale limestone keeps its texture in direct sun.
	pigment=pigment/(1.+.507*pigment);
	ALBEDO=pigment*mix(.591,1.,smoothstep(-.03,.713,contact));
	ROUGHNESS=polish;
	NORMAL_MAP=vec3(.5+rough,1.);
	NORMAL_MAP_DEPTH=depth;
}
