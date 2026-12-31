extends "snare155.gd"

# Follow both actual snare rescues with a separate visit to the Lost City.
# All shop actions use the same viewport touches as the outdoor route.
const Trade=preload("res://saga/trade156.gd")
var trade_shapes:=[]

func take(label:String):
	pass # Capture just the market. The approach has its own snare155 run.

func shop_frame(label:String):
	if not failed.is_empty() or capture_dir.is_empty() or DisplayServer.get_name()=="headless":return
	g.update_camera(1.)
	g.hud.queue_redraw()
	root.disable_3d=false
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	ok(picture.save_webp(capture_dir.path_join(label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1

func transfer_shop():
	if not failed.is_empty():return
	var spot:Vector2=l._pos()
	var route:String=l.saga_site()
	var n:=Trade.stage(g.saga)
	var cash:int=g.town.data.silver
	var memory:String=g.saga.echo(156)
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"profile on the market"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34.") and copy!=null,"market DR34"):return
	await retire()
	if not ok(copy.save(save)==OK,"restore market"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.region==3 and l.kind=="market" and l._pos().distance_to(spot)<.51 and l.target=="" and l.trail.is_empty(),"same shop without automatic movement"):return
	ok(l.saga_site()==route and Trade.stage(g.saga)==n and not g.saga.ready() and g.saga.echo(156)==memory and g.saga.paid==156 and g.town.data.silver==cash,"role, testimony, route and money")

func act156(index:int,n:int):
	await station151(Trade.SITES[index])
	if not failed.is_empty():return
	ok(Trade.stage(g.saga)==n and Trade.live(g.saga) and g.page=="","interact "+Trade.SITES[index]+" stage "+str(n)+" got "+str(Trade.stage(g.saga))+" "+g.notice)

func touch_buyer():
	if not failed.is_empty():return
	g.update_camera(1.)
	g.hud.queue_redraw()
	await process_frame
	var actor:Node3D=l.sites[Trade.SITES[2]].subject34
	var chest:=actor.global_position+Vector3.UP
	if not ok(actor.is_visible_in_tree() and g.camera.is_position_in_frustum(chest),"buyer visible"):return
	var mid:Vector2=(root.get_final_transform()*g.camera.unproject_position(chest)).round()
	if not ok(Rect2(Vector2.ZERO,Vector2(root.size)).has_point(mid),"buyer on screen"):return
	for down in [true,false]:
		var e:=InputEventScreenTouch.new()
		e.index=2
		e.position=mid
		e.pressed=down
		root.push_input(e,false)
	taps+=1
	for i in 60:
		frame_inside()
		if Trade.stage(g.saga)==Trade.FOLLOW:break
	ok(Trade.stage(g.saga)==Trade.FOLLOW and Trade.live(g.saga),"touch buyer directly at "+str(mid))

func visit155(j:int,label:String):
	await super.visit155(j,label)
	if not label.ends_with("-return") or not failed.is_empty():return
	var side:int=g.saga.witness.history[620][2]
	var prefix:="trade156-%d-"%side
	var here:Vector2=w.pos()
	await menu_action("guide_saga")
	for cmd in ["saga_trace","saga_close"]:await press(cmd)
	if not ok(Trade.live(g.saga) and w.pos()==here and w.travel_target==null,"journal leaves player by the cage"):return
	await road(w.center(3)+l.DOOR,"Lost City","door3")
	if not ok(l.active and l.region==3 and l.kind=="city" and l.saga_site()=="market","walk to the forum"):return
	await venue("market")
	if not ok(l.active and l.kind=="market" and not g.saga.ready() and g.page=="" and l.sites.has_all(Trade.SITES),"market stations, no entry credit"):return
	for key in Trade.SITES:
		var p:Vector2=l.sites[key].pos
		if not ok(l.valid(p,.42) and not l.nav.plan(l.data.start,p).is_empty() and l.sites[key].node.is_visible_in_tree(),"accessible "+key+" "+str(p)):return
	await act156(3,0)
	await act156(0,0)
	await shop_frame(prefix+"cage")
	if side==0:
		await act156(1,Trade.RED)
		await act156(1,Trade.BLUE)
		await act156(0,Trade.BLUE)
		await act156(1,0)
		await act156(1,Trade.RED)
		if not ok(l.saga_site()==Trade.SITES[0],"matched ribbon"):return
	else:
		await act156(2,Trade.FOLLOW)
		await shop_frame(prefix+"buyer")
		await act156(2,0)
		await touch_buyer()
		if not failed.is_empty():return
		for i in 180:frame_inside()
		if not ok(Trade.stage(g.saga)==Trade.FOLLOW and l.sites[Trade.SITES[2]].subject34.position.length()>2.,"buyer moved, waiting gives no proof"):return
		await act156(3,0)
		await act156(2,Trade.FOLLOW)
		await act156(4,Trade.FOLLOW)
		for i in 180:frame_inside()
		if not ok(Trade.stage(g.saga)==Trade.HIDDEN,"early arrival waits under cover"):return
		await shop_frame(prefix+"cover")
	if not failed.is_empty():return
	# Returning to the main chapter must retire every temporary prop and
	# keep the evidence. Reopening the trace restores the same checkpoint.
	var checkpoint:=Trade.stage(g.saga)
	var position:Vector2=l._pos()
	await menu_action("guide_saga")
	await press("saga_trace")
	if not ok(not g.saga.tracing and not g.saga.ready(),"switch back without credit"):return
	for key in Trade.SITES:
		if not ok(not l.sites.has(key),"removed "+key):return
	await press("saga_trace")
	await press("saga_close")
	if not ok(Trade.live(g.saga) and l.sites.has_all(Trade.SITES) and Trade.stage(g.saga)==checkpoint and l._pos()==position and l.target=="","same checkpoint after trace switch"):return
	await transfer_shop()
	if not failed.is_empty():return
	if side==1:
		for i in 180:frame_inside()
		if not ok(Trade.stage(g.saga)==Trade.DELIVERED and l.saga_site()==Trade.SITES[3] and not g.saga.ready(),"observed delivery requires walking to store"):return
	var last:String=Trade.SITES[3 if side else 0]
	await station151(last)
	if not ok(g.page=="saga" and g.saga.ready() and g.saga.witness.history.get(625)==[3,"market",side] and not g.saga.witness.progress.has(625),"trade outcome"):return
	await press("saga_trace" if side else "saga_watch")
	await press("saga_close")
	var cash:int=g.town.data.silver
	await venue("exit")
	if not ok(l.kind=="city" and not g.saga.ready(),"out of the market"):return
	await venue("exit")
	if not ok(w.active and not l.active and w.travel_target==null and not g.saga.ready(),"manual exit"):return
	await road(w.center(3)+l.DOOR,"Lost City","door3")
	await venue("market")
	await transfer_shop()
	if not ok(l.sites.has_all(Trade.SITES) and g.saga.witness.history.get(625)==[3,"market",side],"trace preserved after return"):return
	await station151(last)
	if not ok(g.notice==Trade.AFTER[side] and g.town.data.silver==cash and not g.saga.ready(),"lasting result without duplicate reward"):return
	await shop_frame(prefix+"return")
	var shapes:=[]
	for idx in [0,3]:shapes.append(hash(l.sites[Trade.SITES[idx]].node.mesh.get_faces()))
	if not trade_shapes.is_empty():
		if not ok(shapes[0]!=trade_shapes[0] and shapes[1]!=trade_shapes[1],"different cage and shipping crate"):return
	trade_shapes=shapes
	print("TRADE156 ",side," ",Trade.AFTER[side]," DR34 ",reloads," taps ",taps)
	await venue("exit")
	await venue("exit")
	await super.visit155(j,label+"-revisit")
