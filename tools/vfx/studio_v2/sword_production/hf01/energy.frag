#version 330
in vec2 uv;
in vec4 dye;
uniform sampler2D src, jade, silk;
uniform int mode;
uniform float clock, phase;
out vec4 rgba;
float bell(float x){return exp(-x*x);}
void main(){
 vec4 p=texture(src,uv);
 float u=uv.x,v=uv.y,x=u*2.-1.,y=v*2.-1.;
 float f=dye.a;
 vec3 h=dye.rgb;
 if(mode==0){rgba=vec4(p.rgb*h*p.a*f,p.a*f);return;}
 if(mode==1){rgba=vec4(h*p.rgb*f*p.a,0);return;}
 if(mode==2){
  float r=x*x+y*y;
  rgba=vec4(h*(exp(-5.*r)-.00674)*f,0);return;
 }
 if(mode==3){
  // F19 layered blade: preserve the painted edge, derive travelling light from luma.
  float lum=dot(p.rgb,vec3(.2126,.7152,.0722));
  float band=bell((v-fract(clock*1.6+phase))/.117);
  float spine=bell(x*32.)*smoothstep(.28,.42,v);
  float glint=pow(lum,3.)*(.35+band)+spine*.43;
  float a=p.a*f;
  rgba=vec4(a*(p.rgb*mix(h,vec3(1),.60)+h*(.23+glint)+vec3(.41)*glint),a*.86);return;
 }
 vec2 st=vec2(u*1.47-clock*.94+phase,v*.65+phase);
 float n=texture(jade,st).b;
 float j=texture(jade,vec2(u*2.+clock*.32+phase,v*.39)).r;
 if(mode==4){
  // Moving silk filaments inside independently tapered geometry.
  float z=y+(.35*n+.19*j-.27)*sin(3.14159*u);
  float k=texture(silk,vec2(u*.84+.16*sin(phase-clock*3.),.5+.43*z)).b;
  float density=bell(z*1.95)*(.26+.61*n+.39*j);
  float ridge=bell((z+.09*sin(19.*u+clock*8.+n*3.))*15.);
  float fibers=pow(.5+.5*sin(33.*z+18.*n+4.*j+6.*u-clock*7.),8.);
  float body=(density+.75*k)*max(0.,1.-y*y);
  vec3 col=h*(.46*body+body*fibers*.76+ridge*.4)+vec3(.80,.92,1.)*(.56*k+.45*ridge)*density;
  rgba=vec4(col*f,clamp(body*.38*f,0.,1.));return;
 }
 if(mode==5){
  // Raised pressure surface, UV spans circumference and cross-section.
  float z=v-.64+.11*sin(u*44.+clock*9.)+.22*(n-.5);
  float a=smoothstep(.11,.71,n*.57+.31*cos(u*53.+v*4.)+j*.56);
  float crest=bell(z*14.)*a;
  float mist=sin(3.14159*v)*(.05+.74*a)*(.32+.78*j);
  rgba=vec4((h*(mist*.76+crest)+vec3(.65)*crest)*f,mist*f*.62);return;
 }
 if(mode==6){
  float r=length(vec2(x,y)),a=atan(y,x);
  if(r>.975)discard;
  float d=r+.012*sin(a*11.+r*27.+phase)+.018*(n-.5);
  float veins=texture(silk,vec2(a/6.283185+phase,d)).g;
  float petal=.32+.41*abs(cos(4.*a));
  float val=bell((d-petal)*100.)+bell((d-.84)*138.)+bell((d-.81)*210.);
  val+=.55*bell((d-petal*.69)*87.)+.85*bell((d-.92)*110.)*step(.1,cos(72.*a));
  float sweep=pow(.5+.5*cos(3.*a-6.*clock),5.);
  rgba=vec4((h*(val*(.50+.5*sweep)+veins*.21)+vec3(.34)*sweep*val)*f*(1.-smoothstep(.92,.975,r)),0);return;
 }
 // M06: real skinned surfaces. Scale rows with offset half-drop repeat.
 float row=floor(v*22.);
 vec2 tile=vec2(fract(u*15.+mod(row,2.)*.5),fract(v*22.))-.5;
 float edge=bell((length(vec2(tile.x+.21,tile.y*.86))-.48)*20.);
 vec3 tint=h;
 if(mode==7) tint+=vec3(.44,.43,.26)*edge*smoothstep(.16,.23,u)*(1.-smoothstep(.72,.96,u));
 if(mode==8) tint*=.65+.45*pow(.5+.5*cos(64.*v+sin(u*6.)),4.);
 if(mode==7){
  float gill=bell((u-.198+.047*cos(6.28*v))/.008);
  tint=mix(tint,vec3(.52,.12,.08),.51*gill);
  tint+=vec3(.28,.24,.20)*bell((v-.65-.07*cos(u*12.))/.081);
  tint+=vec3(.55,.51,.22)*pow(abs(2.*v-1.),10.);
 }
 rgba=vec4(tint*f,f);
}
