extends "res://athlete.gd"
const UI=preload("res://hud.gd")
const NAMES=["哑铃弯举","杠铃深蹲","重拳沙袋","汽车推举","整树训练","整楼推举","击倒高塔","把自己举起来","击穿地球","一拳登月"]
const LIMIT=[0,10,28,56,112,200,360,640]
const GAIN=[2,3,4,7,11,20,28]
const HEIGHT=[1.86,2.32,2.97,3.78,6.35,12.3,23.,42.]
const PERIOD=[.81,1.03,.49,1.02,1.06,1.13,.59,1.4,.84,1.4]
const REST=[8.1,3.,3.,-17.,-35.,-58.,-94.,-94.]
const SAVE="user://run.cfg"
var paused=false
var power=0
var stage=0
var near_id=-1
var target=Vector3.ZERO
var presses={}
var clock=0.
var hit=false
var pending=false
var workout_timer=0.
var intro_time=0.
var popup=""
var popup_t=0.
var message=""
var message_t=0.
var flash=0.
var ui
var mute=false
var volume_step=10
var music
var samples={}
var holdoff=false
var collapse=-1.
var collapse_axis=Vector3.BACK
var cracked=0
var charge=0.
var passed=false
var lap=0
var confirm=0.
var save_fail=false
var auto_walk=false
var test
var total=0
var high=0
var marker
var no_save=false
var hud_on=true
var traffic=preload("res://traffic.gd").new()
static var test_started=false
static var test_started_once=false

func _ready():
	Engine.max_fps=120
	build()
	market_build()
	spawn()
	for facade in [things[5],props[5].get_child(0)]:
		text3(facade,Vector3(0,4.25,5.078),"五 星 旅 馆",.732,"FFF7C5")
	yaw=-.05
	pitch=-.331
	extras()
	index_town()
	ui=UI.new()
	ui.g=self
	add_child(ui)
	for a in ["bonus","break","impact","iron","rush","step","whoosh","pulse","plate","effort"]:
		samples[a]=load("res://"+a+".wav")
	music=AudioStreamPlayer.new()
	music.stream=samples.pulse
	music.volume_db=-16.
	add_child(music)
	music.finished.connect(music.play)
	if DisplayServer.get_name()!="headless":music.play()
	marker=mesh(town,ring_mesh,Vector3.ZERO,Vector3.ONE,"!"+ACID)
	var args=OS.get_cmdline_user_args()
	no_save="--qa" in args
	if no_save:profile="user://qa5_"+DisplayServer.get_name()+"_"+args[2]+".cfg"
	if not no_save or test_started:restore()
	test_started=true
	relocate()
	choose()
	if state=="town":
		measure(1.)
		scan(pos)
	camera(1.)
	animate()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if not opened and not test_started_once:
		opened=true
		change_page("intro")
	test_started_once=true
	if no_save:
		test=load({"atlas":"res://qa_atlas.gd","dispatch_save":"res://qa_dispatch_save.gd"}.get(args[2],"res://verify.gd")).new()
		test.g=self
		add_child(test)
	print("BREAKER_READY ",stage," ",state," ",pos," ",font.get_font_name())
func say(word,duration=2.):
	message=word
	message_t=duration
func sound(key,vol=-4.,tone=1.):
	if mute or DisplayServer.get_name()=="headless":return
	var p=AudioStreamPlayer.new()
	add_child(p)
	p.stream=samples[key]
	p.volume_db=vol
	p.pitch_scale=tone
	p.finished.connect(p.queue_free)
	p.play()

func save_run():
	if no_save and profile==SAVE:return
	var cfg=ConfigFile.new()
	book.peak=maxf(power,book.peak)
	var record={"power":power,"lap":lap,"won":passed,"time":clock,"mute":mute,"reps":total,"best":high,"force":power_rank,"tempo":speed_rank,"club":gym_reps,"body":book.snapshot(),"opened":opened}
	record["order"]=courier.snapshot() if freight>=0 and power>=0 else {}
	record["view_mode"]=view_mode
	for k in record:cfg.set_value("run",k,record[k])
	cfg.set_value("run","volume",volume_step)
	save_fail=cfg.save(profile)!=OK

func restore():
	var cfg=ConfigFile.new()
	if cfg.load(profile)!=OK:return
	book.read(cfg.get_value("run","body",{}))
	opened=cfg.get_value("run","opened",false)
	gym_reps=cfg.get_value("run","club",0)
	power_rank=clampi(cfg.get_value("run","force",0),0,3)
	speed_rank=clampi(cfg.get_value("run","tempo",0),0,3)
	power=clampi(int(cfg.get_value("run","power",0)),0,640)
	lap=int(cfg.get_value("run","lap",0))
	passed=cfg.get_value("run","won",false) and power>=640
	clock=float(cfg.get_value("run","time",0))
	total=int(cfg.get_value("run","reps",0))
	high=int(cfg.get_value("run","best",0))
	mute=cfg.get_value("run","mute",false)
	volume_step=clampi(int(cfg.get_value("run","volume",10)),1,10)
	update_volume()
	while stage<7 and power>=LIMIT[stage+1]:
		if stage==2 and (book.meals==0 or book.jobs==0):break
		stage+=1
	if stage>=4:
		pos=Vector3(0,0,REST[stage])
		yaw=0.
	elif stage==3:
		pos=Vector3(0,.14,-4.3)
		yaw=0.
	if stage==7:
		collapse=4.
		fall()
	if passed:land(false)
	elif power>0:say("继续！",.8)
	set_view(int(cfg.get_value("run","view_mode",0)),false)
	if not passed:restore_order(cfg.get_value("run","order",{}))

var mouse_grace=0.
func pause_game(v):
	mouse_grace=.11
	paused=v
	ui.pause_close_panel()
	presses.clear()
	confirm=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
	if paused:
		reward=false
		save_run()

func update_volume():
	AudioServer.set_bus_volume_db(0,linear_to_db(volume_step*.1))
	AudioServer.set_bus_mute(0,mute)
	music.stream_paused=mute

func adjust_volume(point):
	var step=ui.level_at(point)
	mute=step==0
	if step>0:volume_step=step
	update_volume()

func pause_click(id,point=Vector2.ZERO):
	if id!=3:confirm=0
	match id:
		0:pause_game(false)
		1:
			if state=="town":change_page("body")
		2:ui.help_open=true
		3:
			if confirm<=0.:confirm=3.
			elif passed:
				pause_game(false)
				reward=true
				Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
			else:reset_run()
		4:
			save_run()
			if not save_fail:get_tree().quit()
		5:ui.pause_close_panel()
		6:ui.test_open=true
		10,11,12,13,14,15:
			if state!="town" or (id<14 and freight>=0):return
			ui.pause_close_panel()
			if id==15:change_page("city")
			else:
				pause_game(false)
				if freight>=0:ship_nav()
				else:travel([0,100,101,nearest_work(),199][id-10])
		20:
			mute=not mute
			update_volume()
			save_run()
		21:
			ui.volume_hold=true
			adjust_volume(point)
		22:toggle_fullscreen()

func reset_run():
	if freight>=0:clear_cargo()
	if passed:lap+=1
	power=0
	passed=false
	total=0
	gym_reps=0
	book=Plan.new()
	opened=true
	clock=0
	save_run()
	get_tree().reload_current_scene()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not no_save and is_node_ready() and page=="":
		pause_game(true)
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():save_run()

func _input(e):
	if not is_node_ready():return
	if page!="":
		page_event(e)
		return
	if e is InputEventMouseMotion:
		if paused:ui.menu_mouse=e.position
		if paused and ui.volume_hold:
			adjust_volume(e.position)
			return
		if mouse_grace<=0 and not paused and not reward and state in ["town","moon"] and not inspect:
			yaw-=e.relative.x*.00255
			pitch=clampf(pitch-e.relative.y*.0024,-1.19,1.19)
		return
	var key=-1
	if e is InputEventKey:
		if e.echo:return
		key=e.keycode if e.keycode!=0 else e.physical_keycode
	elif e is InputEventMouseButton:
		if paused and e.button_index==MOUSE_BUTTON_LEFT and not e.pressed and ui.volume_hold:
			ui.volume_hold=false
			save_run()
			return
		if e.button_index==MOUSE_BUTTON_LEFT:key=1
		if e.button_index==MOUSE_BUTTON_RIGHT:key=KEY_X
		if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
			if not e.pressed or paused or reward:return
			if state=="town" and wheel_input(1 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -1):return
			return
		if e.button_index==MOUSE_BUTTON_MIDDLE:key=KEY_V
		if e.pressed and key==1:
			if reward:
				var pick=ui.reward_at(e.position)
				if pick<0:return
				key=[KEY_1,KEY_2,KEY_ESCAPE,KEY_ENTER][pick]
			elif paused:
				pause_click(ui.button_at(e.position),e.position)
				return
			elif state=="moon":
				key=KEY_R
	else:return
	presses[key]=e.pressed
	if not e.pressed:return
	if key==KEY_F11:toggle_fullscreen()
	if reward:
		if key==KEY_ESCAPE or key==KEY_R:
			reward=false
			Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		elif key==KEY_1 and power_rank<3:
			power_rank+=1
			reset_run()
		elif key==KEY_2 and speed_rank<3:
			speed_rank+=1
			reset_run()
		elif key==KEY_ENTER and power_rank+speed_rank==6:reset_run()
		return
	if key==KEY_ESCAPE or (paused and key==KEY_X):
		if paused and (ui.help_open or ui.test_open):
			ui.pause_close_panel()
			save_run()
			return
		pause_game(not paused)
		return
	if key==KEY_M:
		pause_click(20)
		return
	if paused:
		if key==KEY_ENTER:pause_game(false)
		elif ui.help_open or ui.test_open:return
		elif key==KEY_R:pause_click(3)
		elif state=="town" and key in [KEY_B,KEY_T,KEY_TAB]:
			change_page("body" if key==KEY_B else "guide" if key==KEY_T else "city")
		return
	if key in [1,KEY_E] and state=="town":
		interact()
		return
	if state=="town" and key in [KEY_B,KEY_T]:
		change_page("body" if key==KEY_B else "guide")
		return
	if key==KEY_X:
		if auto_walk and freight<0:
			end_route()
			return
		if freight>=0:
			clear_cargo()
			say("已退单",.8)
			return
		if not carried.is_empty():
			cancel()
			return_weights()
			holdoff=true
			say("已归架",.65)
		elif passed:reward=true
		else:pause_game(true)
		return
	if key==KEY_F and state=="town" and not carried.is_empty():
		if full_strip():
			expanded=false
			selected_since=t-10.
		else:
			expanded=true
			selected_since=t
	if key==KEY_V:
		set_view((view_mode+1)%3)
	if key==KEY_H:hud_on=not hud_on
	if key==KEY_Q and state in ["town","moon"]:
		set_view(0 if front else 1)
	if key==KEY_R and state=="moon":reward=true
	if key==KEY_TAB and state=="town":
		change_page("city")
	if key==KEY_J and state=="town" and freight<0:
		travel(0)
	if key==KEY_G and state=="town":
		travel(199)
	if key==KEY_SPACE and jump_y==0 and state in ["town","moon"]:
		if train>=0 and train not in [0,7]:cancel()
		speed_y=5.9*size

func toggle_fullscreen():
	var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func keydown(key):return presses.get(key,false)
func holding():return keydown(KEY_E) or keydown(1)
func distance_to(i):
	var a=base[i].origin-pos
	a.y=0
	return a.length()
func radius(i):return [3.6,3.9,4.45,5.7,8.,18.,31.][i] 
func relocate():
	for i in [3,4,5]:
		if stage<=i:continue
		var o=things[i]
		var goal=[Vector3(-3.56,0,-23.31),Vector3(14.3,1.6,-49.),Vector3(-34,0,-76)][i-3]
		var offset=goal-o.position
		for row in lifts:
			if row.item==o:row.bounds.position+=offset
		o.position=goal
		for a in obs:
			if a[0]==o:a[1].position+=offset

func choose():
	target=base[mini(6,stage)].origin
	if stage==7:target=Vector3(0,0,-103)
	near_id=-1
	spot=-1
	for j in side.size():
		side[j][2].visible=side[j][1]==stage and j!=active_side
		side[j][0].visible=j!=active_side
	if alt>=0:target=side[alt][0].position
	if stage==7:
		if collapse>=2.6 and pos.distance_to(target)<42:near_id=7
	else:
		var best=1e6
		for i in range(3,7):
			var dist=distance_to(i)
			if dist<=radius(i) and dist<best and (stage<=3 or i>=3):
				near_id=i
				best=dist
		if distance_to(stage)<=radius(stage):near_id=stage
		if stage in [3,4]:
			var shortest=distance_to(stage) if alt<0 else 1000.
			for j in side.size():
				if side[j][1]!=stage:continue
				var off=side[j][0].position-pos
				off.y=0
				if off.length()<=radius(stage) and off.length()<shortest:
					near_id=stage
					spot=j
					shortest=off.length()
			if alt>=0 and spot!=alt and auto_walk:near_id=-1
	if stage<3:
		near_id=-1
		var best=1e6
		for st in stations:
			if pos.distance_to(st.at)<best:
				best=pos.distance_to(st.at)
				target=st.at
	if auto_walk and destination>=0:target=nav_point
	find_object()
	marker.position=Vector3(target.x,.24 if stage<3 else .17,target.z)
	marker.scale=Vector3.ONE*[1.38,1.96,1.9,3.1,3.4,8.,16.,10.][stage]*(1.+.04*sin(4*t))
	marker.scale.y=.8
	marker.visible=destination<0 and freight<0 and stage>=3 and (stage!=7 or collapse>2.5) and train<0

func measure(dt):
	var ht=book.HEIGHTS[book.tall]
	var street=smoothstep(16.89,21.+ht*.263,maxf(absf(pos.x),absf(pos.z)))
	if freight>=0 or destination>=0 or desk>=0 or auto_walk:street=0.
	# Doorways and counters use a reversible fitting effect.
	for stop in STOPS:street*=smoothstep(2.,5.+ht*.09,pos.distance_to(stop))
	street*=smoothstep(5.5,10.+ht*.17,pos.distance_to(Vector3(-71.,0.,-31.)))
	if train==22 and grab.kind in [5,7]:street=1.
	var fit=lerpf(1.86,ht,street)/1.86
	size=lerpf(size,fit,minf(dt*9,1.))
	if street<=.01:size=1.
	bulk=lerpf(bulk,.116*(1.-exp(-.034*power))+.104*sqrt(power/640.),minf(dt*6,1.))

func can_step_over(b):
	# The giant can stride over curbside cars and low street furniture.
	return size>5.5 and b.end.y<minf(.46*size,3.1)
func move_player(dt):
	if freight>=0 and courier.motion(dt):return
	var axis=Vector3(int(keydown(KEY_D))-int(keydown(KEY_A)),0,int(keydown(KEY_S))-int(keydown(KEY_W)))
	if axis.length()>0:
		if auto_walk:end_route()
		priority=false
		focus_stock={}
		destination=-1
		auto_walk=false
		inspect=false
	var dir=axis.normalized().rotated(Vector3.UP,yaw)
	if auto_walk and state=="town":
		var ground=Vector3(pos.x,0,pos.z)
		while not route.is_empty() and route[0].distance_to(ground)<maxf(.32,dt*5.*pow(size,.73)*.8):route.pop_front()
		var goal=target if route.is_empty() else route[0]
		goal.y=pos.y
		if destination>=0 and ground.distance_to(nav_point)<.239:
			auto_walk=false
			destination=-1
			var sight=nav_look-pos
			yaw=atan2(-sight.x,-sight.z)
			var station_kind=nearby.get("k",-1)
			pitch={0:-.512,18:-.512,10:-.703,11:-.432,12:-.432,13:-.432}.get(station_kind,-.18) if desk<0 else .08
			if station_kind==0 and desk<0 and carried.is_empty():
				# Arrive looking at the whole rack, with a manageable pair highlighted.
				rack_row=nearby.row
				rack_x=pos.x
				var choice=standing_move if returning_to.is_empty() else bench_move
				rack_pick=nearby.id-nearby.type+book.fitting_pair(choice,power)
			if desk<0:message_t=0.
		elif destination<0 and ((near_id==stage and (alt<0 or spot==alt)) or (stage==7 and pos.distance_to(target)<35)):
			auto_walk=false
			priority=true
		else:
			dir=pos.direction_to(goal)
			var sight=pos.direction_to(target)
			if destination>=0:sight=dir
			yaw=lerp_angle(yaw,atan2(-sight.x,-sight.z),minf(1.,dt*9.))
			pitch=lerpf(pitch,-.18,minf(1.,dt*6))
			auto_tip+=dt
			if auto_tip>52.:
				auto_walk=false
				destination=-1
				say("前方受阻，移动后可重新引路")
	walking=dir.length_squared()>.01
	var sprint=keydown(KEY_SHIFT)
	var rate=(7.56 if sprint else (3.79 if pos.z> -12. else 5.))*pow(size,.73)
	if freight>=0:
		rate=waybill.speed*(1.12 if sprint and not waybill.rent else 1.)
	elif auto_walk:rate=7.8*pow(minf(size,4.),.62)
	if auto_walk:rate=minf(rate,maxf(.02,(pos.distance_to(target) if destination<0 else Vector2(pos.x-nav_point.x,pos.z-nav_point.z).length())/dt))
	if walking:
		step+=dt*(12. if sprint else 8.)/pow(size,.27)
		if int(step/PI)>step_count and jump_y==0:
			step_count=int(step/PI)
			sound("step",-10.,maxf(.46,1./pow(size,.24)))
		if train>0:
			cancel()
			holdoff=holding()
	var floor_y=.14 if abs(pos.x)<13 and abs(pos.z)<12 and state=="town" else 0.
	jump_y+=speed_y*dt
	speed_y-=dt*size*(6.2 if state=="moon" else 17.8)
	if state=="town" and absf(pos.z)<13 and absf(pos.x)<13:
		jump_y=minf(jump_y,maxf(0.,(3.84 if pos.z< -6.87 else 4.52)-size*1.86))
	if jump_y<=0:
		speed_y=0.
		jump_y=0.
	pos.y=floor_y+jump_y
	var radius_p=minf(.234*size*(1.+bulk*.32),1.46)
	var travel=dir*dt*rate
	if state=="town" and not auto_walk and freight<0 and train<0:
		travel+=traffic.speed*dt
	var count=maxi(1,ceili(travel.length()/.36))
	for k in count:
		pos+=travel/count
		if state=="town":
			if pos.z< -6.91 and pos.z> -12.51 and absf(pos.x)<2.46:
				jump_y=minf(jump_y,maxf(0.,3.83-size*1.86))
				pos.y=floor_y+jump_y
			for pair in obs:
				if not pair[0].visible or (not engaged.is_empty() and pair[0]==engaged.root):continue
				var box3=pair[1]
				if pos.x<box3.position.x-radius_p or pos.x>box3.end.x+radius_p or pos.z<box3.position.z-radius_p or pos.z>box3.end.z+radius_p:continue
				if pos.y>box3.end.y+.04:continue
				if box3.position.y>pos.y+1.82*size or can_step_over(box3):continue
				var n=Vector3(clampf(pos.x,box3.position.x,box3.end.x),0,clampf(pos.z,box3.position.z,box3.end.z))
				var delta=Vector3(pos.x,0,pos.z)-n
				if delta.length_squared()<.000001:
					var distances=[pos.x-box3.position.x,box3.end.x-pos.x,pos.z-box3.position.z,box3.end.z-pos.z]
					var index=distances.find(distances.min())
					pos+=[Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK][index]*(distances[index]+radius_p)
				elif delta.length_squared()<radius_p*radius_p:
					pos+=delta.normalized()*(radius_p-delta.length())
			pos.x=clampf(pos.x,-143,148)
			pos.z=clampf(pos.z,-187,54)
		else:
			pos.x=clampf(pos.x,-78,78)
			pos.z=clampf(pos.z,-78,78)

func cancel():
	effort_now={}
	stalled=0.
	if WORK.has(train):
		popup_t=0.
		selected_since=t
	if not grab.is_empty():put_down()
	if not engaged.is_empty():
		var k=engaged.k
		if k!=0:
			engaged.move.transform=engaged.rest
			if k in [11,12,13]:update_machine(engaged,0)
			if k in book.ADJUSTABLE and engaged.has("approach"):
				# Return to the player's own viewing spot to make another adjustment.
				pos=engaged.approach[0]
				yaw=engaged.approach[1]
				pitch=engaged.approach[2]
				cam_distance=0.
			if k==18:
				selected_since=t
				# Restore the safe approach side instead of leaving the player inside the bench.
				pos=bench_from
				yaw=bench_yaw
				pitch=bench_pitch
				cam_distance=0.
				nearby=engaged
				highlight(nearby,true)
		engaged={}
	train=-1
	active_move=-1
	auto_rep=false
	active_side=-1
	action=0.
	hit=false
	combo=0

func workout(dt):
	iron_tick(dt,action>0.)
	var start=queued
	queued=false
	if freight>=0:return
	if train==22:
		lift_tick(dt)
		return
	if train>=0 and WORK.has(train):
		club_rep(dt)
		return
	if train<0 and start and state=="town" and near_id!=stage and (not nearby.is_empty() or not carried.is_empty()):
		if book.energy<book.cost():
			travel(100)
			return
		var selected=nearby if not nearby.is_empty() else carried
		if selected.k==18 and carried.is_empty():return
		if selected.k==0 and carried.is_empty():return
		if selected.k!=0 and (jump_y>0 or walking):
			say("站稳",.6)
			return
		begin_club(selected)
		club_rep(dt)
		return
	if train<0 and start and jump_y==0:
		if near_id<0:
			if message_t<=0:say("再近一点",.59)
			return
		if near_id>stage:
			say("力量达到 %d 后解锁"%LIMIT[near_id],.7)
			return
		if near_id<stage and (stage>=3 or power>=LIMIT[stage+1]-1):
			say("换个挑战   /   "+NAMES[stage],.8)
			return
		return_weights()
		train=near_id
		if train==4:sync_tree(power)
		auto_rep=true
		holdoff=false
		active_side=spot
		if active_side>=0:
			props[train].set_meta("side",true)
			props[train].get_child(0).mesh=side[active_side][0].mesh
		elif train<7:
			if props[train].has_meta("side"):props[train].remove_meta("side")
			props[train].get_child(0).mesh=things[train].mesh
		hit=false
		action=0.
		sound("whoosh",-8.)
	if train<0:return
	if train<=6:
		if train==6:
			var center=base[6].origin
			var unit=center.direction_to(pos)
			unit.y=0
			var length=minf(12.3/maxf(absf(unit.x),.001),9.9/maxf(absf(unit.z),.001))
			pos=pos.lerp(center+unit*(length+size*1.19),minf(1.,dt*12.))
		var delta=target_at(train)-pos
		yaw=lerp_angle(yaw,atan2(-delta.x,-delta.z),minf(dt*10.,1.))
		pitch=lerpf(pitch,[-.19,-.12,-.16,-.2,-.21,-.15,.012][train],minf(dt*7.,1.))
	action+=dt/(PERIOD[train]*(1.-.12*speed_rank if train<7 else 1.)*effort_now.get("pace",1.))
	if not hit and action>=.43:
		hit=true
		strike()
	if action>=1:
		action=0.
		hit=false
		if train==7:
			state="rise"
			flight=0.
			holdoff=true
			cancel()
			return
		if not auto_rep or holdoff or (train<stage and stage<7 and power>=LIMIT[stage+1]-1):
			cancel()
		else:
			combo+=1
			if train==4:sync_tree(power)
			sound("whoosh",-10.,randf_range(.87,1.14))

func strike():
	impact=1.
	shake=.026 if train<3 else .061
	if train==7:
		flash=.18
		burst(pos+Vector3.UP*.16,size*1.4,32,true)
		sound("bonus",-2.,1.23)
		return
	total+=1
	var gain=gain_for(train)+book.practice(active_move if train==4 else train,false,effort_now.get("gain",1.))
	if train==4:
		last_gain_group=book.EX[active_move][1][0]
		last_gain_value=book.last_gain
		pulse=1.
	if train in [3,4,5]:
		var original=side[active_side][0] if active_side>=0 else things[train]
		for row in lifts:
			if row.item==original:book.lifted[row.key]=row.label
	if train!=stage:gain=1
	var prev=power
	power=mini(power+gain,LIMIT[stage+1]-int(train!=stage))
	popup="+%d"%(power-prev)
	popup_t=.65
	sound("impact" if train>=2 else "iron",-3.,randf_range(.89,1.1) if train<4 else .68)
	if train==6:
		var p=pos+Vector3(0,1.54*size,-1.08*size).rotated(Vector3.UP,yaw)
		burst(p,5.,18,true)
	if train==6:
		for i in levels.size():
			levels[i].position.x=sin(i*.25+combo)*1.18
			levels[i].rotation.z=.025*cos(i+combo)
	if power>=LIMIT[stage+1]:
		stage+=1
		alt=-1
		relocate()
		holdoff=true
		flash=.39
		sound("bonus")
		say("突破！   "+NAMES[stage]+"  已解锁",2.25)
		if stage==7:
			collapse=0.
			collapse_axis=(pos-base[6].origin).slide(Vector3.UP).normalized()
			if collapse_axis.is_zero_approx():collapse_axis=Vector3.BACK
			pitch=-.52
			shake=.134
			sound("break")
			burst(Vector3(0,19,-117),14,58,true)
	save_run()

func fall():
	for i in levels.size():
		var o=levels[i]
		var u=clampf((collapse-i*.075)/1.58,0.,1.)
		o.position=Vector3(sin(i*5)*u*13,lerpf(i*4.,-2.5+i*.13,u*u),-125+u*cos(i)*11)
		o.rotation=Vector3(sin(i)*u*.34,u*sin(i*7),u*cos(i*3)*.29)
		if collapse>2.44:o.position.y-=minf(1.,(collapse-2.44)/.65)*6.
		if i==0 and u>.9:o.hide()

# Hold the player and tumbling floors in one legible moving frame.
func demolition_camera():
	if collapse<0. or collapse>=3.15 or train==7 or state!="town":return
	var reveal=smoothstep(0.,.31,collapse)*(1.-smoothstep(2.32,3.15,collapse))
	var drift=smoothstep(0.,2.5,collapse)
	# Keep the slabs and both shoulders in the shot even at 32 metres.
	# Anchor the dolly on the last punch so stepping aside cannot spin the shot.
	var giant=smoothstep(1.,17.2,size)
	var axis=collapse_axis
	var side_axis=Vector3(-axis.z,0.,axis.x)
	var target_base=base[6].origin
	var eye=target_base+axis*(54.-9.*drift-giant*22.)+side_axis*(25.+7.*drift+giant*29.)
	eye.y=26.6-8.*drift+giant*14.
	var centre=target_base+axis*(4.2+8.*giant)
	centre.y=23.5-15.*drift+giant*(.1+4.1*drift)
	var shot=Transform3D(Basis.IDENTITY,eye).looking_at(centre,Vector3.UP)
	var mix=cam.transform.interpolate_with(shot,reveal)
	if not fp and giant>.05 and reveal<1.:
		var pivot=pos+Vector3.UP*size
		var a=cam.position-pivot
		var b=eye-pivot
		mix.origin=pivot+a.slerp(b,reveal)
	cam.transform=mix
	cam.fov=lerpf(cam.fov,60.+6.*drift,reveal)
	if reveal>.16:
		viewmodel.hide()
		hero.show()
func impact_camera():
	var mix=smoothstep(0.,.32,traffic.party)*(1.-smoothstep(1.06,1.35,traffic.party))
	var follow=traffic.last_body.body.position+Vector3.UP*.68
	if fp:
		var aim=cam.transform.looking_at(follow,Vector3.UP)
		cam.transform=cam.transform.interpolate_with(aim,mix*.84)
	else:
		var facing=signf(traffic.last_body.v)
		var high=pos+Vector3.UP*minf(2.,size)
		var eye=pos+Vector3(facing*6.71,3.29+size*.48,-traffic.last_body.push*.92)
		eye.z=clampf(eye.z,traffic.last_body.z-1.14,traffic.last_body.z+1.14)
		var limit=boom_limit(high,eye,size)
		eye=high+high.direction_to(eye)*minf(high.distance_to(eye),limit)
		var aim=high.lerp(follow,.338)
		var pose=Transform3D(Basis.IDENTITY,eye).looking_at(aim,Vector3.UP)
		cam.transform=cam.transform.interpolate_with(pose,mix)
		cam.fov=lerpf(cam.fov,70.,mix)

func orbit_mode():
	outer.show()
	town.hide()
	env.fog_enabled=false
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("070d21")
	env.ambient_light_energy=.59
	sun.rotation_degrees=Vector3(-36,-45,0)
	moon.visible=false
	hero.scale=Vector3.ONE*2
	cam.near=.027
	cam.fov=71.

func cosmos(dt):
	flight+=dt
	if state=="rise":
		var start=pos+Vector3.UP*(flight*flight*41.)
		cam.near=clampf(.08+flight*flight*.16,.08,.8)
		hero.position=start
		hero.rotation.y=PI+.44+sin(flight*3.)*.28
		var zoom=size*(.64+flight*.448)
		cam.position=start+Vector3(2.1*zoom,zoom*(1.32+flight*1.42),3.84*zoom)
		cam.look_at(start+Vector3.UP*size*.86)
		hero.visible=true
		viewmodel.hide()
		cam.fov=69.+flight*6.
		if flight>2.7:
			orbit_mode()
			state="orbit"
			holdoff=holding()
			flight=0.
			flash=1.
			sound("rush",-15.)
			say("出了大气层！  该给地球松松筋了")
		return
	if not holding():holdoff=false
	fp=not third
	viewmodel.visible=fp
	hero.visible=third
	hero.position=Vector3(-2.05,-2.86,14.9)
	hero.rotation=Vector3.ZERO
	cam.position=Vector3(0,0,21)+Vector3(0,1,3)*float(third)
	cam.rotation=Vector3.ZERO
	if state=="orbit":
		globe.rotation.y=flight*.054
		if cracked<6:
			if train<0 and holding() and not holdoff:
				train=8
				sound("whoosh")
			if train==8:
				action+=dt/.79
				if action>=.43 and not hit:
					hit=true
					impact=1.
					shake=.22
					cracked+=1
					flash=.19
					sound("impact",-1.,.62)
					burst(Vector3(randf_range(-2.,2.),randf_range(-1.,1.),10.8),2.,26)
				if action>=1:
					combo+=1
					action=0.
					hit=false
					if not holding():train=-1
		else:
			if train==8:
				cancel()
				holdoff=true
				say("地核暴露   /   松开后再次蓄力",1.64)
			if holding() and not holdoff:
				charge=minf(1.,charge+dt*.58)
				shake=.12*charge
				if charge==1. and train<0:
					train=9
					sound("bonus")
			elif charge>=.999:
				state="smash"
				flight=0
				action=0.
				combo=0
				sound("whoosh")
			else:charge=maxf(0.,charge-dt*.62)
		for a in shards:a[0].position=a[1]*a[2]*(cracked*.107+charge*.23)
		earthmat.set_shader_parameter("heat",charge*.71+impact)
		cam.position.z+=4.*charge-1.1*impact
		cam.fov=70.-charge*12.
		cam.position+=Vector3(randf_range(-shake,shake),randf_range(-shake,shake),0)
		hero.position.z-=impact*3.5
	elif state=="smash":
		action=minf(.48,flight*1.62)
		if flight>=.29:
			state="blast"
			flight=0
			flash=1.
			sound("break",0.)
			burst(Vector3(0,0,8),9.,76,true)
			mantle.material_override=paint("!ffda4f")
			earthmat.set_shader_parameter("heat",0.)
	elif state=="blast":
		var u=flight
		cam.fov=74
		cam.position.z=23.+u*17.
		hero.position.z=cam.position.z-8.
		mantle.scale=Vector3.ONE*maxf(.01,17.-u*16.)
		for a in shards:
			var dir=a[1]
			var axis=dir.cross(Vector3.LEFT).normalized()
			var rot=Basis(axis,u*.44*a[2])
			var center=dir*9.
			a[0].basis=rot
			a[0].position=center-rot*center+dir*a[2]*(.83+u*6.8)
		if flight>.9:cancel()
		if flight>2.22:
			state="fly"
			flight=0.
			flash=.84
			sound("rush")
			moon.show()
			globe.hide()
			for o in trails:o.show()
	elif state=="fly":
		var u=minf(1.,flight/5.8)
		cam.fov=83
		moon.position.z=-154.+149.*u*u
		for i in trails.size():
			trails[i].position.z=fmod(i*7.9+flight*67.,69.)-46.
		hero.rotation.x=-1.23
		hero.position=Vector3(.15,-1.,16.8+sin(flight*3.)*.13)
		if u>=1:land(true)

func land(finish):
	if not finish:orbit_mode()
	cancel()
	state="moon"
	passed=true
	high=total if high==0 else mini(high,total)
	for o in trails:o.hide()
	moon.hide()
	globe.show()
	mantle.hide()
	globe.position=Vector3(-40,28,-85)
	globe.scale=Vector3.ONE*1.5
	for a in shards:
		a[0].basis=Basis.IDENTITY
		a[0].position=a[1]*a[2]*4.7
	sun.light_energy=.38
	moonbase.show()
	size=1.8
	bulk=1.45
	hero.rotation=Vector3.ZERO
	pos=Vector3(0,0,5)
	yaw=0.
	pitch=.1
	jump_y=0
	speed_y=0
	flash=.95 if finish else 0.
	if finish:
		sound("bonus")
		burst(Vector3(0,.52,0),2.5,26,true)
		save_run()
func _process(delta):
	var dt=minf(.066,delta)
	mouse_grace=maxf(0.,mouse_grace-dt)
	confirm=maxf(0,confirm-dt)
	ui.queue_redraw()
	if page!="":
		if page in ["intro","body"]:studio_view(dt)
		return
	if reward:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	if paused or reward:return
	t+=dt
	if not passed:clock+=dt
	message_t=maxf(0,message_t-dt)
	popup_t=maxf(0,popup_t-dt)
	flash=maxf(0,flash-dt*2.3)
	impact=maxf(0,impact-dt*4.8)
	shake=maxf(0,shake-dt*.52)
	fx(dt)
	pulse=maxf(0.,pulse-dt*3.26)
	handoff=maxf(0.,handoff-dt*4.38)
	if state in ["town","moon"]:
		if state=="town":
			measure(dt)
			city_tick(dt)
			if collapse>=0 and collapse<4.1:
				var before=collapse
				collapse+=dt
				fall()
				if before<1.98 and collapse>=1.98:
					sound("impact",-5.,.57)
					for i in 6:
						burst(base[6].origin+Vector3(14.,1.1,0.).rotated(Vector3.UP,i*TAU/6.),4.2,12,true)
		else:globe.rotation.y+=dt*.12
		move_player(dt)
		if state=="town":
			var at_mat=train in [1,10]
			footprint.position=Vector3(pos.x,.243 if at_mat else (.167 if absf(pos.z)<12. and absf(pos.x)<13 else .08),pos.z)
			footprint.scale=Vector3(1.16*size,1.,.761*size)
			footprint.visible=jump_y<.61
			doors_update(pos,dt)
			scan(pos,not engaged.is_empty() or freight>=0)
			update_context(dt)
			arrivals(dt)
			choose()
			workout(dt)
		camera(dt)
		demolition_camera()
		if state=="town" and traffic.recoil>0. and train<0:
			cam.rotation.z+=sin(traffic.recoil*PI*1.25)*.21
		if state=="town" and traffic.party>0. and traffic.last_body!=null and train<0 and not auto_walk and (collapse<0. or collapse>=3.15):
			impact_camera()
	else:cosmos(dt)
	animate()
	after_pose()
	clear_sight()

# Camera booms must stop at walls, but using full tree volumes also
# traps the camera under every evergreen. Only fade the intervening
# foliage, and leave the trunk collider and the shadows intact.
var soft_props=[]
var faded={}
var ghost=StandardMaterial3D.new()
func clear_sight():
	if state!="town":return
	var eye=cam.global_position
	var focus=eye-cam.global_basis.z*.095 if fp else pos+Vector3.UP*1.12*size
	var width=.186 if fp else .28+minf(.7,size*.066)
	var line=AABB(eye,Vector3.ZERO).expand(focus).grow(width)
	var visible_again=faded.duplicate()
	if not (absf(eye.x)<12.5 and absf(eye.z)<12.):
		for row in soft_props:
			var b=row.bounds
			if not line.intersects(b) or row==grab or not row.item.visible:continue
			if row.kind==4:
				b.position.y+=b.size.y*.28
				b.size.y*=.72
			var outer_box=b.grow(width)
			if not outer_box.has_point(eye) and (fp or outer_box.intersects_segment(eye,focus)==null):continue
			var o=row.item
			if not faded.has(o):
				faded[o]=o.material_override
				o.material_override=ghost
			visible_again.erase(o)
	for o in visible_again:
		o.material_override=visible_again[o]
		faded.erase(o)


var power_rank=0
var speed_rank=0
var reward=false
var side=[]
var spot=-1
var active_side=-1
var alt=-1
var route=[]
var profile=SAVE

func gain_for(i):
	return ceili(GAIN[i]*(1.+.2*power_rank)*(1.5 if active_side>=0 else 1.))
func extras():
	var city=town.get_child(0)
	for i in 4:
		var p=[Vector3(-9.417,0,-46.74),Vector3(9.417,0,-20.68),Vector3(-12.6,1.6,-47.),Vector3(12.6,1.6,-47.)][i]
		if i<2:p=city.get_node("Parked"+("W" if i==0 else "E")+"_2").position
		var item=city.get_node("Parked"+("W" if i==0 else "E")+"_2") if i<2 else part(town,"Oak",p)
		if i>=2:obs.append([item,AABB(p-Vector3(.55,1.6,.55),Vector3(1.1,6,1.1))])
		var sign=node(town,p)
		var radius_s=2.45 if i<2 else 2.11
		mesh(sign,ring_mesh,Vector3(0,.155-p.y,0),Vector3(radius_s,.6,radius_s),"!ffb937")
		var l=text3(sign,Vector3(0,2.65 if i<2 else 6.99,0),"★   "+("汽车" if i<2 else "拔树")+"   ×1.5",.41 if i<2 else .69,"ffde53")
		l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		l.outline_size=16
		l.outline_modulate=Color(INK)
		side.append([item,3 if i<2 else 4,sign])
func target_at(i):
	if active_side>=0:return side[active_side][0].position
	return base[i].origin
func build_route():
	route.clear()
	if destination<0 and near_id==stage and (alt<0 or spot==alt):return
	var nav=AStarGrid2D.new()
	var res=2 if destination>=0 else 1
	nav.region=Rect2i(-143*res,-187*res,291*res+1,241*res+1)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	var pad=.39 if destination>=0 else minf(.24*size*(1.+bulk*.32),1.47)+.21
	for pair in obs:
		if not pair[0].visible or pair[1].position.y>1.82*size+.14 or can_step_over(pair[1]):continue
		if destination<0 and stage>=3 and stage<7 and pair[0]==(things[stage] if alt<0 else side[alt][0]):continue
		var b=pair[1].grow(pad)
		b=AABB(b.position*res,b.size*res)
		var a=Vector2i(ceili(b.position.x),ceili(b.position.z))
		var end=Vector2i(floori(b.end.x),floori(b.end.z))
		if a.x<=end.x and a.y<=end.y:nav.fill_solid_region(Rect2i(a,end-a+Vector2i.ONE),true)
	var start=Vector2i(roundi(pos.x*res),roundi(pos.z*res))
	var goal=Vector2i(roundi(target.x*res),roundi(target.z*res))
	nav.set_point_solid(start,false)
	for v in nav.get_id_path(start,goal,true):
		route.append(Vector3(v.x,0,v.y)/res)
	if route.size()>1:route.pop_front()

func return_weights():
	if carried.is_empty():return
	carried.move.show()
	carried={}
	returning_to={}
	expanded=false
	handoff=0.
	sound("iron",-9.,.87)
	scan(pos)

func begin_club(st):
	if st.k in [0,18]:
		if carried.is_empty():return
	elif not carried.is_empty():return_weights()
	if st.k in book.ADJUSTABLE:st.approach=[pos,yaw,pitch]
	engaged=st
	train=st.k
	active_move=routine(st)
	auto_rep=true
	auto_walk=false
	inspect=false
	action=0.
	hit=false
	workout_timer=0.
	cam_distance=0.
	if train==18:
		bench_from=pos
		bench_yaw=yaw
		bench_pitch=pitch
		st.kg=carried.kg
		st.type=carried.type
		bench_angle=incline(active_move)
		st.move.rotation.x=-bench_angle
		pos=st.at
		yaw=0.
		sound("iron",-7.)
	elif train==0:
		sound("iron",-11.,1.24)
	else:
		yaw=0.
		pitch=-.18
		var offset={1:.116,2:1.68,10:.454,11:0.,12:0.,13:0.,17:0.}[train]
		pos=st.at+Vector3(0,0,offset)
		sound("whoosh",-8.,.96)
	message_t=0.
	popup_t=0.

func club_rep(dt):
	workout_timer+=dt
	var k=train
	if action==0. and stalled==0.:
		if k in book.ADJUSTABLE and iron.busy(engaged):
			effort_now={}
			return
		effort_now=effort_for(active_move,engaged.kg,power)
		if effort_now.grade>0:sound("effort",-9.,.76)
	if k==18:
		bench_angle=move_toward(bench_angle,incline(active_move),dt*5.2)
		engaged.move.rotation.x=-bench_angle
	if effort_now.grade==2:
		# A short failed pull never consumes a rep, energy or a shop effect.
		var previous=stalled
		stalled+=dt/.84
		action=.197*smoothstep(0.,.42,stalled)*(1.-smoothstep(.66,1.,stalled))
		if previous<.52 and stalled>=.52:
			shake=.029
			sound("plate",-6.,.71)
		if stalled>=1.:
			var weak=effort_now.weak
			var strain=effort_now.ratio>=1.19
			if strain:
				sore_group=weak
				sore_left=3.
			cancel()
			say(book.SHORT_GROUP[weak]+("拉伤 3 秒" if strain else "使不上劲")+"  ·  换轻一点",1.65)
		return
	var period={0:.642,1:.941,2:.374,10:.891,11:.771,12:.746,13:.784,17:.815,18:.939}[k]*(1.-speed_rank*.12)
	if k==0:period+=engaged.kg*.004
	if k==2:pos.z=engaged.at.z+.32+size*1.065
	if k!=0:yaw=lerp_angle(yaw,0.,minf(1.,dt*22))
	action+=dt/(period*effort_now.pace)
	if action>=.427 and not hit:
		hit=true
		total+=1
		gym_reps+=1
		var extra=book.practice(active_move,true,effort_now.gain)
		last_gain_group=book.EX[active_move][1][0]
		last_gain_value=book.last_gain
		pulse=1.
		impact=.92
		shake=.016 if k!=2 else .034
		var gain=2
		if k in [0,18]:gain=[2,2,2,2,3][engaged.type]
		elif k in [1,10] and engaged.kg>=100:gain=3
		elif k in [11,12,13] and engaged.kg>=55:gain=3
		var prev=power
		if power<165:power=mini(165,power+ceili(gain*(1.+power_rank*.2))+extra)
		popup="+%d"%(power-prev) if power>prev else "+1 次"
		popup_t=.52
		if book.last_gain<.01 and combo%4==0:say("满了！去药店突破",1.35)
		elif total in [5,12,20,32]:say(["袖子申请工伤","体重秤松了口气","镜子申请加宽","这下门有点窄了"][[5,12,20,32].find(total)],1.32)
		if k==2:
			sound("impact",-3.,randf_range(.82,1.12))
			burst(engaged.at+Vector3(0,1.53,.362),.36,13)
		else:
			sound("effort",-7.,randf_range(.94,1.04))
			if k in [0,18]:sound("iron",-14.,1.2)
		advance_gym()
		save_run()
	if action>=1.:
		if k!=2:sound("plate",-7.,randf_range(.86,1.04))
		if not auto_rep or book.energy<book.cost():
			cancel()
			say("肚子在举白旗",1.4)
		else:
			combo+=1
			if k in [0,18]:
				var next=standing_move if k==0 else bench_move
				if next!=active_move:
					active_move=next
					combo=0
					popup_t=0.
			action=0.
			hit=false
			sound("whoosh",-11.,1.25 if k==2 else .95)

var destination=-1
var nav_point=Vector3.ZERO
var nav_look=Vector3.ZERO
var nav_title=""
var baseline=false
var studio_manual=false
var fresh=Plan.new()
var notice=""
var drag=false
var opened=false
var last_click=0.
var delivery_from=-1
var receipt=0.
var auto_tip=0.
func change_page(next):
	if train>=0:cancel()
	bench_hold_view=false
	# A read-only page leaves the active walk or drive intact.
	if next!="" and next not in ["city","guide","body"]:
		auto_walk=false
		destination=-1
		inspect=false
		walking=false
	if page=="city" or next=="city":ui.city_open(next=="city")
	ui.menu_mouse=Vector2(-100,-100)
	presses.clear()
	queued=false
	page=next
	baseline=false
	mouse_grace=.135
	notice=""
	paused=false
	drag=false
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if next!="" else Input.MOUSE_MODE_CAPTURED
	if next in ["intro","body"]:
		walking=false
		turntable=.26
		studio_manual=false
		studio.show()
		studio_view(0.)
	else:
		studio.hide()
		if state=="town":
			cam.near=.024
			camera(1.)
			animate()
	if next=="":save_run()
func studio_view(dt):
	if not drag and not studio_manual:turntable+=dt*(.28 if page=="body" else .13)
	hero.visible=true
	viewmodel.hide()
	hero.position=Vector3(0,studio_y,0)
	hero.rotation=Vector3(0,turntable,0)
	hero.scale=Vector3.ONE
	cam.fov=36
	cam.near=.042
	# Preserve framing and angle across the before/after comparison.
	var factor=maxf(1.,1.+(book.amount(book.best_group())-1.15)*.115)
	cam.position=Vector3(-1.34*factor,studio_y+1.099,-4.11*factor)
	cam.rotation=Vector3(-.052,PI,0)
	if baseline:
		# Only the studio preview uses the untrained proportions.
		var actual=book
		var mass_scale=bulk
		book=fresh
		bulk=0.
		animate()
		bulk=mass_scale
		book=actual
	else:animate()
func page_event(e):
	if e is InputEventMouseMotion:
		if page in ["body","guide"]:ui.menu_mouse=e.position
		if page=="city":ui.city_event(e)
		elif drag:turntable+=e.relative.x*.014
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if page in ["body","guide","city"] and e.keycode in [KEY_B,KEY_T,KEY_TAB]:
			var dest="body" if e.keycode==KEY_B else "guide" if e.keycode==KEY_T else "city"
			change_page("" if page==dest else dest)
		elif e.keycode in [KEY_ESCAPE,KEY_B,KEY_ENTER,KEY_SPACE,KEY_TAB]:change_page("")
		return
	if not e is InputEventMouseButton:return
	if page=="city" and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		if e.pressed and e.button_index==MOUSE_BUTTON_LEFT and (ui.within(e.position,1168,39,66,47) or ui.within(e.position,1034,43,111,38)):
			change_page("")
		else:ui.city_event(e)
		return
	if not e.pressed:
		drag=false
		return
	var p=e.position
	if e.button_index in [2,3] or (p.x>1157 and p.y<106):
		change_page("")
		return
	if e.button_index!=1:return
	if page in ["body","guide"] and ui.handbook_tab(p)!="":
		if page!=ui.handbook_tab(p):change_page(ui.handbook_tab(p))
		return
	if page in ["body","intro"]:
		if page=="intro":
			change_page("")
		elif p.x<504:
			studio_manual=true
			if ui.within(p,61,626,178,50):turntable+=PI
			elif ui.within(p,261,626,184,50):baseline=not baseline
			elif p.y<605:drag=true
		elif ui.within(p,871,615,309,62):change_page("")
		elif freight<0:
			if ui.within(p,545,615,295,62):
				travel(book.recommend())
				return
			var idx=ui.body_row(p)
			if idx>=0:travel(book.for_group(idx))
		return
	if page=="guide":
		var idx=ui.guide_pick(p)
		if idx>=0 and freight<0:travel(idx)
		return
	if page=="market":
		var idx=ui.offer_pick(p)
		if idx<0:return
		if desk>=2:
			dispatch(idx)
		else:
			var id=idx+4*desk
			notice=book.buy(id)
			if notice!="":return
			advance_gym()
			save_run()
			sound("bonus",-7.,1.25)
			if id<4:
				change_page("")
				say(book.MENU[id][0]+"！",.9)
			else:notice=("户外 %.2f m"%book.HEIGHTS[book.tall] if id==7 else ("单组容量 %d"%book.ceiling() if id==8 else book.MENU[id][0]+"  × %d"%book.effects[id]))
func advance_gym():
	while stage<4 and power>=LIMIT[stage+1]:
		if stage==2 and (book.jobs==0 or book.meals==0):break
		stage+=1
		sound("bonus",-7.)
		flash=.167
		if stage==3:
			say("该举车了！",1.36)
func entry_goal():
	if freight>=0:return 100+drop_at
	if power>=56 and not book.jobs:return 103
	if book.energy<book.cost() or (power>=56 and not book.meals):return 100
	if book.meals>0 and book.jobs==0:return nearest_work()
	if book.jobs>0 and book.purchases==0 and book.money>=26:return 101
	return -1

var spotlight
var chatter=null
var priority=false
var requested=-1
var preview_bench={}
var previous_context=-2
var expanded=false
func full_strip():
	return expanded or t-selected_since<=(1.6 if train>=0 else 3.8)
func incline(which):
	return [0.,.58,0.,1.39][which-18]
func context_kind():
	if train>=0:return train
	if not carried.is_empty():return 18 if nearby.get("k",-1)==18 else 0
	return nearby.get("k",-1)
func update_context(dt):
	var now=context_kind()
	if now!=previous_context:
		if (previous_context==18)!=(now==18):expanded=false
		selected_since=t
		previous_context=now
		if now==18 and not carried.is_empty() and not auto_walk:sound("plate",-15.,1.36)
	var previewing=now==18 and not carried.is_empty() and train<0 and not auto_walk
	if not preview_bench.is_empty() and (not previewing or preview_bench.id!=nearby.get("id",-1)):
		if preview_bench.id!=engaged.get("id",-1):preview_bench.move.transform=preview_bench.rest
		preview_bench={}
	if previewing:
		preview_bench=nearby
		nearby.move.rotation.x=move_toward(nearby.move.rotation.x,-incline(bench_move),dt*5.2)
	# A request to return to the seat is valid only during the trip to the rack.
	if not returning_to.is_empty() and not auto_walk and nearby.get("k",-1)!=0:
		returning_to={}
func wheel_input(dir):
	if freight>=0 or desk>=0 or auto_walk:return false
	var log_lift=train==4 or (train==22 and grab.kind==4)
	if train<0:
		log_lift=hot_object.get("kind",-1)==4 or (hot_object.is_empty() and near_id==4 and stage==4)
	if log_lift:
		book.tree_move=book.TREES[posmod(book.TREES.find(book.tree_move)+dir,3)]
		selected_since=t
		sound("whoosh",-13.,1.36)
		save_run()
		return true
	if not hot_object.is_empty() or (train<0 and near_id==stage and stage>=3):return false
	var k=context_kind()
	if k in book.ADJUSTABLE:
		var st=engaged if train>=0 else nearby
		if iron.request(st,dir):save_run()
		selected_since=t
		return true
	elif k==0 and carried.is_empty():
		step_weight(dir,pos)
	elif not carried.is_empty() and k in [0,18]:
		if k==18:bench_move=book.BENCH[posmod(book.BENCH.find(bench_move)+dir,4)]
		else:standing_move=book.FREE[posmod(book.FREE.find(standing_move)+dir,4)]
	else:return false
	selected_since=t
	sound("iron",-17.,1.38+.043*dir)
	return true
func take_pair(st):
	if not carried.is_empty() or not st.move.visible:return
	if not book.can_carry(st.kg,power):
		reject_pair(st)
		shake=.016
		sound("plate",-6.,.69)
		var suggestion=5
		for kg in book.PAIRS:
			if book.can_carry(kg,power) and effort_for(standing_move,kg,power).grade<2:suggestion=kg
		say("前臂握不住  ·  试试 %d kg"%suggestion,1.38)
		return
	carried=st
	carried.move.hide()
	rack_pick=-1
	for child in props[0].get_children():child.mesh=hardware["Dumb"+str(st.type)]
	handoff=1.
	selected_since=t
	inspect=false
	sound("iron",-6.,1.12)
	message_t=0.
	scan(pos)
	if not returning_to.is_empty():
		var seat=returning_to
		returning_to={}
		route_to_station(seat,bench_move)
func end_route():
	auto_walk=false
	destination=-1
	route.clear()
	returning_to={}
	focus_stock={}
	requested=-1
func route_to_station(st,id):
	auto_tip=0.
	nav_look=st.at
	nav_point=st.at+Vector3(0,0,1.53)
	nav_title="拿哑铃" if st.k==0 and carried.is_empty() else book.EX[id][0]
	destination=id
	size=1.
	nav_point.y=0
	auto_walk=true
	target=nav_point
	build_route()
func rack_center():
	for st in stations:
		if st.k==0 and st.row>0 and st.type==2:return st
	return {}
func travel(id):
	if freight>=0:
		ship_nav()
		return
	if train>=0:cancel()
	end_route()
	change_page("")
	priority=false
	auto_tip=0.
	destination=-1
	focus_stock={}
	alt=-1
	if id==199:
		size=1.
		choose()
		if stage>=3:
			return_weights()
			auto_walk=true
			build_route()
			return
		var goal=entry_goal()
		id=goal if goal>=0 else book.recommend()
	if id not in book.FREE and id not in book.BENCH:return_weights()
	if id>=200:
		var which=id-200
		var selection=find_nearest(which)
		if selection.is_empty():
			say("这类物件已休息，换一个试试")
			return
		focus_stock=selection
		nav_look=selection.bounds.get_center()
		nav_point=approach(selection)
		nav_title=selection.label
	elif id>=104:
		var index=district.poi.find_custom(func(a):return int(a.id)==id)
		if index<0:return
		var place=district.poi[index]
		nav_point=Vector3(place.x,0,place.z)
		nav_title=place.name
		nav_look=Vector3(place.look[0],0,place.look[1])
	elif id>=100:
		nav_point=STOPS[id-100]
		nav_title=SERVICES[id-100]
		nav_look=facilities[id-100].position
	else:
		var best=1e8
		var station={}
		requested=id
		if id in book.FREE:standing_move=id
		if id in book.BENCH:bench_move=id
		for st in stations:
			if st.k==0:
				if id not in book.FREE or st.row<0 or st.type!=2:continue
			elif st.k==18:
				if id not in book.BENCH:continue
			elif st.k!=id:continue
			if pos.distance_to(st.at)<best:
				station=st
				best=pos.distance_to(st.at)
		if station.is_empty():return
		if id in book.BENCH and carried.is_empty():
			returning_to=station
			station=rack_center()
		route_to_station(station,id)
		return
	destination=id
	size=1.
	nav_point.y=0
	auto_walk=true
	target=nav_point
	build_route()
func nearest_work():
	return 102 if pos.x>0 else 103
func interact():
	if page!="" or state!="town" or paused:return
	if freight>=0:
		courier.handle()
		return
	if train>=0:
		cancel()
		return
	if desk>=0:
		return_weights()
		change_page("market")
		return
	auto_walk=false
	destination=-1
	if not hot_object.is_empty():
		pick_object(hot_object)
		return
	if not nearby.is_empty() and carried.is_empty():
		if nearby.k==0:
			take_pair(nearby)
			return
		if nearby.k==18:
			returning_to=nearby
			route_to_station(rack_center(),bench_move)
			return
	queued=true

var last_slip={}
func offer(id):
	return courier.info(self,id)
func dispatch(idx):
	if freight>=0 or idx not in ([2,3] if desk==2 else [0,1,4]):return
	return_weights()
	courier.start(self,idx)
	change_page("")
	sound("iron",-8.,1.24)
func restore_order(saved):
	if typeof(saved)!=TYPE_DICTIONARY or saved.get("idx",-1) not in [0,1,2,3,4]:return
	courier.start(self,saved.idx,saved)
func ship_nav():
	if freight>=0:courier.navigate()
func clear_cargo(persist=true):
	courier.finish()
	freight=-1
	drop_at=-1
	delivery_from=-1
	waybill={}
	if persist:save_run()
func arrivals(dt):
	receipt=maxf(receipt-dt,0.)
	for j in 4:
		var ring=depot_rings[j]
		var c=1.06+.051*sin(t*4.)
		ring.scale=Vector3(c,.31,c)
	if freight<0 or not courier.advance(dt):return
	last_slip=courier.slip()
	var movement_kind=0 if freight==4 else freight
	book.earn(movement_kind,last_slip.pay,not waybill.rent)
	clear_cargo(false)
	receipt=7.
	sound("bonus",-3.,1.12)
	advance_gym()
	save_run()

const TYPES=["路边小物","公园长椅","路灯信号灯","小镇汽车","连根拔树","整楼推举","热心陪练","健身房本馆"]
const NEEDS=[0,14,24,56,85,165,40,305]
const ELBOWS=[3,4,0,1,5,6,3,8]
var featured=[]
func store_item(o,kind,label,bounds=null,nodes=[]):
	var b=o.global_transform*o.get_aabb() if bounds==null else bounds
	var row={"item":o,"kind":kind,"label":label,"bounds":b,"nodes":nodes,"need":NEEDS[kind],"key":str(lifts.size())}
	lifts.append(row)
	return row
func index_town():
	spotlight=mesh(town,ring_mesh,Vector3.ZERO,Vector3.ONE,"!ffdf24")
	spotlight.hide()
	var city=town.get_child(0)
	var street=town.get_node("Harbour")
	for o in city.get_children()+street.get_children():
		if not o is MeshInstance3D:continue
		var n=str(o.name)
		if n.begins_with("Block") or n.begins_with("building"):
			store_item(o,5,district.tags.get(n,"住宅楼"))
			if n.begins_with("building"):add_body(o)
		elif n.begins_with("Tree") or n.begins_with("Pine"):store_item(o,4,"行道树")
		elif n.begins_with("Lamp") or n.begins_with("streetlight"):store_item(o,2,"路灯")
		elif n.begins_with("trafficlight"):store_item(o,2,"红绿灯")
		elif n.begins_with("Parked") or n.begins_with("car_"):store_item(o,3,"警车" if "police" in n else "救护车" if n=="ParkedAmb" else "小汽车")
		elif n.begins_with("Scooter"):store_item(o,1,"电动车")
		elif n.begins_with("BusStop"):store_item(o,2,"公交站亭")
		elif n.begins_with("Post"):store_item(o,2,"指路牌")
		elif n.begins_with("Kiosk"):store_item(o,1,"水果摊")
		elif n.begins_with("Table"):store_item(o,1,"乒乓球台")
		elif n.begins_with("bench"):store_item(o,1,"公园长椅")
		elif n.begins_with("firehydrant"):store_item(o,0,"消防栓")
		elif n.begins_with("bush"):store_item(o,0,"盆栽本人")
		elif n.begins_with("trash") or n.begins_with("dumpster"):store_item(o,0,"垃圾桶")
	for j in 4:
		var o=city.get_node(["WestShop","EastShop","EastJobs","WestJobs"][j])
		store_item(o,5,SERVICES[j],null,shop_signs[j])
	var shell=node(town)
	gym_nodes.append(city.get_node("GymCrown"))
	store_item(shell,7,"健身房本馆",AABB(Vector3(-13,0,-12),Vector3(26,13,24)),gym_nodes)
	for i in [3,4,5]:
		var row=store_item(things[i],i,["黄色出租车","老橡树","五星旅馆"][i-3])
		row.main=i
	for j in [2,3]:store_item(side[j][0],4,"街角橡树")
	var wardrobe=preload("res://neighbours.glb").instantiate()
	for o in wardrobe.get_children():
		var material=o.mesh.surface_get_material(0)
		material.vertex_color_use_as_albedo=true
		material.vertex_color_is_srgb=false
		neighbours[o.name]=o.mesh
	wardrobe.free()
	for i in 34:make_runner(i)
	traffic.setup(self)
	ghost.vertex_color_use_as_albedo=true
	ghost.vertex_color_is_srgb=false
	ghost.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ghost.albedo_color=Color(1.,1.,1.,.042)
	for row in lifts:
		if row.kind in [0,1,2,4]:soft_props.append(row)
	var count=[]
	for i in 8:count.append(lifts.filter(func(v):return v.kind==i).size())
	print("OBJECTS ",lifts.size()," ",count)
var neighbours={}
func lane_for_person(original,across):
	# Sidewalk is 6 m long, with personal space at either end.
	var span=Vector3(6.97,1.77,.92) if across else Vector3(.92,1.77,5.84)
	var normal=Vector3.BACK if across else Vector3.RIGHT
	var lateral=Vector3.RIGHT if across else Vector3.BACK
	for tangent in [0.,3.62,-3.62,7.9,-7.9]:
		for away in [0.,.88,-.88,1.91,-1.91,3.01,-3.01,4.1,-4.1,5.,-5.,6.3,-6.3]:
			var p=original+normal*away+lateral*tangent
			var path=AABB(p-Vector3(span.x*.5,0,span.z*.5),span)
			if absf(p.z+56.)<7.2 or absf(p.z+106.)<5.:continue
			var valid=true
			for pair in obs:
				if path.intersects(pair[1]):
					valid=false
					break
			for c in citizens:
				if absf(c[3].x-p.x)<span.x and absf(c[3].z-p.z)<span.z:valid=false
			if valid:return p
	return original
func make_runner(i):
	var root=node(town)
	var skin=str(i%8)
	var torso=node(root)
	var form=node(torso)
	mesh(form,neighbours["Body"+skin],Vector3.ZERO,Vector3.ONE)
	var limbs=[]
	for s in [-1,1]:
		var arm=mesh(form,neighbours["Arm"+skin],Vector3(.287*s,1.271,0),Vector3.ONE)
		arm.rotation.z=s*.061
		var leg=mesh(form,neighbours["Leg"+skin],Vector3(.121*s,.833,0),Vector3.ONE)
		limbs.append_array([arm,leg])
	form.scale=Vector3.ONE*(.926+(i%5)*.029)
	shadow(root,0,0,.888,.67,.071)
	var centres=[Vector2(6.02,-23),Vector2(12.,-30.72),Vector2(5.85,-39),Vector2(8.7,-77),Vector2(29,-26.7),Vector2(45,-69),Vector2(69,-67.9),Vector2(81,-67.8),Vector2(96,-98),Vector2(85,-114),Vector2(41,-118),Vector2(27,-134),Vector2(119,-32.),Vector2(69,-32.18),Vector2(111,21.84),Vector2(97,19.2),Vector2(31.,31.87)]
	var pair=centres[i/2]
	var start=Vector3((-1. if i%2==0 else 1.)*pair.x,.053,pair.y)
	start=lane_for_person(start,i>=8)
	root.position=start
	var row=store_item(root,6,["热心陪练","跑团领队","爬楼达人","晨跑搭子","骑行教练","长跑爱好者","热身搭子","扛铃教练"][i%8],AABB(start-Vector3(.28,0,.23),Vector3(.56,1.83,.46)))
	citizens.append([row,torso,limbs,start,i])
func city_tick(dt):
	chatter=null
	traffic.tick(dt)
	for data in citizens:
		var row=data[0]
		var i=data[4]
		if row==grab:continue
		var actor=row.item
		actor.visible=not (actor in cutaway or (train==22 and (pos.distance_to(actor.position)<6.5 or grab.kind==7))) and actor.position.distance_squared_to(pos)<9000.
		var phase=t*(.33+i%3*.035)+i*1.64
		var face=cos(phase)
		var across=i>=8
		var offset=(Vector3.RIGHT if across else Vector3.BACK)*sin(phase)*(3.07 if across else 2.44)
		actor.position=data[3]+offset
		if actor.visible:
			actor.position=traffic.separate(row,actor.position,clampf(.243*size,.25,1.39)+.324)
		row.bounds.position=actor.position-Vector3(.28,0,.23)
		if not actor.visible:continue
		var gap=actor.position.distance_to(pos)
		actor.rotation.y=atan2(actor.position.x-pos.x,actor.position.z-pos.z) if gap<4.4 else (PI if face>0 else 0.)+(.5*PI if across else 0.)
		var elev=.025*absf(sin(phase*16.))
		data[1].position.y=elev
		for j in 4:data[2][j].rotation.x=[1,-1,-1,1][j]*sin(phase*16.)*.47*absf(face)
		if gap<6.25 and train<0 and chatter==null:chatter=data
		if gap<4.4 and power>24:
			data[2][0].rotation.z=-2.5+.31*sin(t*9.)
			data[1].position.y+=absf(sin(t*5.))*.095
		else:data[2][0].rotation.z=-.061
func ground_gap(row):
	var b=contact_area(row)
	return Vector2(pos.x-clampf(pos.x,b.position.x,b.end.x),pos.z-clampf(pos.z,b.position.z,b.end.z)).length()
func contact_area(row):
	# For props whose crown extends over a roof, route to the trunk at ground level.
	if row.kind==4:
		var p=row.item.global_position
		return AABB(Vector3(p.x-.39,0,p.z-.39),Vector3(.78,4.,.78))
	if str(row.item.name).begins_with("Lamp") or str(row.item.name).begins_with("Post"):
		var p=row.item.global_position
		return AABB(Vector3(p.x-.272,0,p.z-.272),Vector3(.544,4.,.544))
	return row.bounds
func approach(row):
	var b=contact_area(row)
	var c=b.get_center()
	var best=1e10
	var out=Vector3.ZERO
	for offset in [0.,-.95,.95,-1.89,1.89,-3.5,3.5,-6.,6.]:
		if absf(offset)>maxf(b.size.x,b.size.z)*.5+1.5:continue
		for dir in [Vector3.FORWARD,Vector3.BACK,Vector3.RIGHT,Vector3.LEFT]:
			var q=c+dir*(absf(dir.dot(b.size))*.5+1.38)+Vector3(dir.z,0,-dir.x)*offset
			q.y=.51
			if q.x< -142 or q.x>147 or q.z>53 or q.z< -186 or nearest_desk(q)>=0:continue
			if absf(q.x)<13.72 and absf(q.z)<12.64:continue
			var rank=q.distance_to(pos)+absf(offset)*1.21
			if rank>=best:continue
			var grid=Vector3(roundf(q.x*2.)*.5,q.y,roundf(q.z*2.)*.5)
			var foot=Vector3(clampf(q.x,b.position.x,b.end.x),.51,clampf(q.z,b.position.z,b.end.z))
			var blocked=false
			for pair in obs:
				var shape=pair[1]
				if shape.position.y>2.08 or not pair[0].visible:continue
				if shape.grow(.462).has_point(grid) or shape.grow(.39).has_point(q) or (pair[0]!=row.item and shape.intersects_segment(q,foot)!=null):
					blocked=true
					break
			if not blocked:
				out=q
				best=rank
	return out
func find_nearest(which):
	var best=1e8
	var found={}
	for row in lifts:
		if row.kind!=which or row.has("main") or row.has("moving"):continue
		var dist=ground_gap(row)
		if dist<best and approach(row)!=Vector3.ZERO:
			found=row
			best=dist
	return found
func find_object():
	hot_object={}
	if traffic.recoil>0. or traffic.party>0.:return
	if train>=0 or freight>=0 or desk>=0 or auto_walk or (absf(pos.x)<13. and absf(pos.z)<12.03):return
	if stage==7 and (near_id==7 or collapse<2.6):return
	if not focus_stock.is_empty() and ground_gap(focus_stock)<(8. if focus_stock.kind==6 else 3.5):
		hot_object=focus_stock
		return
	if priority and near_id==stage:return
	var best=999.
	for row in lifts:
		if row.has("airborne") or not row.item.visible:continue
		if row.has("main") and stage<=row.main:continue
		if row.kind==7 and pos.z<0 and absf(pos.x)<3.4:continue
		var gap=ground_gap(row)
		if gap>maxf(2.52,minf(8.5,size*1.75)):continue
		var cost=gap
		var dir=pos.direction_to(row.bounds.get_center())
		cost+=.83*(1.-dir.dot(Vector3.FORWARD.rotated(Vector3.UP,yaw)))
		if row.kind==6:cost+=.41
		if cost<best:
			hot_object=row
			best=cost
	if near_id==stage and best>1.97:hot_object={}
func pick_object(row):
	if power<row.need:
		say(row.label+"拒绝挪窝  ·  还差 %d 力量"%(row.need-power))
		sound("plate",-9.,.68)
		return
	return_weights()
	grab=row
	focus_stock={}
	train=22
	action=0.
	hit=false
	combo=0
	third=true
	inspect=false
	cam_distance=0.
	var main=row.item
	var pivot_point=row.bounds.get_center()
	pivot_point.y=row.bounds.position.y
	joint=pivot_point
	if row.kind==4:
		sync_tree(power)
		joint.y+=row.bounds.size.y*(.238 if row.item.mesh==kit["Oak"] else .151)
	row.rest=main.global_transform
	row.extra=[]
	for o in row.nodes:row.extra.append(o.global_transform)
	if row.kind in [5,7]:
		size=book.HEIGHTS[book.tall]/1.86
		joint.y+=.011
	choose_lift_angle()
	if row.kind==6:
		for kid in main.get_children():
			if kid is MeshInstance3D:kid.hide()
	sound("whoosh")
	say(["小东西，大重量","本店今日无座","路灯也有腿举日","停车费暂停计时","连根带土，原装配重","楼上请扶稳","教练说他也想飞","终于把健身房带回家了"][row.kind],1.65)
func put_down():
	for o in cutaway:o.show()
	cutaway.clear()
	grab.item.global_transform=grab.rest
	for j in grab.nodes.size():
		if is_instance_valid(grab.nodes[j]):grab.nodes[j].global_transform=grab.extra[j]
	if grab.kind==6:
		for kid in grab.item.get_children():kid.show()
	third=view_mode!=0
	cam_distance=0.
	grab={}
func lift_tick(dt):
	action+=dt/((1.+.063*grab.kind)*(1.-speed_rank*.12)*effort_now.get("pace",1.))
	if action>.43 and not hit:
		hit=true
		total+=1
		var kind=grab.kind
		book.lifted[grab.key]=grab.label
		var bonus=0
		if kind==4:
			bonus=book.practice(active_move,false,effort_now.gain)
			last_gain_group=book.EX[active_move][1][0]
			last_gain_value=book.last_gain
			pulse=1.
		else:
			book.note(ELBOWS[kind],5.8)
			book.note(5,2.3)
		var old=power
		var end=55 if stage<3 else 360
		if power<end:power=mini(end,power+ceili([1,2,3,5,9,16,4,19][kind]*(1.+.2*power_rank))+bonus)
		advance_gym()
		while stage>=3 and stage<6 and power>=LIMIT[stage+1]:
			stage+=1
			relocate()
		popup="+%d"%(power-old) if power!=old else "举起！"
		popup_t=.59
		impact=.7
		sound("impact",-6.,.84)
		save_run()
	if action>=1.:
		action-=1.
		combo+=1
		hit=false
		if grab.kind==4:sync_tree(power)
func after_pose():
	spotlight.visible=not hot_object.is_empty() and state=="town" and train<0 and desk<0
	if spotlight.visible:
		var rc=contact_area(hot_object)
		var foot=rc.get_center()
		var radius=clampf(maxf(rc.size.x,rc.size.z)*.62,.59,2.65)
		if hot_object.kind in [5,7]:
			foot.x=clampf(pos.x,rc.position.x,rc.end.x)
			foot.z=clampf(pos.z,rc.position.z,rc.end.z)
			radius=.83
		spotlight.position=Vector3(foot.x,.156,foot.z)
		spotlight.scale=Vector3(radius,.4,radius)*(1.+.049*sin(6.*t))
	if train!=22:return
	var mid=(body.GloveL.global_position+body.GloveR.global_position)*.5
	if grab.kind!=4 and palm_press():mid=body.GloveR.global_position
	var v=mid+Vector3.UP*.084*size
	var theta=sin(action*TAU)*.026
	if grab.kind in [0,1,3]:theta+=yaw+(.5*PI if grab.bounds.size.z>grab.bounds.size.x else 0.)
	if grab.kind==6:theta+=yaw-grab.rest.basis.get_euler().y
	var tr=Transform3D(Basis(Vector3.UP,theta),v)*Transform3D(Basis.IDENTITY,-joint)
	if grab.kind==4:
		var axes=hero.global_basis.orthonormalized()
		tr=Transform3D((axes*log_basis(sin(action*PI))).scaled(Vector3.ONE*pine_scale()),mid+axes*log_offset()*pine_scale())*Transform3D(Basis.IDENTITY,-joint)
	grab.item.global_transform=tr*grab.rest
	for j in grab.nodes.size():grab.nodes[j].global_transform=tr*grab.extra[j]
	var look=lift_frame()
	cam.position=look[0]
	cam.look_at(look[1])
	cam.fov=56.+2.*impact
	hero.show()
	viewmodel.hide()
var lift_angle=0.
var cutaway=[]
func lift_frame():
	var span=grab.bounds.size
	if grab.kind==4:
		span*=pine_scale()
		var distance=maxf(3.47*size,span.y*(.81 if front else .94))
		var height=size*(2.43 if view_mode==2 else 1.56)+(.32 if view_mode==2 else .23)*span.x
		var center=pos+Vector3.UP*(size*1.175+.079*span.y)
		var lateral=Vector3.RIGHT.rotated(Vector3.UP,lift_angle)
		center+=lateral*span.y*(.158 if view_mode==2 else -.158)
		return [pos+Vector3(0,height,distance).rotated(Vector3.UP,lift_angle),center]
	var high=span.y+size*2.21
	var dist=maxf(high*1.43,maxf(span.x,span.z)*1.12+high*.79)
	var aim=pos+Vector3.UP*(high*.61 if grab.kind==7 else high*.51)
	var eye=pos+Vector3(0,high*.76 if view_mode==2 else 1.04*size,dist).rotated(Vector3.UP,lift_angle)
	return [eye,aim]
func choose_lift_angle():
	for obj in cutaway:obj.show()
	cutaway.clear()
	var best=10000.
	var result=0.
	var hide_list=[]
	for j in range(12):
		lift_angle=(PI+.065 if grab.kind==7 else (PI*.5 if grab.kind==1 else yaw+PI+.451))+j*PI/6.
		var cam_pt=lift_frame()
		var eye=cam_pt[0]
		var hit_list=[]
		var score=j*(2.5 if grab.kind==7 else .12)
		# Behind the outermost pavement is a low-detail skyline. A giant's
		# long camera boom may otherwise end inside one of these facades.
		if eye.x>149 or eye.x< -175 or eye.z< -188 or eye.z>54:
			score+=19. if eye.y<32. else 2.5
		var arm=Vector3(cos(lift_angle),0,-sin(lift_angle))*size*.698
		for row in lifts:
			if row.item==grab.item:continue
			var b=row.bounds.grow(.19)
			if b.has_point(pos+Vector3.UP*.37):continue
			if b.intersects_segment(eye,pos+Vector3.UP*size)!=null or b.intersects_segment(eye,cam_pt[1])!=null or b.intersects_segment(eye,cam_pt[1]+arm)!=null or b.intersects_segment(eye,cam_pt[1]-arm)!=null:
				hit_list.append(row)
				score+=9 if row.kind==7 else 3 if row.kind==5 else 1.75
		if score<best:
			result=lift_angle
			best=score
			hide_list=hit_list
		if best<.01:break
	lift_angle=result
	yaw=lift_angle+(.32 if view_mode==2 else PI-.12 if front else PI-.39)
	for row in hide_list:
		if row.kind==7:continue
		for obj in [row.item]+row.nodes:
			if obj.visible:
				obj.hide()
				cutaway.append(obj)

