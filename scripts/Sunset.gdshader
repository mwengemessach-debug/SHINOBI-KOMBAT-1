shader_type spatial;
render_mode unshaded,cull_disabled;
float h(vec2 p){return fract(sin(dot(mod(p,321.0),vec2(42.23,19.27)))*4718.32);}
float noise(vec2 p){vec2 a=floor(p);vec2 b=smoothstep(vec2(0.),vec2(1.),fract(p));return mix(mix(h(a),h(a+vec2(1,0)),b.x),mix(h(a+vec2(0,1)),h(a+vec2(1,1)),b.x),b.y);}
void fragment(){vec2 p=SCREEN_UV;float d=length((p-vec2(.52,.37))*vec2(1.778,1));vec3 sky=mix(vec3(.032,.025,.09),vec3(1.,.22,.058),smoothstep(.01,.44,p.y));vec2 q=p*vec2(5.,19.)+TIME*.015;float n=noise(q)*.56+noise(q*2.)*.28+noise(q*4.)*.16;sky=mix(sky,vec3(.11,.037,.092),smoothstep(.46,.78,n)*.68);sky+=vec3(1.,.48,.12)*exp(-d*8.)*1.7;sky+=vec3(1.,.86,.48)*(1.-smoothstep(.098,.101,d));ALBEDO=sky;}
