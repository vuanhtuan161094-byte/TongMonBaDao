static float clock14=0,mode14=0;
extern "C" void stage(float t,float k){clock14=t;mode14=k;}
float hash14(int ix){
 unsigned n=(unsigned)ix*2654435761u;n^=n>>15;n*=0x85ebca6bu;n^=n>>13;return float(n&65535)/65535;
}
float noise14(float x){
 int k=floorf(x);float u=x-k;u=u*u*(3-2*u);return (1-u)*hash14(k)+u*hash14(k+1);
}
float ridge(float s){
 float y=0,a=.56;
 for(int j=0;j<8;j++){y+=a*noise14(s);a*=.53;s=s*2.07+41;}
 return y;
}
V mix14(V a,V b,float x){return a+(b-a)*sat(x);}
void paint14(){
 bool flying=mode14==13;
 float motion=(mode14==14||mode14==3)?.39f:(flying?.57f:(mode14==2?.18f:.008f));
 vector<float> hill(w*4);
 for(int k=0;k<4;k++)for(int i=0;i<w;i++){
  float u=(float)i/h;float q=ridge(47*k+3.8*u-clock14*motion*(.06+.174*k)+.23);
  hill[k*w+i]=.61+.118*k-.49*q+(flying?.09:0);
 }
 #pragma omp parallel for num_threads(4)
 for(int j=0;j<h;j++){
  float v=(float)j/h,b=(h*.5-j)/scale+ty;
  float boundary=ty*scale/h+.5f-.93f*view.z*scale/h;
  float line=noise14(135*v+clock14*.21f)*.025+noise14(v*21)*.06;
  for(int i=0;i<w;i++){
   float u=(i-w*.5f)/h,a=(i-w*.5f)/scale+tx;
   float d=(u-.52f)*(u-.52f)+(v-.18f)*(v-.18f);
   V bg=mix14({34,75,105},{239,211,162},v*1.4f+line);
   bg=bg+V{44,31,18}*sat(1-4*d);
   if(d<.0068f)bg=mix14(bg,{255,245,203},.91);
   for(int k=0;k<4;k++){
    float z=v-hill[k*w+i];
    if(z>0){
     float mist=sat(z*2.6+line+(.022f*k));
     V rock=mix14({99,139,150},{16,47,61},.34f*k);
     bg=mix14(rock,{182,202,194},mist);
    }
   }
   bg=mix14(bg,{53,89,103},sat((v-.48)*1.63f));
   if(flying)bg=mix14(bg,{169,203,206},sat((v-.68+line)*2.4));
   else if(v>boundary-.085){
    float y=b/view.z,r2=a*a+y*y;
    float r=sqrtf(r2);
    float yy=y+clock14*motion*3.1f;
    float ring=0;
    if(mode14==14||mode14==2||mode14==3){
     ring=0.047f*(1+cosf(yy*15.3f+3*a))+.035f*cosf(yy*32-a*11);
    }else{
     if(fabsf(r-1.57f)<.006||fabsf(r-1.52f)<.003||fabsf(r-1.14f)<.003)ring=.49;
     if(fabsf(r-1.43f)<.047&&fabsf(sinf(atan2f(a,y)*36))<.048)ring=.38;
    }
    V floor=mix14({60,94,106},{15,37,54},sat((v-boundary)*2.85f)) + V{118,93,53}*ring;
    if(mode14==12)floor=floor*(1-.64f*expf(-r2*4));
    if(mode14==14)floor=floor*(1-.66f*expf(-r2*1.6f));
    bg=mix14(bg,floor,(v-boundary+.085f)*9);
   }
   bg=bg*(1-.26f*sat(u*u+.4f*(v-.4f)*(v-.4f)));
   store(j*w+i,bg);
  }
 }
}
