shader_type canvas_item;
uniform float phase=0.0;
uniform vec4 deep : source_color = vec4(0.075,0.30,0.29,1.0);
uniform vec4 shallow : source_color = vec4(0.38,0.57,0.42,1.0);
uniform vec4 glint : source_color = vec4(0.65,0.83,0.70,1.0);
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void fragment(){
 vec2 p=UV;float center=.5 + .045*sin(p.x*10.0);
 float edge=abs(p.y-center)/(.40+.045*sin(p.x*8.0+1.0));
 float aa=1.0-smoothstep(.96,1.0,edge);
 float depth=1.0-smoothstep(.13,.94,edge);
 vec2 flow=vec2(p.x*13.0-phase*.45,p.y*19.0);
 float n=noise(flow);
 float ripple=sin(p.y*150.0+n*4.5+p.x*19.0-phase*1.9);
 float streak=smoothstep(.88,.99,ripple)*smoothstep(.48,.84,noise(vec2(flow.x*2.9,flow.y*.47)))*.22;
 float caustic=pow(max(0.0,sin((p.x*56.0+p.y*85.0)+n*7.0+phase)),12.0)*.10*(1.0-depth);
 vec3 col=mix(shallow.rgb,deep.rgb,depth);
 col*=.91+n*.17;
 col=mix(col,glint.rgb,streak+caustic);
 col=mix(col,vec3(.49,.68,.52),smoothstep(.92,.985,edge)*.4);
 COLOR=vec4(col,aa);
}
