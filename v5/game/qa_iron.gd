extends RefCounted
# Run after dismissing the introduction in an isolated --qa save, at 30 fixed FPS.
# This is a component test. It calls routing directly and uses plan-level food/pay
# fixtures so it also runs while the delivery/menu screens are being developed.
var g
var dest=""
var failed=false
var evidence=[]

func check(ok,info):
	if not ok and not failed:
		failed=true
		print("IRON_FAIL ",info," pos=",g.pos," train=",g.train," near=",g.nearby.get("id",-1)," power=",g.power," energy=",g.book.energy," stage=",g.stage)
	return ok

func wait(n=1):
	for j in n:await g.get_tree().process_frame

func shot(key):
	if dest=="" or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	var img=g.get_viewport().get_texture().get_image()
	check(img.save_png(dest+"/iron_"+key+".png")==OK,"save "+key)

func click(button=MOUSE_BUTTON_LEFT):
	for down in [true,false]:
		var event=InputEventMouseButton.new()
		event.button_index=button
		event.pressed=down
		event.position=g.get_viewport().get_final_transform()*Vector2(640,360)
		event.global_position=event.position
		Input.parse_input_event(event)

func select(kg):
	for i in 5:
		if g.nearby.get("kg",0)==kg:return true
		click(MOUSE_BUTTON_WHEEL_DOWN)
		await wait(2)
	return check(false,"select "+str(kg))

func until_rep():
	var before=g.total
	for n in 120:
		await wait()
		if g.total>before:return true
	return check(false,"rep "+str(before))

func arrive():
	for n in 550:
		if not g.auto_walk:break
		await wait()
	await wait(5)
	return check(not g.auto_walk and not g.walking,"route")

func refuel():
	if g.book.energy<g.book.cost()*3:g.book.buy(0)

func saved_load():
	var saved=ConfigFile.new()
	if not check(saved.load(g.profile)==OK,"read isolated profile"):return false
	var restored=g.Plan.new()
	restored.read(saved.get_value("run","body",{}))
	return check(restored.loads==g.book.loads and restored.tree_move==g.book.tree_move,"saved weights and tree pose")

func rack():
	var book=g.book
	for move in book.FREE+book.BENCH:
		if not check(book.effort(move,5,0).grade<2,"5 kg "+str(move)):return
	if not check(g.nearby.get("kg",0)==5 and g.power==0,"spawn selection"):return
	if not check(book.effort(0,8,0).grade==1 and book.effort(14,8,0).grade==2,"different groups"):return
	await shot("01_light")
	click(MOUSE_BUTTON_WHEEL_UP)
	await wait(2)
	click()
	await wait(5)
	if not check(g.carried.is_empty() and g.nearby.kg==20 and g.nearby.move.visible and not g.rack_bump.is_empty(),"20 kg blocked"):return
	await shot("02_grip")
	if not await select(12):return
	click()
	await wait(4)
	if not check(g.carried.get("kg",0)==12,"12 kg carried"):return
	var before=book.energy
	click()
	await wait(12)
	if not check(g.effort_now.get("grade",0)==2 and g.action>0. and g.action<.25,"visible failed attempt"):return
	await shot("03_stall")
	await wait(19)
	if not check(g.train<0 and g.sore_left>0. and g.total==0 and book.energy==before and book.levels[3]==0.,"no false gain"):return
	await shot("04_strain")
	click(MOUSE_BUTTON_RIGHT)
	await wait(3)
	if not await select(8):return
	click()
	await wait(4)
	click()
	await wait(5)
	if not check(g.effort_now.get("grade",0)==1 and g.train==0 and g.sore_left>0.,"resume at 8"):return
	await shot("05_heavy")
	for j in 390:
		if g.train<0:break
		await wait()
	if not check(g.train<0 and g.total==9 and book.levels[3]>47. and book.levels[4]==0. and g.sore_left==0.,"specialize and recover"):return
	click(MOUSE_BUTTON_RIGHT)
	await wait(3)
	refuel()
	if not await select(20):return
	click()
	await wait(5)
	if not check(g.carried.get("kg",0)==20,"20 kg earned"):return
	click()
	if not await until_rep():return
	await shot("06_earned")
	click(MOUSE_BUTTON_RIGHT)
	await wait(4)
	print("IRON_RACK_PASS levels=",book.levels[3]," power=",g.power," grip=",book.carry_limit(g.power))

func machine(st):
	refuel()
	g.route_to_station(st,st.k)
	if not await arrive():return
	if not check(g.nearby.get("id",-1)==st.id,"arrive at "+str(st.id)):return
	var old=st.kg
	var target=old+st.increment
	var suffix=str(st.k)+"_"+str(st.id)
	var approach=g.pos
	click(MOUSE_BUTTON_WHEEL_DOWN)
	await wait(7)
	if not check(st.goal==target and st.swap>0. and st.kg==old,"changing "+suffix):return
	if st.bar:
		if not check(st.clips[0].position.x< -1.2 and st.clips[1].position.x>1.2,"both clips withdrawn"):return
	else:
		if not check(st.pin.position.z>.16,"pin withdrawn"):return
	if st.at.x<0:await shot("switch_"+suffix)
	await wait(14)
	if not check(st.kg==target and st.display.text=="%d KG"%target and not g.iron.busy(st),"latch "+suffix):return
	if not saved_load():return
	if st.bar:
		var number=st.plates.filter(func(o):return o.visible).size()
		if not check(number==(st.kg/20-1)*2,"matched bumpers"):return
	elif not check(st.pin.position.distance_to(st.plates[st.kg/5-1].position)<.001,"pin on row"):return
	if st.at.x<0:await shot("ready_"+suffix)
	if g.view_mode!=1:
		click(MOUSE_BUTTON_MIDDLE)
		await wait(3)
	click()
	if not await until_rep():return
	if not check(g.train==st.k and g.engaged.id==st.id,"work machine "+suffix):return
	if not st.bar:
		var layers=st.kg/5
		for j in 16:
			var distance=st.plates[j].position.y-(g.iron.TOP-j*g.iron.STEP)
			if not check((distance>.21 if j<layers else absf(distance)<.001),"moving layers "+suffix+" "+str(j)):return
		if not check(st.pin.position.distance_to(st.plates[layers-1].position)<.001 and st.wire.scale.y<.57,"pin and cable "+suffix):return
	if st.at.x<0:await shot("rep_"+suffix)
	else:
		click(MOUSE_BUTTON_MIDDLE)
		await wait(3)
		await shot("high_"+suffix)
	click(MOUSE_BUTTON_WHEEL_UP)
	await wait(3)
	if not check(st.kg==target and st.goal==old and st.swap<0.,"no mid-rep unload"):return
	for j in 60:
		if st.swap>=0.:break
		await wait()
	if not check(st.swap>=0. and g.action==0.,"stopped before reload"):return
	await wait(18)
	if not check(st.kg==old and g.train==st.k and g.action>0.,"new rep after reload"):return
	click()
	await wait(3)
	if not check(g.train<0 and st.move.transform.is_equal_approx(st.rest) and g.pos.distance_to(approach)<.05,"return home "+suffix):return
	if g.view_mode==1:
		click(MOUSE_BUTTON_MIDDLE)
		await wait(2)
	if g.view_mode==2:
		click(MOUSE_BUTTON_MIDDLE)
		await wait(2)
	if st.at.x<0 and st.k in [10,11]:
		# Bursts of detents must settle at the limits, even after a reversal.
		for n in 18:click(MOUSE_BUTTON_WHEEL_DOWN)
		await wait(21)
		if not check(st.kg==st.max_kg and g.view_mode==0,"max load "+suffix):return
		await shot("max_"+suffix)
		click()
		await wait(14)
		if not check(g.stalled>0. and not g.hit,"overload "+suffix):return
		click()
		await wait(2)
		for n in 18:click(MOUSE_BUTTON_WHEEL_UP)
		await wait(5)
		click(MOUSE_BUTTON_WHEEL_DOWN)
		await wait(34)
		if not check(st.kg==2*st.increment and not g.iron.busy(st) and g.view_mode==0,"change direction "+suffix):return
		for n in range(2,int(old/st.increment)):click(MOUSE_BUTTON_WHEEL_DOWN)
		await wait(21)
		if not check(st.kg==old and g.train<0,"restore load "+suffix):return
	evidence.append(st.id)
	print("IRON_MACHINE_PASS ",suffix," kg=",old,"/",target)

func tree(street):
	g.travel(204 if street else 199)
	if not await arrive():return
	var name="side" if street else "main"
	var wanted=22 if street else 4
	if not check((g.hot_object.get("kind",-1)==4 if street else g.near_id==4 and g.hot_object.is_empty()),name+" tree nearby"):return
	var item=g.hot_object.item if street else g.things[4]
	var origin=item.global_transform
	click()
	await wait(4)
	var heights=[]
	var previous=-1
	for id in g.book.TREES:
		for n in 100:
			if g.active_move==id:break
			await wait()
		if not check(g.train==wanted and g.active_move==id,"pose "+name+" "+str(id)):return
		if previous>=0 and not check(g.log_from==previous and g.action<.21,"blend starts on next rep "+name):return
		var group=g.book.EX[id][1][0]
		var before=g.book.levels[group]
		if not await until_rep():return
		if not check(g.book.levels[group]>before,"local growth "+name+" "+str(id)):return
		heights.append((g.body.GloveL.position.y+g.body.GloveR.position.y)*.5)
		await shot(name+"_"+str(id))
		if id==24:
			for view in [0,1,2]:
				click(MOUSE_BUTTON_MIDDLE)
				await wait(2)
				if not check(g.view_mode==view and g.train==wanted and g.active_move==id,"squat view "+name):return
				await shot(name+"_24_view"+str(view))
		previous=id
		click(MOUSE_BUTTON_WHEEL_DOWN)
		await wait(2)
		if not check(g.active_move==id and g.book.tree_move!=id,"queued tree move"):return
		if not saved_load():return
		if street or id!=24:
			click(MOUSE_BUTTON_MIDDLE)
			await wait(3)
	click()
	await wait(4)
	if not check(g.train<0 and heights[1]>heights[0]+.34 and heights[2]<heights[0]-.19,"distinct tree poses"):return
	if not check(item.global_transform.is_equal_approx(origin),"tree stays planted"):return
	print("IRON_TREE_PASS ",name," hands=",heights," stage=",g.stage," power=",g.power)

func run():
	if not check(g.no_save and g.page=="","use a fresh --qa instance after intro"):return false
	await rack()
	if failed:return false
	for st in g.iron.machines:
		await machine(st)
		if failed:return false
	if not check(evidence.size()==10,"all ten adjustable stations"):return false
	var probe=g.Plan.new()
	probe.read(g.book.snapshot())
	if not check(probe.loads.size()==10 and probe.loads==g.book.loads,"load save roundtrip"):return false
	# The job screen is covered by the full game test. Here we use a paid-job fixture
	# and earn the outstanding strength through ordinary repeated gym clicks.
	g.book.earn(0,60,false)
	while g.power<85:
		refuel()
		var previous=g.power
		click()
		await wait(3)
		if not check(g.train in g.book.ADJUSTABLE,"resume gym"):return false
		for j in 440:
			if g.power>=85 or g.train<0:break
			await wait()
		if g.train>=0:
			click()
			await wait(3)
		if not check(g.power>previous,"gain from repeated training"):return false
	await tree(true)
	if failed:return false
	await tree(false)
	if failed:return false
	if not check(g.stage==4 and g.power>=145,"mainline gain"):return false
	print("IRON_SAVE_PASS file=",g.profile)
	print("IRON_PASS machines=",evidence," power=",g.power," reps=",g.total)
	return true
