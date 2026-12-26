shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// HF01 premultiplied RGB includes additive energy. Coverage attenuates the background only.
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
    vec4 cel = texture(TEXTURE, UV);
    COLOR = vec4(cel.rgb * tint.rgb * tint.a, cel.a * tint.a);
}
