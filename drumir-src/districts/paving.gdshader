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
varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}

void fragment() {
	vec2 st = world*.33;
	vec3 ground = texture(field,world*.126).rgb;
	vec3 tile = texture(flags,st).rgb;
	vec2 rough = texture(bumps,st).rg - .5;
	vec2 layout = texture(plot, UV+rough*.014).rg;
	float road = max(room,smoothstep(.22,.77,layout.r + (ground.r-.4)*.36));
	vec3 yard = (ground*1.36 + .19) * tint;
	vec3 stones = (tile*1.44 + .065) * dust;
	if (climate == 1) {
		// Blue-white powder, with a colder wind-polished stone road.
		yard = vec3(.51,.66,.82)*(.91 + .25*rough.y + .21*ground.b);
		stones = (tile.b*.93 + .22)*vec3(.69,.78,.9);
	} else if (climate == 2) {
		// Let fissures glow only in exposed patches outside buildings.
		float fissure = 1.-smoothstep(.0,.018,abs(ground.g-.326+rough.y*.045));
		EMISSION = vec3(.91,.116,.017)*fissure*(1.-road);
		yard = vec3(.42,.29,.26)*(.33 + ground.g);
	} else if (climate == 3) {
		yard = vec3(.21,.26,.33)*(.42 + ground.b);
	} else if (climate == 4) {
		yard = vec3(.39,.399,.52)*(.5 + ground.g);
	}
	vec3 c = mix(yard,stones,road);
	ALBEDO = c*(1.-.49*layout.g);
	ROUGHNESS = .91-road*.19;
	NORMAL_MAP = vec3(.5+rough,1.);
	NORMAL_MAP_DEPTH = .71;
}
