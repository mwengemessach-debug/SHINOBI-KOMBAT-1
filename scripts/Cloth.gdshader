shader_type spatial;
render_mode diffuse_toon,specular_disabled,cull_disabled;
uniform sampler2D atlas:source_color,filter_nearest;
uniform vec4 jacket:source_color;
uniform vec4 trim:source_color;
uniform vec4 hair:source_color;
uniform int section;
uniform int style;
void fragment(){
 vec3 t=texture(atlas,UV).rgb;
 float v=max(max(t.r,t.g),t.b);
 bool green=t.g>t.r*1.25 && t.g>t.b*1.05;
 bool skin=t.r>0.78 && t.g>0.29 && t.g<t.r*0.83;
 vec3 c=t;
 if(section==0){if(green)c=jacket.rgb*(0.65+v);else if(t.r>t.g*1.55&&!skin)c=hair.rgb*(0.68+v);if(style==6&&skin)c=vec3(0.75,0.064,0.036);}
 else if(!skin){
 c=(green?jacket.rgb:trim.rgb)*(0.52+v*1.3);
 if(section==2){c=trim.rgb*(0.68+v);float p=UV.y*42.0+sin(UV.x*38.0+float(style))*0.44;if(fract(p)<0.085)c=jacket.rgb;}
 if(section==3)c=mix(c,vec3(0.016,0.018,0.042),0.64);
 if(v<0.028)c=t;
 }
 ALBEDO=c*0.77;EMISSION=c*0.12+pow(1.0-max(dot(NORMAL,VIEW),0.0),3.0)*vec3(0.32,0.15,0.07);
}
