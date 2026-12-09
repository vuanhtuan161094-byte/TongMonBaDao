shader_type canvas_item;
render_mode unshaded;
// Texture-only UI/environment motion. No screen sampling, simulation or combat.
uniform float phase = 0.0;
uniform float amplitude : hint_range(0.0,0.03) = 0.009;
uniform float speed : hint_range(0.0,4.0) = 1.0;
uniform float opacity : hint_range(0.0,1.0) = 1.0;
uniform int motion_mode = 0; // 0 flow, 1 mist, 2 water
varying vec4 item_modulate;
void vertex() { item_modulate = COLOR; }
void fragment() {
    vec2 p = UV;
    float t = phase * speed;
    float edge = smoothstep(0.0,0.07,p.x)*smoothstep(0.0,0.07,1.0-p.x)*smoothstep(0.0,0.07,p.y)*smoothstep(0.0,0.07,1.0-p.y);
    if (motion_mode == 2) {
        p.x += sin(p.y*35.0-t*2.5)*amplitude*edge;
        p.y += sin(p.x*18.0+t)*amplitude*0.30*edge;
    } else {
        p.x += sin(p.y*8.0-t)*amplitude*edge;
        p.y += sin(p.x*5.0+t*0.6)*amplitude*0.55*edge;
    }
    vec4 c = texture(TEXTURE,clamp(p,vec2(0.0),vec2(1.0)));
    float breathe = motion_mode == 2 ? 0.91+0.09*sin(t*1.7+p.y*12.0) : 0.92+0.08*sin(t);
    COLOR = vec4(c.rgb,c.a * opacity * breathe) * item_modulate;
}
