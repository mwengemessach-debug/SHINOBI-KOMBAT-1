shader_type spatial;
uniform sampler2D pigment:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D relief:hint_normal,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D wear:filter_linear_mipmap,repeat_enable;
uniform bool deck=false;
uniform vec4 stain:source_color;
varying vec3 wp;
varying vec3 wn;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
void fragment(){
 vec2 uv=deck?wp.xz/525.:vec2(wp.x+wp.z,wp.y)/325.;
 if(!deck && abs(wn.y)>.72)uv=wp.xz/325.;
 vec3 c=texture(pigment,uv).rgb;
 float rough=texture(wear,uv).r;
 vec3 n=texture(relief,uv).rgb;
 NORMAL_MAP=n;NORMAL_MAP_DEPTH=deck?1.3:.74;
 ROUGHNESS=clamp(rough*.84,.22,.94);
 if(deck){
 float reflection=exp(-abs(wp.x+22.+(n.x-.5)*160.)*.006);
 ALBEDO=c*vec3(.57,.54,.62);
 EMISSION=vec3(1.,.58,.23)*reflection*(.035+.13*max(0.,n.y-.39))*(.3+rough)+vec3(.014,.012,.022);
 }else{ALBEDO=stain.rgb*(.08+.86*c.r);ROUGHNESS=.88;SPECULAR=.13;}
}
