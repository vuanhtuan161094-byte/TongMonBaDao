shader_type canvas_item;
render_mode unshaded, blend_mix;
// R5B: coherent translucent brush body; motion modulates existing authored alpha.
uniform float phase_clock = 0.0;
uniform float bright_scene = 0.0;
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
    vec4 paint = texture(TEXTURE, UV);
    float flow = sin(UV.x * 21.0 - phase_clock * 12.5 + sin(UV.y * 12.0 + UV.x * 8.0) * 1.5);
    float flow2 = sin(UV.x * 36.0 - phase_clock * 18.0 + UV.y * 7.0);
    vec2 warp_uv = clamp(UV + vec2(0.004 * flow2, 0.011 * flow * sin(UV.x * 3.14159)), vec2(0.0), vec2(1.0));
    vec4 moving = texture(TEXTURE, warp_uv);
    vec3 liquid = mix(paint.rgb, moving.rgb, 0.32);
    float core = smoothstep(0.66, 0.95, dot(liquid, vec3(0.2126, 0.7152, 0.0722)));
    vec3 night = mix(liquid * (0.87 + 0.13 * (0.5 + 0.5 * flow)), vec3(0.91, 1.0, 0.92), core * 0.18);
    vec3 day = mix(liquid * vec3(0.29, 0.66, 0.70), vec3(0.78, 0.97, 0.90), core * 0.54);
    float a = min(0.80, paint.a * (0.83 + 0.14 * (0.5 + 0.5 * flow) + 0.06 * (0.5 + 0.5 * flow2)));
    COLOR = vec4(mix(night, day, bright_scene) * tint.rgb, a * tint.a);
}
