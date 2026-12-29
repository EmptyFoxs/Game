extends "witness34.gd"

# Separate prior-history fixtures only. Each approach starts at the city,
# uses the actual HUD, suspends at the bench and resumes the same hero.
func bench(i:int,k:String,trail_on:bool,steps:Array):
	save="user://venue34_%d_%d.cfg"%[i,Time.get_ticks_usec()]
	await launch()
	for code in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(code)
	for j in i:g.saga.answers.append(0 if g.saga.scene(j)[0]=="vow" else -1)
	g.saga.paid=i
	g.saga._prepare()
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	if trail_on:await press("saga_trace")
	await press("saga_close")
	if k!="city":await venue(k)
	if not ok(g.saga.witness.venue(g.saga)==k and l.sites.has(ITEM) and not g.saga.ready() and not l.near(ITEM),"expected "+k):return
	await venue(ITEM)
	if not failed.is_empty():return
	var p:Vector2=l._pos()
	for j in steps.size():
		if j==1:
			await take("memory-"+k+"-inspect")
			await reload_local()
			await venue(ITEM)
		await press("saga_sign_"+str(steps[j]))
		if not ok(l._pos().distance_to(p)<.5 and g.saga.ready()==(j+1==steps.size()),"completion "+k+" "+str(j)):return
	await take("memory-"+k+"-solved")
	await reload_local()
	ok(g.saga.ready() and not l.sites.has(ITEM) and g.saga.paid==i,"no repeated evidence")
	print("BENCHES34 ",i," ",k," ",steps," clear")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("FROMGATE34_SHOTS")
	for path in [[22,"market",false,[4,2,"test"]],[23,"house",true,["turn","turn","open"]],[25,"temple",true,[0,1,2,2]],[63,"dungeon",false,["shore","jack","chip"]],[263,"forge",true,["bellows","bellows","douse","strike"]],[269,"city",false,["map","call","stairs"]]]:
		await bench(path[0],path[1],path[2],path[3])
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve frames")
	print("BENCHES34 ",count," checks ",indoor_loads," restarts ",local_steps," steps ",taps," taps ",snapshots," frames, failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
