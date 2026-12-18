// Headless reference backend. Rasterize the same indexed UV quads sent to CanvasItem.
// No synthetic simulation or effect timelines in this translation unit.
#include <cmath>
#include <iostream>
#include <fstream>
#include <vector>
#include <cstdint>
#include <algorithm>
using namespace std;
using u8=uint8_t;
constexpr int W=1280,H=720;
struct RGBA {u8 r,g,b,a;};
struct Pixel {u8 c[3];};
struct Texture {int w,h;vector<RGBA> p;};
struct XY{float x,y;};
struct Quad {float id,add,r,g,b,a,beta,u,v; XY p[4];};
static_assert(sizeof(Quad)==68);
Pixel canvas[H][W];
vector<vector<Texture>> textures;
int readInt(istream& in){int v=0;in.read((char*)&v,4);return v;}
void draw(const Quad &q,int a,int b,int c,int second){
 XY A=q.p[a],B=q.p[b],C=q.p[c];
 float ax=B.x-A.x,ay=B.y-A.y,bx=C.x-A.x,by=C.y-A.y;
 float det=ax*by-ay*bx;
 if(fabs(det)<1e-6)return;
 int x0=max(0,int(floor(min({A.x,B.x,C.x})))),x1=min(W,int(ceil(max({A.x,B.x,C.x}))));
 int y0=max(0,int(floor(min({A.y,B.y,C.y})))),y1=min(H,int(ceil(max({A.y,B.y,C.y}))));
 if(x0>=x1||y0>=y1)return;
 auto& m=textures.at(int(q.id));
 float sc=max(q.u*m[0].w/max(1.f,hypotf(ax,ay)),q.v*m[0].h/max(1.f,hypotf(bx,by)));
 int lv=clamp(int(log2f(max(1.f,sc))+.1f),0,int(m.size())-1);
 auto &t=m[lv];float tint[]={q.r,q.g,q.b};
 float k=1/det;
 for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
  float dx=x+.5f-A.x,dy=y+.5f-A.y;
  float s=(dx*by-dy*bx)*k,f=(dy*ax-dx*ay)*k;
  if(s<0||f<0||(second?s+f>=1:s+f>1))continue;
  if(second){s=1-s;f=1-f;}
  float u=clamp((.5f+(s-.5f)*q.u)*t.w-.5f,0.f,float(t.w-1.001));
  float v=clamp((.5f+(f-.5f)*q.v)*t.h-.5f,0.f,float(t.h-1.001));
  int ix=u,iy=v;u-=ix;v-=iy;
  auto pt=(const u8*)&t.p[iy*t.w+ix];
  auto bilerp=[&](int j){
   auto p=pt+j,r=p+t.w*4;
   return (p[0]+(p[4]-p[0])*u)*(1-v)+(r[0]+(r[4]-r[0])*u)*v;};
  float alpha=bilerp(3)*((1-s)*q.a+s*q.beta)/255.f;
  if(alpha<.001f)continue;
  for(int j=0;j<3;j++){
   auto &o=canvas[y][x].c[j];
   float l=bilerp(j)*tint[j];
   o=clamp(o+(l-(q.add?0:o))*alpha+.5f,0.f,255.f);
  }
 }
}
int main(int argc,char**argv){
 if(argc!=3)return 1;
 ifstream src(argv[1],ios::binary),frames(argv[2],ios::binary);
 int n=readInt(src);if(n<1||n>1000)return 2;
 for(int i=0;i<n;i++){
  textures.emplace_back();
  int layers=readInt(src);
  for(int j=0;j<layers;j++){
   int w=readInt(src),h=readInt(src);
   if(w<2||h<2||w>4096||h>4096)return 3;
   Texture t={w,h,vector<RGBA>(w*h)};src.read((char*)t.p.data(),4*w*h);
   textures.back().push_back(move(t));
  }
 }
 if(!src||!frames)return 4;
 static Pixel last[H][W];int prev=-1;
 while(frames.peek()!=EOF){
  int size=readInt(frames);if(size<0||size>150000)return 5;
  vector<Quad> q(size);frames.read((char*)q.data(),size*sizeof(Quad));if(!frames)return 6;
  if(size<2)return 7;
  if(int(q[0].id)!=prev){
   prev=q[0].id;
   for(int i=0;i<2;i++){draw(q[i],0,1,3,0);draw(q[i],2,3,1,1);}
   __builtin_memcpy(last,canvas,sizeof canvas);
  }else __builtin_memcpy(canvas,last,sizeof canvas);
  for(int i=2;i<size;i++){draw(q[i],0,1,3,0);draw(q[i],2,3,1,1);}
  cout.write((char*)canvas,sizeof canvas);
 }
}
