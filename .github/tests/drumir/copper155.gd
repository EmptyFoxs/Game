extends "road155.gd"

# road155 reaches the portico on foot after both real terrace outcomes,
# then transfers the profile one step short of activating the landmark.
const Coil=preload("res://saga/copper155.gd")
var copper_shapes:=[]
var copper_done:=false
var copper_outcomes:=[]

func visit154(j:int,label:String):
	await super.visit154(j,label)
	if not label.ends_with("-return") or not failed.is_empty():return
	var side:int=1-int(g.saga.witness.history[616][2])
	ok(copper_outcomes.has(side) and reloads==3*copper_outcomes.size(),"walk and save through the other outcome")


func check_coil(n:int)->bool:
	return ok(Coil.live(g.saga) and Coil.stage(g.saga)==n and l.sites.has_all(Coil.SITES) and g.page=="" and not g.saga.ready(),"loop remains open at "+str(n))

func transfer_coil():
	if not failed.is_empty():return
	var before:Vector2=l._pos()
	var stage:=Coil.stage(g.saga)
	var money:int=g.town.data.silver
	var route:String=l.saga_site()
	var history:Dictionary=g.saga.witness.history.duplicate(true)
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"portico save"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"portico DR34"):return
	await retire()
	if not ok(copy.save(save)==OK,"save the imported profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind=="city" and l.region==3 and l._pos().distance_to(before)<.51 and l.saga_site()==route,"same place and guidance after transfer"):return
	ok(g.town.data.silver==money and g.saga.paid==155 and Coil.stage(g.saga)==stage and g.saga.witness.history==history,"turn, outcome and coins after transfer")

func turn_wire(side:int):
	var head:String=Coil.SITES[side]
	var tail:String=Coil.SITES[1-side]
	var die:String=Coil.SITES[2]
	if not ok(Coil.live(g.saga) and not l.sites.has(die) and not Coil.stage(g.saga),"portico proximity alone does nothing"):return
	await station151("landmark")
	if not check_coil(1):return
	if not ok(l.saga_site()==tail,"earlier track points to the other clamp"):return
	var posts:=[]
	for key in Coil.SITES:
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty() and l.sites[key].node.is_visible_in_tree(),"accessible "+key):return
		for other in posts:
			if not ok(p.distance_to(other)>2.18,"separate posts"):return
		posts.append(p)
	await station151(die)
	if not check_coil(1):return
	await station151(tail)
	if not check_coil(3-side):return
	await station151(tail)
	if not check_coil(1):return
	await station151(head)
	if not check_coil(2+side):return
	await station151(die)
	if not check_coil(4+side):return
	await station151("landmark")
	if not check_coil(1):return
	await station151(tail)
	await station151(head)
	if not check_coil(2+side):return
	var loose:int=hash(l.sites[die].node.mesh.get_faces())
	await station151(die)
	if not check_coil(4+side):return
	var coil:int=hash(l.sites[die].node.mesh.get_faces())
	if not ok(coil!=loose and l.saga_site()==tail,"wire connects the die to the first clamp"):return
	await station151(die)
	if not check_coil(2+side):return
	if not ok(loose==hash(l.sites[die].node.mesh.get_faces()),"remove the turn"):return
	await station151(die)
	await transfer_coil()
	if not check_coil(4+side):return
	if not ok(coil==hash(l.sites[die].node.mesh.get_faces()) and l.saga_site()==tail,"same wire on return"):return
	await station151(tail)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(621)==[3,"city",side] and not g.saga.witness.progress.has(621),"engraved copper or alarm"):return
	await press("saga_trace" if side else "saga_watch")
	await press("saga_close")
	if not ok(not g.saga.tracing and not g.saga.ready() and g.saga.decision==(-1 if side else 1),"silent or contrary testimony"):return
	var coins:int=g.town.data.silver
	await super.crossing_inside("exit")
	await road(w.center(3)+l.DOOR,"Lost City","door3")
	await transfer_coil()
	if not ok(l.sites.has_all(Coil.SITES) and g.saga.witness.history.get(621)==[3,"city",side],"persist after leaving the city"):return
	var shapes:=[]
	for k in Coil.SITES:
		await station151(k)
		if not ok(g.notice==Coil.AFTER[side] and not g.saga.ready() and g.town.data.silver==coins,"lasting consequence and no duplicate pay"):return
		shapes.append(hash(l.sites[k].node.mesh.get_faces()))
	if not copper_shapes.is_empty():
		for i in 3:
			if not ok(shapes[i]!=copper_shapes[i],"different visible consequence "+str(i)):return
	copper_shapes=shapes
	copper_outcomes.append(side)
	print("COPPER155 route ",side," taps ",taps," steps ",local_steps," DR34 ",reloads," points ",posts)

func crossing_inside(key:String):
	if not copper_done and key=="exit" and Coil.live(g.saga):
		copper_done=true
		await turn_wire(1-int(g.saga.witness.history[616][2]))
		copper_done=false
		if not failed.is_empty():return
	await super.crossing_inside(key)
