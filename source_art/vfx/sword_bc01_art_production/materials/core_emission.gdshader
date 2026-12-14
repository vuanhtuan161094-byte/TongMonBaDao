// Source candidate only, separate optional localized emission pass. No gameplay.
shader_type canvas_item;
render_mode unshaded, blend_add;
uniform sampler2D material_mask : filter_linear, repeat_disable;
uniform vec4 core_color : source_color = vec4(0.976,0.976,0.949,1.0);
uniform float emission_gain : hint_range(0.0,1.0) = 0.20;
uniform float opacity : hint_range(0.0,1.0) = 1.0;
void fragment(){
 vec4 m = texture(material_mask, UV);
 float core = smoothstep(0.08,0.76,m.g);
 COLOR = vec4(core_color.rgb,core*emission_gain*opacity);
}
