shader_type canvas_item;
render_mode unshaded;
// Paint bounds of the two archived Factory masters, in source UV.
uniform vec4 bounds;
void fragment() {
    vec2 d = min(UV-bounds.xy, bounds.zw-UV);
    float grain = sin(UV.x*134.0 + sin(UV.y*90.0))*0.012;
    COLOR.a *= smoothstep(0.0,0.105,min(d.x,d.y)+grain);
}
