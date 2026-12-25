
#define main f19_original_main
#include "render_finish.cpp"
#undef main
#include "anchors.hpp"
static unsigned char actor[H][W][4];
struct Stroke {float body=0,edge=0,core=0;};
static Stroke mask[H][W];
// Continuous history of the physical blade. Adjacent spans use maximum
// coverage, not additive overlap; the outer edge travels with the tip.
void triangle(V a,V b,V c,float ua,float ub,float uc,float va,float vb,float vc,float life){
 float det=(b.x-a.x)*(c.y-a.y)-(b.y-a.y)*(c.x-a.x);
 if(abs(det)<.01f)return;
 for(int y=max(0,int(min({a.y,b.y,c.y})));y<min(H,int(max({a.y,b.y,c.y}))+1);y++)
 for(int x=max(0,int(min({a.x,b.x,c.x})));x<min(W,int(max({a.x,b.x,c.x}))+1);x++){
   float px=x+.5f-a.x,py=y+.5f-a.y;
   float k=(px*(c.y-a.y)-py*(c.x-a.x))/det,l=((b.x-a.x)*py-(b.y-a.y)*px)/det;
   float j=1-k-l;if(min({k,l,j})<-.005f)continue;
   float u=ua*j+ub*k+uc*l,v=va*j+vb*k+vc*l;
   float pigment=sample(9,.88f*sin(u*3.4f+v*2.5f-t*3),.80f*sin(v*4.1f-u*2.1f));
   float tail=ramp(.0f,.24f,u),edge=exp(-sq((v-.91f)/.085f));
   float erosion=ramp(.07f,.55f,pigment+u*.48f);
   float soft=ramp(0,.20f,v)*(1-ramp(.97f,1.03f,v));
   auto &m=mask[y][x];
   m.body=max(m.body,life*tail*soft*(.44f+.56f*pigment)*erosion);
   m.edge=max(m.edge,life*tail*edge*(.60f+.40f*pigment));
   m.core=max(m.core,life*tail*exp(-sq((v-.72f)/.12f))*(.42f+.58f*pigment)*erosion);
 }
}
V outer(int i){return bladeTip[i]+unit(bladeTip[i]-bladeBase[i])*5.f;}
V inner(int i){return mix(bladeBase[i],bladeTip[i],.25f);}
void sweep(int frame){
 int stop=min(frame,24),start=max(3,stop-12);if(stop<=start)return;
 float fade=gate(.055f,.12f,.40f,.57f,t);
 if(fade<.002f)return;
 memset(mask,0,sizeof mask);
 for(int i=start;i<stop;i++){
   float u=(i-start)/float(stop-start),v=(i+1-start)/float(stop-start);
   V a=inner(i),b=outer(i),c=outer(i+1),d=inner(i+1);
   triangle(a,b,c,u,u,v,0,1,1,fade);
   triangle(a,c,d,u,v,v,0,1,0,fade);
 }
 V tint{.19f,.65f,1};
 for(int y=260;y<410;y++)for(int x=500;x<750;x++){
   auto m=mask[y][x];if(m.body+m.edge+m.core<.001f)continue;
   float a=.67f*m.body;
   mix_body(x,y,V{14,60,120}*a,a);
   add(img[y][x],tint*(124.f*m.body+142.f*m.core)+V{.79f,.96f,1}*(460.f*m.edge+98.f*m.core));
 }
 // One continuous thin high-energy rim, not another hero shape.
 vector<V> pts;for(int i=stop;i>=start;i--)pts.push_back(outer(i));
 craft_ribbon(pts,tint,4.0f,.48f*fade,t,31);
 V tangent=unit(outer(stop)-outer(max(start,stop-3)));
 if(stop>start+2)paintFx(outer(stop)-tangent*9.f,5,min(15,max(0,(stop-start)*2-6)),24,8,atan2(tangent.y,tangent.x),tint,.32f*fade);
}
void render_classic(int i,const char* rawpath){
 t=i/60.f;memset(img,0,sizeof img);memset(body,0,sizeof body);memset(coverage,0,sizeof coverage);
 // Grounded soft contact shadows, visual proxies only.
 shadeEllipse(V{648,379,0},24,10,.34f,V{39,48,29});
 shadeEllipse(V{578,361,0},25,11,.32f,V{40,48,30});
 char f[512];sprintf(f,"%s/%04d.rgba",rawpath,i);
 loadRaw(f,actor,sizeof actor);
 for(int y=215;y<405;y++)for(int x=510;x<735;x++){
   auto &p=actor[y][x];float a=p[3]/255.f;if(a>.001f)mix_body(x,y,V{float(p[0]),float(p[1]),float(p[2])}*a,a);
 }
 sweep(i);
 // Small local impulse, anchored to the actual projected sword tip at sample 20.
 float age=t-20/60.f;V hit=bladeTip[20],d=unit(bladeTip[21]-bladeTip[18]);
 float angle=atan2(d.y,d.x);V hue{.14f,.66f,1};
 if(age>=0&&age<.34f){
   float flash=gate(0,.009f,.035f,.085f,age),cut=gate(0,.017f,.064f,.19f,age);
   float residue=gate(.04f,.08f,.13f,.32f,age);
   paintFx(hit,16,1,21,21,angle,mix(hue,opal,.66f),1.7f*flash);
   paintFx(hit+d*(age*32),6,min(15,int(age*55)),28+age*20,13+age*16,angle,hue,1.12f*cut);
   paintFx(hit,14,min(15,4+int(age*32)),30+age*30,25+age*30,angle,hue,.72f*residue);
   glow(hit,24,19,V{.7f,.94f,1}*(95*flash));
 }
 finish(i,nullptr);
}
int main(int argc,char**argv){setupF19();for(int i=2;i<argc;i++)render_classic(atoi(argv[i]),argv[1]);return 0;}
