set -eu
sed '/^extern "C" void finish/,$d;s/ paint14();/ /' ../r14/raster.cpp > alpha.cpp
cat >>alpha.cpp <<'END'
extern "C" void finish(unsigned char*out,int ss){
 for(int y=0;y<h/ss;y++)for(int x=0;x<w/ss;x++){
  V c={};int a=0;
  for(int j=0;j<ss;j++)for(int i=0;i<ss;i++){
   int k=(y*ss+j)*w+x*ss+i;
   if(Z[k]>-98){a++;c=c+C[k];}
  }
  int idx=(y*w/ss+x)*4;
  for(float v:{c.x,c.y,c.z})out[idx++]=min(255.f,max(0.f,v/max(1,a)+.5f));
  out[idx]=roundf(255.f*a/(ss*ss));
 }
}
extern "C" void shadow(float,float,float,float,float){}
END
g++ -O3 -shared -fPIC -I../r14 alpha.cpp -o alpha.so
sed 's/raster.so/alpha.so/;s/(h,w,3)/(h,w,4)/' ../r14/render.py > render.py
mkdir -p sheets
seq 0 15 | xargs -P4 -n1 python3 atlas.py
