extends "res://qa_inputs.gd"
# Whole run in an isolated profile. The only privileged operation is a scene
# reload so that we test restoration from the real save between gym and town.
func run():
	var plan=OS.get_cmdline_user_args()[2]
	if plan=="grand":
		if g.lap>0:
			check(g.power_rank==1 and g.book.tall==0 and g.book.money==18 and g.total==0,"permanent strength")
			print("PERK_PASS lap=",g.lap," rank=",g.power_rank)
			return not failed
		if g.power>0:
			check(g.view_mode==1 and g.front and g.book.jobs==1 and g.book.meals==1 and g.book.tall==1 and g.book.money==61,"restored")
			print("RESTORE_PASS")
			await complete()
			return false
		await start_set(0,1)
		await change_camera(1)
		await wait(26)
		await shot("early")
		for i in 550:
			if g.train<0:break
			await wait(1)
		check(g.power==18 and g.book.levels[3]>42. and g.book.levels[4]==0. and g.size==1.,"biceps")
		tap(KEY_B)
		await wait()
		await shot("gains")
		await town(100)
		await order(3)
		await town(103)
		await delivered(4)
		await town(101)
		await order(7)
		await wait()
		tap(KEY_ESCAPE)
		await wait()
		g.get_tree().call_deferred("reload_current_scene")
		await wait(170)
		return false
	return false
func complete():
	await town(101)
	await order(4)
	await order(5)
	await guide(0)
	await drain(0,4)
	print("AFTER_GYM ",g.power," cap ",g.book.levels[3]," energy ",g.book.energy)
	check(g.stage>=3 and g.book.levels[3]>=145. and g.size==1.,"growth ceiling")
	tap(KEY_B)
	await wait()
	await shot("limit")
	await town(103)
	await delivered(4)
	await town(101)
	await order(8)
	await town(100)
	await order(1)
	await guide(0)
	await drain(0,4)
	check(g.book.levels[3]>159. and g.book.limit_rank==1,"break limit")
	tap(KEY_B)
	await wait()
	await shot("hulk")
	click(2)
	await wait(5)
	await street()
func street():
	for k in range(g.stage,8):
		print("GO ",k," ",g.pos," ",g.power)
		await town(199)
		check(g.near_id==k,"street nav "+str(k))
		if k<=6:await change_camera(1 if k<6 else 2)
		await wait(4)
		click()
		await wait(4)
		check(g.train==k,"street action")
		await wait(10 if k<6 else 6)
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
	await change_camera(0)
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
	await shot("perks")
	click(1,457,353)
	await get_tree().create_timer(3.).timeout
