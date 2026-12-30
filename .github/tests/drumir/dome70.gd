extends "tower69.gd"

const Portal=preload("res://saga/portal70.gd")
var look70:=0
var outcomes70:=[]

func shot70(label:String,side:int):
	if not failed.is_empty():return
	look70+=1
	await take("memory-lun-portal-"+label+str(side))

func arm70(side:int):
	if not failed.is_empty():return
	await inside_walk("exit")
	var key:String=Portal.SITES[side]
	var other:String=Portal.SITES[1-side]
	if not ok(l.kind=="city" and l.sites.has(key) and l.sites.has(other),"two locations under the dome"):return
	await venue(key)
	await press("saga_plaza_portal_lead")
	if not ok(not g.saga.ready(),"can't send the column before preparing the route"):return
	await press("saga_plaza_portal_strap" if side==0 else "saga_plaza_portal_turn")
	if not ok(Portal.value(g.saga,side)==1,"first part of the rescue"):return
	await press("saga_trace")
	await press("saga_close")
	await venue("dungeon")
	if not ok(l.kind=="dungeon" and l.level==0,"separate descent for the shield"):return
	if side==0:
		await crossing_inside("chest")
	else:
		await inside_walk("fit34_pass")
		await press("saga_fit_left")
		await press("saga_fit_wedge")
	await inside_walk("fit34_work")
	await press("saga_fit_pin")
	await press("saga_fit_pull")
	if not ok(not g.saga.ready() and g.saga.fittings.bundle(g.saga)[1]==0,"would tear the felt"):return
	await press("saga_fit_cover")
	await shot70("felt",side)
	await portable67()
	await inside_walk("fit34_work")
	if not ok(g.saga.fittings.bundle(g.saga)[1]==1,"wet cloth survives transfer"):return
	await press("saga_fit_pin")
	await press("saga_fit_pull")
	if not ok(g.saga.ready(),"rescued the felt"):return
	await press("saga_care" if side==0 else "saga_watch")
	await press("saga_close")
	await inside_walk("exit")
	await venue(key)
	if not ok(Portal.value(g.saga,side)==1 and not g.saga.ready(),"work on the square retained"):return
	await press("saga_plaza_portal_lever" if side==0 else "saga_plaza_portal_turn")
	await shot70("before",side)
	await press("saga_plaza_portal_lead")
	if not ok(g.saga.main_count==0 and g.saga.ready() and g.saga.witness.history[Portal.KEY]==[7,"city",side],"route rather than arbitrary kills"):return
	await press("saga_pick"+str(side))
	if not ok(g.saga.receipt and g.saga.traces.get(70)==side,"both outcomes signed"):return
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit(key)
	if not ok(g.saga.current()==71 and not l.sites.has(other) and g.notice==Portal.RESULT[side],"the new approach stays marked"):return
	outcomes70.append(g.saga.echo(71))
	await shot70("return",side)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await route68(side)
		await drain69(side)
		await assault69(side)
		await arm70(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(outcomes70.size()==2 and outcomes70[0]!=outcomes70[1] and look70==6,"her next chapter changed with both routes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"paired portraits and game views")
	print("DOME70 ",count," checks ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
