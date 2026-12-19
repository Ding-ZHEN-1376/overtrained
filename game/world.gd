extends Node3D
var kit={}
var obs=[]
var things=[]
var levels=[]
var paints={}
var town
var hero
var sky
var sun
var cam
var font
var env
var moon
var moonbase
var outer
var shards=[]
var trails=[]
var bursts=[]
var ring_mesh
const INK="101c32"
const DARK="1c3048"
const BLUE="32536a"
const ICE="84abae"
const CHALK="fff7dd"
const ACID="cefa39"
const HEAT="ff5225"
const AQUA="39f6df"
func node(parent,pos=Vector3.ZERO):
	var o=Node3D.new()
	parent.add_child(o)
	o.position=pos
	return o

func paint(c):
	if c is Material:return c
	if not paints.has(c):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(c.trim_prefix("!"))
		m.roughness=.76
		if c.begins_with("!"):m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		paints[c]=m
	return paints[c]
var cube=BoxMesh.new()
var ball=SphereMesh.new()
func mesh(parent,geo,pos,size,c=null):
	var o=MeshInstance3D.new()
	o.mesh=geo
	if c!=null:o.material_override=paint(c)
	parent.add_child(o)
	o.position=pos
	o.scale=size
	return o
func box(parent,x,y,z,w,h,d,c):
	return mesh(parent,cube,Vector3(x,y,z),Vector3(w,h,d),c)
func text3(parent,pos,word,h,c=CHALK,angle=0):
	var label=Label3D.new()
	label.text=word
	label.font=font
	label.font_size=100
	label.outline_size=0
	label.pixel_size=h/100.0
	label.modulate=Color(c)
	parent.add_child(label)
	label.position=pos
	label.rotation.y=angle
	return label
func part(parent,k,p=Vector3.ZERO,f=1.0):
	return mesh(parent,kit[k],p,Vector3.ONE*f)
func wall(parent,x,y,z,w,h,d,c):
	var o=box(parent,x,y,z,w,h,d,c)
	obs.append([o,AABB(o.position-o.scale*.5,o.scale)])
	return o
func add_body(o):
	var b=o.transform*o.get_aabb()
	obs.append([o,b])

func build():
	font=SystemFont.new()
	font.font_names=PackedStringArray(["Microsoft YaHei","Microsoft YaHei UI","SimHei","Noto Sans CJK SC"])
	font.font_weight=750
	cam=Camera3D.new()
	add_child(cam)
	cam.near=.024
	cam.far=880
	env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("287edc")
	sky.sky_horizon_color=Color("ffd9ab")
	sky.sky_curve=.22
	sky.ground_horizon_color=Color("c3e9ed")
	sky.ground_bottom_color=Color("448db9")
	sky.sun_angle_max=9
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dbe7ff")
	env.ambient_light_energy=.68
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	cam.environment=env
	sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-48,-32,0)
	sun.light_color=Color("fff0db")
	sun.light_energy=.54
	env.fog_enabled=true
	env.fog_density=.00165
	env.fog_sky_affect=.1
	env.fog_light_color=Color("92c3e0")
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=125
	sun.shadow_bias=.035
	town=node(self)
	var source=preload("res://kit.glb").instantiate()
	for o in source.get_children():
		kit[o.name]=o.mesh
	source.free()
	var city=preload("res://town.glb").instantiate()
	town.add_child(city)
	for o in city.get_children():
		var enamel=o.mesh.surface_get_material(0)
		enamel.vertex_color_use_as_albedo=true
		enamel.vertex_color_is_srgb=false
		if o.name.begins_with("Parked") or o.name.begins_with("Block") or o.name in ["Hotel","Taxi"]:add_body(o)
		if o.name.begins_with("Floor"):
			levels.append(o)
	levels.sort_custom(func(a,b):return a.position.y<b.position.y)
	obs.append([levels[0],AABB(Vector3(-12.5,0,-135),Vector3(25,53,20))])
	things=[part(town,"Curl",Vector3(0,.89,5.1)),part(town,"Squat",Vector3(-4,1.38,.4)),part(town,"Bag",Vector3(4,1.53,.4)),city.get_node("Taxi"),part(town,"Oak",Vector3(0,1.6,-42)),city.get_node("Hotel"),levels[0]]
	add_body(things[2])
	obs.append([things[4],AABB(Vector3(-.5,0,-42.5),Vector3(1,6,1))])
	gym()
	for i in range(32):
		var a=i*.7
		var o=node(town,Vector3(cos(a)*320,62+30*sin(11*a),sin(a)*320-60))
		for j in 3:mesh(o,ball,Vector3((j-1)*19,6 if j==1 else 0,0),Vector3(45,14,25),"!fff2df")
	box(town,0,-1.3,0,2700,.3,2700,"237c97")
	hero=node(self)
	ring_mesh=TorusMesh.new()
	ring_mesh.inner_radius=.94
	ring_mesh.outer_radius=1
	ring_mesh.rings=40
	ring_mesh.ring_segments=6
	space()

func gym():
	var t=town
	wall(t,0,3.5,12,24,7,.3,DARK)
	wall(t,0,7,0,24,.22,24,INK)
	box(t,0,.055,0,24,.1,24,INK)
	for x in range(-11,12,2):
		for z in range(-11,12,2):
			box(t,x,.109,z,1.974,.04,1.974,"304256" if (x+z)%4 else "34485b")
	for s in [-1,1]:
		wall(t,s*12,3.5,0,.27,7,24,DARK)
		wall(t,s*9.6,3.5,-12,4.8,7,.3,DARK)
		box(t,s*11.8,3.8,0,.2,5.7,23.9,BLUE)
		box(t,s*11.66,2.72,0,.18,.16,24,"!"+ACID)
		box(t,s*11.66,2.3,0,.18,.48,24,HEAT)
		box(t,s*7.1,3.39,-11.8,.31,6.78,.5,"!"+AQUA)
		for x in [2.35,6.6]:
			box(t,x*s,.14,0,.08,.009,23,CHALK if x<3 else HEAT)
		for z in [-9,-4,1,6,11]:
			box(t,s*11.52,3.54,z,.62,6.88,.65,INK)
			box(t,s*11.13,3.38,z,.12,5,.24,"!"+AQUA)
			box(t,s*5.8,6.68,z,11.9,.35,.37,BLUE)
			box(t,s*5.8,6.45,z,8,.11,.26,"!"+CHALK)
			box(t,s*2.1,6.51,z+2,.15,.12,4.3,HEAT)
		for z in [-7.2,5.8]:
			wall(t,s*9,.64,z,1.21,1.28,5.4,INK)
			for j in range(6):
				for y in [.91,1.48]:
					var item=part(t,"Curl",Vector3(s*9,y,z+(j-2.5)*.82),1.13)
					item.rotation.y=PI*.5
			box(t,s*8.38,1.16,z,.08,.071,5.41,HEAT)
		text3(t,Vector3(s*11.1,4.5,-1.48),"BREAK\nLIMITS",.78,CHALK,-s*PI/2)
		box(t,s*9.5,3.52,-11.7,4,5.94,.09,HEAT)
		text3(t,Vector3(s*9.5,3.82,-11.59),"B / 0"+str(2 if s==1 else 1),.91)
		# Two heavy stations
		box(t,4*s,.159,.5,4,.076,3.3,INK)
		for j in [-1,1]:
			wall(t,s*4+j*1.54,1.68,.15,.18,3.08,.23,HEAT)
			box(t,s*4+j*1.54,1.57,.15,.198,1.27,.26,INK)
			box(t,s*4+j*1.54,.24,.47,.28,.18,2.25,BLUE)
			if s<0:box(t,s*4+j*.95,1.245,.4,.21,.12,.52,BLUE)
		box(t,4*s,3.23,.15,3.29,.24,.56,INK)
		box(t,4*s,3.49,.22,3.26,.54,.5,INK)
		text3(t,Vector3(4*s,3.48,.49),"02   /   杠铃深蹲" if s<0 else "03   /   重拳沙袋",.28,ACID)
		for j in range(5):
			box(t,s*.32,.145,-3-j*1.5,.74,.012,.17,ACID).rotation.y=-s*.48
		for j in range(5):
			box(t,s*(2.58+.19*j),.147,5.7,.093,.016,1.05,HEAT).rotation.y=.39
		box(t,s*.825,.52,5.1,.11,.85,.87,BLUE)
		part(t,"Curl",Vector3(s*.53,.89,5.1))
	wall(t,0,.41,5.1,1.82,.54,.94,INK)
	box(t,0,.691,5.1,1.88,.052,.98,HEAT)
	text3(t,Vector3(0,.536,5.585),"B R E A K E R",.097,CHALK)
	wall(t,0,5.85,-11.74,14.4,1.93,.26,INK)
	text3(t,Vector3(0,5.88,-11.57),"B R E A K E R    //    G Y M",.87,ACID)
	box(t,0,4.88,-11.73,14.4,.066,.29,"!"+HEAT)
	text3(t,Vector3(0,5.9,-11.94),"海 湾 健 身 房   /   B R E A K E R",.63,ACID,PI)
	text3(t,Vector3(0,4.3,11.76),"肌 肉 战 争   //   破 星",1.16,CHALK,PI)
	for s in [-1,1]:
		var l=OmniLight3D.new()
		t.add_child(l)
		l.position=Vector3(s*4,4.8,3)
		l.light_color=Color("fff2dd")
		l.light_energy=1.72
		l.omni_range=11
		l.shadow_enabled=false

var globe
var mantle
var earthmat
var stars
func globe_point(i,j):
	var a=TAU*i/96.0
	var b=PI*(j/48.0-.5)
	var weight=cos(b)
	b+=sin((i%96)*19.11+j*71.7)*.017*weight
	a+=cos((i%96)*7.1+j*12.3)*.023*weight
	return Vector3(cos(a)*cos(b),sin(b),sin(a)*cos(b))*10
func space():
	outer=node(self)
	stars=node(outer)
	var rng=RandomNumberGenerator.new()
	rng.seed=525
	# One draw call for the star field
	var starset=MultiMesh.new()
	starset.transform_format=MultiMesh.TRANSFORM_3D
	starset.mesh=cube
	starset.instance_count=2600
	var points=MultiMeshInstance3D.new()
	points.multimesh=starset
	points.material_override=paint("!deeaff")
	stars.add_child(points)
	for i in starset.instance_count:
		var d=Vector3(rng.randfn(),rng.randfn(),rng.randfn()).normalized()
		starset.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*rng.randf_range(.12,.7)),d*380))
	globe=node(outer)
	earthmat=ShaderMaterial.new()
	earthmat.shader=preload("res://earth.gdshader")
	mantle=mesh(globe,ball,Vector3.ZERO,Vector3.ONE*19.86,"!ff9325")
	var centers=[]
	var surfaces=[]
	for j in 36:
		var t=(j+.5)/18.-1
		var s=sqrt(1-t*t)
		centers.append(Vector3(cos(j*2.4)*s,t,sin(j*2.4)*s))
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		surfaces.append(st)
	for i in 96:
		for j in 48:
			var a=globe_point(i,j)
			var b=globe_point(i+1,j)
			var c=globe_point(i+1,j+1)
			var d=globe_point(i,j+1)
			var best=-1.
			var idx=0
			for q in centers.size():
				var dot=centers[q].dot((a+c)*.05)+rng.randf_range(-.008,.008)
				if dot>best:
					best=dot
					idx=q
			var st=surfaces[idx]
			for v in [a,b,c,a,c,d,a,a*.79,b,b,b*.79,c,c,c*.79,d,d,d*.79,a,a*.79,b*.79,b,b*.79,c*.79,c,c*.79,d*.79,d,d*.79,a*.79,a,a*.79,b*.79,c*.79,a*.79,c*.79,d*.79]:
				st.set_normal(v.normalized())
				st.add_vertex(v)
	for i in centers.size():
		var o=mesh(globe,surfaces[i].commit(),Vector3.ZERO,Vector3.ONE,earthmat)
		shards.append([o,centers[i],rng.randf_range(.86,1.67)])
	for i in 90:
		var a=i*2.4
		var r=rng.randf_range(3.2,15.)
		var o=box(outer,cos(a)*r,sin(a)*r,0,.028,.028,rng.randf_range(3,16),"!"+[ACID,AQUA,CHALK,HEAT][i%4])
		o.visible=false
		trails.append(o)
	moon=mesh(outer,ball,Vector3(0,1,-135),Vector3.ONE*43,"becbdc")
	for i in 40:
		var a=i*2.4
		var r=rng.randf_range(0,.45)
		var o=mesh(moon,ball,Vector3(cos(a)*r,sin(a)*r,sqrt(.245-r*r)),Vector3(.14,.14,.018),"9baac1")
		o.look_at(moon.global_position)
	moonbase=node(outer)
	box(moonbase,0,-1.01,0,350,2,350,"9298ae")
	for i in 230:
		var a=i*2.4
		var r=rng.randf_range(12,130)
		var size=rng.randf_range(.4,2.9) if r<60 else rng.randf_range(8,24)
		var o=box(moonbase,cos(a)*r,-.14,sin(a)*r,size,size*.73,size,"737990" if i%2 else "bbc4cd")
		o.rotation=Vector3(.2,a,.36)
	for i in 26:
		var a=i*2.4
		var r=rng.randf_range(15,65)
		var o=mesh(moonbase,ring_mesh,Vector3(cos(a)*r,0,sin(a)*r),Vector3.ONE*rng.randf_range(1,5),"cacedb")
		o.scale.y=12
	box(moonbase,0,3,-4,.12,6,.12,CHALK)
	box(moonbase,2.25,4.65,-4,4.5,2.49,.12,HEAT)
	text3(moonbase,Vector3(2.25,4.72,-3.92),"破 星  //  01",.64)
	moonbase.visible=false
	outer.visible=false

func burst(p,r,count=18,heavy=false):
	var group=node(self,p)
	var ring=mesh(group,ring_mesh,Vector3.ZERO,Vector3.ONE*.1,"!"+CHALK)
	ring.rotation.x=PI/2
	var bits=[]
	for i in count:
		var dir=Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1)).normalized()
		var sz=randf_range(.04,.19)*r
		var item=mesh(group,cube,Vector3.ZERO,Vector3(sz*.25,sz*.25,sz*2) if not heavy else Vector3.ONE*sz,[DARK,HEAT,ICE,"!"+ACID] [i%4] if heavy else ["!"+CHALK,"!"+ACID,"!"+HEAT][i%3])
		item.look_at(p+dir)
		bits.append([item,dir*r*randf_range(1.1,3)])
	bursts.append([group,0.,r,ring,bits,heavy])
func fx(dt):
	for f in bursts.duplicate():
		f[1]+=dt*(.71 if f[5] else 3.1)
		var u=f[1]
		f[3].scale=Vector3.ONE*(.1+u*2.4)*f[2]
		f[3].visible=u<.46
		for a in f[4]:
			a[0].position=a[1]*sqrt(u)-Vector3.UP*f[2]*u*u
			a[0].scale*=pow(.01,dt)
		if u>=1:
			f[0].queue_free()
			bursts.erase(f)
