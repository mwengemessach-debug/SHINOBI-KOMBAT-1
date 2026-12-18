shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D panorama:source_color,filter_linear_mipmap,repeat_disable;
void fragment(){
 vec2 uv=(SCREEN_UV-vec2(.5))*vec2(.946,1.04)+vec2(.5,.587);
 uv.x+=CAMERA_POSITION_WORLD.x*.000135;
 uv=(uv-.5)*(1.-clamp((1600.-CAMERA_POSITION_WORLD.z)*.0002,0.,.05))+.5;
 vec3 c=texture(panorama,uv).rgb;
 float haze=sin(TIME*.51+uv.x*8.+uv.y*16.)*.012+.018;
 c+=vec3(1.,.77,.55)*haze*smoothstep(.3,.72,uv.y);
 ALBEDO=c*(.98-.44*pow(abs(uv.x-.5)*2.,3.));
}
