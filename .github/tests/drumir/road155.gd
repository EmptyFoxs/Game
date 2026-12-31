extends "lens154.gd"

# Both solutions on the terrace lead to the Lost City portico. Do not
# activate the legacy landmark. End on the stairs, within talking range.
func visit154(j:int,label:String):
	await super.visit154(j,label)
	if not label.ends_with("-return") or not failed.is_empty():return
	var side:int=g.saga.witness.history[616][2]
	var spot:Vector2=w.pos()
	var money:int=g.town.data.silver
	var door:Vector2=w.center(3)+l.DOOR
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(w.pos()==spot and w.travel_target==null and g.saga.current()==155 and g.saga.tracing and not g.saga.ready() and l.saga_world_point()==door,"on foot to the portico"):return
	await road(door,"Lost City","door3")
	if not ok(l.active and l.kind=="city" and l.region==3 and l.saga_site()=="landmark" and not g.saga.ready(),"choose the entrance without earning the loop"):return
	var room:Node=l.root
	var prior:=local_steps
	await menu_action("guide_walk:landmark")
	for i in 1200:
		if not ok(l.active and l.root==room and not g.siege.active and g.page=="" and not l.danger(),"no forced battle"):return
		if l.near("landmark",1.62):break
		frame_inside()
	if not ok(local_steps>prior and l.near("landmark",1.62) and not l.near("landmark",1.34) and not g.saga.ready() and g.page=="","walk up to the portico"):return
	var at:Vector2=l._pos()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save at the portico"):return
	var codec=g.profiles.transfer
	var restored=codec.decode(codec.encode(cfg))
	if not ok(restored!=null,"transfer in the Lost City"):return
	await retire()
	if not ok(restored.save(save)==OK,"persist DR34"):return
	await launch()
	await press("continue")
	reloads+=1
	for i in 30:frame_inside()
	if not ok(l.active and l.kind=="city" and l.region==3 and l.near("landmark") and at.distance_to(l._pos())<.51 and l.target=="" and l.trail.is_empty() and g.page=="","restore without automatic action"):return
	if not ok(g.saga.current()==155 and g.saga.tracing and not g.saga.ready() and g.saga.paid==155 and g.town.data.silver==money and g.saga.echo(155).contains(Terrace.AFTER[side]),"retain reward and verdict"):return
	print("ROAD155 outcome ",side," local steps ",local_steps-prior," site ",l.saga_site()," reward intact")
	await crossing_inside("exit")
	await super.visit154(j,label+"-revisit")

func take(label:String):
	if label=="Lost City":return
	await super.take(label)
