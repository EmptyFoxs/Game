extends "keyring138.gd"

const Slip=preload("res://saga/ticket148.gd")
var proof148:=[]

func take(label:String):
	if label.begins_with("memory-lun-ticket-"):await super.take(label)

func pass_note148(side:int):
	await venue("inn")
	if not ok(l.kind=="inn" and l.region==18 and g.saga.tracing and not g.saga.ready(),"no automatic credit at the tavern"):return
	await inspect_vessel()
	if not failed.is_empty():return
	for frame in 3:await process_frame
	var k:="saga_sign_"
	var seating:=["prev148","stall148","next148","copy148","reset148","give148"]
	for i in seating.size():
		var cmd:String=k+seating[i]
		if not ok(g.hud.zones.has(cmd),"ticket interaction "+cmd):return
		for j in i:
			if not ok(not g.hud.zones[cmd].intersects(g.hud.zones[k+seating[j]]),"separate ticket buttons"):return
	await press(k+"give148")
	if not ok(not g.saga.ready() and not g.saga.witness.notice.is_empty(),"host is not either recipient"):return
	await press(k+"next148")
	if not ok(g.saga.witness.progress.get(Slip.KEY)==0 and g.saga.witness.notice.contains("Дозорный"),"patrol catches the exposed note"):return
	await press(k+"stall148")
	if not ok(g.saga.witness.progress.get(Slip.KEY)==5,"patrol moves when waiting"):return
	await press(k+"reset148")
	if side:await press(k+"copy148")
	var step:=k+("next148" if side else "prev148")
	await press(step)
	if not ok(g.saga.witness.progress.get(Slip.KEY)==(36 if side else 9),"paper and recipient after one pass"):return
	await press(k+"copy148")
	if not ok(not g.saga.witness.notice.is_empty(),"only the host keeps carbon paper"):return
	await portable67()
	await inspect_vessel()
	if not ok(g.saga.witness.progress.get(Slip.KEY)==(36 if side else 9),"same holder, paper and next patrol after DR34"):return
	await take("memory-lun-ticket-table-"+str(side))
	await press(step)
	if not ok(Slip.side(g.saga.witness.progress.get(Slip.KEY,0))==side and not g.saga.ready(),"deliberate handover"):return
	await press(k+"give148")
	if not ok(g.saga.ready() and g.saga.witness.history.get(Slip.KEY)==[18,"inn",side] and not g.saga.witness.progress.has(Slip.KEY),"physical receipt saved"):return
	# Vote against the delivery. The tavern still has to remember the paper.
	await press("saga_care" if side else "saga_watch")
	await press("saga_close")
	await venue("exit")
	if not ok(g.saga.decision==1-side and not g.saga.ready(),"court decision does not solve the lock"):return

func return148(side:int):
	if not failed.is_empty():return
	await venue("dungeon")
	if not ok(l.kind=="dungeon" and l.region==18 and not g.saga.ready(),"separate vault in the First Temple"):return
	for target in (["line148_case","line148_organ"] if side else ["line148_organ","line148_case"]):
		await use130(target)
	if not ok(not g.saga.ready(),"both ways still available"):return
	await use130("line148_case" if side else "line148_press")
	if not ok(g.saga.ready() and g.page=="saga","vault solved independently"):return
	var gold:int=g.town.data.silver+g.saga.silver(148)
	await press("saga_pick0")
	await press("saga_next")
	await press("saga_close")
	await portable67()
	if not ok(g.saga.current()==149 and g.saga.witness.history.get(Slip.KEY)==[18,"inn",side] and g.saga.witness.history.get(592)==[18,"dungeon",1-side],"independent results after report"):return
	if not ok(g.saga.echo(149)==g.saga.witness.Lock148.AFTER[1-side]+" "+Slip.AFTER[side],"both accounts follow the player"):return
	await venue("exit")
	await venue("inn")
	await revisit("witness34")
	if not ok(g.notice==Slip.AFTER[side] and g.town.data.silver==gold,"altered tavern and no repeat reward"):return
	proof148.append(hash(l.sites.witness34.node.mesh.get_faces()))
	await take("memory-lun-ticket-return-"+str(side))

func go():
	root.disable_3d=true
	if DisplayServer.get_name()=="headless":root.size=Vector2i(844,390)
	scene=load("res://world.tscn")
	capture_dir=OS.get_environment("TALES34_SHOTS")
	for byte in 256:
		if not ok(Slip.valid(byte)==(byte==0 or (byte<50 and byte%5!=byte/5%5)),"receipt byte "+str(byte)):break
	for side in 2:
		save="user://ticket148_%d_%d.cfg"%[side,Time.get_ticks_usec()]
		await launch()
		for k in ["class1","next","next","enter","pause","settings16","settings16_reset","settings16_auto","quality","quality","shadows","settings16_back","resume"]:await press(k)
		# Fixture ends at the outskirts of the First Temple. No forced room,
		# assigned loot, patrol state or answers after the beginning of 148.
		for n in 148:g.saga.answers.append(side if g.saga.scene(n)[0]=="vow" else -1)
		g.saga.paid=148
		g.saga._prepare()
		stick=InputEventScreenTouch.new()
		stick.index=3
		drag=InputEventScreenDrag.new()
		drag.index=3
		await press("world_open")
		w.enter(w.center(18)+Vector2(6,13))
		await menu_action("guide_saga")
		await press("saga_play")
		await press("saga_trace")
		await press("saga_close")
		await road(w.center(18)+l.DOOR,"Temple gate","door18")
		await pass_note148(side)
		await return148(side)
		await retire()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save))
		if not failed.is_empty():break
	if failed.is_empty():ok(proof148.size()==2 and proof148[0]!=proof148[1],"key and sealed paperwork are distinct meshes")
	if not capture_dir.is_empty() and DisplayServer.get_name()!="headless":ok(snapshots==4,"four ticket frames")
	print("TICKET148 ",count," checks ",length_m," m ",reloads," DR34 ",taps," taps ",snapshots," frames ",failed.slice(0,3))
	quit(int(not failed.is_empty()))
