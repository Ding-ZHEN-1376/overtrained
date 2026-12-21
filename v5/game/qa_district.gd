extends Node
# Static art review only. No progression credit. QA profile and main viewport.
var g
var dest
func run():
	g.hud_on=false
	g.paused=true
	g.ui.hide()
	g.hero.hide()
	g.viewmodel.hide()
	g.footprint.hide()
	g.spotlight.hide()
	g.marker.hide()
	for a in g.side:a[2].hide()
	for actor in g.citizens:actor[0].item.hide()
	g.env.fog_density=.00051
	for o in g.town.get_child(0).get_children()+g.town.get_node("Harbour").get_children():
		if o is GeometryInstance3D:o.visibility_range_end=0.
		if o is GeometryInstance3D:
			for c in o.get_children():
				if c is GeometryInstance3D:c.visibility_range_end=0.
	g.sun.directional_shadow_max_distance=350.
	var shots=[
	["district",Vector3(28,259,66),Vector3(-5,1,-65),43.],
	["aerial",Vector3(-113,150,69),Vector3(-3,0,-76),53.],
	["school",Vector3(-93,33,-90),Vector3(-72,4,-142),54.],
	["hospital",Vector3(-60,5.2,-54.2),Vector3(-77,8.6,-79),50.],
	["hall",Vector3(40,6.,-108),Vector3(45,6.1,-146),43.],
	["mall",Vector3(52,3.2,-52.7),Vector3(65,8.24,-78),55.],
	["lake",Vector3(127,23,-97),Vector3(100,1,-144),46.],
	["home",Vector3(-52,2.44,-31),Vector3(-73,3.29,-31),54.],
	["home_door",Vector3(-63.33,1.55,-31.59),Vector3(-71,2.,-31),58.],
	["river",Vector3(-143.48,2.62,-73),Vector3(-155,1,-105),65.],
	["cross",Vector3(1.89,1.68,-51.34),Vector3(-59,3.37,-60),67.],
	["door_out",Vector3(0,1.75,-13.65),Vector3(0,1.42,-44),75.],
	["gym",Vector3(4,3.26,-33),Vector3(0,5.33,-10),57.],
	["town",Vector3(-5,45,24),Vector3(3,7,-49),61.]
	]
	for row in shots:
		g.cam.position=row[1]
		g.cam.near=clampf(row[1].y*.02,.066,8.)
		g.cam.look_at(row[2])
		g.cam.fov=row[3]
		for k in 3:await get_tree().process_frame
		if DisplayServer.get_name()=="headless":continue
		await RenderingServer.frame_post_draw
		var err=get_viewport().get_texture().get_image().save_png(dest+"/"+row[0]+".png")
		if err!=OK:return false
	print("DISTRICT_PASS ",shots.size())
	return true
