// Both passes use the same atlas coordinates and the same Studio time, including on seek.
uniform sampler2D silhouette : filter_linear, repeat_disable;
uniform sampler2D current : filter_linear, repeat_enable;
uniform sampler2D erosion : filter_linear, repeat_disable;
uniform float seconds;
uniform float body_opacity : hint_range(0., 1.) = 0.94;
uniform float edge_width : hint_range(0.01, 0.15) = 0.045;
uniform float flow_speed = 1.55;
uniform bool filaments = true;
uniform bool dissolve = true;
uniform vec4 bronze : source_color = vec4(.388,.255,.133,1.);
uniform vec4 amber : source_color = vec4(.745,.522,.208,1.);
uniform vec4 gold : source_color = vec4(.949,.769,.424,1.);
uniform vec4 ivory : source_color = vec4(1.,.914,.675,1.);
uniform vec4 heart : source_color = vec4(1.,.98,.91,1.);

void vertex(){
    float t = seconds - .20;
    float open = smoothstep(.0,.15,max(t,.04));
    // Lead the trailing bevel. The advancing point curls back at the end of the cut.
    VERTEX.xy += vec2(11.,-16.) * (1.-smoothstep(0.,.105,max(t,.04))) * (1.-UV.x);
    VERTEX.y += (1.-open)*UV.x*(7.-UV.y*3.) - 6.*smoothstep(.12,.33,t)*UV.x;
    VERTEX.x += (open-1.)*UV.x*13. + 3.*smoothstep(.13,.36,t)*UV.x;
}

void fragment(){
    float t = seconds - .20;
    float u = UV.x;
    float v = UV.y;
    float sweep = pow(clamp(t/.142,0.,1.),1.56);
    float reveal = 1.-smoothstep(1.09*sweep-.10,1.09*sweep,u);
    float s = max(0.001,pow(max(0.,sin(3.14159265*u)),.74)*(.55+.6*u));
    float ridge = .72+.025*sin(u*9.);
    float d = (ridge-v)/s;
    float phase = t*flow_speed + .036*sin(13.*t);
    vec2 stream = vec2(u*1.06-phase,d*.89+.18);
    float flow = texture(current,stream).a;
    float vein = texture(current,stream*vec2(1.43,.84)-vec2(.38*phase,.1)).a;
    float fine = pow(.5+.5*cos(61.*d+u*13.+2.7*sin(u*17.-phase*7.+d*8.)),12.);
    float ink = filaments ? flow*.86+vein*.31+fine*.49 : 0.;
    float cover = texture(silhouette,UV).a;
    float field = texture(erosion,UV).a;
    float burn = smoothstep(.117,.375,t);
    float cut = field-.19*abs(d)*2.+.06*ink-burn*1.16+.19;
    float alpha = reveal * cover * (1.-smoothstep(.29,.405,t));
    float survival = dissolve ? smoothstep(.0,.067,cut) : 1.;
    float rim = exp(-abs(d+.068)/edge_width) + .74*exp(-abs(d-.541)/.016);
    float peak = exp(-abs(d-.041)/.099);
    float k = .65*peak + .52*rim + .52*ink;
    vec3 tint = mix(bronze.rgb,amber.rgb,smoothstep(0.,.33,k));
    tint = mix(tint,gold.rgb,smoothstep(.20,.65,k));
    tint = mix(tint,ivory.rgb,smoothstep(.58,1.,k));
    tint = mix(tint,heart.rgb,smoothstep(.74,1.15,ink)*.83);
    float thickness = clamp(.22+peak*1.8+ink*.76+rim*.93,.0,1.);
#ifdef HOT_CORE
    float core = 1.-smoothstep(.008,.069+ink*.021,abs(d-.026));
    float linger = dissolve ? smoothstep(-.19,-.075,cut) : 1.;
    float glint = .77+.22*sin(34.*u-46.*t);
    float light = (core+.22*peak+.17*ink*glint+.12*rim)*linger;
    COLOR = vec4(mix(vec3(1.,.34,.055),heart.rgb,core), alpha*light);
#else
    COLOR = vec4(tint,alpha*survival*thickness*body_opacity);
#endif
}
