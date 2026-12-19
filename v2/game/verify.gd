extends Node
var g
var mode="start"
var age=0.
var dest=""
var seen={}
var before=-1
var plan=""
var cycle=0
var target
var next_stop=0
var amt=0
var visits=0
var tracking=false
var walkdir=0.
var total_time=0.
var wait_for=0.
var path=[]
var test_count=0
var slot={}
var jumping=false
var returned=false
func mouse(button,press=true,point=Vector2(640,360)):
	var e=InputEventMouseButton.new()
	e.button_index=button
	e.pressed=press
	e.position=point
	e.global_position=point
	Input.parse_input_event(e)
func click(button,point=Vector2(640,360)):
	mouse(button,true,point)
	mouse(button,false,point)
func face(angle,vertical=-.15):
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(-angle_difference(g.yaw,angle)/.00255,(g.pitch-vertical)/.0024)
	Input.parse_input_event(e)
func check(ok,reason):
	if not ok:
		print("QA_FAIL ",reason," / ",mode," pos ",g.pos," near ",g.nearby.get("k",-1)," train ",g.train," state ",g.state," power ",g.power)
		get_tree().quit(2)
func guide():
	if plan in ["east","west"] and g.stage in [3,4]:
		for j in (2 if plan=="east" else 1):
			click(2)
			click(1,Vector2(462,405))
	click(2)
	click(1,Vector2(793,342))
func key(k,pressed=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=pressed
	Input.parse_input_event(e)
func tap(k):
	key(k)
	key(k,false)
func left(pressed=true):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=pressed
	Input.parse_input_event(e)
func shot(n):
	if seen.has(n):return
	seen[n]=true
	print("QA ",n," ",g.stage," ",g.pos," ",g.power," ",g.size," ",g.state," fps ",Engine.get_frames_per_second())
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dest+"/"+n+".png")
func next(m):
	mode=m
	age=0.
func _ready():
	var args=OS.get_cmdline_user_args()
	dest=args[1]
	plan=args[2]
	if g.stage>=3:
		print("RESUME ",g.stage," ",g.power)
		next("resume")
	elif g.lap>0:
		print("SAVED PERK ",g.power_rank," ",g.speed_rank)
		check((g.power_rank if plan=="east" else g.speed_rank)==1,"reward save")
		next("again")
func go(x,z):
	target=Vector3(x,0,z)
	next("go")
func sequence():
	if path.is_empty():
		next("finishclub")
		return
	var task=path.pop_front()
	if task is String:next(task)
	else:go(task[0],task[1])
func held(k):
	return g.train==k
func _process(delta):
	age+=minf(.066,delta)
	total_time+=minf(.066,delta)
	if age>20:
		check(false,"timeout")
		return
	match mode:
		"again":
			if age>.25 and not g.holding() and g.total==0:left()
			if g.total==3:
				print("REPLAY_CHECK ",g.power," ",g.workout_timer," ",g.pos)
				check(g.power==(15 if plan=="east" else 12),"power reward")
				check(g.workout_timer<1.54 if plan=="west" else g.workout_timer>1.6,"speed reward")
				left(false)
				next("reward_pass")
		"reward_pass":
			if age>.81:
				shot("37_again")
				print("PERK_PASS ",g.power," ",g.total)
				get_tree().quit()
		"start":
			if age>.29:
				shot("01_arrival")
				if plan=="weights":
					for j in 5:
						path.append([-2.862+(j-2)*.438,8.07])
						path.append("pick")
					path.append_array([[0.,8.2],[0.,11.38],"wall",[0.,3.58],[3.22,3.43],"interrupt"])
					sequence()
				elif plan=="survey":
					next("open")
				elif plan=="stride":
					path=[[-4.67,8.15],[-4.67,5.04],[-2.86,5.04],"reverse"]
					sequence()
				elif plan=="west":
					path=[[-6.91,8.17],"lift10",[-10.61,8.17],"lift2",[-9.09,8.18],[-9.09,3.65],[-10.58,3.55],"lift12",[-7.06,3.58],"lift13",[-8.26,3.68],[-8.26,-1.53],"lift0",[-5.42,-1.49],[.03,-1.46],[3.93,-1.4],"lift1",[6.4,-1.5],[8.26,-1.49],"lift0",[10.53,-1.78],[10.58,.319],"lift11",[10.58,3.42],[8.91,3.68],[.04,3.57],"unlock"]
					sequence()
				elif plan=="east":
					path=[[.05,8.17],[.05,3.5],[3.25,3.5],"single"]
					sequence()
				else:
					left()
					amt=g.power
					next("single")
		"reverse":
			if age<.07:face(PI,-.63)
			if age>.23:
				check(g.nearby.get("row",0)==-1 and g.nearby.kg==12,"lower shelf")
				shot("02_lower")
				left()
				next("single")
		"outdoor":
			check(g.near_id==g.stage,"reached outdoor station")
			next("walk")
		"pick":
			if age<.1:face(0.,-.463)
			if age>.37:
				var kg=[5,8,12,16,20][test_count]
				check(g.nearby.get("kg",-1)==kg and g.slot_marker.visible,"weight "+str(kg))
				slot=g.nearby
				shot("chosen_"+str(kg))
				amt=g.power
				left()
				next("vacant")
		"vacant":
			if age>.32 and age<.4:left(false)
			if age>.96:
				check(g.carried.get("id",-1)==slot.id and not slot.move.visible and g.power>amt,"selected load")
				shot("taken_"+str(slot.kg))
				click(2)
				next("rack")
		"rack":
			if age>.26:
				check(slot.move.visible and g.carried.is_empty(),"rack restored")
				print("WEIGHT_PASS ",slot.kg," ",slot.id," ",g.power)
				shot("returned_"+str(slot.kg))
				test_count+=1
				sequence()
		"wall":
			if not g.third:click(5)
			if age>.27 and not jumping:
				check(g.cam_blocked and g.cam.position.z<11.9,"camera collision")
				print("WALL_PASS ",g.cam.position)
				tap(KEY_SPACE)
				jumping=true
			if age>.54:
				check(g.jump_y>.3,"jump")
				click(4)
				sequence()
		"interrupt":
			if age<.08 and not g.holding():left()
			if age>.29 and age<.36 and not g.keydown(KEY_S):
				check(held(12),"press before interrupt")
				key(KEY_S)
			if age>.56:
				check(g.train<0 and g.walking,"walk cancels press")
				key(KEY_S,false)
				left(false)
				next("retry")
		"retry":
			if age<.11:key(KEY_E)
			if age>.65:
				check(held(12),"E resumes")
				print("CONTROLS_PASS ",g.pos," ",g.power)
				get_tree().quit()
		"open":
			click(2)
			next("menu")
		"menu":
			if age>.19:
				check(g.paused,"mouse pause")
				shot("02_menu")
				click(1,Vector2(440,270))
				next("curl")
		"curl":
			if age<.1 and not g.holding():left()
			if age>.36:
				check(held(0) and g.power>0,"grab")
				shot("03_curl")
				key(KEY_D)
				next("carry")
		"carry":
			if age>.64:
				key(KEY_D,false)
				check(g.pos.x>-.6 and held(0),"carry move")
				left(false)
				next("drop")
		"drop":
			if age>.9:
				check(not g.carried.is_empty(),"carrying on release")
				click(2)
				next("more")
		"more":
			if age>.22:
				check(g.carried.is_empty() and not g.paused,"drop")
				face(0.)
				path=[[2.85,8.09],"lift0",[6.97,8.09],"lift10",[10.68,8.09],"lift2",[9.32,8.09],[9.32,4.03],[6.93,3.33],"lift13",[3.28,3.4],"lift12",[-3.17,3.4],"lift11",[-5.35,3.43],[-5.35,-1.53],[-3.91,-1.5],"lift1",[-1.,-1.45],[.16,-6.2],"exit",[.1,-10.14],[.1,-12.99],"street",[1.73,-18.97],[1.73,-27.74],"turn",[1.67,-18.5],[.1,-10.22],[.1,-5.65],"inside"]
				sequence()
		"go":
			var off=target-g.pos
			off.y=0.
			if off.length()<maxf(.166,.112*pow(g.size,.73)):
				key(KEY_W,false)
				face(0.)
				next("settle")
			else:
				face(atan2(-off.x,-off.z))
				if not g.keydown(KEY_W):key(KEY_W)
		"settle":
			if age>.21:sequence()
		"exit":
			shot("14_exit")
			sequence()
		"street":
			check(g.pos.z< -12.65,"exit")
			shot("15_street")
			sequence()
		"turn":
			face(PI+.112,.068)
			next("outside")
		"outside":
			if age>.3:
				shot("16_facade")
				sequence()
		"inside":
			check(g.pos.z> -7. and g.pos.z<0,"re-enter")
			shot("17_return")
			print("CLUB_PASS ",g.power," ",g.total," ",g.pos)
			get_tree().quit()
		"single":
			if age<.1 and not g.holding():left()
			if age>.8 and not seen.has("starttrain"):shot("starttrain")
			if g.power>=56:
				left(false)
				print("SINGLE ",g.train," ",g.power," ",g.total)
				next("unlock")
		"unlock","resume":
			if age>1.:
				if plan=="stride":
					path=[[0.,5.],[0.,-6.3],[0.,-9.31],[0.,-13.48],[-1.52,-17.96],"outdoor"]
					sequence()
				else:
					guide()
					next("walk")
		"walk":
			if g.near_id==g.stage and not g.walking:
				before=g.stage
				print("STATION ",before," ",g.spot)
				if plan in ["east","west"] and g.stage in [3,4]:
					check(g.spot==(g.stage-3)*2+int(plan=="east"),"selected street")
				if g.third!=(g.stage in [3,4,5,6] and plan not in ["west","stride"]):click(5)
				left()
				next("work")
			elif age>.63 and not g.auto_walk and g.stage<7 and plan!="stride":guide()
		"work":
			if g.action>.34 and g.action<.62 and age>1.7:
				shot("2"+str(before)+"_work")
			if g.stage!=before:
				left(false)
				next("recover")
			if g.state!="town":
				if plan!="stride":left(false)
				next("orbit")
		"recover":
			if before==6 and age>1.47:shot("27_fall")
			if age>(3. if before==6 else .91):
				if plan=="stride":
					check(g.carried.is_empty(),"stow when switching to car")
					if before==6:next("walk")
					else:
						path=[[0.,[-35.91,-56.12,-97.0][before-3]],"outdoor"]
						sequence()
				elif plan=="east" and before==6 and not returned:
					check(g.size>21.8,"giant")
					print("GIANT ",g.pos," ",g.size)
					path=[[0.,-37.],[0.,-19.],[0.,-5.],"giantback",[0.,-20.],[0.,-39.],"giantout"]
					sequence()
				elif plan=="east" and before==3:
					print("RELOADING ",g.power)
					get_tree().reload_current_scene()
				else:
					guide()
					next("walk")
		"giantback":
			check(g.pos.z> -6. and g.size<1.51 and g.power==640,"fit")
			print("RETURN_PASS ",g.pos," ",g.size)
			shot("28_giant_back")
			sequence()
		"giantout":
			if age>.6:
				check(g.size>21.8,"return to giant")
				print("GIANT_PASS ",g.pos," ",g.size)
				returned=true
				guide()
				next("walk")
		"orbit":
			if g.state=="rise" and g.flight>1.3:shot("30_town")
			if g.state=="orbit" and g.flight>1.:
				if g.third:click(4)
				shot("31_earth")
				if plan!="stride":left()
				next("crack")
		"crack":
			if g.cracked==5 and g.impact<.1:shot("32_crack")
			if g.cracked==6 and g.holdoff:
				left(false)
				next("hold")
		"hold":
			if age>.57:
				left()
				next("smash")
		"smash":
			if g.charge==1.:
				left(false)
				next("end")
		"end":
			if g.state=="blast" and g.flight>1.32:shot("33_shards")
			if g.state=="fly" and g.flight>3.9:shot("34_fly")
			if g.state=="moon" and g.flash==0:
				shot("35_moon")
				key(KEY_W)
				tap(KEY_SPACE)
				next("victory")
		"victory":
			if age>.8:
				print("QA_PASS ",g.total," ",g.clock," ",g.pos)
				if plan in ["east","west"]:
					click(2)
					next("select")
				else:get_tree().quit()
		"select":
			if age>.25:
				shot("36_reward")
				click(1,Vector2(453 if plan=="east" else 811,331))
				next("restart")
		_:
			if mode.begins_with("lift"):
				var k=int(mode.substr(4))
				if age<.099 and not g.holding():left()
				if age>.1:
					check(held(k),"type "+str(k))
					if not seen.has(str(g.engaged.id)+"-log"):
						seen[str(g.engaged.id)+"-log"]=true
						print("EQUIPMENT ",k," ",g.engaged.id," ",g.engaged.kg," ",g.engaged.at)
				if age>.24 and g.action>.34 and g.action<.64:
					shot("fp"+str(k))
					if not g.third:click(5)
				if age>1.03 and g.action>.32 and g.action<.6:
					shot("tp"+str(k))
					check(g.hero.visible,"third")
					left(false)
					click(4)
					next("switch")
			elif mode=="switch":
				if age>.72:
					if not g.carried.is_empty():click(2)
					sequence()

