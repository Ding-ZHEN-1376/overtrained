shader_type spatial;
render_mode cull_disabled;
varying vec3 local;
uniform float heat=0.;
float hash(vec3 p){
 p=fract(p*vec3(.1031,.103,.0973));
 p+=dot(p,p.yxz+33.33);
 return fract((p.x+p.y)*p.z);
}
float noise3(vec3 p){
 vec3 i=floor(p), f=fract(p);
 f=f*f*(3.-2.*f);
 vec2 d=vec2(0.,1.);
 return mix(mix(mix(hash(i),hash(i+d.yxx),f.x),mix(hash(i+d.xyx),hash(i+d.yyx),f.x),f.y),
 mix(mix(hash(i+d.xxy),hash(i+d.yxy),f.x),mix(hash(i+d.xyy),hash(i+d.yyy),f.x),f.y),f.z);
}
float field(vec3 p){
 return noise3(p)*.54+noise3(p*2.17)*.25+noise3(p*5.)*.12+noise3(p*14.)*.06+noise3(p*40.)*.03;
}
void vertex(){local=VERTEX;}
void fragment(){
 vec3 p=normalize(local);
 float e=field(p*3.4+vec3(4.,2.,0.));
 vec3 sea=mix(vec3(.004,.03,.22),vec3(.016,.58,.88),pow(min(e/.51,1.),5.));
 vec3 land=mix(vec3(.03,.29,.14),vec3(.79,.72,.29),smoothstep(.45,.75,e));
 float cloud=field((p+vec3(0.,sin(p.x*8.)*.037,0.))*vec3(6.,18.,6.)+TIME*.03);
 vec3 body=mix(sea,land,smoothstep(.51,.522,e));
 body=mix(body,vec3(.89,.96,1.),max(smoothstep(.55,.69,cloud),smoothstep(.83,.96,abs(p.y))));
 float rim=pow(1.-max(dot(VIEW,NORMAL),0.),3.);
 if(length(local)<9.98){body=vec3(1.,.16,.003);rim=0.;}
 ALBEDO=body;
 EMISSION=body*.24+rim*vec3(.18,.74,1.)+heat*vec3(.38,.045,.01);
 ROUGHNESS=.84;
}
