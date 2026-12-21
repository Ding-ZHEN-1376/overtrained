extends "res://qa_inputs.gd"
# Set up the last punch at each height. Also face the tower from multiple sides.
func run():
	g.book.levels[3]=216.
	g.book.levels[5]=91.
	g.book.fat=9.
	for rank in 5:
		g.book.tall=rank
		for n in 3:
			g.stage=6
			g.power=612
			g.collapse=-1.
			g.holdoff=false
			g.levels[0].show()
			for j in g.levels.size():
				g.levels[j].position=Vector3(0,4.*j,-125)
				g.levels[j].rotation=Vector3.ZERO
			g.pos=Vector3(0,0,-125)+Vector3.BACK.rotated(Vector3.UP,[0.,-.47,.41][n] if rank!=4 else [PI/2.,-PI/2.,0.][n])*24.
			g.yaw=atan2(g.pos.x,g.pos.z+125.)
			g.pitch=-.01
			g.measure(1.)
			g.set_view(n,false)
			await wait(8)
			check(g.near_id==6,"within reach")
			click()
			for j in 25:
				if g.collapse>=0.:break
				await wait(1)
			check(g.collapse>=0. and g.stage==7,"last punch")
			var nearest=INF
			for j in 100:
				await wait(1)
				var dist=g.cam.position.distance_to(g.pos+Vector3.UP*g.size)/g.size
				if g.collapse>.39 and g.collapse<2.32:
					nearest=minf(nearest,dist)
					check(g.hero.visible and not g.viewmodel.visible,"external angle")
					check(dist>2.14,"torso clearance "+str([g.cam.position,dist,g.collapse,g.size,g.traffic.party,g.collapse_axis]))
					check(g.cam.is_position_in_frustum(g.pos+Vector3.UP*g.size),"body framing")
					check(g.cam.is_position_in_frustum(g.base[6].origin+Vector3.UP*8.),"floor framing")
				if j in [15,47,66] and (rank==4 or n==2):await shot("fall_%d_%d_%d"%[rank,n,j])
			check(g.view_mode==n and g.collapse>=3.15 and g.fp==(n==0) and g.hero.visible==(n!=0),"return to chosen mode")
			print("TOWER_PASS ",rank," ",n," clearance=",nearest)
	print("SKYLINE_PASS 15")
	return not failed
