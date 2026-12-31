extends "road159.gd"

# Continue from the actual march to Mladkor. Both profiles have already
# visited the kilns and carried their choices through DR34. Forge the
# opposite order to verify that the journal cannot change the equipment.
func order158(side:int)->int:return 1-side

func view159(label:String):
	var dir:=OS.get_environment("TALES34_SHOTS")
	if dir.is_empty() or not failed.is_empty() or DisplayServer.get_name()=="headless":return
	g.update_camera(1.)
	g.hud.queue_redraw()
	root.disable_3d=false
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var picture:=root.get_texture().get_image()
	ok(picture.save_webp(dir.path_join("defense159-"+label+".webp"),false,.93)==OK,"capture "+label)
	root.disable_3d=true
	snapshots+=1

func strike159(index:int,axis:Vector2):
	var center:Vector2=g.hud.action_center(index)
	var origin:Vector2=g.camera.unproject_position(g.hero.position)
	var aim:Vector2=g.camera.unproject_position(g.hero.position+Vector3(axis.x,0.,axis.y))-origin
	for down in [true,false]:
		var touch:=InputEventScreenTouch.new()
		touch.pressed=down
		touch.index=1
		var point:Vector2=center if down else center+aim.normalized()*54.
		touch.position=(root.get_final_transform()*point).round()
		root.push_input(touch,false)
		if down:ok(g.hud.held.get(1,-1)==index,"combat touch "+str(index))
	taps+=1

func home159(side:int,proof:String):
	var spot:Vector2=l._pos()
	var due:int=g.town.data.silver+g.saga.silver(159)
	await menu_action("guide_saga")
	await press("saga_pick0")
	if not ok(g.saga.receipt and g.saga.paid==160 and g.town.data.silver==due,"one payment for 159"):return
	for key in ["saga_next","saga_close"]:await press(key)
	if not ok(g.saga.current()==160 and l.active and l.kind=="city" and l.region==32 and l._pos().distance_to(spot)<.2 and not g.siege.active,"no move on opening 160"):return
	await press("pause")
	await press("title")
	var cfg:=ConfigFile.new()
	if not ok(cfg.load(save)==OK,"save after defence"):return
	var codec=g.profiles.transfer
	var text:String=codec.encode(cfg)
	var copy=codec.decode(text)
	if not ok(text.begins_with("DR34.") and copy!=null,"Yavanna DR34"):return
	await retire()
	if not ok(copy.save(save)==OK,"restore post-defence profile"):return
	await launch()
	await press("continue")
	reloads+=1
	if not ok(l.active and l.kind=="city" and l.region==32 and l._pos().distance_to(spot)<.51 and not g.siege.active,"resume under the wall"):return
	if not ok(g.saga.current()==160 and g.saga.paid==160 and g.town.data.silver==due and g.saga.echo(158)==proof,"preserve earlier outcomes and reward"):return
	if not ok(g.saga.answers[158]==side and g.saga.witness.history.get(633)==[10,"forge",order158(side)],"separate forge and testimony"):return
	await venue("exit")
	if not ok(w.active and not l.active and w.travel_target==null,"leave fortress on foot"):return
	var gate:Vector2=w.center(32)+l.DOOR
	await road(gate+Vector2(-6,0),"away from Yavanna")
	await road(gate,"return to Yavanna","door32")
	if not ok(l.active and l.kind=="city" and l.region==32 and not g.siege.active and g.saga.paid==160 and g.town.data.silver==due,"no replay, no extra silver"):return
	print("HOME159 ",side," ",g.saga.current()," ",due," coins ",reloads," DR34")

func issue159(b,side:int):
	var para=b.para159
	var kit:=order158(side)
	for i in 3:await process_frame
	if not ok(para.vow==side and para.job==kit and not para.called and not para.treated and para.volleys==0,"orders from the canyon"):return
	if not ok(g.hud.zones.has("siege_splint159")==bool(kit==0),"splint button follows actual order"):return
	for cmd in ["siege_relief159","siege_splint159"]:
		if not g.hud.zones.has(cmd):continue
		var box:Rect2=g.hud.zones[cmd]
		for key in g.hud.zones:
			if key!=cmd and not ok(not box.intersects(g.hud.zones[key]),cmd+" overlaps "+str(key)):return
	await view159("orders-"+str(side))
	var guards:int=b.squad.size()
	await press("siege_relief159")
	await process_frame
	if not ok(para.called and not g.hud.zones.has("siege_relief159"),"one relief order"):return
	if side==0:
		if not ok(b.squad.size()==guards+2 and para.brace==0.,"two guards join the fight"):return
		if not ok(b.fort.machine.has_node("Дальномер Ауле"),"sight mounted on ballista"):return
	else:
		if not ok(b.squad.size()==guards and para.brace==para.LOAD and para.timber.is_visible_in_tree(),"physical timber at the gate"):return
	print("ORDERS159 ",side," job ",kit," guards ",b.squad.size()," timber ",para.brace)

func health159(b)->float:
	var hp:float=g.hp
	for guard in b.squad:
		if not guard.dead:hp+=guard.hp
	return hp

func heal159(b):
	if b.para159.job!=0 or b.para159.treated:return
	var before:=health159(b)
	var limit:float=g.max_hp
	for guard in b.squad:limit+=guard.maximum
	if before>=limit:return
	await press("siege_splint159")
	await process_frame
	var after:=health159(b)
	if not ok(b.para159.treated and not g.hud.zones.has("siege_splint159") and after>before,"treat one casualty"):return
	await view159("healers")
	print("SPLINT159 ",before," -> ",after)

func battle159(side:int):
	if not failed.is_empty():return
	var proof:String=g.saga.echo(158)
	await press("guide_siege")
	var b=g.siege
	if not ok(b.active and b.region==32 and b.defending and l.kind=="siege" and not g.saga.ready(),"start the defence by touch"):return
	if not ok(b.support.plan[1]=="shelter" and b.support.speaker=="Младкор","shelter remains available"):return
	await issue159(b,side)
	if not failed.is_empty():return
	var phases:={}
	var walked:=0.
	var fired:=false
	var repaired:=false
	for j in 5100:
		if not failed.is_empty() or g.resolving or g.hp<=0.:break
		if not phases.has(b.phase):
			print("DEFENSE159 ",side," ",b.phase," hp ",g.hp," kills ",b.kills," pos ",l._pos()," gate ",b.gate_hp)
			phases[b.phase]=true
		if not ok(g.saga.paid==159 and not g.saga.ready() and g.alive_count()<=6,"no early payment or extra attackers"):return
		if side and not b.para159.treated:await heal159(b)
		if b.phase==1 and not b.support.used:
			await press("siege_support")
			if not ok(b.support.used and g.invulnerable>=7.9,"Mladkor's dome"):return
		var range_m:=INF
		var axis:=Vector2.ZERO
		for foe in g.foes:
			if foe.dead or not foe.active:continue
			var d:Vector2=g.xz(foe.node.position)-l._pos()
			if d.length()<range_m and l.clear_path(l._pos(),l._pos()+d,.05):
				range_m=d.length()
				axis=d
		if j%28==0:
			if b.phase==0:
				if not side and b.fire_wait<=0. and g.hud.zones.has("siege_engine"):await press("siege_engine")
				elif side and b.ram_wait<=0. and g.hud.zones.has("siege_ram"):await press("siege_ram")
			elif b.phase==1 and range_m>4.7 and g.hud.zones.has("siege_focus"):await press("siege_focus")
			elif b.phase==2 and not l.near("flag") and g.hud.zones.has("siege_focus"):await press("siege_focus")
		if (not side or b.para159.treated or j>420) and range_m<6.9 and j%6==0 and g.state in ["idle","run"]:strike159(0,axis)
		if range_m<4.7 and g.powder_cd<=0.:strike159(5,axis)
		if range_m<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and j%23==0:strike159(3,axis)
		recover()
		var previous:Vector2=l._pos()
		frame_inside()
		walked+=l._pos().distance_to(previous)
		if not fired and b.fire_wait>0.:
			if not ok(b.shots.size()>=2 and b.shots[-1].target!=b.shots[-2].target and not b.shots[-1].enemy and not b.shots[-2].enemy,"distinct targets on the first double shot"):return
			await view159("volley")
		if not repaired and b.ram_wait>0.:await view159("timber")
		fired=fired or b.fire_wait>0.
		repaired=repaired or b.ram_wait>0.
		if j%22==0 and not g.resolving:await process_frame
	if not ok(b.won and b.progress>=1. and phases.size()==3 and b.kills>0 and walked>6. and g.hp>0,"three phases and the flag "+str([phases,b.won,b.kills,b.progress,walked,g.hp])):return
	if not ok(repaired if side else fired,"different ways of holding the gate"):return
	if side:
		if not ok(b.para159.brace<b.para159.LOAD and b.para159.treated and not b.para159.volleys,"timber absorbs enemy damage and splints heal"):return
	else:
		if not ok(b.para159.volleys>0 and not b.para159.treated,"ballista aims at two targets"):return
	print("DEFENSE159 held ",side," shots ",b.para159.volleys," timber left ",b.para159.brace," gate ",b.gate_hp," kills ",b.kills)
	await process_frame
	await process_frame
	if not ok(l.kind=="city" and l.region==32 and g.saga.ready() and g.saga.current()==159 and g.saga.paid==159,"return before payment"):return
	await view159("home-"+str(side))
	await home159(side,proof)

func journey157(side:int):
	await super.journey157(side)
	await battle159(side)
	if failed.is_empty():print("COMPLETE159 ",side," ",count," checks ",taps," taps ",reloads," DR34 ",snapshots," frames")
