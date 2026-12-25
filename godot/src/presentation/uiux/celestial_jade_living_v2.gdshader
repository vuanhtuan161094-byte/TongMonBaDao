shader_type canvas_item;
render_mode unshaded;
// A narrow edge strip, never a fullscreen postprocess. Pixel perimeter is
// updated from actual Control dimensions on resize.
uniform float span_px = 1.0;
uniform float start_px = 0.0;
uniform float perimeter_px = 1.0;
uniform bool vertical = false;
uniform bool reverse = false;
uniform bool animate = true;
uniform vec4 gold : source_color = vec4(1.0, 0.89, 0.60, 1.0);
void fragment() {
    float u = vertical ? UV.y : UV.x;
    if (reverse) { u = 1.0 - u; }
    float length_px = max(1.0, perimeter_px);
    float p = start_px + u * span_px;
    float phase = mod(TIME * 95.0, length_px);
    float d = abs(mod(p - phase + length_px * 0.5, length_px) - length_px * 0.5);
    float pulse = animate ? exp(-d * d / 900.0) : 0.0;
    float v = vertical ? UV.x : UV.y;
    float edge = 1.0 - smoothstep(0.12, 0.5, abs(v - 0.5));
    COLOR = vec4(gold.rgb, edge * (0.09 + pulse * 0.68));
}
