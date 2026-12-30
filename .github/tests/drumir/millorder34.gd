extends "wheel34.gd"

# Four real wheel outcomes, including the campaign fight, retry after the
# patrol and a save in the middle of a cut. Continue from the city on foot.
var booths:=[]
var statements:=[]
var errands:=0

func picture(label:String):
	if label.begins_with("order-"):await super.picture(label)

func stall(key:String):
	if not failures.is_empty():return
	var l=g.locals
	var before:int=l.root.get_instance_id()
	await press("guide_open")
	for i in 6:
		if g.hud.zones.has("guide_walk:"+key) or not g.hud.zones.has("guide_next"):break
		await press("guide_next")
	await press("guide_walk:"+key)
	if not failures.is_empty():return
	for n in 900:
		if not l.active or l.root.get_instance_id()!=before or g.page!="":break
		var p:Vector2=l._pos()
		g.step(DT)
		steps+=1
		if l.active and before==l.root.get_instance_id():verify(l._pos().distance_to(p)<.49,"walk to "+key)
		if l.trail.is_empty() and l.target=="":break
	g.update_camera(1.)
	await process_frame
	verify(l.active and (l.root.get_instance_id()!=before or (l.near(key) and g.page=="life")),"reached "+key+" "+l.kind+" "+g.page)

func sale(key:String):
	if not failures.is_empty():return
	await process_frame
	var id:="life_"+key
	if not g.hud.zones.has(id):
		verify(false,"absent "+id+" "+str(g.hud.zones.keys()))
		return
	var box:Rect2=g.hud.zones[id]
	verify(box.size.y>=51. and box.size.x>=64.,"usable "+id)
	for other in g.hud.zones:
		if other!=id:verify(not box.intersects(g.hud.zones[other]),"overlap "+id+" "+other)
	await press(id)
	taps+=1

func place_order():
	var id:int=event.outcome
	var m=event.order
	var l=g.life
	verify(id in [1,2,3,4] and m.decision==m.OPEN,"fresh market order")
	await stall("market")
	if not failures.is_empty():return
	var sign=g.locals.root.get_node_or_null("Specialty/Mill34")
	if not sign:
		verify(false,"missing sign "+str(id))
		return
	verify(sign.mesh.get_surface_count()==1,"single surface")
	var tag:Rect2=g.hud.zones.get("walk:market",Rect2())
	verify(tag.has_area(),"merchant label present")
	var bounds:=Rect2(g.camera.unproject_position(sign.global_position),Vector2.ZERO)
	for vertex:Vector3 in sign.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		if vertex.z>=.05:
			bounds=bounds.expand(g.camera.unproject_position(sign.to_global(vertex)))
	var px:Vector2=bounds.size*Vector2(root.size)/root.get_visible_rect().size
	print("MILL34 shop ",id," board ",bounds," px ",px," tag ",tag)
	verify(px.x>48. and px.y>34. and root.get_visible_rect().encloses(bounds),"visible board at market entrance")
	verify(not tag.grow(8.).intersects(bounds),"merchant tag leaves sign visible")
	verify(not Rect2(g.hud.size.x*.5-236,18,472,73).intersects(bounds),"outside district banner")
	var original:=hash(sign.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	booths.append(original)
	await picture("order-shop"+str(id))
	await stall("market")
	await sale("row6")
	if not failures.is_empty():return
	verify(l.page=="market" and m.available(l),"shop counter")
	var item:int=m.RAW[id]
	var purse:int=g.town.data.silver
	var stock:int=g.gear.stock(item)
	var renown:int=l.reputation[0]
	var price:int=l.price(m.CRAFT[id])
	var discount:int=event.lodging(0)
	var side:=1 if id<=2 else 2
	var cost:int=m.fee(g)
	var prior:int=g.trail.ford.guard
	verify(cost==5 and not event.guard(g),"unmanned ford")
	if id==3 and stock==0:
		await sale("mill_supply")
		verify(l.bad and g.town.data.silver==purse and m.decision==0,"short shipment")
		await sale("row6")
	await picture("order-book"+str(id))
	await sale("mill_supply" if side==1 else "mill_sleep")
	if not failures.is_empty():return
	verify(m.decision==side and event.paid and event.outcome==id and g.trail.ford.guard==prior,"local outcome")
	verify(l.price(m.CRAFT[id])==price+int(side==1) and event.price(g,4,item)==0,"commission and region")
	verify(event.lodging(0)==discount-int(side==2) and event.lodging(1)==0,"lodging and region")
	verify(g.gear.stock(item)==stock-int(side==1) and l.reputation[0]==renown+int(side==2),"materials or hospitality")
	purse+=m.PAY[id] if side==1 else -cost
	verify(g.town.data.silver==purse,"actual price")
	g.command("life_mill_supply")
	g.command("life_mill_sleep")
	verify(g.town.data.silver==purse and m.decision==side,"no stale sale")
	verify(sign.mesh.get_surface_count()==1 and sign.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX].size()<=3*320,"sealed sign budget")
	var sealed:=hash(sign.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])
	verify(original!=sealed,"seal applied")
	await sale("go_exports")
	await sale("row"+str(m.CRAFT[id]))
	verify(l.pages.make(l).actions[0][1].contains(str(l.price(l.selected))),"actual export price")
	await sale("back")
	await sale("back")
	var here:Vector2=g.locals._pos()
	await press("pause")
	await press("title")
	await super.finish()
	await start()
	await press("continue")
	event=g.wheel34
	m=event.order
	verify(g.locals.kind=="market" and g.locals._pos().distance_to(here)<.55 and m.decision==side and g.town.data.silver==purse,"order survives title")
	var restored=g.locals.root.get_node_or_null("Specialty/Mill34")
	verify(restored!=null and sealed==hash(restored.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]),"same counter after return")
	var cfg:=ConfigFile.new()
	verify(cfg.load(path)==OK,"order saved")
	var codec:=Transfer.new()
	var copy=codec.decode(codec.encode(cfg))
	var check:=Wheel.new()
	if copy!=null:check.read_save(copy)
	verify(copy!=null and check.order.decision==side and check.outcome==id,"independent DR34")
	cfg.set_value("story",m.ID,"2")
	check.read_save(cfg)
	verify(check.outcome==id and check.order.decision==0,"invalid order ignored")
	await stall("market")
	await sale("row6")
	verify(not g.hud.zones.has("life_mill_supply") and not g.hud.zones.has("life_mill_sleep") and g.hud.zones.has("life_go_exports"),"regular buyer remains")
	await sale("back")
	await stall("exit")
	if not failures.is_empty():return
	verify(g.locals.kind=="city" and g.locals.sites.citizen34.say==m.memory(id) and g.locals.sites.has("citizen2"),"witness and local dyer")
	statements.append(g.locals.sites.citizen34.say)
	print("MILL34 ",id," side ",side," silver ",purse," steps ",steps)
	errands+=1

func finish():
	if failures.is_empty() and g.locals.active and g.locals.kind=="city" and g.page=="" and event.stage==Wheel.DONE:
		await place_order()
	await super.finish()

# An independent guard check. Never alter a hero used in the walk-through.
func guard_fee():
	var ev:=Wheel.new()
	var sample={"wheel34":ev,"trail":{"ford":{"guard":1}}}
	for policy in [1,2]:
		sample.trail.ford.guard=policy
		verify(ev.order.fee(sample)==3,"guard shares the bill")
	var old:=ConfigFile.new()
	old.set_value("story","wheel34_stage",ev.DONE)
	old.set_value("story","wheel34_outcome",ev.BOTH)
	ev.read_save(old)
	verify(ev.order.decision==ev.order.OPEN and ev.price(sample,0,1)==6,"previous save has no commission")
	old.set_value("story",ev.order.ID,ev.order.SUPPLY)
	ev.read_save(old)
	verify(ev.price(sample,0,1)==7 and ev.price(sample,1,1)==0,"guard and dyer add up in this city only")
	old.set_value("story","wheel34_stage",ev.WAIT)
	ev.read_save(old)
	verify(ev.order.decision==ev.order.OPEN and ev.price(sample,0,1)==0,"discard stale order")

func run():
	guard_fee()
	root.disable_3d=true
	views=OS.get_environment("MILL34_SHOTS")
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	for id in [1,2,3,4]:
		await incident(id,[0,0,2,1,0][id])
		if not failures.is_empty():break
	if failures.is_empty():
		verify(errands==4,"all branches")
		for k in 4:
			verify(booths.count(booths[k])==1 and statements.count(statements[k])==1,"distinct woodwork and testimony")
		if not views.is_empty() and DisplayServer.get_name()!="headless":verify(frames==8,"market views")
	print("MILL34 ",checks," checks ",steps," steps ",taps," taps ",frames," frames ",failures.slice(0,5))
	quit(int(not failures.is_empty()))
