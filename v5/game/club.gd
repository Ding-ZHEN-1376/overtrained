extends "res://world.gd"
const WORK={0:"哑铃弯举",1:"杠铃深蹲",2:"重拳沙袋",10:"杠铃硬拉",11:"高位下拉",12:"坐姿推胸",13:"坐姿腿屈伸",17:"药球转体",18:"健身椅"}
const Plan=preload("res://plan.gd")
var book=Plan.new()
var iron=preload("res://iron.gd").new()
var effort_now={}
var sore_group=-1
var sore_left=0.
var stalled=0.
var rack_bump={}
var shelf_new=true
var log_from=-1
const STOPS=[Vector3(-11.63,0,-22.7),Vector3(11.63,0,-22.7),Vector3(11.63,0,-42.8),Vector3(-11.63,0,-42.8)]
const SERVICES=["港湾食堂","能量药店","扳手车行","大力披萨"]
var waybill={}
var grab={}
var hot_object={}
var focus_stock={}
var bench_angle=0.
var lifts=[]
var citizens=[]
var facades=[]
var shop_signs=[[],[],[],[]]
var gym_nodes=[]
var last_earn=""
# The chosen move belongs to the hands or the bench. The physical pair stays on loan until returned.
var standing_move=0
var bench_move=18
var rack_pick=-1
var rack_x=0.
var rack_row=0
var selected_since=0.
var returning_to={}
var bench_from=Vector3.ZERO
var bench_yaw=0.
var bench_pitch=0.
var handoff=0.
var last_gain_group=-1
var last_gain_value=0.
var joint=Vector3.ZERO
var facilities=[]
var depot_rings=[]
var freight=-1
var drop_at=-1
var desk=-1
var page=""
var turntable=.23
var studio
var studio_y=1088.
var auto_rep=false
var queued=false
var active_move=-1
func routine(st):
	if not engaged.is_empty() and st.id==engaged.id and active_move>=0:return active_move
	if st.k==18:return bench_move
	if st.k==0:return standing_move
	return st.k
func market_build():
	for j in 4:
		var a=STOPS[j]
		var side_sign=signf(a.x)
		var col=[HEAT,AQUA,"ffba3d","ffba3d"][j]
		var spot=node(town,Vector3(side_sign*(14.895 if j<2 else 14.16),.08,a.z))
		spot.rotation.y=-side_sign*PI/2
		facilities.append(spot)
		shop_signs[j].append(spot)
		unit(spot,["Diner","Pharmacy","Unload","Depot"][j])
		if j<2:
			bound(spot,spot.position+Vector3(-.61*side_sign,1.44,0),Vector3(1.28,2.88,5.42))
			box(spot,0,2.727,1.165,4.77,.517,.057,INK)
			text3(spot,Vector3(0,2.718,1.205),["食 堂   /   FUEL","药 店   /   LAB"][j],.312,CHALK)
		else:
			bound(spot,spot.position+Vector3.UP*1.3,Vector3(1.36,2.6,3.04))
			text3(spot,Vector3(0,2.187,.82),SERVICES[j]+"   /   委托",.246,CHALK)
		if j==3:
			for h in 3:unit(spot,"Boxes",Vector3(-.623,1.537+h*.29,.036))
			for h in 2:unit(spot,"Boxes",Vector3(.632,2.025+h*.29,.036))
		var flag=text3(spot,Vector3(0,5.363,1.52),["食堂","药店","车行","披萨"][j],.458,"ffef3a" if j!=1 else AQUA)
		flag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		flag.outline_size=24
		flag.outline_modulate=Color(INK)
		var lamp=OmniLight3D.new()
		spot.add_child(lamp)
		lamp.position=Vector3(0,2.11,1.8)
		lamp.light_color=Color("fff6cf" if j!=1 else "b4ffea")
		lamp.light_energy=1.19
		lamp.omni_range=4.1
		var band=mesh(town,ring_mesh,Vector3(a.x,.164 if j<2 else .128,a.z),Vector3(1.,.25,1.),"!"+col)
		depot_rings.append(band)
	for s in [-1,1]:
		var a=Vector3(s*10.97,.145,-3.17)
		var p=node(town,a)
		var mat=unit(p,"TwistBase")
		var ball3=unit(p,"TwistBall",Vector3(0,.37,-.561))
		text3(p,Vector3(0,.113,.561),"CORE",.151,AQUA).rotation.x=-PI/2
		stations.append({"k":17,"at":a,"root":p,"main":mat,"kg":8,"id":stations.size(),"move":ball3,"rest":ball3.transform})
	studio=node(self,Vector3.UP*studio_y)
	box(studio,0,1,2,18,9,.1,"!14263d")
	for j in range(-16,17):
		box(studio,0,j*.19,1.89,13,.005,.012,"!253d52")
		box(studio,j*.19,1,1.9,.005,6,.009,"!20364f")
	for j in range(3):
		box(studio,.47+j*.188,1,1.81,.119,6,.018,"!245369").rotation.z=.42
	for j in 2:
		var lamp=OmniLight3D.new()
		studio.add_child(lamp)
		lamp.position=Vector3(1.3 if j else -1.55,2.14,-1.33 if j else .4)
		lamp.light_color=Color("ffe9df" if j else "50fbff")
		lamp.omni_range=4.75
		lamp.light_energy=2.2
	var drum=CylinderMesh.new()
	drum.top_radius=.78
	drum.bottom_radius=.78
	drum.height=.15
	mesh(studio,drum,Vector3(0,-.072,0),Vector3.ONE,"293d54")
	mesh(studio,ring_mesh,Vector3(0,.007,0),Vector3(.73,.183,.73),"!"+AQUA)
	studio.hide()
func nearest_desk(p):
	for j in 4:
		var d=p-STOPS[j]
		if Vector2(d.x,d.z).length()<1.836:return j
	return -1
var hardware={}
var stations=[]
var doors=[]
var glass
var nearby={}
var engaged={}
var carried={}
var slot_marker
var slot_label
var pulse=0.
var door_t=0.
var light_mat
var edge_mat
var cable_mesh
var footprint
var shadow_material
var flat=PlaneMesh.new()
func shadow(p,x,z,w,d,y=.014):
	var o=mesh(p,flat,Vector3(x,y,z),Vector3(w,1,d),shadow_material)
	o.cast_shadow=0
	return o
var gym_reps=0
func unit(p,key,at=Vector3.ZERO):
	return mesh(p,hardware[key],at,Vector3.ONE)
func club_build():
	iron.setup(self)
	shadow_material=ShaderMaterial.new()
	shadow_material.shader=preload("res://contact.gdshader")
	flat.size=Vector2.ONE
	footprint=shadow(town,0,0,.926,.546,.167)
	var parts=preload("res://club.glb").instantiate()
	for o in parts.get_children():hardware[o.name]=o.mesh
	parts.free()
	var extra=preload("res://market.glb").instantiate()
	for o in extra.get_children():hardware[o.name]=o.mesh
	extra.free()
	var old_size=town.get_child_count()
	unit(town,"Pavilion")
	unit(town,"Lobby")
	slot_marker=node(town)
	slot_label=text3(slot_marker,Vector3(0,.294,0),"",.092,ACID)
	slot_label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	slot_label.outline_size=22
	slot_label.outline_modulate=Color(INK)
	for s in [-1,1]:
		box(slot_marker,.22*s,0,0,.012,.237,.017,"!"+ACID)
		for j in [-1,1]:box(slot_marker,.18*s,.118*j,0,.092,.012,.017,"!"+ACID)
	box(slot_marker,0,-.129,0,.438,.017,.022,"!"+ACID)
	slot_marker.hide()
	for s in [-1,1]:
		for z in [-22.7,-42.8]:
			var id=(0 if s<0 else 1) if z>-30 else (3 if s<0 else 2)
			var shop=SERVICES[id]
			var building=town.get_child(0).get_node(["WestShop","EastShop","EastJobs","WestJobs"][id])
			facades.append(building)
			bound(building,Vector3(19.4*s,2.5,z),Vector3(8.64,5.,8.57))
			text3(building,Vector3(15.191*s,3.94,z),shop,.595,CHALK,-s*PI/2.)
			text3(building,Vector3(19.4*s,3.909,z+4.328),shop,.539,CHALK)
			text3(building,Vector3(14.12*s,4.123,z+4.021),["FOOD","LAB","AUTO","PIZZA"][id],.41,CHALK)
		for j in range(3):bound(town,Vector3(s*(3.45+j*3),.459,-17.13),Vector3(.21,.913,.21))

	var f=ShaderMaterial.new()
	f.shader=preload("res://rubber.gdshader")
	box(town,0,.07,0,26,.12,24,f)
	# Maple running lane linking the two doors and the main hall.
	for i in 22:
		var x=(i-10.5)*.137
		box(town,x,.132,0,.136,.015,23.93,["be895a","ce9b67","c78e5d","c79265","b57d52"][i%5])
	for j in 15:
		box(town,0,.134,-7.66-j*.295,25.73,.019,.289,"688082" if j%2 else "647b7c")
	for j in 4:
		box(town,0,.145,-7.94-j*1.1,4.36,.01,.055,CHALK)
	for s in [-1,1]:
		box(town,s*1.556,.14,1.7,.06,.027,19.1,"!ff9736")
		for j in 6:
			box(town,s*.171,.145,8-j*2.65,.415,.015,.067,CHALK).rotation.y=-s*.5
		for x in [5.38,9.017]:
			box(town,s*x,.137,1.67,.042,.016,18.39,"789897")
		for z in [-5.32,-.52,4.28,8.94]:
			box(town,s*7.17,.136,z,10.49,.014,.039,"789897")
		for z in [-11.82,-7.54]:
			bound(town,Vector3(s*7.69,2.4,z),Vector3(10.62,4.8,.19))
			bound(town,Vector3(0,4.98,z),Vector3(4.92,1.84,.29))
		bound(town,Vector3(12.71*s,3.,0),Vector3(.54,6.,24))
		bound(town,Vector3(6.1*s,.7,-9.34),Vector3(3.48,1.41,.92))
		bound(town,Vector3(10.*s,1.26,-8.22),Vector3(4.12,2.52,1.))
		bound(town,Vector3(s*3.75,.68,-10.46),Vector3(.54,1.36,.54))
		text3(town,Vector3(6.46*s,2.61,11.5),"MOVE  /  MORE" if s>0 else "BREAK  /  LIMITS",.77,CHALK,PI)
		text3(town,Vector3(6.46*s,1.761,11.5),"海 湾 力 量 俱 乐 部    +    02",.269,ACID,PI)
		for z in [-3.42,1.16,6.23]:
			var l=OmniLight3D.new()
			town.add_child(l)
			l.position=Vector3(5.1*s,4.32,z+1.1)
			l.light_color=Color("fff0dd" if z>2 else "dbf7ff")
			l.omni_range=9.
			l.omni_attenuation=1.32
			l.light_energy=1.874
			l.position.y=3.85
			if absf(z)<1.4:
				l.shadow_enabled=true
				l.shadow_bias=.107
	bound(town,Vector3(0,2.87,11.9),Vector3(26,5.8,.26))
	bound(town,Vector3(0,8.88,0),Vector3(26,7.22,24))
	glass=StandardMaterial3D.new()
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color("52a7b62b")
	glass.roughness=.16
	for z in [-11.82,-7.54]:
		for s in [-1,1]:
			box(town,s*7.57,2.13,z,9.923,3.8,.044,glass).cast_shadow=0
			var door=node(town,Vector3(s*1.19,.13,z+.16))
			doors.append([door,s])
			box(door,0,1.96,0,2.39,3.91,.044,glass).cast_shadow=0
			for u in [-1,1]:box(door,u*1.177,1.96,0,.071,3.91,.071,INK)
			for y in [.069,1.14,3.78]:box(door,0,y,0,2.39,.075,.072,CHALK)
			box(door,-s*.896,1.29,.098,.042,.71,.057,"ff8937")
		text3(town,Vector3(0,4.575,z+.18),"出 口     /     海 湾 大 道    ↑" if z>-10 else "海 湾 大 道     /     02",.395,AQUA)
	box(town,0,5.237,-13.91,12.03,1.029,.208,INK)
	box(town,0,4.733,-13.923,12.05,.04,.224,"!"+ACID)
	for s in [-1,1]:
		for j in 3:box(town,s*(4.57+j*.3),5.24,-14.03,.142,.567,.031,"!"+HEAT).rotation.z=-.36
	text3(town,Vector3(0,5.242,-14.038),"海 湾 力 量    /    BREAKWATER",.511,CHALK,PI)
	text3(town,Vector3(0,4.69,-7.75),"训 练 大 厅    /    TRAINING",.45,CHALK,PI)
	for s in [-1,1]:
		# Adjustable strip lights along the aisle
		for z in [-4.,2.1,6.7]:
			var light=SpotLight3D.new()
			town.add_child(light)
			light.position=Vector3(s*2.365,4.63,z+.97)
			light.rotation_degrees.x=-71
			light.light_color=Color("fff4df")
			light.spot_range=7.4
			light.spot_angle=54.
			light.light_energy=2.85
			light.spot_attenuation=.68
		placard(4.438*s,5.14,"01   自由重量   /   FREE" if s<0 else "02   健身椅   /   BENCH",HEAT)
		placard(5.14*s,.53,"03   背部与腿   /   PULL" if s<0 else "04   胸肩与腿   /   PUSH",AQUA)
		placard(5.14*s,-4.91,"05   深蹲区   /   SQUAT",HEAT)
		if s<0:setup_station(0,-2.862,6.47,0)
		else:bench(2.862,6.47,0.)
		bench(s*8.24,-2.34,.56 if s<0 else 1.34)
		text3(town,Vector3(s*7.23,2.95,-7.27),"←   食 堂" if s<0 else "药 店   →",.46,CHALK)
		box(town,s*7.23,2.94,-7.4,5.29,.962,.138,INK)
		box(town,s*7.23,2.48,-7.299,5.25,.062,.035,"!"+(HEAT if s<0 else AQUA))
		setup_station(10,s*7.025,6.47,1 if s<0 else 2)
		setup_station(2,s*10.76,6.19,0)
		setup_station(1,s*3.93,-3.28,2 if s<0 else 1)
		setup_station(11 if s<0 else 12,s*3.22,1.87,0)
		setup_station(13,s*7.,1.87,0)
		setup_station(12 if s<0 else 11,s*10.58,1.87,0)
	light_mat=StandardMaterial3D.new()
	light_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	light_mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	light_mat.albedo_color=Color("cbff4159")
	edge_mat=ShaderMaterial.new()
	edge_mat.shader=preload("res://ready_edge.gdshader")
	cable_mesh=CylinderMesh.new()
	cable_mesh.height=1.
	cable_mesh.top_radius=.011
	cable_mesh.bottom_radius=.011
	cable_mesh.radial_segments=8

	for index in range(old_size,town.get_child_count()):gym_nodes.append(town.get_child(index))
func bench(x,z,angle):
	var a=Vector3(x,.145,z)
	var p=node(town,a)
	shadow(p,0,.175,1.189,2.45)
	var base_unit=unit(p,"Bench")
	var back=unit(p,"BenchPad",Vector3(0,.412,0))
	back.rotation.x=-angle
	bound(p,a+Vector3(0,.347,.19),Vector3(.811,.695,1.81))
	text3(p,Vector3(0,.036,-.972),"BENCH   /   04",.13,AQUA).rotation.x=-PI/2
	stations.append({"k":18,"at":a,"root":p,"kg":0,"id":stations.size(),"move":back,"main":base_unit,"rest":back.transform})
func bound(o,p,d):
	obs.append([o,AABB(p-d*.5,d)])

func placard(x,z,label,c):
	var frame=node(town,Vector3(x,3.794,z))
	box(frame,0,0,0,3.984,.588,.117,INK)
	for s in [-1,1]:box(frame,s*1.663,.679,0,.024,1.322,.021,INK)
	box(frame,0,-.281,0,3.984,.037,.143,"!"+c)
	for s in [-1,1]:text3(frame,Vector3(0,.025,.067*s),label,.252,CHALK,0 if s>0 else PI)

func setup_station(k,x,z,opt):
	var at=Vector3(x,.145,z)
	var root=node(town,at)
	var st={"k":k,"at":at,"root":root,"kg":0,"id":stations.size(),"move":null,"main":null}
	if k==0:
		shadow(root,0,0,3.25,1.15)
		for s in [-1,1]:shadow(root,1.11*s,0,.62,1.08,.019)
		unit(root,"FreeRack")
		bound(root,at+Vector3(0,.398,0),Vector3(2.46,.796,.71))
		for row in [-1,1]:
			for j in 5:
				var p=Vector3((j-2)*.438,.516+row*.154+.126,row*.166)
				var pair=node(root,p)
				var mass=Plan.PAIRS[j]
				for s in [-1,1]:
					var item=unit(pair,"Dumb"+str(j),Vector3(.11*s,0,0))
					item.rotation.y=PI*.5
					for a in [-1,1]:text3(pair,Vector3(.11*s,0,.155*a),str(mass),.046,CHALK if j<2 else "ffcb59",0 if a==1 else PI)
				var u=st.duplicate()
				u.kg=mass
				u.at=at+p
				u.row=row
				u.move=pair
				u.main=pair.get_child(0)
				u.id=stations.size()
				u.type=j
				stations.append(u)
		return
	shadow(root,0,0,2.64,2.31)
	if k in [1,10]:
		for s in [-1,1]:shadow(root,s*.789,0,.873,.75,.09)
		unit(root,"Platform")
		if k==1:
			st.main=unit(root,"SquatRack")
			for a in [-1,1]:bound(root,at+Vector3(a*.618,1.15,0),Vector3(.18,2.3,1.88))
		iron.build(st,60 if opt==2 and k==10 else 40)
	elif k==2:
		st.main=unit(root,"PunchStand")
		st.move=unit(root,"PunchBag",Vector3(0,2.47,0))
		bound(root,at+Vector3(0,1.28,-.117),Vector3(1.48,2.56,.927))
	else:
		shadow(root,.76,.15,.96,1.04,.017)
		st.main=unit(root,["Pulldown","ChestPress","Knee"][k-11])
		iron.build(st,[20,20,25][k-11])
		st.move=unit(root,["PulleyBar","PressLever","Extension"][k-11],grip_point(k,0))
		st.wire=mesh(root,CylinderMesh.new(),Vector3.ZERO,Vector3.ONE,INK)
		st.wire.mesh.height=1.
		st.wire.mesh.top_radius=.012
		st.wire.mesh.bottom_radius=.012
		st.wire.mesh.radial_segments=8
		update_machine(st,0)
		bound(root,at+Vector3(.21,1.,0),Vector3(1.719,2.,1.26))
	st.rest=st.move.transform
	stations.append(st)

func grip_point(k,f):
	if k==11:return Vector3(0,1.875-.58*f,-.384-.041*f)
	if k==12:return Vector3(0,1.7,.178)
	return Vector3(0,.553,-.416)
func update_machine(st,f):
	st.move.position=grip_point(st.k,f)
	if st.k==12:st.move.rotation.x=f*.584
	if st.k==13:st.move.rotation.x=f*1.22
	iron.stack_pose(st,f)
	var a=Vector3(.82,1.811,.102)
	var b=st.load.position+Vector3.UP*.08
	st.wire.position=(a+b)*.5
	st.wire.scale.y=a.distance_to(b)
	if st.k==11:
		if not st.has("line"):st.line=mesh(st.root,st.wire.mesh,Vector3.ZERO,Vector3.ONE,INK)
		var c=st.move.position+Vector3.UP*.083
		st.line.position=c.lerp(Vector3(0,2.25,-.39),.5)
		st.line.scale.y=2.25-c.y
	if st.k==13:
		st.wire.position.z=.1
func highlight(st,on):
	if st.is_empty():return
	if st.k==0:
		for o in st.move.get_children():
			if o is MeshInstance3D:o.material_overlay=light_mat if on else null
	else:
		st.main.material_overlay=edge_mat if on else null
		if st.k==18:st.move.material_overlay=edge_mat if on else null

func doors_update(p,dt):
	door_t=move_toward(door_t,1. if absf(p.x)<5.45 and p.z> -17.7 and p.z< -3.1 else 0.,dt*3.74)
	for pair in doors:pair[0].position.x=pair[1]*(1.19+2.47*smoothstep(0.,1.,door_t))

func scan(p,active=false):
	desk=nearest_desk(p)
	var win={}
	var best=99.
	if desk<0 and not active and p.z> -6.65 and p.z<11.8 and absf(p.x)<12.47:
		for st in stations:
			var v=p-st.at
			v.y=0
			if not carried.is_empty() and st.k!=18:continue
			if st.k==0 and (p.z-st.at.z)*st.row<0:continue
			var threshold=2.26 if st.k!=0 else 2.01
			if v.length()<threshold and v.length()<best:
				best=v.length()
				win=st
	if win.get("k",-1)!=0 or absf(p.x-rack_x)>.257 or win.get("row",0)!=rack_row:
		rack_pick=-1
	if shelf_new and win.get("k",-1)==0:
		shelf_new=false
		rack_x=p.x
		rack_row=win.row
		rack_pick=win.id-win.type
	if rack_pick>=0:win=stations[rack_pick]
	if nearby.get("id",-1)!=win.get("id",-1):
		highlight(nearby,false)
		nearby=win
		highlight(nearby,true)
	slot_marker.visible=nearby.get("k",-1)==0 and nearby.id!=carried.get("id",-1)
	if slot_marker.visible:
		slot_marker.position=nearby.at+Vector3(0,.003,.181*nearby.row)
		slot_label.text="%d kg"%nearby.kg

func step_weight(dir,p):
	if nearby.get("k",-1)!=0 or not carried.is_empty():return
	rack_row=nearby.row
	rack_pick=nearby.id-nearby.type+posmod(nearby.type+dir,5)
	rack_x=p.x
	scan(p)

func iron_tick(dt,in_motion):
	iron.tick(dt,engaged.get("id",-1),in_motion)
	sore_left=maxf(0.,sore_left-dt)
	if sore_left<=0.:sore_group=-1
	if not rack_bump.is_empty():
		rack_bump.time=minf(.42,rack_bump.time+dt)
		var progress=rack_bump.time/.42
		var pair=rack_bump.pair
		pair.position=rack_bump.origin+Vector3(.012*sin(progress*TAU*3.),.047,.0)*sin(progress*PI)
		if progress>=1.:
			pair.position=rack_bump.origin
			rack_bump={}

func reject_pair(st):
	if not rack_bump.is_empty():rack_bump.pair.position=rack_bump.origin
	rack_bump={"pair":st.move,"origin":st.move.position,"time":0.}

func effort_for(move,kg,power):
	return book.effort(move,kg,power,sore_group)

func sync_tree(power):
	log_from=active_move if active_move in book.TREES and active_move!=book.tree_move else -1
	active_move=book.tree_move
	effort_now=effort_for(active_move,0,power)

func heavy_shiver(time,effort_phase):
	if effort_now.is_empty() or effort_now.grade==0:return 0.
	var amplitude=.031 if effort_now.grade==2 else .013
	return amplitude*(sin(time*58.)+.36*sin(time*84.))*smoothstep(.05,.47,effort_phase)
