extends "res://qa_inputs.gd"
# One fresh profile, one 5 kg pair, then seven fixed exercises. No
# manipulated stats, station calls, food credits or raw position edits.
func rep(id,go=true):
	var group=g.book.EX[id][1][0]
	var baseline=g.book.levels[group]
	var prev=g.total
	if go:await start_set(id,0)
	else:
		click(5)
		await wait(2)
		check(g.train in [0,18] and g.active_move!=id,"pending next rep "+str(id))
	for j in 65:
		if g.total>prev:break
		await wait(1)
	check(g.total==prev+1 and g.book.levels[group]>baseline and g.active_move==id,"exercise "+str(id))
	print("EXERCISE_PASS ",id," ",g.book.EX[id][0]," ",g.book.GROUPS[group]," ",baseline," -> ",g.book.levels[group])
	await shot("rep"+str(id))
func run():
	var tree=get_tree()
	if tree.has_meta("reset"):
		check(g.total==0 and g.book.jobs==0 and g.power==0 and g.book.loads.is_empty() and g.view_mode==2,"restart")
		print("RESET_PASS")
		return true
	if tree.has_meta("machines"):
		check(g.view_mode==2 and g.total==15 and g.book.meals==1,"loaded status")
		for st in g.iron.machines:
			if not tree.get_meta("machines").has(st.id):continue
			check(st.kg==tree.get_meta("machines")[st.id] and st.display.text=="%d KG"%st.kg,"station saved")
			if st.bar:check(st.plates.filter(func(o):return o.visible).size()==2*(st.kg/20-1),"bar restored")
			else:check(st.pin.position.distance_to(st.plates[st.kg/5-1].position)<.001,"pin restored")
		print("WEIGHTS_RESTORED ",tree.get_meta("machines"))
		tree.set_meta("reset",true)
		tap(KEY_ESCAPE)
		await wait()
		click(1,640,445)
		await wait()
		check(g.paused and g.confirm>0. and g.total==15,"confirm reset")
		click(1,640,445)
		await tree.create_timer(2.).timeout
		return false
	await change_camera(1)
	await pickup(0)
	var pair=g.carried.move
	for n in g.book.FREE:await rep(n,n==0)
	click()
	await wait()
	await guide(18)
	for n in g.book.BENCH:await rep(n,n==18)
	check(g.book.energy==8 and g.power==16 and not pair.visible and g.carried.move==pair,"one pair")
	click(2)
	await wait()
	check(g.train<0 and g.carried.is_empty() and pair.visible,"stowed")
	await town(100)
	await order(0)
	await change_camera(2)
	var weights={}
	for n in [17,11,1,12,2,13,10]:
		await guide(n)
		if n in g.book.ADJUSTABLE:
			var st=g.nearby
			var delta=st.increment
			var old=st.kg
			click(5)
			await wait(20)
			check(st.kg==old+delta,"latch")
			weights[st.id]=st.kg
		await rep(n)
		click()
		await wait()
	check(g.total==15 and g.book.energy==0 and g.book.levels.min()>0 and weights.size()==5,"all muscles")
	print("CIRCUIT_PASS groups=",g.book.levels," power=",g.power," reps=",g.total)
	tap(KEY_B)
	await wait()
	await shot("result")
	click(2)
	await wait()
	tree.set_meta("machines",weights)
	tree.call_deferred("reload_current_scene")
	await wait(50)
	return false
