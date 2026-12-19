extends Node
var g
var plan
var dest
var failed=false
var visits=0
var checkpoint=""
func _ready():
	var args=OS.get_cmdline_user_args()
	dest=args[1]
	plan=args[2]
	begin.call_deferred()
func key(k,down=true):
	var e=InputEventKey.new()
	e.keycode=k
	e.pressed=down
	Input.parse_input_event(e)
func mouse(btn,down,p):
	var e=InputEventMouseButton.new()
	e.button_index=btn
	e.pressed=down
	e.position=p
	e.global_position=p
	Input.parse_input_event(e)
func click(btn=1,x=640,y=360):
	mouse(btn,true,Vector2(x,y))
	mouse(btn,false,Vector2(x,y))
func tap(k):
	key(k)
	key(k,false)
func wait(n=3):
	for i in n:await get_tree().process_frame
func check(ok,info):
	if not ok and not failed:
		failed=true
		print("QA_FAIL ",info," pos ",g.pos," page ",g.page," desk ",g.desk," stage ",g.stage," near ",g.nearby.get("k",-1)," train ",g.train," power ",g.power," next ",g.nav_point," route ",g.route.slice(0,3))
		get_tree().quit(2)
func shot(name):
	print("FRAME ",name,"  ",g.pos,"  P",g.power,"  E",g.book.energy,"  $",g.book.money,"  kg",snappedf(g.book.mass(),.1),"  fat",snappedf(g.book.fat,.1),"  ",g.page)
	if DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var err=get_viewport().get_texture().get_image().save_png(dest+"/"+name+".png")
	check(err==OK,"screenshot")
func room(id):
	if g.page!="":
		click(2)
		await wait()
	click(3)
	await wait()
	check(g.paused,"pause menu")
	if visits==0:await shot("07_menu")
	visits+=1
	click(1,898,211+70*id)
	await wait()
func nav(id):
	await room(id)
	await arrived()
	check(g.desk==id-2 or (id==4 and g.desk>=2),"desk "+str(id))
func arrived():
	for i in 669:
		if not g.auto_walk:break
		await wait(1)
	await wait(6)
	check(not g.auto_walk and g.auto_tip<20.,"route")
func guide(k):
	await room(1)
	var idx=g.book.ROUTINES.find(k)
	check(g.page=="guide","guide page")
	if plan=="circuit" and k==0:await shot("guide")
	click(1,170+idx%2*293,213+(idx/2)*69)
	await wait()
	await arrived()
	check(not g.nearby.is_empty() and g.routine(g.nearby)==k,"arrive "+str(k))
func order(i):
	var cost=g.book.MENU[i][3]
	var m=g.book.money
	click(1)
	await wait()
	check(g.page=="market","menu")
	await shot("menu_"+str(i)+"_"+str(visits))
	click(1,211+(i%4)*(272 if i<4 else 362),464)
	await wait()
	check(g.book.money==m-cost,"paid "+str(i))
	if i>=4:
		check(g.book.effects[i]>0,"buff")
		click(2)
		await wait()
func deliver(j,show=false):
	var coins=g.book.money
	var count=g.book.jobs
	click(1)
	await wait()
	check(g.page=="market","job menu")
	if show:
		await shot("12_offers")
		click(1,1024,460)
		await wait()
		check(g.freight<0 and g.page=="market","locked job")
	click(1,240+j*362,460)
	await wait(8)
	check(g.freight==j,"carry")
	if show:await shot("13_cargo")
	key(KEY_W)
	for i in 285:
		if i==39 and show:
			click(5)
			await wait(8)
			await shot("14_walk")
			click(4)
		if g.freight<0:break
		await wait(1)
	key(KEY_W,false)
	await wait(5)
	check(g.book.jobs==count+1 and g.book.money==coins+g.book.JOBS[j][2],"paid shipment")
	if show:await shot("15_wages")
	print("DELIVERY ",j," paid ",g.book.JOBS[j][2]," at ",g.pos)
func grind():
	click(1)
	await wait()
	check(g.train>=0,"exercise start")
	for i in 540:
		if g.train<0:break
		await wait(1)
	check(g.book.energy<g.book.cost(),"ran to rest")
func begin():
	await wait(12)
	if plan=="east" and g.lap>0:
		check(g.power_rank==1 and g.book.energy==72 and g.book.fat==59. and g.book.jobs==0,"reward reset")
		print("PERK_PASS")
		get_tree().quit()
		return
	if plan=="east" and g.power>0:
		check(g.book.money==52 and g.book.energy==100 and g.book.jobs==2 and g.book.meals==1 and g.book.effects[6]==8 and g.book.levels[3]>0,"persistent")
		print("RESTORE_PASS ",g.book.snapshot())
		await campaign()
		return
	check(g.page=="intro" and g.book.levels.size()==20,"new save")
	await shot("00_welcome")
	click(1,840,603)
	await wait(6)
	await shot("01_arrival")
	if plan=="walk":
		await explore()
		return
	if plan=="circuit":
		await circuit()
		return
	check(g.nearby.k==0,"start near")
	click()
	await wait(11)
	await shot("02_train")
	click(5)
	await wait(19)
	await shot("03_third")
	click(4)
	await wait(180)
	check(g.train<0 and g.total==9 and g.book.energy==0 and g.book.fat<45 and g.book.levels[3]>0 and g.book.levels[7]==0,"fat loss selective")
	print("TRAIN_PASS ",g.total,"  ",g.book.levels)
	await shot("04_rest")
	tap(KEY_B)
	await wait()
	await shot("05_profile")
	click(1,226,657)
	await wait()
	await shot("06_back")
	click(2)
	await wait()
	await nav(2)
	await shot("08_diner")
	await order(3)
	check(g.book.energy==100 and g.book.meals==1,"eat")
	await nav(4)
	await shot("11_depot")
	await deliver(1,true)
	await deliver(0)
	await nav(3)
	await shot("16_store")
	await order(6)
	check(g.book.money==52,"wallet")
	if plan=="east":
		get_tree().reload_current_scene()
	else:
		await guide(12)
		await grind()
		await shot("17_growth")
		tap(KEY_B)
		await wait()
		await shot("18_body")
		var previous=g.book.levels.duplicate()
		click(1,344,651)
		await wait()
		check(g.baseline and g.book.levels==previous,"compare")
		await shot("18_before")
		click(1,344,651)
		await wait()
		check(not g.baseline and g.book.levels==previous,"compare end")
		print("LOOP_PASS ",g.book.snapshot())
		get_tree().quit()
func circuit():
	# Each new move is chosen from the same atlas players use.
	for k in g.book.ROUTINES:
		if g.book.energy<g.book.cost()*3:
			await nav(2)
			await order(0)
		await guide(k)
		await shot("station"+str(k))
		var before=g.total
		click()
		await wait(4)
		check(g.active_move==k,"routine "+str(k))
		for i in 35:
			if g.action>.365:break
			await wait(1)
		await shot("fp"+str(k))
		click(5)
		await wait(3)
		check(g.third,"toggle")
		await shot("tp"+str(k))
		click(4)
		if k==0:
			key(KEY_D)
			await wait(7)
			key(KEY_D,false)
			check(g.pos.x>-2.5 and g.train==0,"moving carry")
		if k==12:
			key(KEY_S)
			await wait(5)
			key(KEY_S,false)
		else:click()
		await wait(5)
		check(g.total>before and g.train<0,"stop "+str(k))
		print("MOVE_PASS ",k," ",g.book.levels)
	for i in 20:check(g.book.levels[i]>0,"group "+str(i))
	await room(0)
	await shot("all_groups")
	click(1,652,207)
	await wait()
	await arrived()
	check(g.nearby.get("routine",-1)==14,"body route side shoulder")
	print("CIRCUIT_PASS ",g.book.levels)
	get_tree().quit()
func campaign():
	await nav(3)
	await order(4)
	await guide(10)
	await grind()
	print("RETRAIN ",g.power," muscle ",g.book.levels[17])
	check(g.power>=56,"street gate")
	await nav(4)
	await deliver(2)
	await nav(2)
	await order(1)
	await nav(3)
	await order(5)
	await guide(1)
	await grind()
	await room(0)
	await shot("19_built")
	click(1,208,642)
	await wait(3)
	await shot("20_back")
	click(2)
	await wait(6)
	await street()
func street():
	for k in range(3,8):
		print("GO ",k," ",g.pos," ",g.power)
		click(3)
		await wait()
		click(1,591,322)
		await wait()
		await arrived()
		check(g.near_id==k,"street nav "+str(k))
		if k<=6 and not g.third:click(5)
		await wait(4)
		click()
		await wait(4)
		check(g.train==k,"street action")
		await wait(36 if k<6 else 24)
		await shot("street"+str(k))
		for i in 640:
			if g.stage>k or g.state!="town":break
			await wait(1)
		if k==6:
			await wait(47)
			await shot("collapse")
			await wait(50)
		if k<7:await wait(26)
	await wait(72)
	check(g.state=="orbit","flight")
	if g.third:click(4)
	mouse(1,true,Vector2(640,360))
	for i in 260:
		if g.cracked==6 and g.holdoff:break
		await wait(1)
	mouse(1,false,Vector2(640,360))
	await wait(10)
	await shot("planet")
	check(g.cracked==6,"cracks")
	mouse(1,true,Vector2(640,360))
	await wait(62)
	check(g.charge>=1,"charge")
	mouse(1,false,Vector2(640,360))
	await wait(51)
	await shot("blast")
	await wait(172)
	await shot("flight")
	await wait(105)
	await shot("moon")
	check(g.state=="moon" and g.passed,"landed")
	print("MOON_PASS ",g.total," ",g.clock)
	click()
	await wait(7)
	click(1,457,353)

func look(a,tilt=-.15):
	var e=InputEventMouseMotion.new()
	e.relative=Vector2(-angle_difference(g.yaw,a)/.00255,(g.pitch-tilt)/.0024)
	Input.parse_input_event(e)
func walk(x,z):
	await wait(5)
	for i in 350:
		var d=Vector3(x,g.pos.y,z)-g.pos
		if d.length()<.18:break
		look(atan2(-d.x,-d.z))
		if not g.keydown(KEY_W):key(KEY_W)
		await wait(1)
	key(KEY_W,false)
	await wait()
	check(g.pos.distance_to(Vector3(x,g.pos.y,z))<.49,"walk "+str(x)+" "+str(z))
func explore():
	check(absf(g.pitch+.331)<.02,"mouse recapture")
	for j in 5:
		await walk(-2.862+(j-2)*.438,8.07)
		look(0.,-.46)
		await wait(6)
		var original=g.nearby
		check(original.get("kg",-1)==[5,8,12,16,20][j],"weight")
		click()
		await wait(12)
		check(g.carried.get("id",-1)==original.id and not original.move.visible,"pickup")
		click()
		await wait()
		if j==2:await shot("taken_12")
		click(2)
		await wait()
		check(g.carried.is_empty() and original.move.visible,"stow")
		if j==2:await shot("returned_12")
	print("WEIGHTS_PASS")
	await walk(.04,8.08)
	tap(KEY_SPACE)
	await wait(8)
	check(g.jump_y>.4,"jump")
	await wait(18)
	await walk(.02,-5.13)
	await walk(-7.27,-5.13)
	check(g.desk==0,"find meal")
	await order(2)
	check(g.book.money==0 and g.book.effects[2]>0,"spend all")
	await walk(.01,-5.09)
	await walk(7.36,-5.09)
	check(g.desk==1,"find drug")
	click()
	await wait()
	click(1,280,461)
	await wait()
	check(g.notice!="" and g.book.effects[4]==0 and g.book.money==0,"reject debt")
	click(2)
	await wait()
	await walk(.04,-5.06)
	await walk(.04,-8.54)
	look(0)
	await wait()
	await shot("door")
	await walk(.04,-14.56)
	look(0.)
	await wait()
	await shot("street")
	await walk(5.98,-14.99)
	click()
	await wait()
	click(1,236,464)
	await wait()
	click(2)
	await wait()
	check(g.book.money==0 and g.freight<0 and g.book.jobs==0,"cancel work")
	await deliver(0)
	await walk(0.,-14.88)
	await walk(0.,-5.11)
	await walk(7.15,-5.13)
	await order(4)
	check(g.book.money==10,"balance")
	await walk(0.,-5.15)
	await walk(0.,3.4)
	await walk(3.12,3.41)
	var start=g.book.fat
	tap(KEY_E)
	await wait(16)
	check(g.train==12 and g.book.effects[4]==9 and g.book.effects[2]==9 and g.book.fat<start-2.55,"buff and E")
	key(KEY_S)
	await wait(4)
	key(KEY_S,false)
	check(g.train<0,"stop by walking")
	print("WALK_PASS ",g.book.snapshot())
	get_tree().quit()

