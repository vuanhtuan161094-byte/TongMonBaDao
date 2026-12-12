shader_type canvas_item;
// P2: separate material detail. Source R1 is a baked composite: use
// conservative source-pixel palette masks, never pretend there is an authored
// material-ID buffer. Unknown colors, cutout edges and bright accents stay
// unchanged. No cross-material grass stamps or full-screen sharpening.
uniform sampler2D grass_detail : filter_linear, repeat_enable;
uniform sampler2D stone_detail : filter_linear, repeat_enable;
uniform sampler2D wood_detail : filter_linear, repeat_enable;
uniform float close_strength : hint_range(0.0,1.0) = 0.0;
varying vec2 native_px;

void vertex(){
    native_px=VERTEX;
}

void fragment(){
    // CanvasItem COLOR already contains the original texture and draw tint.
    // Only one additional detail texture sample for a classified pixel.
    vec3 base=COLOR.rgb;
    float luma=dot(base,vec3(0.299,0.587,0.114));
    float chroma=max(max(base.r,base.g),base.b)-min(min(base.r,base.g),base.b);
    float edge=smoothstep(0.96,0.999,COLOR.a);
    // Exclude flat outer matte / untextured preview fills. Preserve the
    // original matte (0.137,0.231,0.192) with the same low-luma guard.
    float body=smoothstep(0.26,0.39,luma);
    float grass=smoothstep(0.022,0.067,base.g-base.r)*smoothstep(0.048,0.125,base.g-base.b)*body;
    // Mid-tone neutral / slightly warm or cool stone. Strong green, warm
    // dark wood and high-key white foliage cannot enter the stone branch.
    float stone=(1.0-smoothstep(0.047,0.105,chroma))*smoothstep(0.37,0.48,luma)*(1.0-smoothstep(0.73,0.86,luma));
    float wood=smoothstep(0.045,0.09,base.r-base.g)*smoothstep(0.023,0.065,base.g-base.b)*smoothstep(0.12,0.22,luma)*(1.0-smoothstep(0.43,0.58,luma));
    // Mutually exclusive selection. In particular stone never samples the
    // grass texture, and pink/red foliage is not classified as wood.
    float value=0.5;
    float weight=0.0;
    if(grass>0.10 && grass>=stone && grass>=wood){
        value=texture(grass_detail,native_px/vec2(173.0,139.0)).r;
        weight=grass*0.46;
    }else if(stone>0.10 && stone>=wood){
        value=texture(stone_detail,native_px/vec2(137.0,113.0)).r;
        weight=stone*0.38;
    }else if(wood>0.10){
        value=texture(wood_detail,native_px/vec2(116.0,172.0)).r;
        weight=wood*0.48;
    }
    // Keep the source color/shading hierarchy, alpha, crop and silhouettes.
    // Detail is intentionally subtle, never a substitute for a high-res bake.
    COLOR.rgb=clamp(base*(1.0+(value-0.50196)*weight*close_strength*edge),vec3(0.0),vec3(1.0));
}
