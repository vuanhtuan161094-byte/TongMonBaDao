shader_type canvas_item;
render_mode blend_add, unshaded;
uniform int layer=1;
uniform float clock=0.0;
void fragment(){
 vec4 s=texture(TEXTURE,UV);
 float flow=0.78+0.22*sin(UV.x*38.0-clock*13.0+UV.y*8.0);
 float flicker=0.84+0.16*sin(UV.x*17.0+clock*9.0);
 vec3 hue=mix(vec3(0.23,0.29,1.0),vec3(0.62,0.96,1.0),smoothstep(0.1,0.75,UV.x));
 vec3 rgb=mix(hue,vec3(0.92,0.98,1.0),clamp(max(s.r,s.g)*0.82,0.0,1.0));
 float a=s.a*flow;
 if(layer==0){rgb=hue;a*=0.38;}
 if(layer==2){rgb=vec3(0.52,0.37,1.0);a*=flicker*(1.0-smoothstep(0.55,1.0,UV.x));}
 COLOR=vec4(rgb,a)*COLOR;
}