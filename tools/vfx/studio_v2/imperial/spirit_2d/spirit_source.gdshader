shader_type canvas_item;
render_mode unshaded;
// Authoring candidate only. No runtime registration; preserve source alpha and receipt timing.
uniform float alpha_power : hint_range(1.0, 2.5) = 1.28;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform vec4 body_color : source_color = vec4(0.08, 0.44, 0.84, 1.0);
uniform float body_strength : hint_range(0.0, 0.5) = 0.12;
void fragment() {
    vec4 src = texture(TEXTURE, UV);
    float a = 1.0 - pow(max(0.0, 1.0 - src.a), alpha_power);
    vec3 rgb = mix(src.rgb, body_color.rgb, body_strength * (1.0 - smoothstep(0.2, 0.85, a)));
    COLOR = vec4(rgb, a * opacity) * COLOR;
}
