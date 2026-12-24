// Orthographic scan conversion of posed triangles, UVs, cutouts, stage and floor shadow.
#include <cmath>
#include <algorithm>
#include <cstdio>
#include <vector>
using namespace std;
struct V{
 float x,y,z;
 V operator+(V b)const{return {x+b.x,y+b.y,z+b.z};}
 V operator-(V b)const{return {x-b.x,y-b.y,z-b.z};}
 V operator*(float t)const{return {x*t,y*t,z*t};}
 float dot(V b)const{return x*b.x+y*b.y+z*b.z;}
 V cross(V b)const{return {y*b.z-z*b.y,z*b.x-x*b.z,x*b.y-y*b.x};}
 V unit()const{return *this*(1/sqrtf(dot(*this)+1e-18f));}
};
struct UV{float x,y;};
struct RGBA{float r,g,b,a;};
struct Tri{int a,b,c;};
static V view,rightv,up;static int w,h;static float scale,tx,ty;
static vector<float>Z;static vector<V> C;
static float sat(float x){return min(1.f,max(0.f,x));}
static V screen(V v){return {w*.5f+(rightv.dot(v)-tx)*scale,h*.5f-(up.dot(v)-ty)*scale,view.dot(v)};}
static void store(int i,V c){C[i]=c;}
extern "C" void init(int W,int H,float angle,float tilt,float sc,float x,float y){
 w=W;h=H;tx=x;ty=y;scale=sc;
 view={sinf(angle)*cosf(tilt),-cosf(angle)*cosf(tilt),sinf(tilt)};
 rightv={cosf(angle),sinf(angle),0};up=view.cross(rightv);
 Z.assign(w*h,-99);C.resize(w*h);
 #pragma omp parallel for num_threads(4)
 for(int j=0;j<h;j++)for(int i=0;i<w;i++){
  float a=(i-w*.5)/scale+tx,b=(h*.5-j)/scale+ty;
  float t=expf(-.71*a*a-.78*(b-.85)*(b-.85));
  V bg=V{12,19,31}+V{38,57,68}*t;
  float r2=a*a+b*b/(view.z*view.z);
  if(b<.55){
   float r=sqrtf(r2);float ring=0;
   if(abs(r-1.48)<.004||abs(r-1.53)<.002||abs(r-1.08)<.002)ring=.47;
   if(abs(r-1.42)<.02&&fabsf(sinf(atan2f(a,b/view.z)*36))<.06)ring=.4;
   bg=bg+V{57,62,53}*ring+V{16,20,21}*expf(-.61*r2);
   bg=bg*(1-.5f*expf(-r2*3.9f));
  }
  store(j*w+i,bg);
 }
}
extern "C" void draw(int n,V* v,int nt,Tri* T,UV* uv,int tw,int th,RGBA* tex,int material){
 vector<V>N(n),P(n);
 for(int i=0;i<n;i++)P[i]=screen(v[i]);
 for(int i=0;i<nt;i++){
  Tri f=T[i];V nor=(v[f.b]-v[f.a]).cross(v[f.c]-v[f.a]).unit();
  for(int j:{f.a,f.b,f.c})N[j]=N[j]+nor;
 }
 for(auto &z:N)z=z.unit();
 V key=(rightv*(-.48)+view*.72+up*.53).unit();
 for(int i=0;i<nt;i++){
  Tri f=T[i];V a=P[f.a],b=P[f.b],c=P[f.c],u=b-a,d=c-a;
  float det=u.x*d.y-u.y*d.x;if(fabs(det)<1e-6)continue;
  float iv=1/det;
  int l=max(0,(int)ceilf(min({a.x,b.x,c.x}))),r=min(w-1,(int)floorf(max({a.x,b.x,c.x})));
  int top=max(0,(int)ceilf(min({a.y,b.y,c.y}))),end=min(h-1,(int)floorf(max({a.y,b.y,c.y})));
  for(int y=top;y<=end;y++)for(int x=l;x<=r;x++){
   float e=((x-a.x)*d.y-(y-a.y)*d.x)*iv,g=(u.x*(y-a.y)-u.y*(x-a.x))*iv,h0=1-e-g;
   if(e<-.00001||g<-.00001||h0<-.00001)continue;
   float z=a.z+e*u.z+g*d.z;int k=y*w+x;if(z<Z[k])continue;
   UV* q=uv+3*i;
   float X=(q[0].x*h0+q[1].x*e+q[2].x*g)*tw-.5f,Y=(q[0].y*h0+q[1].y*e+q[2].y*g)*th-.5f;
   int xx=floorf(X),yy=floorf(Y);float dx=X-xx,dy=Y-yy;
   float A=0;V col={};
   for(int t=0;t<4;t++){
    int px=(xx+(t&1)+tw)%tw,py=(yy+(t>>1)+th)%th;auto v0=tex[py*tw+px];
    float f0=((t&1)?dx:1-dx)*((t&2)?dy:1-dy);A+=v0.a*f0;
    col=col+V{v0.r,v0.g,v0.b}*f0;
   }
   if(A<.45f)continue;
   V nn=(N[f.a]*h0+N[f.b]*e+N[f.c]*g).unit();if(nn.dot(view)<0)nn=nn*(-1);
   float light=.69f+.43f*sat(nn.dot(key));
   float rim=powf(1-sat(nn.dot(view)),3)*(.23f+.77f*sat(nn.dot(rightv)+nn.dot(up)));
   if(material==3||material==4)light=.91f+.21f*sat(nn.dot(key));
   if(material==5)light+=.29f;
   col=col*light+V{55,89,111}*rim+V{4,5,8};
   if(material==5)col=col+V{18,20,24}*(.6f+sat(nn.dot(up)));
   Z[k]=z;store(k,col);
  }
 }
}
extern "C" void finish(unsigned char*out,int ss){
 #pragma omp parallel for num_threads(4)
 for(int y=0;y<h/ss;y++)for(int x=0;x<w/ss;x++){
  V c={};for(int j=0;j<ss;j++)for(int i=0;i<ss;i++)c=c+C[(y*ss+j)*w+x*ss+i];
  int idx=(y*w/ss+x)*3;
  for(float v:{c.x,c.y,c.z})out[idx++]=min(255.f,max(0.f,v/(ss*ss)+.5f));
 }
}
extern "C" void shadow(float x,float y,float radius,float spread,float amount){
 V a=screen({x,y,0});float rx=radius*scale,ry=spread*scale*view.z;
 for(int j=max(0,int(a.y-ry*2.5));j<min(h,int(a.y+ry*2.5));j++)
 for(int i=max(0,int(a.x-rx*2.5));i<min(w,int(a.x+rx*2.5));i++){
 float p=(j-a.y)/ry,q=(i-a.x)/rx;
 C[j*w+i]=C[j*w+i]*(1-amount*expf(-p*p-q*q));
 }
}
