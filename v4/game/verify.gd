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
	e.position=get_viewport().get_final_transform()*p
	e.global_position=e.position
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
	click(1,177+idx%2*299,185+(idx/2)*57)
	await wait()
	await arrived()
	check(not g.nearby.is_empty() and (g.nearby.k==(0 if k in g.book.FREE else 18 if k in g.book.BENCH else k)),"arrive "+str(k))
func order(i):
	var m=g.book.money
	var price=g.book.price(i)
	click()
	await wait()
	check(g.page=="market","market")
	await shot("shop"+str(i))
	click(1,170+i*276 if i<4 else 172+(i-4)*220,485)
	await wait()
	check(g.book.money==m-price,"order "+str(i))
	if i>=4:
		if i<7:check(g.book.effects[i]>0,"consume")
		click(2)
		await wait()
func start_set(k,weight=4):
	click()
	await wait(3)
	if k in g.book.FREE or k in g.book.BENCH:
		check(g.page=="select","choice "+str(k))
		var at=g.book.ROUTINES.find(k)%4
		click(1,770+at%2*265,241+(at/2)*157)
		click(1,748+weight*104,135)
		await wait(11)
		if k in [0,18,19]:await shot("choice"+str(k))
		click(1,918,645)
		await wait(4)
	check(g.active_move==k,"start "+str(k))
func grind(k):
	await start_set(k)
	for i in 650:
		if g.train<0:break
		await wait(1)
	check(g.book.energy<g.book.cost(),"rest")
func begin():
	await wait(8)
	print("VIEW ",get_viewport().get_final_transform()," ",DisplayServer.window_get_size())
	if plan=="story" and g.lap>0:
		check(g.power_rank==1 and g.book.tall==0 and g.book.money==18,"perk")
		print("PERK_PASS")
		get_tree().quit()
		return
	if plan=="story" and g.power>0:
		check(g.book.jobs==1 and g.book.meals==1 and g.book.tall==1 and g.book.money==71,"restored")
		print("RESTORE_PASS")
		await second()
		return
	check(g.page=="intro","fresh")
	await shot("welcome")
	click(1,911,579)
	await wait(6)
	await shot("arrival")
	if plan=="circuit":
		await circuit()
	elif plan=="story":
		await story()
		return
	elif plan=="direct":
		await direct()
	elif plan=="work":
		await work()
	elif plan=="tour":
		await tour()
	else:
		await start_set(0)
		await wait(8)
		click(5)
		await wait(4)
		await shot("curl")
		await wait(201)
		tap(KEY_B)
		await wait()
		await shot("body")
	print("DONE ",plan)
	get_tree().quit()
func circuit():
	for k in g.book.ROUTINES:
		if g.book.energy<g.book.cost()*3:
			await nav(2)
			await order(0)
		await guide(k)
		var before=g.total
		await start_set(k,g.book.ROUTINES.find(k)%5)
		await wait(6)
		await shot("fp"+str(k))
		click(5)
		await wait(4)
		await shot("tp"+str(k))
		click(4)
		if k==0:
			key(KEY_D)
			await wait(7)
			key(KEY_D,false)
			check(g.train==0,"moving carry")
		if k==12:
			key(KEY_S)
			await wait(5)
			key(KEY_S,false)
		else:click()
		await wait(5)
		check(g.total>before and g.train<0,"stop "+str(k))
		print("MOVE_PASS ",k)
	for i in 20:check(g.book.levels[i]>0,"group "+str(i))
	check(absf(g.size-1.)<.001,"natural height")
	await room(0)
	await shot("all_groups")
	click(1,652,207)
	await wait()
	await arrived()
	check(g.requested==14 and g.nearby.k==0,"body route")
	print("CIRCUIT_PASS ",g.book.levels)
func town(i):
	if g.page!="":
		click(2)
		await wait()
	tap(KEY_TAB)
	await wait()
	check(g.page=="city","city menu")
	if i>3:await shot("map")
	if i<4:click(1,207+i*271,478)
	else:click(1,207+(i-4)%4*271,215+((i-4)/4)*112)
	await wait()
	await arrived()
	if i<4:
		check(g.desk==i,"find "+str(i))
		await shot("outside"+str(i))
	else:
		check(not g.hot_object.is_empty() and g.hot_object.kind==i-4,"find lift "+str(i-4))
func ship(i,rent=false):
	var wage=g.book.money
	var advance=g.book.jobs
	var mode=g.offer(i,rent)
	click()
	await wait(5)
	check(g.page=="market","offers")
	await shot("offers"+str(i))
	click(1,268+i%2*539,541 if rent else 473)
	await wait(6)
	check(g.freight==i and g.waybill.rent==rent,"job accepted "+g.notice)
	var keyname=("car" if rent else "carry")+str(i)
	if not g.third and not rent:click(5)
	await wait(8)
	await shot(keyname)
	if g.third:click(4)
	click()
	await wait(15)
	await shot(keyname+"_fp")
	for j in 2600:
		if g.freight<0:break
		if not g.auto_walk:break
		await wait(1)
	check(g.book.money==wage+mode.pay and g.book.jobs==advance+1,"paid "+keyname)
	print("PAID ",keyname," ",mode.trips," trips ",g.last_earn," ",g.book.money)
	await shot("receipt"+keyname)
func story():
	await grind(0)
	check(g.book.levels[3]>49. and g.book.levels[4]==0. and g.size==1.,"biceps")
	tap(KEY_B)
	await wait()
	await shot("curl")
	await town(0)
	await order(3)
	await town(3)
	await ship(1)
	await town(1)
	await order(7)
	await wait()
	g.get_tree().call_deferred("reload_current_scene")
func second():
	await town(1)
	await order(4)
	await guide(0)
	await grind(0)
	check(g.stage>=3 and g.book.levels[3]>=145 and g.size==1.,"ceiling")
	await room(0)
	await shot("limit")
	await town(3)
	await ship(0)
	await town(1)
	await order(8)
	await town(0)
	await order(1)
	await guide(0)
	await grind(0)
	check(g.book.levels[3]>160 and g.book.limit_rank==1,"break limit")
	await room(0)
	await shot("hulk")
	click(2)
	await wait(5)
	await street()
func work():
	await town(2)
	click()
	await wait()
	click(1,818,466)
	await wait()
	check(g.page=="market" and g.freight<0,"insufficient power")
	click(2)
	await wait()
	await town(3)
	click()
	await wait()
	click(1,218,552)
	await wait()
	click(2)
	await wait()
	check(g.freight<0 and g.book.money==18,"cancel")
	await ship(1,true)
	await town(3)
	await ship(1)
	await town(3)
	await ship(0)
	await town(0)
	await order(3)
	await town(1)
	await order(5)
	await town(1)
	await order(6)
	await guide(0)
	await grind(0)
	await town(2)
	await ship(2)
	await town(0)
	await order(2)
	await guide(1)
	await grind(1)
	await town(0)
	await order(0)
	await guide(10)
	await grind(10)
	await town(0)
	await order(0)
	await guide(18)
	await grind(18)
	await town(2)
	await ship(3)
	await town(1)
	for j in 4:await order(7)
	await wait(7)
	check(g.book.tall==4,"tall")
	tap(KEY_G)
	await wait(4)
	await arrived()
	await wait(28)
	check(g.size>16.5,"giant")
	await shot("giant")
	await guide(18)
	check(g.size<1.01,"fit doorway")
	print("WORK_PASS ",g.power," ",g.book.mass_limit())
func try_lift(i,rounds=1):
	await town(i+4)
	var current=g.hot_object
	var home=current.item.global_position
	var before=g.total
	click()
	await wait(17)
	check(g.train==22 and not g.grab.is_empty(),"pickup "+str(i))
	await shot("lift"+str(i))
	for j in 860:
		if g.total>=before+rounds:break
		await wait(1)
	click()
	await wait(3)
	check(g.grab.is_empty() and (i==6 or current.item.global_position.distance_to(home)<.1),"put down")
	print("LIFT_PASS ",i," ",current.label," ",g.power)
func tour():
	await town(6)
	click()
	await wait()
	check(g.train<0,"too weak")
	await try_lift(0,15)
	await try_lift(1,6)
	await try_lift(2,10)
	await town(3)
	await ship(0)
	await guide(0)
	await grind(0)
	await town(0)
	await order(0)
	await try_lift(6,2)
	await try_lift(3,4)
	await try_lift(4,10)
	await try_lift(5,9)
	await try_lift(7)
	await town(0)
	check(g.desk==0,"return shop")
	await guide(0)
	check(g.nearby.k==0,"return gym")
	print("TOUR_PASS ",g.book.lifted)
func street():
	for k in range(g.stage,8):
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
	await wait(25)
	await shot("self")
	await wait(76)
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
	e.relative=get_viewport().get_final_transform().basis_xform(Vector2(-angle_difference(g.yaw,a)/.00255,(g.pitch-tilt)/.0024))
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
func direct():
	click()
	await wait(5)
	click(1,1056,226)
	click(1,773,156)
	click(1,880,651)
	await wait(18)
	check(g.train==0 and g.active_move==14 and g.carried.kg==5 and not g.carried.move.visible,"selected pair")
	var slot=g.carried.move
	click()
	await wait(3)
	click(2)
	await wait()
	check(g.carried.is_empty() and slot.visible,"stowed")
	await walk(0.,8.)
	tap(KEY_SPACE)
	await wait(8)
	check(g.jump_y>.32,"jump")
	await wait(18)
	await walk(0.,-6.43)
	await shot("door")
	await walk(0.,-15.46)
	await shot("street")
	await walk(-5.8,-15.46)
	await walk(-5.8,-20.1)
	await walk(-11.4,-22.72)
	check(g.desk==0,"diner")
	await order(2)
	await walk(-11.41,-27.1)
	await walk(-11.52,-42.8)
	check(g.desk==3,"pizza")
	click()
	await wait(5)
	click(1,179,468)
	await wait(9)
	key(KEY_W)
	await wait(70)
	await shot("foot")
	await wait(73)
	key(KEY_W,false)
	await wait(4)
	check(g.book.jobs==1 and g.book.money==60,"delivery by foot")
	await walk(-11.53,-22.7)
	await walk(-6.27,-20.02)
	await walk(-5.7,-15.3)
	await walk(.01,-15.2)
	await walk(.01,8.31)
	await walk(2.86,8.13)
	check(g.nearby.k==18,"back to bench")
	await start_set(18)
	await wait(20)
	key(KEY_S)
	await wait(9)
	key(KEY_S,false)
	await wait()
	check(g.train<0,"exit bench")
	print("DIRECT_PASS ",g.pos)

