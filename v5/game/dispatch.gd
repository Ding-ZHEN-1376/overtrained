extends RefCounted
# Order state is owned by the game. Only serializable state goes in the order.
# Transient meshes, the parked collision box and the driver's route are rebuilt.
const TruckScene=preload("res://freight.glb")
const Driver=preload("res://courier_drive.gd")
const APARTMENT=Vector3(-71,0,-31)
const EAST_GATE=Vector3(-66,0,-31)
const BAY_HEIGHT=.025
const LIFT_TIME=.79
const TROUT="24e6cf"
const SUN="ffd248"
const INK="0d1a2c"
var g
var bill={}
var id=-1
var title=""
var goal=Vector3.ZERO
var tail=Vector3.ZERO
var cab=Vector3.ZERO
var bay=Vector3.ZERO
var vehicle
var payload
var packages=[]
var wheel_nodes=[]
var lamps=[]
var cab_body
var ties
var car_shadow
var marker
var stop_ring
var blocker
var contact=[]
var driver
var velocity=0.
var attempt=0.
var release=0.
var motion_ok=false
var lift_whole=false
var old_deck=Transform3D.IDENTITY
var old_truck=Transform3D.IDENTITY
var bay_sign=0.
var lift_local=Vector3.ZERO
var cab_spot=Vector3.ZERO
var travel_goal=Vector3.ZERO
var scenery=[]
var close_by=[]
var last_probe=Vector3.INF
var wheel
var cabin
var dials=[]
var display
var deck_transform=Transform3D.IDENTITY
const WHEEL_AT=Vector3(-.132,-.287,-.571)

static func info(game,idx):
	var row=game.book.JOBS[idx] if idx<4 else ["团餐派送",0,112,4,5]
	var target=[0,1,1,0,4][idx]
	return {"id":idx,"name":row[0],"unit":roundi(float(row[2])/row[3]),"gross":row[2],"qty":row[3],"kg":row[4],"next":target,"title":game.SERVICES[target] if target<4 else "梧桐里","phase":"park","clock":0.,"meters":0.,"rent":false,"speed":5.1,"failed":false,"whole":false,"overhead":false}

func start(game,idx,saved={}):
	g=game
	id=idx
	bill=info(g,id)
	g.waybill=bill
	g.freight=id
	g.delivery_from=2 if id in [2,3] else 3
	g.drop_at=bill.next
	bay_sign=signf(g.STOPS[g.delivery_from].x)
	bay=Vector3(bay_sign*8.25,0,-40.5)
	tail=Vector3(bay_sign*10.02,0,-42.42)
	cab=Vector3(bay_sign*10.02,0,-38.55)
	lift_local=Vector3(0,1.017,[1.931,1.765,1.853,1.041,1.798][id])
	var align=-bay_sign*PI*.5 if id!=3 else 0.
	deck_transform=Transform3D(Basis(Vector3.UP,align),lift_local)
	cab_spot=bay+Vector3(.989*bay_sign,1.258,1.97)
	title=bill.title
	goal=g.STOPS[bill.next] if bill.next<4 else APARTMENT
	travel_goal=Vector3(signf(goal.x)*8.34,0,-26.8) if id!=4 else EAST_GATE
	velocity=0.
	attempt=0.
	release=0.
	motion_ok=false
	lift_whole=false
	last_probe=Vector3.INF
	scenery=[]
	for thing in g.lifts:
		if thing.kind in [2,4,5,7]:scenery.append(thing)
	g.receipt=0.
	g.inspect=false
	g.jump_y=0.
	g.speed_y=0.
	g.size=1.
	g.cam_distance=0.
	g.end_route()
	create_vehicle()
	driver=Driver.new()
	g.add_child(driver)
	if saved.is_empty():
		face(bay+Vector3(0,1.3,-.38))
		g.message_t=0.
	else:
		recover(saved)
	update_gate()

func create_vehicle():
	# One parked vehicle and one independent payload root. No ghost obstacle
	# remains after cancellation or when the complete vehicle is picked up.
	vehicle=TruckScene.instantiate()
	vehicle.name="HarborFreight"
	g.town.add_child(vehicle)
	vehicle.position=bay+Vector3.UP*BAY_HEIGHT
	vehicle.rotation.y=PI
	cab_body=vehicle.get_node("MangoCab")
	cabin=g.node(g.cam)
	cabin.scale=Vector3.ONE*.19
	cabin.hide()
	var panel=vehicle.get_node("CrewCab")
	panel.reparent(cabin,false)
	panel.position=Vector3(0,.099,0)
	panel.cast_shadow=0
	wheel=vehicle.get_node("Steering")
	wheel.reparent(cabin,false)
	wheel.position=WHEEL_AT
	wheel.cast_shadow=0
	dials=[]
	for x in [-.206,.137]:
		var needle=g.node(cabin,Vector3(x,-.303,-.578))
		var bar=g.box(needle,0,.027,0,.005,.054,.006,"!ff9228")
		bar.cast_shadow=0
		dials.append(needle)
	display=g.text3(cabin,Vector3(.404,-.301,-.586),"00 km/h",.037,"63ffd4")
	display.cast_shadow=0
	ties=vehicle.get_node("TieDowns")
	ties.position=Vector3.ZERO
	ties.visible=id==3
	vehicle.get_node("SideRails").visible=id!=3
	wheel_nodes=[]
	for n in ["FrontL","FrontR","RearL","RearR"]:wheel_nodes.append(vehicle.get_node(n))
	payload=g.node(g.town)
	payload.name="LoadedOrder"
	packages=[]
	lamps=[]
	var meshes={}
	for label in ["PizzaStack","Crate0","Crate1","Runabout","Motor"]:
		var child=vehicle.get_node(label)
		meshes[label]=child.mesh
		child.free()
	for j in bill.qty:
		var part=["PizzaStack","Crate"+str(j%2),"Motor","Runabout","PizzaStack"][id]
		var offset=Vector3.ZERO
		if id in [1,4]:
			offset=Vector3((j%2-.5)*.744,floori(j/2.)*(.432 if id==1 else .389),0)
		var item=g.mesh(payload,meshes[part],offset,Vector3.ONE)
		packages.append(item)
	var deck=vehicle.global_transform*deck_transform
	payload.global_transform=deck
	old_deck=deck
	old_truck=vehicle.global_transform
	for s in [-1,1]:
		# Short enamel company name on each door, rear plate and marker lights.
		g.text3(vehicle,Vector3(s*1.076,1.191,-2.082),"湾  岸   /   08",.153,INK,s*PI*.5)
		var lamp=g.box(vehicle,s*.766,.589,3.042,.146,.135,.015,"!ff2629")
		lamps.append(lamp)
		lamp.hide()
	g.text3(vehicle,Vector3(0,.597,3.061),"B·A 0816",.105,INK)
	g.text3(vehicle,Vector3(0,.456,-3.083),"B·A 0816",.103,INK,PI)
	car_shadow=g.shadow(vehicle,0,0,3.43,8.07,.052)
	blocker=g.node(g.town)
	contact=[blocker,AABB(bay-Vector3(1.08,0,3.07),Vector3(2.16,2.67,6.14))]
	g.obs.append(contact)
	marker=g.node(g.town)
	for s in [cab,tail]:
		var hue=SUN if s==tail else TROUT
		g.mesh(marker,g.ring_mesh,s+Vector3.UP*.074,Vector3(.558,.216,.558),"!"+hue)
	stop_ring=g.mesh(g.town,g.ring_mesh,goal,Vector3.ONE,"!"+SUN)
	stop_ring.hide()

func face(point):
	var v=point-g.pos
	g.yaw=atan2(-v.x,-v.z)
	g.pitch=clampf(atan2(v.y-1.57,maxf(.3,Vector2(v.x,v.z).length())),-.42,.14)

func distance(a,b):
	return Vector2(a.x-b.x,a.z-b.z).length()

func zone():
	if bill.get("phase","")!="park":return ""
	var off=g.pos-bay
	# Both long sides and the ends work. A click near the shop routes to the
	# next handle first. No crosshair is needed for either hotspot.
	if absf(off.x)>2.71 or absf(off.z)>4.56:return ""
	return "cab" if off.z>.67 else "tail"

func can_lift():
	var l=g.book.levels
	var arm=l[3]*.25+l[4]*.14+l[5]*.37
	var torso=l[9]*.23+l[10]*.24+l[11]*.19+l[12]*.18+l[13]*.26
	var ability=22.+3.06*pow(maxf(g.power,0.),.947)+arm+torso
	lift_whole=id==3 and ability>=880.
	return ability>=bill.kg*bill.qty

func handle():
	if bill.phase=="lift":return
	if g.auto_walk:
		g.end_route()
		velocity=0.
		return
	if bill.phase=="park":
		var z=zone()
		if z=="cab":
			board()
			g.save_run()
			return
		if z=="tail" and not bill.failed:
			g.end_route()
			g.inspect=false
			g.walking=false
			g.jump_y=0.
			g.speed_y=0.
			g.pos.y=0.
			attempt=0.
			motion_ok=can_lift()
			bill.phase="lift"
			face(payload.global_position+Vector3.UP*.335)
			g.sound("effort",-4.,1.04 if motion_ok else .73)
			g.impact=.24
			return
	navigate()

func board():
	g.end_route()
	bill.phase="drive"
	bill.rent=true
	blocker.hide()
	marker.hide()
	g.pos=bay
	g.yaw=PI
	g.pitch=-.21
	g.inspect=false
	g.walking=false
	g.jump_y=0.
	g.speed_y=0.
	goal=travel_goal
	driver.enter(g,self)
	update_gate()
	g.sound("iron",-5.,.84)
	g.sound("whoosh",-9.,.61)
	g.message_t=0.

func carry():
	set_carry()
	g.inspect=false
	g.cam_distance=0.
	g.impact=.41
	g.pulse=.88
	g.sound("plate",-8.,1.23)
	g.sound("whoosh",-7.,.89)
	face(goal+Vector3.UP*.34)
	g.pitch=-.123
	release=.277
	update_gate()
	g.save_run()

func navigate():
	if bill.phase=="lift":return
	if g.page!="":g.change_page("")
	g.end_route()
	g.inspect=false
	var park=bill.phase=="park"
	g.nav_point=(cab if bill.failed else tail) if park else goal
	g.nav_look=(cab_spot if bill.failed else payload.global_position) if park else goal+Vector3.UP*1.27
	g.nav_title=("驾驶室" if bill.failed else "车尾") if park else title
	g.destination=100+bill.next
	g.target=g.nav_point
	g.auto_walk=true
	g.auto_tip=0.
	if bill.phase=="drive":driver.plan()
	else:g.build_route()

func motion(dt):
	if bill.phase=="drive":
		driver.move(dt)
		return true
	if bill.phase!="lift":return false
	attempt=minf(1.,attempt+dt/LIFT_TIME)
	g.walking=false
	if not motion_ok:
		g.shake=maxf(g.shake,.017*sin(attempt*PI))
	if attempt>=1.:
		if motion_ok:carry()
		else:
			bill.phase="park"
			bill.failed=true
			g.shake=.047
			g.impact=.47
			g.sound("iron",-3.,.67)
			g.say("太沉了！去驾驶室开车",1.88)
			g.save_run()
	return true

func update_gate():
	stop_ring.visible=bill.phase in ["drive","carry"]
	stop_ring.position=goal+Vector3.UP*.137
	marker.visible=bill.phase=="park"

func advance(dt):
	bill.clock+=dt
	release=maxf(0.,release-dt)
	if bill.phase in ["park","lift"]:
		marker.visible=bill.phase=="park"
		for i in 2:
			var ring=marker.get_child(i)
			var hot=zone()==("cab" if i==0 else "tail")
			ring.scale=Vector3.ONE*(.55+.046*sin(g.t*5.+i)+(.14 if hot else 0.))
			ring.scale.y=.28
		return false
	if bill.phase=="drive":g.footprint.hide()
	var r=1.26+.074*sin(g.t*5.)
	stop_ring.scale=Vector3(r,.35,r)
	var arrived=distance(g.pos,goal)<(1.45 if bill.rent else 1.64)
	if arrived and id==4 and not bill.rent:
		face(Vector3(-71.62,2.24,-31.))
		g.pitch=.264
	return arrived

func slip():
	# The driver pays rent plus metered fuel, with a cap on long detours.
	# The handling fee follows the consignment, regardless of how it travelled.
	var rent=[12,21,29,49,16][id] if bill.rent else 0
	var fuel=mini(ceili(bill.gross*.22),2+ceili(.175*bill.meters)) if bill.rent else 0
	var other=[0,4,6,12,2][id]
	var pay=bill.gross-rent-fuel-other
	return {"id":id,"title":bill.name,"from":g.SERVICES[g.delivery_from],"to":title,"unit":bill.unit,"qty":bill.qty,"gross":bill.gross,"rent":rent,"fuel":fuel,"other":other,"pay":pay,"time":bill.clock,"whole":bill.whole}

func snapshot():
	var phase="park" if bill.phase=="lift" else bill.phase
	return {"idx":id,"phase":phase,"failed":bill.failed,"clock":bill.clock,"meters":bill.meters,"pos":g.pos,"yaw":g.yaw,"pitch":g.pitch}

func recover(saved):
	var p=saved.get("pos",g.STOPS[g.delivery_from])
	if typeof(p)!=TYPE_VECTOR3 or not p.is_finite() or p.x< -143 or p.x>148 or p.z< -187 or p.z>54:p=g.STOPS[g.delivery_from]
	p.y=0.
	bill.failed=bool(saved.get("failed",false))
	bill.clock=clampf(float(saved.get("clock",0.)),0.,99999.)
	bill.meters=clampf(float(saved.get("meters",0.)),0.,99999.)
	if saved.get("phase")=="drive":
		board()
		g.pos=p
		driver.angle=float(saved.get("yaw",PI))
	elif saved.get("phase")=="carry" and can_lift():
		g.pos=p
		set_carry()
	else:
		g.pos=p
	g.yaw=float(saved.get("yaw",0.))
	g.pitch=clampf(float(saved.get("pitch",-.1)),-1.19,1.19)
	g.say("继续配送 · "+bill.name,1.26)

func set_carry():
	bill.phase="carry"
	bill.whole=lift_whole
	bill.overhead=id in [1,3,4]
	bill.speed=(4.25+minf(3.8,g.power*.025))*clampf(g.book.pace(),1.,1.5)
	if id==3:bill.speed*=.82
	blocker.visible=not bill.whole
	ties.visible=bill.whole

func finish():
	if id<0:return
	driver.leave()
	g.end_route()
	g.obs.erase(contact)
	for item in [vehicle,blocker,marker,stop_ring,payload,cabin]:
		item.hide()
		item.queue_free()
	g.cam_distance=0.
	g.walking=false
	id=-1
	bill={}
	driver=null
	packages=[]
	wheel_nodes=[]

func wrist(side,first,breath):
	if bill.phase=="drive":
		return WHEEL_AT+Vector3(side*.175,.038,.012).rotated(Vector3.BACK,.483*driver.turn)
	if bill.phase=="lift":
		var pull=sin(PI*attempt)
		if first:return Vector3(side*(.387-.048*pull),-.303+pull*.164,-.8-.179*pull)
		return Vector3(side*.377,1.151+breath+pull*.253,-.576-.123*pull)
	if first:return Vector3(side*(.397 if id==2 else .329),-.411+breath,-.917)
	if bill.overhead:return Vector3(side*.383,(2.072 if id==3 else 1.974)+breath,-.159)
	return Vector3(side*(.445 if id==2 else .348),1.092+breath,-.652)

func render(midpoint):
	cabin.visible=cockpit() and g.page not in ["intro","body"]
	if g.page in ["intro","body"]:return
	var phase=bill.phase
	car_shadow.visible=not bill.whole
	if phase=="drive":
		cab_body.visible=not cabin.visible
		if cabin.visible:
			wheel.rotation.z=driver.turn*.483
			var speed=absf(velocity)
			dials[0].rotation.z=1.641-speed*.263
			dials[1].rotation.z=1.43-speed*.17
			display.text="%02d km/h"%roundi(speed*3.6)
		var align=Basis(Vector3.UP,driver.angle)
		vehicle.global_transform=Transform3D(align,g.pos+Vector3.UP*BAY_HEIGHT)
		cab_body.rotation=Vector3(driver.nose,0,driver.turn*.023*velocity*.1)
		for i in wheel_nodes.size():
			var tire=wheel_nodes[i]
			tire.basis=Basis(Vector3.UP,driver.turn*.416 if i<2 else 0.)*Basis(Vector3.RIGHT,-driver.travel/.435)
		for light in lamps:light.visible=driver.brake
		payload.global_transform=vehicle.global_transform*deck_transform
		g.hero.hide()
		g.viewmodel.visible=cabin.visible
		return
	if phase=="carry":
		var basis=g.viewmodel.global_basis if g.fp else g.hero.global_basis
		var grip=Vector3(0,-.118 if g.fp else -.081,-.028)
		if id==2:grip=Vector3(0,-.339 if g.fp else -.205,-.119)
		if bill.overhead:grip=Vector3(0,-.019,.034)
		if id==3:grip.y=-.276 if bill.whole else -.178
		var point=(g.viewmodel.global_transform if g.fp else g.hero.global_transform)*(midpoint+grip)
		if id==3:basis=basis*Basis(Vector3.UP,PI*.5)
		if g.fp:basis=basis.scaled(Vector3.ONE*(.846 if id==2 else .95))
		var target=Transform3D(basis,point)
		if bill.whole:
			vehicle.global_transform=old_truck.interpolate_with(target,1.-smoothstep(0.,.277,release))
			payload.global_transform=vehicle.global_transform*deck_transform
		else:
			var start=old_deck
			start.origin+=Vector3.UP*.403
			payload.global_transform=start.interpolate_with(target,1.-smoothstep(0.,.277,release))
		return
	vehicle.global_transform=old_truck
	payload.global_transform=old_deck
	if phase=="lift":
		var pull=smoothstep(.0,.71,attempt) if motion_ok else sin(PI*attempt)
		var shake=sin(attempt*44.)*pull
		var direction=Vector3(g.pos.x-bay.x,0,g.pos.z-old_deck.origin.z).normalized()
		if lift_whole:
			vehicle.position.y+=pull*.57
			vehicle.rotation.z=.031*shake
			payload.global_transform=vehicle.global_transform*deck_transform
		else:
			payload.position+=Vector3.UP*(.403 if motion_ok else .149)*pull
			payload.position+=direction*(.375 if motion_ok else .134)*pull
			payload.rotation.z=.066*shake
			vehicle.rotation.z=.011*shake

func cockpit():
	return bill.phase=="drive" and g.view_mode==0 and not g.auto_walk

func camera():
	if bill.phase=="drive":
		var d=Basis(Vector3.UP,driver.angle)
		if cockpit():
			g.cam.position=g.pos+d*Vector3(-.287,2.071+driver.nose*1.2,-2.073)
			g.cam.basis=d*Basis(Vector3.RIGHT,-.13+driver.nose*.44)*Basis(Vector3.BACK,driver.turn*velocity*.002)
			return
		var h=5.12 if not g.front else 3.88
		var focus=g.pos+d*Vector3(0,1.04,-1.47)
		var offset=d*Vector3(-1.67 if g.front else 0.,h,-6.46 if g.front else 8.62)
		look_from(focus,offset)
	elif bill.phase=="carry" and bill.overhead:
		var factor=1.82 if bill.whole else (1.39 if id==3 else 1.)
		var point=g.pos+Vector3.UP*(1.608 if id!=3 else (2.16 if bill.whole else 1.87))
		var height=(.48 if g.front else .84) if id==3 else (1.061 if g.front else 2.03)
		var offset=Basis(Vector3.UP,g.yaw)*Vector3(-1.54 if g.front else 1.43,height,-4.01 if g.front else 4.47)*factor
		look_from(point,offset,id==3)
	elif bill.phase=="carry" and id==2 and g.front:
		look_from(g.pos+Vector3.UP*1.05,Basis(Vector3.UP,g.yaw)*Vector3(-1.81,1.,-2.87))
	elif not g.fp:
		var focus=g.pos+Vector3.UP*1.12
		var line=g.cam.position-focus
		if line.length()<1.43 or clearance(focus,line)<line.length()-.24:
			look_from(focus,Basis(Vector3.UP,g.yaw)*Vector3(-1.41,1.44,-3.16 if g.front else 3.49))

func clearance(focus,ray):
	# A narrow walking obstacle at a tree's trunk is insufficient for cameras
	# above it. Test the canopy and the kiosk awnings as well as physics bounds.
	var reach=g.boom_limit(focus,focus+ray,1.)
	var path=AABB(focus,Vector3.ZERO).expand(focus+ray).grow(.16)
	if g.pos.distance_squared_to(last_probe)>25.:
		last_probe=g.pos
		var area=AABB(g.pos-Vector3(17.,2.,17.),Vector3(34.,17.,34.))
		close_by=[]
		for nearby in scenery:
			if nearby.bounds.intersects(area):close_by.append(nearby)
	for item in close_by:
		var b=item.bounds
		if not b.intersects(path) or not item.item.visible:continue
		if item.kind==4:
			# Walking collisions already cover the trunk. A second, raised
			# box lets a low camera follow the athlete under the leaves.
			b.position.y+=b.size.y*.322
			b.size.y*=.678
		b=b.grow(.1)
		if b.has_point(focus):continue
		var hit=b.intersects_segment(focus,focus+ray)
		if hit!=null:reach=minf(reach,maxf(.1,focus.distance_to(hit)-.09))
	return reach

func look_from(focus,offset,wide=false):
	var best=0.
	var look=offset
	var choices=[0.,-.34,.24,-.57,PI,2.83,-2.93,2.58,-.81,.53,1.14,-1.14] if wide else [0.,.52,-.52,1.04,-1.04,1.57,-1.57,2.1,-2.1,PI]
	for a in choices:
		var v=offset.rotated(Vector3.UP,a)
		var length=clearance(focus,v)
		if length>best:
			best=length
			look=v.normalized()*length
		if best>=offset.length()-.2:break
	if best<offset.length()*.69 and bill.phase!="drive":
		var low=offset
		low.y=.32
		for a in [0.,.58,-.58,PI]:
			var v=low.rotated(Vector3.UP,a)
			var length=clearance(focus,v)
			if length>best:
				best=length
				look=v.normalized()*length
			if best>=low.length()-.18:break
	if best<offset.length()*.58:
		var v=offset*.244+Vector3.UP*offset.length()
		var length=clearance(focus,v)
		if length>best:look=v.normalized()*length
	g.cam.position=focus+look
	g.cam.look_at(focus)

