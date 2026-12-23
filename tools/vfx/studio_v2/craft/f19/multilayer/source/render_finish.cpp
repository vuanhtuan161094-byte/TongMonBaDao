// F19 cinematic finish: preserve accepted concept-derived hero art exactly.
// Selected visual scenario: Thần, five valid groups in ordered cycle; terminal only on qualification.
// Adapted from the locked dragon R9.2 distance clock, R9.3 surface optics and R9.4 contact pulse; no gameplay.
// Pinned F10 source core.hpp and the c35238f6 craft material, adapted to true body/emission layers.
#include "core.hpp"
#include <array>
#include <fstream>
#include <string>
#include <cstdlib>
V aqua{.14f,.87f,1},indigo{.13f,.39f,1},opal{.71f,.965f,1},honey{1,.61f,.19f};
V mix(V a,V b,float w){return a+(b-a)*w;}
float ramp(float a,float b,float x){return e((x-a)/(b-a));}
float gate(float a,float b,float c,float d,float x){return ramp(a,b,x)*(1-ramp(c,d,x));}
float norm(V a){return sqrt(sq(a.x)+sq(a.y));}
V normal(V a){return V{-a.y,a.x,0}*(1/max(.0001f,norm(a)));}
V hues[5]={{.20f,1.f,.53f},{1.f,.24f,.055f},{1.f,.66f,.19f},{.78f,.85f,1.f},{.18f,.69f,1.f}};
const int sourceSlots[]={1,3,2,4,0};
// MIX is linear premultiplied coverage. img (from core.hpp) is independent additive radiance.
static V body[H][W];static float coverage[H][W];
float tolin[256];float lin(float x){x=clamp(x,0.f,255.f);int a=int(x);return a>=255?1.f:tolin[a]+(tolin[a+1]-tolin[a])*(x-a);}
float srgb(float x){x=max(0.f,x);return 255.f*(x<.0031308f?12.92f*x:1.055f*pow(x,1.f/2.4f)-.055f);}
unsigned char u8pixel(float x){return (unsigned char)clamp(int(x+.5f),0,255);}
void mix_body(int x,int y,V premul,float alpha){
 alpha=sat(alpha);if(alpha<.0001f)return;
 V straight=premul*(1/alpha);V b{lin(straight.x),lin(straight.y),lin(straight.z)};
 body[y][x]=body[y][x]*(1-alpha)+b*alpha;coverage[y][x]=coverage[y][x]*(1-alpha)+alpha;
 img[y][x]=img[y][x]*(1-alpha);
 // The pinned swords are painted on black, not real alpha. Preserve overbright source as radiance, not opaque coverage.
 V overflow={max(0.f,premul.x-255*alpha),max(0.f,premul.y-255*alpha),max(0.f,premul.z-255*alpha)};
 img[y][x]=img[y][x]+overflow;
}
#include "craft_layered.hpp"
// Camera parity uses exact Godot basis at 1.15x, not the perspective F10 camera.
constexpr float ZOOM=1.15f, HX=25*ZOOM, HY=13*ZOOM;
V world(float x,float y,float height=0){return {640+(x-y)*HX,446+(x+y)*HY-height*ZOOM,0};}
const V HAP=world(-3.7f,2.3f), GOAL=world(3.8f,-1.3f); // offline visual anchors, not gameplay aim changes
const float MASTER_S=.307f;
constexpr int FPS=60, FRAMES=636;
V hapPos(float at){return HAP+V{0,-12.f-8.f*sin(at*2.1f)-26.f*ramp(.02f,.74f,at),0};}
V mouth(int k,float at){return hapPos(at)+V{(205.f+25*k-256.f)*MASTER_S,(628.f-735.f)*MASTER_S-24.f,0};}
float closeStart();float closeEnd();
float openAt(float at){return 76*pi/180*gate(.58f,2.42f,closeStart(),closeEnd(),at);}
float living(float at){return gate(.04f,.67f,closeEnd()+.08f,closeEnd()+.80f,at);}
struct RGBA{unsigned char r,g,b,a;};
static RGBA masters[4][768][512];
static RGBA ritualArt[1024][1024];
static RGBA celestial[20][1152][320];
static unsigned char sourceRim[20][1152][320];
void loadRaw(const char* file,void* dest,size_t n){FILE*f=fopen(file,"rb");if(!f||fread(dest,1,n,f)!=n){fprintf(stderr,"missing %s\n",file);exit(2);}fclose(f);}
void setupF19(){
 for(int i=0;i<256;i++){float s=i/255.f;tolin[i]=s<=.04045f?s/12.92f:pow((s+.055f)/1.055f,2.4f);}
 for(int i=0;i<20;i++){char file[64];sprintf(file,"sword_%02d.rgba",i);loadRaw(file,celestial[i],sizeof celestial[i]);sprintf(file,"sword_%02d.rim",i);loadRaw(file,sourceRim[i],sizeof sourceRim[i]);}loadRaw("source_seal.rgb",seal,sizeof seal);loadRaw("source_masks.gray",M,sizeof M);
 for(int i:{5,6,7,8,10,11,13,14,15,16}){char file[64];sprintf(file,"atlas_%02d.rgb",i);loadRaw(file,at[i],sizeof at[i]);}
 for(int i=0;i<4;i++){char file[64];sprintf(file,"master_%d.rgba",i);loadRaw(file,masters[i],sizeof masters[i]);}
 loadRaw("formation.rgba",ritualArt,sizeof ritualArt);
 loadRaw("background.rgb",rgb,sizeof rgb);
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){auto p=rgb[y][x];bg[y][x]={lin(p.r),lin(p.g),lin(p.b)};}
}
// Bilinear source RGBA sampling in premultiplied space; common authored hinge at (256,628).
void master(int index,V origin,float angle,float alpha,float shift=0){
 if(alpha<.001f)return;float c=cos(angle),s=sin(angle),pivotX=256,pivotY=628;
 V base=origin+V{0,(pivotY-735)*MASTER_S+shift,0};
 int x0=max(0,int(base.x-220)),x1=min(W,int(base.x+220)),y0=max(0,int(base.y-200)),y1=min(H,int(base.y+60));
 for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
  float dx=(x+.5f-base.x)/(MASTER_S*(index==1||index==2?1.52f:1.f)),dy=(y+.5f-base.y)/MASTER_S;
  float u=dx*c+dy*s+pivotX,v=-dx*s+dy*c+pivotY;
  if(u<0||u>=511||v<0||v>=767)continue;
  int ix=int(u),iy=int(v);float ax=u-ix,ay=v-iy,A=0;V P{};
  for(int j=0;j<2;j++)for(int i=0;i<2;i++){const auto &z=masters[index][iy+j][ix+i];float w=(i?ax:1-ax)*(j?ay:1-ay)*z.a/255.f;A+=w;P=P+V{float(z.r),float(z.g),float(z.b)}*w;}
  mix_body(x,y,P*alpha,A*alpha);
  // Slow moving source-local energy on the extracted case panels, independent emission.
  float flow=pow(.5f+.5f*sin(v*.027f-t*3.4f+sin(u*.024f)*.45f),3.f);
  add(img[y][x],V{.30f,.66f,1.f}*(A*alpha*(9.f+34.f*flow)));
 }
}
void shadeEllipse(V p,float rx,float ry,float a,V c){
 if(a<.001)return;
 for(int y=max(0,int(p.y-ry*2));y<min(H,int(p.y+ry*2+1));y++)for(int x=max(0,int(p.x-rx*2));x<min(W,int(p.x+rx*2+1));x++){
  float z=exp(-2.3f*(sq((x-p.x)/rx)+sq((y-p.y)/ry)))*a;
  if(z>.001f)mix_body(x,y,c*z,z);
 }
}
float pattern(float x,float y){float X=627+615*x,Y=617+605*y;if(X<0||X>=N-1||Y<0||Y>=N-1)return 0;int i=X,j=Y;float a=X-i,b=Y-j;auto L=[](Pixel p){return max(0.f,(p.g*.62f+p.r*.38f-6)/249.f);};return ((1-a)*L(seal[j][i])+a*L(seal[j][i+1]))*(1-b)+((1-a)*L(seal[j+1][i])+a*L(seal[j+1][i+1]))*b;}
// Non-metronomic visual rehearsal only, not a balance/tuning lock.
constexpr float launches[5]={2.66f,3.68f,4.55f,5.84f,6.56f};
constexpr float contacts[5]={3.36f,4.17f,5.51f,6.36f,7.45f};
int groupCount=5;bool terminalQualified=false,pairQualified=false;
float launch(int g){return launches[g];}
float hit(int g){return contacts[g];}
float closeStart(){return terminalQualified?8.87f:hit(groupCount-1)+.72f;}
float closeEnd(){return closeStart()+.73f;}

V fivePoint(V center,float r,int i){float a=-pi*.5f+T*i/5;return center+V{r*cos(a),r*.52f*sin(a),0};}
// Stable source-art medallions, independent slow outer ornament sweep, and actual admitted element activation.
float pairPhase(int g){return pairQualified&&g>0&&g<groupCount?gate(hit(g-1),hit(g-1)+.10f,launch(g)+.04f,launch(g)+.28f,t):0.f;}
V arcPoint(V c,float r,float a,float h=0){return c+V{r*cos(a),r*.52f*sin(a)-h,0};}
void formation(V center,float radius,float opacity,bool goal){
 if(opacity<.002f)return;
 float reveal=goal?ramp(hit(0)-.10f,hit(0)+.35f,t):ramp(.08f,1.46f,t);
 float active[5]={};float earned[5]={};
 for(int k=0;k<groupCount;k++){
   active[k]=goal?gate(hit(k)-.025f,hit(k)+.055f,hit(k)+.22f,hit(k)+.82f,t):gate(launch(k)-.24f,launch(k)-.035f,hit(k)+.06f,hit(k)+.48f,t);
   earned[k]=ramp(hit(k),hit(k)+.20f,t);
 }
 float complete=terminalQualified?gate(7.61f,8.16f,8.54f,9.45f,t):0.f;
 float rot=.18f*ramp(.3f,2.3f,t)+.08f*max(0.f,t-2.3f);
 // Shallow engraved backing reads on bright terrain; no opaque UI disk.
 for(int y=max(0,int(center.y-radius*.62f));y<min(H,int(center.y+radius*.62f+1));y++)for(int x=max(0,int(center.x-radius*1.12f));x<min(W,int(center.x+radius*1.12f+1));x++){
  float u=(x-center.x)/radius,v=(y-center.y)/(radius*.52f),r=hypot(u,v);if(r>1.08f)continue;
  float ang=atan2(v,u),sector=fmod(ang+pi*.5f+T,T)/T;
  int g=int(floor(fmod(sector+.10f,1.f)*5))%5;
  float mark=goal?earned[g]:float(g<groupCount);
  float activeHere=active[g],pair=pairPhase(g);
  float cover=opacity*reveal*(.20f+.80f*e((reveal*1.20f-sector)*7));
  if(goal)cover*=.26f+.66f*mark+.08f*complete;
  else cover*=.64f+.36f*mark;
  float rotate=(r>.80f?rot:(r<.25f?-rot*.48f:0.f));
  float co=cos(rotate),si=sin(rotate),U=512+(u*co-v*si)*511,VV=512+(u*si+v*co)*511;
  if(U<1||U>=1023||VV<1||VV>=1023)continue;
  int ix=U,iy=VV;float ax=U-ix,ay=VV-iy,A=0;V P{};
  for(int j=0;j<2;j++)for(int i=0;i<2;i++){auto z=ritualArt[iy+j][ix+i];float w=(i?ax:1-ax)*(j?ay:1-ay)*z.a/255.f;A+=w;P=P+V{float(z.r),float(z.g),float(z.b)}*w;}
  float surround=0;for(int k=0;k<8;k++){float a=k*T/8;int xx=clamp(int(U+cos(a)*6),0,1023),yy=clamp(int(VV+sin(a)*6),0,1023);surround=max(surround,ritualArt[yy][xx].a/255.f);}
  float outline=sat(surround-A)*cover*.90f;
  float backing=pulse(r-.86f,.10f)*.14f*cover + pulse(r-.62f,.27f)*.07f*cover;
  float dark=sat(outline+backing);if(dark>.002f)mix_body(x,y,V{31,46,40}*dark,dark);
  // Travelling light travels around the engraved track, not a spin of the complete diagram.
  float flow=pow(.5f+.5f*sin(ang*4-r*13-t*4.4f),7.f);
  float arc=(pulse(r-.944f,.010f)*.88f+pulse(r-.795f,.008f)*.60f)*cover;
  V accent=mix(V{1.f,.69f,.25f},hues[g],sat(activeHere*.88f+pair*.38f+mark*.15f));
  if(A>.003f){mix_body(x,y,P*cover,A*cover);add(img[y][x],accent*(A*cover*(88+180*activeHere+130*flow+120*complete)));}
  add(img[y][x],accent*(arc*(68+210*flow+105*activeHere+110*complete)));
 }
 float sum=0;for(int k=0;k<groupCount;k++)sum=max(sum,active[k]);
 float aura=(.11f+.23f*sum+.29f*complete)*opacity*reveal;
 sprite(center+V{0,-4.f,0},11,8+min(7,int(t*1.1f)%8),radius*.86f,radius*.86f,-rot*.6f,V{.54f,.79f,.85f}*aura,.52f);
 for(int i=0;i<groupCount;i++){
  V a=fivePoint(center,radius*.65f,i);float f=active[i]*opacity;
  if(f>.005f){glow(a,28,17,hues[i]*(160*f));sprite(a,16,12,12,12,0,mix(hues[i],opal,.4f)*(1.35f*f));stamp(a+V{0,-12,0},16,25,14,hues[i]*(78*f),t*5+i);}
  // One luminous transfer along the outer track from an actual preceding group.
  if(i>0){float f2=pairPhase(i)*opacity*(goal?.78f:1.f);if(f2>.005f){float u=ramp(hit(i-1),launch(i),t);float a0=-pi*.5f+T*(i-1)/5;vector<V> pts;for(int k=0;k<=20;k++){float q=max(0.f,u-k*.022f);pts.push_back(arcPoint(center,radius*.65f,a0+T*q/5,2.f+2.f*sin(pi*q)));}craft_ribbon(pts,mix(hues[i-1],hues[i],u),goal?5.f:4.f,1.05f*f2,t,i+110);glow(pts[0],15,10,mix(hues[i-1],hues[i],u)*(170*f2));}}
 }
}
V bez(V a,V b,V c,V d,float u){float v=1-u;return a*(v*v*v)+b*(3*v*v*u)+c*(3*v*u*u)+d*(u*u*u);}
// R3: Twenty visible swords, four per visual group. Ten separately authored master profiles.
// Group contacts and the single terminal are unchanged rights; extra visible blades have no events.
struct Pose{V tip,dir;float length,alpha;};
int visualIndex(int g,int j){return g*4+j;}
float depart(int g,int j){static const float spread[5][4]={{.00f,.07f,.13f,.038f},{.025f,.0f,.048f,.081f},{.12f,.03f,.0f,.075f},{.04f,.0f,.064f,.023f},{.0f,.10f,.055f,.14f}};return launch(g)+spread[g][j];}
float bladeLength(int g,int j,float at){return (g==2?203.f:187.f)*(j%2?.93f:1.f)*(j>=2?.88f:1.f);}
Pose fanPose(int g,int j,float at){
 int id=visualIndex(g,j);float side=id-(groupCount*4-1)*.5f;
 float phase=ramp(.72f+abs(side)*.047f,2.20f+abs(side)*.035f,at);
 float rise=ramp(.90f+abs(side)*.044f,2.18f+abs(side)*.035f,at);
 float angle=(side*7.85f)*pi/180*phase;
 V dir{sin(angle),-cos(angle),0};
 V pivot=hapPos(at)+V{0,(628.f-735.f)*MASTER_S-2.f,0};
 float L=bladeLength(g,j,at);float row=(id%2?52.f:91.f);
 V root=pivot+dir*(row*rise)+V{0,2.1f*sin(at*2.7f+id*.41f)*rise,0};
 // During the held fan, each group winds up differently before launch. No abrupt reorientation.
 float prep=ramp(depart(g,j)-(.24f+.05f*(g%3)),depart(g,j)-.025f,at);
 float theta=atan2(dir.y,dir.x);V aim=GOAL-root;float want=atan2(aim.y,aim.x)-theta;
 while(want>pi)want-=T;while(want<-pi)want+=T;
 float tilt[5]={.31f,.65f,.15f,.84f,.42f};float turn=theta+want*tilt[g]*prep;
 dir=V{cos(turn),sin(turn),0};
 root=root+V{(8+3*g)*prep,-(7+3*(g==2))*sin(prep*pi*.5f),0};
 V tip=root+dir*L*(.42f+.58f*rise);
 return{tip,dir,L*(.42f+.58f*rise),ramp(.88f+abs(side)*.046f,1.48f+abs(side)*.06f,at)};
}
V pathAt(int g,int j,float k){
 float start=depart(g,j);
 float d=float(j)-1.5f;Pose p=fanPose(g,j,start);
 V a=p.tip,z=GOAL+V{d*10.f,-13.f+d*2.f,0};
 V b=a+p.dir*(55.f+abs(d)*12.f),c;
 switch(g){
 case 0:c=z+V{-150.f+d*55.f,-138.f+d*39.f,0};break;
 case 1:c=z+V{-108.f+d*22.f,-23.f-16.f*abs(d),0};break;
 case 2:c=z+V{d*19.f,-275.f,0};break;
 case 3:c=z+V{-185.f,-24.f+d*12.f,0};break;
 default:c=z+V{-106.f+d*32.f,80.f+d*14.f,0};break;
 }
 V v=bez(a,b,c,z,k);
 if(g==4){v.y+=18.f*sin(T*k+d*.55f)*sin(pi*k);v.x+=9.f*sin(T*k)*sin(pi*k);}
 return v;
}
// Cached arc-distance sampling. Monotone quintic Bezier distance controls,
// adapted from R9.2; positive arrival speed intentionally retained for a sword impact.
V tipPath(int g,int j,float at){
 constexpr int N=256;static float arcs[5][4][N+1]{};static bool ready[5][4]{};
 if(!ready[g][j]){V old=pathAt(g,j,0);for(int n=1;n<=N;n++){V p=pathAt(g,j,n/float(N));arcs[g][j][n]=arcs[g][j][n-1]+norm(p-old);old=p;}ready[g][j]=true;}
 float u=sat((at-depart(g,j))/(hit(g)-depart(g,j))),w=1-u;
 // Different monotone acceleration envelopes: growing curve, burst, weighted plunge, clean thrust, rolling sweep.
 const float p2[5]={.04f,.14f,.015f,.10f,.065f},p3[5]={.31f,.51f,.22f,.48f,.38f},p4[5]={.68f,.83f,.59f,.81f,.72f};
 float k=10*p2[g]*w*w*w*u*u+10*p3[g]*w*w*u*u*u+5*p4[g]*w*u*u*u*u+u*u*u*u*u;
 float d=k*arcs[g][j][N];auto a=arcs[g][j];int n=int(std::lower_bound(a,a+N+1,d)-a);if(n==0)return pathAt(g,j,0);if(n>N)return pathAt(g,j,1);
 return pathAt(g,j,(n-1+sat((d-a[n-1])/max(.0001f,a[n]-a[n-1])))/N);
}
V tangent(int g,int j,float at){float a=depart(g,j),b=hit(g);if(at<a+.012f)return fanPose(g,j,a).dir;V d=tipPath(g,j,min(b,at+.008f))-tipPath(g,j,max(a,at-.008f));return d*(1/max(.001f,norm(d)));}
V bladeCenter(int g,int j,float at){return tipPath(g,j,at)-tangent(g,j,at)*(bladeLength(g,j,at)*.5f);}
void spiritSword(int g,int j,Pose pose){
 if(pose.alpha<.002f)return;
 V dir=pose.dir,side=normal(dir),p=pose.tip-dir*(pose.length*.5f);float L=pose.length,scale=1099.f/L;
 int index=g*4+j;V hue=mix(hues[g],opal,.66f);
 float rx=L*(.54f*abs(dir.x)+.16f*abs(dir.y))+3,ry=L*(.54f*abs(dir.y)+.16f*abs(dir.x))+3;
 for(int y=max(0,int(p.y-ry));y<min(H,int(p.y+ry+1));y++)for(int x=max(0,int(p.x-rx));x<min(W,int(p.x+rx+1));x++){
  V delta{float(x)+.5f-p.x,float(y)+.5f-p.y,0};float u=160.f+dot(delta,side)*scale,v=587.5f-dot(delta,dir)*scale;
  float A=0;V P{};
  for(float sx:{-.25f,.25f})for(float sy:{-.25f,.25f}){
   float X=u+(sx*side.x+sy*side.y)*scale,Y=v-(sx*dir.x+sy*dir.y)*scale;
   if(X<0||X>=319||Y<0||Y>=1151)continue;int ix=X,iy=Y;float ax=X-ix,ay=Y-iy;
   for(int yy=0;yy<2;yy++)for(int xx=0;xx<2;xx++){
    auto z=celestial[index][iy+yy][ix+xx];float w=(xx?ax:1-ax)*(yy?ay:1-ay)*z.a/255.f*.25f;A+=w;P=P+V{float(z.r),float(z.g),float(z.b)}*w;
   }
  }
  // Screen-scale contrast edge from source coverage, not a drawn blade shape.
  float surround=0;for(int k=0;k<8;k++){float a=k*T/8;int xx=int(u+cos(a)*scale*.85f),yy=int(v+sin(a)*scale*.85f);if(xx>=0&&xx<320&&yy>=0&&yy<1152)surround=max(surround,celestial[index][yy][xx].a/255.f);}
  float border=sat(surround*1.28f-A*1.2f)*.62f*pose.alpha;
  if(border>.002f)mix_body(x,y,V{22,40,54}*border,border);
  if(A<.001f)continue;
  // The source already contains translucent glass. Do not make an opaque white sword by treating RGB as alpha.
  // R9.3 optical adaptation on actual texture/mesh-normal-derived masks.
  int mx=clamp(int(u),0,319),my=clamp(int(v),0,1151);
  float rim=sourceRim[index][my][mx]/255.f;
  float pz=v/1152.f,px=(u-160)/160.f;
  float warp=.55f*sin(px*8+pz*6-t*1.4f)+.24f*sin(px*13-pz*3.5f);
  float cloud=e((.50f+.26f*sin(pz*13.6f+px*2-t*2.1f+warp*.65f)+.18f*sin(px*3.4f-pz*8.7f+t*1.65f)-.12f)/.76f);
  float flame=e((.5f+.29f*sin(pz*19.8f-px*2.2f-t*3.1f+sin(px*4+pz*8-t*4)*1.1f)+.13f*sin(px*7+pz*4-t*4)-.28f)/.62f);
  float detail=sat((P.x*.2126f+P.y*.7152f+P.z*.0722f)/(255.f*max(.001f,A)));
  float veil=(.32f+.68f*cloud)*(.52f+.48f*detail);
  float focus=exp(-sq((pz-.76f)/.095f));
  V pigment=P*(1/max(.001f,A));float newA=sat(A*1.10f)*pose.alpha;
  // Preserve pigment detail and stronger internal contrast, selective spectral light only.
  float l=(pigment.x*.2126f+pigment.y*.7152f+pigment.z*.0722f);V shade=pigment*.95f+(pigment-V{l,l,l})*.27f;
  shade=shade+V{8,12,17}*(1-detail);mix_body(x,y,shade*newA,newA);
  V light=mix(hues[g],opal,.32f)*(.13f*veil+.21f*flame+.35f*rim)+V{.89f,.97f,1.f}*(rim*(.60f+.45f*focus)+focus*.13f*detail);
  add(img[y][x],light*(85.f*A*pose.alpha));
 }
 // Sparse travelling glints sampled from existing source sparkle cell, not constant full-body glow.
 float phase=fmod(t*.72f+g*.173f+j*.227f,1.f);float sparkle=pulse(phase-.62f,.10f)*pose.alpha;
 if(sparkle>.03f){V pt=pose.tip-dir*(L*(.12f+.78f*phase));sprite(pt,16,13,11,11,0,mix(hues[g],V{.9f,.98f,1},.75f)*sparkle*1.9f);}
 glow(pose.tip,4.5f,4.5f,hue*(24.f*pose.alpha));
}
void sword(int g,int j,float at,float opacity){spiritSword(g,j,{tipPath(g,j,at),tangent(g,j,at),bladeLength(g,j,at),opacity});}
void paintFx(V p,int atlas,int cel,float w,float h,float angle,V col,float f);
void ribbon(int g,int j){
 float start=depart(g,j),end=hit(g),age=t-end;if(t<start||age>.28f)return;
 float at=min(t,end),from=max(start,at-.13f);if(at-from<.01f)return;
 V d=tangent(g,j,at),p=bladeCenter(g,j,at);
 float speed=norm(tipPath(g,j,min(end,at+.012f))-tipPath(g,j,max(start,at-.012f)))/.024f;
 float f=ramp(80,360,speed)*gate(start,start+.13f,end+.015f,end+.28f,t);
 float ang=atan2(d.y,d.x);V hue=mix(hues[g],opal,.13f);
 // Advected source-painted energy body along the pommel, not a long uniform comet strip.
 float life=t-start;int c=min(15,int(sat(life/max(.01f,end-start))*15));V q=p-d*28.f;
 const int wakeAtlas[5]={10,15,14,6,5};
 paintFx(q,wakeAtlas[g],c,46+22*f,10+9*f,ang,hue,.90f*f);
 if(f>.18f){V flank=p+d*7+normal(d)*sin(life*9+g)*8.f;paintFx(flank,5,c,43+12*f,8+4*f,ang+.15f*sin(life*10+g),mix(hue,opal,.25f),.34f*f);}
 if(j%2==0)paintFx(q+d*22.f+normal(d)*sin(life*12+g)*9,10,c,43,12,ang+.13f*sin(life*9),hue,.46f*f);
 vector<V> pts;for(int n=0;n<=13;n++){float u=at-(at-from)*n/13.f;pts.push_back(bladeCenter(g,j,u)-tangent(g,j,u)*bladeLength(g,j,u)*.44f);}
 craft_ribbon(pts,hue,9.0f,.47f*f,t,g*4+j);
 if(j%2==0&&f>.1f)sprite(q,16,12,7,7,ang,hue*(.75f*f));
}
// Source-painted energy shape: independent translucent body and emission.
void paintFx(V p,int atlas,int cel,float w,float h,float angle,V col,float f){
 if(f<.002f)return;float c=cos(angle),s=sin(angle),rx=abs(c)*w+abs(s)*h,ry=abs(s)*w+abs(c)*h;
 for(int y=max(0,int(p.y-ry));y<min(H,int(p.y+ry+1));y++)for(int x=max(0,int(p.x-rx));x<min(W,int(p.x+rx+1));x++){
  float dx=x-p.x,dy=y-p.y;V a=lut(atlas,cel,(dx*c+dy*s)/w,(dy*c-dx*s)/h);
  float m=sat(max(a.x,max(a.y,a.z))/135.f);if(m<.009f)continue;m=pow(m,.72f);
  float v=sat(m*f);float alpha=.68f*v;V shade=mix(col,V{.09f,.12f,.11f},.25f)*(145.f*alpha);
  mix_body(x,y,shade,alpha);float core=pow(m,2.4f)*v;
  add(img[y][x],col*(225.f*v)+mix(col,pearl,.48f)*(165.f*core));
 }
}
// Distinct impulse shapes use authored sprite atlas and actual contact anchor. Same visual event per group.
void impact(V center,int g,float age,float strength,bool final){
 if(age<0||age>1.5f)return;V col=final?V{1,.78f,.40f}:hues[g];float force=strength;
 float burst=ramp(0,.025f,age)*exp(-age*11.f);float tail=exp(-age*2.5f),rad=(final?205.f:120.f)*(1-exp(-age*6.2f));
 // pressure stays on the projected ground, separate dark fracture / debris / colored local illumination.
 float extent=final?260.f:166.f;
 for(int y=max(0,int(center.y-extent*.68f));y<min(H,int(center.y+extent*.68f));y++)for(int x=max(0,int(center.x-extent));x<min(W,int(center.x+extent));x++){
  float u=x-center.x,v=(y-center.y)/.52f,r=hypot(u,v);if(r>extent)continue;float n=sample(9,u/extent,v/extent),th=atan2(v,u);
  float wave=pulse(r-rad,7.f+age*10.f)*tail*(.42f+.58f*n),lead=pulse(r-rad-3.f,2.2f+age*1.8f)*tail;
  float fx=sample(15,u/(extent*.83f),v/(extent*.83f))*e((rad-r)/30.f)*tail;
  float shadow=(final||g==2?.75f:.28f)*fx*force;shadow=sat(shadow+wave*.82f*force);
  mix_body(x,y,V{22,24,20}*shadow,shadow);
  float pool=exp(-sq(r/(final?106.f:66.f)))*(burst*.90f+tail*.14f);
  float broken=sample(10,u/max(15.f,rad),v/max(15.f,rad))*.38f*tail;
  add(img[y][x],col*(force*(pool*135.f+wave*290.f+broken*112.f+fx*(g==2||final?218.f:67.f))));
  add(img[y][x],pearl*(force*lead*(160.f+80.f*n)));
 }
 // R9.4 pressure crest: height envelope separate from the footprint. Use the existing authored pressure atlas.
 if(final||g==2){float crest=gate(0,.035f,.25f,.77f,age)*force;
   paintFx(center+V{0,-12.f-23.f*ramp(0,.25f,age),0},13,min(15,int(age*20)),rad*.94f+12,rad*.33f+9,0,col,.75f*crest);
 }
 V high=center+V{0,-14,0};
 float slice=gate(0,.038f,.11f,.33f,age)*force;
 float dust=gate(.08f,.25f,.65f,1.48f,age)*force;
 // Two staggered painted cut sheets, not radial copies of one flash. Grounded debris/dust separate from the core.
 if(final||g==3){paintFx(high+V{-27.f-35*age,-18.f,0},6,min(15,int(age*29)),95+age*65,31+age*35,-.43f,col,.93f*slice);paintFx(high+V{32.f+27*age,-3.f,0},6,min(15,int(age*24)),88+age*50,29+age*28,.64f,mix(col,opal,.28f),.70f*slice);}
 if(final||g==2){
  float radius=(final?125.f:78.f)+age*52.f;
  for(int j=0;j<5;j++){float a=j*T/5+.3f;V q=center+V{radius*cos(a),radius*.52f*sin(a)-6-10*age,0};
   paintFx(q,10,min(15,int(age*14+j)%16),42+age*28,18+age*8,a,mix(V{.54f,.34f,.18f},col,.30f),.22f*dust);}
 }
 float flash=exp(-age*18.f);glow(high,final?76:43,final?55:31,mix(col,pearl,.36f)*(force*(110.f*flash+50.f*burst)));
 // True directional contact sheets; offset from tip hit and aligned with incoming lane. No extra combat contacts.
 float direction=final?-.70f:atan2(tangent(g,1,hit(g)).y,tangent(g,1,hit(g)).x);
 float cut=gate(0,.016f,.075f,.24f,age)*force;
 if(cut>.005f){paintFx(high+screen(direction,12.f+age*48),6,min(15,int(age*45)),final?114:75,final?45:28,direction,col,1.25f*cut);paintFx(high+V{0,-9,0},16,2,final?50:31,final?52:32,direction,mix(col,opal,.58f),1.65f*cut);}
 // Animated source sequence, no star-only contact: directional slash / flame / pressure / spray / rolling residue.
 int idx=min(15,int(age*20));
 // The burst is upright and expands from the same contact before erosion. Each element has a source-specific silhouette.
 float first=pulse(age-.045f,.073f);sprite(high,16,1,72+24*first,55+20*first,.15f,mix(col,pearl,.4f)*(1.2f*first));float punch=(1-exp(-age*55.f))*exp(-age*4.8f),broad=(1-exp(-age*12.f))*exp(-age*2.8f);
 if(final){
   // F10-style layered impulse transferred to this fixed orthographic anchor.
   float peak=pulse(age-.052f,.072f),column=(1-exp(-age*60.f))*exp(-age*5.8f);
   glow(high,138,76,amber*(48.f*peak));
   stamp(high+V{0,-87,0},38+25*peak,110,14,pearl*(225.f*column),age*12);
   sprite(high+V{0,-56,0},16,6,155+35*age,148+26*age,.34f,pearl*(.85f*peak));
   for(int i=0;i<12;i++){
     float a=i*T/12.f+age*.24f;float rr=46.f+14.f*sin(i*4.3f);V last{};float f=column*(.60f+.4f*sin(i+age*15));
     for(int j=0;j<=16;j++){
       float k=j/16.f;float radial=rr+(99.f+24*sin(i*3.1f))*k*(1-exp(-age*8));
       V pt=high+V{radial*cos(a+.13f*sin(k*9+age*3)),radial*.52f*sin(a+.13f*sin(k*9+age*3))-k*(70+90*(.5f+.5f*sin(i*2.7f)))*sin(pi*k*.8f)*ramp(0,.24f,age),0};
       if(j){float gain=f*sin(pi*k)*(.5f+.5f*k);line(last,pt,2.0f,mix(hues[i%5],pearl,.43f)*(135*gain));line(last,pt,5.5f,hues[i%5]*(36*gain));}last=pt;
     }
   }
   paintFx(high+V{0,-41.f-55.f*age,0},15,idx,101+age*65,121+age*95,-pi*.5f,V{1,.59f,.20f},1.62f*punch);
   for(int k=0;k<3;k++){float a=-.55f+k*.55f;paintFx(high+screen(a-pi*.5f,36+42*age),6,idx,100+age*40,68+age*55,a,col,.78f*punch);}
   paintFx(high,14,idx,128+age*90,90+age*45,.15f,col,.9f*broad);
 }else if(g==0)paintFx(high+V{0,-17-26*age,0},14,idx,65+age*52,85+age*55,.28f,col,1.1f*punch);
 else if(g==1)paintFx(high+V{0,-27-48*age,0},15,idx,72+age*55,98+age*78,-pi*.5f,col,1.16f*punch);
 else if(g==2)paintFx(high+V{0,-12-37*age,0},14,idx,105+age*60,80+age*49,.10f,col,1.18f*punch);
 else if(g==3)paintFx(high,6,idx,114+age*45,67+age*34,-.28f,col,1.12f*punch);
 else paintFx(high+V{0,-20-30*age,0},5,idx,100+age*55,80+age*45,-.52f,col,1.1f*punch);

 if(final){sprite(high,16,min(7,idx),112+age*57,90+age*46,.03f,col*(force*.82f*exp(-age*3.8f)));sprite(center,13,idx,135+age*65,135+age*65,.04f,opal*(force*tail*.72f),.52f);}
 else if(g==0){sprite(high,14,idx,75+age*40,82+age*33,.3f,col*(force*tail*1.1f));sprite(center,11,idx,76+age*55,76+age*55,t*.28f,col*(force*tail*.8f),.52f);}
 else if(g==1){sprite(high+V{0,-28*age,0},15,idx,92+age*45,62+age*42,-.48f,col*(force*tail*1.2f));sprite(high,6,idx,65+age*45,55+age*29,-.85f,honey*(force*burst*.80f));}
 else if(g==2){sprite(center,13,idx,100+age*50,100+age*50,0,col*(force*tail*.98f),.52f);sprite(high+V{0,-18,0},14,idx,99+age*50,65+age*55,.2f,col*(force*tail*.75f));}
 else if(g==3){sprite(high,6,idx,96+age*40,56+age*30,-.24f,col*(force*tail*1.18f));sprite(high,5,idx,84+age*39,42+age*26,-.12f,pearl*(force*burst*.90f));}
 else{sprite(center,11,idx,97+age*40,97+age*40,.22f,col*(force*tail*1.10f),.52f);sprite(high,5,idx,96+age*36,45+age*20,.4f,col*(force*tail*.90f));}
 // Fast fragments have actual ballistic motion and finite lifetime. Slow dust remains ground-bound.
 mt19937 gen(1908+g*72+int(final)*1000);
 for(int k=0;k<(final?68:27);k++){
  float a=rnd(gen)*T,spd=62+190*rnd(gen),h=42+136*rnd(gen),life=.42f+.55f*rnd(gen),r=spd*age*(1-.31f*min(age,1.f));
  if(age>life)continue;float f=(1-age/life)*force;float yy=max(0.f,h*age-132.f*age*age);
  V p=center+V{cos(a)*r,sin(a)*r*.52f-yy,0};V v{cos(a)*spd,sin(a)*spd*.52f-h+264.f*age,0};V d=v*(.024f+.012f*rnd(gen));
  if((g==2||final)&&k%3==0){float size=3.0f+4.6f*rnd(gen);V pts[3]={p+screen(a,size),p+screen(a+2.3f,size*.8f),p+screen(a+4.3f,size*.8f)};int xx=round(p.x),yy0=round(p.y);for(int y=max(0,yy0-5);y<min(H,yy0+6);y++)for(int x=max(0,xx-5);x<min(W,xx+6);x++){V z{float(x),float(y),0};float a0=(pts[1].x-pts[0].x)*(z.y-pts[0].y)-(pts[1].y-pts[0].y)*(z.x-pts[0].x),a1=(pts[2].x-pts[1].x)*(z.y-pts[1].y)-(pts[2].y-pts[1].y)*(z.x-pts[1].x),a2=(pts[0].x-pts[2].x)*(z.y-pts[2].y)-(pts[0].y-pts[2].y)*(z.x-pts[2].x);if((a0>=0&&a1>=0&&a2>=0)||(a0<=0&&a1<=0&&a2<=0))mix_body(x,y,V{89,64,42}*(.90f*f),.90f*f);}line(pts[0],pts[1],1,col*(95*f));}
  else line(p,p-d,1.7f+f*.8f,mix(col,pearl,.42f)*(140*f));
 }
}
void ending(){
 if(terminalQualified&&t>=7.58f&&t<8.45f){float u=ramp(7.60f,8.34f,t);for(int g=0;g<5;g++){
  vector<V> pts;for(int i=0;i<12;i++){float a=g*T/5+min(1.f,t-7.58f)*1.85f-i*.051f,rr=(165.f+20*sin(i*.27f))*(1-u)+i*2.3f;pts.push_back(GOAL+V{rr*cos(a),rr*.52f*sin(a)-42.f*(1-u),0});}
  float f=gate(7.58f,7.78f,8.25f,8.46f,t);
  craft_ribbon(pts,hues[g],17.5f,1.22f*f,t,g+35);V p=pts[0];glow(p,24,16,hues[g]*(135*f));
  V dir=unit(pts[0]-pts[1]);paintFx(p,5,min(15,int(u*15)),47,18,atan2(dir.y,dir.x),hues[g],.88f*f);
 }}
 if(terminalQualified)impact(GOAL,0,t-8.34f,1.68f,true);
 // Harmless wisps return to the existing slots, no new sword or combat contact.
 float ret0=terminalQualified?8.58f:hit(groupCount-1)+.40f,ret1=ret0+.59f;
 if(t>ret0&&t<ret1)for(int g=0;g<groupCount;g++){
  float u=ramp(ret0+g*.025f,ret1,t);V a=GOAL+V{0,-26,0},d=mouth(g,ret1);V b=a+V{-60,-102,0},c=d+V{100,-60,0};vector<V> pts;
  for(int k=0;k<14;k++)pts.push_back(bez(a,b,c,d,max(0.f,u-k*.021f)));
  float f=gate(ret0,ret0+.10f,ret1-.08f,ret1,t);craft_ribbon(pts,hues[g],8.10f,.50f*f,t,g);glow(pts[0],8,8,hues[g]*(54*f));
 }
}
// Separate emission bloom calculated in small buffer and added only to preview; no camera warp or flash cut.
static V bloom[180][320],tmpBloom[180][320],blur2[180][320];
void blur(int r){for(int y=0;y<180;y++)for(int x=0;x<320;x++){V v{};for(int i=-r;i<=r;i++)v=v+bloom[y][clamp(x+i,0,319)];tmpBloom[y][x]=v*(1.f/(2*r+1));}for(int y=0;y<180;y++)for(int x=0;x<320;x++){V v{};for(int i=-r;i<=r;i++)v=v+tmpBloom[clamp(y+i,0,179)][x];bloom[y][x]=v*(1.f/(2*r+1));}}
V fetchBloom(V a[180][320],int x,int y){float u=x*.25f,v=y*.25f;int i=min(318,int(u)),j=min(178,int(v));return mix(mix(a[j][i],a[j][i+1],sat(u-i)),mix(a[j+1][i],a[j+1][i+1],sat(u-i)),sat(v-j));}
void finish(int frame,const char*layerDir){
 for(int y=0;y<180;y++)for(int x=0;x<320;x++){V v{};for(int j=0;j<4;j++)for(int i=0;i<4;i++){V z=img[y*4+j][x*4+i];float p=max(z.x,max(z.y,z.z));v=v+z*(e((p-68.f)/155.f)/16.f);}bloom[y][x]=v;}
 blur(2);memcpy(blur2,bloom,sizeof bloom);blur(6);
 bool layers=layerDir&&(getenv("F19_EXPORT_ALL")!=nullptr||frame==66||frame==144||frame==196||frame==218||frame==502||frame==635);
 static unsigned char rgba[H][W][4];static unsigned short emission[H][W][3];
 for(int y=0;y<H;y++)for(int x=0;x<W;x++){
  V E=img[y][x]+fetchBloom(blur2,x,y)*.13f+fetchBloom(bloom,x,y)*.075f;E=E*(.54f/255.f);
  V b=body[y][x]+bg[y][x]*(1-coverage[y][x]);V c=b+E;
  float peak=max(c.x,max(c.y,c.z));if(peak>.86f && max(E.x,max(E.y,E.z))>.0001f)c=c*((.86f+.14f*(1-exp(-(peak-.86f)/.35f)))/peak);
  out[y][x][0]=u8pixel(srgb(c.x));out[y][x][1]=u8pixel(srgb(c.y));out[y][x][2]=u8pixel(srgb(c.z));
  if(layers){float a=coverage[y][x];V s=a>.0001?body[y][x]*(1/a):V{};rgba[y][x][0]=u8pixel(srgb(s.x));rgba[y][x][1]=u8pixel(srgb(s.y));rgba[y][x][2]=u8pixel(srgb(s.z));rgba[y][x][3]=u8pixel(a*255);emission[y][x][0]=round(clamp(E.x/4.f,0.f,1.f)*65535);emission[y][x][1]=round(clamp(E.y/4.f,0.f,1.f)*65535);emission[y][x][2]=round(clamp(E.z/4.f,0.f,1.f)*65535);}
 }
 if(layers){char path[512];sprintf(path,"%s/%03d.rgba",layerDir,frame);FILE*f=fopen(path,"wb");fwrite(rgba,1,sizeof rgba,f);fclose(f);sprintf(path,"%s/%03d.em16",layerDir,frame);f=fopen(path,"wb");fwrite(emission,1,sizeof emission,f);fclose(f);}
 fwrite(out,1,sizeof out,stdout);
}
void render(int frame,const char*layers){
 t=frame/float(FPS);memset(img,0,sizeof img);memset(body,0,sizeof body);memset(coverage,0,sizeof coverage);
 float alive=living(t),op=openAt(t);
 shadeEllipse(HAP,56,25,.55f*alive,V{16,24,20});
 float field=gate(hit(0)-.10f,hit(0)+.35f,closeStart(),closeEnd()+.80f,t);
 shadeEllipse(GOAL,185,97,.16f*field,V{24,31,22});
 shadeEllipse(HAP+V{0,-95,0},152,152,.10f*alive,V{20,40,60});
 formation(HAP,109,alive*.92f,false);formation(GOAL,161,field*.85f,true);
 // Base source energy flows from the seal toward the five physical apertures.
 for(int g=0;g<groupCount;g++){
  float f=gate(launch(g)-.30f,launch(g)-.07f,launch(g)+.15f,launch(g)+.30f,t)*alive;
  V m=mouth(g,t);if(f>.01f){glow(m,24,20,hues[g]*(128*f));stamp(m,35,33,14,hues[g]*(100*f),t*2);
   V a=fivePoint(HAP,68,g);vector<V> channel;for(int j=0;j<=14;j++){float k=j/14.f;V z=mix(m,a,k);z.x+=16*sin(pi*k)*sin(t*3+k*4+g);channel.push_back(z);}craft_ribbon(channel,hues[g],5.5f,.62f*f,t,g+73); }
 }
 for(int g=0;g<groupCount;g++)for(int j=0;j<4;j++)ribbon(g,j);
 V origin=hapPos(t);float unfold=ramp(.55f,2.42f,t)*(1-ramp(closeStart(),closeEnd(),t));
 master(0,origin,0,alive*(1-unfold));master(1,origin,1.27f*(1-unfold),alive*unfold);master(2,origin,-1.27f*(1-unfold),alive*unfold);
 // A real fan of separately drawn swords, progressively revealed from the shared hinge.
 // Rear row before front row; rails are the energy slots, not new damaging projectiles.
 for(int layer=0;layer<2;layer++)for(int g=0;g<groupCount;g++)for(int j=0;j<4;j++)if((visualIndex(g,j)%2)==layer&&t<depart(g,j)){
  Pose p=fanPose(g,j,t);p.alpha*=alive;V pivot=origin+V{0,(628.f-735.f)*MASTER_S,0},root=p.tip-p.dir*p.length;
  if(p.alpha>.001f){spiritSword(g,j,p);}
 }
 master(3,origin,0,alive*unfold);
 for(int g=0;g<groupCount;g++)for(int j=0;j<4;j++){
  float a=depart(g,j),b=hit(g);float vis=(t>=a?1.f:0.f)*(1-ramp(b-.015f,b+.095f,t));
  if(vis>.001f)sword(g,j,min(t,b),vis);
 }
 for(int g=0;g<groupCount;g++)impact(GOAL,g,t-hit(g),1.16f,false);
 ending();finish(frame,layers);
}
int main(int argc,char**argv){if(const char*c=getenv("F19_GROUPS"))groupCount=clamp(atoi(c),1,5);pairQualified=getenv("F19_PAIR")!=nullptr;terminalQualified=groupCount==5 && pairQualified && getenv("F19_TERMINAL")!=nullptr;setupF19();const char*dir=getenv("F19_LAYER_DIR");for(int i=1;i<argc;i++)render(atoi(argv[i]),dir);}
