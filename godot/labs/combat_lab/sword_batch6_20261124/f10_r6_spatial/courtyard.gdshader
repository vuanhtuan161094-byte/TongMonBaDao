shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float light_scene = 0.0;
varying vec3 pos;
void vertex() { pos = VERTEX; }
float hash21(vec2 p) { return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453); }
float noise21(vec2 p) {
    vec2 i=floor(p); vec2 f=fract(p); vec2 u=f*f*(3.0-2.0*f);
    return mix(mix(hash21(i),hash21(i+vec2(1,0)),u.x),mix(hash21(i+vec2(0,1)),hash21(i+vec2(1,1)),u.x),u.y);
}
void fragment() {
    vec2 p=pos.xz;
    vec2 tile=vec2(p.x+mod(floor(p.y/1.65),2.0)*1.1,p.y)/vec2(2.2,1.65);
    vec2 e=min(fract(tile),1.0-fract(tile));
    float seam=1.0-smoothstep(.008,.023,min(e.x,e.y));
    float grain=noise21(p*3.0)*.45+noise21(p*13.0)*.17+noise21(p*.45)*.38;
    float variation=hash21(floor(tile))*.05+grain*.08;
    vec3 dark=vec3(.19,.27,.31)+vec3(variation*.67,variation*.84,variation);
    vec3 light=vec3(.54,.59,.54)+vec3(variation);
    ALBEDO=mix(dark,light,light_scene)*(1.0-seam*.11);
}
