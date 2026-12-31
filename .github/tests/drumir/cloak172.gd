extends "dispatch171.gd"

const Cloak172=preload("res://saga/cloak172.gd")

func dispatch171(side:int):
	await super.dispatch171(side)
	if failed.is_empty():await cloak172(side)

func reach172(trace:bool)->bool:
	var keys:=Cloak172.SITES
	var j:=3 if trace else 0
	if not ok(Cloak172.room(l)==(689 if trace else 688) and Cloak172.live(g.saga) and not l.sites.has("fit34_work"),"work at the quay "+str([l.kind,l.sites.keys(),g.page])):return false
	for k in keys.slice(j,j+3):
		if not ok(l.sites.has(k),"installed "+k):return false
		var at:Vector2=l.sites[k].pos
		if not ok(l.valid(at,.42) and not l.nav.plan(l._pos(),at).is_empty(),"path to "+k):return false
		for other in l.sites:
			if other!=k and not ok(at.distance_to(l.sites[other].pos)>=1.85,"gap "+k+" to "+other):return false
	return true

func buckle172(side:int):
	var keys:=Cloak172.SITES
	if g.page!="saga":await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if l.kind=="dungeon":await venue("exit")
	if not ok(l.kind=="city" and l.saga_site()=="forge","walk to the smith "+l.saga_site()):return
	await venue("forge")
	if not reach172(true):return
	await station151(keys[3])
	if not ok(not Cloak172.stage(g.saga,689) and not g.saga.ready(),"buckle alone grants no credit"):return
	await station151(keys[4+side])
	await portable67()
	if not failed.is_empty():return
	if not ok(l.near(keys[4+side]) and Cloak172.stage(g.saga,689)==1+side*2,"DR34 remembers the belt or bait"):return
	if side:
		for j in 4:await station151(keys[5])
		if not ok(not Cloak172.stage(g.saga,689) and not g.saga.ready(),"overload releases belt"):return
		for j in 4:await station151(keys[5])
		if not ok(Cloak172.stage(g.saga,689)==6 and l.saga_site()==keys[3],"three weights on the belt"):return
	else:
		await station151(keys[3])
		if not ok(Cloak172.stage(g.saga,689)==2 and l.saga_site()==keys[4],"carry animal to basket"):return
	await view159("cloak172-buckle-"+str(side))
	await station151(keys[4-side])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(689)==[21,"forge",side] and not g.saga.witness.progress.has(689),"clasp solved in the forge "+g.notice):return
	var spot:Vector2=l._pos()
	var cash:int=g.town.data.silver
	# Choose the opposite testimony. It must not rewrite the physical work.
	await press("saga_care" if side else "saga_watch")
	if not ok(g.saga.decision==1-side and g.saga.witness.history.get(689)==[21,"forge",side] and not g.saga.tracing and g.saga.paid==172 and g.town.data.silver==cash and spot.distance_to(l._pos())<.2,"testimony in place"):return
	if not g.saga.ready():
		await press("saga_close")
		await venue("exit")

func lining172(side:int):
	var keys:=Cloak172.SITES
	if not ok(l.kind=="city" and l.saga_site()=="dungeon","walk to the hatch "+l.saga_site()):return
	await venue("dungeon")
	if not reach172(false):return
	if not ok(l.saga_site()=="chest","locate the cloak"):return
	await use130(keys[0])
	if not ok(not Cloak172.stage(g.saga),"no wringing before opening the chest"):return
	await use130("chest")
	if not ok(l.done("chest") and not g.saga.ready() and l.saga_site()==keys[0],"loot alone does not answer Astra"):return
	await use130(keys[2*side])
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("chest") and l.near(keys[2*side]) and Cloak172.stage(g.saga)==1+2*side,"DR34 after wringing or taking bowl"):return
	if side:
		await use130(keys[1])
		if not ok(Cloak172.stage(g.saga)==3 and not g.saga.ready(),"no cutting above an empty tray"):return
		await use130(keys[0])
		if not ok(Cloak172.stage(g.saga)==5,"teeth marks spare a turn"):return
		await use130(keys[0])
		if not ok(Cloak172.stage(g.saga)==4,"lining can turn away"):return
		await use130(keys[0])
	else:
		await use130(keys[1])
		await use130(keys[1])
		if not ok(Cloak172.stage(g.saga)==1,"early removal stays damp"):return
		await use130(keys[1])
		for j in 330:frame_inside()
		if not ok(not Cloak172.stage(g.saga) and not g.saga.ready(),"late removal requires fresh wringing"):return
		await use130(keys[0])
		await use130(keys[1])
		for j in 60:frame_inside()
		var progress:=Cloak172.stage(g.saga)
		if not ok(progress>Cloak172.HEAT and progress<Cloak172.DRY,"heating the cloak"):return
		await press("pause")
		await press("resume")
		await portable67()
		if not failed.is_empty():return
		if not ok(l.near(keys[1]) and Cloak172.stage(g.saga)==progress,"same drying time after DR34"):return
		for j in 90:frame_inside()
		if not ok(Cloak172.stage(g.saga)>=Cloak172.DRY and l.sites[keys[1]].title=="Снять сухой плащ","steam is gone"):return
		await use130(keys[1])
		if not ok(Cloak172.stage(g.saga)==2,"take dry cloak"):return
	if not ok(not g.saga.ready() and l.saga_site()==keys[2-side],"last action still needed"):return
	await view159("cloak172-hem-"+str(side))
	await use130(keys[2-side])
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(688)==[21,"dungeon",side] and not g.saga.witness.progress.has(688),"Astra's cloak "+g.notice):return

func cloak172(side:int):
	if not ok(l.active and l.kind=="city" and l.region==7 and g.saga.current()==172 and Cloak172.live(g.saga),"start in Frontier"):return
	await venue("exit")
	await road(Vector2(-80,245),"Quay approach")
	await road(w.center(21)+l.DOOR,"Foam quay","door21")
	if not failed.is_empty():return
	if not ok(l.active and l.region==21 and l.kind=="city" and w.travel_target==null,"enter the port by the map"):return
	for trace in [bool(side),not bool(side)]:
		if trace:await buckle172(1-side)
		else:await lining172(side)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","physical outcome is final"):return
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(172)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==173 and g.saga.answers[172]==side and g.town.data.silver==due and l._pos().distance_to(spot)<.2,"single payment where the work ends"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(g.saga.traces.get(172)==side and g.saga.echo(173)==Cloak172.AFTER[side]+" "+Cloak172.SIGNS[1-side],"reports preserve both findings independently of testimony"):return
	await venue("exit")
	for room in ["forge","dungeon"]:
		await venue(room)
		if not failed.is_empty():return
		if room=="forge":await station151(Cloak172.SITES[3])
		else:await use130(Cloak172.SITES[2])
		await view159("cloak172-return-"+room+"-"+str(side))
		if not ok(g.saga.current()==173 and g.town.data.silver==due and g.notice==(Cloak172.SIGNS[1-side] if room=="forge" else Cloak172.AFTER[side]),"revisit "+room+" "+g.notice):return
		await venue("exit")
	if not ok(l.active and l.region==21 and l.kind=="city" and g.saga.current()==173 and not g.saga.ready(),"same city, still owe the gatekeeper"):return
	print("CLOAK172 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
