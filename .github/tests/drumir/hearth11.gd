extends "log28.gd"
const Pier=preload("pier28.gd")
const CRAFT="wander28_craft_"
const DOCK="wander28_pier_"

func shot(name:String):
	if not OS.has_environment("HEARTH_SHOTS"):return
	await process_frame
	await RenderingServer.frame_post_draw
	var file:=OS.get_environment("HEARTH_SHOTS").path_join(name+".png")
	verify(root.get_texture().get_image().save_png(file)==OK,"capture "+name)

func berth():
	w.refresh()
	await process_frame
	await process_frame
	verify(w.focus==a.pier.KEYS[0],"at dock")
	await press("world_use")
	verify(a.scene==13 and g.page=="wander28","dock camera")

func order(mark:int,carry:bool):
	on_bank=false
	var tag:="seam" if mark==1 else "pour"
	var bench:=Site.BENCH if mark==1 else Site.KILN
	root.size=(Vector2i(1152,648) if OS.has_environment("HEARTH_SHOTS") else Vector2i(2400,1080)) if carry else Vector2i(640,360)
	path="user://hearth_%d.cfg"%Time.get_ticks_usec()
	await start()
	g.display16.adaptive=false
	g.quality=mark-1+2*int(carry)
	g.draft.preset()
	g.command("enter")
	g.muted=true
	await press("world_open")
	tick(6)
	outside=w.root
	on_bank=true
	v=a.village
	trail()
	if not failures.is_empty():return
	# Stage the old bell result, then the conversation reward (log28 covers both).
	v.evidence=3
	v.die=3
	v.stitches=4
	v.ending=mark
	v.day=g.watch.day()
	a.rebuild()
	tick(6)
	verify(v.house.craft==0 and not v.fourth.available(a),"only sign changes today")
	g.watch.elapsed+=480.
	tick(6)
	verify(v.house.craft==mark and not v.house._token.visible,"new work after dawn")
	v.promised=1+int(carry)
	v.paid=true
	var silver:int=g.town.data.silver
	g.command(CRAFT+"left")
	g.command(CRAFT+"west")
	verify(not v.fourth.progress and v.fourth.fill==[0,0,0],"no remote work")
	steer(HOME)
	steer(HOME+(Vector2(-1.30,-.74) if mark==1 else Vector2(1.28,-1.15)))
	await inspect_room(bench)
	if not failures.is_empty():return
	verify(v.fourth.active,"work offered")
	g.command(CRAFT+"carry")
	verify(not v.fourth.state,"cannot deliver early")
	if mark==1:
		await press(CRAFT+"right")
		verify(not v.fourth.progress and a.note!="","bad stitch")
		await press(CRAFT+"left")
		await press(CRAFT+"undo")
		verify(not v.fourth.progress,"undo stitch")
		await press(CRAFT+"left")
	else:
		await press(CRAFT+"west")
		await press(CRAFT+"east")
		verify(v.fourth.fill==[1,2,1] and a.note!="","overflow")
		await press(CRAFT+"empty")
		verify(v.fourth.fill==[0,0,0],"drain")
		await press(CRAFT+"west")
	if carry:await shot(tag+"-work")
	await press("wander28_back")
	await wake(false)
	verify(v.fourth.progress==1 if mark==1 else v.fourth.fill==[1,1,0],"resumable work")
	await inspect_room(bench)
	if not failures.is_empty():return
	for op in (["right","right","left"] if mark==1 else ["outer","outer"]):await press(CRAFT+op)
	verify(v.fourth.ready(mark) and not v.fourth.state and v.house._token.visible,"ready to give")
	if carry:await shot(tag+"-ready")
	await press("wander28_back")
	await wake(true)
	verify(v.fourth.ready(mark) and v.house._token.visible,"item in transfer")
	await inspect_room(bench)
	if not failures.is_empty():return
	var pick:=CRAFT+("carry" if carry else "home")
	await press(CRAFT+("home" if carry else "carry"))
	verify(not v.fourth.state and v.fourth.pending!=0,"choice awaits confirmation")
	await press(CRAFT+"change")
	verify(not v.fourth.state and not v.fourth.pending,"can reconsider")
	var button:Rect2=g.hud.zones[pick]
	await press(pick)
	g.command(pick)
	verify(not v.fourth.state and not button.intersects(g.hud.zones[CRAFT+"confirm"]),"double tap safe")
	await press(CRAFT+"confirm")
	g.command(CRAFT+("home" if carry else "carry"))
	g.command(DOCK+"deliver")
	verify(v.fourth.state==(2 if carry else 1) and v.house._token.visible!=carry,"one decision")
	if not carry:await shot(tag+"-home")
	await press("wander28_memory")
	verify(not v.fourth.active and v.evidence==3,"old clue")
	await press("wander28_return")
	await press("wander28_back")
	await wake(false)
	verify(v.fourth.state==(2 if carry else 1) and v.house._token.visible!=carry,"saved decision")
	verify(v.promised==1+int(carry) and v.paid and g.town.data.silver==silver,"family reward unchanged")
	if carry:
		await process_frame
		await process_frame
		tick(4)
		# The road to the coast crosses hostile territory after the shallows.
		on_bank=false
		steer(HOME)
		for p in Pier.WAY.slice(0,-1):
			steer(p)
			verify(w.active and w.root==outside and not w.sail() and g.hp>0,"on foot along the shore")
			if not failures.is_empty():return
		steer(Pier.PIER)
		await berth()
		if not failures.is_empty():return
		g.command(DOCK+"deliver")
		verify(v.fourth.state==2 and not a.pier.keepsake.visible,"requires a repaired landing")
		await press(DOCK+("cloth" if mark==1 else "iron"))
		for op in Pier.SOLVES[mark]:await press(DOCK+op)
		verify(a.pier.repair==mark and v.fourth.state==2,"parcel still in pack")
		verify("крайней доске" in v.hint(a),"delivery hint after repair")
		await press(DOCK+"deliver")
		verify(v.fourth.state==3 and a.pier.keepsake.visible,"parcel on pier")
		var box:AABB=a.pier.keepsake.transform*a.pier.keepsake.mesh.get_aabb()
		verify(box.end.x<1.84 and box.position.x>1.08 and box.position.z>3.62 and box.end.z<4.76,"parcel clear of windlass and mooring")
		await shot(tag+"-dock")
		await press("wander28_back")
		await wake(false)
		await berth()
		g.command(DOCK+"deliver")
		verify(not g.hud.zones.has(DOCK+"deliver") and v.fourth.state==3 and a.pier.keepsake.visible,"no duplicate delivery")
		verify(a.pier.repair==mark and not a.pier.answer and not a.pier.paid,"sibling quest independent")
		await press("wander28_back")
	print("HEARTH ",tag," ",root.size," state ",v.fourth.state," position ",w.pos()," ticks ",steps)
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func run():
	for mark in [1,2]:
		for carry in [false,true]:
			await order(mark,carry)
			if not failures.is_empty():break
		if not failures.is_empty():break
	terrain.free()
	print("HEARTH11 ",checks," checks, ",failures.size()," failures")
	quit(int(not failures.is_empty()))
