extends "wander28.gd"

# Follow the playable campaign, including the first fight and gift selection.
# Re-enter the crossing via the city and then reload the saved checkpoint.
func inspect_bridge(label:String):
	var bank:Node=g.abbey.get_node("Riverbank34")
	verify(g.abbey.is_visible_in_tree() and g.stage==1 and g.bridge28._game==g,label+" bridge")
	var actors:=[g.hero]
	for f in g.foes:
		if f.kind in ["knight","archer"]:actors.append(f.node)
	verify(actors.size()==5,label+" campaign roster")
	for unit in actors:
		var receiver:Node=unit.get_node_or_null("Footfall34")
		verify(receiver!=null and receiver.unit==unit and receiver.g==g,label+" receiver on "+unit.name)
	var anchors:=PackedVector2Array()
	for q in [3,2,1,0,3]:
		for sh in 3:
			g.quality=q
			g.display16.shadow_mode=sh
			g.tune_rendering()
			verify(g.detail_quality()==q and g.sun.shadow_enabled==(sh!=0),label+" quality/shadow")
			if anchors.is_empty():anchors=bank.verge_points.duplicate()
			verify(not anchors.is_empty() and bank.verge_points==anchors,label+" stable vegetation")
			for n in ["MeadowSouth","MeadowNorth","UltraSouth","UltraNorth"]:
				var batch:Node=bank.get_node_or_null(n)
				var enabled:bool=q>=(3 if n.begins_with("Ultra") else 2)
				verify(batch!=null and batch.is_visible_in_tree()==enabled,label+" "+n+" "+str(q))

const Trail=preload("res://bank34/trail.gd")
const DT:=1./60.

func touch(id:int,point:Vector2,down:bool):
	var event:=InputEventScreenTouch.new()
	event.index=id
	event.pressed=down
	event.position=point
	g.hud._input(event)

func screen_axis(direction:Vector2)->Vector2:
	var here:Vector3=g.hero.position
	var aim:=here+Vector3(direction.x,0.,direction.y)
	return g.camera.unproject_position(here).direction_to(g.camera.unproject_position(aim))

func skill(slot:int,axis:Vector2=Vector2.ZERO):
	var button:Vector2=g.hud.action_center(slot)
	touch(5,button,true)
	touch(5,button+screen_axis(axis)*42.,false)

func drive(axis:Vector2):
	var base:=Vector2(159,g.hud.size.y-157)
	if axis.is_zero_approx():
		if g.hud.stick_id==3:touch(3,base,false)
		return
	if g.hud.stick_id!=3:touch(3,base,true)
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	drag.position=base+screen_axis(axis)*(88.*minf(1.,axis.length()))
	g.hud._input(drag)

func enter_trail(stage:int):
	await press("world_open")
	var site:=""
	for key in w.objs:
		if w.objs[key].kind=="legacy":
			site=key
			break
	verify(w.active and not site.is_empty(),"legacy entrance")
	if not w.active or site.is_empty():return
	g.update_camera(1.)
	for i in 300:
		if w.focus==site or g.page!="":break
		var p:Vector2=w.pos()
		if i%4==0:
			g.update_camera(DT*4.)
			drive(p.direction_to(w.objs[site].pos))
		g.step(DT)
		verify(p.distance_to(w.pos())<.52,"no jump to miner path")
	drive(Vector2.ZERO)
	verify(w.focus==site,"entrance is reachable")
	await press("world_use")
	verify(not w.active and not g.town.last_home and g.stage==stage,"via miner path")
	g.update_camera(1.)
	await process_frame

func capture(label:String):
	var folder:=OS.get_environment("WORLD34_SHOTS")
	if folder.is_empty() or DisplayServer.get_name()=="headless":return
	root.disable_3d=false
	g.update_camera(1.)
	for frame in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	print("WORLD34 camera ",label," ",g.hero.position," ",g.camera.transform," ",g.detail_quality())
	var picture:=root.get_texture().get_image()
	verify(picture.save_webp(folder.path_join(label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true

func fight(stage:int):
	var peak:=0.
	var count:int=g.alive_count()
	for i in 60*45:
		if g.page!="" or g.stage!=stage:break
		var p:Vector2=w.pos()
		if i%4==0:
			g.update_camera(DT*4.)
			var f=g.nearest(100.)
			if f==null:drive(Vector2.ZERO)
			else:
				var q:Vector2=g.xz(f.node.position)
				var d:=p.direction_to(q)
				var dist:=p.distance_to(q)
				drive(g.direction_to(p,q) if dist>1.34 else Vector2.ZERO)
				if g.hp<g.max_hp*.56 and g.cooldown[4]<=0.:skill(4)
				if dist<3.9 and dist>1.2 and g.powder_cd<=0.:skill(5,d)
				if dist<1.96:
					if g.history.size()>=2 and g.cooldown[3]<=0.:skill(3,d)
					skill(0,d)
		g.step(DT)
		peak=maxf(peak,p.distance_to(w.pos()))
	drive(Vector2.ZERO)
	print("WAVE ",stage," peak ",peak," hp ",g.hp," pos ",w.pos()," page ",g.page," next ",g.stage," wins ",g.town.data.wins)
	verify(count==[3,4,4,1][stage] and (g.town.data.wins&(1<<stage))!=0 and g.hp>0 and peak<.52,"fight "+str(stage))

func round_trip():
	var route:Array=Trail.WALK.duplicate()
	var back:=route.duplicate()
	back.reverse()
	route.append_array(back.slice(1))
	var longest:=0.
	var distance:=0.
	var observed:=false
	var travelled:=0.
	for point in route:
		for i in 240:
			var p:Vector2=w.pos()
			if g.page!="" or g.hp<=0 or p.distance_to(point)<.4:break
			if i%4==0:
				g.update_camera(DT*4.)
				drive(p.direction_to(point))
				if g.hp<g.max_hp*.56 and g.cooldown[4]<=0.:skill(4)
			g.step(DT)
			var delta:=p.distance_to(w.pos())
			longest=maxf(longest,delta)
			distance+=delta
		if not observed and absf(point.y)<1.:
			observed=true
			await process_frame
			await process_frame
			var cast:Node=g.hero.get_node_or_null("Footfall34")
			verify(cast!=null and cast.is_visible_in_tree() and not cast.ids.is_empty(),"live contact shadow on the deck")
			await capture("bridge")
		if point==Trail.SOUTH and travelled==0.:travelled=distance
		if point in [Trail.SOUTH,Trail.NORTH]:print("WORLD34 bank ",w.pos()," hp ",g.hp)
		verify(g.page=="" and g.hp>0 and w.pos().distance_to(point)<.44,"walk to "+str(point))
		if not failures.is_empty():break
	drive(Vector2.ZERO)
	print("WORLD34 trip ",distance," bank to camp and back ",distance-travelled," peak step ",longest)
	verify(observed and longest<.52 and distance-travelled>67.,"camp and back")

func run():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	path="user://world34_%d.cfg"%Time.get_ticks_usec()
	await start()
	print("WORLD34 viewport ", root.size," logical ",g.hud.size)
	for key in ["class0","next","next","enter"]:await press(key)
	verify(g.in_city and g.build.job==0,"city")
	g.muted=true
	g.display16.adaptive=false
	await enter_trail(0)
	await press("meet")
	tick(390)
	await press("accept")
	verify(g.keeper==null and g.quest_taken and g.page=="","accept")
	fight(0)
	verify(g.page=="perks" and g.alive_count()==0,"gift unlocked")
	if g.page=="perks":
		await press("gift0")
		verify(g.gift==0 and g.saved_gift==0 and g.checkpoint==1,"gift selected")
		inspect_bridge("next")
		await capture("gift")
		await round_trip()
		await press("pause")
		await press("home")
		verify(g.in_city and not g.abbey.is_visible_in_tree() and g.bridge28._game==null,"exit")
		await enter_trail(1)
		inspect_bridge("return")
		await finish()
		await start()
		verify(g.has_save and g.checkpoint==1,"load")
		await press("continue")
		g.display16.adaptive=false
		inspect_bridge("resume")
		verify(g.gift==0 and g.saved_gift==0 and g.town.data.wins==1,"saved gift and first victory")
		await capture("resume")
		fight(1)
		if g.stage==2:fight(2)
		if g.stage==3:fight(3)
		verify(g.page=="victory" and g.alive_count()==0 and g.town.data.wins==15,"four campaign waves")
		if g.page=="victory":
			await press("home")
			verify(g.in_city and g.foes.is_empty() and g.town.data.runs==1,"safe return")
			await finish()
			await start()
			await press("continue")
			verify(g.in_city and g.town.data.wins==15 and g.town.data.runs==1,"city saved")
	await finish()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("WORLD34 ",checks," checks, failures ",failures)
	quit(int(not failures.is_empty()))
