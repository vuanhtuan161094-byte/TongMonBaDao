#version 120
uniform vec2 u_res;
uniform float u_time;
uniform int u_kind;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
float fbm(vec2 p){float s=0.0,a=.5;mat2 m=mat2(.8,.6,-.6,.8);for(int i=0;i<5;i++){s+=noise2(p)*a;p=m*p*2.08+vec2(13.4,7.8);a*=.5;}return s;}
float band(float t,float a,float b,float c,float d){return smoothstep(a,b,t)*(1.0-smoothstep(c,d,t));}
float bell(vec2 p,vec2 scale){vec2 q=p/scale;return exp(-dot(q,q));}
float strand(vec2 p,float w){return exp(-pow(p.y/w,2.0))*exp(-pow(p.x/1.0,2.0));}
void main(){
 vec2 xy=vec2(gl_FragCoord.x/u_res.x*768.0,(1.0-gl_FragCoord.y/u_res.y)*432.0);
 float t=u_time; vec2 p=(xy-vec2(494.0,300.0))/100.0; p.y=-p.y;
 vec2 uv=xy/75.0;float a=0.0;vec3 col=vec3(0.0);
 float n=fbm(uv*2.7+vec2(t*.26,-t*1.1));
 float n2=fbm(uv*4.5+vec2(-t*.4,t*.78)+vec2(n*2.5));
 if(u_kind==0){
  float f=smoothstep(.9,1.65,t);vec2 c=mix(vec2(255,184),vec2(495,260),f);vec2 q=(xy-c)/100.;float tw=fbm(q*4.0+vec2(t*1.9,n*2.0));
  float g=bell(q,vec2(1.5,.70))*.55+bell((xy-vec2(494,300))/100.,vec2(1.2,.30))*band(t,1.45,1.62,1.85,2.45);
  float filament=pow(max(0.,1.-abs(tw-.52)*10.),3.0);a=band(t,.16,.5,1.8,2.65)*g*(.13+n2*.45+filament*.16);col=mix(vec3(.035,.27,.23),vec3(.27,.92,.77),filament*.7+n2*.3);
 }else if(u_kind==1){
  vec2 q=(xy-vec2(463,65))/100.;float cloud=bell(q,vec2(1.7,.60));float turb=fbm(q*4.+vec2(t*.7,n*3.));float storm=band(t,.65,1.05,1.8,2.42);float flash=.58+.42*sin(t*33.);
  a=cloud*storm*smoothstep(.22,.75,turb)*.69;col=mix(vec3(.07,.045,.19),vec3(.65,.51,1.),pow(turb,2.)*flash);float g=bell((xy-vec2(463,294))/100.,vec2(1.65,.34));a+=g*band(t,1.2,1.45,1.72,2.45)*.18*n;col+=vec3(.12,.08,.24)*g;
 }else if(u_kind==2){
  float f=band(t,1.32,1.70,1.96,2.67);vec2 q=p;float rise=max(q.y,0.);float wav=fbm(vec2(q.x*4.+t*.45,q.y*3.7-t*5.));q.x+=.33*(wav-.5)+.14*sin(q.y*5.+t*5.);float fuel=0.;
  for(int i=0;i<5;i++){float z=float(i);float dx=q.x-(z-2.)*.29;float height=.89+.31*sin(z*2.4+t*3.);float shape=exp(-pow(dx/(.25+.14*max(0.,1.-rise)),2.))*exp(-pow((q.y-.30*height)/(.65*height),2.));fuel+=shape*(.7+.3*sin(z*3.1+t*6.));}
  float turb=fbm(vec2(q.x*6.+n*3.,q.y*5.-t*5.));float detail=fbm(vec2(q.x*12.,q.y*10.-t*7.));float den=clamp(fuel*(.35+1.05*turb+.35*detail)-.37,0.,1.);float heat=clamp(den*1.30-rise*.46+.21*turb,0.,1.);a=clamp(den*f*(.64+.32*turb),0.,.92);col=mix(vec3(.30,.035,.012),vec3(1.,.30,.038),smoothstep(.13,.53,heat));col=mix(col,vec3(1.,.84,.35),smoothstep(.52,.88,heat));col=mix(col,vec3(1.,1.,.84),smoothstep(.86,1.,heat)*.55);
  float smoke=bell(vec2(p.x+.21*sin(t*1.7+p.y*2.),p.y-.95),vec2(1.4,1.1))*band(t,1.45,1.95,2.1,2.9)*smoothstep(.31,.75,n)*.25;col=mix(vec3(.16,.09,.07),col,a/(a+smoke+.001));a+=smoke*(1.-a);
 }else if(u_kind==3){
  vec2 q=p;float f=band(t,1.25,1.62,2.25,2.88);float ice=bell(q-vec2(0,.25),vec2(.93,.47));float dust=fbm(q*7.0+vec2(t*.8,-t*1.2));float ripple=sin(17.*length(q*vec2(1.,2.)) - t*8.+n*3.);a=f*ice*(.22+.38*dust+.09*max(0.,ripple));col=mix(vec3(.12,.31,.48),vec3(.61,.91,1.),pow(dust,2.)+.13);
 }else if(u_kind==4){
  vec2 q=p-vec2(-.15,.14);float f=band(t,.32,.93,2.18,2.85);float fog=bell(q,vec2(1.15,.41));float flow=fbm(q*6.+vec2(t*1.4,-t*.5));float wire=pow(max(0.,sin(q.x*20.+q.y*16.+n*2.-t*4.)),12.);a=f*fog*(.13+.20*flow+.14*wire);col=mix(vec3(.075,.08,.26),vec3(.58,.71,.98),wire*.7+flow*.3);
 }else{
  float f=smoothstep(.9,1.72,t);vec2 c=mix(vec2(260,213),vec2(488,258),f);vec2 q=(xy-c)/100.;float curl=fbm(q*4.0+vec2(-t*2.,n*3.));q.y+=.26*sin(q.x*4.-t*3.)+.13*(curl-.5);float plume=bell(q,vec2(1.18,.49));float ink=pow(max(0.,1.-abs(curl-.50)*5.),2.0);a=plume*band(t,.17,.58,2.17,2.88)*(.12+.52*smoothstep(.21,.73,n)+.20*ink);col=mix(vec3(.015,.067,.043),vec3(.35,.68,.38),ink*.72+n*.21);
 }
 gl_FragColor=vec4(clamp(col,0.,1.),clamp(a,0.,.95));
}
