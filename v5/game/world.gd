extends Node3D
var kit={}
var obs=[]
var things=[]
var levels=[]
var paints={}
var town
var district={}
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
	sky.sky_horizon_color=Color("f9eed5")
	sky.sky_curve=.22
	sky.ground_horizon_color=Color("c3e9ed")
	sky.ground_bottom_color=Color("448db9")
	sky.sun_angle_max=9
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("dbe7ff")
	env.ambient_light_energy=.65
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	cam.environment=env
	sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-48,-32,0)
	sun.light_color=Color("fff0db")
	sun.light_energy=.507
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
	district=JSON.parse_string(FileAccess.get_file_as_string("res://district.json"))
	for p in district.solid:
		obs.append([city.get_node(p[0]),AABB(Vector3(p[1],p[2],p[3])-Vector3(p[4],p[5],p[6])*.5,Vector3(p[4],p[5],p[6]))])
	for p in district.signs:
		var label=text3(city.get_node(p[0]),Vector3(p[1],p[2],p[3]),p[4],p[5],p[6],p[7])
		label.visibility_range_end=128.
	for o in city.get_children():
		var enamel=o.mesh.surface_get_material(0)
		enamel.vertex_color_use_as_albedo=true
		enamel.vertex_color_is_srgb=false
		if o.name in ["Avenues","Pavement","Riverside","Lake"]:
			var finish=ShaderMaterial.new()
			finish.shader=preload("res://avenue.gdshader")
			finish.set_shader_parameter("waterside",o.name in ["Riverside","Lake"])
			o.material_override=finish
		if o.name.begins_with("Parked") or o.name.begins_with("Scooter") or o.name in ["Hotel","Taxi"]:add_body(o)
		if o.name.begins_with("Tree") or o.name.begins_with("Lamp"):o.visibility_range_end=440.
		if o.name.begins_with("Floor"):
			levels.append(o)
	levels.sort_custom(func(a,b):return a.position.y<b.position.y)
	obs.append([levels[0],AABB(Vector3(-12.5,0,-135),Vector3(25,53,20))])
	things=[part(town,"Curl",Vector3(0,.89,5.1)),part(town,"Squat",Vector3(-4,1.38,.4)),part(town,"Bag",Vector3(4,1.53,.4)),city.get_node("Taxi"),part(town,"Oak",Vector3(0,1.6,-42)),city.get_node("Hotel"),levels[0]]
	for i in 3:things[i].position.y=-200.
	var street_parts=preload("res://street.glb").instantiate()
	town.add_child(street_parts)
	street_parts.name="Harbour" 
	for item in street_parts.get_children():
		item.visibility_range_end=152.
		if str(item.name).begins_with("streetlight") or str(item.name).begins_with("trafficlight"):
			obs.append([item,AABB(Vector3(item.position.x-.31,0,item.position.z-.31),Vector3(.62,5.2,.62))])
		else:add_body(item)
	obs.append([things[4],AABB(Vector3(-.5,0,-42.5),Vector3(1,6,1))])
	club_build()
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

func club_build():pass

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
