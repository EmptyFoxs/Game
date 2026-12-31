extends "beat166.gd"

const Shore167=preload("res://saga/shoring167.gd")

func tune166(side:int):
	await super.tune166(side)
	if failed.is_empty():await rescue167(side)

func shoring167(side:int,trace:bool):
	if not failed.is_empty():return
	var keys:=Shore167.SITES
	var mark:="chest" if trace else "secret"
	var id:=669 if trace else 668
	if trace:
		if g.page!="saga":await menu_action("guide_saga")
		for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing==trace and not g.saga.ready() and l.saga_site()==mark,"find "+mark+" on foot, got "+l.saga_site()):return
	await use130(mark)
	if not failed.is_empty():return
	if not ok(g.page=="" and l.done(mark) and not g.saga.ready() and not g.saga.witness.history.has(id),"opening "+mark+" alone cannot free the soldier"):return
	if not ok(l.sites.has_all(keys) and l.saga_site()==keys[1] and not l.sites.has("fit34_work"),"physical tools after "+mark+" "+str(l.sites.keys())):return
	var positions:={}
	for k in keys:
		var p:Vector2=l.sites[k].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l._pos(),p).is_empty(),"reach the support "+k):return
		for other in l.sites:
			if other!=k and not ok(p.distance_to(l.sites[other].pos)>=1.85,"separate supports "+k+" "+other):return
		positions[k]=p
	# Check the blocked stone before bringing anything from either side.
	await use130(keys[0])
	if not ok(not g.saga.ready() and not g.saga.witness.progress.get(id,0),"no empty-handed rescue"):return
	var path:=[2,0,2,1,0] if side else [1,0,1,0,0]
	if trace:path=[2,1,0] if side else [1,0,2]
	elif side and Shore167.braced(g.saga):path=[2,0,2,0]
	var start:=1+side*(2 if trace else 4)
	for j in path.size():
		var k:String=keys[path[j]]
		await use130(k)
		if not failed.is_empty():return
		if j==path.size()-1:break
		var n:int=g.saga.witness.progress.get(id,0)
		if not ok(not g.saga.ready() and not g.saga.witness.history.has(id) and n==start+j,"progress at "+mark+" "+str([side,j,n,g.notice])):return
		if j==0:
			await portable67()
			if not failed.is_empty():return
			if not ok(l.done(mark) and l.near(k) and g.saga.witness.progress.get(id,0)==n,"same visit after DR34 "+mark):return
			for tool in keys:
				if not ok(l.sites.has(tool) and l.sites[tool].pos.distance_to(positions[tool])<.01,"stable station "+tool):return
		if j==path.size()-2:await view159("shoring167-"+mark+"-"+str(side))
		if not ok(l.saga_site()==keys[path[j+1]],"next tool "+str([j,l.saga_site(),path])):return
	if not ok(g.saga.ready() and g.page=="saga" and g.saga.witness.history.get(id)==[16,"dungeon",side] and not g.saga.witness.progress.has(id),"work under the altar "+mark+" "+g.notice):return
	if trace:
		var p:Vector2=l._pos()
		var cash:int=g.town.data.silver
		await press("saga_care" if side else "saga_watch")
		if not ok(not g.saga.tracing and g.saga.decision==1-side and g.saga.paid==167 and g.town.data.silver==cash and p.distance_to(l._pos())<.22,"testimony alone does not pay"):return
		if not g.saga.ready():await press("saga_close")

func rescue167(side:int):
	if not ok(Choir166.in_room(l) and g.saga.current()==167 and not g.saga.ready() and l.saga_site()=="dungeon","Ruata calls below the First City "+l.saga_site()):return
	await venue("dungeon")
	if not ok(l.active and l.kind=="dungeon" and l.level==0 and l.region==16 and l.under_city and not g.saga.ready(),"through the town entrance, no credit on entry"):return
	# Keep the decisions separate. One route visits the chest before the
	# lever, the other returns there after supporting the vault.
	for trace in [bool(side),not bool(side)]:
		await shoring167(1-side if trace else side,trace)
		if not failed.is_empty():return
	if not ok(g.saga.ready() and not g.saga.tracing and g.saga.encounter()[0]=="read","no arithmetic trial after the physical rescue"):return
	var p:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(167)
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==168 and g.town.data.silver==due and l._pos().distance_to(p)<.2,"reward at the same spot"):return
	for cmd in ["saga_next","saga_close"]:await press(cmd)
	await portable67()
	if not failed.is_empty():return
	if not ok(l.done("secret") and l.done("chest") and g.saga.current()==168 and g.saga.witness.history.get(668)==[16,"dungeon",side] and g.saga.witness.history.get(669)==[16,"dungeon",1-side],"both choices and both unlocked sites survive"):return
	for j in [0,1]:
		await use130(Shore167.SITES[j])
		if not ok(g.notice==(Shore167.AFTER[side] if not j else Shore167.SIGNS[1-side]) and g.town.data.silver==due,"revisit without a second reward "+g.notice):return
	await venue("exit")
	if not ok(Choir166.in_room(l) and l.near("dungeon") and g.saga.current()==168 and not g.saga.ready(),"return through the same city gate"):return
	print("SHORING167 ",side," ",taps," taps ",reloads," DR34 ",underground," attacks")
