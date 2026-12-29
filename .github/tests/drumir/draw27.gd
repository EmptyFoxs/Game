extends "circle34.gd"

# Prepared history stops at 025. Temple 026, road, selection, contest and
# entry to the southern district all use the same hero and actual touch input.
var pictures27:=0
var starts27:=[]
var ends27:=[]
var first_attack:=true

func seen26(_label:String,_side:int):pass

func press(key:String):
	var actor:=OS.get_environment("DRAW27_CLASS")
	await super.press("class"+actor if key=="class1" and actor in ["0","2"] else key)

func photo27(label:String,side:int):
	if not failed.is_empty():return
	pictures27+=1
	await take("memory-draw27-"+label+"-"+str(side))

func pick27(j:int)->Dictionary:
	return w.objs[g.saga.field.id(27,j)]

func mesh27()->int:
	var mesh:Mesh=pick27(0).node.get_node("Draw").mesh
	ok(mesh.get_surface_count()==1,"one baked surface")
	return hash(mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])

func restore27():
	if not failed.is_empty():return
	var before:=ConfigFile.new()
	g.saga.field.draw27.write(before)
	await relaunch()
	if not failed.is_empty():return
	var after:=ConfigFile.new()
	g.saga.field.draw27.write(after)
	ok(before.get_value("saga","draw27")==after.get_value("saga","draw27"),"bracket survives restart")

func foot27(point:Vector2):
	if not failed.is_empty():return
	finger(true)
	for n in 170:
		if not failed.is_empty() or w.pos().distance_to(point)<.22:break
		steer(point,true)
		advance()
		if n%38==37:await process_frame
	finger(false)
	for n in 6:advance()
	ok(w.pos().distance_to(point)<.41,"footwork from "+str(w.pos())+" target "+str(point))

func trial27(side:int):
	for n in 3:
		if not failed.is_empty():return
		var f=g.saga.field
		var trial=f.draw27
		var origin:Vector2=pick27(1+side).pos
		var pos:Vector2=f.target(g.saga)
		if not ok(trial.stage==n and trial.armed and pos!=origin and w.valid(pos,.54),"available next objective "+str(pos)):return
		if side==1:
			await foot27(pos)
		else:
			await foot27(origin)
			if not failed.is_empty():return
			if first_attack:
				_attack(0,w.pos()-pos)
				for k in 28:advance()
				if not ok(trial.stage==0,"deliberate miss"):return
				first_attack=false
			for attempt in 3:
				if trial.stage!=n:break
				_attack(0,pos-w.pos())
				strikes+=1
				for k in 26:advance()
			print("DRAW27 shot ",n," job ",g.build.job," stage ",trial.stage," pos ",w.pos()," target ",pos," face ",g.face)
		if not ok(trial.stage==n+1 and not g.saga.receipt and g.saga.paid==27,"action "+str(n)):return
		if n==0:
			await restore27()
			await photo27("first",side)
		if n==2:await photo27("third",side)

func route27(side:int):
	await circle26(side)
	if not failed.is_empty():return
	await venue("exit")
	await venue("exit")
	await press("world_open")
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await menu_action("guide_saga")
	await hit("begin")
	if not ok(g.saga.field.playing(g.saga) and g.saga.field.draw27.gift(g.saga)==side and l.saga_site()=="forest34","open route from altar"):return
	var c:Vector2=w.center(31)
	await road(Vector2(-12,154),"fork")
	await road(Vector2(-42,289),"middle")
	await road(Vector2(-76,359),"coast")
	await road(c+Vector2(0,6),"south")
	if not failed.is_empty():return
	for j in 3:
		var site:=pick27(j)
		print("DRAW27 stop ",j," ",site.pos-c)
		if not ok(w.valid(site.pos,.56) and w.region(site.pos)==31 and site.node.visible==(j==0),"three usable stops"):return
	if not ok(pick27(0).node.has_node("Cast_Эрик"),"Eric awaits"):return
	starts27.append(mesh27())
	await photo27("board",side)
	await mark(27,0)
	if not failed.is_empty():return
	await hit("number")
	if not ok(not g.saga.field.draw27.proof and g.saga.field.note!="","reject counterfeit"):return
	await photo27("proof",side)
	await hit("cord" if side else "print")
	await hit("shields" if side else "track")
	if not ok(g.saga.field.draw27.side==1-side,"test reversal"):return
	await menu_action("guide_saga")
	await hit("again")
	await hit("track" if side else "shields")
	if not ok(g.saga.field.draw27.goal()==side+1 and pick27(1+side).node.visible and not pick27(2-side).node.visible,"visible course only"):return
	await mark(27,side+1)
	await photo27("offer",side)
	await hit("stand")
	if not ok(g.page=="" and g.saga.field.draw27.armed,"no completion in panel"):return
	await trial27(side)
	if not failed.is_empty():return
	await restore27()
	if not ok(g.saga.field.draw27.goal()==0 and g.saga.paid==27 and not g.saga.ready(),"return to judge"):return
	await mark(27,0)
	await photo27("return",side)
	var silver:int=g.town.data.silver
	var here:Vector2=w.pos()
	await hit("seal")
	if not ok(g.saga.receipt and g.saga.field.choice.get(27)==side and g.saga.answers[27]==-1 and not g.saga.traces.has(27) and w.pos()==here and g.town.data.silver==silver+g.saga.silver(27),"one victory, no granted secret"):return
	await photo27("receipt",side)
	await press("saga_next")
	await press("saga_close")
	await restore27()
	if not failed.is_empty():return
	if not ok(g.saga.current()==28 and g.saga.field.choice.get(27)==side and pick27(0).title==g.saga.field.result(27)[0] and not pick27(0).node.has_node("Cast_Эрик"),"posted result"):return
	ends27.append(mesh27())
	await press("world_use")
	if not ok(g.page=="" and g.saga.paid==28 and g.town.data.silver==silver+g.saga.silver(27),"reading result cannot pay again"):return
	await photo27("sand",side)
	await road(c+l.DOOR,"court","door31")
	if not failed.is_empty():return
	ok(l.active and l.region==31 and l.kind=="city" and l.sites.landmark.title==g.saga.field.result(27)[0],"court remembers the draw")

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	for side in 2:
		await route27(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(starts27[0]!=starts27[1] and ends27[0]!=ends27[1] and restored==6 and strikes>=3 and length_m>770. and pictures27==16,"different boards and routes")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==16,"sixteen frames")
	print("DRAW27 ",count," checks ",restored," restarts ",indoor_loads," indoors ",length_m," m ",taps," taps ",strikes," attacks ",snapshots," frames ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
