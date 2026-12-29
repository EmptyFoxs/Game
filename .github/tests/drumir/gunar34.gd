extends "tuzik34.gd"

# Both outcomes continue from the playable hunt. GUNAR34_FULL adds the
# complete opening instead of preparing 000–007, using the same controls.
var closed:=0
var full:=OS.get_environment("GUNAR34_FULL")=="1"

func photo(label:String,side:int):
	if label.begins_with("gunar"):await take("memory-"+label+str(side))

func start_hill(side:int):
	if not full:
		await super.start_hill(side)
		return
	await straps(side)
	if failed.is_empty():await oak(side)
	if failed.is_empty():await mentor(side)
	if failed.is_empty():await cloak(side)
	if not failed.is_empty():return
	await press("track16_open")
	await press("track16_read")
	await hit("begin")
	await road(w.center(4)+Vector2(1,13),"south4")
	await road(Vector2(-88,45),"home")
	await road(Vector2(-12,6),"yasny")
	await road(Vector2(145,-9),"north")
	await road(w.center(1)+Vector2(-13,-1),"arrival1")

func back_to_market():
	if not failed.is_empty():return
	if not g.hud.zones.has("track16_open"):await press("track16_fold")
	await press("track16_open")
	await press("track16_read")
	await hit("begin")
	var p:Vector2=w.pos()
	if not ok(g.saga.current()==9 and g.saga.field.playing(g.saga) and w.active and g.page=="","heading to Gunar"):return
	var gate:Vector2=w.center(0)+l.DOOR
	if not ok(g.saga.field.target(g.saga)==gate,"route to the correct district"):return
	await press("track16_open")
	await press("track16_read")
	await hit("map")
	if not ok(g.page=="atlas" and w.atlas._point==gate and w.travel_target==null and w.pos()==p,"map only"):return
	await press("chart_back")
	await road(Vector2(145,-9),"home-east")
	# Approach along the east road. The last diagonal skirts the mill post after a full hunt.
	if full:await road(gate+Vector2(9.,0.),"market-road")
	await road(gate,"back-home","door0")

func table(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.saga_site()=="market" and l.kind=="city","return to town"):return
	await venue("market")
	if not ok(l.saga_site()=="gunar34_counter" and l.root.has_node("gunar34_counter/Cast_Гунар"),"meet the merchant"):return
	await venue("gunar34_counter")
	if not failed.is_empty():return
	await hit("show")
	if not ok(not g.saga.field.gunar.proof and g.saga.field.gunar.note!="","wrong order"):return
	await hit("swap1")
	await hit("swap0")
	await photo("gunar-table",side)
	await reload_local()
	if not ok(g.saga.field.gunar.order==[2,0,1,3] and not g.saga.field.gunar.proof,"layout restored"):return
	await menu_action("guide_saga")
	await hit("swap2")
	await hit("swap1")
	await hit("show")
	if not ok(g.page=="" and g.saga.field.gunar.proof and l.saga_site()=="exit","proof without reward"):return
	await venue("exit")
	if not ok(l.saga_site()=="cellar","district now points to cellar"):return
	await venue("cellar")
	if not ok(l.saga_site()=="gunar34_gate" and l.root.get_node("gunar34_gate").mesh.get_surface_count()==1,"door and map"):return
	await venue("gunar34_gate")
	await photo("gunar-fork",side)
	await hit("lock" if side else "orphan")
	if not ok(g.saga.field.gunar.side==side and not g.saga.receipt,"followup choice"):return
	if side:
		await hit("stones")
		if not ok(not g.saga.field.gunar.caught and g.saga.field.gunar.note!="","wrong engraving"):return
		await reload_local()
		await menu_action("guide_saga")
		await hit("knot")
		if not ok(g.saga.field.gunar.caught and g.page=="","lock impression"):return
	else:
		await reload_local()
		if not ok(g.saga.field.gunar.task()=="house" and g.page=="","remember the child"):return
	await venue("exit")
	var dest:="market" if side else "house"
	var final_key:="gunar34_counter" if side else "gunar34_heir"
	if not ok(l.saga_site()==dest,"fork reaches "+dest):return
	await venue(dest)
	if not ok(l.saga_site()==final_key,"next person"):return
	await venue(final_key)
	if not failed.is_empty():return
	await photo("gunar-hand",side)
	var pos:Vector2=l._pos()
	var cash:int=g.town.data.silver
	var loot:int=g.gear.materials[1-side]
	await hit("return" if side else "give")
	if not ok(g.saga.receipt and g.saga.traces.get(9)==side and g.saga.field.choice.get(9)==side and g.saga.paid==10,"record the mark"):return
	await press("saga_next")
	if not ok(g.saga.current()==10 and not g.saga.echo(10).is_empty() and l._pos()==pos,"Kirill remembers"):return
	await reload_local()
	await revisit(final_key)
	if not ok(g.saga.traces.get(8)==side and g.saga.traces.get(9)==side and g.town.data.silver==cash+g.saga.silver(9) and g.gear.materials[1-side]==loot+1,"one reward"):return
	if full:
		for i in 10:ok(g.saga.traces.get(i)==side,"preserved lead "+str(i))
	await photo("gunar-end",side)
	closed+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("GUNAR34_SHOTS")
	for side in 2:
		await start_hill(side)
		await hunt_path(side)
		await back_to_market()
		await table(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"saved views")
	if failed.is_empty():ok(closed==2 and battles==2 and worst<.45 and (not full or settled==2),"two journeys")
	print("GUNAR34 ",closed," journeys ",battles," battles ",count," checks ",restored+indoor_loads," reloads ",length_m," m ",taps," taps ",snapshots," frames, start ",0 if full else 8,", failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
