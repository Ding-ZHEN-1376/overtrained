shader_type spatial;
varying vec2 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float hash(vec2 p){vec3 a=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));a+=dot(a,a.yzx+33.33);return fract((a.x+a.y)*a.z);}
void fragment(){
 vec2 tile=fract(pos+.5);
 float seam=smoothstep(.001,.006,min(min(tile.x,1.-tile.x),min(tile.y,1.-tile.y)));
 float grain=hash(floor(pos*190.));
 float speckle=step(.967,grain)*(.16*clamp(1.-length(fwidth(pos))*42.,.0,1.));
 vec3 base=mix(vec3(.157,.204,.247),vec3(.20,.257,.293),hash(floor(pos+.5)));
 ALBEDO=(base+speckle+(grain-.5)*.05)*(.63+.37*seam);
 ROUGHNESS=.86;
}
