shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

// One skinned draw for enamel, chased gold, cut stones and sewn leather.
// The class colours also follow changes made in the armourer's fitting room.
uniform vec3 gilt : source_color = vec3(.99,.735,.365);
uniform vec3 steel : source_color = vec3(.67,.72,.8);
uniform vec3 cloth : source_color = vec3(.69,.134,.18);
uniform vec3 stone : source_color = vec3(.991,.544,.112);
uniform bool campaign34=false;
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
    if(slot>6.5){
        vec2 st=tint.rg;
        vec2 pattern=vec2(st.x*13.,st.y*4.);
        vec2 f=abs(fract(pattern)-.5);
        float aa=max(.022,.53*length(fwidth(pattern)));
        float braid=1.-smoothstep(.039,.039+aa,abs(f.x+f.y-.37));
        float facing=smoothstep(.06,.09,st.x)*(1.-smoothstep(.91,.94,st.x));
        float trim=1.-smoothstep(.012,.027,abs(st.y-.796));
        float cuff=1.-smoothstep(.085,.104,abs(st.y-.793));
        float fold=.5+.5*cos(st.x*50.+st.y*1.7);
        float edge=1.-smoothstep(.008,.024,abs(st.y-.13));
        float woven=sin(st.x*385.)*cos(143.*st.y)*clamp(1.-fwidth(st.x)*102.,0.,1.);
        vec3 textile=slot<7.5 ? cloth : (slot<8.5 ? steel : vec3(.39,.19,.096));
        textile*=(.53+.32*fold+.11*woven+.13*braid)*(.70+.30*facing);
        metal=slot<7.5?.105:(slot<8.5?.65:.15);
        gloss=slot<7.5?.79:(slot<8.5?.36:.69);
        float band=max(edge*.58,max(trim*.7,braid*cuff));
        color=mix(textile*(1.-.4*cuff),gilt*.89,band);
        metal=mix(metal,.73,band);
        gloss=mix(gloss,.34,band);
    }else if(slot<.5){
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
    if(campaign34){
        if(slot<.5) color=mix(color,vec3(.32,.23,.15),.53);
        if(slot>2.5 && slot<3.5) light*=.58;
        gloss+=.07*metal;
    }
    color*=value;
    ALBEDO=color;
    EMISSION=light*value+color*(.064+rim*.17)*metal*(campaign34?.39:1.);
    RIM=(campaign34?.17:.31)*metal;
    RIM_TINT=.38;
    ROUGHNESS=gloss;
    METALLIC=metal;
    SPECULAR=.43;
}
