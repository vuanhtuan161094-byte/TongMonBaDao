shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
uniform float phase_clock = 0.0;
uniform float light_scene = 0.0;
uniform float opacity = 1.0;
uniform float accent = 0.0;
void fragment() {
    float fresnel = pow(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 1.6);
    float current = sin(UV.x * 25.0 - phase_clock * 16.0 + sin(UV.y * 6.28318 * 2.0 + UV.x * 9.0) * 1.8);
    float thread = smoothstep(0.56, 0.98, current);
    float spine = pow(abs(cos(UV.y * 6.28318)), 12.0);
    float head = smoothstep(0.78, 0.99, UV.x);
    float focus = clamp(max(fresnel * 0.88, spine * (0.51 + 0.45 * thread)) + head * 0.26, 0.0, 1.0);
    vec3 deep = mix(vec3(0.12, 0.43, 0.74), vec3(0.12, 0.68, 0.64), accent);
    vec3 jade = mix(vec3(0.45, 0.80, 1.0), vec3(0.55, 0.95, 0.81), accent);
    vec3 night = mix(mix(deep, jade, 0.35 + 0.29 * thread), vec3(0.95, 1.0, 0.91), focus);
    vec3 day = mix(deep * vec3(0.38, 0.60, 0.63), vec3(0.94, 1.0, 0.90), focus * 0.85);
    ALBEDO = mix(night, day, light_scene);
    ALPHA = opacity * min(0.72, 0.16 + 0.11 * thread + 0.37 * focus);
}
