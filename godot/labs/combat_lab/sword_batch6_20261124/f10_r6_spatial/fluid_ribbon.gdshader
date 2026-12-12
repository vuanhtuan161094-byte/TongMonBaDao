shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform float phase_clock = 0.0;
uniform float light_scene = 0.0;
void fragment() {
    float axis = abs(UV.y * 2.0 - 1.0);
    float feather = 1.0 - smoothstep(0.16, 1.0, axis);
    float core = pow(max(0.0, 1.0 - axis), 5.0);
    float stream = 0.5 + 0.5 * sin(UV.x * 23.0 - phase_clock * 18.0 + sin(UV.y * 12.0) * 1.6);
    float falloff = smoothstep(0.0, 0.12, UV.x) * (1.0 - smoothstep(0.90, 1.0, UV.x));
    vec3 base = COLOR.rgb;
    vec3 night = mix(base * vec3(0.45, 0.74, 0.89), vec3(0.97, 1.0, 0.91), core * (0.60 + 0.40 * stream));
    vec3 day = mix(base * vec3(0.22, 0.46, 0.60), vec3(0.94, 0.99, 0.91), core * (0.65 + 0.35 * stream));
    ALBEDO = mix(night, day, light_scene);
    ALPHA = min(0.84, COLOR.a * falloff * feather * (0.46 + 0.30 * core + 0.13 * stream));
}
