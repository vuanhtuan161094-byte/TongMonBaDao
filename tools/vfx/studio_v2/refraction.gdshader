shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
varying vec4 tint;
void vertex(){ tint = COLOR; }
void fragment() {
    vec2 p = UV - vec2(0.5);
    float r = length(p);
    float rim = 1.0 - smoothstep(0.0, 0.09, abs(r - 0.32));
    vec2 uv = SCREEN_UV + p * SCREEN_PIXEL_SIZE * (rim * 52.0);
    vec4 mask = texture(TEXTURE, UV);
    vec3 light = texture(scene, uv).rgb + vec3(0.07,0.16,0.21)*rim;
    COLOR = vec4(light + mask.rgb * mask.a * 0.65, max(rim, mask.a)) * tint;
}
