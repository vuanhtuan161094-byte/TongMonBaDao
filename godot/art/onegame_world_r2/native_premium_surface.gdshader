shader_type canvas_item;
// Native R1 close-view material only. Reuse original project's authored
// terrain grain; no source geometry, alpha, atlas or world anchor edits.
uniform sampler2D surface_grain : filter_linear, repeat_enable;
uniform float close_strength : hint_range(0.0,1.0) = 0.0;
varying vec2 native_px;

void vertex(){
    native_px=VERTEX;
}

void fragment(){
    vec4 raw=texture(TEXTURE,UV);
    vec2 d=TEXTURE_PIXEL_SIZE;
    vec4 a=texture(TEXTURE,UV+vec2(d.x,0.0));
    vec4 b=texture(TEXTURE,UV-vec2(d.x,0.0));
    vec4 c=texture(TEXTURE,UV+vec2(0.0,d.y));
    vec4 e=texture(TEXTURE,UV-vec2(0.0,d.y));
    // Do not sharpen across cutout silhouettes or transparent sprite edges.
    float support=smoothstep(0.94,0.999,min(raw.a,min(min(a.a,b.a),min(c.a,e.a))));
    vec3 high=clamp(raw.rgb-(a.rgb+b.rgb+c.rgb+e.rgb)*0.25,vec3(-0.065),vec3(0.065));
    float luminance=dot(raw.rgb,vec3(0.299,0.587,0.114));
    float chroma=max(max(raw.r,raw.g),raw.b)-min(min(raw.r,raw.g),raw.b);
    // Quiet material grain on subdued green/stone tones. Preserve bright
    // highlights, dark contours, saturated flowers/water, and existing alpha.
    float meadow=smoothstep(0.015,0.10,raw.g-raw.r)*smoothstep(0.025,0.15,raw.g-raw.b);
    float stone=(1.0-smoothstep(0.04,0.18,chroma))*smoothstep(0.26,0.46,luminance)*(1.0-smoothstep(0.78,0.94,luminance));
    float mask=max(meadow,stone)*support;
    vec3 grain=texture(surface_grain,native_px/vec2(188.0,97.76)).rgb;
    float relief=clamp(dot(grain,vec3(0.333333))-0.91,-0.11,0.08);
    COLOR.rgb=clamp(COLOR.rgb+high*0.60*support*close_strength,vec3(0.0),vec3(1.0));
    COLOR.rgb=clamp(COLOR.rgb*(1.0+relief*1.40*mask*close_strength),vec3(0.0),vec3(1.0));
}
