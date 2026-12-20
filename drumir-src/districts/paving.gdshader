shader_type spatial;
render_mode cull_back;

uniform sampler2D plot : filter_linear, repeat_disable;
uniform sampler2D field : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D flags : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D bumps : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 tint : source_color;
uniform vec3 dust : source_color;
uniform float room;
uniform int climate;
uniform bool boardwalk;
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}

void fragment() {
	vec2 st = world*(boardwalk?vec2(.262,.416):vec2(.328));
	vec3 ground = texture(field,world*.126).rgb;
	vec3 tile = texture(flags,st).rgb;
	vec2 rough = texture(bumps,st).rg - .5;
	vec2 layout = texture(plot, UV+rough*.014).rg;
	float road = max(room,smoothstep(.22,.77,layout.r + (ground.r-.4)*.36));
	vec3 yard = (ground*1.237 + .163) * tint;
	vec3 stones = (tile*1.269 + .076) * dust;
	if (climate == 1) {
		// Blue-white powder, with a colder wind-polished stone road.
		yard = vec3(.51,.66,.82)*(.91 + .25*rough.y + .21*ground.b);
		stones = (tile.b*.93 + .22)*vec3(.69,.78,.9);
	} else if (climate == 2) {
		// Let fissures glow only in exposed patches outside buildings.
		float fissure = 1.-smoothstep(.0,.022,abs(ground.g-.326+rough.y*.045));
		float heat=.81+.228*sin(TIME*1.328+world.x*.81+world.y*.53);
		EMISSION = vec3(.91,.116,.017)*fissure*(1.-road)*heat;
		yard = vec3(.42,.29,.26)*(.33 + ground.g);
	} else if (climate == 3) {
		yard = vec3(.21,.26,.33)*(.42 + ground.b);
	} else if (climate == 4) {
		yard = vec3(.39,.399,.52)*(.5 + ground.g);
	}
	// Worn kerb stones and seams are evaluated from the same road mask.
	// Keep contact shade and edge wear independent of sun angle.
	float edge = 4.*road*(1.-road);
	float wear = mix(.72,1.23,tile.g);
	vec3 c = mix(yard,stones,road);
	if (boardwalk) {
		float seam=abs(fract(st.y*5.)-.5);
		c*=1.-road*.172*smoothstep(.439,.498,seam);
	}
	c*=1.-edge*.196*wear;
	ALBEDO = c*(1.-.536*layout.g);
	AO=1.-.436*layout.g;
	ROUGHNESS = .946-road*(.147+tile.r*.161);
	NORMAL_MAP = vec3(.5+rough,1.);
	NORMAL_MAP_DEPTH = .71;
}
