extends Node
var g
var mode="start"
var age=0.
var seen={}
var before=-1
var dest=""
var series=false
var east=false
var fp_only=false
func guide():
	if (series or east) and g.stage in [3,4] and g.alt<0:
		tap(KEY_TAB)
		if east:tap(KEY_TAB)
	tap(KEY_G)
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
	dest=OS.get_cmdline_user_args()[1]
	series="--series" in OS.get_cmdline_user_args()
	east="--east" in OS.get_cmdline_user_args()
	fp_only="--fps" in OS.get_cmdline_user_args()
	if east and g.stage>0:
		print("RESUMED_FROM_DISK ",g.stage," ",g.power)
		next("resuming")
	if series:
		print("SERIES ",g.lap," ",g.power_rank," ",g.speed_rank," ",g.power)
		if g.speed_rank>=1 and g.power_rank>=1:
			print("REWARD_PASS")
			series=false
func _process(delta):
	age+=minf(.066,delta)
	if age>16:
		print("QA_FAIL ",mode," ",g.pos," ",g.near_id," ",g.stage," ",g.power," ",g.train," ",g.state)
		get_tree().quit(2)
		return
	match mode:
		"resuming":
			if age>.45:
				guide()
				next("walk")
		"start":
			if age>.18:
				shot("01_gym")
				tap(KEY_ESCAPE)
				next("pause")
		"pause":
			if age>.19:
				shot("02_pause")
				tap(KEY_ESCAPE)
				tap(KEY_V)
				key(KEY_S)
				next("wall")
		"wall":
			if age>.89:
				shot("03_wall")
				print("WALL ",g.cam_blocked," ",g.fp," ",g.cam.position)
				key(KEY_S,false)
				tap(KEY_V)
				tap(KEY_G)
				next("walk")
		"walk":
			if g.stage==3 and g.pos.z< -4.:shot("09_exit")
			if g.near_id==g.stage and not g.walking:
				print("STATION ",g.stage," ",g.spot," ",g.pos)
				before=g.stage
				if g.third and g.stage in [2,3,6]:tap(KEY_V)
				elif not fp_only and not g.third and g.stage in [1,4,5]:tap(KEY_V)
				if before==0:key(KEY_E)
				else:left()
				next("work")
			elif not g.auto_walk and age>.25 and g.stage<7:tap(KEY_G)
		"work":
			if g.action>.42 and g.action<.62 and age>.17:
				shot("1"+str(before)+"_work")
				if g.active_side>=0:shot("side"+str(g.active_side))
			if not fp_only and g.action>.71 and g.action<.79 and before==1:tap(KEY_SPACE)
			if not fp_only and age>1.21 and before in [0,3,6] and not g.third:tap(KEY_V)
			if age>1.86 and before in [0,3,4,5,6]:
				if g.action>.33 and g.action<.59:shot("2"+str(before)+"_wide")
			if g.stage!=before:
				print("DONE ",before," reps ",g.total," in ",age," seconds")
				left(false)
				key(KEY_E,false)
				next("recover")
			if g.state!="town":
				left(false)
				next("orbit")
		"recover":
			if before==6 and age>1.49:shot("27_fall")
			if age>(3. if before==6 else .91):
				if east and before==3:
					print("RELOAD_AT ",g.stage," ",g.power)
					get_tree().reload_current_scene()
					return
				if before==2:
					tap(KEY_Q)
					next("pose")
				else:
					guide()
					next("walk")
		"pose":
			if age>.71:
				shot("08_pose")
				if g.fp or not g.hero.visible:
					print("QA_FAIL front view")
					get_tree().quit(3)
				tap(KEY_V)
				guide()
				next("walk")
		"orbit":
			if g.state=="rise" and g.flight>1.3:shot("30_town")
			if g.state=="orbit" and g.flight>1.:
				if g.third:tap(KEY_V)
				shot("31_earth")
				left()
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
				if series:
					key(KEY_W,false)
					tap(KEY_R)
					next("select")
				else:get_tree().quit()
		"select":
			if age>.25:
				shot("36_reward")
				tap(KEY_1 if g.power_rank==0 else KEY_2)
				next("restart")
