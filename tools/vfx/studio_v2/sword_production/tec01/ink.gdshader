shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

// Isolated Studio V2 preview. Draw a 320 x 192 quad, origin (76,96).
// Both samplers use straight-alpha, sRGB PNGs on the same 4 x 7 grid.
// The caller owns the clip clock. No TIME-driven activation or repeat.
uniform sampler2D pigment : source_color, filter_linear, repeat_disable;
uniform sampler2D radiance : source_color, filter_linear, repeat_disable;
uniform bool full_plate = false;
uniform bool motion_sheet = false;
uniform int cel : hint_range(0, 27, 1) = 0;
uniform float intensity : hint_range(0.0, 2.0) = 0.72;
varying vec4 tint;

void vertex() {
    tint = COLOR;
}

void fragment() {
    vec2 tile = vec2(float(cel % 4), float(cel / 4));
    vec2 px = vec2(320.0, 192.0);
    vec2 local = clamp(UV * px, vec2(0.5), px - 0.5);
    vec2 uv = (tile + local / px) / vec2(4.0, 7.0);
    if (motion_sheet) {
        int index = clamp(cel, 0, 14);
        vec2 origin = vec2(float(index % 3), float(index / 3));
        vec2 border = vec2(0.5) / vec2(1280.0, 720.0);
        uv = (origin + clamp(UV, border, vec2(1.0) - border)) / vec2(3.0, 5.0);
    }
    if (full_plate) {
        vec2 border = vec2(0.5) / vec2(textureSize(pigment, 0));
        uv = clamp(UV, border, vec2(1.0) - border);
    }
    vec4 body = texture(pigment, uv);
    vec4 light = texture(radiance, uv);
    vec3 ink = body.rgb * body.a + intensity * light.rgb * light.a;
    COLOR = vec4(ink * tint.rgb * tint.a, body.a * tint.a);
}
