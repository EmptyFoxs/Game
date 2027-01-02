extends "passage82.gd"

# A single profile starts before the first descent. Nothing is reseeded on
# the way out or on either sea crossing back to Arha and the Frontier.
const CradleRoute=preload("cradle83.gd")
const WellRoute=preload("well84.gd")
var results83:=[]
var outcomes84:=[]
var vertices84:=[]

func take(label:String):
	if label.begins_with("memory-lun-cradle-") or label.begins_with("memory-lun-well-"):
		await super.take(label)

func reload_world84():
	await transfer_arha()

func coast84(destination:Vector2,leg:String):
	var start:Vector2=w.pos()
	var segments:=ceili(start.distance_to(destination)/95.)
	for n in range(1,segments+1):
		await road(start.lerp(destination,float(n)/segments),leg+" "+str(n))
		if not failed.is_empty():return
		if not ok(not w.sail() and w.travel_target==null,"walk along the coast"):return

func cross84(side:int,returning:bool):
	var coast:float=-188. if side==int(returning) else -104.
	var from:=-380. if returning else -556.
	var to:=-556. if returning else -380.
	var wet:=sea
	await coast84(Vector2(from,coast),"shore")
	if not failed.is_empty():return
	await road(Vector2(-466,coast),"channel")
	if not failed.is_empty():return
	if not ok(w.sail() and not w.travel_target,"launched at the shore"):return
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(w.sail() and g.saga.current()==(83 if returning else 84),"same cargo in the boat"):return
	await road(Vector2(to,coast),"landing")
	if not failed.is_empty():return
	ok(not w.sail() and sea-wet>110,"crossed by boat and landed")

func back84(side:int):
	await through82(side)
	if not failed.is_empty():return
	var traveled:=length_m
	await venue("exit")
	await transfer_arha()
	if not failed.is_empty():return
	if not ok(w.region(w.pos())==35 and g.saga.answers[82]==side,"outside Dana's gate"):return
	await cross84(side,true)
	if not failed.is_empty():return
	if not ok(g.saga.witness.history.get(Clutch.KEY)==[13,"dungeon",side],"original support retained"):return
	filming=true
	await CradleRoute.route83(self,side)
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	if not failed.is_empty():return
	await cross84(side,false)
	if not failed.is_empty():return
	# The southern cape crosses open water near (-271, 15). Walk around
	# the bay on the second route instead of briefly relaunching the boat.
	if side:
		await coast84(Vector2(-206,-72),"bay head")
		if not failed.is_empty():return
	await coast84(w.center(7)+Vector2(9,23),"Frontier road")
	if not failed.is_empty():return
	await WellRoute.route84(self,side)
	filming=false
	if not failed.is_empty():return
	if not ok(g.saga.current()==85 and g.saga.paid==85 and g.saga.traces.get(83)==1-side and g.saga.traces.get(84)==side,"separate traces at the forge and market"):return
	if not ok(length_m-traveled>1650. and g.saga.accounts.told.get(82)==side and g.saga.witness.history.get(Clutch.KEY)==[13,"dungeon",side],"original choices reached the well"):return
	print("BACK84 ",side," from Dana ",length_m-traveled," m ",reloads," DR34 ",taps," taps")

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		save="user://back84_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		for n in 77:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=77
		g.saga.witness.history[Mirror.KEY]=[13,"dungeon",side]
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(13)+Vector2(-10,23))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_close")
		await back84(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		if city_sites.size()!=2 or city_sites[0].distance_to(city_sites[1])<3.:failed.append("unique meeting places")
		if returns.size()!=2 or returns[0]==returns[1]:failed.append("different approaches")
		if results83.size()!=2 or results83[0]==results83[1]:failed.append("different covers")
		if outcomes84.size()!=2 or outcomes84[0]==outcomes84[1]:failed.append("different deliveries")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless" and snapshots!=8:failed.append("eight rendered frames from the cradle and the well")
	print("BACK84 ",count," checks ",length_m," m ",sea," boat frames ",reloads," DR34 ",local_steps," steps ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
