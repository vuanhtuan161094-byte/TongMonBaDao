shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never;
void fragment() {
    float r=length((UV-.5)*2.0);
    ALBEDO=vec3(.05,.07,.09);
    ALPHA=.30*(1.0-smoothstep(.18,1.0,r));
}
