extends "drawing211.gd"

# The short book fixture sets history only through 210. All movement,
# interruptions and work from the gate onward use the HUD.
var detour211:=0
var breaks211:=0
var moved211:=0.
var largest211:=0.

func go():
	await start_eight(211,interrupt211)

func interrupt211(side:int):
	detour211=side
	breaks211=0
	moved211=0.
	largest211=0.
	await pair211(0,side)
	if not failed.is_empty():return
	if not ok(breaks211==1 and moved211>3. and largest211<.17 and g.saga.paid==212,"one interrupted escort, no jumps or second payment"):return
	print("RETURN211 ",["house","world"][side]," distance ",snappedf(moved211,.01)," max step ",snappedf(largest211,.001)," taps ",taps," DR34 ",reloads)

func pending211()->bool:
	return ok(g.saga.current()==211 and Drawing211.live(g.saga) and Drawing211.stage(g.saga)==2 and not g.saga.main_count and Drawing211.result(g.saga,844)==-1 and g.saga.paid==211,"no credit away from Mladkor "+str([g.saga.current(),Drawing211.stage(g.saga),g.saga.paid]))

func frame_inside():
	var key:String=Drawing211.SITES[1]
	if not l.active or l.kind!="city" or not l.sites.has(key) or Drawing211.stage(g.saga)!=2:
		super()
		return
	var room:Node=l.root
	var child:Node3D=l.sites[key].person
	var before:Vector2=g.xz(child.global_position)
	super()
	if not l.active or l.root!=room:return
	var after:Vector2=g.xz(child.global_position)
	var step:=before.distance_to(after)
	if not ok(step<.17 and l.clear_path(before,after,.18),"child cannot cross a wall or skip the street "+str([before,after])):return
	moved211+=step
	largest211=maxf(largest211,step)

func restore211():
	var point:Vector2=l._pos()
	var kind:String=l.kind
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"saved on exit to title"):return
	var codec=g.profiles.transfer
	var code:String=codec.encode(cfg)
	var copy=codec.decode(code)
	if not ok(code.begins_with("DR34.") and copy!=null,"portable incomplete escort"):return
	await retire()
	if not ok(copy.save(save)==OK,"write decoded bytes after shutdown"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind==kind and l.region==18 and l._pos().distance_to(point)<.51,"resume at the same door "+str([kind,point,l.kind,l._pos()])):return
	pending211()

func portable67():
	if not failed.is_empty():return
	if g.saga.current()!=211 or g.saga.tracing or Drawing211.stage(g.saga)!=2:
		await super.portable67()
		return
	breaks211+=1
	if not pending211():return
	var keys:=Drawing211.SITES
	await menu_action("guide_walk:"+keys[2])
	for j in 110:
		if moved211>1.2:break
		frame_inside()
	if not ok(moved211>1.2 and not l.trail.is_empty() and not l.sites[keys[1]].path.is_empty(),"both moving before the diversion "+str([moved211,l._pos(),l.target])):return
	var old:int=l.root.get_instance_id()
	await menu_action("guide_walk:"+("exit" if detour211 else "house"))
	for j in 1200:
		if not l.active or l.root.get_instance_id()!=old or not failed.is_empty():break
		frame_inside()
	if not failed.is_empty() or not pending211():return
	if detour211:
		if not ok(w.active and not l.active and w.travel_target==null,"walk out without a travel target"):return
		var gate:Vector2=w.center(18)+l.DOOR
		await road(w.center(18)+Vector2(6,11),"Temple road")
		if not ok(w.pos().distance_to(gate)>6. and w.travel_target==null,"leave the gate on foot before saving"):return
		await transfer169()
		if not failed.is_empty() or not pending211():return
		await road(gate,"First Temple","door18")
	else:
		if not ok(l.kind=="house" and not l.sites.has(keys[1]),"child stays outdoors"):return
		await restore211()
		if not failed.is_empty():return
		await venue("exit")
	if not failed.is_empty() or not pending211():return
	if not ok(l.active and l.kind=="city" and l.region==18 and l.root.get_instance_id()!=old and l.saga_site()==keys[0],"resume the escort in the original street"):return
	await restore211()
	if not failed.is_empty():return
	var start:=moved211
	for j in 130:
		if moved211>start+.55:break
		frame_inside()
	if not ok(moved211>start+.55 and l.saga_site()==keys[0],"child resumes walking after import "+str([start,moved211,l._pos()])):return
	pending211()
