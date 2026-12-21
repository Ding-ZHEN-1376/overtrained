extends Node
# Low-speed, arcade style steering. The vehicle is a rectangle, not the much
# smaller athlete capsule. Collision and the visual wheels share a heading.
const HALF_W=1.081
const HALF_L=3.075
var g
var order
var angle=PI
var turn=0.
var travel=0.
var stop_time=0.
var follow=[]
var obstacles=[]
var engine
var nose=0.
var brake=false
var rattle=0.
var recoveries=0
var backtrack=0.
var backtracked=false

func enter(game,dispatch):
	g=game
	order=dispatch
	angle=PI
	obstacles=[]
	for pair in g.obs:
		if pair[0]!=order.blocker and pair[1].position.y<2.6 and pair[1].end.y>.09:obstacles.append(pair)
	if DisplayServer.get_name()=="headless":return
	# A quiet, pitched engine. Purely generated harmonics with a seamless loop.
	var tone=AudioStreamWAV.new()
	tone.mix_rate=22050
	tone.format=AudioStreamWAV.FORMAT_16_BITS
	tone.loop_mode=AudioStreamWAV.LOOP_FORWARD
	tone.loop_end=22050
	var data=PackedByteArray()
	data.resize(44100)
	for j in 22050:
		var t=TAU*j/22050.
		var wave=(sin(54.*t)+.52*sin(108.*t)+.27*sin(162.*t)+.11*sin(379.*t))
		data.encode_s16(j*2,int(11700.*wave*(.81+.18*sin(27.*t))))
	tone.data=data
	engine=AudioStreamPlayer.new()
	order.vehicle.add_child(engine)
	engine.stream=tone
	engine.volume_db=-22.
	engine.play()

func _process(_dt):
	if engine:
		var paused=g.paused or g.page!="" or g.mute
		if engine.stream_paused!=paused:engine.stream_paused=paused

func leave():
	if engine:engine.stop()
	order=null
	queue_free()

func clear(p,bearing):
	if p.x< -139.9 or p.x>144.9 or p.z< -183.9 or p.z>50.9:return false
	var co=cos(bearing)
	var si=sin(bearing)
	var ca=absf(co)
	var sa=absf(si)
	var extent_x=ca*HALF_W+sa*HALF_L
	var extent_z=ca*HALF_L+sa*HALF_W
	for pair in obstacles:
		var b=pair[1]
		var c=b.get_center()
		var dx=c.x-p.x
		var dz=c.z-p.z
		if absf(dx)>extent_x+b.size.x*.5 or absf(dz)>extent_z+b.size.z*.5:continue
		if not pair[0].visible:continue
		if absf(dx*co-dz*si)>HALF_W+.5*(b.size.x*ca+b.size.z*sa):continue
		if absf(dx*si+dz*co)>HALF_L+.5*(b.size.x*sa+b.size.z*ca):continue
		return false
	return true

func plan(continuing=false):
	follow.clear()
	stop_time=0.
	backtrack=0.
	if not continuing:backtracked=false
	# The main crossing has plenty of room to change lanes. Retain the lane
	# up to the turn, even if the player started out with the wrong heading.
	var p=g.pos
	var q=order.goal
	if absf(p.x)<10.3 and p.z< -25.3 and p.z> -42. and absf(p.x)>4.26:
		if signf(q.x)!=signf(p.x) or order.id==4:
			if absf(p.z+31.75)>1.4:follow.append(Vector3(p.x,0,-31.75))
			if order.id!=4:follow.append(Vector3(q.x,0,-31.75))
		follow.append(q)
	elif p.x< -5.9 and p.x> -66.5 and absf(p.z+31.7)<2.7:
		if order.id!=4:follow.append(Vector3(q.x,0,-31.75))
		follow.append(q)
	else:road_grid()
	if follow.is_empty():follow.append(q)
	# Enter the residential street through the centre of the zebra crossing
	# if the player has stopped partway through the turn near the shop.
	if order.id==4 and follow.size()==1 and p.x> -16. and p.x< -5. and p.z> -31.36:
		follow.push_front(Vector3(-19.,0,-31.78))

func road_grid():
	var nav=AStarGrid2D.new()
	nav.region=Rect2i(-140,-184,286,236)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	for pair in obstacles:
		if not pair[0].visible:continue
		var b=pair[1].grow(3.31)
		var a=Vector2i(maxi(-140,ceili(b.position.x)),maxi(-184,ceili(b.position.z)))
		var e=Vector2i(mini(145,floori(b.end.x)),mini(51,floori(b.end.z)))
		if a.x<=e.x and a.y<=e.y:nav.fill_solid_region(Rect2i(a,e-a+Vector2i.ONE),true)
	var start=Vector2i(roundi(g.pos.x),roundi(g.pos.z))
	var end=Vector2i(roundi(order.goal.x),roundi(order.goal.z))
	if not nav.is_in_boundsv(start):return
	nav.set_point_solid(start,false)
	nav.set_point_solid(end,false)
	var path=nav.get_id_path(start,end,true)
	for v in range(1,path.size()):
		if v==path.size()-1 or path[v]-path[v-1]!=path[v+1]-path[v]:
			follow.append(Vector3(path[v].x,0,path[v].y))

func reset_lane():
	# A manual detour into a cul-de-sac must not strand a commission.
	# A tow is a last resort only; no money is deducted until delivery.
	order.velocity=0.
	g.pos=order.bay
	angle=PI
	stop_time=0.
	recoveries+=1
	plan()
	g.say("拖回装货区，已重新引路",1.6)

func parking_turn():
	# A truck can reach a corner where it has room to reverse but no
	# clearance to rotate. Back up along its wheel tracks before turning.
	if backtracked:return false
	backtracked=true
	var vector=Vector3.FORWARD.rotated(Vector3.UP,angle)
	var open=[true,true]
	for i in range(1,27):
		for j in 2:
			if not open[j]:continue
			var d=.21*i*(-1 if j==0 else 1)
			var p=g.pos+vector*d
			if not clear(p,angle):
				open[j]=false
				continue
			var turns=true
			for t in 18:
				if not clear(p,t*PI/18.):
					turns=false
					break
			if not turns:continue
			backtrack=d
			stop_time=0.
			order.velocity=0.
			return true
	return false

func move(dt):
	var x=int(g.keydown(KEY_A))-int(g.keydown(KEY_D))
	var z=int(g.keydown(KEY_W))-int(g.keydown(KEY_S))
	var vel=order.velocity
	var before=vel
	var next=angle
	var pos=g.pos
	var target_speed=0.
	var wanted=0.
	var step=0.
	var stalled=false
	g.jump_y=0.
	g.speed_y=0.
	g.walking=false
	g.inspect=false
	g.pos.y=0.
	rattle=maxf(0.,rattle-dt)
	if x!=0 or z!=0:
		if g.auto_walk:g.end_route()
		stop_time=0.
		backtrack=0.
	var adjusting=g.auto_walk and absf(backtrack)>.0001
	if adjusting:
		g.auto_tip+=dt
		vel=move_toward(vel,signf(backtrack)*3.25,dt*8.3)
		step=signf(backtrack)*minf(absf(vel*dt),absf(backtrack))
		backtrack-=step
	elif g.auto_walk:
		g.auto_tip+=dt
		while not follow.is_empty() and pos.distance_to(follow[0])<.265:follow.pop_front()
		if follow.is_empty():follow.append(order.goal)
		var v=follow[0]-pos
		var aim=atan2(-v.x,-v.z)
		var difference=angle_difference(angle,aim)
		next=rotate_toward(angle,aim,dt*2.66)
		wanted=clampf(difference*1.75,-1.,1.)
		# Feed the brake early so the player can see each corner as it happens.
		target_speed=clampf(sqrt(maxf(0.,v.length()-.08)*19.),1.02,10.6)
		target_speed*=1.-smoothstep(.16,.86,absf(difference))
		vel=move_toward(vel,target_speed,dt*(14.5 if vel>target_speed else 7.9))
		step=minf(vel*dt,v.length()) if absf(difference)<.65 else .0
	else:
		wanted=float(x)*(-1 if vel<-.45 else 1)
		target_speed=(11.8 if z>0 else 5.1)*z
		var acceleration=17. if vel*z<0 else (9.7 if z==0 else 7.95)
		vel=move_toward(vel,target_speed,acceleration*dt)
		next+=wanted*dt*(1.58+.47*minf(absf(vel)*.25,1.))
		step=vel*dt
	if absf(angle_difference(angle,next))>.00002:
		if clear(pos,next):angle=next
		else:stalled=true
	var steps=maxi(1,ceili(absf(step)/.216))
	var shift=Vector3.FORWARD.rotated(Vector3.UP,angle)*step/steps
	if absf(step)>.000001:
		for j in steps:
			var p=g.pos+shift
			if not clear(p,angle):
				stalled=true
				if rattle<=0. and absf(vel)>2.:
					g.sound("iron",-10.,.61)
					g.shake=.047
					rattle=1.1
				vel=0.
				break
			g.pos=p
			order.bill.meters+=shift.length()
	if stalled and g.auto_walk:
		stop_time+=dt
		if stop_time>.58:
			if not parking_turn():reset_lane()
			vel=0.
	elif not stalled:stop_time=maxf(0.,stop_time-dt*.53)
	if adjusting and absf(backtrack)<.0001:
		vel=0.
		plan(true)
	if g.auto_walk and g.auto_tip>38.:
		reset_lane()
		g.auto_tip=0.
		vel=0.
	turn=move_toward(turn,wanted,dt*5.5)
	nose=lerpf(nose,clampf((vel-before)/maxf(.001,dt)*.0016,-.035,.024),minf(1.,dt*5.2))
	brake=absf(vel)<.08 or z<0 or absf(vel)<absf(before)-.015
	order.velocity=vel
	travel+=g.pos.distance_to(pos)*signf(step)
	g.yaw=angle
	if engine:
		engine.pitch_scale=.83+absf(vel)*.085
		engine.volume_db=-80. if g.mute else (-23.+minf(absf(vel)*.55,5.))

