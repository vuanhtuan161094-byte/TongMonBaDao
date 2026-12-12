shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float phase_clock = 0.0;
uniform float bright_scene = 0.0;
varying vec4 tint;
void vertex() { tint=COLOR; }
void fragment() {
    vec4 paint=texture(TEXTURE,UV);
    float v=dot(paint.rgb,vec3(.2126,.7152,.0722));
    float current=0.5+0.5*sin(UV.x*23.0-phase_clock*13.0+sin(UV.y*11.0+UV.x*6.0)*1.4);
    float core=smoothstep(.64,.91,v);
    float a=min(.23,paint.a*(.04+.20*core)*(.62+.38*current))*mix(1.0,.22,bright_scene);
    COLOR=vec4(paint.rgb*tint.rgb,a*tint.a);
}
