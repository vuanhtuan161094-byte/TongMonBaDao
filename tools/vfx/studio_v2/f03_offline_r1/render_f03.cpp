// F03 R1 isolated offline art. SSC07 31 + R9. No native combat.
// Reuse the exact private F19 cached render core, authored atlases and masks.
#define main f19_original_main
#include "render_finish.cpp"
#undef main
struct Beat {V a,b;float start,end;int shape;};
const V A=world(-3,1.9),B=world(-.5,-.6),C=world(.9,1.0),D=world(2.5,-.9),TARGET=world(1.4,-1.9);
const V WATER{.10f,.68f,.92f},FOAM{.68f,.94f,1.f};
V high(V p,float h=34){return p+V{0,-h,0};}
V pos(const Beat& b,float u){u=sat(u);return mix(b.a,b.b,u*u*(2-u));}
void marker(V p,bool caster,float opacity=1){if(getenv("F03_ART_ONLY"))return;shadeEllipse(p,16,8,.55f*opacity,caster?V{18,55,69}:V{72,37,30});V col=caster?V{.30f,.85f,1}:V{1,.48f,.22f};for(int i=0;i<30;i++){float a=i*T/30,b=(i+1)*T/30;line(p+V{12*cos(a),6*sin(a),0},p+V{12*cos(b),6*sin(b),0},1.35f,col*(100*opacity));}}
void waterPath(const Beat& b,float gain=1){
 float u=(t-b.start)/(b.end-b.start),age=t-b.end;if(u<0||age>.38f)return;float f=(1-ramp(.02f,.38f,age))*gain,k=sat(u);V p=high(pos(b,k)),d=unit(b.b-b.a),n=normal(d);float ang=atan2(d.y,d.x);vector<V> history;
 for(int i=0;i<=22;i++){float s=max(0.f,k-i*.036f);V z=high(pos(b,s));z=z+n*(sin(pi*s)*5.f*sin(i*.21f+t*4));history.push_back(z);}
 // Source-painted AT05/10 changing water shapes, exact inherited material and tapered history ribbon.
 if(norm(history.front()-history.back())>2)craft_ribbon(history,WATER,b.shape==0?19.f:24.f,f*1.45f,t,31+b.shape);
 float reach=norm(b.b-b.a);int cell=min(15,int(k*12+max(0.f,age)*12));
 if(b.shape==4){paintFx(p-d*16.f,15,cell,48,26,ang,WATER,f*.55f);}
 else if(b.shape==0||b.shape==2){paintFx(p-d*24.f,5,cell,95+reach*.20f,37,ang,WATER,f*1.30f);paintFx(p-d*12.f,10,cell,69+reach*.12f,21,ang,FOAM,f*.91f);if(b.shape==2)paintFx(p+d*11.f,5,cell,105,18,ang,FOAM,f*1.35f);glow(p+d*7,10,6,FOAM*(125*f));}
 else {float swing=ang-1.1f+2.2f*e(k),radius=b.shape==3?168:112;V center=p+screen(swing,radius*.26f);paintFx(center,6,cell,radius,radius*.82f,swing,WATER,f*1.66f);paintFx(center+screen(swing,11),6,cell,radius*.82f,radius*.65f,swing,FOAM,f*.69f);}
 mt19937 g(770+b.shape);for(int i=0;i<32;i++){float v=rnd(g),s=max(0.f,k-v*.72f);V z=high(pos(b,s));float side=(rnd(g)-.5f)*2;z=z+n*((4+25*v)*side*(.35f+k))+d*(-7*v);z.y-=5+9*rnd(g);line(z,z-d*(3+7*v),1.7f,FOAM*(115*(1-v)*f*e(k*4)));}
}
void contact(V p,V d,float hit,float scale){float a=t-hit;if(a<0||a>.62f)return;V h=high(p);float kick=ramp(0,.025f,a)*exp(-a*9),f=exp(-a*5),ang=atan2(d.y,d.x);int id=min(15,int(a*31));paintFx(h,6,id,72*scale+52*a,46*scale+28*a,ang+.5f,WATER,f*1.28f);paintFx(h+d*5,14,id,65*scale+42*a,60*scale+44*a,ang,FOAM,kick*1.6f);glow(h,18*scale,12*scale,FOAM*(145*kick));paintFx(p,11,id,(52+110*a)*scale,(52+110*a)*scale,0,WATER,f*.64f);mt19937 g(390);for(int i=0;i<26;i++){float z=rnd(g)*T,vel=44+115*rnd(g),life=.27f+.32f*rnd(g);if(a>life)continue;V q=p+V{cos(z)*vel*a,sin(z)*vel*a*.52f-max(0.f,(38+80*rnd(g))*a-110*a*a),0};float k=1-a/life;line(q,q-screen(z,5*k),1.3f,FOAM*(104*k));}}
void anchor(V p,float start,float end){float f=gate(start,start+.1f,end-.15f,end,t);if(f<.001)return;paintFx(high(p,24),15,min(15,int((t-start)*15)),35,48,.1f,WATER,.90f*f);paintFx(p,11,5,25,12,0,FOAM,.63f*f);}
void threat(V p,float radius){if(getenv("F03_ART_ONLY"))return;float f=gate(.67f,.75f,1.21f,1.37f,t);if(f<.001)return;for(int i=0;i<64;i++){float a=i*T/64,b=(i+1)*T/64;line(p+V{radius*cos(a),radius*.52f*sin(a),0},p+V{radius*cos(b),radius*.52f*sin(b),0},1.3f,V{.98f,.35f,.14f}*(105*f));}if(t>=1.21f)paintFx(high(p),14,min(15,int((t-1.21f)*45)),radius*.78f,radius*.47f,0,V{1,.33f,.10f},f*.8f);}
void scene(int s,int local,int frame,const char*layers){
 t=local/60.f;memset(img,0,sizeof img);memset(body,0,sizeof body);memset(coverage,0,sizeof coverage);vector<Beat> beats;V actor=A;
 if(s<=2||s==8){beats.push_back({A,B,.20f,.52f,0});if(s>=1)beats.push_back({B,C,.68f,1.02f,1});if(s==2||s==8)beats.push_back({C,D,1.16f,1.50f,s==8?3:2});}
 else beats.push_back({A,B,.14f,.46f,0});
 if(s==3)beats.push_back({B,A,.82f,1.27f,1}); // offensive return vs detached shot are separate
 if(s==5)beats.push_back({B,D,.80f,1.05f,0});
 if(s==6||s==7)beats.push_back({B,C,.80f,1.05f,4}); // defensive, zero hit
 for(const Beat& b:beats){if(t>=b.start)actor=pos(b,sat((t-b.start)/(b.end-b.start)));if(b.shape!=4)marker(b.b,false,.55f);}
 if(s==4||s==6)marker(TARGET,false);marker(actor,true);float prep=gate(.015f,.10f,.20f,.30f,t);paintFx(high(A,22),15,min(15,int(t*35)),23,36,-.25f,WATER,prep*.58f);
 if(s==3||s==4)anchor(A,.58f,s==3?1.27f:.92f);
 for(const Beat& b:beats){waterPath(b,b.shape==4?.55f:1.f);if(b.shape!=4)contact(b.b,unit(b.b-b.a),b.end,b.shape==3?1.3f:(b.shape==1?1.08f:.84f));}
 if(s==4){Beat shot{A,TARGET,.82f,1.21f,0};waterPath(shot,1.1f);contact(TARGET,unit(TARGET-A),shot.end,.91f);}
 if(s==6||s==7){threat(B,s==6?45:110);if(s==6){Beat counter{B,TARGET,1.31f,1.58f,0};waterPath(counter,1.2f);contact(TARGET,unit(TARGET-B),counter.end,1.03f);}}
 finish(local,layers);
}
int main(int argc,char**argv){setupF19();for(int y=0;y<H;y++)for(int x=0;x<W;x++)bg[y][x]=bg[y][x]*.68f;int s=atoi(argv[1]),n=atoi(argv[2]);const char*dir=getenv("F03_LAYER_DIR");int start=argc>3?atoi(argv[3]):0;for(int i=start;i<start+n;i++)scene(s,i,s*120+i,dir);return 0;}
