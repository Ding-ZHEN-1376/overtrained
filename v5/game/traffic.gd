extends RefCounted
# Kinematic traffic with two outcomes. Sweep the lane at the sub-step used for
# player movement, including lateral approaches. Moving vehicles yield to a route.
var g
var lanes=[]
var speed=Vector3.ZERO
var grace=0.
var kicked=0
var launched=0
var nudges=0
var last_body
var party=0.
var recoil=0.
var punch=Vector3.ZERO
var horn
var time_to_honk=0.
func setup(game):
	g=game
	for source in g.district.streams:
		var item=g.town.get_child(0).get_node(source.name)
		var row=g.store_item(item,3,"05 路公交" if source.bus else "通勤车")
		row.moving=true
		if source.bus:row.need=146
		var shade=g.shadow(g.town,item.position.x,source.z,10. if source.bus else 4.96,2.78 if source.bus else 2.18,.07)
		lanes.append({"body":item,"row":row,"x":source.x,"z":source.z,"v":source.v,"rate":source.v,"bus":source.bus,"fly":0.,"shade":shade,"half":row.bounds.size*.5,"rest":item.basis,"avoid":0.})
	# Original two-tone horn, no audio dependency.
	horn=AudioStreamWAV.new()
	horn.mix_rate=22050
	horn.format=AudioStreamWAV.FORMAT_16_BITS
	var raw=PackedByteArray()
	var duration=.298
	raw.resize(int(duration*22050)*2)
	for i in int(duration*22050):
		var sec=i/22050.
		var env=minf(sec*90.,1.)*minf(1.,(duration-sec)*24.)*(.7+.3*signf(sin(sec*TAU*5.4)))
		var val=sin(sec*TAU*366.)+.74*sin(sec*TAU*451.)+.31*sin(sec*TAU*735.)
		raw.encode_s16(i*2,int(env*val*10990.))
	horn.data=raw
func honk(volume,tone):
	if time_to_honk>0. or g.mute or DisplayServer.get_name()=="headless":return
	time_to_honk=.74
	var audio=AudioStreamPlayer.new()
	g.add_child(audio)
	audio.stream=horn
	audio.pitch_scale=tone
	audio.volume_db=volume
	audio.finished.connect(audio.queue_free)
	audio.play()
func right_of_way():
	return g.auto_walk or g.train>=0 or g.freight>=0 or g.state!="town" or g.paused or g.collapse>=0 and g.collapse<4.1
func tick(dt):
	time_to_honk=maxf(0.,time_to_honk-dt)
	grace=maxf(0.,grace-dt)
	party=maxf(0.,party-dt)
	recoil=move_toward(recoil,0.,dt*1.73)
	g.tumble=sin(recoil*PI)
	g.shunt=smoothstep(.75,1.12,party)
	speed=speed.move_toward(Vector3.ZERO,dt*19.5)
	for q in lanes:
		if q.row==g.grab:
			q.shade.hide()
			continue
		var dx=g.pos.x-q.x
		var ahead=dx*signf(q.v)
		var dz=absf(g.pos.z-q.z)
		var limit=q.half.x+.62
		var brake=right_of_way() or q.avoid>0. or grace>0.
		if q.fly>0.:
			fly_tick(q,dt)
			continue
		q.avoid=maxf(0.,q.avoid-dt)
		var yield_to=brake and ahead>0. and ahead<limit+4.4 and dz<5.1
		# Brake for vehicles stopped at a crossing on the same lane.
		for other in lanes:
			if other==q or other.fly>0. or other.z!=q.z:continue
			var gap=(other.x-q.x)*signf(q.v)
			if gap>0. and gap<limit+other.half.x+1.72:yield_to=true
		q.rate=move_toward(q.rate,0. if yield_to else q.v,(34. if yield_to else 6.)*dt)
		if dz<1.88 and not brake and 5.3<ahead and ahead<6.2:honk(-10.,.72 if q.bus else 1.06)
		var step=q.rate*dt
		if yield_to and ahead-absf(step)<limit:step=0.
		q.x+=step
		if absf(q.x)>161.36:q.x=-signf(q.x)*161.355
		q.body.position=Vector3(q.x,.018,q.z)
		q.row.bounds.position=q.body.position+Vector3(-q.half.x,0,-q.half.z)
		q.shade.position=Vector3(q.x,.067,q.z)
		q.shade.visible=q.body.visible
		if g.pos.distance_squared_to(q.body.position)<75.:lane_contact(q)
func lane_contact(q):
	if q.fly>0 or q.row==g.grab or not q.body.visible:return
	if g.pos.y>2.*q.half.y+.13:return
	var radius=clampf(g.size*.24,.285,1.52)
	var near=Vector3(clampf(g.pos.x,q.x-q.half.x,q.x+q.half.x),0,clampf(g.pos.z,q.z-q.half.z,q.z+q.half.z))
	var diff=Vector3(g.pos.x,0,g.pos.z)-near
	if diff.length()>radius:return
	var dir=signf(q.v)
	var strength=g.power+.19*g.book.mean_level([11,12,13,14,16,19])+(g.size-1.)*8.1
	var target=265. if q.bus else 125.
	if not right_of_way() and grace<=0. and (absf(q.rate)>1.1 or g.walking and strength>=target):
		q.avoid=.44
		last_body=q
		var kick=1. if g.pos.z>=q.z else -1.
		var contact=Vector3(near.x,1.,near.z)
		g.sound("impact",-1.,.73 if strength>=target else 1.12)
		g.impact=1.
		g.flash=.12
		g.burst(contact,1.2 if strength>=target else .61,19)
		g.shake=.091
		if strength>=target:
			q.fly=.001
			q.takeoff=q.body.position
			q.push=-kick
			q.twist=signf(q.v)
			q.row.airborne=true
			g.hot_object={}
			g.focus_stock={}
			g.say("公交改走空中线" if q.bus else "轿车起飞！",1.67)
			g.sound("whoosh",-2.,.66)
			g.popup="起飞！"
			g.popup_t=.6
			party=1.34
			punch=contact
			launched+=1
			grace=.68
			return
		grace=1.66
		kicked+=1
		g.tumble_side=dir
		g.speed_y=maxf(g.speed_y,7.26)
		g.jump_y=maxf(g.jump_y,.052)
		speed=Vector3(9.2*dir,0,kick*10.6)
		recoil=1.
		g.say("免费送出一站",1.23)
		honk(-6.,.92)
	if right_of_way() or grace>0.:return
	# Low-speed contacts with a stationary queue.
	if diff.length_squared()>.00001:g.pos+=diff.normalized()*(radius-diff.length())
	else:g.pos.z=q.z+signf(g.pos.z-q.z+.001)*(q.half.z+radius)
func fly_tick(q,dt):
	var span=2.03 if q.bus else 1.86
	q.fly+=dt
	var u=clampf(q.fly/span,0.,1.)
	var amp=sin(u*PI)
	var lift=4.*u*(1.-u)*(6.1 if q.bus else 8.8)
	var drift=Vector3(-q.twist*(u*9.6+amp*3.5),lift,q.push*amp*4.58)
	q.body.position=q.takeoff+drift
	q.body.basis=Basis(Vector3.RIGHT,q.push*TAU*u)*Basis(Vector3.UP,q.twist*TAU*u)*Basis(Vector3.BACK,.82*q.twist*amp)*q.rest
	q.shade.position=Vector3(q.body.position.x,.071,q.body.position.z)
	q.row.bounds.position=q.body.position-q.half
	if u>=1.:
		g.burst(q.body.position,.8,13,true)
		if g.pos.distance_to(q.body.position)<23.:g.sound("plate",-7.,.56)
		q.body.basis=q.rest
		q.x=clampf(q.body.position.x,-158.,158.)
		q.fly=0.
		q.avoid=1.13
		q.row.erase("airborne")
		q.rate=0.
# Reciprocal personal space. For guided routes the agent sidesteps first.
func separate(row,anchor,radius):
	if g.freight>=0:
		var order=g.courier
		var driving=order.bill.phase=="drive"
		if driving or not order.bill.whole:
			var at=g.pos if driving else order.bay
			var heading=order.driver.angle if driving else 0.
			var step=(anchor-at).rotated(Vector3.UP,-heading)
			# Yield to the full cargo bed at both ends of the truck.
			if absf(step.z)<3.52 and absf(step.x)<1.56:
				var side=1. if step.x>=0. else -1.
				step.x=1.56*side
				anchor=at+step.rotated(Vector3.UP,heading)
	var toward=Vector3(g.pos.x-anchor.x,0,g.pos.z-anchor.z)
	var len=toward.length()
	if len>=radius or g.pos.y>1.89:return anchor
	if len<.01:toward=Vector3.RIGHT
	else:toward/=len
	if g.auto_walk or g.train>=0 or g.freight>=0 or g.size>2. or g.paused:
		return anchor-toward*(radius-len)
	if len<radius-.018:
		nudges+=1
		g.pos+=toward*(radius-len)*.68
	return anchor-toward*(radius-len)*.32
