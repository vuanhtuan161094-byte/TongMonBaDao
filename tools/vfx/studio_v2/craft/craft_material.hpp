#pragma once
// Original Studio V2 craft extension for the pinned F10 source renderer.
// Included after rain.cpp's Blade/path definitions. All timings are visual-only.
static V craft_base[H][W];
inline float craft_luma(V v){return .2126f*v.x+.7152f*v.y+.0722f*v.z;}
inline V craft_positive(V a){return {max(0.f,a.x),max(0.f,a.y),max(0.f,a.z)};}
inline void craft_capture_base(){memcpy(craft_base,img,sizeof img);}

// The master is RGB-on-black, not a straight-alpha image. Derive coverage
// from the source and independently composite an emissive, travelling sheath.
inline void craft_blade_pixel(V &dst,V source,V hue,float v,float phase,float f){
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
 dst=dst*(1-.87f*f*cov)+body*f+emission*f;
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
  V &dst=img[y][x];dst=dst*(1-.19f*m.cov)+color*(102.f*m.cov+42.f*m.edge)+mix(color,opal,.57f)*(138.f*m.em);
 }
}

void craft_wake(int i,Blade b){
 float flight=gate(.91,1.22,2.26,2.56,t),fall=ramp(2.26,3.02,t);
 float life=.16f+.13f*flight+.04f*fall;vector<V> pts;pts.reserve(19);
 for(int j=0;j<=18;j++){float age=j/18.f;Blade old=path(i,t-age*life);V p=old.p-screen(old.a,old.L*.44f);pts.push_back(p);}
 float speed=norm(pts[0]-pts[1]);float gain=b.f*sat(speed/4.f)*(.65f+.27f*flight+.20f*fall);
 craft_ribbon(pts,hues[variant(i)],(4.7f+10.f*flight+6.f*fall)*(i>=20?.77f:1.f),gain,t,i);
}

// Ground-bound pressure / textured fracture. Uses the original ground
// projection and source masks. Starts only at the original 4.35 s contact.
void craft_ground_impact(){
 if(q<0||q>2.6f)return;
 float radius=38.f+435.f*(1-exp(-q*4.5f));float shockFade=exp(-q*2.65f);
 float fractureFade=(1-exp(-q*26.f))*(1-e((q-1.20f)/1.40f));
 float pool=(1-exp(-q*32.f))*exp(-q*3.0f);
 for(int y=max(0,int(cen.y-285));y<min(H,int(cen.y+360));y++){
  float delta=y-cen.y;float z=delta/(.49f+.8717f*delta/1720.f);float persp=1-z*.8717f/1720.f;
  for(int x=max(0,int(cen.x-560));x<min(W,int(cen.x+561));x++){
   float wx=(x-cen.x)*persp;float r=sqrt(wx*wx+z*z);if(r>520.f)continue;
   float noise=sample(9,wx/660.f,z/660.f);float theta=atan2(z,wx);
   float spread=11.f+q*13.f;float wave=pulse(r-radius,spread*(.75f+.5f*noise));
   float leading=pulse(r-radius-5.f,3.1f+q*3.1f);
   float fiss=sample(15,wx/310.f,z/310.f)*e((radius-r)/60.f)*(1-e((r-250.f)/60.f));
   float dust=sample(10,wx/max(70.f,radius),z/max(70.f,radius))*(1-e((r-radius)/65.f))*exp(-q*2.1f);
   float segments=.62f+.38f*sq(sin(theta*7.f+noise*4.2f));
   V &d=img[y][x];d=d*(1-.21f*fiss*fractureFade);
   add(d,amber*(58.f*pool*exp(-sq(r/165.f))+51.f*dust*noise+63.f*wave*segments*shockFade+92.f*fiss*fractureFade));
   add(d,pearl*(116.f*leading*segments*shockFade+65.f*fiss*fractureFade*exp(-q*1.65f)));
  }
 }
}
