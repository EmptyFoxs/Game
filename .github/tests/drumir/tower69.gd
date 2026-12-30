extends "deck68.gd"

const Gate=preload("res://saga/gate69.gd")
var endings69:=[]
var pictures69:=0
var distance69:=0.


func shot69(label:String,side:int):
	if not failed.is_empty():return
	pictures69+=1
	await take("memory-lun-tower-"+label+str(side))

func strike69(slot:int,direction:Vector2):
	var center:Vector2=g.hud.action_center(slot)
	var camera_point:Vector2=g.camera.unproject_position(g.hero.position+Vector3(direction.x,0,direction.y))
	var axis:Vector2=g.camera.unproject_position(g.hero.position).direction_to(camera_point)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.index=6
		event.pressed=down
		event.position=center if down else center+axis*51.
		g.hud._input(event)

func assault69(side:int):
	await venue("companion")
	if not ok(l.siege_briefing() and l.visitor=="Алексей","briefing at the square"):return
	await press("guide_siege")
	var siege=g.siege
	if not ok(l.kind=="siege" and siege.region==7 and not siege.defending and l.sites.has("tower69"),"real siege gate and winch"):return
	var waves:={}
	for i in 6200:
		if not failed.is_empty() or g.resolving or g.hp<=0.:break
		if not waves.has(siege.phase):
			waves[siege.phase]=true
			if siege.phase==0:await shot69("gate",side)
		var nearest:=INF
		var aim:=Vector2.ZERO
		for f in g.foes:
			if f.dead or not f.active:continue
			var delta:Vector2=g.xz(f.node.position)-l._pos()
			if delta.length()<nearest and l.clear_path(l._pos(),l._pos()+delta,.05):
				nearest=delta.length()
				aim=delta
		if i%30==0:
			if siege.phase==0 and side==0 and siege.gate69.delay<=0. and siege.gate69.ready(siege):
				await press("siege_tower69")
			elif siege.phase==0 and side==1 and siege.ram_wait<=0.:
				await press("siege_ram")
			elif (siege.phase==1 and nearest>5.) or (siege.phase==2 and not l.near("flag")):
				await press("siege_focus")
		if nearest<6.5 and g.state in ["idle","run"] and i%6==0:strike69(0,aim)
		if nearest<4.7 and g.powder_cd<=0.:strike69(5,aim)
		if nearest<7. and g.ghost==null and g.cooldown[3]<=0. and g.history.size()>2 and i%23==0:strike69(3,aim)
		recover()
		var before:Vector2=l._pos()
		g.step(1./60.)
		var moved:float=l._pos().distance_to(before)
		if not ok(moved<.64,"walk through breach"):return
		distance69+=moved
		if i%50==0:await process_frame
	if not ok(siege.won and g.hp>0 and waves.size()==3 and siege.kills>0 and siege.gate69.played==(side==0),"win by the selected way "+str([side,waves,g.hp,siege.gate69.teeth,siege.kills,l._pos()])):return
	await process_frame
	await process_frame
	if not ok(l.kind=="city" and g.saga.ready() and g.saga.witness.history.get(Gate.METHOD)==[7,"castle",side],"battle record"):return
	await portable67()
	await menu_action("guide_saga")
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await venue("castle")
	await revisit(Gate.NOTE)
	if not ok(g.saga.current()==70 and g.notice==Gate.STORY[side],"Umka remembers the entry"):return
	endings69.append(hash(l.root.get_node(Gate.NOTE).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]))
	await shot69("report",side)

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for side in 2:
		await route68(side)
		await assault69(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():
		ok(endings69.size()==2 and endings69[0]!=endings69[1] and pictures69==4 and distance69>25.,"two real assaults")
		if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==8,"four frames each for landing and assault")
	print("TOWER69 ",count," checks ",reloads," transfers ",distance69," siege m ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
