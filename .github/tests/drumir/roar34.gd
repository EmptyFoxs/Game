extends "taali34.gd"

# A normal run prepares only 000–012. The long version plays through Taali's
# quest as well. The two town routes and the direct trip use the same grate.
var direct:=OS.get_environment("ROAR34_DIRECT")=="1"
var launched:=0
var archer_shots:=0
var resolutions:=0

func photo(label:String,side:int):
	if label.begins_with("roar"):await take("memory-"+label+str(side))

func menu_action(key:String):
	if not w.active:
		await super.menu_action(key)
		return
	if not failed.is_empty():return
	# Out on the road the guide lives inside the tracker.
	await press("track16_open")
	await press("track16_guide")
	await press(key)

func get_ready(side:int):
	if full:
		await market(side)
		await trail_hill(side)
		await forest(side)
		await menu_action("guide_saga")
		await hit("begin")
		return
	save="user://roar_%d_%d.cfg"%[side,Time.get_ticks_usec()]
	await launch()
	for key in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(key)
	for n in 13:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
	g.saga.paid=13
	g.saga.traces={12:side}
	g.saga.field.choice={12:side}
	g.saga._prepare()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	await press("quarter")
	await menu_action("guide_saga")
	await press("saga_play")
	await hit("begin")
	await venue("exit")
	await press("world_open")
	await road(Vector2(-88,45),"west")
	await road(w.center(4)+Vector2(9,3),"arrival4")

func archers(side:int):
	var line=g.saga.field.beaters
	var key:String=w.packs._quest_key(line.origin)
	var total:int=g.saga.needed()
	var peak:=0
	for i in 1200:
		if line.cleared or not failed.is_empty():break
		var dist:=INF
		var axis:=Vector2.ZERO
		var alive:=0
		for enemy in g.foes:
			if enemy.dead or not enemy.has("pack") or enemy.pack.group!=key:continue
			if not ok(enemy.pack.role=="archer","real bowmen"):return
			alive+=1
			var v:Vector2=g.xz(enemy.node.position)-w.pos()
			if v.length()<dist:
				axis=v
				dist=v.length()
		peak=maxi(peak,alive)
		if dist<9. and i%6==0 and g.state in ["idle","run"]:
			_attack(0,axis)
			archer_shots+=1
		if dist<4.8 and g.powder_cd<=0:_attack(5,axis)
		if dist<7. and g.ghost==null and g.cooldown[3]<=0 and g.history.size()>2 and i%12==0:_attack(3,axis)
		recover()
		advance()
		if i%45==0:await process_frame
	print("ROAR34 flank ",side," total ",total," peak ",peak," clear ",line.cleared," hp ",g.hp," position ",w.pos())
	if not ok(peak==total and line.cleared and not line.pending(w),"fight the specific archers"):return
	for n in 40:advance()
	launched+=1

func beaters(side:int):
	if not failed.is_empty():return
	for j in 3:
		var k:String=g.saga.field.id(13,j)
		if not ok(w.objs.has(k),"missing forest landmark "+k):return
		var pos:Vector2=w.objs[k].pos
		if j>0:ok(w.cell(pos)==w.cell(w.center(4)) and pos.distance_to(w.center(4))>=26.,"safe spawns")
	await mark(13,0)
	if not failed.is_empty():return
	if not ok(w.objs[w.focus].node.has_node("Cast_Кирилл"),"actor by the oak"):return
	await hit("high")
	await hit("resume")
	await relaunch()
	if not ok(g.saga.field.beaters.marks==2,"saved clue"):return
	for n in 10:advance()
	await press("world_use")
	await photo("roar-oak",side)
	await hit("low")
	await hit("foot" if side==0 else "riders")
	if not ok(g.page=="" and g.saga.field.beaters.side==side and g.saga.field.target(g.saga)==w.objs[g.saga.field.id(13,side+1)].pos,"the right flank"):return
	if side==0:await road(w.center(4)+Vector2(-13,-15),"ridge")
	await mark(13,side+1)
	if not failed.is_empty():return
	var arrow:int=g.saga.field.beaters.arrow(g.saga)
	var actions:=["reed","stone","reed"] if not arrow else ["stone","reed","stone"]
	if side:actions=["cloth","pin","stirrup"] if arrow else ["pin","stirrup","cloth"]
	await hit(actions[1])
	if not ok(g.saga.field.beaters.stage==0 and g.saga.field.note!="","error feedback"):return
	await photo("roar-flank",side)
	await hit(actions[0])
	await hit("resume")
	await relaunch()
	if not ok(g.saga.field.beaters.stage==1,"progress survives"):return
	for n in 10:advance()
	await press("world_use")
	await hit(actions[1])
	await hit(actions[2])
	await hit("stand")
	if not ok(g.saga.field.beaters.pending(w) and not g.saga.receipt,"the line is defended"):return
	await relaunch()
	if not ok(g.saga.field.beaters.pending(w),"the line is still defended"):return
	await archers(side)
	if not failed.is_empty():return
	await relaunch()
	for n in 10:advance()
	if not ok(g.saga.field.beaters.cleared and not g.saga.receipt,"fight survived restart"):return
	await press("world_use")
	var here:Vector2=w.pos()
	var cash:int=g.town.data.silver
	await hit("wave")
	if not ok(g.saga.receipt and g.saga.field.choice.get(13)==side and g.saga.traces.get(13)==side,"choice and second lead"):return
	await press("saga_next")
	if not ok(g.saga.current()==14 and g.saga.echo(14)!="" and g.saga.promise(14)>=0 and w.pos()==here,"promise and choice"):return
	await press("saga_close")
	await press("world_use")
	if not ok(g.page=="" and g.town.data.silver==cash+g.saga.silver(13),"single payment"):return

func in_town(side:int):
	if not failed.is_empty():return
	await menu_action("guide_saga")
	if not direct:await press("saga_oath")
	await hit("begin")
	if not ok(g.page=="" and g.saga.oath!=direct and g.saga.field.playing(g.saga),"014 accepted"):return
	var vow:int=g.saga.promise(14)
	var c:Vector2=w.center(4)
	if direct:
		await road(c+Vector2(-4,-10),"direct")
		await road(c+l.DEPTH,"direct dungeon","depth4")
		return
	if side==0:await road(c+Vector2(-2,-10),"back")
	if not ok(l.saga_site()=="door" and g.saga.field.target(g.saga)==c+l.DOOR,"town marker"):return
	await road(c+l.DOOR,"town","door4")
	if not failed.is_empty():return
	if not ok(l.kind=="city" and l.region==4 and l.saga_site()==("inn" if vow==0 else "landmark"),"city marker"):return
	if vow==0:
		await venue("inn")
		if not ok(l.root.has_node("roar34_hearth") and l.saga_site()=="roar34_hearth","inn guide"):return
		await venue("roar34_hearth")
	else:await venue("landmark")
	if not failed.is_empty():return
	await hit("high" if vow==0 else "low")
	if not ok(g.saga.field.note!="" and not g.saga.field.roar.witness,"missed a clue"):return
	await photo("roar-guide",side)
	await hit("low" if vow==0 else "high")
	if not ok(g.page=="" and g.saga.field.roar.witness,"the guide"):return
	await reload_local()
	if not ok(g.saga.field.roar.witness and g.saga.oath,"vow retained"):return
	if vow==0:await venue("exit")
	if not ok(l.saga_site()=="dungeon","next entrance"):return
	await venue("dungeon")

func levers(side:int):
	if not failed.is_empty():return
	if not ok(l.active and l.region==4 and l.kind=="dungeon" and l.level==0 and l.saga_site()=="secret","ordinary lever"):return
	await crossing_inside("secret")
	if not failed.is_empty():return
	if not ok(l.done("secret") and l.saga_site()=="roar34_echo" and g.saga.field.roar.opened,"lever opened"):return
	if direct:await photo("roar-guide",side)
	await reload_local()
	if not ok(l.done("secret") and l.saga_site()=="roar34_echo","lever remains open"):return
	await venue("roar34_echo")
	if not failed.is_empty():return
	var a:=side*2
	var b:=2-a
	var held:="plate"+str(a)
	var give:="plate"+str(b)
	var weights:Array=g.saga.field.roar.levels.duplicate()
	if not ok(weights[a]==(6 if direct else 5) and weights[1]==(3 if not direct and g.saga.promise(14)==0 else 2),"counterweight"):return
	await hit(held)
	await hit(held)
	if not ok(g.saga.field.roar.held==-1 and g.saga.field.roar.levels==weights,"cancel"):return
	await hit(held)
	await hit(give)
	await hit("reset")
	if not ok(g.saga.field.roar.levels==weights,"reset"):return
	await hit(held)
	await reload_local()
	if not ok(g.saga.field.roar.held==a,"save with a plate held"):return
	await venue("roar34_echo")
	await photo("roar-plates",side)
	await hit(give)
	if weights[1]<3:
		await hit(held)
		await hit("plate1")
	if weights[b]==1:
		await hit(held)
		await hit(give)
	if not ok(g.saga.field.roar.levels==[3,3,3] and g.saga.field.roar.reply<0,"equal amplitudes"):return
	await hit("coin" if side else "knock")
	if not ok(g.page=="" and g.saga.field.roar.reply==side and l.saga_site()=="exit","answer at grille"):return
	await reload_local()
	if not ok(g.saga.field.roar.reply==side and l.done("secret") and not l.sites.has("roar34_echo"),"saved answer"):return
	# From town, the stairs return to the square. The district stays active.
	for n in 10:
		fight_inside()
		if not failed.is_empty():return
		await menu_action("guide_walk:exit")
		if not failed.is_empty():return
		for i in 1500:
			if not l.active or l.kind!="dungeon" or l.danger() or g.page!="" or (l.trail.is_empty() and l.target==""):break
			frame_inside()
		if not l.active or l.kind!="dungeon":break
	if not direct:
		if not ok(l.active and l.kind=="city","city stairs"):return
		await venue("exit")
	if not ok(w.active and l.saga_site()=="forest34","outside again"):return

func name_bear(side:int):
	if not failed.is_empty():return
	await mark(14,0)
	if not failed.is_empty():return
	var place:Dictionary=w.objs[w.focus]
	if not ok(place.node.has_node("Cast_Гумунгус") and place.node.has_node("Cast_Лаит"),"both at the stream"):return
	await hit("resume")
	await photo("roar-rest",side)
	await press("world_use")
	await hit("listen")
	if not ok(g.saga.field.roar.introduced and g.saga.deeds.get(14)==null,"deed still open"):return
	await hit("resume")
	await relaunch()
	for n in 10:advance()
	if not ok(g.saga.field.roar.introduced and g.saga.field.roar.reply==side,"contact after loading"):return
	await press("world_use")
	var cash:int=g.town.data.silver
	var gain:int=g.saga.silver(14)
	var choice:=1-side if direct else side
	var material:int=g.gear.materials[1-choice]
	var end:Vector2=w.pos()
	await hit("roar" if choice else "home")
	if not ok(g.saga.receipt and g.saga.deeds.get(14)==side and g.saga.traces.get(14)==choice and g.saga.field.choice.get(14)==choice,"contact and reply"):return
	if not ok(g.saga.used_paths.get(14,-1)==(-1 if direct else g.saga.promise(14)) and g.saga.promise(20)==side,"memory 020"):return
	await press("saga_next")
	if not ok(g.saga.current()==15 and g.saga.echo(15)!="" and w.pos()==end,"Taali remembers"):return
	await press("saga_close")
	await relaunch()
	if not failed.is_empty():return
	for n in 10:advance()
	if not ok(w.focus==g.saga.field.id(14,0) and w.objs[w.focus].title==g.saga.field.result(14)[0],"scene persistent"):return
	await press("world_use")
	if not ok(g.page=="" and g.town.data.silver==cash+gain and g.gear.materials[1-choice]==material+1 and g.saga.paid==15 and g.saga.promise(20)==side,"single reward and the new promise"):return
	await photo("roar-ending",side)
	resolutions+=1

func go():
	OS.set_environment("ECHO_QA","1")
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("ROAR34_SHOTS")
	for side in 2:
		await get_ready(side)
		await beaters(side)
		await in_town(side)
		await levers(side)
		await name_bear(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==12,"twelve frames")
	if failed.is_empty():ok(resolutions==2 and launched==2 and archer_shots>=2,"two journeys")
	print("ROAR34 ",launched," flanks ",resolutions," answers ",archer_shots," casts ",count," checks ",restored+indoor_loads," reloads ",length_m," m ",taps," taps ",snapshots," frames, start ",0 if full else 13,", direct ",direct,", failures ",failed.slice(0,4))
	quit(int(not failed.is_empty()))
