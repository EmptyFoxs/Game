extends "star174.gd"

const Crew175=preload("res://saga/crew175.gd")

func star174(side:int):
	await super.star174(side)
	if failed.is_empty():await crew175(side)

func quay175(from_index:int)->bool:
	for key in Crew175.SITES.slice(from_index,from_index+3):
		if not ok(l.sites.has(key),"place "+key):return false
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"reach "+key):return false
		for k in l.sites:
			if l.kind=="city" and (k.begins_with("neighbor_") or k.begins_with("guard") or k.begins_with("citizen") or k=="merchant1"):continue
			if k!=key and not ok(l.sites[k].pos.distance_to(p)>1.85,"overlap "+key+" "+k):return false
	return true

func boards175(side:int):
	var keys:=Crew175.SITES
	if g.page!="saga":await menu_action("guide_saga")
	var spot:Vector2=l._pos()
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(l.kind=="city" and l._pos().distance_to(spot)<.2 and l.saga_site()=="dungeon","go down by hand "+l.saga_site()):return
	await venue("dungeon")
	if not failed.is_empty():return
	if not ok(l.under_city and l.kind=="dungeon" and not l.level and not l.sites.has("fit34_work") and l.sites.has_all(Cloak172.SITES.slice(0,3)) and l.sites.has_all(Dive173.SITES),"same hall, no new prism"):return
	if not quay175(3):return
	if not l.done("chest"):
		await use130(keys[3])
		if not ok(not Crew175.stage(g.saga,701) and not g.saga.ready(),"must open real chest"):return
		await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[3],"opening chest alone gives no credit"):return
	await use130(keys[4])
	if not ok(not Crew175.stage(g.saga,701) and not g.saga.ready(),"need either scales or calipers"):return
	var first:String=keys[5 if side else 3]
	await use130(first)
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(first) and Crew175.stage(g.saga,701)==(3 if side else 1),"tool restored in shelter"):return
	await use130(keys[5 if side else 4])
	if not ok(Crew175.stage(g.saga,701)==(4 if side else 2) and not g.saga.ready(),"find the right tooth spacing or overlap"):return
	await view159("crew175-trace-"+str(side))
	await use130(keys[4 if side else 3])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(701)==[21,"dungeon",side] and not Crew175.stage(g.saga,701),"the shipwright keeps the work"):return
	var cash:int=g.town.data.silver
	spot=l._pos()
	await press("saga_care" if side else "saga_watch")
	if not ok(not g.saga.tracing and g.saga.decision==1-side and g.town.data.silver==cash and spot.distance_to(l._pos())<.2,"independent decision and no teleport"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func katya175(side:int):
	var keys:=Crew175.SITES
	if side:
		await venue(g.saga.accounts.witness(175))
		await press("life_back")
	await venue("companion")
	await press("talk34_read" if side else "talk34_private")
	if not ok(g.page=="saga" and g.saga.accounts.told.get(175)==side and not g.saga.ready() and Crew175.stage(g.saga)==1,"interview does not settle the vow"):return
	await press("saga_close")
	if not quay175(0):return
	await station151(keys[1])
	if not ok(Crew175.stage(g.saga)==1 and not g.saga.ready(),"landing alone has no meaning"):return
	await station151(keys[2 if side else 0])
	if not ok(Crew175.stage(g.saga)==(5 if side else 2),"prepare the rubbing or lower plank"):return
	await portable67()
	if not failed.is_empty():return
	if not ok(Crew175.stage(g.saga)==(5 if side else 2) and l.near(keys[2 if side else 0]),"return to the same timber"):return
	if not side:
		await station151(keys[1])
		if Crew175.stage(g.saga)==2:
			for j in 260:
				if l.sites[keys[1]].low:break
				frame_inside()
			await station151(keys[1])
		if not ok(Crew175.stage(g.saga)==3 and not g.saga.ready(),"plank secured at low tide"):return
	await view159("crew175-raft-"+str(side))
	await station151(keys[2 if side else 0])
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(700)==[21,"city",side] and not Crew175.stage(g.saga),"rescue or find Andrei's mark"):return

func crew175(side:int):
	if not ok(l.active and l.region==21 and l.kind=="city" and g.saga.current()==175 and Crew175.live(g.saga),"begin at the quay"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await boards175(side)
		else:await katya175(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","keep the physical choice"):return
	var p:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(175)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==176 and g.saga.answers[175]==side and g.town.data.silver==due and l._pos().distance_to(p)<.2,"one reward in place"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.current()==176 and g.saga.traces.get(175)==1-side and g.saga.echo(176)==Crew175.AFTER[side]+" "+Crew175.SIGNS[side],"keep the vow and the public report separately"):return
	if l.kind=="city":await venue("dungeon")
	await use130(Crew175.SITES[3])
	if not ok(g.notice==Crew175.SIGNS[side] and g.town.data.silver==due,"return to scale "+g.notice):return
	await venue("exit")
	await station151(Crew175.SITES[1])
	await view159("crew175-bank-"+str(side))
	if not ok(l.kind=="city" and g.notice==Crew175.AFTER[side] and g.town.data.silver==due and not g.saga.ready(),"see the crew again "+g.notice):return
	print("CREW175 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
