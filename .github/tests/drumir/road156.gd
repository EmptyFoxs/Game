extends "snare155.gd"

# After both choices about the ring, walk to the actual stair and reload
# under the city before touching either the chest or the dungeon exit.
func take(label:String):
	if label=="Lost City stair":return
	await super.take(label)

func visit155(j:int,label:String):
	await super.visit155(j,label)
	if not label.ends_with("-return") or not failed.is_empty():return
	var here:Vector2=w.pos()
	var cash:int=g.town.data.silver
	var memory:String=g.saga.echo(156)
	if not ok(g.saga.current()==156 and not g.saga.ready() and not memory.is_empty(),"reach the next page"):return
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.tracing and w.pos()==here and w.travel_target==null and l.saga_world_point()==w.center(3)+l.DOOR,"market is a separate manual route"):return
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(not g.saga.tracing and w.pos()==here and w.travel_target==null and l.saga_world_point()==w.center(3)+l.DEPTH,"stairs without travel"):return
	await road(w.center(3)+l.DEPTH,"Lost City stair","depth3")
	if not ok(l.active and l.region==3 and l.kind=="dungeon" and l.level==0 and not g.saga.ready(),"entry does not open the chest"):return
	var point:Vector2=l._pos()
	var route:String=l.saga_site()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save before approaching"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"DR34 before approaching"):return
	await retire()
	if not ok(copy.save(save)==OK,"restore dungeon"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.region==3 and l.kind=="dungeon" and l.level==0 and l._pos().distance_to(point)<.51 and l.target=="" and l.trail.is_empty(),"stay in the same chamber"):return
	if not ok(l.saga_site()==route and not g.saga.ready() and g.saga.echo(156)==memory and g.saga.paid==156 and g.town.data.silver==cash,"preserve proof and payment"):return
	print("ROAD156 ",route," ",memory," reload ",reloads)
	await crossing_inside("exit")
	if not ok(w.active and not l.active and w.travel_target==null and not g.saga.ready(),"manual exit"):return
	await super.visit155(j,label+"-revisit")
