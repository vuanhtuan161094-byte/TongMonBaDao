shader_type canvas_item;
render_mode unshaded, blend_mix;
// Low-cost isometric atmosphere over the retained world only. Not a skybox,
// a screen-copy reflection, gameplay clock or a shadow simulation.
uniform float phase = 0.0;
uniform float daylight = 1.0;
uniform float warmth = 0.0;
uniform float overcast = 0.0;
uniform float mist = 0.0;
uniform float rain = 0.0;
uniform float snow = 0.0;
uniform float wind = 0.0;
uniform float sun_side = 0.0;
uniform float motion = 1.0;
uniform float storm = 0.0;
uniform float lightning = 0.0;
uniform float lightning_side = 0.5;
uniform float lightning_bolt = 0.0;
uniform bool precipitation_only = false;
uniform vec2 viewport_extent = vec2(1280.0,720.0);
float hash(vec2 p) { return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453); }
vec4 over(vec4 a,vec4 b) {
    float alpha=b.a+a.a*(1.0-b.a);
    return vec4((b.rgb*b.a+a.rgb*a.a*(1.0-b.a))/max(alpha,0.0001),alpha);
}
float segment_dist(vec2 p, vec2 a, vec2 b){
    vec2 d=b-a;
    return length(p-a-d*clamp(dot(p-a,d)/max(dot(d,d),0.001),0.0,1.0));
}
void fragment() {
    vec2 uv=UV;
    float t=TIME*motion;
    float night=1.0-daylight;
    vec4 result=vec4(mix(vec3(0.24,0.36,0.55),vec3(0.29,0.36,0.48),overcast),clamp(night*0.57+overcast*0.19,0.0,0.60));
    // Soft warm directional illumination; no pasted sun disc in the
    // overhead camera, no white glare that obscures architecture.
    vec2 sun=vec2(mix(-0.24,1.24,sun_side),-0.12);
    vec2 d=(uv-sun)*vec2(1.0,1.55);
    float glow=exp(-dot(d,d)*1.65)*daylight*(1.0-overcast);
    result=over(result,vec4(1.0,0.79,0.45,glow*(0.035+warmth*0.30)));
    float moon=exp(-dot(d,d)*2.7)*night*(1.0-overcast);
    result=over(result,vec4(0.58,0.72,1.0,moon*0.13));
    float cloud=0.5+0.5*sin(uv.x*8.0+uv.y*4.0+t*0.035)*sin(uv.y*11.0-uv.x*3.0+t*0.027);
    result=over(result,vec4(0.67,0.77,0.80,mist*(0.055+cloud*0.16)));
    if (precipitation_only) { result=vec4(0.0); }
    // Screen-density precipitation: constant projected scale, bounded one
    // shader pass. Roof catchment and true puddles are separate follow-ups.
    // Very gentle intermittent distant lightning; no high-contrast strobe.
    float flash=pow(max(0.0,sin(t*0.37)),48.0)*storm*motion*0.10;
    result=over(result,vec4(0.78,0.86,0.98,precipitation_only?0.0:flash));
    // Distant fork visible through the upper cloud bank. A single short
    // pulse with a soft halo; actual map illumination is world registered.
    if (precipitation_only && lightning_bolt>0.0 && motion>0.0) {
        vec2 v=(uv-vec2(lightning_side,-0.04))*vec2(viewport_extent.x/viewport_extent.y,1.0);
        float d0=segment_dist(v,vec2(-0.033,0.00),vec2(0.012,0.077));
        d0=min(d0,segment_dist(v,vec2(0.012,0.077),vec2(-0.013,0.138)));
        d0=min(d0,segment_dist(v,vec2(-0.013,0.138),vec2(0.025,0.194)));
        d0=min(d0,segment_dist(v,vec2(0.025,0.194),vec2(0.008,0.251)));
        float fork=segment_dist(v,vec2(-0.013,0.138),vec2(-0.054,0.191));
        fork=min(fork,segment_dist(v,vec2(-0.054,0.191),vec2(-0.075,0.222)));
        float halo=exp(-min(d0,fork)*78.0)*0.29;
        float core=(1.0-smoothstep(0.0012,0.0045,d0))*0.92;
        float branch=(1.0-smoothstep(0.0007,0.0028,fork))*0.65;
        result=over(result,vec4(0.72,0.84,1.0,clamp(halo+core+branch,0.0,0.92)*lightning_bolt*storm));
    }
    vec2 px=uv*viewport_extent;
    vec2 q=vec2(px.x+px.y*(0.22+wind*0.18),px.y);
    q+=vec2(t*wind*27.0,-t*(330.0+wind*90.0));
    vec2 grid=q/vec2(34.0,52.0);
    vec2 cell=floor(grid);
    vec2 f=fract(grid);
    float rnd=hash(cell);
    float x=fract(rnd*31.17);
    float y=fract(rnd*17.31);
    float drop=(1.0-smoothstep(0.013,0.039,abs(f.x-x)))*(1.0-smoothstep(0.17,0.30,abs(f.y-y)));
    drop*=step(0.24,rnd)*rain*motion;
    result=over(result,vec4(0.76,0.87,0.97,drop*0.55));
    vec2 flakes=(px+vec2(sin(t*0.7+uv.y*4.0)*19.0-t*wind*12.0,-t*33.0))/vec2(47.0,44.0);
    vec2 id=floor(flakes);
    vec2 center=vec2(hash(id),hash(id+vec2(19.0,7.0)));
    float flake=1.0-smoothstep(0.014,0.045,length(fract(flakes)-center));
    result=over(result,vec4(0.93,0.96,1.0,flake*snow*motion*0.66));
    COLOR=result;
}
