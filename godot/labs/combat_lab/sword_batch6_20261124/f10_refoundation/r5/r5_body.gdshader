shader_type canvas_item;
render_mode unshaded, blend_mix;
// Original RGBA brush is the art. Shader supports its moving internal current.
uniform float phase_clock = 0.0;
uniform float bright_scene = 0.0;
varying vec4 tint;
void vertex() { tint=COLOR; }
void fragment() {
    vec4 paint=texture(TEXTURE,UV);
    float current=0.5+0.5*sin(UV.x*23.0-phase_clock*13.0+sin(UV.y*11.0+UV.x*6.0)*1.4);
    float fine=0.5+0.5*sin(UV.x*38.0+UV.y*8.0-phase_clock*17.0);
    vec3 col=paint.rgb*(0.88+0.12*current);
    col=mix(col,col*vec3(.34,.72,.75),bright_scene);
    float a=min(.76,paint.a*(.84+.15*current+.04*fine));
    COLOR=vec4(col*tint.rgb,a*tint.a);
}
