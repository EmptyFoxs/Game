extends "road151.gd"

const Relief151=preload("res://saga/relief151.gd")
const BLOCK151:="relief151_block"
const JOBS151:=["relief151_shield","relief151_shift"]
var returns151:=[]

func work151()->int:return int(g.saga.witness.progress.get(604,0))

func station151(key:String):
	if not failed.is_empty():return
	if not ok(l.active and l.sites.has(key),"station "+key):return
	var room:Node=l.root
	await menu_action("guide_walk:"+key)
	if not failed.is_empty():return
	for i in 1200:
		if not ok(l.active and l.root==room and not g.siege.active and not l.danger(),"stay in the quarter without battle"):return
		if g.page!="" or (l.trail.is_empty() and l.target==""):break
		frame_inside()
	ok(l.near(key),"reach "+key+" on foot")

func relief151(origin:int):
	if not failed.is_empty():return
	# Disobey the suggested order on both routes. The verdict must follow the work.
	var side:=1-origin
	var point:Vector2=l._pos()
	var room:Node=l.root
	await press("guide_siege")
	if not ok(l.active and l.root==room and l._pos().distance_to(point)<.15 and l.kind=="city" and l.region==2 and not g.siege.active and g.page=="","briefing starts work in place"):return
	if not ok(work151()==1 and not g.saga.ready() and l.sites.has_all(JOBS151+[BLOCK151]),"three stations after accepting"):return
	var positions:=[]
	for k in JOBS151+[BLOCK151]:
		var p:Vector2=l.sites[k].pos
		if not ok(l.valid(p,.42) and l.sites[k].node.is_visible_in_tree() and not l.nav.plan(l.data.start,p).is_empty(),"accessible "+k):return
		for prev in positions:
			if not ok(p.distance_to(prev)>2.18,"separate stations"):return
		positions.append(p)
	var first:String=JOBS151[side]
	var last:String=JOBS151[1-side]
	if not ok(l.saga_site()==JOBS151[origin] and Relief151.left(work151())==90,"opening recommendation and time"):return
	if side==0:
		await station151(BLOCK151)
		if not ok(work151()==3,"take the block"):return
		await station151(BLOCK151)
		if not ok(work151()==1,"return before use"):return
		await station151(BLOCK151)
		if not ok(work151()==3,"pick up again"):return
	await station151(first)
	var expected:=21 if side==0 else 9
	if not ok(work151()==expected and not g.saga.ready() and not g.saga.witness.history.has(604),"first job only"):return
	await transfer151(origin,true)
	if not failed.is_empty():return
	if not ok(work151()==expected and not g.siege.active,"work and block survive DR34"):return
	if not ok(Relief151.left(work151())==(30 if side else 60) and l.saga_site()==(BLOCK151 if side else last),"actual cost and remaining route"):return
	if side:
		await station151(last)
		if not ok(work151()==9 and not g.saga.ready() and g.page=="" and not g.saga.witness.history.has(604),"60 + 50 exceeds 90, no partial debit"):return
		await station151(BLOCK151)
		if not ok(work151()==11,"reserve block for the second job"):return
		await transfer151(origin,true)
		if not failed.is_empty():return
		if not ok(work151()==11,"carried block survives transfer"):return
	elif l.sites.has(BLOCK151):
		await station151(BLOCK151)
		if not ok(work151()==21,"spent block cannot be reclaimed"):return
	await station151(last)
	var outcome:=[2,"city",side]
	if not ok(g.page=="saga" and g.saga.ready() and not g.saga.witness.progress.has(604) and g.saga.witness.history.get(604)==outcome,"physical choice settles the watch"):return
	point=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(151)
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==152 and g.saga.paid==152 and g.town.data.silver==due and l._pos().distance_to(point)<.15,"one payment without warp"):return
	await venue("exit")
	if not ok(w.active and not l.active and w.pos().distance_to(w.center(2)+l.DOOR)<4.,"exit via Bone Keep gate"):return
	await road(w.center(2)+l.DOOR,"return to the watch","door2")
	if not ok(l.active and l.region==2 and l.kind=="city" and l.sites.has_all(JOBS151) and g.saga.witness.history.get(604)==outcome,"changed stations on return"):return
	var shapes:=[]
	var money:int=g.town.data.silver
	for k in JOBS151:
		await station151(k)
		if not ok(g.notice==Relief151.AFTER[side] and g.page=="" and g.town.data.silver==money and g.saga.paid==152 and not g.saga.witness.progress.has(604),"no double payment at "+k):return
		shapes.append(hash(l.sites[k].node.mesh.get_faces()))
	returns151.append(shapes)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await opening150(side)
		await crypt150(side)
		await journey151(side)
		await relief151(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(returns151.size()==2 and returns151[0][0]!=returns151[1][0] and returns151[0][1]!=returns151[1][1],"different physical results despite identical book choices")
	print("RELIEF151 ",count," checks ",length_m," m ",local_steps," local steps ",reloads," DR34 ",taps," taps ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
