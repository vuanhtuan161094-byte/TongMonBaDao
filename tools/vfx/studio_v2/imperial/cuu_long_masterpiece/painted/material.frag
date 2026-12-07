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
 else if(mode==2){vec2 p=(uv-.5)*2.;float r=length(p);a=opacity*g(r/.51)*smoothstep(1.,.60,r);c=mix(tint,vec3(.8,.96,1.),g(r/.19)*.35);}
 else if(mode==3){float d=(uv.y-.5)*2.;float u=uv.x;float n=noise(vec2(u*25.-time*9.,d*8.));float env=pow(max(0.,sin(3.14159*u)),.4);float v=d/(.22+.29*env);a=opacity*env*clamp(.68*g(v)+.14*g(d/.9),0.,.95);c=mix(tint,vec3(1.,.98,.88),g(v/.24)*(.64+.36*n));}
 else if(mode==5){float u=uv.x,d=(uv.y-.5)*2.;float n=noise(vec2(u*18.-time*3.,d*6.));a=opacity*smoothstep(0.,.17,u)*g(d/.55)*(.6+.4*n)*.22;c=tint;}
 else {
  vec2 p=uv;float n=noise(uv*12.+vec2(-time*1.8,time*.48));
  if(mode==6){p.y+=.022*sin(p.x*24.-time*5.)*sin(p.x*3.14159);p.x+=.009*sin(p.y*11.+time*3.)*sin(p.x*3.14159);}
  vec4 s=texture2D(tex,p);a=s.a*opacity;c=s.rgb;
  float flow=pow(max(0.,sin(uv.x*37.-time*8.+n*2.5)),7.);
  float cool=max(0.,s.b-s.r);c=mix(c,c*tint,.24*cool);c*=.87+.23*n;
  float lum=dot(c,vec3(.2126,.7152,.0722));c=mix(vec3(lum),c,1.19);c*=.91+.21*smoothstep(.27,.72,lum);
  c+=vec3(.20,.37,.46)*flow*cool;
  if(mode==7){c=mix(c,vec3(.74,.94,1.),.19*flow);a*=.77+.23*n;}
  if(mode==8){c=mix(c,tint,.17);a*=.84+.16*n;}
 }
 gl_FragColor=vec4(clamp(c,0.,1.)*a,a);
}
