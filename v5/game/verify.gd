extends "res://qa_inputs.gd"
var plan
func _ready():
	var args=OS.get_cmdline_user_args()
	dest=args[1]
	plan=args[2]
	begin.call_deferred()
func begin():
	await wait(8)
	print("VIEW ",get_viewport().get_final_transform()," ",DisplayServer.window_get_size())
	if g.page=="intro":
		await shot("welcome")
		if plan=="demo":
			print("CLIP title ",Engine.get_process_frames())
			await wait(45)
		click(1,911,579)
		await wait(6)
		await shot("arrival")
	var names={"orders":"dispatch","district":"district","iron":"iron","traffic":"traffic","views":"views","free":"free","reach":"reach","giant":"giant","circuit":"circuit","demo":"demo"}
	names["skyline"]="skyline"
	var q=load("res://qa_"+names.get(plan,"journey")+".gd").new()
	q.g=g
	q.dest=dest
	if q is Node:add_child(q)
	var ok=await q.run()
	if not is_inside_tree():return
	if not ok:print("QA_FAIL ",plan)
	get_tree().quit(0 if ok else 2)
