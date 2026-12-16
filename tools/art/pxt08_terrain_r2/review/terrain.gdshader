shader_type canvas_item;
uniform sampler2D meadow_old : filter_linear, repeat_enable;
uniform sampler2D forest_old : filter_linear, repeat_enable;
uniform sampler2D trail_old : filter_linear, repeat_enable;
uniform sampler2D pavers_old : filter_linear, repeat_enable;
uniform sampler2D meadow_new : filter_linear, repeat_disable;
uniform sampler2D forest_new : filter_linear, repeat_disable;
uniform sampler2D trail_new : filter_linear, repeat_disable;
uniform sampler2D pavers_new : filter_linear, repeat_disable;
uniform float zoom = 1.0;
uniform vec2 camera_origin = vec2(0.0);
uniform bool before = false;
uniform vec2 viewport_size = vec2(1280.0,720.0);
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float noise(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.0-2.0*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
vec3 sample_variant(sampler2D tex,vec2 q,float index){
 vec2 cell=vec2(mod(index,2.0),floor(index*.5));
 // Padded tile: gutter at each end makes wrapped sampling continuous.
 vec2 pixel=cell*264.0+vec2(4.0)+fract(q)*256.0;
 return texture(tex,pixel/528.0).rgb;
}
vec3 blend_variants(sampler2D tex,vec2 world,float scale,float sharpness){
 vec2 q=world/scale;
 // Stagger independent sample coordinates. Continuous interpolation between
 // noise-chosen cells means no visible square boundaries and no macro grid.
 vec2 patch=q*.39;
 float n= noise(patch+vec2(19.1,8.3));
 float m= noise(patch*.67+vec2(2.3,11.7));
 vec3 a=mix(sample_variant(tex,q,0.0),sample_variant(tex,vec2(-q.y,q.x)+vec2(.31,.62),1.0),smoothstep(.23,.77,n));
 vec3 b=mix(sample_variant(tex,q*.91+vec2(.46,.19),2.0),sample_variant(tex,vec2(q.y,-q.x)*1.08+vec2(.74,.13),3.0),smoothstep(.24,.76,m));
 return mix(a,b,smoothstep(.18,.82,noise(patch+vec2(52.6,6.2)))*sharpness);
}
vec3 material_color(int kind,vec2 p){
 if(before){
  if(kind==0)return texture(meadow_old,p/176.0).rgb;
  if(kind==1)return texture(forest_old,p/176.0).rgb;
  if(kind==2)return texture(trail_old,p/176.0).rgb;
  return texture(pavers_old,p/176.0).rgb;
 }
 if(kind==0)return blend_variants(meadow_new,p,176.0,0.72);
 if(kind==1)return blend_variants(forest_new,p,176.0,0.72);
 if(kind==2)return blend_variants(trail_new,p,176.0,0.70);
 // Keep paver joints comparatively legible; avoid heavy 4-way ghosting.
 vec2 q=p/220.0;
 float n=noise(q*.42+vec2(17.7,41.4));
 float phase=clamp(n*4.0,0.0,3.999);
 float idx=floor(phase);
 return mix(sample_variant(pavers_new,q+vec2(idx*.13,idx*.19),idx),
            sample_variant(pavers_new,q+vec2(mod(idx+1.0,4.0)*.13,mod(idx+1.0,4.0)*.19),mod(idx+1.0,4.0)),
            smoothstep(.84,1.0,fract(phase)));
}
void fragment(){
 vec2 p=(UV-.5)*viewport_size/zoom+camera_origin;
 // Standardized material transition laboratory, not production geography.
 float rough=(noise(p*.022)-.5)*34.0;
 float forest=1.0-smoothstep(-305.0,-215.0,p.x+rough+sin(p.y*.013)*31.0);
 float road=1.0-smoothstep(33.0,79.0,abs(p.y-124.0-sin(p.x*.009)*16.0)+rough*.5);
 float stone=smoothstep(192.0,255.0,p.x+rough)*(1.0-smoothstep(-8.0,48.0,p.y+rough*.6));
 vec3 col=material_color(0,p);
 if(forest>.001)col=mix(col,material_color(1,p),forest);
 if(road>.001)col=mix(col,material_color(2,p),road);
 if(stone>.001)col=mix(col,material_color(3,p),stone);
 if(!before)col*=.95+.10*noise(p*.006);
 COLOR=vec4(col,1.0);
}
