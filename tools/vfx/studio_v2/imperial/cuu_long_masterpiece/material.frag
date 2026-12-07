#version 120
uniform sampler2D tex;
uniform float time, opacity;
uniform vec3 tint;
uniform int mode;
varying vec2 uv;
float g(float x){return exp(-x*x);}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);}
void main(){
 vec3 c=vec3(0.);float a=0.;
 if(mode==0){vec4 s=texture2D(tex,uv);a=s.a*opacity;c=s.rgb;}
 else if(mode==1){
   float u=uv.x, d=(uv.y-.5)*2.; float life=smoothstep(0.,.22,u)*opacity;
   float n=noise(vec2(u*19.-time*2.1,d*6.+time*.7));
   float w=.49+.10*sin(u*19.-time*5.)+.11*n;
   float body=g(d/w), hot=g((d+.19+.16*sin(u*31.-time*5.)+.10*n)/.16),rim=g((abs(d)-w*.82)/.105)*(.45+.55*n);
   float fin=g((d-.54-.11*sin(u*25.-time*5.))/.15)*smoothstep(.34,.76,n);
   float scales=pow(max(0.,sin(u*105.-time*6.+abs(d)*7.+3.*n)),9.)*g(d/.42)*(.38+.62*n);
   a=life*clamp(body*.84+rim*.26+fin*.35+g(d/.92)*.10,0.,.90);
   c=mix(tint*.24,tint*1.05,clamp(body*.48+rim*.60+fin*.6,0.,1.));
   c=mix(c,vec3(.84,.98,1.),clamp(hot*.94+scales*.36+rim*.22,0.,1.));
   c+=vec3(.30,.19,.045)*g((d-.33)/.08)*(.45+.55*n); 
 }else if(mode==2){
   vec2 p=(uv-.5)*2.;float r=length(p);float ring=g((r-.65)/.045);float field=g(r/.52);
   a=opacity*clamp(.53*field+.16*ring,0.,.8); c=mix(tint,vec3(.92,.98,1.),g(r/.21)*.72);
 }else if(mode==3){
   float d=(uv.y-.5)*2.;float u=uv.x;
   float n=noise(vec2(u*25.-time*10.,d*8.));float end=pow(max(0.,sin(3.14159*u)),.32);
   float v=d/(.22+.28*end);a=opacity*end*clamp(.68*g(v)+.18*g(d/.9),0.,.94);
   c=mix(tint,vec3(1.,.98,.84),g(v/.26)*(.62+.38*n));
 }else if(mode==5){
   float u=uv.x,d=(uv.y-.5)*2.; float n=noise(vec2(u*19.-time*3.,d*7.));
   a=opacity*smoothstep(0.,.2,u)*g(d/.51)*(.55+.45*n)*.18; c=tint;
 }else if(mode==4){
   vec4 s=texture2D(tex,uv); a=s.a*opacity;float n=noise(uv*15.+vec2(time*1.2,-time*.7));c=s.rgb*(.98+.12*n);c=mix(c,tint,.10);c+=vec3(.09,.14,.16)*smoothstep(.5,.8,n);
 }
 gl_FragColor=vec4(clamp(c,0.,1.)*a,a);
}
