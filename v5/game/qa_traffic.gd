extends "res://qa_inputs.gd"
# Reproducible contact fixtures. Each test puts the exact same moving car
# on a collision course. Input and world responses are the normal game code.
func setup_car(power):
	var q=g.traffic.lanes[0]
	g.power=power
	g.pos=Vector3(-23.,0,q.z-.215)
	g.yaw=PI/2
	g.pitch=-.298
	g.jump_y=0.
	g.speed_y=0.
	q.x=-31.5
	q.rate=q.v
	q.avoid=0.
	g.traffic.grace=0.
	g.traffic.speed=Vector3.ZERO
	g.traffic.recoil=0.
	return q
func run():
	await change_camera(2)
	var q=setup_car(0)
	await wait(7)
	await shot("incoming")
	for i in 62:
		if g.traffic.kicked>0:break
		await wait(1)
	check(g.traffic.kicked==1 and g.traffic.launched==0,"light contact")
	await wait(10)
	check(g.jump_y>1.1 and g.pos.x>-22.,"airborne pedestrian")
	print("HIT_PASS jump=",g.jump_y," pos=",g.pos)
	await shot("player_aloft")
	await wait(54)
	check(g.jump_y==0 and g.traffic.speed.length()<.1,"recover")
	q=setup_car(186)
	for i in 54:
		if g.traffic.launched>0:break
		await wait(1)
	check(g.traffic.launched==1 and g.traffic.kicked==1,"return impact")
	await wait(9)
	await shot("car_up")
	await wait(15)
	await shot("car_flip")
	check(q.body.position.y>5. and g.jump_y<.1,"airborne vehicle")
	print("FLIP_PASS height=",q.body.position.y," ",q.body.name)
	await wait(42)
	check(q.fly==0. and q.body.basis.is_equal_approx(q.rest) and q.body.position.y<.05,"recover car")
	var npc=g.citizens[1][0].item
	g.power=0
	g.pos=npc.position+Vector3(.03,0,.071)
	await wait()
	check(g.traffic.nudges>0 and npc.position.distance_to(g.pos)>.526,"pedestrian space")
	print("WALKER_PASS separation=",npc.position.distance_to(g.pos))
	var car=g.things[3]
	g.pos=car.position+Vector3(0,0,3.6)
	g.yaw=0.
	await wait(5)
	key(KEY_W)
	await wait(29)
	key(KEY_W,false)
	await wait()
	check(g.pos.z>car.position.z+1.5,"parked taxi collision")
	print("PARKED_PASS ",g.pos)
	return not failed
