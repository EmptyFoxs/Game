shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec3 sea_light = vec3(1.);
uniform vec3 glint = vec3(0.);
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec2 world_xz;

void vertex(){
    world_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}

void fragment(){
    // The sea follows the character. The waves stay in world space.
    highp vec2 p=world_xz;
    float t=TIME;
    vec2 q=mat2(vec2(.82,.57),vec2(-.57,.82))*p;
    float swell=texture(grain,p*.025+vec2(-.011,.008)*t).r-.5;
    vec2 wind=vec2(.041,.094)*t;
    float wave=texture(grain,q*vec2(.094,.31)+wind+swell*.17).r-.5;
    float chop=texture(grain,p*vec2(.26,.17)-wind.yx*.71+wave*.15).r-.5;
    float ripple=texture(grain,q*vec2(.39,.92)+wind.yx+vec2(wave,chop)*.27).r-.5;
    vec2 slope=vec2(wave+.44*ripple,chop*.78+.32*ripple);
    float shoal=clamp(.38+1.12*swell+.6*wave+.2*ripple,0.,1.);
    vec3 col=mix(vec3(.006,.045,.089),vec3(.014,.226,.255),shoal);
    float crest=wave+.58*chop+.39*ripple;
    float foam=smoothstep(.355,.55,crest);
    float sheen=smoothstep(.058,.39,crest);
    col+=vec3(.051,.14,.17)*sheen+vec3(.39,.61,.62)*foam;
    // Reflected sunlight spreads with roughness, fading toward the horizon.
    float lane=1.-smoothstep(.02,.38,abs(VIEW.x+.11+.32*slope.y));
    vec3 reflected=glint*mix(.08,1.,lane)*(.075+.75*sheen+.71*foam);
    float sky=smoothstep(.03,.44,VIEW.y+slope.x*.75);
    vec3 water=(col+sky*vec3(.04,.081,.103))*sea_light+reflected;
    ALBEDO=OUTPUT_IS_SRGB?sqrt(water):water;
}
