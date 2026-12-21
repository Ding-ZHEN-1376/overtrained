extends Node
# Smoke test driven through the public controls, starting after onboarding.
# No progression or position is written by these checks.
var g
var dest=""
var failed=false

func input_key(code,down):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=down
	Input.parse_input_event(event)

func click(x=640,y=360,which=1):
	for down in [true,false]:
		var event=InputEventMouseButton.new()
		event.position=g.get_viewport().get_final_transform()*Vector2(x,y)
		event.global_position=event.position
		event.button_index=which
		event.pressed=down
		Input.parse_input_event(event)

func frames(n=3):
	for j in n:await g.get_tree().process_frame

func capture(tag):
	print("ORDER_FRAME ",tag," xz=",g.pos," id=",g.freight," phase=",g.waybill.get("phase","-")," cash=",g.book.money)
	if DisplayServer.get_name()=="headless" or dest=="":return
	await RenderingServer.frame_post_draw
	check(g.get_viewport().get_texture().get_image().save_png(dest+"/"+tag+".png")==OK,"capture "+tag)

func check(value,why):
	if not value and not failed:
		failed=true
		printerr("ORDER_FAIL ",why," xz=",g.pos," route=",g.nav_point," auto=",g.auto_walk," desk=",g.desk," page=",g.page," bill=",g.waybill)
	return value

func idle(limit=3100):
	for i in limit:
		if not g.auto_walk and g.waybill.get("phase")!="lift":break
		await frames(1)
	await frames(3)
	return check(not g.auto_walk and g.auto_tip<28.,"navigation timeout")

func storefront(shop=3):
	input_key(KEY_ESCAPE,true)
	input_key(KEY_ESCAPE,false)
	await frames()
	click(1190,654)
	await frames()
	if not check(g.paused and g.ui.test_open,"navigation button"):return false
	click(772,354)
	await frames()
	await idle()
	if not check(g.desk==shop,"counter "+str(shop)):return false
	click()
	await frames()
	return check(g.page=="market","order cards")

func bill_ok(n,was,completed):
	if not check(g.freight<0 and g.receipt>0. and g.book.jobs==completed+1,"delivery"):return false
	var s=g.last_slip
	if not check(s.id==n and s.gross==s.unit*s.qty,"unit price"):return false
	if not check(s.gross-s.rent-s.fuel-s.other==s.pay and g.book.money==was+s.pay,"settlement"):return false
	if not check(s.pay>0 and (s.rent>0 and s.fuel>0 if n in [1,2,3] else s.rent==0 and s.fuel==0),"deductions"):return false
	print("ORDER_BILL ",s)
	return true

func forward_to(point,seconds):
	await frames(5)
	for j in 420:
		var d=point-g.pos
		if d.length()<.2 or seconds<0.:break
		var ev=InputEventMouseMotion.new()
		ev.relative=g.get_viewport().get_final_transform().basis_xform(Vector2(-angle_difference(g.yaw,atan2(-d.x,-d.z))/.00255,0))
		Input.parse_input_event(ev)
		if not g.keydown(KEY_W):input_key(KEY_W,true)
		await frames(1)
		seconds-=g.get_process_delta_time()
	input_key(KEY_W,false)
	await frames()

func garage_delivery(n):
	var before=g.book.money
	var jobs=g.book.jobs
	if not await storefront(2):return false
	if n==2:await capture("orders_garage")
	click(350 if n==2 else 895,516)
	await frames(6)
	if not check(g.freight==n and g.waybill.phase=="park" and g.courier.vehicle.visible,"garage truck"):return false
	await capture("orders_loaded_"+str(n))
	if n==2:
		# Walk into the side panel, then walk around it and board directly.
		await forward_to(g.courier.bay,.85)
		if not check(absf(g.pos.x-g.courier.bay.x)>1.28,"parked truck collision"):return false
		await forward_to(g.courier.cab,2.)
	else:
		click()
		await frames()
		await idle()
		click()
		await frames()
		await idle()
		if not check(g.waybill.failed,"rescue lift attempt"):return false
		click()
		await frames()
		await idle()
	if not check(g.courier.zone()=="cab","garage cab"):return false
	click()
	await frames(5)
	if not check(g.waybill.phase=="drive" and g.courier.cabin.visible,"garage cockpit"):return false
	if n==2:
		# Drive all the way under keyboard control without auto-navigation.
		input_key(KEY_W,true)
		for j in 480:
			await frames(1)
			if g.freight<0:break
			if g.auto_walk:failed=true
		input_key(KEY_W,false)
		await frames()
	else:
		for view in [1,2,0]:
			click(640,360,3)
			await frames(5)
			if not check(g.view_mode==view and g.courier.cabin.visible==(view==0),"driver view "+str(view)):return false
			if view==2:await capture("orders_rescue")
		click()
		await frames()
		await idle()
	if not bill_ok(n,before,jobs):return false
	await frames(7)
	await capture("orders_receipt_"+str(n))
	return true

func run()->bool:
	var initial=g.book.jobs
	for n in [0,4,1]:
		var before=g.book.money
		var jobs=g.book.jobs
		if not await storefront():return false
		if n==0:await capture("orders_menu")
		click({0:263,4:1017,1:640}[n],516)
		await frames(6)
		if not check(g.freight==n and g.waybill.phase=="park" and g.courier.vehicle.visible,"parked after acceptance"):return false
		await capture("orders_loaded_"+str(n))
		click()
		await frames()
		await idle()
		if not check(g.courier.zone()=="tail","rear pickup"):return false
		if n==1:await capture("orders_crates")
		click()
		await frames(3)
		await idle()
		if n==1:
			if not check(g.waybill.failed and g.waybill.phase=="park","failed lift"):return false
			await capture("orders_too_heavy")
			click()
			await frames()
			await idle()
			if not check(g.courier.zone()=="cab","cab reached"):return false
			click()
			await frames(4)
			if not check(g.waybill.phase=="drive" and g.waybill.rent,"boarded"):return false
			var start=g.pos
			input_key(KEY_W,true)
			for i in 100:
				await frames(1)
				if g.pos.distance_to(start)>2.6:break
			input_key(KEY_W,false)
			await frames(2)
			if not check(g.pos.distance_to(start)>1. and not g.auto_walk and g.waybill.meters>1.,"manual driving"):return false
			await capture("orders_manual")
		else:
			if not check(g.waybill.phase=="carry" and not g.waybill.rent,"hand delivery"):return false
			await frames(8)
			await capture("orders_lifted_"+str(n))
		click()
		await frames(3)
		if not check(g.auto_walk,"autopilot"):return false
		if n==4:
			for j in 2400:
				if g.pos.x< -58. or not g.auto_walk:break
				await frames(1)
			await capture("orders_wutong")
		if n==1:
			for j in 400:
				if g.pos.x> -5. or not g.auto_walk:break
				await frames(1)
			await capture("orders_driving")
		await idle()
		if not bill_ok(n,before,jobs):return false
		if n==4 and not check(g.pos.distance_to(Vector3(-71,0,-31))<1.85,"apartment entrance"):return false
		await frames(8)
		await capture("orders_receipt_"+str(n))
	for n in [2,3]:
		if not await garage_delivery(n):return false
	var ok=check(g.book.jobs==initial+5,"five completed orders")
	if ok and not failed:print("ORDER_PASS jobs=",g.book.jobs," cash=",g.book.money)
	return ok and not failed

