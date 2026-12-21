shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

// One skinned draw for enamel, chased gold, cut stones and sewn leather.
// The class colours also follow changes made in the armourer's fitting room.
uniform vec3 gilt : source_color = vec3(.99,.735,.365);
uniform vec3 steel : source_color = vec3(.67,.72,.8);
uniform vec3 cloth : source_color = vec3(.69,.134,.18);
uniform vec3 stone : source_color = vec3(.991,.544,.112);
uniform float charge = 0.;
varying vec3 tint;
varying vec2 finish;

void vertex(){
    finish=UV;
    tint=COLOR.rgb;
}

void fragment(){
    vec3 color = tint;
    float slot=finish.x;
    float value=finish.y;
    float metal=.62;
    float gloss=.38;
    if(!FRONT_FACING) NORMAL=-NORMAL;
    float rim=pow(1.-clamp(dot(normalize(NORMAL),normalize(VIEW)),.0,1.),2.4);
    vec3 light=vec3(.0);
    if(slot<.5){
        color=gilt;
    }else if(slot<1.5){
        color=steel;
        gloss=.442;
    }else if(slot<2.5){
        color=cloth;
        metal=.14;
        gloss=.71;
    }else if(slot<3.5){
        float flicker=.953+.047*sin(TIME*3.1+VERTEX.y*4.2);
        color=stone;
        metal=.27;
        gloss=.21;
        light=stone*(.36+charge*1.25)*flicker;
    }else if(slot<4.5){
        metal=.07;
        gloss=.84;
    }else if(slot<5.5){
        metal=.31;
        gloss=.33;
        color=cloth;
        light=cloth*.07;
    }else{
        gloss=.49;
        metal=.41;
    }
    color*=value;
    ALBEDO=color;
    EMISSION=light*value+color*(.064+rim*.17)*metal;
    RIM=.31*metal;
    RIM_TINT=.38;
    ROUGHNESS=gloss;
    METALLIC=metal;
    SPECULAR=.43;
}
