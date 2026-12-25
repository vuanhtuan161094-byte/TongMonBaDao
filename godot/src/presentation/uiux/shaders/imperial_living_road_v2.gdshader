shader_type canvas_item;
render_mode unshaded, blend_mix;
// Only applied to inset source road patches, not roofs, water or gameplay.
uniform float wetness=0.0;
uniform float snow_cover=0.0;
uniform float daylight=1.0;
uniform float phase=0.0;
uniform float motion=1.0;
varying vec2 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,0.0,1.0)).xy;}
void fragment(){
    vec2 p=UV;
    float e=smoothstep(0.0,0.16,p.x)*smoothstep(0.0,0.16,1.0-p.x)*smoothstep(0.0,0.16,p.y)*smoothstep(0.0,0.16,1.0-p.y);
    vec2 q=world_pos*0.026;
    float n=sin(q.x+sin(q.y*0.83))*cos(q.y*1.16+cos(q.x*0.46));
    float pool=smoothstep(0.18,0.70,n);
    float ripple=pow(0.5+0.5*sin(q.x*3.1+q.y*5.1-phase*2.8*motion),9.0);
    vec3 wet=mix(vec3(0.16,0.24,0.24),vec3(0.55,0.68,0.74),pool*0.7+ripple*pool*0.13);
    wet*=mix(0.55,1.0,daylight);
    vec3 tint=mix(wet,vec3(0.88,0.92,0.93),snow_cover);
    COLOR=vec4(tint,e*clamp(wetness*(0.12+0.27*pool)+snow_cover*(0.24+0.32*pool),0.0,0.65));
}