// Independent test fixture, not a NeoX character or motion source.
#include <acl/core/ansi_allocator.h>
#include <acl/compression/compress.h>
#include <acl/compression/transform_error_metrics.h>
#include <acl/decompression/decompress.h>
#include <acl/core/track_writer.h>
#include <rtm/qvvf.h>
#include <cstdio>
#include <cmath>
#include <utility>
#include <fstream>
using namespace acl;
struct writer : track_writer {
 rtm::quatf q[2];
 rtm::vector4f t[2],s[2];
 void RTM_SIMD_CALL write_rotation(uint32_t i,rtm::quatf_arg0 v){q[i]=v;}
 void RTM_SIMD_CALL write_translation(uint32_t i,rtm::vector4f_arg0 v){t[i]=v;}
 void RTM_SIMD_CALL write_scale(uint32_t i,rtm::vector4f_arg0 v){s[i]=v;}
};
int main(int argc,char** argv){
 if(argc!=2 && argc!=3)return 10;
 ansi_allocator a;
 constexpr unsigned count=31;
 track_array_qvvf tracks(a,2);
 for(unsigned b=0;b<2;b++){
  track_desc_transformf d;d.output_index=b;d.parent_index=b==0?k_invalid_track_index:0;d.precision=0.001f;d.shell_distance=1.0f;
  auto raw=track_qvvf::make_reserve(d,a,count,30.0f);
  for(unsigned k=0;k<count;k++){
   float v=float(k)/30.0f;float angle=(b+1)*v*0.25f;
   raw[k]=rtm::qvv_set(rtm::quat_set(0.0f,0.0f,std::sin(angle),std::cos(angle)),rtm::vector_set(v*float(b+1),float(b),0.0f),rtm::vector_set(1.0f));
  }
  tracks[b]=std::move(raw);
 }
 auto settings=get_default_compression_settings();
 qvvf_transform_error_metric metric;settings.error_metric=&metric;
 output_stats stats;compressed_tracks* compressed=nullptr;
 auto e=compress_track_list(a,tracks,settings,compressed,stats);
 if(e.any()||!compressed)return 11;
 if(compressed->is_valid(true).any())return 12;
 if(argc==3){std::ofstream fixture(argv[2],std::ios::binary);fixture.write(reinterpret_cast<const char*>(compressed),compressed->get_size());if(!fixture)return 16;}
 decompression_context<default_transform_decompression_settings> ctx;
 if(!ctx.initialize(*compressed))return 13;
 float max_t=0.0f,max_q=0.0f,max_s=0.0f;
 unsigned tested=0;
 for(unsigned k=0;k<count;k++){
  float v=float(k)/30.0f;writer w;
  ctx.seek(v,sample_rounding_policy::nearest);ctx.decompress_tracks(w);
  for(unsigned b=0;b<2;b++){
   float angle=(b+1)*v*0.25f;
   float x=rtm::vector_get_x(w.t[b]),y=rtm::vector_get_y(w.t[b]),z=rtm::vector_get_z(w.t[b]);
   float te=std::fabs(x-v*float(b+1))+std::fabs(y-float(b))+std::fabs(z);
   float dot=std::fabs(rtm::quat_get_z(w.q[b])*std::sin(angle)+rtm::quat_get_w(w.q[b])*std::cos(angle));
   float qe=std::fabs(1.0f-dot);
   float se=std::fabs(rtm::vector_get_x(w.s[b])-1.0f)+std::fabs(rtm::vector_get_y(w.s[b])-1.0f)+std::fabs(rtm::vector_get_z(w.s[b])-1.0f);
   if(!std::isfinite(te)||!std::isfinite(qe)||!std::isfinite(se))return 14;
   if(te>max_t)max_t=te;if(qe>max_q)max_q=qe;if(se>max_s)max_s=se;tested++;
  }
 }
 bool pass=tested==62&&max_t<0.005f&&max_q<0.001f&&max_s<0.001f;
 std::ofstream out(argv[1]);out<<"{\n  \"scope\": \"synthetic two-transform ACL roundtrip, not NeoX\",\n  \"acl_commit\": \"414689d5cff4286a7898487a46dc5e48005d38da\",\n  \"samples\": "<<tested<<",\n  \"compressed_bytes\": "<<compressed->get_size()<<",\n  \"max_translation_l1\": "<<max_t<<",\n  \"max_quaternion_dot_error\": "<<max_q<<",\n  \"max_scale_l1\": "<<max_s<<",\n  \"pass\": "<<(pass?"true":"false")<<"\n}\n";
 a.deallocate(compressed,compressed->get_size());return pass?0:15;
}
