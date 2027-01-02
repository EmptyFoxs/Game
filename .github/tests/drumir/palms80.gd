extends "parcel79.gd"

const Palms=preload("res://saga/palms80.gd")
var return_lines:=[]

func marble(side:int):
	var here:Vector2=l._pos()
	var previous:=Palms.mask(g.saga.witness)
	await menu_action("guide_saga")
	await press("saga_trace")
	await press("saga_close")
	if not ok(l._pos().distance_to(here)<.1 and l.sites.has_all(Palms.TOOLS) and not l.sites.has(Palms.SITES[0]),"switch on foot to the carver"):return
	await revisit(Palms.TOOLS[side])
	await revisit(Palms.TOOLS[side])
	if not ok(Palms.tools(g.saga)==1<<side,"no duplicate pickup"):return
	await transfer_arha()
	if not ok(l.saga_site()==Palms.TOOLS[1-side] and l.sites[Palms.TOOLS[side]].seen,"other station remains reachable"):return
	if side:await revisit(Palms.TOOLS[0])
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_cool")
	if not ok(not g.saga.ready() and g.saga.plaza.problem!="","water before impression rejected"):return
	await press("saga_plaza_imprint")
	if not side:
		await press("saga_plaza_cool")
		if not ok(not g.saga.ready() and Palms.tools(g.saga)==5,"mould alone cannot free sign"):return
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	await transfer_arha()
	if not side:await revisit(Palms.TOOLS[1])
	if not ok(Palms.tools(g.saga)==7 and l.saga_site()=="landmark","return to the seam"):return
	await venue("landmark")
	await press("guide_saga")
	await press("saga_plaza_cool")
	if not ok(g.saga.ready() and not l.sites.has(Palms.TOOLS[0]),"fragment extracted in person"):return
	await press("saga_watch" if side==0 else "saga_care")
	await press("saga_close")
	if g.page=="district":await press("guide_back")
	if not ok(Palms.mask(g.saga.witness)==previous and g.saga.decision==1-side and l.sites.has_all(Palms.SITES),"resume the earlier inscription"):return

func play80(side:int):
	await road(w.center(35)+Vector2(6.,11.),"Statue City road")
	await road(w.center(35)+l.DOOR,"Statue City gate","door35")
	if not ok(l.region==35 and l.kind=="city" and not g.saga.ready(),"the gates do not grant the message"):return
	if not ok(l.sites.has_all(Palms.SITES) and l.sites.witness34.case_id==Palms.KEY,"four physical signs and a separate desk"):return
	var places:Array[Vector2]=[]
	for key in Palms.SITES:
		var p:Vector2=l.sites[key].pos
		for old in places:
			if not ok(old.distance_to(p)>2.3,"separate approach"):return
		if not ok(p.distance_to(l.sites.witness34.pos)>2.2,"desk separate from signs"):return
		places.append(p)
	await venue("witness34")
	await press("saga_sign_arrange")
	if not ok(not g.saga.ready() and not g.saga.witness.notice.is_empty(),"unfinished message rejected"):return
	await press("saga_close")
	var order:=[3,2,1,0] if side==0 else [1,0,3,2]
	await walk_sign(Palms.SITES[order[0]])
	if not ok(Palms.mask(g.saga.witness)==1<<order[0],"first piece credited once"):return
	await transfer_arha()
	if not ok(Palms.mask(g.saga.witness)==1<<order[0] and l.sites[Palms.SITES[order[0]]].seen,"checkpoint retained"):return
	await marble(side)
	if not failed.is_empty():return
	for i in order.slice(1):
		await walk_sign(Palms.SITES[i])
	if not ok(Palms.mask(g.saga.witness)==15 and not g.saga.ready(),"all four found before returning"):return
	await venue("witness34")
	await take("memory-lun-palms-board-"+str(side))
	await press("saga_sign_arrange")
	if not ok(g.saga.ready(),"assembled at the desk"):return
	for i in [3,0,1,2]:await press("saga_pick"+str(i))
	if not ok(g.saga.receipt and g.saga.paid==81,"restored the verse"):return
	await press("saga_next")
	await press("saga_close")
	await transfer_arha()
	if not ok(g.saga.traces.get(80)==1-side and g.saga.paid==81,"independent marble outcome recorded once"):return
	await revisit("witness34")
	if not ok(g.saga.echo(81)==Palms.REPORT[side] and g.notice==Palms.REPORT[side],"previous route changes the visible clue and its words"):return
	await take("memory-lun-palms-return-"+str(side))
	return_lines.append(g.notice)

func walk_sign(key:String):
	if not failed.is_empty():return
	await menu_action("guide_walk:"+key)
	for frame in 1500:
		if g.page!="" or (l.target=="" and l.trail.is_empty()):break
		frame_inside()
	ok(g.page=="" and l.sites[key].seen and Palms.mask(g.saga.witness)&(1<<Palms.SITES.find(key)),"arrive at and read %s (%s, %s, %s)"%[key,l.sites[key].pos,l.sites[key].seen,g.notice])

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://palms80_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 80:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=80
		g.saga.traces[79]=side
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(35)+Vector2(10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await play80(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if return_lines.size()!=2 or return_lines[0]==return_lines[1]:failed.append("different returns")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=4:failed.append("four rendered frames")
	print("PALMS80 ",count," checks ",length_m," m ",reloads," transfers ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
