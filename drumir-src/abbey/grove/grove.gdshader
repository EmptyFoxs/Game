shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

// UV.x selects foliage, stone or bark. UV.y is the freedom of a leaf or blade
// to bend. Individually rooted plants follow one continuous gust field.
uniform sampler2D variation : repeat_enable, filter_linear_mipmap;
uniform sampler2D bark_photo : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D bark_n : hint_normal, repeat_enable, filter_linear_mipmap;
varying vec3 place;
varying vec3 outward;
void vertex() {
	place = VERTEX;
	outward = NORMAL;
	float gust = sin(TIME*1.13 + VERTEX.x*.76 + VERTEX.z*.87);
	float ripple = sin(TIME*2.35 + 2.7*VERTEX.x + VERTEX.y*1.8);
	VERTEX.xz += (gust*.036 + ripple*.018)*vec2(1.,.45)*UV.y;
}
void fragment() {
	vec3 paint = COLOR.rgb;
	float grit = 0.;
	float leaf = 1. - step(.24,UV.x);
	if (UV.x>.74){
		vec2 bark_uv = UV2 * vec2(.56,.4);
		vec3 brown=texture(bark_photo,bark_uv).rgb;
		vec3 gnarl=texture(bark_n,bark_uv).rgb-.5;
		paint *= pow(max(brown,vec3(.009)),vec3(.45))*1.94;
		NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(gnarl.x,gnarl.y,gnarl.x)*.74);
		float bark = texture(variation,UV2 * vec2(2.0, .36)).r;
		float grain = texture(variation,UV2 * vec2(5.0, .98)).r;
		grit = (bark-.5)*.8 + (grain-.5)*.52;
		float lichen = smoothstep(.56,.72,bark*.6+grain*.4) * smoothstep(-.31,1.,outward.y);
		paint = mix(paint,vec3(.47,.48,.32),lichen*.65);
	} else if (UV.x>.24){
		vec2 tilt = vec2(place.x+place.z*.2+place.y*.63,place.z+.86*place.y);
		float strata = texture(variation,tilt*.42).r;
		float pits = texture(variation,tilt*2.5).r;
		grit = (strata-.5)*.82 + (pits-.5)*.52;
		float moss = smoothstep(.48,.71,strata*.63+pits*.37) * smoothstep(.25,.94,outward.y);
		paint = mix(paint,vec3(.24,.295,.155),moss*.82);
	} else {
		grit = (texture(variation,place.xz*2.7+place.y*.8).r-.5)*.58;
	}
	paint *= 1.+grit;
	ALBEDO = OUTPUT_IS_SRGB ? paint : pow(paint,vec3(2.2));
	ROUGHNESS = clamp(.83 + grit*.33 + min(place.y*.19,0.),.42,1.);
	SPECULAR = .26;
	EMISSION = ALBEDO * leaf * .13;
}
