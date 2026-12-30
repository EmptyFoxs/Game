extends "wheel34.gd"

# All interactions are the ordinary touch commands. Saving halfway must
# keep the same plank, twists of the axle, and whether the pail is full.
var restarts:=0

func restore_mill():
	var place:Vector2=w.pos()
	code_check()
	await finish()
	await start()
	await press("continue")
	event=g.wheel34
	verify(event.active(g) and w.pos().distance_to(place)<.18,"return to same board")
	verify(is_equal_approx(event.art.crank.rotation.z,-event.turns*PI*.5),"saved teeth")
	restarts+=1

func take_water():
	if not event._close(g,Wheel.KEG,1.391):await go("bucket",Wheel.KEG)
	await hit("water")
	advance(2)
	verify(event.water and event.art.cask.visible and event.art.carried.visible,"pail is separate")
	verify(event.art.carried.position.distance_to(g.hero.position)<.92,"carried by hand")

func handwheel(job:int,ice:bool):
	await go("winch",Wheel.WINCH)
	await hit("crank")
	advance(2)
	verify(event.turns==(2 if ice or job==0 else 1),"correct advantage")
	if ice:
		verify(g.elements.grip(Wheel.WINCH)<.25 and not event.water and not event.art.carried.visible,"ice on axle")
		await restore_mill()
		verify(event.turns==2 and not event.water and event.art.cask.visible,"saved first turn")
	if job!=0 and not ice:await hit("crank")
	await hit("crank")
	verify(event.boat,"last tooth")

func mill_route(id:int,job:int):
	await begin(id,job)
	if not failures.is_empty():return
	var balance:int=g.town.data.silver
	if id==3:
		for key in ["wedge","notch","stud"]:await hit(key)
	await hit("free")
	match id:
		1:
			if job==2:
				await go("fire",Wheel.FUSE)
				await hit("cut")
				verify(not event.nicked and event.fire,"one cut")
			else:
				await take_water()
				await restore_mill()
				advance(2)
				verify(event.water and event.art.cask.visible and event.art.carried.visible,"pail restored")
				await go("fire",Wheel.FUSE)
				await hit("wet")
		2:await handwheel(job,false)
		3:
			advance(2200)
			verify(event.active(g),"no clock in relaxed mode")
			if job==1:
				await take_water()
				await go("fire",Wheel.FUSE)
				await hit("wet")
				verify(event.fire and not event.water,"empty after quenching")
				await restore_mill()
				await take_water()
				await handwheel(job,true)
			else:
				await handwheel(job,false)
				await go("fire",Wheel.FUSE)
				await hit("cut")
				if job==0:
					await restore_mill()
					verify(event.nicked and event.boat,"rope and first cut")
					await hit("cut")
		4:
			for key in ["quit","stay","quit","leave"]:await hit(key)
	if not failures.is_empty():return
	verify(event.outcome==id and event.paid,"four endings by input")
	var coins:int=g.town.data.silver
	verify(coins-balance==[0,13,16,29,0][id],"single reward")
	await hit_if_forbidden()
	code_check()
	await press("pause")
	await press("home")
	await enter_trail(1)
	verify(event.art.setpiece.name==["","SashAtPost","RepairCrew","RopeWalk","Detour"][id],"scene on return")
	verify(event.paid and event.outcome==id and g.town.data.silver==coins,"no duplicate reward")
	await picture("mill-return%d-%d"%[job,id])
	print("ICEWHEEL34 job ",job," outcome ",id)
	tested+=1
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func picture(label:String):
	if label.begins_with("mill-"):await super.picture(label)

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	for job in [1,2,0]:
		for id in [3,2,1,4]:
			await mill_route(id,job)
			if not failures.is_empty():break
		if not failures.is_empty():break
	verify(tested==12 and restarts==5,"three classes, four endings and five reloads")
	if not views.is_empty() and DisplayServer.get_name()!="headless":verify(frames==12,"all pictures")
	print("ICEWHEEL34 ",checks," checks ",steps," steps ",taps," taps ",restarts," restarts ",frames," captures failures ",failures)
	quit(int(not failures.is_empty()))
