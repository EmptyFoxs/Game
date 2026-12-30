extends "lathe74.gd"

const Mirror=preload("res://saga/mirror75.gd")

var exits75:=[]

func travel75(side:int):
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	if not ok(w.active,"Freetown gate behind the hero"):return
	if side==0:
		await road(Vector2(-584,26),"west path to Arha")
	else:
		await road(Vector2(-600,24),"rock road to Arha")
	await road(Vector2(-615,-45),"Arha along the cliffs")
	await road(w.center(13)+Vector2(-1,14),"Arha cave road")
	await road(w.center(13)+l.DEPTH,"Arha entrance","depth13")
	if not ok(l.active and l.region==13 and l.kind=="dungeon" and l.level==0,"real cave entrance"):return

func mirror75(side:int):
	if not failed.is_empty():return
	await travel75(side)
	await inside_walk("witness34")
	if not ok(l.sites.witness34.case_id==Mirror.KEY and Mirror.safe_passage(g.saga)==1-side,"past work selects the route"):return
	await press("saga_sign_lower")
	if not ok(g.saga.witness.progress.get(Mirror.KEY)==0,"shade shield first"):return
	await press("saga_sign_cover")
	await portable67()
	await inside_walk("witness34")
	if not ok(g.saga.witness.progress.get(Mirror.KEY)==1,"covered mirror after save"):return
	await press("saga_sign_lower")
	await press("saga_sign_right" if side else "saga_sign_left")
	if not ok(not g.saga.ready() and not l.sites.has(Mirror.PASSAGE),"unsafe corridor rejected"):return
	await take("memory-lun-mirror-shadow"+str(side))
	await press("saga_sign_left" if side else "saga_sign_right")
	if not ok(not g.saga.ready() and l.sites.has(Mirror.PASSAGE) and g.page=="","must walk to the mark"):return
	await portable67()
	var prev:Vector2=l._pos()
	if not ok(l.sites.has(Mirror.PASSAGE) and l.sites[Mirror.PASSAGE].side==1-side,"physical marker after reload"):return
	var goal:Vector2=l.sites[Mirror.PASSAGE].pos
	await take("memory-lun-mirror-mark"+str(side))

	await inside_walk(Mirror.PASSAGE)
	if not ok(g.saga.receipt and g.saga.paid==76 and l._pos().distance_to(prev)>1. and l._pos().distance_to(goal)<2.2,"arriving at the right side completes the chapter"):return
	await press("saga_next")
	await press("saga_close")
	await portable67()
	await revisit(Mirror.PASSAGE)
	if not ok(g.notice==Mirror.REPORT[side] and l.sites[Mirror.PASSAGE].result==side,"marks distinguish both returns"):return
	await take("memory-lun-mirror-return"+str(side))
	exits75.append(g.saga.echo(76))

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
		await crowd71(side)
		await arena71(side)
		await testimony72(side)
		await compare73(side)
		await work74(side)
		await mirror75(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(exits75.size()==2 and exits75[0]!=exits75[1],"two outcomes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==42,"forty-two frames")
	print("MIRROR75 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
