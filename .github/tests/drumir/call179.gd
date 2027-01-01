extends "ray178.gd"

const Call179=preload("res://saga/call179.gd")

func ray178(side:int):
	await super.ray178(side)
	if failed.is_empty():await call179(side)

func scratches179(side:int):
	if g.page!="saga":await menu_action("guide_saga")
	var start:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l._pos().distance_to(start)<.2 and g.saga.tracing and l.saga_site()=="landmark","seek the claw mark in person "+l.saga_site()):return
	await station151(Call179.SITES[2])
	if not ok(Call179.stage(g.saga,717)==0 and not g.saga.ready(),"no measure without the token"):return
	await station151("landmark")
	if not ok(Call179.stage(g.saga,717)==1 and not g.saga.ready(),"the scratches alone do not rescue anyone "+g.notice):return
	if side:
		await station151(Call179.SITES[2])
		await station151("landmark")
		if not ok(not g.saga.ready() and Call179.stage(g.saga,717)==2,"a lower mark cannot work"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Call179.stage(g.saga,717)==1+side,"token and height saved"):return
	if side:
		for j in range(1,Call179.notch(g.saga)):await station151(Call179.SITES[2])
		if not ok(l.saga_site()=="landmark","go back to the piling"):return
		await view159("scratch179-scale")
		await station151("landmark")
	else:
		await station151(Call179.SITES[1])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(717)==[21,"city",side],"height or porters "+g.notice):return
	var paid:int=g.town.data.silver
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and g.saga.paid==179 and g.town.data.silver==paid,"testimony without award"):return
	if not g.saga.ready():await press("saga_close")

# Aim the real touch stick along the tangent. Progress requires circling a
# point in the district. Repeating the use action at the drum won't turn it.
func circle179(target:int):
	var anchor:Vector2=l.sites[Call179.SITES[0]].pos
	finger(true)
	for step in 480:
		if Call179.stage(g.saga)>=target or not failed.is_empty():break
		var radius:Vector2=l._pos()-anchor
		var next:Vector2=anchor+radius.normalized().rotated(.49)*1.34
		var aim:Vector2=next-l._pos()
		var point:Vector3=g.hero.position+Vector3(aim.x,0.,aim.y)
		drag.position=stick.position+g.camera.unproject_position(g.hero.position).direction_to(g.camera.unproject_position(point))*72.
		g.hud._input(drag)
		frame_inside()
	finger(false)
	for i in 5:frame_inside()
	if not ok(Call179.stage(g.saga)>=target and l.near(Call179.SITES[0]),"turn capstan by hand "+str([l._pos(),anchor,Call179.stage(g.saga)])):return

func moor179(side:int):
	var key:String=Call179.SITES[side]
	await station151(key)
	if not failed.is_empty():return
	var start:=Call179.HORN if side else 1
	if not ok(Call179.stage(g.saga)==start and not g.saga.ready(),"take the bar or sound the horn"):return
	await station151(key)
	if not ok(Call179.stage(g.saga)==start and not g.saga.ready(),"duplicate touch can't complete the job"):return
	if not side:
		var z:float=l.sites[key].skiff.position.z
		circle179(2)
		if not ok(l.sites[key].skiff.position.z>z+.3,"the skiff moves with the ratchet"):return
	var progress:=Call179.stage(g.saga)
	await portable67()
	if not failed.is_empty():return
	if not ok(Call179.stage(g.saga)==progress and l.near(key),"resume the capstan or horn"):return
	if side:
		await station151(key)
		var item:Dictionary=l.sites[key]
		for i in 350:
			if item.title=="Ответить!":break
			frame_inside()
		if not ok(item.title=="Ответить!" and l.nearest()==key,"answer after the second interval "+str([item.title,l.nearest()])):return
		await view159("call179-echo")
		await press("nearby")
	else:
		if not ok(Call179.teeth(g.saga)==3,"the porters help"):return
		circle179(Call179.MOOR)
		await view159("call179-drum")
		await station151(key)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(716)==[21,"city",side],"rescue or range after real action "+g.notice):return

func call179(side:int):
	if not ok(w.active and g.page=="" and g.saga.current()==179 and not g.saga.ready(),"start on the western beach after the signal"):return
	await road(Vector2(-449.,240.),"Back east from the signal")
	await road(w.center(21)+l.DOOR,"Return to Penniy","door21")
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.active and l.region==21 and Call179.live(g.saga) and not g.saga.main_count and l.sites.has_all(Call179.SITES),"arrival alone is not mooring "+str(l.sites.keys())):return
	for key in Call179.SITES:
		var point:Vector2=l.sites[key].pos
		if not ok(l.valid(point,.42) and not l.nav.plan(l._pos(),point).is_empty(),"walk to "+key):return
	for trace in [not bool(side),bool(side)]:
		if trace:await scratches179(side)
		else:await moor179(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no second vow at the pier"):return
	var due:int=g.town.data.silver+g.saga.silver(179)
	var stay:Vector2=l._pos()
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==180 and g.saga.answers[179]==side and g.town.data.silver==due and stay.distance_to(l._pos())<.21,"one physical choice, one reward"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==180 and g.saga.traces.get(179)==1-side and g.saga.echo(180)==Call179.AFTER[side]+" "+Call179.SIGNS[side],"list and testimony in next book "+g.saga.echo(180)):return
	for i in [2,0]:
		await station151(Call179.SITES[i])
		if not ok(g.notice==(Call179.SIGNS[side] if i==2 else Call179.AFTER[side]) and g.town.data.silver==due,"return to the mooring without paying twice "+g.notice):return
	await view159("call179-list-"+str(side))
	print("CALL179 ",side," ",taps," taps ",reloads," DR34 ",snappedf(length_m,.01)," m")
