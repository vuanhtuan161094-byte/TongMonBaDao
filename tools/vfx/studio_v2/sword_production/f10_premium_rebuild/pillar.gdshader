shader_type canvas_item;
render_mode blend_add, unshaded;
uniform float age=0.0;
void fragment(){
 float y=UV.y;float d=abs(UV.x-0.5);
 float width=0.07+0.18*pow(y,2.0);
 float shaft=exp(-pow(d/width,2.0));
 float core=exp(-pow(d/(width*0.28),2.0));
 float fil=exp(-pow((UV.x-0.5-sin(y*19.0-age*17.0)*width*0.7)/0.015,2.0));
 float envelope=smoothstep(0.0,0.06,y)*(1.0-smoothstep(0.94,1.0,y));
 float fade=(1.0-smoothstep(0.13,1.0,age))*smoothstep(0.0,0.08,age);
 COLOR=vec4(clamp(vec3(0.38,0.39,1.0)*shaft+vec3(0.91,0.97,1.0)*core+vec3(0.32,0.84,1.0)*fil,0.0,1.0),fade*envelope*(shaft*0.46+core*0.85+fil*0.45));
}