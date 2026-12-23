#pragma once
// Original Studio V2 craft extension for the pinned F10 source renderer.
// Included after rain.cpp's Blade/path definitions. All timings are visual-only.
static V craft_base[H][W];
inline float craft_luma(V v){return .2126f*v.x+.7152f*v.y+.0722f*v.z;}
inline V craft_positive(V a){return {max(0.f,a.x),max(0.f,a.y),max(0.f,a.z)};}
inline void craft_capture_base(){memcpy(craft_base,img,sizeof img);}

// The master is RGB-on-black, not a straight-alpha image. Derive coverage
// from the source and independently composite an emissive, travelling sheath.
inline void craft_blade_layered(int x,int y,V source,V hue,float v,float phase,float f){
 float peak=max(source.x,max(source.y,source.z));
 if(peak<.45f)return;
 float cov=sat(peak/172.f);
 float lum=craft_luma(source);
 float travel=.5f+.5f*sin(v*.053f-phase*2.25f);
 float grain=sample(9,.86f*sin(v*.021f-phase*.65f),.74f*sin(v*.037f+phase*.29f));
 float band=pow(travel,4.f)*(.42f+.58f*grain);
 float hot=e((peak-118.f)/123.f);
 V body=source*(.89f+.09f*grain);
 V emission=hue*(lum*(.13f+.38f*band)) + pearl*(peak*hot*(.08f+.09f*band));
 mix_body(x,y,body*f,.87f*f*cov);img[y][x]=img[y][x]+emission*f;
}

// Rasterize a history-based tapered, curved ribbon. Per-pixel max masks
// prevent the overlap between adjacent spans from becoming bright beads.
// Coverage and emission are distinct fields, not a single tinted alpha.
struct CraftRibbonPixel {float cov=0,em=0,edge=0;};
void craft_ribbon(const vector<V>& pts,V color,float width,float gain,float clock,int seed){
 if(pts.size()<2||gain<.006f||width<1)return;
 float loX=1e9f,loY=1e9f,hiX=-1e9f,hiY=-1e9f;
 vector<float> arc(pts.size(),0.f);
 for(size_t i=0;i<pts.size();++i){auto p=pts[i];loX=min(loX,p.x);loY=min(loY,p.y);hiX=max(hiX,p.x);hiY=max(hiY,p.y);if(i)arc[i]=arc[i-1]+norm(p-pts[i-1]);}
 if(arc.back()<2.f)return;
 int x0=max(0,int(floor(loX-width*2))),y0=max(0,int(floor(loY-width*2))),x1=min(W,int(ceil(hiX+width*2+1))),y1=min(H,int(ceil(hiY+width*2+1)));
 if(x1<=x0||y1<=y0)return;int bw=x1-x0;
 vector<CraftRibbonPixel> mask(size_t(bw)*(y1-y0));
 for(size_t j=1;j<pts.size();j++){
  V a=pts[j-1],b=pts[j],d=b-a;d.z=0;float d2=dot(d,d);if(d2<.08f)continue;
  float inv=1/d2,seg=sqrt(d2);V n=normal(d);float tail0=arc[j-1]/arc.back(),tail1=arc[j]/arc.back();
  float widest=max(1.2f,width*(1-tail0*.88f));int pad=int(ceil(widest*1.8f));
  for(int y=max(y0,int(min(a.y,b.y))-pad);y<min(y1,int(max(a.y,b.y))+pad+1);y++)for(int x=max(x0,int(min(a.x,b.x))-pad);x<min(x1,int(max(a.x,b.x))+pad+1);x++){
   V delta{float(x)+.5f-a.x,float(y)+.5f-a.y,0};float u=sat(dot(delta,d)*inv),age=tail0+(tail1-tail0)*u;
   float w=max(.75f,width*pow(max(.02f,1-age),.78f));V off=delta-d*u;
   float signedY=dot(off,n)/w;float along=arc[j-1]+u*seg;
   // Cambered cross-section approximation: curved flow crest shifts across the body.
   float wave=.16f*sin(along*.035f-clock*10.f+seed*.73f);
   float r=sqrt(dot(off,off))/w;if(r>1.8f)continue;
   float flow=sample(9,.92f*sin(along*.016f+clock*3.8f+seed*.39f),.78f*sin(signedY*1.6f+along*.012f-clock*1.2f));
   float fade=pow(max(0.f,1-age),.9f)*gain;
   float erosion=e((flow+.20f-age*.73f)*3.2f);
   float body=exp(-3.1f*r*r)*fade*(.56f+.44f*flow)*erosion;
   float core=exp(-19.f*sq(signedY-wave))*exp(-1.3f*r*r)*fade*(.47f+.53f*pow(.5f+.5f*sin(along*.065f+clock*16.f),3.f))*erosion;
   float edge=exp(-22.f*sq(abs(signedY)-.63f))*exp(-1.1f*r*r)*fade*flow*erosion;
   auto &m=mask[size_t(y-y0)*bw+x-x0];m.cov=max(m.cov,body);m.em=max(m.em,core);m.edge=max(m.edge,edge);
  }
 }
 for(int y=y0;y<y1;y++)for(int x=x0;x<x1;x++){
  auto m=mask[size_t(y-y0)*bw+x-x0];if(m.cov+m.em+m.edge<.002f)continue;
  mix_body(x,y,color*(67.f*m.cov),.72f*m.cov);img[y][x]=img[y][x]+color*(112.f*m.cov+92.f*m.edge)+mix(color,opal,.60f)*(218.f*m.em);
 }
}

