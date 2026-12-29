extends "smoke34.gd"

# Start at the actual world spawn with a new hero and take both branches.
# Only HUD touches and physics move the hero, including all prerequisite quests.
const DELTA:=1./30.
var length_m:=0.
var worst:=0.
var regions:=[]
var visited_cells:={}
var stick:InputEventScreenTouch
var drag:InputEventScreenDrag
var frames:=0

func advance():
	var pos:Vector2=w.pos()
	g.step(DELTA)
	g.update_camera(DELTA)
	var next:Vector2=w.pos()
	var distance:=pos.distance_to(next)
	worst=maxf(worst,distance)
	length_m+=distance
	frames+=1
	var area:int=w.region(next)
	if area not in regions:regions.append(area)
	visited_cells[w.cell(next)]=true
	if distance>.45 or w.sail() or g.stable.is_mounted() or not w.active or g.page!="" or g.hp<=0:
		ok(false,"discontinuity, non-foot or interrupted at "+str(next))


func finger(down:bool):
	stick.pressed=down
	stick.position=Vector2(159,g.hud.size.y-157)
	g.hud._input(stick)
	ok((g.hud.stick_id==stick.index)==down,"stick capture "+str(down))

func steer(point:Vector2,slow:bool):
	var line:Vector2=point-w.pos()
	var target:Vector3=g.hero.position+Vector3(line.x,0.,line.y)
	var aim:Vector2=g.camera.unproject_position(target)-g.camera.unproject_position(g.hero.position)
	drag.position=stick.position+aim.normalized()*(56. if slow else 90.)
	g.hud._input(drag)

# Aim around already loaded obstacles. The route only suggests a stick angle;
# it never writes game navigation, stats, world objects or movement fields.
func bearing(destination:Vector2)->Vector2:
	var p:Vector2=w.pos()
	if t.act=="judge" and p.y>260. and p.y<360. and p.x>165.:destination=Vector2(159.,330.)
	var delta:=destination-p
	var nav:=AStarGrid2D.new()
	var start:=Vector2i(29,29)
	nav.region=Rect2i(0,0,59,59)
	nav.offset=p-Vector2(start)
	nav.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	nav.update()
	for b in w.blockers(p,29.):
		var at:=Vector2(b.x,b.y)
		var center:=Vector2i((at-nav.offset).round())
		var extent:=ceili(b.z+.91)
		for x in range(maxi(center.x-extent,0),mini(center.x+extent+1,59)):
			for y in range(maxi(center.y-extent,0),mini(center.y+extent+1,59)):
				var cell:=Vector2i(x,y)
				if at.distance_to(nav.get_point_position(cell))<b.z+.91:nav.set_point_solid(cell,true)
	for f in g.foes:
		if f.dead:continue
		var at:Vector2=g.xz(f.node.position)
		var center:=Vector2i((at-nav.offset).round())
		for x in range(maxi(center.x-10,0),mini(center.x+11,59)):
			for y in range(maxi(center.y-10,0),mini(center.y+11,59)):
				var cell:=Vector2i(x,y)
				var d:=at.distance_to(nav.get_point_position(cell))
				if d<10.:nav.set_point_weight_scale(cell,1.+maxf(0.,10.-d)*1.1)
	nav.set_point_solid(start,false)
	var goal:=Vector2i(delta.limit_length(20.).round())+start
	var route:=nav.get_point_path(start,goal,true)
	if route.size()<2:return destination
	var aim:Vector2=route[1]
	for i in range(2,mini(route.size(),6)):
		if not w.clear(p,route[i],.67):break
		aim=route[i]
	return aim

func walk(key:String):
	await process_frame
	await process_frame
	var target:Vector2=t.point(key)
	var initial:float=length_m
	var aim:=target
	finger(true)
	var last:Vector2=w.pos()
	for i in 8200:
		if failed.size()>0 or w.pos().distance_to(target)<1.23:break
		if i%18==0 or w.pos().distance_to(aim)<.55:aim=bearing(target)
		steer(aim,w.pos().distance_to(target)<2.5)
		advance()
		if i%45==0:await process_frame
		if i%180==179:
			if not ok(last.distance_to(w.pos())>1.,"stalled "+key+" from "+str(last)+" aim "+str(aim)):break
			last=w.pos()
	finger(false)
	if not failed.is_empty():return
	for i in 9:advance()
	print("REACHED ",key," ",w.pos()," leg ",length_m-initial," hp ",g.hp)
	if not ok(w.focus=="t_"+key and w.pos().distance_to(t.point(key))<=w.DIST,"within range "+key):return
	if not ok(w.objs.has("t_"+key) and w.objs["t_"+key].node.visible,"streamed and visible "+key):return
	await process_frame
	await process_frame
	if not ok(g.hud.zones.has("world_use"),"interact button "+key):return
	var pos:Vector2=g.hud.zones["world_use"].get_center()
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.pressed=down
		event.index=2
		event.position=pos
		g.hud._input(event)
	await process_frame
	ok(g.page=="tale" and t.here==key,"opened "+key)

func route34(rescue:bool):
	save="user://walksmoke34_"+str(Time.get_ticks_usec())+".cfg"
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390) if rescue else Vector2i(2400,1080)
	await start()
	print("VIEWPORT ",root.size, " logical ",g.hud.size)
	g.muted=true
	await process_frame
	length_m=0.
	worst=0.
	frames=0
	regions.clear()
	visited_cells.clear()
	stick=InputEventScreenTouch.new()
	stick.index=3
	drag=InputEventScreenDrag.new()
	drag.index=3
	for key in ["post","axle","pump","guard","judge"]:
		await walk(key)
		if failed.size():return
		match key:
			"post":await tap("vow")
			"axle":
				await tap("rescue" if rescue else "chase")
				if not rescue:
					await walk("run")
					if failed.size():return
					await tap("keep")
			"pump":await tap("brace")
			"guard":await tap("anchor")
			"judge":await tap("keep" if rescue else "sell")
		if failed.size():return
	if not ok(t.act=="threads" and t.facts.has("boy")==rescue and t.facts.has("proof")!=rescue and t.facts.has("kept")==rescue,"court testimony"):return
	await walk("fire")
	if failed.size():return
	await tap("watch34")
	if not ok(t.steps[0]==1 and Smoke.watching(t),"watch started"):return
	await walk("pine")
	if failed.size():return
	await tap("left34" if rescue else "right34")
	if rescue:await snapshot("window")
	await tap("mark34")
	if not ok(t.steps[0]==2 and Smoke.code(t)==("212" if rescue else "121"),"signal depends on prior quests"):return
	await walk("ash")
	if failed.size():return
	for c in ("212" if rescue else "121"):await tap("short34" if c=="1" else "long34")
	if rescue:await snapshot("pulse")
	await tap("send34")
	if not ok(t.steps[0]==3,"reply accepted"):return
	await walk("oak")
	if failed.size():return
	var choice:="children" if rescue else "wagon"
	var ore:int=g.gear.materials[0]
	if rescue:await snapshot("choice")
	await tap(choice)
	ok(t.done(0) and t.facts.get("smoke_choice")==choice,"one outcome")
	ok(g.gear.materials[0]==ore+(0 if rescue else 4),"ore")
	ok(length_m>2800. and regions.has(0) and regions.has(5) and regions.has(6) and regions.size()>=7 and visited_cells.size()>50,"complete walk")
	print("WALKSMOKE34 ",choice," m ",length_m," max step ",worst," zones ",regions," cells ",visited_cells.size()," frames ",frames)
	await reload_story()
	ok(t.done(0) and t.facts.get("smoke_choice")==choice,"saved outcome")
	ok(g.gear.materials[0]==ore+(0 if rescue else 4),"reward retained")
	g.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save))

func snapshot(label:String):
	var dest:=OS.get_environment("TALES34_SHOTS")
	if dest=="" or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.hud.queue_redraw()
	for n in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	ok(root.get_texture().get_image().save_webp(dest.path_join(label+".webp"),false,.92)==OK,"image "+label)
	root.disable_3d=true

func go():
	root.disable_3d=true
	scene=load("res://world.tscn")
	for rescue in [true,false]:
		await route34(rescue)
		if not failed.is_empty():break
	print("WALKSMOKE34 ",count," checks, failures ",failed)
	quit(int(not failed.is_empty()))
