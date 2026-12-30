extends "price145.gd"

# Start before the order in 143. Both the original receipt and the chosen
# contract are earned in play, including the save between castle visits.
func take(label:String):
	if label.begins_with("memory-lun-ladder-"):await super.take(label)

func health146(b)->Vector3:
	var hp:=Vector3(g.hp,0.,0.)
	for ally in b.squad:
		if not ally.dead:hp.x+=ally.hp
	for foe in g.foes:
		if foe.dead:continue
		if b._pos(foe).y>=0.:hp.y+=foe.hp
		else:hp.z+=foe.hp
	return hp

func wounded146(b)->bool:
	if g.hp<g.max_hp:return true
	for ally in b.squad:
		if not ally.dead and ally.hp<ally.maximum:return true
	return false

func call146(b,contract:int):
	var before:=health146(b)
	var size:int=b.squad.size()
	await press("siege_support")
	await process_frame
	var after:=health146(b)
	print("LADDER146 ",b.support.plan[1]," defenders / outside / inside ",before," -> ",after)
	if not ok(b.support.used and not g.hud.zones.has("siege_support") and b.squad.size()==size,"one use, no generic reserve"):return
	if contract==0:
		ok(after.x>before.x and after.y==before.y and after.z==before.z,"the wounded regain health, no enemy damage")
	else:
		ok(after.x==before.x and after.y<before.y and after.z==before.z,"volley hits attackers beyond the wall only")

func order146(b,side:int):
	var orders:=["siege_cut146","siege_snare146"]
	await process_frame
	await process_frame
	if not ok(b.phase==0 and g.hud.zones.has_all(orders),"both ladders available before breach"):return
	for order in orders:
		var zone:Rect2=g.hud.zones[order]
		if not ok(Rect2(Vector2.ZERO,g.hud.size).encloses(zone),"order visible "+order):return
		for key in ["siege_engine","siege_order","siege_ram","siege_focus","siege_support","siege_reserve21","pause","sound",orders[1]]:
			if key!=order and g.hud.zones.has(key) and not ok(not zone.intersects(g.hud.zones[key]),order+" covers "+key):return
	await press(orders[side])
	await process_frame
	if not ok(b.ladder146.mode==side and not b.ladder146.triggered and not g.saga.witness.history.has(584),"committed before the assault, no early reward"):return
	if not ok(not g.hud.zones.has(orders[0]) and not g.hud.zones.has(orders[1]),"cannot give two orders"):return
	# See the actual trap on the phone, not just the confirmation above
	# the gate. Pass the side barricades via the centre of the courtyard.
	var rig=b.ladder146.rig
	if not ok(is_instance_valid(rig) and rig.mesh!=null and rig.is_visible_in_tree(),"ladder or net mounted"):return
	var goal:Vector2=g.xz(rig.position)
	finger(true)
	for stop in [Vector2(0.,-10.97),goal+Vector2(-2.9 if side else 2.9,.2)]:
		for j in 240:
			if not failed.is_empty() or l._pos().distance_to(stop)<.45:break
			steer(stop,false)
			frame_inside()
			if j%30==0:await process_frame
	finger(false)
	g.update_camera(1.)
	var point:Vector2=g.camera.unproject_position(rig.position)
	print("LADDER146 rig ",side," hero ",l._pos()," projected ",point," of ",g.hud.size)
	if not ok(b.phase==0 and g.camera.is_position_in_frustum(rig.position) and l._pos().distance_to(goal)<4.,"reach the rig by stick before the breach"):return
	await take("memory-lun-ladder-wall-"+str(side))

func breach146(b,side:int):
	if not ok(b.ladder146.triggered and b.ladder146.mode==side and not b.captain.is_empty(),"order takes effect at the breach"):return
	var west:=false
	for foe in g.foes:
		if not foe.dead and foe.role=="scout" and b._pos(foe).distance_to(Vector2(-12.7,-10.9))<2.:west=true
	print("LADDER146 order ",side," western scout ",west," captain stun ",b.captain.stun)
	if side:ok(west and b.captain.stun>0.,"the captain is trapped but the scout gets in")
	else:ok(not west and b.captain.stun<=0.,"the western scout never enters, the captain is free")

func hold146(side:int):
	if not failed.is_empty():return
	var contract:=1-side
	var b=g.siege
	if not ok(l.kind=="siege" and b.region==33 and b.defending and b.active,"defend the Jade Pillar"):return
	if not ok(b.support.plan.size()==3 and b.support.plan[1]==["mend","volley"][contract],"the two scribes change the intervention"):return
	if contract:await call146(b,contract)
	elif not wounded146(b):
		await press("siege_support")
		await process_frame
		if not ok(not b.support.used and g.hud.zones.has("siege_support"),"full health does not waste the infirmary"):return
	await order146(b,side)
	var phases:={}
	var walked:=0.
	for j in 5100:
		if not failed.is_empty() or g.resolving or g.hp<=0.:break
		if b.phase==1 and not phases.has(1):breach146(b,side)
		phases[b.phase]=true
		if not b.support.used and (contract or wounded146(b)) and g.hud.zones.has("siege_support"):
			await call146(b,contract)
		var range_m:=INF
		var axis:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var d:Vector2=g.xz(f.node.position)-l._pos()
			if d.length()<range_m and l.clear_path(l._pos(),l._pos()+d,.05):
				range_m=d.length()
				axis=d
		if j%28==0:
			if b.phase==0 and g.hud.zones.has("siege_ram"):await press("siege_ram")
			if b.phase==1 and range_m>4.7 and g.hud.zones.has("siege_focus"):await press("siege_focus")
			if b.phase==2 and not l.near("flag") and g.hud.zones.has("siege_focus"):await press("siege_focus")
		# Hold fire until the first natural injury on the infirmary path.
		if b.support.used or j>420:
			if range_m<6.9 and j%6==0 and g.state in ["idle","run"]:_attack(0,axis)
			if range_m<4.7 and g.powder_cd<=0.:_attack(5,axis)
			if range_m<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and j%23==0:_attack(3,axis)
		recover()
		var previous:Vector2=l._pos()
		frame_inside()
		walked+=l._pos().distance_to(previous)
		if j%22==0:await process_frame
	if not ok(b.support.used and b.won and b.progress>=1. and phases.size()==3 and b.kills>0 and walked>6.,"three phases and the flag "+str([phases,b.won,b.kills,walked,g.hp])):return
	await process_frame
	await process_frame
	if not ok(l.kind=="city" and l.region==33 and g.saga.ready() and g.saga.current()==146,"return to town before the report"):return
	var record:=[33,"city",side]
	if not ok(g.saga.witness.history.get(584)==record and g.saga.encounter()[0]=="read","only victory saves the issued order"):return
	var here:Vector2=l._pos()
	var payment:int=g.town.data.silver+g.saga.silver(146)
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	if not ok(g.town.data.silver==payment and l._pos().distance_to(here)<.2,"one payment and no jump"):return
	await portable67()
	if not ok(g.saga.current()==147 and g.saga.paid==147 and Price.result(g.saga)==contract and g.town.data.silver==payment,"147 keeps the contract and payment"):return
	if not ok(g.saga.witness.history.get(584)==record,"147 keeps the independent siege order after transfer"):return
	await revisit("witness34")
	if not ok(g.notice==g.saga.witness.Ladder.AFTER[side] and g.saga.echo(147)==g.notice,"the witness remembers the order in 147"):return
	await take("memory-lun-ladder-home-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await route144(side)
		await play145(side)
		await venue("exit")
		await venue("companion")
		await press("guide_siege")
		await hold146(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four rendered frames")
	print("LADDER146 ",count," checks ",length_m," m ",reloads," restores ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
