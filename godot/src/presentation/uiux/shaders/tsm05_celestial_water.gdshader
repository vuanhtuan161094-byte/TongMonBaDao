shader_type canvas_item;
render_mode unshaded, blend_mix;
// Actual source water polygons, shoreline art mirror proxy and animated
// capillary normals. No screen-copy texture or claimed physical reflection.
uniform sampler2D reflection_art : filter_linear, repeat_disable;
uniform sampler2D optical_noise : filter_linear, repeat_enable;
uniform vec2 atlas_origin=vec2(0.0);
uniform vec2 atlas_span=vec2(1.0);
uniform float phase=0.0;
uniform float motion=1.0;
uniform float daylight=1.0;
uniform float rain=0.0;
uniform float wind=0.0;
uniform float warmth=0.0;
uniform float sun_side=0.5;
uniform float overcast=0.0;
varying vec2 map_pos;
varying vec4 tint;
void vertex(){map_pos=VERTEX;tint=COLOR;}
void fragment(){
    vec2 p=(map_pos-atlas_origin)/atlas_span;
    float t=TIME*motion;
    vec2 q=UV;
    // Non-periodic local slope field. Break the former uninterrupted
    // parallel stripes into irregular short specular facets.
    vec3 a=texture(optical_noise,q*vec2(5.0,9.0)+vec2(-t*0.023,t*0.015)).rgb;
    vec3 b=texture(optical_noise,q*vec2(13.0,23.0)+vec2(t*0.028,-t*0.018)+a.rg*0.40).rgb;
    float n=a.g;
    float wave=sin(q.y*48.0+q.x*15.0+a.r*10.0-t*(1.4+wind*1.3));
    float secondary=sin(q.y*96.0-q.x*51.0+b.g*9.0+t*1.7);
    vec2 warp=vec2((wave*0.6+b.r-0.5)*0.0014,(secondary*0.4+n-0.5)*0.00065)*motion;
    vec4 refl=texture(reflection_art,p+warp);
    float center=mix(0.20,0.80,sun_side)+(a.r-0.5)*0.19+wave*0.023;
    float path=exp(-pow((q.x-center)*mix(4.8,3.8,rain),2.0));
    float crest=smoothstep(0.14,0.77,wave*0.36+secondary*0.18+(b.r-0.43)*1.5);
    float facets=smoothstep(0.36,0.67,a.b*0.42+b.b*0.58);
    vec3 moon=vec3(0.60,0.78,1.0);
    vec3 sun=mix(vec3(0.84,0.94,1.0),vec3(1.0,0.71,0.32),warmth);
    vec3 sky=mix(vec3(0.11,0.24,0.39),vec3(0.34,0.63,0.67),daylight);
    vec3 reflected=mix(sky,refl.rgb*mix(vec3(0.29,0.42,0.68),vec3(0.84,0.94,0.94),daylight),0.58*refl.a);
    vec3 celestial=mix(moon,sun,daylight);
    float spec=path*crest*(0.18+0.43*facets)*(1.0-overcast*0.76);
    vec2 cell=q*vec2(13.0,9.0);
    float ring=1.0-smoothstep(0.011,0.033,abs(length(fract(cell)-0.5)-fract(t*0.57+fract(sin(dot(floor(cell),vec2(17.3,83.1)))*3471.17))*0.48));
    vec3 c=reflected+celestial*spec+vec3(0.48,0.68,0.76)*ring*rain*0.09*motion;
    float e=smoothstep(0.0,0.065,q.x)*smoothstep(0.0,0.065,1.0-q.x)*smoothstep(0.0,0.065,q.y)*smoothstep(0.0,0.065,1.0-q.y);
    COLOR=vec4(clamp(c,vec3(0.0),vec3(1.0)),e*(0.58+spec*0.24))*tint;
}
