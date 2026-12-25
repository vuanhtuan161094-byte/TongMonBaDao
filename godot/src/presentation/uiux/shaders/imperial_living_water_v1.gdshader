shader_type canvas_item;
render_mode unshaded, blend_mix;
// Source lake polygons only, inside the existing bank/bridge masks.
// Texture reflection is an artistic approximation, not a planar render target.
uniform float phase=0.0;
uniform float motion=1.0;
uniform float daylight=1.0;
uniform float rain=0.0;
uniform float wind=0.0;
uniform float warmth=0.0;
uniform float sun_side=0.0;
varying vec4 item_modulate;
void vertex() { item_modulate=COLOR; }
void fragment() {
    vec2 p=UV;
    float t=phase*motion;
    float e=smoothstep(0.0,0.08,p.x)*smoothstep(0.0,0.08,1.0-p.x)*smoothstep(0.0,0.08,p.y)*smoothstep(0.0,0.08,1.0-p.y);
    float a=motion*(0.005+wind*0.008+rain*0.004);
    p+=vec2(sin(p.y*38.0-t*1.8),sin(p.x*22.0+t*1.1)*0.42)*a*e;
    vec4 src=texture(TEXTURE,clamp(p,vec2(0.0),vec2(1.0)));
    float waves=0.5+0.5*sin(UV.x*19.0+UV.y*63.0-t*2.0+sin(UV.x*17.0+t*0.8)*1.7);
    float crest=smoothstep(0.83,0.99,waves);
    float glint=exp(-pow((UV.x-mix(0.25,0.75,sun_side))*3.0,2.0))*crest*daylight*(1.0-rain*0.65);
    vec3 hue=mix(vec3(0.25,0.45,0.61),vec3(0.63,0.87,0.83),daylight);
    vec3 c=mix(src.rgb,src.rgb*hue,0.43)+mix(vec3(0.56,0.78,0.79),vec3(1.0,0.78,0.38),warmth)*glint*0.20;
    COLOR=vec4(c,src.a*(0.25+crest*0.055+rain*0.04))*item_modulate;
}
