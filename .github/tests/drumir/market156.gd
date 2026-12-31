extends "snare155.gd"

# Both actual rescue outcomes lead back to the trading floor via the city
# entrance. Merely entering and reloading must not buy a captive.
func take(label:String):
	if label!="Lost City":await super.take(label)

func visit155(j:int,label:String):
	await super.visit155(j,label)
	if not label.ends_with("-return") or not failed.is_empty():return
	var here:Vector2=w.pos()
	var cash:int=g.town.data.silver
	var memory:String=g.saga.echo(156)
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(g.saga.current()==156 and g.saga.tracing and w.pos()==here and w.travel_target==null,"journal leaves player by the cage"):return
	await road(w.center(3)+l.DOOR,"Lost City","door3")
	if not ok(l.active and l.region==3 and l.kind=="city" and l.saga_site()=="market","walk to the forum"):return
	await venue("market")
	if not ok(l.active and l.kind=="market" and not g.saga.ready() and g.page=="","no credit at market gate"):return
	var spot:Vector2=l._pos()
	var route:String=l.saga_site()
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"profile on the market"):return
	var codec=g.profiles.transfer
	var copy=codec.decode(codec.encode(cfg))
	if not ok(copy!=null,"market DR34"):return
	await retire()
	if not ok(copy.save(save)==OK,"restore market"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.region==3 and l.kind=="market" and l._pos().distance_to(spot)<.51 and l.target=="" and l.trail.is_empty(),"same shop without automatic movement"):return
	if not ok(l.saga_site()==route and not g.saga.ready() and g.saga.echo(156)==memory and g.saga.paid==156 and g.town.data.silver==cash,"preserved role, testimony and money"):return
	print("MARKET156 ",route," ",memory," reload ",reloads)
	await venue("exit")
	if not ok(l.kind=="city" and not g.saga.ready(),"out of the market"):return
	await venue("exit")
	if not ok(w.active and not l.active and w.travel_target==null and not g.saga.ready(),"manual exit"):return
	await super.visit155(j,label+"-revisit")
