extends "res://qa_inputs.gd"
func run():
	# Real Tab and atlas clicks from the gym, including the tree behind the wall.
	var i=0
	for id in [4,0,1,2,3,5,6,7]:
		await town(200+id)
		print("REACHED ",id," ",g.pos," ",g.hot_object.get("label","?"))
		await shot("type_"+str(id))
		if id==0:
			click()
			await wait(24)
			check(g.train==22,"street exercise")
			click()
			await wait(6)
		await guide(0)
		i+=1
	print("FOCUS_PASS ",i)
	# Independent geometry audit for solid interiors on the current map.
	var inaccessible=[]
	var city=g.town.get_child(0)
	for row in g.lifts:
		if row.has("main") or row.has("moving") or row.kind==6:continue
		if g.approach(row)==Vector3.ZERO:inaccessible.append(str(row.item.name))
	print("NO_SPOT ",inaccessible)
	check(inaccessible.is_empty(),"public approach to all static objects")
	await town(109)
	print("ACCESS_PASS")
	return not failed
