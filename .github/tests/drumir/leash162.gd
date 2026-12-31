extends "road162.gd"

# Keep the exact party and keeper receipt. The book must still offer the
# optional choice before the main answer. Leave on foot, one floor at a time.
const Cord162=preload("res://saga/leash162.gd")

func tone162(i:int,expected:int):
	if not failed.is_empty():return
	await use130(Cord162.SITES[i])
	ok(Cord162.stage(g.saga)==expected and not g.saga.ready(),"resonance %d expected %d got %d "%[i,expected,Cord162.stage(g.saga)]+g.notice)

func up162():
	if not failed.is_empty():return
	var level:int=l.level
	for attempt in 10:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:exit")
		for step in 1500:
			if not l.active or l.level!=level or l.danger() or g.page!="" or (l.target=="" and l.trail.is_empty()):break
			frame_inside()
		if not l.active or l.level!=level:break
	ok((level==0 and w.active and not l.active) or (level>0 and l.active and l.region==10 and l.level==level-1),"climb exactly one level "+str(level))

func free_pin(side:int):
	await super.free_pin(side)
	if not failed.is_empty():return
	var p:Vector2=l._pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	var keys:=Cord162.SITES
	if not ok(Cord162.live(g.saga) and Cord162.in_room(l) and l.sites.has_all(keys) and l._pos().distance_to(p)<.25 and l.saga_site()==keys[2],"tether after the keeper "+str(l.sites.keys())):return
	var target:=Cord162.taut(g.saga)
	var desired:=Cord162.pitch(g.saga)
	await tone162(0,0)
	await tone162(2,2)
	await tone162(2,0)
	await tone162(3,4)
	await tone162(3-target,0)
	if not failed.is_empty():return
	await tone162(3 if side else 1,4 if side else 1)
	var before:={}
	for key in keys:before[key]=l.sites[key].pos
	await portable67()
	if not failed.is_empty():return
	for key in keys:
		if not ok(l.sites.has(key) and before[key].distance_to(l.sites[key].pos)<.01,"same tether after DR34 "+key):return
	if side:
		if not ok(l.saga_site()==keys[target] and Cord162.stage(g.saga)==4,"keep correct line after save"):return
		await view159("leash-cut-"+str(target))
		await use130(keys[target])
	else:
		await tone162(desired-1,desired)
		if not ok(l.saga_site()==keys[0],"resonant horn"):return
		await view159("leash-echo-"+str(desired))
		await use130(keys[0])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(649)==[10,"dungeon",side] and not g.saga.witness.progress.has(649),"tether outcome before answer"):return
	var cash:int=g.town.data.silver
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.decision==1-side and g.saga.paid==162 and g.town.data.silver==cash,"keeper and reply independent"):return
	var due:int=cash+g.saga.silver(162)
	p=l._pos()
	for cmd in ["saga_pick0","saga_next","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==163 and l._pos().distance_to(p)<.2 and g.town.data.silver==due,"chapter 163 without relocation"):return
	await portable67()
	await use130(keys[0])
	if not ok(g.notice==Cord162.AFTER[side] and g.town.data.silver==due,"revisit tether"):return
	for j in 3:
		await up162()
		if not failed.is_empty():return
		if j==0:await portable67()
	if not ok(w.active and w.pos().distance_to(w.center(10)+l.DEPTH)<w.DIST and g.saga.witness.history.get(649)==[10,"dungeon",side] and g.saga.paid==163,"return to kiln entrance"):return
	print("LEASH162 ",side," target ",target," pitch ",desired," ",taps," taps ",reloads," DR34 ",w.pos())
