shader_type canvas_item;
render_mode unshaded;
uniform sampler2D map_depth : filter_nearest, repeat_disable;
uniform float depth_near;
uniform float depth_far;
uniform float foot_depth;
uniform float foot_y;
uniform float depth_slope;
uniform bool occlusion_enabled = true;
varying vec2 map_pixel;
void vertex() {
    map_pixel = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}
void fragment() {
    vec4 p = texture(map_depth, map_pixel / vec2(1280.0, 720.0));
    float q = floor(p.r * 255.0 + 0.5) * 256.0 + floor(p.g * 255.0 + 0.5);
    float z = mix(depth_near, depth_far, q / 65535.0);
    float actor_z = foot_depth - (foot_y - map_pixel.y) * depth_slope;
    if (occlusion_enabled && p.b > 0.5 && z < actor_z - 0.055) {
        COLOR.a = 0.0;
    }
}
