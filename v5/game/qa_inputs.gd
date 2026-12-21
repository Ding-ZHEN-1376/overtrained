extends Node
var g
var dest
var failed=false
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
func pickup(weight):
	check(g.nearby.get("k",-1)==0 and g.carried.is_empty(),"rack")
	for i in 5:
		if g.nearby.type==weight:break
		click(5)
		await wait(2)
	var pair=g.nearby
	check(pair.type==weight and pair.move.visible and g.slot_marker.visible,"visible weight "+str(weight))
	var e=g.book.energy
	click()
	await wait(4)
	check(g.carried.id==pair.id and not pair.move.visible and g.train<0 and g.book.energy==e and g.page=="" and not g.paused,"pickup only")
	print("WEIGHT_PASS ",pair.kg)
func turn_to(k):
	var seat=k in g.book.BENCH
	for i in 4:
		if (g.bench_move if seat else g.standing_move)==k:break
		click(5)
		await wait(2)
	check((g.bench_move if seat else g.standing_move)==k and g.page=="" and not g.paused,"scroll "+str(k))
func start_set(k,weight=0):
	if k in g.book.FREE or k in g.book.BENCH:
		if g.carried.is_empty():
			await pickup(weight)
			if k in g.book.BENCH:await arrived()
		check(g.carried.type==weight,"same weight "+str(k))
		await turn_to(k)
		await wait(10)
		if k in [0,18,19]:await shot("choice"+str(k))
	click()
	await wait(4)
	check(g.active_move==k and g.page=="" and not g.paused,"start "+str(k))
	if k in g.book.BENCH:check(g.engaged.kg==g.carried.kg and not g.carried.move.visible,"bench weight")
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
func arrived():
	for i in 2200:
		if not g.auto_walk and g.waybill.get("phase","-")!="lift":break
		await wait(1)
	await wait(6)
	check(not g.auto_walk and g.auto_tip<51.9,"route")
func guide(k):
	if g.page!="":
		click(2)
		await wait()
	tap(KEY_T)
	await wait()
	var idx=g.book.ROUTINES.find(k)
	check(g.page=="guide","guide page")
	click(1,177+idx%2*299,185+(idx/2)*57)
	await wait()
	await arrived()
	if k in g.book.FREE:check(g.context_kind()==0,"find free "+str(k))
	elif k in g.book.BENCH:check(g.nearby.get("k",-1)==(0 if g.carried.is_empty() else 18),"find seat "+str(k))
	else:check(g.nearby.get("k",-1)==k,"arrive "+str(k))
func town(id):
	if g.page!="":
		click(2)
		await wait()
	tap(KEY_TAB)
	await wait()
	check(g.page=="city","open town map")
	var point=g.ui.city_anchor(id)
	click(1,point.x,point.y)
	await wait()
	await arrived()
	if id>=100 and id<=103:check(g.desk==id-100,"shop "+str(id))
	if id>=200:check(not g.hot_object.is_empty() and g.hot_object.kind==id-200,"lift class "+str(id))
func change_camera(n):
	for j in 3:
		if g.view_mode==n:break
		click(3)
		await wait(3)
	check(g.view_mode==n,"camera "+str(n))
func delivered(id):
	var wage=g.book.money
	var jobs=g.book.jobs
	click()
	await wait()
	check(g.page=="market","shop")
	await shot("offer"+str(id))
	click(1,[263,640,350,895,1017][id],516)
	await wait(5)
	check(g.freight==id and g.waybill.phase=="park","park")
	click()
	await wait()
	await arrived()
	check(g.courier.zone()=="tail","tail")
	click()
	await wait()
	await arrived()
	if g.waybill.phase=="park":
		check(g.waybill.failed,"heavy")
		click()
		await wait()
		await arrived()
		check(g.courier.zone()=="cab","cab")
		click()
		await wait()
	await shot("cargo"+str(id))
	click()
	await wait()
	await arrived()
	check(g.freight==-1 and g.book.money==wage+g.last_slip.pay and g.book.jobs==jobs+1,"payment")
	await shot("bill"+str(id))
func drain(k,weight):
	await start_set(k,weight)
	for i in 880:
		if g.train<0:break
		await wait(1)
	check(g.book.energy<g.book.cost(),"energy spent")
	if not g.carried.is_empty():
		click(2)
		await wait()
