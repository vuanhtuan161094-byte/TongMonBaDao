// Source-built ACL 2.1.0 adapter, for trusted raw ACL transform clips only.
// Output: little-endian float32 [sample][track][quat xyzw, translation xyz0, scale xyz0].
#include <acl/core/ansi_allocator.h>
#include <acl/decompression/decompress.h>
#include <acl/core/track_writer.h>
#include <rtm/qvvf.h>
#include <array>
#include <vector>
#include <fstream>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <limits>
using namespace acl;
struct writer : track_writer {
 std::vector<std::array<float,12>> rows;
 explicit writer(size_t n):rows(n){for(auto& r:rows){r.fill(std::numeric_limits<float>::quiet_NaN());r[7]=r[11]=0.0f;}}
 void RTM_SIMD_CALL write_rotation(uint32_t i,rtm::quatf_arg0 q){auto& r=rows.at(i);r[0]=rtm::quat_get_x(q);r[1]=rtm::quat_get_y(q);r[2]=rtm::quat_get_z(q);r[3]=rtm::quat_get_w(q);}
 void RTM_SIMD_CALL write_translation(uint32_t i,rtm::vector4f_arg0 v){auto& r=rows.at(i);r[4]=rtm::vector_get_x(v);r[5]=rtm::vector_get_y(v);r[6]=rtm::vector_get_z(v);}
 void RTM_SIMD_CALL write_scale(uint32_t i,rtm::vector4f_arg0 v){auto& r=rows.at(i);r[8]=rtm::vector_get_x(v);r[9]=rtm::vector_get_y(v);r[10]=rtm::vector_get_z(v);}
};
int main(int argc,char** argv){
 if(argc!=3)return 2;
 std::ifstream in(argv[1],std::ios::binary|std::ios::ate);if(!in)return 3;
 auto length=in.tellg();if(length<64||length>64*1024*1024)return 4;
 size_t size=static_cast<size_t>(length);in.seekg(0);
 ansi_allocator a;void* mem=a.allocate(size,16);
 if(!in.read(static_cast<char*>(mem),size)){a.deallocate(mem,size);return 5;}
 uint32_t declared=0;std::memcpy(&declared,mem,4);
 if(declared!=size){a.deallocate(mem,size);return 6;}
 error_result error;const auto* tracks=make_compressed_tracks(static_cast<const void*>(mem),&error);
 if(!tracks||error.any()||tracks->is_valid(true).any()||tracks->get_track_type()!=track_type8::qvvf){a.deallocate(mem,size);return 7;}
 uint32_t n=tracks->get_num_tracks(),count=tracks->get_num_samples_per_track();float rate=tracks->get_sample_rate();
 if(n==0||n>4096||count==0||count>50000||uint64_t(n)*count>10000000||!std::isfinite(rate)||rate<=0.0f){a.deallocate(mem,size);return 8;}
 decompression_context<default_transform_decompression_settings> ctx;
 if(!ctx.initialize(*tracks)){a.deallocate(mem,size);return 9;}
 std::ofstream out(argv[2],std::ios::binary);if(!out){a.deallocate(mem,size);return 10;}
 for(uint32_t k=0;k<count;k++){writer w(n);ctx.seek(float(k)/rate,sample_rounding_policy::nearest);ctx.decompress_tracks(w);
 for(const auto& row:w.rows){for(float x:row)if(!std::isfinite(x)){a.deallocate(mem,size);return 11;}out.write(reinterpret_cast<const char*>(row.data()),12*sizeof(float));}}
 bool ok=bool(out);a.deallocate(mem,size);return ok?0:12;
}
