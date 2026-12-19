shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec4 tint:source_color=vec4(.02,.035,.07,.69);
void fragment(){
 vec2 p=2.*UV-1.;
 float d=dot(p,p);
 ALBEDO=tint.rgb;
 ALPHA=tint.a*(1.-smoothstep(.04,1.,d));
}
