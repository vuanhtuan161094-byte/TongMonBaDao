shader_type canvas_item;
render_mode unshaded, blend_mix;
// Original 2.5D implementation. Optical extinction and directional scattering
// informed by Sky3D AtmFog, JX3D weather and Open Sky's light/cloud coupling.
// Fields are registered to the source camera, not a screen filter.
// Height channel is a soft measured-AABB proxy, not mesh depth.
uniform sampler2D fields : filter_linear, repeat_disable;
uniform sampler2D optical_noise : filter_linear, repeat_enable;
uniform sampler2D road_mask : filter_linear, repeat_disable;
uniform sampler2D snow_mask : filter_linear, repeat_disable;
uniform float lightning=0.0;
uniform float lightning_side=0.5;
uniform vec2 atlas_origin=vec2(0.0);
uniform vec2 atlas_span=vec2(1.0);
uniform vec2 field_texel=vec2(0.00065104,0.00115741);
uniform float effect_on=1.0;
uniform float depth_enabled=0.0;
uniform vec2 camera_center=vec2(0.0);
uniform float daylight=1.0;
uniform float warmth=0.0;
uniform float overcast=0.0;
uniform float mist=0.0;
uniform float rain=0.0;
uniform float wind=0.12;
uniform float sun_side=0.5;
uniform float motion=1.0;
uniform float wetness=0.0;
uniform float snow_cover=0.0;
varying vec2 map_pos;
void vertex(){map_pos=VERTEX;}
float phase_mie(float mu,float g){
    return (1.0-g*g)/max(pow(1.0+g*g-2.0*g*mu,1.5),0.001);
}
void fragment(){
    vec4 src=COLOR;
    vec2 p=(map_pos-atlas_origin)/atlas_span;
    vec4 f=texture(fields,p);
    float inside=step(0.0,p.x)*step(p.x,1.0)*step(0.0,p.y)*step(p.y,1.0)*f.a;
    float t=TIME*motion;
    float night=1.0-daylight;
    vec2 wind_dir=vec2(1.0,0.38);
    vec2 drift=wind_dir*t*(0.012+wind*0.016);
    vec3 n=texture(optical_noise,p*vec2(2.3,1.65)-drift).rgb;
    vec3 n2=texture(optical_noise,p*vec2(5.8,2.8)-drift*0.42+vec2(0.27,0.63)).rgb;
    // Two drifting cloud scales attenuate the direct light on the ground.
    // No floating skybox or opaque cloud stamp in an overhead camera.
    float cloud=smoothstep(0.45-overcast*0.16,0.72-overcast*0.08,n.r);
    float high_cloud=smoothstep(0.52,0.79,n2.b);
    float cloud_cover=clamp(cloud*0.74+high_cloud*0.26,0.0,1.0);
    float beam=1.0-cloud_cover*(0.38+overcast*0.26);
    vec2 light_dir=normalize(vec2(mix(-0.85,0.85,sun_side),-0.55));
    float ha=texture(fields,p+light_dir*field_texel*2.5).r;
    float hb=texture(fields,p-light_dir*field_texel*2.5).r;
    // Low amplitude height relief: avoids inventing hard 3D cast shadows.
    float relief=clamp((hb-ha)*2.4,-0.22,0.24);
    // Dawn: pale honey light and cool humid fill. Sunset: low amber key
    // and cooler, dimmer indirect illumination. Driven by solar side.
    float evening=smoothstep(0.55,0.94,sun_side)*warmth;
    float morning=(1.0-smoothstep(0.06,0.45,sun_side))*warmth;
    vec3 day_fill=mix(vec3(0.67,0.72,0.76),vec3(0.43,0.47,0.61),evening*0.82);
    vec3 ambient=mix(vec3(0.14,0.23,0.40),day_fill,daylight);
    vec3 warm_key=mix(vec3(0.90,0.65,0.31),vec3(1.18,0.39,0.09),evening);
    vec3 day_key=mix(vec3(0.43,0.40,0.34),warm_key,warmth);
    vec3 moon_key=vec3(0.10,0.19,0.37)*(1.0-overcast*0.65);
    vec3 key=mix(moon_key,day_key,daylight)*(1.0-overcast*0.66)*beam;
    vec3 linear_src=pow(max(src.rgb,vec3(0.0)),vec3(2.2));
    vec3 lit=linear_src*(ambient+key*(1.0+relief));
    // Source-registered continuous roads only, moisture dries in existing
    // controller. Broken puddles pick up celestial light, preserve stone art.
    float road=texture(road_mask,p).r;
    float pool=smoothstep(0.45,0.71,n2.g);
    float wet=wetness*road;
    lit*=1.0-wet*(0.13+pool*0.20);
    float glint=pow(max(0.0,0.5+0.5*sin(dot(p,vec2(142.0,254.0))-t*0.9)),10.0);
    vec3 celestial=mix(vec3(0.38,0.59,0.96),mix(vec3(0.86,0.91,1.0),vec3(1.0,0.64,0.27),warmth),daylight);
    lit+=celestial*wet*pool*(0.055+glint*0.08)*beam;
    // Stationary catchment: no moving noise on settled powder.
    vec3 catchment=texture(snow_mask,p).rgb;
    vec3 grain=texture(optical_noise,p*vec2(34.0,24.0)).rgb;
    float depth=snow_cover+grain.r*0.25-0.11-road*0.25;
    float catch_amount=max(catchment.r*0.96,max(catchment.g,catchment.b*0.85));
    float powder=smoothstep(0.08,0.73,depth)*catch_amount;
    vec3 winter=vec3(0.82,0.89,0.96)*(0.80+grain.b*0.16+dot(linear_src,vec3(0.21,0.72,0.07))*0.13);
    lit=mix(lit,winter*(ambient+key),powder);
    float flash_local=lightning*exp(-pow((p.x-lightning_side)*1.55,2.0));
    lit+=linear_src*vec3(0.36,0.48,0.65)*flash_local;
    float lamp=f.b*smoothstep(0.15,0.85,night);
    lit+=vec3(1.0,0.40,0.085)*lamp*(0.07+0.37*dot(linear_src,vec3(0.30,0.59,0.11)));
    // A low bank and a finer moving wisp layer. Extinction falls off with
    // source object height; moon and sun alter in-scattered light, not alpha.
    float low=exp(-f.r*7.5);
    float bank=smoothstep(0.37,0.72,n.g*0.67+n2.r*0.33);
    float wisps=smoothstep(0.48,0.76,n2.b)*0.38;
    float density=(mist*0.92+night*0.38+morning*0.30+evening*0.065+rain*0.10)*f.g;
    float tau=density*(0.22+bank*1.5+wisps)*low;
    float extinction=clamp(1.0-exp(-tau),0.0,0.57);
    float mu=clamp(dot(normalize(p-vec2(0.5)+vec2(0.001)),light_dir)*0.50+0.38,-0.95,0.93);
    float scatter=clamp(phase_mie(mu,0.48)*0.32,0.15,0.90);
    vec3 warm_air=mix(vec3(0.91,0.77,0.51),vec3(0.94,0.40,0.17),evening);
    vec3 air_day=mix(vec3(0.55,0.68,0.74),warm_air,warmth);
    vec3 air_night=vec3(0.20,0.37,0.64);
    vec3 air=mix(air_night,air_day,daylight)*(0.52+scatter*0.61)*beam;
    air+=vec3(1.0,0.42,0.10)*lamp*0.20;
    // The core and the exterior share one aerial-depth direction. Distant
    // buildings retain readability; roofs are never made transparent.
    float distant=smoothstep(0.06,0.80,(camera_center.y-map_pos.y)/atlas_span.y);
    float peripheral=smoothstep(0.40,1.15,length(p-vec2(0.5)));
    float depth_air=depth_enabled*(distant*(0.19+mist*0.16+night*0.12)+peripheral*0.09);
    lit=mix(lit,air,clamp(extinction+depth_air*(1.0-0.48*f.r),0.0,0.62));
    vec3 result=pow(clamp(lit,vec3(0.0),vec3(1.0)),vec3(1.0/2.2));
    COLOR=vec4(mix(src.rgb,result,inside*effect_on),src.a);
}
