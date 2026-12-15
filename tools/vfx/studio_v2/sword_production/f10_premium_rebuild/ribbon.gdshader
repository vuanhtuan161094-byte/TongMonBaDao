shader_type canvas_item;
render_mode blend_add, unshaded;
uniform float clock=0.0;
uniform float power=1.0;
uniform float variant=0.0;
void fragment(){
 float u=UV.x;float v=UV.y;
 float d=abs(v-0.5-0.06*sin(u*30.0-clock*7.0+variant));
 float edge=exp(-pow(d/0.21,2.0));
 float core=exp(-pow(d/0.043,2.0));
 float flow=0.6+0.4*sin(u*42.0-clock*10.0+variant*1.5);
 float wisps=exp(-pow((v-0.5-0.29*sin(u*18.0-clock*5.0))/0.035,2.0));
 float envelope=smoothstep(0.0,0.15,u)*(1.0-smoothstep(0.76,1.0,u));
 vec3 rgb=mix(vec3(0.26,0.27,1.0),vec3(0.42,0.90,1.0),flow)*edge+vec3(0.80,0.95,1.0)*core;
 COLOR=vec4(clamp(rgb,0.0,1.0),power*envelope*(edge*0.38+core*0.5+wisps*0.22));
}