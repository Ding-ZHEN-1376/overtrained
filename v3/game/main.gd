extends "res://athlete.gd"
const UI=preload("res://hud.gd")
const NAMES=["哑铃弯举","杠铃深蹲","重拳沙袋","汽车推举","拔树弯举","整楼推举","击倒高塔","轰开地壳","击穿地球","一拳登月"]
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
var music
var samples={}
var holdoff=false
var collapse=-1.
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
static var test_started=false
static var test_started_once=false

func _ready():
	Engine.max_fps=120
	build()
	market_build()
	spawn()
	yaw=-.05
	pitch=-.331
	extras()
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
	music.play()
	marker=mesh(town,ring_mesh,Vector3.ZERO,Vector3.ONE,"!"+ACID)
	var args=OS.get_cmdline_user_args()
	no_save="--qa" in args
	if no_save:profile="user://qa3_"+args[2]+".cfg"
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
		test=load("res://verify.gd").new()
		test.g=self
		add_child(test)
	print("BREAKER_READY ",stage," ",state," ",pos," ",font.get_font_name())
func say(word,duration=2.):
	message=word
	message_t=duration
func sound(key,vol=-4.,tone=1.):
	if mute:return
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
	var record={"power":power,"lap":lap,"won":passed,"time":clock,"mute":mute,"reps":total,"best":high,"force":power_rank,"tempo":speed_rank,"club":gym_reps,"body":book.snapshot(),"opened":opened}
	for k in record:cfg.set_value("run",k,record[k])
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
	music.stream_paused=mute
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
	elif power>0:say("已恢复进度   /   "+(NAMES[stage] if stage>=3 else "自由训练"))

var mouse_grace=0.
func pause_game(v):
	destination=-1
	mouse_grace=.11
	paused=v
	presses.clear()
	auto_walk=false
	confirm=0
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
	if paused:
		reward=false
		save_run()

func reset_run():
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
		if mouse_grace<=0 and not paused and not reward and state in ["town","moon"] and not inspect:
			yaw-=e.relative.x*.00255
			pitch=clampf(pitch-e.relative.y*.0024,-1.19,1.19)
		return
	var key=-1
	if e is InputEventKey:
		if e.echo:return
		key=e.keycode if e.keycode!=0 else e.physical_keycode
	elif e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT:key=1
		if e.button_index==MOUSE_BUTTON_RIGHT:key=KEY_X
		if e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:key=KEY_V
		if e.button_index==MOUSE_BUTTON_MIDDLE:key=KEY_ESCAPE
		if e.pressed and key==1:
			if reward:
				var pick=ui.reward_at(e.position)
				if pick<0:return
				key=[KEY_1,KEY_2,KEY_ESCAPE,KEY_ENTER][pick]
			elif paused:
				var id=ui.button_at(e.position)
				if id<0:return
				if id==13:
					save_run()
					if not save_fail:get_tree().quit()
					return
				if id>=8:
					if id==8:change_page("body")
					elif id==9:change_page("guide")
					else:travel([100,101,nearest_work()][id-10])
					return
				key=[KEY_ENTER,KEY_V,KEY_Q,KEY_G,KEY_TAB,KEY_M,KEY_R,KEY_F11][id]
				if id in [1,2,3,4]:pause_game(false)
				if id==7:
					toggle_fullscreen()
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
	if key==KEY_ESCAPE:
		pause_game(not paused)
		return
	if key==KEY_M:
		mute=not mute
		music.stream_paused=mute
		save_run()
		return
	if paused:
		if key==KEY_ENTER:pause_game(false)
		elif key==KEY_R:
			if passed:
				pause_game(false)
				reward=true
			elif confirm>0:reset_run()
			else:confirm=3.
		return
	if key in [1,KEY_E] and state=="town":
		interact()
		return
	if state=="town" and key in [KEY_B,KEY_T]:
		change_page("body" if key==KEY_B else "guide")
		return
	if key==KEY_X:
		if freight>=0:
			freight=-1
			drop_at=-1
			say("货物已放回，没有扣款",1.)
			return
		if not carried.is_empty():
			cancel()
			return_weights()
			holdoff=true
			say("哑铃已归架",.9)
		elif passed:reward=true
		else:pause_game(true)
		return
	if key==KEY_V:
		third=not third
		inspect=false
		cam_distance=0.
	if key==KEY_H:hud_on=not hud_on
	if key==KEY_Q and state in ["town","moon"]:
		inspect=not inspect
		third=true
		cam_distance=0.
	if key==KEY_R and state=="moon":reward=true
	if key==KEY_TAB and state=="town" and stage in [3,4] and train<0:
		var first=(stage-3)*2
		alt=first if alt<0 else (first+1 if alt==first else -1)
		auto_walk=false
		choose()
		say("主街   /   标准训练" if alt<0 else ("西侧街区" if alt%2==0 else "东侧街区")+"   /   力量 ×1.5")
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
		var goal=[Vector3(-7.24,0,-22.14),Vector3(11,1.6,-42),Vector3(-26,0,-55)][i-3]
		var offset=goal-o.position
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
	marker.position=Vector3(target.x,.24 if stage<3 else .17,target.z)
	marker.scale=Vector3.ONE*[1.38,1.96,1.9,3.1,3.4,8.,16.,10.][stage]*(1.+.04*sin(4*t))
	marker.scale.y=.8
	marker.visible=destination<0 and freight<0 and stage>=3 and (stage!=7 or collapse>2.5) and train<0

func measure(dt):
	var a=mini(stage,6)
	var u=clampf(float(power-LIMIT[a])/(LIMIT[a+1]-LIMIT[a]),0.,1.)
	var ht=lerpf(HEIGHT[a],HEIGHT[a+1],u)
	var street=smoothstep(12.8,22.+maxf(0.,ht-6.)*.412,maxf(absf(pos.x),absf(pos.z)))
	if absf(pos.x)<13. and absf(pos.z)<12.:street=0.
	if stage<3 or freight>=0:street=0.
	var indoor=1.86+minf(1.,power/100.)*.807
	var fit=lerpf(indoor,ht,street)/1.86
	size=minf(fit+.22,lerpf(size,fit,minf(dt*8,1.)))
	bulk=lerpf(bulk,.26*(1.-exp(-.034*power))+.81*sqrt(power/640.),minf(dt*6,1.))

func can_step_over(b):
	# The giant can stride over curbside cars and low street furniture.
	return size>5.5 and b.end.y<minf(.46*size,3.1)
func move_player(dt):
	var axis=Vector3(int(keydown(KEY_D))-int(keydown(KEY_A)),0,int(keydown(KEY_S))-int(keydown(KEY_W)))
	if axis.length()>0:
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
			pitch=-.512 if nearby.get("k",-1)==0 and desk<0 else (-.18 if desk<0 else .08)
			if desk<0:say("已到达   /   "+nav_title,1.14)
		elif destination<0 and ((near_id==stage and (alt<0 or spot==alt)) or (stage==7 and pos.distance_to(target)<35)):
			auto_walk=false
		else:
			dir=pos.direction_to(goal)
			var sight=pos.direction_to(target)
			if destination>=0:sight=dir
			yaw=lerp_angle(yaw,atan2(-sight.x,-sight.z),minf(1.,dt*9.))
			pitch=lerpf(pitch,-.18,minf(1.,dt*6))
			auto_tip+=dt
			if auto_tip>20.:
				auto_walk=false
				destination=-1
				say("前方受阻，移动后可重新引路")
	walking=dir.length_squared()>.01
	var sprint=keydown(KEY_SHIFT)
	var rate=(7.56 if sprint else (3.79 if pos.z> -12. else 5.))*pow(size,.73)
	if freight>=0:rate*=.78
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
	var radius_p=minf(.234*size*(1.+bulk*.32),6.5)
	var travel=dir*dt*rate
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
				if box3.position.y>pos.y+1.82*size or can_step_over(box3):continue
				var n=Vector3(clampf(pos.x,box3.position.x,box3.end.x),0,clampf(pos.z,box3.position.z,box3.end.z))
				var delta=Vector3(pos.x,0,pos.z)-n
				if delta.length_squared()<.000001:
					var distances=[pos.x-box3.position.x,box3.end.x-pos.x,pos.z-box3.position.z,box3.end.z-pos.z]
					var index=distances.find(distances.min())
					pos+=[Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK][index]*(distances[index]+radius_p)
				elif delta.length_squared()<radius_p*radius_p:
					pos+=delta.normalized()*(radius_p-delta.length())
			pos.x=clampf(pos.x,-132,132)
			pos.z=clampf(pos.z,-195,78)
		else:
			pos.x=clampf(pos.x,-78,78)
			pos.z=clampf(pos.z,-78,78)

func cancel():
	if not engaged.is_empty():
		var k=engaged.k
		if k!=0:
			engaged.move.transform=engaged.rest
			if k in [11,12,13]:update_machine(engaged,0)
			if k in [11,12,13]:
				pos=engaged.at+Vector3(0,0,1.142)
		engaged={}
	train=-1
	active_move=-1
	auto_rep=false
	active_side=-1
	action=0.
	hit=false
	combo=0

func workout(dt):
	var start=queued
	queued=false
	if freight>=0:return
	if train>=0 and WORK.has(train):
		club_rep(dt)
		return
	if train<0 and start and state=="town" and near_id!=stage and (not nearby.is_empty() or not carried.is_empty()):
		if book.energy<book.cost():
			say("体力不足   /   右键菜单可前往食堂")
			return
		var selected=nearby if not nearby.is_empty() else carried
		if selected.k!=0 and (jump_y>0 or walking):
			say("停下后点击开始训练",.85)
			return
		begin_club(selected)
		club_rep(dt)
		return
	if train<0 and start and jump_y==0:
		if near_id<0:
			if message_t<=0:say("走近任意器械" if stage<3 else "靠近训练目标",1.)
			return
		if near_id>stage:
			say("力量达到 %d 后解锁"%LIMIT[near_id],.7)
			return
		if near_id<stage and (stage>=3 or power>=LIMIT[stage+1]-1):
			say("换个挑战   /   "+NAMES[stage],.8)
			return
		return_weights()
		train=near_id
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
	action+=dt/(PERIOD[train]*(1.-.12*speed_rank if train<7 else 1.))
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
			sound("whoosh",-10.,randf_range(.87,1.14))

func strike():
	impact=1.
	shake=.026 if train<3 else .061
	if train==7:
		flash=.84
		burst(Vector3(pos.x,3,pos.z-11),15.,42,true)
		sound("break")
		return
	total+=1
	var gain=gain_for(train)+book.practice(train,false)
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
		if i==0 and u>.9:o.hide()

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
		cam.position=pos+Vector3(29,87+flight*flight*112,49)
		cam.look_at(pos+Vector3(0,23+flight*flight*63,-12))
		hero.visible=true
		viewmodel.hide()
		hero.position.y=flight*flight*93
		cam.fov=78
		if flight>1.82:
			orbit_mode()
			state="orbit"
			holdoff=false
			flight=0.
			flash=1.
			sound("rush",-15.)
			say("越过大气层   /   击穿地球")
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
	if state in ["town","moon"]:
		if state=="town":
			measure(dt)
			if collapse>=0 and collapse<4.1:
				collapse+=dt
				fall()
		else:globe.rotation.y+=dt*.12
		move_player(dt)
		if state=="town":
			var at_mat=train in [1,10]
			footprint.position=Vector3(pos.x,.243 if at_mat else (.167 if absf(pos.z)<12. and absf(pos.x)<13 else .08),pos.z)
			footprint.scale=Vector3(1.16*size,1.,.761*size)
			footprint.visible=jump_y<.61
			doors_update(pos,dt)
			scan(pos,not engaged.is_empty() or freight>=0)
			arrivals(dt)
			choose()
			workout(dt)
		camera(dt)
	else:cosmos(dt)
	animate()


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
		var p=[Vector3(-9.417,0,-40.84),Vector3(9.417,0,-21.61),Vector3(-12.6,1.6,-47.),Vector3(12.6,1.6,-47.)][i]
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
	nav.region=Rect2i(-133*res,-196*res,267*res,276*res)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	var pad=minf(.24*size*(1.+bulk*.32),6.6)+.21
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
	sound("iron",-9.,.87)

func begin_club(st):
	if carried.get("id",-1)!=st.id:return_weights()
	engaged=st
	train=st.k
	active_move=routine(st)
	auto_rep=true
	auto_walk=false
	inspect=false
	action=.026
	hit=false
	workout_timer=0.
	cam_distance=0.
	if train==0:
		carried=st
		carried.move.hide()
		for child in props[0].get_children():
			child.mesh=hardware["Dumb"+str(st.type)]
		sound("iron",-11.,1.24)
	else:
		yaw=0.
		pitch=-.18
		var offset={1:.116,2:1.68,10:.454,11:0.,12:0.,13:0.,17:0.}[train]
		pos=st.at+Vector3(0,0,offset)
		sound("whoosh",-8.,.96)
	say(book.EX[active_move][3],1.23)

func club_rep(dt):
	workout_timer+=dt
	var k=train
	var period={0:.642,1:.941,2:.374,10:.891,11:.771,12:.746,13:.784,17:.815}[k]*(1.-speed_rank*.12)
	if k==0:period+=engaged.kg*.004
	if k==2:pos.z=engaged.at.z+.32+size*1.065
	if k!=0:yaw=lerp_angle(yaw,0.,minf(1.,dt*22))
	action+=dt/period
	if action>=.427 and not hit:
		hit=true
		total+=1
		gym_reps+=1
		var extra=book.practice(active_move,true,1.+engaged.kg*.007 if k==0 else 1.)
		pulse=1.
		impact=.92
		shake=.016 if k!=2 else .034
		var gain=2
		if k==0:gain=[2,2,2,2,3][engaged.type]
		elif k in [1,10] and engaged.kg>=100:gain=3
		var prev=power
		if power<100:power=mini(100,power+ceili(gain*(1.+power_rank*.2))+extra)
		popup="+%d"%(power-prev) if power>prev else "+1 次"
		popup_t=.48
		if k==2:
			sound("impact",-3.,randf_range(.82,1.12))
			burst(engaged.at+Vector3(0,1.53,.362),.36,13)
		else:
			sound("effort",-7.,randf_range(.94,1.04))
			if k==0:sound("iron",-14.,1.2)
		advance_gym()
		save_run()
	if action>=1.:
		if k!=2:sound("plate",-7.,randf_range(.86,1.04))
		if not auto_rep or book.energy<book.cost():
			cancel()
			return_weights()
			say("体力用完   /   右键菜单 前往食堂",2.2)
		else:
			combo+=1
			action=fmod(action,1.)
			hit=false
			sound("whoosh",-11.,1.25 if k==2 else .95)

var destination=-1
var nav_point=Vector3.ZERO
var nav_look=Vector3.ZERO
var nav_title=""
var baseline=false
var fresh=Plan.new()
var notice=""
var drag=false
var opened=false
var last_click=0.
var delivery_from=-1
var receipt=0.
var auto_tip=0.
func change_page(next):
	if train>=0 and WORK.has(train):cancel()
	if next!="":
		auto_walk=false
		destination=-1
		inspect=false
		walking=false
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
		turntable=.26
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
	if not drag:turntable+=dt*(.28 if page=="body" else .13)
	hero.visible=true
	viewmodel.hide()
	hero.position=Vector3(0,studio_y,0)
	hero.rotation=Vector3(0,turntable,0)
	hero.scale=Vector3.ONE
	cam.fov=36
	cam.near=.042
	cam.position=Vector3(-1.08,studio_y+1.099,-4.11)
	if bulk>.55:
		cam.position+=Vector3(-.17,.046,-.63)*bulk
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
		if drag:turntable+=e.relative.x*.014
		return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode in [KEY_ESCAPE,KEY_B,KEY_ENTER,KEY_SPACE,KEY_TAB]:change_page("")
		return
	if not e is InputEventMouseButton:return
	if not e.pressed:
		drag=false
		return
	var p=e.position
	if e.button_index in [2,3] or (p.x>1157 and p.y<106):
		change_page("")
		return
	if e.button_index!=1:return
	if page in ["body","intro"]:
		if page=="intro":
			change_page("")
		elif p.x<504:
			if p.y>605:
				if p.x<253:turntable+=PI
				else:baseline=not baseline
			else:drag=true
		elif p.y>608:
			if p.x<850:travel(book.recommend())
			else:change_page("")
		else:
			var idx=ui.body_row(p)
			if idx>=0:travel(book.for_group(idx))
		return
	if page=="guide":
		var idx=ui.guide_pick(p)
		if idx>=0:travel(idx)
		return
	if page=="market":
		var idx=ui.offer_pick(p)
		if idx<0:return
		if desk>=2:
			var row=book.JOBS[idx]
			if power<row[1]:
				notice="需要 %d 力量，先接轻一点的货吧"%row[1]
				return
			delivery_from=desk
			drop_at=5-desk
			freight=idx
			return_weights()
			yaw=PI/2 if drop_at==3 else -PI/2
			pitch=-.146
			change_page("")
			sound("iron",-4.,.83)
			say("已抱起"+row[0]+"    /    送到"+SERVICES[drop_at],1.6)
		else:
			var id=idx+4*desk
			notice=book.buy(id)
			if notice!="":return
			advance_gym()
			save_run()
			sound("bonus",-7.,1.25)
			if id<4:
				change_page("")
				say("吃完"+book.MENU[id][0]+"   /   体力 %d"%book.energy)
			else:notice="已购买 "+book.MENU[id][0]+"   ·   训练时自动生效"
func travel(id):
	if freight>=0:
		say("先送到"+SERVICES[drop_at]+"，或右键放回")
		return
	if train>=0:cancel()
	return_weights()
	change_page("")
	if id==199:
		auto_tip=0.
		choose()
		if stage>=3:
			auto_walk=true
			build_route()
			return
		id=book.recommend() if book.energy>=book.cost() else 100
	if id>=100:
		nav_point=STOPS[id-100]
		nav_title=SERVICES[id-100]
		nav_look=facilities[id-100].position
	else:
		var best=1e8
		for st in stations:
			if routine(st)!=id:continue
			if st.k==0 and (st.row<0 or st.type!=2):continue
			if pos.distance_to(st.at)<best:
				nav_look=st.at
				nav_point=st.at+Vector3(0,0,1.43)
				nav_title=book.EX[id][0]
				best=pos.distance_to(st.at)
	destination=id
	nav_point.y=0
	auto_walk=true
	target=nav_point
	build_route()
	auto_tip=0.
func nearest_work():
	return 102 if pos.x>=0 else 103
func interact():
	if page!="" or state!="town" or paused:return
	if freight>=0:
		say("走向"+SERVICES[drop_at]+"光圈，自动交货",1.1)
		return
	if train>=0:
		cancel()
		return
	if desk>=0:
		change_page("market")
		return
	auto_walk=false
	destination=-1
	queued=true
func arrivals(dt):
	receipt=maxf(receipt-dt,0.)
	for j in 4:
		var ring=depot_rings[j]
		var c=(1.06+.051*sin(t*4.)) if j!=drop_at else 1.58+.08*sin(t*5)
		ring.scale=Vector3(c,.31,c)
	if freight>=0 and desk==drop_at:
		var wage=book.earn(freight)
		freight=-1
		drop_at=-1
		receipt=2.7
		sound("bonus",-3.,1.12)
		say("交货成功   /   赚到 ¥%d"%wage,2.4)
		advance_gym()
		save_run()
func advance_gym():
	while stage<3 and power>=LIMIT[stage+1]:
		if stage==2 and (book.jobs==0 or book.meals==0):break
		stage+=1
		sound("bonus",-7.)
		flash=.167
		if stage==3:
			say("解锁街头训练    /    出门举汽车",2.)
func entry_goal():
	if freight>=0:return 100+drop_at
	if power>=56 and not book.jobs:return nearest_work()
	if book.energy<book.cost() or (power>=56 and not book.meals):return 100
	if book.meals>0 and book.jobs==0:return nearest_work()
	if book.jobs>0 and book.purchases==0 and book.money>=26:return 101
	return -1

