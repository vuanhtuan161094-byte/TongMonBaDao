shader_type canvas_item;
uniform sampler2D baked : filter_linear, repeat_disable;
uniform vec2 camera_origin=vec2(0.0);
uniform vec2 viewport_size=vec2(1280.0,720.0);
uniform vec2 bake_origin=vec2(512.0,224.0);
uniform vec2 bake_world_size=vec2(2560.0,1280.0);
uniform float zoom=1.0;
void fragment(){
 vec2 p=(UV-.5)*viewport_size/zoom+camera_origin;
 COLOR=texture(baked,(p-bake_origin)/bake_world_size+.5);
}
