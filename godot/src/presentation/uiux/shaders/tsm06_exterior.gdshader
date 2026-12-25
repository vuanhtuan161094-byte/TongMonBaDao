shader_type canvas_item;
render_mode unshaded, blend_mix;
// TSM06: registered exterior source render. Same light and cloud field as
// the TSM05 core; distant air is measured in projected world units.
uniform sampler2D optical_noise : filter_linear, repeat_enable;
uniform vec2 atlas_origin=vec2(0.0);
uniform vec2 atlas_span=vec2(1.0);
uniform vec2 exterior_origin=vec2(0.0);
uniform vec2 exterior_span=vec2(1.0);
uniform vec2 camera_center=vec2(0.0);
uniform float daylight=1.0;
uniform float warmth=0.0;
uniform float overcast=0.0;
uniform float mist=0.0;
uniform float rain=0.0;
uniform float wind=0.12;
uniform float sun_side=0.5;
uniform float motion=1.0;
uniform float effect_on=1.0;
uniform float snow_cover=0.0;
uniform float lightning=0.0;
uniform float lightning_side=0.5;
// Same directional scattering response as the TSM05 optical shader.
float phase_mie(float mu,float g){
    return (1.0-g*g)/max(pow(1.0+g*g-2.0*g*mu,1.5),0.001);
}
void fragment(){
    vec4 src=COLOR;
    vec2 world=exterior_origin+UV*exterior_span;
    vec2 p=(world-atlas_origin)/atlas_span;
    float t=TIME*motion;
    float night=1.0-daylight;
    vec2 drift=vec2(1.0,0.38)*t*(0.012+wind*0.016);
    vec3 n=texture(optical_noise,p*vec2(2.3,1.65)-drift).rgb;
    vec3 n2=texture(optical_noise,p*vec2(5.8,2.8)-drift*0.42+vec2(0.27,0.63)).rgb;
    float cloud=smoothstep(0.45-overcast*0.16,0.72-overcast*0.08,n.r);
    float high_cloud=smoothstep(0.52,0.79,n2.b);
    float beam=1.0-clamp(cloud*0.74+high_cloud*0.26,0.0,1.0)*(0.38+overcast*0.26);
    float evening=smoothstep(0.55,0.94,sun_side)*warmth;
    float morning=(1.0-smoothstep(0.06,0.45,sun_side))*warmth;
    vec3 day_fill=mix(vec3(0.67,0.72,0.76),vec3(0.43,0.47,0.61),evening*0.82);
    vec3 ambient=mix(vec3(0.14,0.23,0.40),day_fill,daylight);
    vec3 warm_key=mix(vec3(0.90,0.65,0.31),vec3(1.18,0.39,0.09),evening);
    vec3 day_key=mix(vec3(0.43,0.40,0.34),warm_key,warmth);
    vec3 moon_key=vec3(0.10,0.19,0.37)*(1.0-overcast*0.65);
    vec3 key=mix(moon_key,day_key,daylight)*(1.0-overcast*0.66)*beam;
    vec3 lit=pow(max(src.rgb,vec3(0.0)),vec3(2.2))*(ambient+key);
    // Baked meadow and canopy pigment retain detail under stationary snow.
    vec3 grain=texture(optical_noise,p*vec2(34.0,24.0)).rgb;
    float bright=dot(src.rgb,vec3(0.21,0.72,0.07));
    float catchment=smoothstep(0.15,0.38,bright);
    float powder=smoothstep(0.10,0.73,snow_cover+grain.r*0.25-0.11)*catchment;
    vec3 winter=vec3(0.82,0.89,0.96)*(0.80+grain.b*0.16+bright*0.13);
    lit=mix(lit,winter*(ambient+key),powder);
    lit+=pow(max(src.rgb,vec3(0.0)),vec3(2.2))*vec3(0.36,0.48,0.65)*lightning*exp(-pow((p.x-lightning_side)*1.55,2.0));
    // Low, drifting banks and a separate broad distant veil. The near
    // foreground stays legible; far groves merge softly into atmospheric air.
    float bank=smoothstep(0.37,0.72,n.g*0.67+n2.r*0.33);
    float wisps=smoothstep(0.48,0.76,n2.b)*0.38;
    float density=(mist*0.92+night*0.38+morning*0.30+evening*0.065+rain*0.10)*0.58;
    float tau=density*(0.22+bank*1.5+wisps);
    // Camera-relative aerial perspective. Preserve the near core light
    // contract; add extinction only beyond the old projected landscape.
    // Orthographic ground depth proxy, not a claim of volumetric depth.
    float projected_depth=max(0.0,(camera_center.y-world.y)/atlas_span.y);
    float distance_haze=smoothstep(0.06,0.80,projected_depth);
    float peripheral=smoothstep(0.40,1.15,length(p-vec2(0.5)));
    float outer=smoothstep(0.64,1.50,length(p-vec2(0.5)));
    float far_extinction=1.0-exp(-max(projected_depth-0.34,0.0)*0.95);
    float middle_bank=smoothstep(0.38,0.77,texture(optical_noise,p*vec2(1.35,0.82)-drift*0.24+vec2(0.13,0.29)).b);
    float far_air=distance_haze*(0.19+mist*0.16+night*0.12)+peripheral*0.09;
    far_air+=outer*(far_extinction*(0.14+mist*0.16+night*0.07)+middle_bank*(0.025+mist*0.06));
    vec3 warm_air=mix(vec3(0.91,0.77,0.51),vec3(0.94,0.40,0.17),evening);
    vec3 air_day=mix(vec3(0.55,0.68,0.74),warm_air,warmth);
    vec2 light_dir=normalize(vec2(mix(-0.85,0.85,sun_side),-0.55));
    float mu=clamp(dot(normalize(p-vec2(0.5)+vec2(0.001)),light_dir)*0.50+0.38,-0.95,0.93);
    float scatter=clamp(phase_mie(mu,0.48)*0.32,0.15,0.90);
    vec3 air=mix(vec3(0.20,0.37,0.64),air_day,daylight)*(0.52+scatter*0.61)*beam;
    lit=mix(lit,air,clamp(1.0-exp(-tau)+far_air,0.0,0.62));
    vec3 result=pow(clamp(lit,vec3(0.0),vec3(1.0)),vec3(1.0/2.2));
    COLOR=vec4(mix(src.rgb,result,effect_on),src.a);
}
