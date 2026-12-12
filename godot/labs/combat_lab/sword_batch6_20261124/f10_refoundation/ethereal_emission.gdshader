shader_type canvas_item;
render_mode unshaded, blend_add;

// Shared thin emissive layer. Do not add a filled white blade.
uniform float phase_clock = 0.0;
uniform float bright_scene = 0.0;
varying vec4 tint;
void vertex() {
    tint = COLOR;
}
void fragment() {
    vec4 m = texture(TEXTURE, UV);
    float warp = sin(UV.x * 17.0 - phase_clock * 8.2 + UV.y * 9.0);
    float flow = 0.5 + 0.5 * sin(UV.x * 26.0 - phase_clock * 14.0 + warp * 1.8 + UV.y * 7.0);
    float filament = smoothstep(0.56, 0.95, flow);
    float edge = m.g * (0.22 + 0.08 * flow);
    float vein = m.b * (0.06 + 0.11 * filament);
    float interior = m.r * 0.048 * filament;
    float alpha = min(0.35, max(edge, max(vein, interior))) * m.a;
    alpha *= mix(1.0, 0.65, bright_scene);
    vec3 col = mix(vec3(0.29, 0.84, 0.79), vec3(0.91, 1.0, 0.90), clamp(m.g * 0.68 + filament * 0.32, 0.0, 1.0));
    COLOR = vec4(col * tint.rgb, alpha * tint.a);
}
