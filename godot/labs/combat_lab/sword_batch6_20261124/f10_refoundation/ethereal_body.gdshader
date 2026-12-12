shader_type canvas_item;
render_mode unshaded, blend_mix;

// Source texture contains three masks, never metallic RGB art.
// Keep the body transparent even while the inner qi flows. This pass provides
// readable color on light terrain; no screen read, no blur, no opaque fill.
uniform float phase_clock = 0.0;
uniform float bright_scene = 0.0;
varying vec4 tint;
void vertex() {
    tint = COLOR;
}
void fragment() {
    vec4 m = texture(TEXTURE, UV);
    float coverage = m.a;
    float body = m.r * coverage;
    float rim = m.g * coverage;
    float vein = m.b * coverage;
    float warp = sin(UV.x * 17.0 - phase_clock * 8.2 + UV.y * 9.0);
    float flow = 0.5 + 0.5 * sin(UV.x * 26.0 - phase_clock * 14.0 + warp * 1.8 + UV.y * 7.0);
    float filament = smoothstep(0.48, 0.92, flow);
    float body_a = body * (0.13 + 0.085 * flow);
    float rim_a = rim * (0.43 + 0.15 * flow);
    float vein_a = vein * (0.15 + 0.14 * filament);
    float alpha = max(body_a, max(rim_a, vein_a));
    vec3 pool = mix(vec3(0.13, 0.65, 0.66), vec3(0.055, 0.42, 0.48), bright_scene);
    vec3 running = mix(vec3(0.59, 0.98, 0.91), vec3(0.15, 0.64, 0.65), bright_scene);
    vec3 edge = mix(vec3(0.80, 1.0, 0.91), vec3(0.10, 0.51, 0.54), bright_scene);
    vec3 col = mix(pool, running, clamp(vein * (0.25 + 0.65 * filament), 0.0, 1.0));
    col = mix(col, edge, clamp(rim, 0.0, 1.0));
    COLOR = vec4(col * tint.rgb, alpha * tint.a);
}
