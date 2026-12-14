// Source candidate only; not installed in game or Studio. Godot 4 canvas_item.
// mask channels contain alpha-weighted body/core/accent derived from source.
shader_type canvas_item;
render_mode unshaded, blend_mix;
uniform sampler2D material_mask : filter_linear, repeat_disable;
uniform vec4 body_color : source_color = vec4(0.686,0.765,0.835,1.0);
uniform vec4 shadow_color : source_color = vec4(0.282,0.341,0.408,1.0);
uniform vec4 core_color : source_color = vec4(0.976,0.976,0.949,1.0);
uniform vec4 accent_color : source_color = vec4(0.847,0.714,0.486,1.0);
uniform float opacity : hint_range(0.0,1.0) = 1.0;
uniform float source_mix : hint_range(0.0,1.0) = 0.30;
void fragment(){
 vec4 src = texture(TEXTURE, UV);
 vec4 m = texture(material_mask, UV);
 float a = m.a;
 float denom = max(a,0.00392);
 vec3 weights = clamp(m.rgb/denom,vec3(0.0),vec3(1.0));
 vec3 body = mix(shadow_color.rgb,body_color.rgb,weights.r);
 vec3 value = mix(body,accent_color.rgb,weights.b*0.24);
 value = mix(value,core_color.rgb,weights.g);
 COLOR = vec4(mix(value,src.rgb,source_mix),a*opacity);
}
