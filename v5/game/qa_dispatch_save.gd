extends Node
# Standalone isolated QA entry. Reload the same QA scene after each save.
var g
var qa
var tree
var prev={}
func _ready():
	if not g.no_save or g.profile==g.SAVE:return
	run.call_deferred()
func frames(n=3):
	for i in n:await tree.process_frame
func tap(code):
	qa.input_key(code,true)
	qa.input_key(code,false)
func save_then_reload(next):
	tap(KEY_ESCAPE)
	await frames()
	var cfg=ConfigFile.new()
	if not qa.check(g.paused and not g.save_fail and cfg.load(g.profile)==OK,"saved "+next):
		tree.quit(2)
		return
	var payload=cfg.get_value("run","order",{})
	if g.freight>=0 and not qa.check(payload.has("idx") and payload.idx==g.freight,"order slot"):
		tree.quit(2)
		return
	if g.freight<0 and not qa.check(payload.is_empty(),"empty slot"):
		tree.quit(2)
		return
	tree.set_meta("bill",{"step":next,"pos":g.pos,"money":g.book.money,"jobs":g.book.jobs,"payload":payload})
	print("SAVE ",next," ",payload)
	tree.reload_current_scene()
func select(n):
	g.travel(102 if n in [2,3] else 103)
	await qa.idle()
	qa.click()
	await frames()
	qa.click([263,640,350,895,1017][n],513)
	await frames(4)
	qa.check(g.freight==n and g.waybill.phase=="park","park "+str(n))
func run():
	tree=get_tree()
	qa=load("res://qa_dispatch.gd").new()
	qa.g=g
	qa.dest=OS.get_cmdline_user_args()[1]
	add_child(qa)
	await frames(5)
	prev=tree.get_meta("bill",{"step":"start"})
	var checkpoint=prev.step
	if checkpoint!="start":
		var payload=prev.payload
		var money_ok=g.book.money==prev.money and g.book.jobs==prev.jobs
		if not qa.check(money_ok,"money persisted"):tree.quit(2);return
		if not payload.is_empty():
			if not qa.check(g.freight==payload.idx and g.waybill.phase==payload.phase and g.waybill.failed==payload.failed and absf(g.waybill.meters-payload.meters)<.01,"order restore"):tree.quit(2);return
			if not qa.check(g.pos.distance_to(prev.pos)<.14 and not g.auto_walk and g.obs.has(g.courier.contact),"placement"):tree.quit(2);return
			if not qa.check(g.courier.blocker.visible==(not g.waybill.rent and not g.waybill.whole),"obstacle"):tree.quit(2);return
			if g.waybill.phase=="drive" and not qa.check(g.courier.cabin.visible and not g.hero.visible,"cab visible"):tree.quit(2);return
		else:
			if not qa.check(g.freight<0 and g.waybill.is_empty(),"idle"):tree.quit(2);return
		print("RELOAD_OK ",checkpoint," money=",g.book.money," jobs=",g.book.jobs," pos=",g.pos)
	match checkpoint:
		"start":
			if g.page=="intro":qa.click()
			await frames()
			await select(1)
			await save_then_reload("accepted")
		"accepted":
			qa.click()
			await frames()
			await qa.idle()
			if not qa.check(g.courier.zone()=="tail","auto reached"):tree.quit(2);return
			await save_then_reload("pickup")
		"pickup":
			qa.click()
			await frames(4)
			if not qa.check(g.waybill.phase=="lift","lifting"):tree.quit(2);return
			await save_then_reload("mid_lift")
		"mid_lift":
			qa.click()
			await frames()
			await qa.idle()
			if not qa.check(g.waybill.failed and g.courier.zone()=="tail","failed"):tree.quit(2);return
			await save_then_reload("failed")
		"failed":
			qa.click()
			await frames()
			await qa.idle()
			qa.click()
			await frames()
			if not qa.check(g.waybill.phase=="drive","boarded"):tree.quit(2);return
			qa.input_key(KEY_W,true)
			for frame in 180:
				if g.waybill.meters>=2.36:break
				await frames(1)
			qa.input_key(KEY_W,false)
			await frames(4)
			await save_then_reload("road")
		"road":
			qa.click()
			await frames()
			for j in range(2600):
				if g.freight<0 or g.pos.distance_to(g.courier.goal)<3.8:break
				await frames(1)
			if not qa.check(g.freight==1 and g.pos.distance_to(g.courier.goal)<4.,"pre-delivery"):tree.quit(2);return
			await save_then_reload("almost")
		"almost":
			qa.click()
			await frames()
			await qa.idle()
			if not qa.check(g.freight<0 and g.book.money==18+g.last_slip.pay and g.book.jobs==1,"settle once"):tree.quit(2);return
			print("RESTORED_PAYMENT ",g.last_slip)
			await save_then_reload("settled")
		"settled":
			await select(4)
			qa.click()
			await frames()
			await qa.idle()
			qa.click()
			await frames()
			await qa.idle()
			if not qa.check(g.waybill.phase=="carry","carry"):tree.quit(2);return
			await save_then_reload("carrying")
		"carrying":
			qa.click()
			await frames()
			for j in range(3200):
				if g.freight<0 or g.pos.x< -57:break
				await frames(1)
			if not qa.check(g.freight==4 and g.pos.x< -57,"foot route"):tree.quit(2);return
			await save_then_reload("street")
		"street":
			qa.click()
			await frames()
			await qa.idle()
			if not qa.check(g.freight<0 and g.book.money==prev.money+110 and g.book.jobs==2,"settle on foot"):tree.quit(2);return
			await select(3)
			qa.click(640,360,2)
			await frames()
			if not qa.check(g.freight<0 and g.book.jobs==2,"cancel settled"):tree.quit(2);return
			await save_then_reload("cancelled")
		"cancelled":
			if not qa.check(g.freight<0 and g.book.jobs==2 and g.book.money==prev.money,"final"):tree.quit(2);return
			print("ORDER_RESTORE_PASS")
			tree.quit()

