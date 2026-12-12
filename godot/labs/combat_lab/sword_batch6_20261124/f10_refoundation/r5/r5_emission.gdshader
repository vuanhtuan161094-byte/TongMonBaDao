shader_type canvas_item;
render_mode unshaded, blend_add;
uniform float phase_clock = 0.0;
uniform float bright_scene = 0.0;
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
    vec4 paint = texture(TEXTURE, UV);
    float lightness = dot(paint.rgb, vec3(0.2126, 0.7152, 0.0722));
    float current = 0.5 + 0.5 * sin(UV.x * 21.0 - phase_clock * 12.5 + sin(UV.y * 12.0 + UV.x * 8.0) * 1.5);
    float core = smoothstep(0.75, 0.97, lightness);
    float a = min(0.19, paint.a * (0.025 + 0.18 * core) * (0.65 + 0.35 * current)) * mix(1.0, 0.24, bright_scene);
    COLOR = vec4(mix(paint.rgb, vec3(0.90, 1.0, 0.93), core * 0.16) * tint.rgb, a * tint.a);
}
